package bac_ssa

import bac ".."
import "../../utils/arna"
import "../../utils/bit_arr"
import "../../utils/fmt"
import "core:slice"

/// Pass will rename scalar local variables to registers and also pull
/// non-escaping local variables that are too big to a separate memory threads.
/// It's a good idea to run this in combination of `apply_peeps` to termination.
/// Pass complexity scales with the amount of locals in the function and memory
/// ops they have.
@(tag = "api,priority=95")
memopt2 :: proc(prc: ^bac.Proc) -> (optimized: bool) {
	assert(prc.node_spec == &SPEC)

	if .Mem_Opt not_in prc.opt_flags do return
	bac.pass_quard(prc, .Mem, &optimized) or_return

	context.allocator, _ = arna.scrath(prc.temps)

	bac.verify(prc)

	Block_ID :: distinct u32
	Var_ID :: distinct u32

	Cache_Key :: bit_field u64 {
		var: Var_ID  | 32,
		on:  Node_ID | 32,
	}

	Ctx :: struct {
		using prc:     ^bac.Proc,
		cache:         map[Cache_Key]Node_ID,
		reverse_cache: map[Node_ID]Cache_Key,
		nodes:         []Meta,
	}

	Meta :: bit_field u32 {
		id:        Var_ID | 31,
		is_thread: bool   | 1,
	}

	ctx: Ctx
	ctx.prc = prc
	ctx.nodes = make([]Meta, prc.gvn)

	emem := bac.find_node(prc, .Mem)
	var_count: Var_ID

	sroa: for mout in bac.get_outputs(prc, emem) {
		mnode, slot, addr_id, addr := expand_local(prc, mout.id) or_continue

		Slot :: struct {
			start, end: int,
			dt:         bac.Node_Datatype,
		}

		slots: [dynamic; 8]Slot
		failed_sroa, failed_parallel: bool

		iter := bac.offset_iter(addr_id)
		collect_slot: for op in bac.offset_iter_next(prc, &iter) {
			op_node := expand_node(prc, op.id)
			size, ok := bac.mem_op_size(prc, op.id)
			if !ok {
				failed_sroa, failed_parallel = true, true
				break
			}

			if op.idx != 2 {
				continue sroa
			}

			if op_node.itype == .Copy {
				failed_parallel = true
			}

			if iter.offset + size > int(slot.size) {
				failed_sroa = true
				continue
			}

			if op_node.itype == .Copy || op_node.itype == .Set {
				failed_sroa = true
				continue
			}

			new_slot := Slot {
				start = iter.offset,
				end   = iter.offset + size,
				dt    = op_node.dt,
			}
			if op_node.itype == .Store {
				new_slot.dt = bac.node_dt(prc, op_node.inps[3])
			}

			for slot in slots {
				if slot.end <= new_slot.start || new_slot.end <= slot.start {
					continue
				}

				if slot != new_slot {
					failed_sroa = true
				}

				continue collect_slot
			}

			if append(&slots, new_slot) == 0 {
				failed_sroa = true
			}
		}

		if !failed_sroa {
			// NOTE: the dead code elimination should ensure we always have some slots
			// or fail sroa
			assert(len(slots) > 0)

			locals := make([]Node_ID, len(slots))
			if len(slots) > 1 {
				for slot, i in slots {
					local := bac.add_local(prc, "sroal", emem)
					bac.get_extra(prc, local, Local).size = i32(slot.end - slot.start)
					locals[i] = bac.add_local_addr(prc, "sroadr", local)
				}

				Op :: struct {
					local: Node_ID,
					id:    Node_ID,
				}

				ops: [dynamic]Op

				iter := bac.offset_iter(addr_id)
				for out in bac.offset_iter_next(prc, &iter) {
					for slt, i in slots {
						if slt.start == iter.offset {
							append(&ops, Op{locals[i], out.id})
							break
						}
					}
				}

				for op in ops {
					bac.set_input(prc, op.id, 2, op.local)
				}
			} else {
				locals[0] = addr_id
			}

			for slot, i in slots {
				iter := bac.offset_iter(locals[i])
				var_count += 1
				for out in bac.offset_iter_next(prc, &iter) {
					ctx.nodes[bac.node_gvn(prc, out.id)] = {
						id = var_count,
					}
				}
			}

			optimized = true
		} else if !failed_parallel {
			var_count += 1

			iter := bac.offset_iter(addr_id)
			for op in bac.offset_iter_next(prc, &iter) {
				ctx.nodes[bac.node_gvn(prc, op.id)] = {
					id        = var_count,
					is_thread = true,
				}
			}

			already_loose := true

			iter = bac.offset_iter(addr_id)
			for op in bac.offset_iter_next(prc, &iter) {
				op_node := expand_node(prc, op.id)

				outs := op_node.outs
				if op_node.itype == .Load do outs = {}

				#partial switch op_node.itype {
				case .Load, .Store, .Set:
					for op_use in outs {
						use_node := expand_node(prc, op_use.id)

						if ctx.nodes[use_node.gvn].id == var_count {
							continue
						}

						if use_node.itype == .Merge_Mem && len(use_node.outs) == 1 {
							use_node = expand_node(ctx, use_node.outs[0].id)
						}

						ALLOWED :: bit_set[bac.Node_Type]{.Always, .Trap, .Return, .Phi}
						if use_node.itype in ALLOWED do continue

						already_loose = false
					}

					inp_restricted: {
						pred_node := expand_node(prc, op_node.inps[1])

						if ctx.nodes[pred_node.gvn].id == var_count {
							break inp_restricted
						}

						if pred_node.itype == .Mem {
							pred_node = expand_node(prc, pred_node.inps[0])

							if pred_node.itype == .Split_Mem {
								pred_node = expand_node(prc, pred_node.inps[0])
							}

							if pred_node.itype == .Mem {
								pred_node = expand_node(prc, pred_node.inps[0])
							}

							if pred_node.itype == .Entry {
								break inp_restricted
							}
						}

						if pred_node.itype == .Phi {
							break inp_restricted
						}

						already_loose = false
					}
				case:
					fmt.panicf("%v", op_node)
				}

				if already_loose {
					iter := bac.offset_iter(addr_id)
					for op in bac.offset_iter_next(prc, &iter) {
						ctx.nodes[bac.node_gvn(prc, op.id)] = {}
					}
					var_count -= 1
				}
			}
		}
	}

	Sub_Frame :: struct {
		phi:     Node_ID,
		new_phy: Node_ID,
	}

	frontier: [dynamic]Node_ID
	visited := bit_arr.init(prc.gvn)
	sub_frounter: [dynamic]Sub_Frame
	trivial_phy_frontier: [dynamic]Node_ID

	for end in bac.get_inputs(prc, prc.end) {
		end_node := expand_node(prc, end)
		#partial switch end_node.itype {
		case .Return:
			append(&frontier, end_node.inps[1])
		case .Trap, .Always:
			append(&frontier, ..end_node.inps[1:])
		}
	}

	for op in pop_safe(&frontier) {
		op_node := expand_node(prc, op)

		if !bit_arr.set(visited, op_node.gvn) do continue

		#reverse for op_out in op_node.outs {
			out_node := expand_node(prc, op_out.id)
			var, _ := slice.get(ctx.nodes, int(out_node.gvn))

			if var.id != 0 && !var.is_thread && out_node.itype == .Load {
				sub_node := op_node
				for {
					sub_var := ctx.nodes[sub_node.gvn]
					sub_id := bac.get_node_id(prc, sub_node)
					key := Cache_Key {
						var = var.id,
						on  = sub_id,
					}

					value: Node_ID
					#partial switch sub_node.itype {
					case .Store:
						if sub_var == var {
							value = sub_node.inps[3]
						}
						fallthrough
					case .Set, .Copy:
						sub_node = expand_node(prc, sub_node.inps[1])
					case .Phi:
						_, slot, _, _ := map_entry(&ctx.cache, key)
						value = slot^
						// TODO: this most likely failes due to reverse_cache reuse
						expand_node(prc, value)
						if value == 0 {
							slot^ = bac.add_raw(
								prc,
								"m2rph",
								u16(Node_Type.Lazy_Phi),
								out_node.dt,
								sub_node.inps[:1],
							)
							ctx.reverse_cache[slot^] = key
							append(&sub_frounter, Sub_Frame{phi = sub_id, new_phy = slot^})

							sub_node = expand_node(prc, sub_node.inps[1])
						}
					case .Mem:
						sub_node = expand_node(prc, sub_node.inps[0])
					case .Call_End:
						sub_node = expand_node(prc, sub_node.inps[0])
						sub_node = expand_node(prc, sub_node.inps[1])
					case .Entry:
						value = bac.add_poison(prc, "m2rpsn")
					case:
						fmt.panicf("\n%v\n%v", sub_node, op_node)
					}

					if value != 0 {
						for frame in pop_safe(&sub_frounter) {
							frame := frame
							bac.connect(prc, frame.new_phy, value)

							cur := expand_node(prc, frame.phi)
							new := expand_node(prc, frame.new_phy)
							reg := expand_node(prc, cur.inps[0])

							if len(new.inps) < len(cur.inps) {
								sub_node = expand_node(prc, cur.inps[len(new.inps)])
								append(&sub_frounter, frame)
								break
							}

							new.itype = .Phi
							value = bac.intern(prc, frame.new_phy, subsume_on_hit = true)

							append(&trivial_phy_frontier, value)

							key := Cache_Key {
								var = var.id,
								on  = frame.phi,
							}

							if new.rtype == bac.DEAD_NODE_KIND {
								ctx.cache[key] = value
								delete_key(&ctx.reverse_cache, frame.new_phy)
								ctx.reverse_cache[value] = key
							}
						}
					}

					bac.pin(prc, value)

					for trivia in pop_safe(&trivial_phy_frontier) {
						tri_node := bac.try_expand_node(prc, trivia) or_continue
						reg := expand_node(prc, tri_node.inps[0])

						if (tri_node.inps[2] == trivia && reg.itype == .Loop) ||
						   slice.all_of(tri_node.inps[2:], tri_node.inps[1]) {

							for tri_out in tri_node.outs {
								out_node := expand_node(prc, tri_out.id)
								if out_node.itype == .Phi {
									append(&trivial_phy_frontier, tri_out.id)
								}
							}

							_, v := delete_key(&ctx.reverse_cache, trivia)
							delete_key(&ctx.cache, v)

							rep := tri_node.inps[1]
							bac.subsume(prc, rep, trivia)
							if trivia == value do value = rep

							ctx.cache[v] = rep
							ctx.reverse_cache[rep] = v
						}
					}

					bac.unpin(prc, value, no_delete = true)

					if value != 0 && len(sub_frounter) == 0 {
						bac.subsume(prc, value, op_out.id)
						break
					}
				}
			}
		}

		#partial switch op_node.itype {
		case .Store, .Set, .Copy:
			append(&frontier, op_node.inps[1])
		case .Phi:
			append(&frontier, ..op_node.inps[1:])
		case .Mem:
			append(&frontier, op_node.inps[0])
		case .Call_End:
			op_node = expand_node(prc, op_node.inps[0])
			append(&frontier, op_node.inps[1])
		case .Entry:
		case:
			fmt.panicf("\n%v", op_node)
		}
	}

	return
}

expand_local :: proc(
	prc: ^bac.Proc,
	node: Node_ID,
) -> (
	local: bac.Expanded_Node,
	slot: ^bac.Local,
	addr_id: Node_ID,
	addr: bac.Expanded_Node,
	ok: bool,
) {
	local = expand_node(prc, node)
	if local.itype != .Local do return

	slot = bac.get_extra(prc, local, Local)

	assert(len(local.outs) == 1)
	addr_id = local.outs[0].id
	addr = expand_node(prc, addr_id)
	ok = true

	return
}

package bac_ssa

import bac ".."
import "../../utils/arna"
import "../../utils/fmt"
import "core:slice"

/// Pass will rename scalar local variables to registers and also pull
/// non-escaping local variables that are too big to a separate memory threads.
/// It's a good idea to run this in combination of `apply_peeps` to termination.
/// Pass complexity scales with the amount of locals in the function and memory
/// ops they have.
@(tag = "api,priority=95")
memopt :: proc(prc: ^bac.Proc) -> (optimized: bool) {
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
		// NOTE: this is a cache, if we are full we loose entries, but that only
		// causes us to rebuild the entry
		reverse_cache: map[Node_ID][3]Cache_Key,
		nodes:         []Meta,
	}

	Meta :: bit_field u32 {
		id:        Var_ID | 31,
		is_thread: bool   | 1,
	}

	ctx: Ctx
	ctx.prc = prc
	ctx.nodes = make([]Meta, prc.gvn)

	rename_loads: [dynamic]Node_ID

	emem := bac.find_node(prc, .Mem)
	var_count: Var_ID

	sroad := 0
	total := 0
	mismatches := 0
	sroa: for mout in bac.get_outputs(prc, emem) {
		mnode, slot, addr_id, addr := expand_local(prc, mout.id) or_continue
		// NOTE: a declared variable has to stay in its slot for the debugger
		if prc.has_dbg &&
		   !prc.unconstrained_dbg_memopt &&
		   len(mnode.inps) > 1 {continue}

		total += 1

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
					mismatches += 1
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

			sroad += 1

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
					out_node := get_node(prc, out.id)
					ctx.nodes[out_node.gvn] = {
						id = var_count,
					}
					if out_node.itype == .Load {
						append(&rename_loads, out.id)
					}
				}
			}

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

	bac.add_efficiency_stat(prc, .sroa_slot_mismatch, mismatches, 0)
	bac.add_efficiency_stat(prc, .sroad_locals, total, sroad)

	Sub_Frame :: struct {
		phi:     Node_ID,
		new_phy: Node_ID,
	}

	optimized = len(rename_loads) != 0

	sub_frounter: [dynamic]Sub_Frame
	trivial_phy_frontier: [dynamic]Node_ID

	// NOTE: removing a trivial phi can merge `value` into a twin recursively,
	// the scope input follows the merge where a pinned id would go stale
	hold: Node_ID
	if optimized {
		hold = add_scope(prc, "m2hold", prc.entry)
		bac.pin(prc, hold)
		bac.connect(prc, hold, 0)
	}

	for load in rename_loads {
		out_node := expand_node(prc, load)
		var, _ := slice.get(ctx.nodes, int(out_node.gvn))

		fmt.assertf(var.id != 0 && !var.is_thread, "%v", out_node)
		sub_node := expand_node(prc, out_node.inps[1])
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
			case .Set, .Copy, .Read ..= .Fence:
				sub_node = expand_node(prc, sub_node.inps[1])
			case .Phi:
				value = ctx.cache[key]
				// NOTE: subsume can merge nodes recursively, so a cached phi can be gone
				// into its twin; building it again interns into that same twin
				if value != 0 && get_node(prc, value).rtype == bac.DEAD_NODE_KIND {
					value = 0
				}
				if value == 0 {
					phi := bac.add_raw(
						prc,
						"m2rph",
						u16(Node_Type.Lazy_Phi),
						out_node.dt,
						sub_node.inps[:1],
					)
					ctx.cache[key] = phi
					ctx.reverse_cache[phi] = {
						0 = key,
					}
					append(&sub_frounter, Sub_Frame{phi = sub_id, new_phy = phi})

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
				fmt.panicf("\n%v\n%v", sub_node)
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

					if value != frame.new_phy {
						move_cache_entries(&ctx, frame.new_phy, value)
					}
				}
			}

			bac.add_output(prc, value, hold, 1)
			bac.get_inputs(prc, hold)[1] = value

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

					rep := tri_node.inps[1]
					move_cache_entries(&ctx, trivia, rep)
					bac.subsume(prc, rep, trivia)
				}
			}

			value = bac.get_inputs(prc, hold)[1]
			bac.remove_output(prc, value, {id = hold, idx = 1}, no_delete = true)
			bac.get_inputs(prc, hold)[1] = 0

			if value != 0 && len(sub_frounter) == 0 {
				bac.subsume(prc, value, load)
				break
			}
		}
	}

	bac.unpin(prc, hold)

	return

	move_cache_entries :: proc(ctx: ^Ctx, from, to: Node_ID) {
		_, vls := delete_key(&ctx.reverse_cache, from)

		rvls := vls[:cnt(vls[:])]
		if len(rvls) == 0 do return

		for vl in rvls {
			ctx.cache[vl] = to
		}

		_, slc, _, _ := map_entry(&ctx.reverse_cache, to)
		copy(slc[cnt(slc[:]):], rvls)

		cnt :: proc(vls: []Cache_Key) -> (cnt: int) {
			for vl in vls do cnt += int(vl != {})
			return
		}
	}

	// TODO: actually use this elsewhere, brah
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
}

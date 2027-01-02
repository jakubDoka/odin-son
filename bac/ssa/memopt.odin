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
		using prc:           ^bac.Proc,
		cache:               map[Cache_Key]Node_ID,
		// NOTE: this is a cache, if we are full we loose entries, but that only
		// causes us to rebuild the entry
		reverse_cache:       map[Node_ID][3]Cache_Key,
		extract_seen:        map[Node_ID]struct{},
		extract_ops_to_mark: [dynamic]Node_ID,
		thread_roots:        []Node_ID,
		nodes:               []Meta,
		base_state:          bac.Base_State,
	}

	Meta :: bit_field u32 {
		id:   Var_ID | 31,
		done: bool   | 1,
	}

	Replace_Op_Kind :: enum u32 {
		Rename,
		Extract,
		Pull,
	}

	Replace_Op :: struct {
		kind: Replace_Op_Kind,
		var:  Var_ID,
		id:   Node_ID,
	}

	ctx: Ctx
	ctx.prc = prc
	ctx.nodes = make([]Meta, prc.gvn)

	replace_ops: [dynamic]Replace_Op
	thread_vars: [dynamic]Var_ID

	emem := bac.find_node(prc, .Mem)
	var_count: Var_ID

	sroad := 0
	total := 0
	mismatches := 0
	for mout in bac.get_outputs(prc, emem) {
		mnode, slot, addr_id, addr := expand_local(prc, mout.id) or_continue
		if !bac.local_can_optimize(ctx, len(mnode.inps)) {continue}

		total += 1

		// NOTE: identify disjoint "fields" and split the local into scalars, they
		// get renamed later, this is very pessimistic
		sroa: {
			Slot :: struct {
				start, end: int,
				dt:         bac.Node_Datatype,
			}

			slots: [dynamic; 8]Slot

			iter := bac.offset_iter(addr_id)
			collect_slot: for op in bac.offset_iter_next(prc, &iter) {
				op_node := expand_node(prc, op.id)
				size := bac.mem_op_size(prc, op.id) or_break sroa

				if op.idx != 2 do break sroa
				if iter.offset + size > int(slot.size) do break sroa
				if op_node.itype == .Copy || op_node.itype == .Set do break sroa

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
						break sroa
					}

					continue collect_slot
				}

				if append(&slots, new_slot) == 0 do break sroa
			}

			// NOTE: the dead code elimination should ensure we always have some slots
			// or fail sroa
			assert(len(slots) > 0)

			sroad += 1

			locals := make([]Node_ID, len(slots))
			if len(slots) > 1 {
				for slot, i in slots {
					local := bac.add_local(prc, "sroal", emem, 0)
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
						append(&replace_ops, {kind = .Rename, id = out.id})
					}
				}
			}

			continue
		}

		// NOTE: try to gague if the local does not escape and is not already
		// extracted into a separate memory thread, in which case we will do that
		// instead of renaming
		extract: {
			clear(&ctx.extract_seen)
			clear(&ctx.extract_ops_to_mark)

			for out in addr.outs {
				if !explore(&ctx, addr_id, out) do break extract
			}

			var_count += 1

			for op in ctx.extract_ops_to_mark {
				ctx.nodes[bac.node_gvn(ctx, op)] = {
					id = var_count,
				}
			}

			for op in ctx.extract_ops_to_mark {
				op_node := expand_node(ctx, op)

				to_check := [][]bac.Node_Output{{{id = op_node.inps[1]}}, op_node.outs}
				if op_node.itype == .Load do to_check = to_check[:1]
				for tc in to_check {
					for tn in tc {
						t_node := expand_node(ctx, tn.id)

						if ctx.nodes[t_node.gvn].id == var_count do continue

						if t_node.itype == .Phi do continue
						if t_node.itype == .Always do continue
						if t_node.itype == .Trap do continue

						if t_node.itype == .Merge_Mem {
							if bac.find_node(ctx, .Return, tn.id) != 0 do continue
						}

						for ty in ([]bac.Node_Type{.Mem, .Split_Mem, .Mem}) {
							if t_node.itype == ty {
								t_node = expand_node(ctx, t_node.inps[0])
							}
						}
						if t_node.itype == .Entry do continue

						for op in ctx.extract_ops_to_mark {
							append(&replace_ops, {kind = .Extract, id = op})
						}

						append(&thread_vars, var_count)
						break extract
					}
				}
			}

			for op in ctx.extract_ops_to_mark {
				ctx.nodes[bac.node_gvn(ctx, op)] = {}
			}
			var_count -= 1

			explore :: proc(
				ctx: ^Ctx,
				base: Node_ID,
				root: bac.Node_Output,
			) -> bool {
				if root.id in ctx.extract_seen do return true

				rnode := expand_node(ctx, root.id)

				#partial switch rnode.itype {
				case .Store, .Load, .Set:
					append(&ctx.extract_ops_to_mark, root.id)
				}

				#partial switch rnode.itype {
				case .Store, .Write:
					if root.idx == 3 do return false
				case .Load, .Read:
					assert(root.idx == 2)
				case .Set:
					// NOTE: somehow we are used for the size, lets be safe for now
					if root.idx == 4 do return false
				case .Add, .Sub, .Phi:
					ptr, c := bac.base_ptr(ctx, root.id, &ctx.base_state)
					if ptr != base do return false

					ctx.extract_seen[root.id] = {}

					for out in rnode.outs {
						explore(ctx, base, out) or_return
					}
				case:
					return false
				}

				return true
			}
		}
	}

	ctx.thread_roots = make([]Node_ID, var_count)
	split := bac.find_node(ctx, .Split_Mem, emem)

	if len(thread_vars) != 0 && split == 0 {
		split = bac.add_split_mem(ctx, "ptspl", emem)
		split_mem := bac.add_mem(ctx, "mscm", split)
		for out in bac.get_outputs(ctx, emem) {
			if out.id != split && get_node(prc, out.id).itype != .Local {
				bac.set_input(ctx, out.id, out.idx, split_mem)
			}
		}
	}

	for var in thread_vars {
		ctx.thread_roots[var] = bac.add_mem(ctx, "mtcm", split)
	}

	for inp in bac.get_inputs(prc, prc.end) {
		inp_node := expand_node(prc, inp)

		id := inp
		#partial switch inp_node.itype {
		case .Return:
			id = inp_node.inps[1]
			if get_node(ctx, id).itype != .Merge_Mem {
				id = bac.add_merge_mem(ctx, "mmrg", {id})
				bac.set_input(ctx, inp, 1, id)
			}
		case .Always, .Trap:
		case:
			fmt.panicf("TODO: %v", inp_node)
		}

		for var in thread_vars {
			append(&replace_ops, {kind = .Pull, var = var, id = id})
		}
	}

	bac.add_efficiency_stat(prc, .sroa_slot_mismatch, mismatches, 0)
	bac.add_efficiency_stat(prc, .sroad_locals, total, sroad)

	Sub_Frame :: struct #raw_union {
		using merge_frame: struct {
			merge: Node_ID,
			idx:   u32,
		},
		using phy_frame:   struct {
			phi:     Node_ID,
			new_phy: Node_ID,
		},
	}

	optimized = len(replace_ops) != 0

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

	for ro in replace_ops {
		ro_node := expand_node(prc, ro.id)
		var := Meta {
			id = ro.var,
		}
		if ro.kind != .Pull {
			var = ctx.nodes[ro_node.gvn]
		}

		idx := 1
		if ro_node.itype == .Merge_Mem do idx = 0

		sub_node := expand_node(prc, ro_node.inps[idx])
		for {
			sub_var_meta, _ := slice.get(ctx.nodes, int(sub_node.gvn))
			sub_var := sub_var_meta.id
			sub_id := bac.get_node_id(prc, sub_node)
			key := Cache_Key {
				var = var.id,
				on  = sub_id,
			}

			value: Node_ID
			if ro.kind == .Extract && sub_var == var.id {
				value = bac.get_node_id(ctx, sub_node)
			}

			#partial switch sub_node.itype {
			case .Store:
				if sub_var == var.id && ro.kind == .Rename {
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
						ro_node.dt,
						sub_node.inps[:1],
					)
					ctx.cache[key] = phi
					ctx.reverse_cache[phi] = {
						0 = key,
					}
					append(
						&sub_frounter,
						Sub_Frame{phy_frame = {phi = sub_id, new_phy = phi}},
					)

					sub_node = expand_node(prc, sub_node.inps[1])
				}
			case .Merge_Mem:
				append(&sub_frounter, Sub_Frame{merge_frame = {merge = sub_id}})
				fallthrough
			case .Mem:
				sub_node = expand_node(prc, sub_node.inps[0])
			case .Split_Mem:
				frame := pop(&sub_frounter)
				frame.idx += 1

				if elem, ok := slice.get(
					bac.get_inputs(prc, frame.merge),
					int(frame.idx),
				); ok {
					sub_node = expand_node(prc, elem)
					append(&sub_frounter, frame)
				} else {
					sub_node = expand_node(prc, sub_node.inps[0])
				}
			case .Call_End:
				sub_node = expand_node(prc, sub_node.inps[0])
				sub_node = expand_node(prc, sub_node.inps[1])
			case .Entry:
				value = ctx.thread_roots[var.id]
				if value == 0 {
					value = bac.add_poison(prc, "m2rpsn")
				}
			case:
				if btype(sub_node) == .Mem_Scaffold {
					ext := ssa_extra(ctx, sub_node, Mem_Scaffold)
					if var.id == Var_ID(ext.id) {
						value = sub_node.inps[1]
					}
					sub_node = expand_node(prc, sub_node.inps[0])
				} else {
					fmt.panicf("\n%v\n%v", sub_node)
				}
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
				switch ro.kind {
				case .Rename:
					bac.subsume(prc, value, ro.id)
				case .Extract:
					bac.set_input(prc, ro.id, 1, value)

					if ro_node.itype != .Load {
						scaff := add_mem_scaffold(
							ctx,
							"scff",
							ro_node.inps[1],
							ro.id,
							u32(var.id),
						)

						#reverse for out in bac.get_outputs(ctx, ro.id) {
							out_node := get_node(prc, out.id)
							ovar, ok := slice.get(ctx.nodes, int(out_node.gvn))
							if (ovar.id != var.id || !ovar.done) &&
							   (ok || btype(out_node) == .Mem_Scaffold) {
								bac.set_input(prc, out.id, out.idx, scaff)
							}
						}

						bac.delete_node(prc, scaff)
					}
				case .Pull:
					bac.connect(prc, ro.id, value)
				}

				ctx.nodes[ro_node.gvn].done = true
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

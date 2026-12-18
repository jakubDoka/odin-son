package bac_ssa

import bac ".."
import "../../utils/arna"
import "../../utils/bit_arr"
import "../../utils/fmt"
import "core:mem"
import "core:slice"

Local :: bac.Local
Node_ID :: bac.Node_ID
expand_node :: bac.expand_node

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

	Edit_Slot :: struct {
		prev: u32,
		node: Node_ID,
	}

	Value_Entry :: bit_field u32 {
		node:    Node_ID | 31,
		is_loop: bool    | 1,
	}

	Merge :: struct {
		seen_cnt: int,
	}

	Ctx :: struct {
		using prc:         ^bac.Proc,
		deleted_lazy_phys: [dynamic]Node_ID,
		joins:             [dynamic]Join,
		loops:             [dynamic]Loop,
		merges:            [dynamic]Merge,
		threads_start:     u32,
		scope:             []Value_Entry,
		return_scope:      []Value_Entry,
		slot_idx:          []u32,
		split_slot:        ^Split_Slot,
		// slots stored to on the memory path being walked
		written:           bit_arr.Bit_Set,
	}

	// NOTE: the paths out of a Split_Mem are disjoint memories walked one after
	// another; each starts from the split's scope and the merge takes from a path
	// only the slots it stored to, anything else would leak one path's loop state
	// into the next
	Split_Slot :: struct {
		prev:          ^Split_Slot,
		start:         []Value_Entry,
		merged:        []Value_Entry,
		written:       bit_arr.Bit_Set,
		outer_written: bit_arr.Bit_Set,
	}

	Loop :: struct {
		scope:     []Value_Entry,
		loop_node: Node_ID,
		done:      bool,
	}

	Join :: struct {
		entries: [][]Value_Entry,
		filled:  int,
	}

	ctx: Ctx
	ctx.prc = prc
	ctx.slot_idx = make([]u32, prc.gvn)
	ctx.prc.dont_delete = true
	deferred: [dynamic]Node_ID
	ctx.prc.deferred = &deferred

	threads: [dynamic]Node_ID

	emem := bac.find_node(prc, .Mem)

	sroad := 0
	total := 0
	mismatches := 0
	rename_slot_count: u32
	sroa: for mout in bac.get_outputs(prc, emem) {
		mnode := expand_node(prc, mout.id)
		if mnode.itype != .Local do continue

		total += 1

		slot_size := bac.get_extra(prc, mnode, Local).size

		assert(len(mnode.outs) == 1)
		local_addr := expand_node(prc, mnode.outs[0].id)

		assert(local_addr.itype == .Local_Addr)

		Slot :: struct {
			start: i32,
			end:   i32,
			// NOTE: int and float views of one slot would meet in a phi
			dt:    bac.Node_Datatype,
			local: Node_ID,
		}

		slots: [dynamic; 8]Slot

		failed_sroa := false
		failed_split := false

		iter: bac.Offset_Iter
		iter.curr = mnode.outs[0].id
		collect_slot: for out in bac.offset_iter_next(prc, &iter) {
			onode := get_node(prc, out.id)
			//fmt.println(onode)
			size, ok := bac.mem_op_size(prc, out.id)
			if !ok {
				failed_sroa = true
				failed_split = true
				break
			}
			if out.idx != 2 {
				continue sroa
			}
			if onode.itype == .Copy {
				failed_split = true
			}
			if i32(iter.offset + size) > slot_size {
				failed_sroa = true
				continue
			}
			if onode.itype == .Copy || onode.itype == .Set {
				failed_sroa = true
				continue
			}

			new_slot := Slot {
				start = i32(iter.offset),
				end   = i32(iter.offset + size),
				dt    = onode.dt,
			}
			if onode.itype == .Store {
				new_slot.dt = get_node(prc, bac.get_inputs(prc, out.id)[3]).dt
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

		if !failed_split && failed_sroa {
			append(&threads, mnode.outs[0].id)
		}

		if failed_sroa do continue

		sroad += 1
		if len(slots) != 1 {
			for &slot in slots {
				local := bac.add_local(prc, "sroal", emem)
				bac.get_extra(prc, local, Local).size = slot.end - slot.start
				slot.local = bac.add_local_addr(prc, "sroadr", local)
			}

			Op :: struct {
				local: Node_ID,
				id:    Node_ID,
			}

			ops: [dynamic]Op

			iter = {}
			iter.curr = mnode.outs[0].id
			for out in bac.offset_iter_next(prc, &iter) {
				for &slt in slots {
					if int(slt.start) == iter.offset {
						append(&ops, Op{slt.local, out.id})
						break
					}
				}
			}

			for op in ops {
				bac.set_input(prc, op.id, 2, op.local)
			}
		} else {
			slots[0].local = mnode.outs[0].id
		}

		for slot in slots {
			iter = {}
			iter.curr = slot.local
			for op in bac.offset_iter_next(prc, &iter) {
				edit_node_id(&ctx, op.id, rename_slot_count)
			}
			rename_slot_count += 1
		}
	}

	ctx.threads_start = rename_slot_count

	iter: bac.Offset_Iter
	for thread in threads {
		iter = {}
		iter.curr = thread
		for op in bac.offset_iter_next(prc, &iter) {
			edit_node_id(&ctx, op.id, rename_slot_count)
		}

		already_loose := true

		// NOTE: walk the related nodes and check if we have the highest
		// freedom already, in which case we revert
		iter = {}
		iter.curr = thread
		for op in bac.offset_iter_next(prc, &iter) {
			opnode := expand_node(prc, op.id)
			#partial switch opnode.itype {
			case .Load, .Store, .Set:
				outs := opnode.outs
				if opnode.itype == .Load do outs = {}

				for opout in outs {
					oponode := expand_node(prc, opout.id)
					if id, ok := get_edited_node_idx(&ctx, oponode);
					   ok && id == rename_slot_count {
						continue
					}

					if oponode.itype == .Merge_Mem && len(oponode.outs) == 1 {
						oponode = expand_node(ctx, oponode.outs[0].id)
					}

					if oponode.itype == .Always ||
					   oponode.itype == .Trap ||
					   oponode.itype == .Return ||
					   oponode.itype == .Phi {
						continue
					}

					already_loose = false
				}

				inp_restricted: {
					opinode := expand_node(prc, opnode.inps[1])
					if id, ok := get_edited_node_idx(&ctx, opinode);
					   ok && id == rename_slot_count {
						break inp_restricted
					}

					if opinode.itype == .Mem {
						opinode = expand_node(prc, opinode.inps[0])
						if opinode.itype == .Split_Mem {
							opinode = expand_node(prc, opinode.inps[0])
						}

						if opinode.itype == .Mem {
							opinode = expand_node(prc, opinode.inps[0])
						}

						if opinode.itype == .Entry {
							break inp_restricted
						}
					}

					if opinode.itype == .Phi {
						break inp_restricted
					}

					already_loose = false
				}
			case:
				fmt.panicf("%v", opnode)
			}
		}

		if already_loose {
			iter = {}
			iter.curr = thread
			for op in bac.offset_iter_next(prc, &iter) {
				edit_node_id(&ctx, op.id, max(u32))
			}
		} else {
			rename_slot_count += 1
		}
	}

	bac.add_efficiency_stat(prc, .sroa_slot_mismatch, mismatches, 0)
	bac.add_efficiency_stat(prc, .sroad_locals, total, sroad)

	edit_node_id :: proc(ctx: ^Ctx, id: Node_ID, new: u32) {
		node := get_node(ctx, id)
		ctx.slot_idx[node.gvn] = new + 1
	}

	get_edited_node_idx :: proc(ctx: ^Ctx, node: ^bac.Node) -> (u32, bool) {
		return ctx.slot_idx[node.gvn] - 1, ctx.slot_idx[node.gvn] != 0
	}

	ctx.scope = make([]Value_Entry, rename_slot_count)

	if len(ctx.scope) > int(ctx.threads_start) {
		emem = bac.find_or_create_node(ctx, .Mem)
	}

	split: Node_ID
	if len(ctx.scope) > int(ctx.threads_start) {
		split = bac.find_node(ctx, .Split_Mem, emem)
		if split == 0 {
			split = bac.add_split_mem(ctx, "ptspl", emem)
			split_mem := bac.add_mem(ctx, "mscm", split)
			for out in bac.get_outputs(ctx, emem) {
				if out.id != split && get_node(prc, out.id).itype != .Local {
					bac.set_input(ctx, out.id, out.idx, split_mem)
				}
			}
		}

		for &slot in ctx.scope[ctx.threads_start:] {
			slot.node = bac.add_mem(ctx, "slcm", split)
		}
	}

	if rename_slot_count != 0 {
		ctx.written = bit_arr.init(len(ctx.scope))
		walk_thread(&ctx, emem, emem)
	}

	ctx.dont_delete = false
	ctx.prc.deferred = nil

	if len(ctx.scope) > int(ctx.threads_start) {
		for einp in bac.get_inputs(ctx, ctx.end) {
			if bac.is_end_ctrl(prc, einp) {
				node := expand_node(ctx, einp)
				// NOTE: a trap never observes stack slots
				if node.itype == .Trap do continue
				connect_to := einp
				if node.itype == .Return {
					connect_to = node.inps[1]
					if get_node(ctx, connect_to).itype != .Merge_Mem {
						connect_to = bac.add_merge_mem(ctx, "mmrg", {connect_to})
						bac.set_input(ctx, einp, 1, connect_to)
					}
				}
				// NOTE: the walk ends on whichever path it took last, which need not
				// be the one reaching the return
				assert(node.itype == .Return && ctx.return_scope != nil)
				for i in int(ctx.threads_start) ..< len(ctx.scope) {
					value := get_scope_value(&ctx, ctx.return_scope, i)
					bac.connect(ctx, connect_to, value)
				}
			}
		}
	}

	for phi in ctx.deleted_lazy_phys {
		if get_node(prc, phi).rtype == bac.DEAD_NODE_KIND do continue
		bac.subsume(prc, bac.get_inputs(prc, phi)[1], phi)
	}

	// NOTE: a scope entry is not an edge, so a node subsumed by its GVN twin during
	// the walk can be handed out again from a scope and come back uninterned
	for n in deferred {
		node := get_node(prc, n)
		if node.rtype == bac.DEAD_NODE_KIND do continue
		if node.output_count == 0 {
			bac.delete_node(prc, n)
		} else if twin := bac.intern(prc, n); twin != n {
			bac.subsume(prc, twin, n)
		}
	}

	if !ODIN_DISABLE_ASSERT {
		wl: bac.Worklist
		bac.worklist_init(&wl, int(prc.gvn))
		bac.collect_nodes(prc, &wl)

		for n in wl.data[:wl.len] {
			expand_node(prc, n)
		}
	}

	return rename_slot_count != 0

	walk_thread :: proc(ctx: ^Ctx, thread: Node_ID, root: Node_ID) {
		outer_split := ctx.split_slot
		defer ctx.split_slot = outer_split
		base_scope: []Value_Entry

		cursor := thread
		// NOTE: a thread visits each memory node at most once
		limit := int(ctx.gvn)
		for {
			assert(limit > 0)
			limit -= 1
			cnode := expand_node(ctx, cursor)
			pcursor := cursor
			cursor = 0

			outs := slice.clone(cnode.outs)
			if cnode.itype == .Split_Mem && cnode.inps[0] == root {
				outs = outs[:len(outs) - (len(ctx.scope) - int(ctx.threads_start))]
			}
			prev: Node_ID

			#partial switch cnode.itype {
			case .Store, .Set, .Copy:
				id := get_edited_node_idx(ctx, cnode) or_break
				bit_arr.set(ctx.written, id)
				slot := &ctx.scope[id]
				if id < ctx.threads_start {
					slot^ = Value_Entry(cnode.inps[3])
				} else {
					prev = cnode.inps[1]
					value := get_scope_value(ctx, ctx.scope, id)
					bac.set_input(ctx, pcursor, 1, value)
					slot^ = {
						node = pcursor,
					}
				}
				assert(slot^ != {})
			case .Call:
				assert(len(cnode.outs) == 1)
				cursor = cnode.outs[0].id
				cursor = bac.find_node(ctx, .Mem, cursor) or_else fmt.panicf("")
				continue
			case .Return:
				ctx.return_scope = slice.clone(ctx.scope)
			case .Mem, .Phi, .Split_Mem, .Merge_Mem:
			case:
				fmt.panicf("%v", cnode.node)
			}

			if !ODIN_DISABLE_ASSERT {
				for slot in ctx.scope {
					if !slot.is_loop {
						assert(get_node(ctx, slot.node).rtype != bac.DEAD_NODE_KIND)
					}
				}
			}

			fin_outs: [dynamic]bac.Node_Output
			for cout in outs {
				conode := expand_node(ctx, cout.id)

				#partial switch conode.itype {
				case .Load:
					if id, ok := get_edited_node_idx(ctx, conode); ok {
						value := get_scope_value(ctx, ctx.scope, id)
						if id < ctx.threads_start {
							// NOTE: copies read padding nothing ever stored to
							if value == 0 {
								dt := bac.int_for_size(bac.DT_SIZE[conode.dt])
								value = bac.add_c_int(ctx, "sroundef", dt, 0)
							}
							if get_node(ctx, value).dt != conode.dt {
								value = bac.add_un_op(ctx, "mcst", .Cast, conode.dt, value)
							}
							bac.subsume(ctx, value, cout.id)
						} else {
							bac.set_input(ctx, cout.id, 1, value, subsume_on_intern = true)
						}
					} else {
						if prev != 0 {
							bac.set_input(ctx, cout.id, 1, prev, subsume_on_intern = true)
						}
					}
				case .Store,
				     .Call,
				     .Set,
				     .Copy,
				     .Return,
				     .Phi,
				     .Split_Mem,
				     .Merge_Mem,
				     .Mem:
					if prev != 0 {
						bac.set_input(ctx, cout.id, cout.idx, prev)
					}
					append(&fin_outs, cout)
				}
			}

			base_scope = ctx.scope

			if cnode.itype == .Split_Mem {
				region := new(Split_Slot)
				region^ = {
					prev          = ctx.split_slot,
					start         = slice.clone(ctx.scope),
					merged        = slice.clone(ctx.scope),
					written       = bit_arr.init(len(ctx.scope)),
					outer_written = ctx.written,
				}
				ctx.split_slot = region
			}

			for cout, i in fin_outs {
				last := i == len(fin_outs) - 1

				if cnode.itype == .Split_Mem {
					cursor = cout.id
					ctx.scope = slice.clone(ctx.split_slot.start)
					ctx.written = bit_arr.init(len(ctx.scope))
				} else if last {
					cursor = cout.id
					ctx.scope = base_scope
				} else {
					ctx.scope = slice.clone(base_scope)
				}

				conode := expand_node(ctx, cout.id)
				#partial switch conode.itype {
				case .Local:
				case .Load:
				case .Merge_Mem:
					id, ok := get_edited_node_idx(ctx, conode)
					if !ok {
						id = u32(len(ctx.merges))
						edit_node_id(ctx, cout.id, id)
						append(&ctx.merges, Merge{})
					}

					ctx.merges[id].seen_cnt += 1
					region := ctx.split_slot
					fmt.assertf(region != nil, "%v", conode)
					iter := bit_arr.iter(ctx.written)
					for k in bit_arr.iter_next(&iter) {
						fmt.assertf(
							!bit_arr.contains(region.written, k),
							"slot %v is stored to on two memory paths of %v",
							k,
							conode,
						)
						bit_arr.set(region.written, k)
						region.merged[k] = ctx.scope[k]
					}

					if ctx.merges[id].seen_cnt < len(conode.inps) {
						cursor = 0
						break
					}

					ctx.scope = region.merged
					ctx.written = region.outer_written
					iter = bit_arr.iter(region.written)
					for k in bit_arr.iter_next(&iter) do bit_arr.set(ctx.written, k)
					ctx.split_slot = region.prev
				case .Phi:
					reg := get_node(ctx, conode.inps[0])

					if reg.itype == .Region {
						id, ok := get_edited_node_idx(ctx, conode)
						if !ok {
							id = u32(len(ctx.joins))
							edit_node_id(ctx, cout.id, id)
							entries := make([][]Value_Entry, len(conode.inps) - 1)
							append(&ctx.joins, Join{entries, 0})
						}

						join := &ctx.joins[id]

						join.entries[cout.idx - 1] = ctx.scope

						join.filled += 1
						if join.filled < len(join.entries) {
							cursor = 0
							break
						}

						sloter := make([]Value_Entry, len(join.entries) + 1)
						sloter[0] = Value_Entry(conode.inps[0])
						next_scope := join.entries[0]
						for k in 0 ..< len(ctx.scope) {
							// NOTE: a slot unstored on some path is a variable not declared there
							// yet, which nothing after the join can read, and the stored values
							// would not dominate the join
							res, dirty, unstored := Value_Entry{}, false, false
							for &v, j in sloter[1:] {
								vl := join.entries[j][k]
								v = vl
								unstored |= vl == {}
								if res == {} do res = vl
								dirty |= vl != res
							}

							if dirty && !unstored {
								res, dirty = {}, false
								for &v, j in sloter[1:] {
									v = Value_Entry(get_scope_value(ctx, join.entries[j], k))
									unstored |= v == {}
									if res == {} do res = v
									dirty |= v != res
								}
							}

							if unstored {
								res, dirty = {}, false
							}

							if dirty {
								res = Value_Entry(
									bac.add_raw(
										ctx,
										"srphi",
										u16(bac.Node_Type.Phi),
										get_node(ctx, res.node).dt,
										mem.slice_data_cast([]Node_ID, sloter),
									),
								)
							}

							next_scope[k] = res
						}
						ctx.scope = next_scope
					} else if reg.itype == .Loop {
						id, ok := get_edited_node_idx(ctx, conode)
						if !ok {
							id = u32(len(ctx.loops))
							edit_node_id(ctx, cout.id, id)

							loop_scope := slice.clone(ctx.scope)
							for v in loop_scope {
								fmt.assertf(
									!v.is_loop || ctx.loops[v.node].loop_node != conode.inps[0],
									"%v enters its loop with a value of that loop",
									conode,
								)
							}
							scope := make([]Value_Entry, len(ctx.scope))
							for &s, j in scope {
								if loop_scope[j] != {} {
									s = Value_Entry {
										node    = Node_ID(id),
										is_loop = true,
									}
								}
							}

							append(&ctx.loops, Loop{loop_scope, conode.inps[0], false})

							ctx.scope = scope
						} else {
							loop := &ctx.loops[id]
							backedge := ctx.scope

							for j in 0 ..< len(ctx.scope) {
								bnode := &backedge[j]
								// NOTE: a slot left untouched by an inner loop that is still being
								// walked exits it through that loop's header value
								if bnode.is_loop && u32(bnode.node) != id {
									get_scope_value(ctx, backedge, j)
								}

								// NOTE: a slot only written inside the loop has no phi yet but
								// still changes across iterations
								if loop.scope[j] != {} &&
								   !bnode.is_loop &&
								   loop.scope[j] != bnode^ {
									entry := get_scope_value(ctx, loop.scope, j)
									enode := expand_node(ctx, entry)
									if (btype(enode) != .Lazy_Phi ||
										   enode.inps[0] != loop.loop_node) &&
									   entry != bnode.node {
										phi := add_lazy_phi(
											ctx,
											"srlphi",
											enode.dt,
											loop.loop_node,
											entry,
										)
										loop.scope[j] = Value_Entry(phi)
									}
								}

								init := loop.scope[j]
								if init.is_loop do continue

								inode := expand_node(ctx, init.node)
								// Resolving an inherited slot can expose a phi owned by an outer loop.
								if btype(inode) != .Lazy_Phi || inode.inps[0] != loop.loop_node do continue

								if bnode.is_loop || init == bnode^ {
									append(&ctx.deleted_lazy_phys, init.node)
									bac.subsume(ctx, inode.inps[1], init.node)
								} else {
									bac.connect(ctx, init.node, bnode.node)
									inode.itype = .Phi
									// NOTE: slots only written in the loop can end up with equal phis
									if twin := bac.intern(ctx, init.node); twin != init.node {
										bac.subsume(ctx, twin, init.node)
										loop.scope[j] = Value_Entry(twin)
									}
								}
							}

							loop.done = true

							ctx.scope = {}
							cursor = 0

							break
						}
					} else do fmt.panicf("")

					fallthrough
				case .Store, .Call, .Set, .Copy, .Return, .Mem, .Split_Mem:
					if !last {
						walk_thread(ctx, cout.id, root)
					}
				case:
					fmt.panicf("%v", conode.node)
				}
			}

			if cursor == 0 do break
		}

	}

	get_scope_value :: proc(
		ctx: ^Ctx,
		scope: []Value_Entry,
		#any_int idx: int,
	) -> Node_ID {
		val := scope[idx].node
		if scope[idx].is_loop {
			loop := &ctx.loops[val]
			val = get_scope_value(ctx, loop.scope, idx)
			vnode := expand_node(ctx, val)
			if (btype(vnode) != .Lazy_Phi || vnode.inps[0] != loop.loop_node) &&
			   !loop.done {
				assert(vnode.itype != .Phi || vnode.inps[0] != loop.loop_node)
				val = add_lazy_phi(ctx, "srlphi", vnode.dt, loop.loop_node, val)
				loop.scope[idx] = Value_Entry(val)
			}

			scope[idx] = Value_Entry(val)
		}
		return val
	}
}

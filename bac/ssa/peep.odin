package bac_ssa

import bac ".."
import "../../utils/arna"
import "../../utils/fmt"
import "base:intrinsics"
import "core:math"
import "core:slice"
import "core:sort"

CInt :: bac.CInt
Un_Op :: bac.Un_Op
Bin_Op :: bac.Bin_Op
get_lattice :: bac.get_lattice

DEAD_EXCEPTIONS := bit_set[bac.Node_Type]{.Nil, .Entry, .Region, .Loop}

uext :: proc(oper: i64, ty: bac.Node_Datatype) -> i64 {
	bit_size := uint(bac.DT_SIZE[ty] * 8)
	mask := max(u64) >> (64 - bit_size)
	return oper & i64(mask)
}

sext :: proc(oper: i64, ty: bac.Node_Datatype) -> (value: i64) {
	bit_size := uint(bac.DT_SIZE[ty] * 8)
	mask: i64 = -1 << bit_size

	if oper & (1 << (bit_size - 1)) == 0 {
		value = oper &~ mask
	} else {
		value = oper | mask
	}

	return
}

fold_un_op :: proc(
	op: Un_Op,
	oper: i64,
	dst_ty: bac.Node_Datatype,
	src_ty: bac.Node_Datatype,
) -> (
	value: i64,
) {
	float_value := proc(value: i64, ty: bac.Node_Datatype) -> f64 {
		value := transmute(f64)value
		if ty == .F32 do return f64(f32(value))
		return value
	}

	#partial switch op {
	case .Not:
		value = ~oper
	case .Neg:
		value = -oper
	case .Popcnt:
		bits := uint(bac.DT_SIZE[src_ty] * 8)
		value = i64(intrinsics.count_ones(u64(oper) & (max(u64) >> (64 - bits))))
	case .Cast:
		assert((src_ty in bac.FLOAT_DTS) != (dst_ty in bac.FLOAT_DTS))
		if src_ty == .F32 {
			value = i64(transmute(u32)(f32(transmute(f64)oper)))
		} else if dst_ty == .F32 {
			value = transmute(i64)(f64(transmute(f32)(u32(oper))))
		} else {
			value = oper
		}
	case .Conv, .U_Conv:
		unsigned := op == .U_Conv
		src_float := src_ty in bac.FLOAT_DTS
		dst_float := dst_ty in bac.FLOAT_DTS
		if src_float && dst_float {
			value = transmute(i64)(f64(f32(transmute(f64)oper)))
		} else if !src_float && !dst_float {
			if bac.DT_SIZE[src_ty] > bac.DT_SIZE[dst_ty] {
				value = oper &~ (-1 << uint(bac.DT_SIZE[dst_ty] * 8))
			} else if unsigned {
				value = oper &~ (-1 << uint(bac.DT_SIZE[src_ty] * 8))
			} else {
				value = sext(oper, src_ty)
			}
		} else if src_float {
			if unsigned {
				value = i64(u64(float_value(oper, src_ty)))
			} else {
				value = i64(float_value(oper, src_ty))
			}
		} else if unsigned {
			if dst_ty == .F32 {
				value = transmute(i64)(f64(f32(u64(oper))))
			} else {
				value = transmute(i64)(f64(u64(oper)))
			}
		} else if dst_ty == .F32 {
			value = transmute(i64)(f64(f32(oper)))
		} else {
			value = transmute(i64)(f64(oper))
		}
	}
	return
}

fold_bin_op :: proc(
	lhs: i64,
	op: Bin_Op,
	rhs: i64,
	op_ty: bac.Node_Datatype,
) -> (
	value: i64,
) {

	if op_ty == .F32 {
		return float_ops(f32(transmute(f64)lhs), op, f32(transmute(f64)rhs))
	}

	if op_ty == .F64 {
		return float_ops(transmute(f64)lhs, op, transmute(f64)rhs)
	}

	lhs := lhs
	rhs := rhs
	#partial switch op {
	case .Div, .Rem, .Shr, .Shl, .Le ..= .Ge:
		lhs = sext(lhs, op_ty)
	case:
		lhs = uext(lhs, op_ty)
	}

	#partial switch op {
	case .Div, .Rem, .Le ..= .Ge:
		rhs = sext(rhs, op_ty)
	case:
		rhs = uext(rhs, op_ty)
	}

	switch op {
	case .Add:
		value = lhs + rhs
	case .Sub:
		value = lhs - rhs
	case .Mul:
		value = lhs * rhs
	case .Div:
		if rhs == 0 do return 0
		value = lhs / rhs
	case .Rem:
		if rhs == 0 do return 0
		value = lhs % rhs
	case .And:
		value = lhs & rhs
	case .Or:
		value = lhs | rhs
	case .Xor:
		value = lhs ~ rhs
	case .Shl:
		if u64(rhs) >= u64(bac.DT_SIZE[op_ty] * 8) do return 0
		value = sext(lhs << u64(rhs), op_ty)
	case .Shr:
		value = sext(lhs, op_ty) >> min(u64(rhs), u64(bac.DT_SIZE[op_ty] * 8 - 1))
	case .Eq:
		value = i64(lhs == rhs)
	case .Ne:
		value = i64(lhs != rhs)
	case .Le:
		value = i64(lhs <= rhs)
	case .Lt:
		value = i64(lhs < rhs)
	case .Gt:
		value = i64(lhs > rhs)
	case .Ge:
		value = i64(lhs >= rhs)
	case .U_Lt:
		value = i64(u64(lhs) < u64(rhs))
	case .U_Gt:
		value = i64(u64(lhs) > u64(rhs))
	case .U_Le:
		value = i64(u64(lhs) <= u64(rhs))
	case .U_Ge:
		value = i64(u64(lhs) >= u64(rhs))
	case .U_Div:
		// TODO: actually report this, maybe emit a special node
		if rhs == 0 do return 0
		value = i64(u64(lhs) / u64(rhs))
	case .U_Rem:
		if rhs == 0 do return 0
		value = i64(u64(lhs) % u64(rhs))
	case .U_Shr:
		if u64(rhs) >= u64(bac.DT_SIZE[op_ty] * 8) do return 0
		value = i64(u64(lhs) >> u64(rhs))
	case .U_Mul_Hi:
		bits := uint(bac.DT_SIZE[op_ty] * 8)
		mask := max(u64) >> (64 - bits)
		value = i64((u128(u64(lhs) & mask) * u128(u64(rhs) & mask)) >> bits)
	}

	return

	float_ops :: proc(lhs: $T, op: Bin_Op, rhs: T) -> i64 {
		#partial switch op {
		case .Add:
			return transmute(i64)(f64(lhs + rhs))
		case .Sub:
			return transmute(i64)(f64(lhs - rhs))
		case .Mul:
			return transmute(i64)(f64(lhs * rhs))
		case .Div:
			return transmute(i64)(f64(lhs / rhs))
		case .Eq:
			return i64(lhs == rhs)
		case .Ne:
			return i64(lhs != rhs)
		case .Le:
			return i64(lhs <= rhs)
		case .Lt:
			return i64(lhs < rhs)
		case .Gt:
			return i64(lhs > rhs)
		case .Ge:
			return i64(lhs >= rhs)
		case:
			fmt.panicf("invalid f32/f64 binary operation")
		}
	}
}

peep :: proc(
	ctx: bac.Peep_Ctx,
	node: $N/bac.Expanded_Node,
) -> (
	res: Maybe(Node_ID),
) {

	base_state: bac.Base_State

	node := node

	id := bac.get_node_id(ctx, node)
	is_complete := bac.peep_ctx_graph_is_complete(ctx)
	lat := get_lattice(ctx, id)

	if bac.is_cfg(ctx, id) && node.itype not_in DEAD_EXCEPTIONS {
		if node.inps[0] == 0 || lat.dead {
			return 0
		}
	}

	if lat.type == .Int {
		if lat.min == lat.max && node.itype != .CInt {
			return bac.add_c_int(ctx, "scpf", node.dt, lat.min)
		}
	}

	STORES := bit_set[bac.Node_Type]{.Store, .Set, .Copy}

	emilinate_dead_local: if node.itype in STORES {
		base, _ := bac.base_and_offset(ctx, node.inps[2])
		bnode := expand_node(ctx, base)
		if bnode.itype != .Local_Addr do break emilinate_dead_local
		if bac.get_extra(ctx, bnode.inps[0], Local).size == bac.DEAD_LOCAL {
			return node.inps[1]
		}
	}

	kind := node.itype

	#partial switch kind {
	case .Local_Scope:
		if len(node.outs) == 1 &&
		   get_node(ctx, node.outs[0].id).itype == .Local_Scope {
			return node.inps[0]
		}
	case .Add ..= .U_Rem, .Neg, .Not:
		min_width := ctx.smallest_type
		if bac.operation_datatype(ctx, node) >= min_width ||
		   node.dt in bac.VECTOR_DTS {
			break
		}

		signed :=
			kind in bit_set[bac.Node_Type]{.Le, .Lt, .Gt, .Ge, .Div, .Rem, .Shr}
		ext: bac.Un_Op = signed ? .Conv : .U_Conv
		inps: [2]bac.Node_ID
		for inp, i in node.inps {
			inps[i] = inp
			inp_dt := get_node(ctx, inp).dt
			if .Mem < inp_dt && inp_dt < min_width {
				inp_ext := ext
				if .Shl <= kind && kind <= .U_Shr && i == 1 do inp_ext = .U_Conv
				inps[i] = bac.add_un_op(ctx, "iext", inp_ext, min_width, inp)
				bac.worklist_add(ctx, ctx.worklist, inps[i])
			}
		}

		comparison := .Eq <= kind && kind <= .U_Ge
		dt := comparison ? node.dt : min_width
		wide := bac.add_raw(ctx, "iwide", node.rtype, dt, inps[:len(node.inps)])
		bac.worklist_add(ctx, ctx.worklist, wide)
		if comparison do return wide

		// Consumers must still observe overflow at the original width, including stores.
		return bac.add_un_op(ctx, "inar", .U_Conv, node.dt, wide)
	case .Ctz:
		min_width := ctx.min_ctz_type
		if min_width == .Void do min_width = ctx.smallest_type

		if node.dt < min_width {
			bctzg := bac.add_c_int(
				ctx,
				"bctzg",
				min_width,
				1 << uint(bac.DT_SIZE[node.dt] * 8),
			)
			ext := bac.add_bin_op(ctx, "bctzo", .Or, min_width, node.inps[0], bctzg)
			bac.worklist_add(ctx, ctx.worklist, ext)
			res := bac.add_un_op(ctx, "bctz", .Ctz, min_width, ext)
			bac.worklist_add(ctx, ctx.worklist, res)
			return bac.add_un_op(ctx, "bctzn", .U_Conv, node.dt, res)
		}
	case .Popcnt:
		min_width := ctx.min_popcnt_type
		if min_width == .Void do min_width = ctx.smallest_type

		if get_node(ctx, node.inps[0]).dt < min_width {
			ext := bac.add_un_op(ctx, "bpcx", .U_Conv, min_width, node.inps[0])
			bac.worklist_add(ctx, ctx.worklist, ext)
			// users get to widen the popcnt before the target lowers it
			for out in node.outs do bac.worklist_add(ctx, ctx.worklist, out.id)
			res := bac.add_un_op(ctx, "bpc", .Popcnt, node.dt, ext)
			bac.worklist_add(ctx, ctx.worklist, res)
			return res
		}
	case .Conv, .U_Conv:
		if node.dt not_in bac.INT_DTS do break
		inp := expand_node(ctx, node.inps[0])

		if inp.itype == .Popcnt {
			zext := expand_node(ctx, inp.inps[0])
			if node.dt <= inp.dt || zext.itype != .U_Conv do break
			if get_node(ctx, zext.inps[0]).dt >= node.dt do break

			wide := bac.add_un_op(ctx, "bcfx", .U_Conv, node.dt, zext.inps[0])
			bac.worklist_add(ctx, ctx.worklist, wide)
			res := bac.add_un_op(ctx, "bcfp", .Popcnt, node.dt, wide)
			bac.worklist_add(ctx, ctx.worklist, res)
			return res
		}

		if (inp.itype != .Conv && inp.itype != .U_Conv) ||
		   inp.dt not_in bac.INT_DTS {
			break
		}

		// an extension narrowed back to its source width is the source
		src := get_node(ctx, inp.inps[0])
		if src.dt == node.dt && node.dt < inp.dt do return inp.inps[0]

		cnt := expand_node(ctx, inp.inps[0])
		if cnt.itype != .Ctz do break

		if cnt.dt == node.dt do return inp.inps[0]
		return bac.add_un_op(ctx, "bcfc", .U_Conv, node.dt, inp.inps[0])
	case .U_Mul_Hi:
		if node.dt == .I64 || ctx.smallest_type == .Void do break

		wide := max(node.dt + bac.Node_Datatype(1), ctx.smallest_type)
		assert(wide in bac.INT_DTS)

		lhs := bac.add_un_op(ctx, "umhl", .U_Conv, wide, node.inps[0])
		bac.worklist_add(ctx, ctx.worklist, lhs)
		rhs := bac.add_un_op(ctx, "umhr", .U_Conv, wide, node.inps[1])
		bac.worklist_add(ctx, ctx.worklist, rhs)
		prod := bac.add_bin_op(ctx, "umhm", .Mul, wide, lhs, rhs)
		bac.worklist_add(ctx, ctx.worklist, prod)
		bits := bac.add_c_int(ctx, "umhb", wide, i64(bac.DT_SIZE[node.dt] * 8))
		high := bac.add_bin_op(ctx, "umhs", .U_Shr, wide, prod, bits)
		bac.worklist_add(ctx, ctx.worklist, high)
		return bac.add_un_op(ctx, "umhn", .U_Conv, node.dt, high)
	}

	#partial match: switch node.itype {
	case .End:
		zcnt := 0
		for inp in node.inps[1:] {
			zcnt += int(inp == 0)
		}

		if zcnt > len(node.inps) {
			// TODO: untested teritory
			#reverse for inp, i in node.inps[1:] {
				if inp == 0 {
					ordered_remove(ctx, &node, i + 1)
				}
			}
		}
	case .Split_Mem:
		if len(node.outs) == 1 {
			return node.inps[0]
		}
	case .Mem:
		inp := expand_node(ctx, node.inps[0])

		if inp.itype == .Mem {
			return node.inps[0]
		}

		if inp.itype == .Split_Mem {
			if len(inp.outs) == 1 {
				return inp.inps[0]
			}

			#reverse for out in node.outs {
				onode := expand_node(ctx, out.id)
				// NOTE: an untouched thread adds nothing to a merge, but the last input
				// still carries the memory from before the split
				if onode.itype == .Merge_Mem && len(onode.inps) > 1 {
					ordered_remove(ctx, &onode, out.idx)
					bac.worklist_add(ctx, ctx.worklist, out.id)
				}
			}

			if len(inp.outs) == 1 && node.output_count == 0 {
				for out in inp.outs {
					if out.id != id {
						bac.worklist_add(ctx, ctx.worklist, out.id)
					}
				}
			}
		}
	case .Merge_Mem:
		for inp in node.inps {
			inode := get_node(ctx, inp)
			if inode.itype == .Merge_Mem {
				for oinp in node.inps {
					if inp == oinp do continue
					bac.connect(ctx, inp, oinp)
				}
				bac.worklist_add(ctx, ctx.worklist, inp)
				return inp
			}
		}

		if len(node.inps) == 1 {
			return node.inps[0]
		}
	case .Local_Addr:
		if !is_complete do break match

		slot := expand_node(ctx, node.inps[0])
		// NOTE: a declared variable has to stay in its slot for the debugger
		if !bac.local_can_optimize(ctx, len(slot.inps)) do break match

		root := expand_node(ctx, slot.inps[0])
		mark_dead: {
			if root.itype != .Mem do break mark_dead

			slot_local := bac.get_extra(ctx, slot, Local)
			if slot_local.size == bac.DEAD_LOCAL do break match

			iter: bac.Offset_Iter
			iter.curr = id
			failed := false
			for user in bac.offset_iter_next(ctx, &iter) {
				unode := expand_node(ctx, user.id)
				if unode.itype in STORES && user.idx == 2 {
					continue
				}

				if get_node(ctx, user.id).itype == .Add {
					bac.peep_ctx_add_trigger(ctx, bac.get_inputs(ctx, user.id)[1], id)
				}

				bac.peep_ctx_add_trigger(ctx, user.id, id)
				failed = true
			}

			if failed do break mark_dead

			slot_local.size = bac.DEAD_LOCAL

			iter = {}
			iter.curr = id
			for user in bac.offset_iter_next(ctx, &iter) {
				bac.worklist_add(ctx, ctx.worklist, user.id)
			}

			break match
		}

		forward: {
			if root.itype != .Mem do break forward

			forward_candidate: Node_ID
			rev_forward_candidate: Node_ID
			op_count := 0
			forward_offset, rev_offset: int

			Write :: struct {
				id:         Node_ID,
				start, end: int,
			}
			writes: [dynamic; 16]Write
			loads: [dynamic; 16]Node_ID
			too_many_writes := false

			iter: bac.Offset_Iter
			iter.curr = id
			for user in bac.offset_iter_next(ctx, &iter) {
				unode := expand_node(ctx, user.id)
				op_count += 1

				if unode.itype in STORES && user.idx == 2 {
					size, _ := bac.mem_op_size(ctx, user.id)
					write := Write{user.id, iter.offset, iter.offset + size}
					too_many_writes ||= append(&writes, write) == 0
				}

				if unode.itype == .Copy &&
				   user.idx == 2 &&
				   rev_forward_candidate == 0 {
					rev_forward_candidate = user.id
					rev_offset = iter.offset
					continue
				}

				if unode.itype in STORES && user.idx == 2 {
					continue
				}

				if unode.itype == .Copy && user.idx == 3 && forward_candidate == 0 {
					forward_candidate = user.id
					forward_offset = iter.offset
					continue
				}

				if unode.itype == .Load && append(&loads, user.id) == 1 {
					continue
				}

				bac.peep_ctx_add_trigger(ctx, user.id, id)
				break forward
			}

			for load_base in loads {
				if (((load_base != rev_forward_candidate) && forward_candidate == 0) ||
					   (forward_candidate != 0 &&
							   bac.get_inputs(ctx, load_base)[1] !=
								   bac.get_inputs(ctx, forward_candidate)[1])) {
					// NOTE: the memory between the copy and the load can fold away later,
					// which makes the load read the copy directly
					bac.peep_ctx_add_trigger(ctx, load_base, id)
					break forward
				}
			}

			if forward_candidate != 0 {
				fnode := expand_node(ctx, forward_candidate)

				// NOTE: the slot is replaced by the copy destination, so a write into
				// the slot outside of the copied window would clobber whatever lives
				// past the (possibly smaller) destination
				copy_size := bac.get_extra(ctx, fnode.inps[4], CInt)
				if copy_size == nil {
					// NOTE: the size can still fold into a constant
					bac.peep_ctx_add_trigger(ctx, fnode.inps[4], id)
				}
				if forward_offset != 0 || copy_size == nil || too_many_writes do break forward
				window := int(copy_size.value)
				for w in writes {
					if w.start < 0 || (w.start < window && w.end > window) do break forward
				}

				bse, _ := bac.base_and_offset(ctx, fnode.inps[2])
				subs := get_node(ctx, bse)

				VALID :: bit_set[bac.Node_Type]{.Local_Addr, .Param, .Global_Addr}
				if subs.itype not_in VALID {
					// NOTE: the base can still resolve, e.g. once an offset becomes constant
					bac.peep_ctx_add_trigger(ctx, bse, id)
					break forward
				}

				cursor := fnode.inps[1]
				later := forward_candidate
				op_count -= 1
				for op_count > 0 {
					cnode := expand_node(ctx, cursor)
					if cnode.itype not_in STORES {
						bac.peep_ctx_add_trigger(ctx, cursor, id)
						break forward
					}
					base, _ := bac.base_and_offset(ctx, cnode.inps[2])
					if base != id && !bac.is_noalias(ctx, cursor, forward_candidate) {
						bac.peep_ctx_add_trigger(ctx, cursor, id)
						break forward
					}

					// NOTE: the writes move to the destination, so anything that reads
					// the memory in between would observe them before the copy
					for out in cnode.outs {
						if out.id == later do continue
						if get_node(ctx, out.id).itype == .Load &&
						   bac.is_noalias(ctx, out.id, forward_candidate) {
							continue
						}
						bac.peep_ctx_add_trigger(ctx, out.id, id)
						break forward
					}

					later = cursor
					cursor = cnode.inps[1]
					op_count -= int(base == id)
				}

				// NOTE: the forwarded copy is the only reader of the slot, so writes
				// past its window are dead
				for w in writes {
					if w.start >= window {
						bac.peep_subsume(ctx, bac.get_inputs(ctx, w.id)[1], w.id)
					}
				}

				return fnode.inps[2]
			}

			fnode := expand_node(ctx, rev_forward_candidate)
			if op_count == 2 && rev_offset == 0 {
				return fnode.inps[3]
			}
		}

	case .Loop:
		bedge := expand_node(ctx, node.inps[1])

		dead_by_latch := false
		if bedge.itype == .If {
			cond_const := bac.get_extra(ctx, bedge.inps[1], CInt)
			if cond_const != nil {
				out_ctrl_cnt := 0
				for out in bac.get_outputs(ctx, bedge.inps[0]) {
					out_ctrl_cnt += int(bac.is_cfg(ctx, out.id))
				}

				we_are_alive := len(bedge.outs) == 1 && out_ctrl_cnt == 1
				for out in bedge.outs {
					if out.id != id {
						we_are_alive =
							(get_node(ctx, out.id).itype == .Else) ~ (cond_const.value == 0)
					}
				}

				if !we_are_alive {
					dead_by_latch = true
				} else {
					bac.set_input(ctx, id, 1, bedge.inps[0])
					break
				}
			} else {
				bac.peep_ctx_add_trigger(ctx, bedge.inps[1], id)
			}
		}

		if node.inps[0] == 0 || node.inps[1] == 0 || dead_by_latch {
			retry: for {
				#reverse for out in node.outs {
					onode := expand_node(ctx, out.id)
					if onode.itype == .Phi {
						prev := node.output_count
						bac.peep_subsume(ctx, onode.inps[1], out.id)
						if node.rtype == bac.DEAD_NODE_KIND do break
						// NOTE: this might happen if the phys are entangled
						if node.output_count != prev - 1 {
							node = expand_node(ctx, id)
							continue retry
						}
					}
				}

				break
			}
			return node.inps[0]
		}
	case .Region:
		// NOTE: regions are not interned, so an in-place edit must be reported
		// (returning the node itself) for its users and triggers to be requeued
		edited := false
		if !ODIN_DISABLE_ASSERT {
			for o in node.outs {
				n := get_node(ctx, o.id)
				if n.itype == .Phi {
					fmt.assertf(n.input_count == node.input_count + 1, "%v %v", n, node)
				}
			}
		}

		#reverse for inp, i in node.inps {
			if inp != 0 do continue
			ordered_remove(ctx, &node, i)
			edited = true
			// NOTE: dropping an input of a dead cycle can delete this region
			if get_node(ctx, id).rtype == bac.DEAD_NODE_KIND do return

			// NOTE: trimming a phi can delete or merge its siblings (phi cycles),
			// which reorders the outputs, so rescan after each trim
			trim: for {
				for out in bac.get_outputs(ctx, id) {
					onode := expand_node(ctx, out.id)
					if onode.itype != .Phi || len(onode.inps) == len(node.inps) + 1 do continue
					ordered_remove(ctx, &onode, i + 1)
					bac.worklist_add(ctx, ctx.worklist, out.id)
					if get_node(ctx, id).rtype == bac.DEAD_NODE_KIND do return
					continue trim
				}
				break
			}
		}

		cursor := 0
		collapse: for {
			d := diamond_next(ctx, id, id, &cursor) or_break
			// NOTE: a dead If is about to take its heads with it, which requeues
			// this region; collapsing it now would leave its nil control here
			if bac.get_inputs(ctx, d.if_)[0] == 0 do break
			node = expand_node(ctx, id)

			for out in node.outs {
				onode := expand_node(ctx, out.id)
				if onode.itype == .Phi &&
				   onode.inps[1 + d.then_idx] != onode.inps[1 + d.else_idx] {
					// Phis that do not select (memory) only converge through
					// their inputs being replaced, which does not peep the phi.
					bac.peep_ctx_add_trigger(ctx, onode.inps[1 + d.then_idx], id)
					bac.peep_ctx_add_trigger(ctx, onode.inps[1 + d.else_idx], id)
					continue collapse
				}
			}

			// The kept slot must hold the If control before the heads die,
			// otherwise the control chain above the If can be killed with them.
			lo, hi := min(d.then_idx, d.else_idx), max(d.then_idx, d.else_idx)
			bac.set_input(ctx, id, lo, bac.get_inputs(ctx, d.if_)[0])

			node = expand_node(ctx, id)
			ordered_remove(ctx, &node, hi)
			edited = true
			for out in node.outs {
				onode := expand_node(ctx, out.id)
				if onode.itype == .Phi {
					ordered_remove(ctx, &onode, hi + 1)
					bac.worklist_add(ctx, ctx.worklist, out.id)
				}
			}

			node = expand_node(ctx, id)
			cursor = 0
		}

		if len(node.inps) == 0 {
			return 0
		}

		elim: if len(node.inps) == 1 {
			#reverse for out in node.outs {
				if get_node(ctx, out.id).rtype == bac.DEAD_NODE_KIND do continue
				onode := expand_node(ctx, out.id)
				if onode.itype == .Phi {
					bac.peep_subsume(ctx, onode.inps[1], out.id)
				}
			}

			return node.inps[0]
		}

		for {
			node = expand_node(ctx, id)

			changed := false

			// TODO: remove this redundant clone
			merge: #reverse for inp, i in slice.clone(node.inps) {
				inode := expand_node(ctx, inp)
				if inode.itype != .Region do continue

				for out in inode.outs {
					onode := expand_node(ctx, out.id)
					if onode.itype == .Region do continue

					if onode.itype != .Phi {
						bac.peep_ctx_add_trigger(ctx, out.id, id)
						continue merge
					}
					if len(onode.outs) != 1 {
						// NOTE: an unused phi is waiting to be deleted, which must retry this merge
						bac.peep_ctx_add_trigger(ctx, out.id, id)
						for o in onode.outs {
							if o.id != id {
								bac.peep_ctx_add_trigger(ctx, o.id, id)
							}
						}
						continue merge
					}
					if bac.get_inputs(ctx, onode.outs[0].id)[0] != id {
						bac.peep_ctx_add_trigger(ctx, onode.outs[0].id, id)
						continue merge
					}
				}

				for iinp in inode.inps[1:] {
					bac.connect(ctx, id, iinp)
				}

				for out in node.outs {
					onode := expand_node(ctx, out.id)
					if onode.itype != .Phi do continue

					val := onode.inps[1 + i]
					to_merge := expand_node(ctx, val)
					if to_merge.itype == .Phi && to_merge.inps[0] == inp {
						for iinp in to_merge.inps[2:] {
							bac.connect(ctx, out.id, iinp)
						}

						bac.set_input(ctx, out.id, 1 + i, to_merge.inps[1])
					} else {
						for _ in inode.inps[1:] {
							bac.connect(ctx, out.id, val)
						}
					}

					bac.worklist_add(ctx, ctx.worklist, out.id)
				}

				bac.set_input(ctx, id, i, inode.inps[0])

				node = expand_node(ctx, id)
				changed = true
				edited = true
			}

			if !changed do break
		}

		if !ODIN_DISABLE_ASSERT {
			for o in node.outs {
				n := get_node(ctx, o.id)
				if n.itype == .Phi {
					fmt.assertf(n.input_count == node.input_count + 1, "%v %v", n, node)
				}
			}
		}

		if edited {
			bac.get_extra(ctx, node, bac.Region).cached_idon = 0
			return id
		}
	case .Phi:
		if node.inps[0] == 0 && 2 < len(node.inps) {
			ordered_remove(ctx, &node, 2)
			if node.rtype == bac.DEAD_NODE_KIND do break match
		}

		elimn: if len(node.inps) == 2 {
			return node.inps[1]
		}

		if 2 < len(node.inps) && node.inps[2] == id {
			return node.inps[1]
		}

		if len(node.inps) == 3 && node.inps[1] == node.inps[2] {
			return node.inps[1]
		}

		if node.dt in ctx.select_types {
			changed := false
			cursor := 0
			for d in diamond_next(ctx, node.inps[0], id, &cursor) {
				then_val := node.inps[1 + d.then_idx]
				else_val := node.inps[1 + d.else_idx]
				if then_val == else_val do continue

				budget := 64
				if !can_speculate_select_value(ctx, id, then_val, &budget) ||
				   !can_speculate_select_value(ctx, id, else_val, &budget) {

					budget = 64
					can_speculate_select_value(
						ctx,
						id,
						then_val,
						&budget,
						collect_triggers = true,
					)
					can_speculate_select_value(
						ctx,
						id,
						else_val,
						&budget,
						collect_triggers = true,
					)

					continue
				}

				sel := bac.add_select(
					ctx,
					"phisel",
					node.dt,
					then_val,
					else_val,
					bac.get_inputs(ctx, d.if_)[1],
				)
				bac.worklist_add(ctx, ctx.worklist, sel)
				bac.set_input(ctx, id, 1 + d.then_idx, sel)
				bac.set_input(ctx, id, 1 + d.else_idx, sel)
				changed = true
			}

			// The region collapses the diamond once every phi agrees on both slots.
			if changed {
				bac.worklist_add(ctx, ctx.worklist, node.inps[0])
				bac.worklist_add(ctx, ctx.worklist, id)
				return id
			}
		}
	case .Select:
		if node.inps[0] == node.inps[1] do return node.inps[0]
		if cond := bac.get_extra(ctx, node.inps[2], CInt); cond != nil {
			return node.inps[int(cond.value == 0)]
		}
	case .If:
		if len(node.outs) < 2 {
			break
		}

		if bac.get_extra(ctx, node.inps[1], CInt) != nil {
			break
		}

		for cursor, prev_cursor, fuel := node.inps[0], id, 5;
		    cursor != 0 && fuel > 0;
		    cursor, prev_cursor = bac.get_idom(ctx, cursor), cursor {
			fuel -= 1

			// NOTE: collapsing any node of the walked chain can bring a dominating If
			// within the fuel or past a Region, the condition trigger alone misses that
			bac.peep_ctx_add_trigger(ctx, cursor, id)

			pcnode := expand_node(ctx, prev_cursor)
			cnode := expand_node(ctx, cursor)
			if cnode.itype == .If && pcnode.itype != .Region {
				if cnode.inps[1] == node.inps[1] {
					bac.set_input(
						ctx,
						id,
						1,
						bac.add_c_int(ctx, "shfld", .I8, i64(pcnode.itype != .Else)),
					)
					return id
				}

				bac.peep_ctx_add_trigger(ctx, cnode.inps[1], id)
			}
		}
	case .Then, .Else:
		if_ := expand_node(ctx, node.inps[0])
		if if_.itype != .If do break
		cond_const := bac.get_extra(ctx, if_.inps[1], CInt)
		if cond_const != nil {
			if (cond_const.value == 0) ~ (node.itype == .Else) {
				return 0
			} else {
				return if_.inps[0]
			}
		} else {
			bac.peep_ctx_add_trigger(ctx, if_.inps[1], id)
		}
	case .Neg ..= .U_Conv, .Popcnt:
		op := Un_Op(node.itype)
		oper := expand_node(ctx.prc, node.inps[0])
		coper := bac.get_extra(ctx.prc, oper, CInt)

		if op == .Conv || op == .U_Conv {
			if oper.dt == node.dt do return node.inps[0]
			if oper.dt in bac.INT_DTS &&
			   node.dt in bac.FLOAT_DTS &&
			   bac.DT_SIZE[oper.dt] < 8 {
				wide := bac.add_un_op(ctx, "iwd", op, .I64, node.inps[0])
				res := bac.add_un_op(ctx, "cnv", op, node.dt, wide)
				bac.worklist_add(ctx, ctx.worklist, wide)
				bac.worklist_add(ctx, ctx.worklist, res)
				return res
			}
		}

		if op == .Cast {
			if oper.dt == node.dt do return node.inps[0]
			assert(oper.dt not_in bac.INT_DTS || node.dt not_in bac.INT_DTS)
		}

		if coper != nil {
			value := fold_un_op(op, coper.value, node.dt, oper.dt)
			return bac.add_c_int(ctx.prc, "fld", node.dt, value)
		}
	case .Add ..= .U_Mul_Hi:
		lhs := expand_node(ctx.prc, node.inps[0])
		rhs := expand_node(ctx.prc, node.inps[1])

		clhs := bac.get_extra(ctx.prc, lhs, CInt)
		crhs := bac.get_extra(ctx.prc, rhs, CInt)
		op := Bin_Op(node.itype)
		op_ty := bac.operation_datatype(ctx.prc, node)
		is_integer := op_ty in bac.INT_DTS

		if clhs != nil && crhs != nil {
			value := fold_bin_op(clhs.value, op, crhs.value, op_ty)
			return bac.add_c_int(ctx.prc, "fld", node.dt, value)
		}

		if is_integer && crhs != nil {
			if .Shl <= op &&
			   op <= .U_Shr &&
			   u64(crhs.value) >= u64(bac.DT_SIZE[op_ty] * 8) {
				if op != .Shr do return bac.add_c_int(ctx, "shz", node.dt, 0)
				return bac.add_bin_op(
					ctx,
					"shs",
					.Shr,
					node.dt,
					node.inps[0],
					bac.add_c_int(ctx, "shc", rhs.dt, i64(bac.DT_SIZE[op_ty] * 8 - 1)),
				)
			}

			ZERO_IS_NEUTRAL := bit_set[Bin_Op] {
				.Add,
				.Sub,
				.Or,
				.Shr,
				.U_Shr,
				.Shl,
				.Xor,
			}
			if op in ZERO_IS_NEUTRAL && crhs.value == 0 {
				return node.inps[0]
			}

			ONE_IS_NEUTRAL := bit_set[Bin_Op]{.Mul, .Div}
			if op in ONE_IS_NEUTRAL && crhs.value == 1 {
				return node.inps[0]
			}

			if op == .U_Mul_Hi && (crhs.value == 0 || crhs.value == 1) {
				return bac.add_c_int(ctx, "umhz", node.dt, 0)
			}

			keeps_bool :=
				(op == .Ne && crhs.value == 0) ||
				(op == .Eq && crhs.value == 1) ||
				(op == .And && crhs.value & 1 == 1)
			// NOTE: anything but an integer comparison is better tested against zero
			// as is, and float comparisons do not invert because of NaN
			invertible :=
				.Eq <= lhs.itype &&
				lhs.itype <= .U_Ge &&
				bac.operation_datatype(ctx, lhs) in bac.INT_DTS
			flips_bool :=
				invertible &&
				((op == .Eq && crhs.value == 0) || (op == .Ne && crhs.value == 1))
			if (keeps_bool || flips_bool) &&
			   node.dt not_in bac.VECTOR_DTS &&
			   is_zero_or_one(ctx, node.inps[0], id) {
				value := node.inps[0]
				if flips_bool {
					@(static, rodata)
					INVERTED := #partial [Bin_Op]Bin_Op {
						.Eq   = .Ne,
						.Ne   = .Eq,
						.Lt   = .Ge,
						.Ge   = .Lt,
						.Le   = .Gt,
						.Gt   = .Le,
						.U_Lt = .U_Ge,
						.U_Ge = .U_Lt,
						.U_Le = .U_Gt,
						.U_Gt = .U_Le,
					}

					value = bac.add_bin_op(
						ctx,
						"binv",
						INVERTED[Bin_Op(lhs.itype)],
						lhs.dt,
						lhs.inps[0],
						lhs.inps[1],
					)
					bac.worklist_add(ctx, ctx.worklist, value)
				}
				if get_node(ctx, value).dt == node.dt do return value
				wide := bac.add_un_op(ctx, "bwid", .U_Conv, node.dt, value)
				bac.worklist_add(ctx, ctx.worklist, wide)
				return wide
			}

			// NOTE: Mul is kept, the targets fold it into scaled addressing
			BY_POWER_OF_TWO :: bit_set[Bin_Op]{.Div, .U_Div, .Rem, .U_Rem}
			if op in BY_POWER_OF_TWO && node.dt not_in bac.VECTOR_DTS {
				res, ok := fold_by_power_of_two(
					ctx,
					node.inps[0],
					node.dt,
					op,
					op_ty,
					crhs.value,
				)
				if ok {
					bac.worklist_add(ctx, ctx.worklist, res)
					return res
				}
			}
		}

		// NOTE: vector lanes compare per lane, the scalar result would be wrong
		if is_integer && lhs.node == rhs.node && node.dt not_in bac.VECTOR_DTS {
			SYMETRI_IS_ZERO := bit_set[Bin_Op] {
				.Sub,
				.Xor,
				.Ne,
				.Lt,
				.Gt,
				.U_Lt,
				.U_Gt,
			}
			if op in SYMETRI_IS_ZERO {
				return bac.add_c_int(ctx.prc, "sim0", .I64, 0)
			}

			SYMETRI_IS_ONE := bit_set[Bin_Op]{.Eq, .Le, .Ge, .U_Le, .U_Ge}
			if op in SYMETRI_IS_ONE {
				return bac.add_c_int(ctx.prc, "sim1", .I64, 1)
			}
		}

		ASOCIATIVE := bit_set[Bin_Op]{.Add, .Mul, .And, .Or, .Xor, .And}

		if is_integer &&
		   Bin_Op(lhs.itype) == op &&
		   op in ASOCIATIVE &&
		   crhs != nil {
			clhs_lhs := bac.get_extra(ctx, lhs.inps[0], CInt)
			clhs_rhs := bac.get_extra(ctx, lhs.inps[1], CInt)
			for clhs_rhs != nil && clhs_lhs == nil {
				res := bac.add_bin_op(
					ctx.prc,
					"rsoc",
					bac.Bin_Op(op),
					node.dt,
					lhs.inps[0],
					bac.add_c_int(
						ctx.prc,
						"rfld",
						node.dt,
						fold_bin_op(clhs_rhs.value, op, crhs.value, op_ty),
					),
				)
				bac.worklist_add(ctx, ctx.worklist, res)
				return res
			}

			if clhs_rhs == nil && clhs_lhs == nil {
				bac.peep_ctx_add_trigger(ctx, lhs.inps[1], id)
			}
		}

		COMUTATIVE_OR_SWAPPABLE :: bit_set[Bin_Op] {
			.Add,
			.Mul,
			.U_Mul_Hi,
			.Ne,
			.Eq,
			.Or,
			.And,
			.Xor,
			.Ge,
			.Lt,
			.Gt,
			.Le,
			.U_Ge,
			.U_Lt,
			.U_Gt,
			.U_Le,
		}

		@(static, rodata)
		SWAPPABLE := #partial [Bin_Op]Bin_Op {
			.Ge   = .Le,
			.Lt   = .Gt,
			.Gt   = .Lt,
			.Le   = .Ge,
			.U_Ge = .U_Le,
			.U_Lt = .U_Gt,
			.U_Gt = .U_Lt,
			.U_Le = .U_Ge,
		}

		@(static, rodata)
		COMUTE_PRIORITY_TABLE := #partial [bac.Node_Type]u8 {
			.CInt = 1,
		}

		lhs_priority, rhs_priority: u8
		if int(lhs.itype) < len(COMUTE_PRIORITY_TABLE) {
			lhs_priority = COMUTE_PRIORITY_TABLE[lhs.itype]
		}
		if int(rhs.itype) < len(COMUTE_PRIORITY_TABLE) {
			rhs_priority = COMUTE_PRIORITY_TABLE[rhs.itype]
		}

		if op in COMUTATIVE_OR_SWAPPABLE && lhs_priority > rhs_priority {
			if SWAPPABLE[op] != {} {
				node.rtype = u16(SWAPPABLE[op])
			}

			for inp, i in node.inps {
				bac.add_output(ctx, inp, id, 1 - i)
				bac.remove_output(ctx, inp, {idx = i, id = id})
			}
			node.inps[0], node.inps[1] = node.inps[1], node.inps[0]
			bac.worklist_add(ctx, ctx.worklist, id)
			return id
		}
	case .Load:
		florward_loads: {

			sz := bac.DT_SIZE[node.dt]

			cursor := node.inps[1]
			search: for _ in 0 ..< 8 {
				bac.peep_ctx_add_trigger(ctx, cursor, id)
				cnode := expand_node(ctx, cursor)
				csz := bac.mem_op_size(ctx, cursor) or_break
				bac.peep_ctx_add_trigger(ctx, cnode.inps[2], id)
				if !bac.is_noalias(ctx, cnode.inps[2], node.inps[2], csz, sz) {
					if cnode.itype == .Copy &&
					   get_node(ctx, cnode.inps[2]).itype == .Local_Addr &&
					   bac.get_extra(ctx, bac.get_inputs(ctx, cnode.inps[2])[0], bac.Local).size ==
						   i32(csz) {

						ptr, _ := bac.base_ptr(ctx, node.inps[2], &base_state)
						if ptr == cnode.inps[2] {
							reinstate :: proc(
								ctx: bac.Peep_Ctx,
								root, optr, redirect, id: Node_ID,
								state: ^bac.Base_State,
							) -> (
								n: Node_ID,
								ok: bool,
							) {
								rnode := expand_node(ctx, root)

								if rnode.itype == .Phi {
									bac.peep_ctx_add_trigger(ctx, root, id)
									return
								}
								if root == optr do return redirect, true

								nodes: [dynamic; 2]Node_ID
								assert(len(rnode.inps) <= 2)
								for inp in rnode.inps {
									ptr, _ := bac.base_ptr(ctx, inp, state)
									vl: Node_ID
									if ptr == optr {
										vl = reinstate(
											ctx,
											inp,
											optr,
											redirect,
											id,
											state,
										) or_return
									} else {
										vl = inp
									}
									append(&nodes, vl)
								}

								assert(rnode.lane == .I8)
								assert(ctx.node_extra_sizes[rnode.rtype] == 0)

								res := bac.add_raw(
									ctx,
									rnode.name,
									rnode.rtype,
									rnode.dt,
									nodes[:],
								)
								bac.worklist_add(ctx, ctx.worklist, res)
								for inp in nodes do bac.worklist_add(ctx, ctx.worklist, inp)
								return res, true
							}

							ptr := reinstate(
								ctx,
								node.inps[2],
								ptr,
								cnode.inps[3],
								id,
								&base_state,
							) or_break search

							ld := bac.add_load(
								ctx,
								"frwld",
								node.dt,
								node.inps[0],
								cnode.inps[1],
								ptr,
							)
							bac.worklist_add(ctx, ctx.worklist, ld)
							bac.worklist_add(ctx, ctx.worklist, cnode.inps[1])
							bac.worklist_add(ctx, ctx.worklist, ptr)
							return ld
						}
					}

					break
				}
				cursor = cnode.inps[1]
			}

			fnode := expand_node(ctx, cursor)
			if fnode.itype == .Store &&
			   (fnode.inps[0] == node.inps[0] || node.inps[0] == 0) &&
			   fnode.inps[2] == node.inps[2] &&
			   get_node(ctx, fnode.inps[3]).dt == node.dt {

				return fnode.inps[3]
			} else {
				bac.peep_ctx_add_trigger(ctx, cursor, id)
				if fnode.itype == .Store {
					bac.peep_ctx_add_trigger(ctx, fnode.inps[2], id)
					base, _ := bac.base_and_offset(ctx, fnode.inps[2])
					bnode := expand_node(ctx, base)
					if bnode.itype == .Add {
						bac.peep_ctx_add_trigger(ctx, bnode.inps[1], id)
					}
				}
			}
		}
	case .Store:
		// NOTE: memopt2 forwards poison for memory nothing stored to, such as the
		// padding a struct copy reads; keeping the old contents is as good a value
		if get_node(ctx, node.inps[3]).itype == .Poison do return node.inps[1]

		coalesce_stores: {
			SIZE_LIMIT :: 8
			fuel := SIZE_LIMIT
			imm: i64
			size: int
			common_ctrl := node.inps[0]
			common_base, prev_offset := bac.base_and_offset(ctx, node.inps[2])
			prev_offset += bac.DT_SIZE[get_node(ctx, node.inps[3]).dt]
			cursor := id
			last_valid: Node_ID
			last_valid_imm: i64
			last_valid_size: int
			for fuel > 0 {
				cnode := expand_node(ctx, cursor)
				if cnode.itype != .Store do break
				if size != 0 && len(cnode.outs) != 1 do break
				if cnode.inps[0] != common_ctrl do break
				val := get_node(ctx, cnode.inps[3])
				if val.dt in bac.FLOAT_DTS do break
				val_const := bac.get_extra(ctx, val, CInt)
				if val_const == nil {
					// NOTE: the value can still fold into a constant
					if cursor != id do bac.peep_ctx_add_trigger(ctx, cursor, id)
					break
				}
				base, offset := bac.base_and_offset(ctx, cnode.inps[2])
				if base != common_base do break
				if prev_offset - offset != bac.DT_SIZE[val.dt] do break
				if size + bac.DT_SIZE[val.dt] > SIZE_LIMIT do break

				size += bac.DT_SIZE[val.dt]
				bits := uint(bac.DT_SIZE[val.dt] * 8)
				vmask: i64 = i64(~uint(0) >> (64 - bits))
				imm <<= bits
				imm |= val_const.value & vmask

				prev_offset = offset
				if math.is_power_of_two(size) {
					last_valid = cursor
					last_valid_imm = imm
					last_valid_size = size
				}
				cursor = cnode.inps[1]
				fuel -= 1

			}

			if last_valid != id && last_valid != 0 {
				final := expand_node(ctx, last_valid)
				return bac.add_store(
					ctx,
					"cost",
					final.inps[0],
					final.inps[1],
					final.inps[2],
					bac.add_c_int(
						ctx,
						"cocnst",
						bac.int_for_size(last_valid_size),
						last_valid_imm,
					),
				)
			}
		}

		eliminate: {
			cursor := id
			size := bac.mem_op_size(ctx, id) or_else fmt.panicf("")
			base, off := bac.base_and_offset(ctx, node.inps[2])
			for {
				cnode := expand_node(ctx, cursor)
				cursor = 0
				elimintated := false
				for out in cnode.outs {
					onode := expand_node(ctx, out.id)
					if !onode.is_store ||
					   (onode.itype == .Copy && onode.inps[2] == onode.inps[3]) {
						bac.peep_ctx_add_trigger(ctx, out.id, id)
						break eliminate
					}
				}
				for out in cnode.outs {
					clobbered := true
					defer if clobbered {
						bac.peep_ctx_add_trigger(ctx, out.id, id)
					}

					onode := expand_node(ctx, out.id)
					if onode.itype == .Load do continue

					osize := bac.mem_op_size(ctx, out.id) or_break eliminate
					addr := node.inps[2]
					if onode.itype == .Copy {
						src := onode.inps[3]
						if !bac.is_noalias(ctx, addr, src, size, osize) &&
						   !bac.is_noalias_ptrs_hard(ctx, addr, src, &base_state) {
							bac.peep_ctx_add_trigger(ctx, src, id)
							break eliminate
						}
					}

					dst := onode.inps[2]
					if bac.is_noalias(ctx, addr, dst, size, osize) ||
					   bac.is_noalias_ptrs_hard(ctx, addr, dst, &base_state) {
						clobbered = false
						#partial switch onode.itype {
						case .Store, .Set, .Copy:
							if cursor != 0 || elimintated do break eliminate
							cursor = out.id
						case:
							panic("")
						}
						continue
					}
					obase, ooff := bac.base_and_offset(ctx, onode.inps[2])

					if base == obase && ooff <= off && off + size <= ooff + osize {
						clobbered = false
						elimintated = true
						continue
					}

					for inp in bac.get_inputs(ctx, onode.inps[2]) {
						bac.peep_ctx_add_trigger(ctx, inp, id)
					}

					break eliminate
				}

				// NOTE: the value is dead only once every memory successor overwrote it
				if cursor == 0 do return node.inps[1]
				if elimintated do break eliminate
			}
		}
	case .Set:
		if !is_complete do break

		ctrl := node.inps[0]
		mm := node.inps[1]
		dst := expand_node(ctx, node.inps[2])
		val := expand_node(ctx, node.inps[3])
		val_const := bac.get_extra(ctx, val, CInt)
		sze := expand_node(ctx, node.inps[4])
		sze_const := bac.get_extra(ctx, sze, CInt)

		if sze_const == nil do break

		if len(node.outs) == 1 && dst.itype == .Local_Addr {
			out := expand_node(ctx, node.outs[0].id)
			// NOTE: a copy that reads the zeroed local (a self copy left by
			// forwarding) does not overwrite it with anything else
			if out.itype == .Copy &&
			   out.inps[0] == ctrl &&
			   out.inps[2] == node.inps[2] &&
			   out.inps[4] == node.inps[4] {
				src, _ := bac.base_and_offset(ctx, out.inps[3])
				if src != node.inps[2] do return mm
			}
		}

		eliminate_set: {
			if dst.itype != .Local_Addr do break eliminate_set
			if val_const == nil do break eliminate_set
			if val_const.value != 0 do break eliminate_set

			dst_slot := expand_node(ctx, dst.inps[0])

			Slot :: bit_field u64 {
				size:   int | 30,
				state:  enum uint {
					Uninit,
					Needs_Init,
					Inited,
				}    | 2,
				offset: int | 32,
			}

			Slots :: [dynamic; 16]Slot

			slots: Slots
			dst_size := int(bac.get_extra(ctx, dst_slot, Local).size)
			// NOTE: the slot layout below assumes the whole local is being zeroed
			if sze_const.value != i64(dst_size) do break eliminate_set

			members: [dynamic; 32]Node_ID

			iter: bac.Offset_Iter
			iter.curr = node.inps[2]
			corrupt := false
			scan: for out in bac.offset_iter_next(ctx, &iter) {
				onode := expand_node(ctx, out.id)

				if out.id == id do continue
				if out.idx != 2 do continue

				size, known := bac.mem_op_size(ctx, out.id)
				if !known {
					if onode.itype == .Copy || onode.itype == .Set {
						bac.peep_ctx_add_trigger(ctx, out.id, id)
						break eliminate_set
					}
					continue
				}
				assert(size != 0)

				end := iter.offset + size
				offset := iter.offset

				if size > dst_size || end > dst_size {
					bac.peep_ctx_add_trigger(ctx, out.id, id)
					break match
				}

				AUX :: bit_set[bac.Node_Type]{.Load}

				#reverse for &slot in slots {
					send := slot.offset + slot.size
					if end <= slot.offset || send <= offset {
						continue
					}

					iter_is_inside := slot.offset <= offset && end <= send
					slot_is_inside := offset <= slot.offset && send <= end
					start_matches := offset == slot.offset
					end_matches := send == end

					corrupt |= !iter_is_inside && !slot_is_inside
					corrupt |= !start_matches && !end_matches

					if onode.itype not_in AUX {
						corrupt |= append(&members, out.id) == 0
					}

					if iter_is_inside && slot_is_inside {
					} else if slot_is_inside {
						if start_matches do offset = send
						size -= slot.size
						continue
					} else if iter_is_inside {
						if start_matches do slot.offset = end
						slot.size -= size
						continue
					}

					continue scan
				}

				if onode.itype not_in AUX {
					corrupt |= append(&members, out.id) == 0
				}

				slot := Slot {
					offset = offset,
					size   = size,
				}
				corrupt |= append(&slots, slot) == 0
			}

			if corrupt {
				for m in members {
					bac.peep_ctx_add_trigger(ctx, m, id)
				}
				break match
			}

			blocker: Node_ID
			cursor := id
			traverse: for {
				cnode := expand_node(ctx, cursor)

				cursor = 0
				offset: int

				for out in cnode.outs {
					onode := expand_node(ctx, out.id)

					ALLOWED := bit_set[bac.Node_Type]{.Store, .Load, .Set, .Copy}

					blocker = out.id

					if onode.itype not_in ALLOWED do break traverse
					if onode.itype == .Copy &&
					   !bac.is_noalias_ptrs_hard(ctx, node.inps[2], onode.inps[3], &base_state) {
						break traverse
					}

					base, off := bac.base_and_offset(ctx, onode.inps[2])
					if base != node.inps[2] {
						if bac.is_noalias_ptrs_hard(ctx, base, node.inps[2]) {
							#partial switch onode.itype {
							case .Store, .Set, .Copy:
								if cursor != 0 do break traverse
								cursor = out.id
								offset = min(int)
							}
							continue
						}
						break traverse
					}

					#partial switch onode.itype {
					case .Store, .Set, .Copy:
						if cursor != 0 do break traverse
						cursor = out.id
						offset = off
					case .Load:
						for &slot in slots {
							if slot.offset >= off &&
							   off + bac.DT_SIZE[onode.dt] >= slot.offset + slot.size {
								if slot.state == .Uninit {
									slot.state = .Needs_Init
								}
							}
						}
					case:
						fmt.panicf("%v", onode.itype)
					}

					blocker = 0
				}

				if cursor == 0 do break
				size, known := bac.mem_op_size(ctx, cursor)
				if !known {
					bac.peep_ctx_add_trigger(ctx, cursor, id)
					break eliminate_set
				}
				end := offset + size
				for &slot in slots {
					send := slot.offset + slot.size
					if offset <= slot.offset && send <= end {
						if slot.state == .Uninit {
							slot.state = .Inited
						}
					}
				}
			}

			sort.quick_sort(slots[:])

			align_of :: proc(offset: int) -> int {
				if offset == 0 do return MAX_STORE_UNIT
				return 1 << uint(intrinsics.count_trailing_zeros(offset))
			}

			MAX_STORE_UNIT :: 16

			align := min(align_of(dst_size), MAX_STORE_UNIT)
			assert(align != 0)

			offset := dst_size
			prev_len := len(slots)
			for i in 0 ..= prev_len {
				slot := i == prev_len ? Slot{} : slots[prev_len - i - 1]

				fmt.assertf(offset >= slot.offset, "%v, %v, %#v", offset, slot, slots)
				rev_offset := slot.offset + slot.size
				inserts := 0
				for rev_offset < offset {
					gap := offset - rev_offset
					current_align := min(align, align_of(rev_offset))
					assert(current_align != 0)
					// NOTE: the gap ends at the next slot, which need not be aligned
					fit := 1 << uint(63 - intrinsics.count_leading_zeros(gap))
					fill := Slot {
						size   = min(current_align, fit),
						offset = rev_offset,
					}
					assert(math.is_power_of_two(fill.size))
					rev_offset += fill.size
					if len(slots) >= cap(slots) {
						break match
					}
					inject_at(&slots, prev_len - i + inserts, fill)
					inserts += 1
				}
				offset = slot.offset
			}

			keep := 0
			for slot in slots {
				if slot.state != .Inited {
					slots[keep] = slot
					keep += 1
				}
			}
			resize(&slots, keep)

			if len(slots) > 0 {
				keep = 0
				for &slot in slots[1:] {
					curr := &slots[keep]

					if slot.offset == curr.offset + curr.size &&
					   math.is_power_of_two(curr.size + slot.size) {
						curr.size += slot.size
					} else {
						keep += 1
						slots[keep] = slot
					}
				}
				resize(&slots, keep + 1)

				for i in 0 ..< len(slots) {
					for {
						curr := &slots[i]
						if curr.size <= MAX_STORE_UNIT do break
						new_slot := Slot {
							size   = curr.size - MAX_STORE_UNIT,
							state  = .Needs_Init,
							offset = curr.offset + MAX_STORE_UNIT,
						}
						//fmt.assertf(
						//	math.is_power_of_two(new_slot.size),
						//	"%v",
						//	new_slot,
						//)
						curr.size = MAX_STORE_UNIT
						if !inject_at(&slots, i, new_slot) {
							break match
						}
					}
				}

				for i := 0; i < len(slots); i += 1 {
					slot := &slots[i]
					for !math.is_power_of_two(slot.size) {
						chip := min(align_of(slot.offset), slot.size)
						inject_at(
							&slots,
							i + 1,
							Slot{offset = slot.offset + chip, size = slot.size - chip},
						)
						slot.size = chip
					}
				}
			}

			if len(slots) >= 5 {
				bac.peep_ctx_add_trigger(ctx, blocker, id)
				break match
			}

			mem_thread := mm
			for slot in slots {
				fmt.assertf(
					math.is_power_of_two(slot.size),
					"%v %#v",
					slot.size,
					slots,
				)
				idx := intrinsics.count_trailing_zeros(slot.size)
				table := [?]bac.Node_Datatype{.I8, .I16, .I32, .I64, .V128}
				dt := table[idx]
				vl := bac.add_c_int(ctx, "zrsp", dt, 0)
				off := bac.add_c_int(ctx, "zroffv", .I64, i64(slot.offset))
				dst := bac.add_bin_op(ctx, "zroff", .Add, .I64, node.inps[2], off)
				bac.worklist_add(ctx, ctx.worklist, dst)
				mem_thread = bac.add_store(ctx, "zrst", ctrl, mem_thread, dst, vl)
				bac.worklist_add(ctx, ctx.worklist, mem_thread)
			}

			return mem_thread
		}

		turn_to_stores: {
			if sze_const.value > 8 do break turn_to_stores
			if !math.is_power_of_two(int(sze_const.value)) do break turn_to_stores
			if val_const == nil do break turn_to_stores

			load_dt := bac.Node_Datatype(
				i64(bac.Node_Datatype.I8) +
				intrinsics.count_trailing_zeros(sze_const.value),
			)

			cnst :=
				transmute(u64)([8]u8)(val_const.value) >> u64(sze_const.value * 8)

			vl := bac.add_c_int(ctx, "sze", load_dt, i64(cnst))
			str := bac.add_store(ctx, "smst", ctrl, mm, node.inps[2], vl)
			bac.worklist_add(ctx, ctx.worklist, str)
			return str
		}
	case .Copy:
		if node.inps[2] == node.inps[3] {
			return node.inps[1]
		}
	case .Atomic_Rmw:
		if !is_complete do break

		atomic := bac.get_extra(ctx, node, bac.Atomic)^

		discarded := true
		for out in node.outs {
			discarded &&= get_node(ctx, out.id).itype == .Mem
		}

		native := discarded ? ctx.native_rmw_void : ctx.native_rmw
		if atomic.op in native do break

		// NOTE: the worklist lives in the current scratch and grows as we edit
		context.allocator, _ = arna.scrath(ctx.temps, context.allocator)

		ctrl, mem, addr, value :=
			node.inps[0], node.inps[1], node.inps[2], node.inps[3]
		assert(ctrl != 0)
		fmt.assertf(node.dt in bac.INT_DTS, "%v", node)

		successors: [dynamic]bac.Node_Output
		for out in bac.get_outputs(ctx, ctrl) {
			if bac.is_cfg(ctx, out.id) {
				append(&successors, out)
			}
		}

		initial := bac.add_load(ctx, "rmwi", node.dt, ctrl, mem, addr)
		loop := bac.add_loop(ctx, "rmwl", ctrl)
		expected := add_lazy_phi(ctx, "rmwe", node.dt, loop, initial)
		lmem := add_lazy_phi(ctx, "rmwm", .Mem, loop, mem)

		@(static, rodata)
		RMW_OPS := #partial [bac.Atomic_Op]bac.Bin_Op {
			.Add  = .Add,
			.Sub  = .Sub,
			.And  = .And,
			.Nand = .And,
			.Or   = .Or,
			.Xor  = .Xor,
		}

		desired := value
		if atomic.op != .Exchange {
			desired = bac.add_bin_op(
				ctx,
				"rmwo",
				RMW_OPS[atomic.op],
				node.dt,
				expected,
				value,
			)
		}
		if atomic.op == .Nand {
			desired = bac.add_un_op(ctx, "rmwn", .Not, node.dt, desired)
		}

		@(static, rodata)
		FAILURE_ORDER := [bac.Memory_Order]bac.Memory_Order {
			.Relaxed                 = .Relaxed,
			.Consume                 = .Consume,
			.Acquire                 = .Acquire,
			.Release                 = .Relaxed,
			.Acquire_Release         = .Acquire,
			.Sequentially_Consistent = .Sequentially_Consistent,
		}

		cas := bac.add_atomic_cas(
			ctx,
			"rmwc",
			node.dt,
			loop,
			lmem,
			addr,
			expected,
			desired,
			atomic.order,
			FAILURE_ORDER[atomic.order],
		)
		cmem := bac.add_mem(ctx, "rmwcm", cas)
		swapped := bac.add_bin_op(ctx, "rmwok", .Eq, .I8, cas, expected)
		branch := bac.add_if(ctx, "rmwif", loop, swapped)
		exit := bac.add_then(ctx, "rmwx", branch)
		bac.connect(ctx, loop, bac.add_else(ctx, "rmwb", branch))

		phis := [2][2]Node_ID{{expected, cas}, {lmem, cmem}}
		for p in phis {
			bac.connect(ctx, p[0], p[1])
			get_node(ctx, p[0]).itype = .Phi
			interned := bac.intern(ctx, p[0])
			assert(interned == p[0])
		}

		for s in successors {
			bac.set_input(ctx, s.id, s.idx, exit)
		}
		bac.invalidate_idepth(ctx)

		for out in slice.clone(node.outs) {
			if get_node(ctx, out.id).itype == .Mem {
				bac.peep_subsume(ctx, cmem, out.id)
			}
		}

		// NOTE: memory ops that followed the rmw under the same control would be
		// scheduled ahead of the loop, and a later expansion of one of them would
		// place its loop before this one
		visited: map[Node_ID]struct{}
		stack: [dynamic]Node_ID
		append(&stack, cmem)
		for cursor in pop_safe(&stack) {
			cursor_is_mem := get_node(ctx, cursor).dt == .Mem
			for out in bac.get_outputs(ctx, cursor) {
				onode := expand_node(ctx, out.id)
				if out.id in visited do continue
				if !cursor_is_mem && onode.itype != .Mem do continue

				#partial switch onode.itype {
				case .Mem, .Split_Mem, .Merge_Mem:
				case .Phi:
					continue
				case:
					if out.idx != 1 || bac.is_cfg(ctx, out.id) do continue
					if onode.inps[0] == ctrl {
						bac.set_input(ctx, out.id, 0, exit)
					} else if onode.inps[0] != 0 {
						continue
					}
					if !onode.is_store do continue
				}

				visited[out.id] = {}
				append(&stack, out.id)
			}
		}

		bac.worklist_add(ctx, ctx.worklist, initial)
		bac.worklist_add(ctx, ctx.worklist, desired)
		bac.worklist_add(ctx, ctx.worklist, cas)
		bac.worklist_add(ctx, ctx.worklist, swapped)

		return cas
	}

	return nil
}

Diamond :: struct {
	if_:      Node_ID,
	then_idx: int,
	else_idx: int,
}

diamond_next :: proc(
	ctx: bac.Peep_Ctx,
	region, root: Node_ID,
	cursor: ^int,
) -> (
	d: Diamond,
	ok: bool,
) {
	rnode := expand_node(ctx, region)
	if rnode.itype != .Region do return

	HEADS :: bit_set[bac.Node_Type]{.Then, .Else}

	scan: for i in cursor^ ..< len(rnode.inps) {
		head := expand_node(ctx, rnode.inps[i])
		if head.itype not_in HEADS {
			bac.peep_ctx_add_trigger(ctx, rnode.inps[i], root)
			continue
		}
		if_ := expand_node(ctx, head.inps[0])
		if if_.itype != .If do continue

		// NOTE: every phi of a large switch merge asks, so the other head is
		// found through the If instead of scanning the region inputs
		j := len(rnode.inps)
		for io in if_.outs {
			other := get_node(ctx, io.id)
			if other.itype not_in HEADS || other.itype == head.itype do continue
			for oo in bac.get_outputs(ctx, io.id) {
				if oo.id == region && i < oo.idx do j = min(j, oo.idx)
			}
		}
		if j == len(rnode.inps) do continue

		// Branch-pinned memory operations must not become speculative select operands.
		for h in ([2]Node_ID{rnode.inps[i], rnode.inps[j]}) {
			for out in bac.get_outputs(ctx, h) {
				if out.id != region {
					bac.peep_ctx_add_trigger(ctx, out.id, root)
					continue scan
				}
			}
		}

		cursor^ = i + 1
		d = {head.inps[0], i, j}
		if head.itype == .Else do d.then_idx, d.else_idx = j, i
		return d, true
	}

	cursor^ = len(rnode.inps)
	return
}

fold_by_power_of_two :: proc(
	ctx: bac.Peep_Ctx,
	x: Node_ID,
	dt: bac.Node_Datatype,
	op: Bin_Op,
	op_ty: bac.Node_Datatype,
	divisor: i64,
) -> (
	res: Node_ID,
	ok: bool,
) {
	bits := i64(bac.DT_SIZE[op_ty] * 8)

	#partial switch op {
	case .U_Div, .U_Rem:
		value := u64(uext(divisor, op_ty))
		if value < 2 || value & (value - 1) != 0 do return
		shift := i64(intrinsics.count_trailing_zeros(value))

		#partial switch op {
		case .U_Div:
			sh := bac.add_c_int(ctx, "p2k", dt, shift)
			return bac.add_bin_op(ctx, "p2dv", .U_Shr, dt, x, sh), true
		case .U_Rem:
			mk := bac.add_c_int(ctx, "p2m", dt, i64(value - 1))
			return bac.add_bin_op(ctx, "p2rm", .And, dt, x, mk), true
		}
	case .Div, .Rem:
		value := sext(divisor, op_ty)
		// NOTE: the minimum has no positive magnitude, and -1/1 are left to the
		// overflow handling and the neutral element rule
		if value == -1 << u64(bits - 1) || -1 <= value && value <= 1 do return
		magnitude := abs(value)
		if !math.is_power_of_two(int(magnitude)) do return
		shift := i64(intrinsics.count_trailing_zeros(magnitude))

		//   d = +/-2^k
		//   bias = (x >> (bits - 1)) >>> (bits - k)
		//   y = x + bias
		//
		//   x /  2^k =  y >> k
		//   x / -2^k = -(y >> k)
		//   x % +/-2^k = x - (y & -2^k)
		sh := bac.add_c_int(ctx, "p2b", dt, bits - 1)
		sign := bac.add_bin_op(ctx, "p2sg", .Shr, dt, x, sh)
		bac.worklist_add(ctx, ctx.worklist, sign)

		sh = bac.add_c_int(ctx, "p2b", dt, bits - shift)
		bias := bac.add_bin_op(ctx, "p2bs", .U_Shr, dt, sign, sh)
		bac.worklist_add(ctx, ctx.worklist, bias)

		biased := bac.add_bin_op(ctx, "p2ad", .Add, dt, x, bias)
		bac.worklist_add(ctx, ctx.worklist, biased)

		if op == .Div {
			// x / d = ((x + bias) >> k) * sign(d)
			sh := bac.add_c_int(ctx, "p2k", dt, shift)
			quot := bac.add_bin_op(ctx, "p2qt", .Shr, dt, biased, sh)
			if value > 0 do return quot, true

			bac.worklist_add(ctx, ctx.worklist, quot)
			return bac.add_un_op(ctx, "p2ng", .Neg, dt, quot), true
		}

		// x % d = x - (x / d) * d
		//       = x - (((x + bias) >> k) << k)
		//       = x - ((x + bias) & -2^k)
		//
		mk := bac.add_c_int(ctx, "p2m", dt, -magnitude)
		rounded := bac.add_bin_op(ctx, "p2rd", .And, dt, biased, mk)
		bac.worklist_add(ctx, ctx.worklist, rounded)
		return bac.add_bin_op(ctx, "p2rm", .Sub, dt, x, rounded), true
	}
	return
}

// The answer depends on nodes below the root, so whatever it rejects
// requeues the root once it changes.
is_zero_or_one :: proc(
	ctx: bac.Peep_Ctx,
	id: Node_ID,
	root: Node_ID,
	depth := 3,
) -> (
	yes: bool,
) {
	defer if !yes do bac.peep_ctx_add_trigger(ctx, id, root)

	node := expand_node(ctx, id)
	if node.dt not_in bac.INT_DTS do return false
	if .Eq <= node.itype && node.itype <= .U_Ge do return true

	lat := get_lattice(ctx, id)
	if lat.type == .Int && lat.min >= 0 && lat.max <= 1 do return true
	if depth == 0 do return false

	#partial switch node.itype {
	case .CInt:
		value := bac.get_extra(ctx, node, CInt).value
		return value == 0 || value == 1
	case .And:
		one := bac.get_extra(ctx, node.inps[1], CInt)
		if one != nil && one.value == 1 do return true
		return(
			is_zero_or_one(ctx, node.inps[0], root, depth - 1) ||
			is_zero_or_one(ctx, node.inps[1], root, depth - 1) \
		)
	case .Or, .Xor:
		return(
			is_zero_or_one(ctx, node.inps[0], root, depth - 1) &&
			is_zero_or_one(ctx, node.inps[1], root, depth - 1) \
		)
	case .Conv, .U_Conv:
		return is_zero_or_one(ctx, node.inps[0], root, depth - 1)
	}
	return false
}

can_speculate_select_value :: proc(
	ctx: bac.Peep_Ctx,
	root: Node_ID,
	value: Node_ID,
	budget: ^int,
	collect_triggers := false,
) -> (
	ok: bool,
) {
	if collect_triggers {
		bac.peep_ctx_add_trigger(ctx, value, root)
	}
	if budget^ == 0 do return false
	budget^ -= 1
	node := expand_node(ctx, value)
	#partial switch node.itype {
	case .CInt,
	     .Param,
	     .Ret,
	     .Phi,
	     .Local_Addr,
	     .Global_Addr,
	     .Proc_Addr,
	     .Poison:
		return true
	case .Div, .U_Div, .Rem, .U_Rem:
		return false
	}
	if node.is_load || node.is_store || bac.is_cfg(ctx, value) do return false
	for inp in node.inps {
		if !can_speculate_select_value(ctx, root, inp, budget, collect_triggers) do return false
	}
	return true
}

post_schedule_peep :: proc(
	ctx: bac.PS_Peep_Ctx,
	node: $N/bac.Expanded_Node,
) -> Node_ID {
	return 0
}

emit_proc :: proc(ectx: bac.Codegen_Emit_Ctx) -> bac.Codegen_Emit_Output {
	return {}
}

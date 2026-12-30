package bac_regalloc

import ".."
import "../../utils/arna"
import "../../utils/bit_arr"
import "../../utils/fmt"
import "base:runtime"
import "core:container/queue"
import "core:io"
import "core:mem"
import "core:slice"
import "core:strings"

Call :: bac.Call
Node_ID :: bac.Node_ID
expand_node :: bac.expand_node
get_node :: bac.get_node
Mode :: bac.Regalloc_Mode

// NOTE: these checks are quadratic in the size of the procedure
QUADRATIC_CHECKS :: #config(REGALLOC_QUADRATIC_CHECKS, true)

/// Regalloc computes the register allocation information for the given proc.
/// You can choose between scan and graph coloring strategy. Scan scales
/// linearly with the size fo the graph, but will not discover better
/// allocation on average. Graph mode will have better results but scales
/// quadratically with the input.
///
/// You need to configure the `ra` with the function param specs, calling
/// convention and regalloc spec, but call convention can be nil, in which case
/// the backend will select default one.
@(tag = "api,priority=94")
regalloc :: proc(
	ra: ^bac.Regalloc,
	prc: ^bac.Proc,
	sched: ^bac.Schedule,
	mode: Mode,
	scratch := context.allocator,
) -> bac.Regalloc_Output {

	if prc.node_spec.collect_meta == nil do return {}

	if prc.node_spec.pre_regalloc_hook != nil {
		prc.node_spec.pre_regalloc_hook(ra, prc, sched)
	}

	prc.dont_intern = true
	split_phi_inits: {
		context.allocator, _ = arna.scrath(prc.temps, scratch)

		cans: [dynamic]Node_ID
		node2bb := make([]u32, prc.gvn)

		for &bb, i in sched.bbs {
			head := expand_node(prc, bb.head)
			if head.itype == .Loop {
				for out in head.outs {
					onode := expand_node(prc, out.id)
					if onode.itype == .Phi && onode.itype > .Mem {
						if bac.has_flag(prc, onode.inps[1], .Clonable) &&
						   get_node(prc, onode.inps[1]).output_count > 1 &&
						   !arna.simd_containt(cans[:], onode.inps[1]) {
							append(&cans, onode.inps[1])
						}
					}
				}
			}

			for instr in bb.instrs {
				node2bb[bac.node_gvn(prc, instr)] = u32(i)
			}
		}

		for can in cans {
			cnode := expand_node(prc, can)
			cbidx := node2bb[cnode.gvn]

			max_use := 0
			min_loop := max(int)
			loop_cnt := 0
			for out in cnode.outs {
				onode := expand_node(prc, out.id)
				if onode.itype == .Phi && get_node(prc, onode.inps[0]).itype == .Loop {
					min_loop = min(min_loop, int(node2bb[onode.gvn]))
					loop_cnt += 1
				} else {
					max_use = max(max_use, int(node2bb[onode.gvn]))
				}
			}

			if max_use < min_loop && loop_cnt == 1 do continue

			cidx :=
				arna.simd_search(sched.bbs[cbidx].instrs[:], can) or_else panic("")
			ordered_remove(&sched.bbs[cbidx].instrs, cidx)

			#reverse for out in cnode.outs {
				onode := expand_node(prc, out.id)
				bidx := node2bb[onode.gvn]

				blk := &sched.bbs[bidx]
				idx: int
				if onode.itype == .Phi {
					head := expand_node(prc, blk.head)
					last := head.inps[out.idx - 1]

					blk = &sched.bbs[node2bb[bac.node_gvn(prc, last)]]
					idx = len(blk.instrs) - 1
				} else {
					idx = arna.simd_search(blk.instrs[:], out.id) or_else panic("")
				}

				canc := can
				if get_node(prc, canc).output_count > 1 {
					canc = bac.clone(prc, canc)
					bac.set_input(prc, out.id, out.idx, canc)
				}

				inject_at(&blk.instrs, idx, canc)
			}
		}
	}

	base := int(prc.gvn)
	total := base
	for i in 0 ..< 7 {
		res, ok := regalloc_round(ra, prc, sched, scratch, mode, i)
		if ok {
			bac.add_efficiency_stat(prc, .regalloc_rounds, total, base)
			when bac.REGLOGS do fmt.println("regalloc rounds:", i)
			prc.dont_intern = false
			return res
		}
		total += int(prc.gvn)
	}

	fmt.panicf("Ralloc took too many rounds")
}

regalloc_round :: proc(
	ra: ^bac.Regalloc,
	prc: ^bac.Proc,
	sched: ^bac.Schedule,
	scratch: runtime.Allocator,
	mode: Mode,
	round: int,
) -> (
	res: bac.Regalloc_Output,
	ok: bool = true,
) {
	res.computed = true

	context.allocator, _ = arna.scrath(prc.temps, scratch)

	Instr_Placement :: struct {
		block: u32,
	}

	Ctx :: struct {
		prc:             ^bac.Proc,
		ra:              ^bac.Regalloc,
		sched:           ^bac.Schedule,
		mode:            Mode,
		instr_placement: [dynamic]Instr_Placement,
		lrg_table:       []^bac.Lrg,
		self_conflicts:  Self_Conflicts,
		max_live:        int,
		adj:             [][]u32,
		gmetas:          []bac.Regalloc_Node_Meta,
		smetas:          []Lrg_Meta,
		color_ord:       []u32,
		slrgs:           [dynamic]Slrg,
		block_offset:    int,
		blocks:          []Block,
		res:             []bac.Reg,
		lrgs:            []bac.Lrg,
		block_base:      int,
		pre_split_gvn:   u32,
		// NOTE: lrg index -> {block, instr} of its earliest kill, block -1 when kills span blocks
		kill_points:     map[u32][2]int,
	}

	Self_Conflicts :: struct {
		data: #soa[]bac.SS_Entry(Self_Conflict),
		len:  int,
	}

	ctx: Ctx
	ctx.mode = mode
	ctx.ra = ra
	ctx.ra.rms = {}
	ctx.prc = prc
	ctx.sched = sched

	block_base := int(prc.gvn) - len(sched.bbs)
	ctx.block_base = block_base
	def_count: int
	ctx.gmetas, def_count = prc.collect_meta(prc, ra, sched)

	call_clobbers := make([][]i64, len(ra.cc_table))
	for cc, i in ra.cc_table {
		call_clobbers[i] = make([]i64, len(cc.caller_saved))
		for list, j in cc.caller_saved {
			for el in list {
				call_clobbers[i][j] |= 1 << el.index
			}
		}
	}

	ctx.instr_placement = make([dynamic]Instr_Placement, block_base)

	for bb, j in sched.bbs {
		for instr in bb.instrs {
			instr_node := get_node(prc, instr)
			ctx.instr_placement[instr_node.gvn] = {
				block = u32(j),
			}
		}
	}

	lrgs := make([]bac.Lrg, def_count)
	used_lrgs: u32

	ctx.lrg_table = make([]^bac.Lrg, def_count)

	for bb in sched.bbs {
		for instr in bb.instrs {
			inode := expand_node(prc, instr)

			if is_def(ctx, inode) {
				lrg: ^bac.Lrg

				if bac.has_flag(prc, inode, .Comutes) {
					lhs := expand_node(prc, inode.inps[0])
					rhs := expand_node(prc, inode.inps[1])

					swap_becuase_use := true
					swap_becuase_use &= rhs.output_count == 1
					swap_becuase_use &= lhs.output_count > 1
					swap_becuase_use &=
						len(inode.outs) != 1 || inode.outs[0].id != inode.inps[0]

					// NOTE: when the def feeds a phi whose range already holds the rhs,
					// updating the lhs in place puts both operands in that range
					rhs_lrg := get_lrg(ctx, inode.inps[1])
					for o in inode.outs {
						if rhs_lrg == nil || get_node(prc, o.id).itype != .Phi do continue
						phi_lrg := get_lrg(ctx, o.id)
						if phi_lrg != nil && find(phi_lrg) == find(rhs_lrg) {
							swap_becuase_use = true
						}
					}

					if swap_becuase_use {
						bac.swap_inputs(ctx.prc, inode, 0, 1)
					}
				}

				inplace_slot := ctx.gmetas[inode.gvn].in_place_slot
				if inplace_slot >= 0 {
					inplace_node := get_node(prc, inode.inps[inplace_slot])
					lrg = ctx.lrg_table[inplace_node.gvn]
				} else if inode.itype == .Phi {
					for inp in inode.inps[1:] {
						lrg = unify(lrg, get_lrg(ctx, inp))
					}
				}

				for o in inode.outs {
					onode := expand_node(prc, o.id)
					if int(ctx.gmetas[onode.gvn].in_place_slot) == o.idx {
						lrg = unify(lrg, ctx.lrg_table[onode.gvn])
					}
				}

				meta := ctx.gmetas[inode.gvn]
				assert(mode == .with_coloring || meta.width == 1)
				assert(meta.width <= bac.MASK_SIZE)

				mask := bac.rm_get(ctx.ra, meta.out)
				if lrg == nil {
					lrg = &lrgs[used_lrgs]
					lrg.node = instr
					lrg.must_spill = inode.must_spill
					lrg.index = used_lrgs
					lrg.mask = bac.reg_mask_clone(mask)
					lrg.width = meta.width
					lrg.reg = -1
					used_lrgs += 1
				} else {
					lrg = find(lrg)
					lrg.width = max(lrg.width, meta.width)
					lrg.must_spill |= inode.must_spill
					intersect(lrg, mask)
				}

				if inode.itype == .Split {
					lrg.width = max(lrg.width, find(get_lrg(ctx, inode.inps[0])).width)
				}

				for o in inode.outs {
					onode := expand_node(prc, o.id)
					if !is_data_dep(ctx, onode, o.idx) do continue

					if onode.itype == .Phi {
						lrg = unify(lrg, ctx.lrg_table[onode.gvn])
					}

					lrg.must_spill |= onode.must_spill
				}

				ctx.lrg_table[inode.gvn] = lrg
			}
		}
	}

	// NOTE: a commutative use reached later can still swap its inputs, so the
	// slot masks are known only once every def was visited, eg. `U_Mul_Hi` would
	// keep `RAX` on the operand that moved to the other slot
	for bb in sched.bbs {
		for instr in bb.instrs {
			inode := expand_node(prc, instr)

			if inode.itype == .Phi do continue

			for inp, i in data_deps(ctx, inode) {
				innode := get_node(prc, inp)
				i := int(ctx.gmetas[inode.gvn].input_start) + i
				intersect(find(ctx.lrg_table[innode.gvn]), rm_get_use(ctx, inode, i))
			}
		}
	}

	failed_any := false
	for &l in ctx.lrg_table {
		failed_any |= l.fails != {}
		l = find(l)
	}

	projection := make([]u32, used_lrgs)
	preserved: u32
	for &lrg, i in lrgs[:used_lrgs] {
		if lrg.parent == nil {
			// NOTE: bases past the boundary are stack slots, a spilled wide
			// value needs all of its slots
			limits := [2]int {
				ctx.ra.spill_boundary[lrg.mask.kind],
				int(lrg.mask.bit_length),
			}
			for limit in limits {
				for base in max(limit - int(lrg.width) + 1, 0) ..< limit {
					bac.reg_mask_set(lrg.mask, base, false)
				}
			}

			projection[i] = preserved
			lrg.index = preserved
			lrgs[preserved] = lrg
			preserved += 1
		}
	}

	used_lrgs = preserved
	ctx.lrgs = lrgs

	for &lrg in ctx.lrg_table {
		idx := (uintptr(lrg) - uintptr(raw_data(lrgs))) / size_of(bac.Lrg)
		lrg = &lrgs[projection[idx]]
	}

	Liveout :: struct {
		lrg:  u32,
		node: Node_ID,
	}

	Liveouts :: struct {
		data: #soa[]bac.SS_Entry(Liveout),
		len:  int,
		old:  int,
	}

	liveouts_clone_into :: proc(into: ^Liveouts, from: Liveouts) {
		if len(into.data) < len(from.data) {
			bac.grow_search_space(&into.data, len(from.data), context.allocator)
		}

		mem.zero_slice(into.data.hash[from.len - from.old:max(into.len, from.len)])
		into.len = from.len - from.old
		mem.copy_non_overlapping(
			raw_data(into.data.hash),
			raw_data(from.data.hash[from.old:]),
			into.len,
		)
		mem.copy_non_overlapping(
			raw_data(into.data.id),
			raw_data(from.data.id[from.old:]),
			into.len * size_of(Liveout),
		)

		for id in into.data[:into.len] {
			assert(id.hash != 0)
			assert(id.id.node != 0)
		}
	}

	lrg_hash :: #force_inline proc(id: u32) -> u8 {
		return max(u8(id), 1)
	}

	liveouts_find :: proc(l: ^Liveouts, lrg: u32) -> (int, bool) {
		iter := bac.simd_iter_from(
			l.data.hash[:mem.align_forward_int(l.len, size_of(bac.Intern_Vec))],
			lrg_hash(lrg),
		)
		for idx in bac.simd_iter_next(&iter) {
			if l.data.id[idx].lrg == lrg do return idx, true
		}
		return -1, false
	}

	liveouts_delete :: proc(into: ^Liveouts, lrg: u32) -> (v: Liveout) {
		assert(into.old == 0)

		idx, ok := liveouts_find(into, lrg)
		if !ok do return

		v = into.data.id[idx]
		into.len -= 1
		into.data[idx] = into.data[into.len]
		e: bac.SS_Entry(Liveout)
		into.data[into.len] = e

		for id in into.data[:into.len] {
			assert(id.hash != 0)
			assert(id.id.node != 0)
		}

		return
	}

	liveouts_slot :: proc(
		into: ^Liveouts,
		lrg: u32,
	) -> (
		v: ^Liveout,
		new: bool,
	) {
		if idx, ok := liveouts_find(into, lrg); ok {
			return &into.data.id[idx], true
		}

		if into.len == len(into.data) {
			new_cap := len(into.data) + size_of(bac.Intern_Vec)
			bac.grow_search_space(&into.data, new_cap, context.allocator)
		}

		into.data.hash[into.len] = lrg_hash(lrg)
		v = &into.data.id[into.len]
		into.len += 1

		return
	}

	Slrg :: bac.Slrg

	Block :: struct {
		liveouts: Liveouts,
		start:    int,
	}

	Edge :: bit_field u64 {
		b: u32 | 32,
		a: u32 | 32,
	}

	// NOTE: a bit matrix of used_lrgs^2 does not fit procedures with ~100k live
	// ranges, so each edge is listed once as low << 32 | high
	interference: [dynamic]Edge

	blocks := make([]Block, len(sched.bbs))
	ctx.blocks = blocks

	Self_Conflict :: struct {
		lrg:   u32,
		node:  Node_ID,
		other: Node_ID,
	}

	worklist: queue.Queue(u32)
	queue.init(&worklist, len(sched.bbs))
	in_queue := bit_arr.init(len(sched.bbs))

	// NOTE: liveness runs even when unification already failed, so kills and self conflicts are
	// split in the same round as the register conflicts instead of costing a round each
	{
		bit_arr.set_all(in_queue)
		instr_count := 0
		for b, j in sched.bbs {
			blocks[j].start = instr_count
			instr_count += len(b.instrs)
			queue.push_front(&worklist, u32(j))
		}
	}

	rounds: int
	curr_live: Liveouts
	for b in queue.pop_front_safe(&worklist) {
		context.user_index = int(b)
		bit_arr.set(in_queue, b, value = false)
		rounds += 1

		bb := sched.bbs[b]
		lbb := &blocks[b]

		// NOTE: we are only interested in the new liveranges that force us to
		// rewalk a block so we mark others as old and dont resseed then to the
		// current liveouts next time
		visited := lbb.liveouts.old != 0
		liveouts_clone_into(&curr_live, lbb.liveouts)
		lbb.liveouts.old = lbb.liveouts.len

		#reverse for instr, ii in bb.instrs {
			inode := expand_node(prc, instr)

			if is_def(ctx, inode) {
				lrg := ctx.lrg_table[inode.gvn]
				// NOTE: a split of a phi can be visited before the wide def coming
				// over the back edge widens the phi
				assert(
					inode.itype != .Split ||
					lrg.width >= get_lrg(ctx, inode.inps[0]).width,
				)

				v := liveouts_delete(&curr_live, lrg.index)
				if v.node != 0 {
					// NOTE: this will not happen twice for a given def since
					// we make sure to not repropagate old lrgs
					if add_conflict(&ctx, lrg, v.node, instr) {

					}
				}

				ctx.max_live = max(ctx.max_live, curr_live.len)
				if mode == .with_coloring {
					for l in curr_live.data.id[:curr_live.len] {
						l := &lrgs[l.lrg]
						if !bac.reg_mask_spans_intersect(
							l.mask,
							l.width,
							lrg.mask,
							lrg.width,
						) {
							continue
						}

						pair := []^bac.Lrg{lrg, l}

						for k in 0 ..< 2 {
							ll, rl := pair[k], pair[1 - k]

							// TODO: this could be a single operation
							if bac.reg_mask_pop_count(ll.mask) == 1 {
								bac.reg_mask_exclude_span(
									rl.mask,
									rl.width,
									bac.reg_mask_first_set(ll.mask) or_else fmt.panicf(""),
									ll.width,
								)

								// TODO: one of them will fail, and its pretty
								// arbitrary maby its worth selecting here based on
								// a longer liverange
								if bac.reg_mask_is_empty(rl.mask) && !rl.reg_conflict {
									rl.killed = true
									note_kill(&ctx, rl.index, int(b), ii)
								}
							}
						}

						add_edge(&interference, lrg.index, l.index)
					}
				}
			}

			clobbers := ctx.gmetas[inode.gvn].clobbers
			if inode.itype == .Call {
				call := bac.get_extra(prc, inode, Call)
				clobbers = call_clobbers[call.ccid]
			} else if inode.itype in bac.CALLS {
				clobbers = call_clobbers[0]
			}

			if len(clobbers) != 0 {
				for l in curr_live.data.id[:curr_live.len] {
					l := &lrgs[l.lrg]
					assert(l.mask.bit_length != 0)
					l.mask.masks[0] &= ~bac.reg_word_forbidden_bases(
						clobbers[l.mask.kind],
						l.width,
					)
					if bac.reg_mask_is_empty(l.mask) && !l.reg_conflict {
						l.killed = true
						note_kill(&ctx, l.index, int(b), ii)
					}
				}
			}

			if !visited {
				if inode.itype != .Phi {
					for inp in data_deps(ctx, inode) {
						inp_node := get_node(prc, inp)
						lrg := ctx.lrg_table[inp_node.gvn]

						add_liveout(&ctx, &curr_live, lrg, {node = inp})
					}
				}
			}
		}

		head := expand_node(prc, bb.head)
		for pred, j in head.inps {

			pred_block := get_node(prc, bac.get_idom(prc, pred))
			fmt.assertf(
				bac.has_flag(prc, pred_block, .Is_Basic_Block_Start),
				"%v",
				pred_block,
			)

			pred_bb_idx := int(pred_block.gvn) - block_base
			assert(pred_bb_idx >= 0)

			pred_liveouts := &blocks[pred_bb_idx].liveouts

			changed := false

			for vl in curr_live.data[:curr_live.len] {
				lrg := &lrgs[vl.id.lrg]
				n := vl.id
				changed |= add_liveout(&ctx, pred_liveouts, lrg, n)
			}

			if !visited {
				for out in head.outs {
					onode := expand_node(prc, out.id)
					if onode.itype == .Phi && onode.dt > .Mem {
						lrg := ctx.lrg_table[onode.gvn]
						n := onode.inps[1 + j]

						if get_node(prc, n).itype == .Poison do continue

						changed |= add_liveout(&ctx, pred_liveouts, lrg, {node = n})
					}
				}
			}

			if changed && bit_arr.set(in_queue, pred_bb_idx, value = true) {
				queue.push_back(&worklist, u32(pred_bb_idx))
			}
		}

		add_liveout :: proc(
			ctx: ^Ctx,
			louts: ^Liveouts,
			lrg: ^bac.Lrg,
			n: Liveout,
		) -> (
			chanded: bool,
		) {
			n := n
			n.lrg = lrg.index
			assert(n.node != 0)

			v, ok := liveouts_slot(louts, lrg.index)
			if ok {
				if !add_conflict(ctx, lrg, n.node, v.node) {
					return
				}
			}
			chanded = v.node != n.node
			v^ = n

			return
		}

		note_kill :: proc(ctx: ^Ctx, lrg: u32, block, instr: int) {
			if ctx.kill_points == nil do ctx.kill_points = make(map[u32][2]int)
			prev, ok := ctx.kill_points[lrg]
			if !ok || (prev[0] == block && instr < prev[1]) {
				ctx.kill_points[lrg] = {block, instr}
			} else if prev[0] != block {
				ctx.kill_points[lrg] = {-1, 0}
			}
		}

		conflict_hash :: proc(sc: Self_Conflict) -> u8 {
			return max(1, u8(sc.lrg + u32(sc.node) + u32(sc.other)))
		}

		add_conflict :: proc(ctx: ^Ctx, lrg: ^bac.Lrg, a, b: Node_ID) -> bool {
			assert(a != 0)
			assert(b != 0)

			insert: if a != b {
				lrg.self_conflict = true

				sc := Self_Conflict{lrg.index, min(a, b), max(a, b)}
				hash := conflict_hash(sc)

				l := &ctx.self_conflicts

				iter := bac.simd_iter_from(
					l.data.hash[:mem.align_forward_int(l.len, size_of(bac.Intern_Vec))],
					hash,
				)
				for idx in bac.simd_iter_next(&iter) {
					if l.data.id[idx] == sc do break insert
				}

				if ctx.self_conflicts.len == len(ctx.self_conflicts.data) {
					bac.grow_search_space(
						&ctx.self_conflicts.data,
						ctx.self_conflicts.len + size_of(bac.Intern_Vec),
						context.allocator,
					)
				}

				ctx.self_conflicts.data[ctx.self_conflicts.len] = {
					hash = hash,
					id   = sc,
				}
				ctx.self_conflicts.len += 1

			}

			return a == b
		}
	}

	bac.add_efficiency_stat(prc, .ifg_rounds, rounds, len(sched.bbs))

	used_lrgs_check := used_lrgs
	for lrg in lrgs {
		failed_any |= lrg.fails != {}
	}

	if ctx.self_conflicts.len != 0 || failed_any {
		used_lrgs = 0
		clear(&interference)
		ok = false
	}

	Slrg_ID :: bac.Slrg_ID

	Lrg_Meta :: struct {
		current_slrg: Slrg_ID,
	}

	admits_slots :: proc(ctx: Ctx, lrg: bac.Lrg) -> bool {
		spill_boundary := ctx.ra.spill_boundary[lrg.mask.kind]
		for reg in spill_boundary ..< int(lrg.mask.bit_length) {
			if bac.reg_mask_contains(lrg.mask, reg) do return true
		}
		return false
	}

	// NOTE: stack slots are interchangeable, a range that admits them and still
	// finds nothing free means the round ran out of slots. Split ranges stay in
	// SSA, so no point of the procedure needs more slots than ranges live across
	// it, which lets one round ask for all of them.
	request_slots :: proc(ctx: Ctx, kind: bac.Reg_Kind) {
		need := u32(ctx.ra.spill_boundary[kind] + ctx.max_live)
		want := 2 * ctx.ra.mask_len
		for want < need && want < 1 << 12 do want *= 2
		ctx.ra.min_mask_len = max(ctx.ra.min_mask_len, want)
	}

	must_spill :: proc(ctx: Ctx, lrg: ^bac.Lrg) -> bool {
		return can_spill(ctx, lrg) && lrg.must_spill
	}

	can_spill :: proc(ctx: Ctx, lrg: ^bac.Lrg) -> bool {
		spill_boundary := ctx.ra.spill_boundary[lrg.mask.kind]
		// TODO: remove this, its a hack, sepecific to amd64
		return (bac.reg_mask_last_set(lrg.mask) or_else 0) >= spill_boundary
	}

	switch mode {
	case .with_scan:
		if ok {
			// NOTE: Good estimate but still can grow on pathological cases. Thats
			// why we use ids
			ctx.slrgs = make([dynamic]Slrg, 1, max(1, used_lrgs * 2))
			ctx.smetas = make([]Lrg_Meta, used_lrgs)
		}

		for bb, bi in sched.bbs {
			if !ok do break

			slrg_checkpoint := len(ctx.slrgs)

			for instr, i in bb.instrs {
				instr_idx := ctx.block_offset + i
				inode := expand_node(ctx.prc, instr)

				if is_def(ctx, inode) || inode.itype != .Phi {
					for dd in data_deps(ctx, inode) {
						ddnode := expand_node(ctx.prc, dd)
						if ddnode.itype == .Poison do continue
						add_slrg_use(&ctx, ctx.lrg_table[ddnode.gvn], bi, i)
					}
				}

				if is_def(ctx, inode) {
					lrg := ctx.lrg_table[inode.gvn]
					meta := &ctx.smetas[lrg.index]
					if meta.current_slrg == 0 {
						meta.current_slrg = alloc_slrg(
							&ctx,
							{start = instr_idx, lrg = lrg},
						)
					}
					ctx.slrgs[meta.current_slrg].end = instr_idx
				}
			}

			louts := &blocks[bi].liveouts
			for lout in louts.data[:louts.len] {
				add_slrg_use(&ctx, &lrgs[lout.id.lrg], bi, len(bb.instrs))
			}

			// NOTE: The scan liveranges are sorted cross blocks but not
			// nescessarly sorted within blocks, insertion sort is good here,
			// because casual blocks are sorted anyway so sort with O(N) on
			// sorted list is good
			insertion_sort_slrg(ctx.slrgs[slrg_checkpoint:])
			keep := slrg_checkpoint
			for slrg in ctx.slrgs[slrg_checkpoint:] {
				ctx.slrgs[keep] = slrg
				ctx.smetas[slrg.lrg.index].current_slrg = Slrg_ID(keep)
				keep += 1
			}

			ctx.block_offset += len(bb.instrs)

			add_slrg_use :: proc(
				ctx: ^Ctx,
				lrg: ^bac.Lrg,
				current_block: int,
				end: int,
			) {
				meta := &ctx.smetas[lrg.index]
				assert(ctx.slrgs[meta.current_slrg].lrg == lrg)
				if false && ctx.slrgs[meta.current_slrg].end < ctx.block_offset {
					meta.current_slrg = alloc_slrg(
						ctx,
						{start = ctx.block_offset, lrg = lrg},
					)
				}
				ctx.slrgs[meta.current_slrg].end = ctx.block_offset + end
			}

			alloc_slrg :: proc(ctx: ^Ctx, init: Slrg) -> Slrg_ID {
				append(&ctx.slrgs, init)
				return Slrg_ID(len(ctx.slrgs) - 1)
			}

			insertion_sort_slrg :: proc(items: []Slrg) {
				for i := 1; i < len(items); i += 1 {
					key := items[i]
					j := i - 1
					for j >= 0 && items[j].start > key.start {
						items[j + 1] = items[j]
						j -= 1
					}
					items[j + 1] = key
				}
			}
		}

		assert(slice.is_sorted_by(ctx.slrgs[:], proc(a, b: Slrg) -> bool {
				return a.start < b.start}))

		for i in 0 ..< 3 {
			if !ok do break

			free_regs := make([]bac.Reg_Mask, len(ctx.ra.spill_boundary))
			for &free, kind in free_regs {
				slots := make([]i64, ctx.ra.mask_len / bac.MASK_SIZE)
				slice.fill(slots, -1)
				free = {
					masks      = raw_data(slots),
					bit_length = ctx.ra.mask_len,
					kind       = bac.Reg_Kind(kind),
				}
			}

			assert(i < 2)

			Entry :: bac.SS_Entry

			Active :: struct {
				items: #soa[]Entry(^Slrg),
				len:   int,
			}

			end_hash :: proc(end: int) -> u8 {
				return min(u8(end), 254) + 1
			}

			active_push :: proc(active: ^Active, slrg: ^Slrg) {
				if len(active.items) == active.len {
					bac.grow_search_space(
						&active.items,
						len(active.items) + size_of(bac.Intern_Vec),
						context.allocator,
					)
				}
				active.items[active.len] = {end_hash(slrg.end), slrg}
				active.len += 1
			}

			active_slrgs := make([]Active, len(ctx.ra.spill_boundary))
			crossed_slrgs := 1
			recoverable_failure := false

			for &slrg in ctx.slrgs[1:] {
				slrg.lrg.reg = -1
			}

			// TODO: we could skip program points that cause no changes, mabye a
			// bitset
			for j in 0 ..< ctx.block_offset {
				for &active, kind in active_slrgs {
					//assert(
					//	len(active.items) <=
					//	int(ra.mask_len) - ra.spill_boundary[kind],
					//	"the regalloc ran out of spill slots, use optimizations",
					//)
					siter := bac.simd_iter_from(
						active.items.hash[:mem.align_forward_int(
							active.len,
							size_of(bac.Intern_Vec),
						)],
						end_hash(j),
					)

					for k in bac.simd_iter_next_rev(&siter) {
						if active.items.id[k].end == j {
							bac.reg_mask_set(free_regs[kind], active.items.id[k].lrg.reg)
							active.len -= 1
							active.items[active.len], active.items[k] =
								active.items[k], active.items[active.len]
						}
					}

					if !ODIN_DISABLE_ASSERT {
						for i in active.items.id[:active.len] {
							assert(i.end != j)
						}
					}
				}

				for ; crossed_slrgs < len(ctx.slrgs) &&
				    ctx.slrgs[crossed_slrgs].start == j;
				    crossed_slrgs += 1 {

					slrg := &ctx.slrgs[crossed_slrgs]
					available := free_regs[slrg.lrg.mask.kind]
					spill_boundary := ctx.ra.spill_boundary[slrg.lrg.mask.kind]
					active := &active_slrgs[slrg.lrg.mask.kind]
					// TODO: remove this, its a hack, sepecific to amd64
					if must_spill(ctx, slrg.lrg) {
						slrg.lrg.mask.masks[0] &= -1 << uint(spill_boundary)
					}

					reg := -1
					if slrg.lrg.reg != -1 &&
					   bac.reg_mask_contains(available, slrg.lrg.reg) {
						reg = int(slrg.lrg.reg)
					} else {
						reg, _ = bac.reg_mask_first_common_set(available, slrg.lrg.mask)
					}

					recoverable_failure |= reg == -1
					if reg == -1 && admits_slots(ctx, slrg.lrg^) {
						request_slots(ctx, slrg.lrg.mask.kind)
					}

					// NOTE: we do this even if we already failed as we
					// also mark the killed lrgs
					if bac.reg_mask_pop_count(slrg.lrg.mask) == 1 && i == 0 {
						reg = bac.reg_mask_first_set(slrg.lrg.mask) or_else fmt.panicf("")
						for oslrg in active.items.id[:active.len] {
							bac.reg_mask_set(oslrg.lrg.mask, reg, value = false)
							if bac.reg_mask_pop_count(oslrg.lrg.mask) == 0 {
								ok = false
								oslrg.lrg.killed = true
							}
						}
					} else {
						ok &= reg != -1
					}

					// TODO: i don't know if its better to migrate the main lrg
					// here to this new register, it might not matter

					slrg.lrg.reg = i16(reg)

					if slrg.lrg.reg != -1 {
						active_push(active, slrg)
						bac.reg_mask_set(available, slrg.lrg.reg, false)
					} else {
						already_spilled :: proc(ctx: Ctx, slrg: ^Slrg) -> bool {
							if int(slrg.lrg.reg) >=
							   ctx.prc.spill_boundary[slrg.lrg.mask.kind] {
								// NOTE: quick pressure releaf, somehow we terminate lots
								// faster if we do this, probably because the forced spills
								// won't bug us over time
								//
								// Good to note that this code only gets called when we know we
								// failed the alloc
								slrg.lrg.failed_to_assign = true
							}
							return must_spill(ctx, slrg.lrg) || slrg.lrg.fails != {}
						}

						expense :: proc(ctx: Ctx, slrg: ^Slrg) -> int {
							return slrg.end - slrg.start
						}

						best := slrg
						best_idx := -1
						for oslrg, k in active.items.id[:active.len] {

							oxp := expense(ctx, oslrg)
							bxp := expense(ctx, best)
							diff := oxp - bxp

							if (!already_spilled(ctx, oslrg) && diff > 0) ||
							   already_spilled(ctx, best) {
								best = oslrg
								best_idx = k
							}
						}

						assert(!already_spilled(ctx, best))
						best.lrg.failed_to_assign = true
						if best_idx >= 0 {
							active.items[best_idx] = {end_hash(slrg.end), slrg}
							slrg.lrg.reg = best.lrg.reg
						}
					}

					if slrg.lrg.reg == -1 {
						slrg.lrg.reg = i16(reg)
					}
				}
			}

			if !ok || !recoverable_failure do break
		}
	case .with_coloring:
		ifg := make([][]u32, used_lrgs)
		ifg_counts := make([]int, used_lrgs)
		ctx.adj = ifg
		dedup_edges(&interference)

		for edge in interference {
			ifg_counts[edge.a] += 1
			ifg_counts[edge.b] += 1
		}

		slices := make([]u32, 2 * len(interference))
		slice_base := 0
		for &row, i in ifg {
			row = slices[slice_base:][:ifg_counts[i]]
			slice_base += ifg_counts[i]
			ifg_counts[i] = 0
		}

		bac.add_efficiency_stat(
			prc,
			.regalloc_memory_overhead,
			len(slices),
			used_lrgs,
		)

		for edge in interference {
			a, b := edge.a, edge.b
			assert(ok && a != b)
			ifg[a][ifg_counts[a]] = b
			ifg[b][ifg_counts[b]] = a
			ifg_counts[a] += 1
			ifg_counts[b] += 1
		}

		for row, i in ifg {
			slice.sort(row)
			for col in row {
				lrgs[i].degree += edge_degree(lrgs[col], lrgs[i])
			}
		}

		coalesced := false
		in_inadj := bit_arr.init(used_lrgs)
		// TODO: add priority to at least the blocks by loop depth
		for &bb in sched.bbs {
			if !ok do break

			#reverse for instr, j in bb.instrs {
				inode := expand_node(prc, instr)
				if inode.itype != .Split do continue

				ilrg := find(get_lrg(ctx, instr))
				inlrg := find(get_lrg(ctx, inode.inps[0]))

				if ilrg == inlrg do continue

				iadj, inadj := ifg[ilrg.index], ifg[inlrg.index]

				collision := false
				to_move := 0
				for a in inadj do bit_arr.set(in_inadj, a)
				for &a in iadj {
					collision |= a == inlrg.index
					if !bit_arr.contains(in_inadj, a) {
						a, iadj[to_move] = iadj[to_move], a
						to_move += 1
					}
				}
				for a in inadj do bit_arr.set(in_inadj, a, value = false)
				if collision {
					continue
				}
				total := to_move + len(inadj)

				leeway := bac.reg_mask_intersection_pop_count(ilrg.mask, inlrg.mask)

				if total >= leeway &&
				   (leeway == 0 ||
						   max(len(inadj), len(iadj)) != total ||
						   get_node(prc, inode.inps[0]).itype != .Split ||
						   j == 0 ||
						   bb.instrs[j - 1] != inode.inps[0]) {
					continue
				}

				coalesced = true

				buf := make([]u32, total)
				copy(buf, iadj[:to_move])
				copy(buf[to_move:], inadj)

				i_width, in_width := ilrg.width, inlrg.width
				winner := unify(ilrg, inlrg)
				fmt.assertf(winner.fails == {}, "%v", winner.fails)

				to_patch := winner == ilrg ? inadj : iadj
				other := winner == ilrg ? inlrg : ilrg
				for adj in to_patch {
					assert(lrgs[adj].parent == nil)
					oadj := ifg[adj]
					idx, _ := lrg_search(oadj, other.index)

					if lrg_contains(oadj, winner.index) {
						oadj[idx] = oadj[len(oadj) - 1]
						ifg[adj] = oadj[:len(oadj) - 1]
					} else {
						oadj[idx] = winner.index
					}
				}

				winner.node = inlrg.node
				ifg[winner.index] = buf
				ifg[other.index] = {}

				// NOTE: the winner can be wider than both, so all its edges change
				winner.degree = degree_of(lrgs, buf, winner^)
				for adj in iadj do lrgs[adj].degree -= u32(lrgs[adj].width + i_width - 1)
				for adj in inadj do lrgs[adj].degree -= u32(lrgs[adj].width + in_width - 1)
				for adj in buf do lrgs[adj].degree += edge_degree(lrgs[adj], winner^)

				ordered_remove(&bb.instrs, j)
				bac.subsume(prc, inode.inps[0], instr)
			}
		}

		if coalesced {
			when !ODIN_DISABLE_ASSERT {
				for adj, i in ifg {
					if lrgs[i].parent != nil do continue

					when QUADRATIC_CHECKS {
						for a, k in adj {
							for b, j in adj {
								if k == j do continue
								assert(a != b)
							}
						}

						for a in adj {
							assert(lrg_contains(ifg[a], u32(i)))
						}
					}
				}
			}

			for &l in ctx.lrg_table {
				l = find(l)
			}
		}

		when !ODIN_DISABLE_ASSERT {
			sum := 0
			for adj, i in ifg {
				sum += len(adj)
				if lrgs[i].parent != nil do continue
				assert(lrgs[i].degree == degree_of(lrgs, adj, lrgs[i]))
			}
		}

		ctx.color_ord = make(type_of(ctx.color_ord), len(ifg))

		pop_counts := make([]u16, used_lrgs)

		alive_lrgs := 0
		for &lrg, i in lrgs[:used_lrgs] {
			if !ok do break
			if lrg.parent != nil do continue
			pop_counts[i] = u16(bac.reg_mask_pop_count(lrg.mask))
			ctx.color_ord[alive_lrgs] = lrg.index
			lrg.color_ord_idx = u32(alive_lrgs)
			alive_lrgs += 1
		}

		ctx.color_ord = ctx.color_ord[:alive_lrgs]

		bac.add_efficiency_stat(
			prc,
			.regalloc_wasted_lrgs,
			used_lrgs,
			len(ctx.color_ord),
		)

		ready := 0
		done := 0

		for elm in ctx.color_ord {
			lrg := &lrgs[elm]
			if is_colorable(ctx, lrg, ready) {
				swap_ord(ctx, lrg, &lrgs[ctx.color_ord[ready]])
				ready += 1
			}
		}

		for {
			for ; done < ready; done += 1 {
				best := done
				up_to := min(ready, 16)
				for pick in done + 1 ..< up_to {
					blrg := &lrgs[ctx.color_ord[best]]
					lrg := &lrgs[ctx.color_ord[pick]]

					b_cnt := pop_counts[blrg.index]
					l_cnt := pop_counts[lrg.index]

					b_single := b_cnt == 1
					l_single := l_cnt == 1

					if b_single != l_single && l_single {
						continue
					}

					if b_cnt >= l_cnt {
						continue
					}

					best = pick
				}

				swap_ord(ctx, &lrgs[ctx.color_ord[done]], &lrgs[ctx.color_ord[best]])

				lrg := &lrgs[ctx.color_ord[done]]
				remove_from_ifg(ctx, lrg)

				for olrg in ctx.adj[lrg.index] {
					if is_colorable(ctx, &lrgs[olrg], ready) {
						swap_ord(ctx, &lrgs[olrg], &lrgs[ctx.color_ord[ready]])
						ready += 1
					}
				}
			}

			if done >= len(ctx.color_ord) do break

			best := ready
			for pick in ready + 1 ..< len(ctx.color_ord) {
				blrg := &lrgs[ctx.color_ord[best]]
				lrg := &lrgs[ctx.color_ord[pick]]

				if can_spill(ctx, blrg) {
					continue
				}

				if ifg_counts[blrg.index] > ifg_counts[lrg.index] {
					continue
				}

				best = pick
			}

			swap_ord(ctx, &lrgs[ctx.color_ord[ready]], &lrgs[ctx.color_ord[best]])
			ready += 1

			assert(ready <= len(ctx.color_ord))
		}

		swap_ord :: proc(ctx: Ctx, a, b: ^bac.Lrg) {
			assert(ctx.color_ord[a.color_ord_idx] == a.index)
			assert(ctx.color_ord[b.color_ord_idx] == b.index)

			a.color_ord_idx, b.color_ord_idx = b.color_ord_idx, a.color_ord_idx
			ctx.color_ord[a.color_ord_idx], ctx.color_ord[b.color_ord_idx] =
				ctx.color_ord[b.color_ord_idx], ctx.color_ord[a.color_ord_idx]

			assert(ctx.color_ord[a.color_ord_idx] == a.index)
			assert(ctx.color_ord[b.color_ord_idx] == b.index)
		}

		// NOTE: lrgs are removed in color order, so the adjacency stays intact
		// and a neighbor earlier in the order is already out of the graph;
		// searching the neighbor lists instead is quadratic in the degree
		remove_from_ifg :: proc(ctx: Ctx, lrg: ^bac.Lrg) {
			for adj in ctx.adj[lrg.index] {
				if ctx.lrgs[adj].color_ord_idx < lrg.color_ord_idx do continue
				ctx.lrgs[adj].degree -= edge_degree(lrg^, ctx.lrgs[adj])
			}
		}

		is_colorable :: #force_inline proc(
			ctx: Ctx,
			lrg: ^bac.Lrg,
			ready: int,
		) -> (
			yes: bool,
		) {
			return(
				bac.reg_mask_pop_count(lrg.mask) > int(lrg.degree) &&
				lrg.color_ord_idx >= u32(ready) \
			)
		}

		if failed_any do ctx.color_ord = {}

		degree_of :: proc(lrgs: []bac.Lrg, adj: []u32, lrg: bac.Lrg) -> (d: u32) {
			for a in adj do d += edge_degree(lrg, lrgs[a])
			return
		}

		edge_degree :: #force_inline proc(a, b: bac.Lrg) -> u32 {
			return u32(a.width + b.width - 1)
		}

		#reverse for co in ctx.color_ord {
			n := ifg[co]
			lrg := &lrgs[co]
			assert(lrg.parent == nil)
			spillable := admits_slots(ctx, lrg^)

			for inter in n {
				if lrgs[inter].color_ord_idx < lrg.color_ord_idx do continue
				if lrgs[inter].reg != -1 {
					bac.reg_mask_exclude_span(
						lrg.mask,
						lrg.width,
						lrgs[inter].reg,
						lrgs[inter].width,
					)
				}
			}

			if len(call_clobbers[0]) != 0 {
				clobbs := call_clobbers[0][lrg.mask.kind]
				if lrg.mask.masks[0] & clobbs != 0 {
					lrg.mask.masks[0] &= clobbs
				}
			}

			first_set, fok := bac.reg_mask_first_set(lrg.mask)
			if !fok {
				if spillable {
					lrg.out_of_slots = true
					request_slots(ctx, lrg.mask.kind)
				}
				lrg.failed_to_color = true
			} else {
				assert(first_set != -1)

				lrg.reg = i16(first_set)

				if nd := expand_node(ctx.prc, lrg.node); nd.itype == .Split {
					ilrg := get_lrg(ctx, nd.inps[0])
					if ilrg.reg != -1 && bac.reg_mask_contains(lrg.mask, ilrg.reg) {
						lrg.reg = ilrg.reg
					}
				} else {
					for out in nd.outs {
						nd := expand_node(ctx.prc, out.id)
						if nd.itype == .Split {
							ilrg := get_lrg(ctx, out.id)
							if ilrg.reg != -1 && bac.reg_mask_contains(lrg.mask, ilrg.reg) {
								lrg.reg = ilrg.reg
								break
							}
						}
					}
				}
			}
		}

		when !ODIN_DISABLE_ASSERT {
			for i in ifg {
				sum -= len(i)
			}
			assert(sum == 0)
		}

	}

	res.allocs = make([]bac.Reg, def_count, scratch)
	res.widths = make([]u8, def_count, scratch)
	for lrg, j in ctx.lrg_table {
		res.allocs[j] = {
			kind  = lrg.mask.kind,
			index = u16(lrg.reg),
		}
		res.widths[j] = lrg.width
	}

	ctx.res = res.allocs

	lrg_search :: proc(lrgs: []u32, vl: u32) -> (int, bool) {
		return arna.simd_search(lrgs, vl)
	}

	lrg_contains :: proc(lrgs: []u32, vl: u32) -> bool {
		_, ok := lrg_search(lrgs, vl)
		return ok
	}

	unify :: proc(a, b: ^bac.Lrg) -> ^bac.Lrg {
		a, b := a, b
		if a == nil do return b
		if b == nil do return a
		if a == b do return a

		a, b = find(a), find(b)
		if a == b do return a

		if a.rank < b.rank {
			a, b = b, a
		}

		b.parent = a
		a.width = max(a.width, b.width)

		intersect(a, b.mask)

		a.must_spill |= b.must_spill

		if a.rank == b.rank {
			a.rank += 1
		}

		return a
	}

	intersect :: proc(l: ^bac.Lrg, mask: bac.Reg_Mask) {
		fmt.assertf(
			l.mask.kind == mask.kind,
			"%v == %v %v",
			l.mask.kind,
			mask.kind,
			l,
		)
		assert(l.parent == nil)
		bac.reg_mask_intersection(l.mask, mask)
		if bac.reg_mask_is_empty(l.mask) {
			l.reg_conflict = true
		}
	}

	find :: proc(l: ^bac.Lrg) -> ^bac.Lrg {
		if l == nil do return nil
		if l.parent == nil do return l
		if l.parent.parent == nil do return l.parent

		cursor := l
		for cursor.parent != nil {
			assert(cursor.parent.rank > cursor.rank)
			root := cursor.parent.parent
			if root == nil do root = cursor.parent
			cursor, cursor.parent = cursor.parent, root
		}

		return cursor
	}

	ctx.pre_split_gvn = prc.gvn

	any_fails := false

	fail_count := 0

	when bac.REGLOGS {
		fmt.println()
	}

	for &lrg in lrgs[:used_lrgs_check] {
		id := lrg.node

		if lrg.fails == {} {
			assert(!bac.reg_mask_is_empty(lrg.mask))
			continue
		}

		when bac.REGLOGS {
			fmt.println("fail:", lrg, lrg.fails, get_node(prc, lrg.node).must_spill)
		}

		fail_count += 1
		any_fails = true

		ok = false

		// NOTE: the next round has enough slots, splitting would only multiply the
		// ranges competing for them
		if lrg.out_of_slots do continue

		members := collect_lrg_members(ctx, &lrg)

		if lrg.failed_to_color {
			inserted_splits := 0
			for m in members {
				is_internal := true
				for out in bac.get_outputs(prc, m) {
					if get_lrg(ctx, out.id) == &lrg do continue
					// NOTE: the Mem projection of an atomic only orders the memory, it
					// does not read the register, so none of the splits redirect it
					if get_node(prc, out.id).itype == .Mem do continue
					if get_node(prc, out.id).itype == .Split &&
					   follows_def(ctx, m, out.id) {
						continue
					}
					is_internal = false
				}

				id = m
				fnode := get_node(prc, m)

				fmt.assertf(fnode.output_count > 0, "%v", members)

				outs := slice.clone(bac.get_outputs(prc, m))

				// NOTE: a def that is cloned instead of split would otherwise keep its
				// range up to uses that are already splits, and fail the same way again
				remat := fnode.itype != .Split && should_clone(ctx, m)

				if fnode.itype != .Split {
					rload: bool
					id, rload = split_after(
						ctx,
						"sdef",
						m,
						must = is_internal,
						is_spill = true,
					)
					if rload do continue
					fnode = get_node(prc, id)
					inserted_splits += 1
				}

				for out in outs {
					out_node := get_node(prc, out.id)
					if out_node.itype == .Mem do continue

					split := id
					if !is_split_point(ctx, out_node) ||
					   (remat &&
							   id == m &&
							   int(out_node.gvn) < len(ctx.instr_placement) &&
							   !follows_def(ctx, m, out.id)) {
						split = split_before(ctx, out.id, out.idx, "suse", redirect = id)
						inserted_splits += 1
					}

					bac.set_input(prc, out.id, out.idx, split)
				}

				if fnode.output_count == 0 {
					block := get_node_block(ctx, m)
					idx :=
						slice.linear_search(block.instrs[:], id) or_else fmt.panicf("")
					ordered_remove(&block.instrs, idx)
					bac.delete_node(ctx.prc, fnode)
				}
			}

			bac.add_efficiency_stat(
				prc,
				.pressure_splits_inserted,
				inserted_splits,
				1,
			)

			continue
		}

		if lrg.killed {
			inserted_splits := 0
			kill, has_kill := ctx.kill_points[lrg.index]
			for m in members {
				mnode := expand_node(prc, m)
				redirect := m
				for out in slice.clone(mnode.outs) {
					onode := expand_node(prc, out.id)
					if onode.itype == .Mem do continue

					// NOTE: uses before the first kill in the def's block are not reached by it
					if has_kill && before_kill(ctx, m, out.id, kill) do continue

					if redirect == m {
						redirect = split_after(ctx, "kla", m)
						inserted_splits += int(redirect != m)
					}

					split := redirect
					if !is_split_point(ctx, onode) {
						split = split_before(ctx, out.id, out.idx, "klb", redirect)
						inserted_splits += int(split != redirect)
					}
					bac.set_input(prc, out.id, out.idx, split)
				}
			}

			bac.add_efficiency_stat(prc, .kill_splits_inserted, inserted_splits, 1)

			continue
		}

		if lrg.reg_conflict {
			inserted_splits := 0
			for m in members {
				split := m
				has_call_use := false
				for out in bac.get_outputs(prc, m) {
					if get_node(prc, out.id).itype in bac.CALLS {
						has_call_use = true
						break
					}
				}

				for out in slice.clone(bac.get_outputs(prc, m)) {
					if get_node(prc, out.id).itype == .Mem do continue
					if split == m {
						split = split_after(ctx, "rcd", m)
						inserted_splits += int(split != m)
					}

					splita := split
					if !is_split_point(ctx, get_node(prc, out.id)) {
						splita = split_before(
							ctx,
							out.id,
							out.idx,
							"rcu",
							redirect = split,
						)
						inserted_splits += int(splita != split)
					}

					bac.set_input(prc, out.id, out.idx, splita)
				}
			}

			bac.add_efficiency_stat(
				prc,
				.conflict_splits_inserted,
				inserted_splits,
				1,
			)

			continue
		}

		if lrg.failed_to_assign {
			inserted_splits := 0

			for m in members {
				mnode := expand_node(prc, m)
				redirect := m
				mnode.must_spill = true

				for out in slice.clone(mnode.outs) {
					onode := expand_node(prc, out.id)
					if onode.itype == .Mem do continue
					onode.must_spill = true

					if !can_spill(ctx, &lrg) {
						if redirect == m {
							redirect = split_after(
								ctx,
								"assa",
								m,
								must = onode.itype == .Phi,
							)
							get_node(ctx.prc, redirect).must_spill = true
							inserted_splits += 1
						}

						split := redirect
						if !is_split_point(ctx, onode) && onode.itype != .Phi {
							split = split_before(ctx, out.id, out.idx, "assb", redirect)
							get_node(ctx.prc, split).must_spill = true
							inserted_splits += 1
						}
						bac.set_input(prc, out.id, out.idx, split)
					}
				}
			}

			bac.add_efficiency_stat(
				prc,
				.pressure_splits_inserted,
				inserted_splits,
				1,
			)

			continue
		}
	}

	bac.add_efficiency_stat(
		prc,
		.fail_count_ratio,
		int(fail_count == 1 && round > 0),
		0,
	)

	log_lrgs(&ctx)

	assert(any_fails == !ok)

	for sc in ctx.self_conflicts.data[:ctx.self_conflicts.len] {
		sc := sc.id
		lrg := &lrgs[sc.lrg]

		scs := [?]Self_Conflict{sc, {0, sc.other, sc.node}}

		resolve: for sc in scs {
			id := sc.node
			oth := sc.other

			node := expand_node(prc, id)
			node.outs = slice.clone(node.outs)

			// NOTE: we could be using the same value multiple times, so since we
			// are at it, lets reuse the immediate split
			last_split: Node_ID

			for out in node.outs {
				onode := expand_node(prc, out.id)

				if oth == out.id && onode.itype == .Phi {
					nd := split_after(ctx, "scp", oth, must = true)
					onode = expand_node(prc, out.id)

					#reverse for oout in onode.outs[:len(onode.outs) - 1] {
						bac.set_input(ctx.prc, oout.id, oout.idx, nd)
					}

					continue resolve
				}
			}

			for inp, j in node.inps {
				if get_lrg(ctx, inp) == nil do continue

				inode := expand_node(prc, inp)

				if j != int(ctx.gmetas[node.gvn].in_place_slot) && node.itype != .Phi {
					continue
				}

				if !is_def(ctx, inode) do continue
				if inode.gvn >= ctx.pre_split_gvn {
					if get_node(prc, inp).itype == .Split {
						last_split = inp
					}
					continue
				}

				// NOTE: special case where we absolutely need to split the phi def
				// because it collides with the immediate use that outlives the loop

				inp_lrg := ctx.lrg_table[inode.gvn]
				if inp_lrg == lrg &&
				   ((inode.itype != .Split &&
							   (ctx.instr_placement[inode.gvn] !=
										   ctx.instr_placement[node.gvn] ||
									   inode.gvn != node.gvn - 1 ||
									   (inode.itype == .Phi &&
											   get_lrg(ctx, inp) == get_lrg(ctx, id) &&
											   inode.inps[2] == oth))) ||
						   inode.output_count > 1) {
					split: Node_ID
					if last_split != 0 &&
					   bac.get_inputs(prc, last_split)[0] == inp &&
					   node.itype != .Phi {
						split = last_split
					} else {
						split = split_before(ctx, id, j, "sci")
					}

					if get_node(prc, split).itype == .Split {
						last_split = split
					}

					bac.set_input(prc, id, j, split)
				}
			}

			last_split = 0
			last_split_out: Node_ID
			for out in slice.clone(node.outs) {
				onode := expand_node(prc, out.id)

				if !is_def_while_splitting(ctx, onode) do continue
				if onode.gvn >= ctx.pre_split_gvn do continue

				// NOTE: both operands are live at the use and a cloned in-place
				// operand lands in the same range again, so once that did not
				// help, only splitting the other operand separates them
				in_place := int(ctx.gmetas[onode.gvn].in_place_slot)
				if round > 0 &&
				   in_place >= 0 &&
				   out.idx != in_place &&
				   onode.inps[in_place] == oth &&
				   !is_split_point(ctx, node) &&
				   should_clone(ctx, oth) {
					bac.set_input(
						prc,
						out.id,
						out.idx,
						split_after(ctx, "scu", id, must = true),
					)
					continue
				}

				if out.idx == in_place || onode.itype == .Phi {
					split: Node_ID
					if last_split != 0 &&
					   last_split_out == out.id &&
					   onode.itype != .Phi {
						split = last_split
					} else {
						split = split_before(ctx, out.id, out.idx, "sco")
					}

					if get_node(prc, split).itype == .Split {
						last_split_out = out.id
						last_split = split
					}

					bac.set_input(prc, out.id, out.idx, split)
				}
			}
		}
	}

	//log_lrgs(&ctx)
	bac.verify_schedule_integrity(ctx.prc, ctx.sched)
	if ok {
		total_splits := 0
		redundant_splits := 0

		for &bb in sched.bbs {
			keep := len(bb.instrs) - 1
			#reverse for instr, i in bb.instrs[:keep] {
				inode := expand_node(prc, instr)

				if inode.itype == .Split {
					total_splits += 1
					redundant_splits += 1
					inp := expand_node(prc, inode.inps[0])

					src, dst := res.allocs[inode.gvn], res.allocs[inp.gvn]

					if src == dst {
						continue
					}

					if inp.output_count == 1 &&
					   0 < i &&
					   bb.instrs[i - 1] == inode.inps[0] &&
					   ctx.gmetas[inp.gvn].in_place_slot >= 0 {

						in_slot_id := inp.inps[ctx.gmetas[inp.gvn].in_place_slot]
						in_slot_node := expand_node(prc, in_slot_id)

						umask := rm_get_use(ctx, inp, ctx.gmetas[inp.gvn].in_place_slot)

						overlaps := bac.reg_mask_contains(
							umask,
							res.allocs[inode.gvn].index,
						)

						if overlaps &&
						   1 < i &&
						   bb.instrs[i - 2] == in_slot_id &&
						   in_slot_node.output_count == 1 &&
						   in_slot_node.itype == .Split {

							if res.allocs[get_node(prc, in_slot_node.inps[0]).gvn] ==
							   res.allocs[inode.gvn] {

								res.allocs[inp.gvn] = res.allocs[inode.gvn]
								res.allocs[in_slot_node.gvn] = res.allocs[inode.gvn]
								continue
							}
						}
					}

					if i + 1 < len(bb.instrs) &&
					   len(inode.outs) == 1 &&
					   inode.outs[0].id == bb.instrs[keep] {
						o := inode.outs[0]
						onode := expand_node(prc, o.id)

						umask := rm_get_use(ctx, onode, o.idx)
						overlaps := bac.reg_mask_contains(umask, res.allocs[inp.gvn].index)

						if overlaps && get_lrg(ctx, instr) != get_lrg(ctx, o.id) {
							bac.subsume(prc, inode.inps[0], instr)
							continue
						}
					}

					redundant_splits -= 1

					if int(src.index) >= ctx.ra.spill_boundary[src.kind] &&
					   int(dst.index) >= ctx.ra.spill_boundary[dst.kind] {
						res.temp_stack_slot = max(res.temp_stack_slot, src.kind + 1)
					}
				}

				keep -= 1
				bb.instrs[keep] = instr
			}

			remove_range(&bb.instrs, 0, keep)
		}

		res.temp_stack_slot -= 1

		bac.add_efficiency_stat(
			prc,
			.splits_inserted,
			total_splits,
			total_splits - redundant_splits,
		)
	}

	if ok do verify_alloc_integrity(ctx, res.allocs)

	//log_lrgs(&ctx)

	return

	assert_matching_masks :: proc(a, b: bac.Reg_Mask, node: ^bac.Node) {
		fmt.assertf(
			bac.reg_mask_intersection_pop_count(a, b) ==
			max(bac.reg_mask_pop_count(a), bac.reg_mask_pop_count(b)),
			"%v != %v %v",
			a,
			b,
			node,
		)
	}

	add_edge :: proc(edges: ^[dynamic]Edge, a, b: u32) {
		if len(edges) == cap(edges) && len(edges) >= 1 << 20 {
			dedup_edges(edges)
		}
		n := append(edges, {a = min(a, b), b = max(a, b)})
		assert(n == 1, "interference edges outgrew the allocator")
	}

	dedup_edges :: proc(edges: ^[dynamic]Edge) {
		slice.sort(edges[:])
		resize(edges, len(slice.unique(edges[:])))
	}

	rm_get_use :: proc(
		ctx: Ctx,
		node: ^bac.Node,
		#any_int pos: int,
	) -> bac.Reg_Mask {
		meta := &ctx.gmetas[node.gvn]
		idx := pos - int(meta.input_start)
		fmt.assertf(
			0 <= idx && idx < len(meta.masks),
			"%v %v %v %v",
			node,
			pos,
			meta.input_start,
			len(meta.masks),
		)
		umask_idx := meta.masks[idx]
		return bac.rm_get(ctx.ra, umask_idx)
	}

	@(disabled = ODIN_DISABLE_ASSERT)
	verify_alloc_integrity :: proc(ctx: Ctx, res: []bac.Reg) {
		ctx := ctx
		log_lrgs(&ctx)

		seen := bit_arr.init(ctx.prc.gvn)
		for &bb in ctx.sched.bbs {
			if !ODIN_DISABLE_ASSERT {
				seen_phi := false
				#reverse for instr in bb.instrs {
					inode := get_node(ctx.prc, instr)
					is_phi_or_mem := inode.itype == .Phi || inode.itype == .Mem
					fmt.assertf(!seen_phi || is_phi_or_mem, "%v", inode)
					seen_phi |= inode.itype == .Phi
				}
			}

			for instr, i in bb.instrs {
				inode := expand_node(ctx.prc, instr)
				if inode.dt <= .Mem && inode.itype == .Phi do continue

				deps := inode.inps
				if inode.itype != .Split {
					deps = data_deps(ctx, inode)
				}

				for inp, idx in deps {
					inp := inp

					block := &bb
					i := i
					if inode.itype == .Phi {
						last := bac.get_inputs(ctx.prc, inode.inps[0])[idx]
						block = get_node_block(ctx, last)
						i = len(block.instrs)
					}

					for {
						iblck := get_node_block(ctx, inp)
						if slice.contains(iblck.instrs[:], inp) do break
						innode := expand_node(ctx.prc, inp)
						assert(innode.itype == .Split)
						inp = innode.inps[0]
					}

					bit_arr.set_all(seen, value = false)

					nd := get_node(ctx.prc, inp)
					if nd.itype == .Poison do continue

					fmt.assertf(is_def(ctx, nd), "%v", nd)

					when QUADRATIC_CHECKS {
						check_blocks(ctx, res, inp, block.head, i, seen)
					}
				}
			}
		}

		check_blocks :: proc(
			ctx: Ctx,
			res: []bac.Reg,
			inp: Node_ID,
			cb: Node_ID,
			sindex: int,
			seen: bit_arr.Bit_Set,
		) {
			cbnode := expand_node(ctx.prc, cb)

			bb: ^bac.Basic_Block
			for &b in ctx.sched.bbs {
				if b.head == cb {
					bb = &b
				}
			}
			inpnode := expand_node(ctx.prc, inp)
			block, idx := get_node_block_and_idx(ctx, inp)
			if block != bb do idx = -1
			for j in idx + 1 ..< sindex {
				clobber := expand_node(ctx.prc, bb.instrs[j])
				if !is_def(ctx, clobber) do continue
				a, b := res[inpnode.gvn], res[clobber.gvn]
				aw := int(ctx.lrg_table[inpnode.gvn].width)
				bw := int(ctx.lrg_table[clobber.gvn].width)
				if a.kind == b.kind &&
				   int(a.index) < int(b.index) + bw &&
				   int(b.index) < int(a.index) + aw {
					//bac.display_graph(
					//	os.to_writer(os.stderr),
					//	ctx.prc,
					//	ctx.sched,
					//)
					fmt.assertf(
						false,
						"%v %v %v %v %v",
						inpnode.node,
						clobber.node,
						cb,
						rawptr(bb),
						rawptr(block),
					)
				}
			}

			if block == bb {
				return
			}

			for cbinp in cbnode.inps {
				if bac.is_cfg(ctx.prc, cbinp) {
					cbinode := expand_node(ctx.prc, cbinp)
					if !bit_arr.set(seen, cbinode.gvn) {
						return
					}
					b := get_node_block(ctx, cbinp)
					check_blocks(ctx, res, inp, b.head, len(b.instrs), seen)
				}
			}
		}
	}

	collect_lrg_members :: proc(ctx: Ctx, lrg: ^bac.Lrg) -> []Node_ID {
		prc := ctx.prc
		members := make([dynamic]Node_ID)
		append(&members, lrg.node)
		for i := 0; i < len(members); i += 1 {
			member := members[i]
			for out in bac.get_outputs(prc, member) {
				if get_lrg(ctx, out.id) == lrg && !slice.contains(members[:], out.id) {
					append(&members, out.id)
				}
			}
			for inp in bac.get_inputs(prc, member) {
				if inp == 0 do continue
				if get_lrg(ctx, inp) == lrg && !slice.contains(members[:], inp) {
					append(&members, inp)
				}
			}
		}
		return members[:]
	}

	follows_def :: proc(ctx: Ctx, def, use: Node_ID) -> bool {
		block, placement := get_node_block_and_idx(ctx, def)
		return(
			placement + 1 < len(block.instrs) &&
			block.instrs[placement + 1] == use \
		)
	}

	before_kill :: proc(ctx: Ctx, def, use: Node_ID, kill: [2]int) -> bool {
		unode := get_node(ctx.prc, use)
		if unode.itype == .Phi ||
		   int(unode.gvn) >= len(ctx.instr_placement) {return false}
		dnode := get_node(ctx.prc, def)
		if int(dnode.gvn) >= len(ctx.instr_placement) do return false

		block := int(ctx.instr_placement[dnode.gvn].block)
		if kill[0] != block ||
		   int(ctx.instr_placement[unode.gvn].block) != block {return false}

		_, def_idx := get_node_block_and_idx(ctx, def)
		_, use_idx := get_node_block_and_idx(ctx, use)
		return def_idx < use_idx && use_idx < kill[1]
	}

	get_lrg :: proc(ctx: Ctx, node: Node_ID, logg := false) -> ^bac.Lrg {
		node := get_node(ctx.prc, node)
		if int(node.gvn) >= len(ctx.lrg_table) {
			if logg {
				//log.error("lrg table out of bounds")
			}
			return nil
		}
		return ctx.lrg_table[node.gvn]
	}

	split_after :: proc(
		ctx: Ctx,
		name: string,
		def: Node_ID,
		must := false,
		is_spill := false,
	) -> (
		n: Node_ID,
		ok: bool,
	) #optional_ok {
		prc := ctx.prc
		fnode := expand_node(prc, def)

		if is_spill &&
		   fnode.is_load &&
		   !fnode.is_store &&
		   !is_split_point(ctx, fnode) {
			lca, ok := ctx.sched.lcas[def]
			if ok {
				pblock := get_node(ctx.prc, lca)
				blck := &ctx.sched.bbs[int(pblock.gvn) - ctx.block_base]
				cur_blck, idx := get_node_block_and_idx(ctx, def)

				assert(lca == blck.head)

				if blck != cur_blck {
					ordered_remove(&cur_blck.instrs, idx)

					idx := len(blck.instrs) - 1
					for instr, i in blck.instrs {
						inode := expand_node(ctx.prc, instr)
						if inode.is_store &&
						   1 < len(inode.inps) &&
						   inode.inps[1] == fnode.inps[1] {
							idx = i
							break
						}

						if arna.simd_containt(inode.inps, def) {
							idx = i
							break
						}
					}

					inject_at(&blck.instrs, idx, def)
					ctx.instr_placement[fnode.gvn].block =
						pblock.gvn - u32(ctx.block_base)

					return def, true
				}
			}
		}

		if !must && should_clone(ctx, def) {
			return def, false
		}

		umask := bac.rm_get(ctx.ra, ctx.gmetas[fnode.gvn].out)
		if (bac.reg_mask_first_set(umask) or_else 0) >=
		   ctx.ra.spill_boundary[prc.datatype_to_reg_kind[fnode.dt]] {
			return def, false
		}

		split := bac.add_split(prc, name, fnode.dt, def)

		block, idx := get_node_block_and_idx(ctx, def)
		for {
			nd := get_node(ctx.prc, block.instrs[idx + 1])
			if nd.itype != .Phi && nd.itype != .Mem do break
			idx += 1
		}

		inject_at(&block.instrs, idx + 1, split)

		return split, false
	}

	split_before :: proc(
		ctx: Ctx,
		id: Node_ID,
		#any_int idx: int,
		name: string,
		redirect: Node_ID = 0,
		must := false,
	) -> Node_ID {
		node := expand_node(ctx.prc, id)
		inp := redirect if redirect != 0 else node.inps[idx]
		inp_node := get_node(ctx.prc, inp)

		if !is_def_while_splitting(ctx, inp_node) do return inp

		split: Node_ID
		if !must && should_clone(ctx, inp) {
			if int(inp_node.gvn) > len(ctx.instr_placement) {
				// NOTE: means we already split this to the largest extent
				return inp
			}
			if inp_node.output_count == 1 {
				block, bidx := get_node_block_and_idx(ctx, inp)
				ordered_remove(&block.instrs, bidx)

				inp_node.gvn = ctx.prc.gvn
				ctx.prc.gvn += 1
				split = inp
			} else {
				bac.add_efficiency_stat(ctx.prc, .clones, 1)
				split = bac.clone(ctx.prc, inp)
			}
		} else {
			split = bac.add_split(ctx.prc, name, inp_node.dt, inp)
		}

		block: ^bac.Basic_Block
		bidx: int
		if node.itype == .Phi {
			last := bac.get_inputs(ctx.prc, node.inps[0])[idx - 1]
			block = get_node_block(ctx, last)
			bidx = len(block.instrs) - 1
		} else {
			block, bidx = get_node_block_and_idx(ctx, id)
		}

		inject_at(&block.instrs, bidx, split)
		return split
	}

	should_clone :: proc(ctx: Ctx, id: Node_ID) -> bool {
		prc := ctx.prc
		node := expand_node(prc, id)
		if !bac.has_flag(prc, node, .Clonable) do return false

		// Folded loads keep the memory state in the second slot, a clone could
		// read the memory after it was clobbered.
		if len(node.inps) > 1 && get_node(prc, node.inps[1]).dt == .Mem {
			return false
		}

		if int(node.gvn) >= len(ctx.instr_placement) do return true

		dmask := bac.rm_get(ctx.ra, ctx.gmetas[node.gvn].out)

		// The clone replaces the value living from the def to the use, so
		// extending at most one input over that range keeps the pressure.
		for out in node.outs {
			onode := get_node(prc, out.id)
			// NOTE: uses placed earlier this round have no metadata, refusing because
			// of them makes every later use of the def a split instead of a clone
			if int(onode.gvn) >= len(ctx.gmetas) do continue

			// A clone defines the same register class, only a split can move the
			// value into a register the use accepts.
			umeta := &ctx.gmetas[onode.gvn]
			midx := out.idx - int(umeta.input_start)
			if 0 <= midx && midx < len(umeta.masks) {
				umask := bac.rm_get(ctx.ra, umeta.masks[midx])
				if !bac.reg_mask_intersects(dmask, umask) do return false
			}

			extended := 0
			for inp in node.inps {
				if inp == 0 do continue
				inode := get_node(prc, inp)
				if bac.has_flag(prc, inode, .Clonable) do continue
				if !is_def_while_splitting(ctx, inode) do continue
				extended += int(!is_live_at_use(ctx, inp, id, out))
			}
			if extended > 1 do return false
		}

		return true
	}

	is_live_at_use :: proc(
		ctx: Ctx,
		val, def: Node_ID,
		use: bac.Node_Output,
	) -> bool {
		prc := ctx.prc
		unode := expand_node(prc, use.id)
		if int(unode.gvn) >= len(ctx.instr_placement) do return false

		block_idx: u32
		use_idx: int
		if unode.itype == .Phi {
			last := bac.get_inputs(prc, unode.inps[0])[use.idx - 1]
			block_idx = ctx.instr_placement[get_node(prc, last).gvn].block
			use_idx = len(ctx.sched.bbs[block_idx].instrs) - 1
		} else {
			block_idx = ctx.instr_placement[unode.gvn].block
			_, use_idx = get_node_block_and_idx(ctx, use.id)
		}

		vnode := get_node(prc, val)
		if lrg := get_lrg(ctx, val); lrg != nil {
			liveouts := &ctx.blocks[block_idx].liveouts
			i, ok := liveouts_find(liveouts, lrg.index)
			if ok && liveouts.data.id[i].node == val do return true
		}

		block := &ctx.sched.bbs[block_idx]
		for out in bac.get_outputs(prc, vnode) {
			if out.id == def do continue
			onode := get_node(prc, out.id)
			if onode.itype == .Phi do continue
			if int(onode.gvn) >= len(ctx.instr_placement) do continue
			if ctx.instr_placement[onode.gvn].block != block_idx do continue
			oidx := arna.simd_search(block.instrs[:], out.id) or_continue
			if oidx >= use_idx do return true
		}

		return false
	}

	get_node_block :: #force_inline proc(
		ctx: Ctx,
		node: Node_ID,
	) -> ^bac.Basic_Block {
		node := get_node(ctx.prc, node)
		fmt.assertf(
			int(node.gvn) < len(ctx.instr_placement),
			"%v %v",
			len(ctx.instr_placement[:]),
			node,
		)
		return &ctx.sched.bbs[ctx.instr_placement[node.gvn].block]
	}

	get_node_block_and_idx :: proc(
		ctx: Ctx,
		id: Node_ID,
	) -> (
		block: ^bac.Basic_Block,
		idx: int,
	) {
		block = get_node_block(ctx, id)
		idx = arna.simd_search(block.instrs[:], id) or_else fmt.panicf("%v", id)
		return
	}

	forward_lrg :: proc(
		prc: ^bac.Proc,
		lrg: ^bac.Lrg,
		lrg_table: []^bac.Lrg,
	) -> Node_ID {
		id := lrg.node
		fnode := get_node(prc, id)
		fouts := bac.get_outputs(prc, fnode)

		if fnode.itype == .Split && fnode.output_count == 1 {
			sid := fouts[0].id
			snode := get_node(prc, sid)
			if int(snode.gvn) >= len(lrg_table) do return id
			if lrg_table[snode.gvn] != lrg do return id
			id = sid
		}

		return id
	}

	@(disabled = !bac.REGLOGS)
	log_lrgs :: proc(ctx: ^Ctx) {
		sb: strings.Builder

		append(&sb.buf, "\n")

		context.user_ptr = ctx
		bac.display_graph(
			strings.to_writer(&sb),
			ctx.prc,
			ctx.sched,
			prefix = prefix,
		)

		prefix :: proc(w: io.Writer, instr: ^bac.Node, bb: bac.Basic_Block) {
			when !fmt.NO_FMT {
				ctx := (^Ctx)(context.user_ptr)
				if is_def_while_splitting(ctx^, instr) && len(ctx.lrg_table) != 0 {
					lrg := get_lrg(ctx^, bac.get_node_id(ctx.prc, instr))
					if lrg == nil {
						return
					}
					fmt.wprintf(w, "%v:", lrg.mask)
					bac.ansi_start(w, lrg.index)
					fmt.wprintf(w, "%3i", lrg.index)
					bac.ansi_end(w)
					if len(ctx.res) != 0 {
						fmt.wprintf(w, " %02i ", ctx.res[instr.gvn].index)
					} else {
						fmt.wprint(w, "       ")
					}
				} else {
					fmt.wprint(w, "                            ")
				}
			}
		}

		when bac.REGLOGS {
			fmt.eprintln(string(sb.buf[:]))
		}
	}

	is_def :: proc(ctx: Ctx, node: ^bac.Node) -> bool {
		return bac.is_def(ctx.gmetas[node.gvn])
	}

	is_def_while_splitting :: proc(ctx: Ctx, node: ^bac.Node) -> bool {
		return node.gvn >= ctx.pre_split_gvn || is_def(ctx, node)
	}

	// Clones placed this round are not in the placement tables yet, they are
	// revisited with fresh liveness next round.
	is_split_point :: proc(ctx: Ctx, node: ^bac.Node) -> bool {
		return node.itype == .Split || node.gvn >= ctx.pre_split_gvn
	}

	is_data_dep :: proc(
		ctx: Ctx,
		inode: bac.Expanded_Node,
		#any_int idx: int,
	) -> bool {
		return bac.is_data_dep(ctx.gmetas[inode.gvn], inode, idx)
	}

	data_deps :: proc(ctx: Ctx, inode: bac.Expanded_Node) -> []Node_ID {
		return bac.data_deps(ctx.gmetas[inode.gvn], inode)
	}
}

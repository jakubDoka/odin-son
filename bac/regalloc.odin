package bac

import "../utils/bit_arr"
import "../utils/fmt"
import "base:intrinsics"
import "core:slice"

REGLOGS :: #config(REGLOGS, false)

Reg_Kind :: distinct u16

Reg :: bit_field u16 {
	index: u16      | 12,
	kind:  Reg_Kind | 4,
}

// TODO: this can be a single pointer
Reg_Mask :: struct {
	masks:      [^]i64,
	kind:       Reg_Kind,
	bit_length: u32,
}

CALLS :: bit_set[Node_Type]{.Call, .Set, .Copy}

reg_mask_clone :: proc(rm: Reg_Mask) -> (res: Reg_Mask) {
	res = rm
	res.masks = raw_data(slice.clone(rm.masks[:rm.bit_length / MASK_SIZE]))
	return
}

reg_mask_set :: proc(rm: Reg_Mask, #any_int index: u32, value := true) {
	fmt.assertf(index < rm.bit_length, "%v < %v", index, rm.bit_length)
	if value {
		rm.masks[index / MASK_SIZE] |= 1 << uint(index % MASK_SIZE)
	} else {
		rm.masks[index / MASK_SIZE] &= ~(1 << uint(index % MASK_SIZE))
	}
}

reg_mask_first_set :: proc(rm: Reg_Mask) -> (int, bool) {
	for i in 0 ..< rm.bit_length / MASK_SIZE {
		if rm.masks[i] != 0 {
			return int(i) * MASK_SIZE +
				int(intrinsics.count_trailing_zeros(rm.masks[i])),
				true
		}
	}
	return -1, false
}

reg_mask_last_set :: proc(rm: Reg_Mask) -> (int, bool) {
	for i in 0 ..< rm.bit_length / MASK_SIZE {
		ri := rm.bit_length / MASK_SIZE - i - 1
		if rm.masks[ri] != 0 {
			return int(ri) * MASK_SIZE +
				MASK_SIZE -
				int(intrinsics.count_leading_zeros(rm.masks[ri])) -
				1,
				true
		}
	}
	return -1, false
}

reg_mask_first_common_set :: proc(a, b: Reg_Mask) -> (int, bool) {
	assert(a.bit_length == b.bit_length)
	for i in 0 ..< a.bit_length / MASK_SIZE {
		inter := a.masks[i] & b.masks[i]
		if inter != 0 {
			return int(i) * MASK_SIZE + int(intrinsics.count_trailing_zeros(inter)),
				true
		}
	}
	return -1, false
}

reg_mask_pop_count :: proc(rm: Reg_Mask) -> (count: int) {
	for i in 0 ..< rm.bit_length / MASK_SIZE {
		count += int(intrinsics.count_ones(rm.masks[i]))
	}
	return
}

reg_mask_intersection_pop_count :: proc(
	a: Reg_Mask,
	b: Reg_Mask,
) -> (
	count: int,
) {
	assert(a.bit_length == b.bit_length)
	for i in 0 ..< a.bit_length / MASK_SIZE {
		count += int(intrinsics.count_ones(a.masks[i] & b.masks[i]))
	}
	return
}

reg_mask_intersects :: proc(a, b: Reg_Mask) -> bool {
	if a.kind != b.kind do return false
	assert(a.bit_length == b.bit_length)
	for i in 0 ..< a.bit_length / MASK_SIZE {
		if a.masks[i] & b.masks[i] != 0 do return true
	}
	return false
}

reg_mask_intersection :: proc(a, b: Reg_Mask) {
	ml := min(a.bit_length, b.bit_length) / MASK_SIZE
	if a.kind != b.kind do ml = 0
	for i in 0 ..< ml {
		a.masks[i] &= b.masks[i]
	}
	for i in ml ..< a.bit_length / MASK_SIZE {
		a.masks[i] = 0
	}
}

reg_mask_is_empty :: proc(mask: Reg_Mask) -> bool {
	for i in 0 ..< mask.bit_length / MASK_SIZE {
		if mask.masks[i] != 0 do return false
	}
	return true
}

reg_mask_contains :: proc(bset: Reg_Mask, #any_int index: u32) -> bool {
	assert(index < bset.bit_length)
	return bset.masks[index / MASK_SIZE] & (1 << uint(index % MASK_SIZE)) != 0
}

// TODO: these things are inefficient, we should do exponential widening. These
// shift+or loops are compiling into some vectorized mess nobody understands.

reg_mask_spans_intersect :: proc(
	a: Reg_Mask,
	#any_int awidth: uint,
	b: Reg_Mask,
	#any_int bwidth: uint,
) -> bool {
	if a.kind != b.kind do return false
	assert(a.bit_length == b.bit_length)

	aprev, bprev: u64
	for i in 0 ..< a.bit_length / MASK_SIZE {
		aw, bw := u64(a.masks[i]), u64(b.masks[i])
		if occupied(aw, aprev, awidth) & occupied(bw, bprev, bwidth) != 0 {
			return true
		}
		aprev, bprev = aw, bw
	}
	return false

	occupied :: proc(word, prev: u64, width: uint) -> (res: u64) {
		res = word
		for k in 1 ..< width do res |= word << k | prev >> (MASK_SIZE - k)
		return
	}
}

reg_mask_exclude_span :: proc(
	rm: Reg_Mask,
	#any_int width: int,
	#any_int reg: int,
	#any_int reg_width: int,
) {
	for i in max(reg - width + 1, 0) ..< min(reg + reg_width, int(rm.bit_length)) {
		reg_mask_set(rm, i, false)
	}
}

reg_word_forbidden_bases :: proc(word: i64, #any_int width: uint) -> i64 {
	res := u64(word)
	for k in 1 ..< width do res |= u64(word) >> k
	return i64(res)
}

Regalloc_Spec :: struct {
	datatype_to_reg_kind: [Node_Datatype]Reg_Kind,
	spill_boundary:       []int,
	collect_meta:         proc(
		prc: ^Proc,
		ra: ^Regalloc,
		sched: ^Schedule,
	) -> (
		slots: []Regalloc_Node_Meta,
		def_count: int,
	),
}

Param_Spec :: struct {
	dt:   Node_Datatype,
	size: i32,
}

Regalloc_Mode :: enum {
	with_scan,
	with_coloring,
}

Regalloc :: struct {
	using spec:   ^Regalloc_Spec,
	using cc:     ^Call_Conv,
	using rms:    RM_Interner,
	param_specs:  []Param_Spec,
	cc_table:     []Call_Conv,
	// NOTE: a round that ran out of stack slots asks for wider masks
	min_mask_len: u32,
}

ensure_cc :: proc(ra: ^Regalloc, table: []Call_Conv) {
	if ra.cc_table == nil {
		ra.cc_table = table
	}
	if ra.cc == nil {
		ra.cc = &ra.cc_table[0]
	}
}

Regalloc_Output :: struct {
	allocs:          []Reg,
	widths:          []u8,
	temp_stack_slot: Reg_Kind,
	computed:        bool,
}

RM_Interner :: struct {
	slots:    []#soa[]SS_Entry([^]i64),
	lens:     []int,
	mask_len: u32,
}

rm_hash :: proc(data: []i64) -> u8 {
	h: u64 = cast(u64)len(data)

	for x in data {
		h ~= transmute(u64)x
		h *= 0x9e3779b185ebca87
		h ~= h >> 32
	}

	return max(u8(h), 1)
}

rm_get :: proc(interner: ^RM_Interner, idx: RM_Intern_Idx) -> Reg_Mask {
	assert(idx != INVALID_RM_INDEX)
	return {
		masks = interner.slots[idx.kind][idx.index].id,
		bit_length = interner.mask_len,
		kind = idx.kind,
	}
}

rm_intern_slice :: proc(
	interner: ^RM_Interner,
	#any_int kind: Reg_Kind,
	masks: []i64,
) -> RM_Intern_Idx {
	return rm_intern(
		interner,
		{
			kind = kind,
			masks = raw_data(masks),
			bit_length = u32(len(masks)) * MASK_SIZE,
		},
	)
}

rm_intern_single :: proc(interner: ^RM_Interner, reg: Reg) -> RM_Intern_Idx {
	mask := Reg_Mask {
		masks      = raw_data(make([]i64, interner.mask_len / MASK_SIZE)),
		kind       = reg.kind,
		bit_length = interner.mask_len,
	}
	reg_mask_set(mask, reg.index)
	return rm_intern(interner, mask)
}

// NOTE: interned indices are already held by the node metas. Stack slots are
// interchangeable, so a mask admitting every encodable slot admits new ones.
rm_interner_widen :: proc(ra: ^Regalloc, mask_len: u32) {
	assert(mask_len % MASK_SIZE == 0 && mask_len > ra.mask_len)
	fmt.assertf(
		mask_len <= 1 << 12,
		"the frame needs more than the %v slots a Reg can index",
		1 << 12,
	)

	for slot, kind in ra.slots {
		for i in 0 ..< ra.lens[kind] {
			old := Reg_Mask{slot.id[i], Reg_Kind(kind), ra.mask_len}
			all_slots := true
			for reg in ra.spill_boundary[kind] ..< int(ra.mask_len) {
				all_slots &= reg_mask_contains(old, reg)
			}

			wide := make([]i64, mask_len / MASK_SIZE)
			copy(wide, old.masks[:ra.mask_len / MASK_SIZE])
			if all_slots {
				slice.fill(wide[ra.mask_len / MASK_SIZE:], -1)
			}

			slot[i] = {rm_hash(wide), raw_data(wide)}
		}
	}

	ra.mask_len = mask_len
}

rm_intern :: proc(interner: ^RM_Interner, mask: Reg_Mask) -> RM_Intern_Idx {
	assert(mask.bit_length == interner.mask_len)

	masks := mask.masks[:mask.bit_length / MASK_SIZE]
	hash := rm_hash(masks)

	slot := &interner.slots[mask.kind]
	ln := &interner.lens[mask.kind]

	ex, ok := find(slot^, hash, masks)
	if ok do return {index = ex, kind = mask.kind}

	if ln^ == len(slot) {
		grow_search_space(slot, len(slot) + size_of(Intern_Vec), context.allocator)
	}

	slot[ln^] = {hash, mask.masks}
	ln^ += 1

	return {index = ln^ - 1, kind = mask.kind}

	find :: proc(
		l: #soa[]SS_Entry([^]i64),
		hash: u8,
		mask: []i64,
	) -> (
		int,
		bool,
	) {
		iter := simd_iter_from(l.hash[:len(l)], hash)
		for idx in simd_iter_next(&iter) {
			if slice.equal(l.id[idx][:len(mask)], mask) do return idx, true
		}
		return -1, false
	}
}

INVALID_RM_INDEX :: RM_Intern_Idx(max(u16))

RM_Intern_Idx :: bit_field u16 {
	index: int      | 12,
	kind:  Reg_Kind | 4,
}

rm_dup :: #force_inline proc(msks: []RM_Intern_Idx) -> []RM_Intern_Idx {
	return slice.clone(msks)
}

// TODO: compress this
Regalloc_Node_Meta :: struct {
	masks:         []RM_Intern_Idx,
	clobbers:      []i64,
	out:           RM_Intern_Idx,
	in_place_slot: i32,
	input_start:   u16,
	// NOTE: masks of wide values hold legal base registers, zero means one
	width:         u8,
}

regalloc_collect_meta :: #force_inline proc(
	prc: ^Proc,
	ra: ^Regalloc,
	sched: ^Schedule,
	meta_of: proc(
		_: ^Proc,
		_: ^Regalloc,
		_: Expanded_Node,
	) -> Regalloc_Node_Meta,
) -> (
	slots: []Regalloc_Node_Meta,
	def_count: int,
) {
	ra.rms.slots = make(type_of(ra.rms.slots), len(ra.spill_boundary))
	ra.rms.lens = make(type_of(ra.rms.lens), len(ra.spill_boundary))

	slots = make([]Regalloc_Node_Meta, int(prc.gvn) - len(sched.bbs))
	rev_count := int(prc.gvn) - len(sched.bbs)

	when !ODIN_DISABLE_ASSERT {
		seen := bit_arr.init(prc.gvn)
	}

	idx := 1
	for bb, j in sched.bbs {
		get_node(prc, bb.head).gvn = u32(len(slots) + j)
		for instr in bb.instrs {
			inode := expand_node(prc, instr)
			when !ODIN_DISABLE_ASSERT {
				fresh := bit_arr.set(seen, inode.gvn)
				fmt.assertf(fresh, "%v", inode)
			}

			inode.gvn = u32(idx)
			idx += 1

			meta := meta_of(prc, ra, inode)

			if meta.out == INVALID_RM_INDEX {
				rev_count -= 1
				inode.gvn = u32(rev_count)
			} else {
				inode.gvn = u32(def_count)
				def_count += 1
			}

			slots[inode.gvn] = meta
			slots[inode.gvn].width = max(meta.width, 1)
			slots[inode.gvn].in_place_slot -= 1
			if slots[inode.gvn].in_place_slot >= 0 {
				slots[inode.gvn].in_place_slot += i32(slots[inode.gvn].input_start)
			}
		}
	}

	if ra.min_mask_len > ra.mask_len do rm_interner_widen(ra, ra.min_mask_len)

	return
}

is_def :: #force_inline proc(meta: Regalloc_Node_Meta) -> bool {
	return meta.out != INVALID_RM_INDEX
}

is_data_dep :: proc(
	meta: Regalloc_Node_Meta,
	inode: Expanded_Node,
	#any_int idx: int,
) -> bool {
	if idx < int(meta.input_start) do return false
	if idx >= min(len(meta.masks) + int(meta.input_start), len(inode.inps)) {
		return false
	}
	return true
}

data_deps :: proc(
	meta: Regalloc_Node_Meta,
	inode: Expanded_Node,
) -> []Node_ID {
	assert(int(meta.input_start) <= len(inode.inps))
	len := min(len(meta.masks), len(inode.inps) - int(meta.input_start))
	return inode.inps[meta.input_start:][:len]
}

MASK_SIZE :: size_of(i64) * 8

Lrg_Meta :: bit_field u32 {
	index:      u32  | 23,
	rank:       u8   | 8,
	must_spill: bool | 1,
}

Lrg_Fail :: enum int {
	Killed,
	Failed_To_Color,
	Failed_To_Assign,
	Reg_Conflict,
	Self_Conflict,
	Pushed_Out,
}

Lrg_Fails :: bit_field u8 {
	killed:           bool | 1,
	failed_to_color:  bool | 1,
	failed_to_assign: bool | 1,
	reg_conflict:     bool | 1,
	self_conflict:    bool | 1,
	pushed_out:       bool | 1,
	out_of_slots:     bool | 1,
}

Lrg :: struct {
	node:          Node_ID,
	using _:       Lrg_Meta,
	mask:          Reg_Mask,
	parent:        ^Lrg,
	// TODO: this should go into meta instead of the index
	using fails:   Lrg_Fails,
	width:         u8,
	reg:           i16,
	color_ord_idx: u32,
	degree:        u32,
}

Slrg_ID :: distinct int

Slrg :: struct {
	start: int,
	end:   int,
	lrg:   ^Lrg,
}

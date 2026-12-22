package bac_intel_xelp
import bac ".."
Reg_Kind :: bac.Reg_Kind
Class_Flag :: bac.Class_Flag
import "base:intrinsics"// NOTE: this file is generated, see: /home/mlokis/personal/odin/odinc2/vendored/odin-son/bac/meta2/meta2.odin(51:3)

@(tag = "api", rodata, export, link_name = "bac_intel_xelp_SPEC")SPEC := bac.Node_Spec{
	datatype_to_reg_kind = {.Void = 0, .Mem = 0, .I8 = 0, .I16 = 0, .I32 = 0, .I64 = 0, .F32 = 0, .F64 = 0, .V128 = 0, .V256 = 0, .V512 = 0},
	spill_boundary = {128, 4},
	collect_meta = collect_meta,
	emit_proc = emit_proc,
	peep = peep,
	post_schedule_peep = post_schedule_peep,
	inheritance_table = intrinsics.concatenate(bac.INHERITANCE_TABLE, []u16{
		0b100, // Inv
		0b100, // Value_Eq
		0b100, // Value_Ne
		0b100, // Value_Le
		0b100, // Value_Lt
		0b100, // Value_Gt
		0b100, // Value_Ge
		0b100, // Value_U_Lt
		0b100, // Value_U_Gt
		0b100, // Value_U_Le
		0b100, // Value_U_Ge
		0b10000000, // Extract_Lane
		0b100, // Pair_Undef
		0b10000000, // Insert_Half
		0b100, // Store_A64
		0b100, // Lane_Sequence
		0b100, // Mul_Lo16
		0b100, // Mul_Hi16
	}),
	node_extra_sizes = intrinsics.concatenate(bac.NODE_EXTRA_SIZES, []u8{
		0, // Inv -> No_Extra
		0, // Value_Eq -> No_Extra
		0, // Value_Ne -> No_Extra
		0, // Value_Le -> No_Extra
		0, // Value_Lt -> No_Extra
		0, // Value_Gt -> No_Extra
		0, // Value_Ge -> No_Extra
		0, // Value_U_Lt -> No_Extra
		0, // Value_U_Gt -> No_Extra
		0, // Value_U_Le -> No_Extra
		0, // Value_U_Ge -> No_Extra
		1, // Extract_Lane -> Tup
		0, // Pair_Undef -> No_Extra
		1, // Insert_Half -> Tup
		0, // Store_A64 -> No_Extra
		0, // Lane_Sequence -> No_Extra
		0, // Mul_Lo16 -> No_Extra
		0, // Mul_Hi16 -> No_Extra
	}),
	node_flags = intrinsics.concatenate(bac.NODE_FLAGS, []bac.Class_Flags{
		{Class_Flag.Interned}, // Inv
		{Class_Flag.Interned}, // Value_Eq
		{Class_Flag.Interned}, // Value_Ne
		{Class_Flag.Interned}, // Value_Le
		{Class_Flag.Interned}, // Value_Lt
		{Class_Flag.Interned}, // Value_Gt
		{Class_Flag.Interned}, // Value_Ge
		{Class_Flag.Interned}, // Value_U_Lt
		{Class_Flag.Interned}, // Value_U_Gt
		{Class_Flag.Interned}, // Value_U_Le
		{Class_Flag.Interned}, // Value_U_Ge
		{Class_Flag.Interned}, // Extract_Lane
		{Class_Flag.Clonable}, // Pair_Undef
		{}, // Insert_Half
		{Class_Flag.Store}, // Store_A64
		{Class_Flag.Interned}, // Lane_Sequence
		{Class_Flag.Interned}, // Mul_Lo16
		{Class_Flag.Interned}, // Mul_Hi16
	}),
	node_extra_types = ({}) when #config(NO_FMT, false) else (intrinsics.concatenate(bac.NODE_EXTRA_TYPES, []typeid{
		bac.No_Extra,
		bac.No_Extra,
		bac.No_Extra,
		bac.No_Extra,
		bac.No_Extra,
		bac.No_Extra,
		bac.No_Extra,
		bac.No_Extra,
		bac.No_Extra,
		bac.No_Extra,
		bac.No_Extra,
		bac.Tup,
		bac.No_Extra,
		bac.Tup,
		bac.No_Extra,
		bac.No_Extra,
		bac.No_Extra,
		bac.No_Extra,
	})),
	node_kind = nil when #config(NO_FMT, false) else Node_Type,
}

Node_Type :: enum u16 {
	Nil,
	Entry,
	Then,
	Else,
	Region,
	Loop,
	Call_End,
	End,
	Dbg_Sym_Decl,
	Dbg_Sym_Update,
	Dbg_Scope,
	If,
	Jump,
	Trap,
	Call,
	Always,
	Return,
	Poison,
	Mem,
	Split_Mem,
	Merge_Mem,
	Sym,
	Local,
	Global,
	Param,
	Ret,
	Phi,
	CInt,
	Add,
	Sub,
	And,
	Or,
	Xor,
	Eq,
	Ne,
	Le,
	Lt,
	Gt,
	Ge,
	U_Lt,
	U_Gt,
	U_Le,
	U_Ge,
	Shl,
	Shr,
	U_Shr,
	Mul,
	Div,
	U_Div,
	Rem,
	U_Rem,
	U_Mul_Hi,
	Split,
	Local_Addr,
	Global_Addr,
	Proc_Addr,
	Copy,
	Set,
	Store,
	Load,
	Read,
	Write,
	Atomic_Load,
	Atomic_Store,
	Atomic_Rmw,
	Atomic_Cas,
	Fence,
	Neg,
	Not,
	Cast,
	Conv,
	U_Conv,
	Splat,
	Ctz,
	Popcnt,
	Simd_Extract_Lsbs,
	Simd_Extract_Msbs,
	Simd_Reduce_Add_Bisect,
	Select,
	Thread_Id,
	Lane_Id,
	Uniform_Addr,
	Inv,
	Value_Eq,
	Value_Ne,
	Value_Le,
	Value_Lt,
	Value_Gt,
	Value_Ge,
	Value_U_Lt,
	Value_U_Gt,
	Value_U_Le,
	Value_U_Ge,
	Extract_Lane,
	Pair_Undef,
	Insert_Half,
	Store_A64,
	Lane_Sequence,
	Mul_Lo16,
	Mul_Hi16,
}

collect_meta :: proc(ctx: ^bac.Proc,
	ra: ^bac.Regalloc, sched: ^bac.Schedule) -> ([]bac.Regalloc_Node_Meta, int) {
	return bac.regalloc_collect_meta(ctx, ra, sched, meta_of)
}


inherit_idx_of :: #force_inline proc($T: typeid) -> u8 {
	when false {}
	else when T == bac.Atomic {return 9}
	else when T == bac.CInt {return 8}
	else when T == bac.Call {return 4}
	else when T == bac.Cfg {return 0}
	else when T == bac.Dbg_Sym {return 3}
	else when T == bac.Global {return 6}
	else when T == bac.Local {return 5}
	else when T == bac.No_Extra {return 2}
	else when T == bac.Region {return 1}
	else when T == bac.Tup {return 7}
	else {#panic(`the passed type is not subclass of anything`)}
}
#assert(size_of(bac.Atomic) % bac.PRECISION == 0)
#assert(size_of(bac.CInt) % bac.PRECISION == 0)
#assert(size_of(bac.Call) % bac.PRECISION == 0)
#assert(size_of(bac.Cfg) % bac.PRECISION == 0)
#assert(size_of(bac.Dbg_Sym) % bac.PRECISION == 0)
#assert(size_of(bac.Global) % bac.PRECISION == 0)
#assert(size_of(bac.Local) % bac.PRECISION == 0)
#assert(size_of(bac.No_Extra) % bac.PRECISION == 0)
#assert(size_of(bac.Region) % bac.PRECISION == 0)
#assert(size_of(bac.Tup) % bac.PRECISION == 0)

@(rodata) GRF_MASK := [?]i64{transmute(i64)u64(0xfffffffffffffffe), transmute(i64)u64(0xff3fffffffffffff)}
GRF_MASK_IDX :: bac.RM_Intern_Idx{index = 0, kind = 0}
@(rodata) GRF_MASKS := [6]bac.RM_Intern_Idx{0 ..< 6 = GRF_MASK_IDX}

@(rodata) GRF_PAIR_MASK := [?]i64{transmute(i64)u64(0xfffffffffffffffe), transmute(i64)u64(0x7f1fffffffffffff)}
GRF_PAIR_MASK_IDX :: bac.RM_Intern_Idx{index = 1, kind = 0}
@(rodata) GRF_PAIR_MASKS := [6]bac.RM_Intern_Idx{0 ..< 6 = GRF_PAIR_MASK_IDX}

@(rodata) FLAG_MASK := [?]i64{transmute(i64)u64(0x000000000000000f), transmute(i64)u64(0x0000000000000000)}
FLAG_MASK_IDX :: bac.RM_Intern_Idx{index = 0, kind = 1}
@(rodata) FLAG_MASKS := [6]bac.RM_Intern_Idx{0 ..< 6 = FLAG_MASK_IDX}

seed_rm_interner :: proc(ra: ^bac.Regalloc) {
	ra.mask_len = MASK_SIZE
	bac.rm_intern_slice(ra, 0, GRF_MASK[:])
	bac.rm_intern_slice(ra, 0, GRF_PAIR_MASK[:])
	bac.rm_intern_slice(ra, 1, FLAG_MASK[:])
}

xtype :: #force_inline proc(node: bac.Expanded_Node) -> Node_Type {
	return Node_Type(node.rtype)
}

xextra :: #force_inline proc(
	prc: ^bac.Proc,
	node: ^bac.Node,
	$T: typeid,
) -> ^T {
	if prc.inheritance_table[node.rtype] & (1 << inherit_idx_of(T)) == 0 {
		return nil
	}
	return (^T)(&node.extra)
}

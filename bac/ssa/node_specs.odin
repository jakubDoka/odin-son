package bac_ssa
import bac ".."
Reg_Kind :: bac.Reg_Kind
Class_Flag :: bac.Class_Flag
import "base:intrinsics"// NOTE: this file is generated, see: /home/mlokis/personal/odin/odinc2/vendored/odin-son/bac/meta2/meta2.odin(29:3)

@(tag = "api", rodata, export, link_name = "bac_ssa_SPEC")SPEC := bac.Node_Spec{
	datatype_to_reg_kind = {.Void = 0, .Mem = 0, .I8 = 0, .I16 = 0, .I32 = 0, .I64 = 0, .F32 = 0, .F64 = 0, .V128 = 0, .V256 = 0, .V512 = 0},
	spill_boundary = {},
	sccp_compute = sccp_compute,
	emit_proc = emit_proc,
	peep = peep,
	post_schedule_peep = post_schedule_peep,
	inheritance_table = intrinsics.concatenate(bac.INHERITANCE_TABLE, []u16{
		0b10000000000, // Scope
		0b100, // Lazy_Phi
		0b100000000000, // Mem_Scaffold
	}),
	node_extra_sizes = intrinsics.concatenate(bac.NODE_EXTRA_SIZES, []u8{
		1, // Scope -> Scope
		0, // Lazy_Phi -> No_Extra
		1, // Mem_Scaffold -> Mem_Scaffold
	}),
	node_flags = intrinsics.concatenate(bac.NODE_FLAGS, []bac.Class_Flags{
		{}, // Scope
		{}, // Lazy_Phi
		{}, // Mem_Scaffold
	}),
	node_extra_types = ({}) when #config(NO_FMT, false) else (intrinsics.concatenate(bac.NODE_EXTRA_TYPES, []typeid{
		Scope,
		bac.No_Extra,
		Mem_Scaffold,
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
	Local_Scope,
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
	Scope,
	Lazy_Phi,
	Mem_Scaffold,
}

@(tag = "api")
add_scope :: #force_inline proc(prc: ^bac.Proc, name: string, cfg: bac.Node_ID) -> (_id: bac.Node_ID) {
	return bac.add_raw(prc, name, u16(Node_Type.Scope), .Void, {cfg}, extra = &Scope{
	})
}
add_lazy_phi :: #force_inline proc(prc: ^bac.Proc, name: string, dt: bac.Node_Datatype, reg: bac.Node_ID, lhs: bac.Node_ID) -> (_id: bac.Node_ID) {
	return bac.add_raw(prc, name, u16(Node_Type.Lazy_Phi), dt, {reg, lhs}, meta = {extra_capacity = 1,})
}
add_mem_scaffold :: #force_inline proc(prc: ^bac.Proc, name: string, prev: bac.Node_ID, direct_to: bac.Node_ID, id: u32) -> (_id: bac.Node_ID) {
	return bac.add_raw(prc, name, u16(Node_Type.Mem_Scaffold), .Mem, {prev, direct_to}, extra = &Mem_Scaffold{
		id = id,
	})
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
	else when T == Mem_Scaffold {return 11}
	else when T == bac.No_Extra {return 2}
	else when T == bac.Region {return 1}
	else when T == Scope {return 10}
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
#assert(size_of(Mem_Scaffold) % bac.PRECISION == 0)
#assert(size_of(bac.No_Extra) % bac.PRECISION == 0)
#assert(size_of(bac.Region) % bac.PRECISION == 0)
#assert(size_of(Scope) % bac.PRECISION == 0)
#assert(size_of(bac.Tup) % bac.PRECISION == 0)

stype :: #force_inline proc(node: bac.Expanded_Node) -> Node_Type {
	return Node_Type(node.rtype)
}

sextra :: #force_inline proc(
	prc: ^bac.Proc,
	node: ^bac.Node,
	$T: typeid,
) -> ^T {
	if prc.inheritance_table[node.rtype] & (1 << inherit_idx_of(T)) == 0 {
		return nil
	}
	return (^T)(&node.extra)
}

package bac_wasm
import bac ".."

Reg_Kind :: bac.Reg_Kind

Class_Flag :: bac.Class_Flag

import "base:intrinsics"// NOTE: this file is generated, see: /home/mlokis/personal/odin/odinc2/vendored/odin-son/bac/meta2/meta2.odin(177:3)

@(tag = "api", rodata, export, link_name = "bac_wasm_SPEC")SPEC := bac.Node_Spec{
	datatype_to_reg_kind = {.Void = 0, .Mem = 0, .I8 = 1, .I16 = 1, .I32 = 1, .I64 = 0, .F32 = 3, .F64 = 2, .V128 = 4, .V256 = 0, .V512 = 0},
	spill_boundary = {64, 64, 64, 64, 64, 64},
	collect_meta = collect_meta,
	pre_regalloc_hook = pre_regalloc_hook,
	emit_proc = emit_proc,
	peep = peep,
	post_schedule_peep = post_schedule_peep,
	inheritance_table = intrinsics.concatenate(bac.INHERITANCE_TABLE, []u16{
		0b10000000000, // WASM_Store
		0b10000000000, // WASM_Load
		0b100, // Get_Local
		0b100, // Set_Local
		0b100, // Tee_Local
		0b100, // Drop
		0b100, // Stub
		0b100000000000, // Extract_Lane_U
		0b100, // WASM_Shl
		0b100, // WASM_Shr
		0b100, // WASM_U_Shr
		0b10000000000, // WASM_Read
		0b10000000000, // WASM_Write
		0b10000000000, // WASM_Atomic_Load
		0b10000000000, // WASM_Atomic_Store
		0b10000000000, // WASM_Atomic_Rmw
		0b10000000000, // WASM_Atomic_Cas
	}),
	node_extra_sizes = intrinsics.concatenate(bac.NODE_EXTRA_SIZES, []u8{
		2, // WASM_Store -> Mem_Op
		2, // WASM_Load -> Mem_Op
		0, // Get_Local -> No_Extra
		0, // Set_Local -> No_Extra
		0, // Tee_Local -> No_Extra
		0, // Drop -> No_Extra
		0, // Stub -> No_Extra
		1, // Extract_Lane_U -> Lane_Op
		0, // WASM_Shl -> No_Extra
		0, // WASM_Shr -> No_Extra
		0, // WASM_U_Shr -> No_Extra
		2, // WASM_Read -> Mem_Op
		2, // WASM_Write -> Mem_Op
		2, // WASM_Atomic_Load -> Mem_Op
		2, // WASM_Atomic_Store -> Mem_Op
		2, // WASM_Atomic_Rmw -> Mem_Op
		2, // WASM_Atomic_Cas -> Mem_Op
	}),
	node_flags = intrinsics.concatenate(bac.NODE_FLAGS, []bac.Class_Flags{
		{Class_Flag.Store}, // WASM_Store
		{Class_Flag.Load}, // WASM_Load
		{}, // Get_Local
		{}, // Set_Local
		{}, // Tee_Local
		{}, // Drop
		{}, // Stub
		{}, // Extract_Lane_U
		{}, // WASM_Shl
		{}, // WASM_Shr
		{}, // WASM_U_Shr
		{Class_Flag.Store}, // WASM_Read
		{Class_Flag.Store}, // WASM_Write
		{Class_Flag.Store}, // WASM_Atomic_Load
		{Class_Flag.Store}, // WASM_Atomic_Store
		{Class_Flag.Store}, // WASM_Atomic_Rmw
		{Class_Flag.Store}, // WASM_Atomic_Cas
	}),
	node_extra_types = ({}) when #config(NO_FMT, false) else (intrinsics.concatenate(bac.NODE_EXTRA_TYPES, []typeid{
		Mem_Op,
		Mem_Op,
		bac.No_Extra,
		bac.No_Extra,
		bac.No_Extra,
		bac.No_Extra,
		bac.No_Extra,
		Lane_Op,
		bac.No_Extra,
		bac.No_Extra,
		bac.No_Extra,
		Mem_Op,
		Mem_Op,
		Mem_Op,
		Mem_Op,
		Mem_Op,
		Mem_Op,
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
	WASM_Store,
	WASM_Load,
	Get_Local,
	Set_Local,
	Tee_Local,
	Drop,
	Stub,
	Extract_Lane_U,
	WASM_Shl,
	WASM_Shr,
	WASM_U_Shr,
	WASM_Read,
	WASM_Write,
	WASM_Atomic_Load,
	WASM_Atomic_Store,
	WASM_Atomic_Rmw,
	WASM_Atomic_Cas,
}

collect_meta :: proc(ctx: ^bac.Proc,
	ra: ^bac.Regalloc, sched: ^bac.Schedule) -> ([]bac.Regalloc_Node_Meta, int) {
	return bac.regalloc_collect_meta(ctx, ra, sched, meta_of)
}

add_extract_lane_u :: #force_inline proc(prc: ^bac.Proc, name: string, dt: bac.Node_Datatype, vec: bac.Node_ID, laneidx: u32, lane: bac.Lane_Type = {}) -> (_id: bac.Node_ID) {
	return bac.add_raw(prc, name, u16(Node_Type.Extract_Lane_U), dt, {vec}, extra = &Lane_Op{
		laneidx = laneidx,
	}, meta = {lane = lane,})
}

inherit_idx_of :: #force_inline proc($T: typeid) -> u8 {
	when false {}
	else when T == bac.Atomic {return 9}
	else when T == bac.CInt {return 8}
	else when T == bac.Call {return 4}
	else when T == bac.Cfg {return 0}
	else when T == bac.Dbg_Sym {return 3}
	else when T == bac.Global {return 6}
	else when T == Lane_Op {return 11}
	else when T == bac.Local {return 5}
	else when T == Mem_Op {return 10}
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
#assert(size_of(Lane_Op) % bac.PRECISION == 0)
#assert(size_of(bac.Local) % bac.PRECISION == 0)
#assert(size_of(Mem_Op) % bac.PRECISION == 0)
#assert(size_of(bac.No_Extra) % bac.PRECISION == 0)
#assert(size_of(bac.Region) % bac.PRECISION == 0)
#assert(size_of(bac.Tup) % bac.PRECISION == 0)

wtype :: #force_inline proc(node: bac.Expanded_Node) -> Node_Type {
	return Node_Type(node.rtype)
}

wextra :: #force_inline proc(
	prc: ^bac.Proc,
	node: ^bac.Node,
	$T: typeid,
) -> ^T {
	if prc.inheritance_table[node.rtype] & (1 << inherit_idx_of(T)) == 0 {
		return nil
	}
	return (^T)(&node.extra)
}

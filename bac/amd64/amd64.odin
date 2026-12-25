package bac_amd64

import bac ".."
import "../../utils/arna"
import "../../utils/bit_arr"
import "../../utils/fmt"
import "base:intrinsics"
import "core:math"
import "core:mem"
import "core:slice"

Reg :: bac.Reg
Node_ID :: bac.Node_ID
emit :: bac.emit
expand_node :: bac.expand_node
get_node :: bac.get_node
reg_of :: bac.reg_of
mount_sloc :: bac.mount_sloc
next_sloc :: bac.next_sloc

NOOP_REX :: 0b0100_0000

NO_INDEX :: RSP

RK_GENERAL :: Reg_Kind(0)
RK_VECTOR :: Reg_Kind(1)
RK_COUNT :: 2

VEC_BANK :: u16(RK_VECTOR) << 12
XMM0 :: Reg(VEC_BANK | 0)
XMM1 :: Reg(VEC_BANK | 1)
XMM2 :: Reg(VEC_BANK | 2)
XMM3 :: Reg(VEC_BANK | 3)
XMM4 :: Reg(VEC_BANK | 4)
XMM5 :: Reg(VEC_BANK | 5)
XMM6 :: Reg(VEC_BANK | 6)
XMM7 :: Reg(VEC_BANK | 7)
XMM8 :: Reg(VEC_BANK | 8)
XMM9 :: Reg(VEC_BANK | 9)
XMM10 :: Reg(VEC_BANK | 10)
XMM11 :: Reg(VEC_BANK | 11)
XMM12 :: Reg(VEC_BANK | 12)
XMM13 :: Reg(VEC_BANK | 13)
XMM14 :: Reg(VEC_BANK | 14)
XMM15 :: Reg(VEC_BANK | 15)

RAX :: Reg(0)
RCX :: Reg(1)
RDX :: Reg(2)
RBX :: Reg(3)
RSP :: Reg(4)
RBP :: Reg(5)
RSI :: Reg(6)
RDI :: Reg(7)
R8 :: Reg(8)
R9 :: Reg(9)
R10 :: Reg(10)
R11 :: Reg(11)
R12 :: Reg(12)
R13 :: Reg(13)
R14 :: Reg(14)
R15 :: Reg(15)
FLAGS :: Reg(GPA_REG_COUNT)
RIP :: RBP

GPA_REG_COUNT :: 16
MASK_SIZE :: bac.MASK_SIZE

AMD64_CFI_SPEC :: bac.Cfi_Spec {
	cfa_reg            = 7, // rsp
	return_addr_reg    = 16,
	initial_cfa_offset = 8,
	code_align         = 1,
	data_align         = -8,
}

//* Large parameters (> 16 bytes) will be implicitly passed by pointer
//* Multiple return values are handled as the following
//  * If all of the return value can be passed in a register if they were
//  treated as a struct, they will
//  * If they cannot, then the values are treated separately with everything
//  but the last value being passed by pointer after the input parameters
//    * The end value is then treated as the "normal" return value according to
//    the calling conventioN
// * The `context` pointer is then the last parameter to the procedure
// arguments

AMD64_SYSTEMV_CC :: 0
AMD64_LINUX_SYSCALL_CC :: 1

@(tag = "api", rodata, export, link_name = "bac_amd64_OPT_HINTS")
OPT_HINTS := bac.Opt_Config {
	select_types    = {.I8, .I16, .I32, .I64},
	min_ctz_type    = .I16,
	min_popcnt_type = .I16,
	native_rmw      = {.Exchange, .Add, .Sub},
	native_rmw_void = {.Exchange, .Add, .Sub, .And, .Or, .Xor},
}

@(tag = "api", rodata, export, link_name = "bac_amd64_CC_TABLE")
CC_TABLE := [?]bac.Call_Conv {
	AMD64_SYSTEMV_CC = {
		callee_saved = {{RBX, RBP, R12, R13, R14, R15}, {}},
		caller_saved = {
			{RAX, RCX, RDX, RSI, RDI, R8, R9, R10, R11, FLAGS},
			{
				XMM0,
				XMM1,
				XMM2,
				XMM3,
				XMM4,
				XMM5,
				XMM6,
				XMM7,
				XMM8,
				XMM9,
				XMM10,
				XMM11,
				XMM12,
				XMM13,
				XMM14,
				XMM15,
			},
		},
		args = {
			{RDI, RSI, RDX, RCX, R8, R9},
			{XMM0, XMM1, XMM2, XMM3, XMM4, XMM5, XMM6, XMM7},
		},
		rets = {{RAX, RDX}, {XMM0, XMM1}},
		red_zone_size = 128,
		cfi_spec = AMD64_CFI_SPEC,
		stack_pointer = RSP,
	},
	AMD64_LINUX_SYSCALL_CC = {
		callee_saved = {
			{RBX, RDX, RDI, RSI, RBP, R8, R9, R10, R12, R13, R14, R15},
			{},
		},
		caller_saved = {{RAX, RCX, R11, FLAGS}, {}},
		args = {{RAX, RDI, RSI, RDX, R10, R8, R9}, {}},
		rets = {{RAX}, {}},
		is_syscall = true,
		cfi_spec = AMD64_CFI_SPEC,
	},
}

Instr_Info :: struct {
	opcode: u8,
	ext:    u8,
}

SPEC_NOT_PRESENT :: (#load("node_specs.odin", string) or_else "") == ""

when SPEC_NOT_PRESENT {
	Reg_Kind :: bac.Reg_Kind

	inherit_idx_of :: proc($T: typeid) -> u8 {return 0}

	Node_Type :: enum u16 {
		AMD64_Add,
		AMD64_Sub,
		AMD64_And,
		AMD64_Or,
		AMD64_Xor,
		AMD64_Eq,
		AMD64_Ne,
		AMD64_Le,
		AMD64_Lt,
		AMD64_Gt,
		AMD64_Ge,
		AMD64_U_Lt,
		AMD64_U_Gt,
		AMD64_U_Le,
		AMD64_U_Ge,
		AMD64_Shl,
		AMD64_Shr,
		AMD64_U_Shr,
		AMD64_Mul,
		AMD64_Div,
		AMD64_Lea,
		AMD64_Load,
		AMD64_Store,
		AMD64_Neg,
		AMD64_Not,
		AMD64_Mul8,
		AMD64_Fma_213,
		AMD64_Pcmpeq,
		AMD64_Padd,
		AMD64_Psub,
		AMD64_Pshufd,
		AMD64_Pshuflw,
		AMD64_Psadbw,
		AMD64_Packsswb,
		AMD64_Pshufb,
		AMD64_Pextr,
		AMD64_Atomic_Load,
		AMD64_Atomic_Store,
		AMD64_Xchg,
		AMD64_Xadd,
		AMD64_Cmpxchg,
	}
}

@(rodata)
SPILL_SLOT_SIZE := [RK_COUNT]i32 {
	RK_GENERAL = 8,
	RK_VECTOR  = 16,
}

Mem_Mode :: enum u8 {
	None,
	Dest,
	Src,
}

Mem_Op :: struct {
	imm:      i32,
	dis:      i32,
	scale:    u8,
	using mt: bit_field u8 {
		signed:   bool              | 1,
		mem_mode: Mem_Mode          | 2,
		dt:       bac.Node_Datatype | 4,
		locked:   bool              | 1,
	},
	aux:      u8,
}

MEM_OPS :: bit_set[Node_Type] {
	.AMD64_Load,
	.AMD64_Store,
	.AMD64_Atomic_Load,
	.AMD64_Atomic_Store,
	.AMD64_Xchg,
	.AMD64_Xadd,
	.AMD64_Cmpxchg,
}

BIN_OP_OFFSET :: transmute(u16)(i16(Node_Type.AMD64_Add) -
	i16(bac.Node_Type.Add))

UN_OP_OFFSET :: transmute(u16)(i16(Node_Type.AMD64_Neg) -
	i16(bac.Node_Type.Neg))

peep :: proc(ctx: bac.Peep_Ctx, node: $N/bac.Expanded_Node) -> Maybe(Node_ID) {
	node := node

	addr_add_offset :: proc(
		prc: ^bac.Proc,
		node: bac.Expanded_Node,
	) -> (
		base: Node_ID,
		off: int,
		ok: bool,
	) {
		if atype(node) != .AMD64_Add do return
		return node.inps[0], int(aextra(prc, node, Mem_Op).imm), true
	}

	id := bac.get_node_id(ctx, node)

	rhs_const: ^bac.CInt
	val_const: ^bac.CInt

	slots := [2]^^bac.CInt{&rhs_const, &val_const}
	idxs := [2]int{1, 3}

	for idx, i in idxs {
		slot := slots[i]
		if idx < len(node.inps) {
			slot^ = bac.get_extra(ctx, node.inps[idx], bac.CInt)
			if slot^ != nil {
				clamped := i64(i32(slot^.value))
				nd := get_node(ctx, node.inps[idx])
				if clamped != slot^.value || nd.dt >= .F64 {slot^ = nil}
			}
		}
	}

	base, index: Node_ID
	scale: i32
	displacement: i32
	stack_base: bool

	has_own_index :=
		atype(node) in MEM_OPS && aextra(ctx, node, Mem_Op).scale != 0

	if 2 < len(node.inps) {
		nbase, ndisplacement := bac.base_and_offset(
			ctx,
			node.inps[2],
			addr_add_offset,
		)
		if int(i32(ndisplacement)) == ndisplacement {
			base, displacement = nbase, i32(ndisplacement)
		}

		bnode := expand_node(ctx, nbase)
		if atype(bnode) == .AMD64_Lea {
			mem_op := aextra(ctx, bnode, Mem_Op)
			scale = i32(mem_op.scale)
			overflowed: bool
			displacement, overflowed = intrinsics.overflow_add(
				displacement,
				mem_op.dis,
			)
			assert(!overflowed)

			index = bnode.inps[1]
			base = bnode.inps[0]
			nbase = base
		}

		bnode = expand_node(ctx, nbase)
		if bnode.itype == .Local_Addr {
			base = bnode.inps[0]
			stack_base = true
		} else if bnode.itype == .Global_Addr &&
		   index == 0 &&
		   !has_own_index &&
		   !bac.is_thread_local_global(ctx, bnode.inps[0]) {
			base = bnode.inps[0]
			stack_base = true
		} else {
			stack_base =
				bnode.itype == .Local || (bnode.itype == .Global && index == 0)
		}
	}

	mem_op := aextra(ctx, node, Mem_Op)

	if atype(node) == .Add && node.dt in bac.FLOAT_DTS {
		lhs := expand_node(ctx, node.inps[0])
		rhs := expand_node(ctx, node.inps[1])

		if rhs.itype == .Mul && rhs.dt == node.dt {
			lhs, rhs = rhs, lhs
		}

		rhs_id := bac.get_node_id(ctx, rhs)
		if lhs.itype == .Mul && lhs.dt == node.dt {
			return make_node(
				ctx,
				id,
				u16(Node_Type.AMD64_Fma_213),
				{lhs.inps[0], lhs.inps[1], rhs_id},
				{},
			)
		}
	}

	#partial matchx: switch atype(node) {
	case .Shl ..= .U_Shr:
		if node.dt not_in bac.INT_DTS do break matchx
		count := node.inps[1]
		count_dt := get_node(ctx, count).dt
		constant := bac.get_extra(ctx, count, bac.CInt)
		bits := i64(bac.DT_SIZE[node.dt] * 8)
		if constant != nil {
			assert(constant.value != 0)
			if u64(constant.value) >= u64(bits) {
				if node.itype != .Shr do return bac.add_c_int(ctx, "shzero", node.dt, 0)
				_, shifted := add_node(
					ctx,
					"shsign",
					.AMD64_Shr,
					node.dt,
					node.inps[:1],
					{imm = i32(bits - 1)},
				)
				return shifted
			}
			return make_node(
				ctx,
				id,
				node.rtype + BIN_OP_OFFSET,
				node.inps[:1],
				{imm = i32(constant.value)},
			)
		}
		if node.dt < .I32 {
			ext := bac.add_un_op(
				ctx,
				"shwide",
				node.itype == .Shr ? .Conv : .U_Conv,
				.I32,
				node.inps[0],
			)
			shift := bac.add_bin_op(
				ctx,
				"shwide",
				bac.Bin_Op(node.itype),
				.I32,
				ext,
				count,
			)
			bac.worklist_add(ctx, ctx.worklist, shift)
			return bac.add_un_op(ctx, "shnarrow", .U_Conv, node.dt, shift)
		}
		in_range := bac.add_bin_op(
			ctx,
			"shrange",
			.U_Lt,
			.I8,
			count,
			bac.add_c_int(ctx, "shwidth", count_dt, bits),
		)
		bac.worklist_add(ctx, ctx.worklist, in_range)
		_, shift := add_node(
			ctx,
			"shnative",
			Node_Type(node.rtype + BIN_OP_OFFSET),
			node.dt,
			node.inps,
		)
		fallback := bac.add_c_int(ctx, "shzero", node.dt, 0)
		if node.itype == .Shr {
			_, fallback = add_node(
				ctx,
				"shsign",
				.AMD64_Shr,
				node.dt,
				node.inps[:1],
				{imm = i32(bits - 1)},
			)
		}
		guard := bac.add_select(ctx, "shguard", node.dt, shift, fallback, in_range)
		bac.worklist_add(ctx, ctx.worklist, guard)
		return guard
	case .Simd_Extract_Lsbs:
		// NOTE: every byte of a comparison mask is all ones or all zeros
		inp := expand_node(ctx, node.inps[0])
		is_mask :=
			.Eq <= inp.itype && inp.itype <= .U_Ge || atype(inp) == .AMD64_Pcmpeq
		// NOTE: a narrower compare lane does not fill the wider extracted lane
		is_mask &&= bac.LANE_SIZE[inp.lane] >= bac.LANE_SIZE[node.lane]
		msbs: Node_ID
		if is_mask && inp.dt == .V128 {
			msbs = bac.add_un_op(
				ctx,
				"msbs",
				.Simd_Extract_Msbs,
				node.dt,
				node.inps[0],
				lane = node.lane,
			)
		} else {
			msbs = bac.lsbs_to_msbs(ctx, node)
		}
		bac.worklist_add(ctx, ctx.worklist, msbs)
		return msbs
	case .Simd_Extract_Msbs:
		if node.lane != .I16 do break matchx
		// NOTE: there is no word movmsk, saturating the words to bytes keeps the
		// signs and the zero half keeps the bits above the lane count clear
		zero := bac.add_c_int(ctx, "zro", .V128, 0)
		bytes := add_amd64_packsswb(ctx, "packsswb", .V128, node.inps[0], zero)
		return bac.add_un_op(
			ctx,
			"msbs",
			.Simd_Extract_Msbs,
			node.dt,
			bytes,
			lane = .I8,
		)
	case .Conv, .U_Conv:
		inp := expand_node(ctx, node.inps[0])
		assert(inp.dt != node.dt)
		if inp.dt in bac.INT_DTS && node.dt in bac.INT_DTS {
			break matchx
		}
		if atype(node) == .Conv ||
		   (inp.dt in bac.FLOAT_DTS && node.dt in bac.FLOAT_DTS) {
			break matchx
		}
		if inp.dt in bac.FLOAT_DTS {
			assert(node.dt in bac.INT_DTS)
			wide := bac.add_un_op(ctx, "uftw", .Conv, .I64, node.inps[0])
			if node.dt != .I64 {
				return bac.add_un_op(ctx, "uftc", .U_Conv, node.dt, wide)
			}

			_, high := add_node(ctx, "ufti", .AMD64_U_Shr, .I64, {wide}, {imm = 63})
			bits_dt: bac.Node_Datatype = inp.dt == .F64 ? .I64 : .I32
			delta := high
			if bits_dt == .I32 {
				delta = bac.add_un_op(ctx, "uftc", .U_Conv, .I32, delta)
			}
			_, delta = add_node(
				ctx,
				"ufte",
				.AMD64_Shl,
				bits_dt,
				{delta},
				{imm = inp.dt == .F64 ? 52 : 23},
			)
			delta = bac.add_un_op(ctx, "uftb", .Cast, inp.dt, delta)
			_, adjusted := add_node(
				ctx,
				"ufta",
				.AMD64_Psub,
				inp.dt,
				{node.inps[0], delta},
			)
			half := bac.add_un_op(ctx, "ufth", .Conv, .I64, adjusted)
			result := bac.add_bin_op(ctx, "uftr", .Shl, .I64, half, high)
			bac.worklist_add(ctx, ctx.worklist, result)
			return result
		}

		assert(node.dt in bac.FLOAT_DTS)
		assert(inp.dt == .I64)
		if inp.itype == .U_Conv && bac.DT_SIZE[get_node(ctx, inp.inps[0]).dt] < 8 {
			return bac.add_un_op(ctx, "ufcv", .Conv, node.dt, node.inps[0])
		}

		_, high := add_node(
			ctx,
			"ufhi",
			.AMD64_U_Shr,
			.I64,
			{node.inps[0]},
			{imm = 63},
		)
		shifted := bac.add_bin_op(ctx, "ufsh", .U_Shr, .I64, node.inps[0], high)
		bac.worklist_add(ctx, ctx.worklist, shifted)
		sticky := bac.add_bin_op(ctx, "ufst", .And, .I64, node.inps[0], high)
		rounded := bac.add_bin_op(ctx, "ufrd", .Or, .I64, shifted, sticky)
		converted := bac.add_un_op(ctx, "ufcv", .Conv, node.dt, rounded)

		bits_dt: bac.Node_Datatype = node.dt == .F64 ? .I64 : .I32
		delta := high
		if bits_dt == .I32 {
			delta = bac.add_un_op(ctx, "ufdc", .U_Conv, .I32, delta)
		}
		_, delta = add_node(
			ctx,
			"ufde",
			.AMD64_Shl,
			bits_dt,
			{delta},
			{imm = node.dt == .F64 ? 52 : 23},
		)
		delta = bac.add_un_op(ctx, "ufdb", .Cast, node.dt, delta)
		_, res := add_node(ctx, "ufrs", .AMD64_Padd, node.dt, {converted, delta})
		return res
	case .CInt:
		cnst: ^bac.CInt = bac.get_extra(ctx, node, bac.CInt)
		if node.dt in bac.FLOAT_DTS && cnst.value != 0 {
			global := bac.c_int_as_global(ctx, node)

			cmem := bac.get_or_add_const_mem(ctx)
			_, cid := add_node(
				ctx,
				node.name,
				.AMD64_Load,
				node.dt,
				{0, cmem, global},
				{dt = node.dt},
			)
			return cid
		}
	case .Splat:
		inp := expand_node(ctx, node.inps[0])
		assert(inp.dt == .I8 || inp.dt == .I16 || inp.dt == .I32)

		vec := bac.add_un_op(ctx, "elem", .Cast, .V128, node.inps[0])
		#partial switch inp.dt {
		case .I32:
			_, splat := add_node(ctx, "pshufd", .AMD64_Pshufd, node.dt, {vec})
			return splat
		case .I8:
			zero := bac.add_c_int(ctx, "zro", node.dt, 0)

			pnode, pshufb := add_node(
				ctx,
				"pshufb",
				.AMD64_Pshufb,
				node.dt,
				{vec, zero},
			)

			return pshufb
		case .I16:
			_, words := add_node(ctx, "pshuflw", .AMD64_Pshuflw, node.dt, {vec})
			_, splat := add_node(ctx, "pshufd", .AMD64_Pshufd, node.dt, {words})
			return splat
		case:
			fmt.panicf("TODO: %v %v", node, inp)
		}
	case .Simd_Reduce_Add_Bisect:
		inp := expand_node(ctx, node.inps[0])
		fmt.assertf(inp.dt == .V128, "%v %v", node, inp)

		#partial switch node.lane {
		case .I8:
			_, pshufd := add_node(
				ctx,
				"pshufd",
				.AMD64_Pshufd,
				inp.dt,
				{node.inps[0]},
				{aux = 0b11101110},
			)

			add := bac.add_bin_op(
				ctx,
				"radd",
				.Add,
				inp.dt,
				pshufd,
				node.inps[0],
				lane = node.lane,
			)
			zero := bac.add_c_int(ctx, "zro", inp.dt, 0)

			psadbw := add_amd64_psadbw(ctx, "psadbw", inp.dt, add, zero)
			get_node(ctx, psadbw).lane = node.lane

			return bac.add_un_op(ctx, "sum", .Cast, .I8, psadbw)
		case .I16:
			_, pshufd := add_node(
				ctx,
				"pshufd",
				.AMD64_Pshufd,
				inp.dt,
				{node.inps[0]},
				{aux = 0b11101110},
			)

			add := bac.add_bin_op(
				ctx,
				"radd",
				.Add,
				inp.dt,
				pshufd,
				node.inps[0],
				lane = node.lane,
			)

			_, pshufd2 := add_node(
				ctx,
				"pshufd",
				.AMD64_Pshufd,
				inp.dt,
				{node.inps[0]},
				{aux = 0b01010101},
			)

			add2 := bac.add_bin_op(
				ctx,
				"radd",
				.Add,
				inp.dt,
				pshufd2,
				add,
				lane = node.lane,
			)

			_, lhs := add_node(
				ctx,
				"pextrw",
				.AMD64_Pextr,
				node.dt,
				{add2},
				{aux = 1},
			)
			rhs := bac.add_un_op(ctx, "rhs", .Cast, node.dt, add2)
			return bac.add_bin_op(ctx, "sum", .Add, node.dt, lhs, rhs)
		case .I32:
			_, pshufd := add_node(
				ctx,
				"pshufd",
				.AMD64_Pshufd,
				inp.dt,
				{node.inps[0]},
				{aux = 0b11101110},
			)

			add := bac.add_bin_op(
				ctx,
				"radd",
				.Add,
				inp.dt,
				pshufd,
				node.inps[0],
				lane = node.lane,
			)

			_, lhs := add_node(
				ctx,
				"pextrd",
				.AMD64_Pextr,
				node.dt,
				{add},
				{aux = 1},
			)
			rhs := bac.add_un_op(ctx, "rhs", .Cast, node.dt, add)
			return bac.add_bin_op(ctx, "sum", .Add, node.dt, lhs, rhs)
		case .I64:
			_, lhs := add_node(
				ctx,
				"pextrq",
				.AMD64_Pextr,
				node.dt,
				{node.inps[0]},
				{aux = 1},
			)
			rhs := bac.add_un_op(ctx, "rhs", .Cast, .I64, node.inps[0])
			return bac.add_bin_op(ctx, "sum", .Add, node.dt, lhs, rhs)
		case:
			fmt.panicf("TODO: %v", node.lane)
		}
	case .Add ..= .Xor, .Eq ..= .U_Ge, .Mul:
		op_dt := bac.operation_datatype(ctx.prc, node)
		if op_dt not_in bac.INT_DTS do break matchx
		if node.dt == .I8 && node.itype == .Mul {
			node.rtype = u16(Node_Type.AMD64_Mul8)
			return id
		}

		if node.dt == .V128 && node.itype == .Eq {
			node.rtype = u16(Node_Type.AMD64_Pcmpeq)
			return id
		}

		if rhs_const != nil {
			return make_node(
				ctx,
				id,
				node.rtype + BIN_OP_OFFSET,
				node.inps[:1],
				{imm = i32(rhs_const.value)},
			)
		}

		indexify: if node.itype == .Add {
			rhs := expand_node(ctx, node.inps[1])

			ascale: i32 = 1
			aindex := node.inps[1]

			if atype(rhs) == .AMD64_Mul {
				ascale = aextra(ctx, rhs, Mem_Op).imm
				aindex = rhs.inps[0]
			} else if rhs.itype == .Mul {
				arhs_const := bac.get_extra(ctx, rhs.inps[1], bac.CInt)
				if arhs_const != nil &&
				   i64(i32(arhs_const.value)) == arhs_const.value {
					ascale = i32(arhs_const.value)
					aindex = rhs.inps[0]
				}
			}

			if ascale > 8 || !math.is_power_of_two(int(ascale)) {
				break indexify
			}

			if get_node(ctx, aindex).itype == .CInt do break indexify

			abase, offset := bac.base_and_offset(ctx, node.inps[0], addr_add_offset)
			if int(i32(offset)) == offset {
				displacement = i32(offset)
			}

			bnode := expand_node(ctx, abase)
			if bnode.itype == .Local_Addr {
				abase = bnode.inps[0]
				stack_base = true
			}

			if ascale == 1 && !stack_base && displacement == 0 {
				break indexify
			}

			return make_node(
				ctx,
				id,
				u16(Node_Type.AMD64_Lea),
				{abase, aindex},
				{scale = u8(ascale), dis = displacement},
			)
		}
	// NOTE: a volatile access is the plain mov of a relaxed atomic, the atomic
	// nodes keep it on the memory thread and out of the folded memory operands
	case .Load, .Read, .Atomic_Load:
		kind := node.itype == .Load ? Node_Type.AMD64_Load : .AMD64_Atomic_Load
		load_inps := [4]Node_ID{node.inps[0], node.inps[1], base, index}
		res := make_node(
			ctx,
			id,
			u16(kind),
			load_inps[:3 + int(scale != 0)],
			{dis = displacement, scale = u8(scale), dt = node.dt},
		)

		bac.worklist_add(ctx, ctx.worklist, res)
		return res
	case .Store, .Write, .Atomic_Store:
		immediate: i32
		inps := [5]Node_ID{node.inps[0], node.inps[1], base, node.inps[3], index}
		count := 4
		vl := get_node(ctx, node.inps[3])

		kind := Node_Type.AMD64_Store
		if node.itype == .Write do kind = .AMD64_Atomic_Store
		if node.itype == .Atomic_Store {
			kind = .AMD64_Atomic_Store

			order := bac.get_extra(ctx, node, bac.Atomic).order
			if order == .Sequentially_Consistent {
				fmt.assertf(vl.dt in bac.INT_DTS, "%v", node)

				// NOTE: a mov can be reordered with later loads, the implicitly
				// locked xchg can not
				_, xchg := add_node(
					ctx,
					node.name,
					.AMD64_Xchg,
					vl.dt,
					inps[:4 + int(scale != 0)],
					{dis = displacement, scale = u8(scale), dt = vl.dt},
				)
				bac.worklist_add(ctx, ctx.worklist, xchg)
				return bac.add_mem(ctx, "xchgm", xchg)
			}
		}

		if val_const != nil {
			immediate = i32(val_const.value)
			inps[3] = index
			count = 3
		}
		count += int(scale != 0)

		res := make_node(
			ctx,
			id,
			u16(kind),
			inps[:count],
			{dis = displacement, imm = immediate, scale = u8(scale), dt = vl.dt},
		)

		bac.worklist_add(ctx, ctx.worklist, res)
		return res
	case .Atomic_Rmw:
		op := bac.get_extra(ctx, node, bac.Atomic).op
		vl := get_node(ctx, node.inps[3])
		inps := [5]Node_ID{node.inps[0], node.inps[1], base, node.inps[3], index}
		fmt.assertf(vl.dt in bac.INT_DTS, "%v", node)

		discarded := true
		for out in node.outs {
			discarded &&= get_node(ctx, out.id).itype == .Mem
		}

		@(static, rodata)
		LOCKED_OPS := #partial [bac.Atomic_Op]Node_Type {
			.Add = .AMD64_Add,
			.Sub = .AMD64_Sub,
			.And = .AMD64_And,
			.Or  = .AMD64_Or,
			.Xor = .AMD64_Xor,
		}

		if discarded && LOCKED_OPS[op] != .Nil {
			// NOTE: the worklist lives in the current scratch and grows as we edit
			context.allocator, _ = arna.scrath(ctx.temps, context.allocator)
			outs := slice.clone(node.outs)

			immediate: i32
			count := 4
			if val_const != nil {
				immediate = i32(val_const.value)
				inps[3] = index
				count = 3
			}
			count += int(scale != 0)

			lnode, locked := add_node(
				ctx,
				node.name,
				LOCKED_OPS[op],
				.Mem,
				inps[:count],
				{
					dis = displacement,
					imm = immediate,
					scale = u8(scale),
					dt = vl.dt,
					mem_mode = .Dest,
					locked = true,
				},
			)
			lnode.is_store = true

			for out in outs {
				bac.peep_subsume(ctx, locked, out.id)
			}
			return nil
		}

		kind := Node_Type.AMD64_Xadd
		#partial switch op {
		case .Exchange:
			kind = .AMD64_Xchg
		case .Sub:
			inps[3] = bac.add_un_op(ctx, "xsubn", .Neg, vl.dt, node.inps[3])
			bac.worklist_add(ctx, ctx.worklist, inps[3])
		case .Add:
		case:
			fmt.panicf("the ssa peeps should have expanded: %v", node)
		}

		return make_node(
			ctx,
			id,
			u16(kind),
			inps[:4 + int(scale != 0)],
			{dis = displacement, scale = u8(scale), dt = node.dt},
		)
	case .Atomic_Cas:
		fmt.assertf(node.dt in bac.INT_DTS, "%v", node)
		inps := [6]Node_ID {
			node.inps[0],
			node.inps[1],
			base,
			node.inps[3],
			node.inps[4],
			index,
		}
		return make_node(
			ctx,
			id,
			u16(Node_Type.AMD64_Cmpxchg),
			inps[:5 + int(scale != 0)],
			{dis = displacement, scale = u8(scale), dt = node.dt},
		)
	case .AMD64_Store, .AMD64_Load, .AMD64_Atomic_Load ..= .AMD64_Cmpxchg:
		changed := false

		if scale != 0 && mem_op.scale != 0 {
			break matchx
		}

		if scale != 0 {
			bac.connect(ctx, id, index)
			mem_op.scale = u8(scale)
			node = expand_node(ctx, id)
			changed = true
		}

		swap_out_imm :: proc(ctx: bac.Peep_Ctx, node: bac.Expanded_Node) {
			id := bac.get_node_id(ctx, node)
			outs := bac.get_outputs(ctx, node.inps[4])
			oi :=
				slice.linear_search(
					outs,
					bac.Node_Output{idx = 4, id = id},
				) or_else fmt.panicf("")
			outs[oi].idx = 3
			node.inps[3], node.inps[4] = node.inps[4], node.inps[3]
		}

		mem_op.dis += displacement

		changed |= node.inps[2] != base
		bac.set_input(ctx, id, 2, base)

		widen_load: if atype(node) == .AMD64_Load &&
		   node.dt < .I64 &&
		   mem_op.dt == node.dt {
			dominant: bac.Node_Type
			wide: bac.Node_Datatype
			for out in node.outs {
				onode := get_node(ctx, out.id)
				if onode.dt not_in bac.INT_DTS do break widen_load
				if bac.DT_SIZE[onode.dt] <= bac.DT_SIZE[node.dt] do break widen_load
				if dominant != {} {
					if dominant != onode.itype || wide != onode.dt do break widen_load
				}
				dominant = onode.itype
				wide = onode.dt
			}

			if dominant == .Conv || dominant == .U_Conv {
				context.allocator, _ = arna.scrath(ctx.temps)
				outs := slice.clone(node.outs)
				mem_op.dt = node.dt
				node.dt = wide
				mem_op.signed = dominant == .Conv
				for out in outs {
					bac.peep_subsume(ctx, id, out.id)
				}
				changed = true
			}
		}

		if atype(node) == .AMD64_Store &&
		   3 + int(mem_op.scale != 0) < len(node.inps) {
			val := expand_node(ctx, node.inps[3])
			val_mem := aextra(ctx, val, Mem_Op)

			AMD64_TRIGGER_OPS :: bit_set[Node_Type] {
				.AMD64_Add,
				.AMD64_Sub,
				.AMD64_And,
				.AMD64_Or,
				.AMD64_Xor,
				.AMD64_Shl,
				.AMD64_Shr,
				.AMD64_U_Shr,
			}

			IDEAL_TRIGGER_OPS :: bit_set[bac.Node_Type] {
				.Add,
				.Sub,
				.And,
				.Or,
				.Xor,
				.Not,
				.Neg,
			}

			IDEAL_TRIGGER_UN_OPS :: bit_set[bac.Node_Type]{.Not, .Neg}

			is_interesting :=
				((atype(val) in AMD64_TRIGGER_OPS && len(val.inps) == 1) ||
					val.itype in IDEAL_TRIGGER_OPS)

			is_interesting &= val.dt in bac.INT_DTS

			if is_interesting && len(val.outs) == 1 {
				lhs := expand_node(ctx, val.inps[0])
				lhs_mem := aextra(ctx, lhs, Mem_Op)
				dest_op: if atype(lhs) == .AMD64_Load &&
				   lhs.inps[1] == node.inps[1] &&
				   lhs.inps[2] == node.inps[2] &&
				   lhs_mem.scale == mem_op.scale &&
				   (lhs_mem.scale == 0 ||
						   lhs.inps[len(lhs.inps) - 1] == node.inps[len(node.inps) - 1]) &&
				   lhs_mem.dis == mem_op.dis {

					needs_removal :=
						atype(val) in AMD64_TRIGGER_OPS ||
						val.itype in IDEAL_TRIGGER_UN_OPS

					rm_idx := 3 + int(lhs_mem.scale != 0)
					if lhs_mem.scale != 0 && needs_removal {
						swap_out_imm(ctx, node)
					}

					node.rtype = val.rtype

					if val.itype in IDEAL_TRIGGER_UN_OPS {
						node.rtype += UN_OP_OFFSET
					} else if atype(val) in AMD64_TRIGGER_OPS {
						mem_op.imm = val_mem.imm
					}

					if needs_removal {
						bac.remove_output(ctx, node.inps[rm_idx], {idx = 3, id = id})
						node.input_count -= 1
						node.inps = node.inps[:len(node.inps) - 1]
					} else {
						node.rtype += BIN_OP_OFFSET
						bac.set_input(ctx, id, 3, val.inps[1])
					}

					mem_op.mem_mode = .Dest
					changed = true
				} else {
					bac.peep_ctx_add_trigger(ctx, val.inps[0], id)
					if atype(lhs) == .AMD64_Load {
						bac.peep_ctx_add_trigger(ctx, lhs.inps[2], id)
					}
				}
			}
		}

		if changed do return id
	}

	return nil
}

add_node :: proc(
	ctx: ^bac.Proc,
	name: bac.Tag_Name,
	type: Node_Type,
	dt: bac.Node_Datatype,
	inps: []Node_ID,
	extra: Mem_Op = {},
	lane: bac.Lane_Type = .I8,
) -> (
	^bac.Node,
	Node_ID,
) {
	extra := extra
	id := bac.add_raw(
		ctx,
		name,
		u16(type),
		dt,
		inps,
		extra = &extra,
		meta = {lane = lane},
	)
	return get_node(ctx, id), id
}

make_node :: proc(
	prc: ^bac.Proc,
	// NOTE: just to make this lazyli compiled
	from: $T/Node_ID,
	type: u16,
	inps: []Node_ID,
	extra: Mem_Op,
	force_load := false,
) -> Node_ID {
	fnode := get_node(prc, from)
	id := bac.add_raw(prc, fnode.name, type, fnode.dt, inps)
	node := get_node(prc, id)
	// TODO: I no longer understand this, needs better comment
	// NOTE: afaik this is sufficient since we don't insert load ops before
	// scheduling
	node.is_store = fnode.is_store
	node.is_load =
		fnode.is_load || type == u16(Node_Type.AMD64_Load) || force_load
	node.lane = fnode.lane
	aextra(prc, node, Mem_Op)^ = extra
	return id
}

post_schedule_peep :: proc(
	ctx: bac.PS_Peep_Ctx,
	node: $N/bac.Expanded_Node,
) -> Node_ID {
	id := bac.get_node_id(ctx, node)
	#partial matchx: switch atype(node) {
	case .Add ..= .Xor, .Eq ..= .U_Ge, .Mul, .Div:
		op_dt := bac.operation_datatype(ctx.prc, node)
		if op_dt in bac.FLOAT_DTS {
			FLOAT_FOLD_OPS :: bit_set[bac.Node_Type] {
				.Add,
				.Sub,
				.Mul,
				.Div,
				.Eq,
				.Ne,
				.Gt,
				.Ge,
			}
			if node.itype not_in FLOAT_FOLD_OPS do break matchx
		} else {
			if node.itype == .Mul || node.itype == .Div do break
		}

		// NOTE: legacy SSE memory operands fault when misaligned and the loads
		// carry no alignment
		if node.dt in bac.VECTOR_DTS do break matchx

		rhs := expand_node(ctx, node.inps[1])
		if atype(rhs) == .AMD64_Load && len(rhs.outs) == 1 {
			mem_op := aextra(ctx, rhs, Mem_Op)
			if mem_op.dt != rhs.dt do break matchx
			if !has_no_clobbers(ctx, node.inps[1]) do break matchx
			mem_op.mem_mode = .Src
			mem_op.dt = rhs.dt

			slots: [5]Node_ID
			copy(slots[:], rhs.inps)
			slots[4] = slots[3]
			slots[3] = node.inps[0]

			return make_node(
				ctx,
				id,
				node.rtype + BIN_OP_OFFSET,
				slots[:len(slots) - int(slots[4] == 0)],
				mem_op^,
				force_load = true,
			)
		}
	case .AMD64_Eq ..= .AMD64_U_Ge:
		mem_op := aextra(ctx, node, Mem_Op)
		if mem_op.mem_mode != .None do break matchx
		lhs := expand_node(ctx, node.inps[0])
		if atype(lhs) == .AMD64_Load && len(lhs.outs) == 1 {
			om_mem_op := aextra(ctx, lhs, Mem_Op)
			if om_mem_op.dt != lhs.dt do break matchx
			if !has_no_clobbers(ctx, node.inps[0]) do break matchx
			om_mem_op.imm = mem_op.imm
			om_mem_op.mem_mode = .Dest
			om_mem_op.dt = lhs.dt

			return make_node(ctx, id, node.rtype, lhs.inps, om_mem_op^)
		}
	}

	has_no_clobbers :: proc(ctx: bac.PS_Peep_Ctx, inp: Node_ID) -> bool {
		#reverse for pred in ctx.preds {
			if pred == inp do return true
			if get_node(ctx, pred).rtype == bac.DEAD_NODE_KIND do continue
			pnode := expand_node(ctx, pred)
			if pnode.is_store do break
		}

		return false
	}

	return 0
}

meta_of :: proc(
	prc: ^bac.Proc,
	ra: ^bac.Regalloc,
	node: $N/bac.Expanded_Node,
) -> bac.Regalloc_Node_Meta {
	meta := meta_of_raw(prc, ra, node)
	@(static, rodata)
	CLOBBERS := [RK_COUNT]i64 {
		RK_GENERAL = 1 << uint(FLAGS),
	}
	SETS_FLAGS :: bit_set[Node_Type] {
		.Add,
		.Sub,
		.And,
		.Or,
		.Xor,
		.Mul,
		.Div,
		.U_Div,
		.Rem,
		.U_Rem,
		.U_Mul_Hi,
		.Neg,
		.Ctz,
		.Popcnt,
		.AMD64_Add,
		.AMD64_Sub,
		.AMD64_And,
		.AMD64_Or,
		.AMD64_Xor,
		.AMD64_Shl,
		.AMD64_Shr,
		.AMD64_U_Shr,
		.AMD64_Mul,
		.AMD64_Div,
		.AMD64_Neg,
		.AMD64_Mul8,
		.AMD64_Xadd,
		.AMD64_Cmpxchg,
	}
	mem_op := aextra(prc, node, Mem_Op)
	dt := mem_op != nil && mem_op.dt != .Void ? mem_op.dt : node.dt
	sets_flags := atype(node) in SETS_FLAGS && dt in bac.INT_DTS
	if .AMD64_Shl <= atype(node) &&
	   atype(node) <= .AMD64_U_Shr &&
	   mem_op.mem_mode == .None &&
	   len(node.inps) == 2 {
		sets_flags = false
	}
	if node.itype == .CInt && node.dt in bac.INT_DTS {
		sets_flags = bac.get_extra(prc, node, bac.CInt).value == 0
	}
	if sets_flags && len(meta.clobbers) == 0 {
		meta.clobbers = CLOBBERS[:]
	}
	return meta
}

meta_of_raw :: proc(
	prc: ^bac.Proc,
	ra: ^bac.Regalloc,
	node: $N/bac.Expanded_Node,
) -> bac.Regalloc_Node_Meta {

	@(static, rodata)
	GPA_DIV_MASK := [?]i64 {
		0xFFFF &
		~i64(1 << uint(RSP)) &
		~i64(1 << uint(RAX)) &
		~i64(1 << uint(RDX)),
	}

	IOUT :: bac.INVALID_RM_INDEX

	if node.gvn == 1 {
		bac.ensure_cc(ra, CC_TABLE[:])
		seed_rm_interner(ra)
	}

	single :: bac.rm_intern_single
	rslice :: bac.rm_intern_slice
	dup :: bac.rm_dup

	nkind := ra.datatype_to_reg_kind[node.dt]

	masks := [RK_COUNT][]bac.RM_Intern_Idx {
		RK_GENERAL = GPA_MASKS[:],
		RK_VECTOR  = XMM_MASKS[:],
	}
	nmasks := masks[nkind]
	out := nmasks[0]

	smasks := [RK_COUNT][]bac.RM_Intern_Idx {
		RK_GENERAL = GPA_SPILL_MASKS[:],
		RK_VECTOR  = XMM_SPILL_MASKS[:],
	}
	snmasks := smasks[nkind]
	sout := snmasks[0]

	if node.dt <= .Mem {
		out = IOUT
		sout = IOUT
	}

	mem_op: ^Mem_Op = aextra(prc, node, Mem_Op)

	switch atype(node) {
	case .Thread_Id, .Lane_Id, .Uniform_Addr:
		unreachable()
	case:
		fallthrough
	case .Nil ..=
	     .Dbg_Scope,
	     .Simd_Reduce_Add_Bisect,
	     .Splat,
	     .Simd_Extract_Lsbs,
	     .Read ..=
	     .Atomic_Cas:
		fmt.panicf("should not reach these: %v", node)
	case .Poison ..= .Global:
		return {out = out}
	case .CInt:
		return {out = out}
	case .Select:
		return {
			out = out,
			masks = dup({out, out, single(ra, FLAGS)}),
			in_place_slot = 2,
		}
	case .AMD64_Pcmpeq,
	     .AMD64_Padd,
	     .AMD64_Psub,
	     .AMD64_Psadbw,
	     .AMD64_Packsswb,
	     .AMD64_Pshufb,
	     .Add ..=
	     .Xor,
	     .Mul:
		return {out = out, masks = nmasks[:2], in_place_slot = 1}
	case .Eq ..= .U_Ge:
		ikind := ra.datatype_to_reg_kind[get_node(prc, node.inps[0]).dt]
		return {
			out = node.dt in bac.VECTOR_DTS ? out : single(ra, FLAGS),
			masks = masks[ikind][:2],
		}
	case .Shl ..= .U_Shr:
		if node.dt in bac.VECTOR_DTS {
			return {out = out, masks = nmasks[:2]}
		} else {
			fmt.panicf("unlowered scalar shift: %v", node)
		}
	case .Div:
		if node.dt in bac.FLOAT_DTS {
			return {out = out, masks = nmasks[:2], in_place_slot = 1}
		}
		fallthrough
	case .U_Div:
		@(static, rodata)
		CLOBBERS := [?]i64 {
			RK_GENERAL = 1 << uint(RDX) | 1 << uint(FLAGS),
			RK_VECTOR  = 0,
		}

		rax := single(ra, RAX)
		return {
			out = rax,
			masks = dup({rax, rslice(ra, RK_GENERAL, GPA_DIV_MASK[:])}),
			clobbers = CLOBBERS[:],
			in_place_slot = 1,
		}
	case .Rem, .U_Rem, .U_Mul_Hi:
		@(static, rodata)
		CLOBBERS := [?]i64 {
			RK_GENERAL = 1 << uint(RAX) | 1 << uint(FLAGS),
			RK_VECTOR  = 0,
		}
		return {
			out = single(ra, RDX),
			masks = dup({single(ra, RAX), rslice(ra, RK_GENERAL, GPA_DIV_MASK[:])}),
			clobbers = CLOBBERS[:],
		}
	case .Split:
		if nkind == RK_GENERAL {
			// Flags preserve truth values, not arbitrary integers.
			flag_uses := len(node.outs) != 0
			for use in node.outs {
				user := get_node(prc, use.id)
				flag_uses &=
					(user.itype == .If && use.idx == 1) ||
					(user.itype == .Select && use.idx == 2)
			}
			return {
				out = flag_uses ? GPA_SPLIT_MASKS[0] : sout,
				masks = GPA_SPLIT_MASKS[:1],
			}
		}
		return {out = sout, masks = snmasks[:1]}
	case .Phi:
		if len(snmasks) < len(node.inps) - 1 {
			elem := sout
			snmasks = make(type_of(snmasks), len(node.inps) - 1)
			slice.fill(snmasks, elem)
		}
		return {out = sout, masks = snmasks[:len(node.inps) - 1], input_start = 1}
	case .Jump, .Always, .Trap, .Fence:
		return {out = IOUT}
	case .Local_Addr, .Global_Addr, .Proc_Addr:
		return {out = out}
	case .Copy, .Set, .Call, .Return:
		return bac.cc_node_meta(prc, ra, node)
	case .Param:
		return {out = bac.param_mask(prc, ra, node)}
	case .Ret:
		return {out = bac.ret_mask(prc, ra, node)}
	case .Store:
		return {masks = dup({GPA_MASK_IDX, out}), out = out, input_start = 2}
	case .Load:
		return {out = out, masks = GPA_MASKS[:1], input_start = 2}
	case .If:
		return {out = out, masks = dup({single(ra, FLAGS)}), input_start = 1}
	case .Ctz, .Not, .Neg:
		assert(nkind == RK_GENERAL)
		return {out = out, masks = nmasks[:1], in_place_slot = 1}
	case .Popcnt:
		assert(nkind == RK_GENERAL)
		return {out = out, masks = nmasks[:1]}
	case .Conv, .U_Conv, .Cast:
		inp := get_node(prc, node.inps[0])
		return {out = out, masks = masks[ra.datatype_to_reg_kind[inp.dt]][:1]}
	case .Simd_Extract_Msbs:
		return {out = out, masks = XMM_MASKS[:1]}
	case .AMD64_Mul, .AMD64_Div:
		if mem_op.dt not_in bac.FLOAT_DTS {
			return {out = out, masks = nmasks[:1]}
		}
		fallthrough
	case .AMD64_Shl ..=
	     .AMD64_U_Shr,
	     .AMD64_Add ..=
	     .AMD64_Xor,
	     .AMD64_Eq ..=
	     .AMD64_U_Ge,
	     .AMD64_Store,
	     .AMD64_Atomic_Store,
	     .AMD64_Neg,
	     .AMD64_Not,
	     .AMD64_Fma_213:
		if .AMD64_Shl <= atype(node) &&
		   atype(node) <= .AMD64_U_Shr &&
		   mem_op.mem_mode == .None &&
		   len(node.inps) == 2 {
			return {out = out, masks = nmasks[:2]}
		}
		const_off := int(mem_op.scale != 0)

		#partial switch atype(node) {
		case .AMD64_Eq ..= .AMD64_Ge:
			if mem_op.dt in bac.FLOAT_DTS do nmasks = XMM_MASKS[:]
		}

		is_comparison := .AMD64_Eq <= atype(node) && atype(node) <= .AMD64_U_Ge
		is_store :=
			atype(node) == .AMD64_Store || atype(node) == .AMD64_Atomic_Store

		if is_store && len(node.inps) - const_off == 4 {
			dt := get_node(prc, node.inps[3]).dt
			nmasks = masks[ra.datatype_to_reg_kind[dt]]
		}

		start: u16 = 0
		in_place_slot: i32 = 0
		masks: [dynamic; 4]bac.RM_Intern_Idx
		append(&masks, nmasks[0])

		is_cload := get_node(prc, node.inps[0]).itype == .Global

		#partial switch atype(node) {
		case .AMD64_Shl ..= .AMD64_U_Shr:
			switch mem_op.mem_mode {
			case .None:
				masks = {}
			case .Src:
				fmt.panicf("does not support")
			case .Dest:
				if len(node.inps) - const_off == 4 {
					masks[0] = single(ra, RCX)
				} else {
					masks = {}
				}
			}
		}
		#partial switch atype(node) {
		case .AMD64_Add ..=
		     .AMD64_Xor,
		     .AMD64_Mul,
		     .AMD64_Div,
		     .AMD64_Shl ..=
		     .AMD64_U_Shr:
			switch mem_op.mem_mode {
			case .None:
				in_place_slot = 1
			case .Src:
				in_place_slot = 2
			case .Dest:
			}
		case .AMD64_Store, .AMD64_Atomic_Store:
			mem_op.mem_mode = .Dest
		case .AMD64_Neg, .AMD64_Not:
			masks = {}
		case .AMD64_Fma_213:
			in_place_slot = 1 + i32(is_cload)
			append(&masks, out)
		}

		switch mem_op.mem_mode {
		case .None:
			append(&masks, out)
		case .Dest, .Src:
			if is_cload {
				start = 1
				in_place_slot -= 1
			} else {
				start = 2
				extra_start := get_node(prc, node.inps[start]).dt == .Void
				start += u16(extra_start)
				in_place_slot -= i32(extra_start)
				if start == 2 {
					inject_at(&masks, 0, GPA_MASK_IDX)
				}
			}
		}

		if mem_op.scale != 0 do append(&masks, GPA_MASK_IDX)

		return {
			out = is_comparison ? single(ra, FLAGS) : out,
			masks = dup(masks[:]),
			input_start = start,
			in_place_slot = in_place_slot,
		}
	case .AMD64_Lea:
		inp := get_node(prc, node.inps[0])
		return {
			out = out,
			masks = nmasks[:1 + int(mem_op.scale != 0) - int(inp.dt == .Void)],
			input_start = u16(inp.dt == .Void),
		}
	case .AMD64_Load, .AMD64_Atomic_Load:
		return {
			out = out,
			masks = GPA_MASKS[:1 + int(mem_op.scale != 0)],
			input_start = 2 + u16(get_node(prc, node.inps[2]).dt == .Void),
		}
	case .AMD64_Xchg, .AMD64_Xadd, .AMD64_Cmpxchg:
		void_base := get_node(prc, node.inps[2]).dt == .Void

		data: [dynamic; 4]bac.RM_Intern_Idx
		if !void_base do append(&data, GPA_MASK_IDX)
		in_place_slot := i32(len(data) + 1)

		if atype(node) == .AMD64_Cmpxchg {
			out = single(ra, RAX)
			append(&data, out, GPA_MASK_IDX)
		} else {
			append(&data, out)
		}

		if mem_op.scale != 0 do append(&data, GPA_MASK_IDX)

		return {
			out = out,
			masks = dup(data[:]),
			input_start = 2 + u16(void_base),
			in_place_slot = in_place_slot,
		}
	case .AMD64_Mul8:
		rax := single(ra, RAX)
		return {out = rax, masks = dup({GPA_MASK_IDX, rax})}
	case .AMD64_Pshufd, .AMD64_Pshuflw:
		return {out = out, masks = nmasks[:1]}
	case .AMD64_Pextr:
		return {out = out, masks = XMM_MASKS[:1]}
	}
}

Ctx :: struct {
	using inner:      bac.Codegen_Emit_Ctx,
	local_relocs:     [dynamic]Local_Reloc,
	stack_size:       i32,
	used:             bit_arr.Bit_Set,
	pushed:           i32,
	temp_slot_offset: i32,
}

Local_Reloc :: struct {
	dest:   u32,
	offset: u32,
}

Rsp_Adjust :: struct {
	start: u32,
	end:   u32,
	delta: i32,
}

emit_proc :: proc(ectx: bac.Codegen_Emit_Ctx) -> bac.Codegen_Emit_Output {
	context.allocator, _ = arna.scrath(ectx.prc.temps)

	spill_slot_base: [RK_COUNT]i32
	stack_param_offset: [RK_COUNT][dynamic]i32

	ctx: Ctx
	ctx.inner = ectx
	ctx.code_start = ctx.code.pos
	ctx.constants_start = ctx.constants.pos
	ctx.instr_offsets = make([]u32, ctx.gvn)

	if ctx.abi == nil {
		ctx.abi = &CC_TABLE[AMD64_SYSTEMV_CC]
	}

	ctx.stack_param_offset = stack_param_offset[:]
	ctx.spill_slot_base = spill_slot_base[:]
	ctx.spill_slot_size = SPILL_SLOT_SIZE[:]

	slot: [2]int
	ctx.used = bit_arr.init_from_masks(slot[:])

	has_call := bac.layout_call_args(ctx.prc, ctx.schedule, &ctx.stack_size)
	bac.layout_locals(ctx.prc, ctx.schedule, &ctx.stack_size)

	if ctx.temp_stack_slot != max(Reg_Kind) {
		ctx.temp_slot_offset = ctx.stack_size
		ctx.stack_size += SPILL_SLOT_SIZE[ctx.temp_stack_slot]
	}

	params, _ := bac.assemble_args(ctx, len(ctx.param_specs))

	mount_sloc(&ctx, ctx.entry)

	for reg in ctx.allocs {
		if reg.kind == RK_GENERAL {
			bit_arr.set_unbounded(ctx.used, int(reg.index))
		}
	}

	pushed: i32
	for reg in ctx.callee_saved[RK_GENERAL] {
		if bit_arr.contains(ctx.used, int(reg)) {
			// push $reg
			emit_single_op(ctx.code, 0x50, reg)
			next_sloc(&ctx)

			pushed += 8
			emit_cfi(
				&ctx,
				.Def_Cfa_Offset,
				arg = u32(pushed) + AMD64_CFI_SPEC.initial_cfa_offset,
			)
			emit_cfi(
				&ctx,
				.Save_Reg,
				reg = u8(reg.index),
				arg = u32(pushed) + AMD64_CFI_SPEC.initial_cfa_offset,
			)
		}
	}

	bac.layout_spill_slots(ctx, &ctx.stack_size)

	bac.compute_param_offsets(ctx, params, &ctx.stack_size, pushed + 8)

	if has_call || ctx.stack_size != 0 {
		to_align := pushed + 8 + ctx.stack_size
		padding := i32(mem.align_forward_int(int(to_align), 16)) - to_align
		ctx.stack_size += padding
	}

	used_red_zone: i32
	if !has_call {
		used_red_zone = min(ctx.red_zone_size, ctx.stack_size)
	}

	ctx.stack_size -= used_red_zone
	for mout in bac.get_outputs(ctx, bac.find_node(ctx, .Mem)) {
		local := bac.get_extra(ctx, mout.id, bac.Local)
		if local == nil do continue
		local.offset -= used_red_zone
	}
	for &slot in ctx.spill_slot_base {
		slot -= used_red_zone
	}
	ctx.temp_slot_offset -= used_red_zone

	for param in params {
		enode := expand_node(ctx, param)
		if enode.itype == .Local {
			extra := bac.get_extra(ctx.prc, enode, bac.Local)
			extra.offset += ctx.stack_size
		}
	}

	for &group in ctx.stack_param_offset {
		for &off in group do off += i32(ctx.stack_size)
	}

	ctx.pushed = pushed

	if ctx.stack_size != 0 {
		// sub rsp, $ctx.stack_size
		emit_imm_op(ctx.code, 0x81, 0b101, RSP, ctx.stack_size)
		next_sloc(&ctx)
		emit_cfi(
			&ctx,
			.Def_Cfa_Offset,
			arg = u32(pushed + ctx.stack_size) + AMD64_CFI_SPEC.initial_cfa_offset,
		)
	}

	bac.eliminate_empty_branches(ctx)

	ctx.local_relocs = make([dynamic]Local_Reloc, 0, len(ctx.bbs))

	for &bb, i in ctx.bbs {
		bb.offset = u32(ctx.code.pos)

		last := expand_node(ctx, bb.instrs[len(bb.instrs) - 1])

		if !ODIN_DISABLE_ASSERT {
			has_consecutive := false
			for out in last.outs {
				has_consecutive |=
					i + 1 < len(ctx.bbs) && ctx.bbs[i + 1].head == out.id
			}
			fmt.assertf(has_consecutive || len(last.outs) == 1, "%v", last)
		}

		is_consecutive :=
			i + 1 < len(ctx.bbs) &&
			0 < len(last.outs) &&
			ctx.bbs[i + 1].head == last.outs[0].id

		for instr in bb.instrs {
			emit_instr(&ctx, instr, is_consecutive)
		}
	}

	for &reloc in ctx.local_relocs {
		size: u32 = 4

		dst_offset := ctx.bbs[reloc.dest].offset
		jump := dst_offset - reloc.offset - size

		copy(ctx.code.ptr[reloc.offset:][:size], mem.ptr_to_bytes(&jump))
	}

	bac.emit_dbg_locations(ctx)

	return {}
}

emit_cfi :: proc(ctx: ^Ctx, kind: bac.Cfi_Kind, reg: u8 = 0, arg: u32 = 0) {
	if !ctx.has_dbg do return
	bac.add_cfi(ctx.cfi)^ = {
		offset = u32(ctx.code.pos - ctx.code_start),
		arg    = arg,
		kind   = kind,
		reg    = reg,
	}
}

@(disabled = SPEC_NOT_PRESENT)
emit_instr :: proc(ctx: ^$C/Ctx, instr: Node_ID, is_consecutive: bool) {

	@(static, rodata)
	OPCODE_TABLE := #partial [Node_Type]Instr_Info {
		.Add         = {0x01, 0},
		.Sub         = {0x29, 0},
		.And         = {0x21, 0},
		.Or          = {0x09, 0},
		.Xor         = {0x31, 0},
		.Shl         = {0xD3, 0b100},
		.U_Shr       = {0xD3, 0b101},
		.Shr         = {0xD3, 0b111},
		.U_Div       = {0xF7, 0b110},
		.U_Rem       = {0xF7, 0b110},
		.Div         = {0xF7, 0b111},
		.Rem         = {0xF7, 0b111},
		.Load        = {0x8b, 0},
		.Store       = {0x89, 0},
		.AMD64_Add   = {0x81, 0b000},
		.AMD64_Sub   = {0x81, 0b101},
		.AMD64_And   = {0x81, 0b100},
		.AMD64_Or    = {0x81, 0b001},
		.AMD64_Xor   = {0x81, 0b110},
		.AMD64_Shl   = {0xC1, 0b100},
		.AMD64_Shr   = {0xC1, 0b111},
		.AMD64_U_Shr = {0xC1, 0b101},
		.Neg         = {0xf7, 0b011},
		.Not         = {0xf7, 0b010},
	}

	@(static, rodata)
	FLOAT_OPCODE_TABLE := #partial [Node_Type]Instr_Info {
		.Add       = {0x58, 0},
		.Sub       = {0x5C, 0},
		.Mul       = {0x59, 0},
		.Div       = {0x5E, 0},
		.AMD64_Add = {0x58, 0},
		.AMD64_Sub = {0x5C, 0},
		.AMD64_Mul = {0x59, 0},
		.AMD64_Div = {0x5E, 0},
	}

	@(static, rodata)
	DEST_MODE_OPCODE_TABLE := #partial [Node_Type]Instr_Info {
		.AMD64_Add   = {0x01, 0b000},
		.AMD64_Sub   = {0x29, 0b101},
		.AMD64_And   = {0x21, 0b100},
		.AMD64_Or    = {0x09, 0b001},
		.AMD64_Xor   = {0x31, 0b110},
		.AMD64_Shl   = {0xD3, 0b100},
		.AMD64_Shr   = {0xD3, 0b111},
		.AMD64_U_Shr = {0xD3, 0b101},
		.AMD64_Neg   = {0xf7, 0b011},
		.AMD64_Not   = {0xf7, 0b010},
	}

	@(static, rodata)
	SRC_MODE_OPCODE_TABLE := #partial [Node_Type]Instr_Info {
		.AMD64_Add = {0x03, 0},
		.AMD64_Sub = {0x2B, 0},
		.AMD64_And = {0x23, 0},
		.AMD64_Or  = {0x0B, 0},
		.AMD64_Xor = {0x33, 0},
	}

	ADD_LANE_TABLE :: #partial [bac.Lane_Type]u8 {
		.I8  = 0xFC,
		.I16 = 0xFD,
		.I32 = 0xFE,
		.I64 = 0xD4,
	}

	SUB_LANE_TABLE :: #partial [bac.Lane_Type]u8 {
		.I8  = 0xF8,
		.I16 = 0xF9,
		.I32 = 0xFA,
		.I64 = 0xFB,
	}

	@(static, rodata)
	SIMD_OPCODE_TABLE := #partial [Node_Type][bac.Lane_Type]u8 {
		.AMD64_Add = ADD_LANE_TABLE,
		.AMD64_Sub = SUB_LANE_TABLE,
		.AMD64_And = #partial{.I8 ..= .I64 = 0xDB},
		.AMD64_Or = #partial{.I8 ..= .I64 = 0xEB},
		.AMD64_Xor = #partial{.I8 ..= .I64 = 0xEF},
		.Shl = #partial{.I16 = 0xF1, .I32 = 0xF2, .I64 = 0xF3},
		.Add = ADD_LANE_TABLE,
		.Sub = SUB_LANE_TABLE,
		.And = #partial{.I8 ..= .I64 = 0xDB},
		.Or = #partial{.I8 ..= .I64 = 0xEB},
		.Xor = #partial{.I8 ..= .I64 = 0xEF},
	}

	block_base := ctx.gvn - u32(len(ctx.bbs))
	node := expand_node(ctx, instr)
	mem_op_placeholder: Mem_Op
	mem_op := aextra(ctx, node, Mem_Op)
	if mem_op == nil {
		mem_op = &mem_op_placeholder
	}

	scl := mem_op.scale
	idx := NO_INDEX
	if scl != 0 {
		idx = reg_of(ctx, node.inps[len(node.inps) - 1])
	}
	imm_boundary := int(scl != 0)
	pfx: u8 = node.dt == .F64 ? 0xF2 : 0xF3
	wide := node.dt == .F64

	mount_sloc(ctx, instr)

	type := atype(node)

	ctx.instr_offsets[node.gvn] = u32(ctx.code.pos)

	switch type {
	case .Thread_Id, .Lane_Id, .Uniform_Addr:
		unreachable()
	case:
		fallthrough
	case .Nil ..=
	     .Dbg_Scope,
	     .Simd_Reduce_Add_Bisect,
	     .Splat,
	     .Simd_Extract_Lsbs,
	     .Read ..=
	     .Atomic_Cas:
		fmt.panicf("Not reachable form here %v", node.node)
	case .Poison ..= .Phi:
	case .Fence:
		if bac.get_extra(ctx, node, bac.Atomic).order == .Sequentially_Consistent {
			// mfence
			emit(ctx.code, {0x0F, 0xAE, 0xF0})
		}
	case .AMD64_Xchg, .AMD64_Xadd, .AMD64_Cmpxchg:
		bse, sdis, id := reg_and_disp_of(ctx, node.inps[2])
		val := reg_of(ctx, node.inps[len(node.inps) - 1 - int(scl != 0)])
		dis := mem_op.dis
		rx := rex(val, bse, idx, bac.DT_SIZE[node.dt] == 8)

		#partial switch type {
		case .AMD64_Xchg:
			// xchg [$bse + $idx * $scl + $sdis + $dis], $val
			emit_sized_opcode(ctx.code, node.dt, rx, 0x87)
		case .AMD64_Xadd:
			// lock xadd [$bse + $idx * $scl + $sdis + $dis], $val
			emit(ctx.code, {0xF0})
			emit_extended_sized_opcode(ctx.code, node.dt, rx, 0xC1)
		case .AMD64_Cmpxchg:
			// lock cmpxchg [$bse + $idx * $scl + $sdis + $dis], $val
			emit(ctx.code, {0xF0})
			emit_extended_sized_opcode(ctx.code, node.dt, rx, 0xB1)
		}

		emit_indirect_addr(ctx, val, bse, idx, scl, dis + sdis, id)
	case .Simd_Extract_Msbs:
		Movmsk :: struct {
			prefix, opcode: u8,
		}
		@(static, rodata)
		MOVMSK := #partial [bac.Lane_Type]Movmsk {
			.I8  = {0x66, 0xD7},
			.I32 = {0x00, 0x50},
			.I64 = {0x66, 0x50},
		}
		op := MOVMSK[node.lane]
		fmt.assertf(op.opcode != 0, "%v", node)

		dst := reg_of(ctx, instr)
		src := reg_of(ctx, node.inps[0])
		// pmovmskb/movmskps/movmskpd $dst(gpr), $src(xmm)
		if op.prefix != 0 do emit(ctx.code, {op.prefix})
		rx := rex(dst, src, RAX, false)
		emit(ctx.code, {rx, 0x0f, op.opcode, mod_rm(.Direct, dst, src)})
	case .AMD64_Pshufd, .AMD64_Pshuflw:
		dst := reg_of(ctx, instr)
		src := reg_of(ctx, node.inps[0])

		assert(node.dt == .V128)
		assert(node.lane == .I8)

		// pshufd/pshuflw $dst, $src, $prj
		rx := rex(dst, src, NO_INDEX, false)
		prefix: u8 = type == .AMD64_Pshuflw ? 0xF2 : 0x66
		emit(
			ctx.code,
			{prefix, rx, 0xf, 0x70, mod_rm(.Direct, dst, src), mem_op.aux},
		)
	case .AMD64_Pshufb:
		dst := reg_of(ctx, node.inps[0])
		proj := reg_of(ctx, node.inps[1])

		assert(node.dt == .V128)
		assert(node.lane == .I8)

		// pshufb $dst, $proj
		rx := rex(dst, proj, NO_INDEX, false)
		emit(ctx.code, {0x66, rx, 0xf, 0x38, 0, mod_rm(.Direct, dst, proj)})
	case .AMD64_Psadbw:
		dst := reg_of(ctx, instr)
		rhs := reg_of(ctx, node.inps[1])

		assert(node.dt == .V128)
		assert(node.lane == .I8)

		// psadbw $dst, $rhs
		rx := rex(dst, rhs, NO_INDEX, false)
		emit(ctx.code, {0x66, rx, 0x0f, 0xF6, mod_rm(.Direct, dst, rhs)})
	case .AMD64_Packsswb:
		dst := reg_of(ctx, instr)
		rhs := reg_of(ctx, node.inps[1])

		assert(node.dt == .V128)

		// packsswb $dst, $rhs
		rx := rex(dst, rhs, NO_INDEX, false)
		emit(ctx.code, {0x66, rx, 0x0f, 0x63, mod_rm(.Direct, dst, rhs)})
	case .AMD64_Padd, .AMD64_Psub:
		dst := reg_of(ctx, instr)
		rhs := reg_of(ctx, node.inps[1])
		op: u8
		if type == .AMD64_Padd {
			op = node.dt == .F64 ? 0xD4 : 0xFE
		} else {
			op = node.dt == .F64 ? 0xFB : 0xFA
		}
		rx := rex(dst, rhs, NO_INDEX, false)
		emit(ctx.code, {0x66, rx, 0x0f, op, mod_rm(.Direct, dst, rhs)})
	case .AMD64_Pextr:
		dst := reg_of(ctx, instr)
		src := reg_of(ctx, node.inps[0])
		aux := mem_op.aux

		if node.dt != .I16 {
			dst, src = src, dst
		}

		rx := rex(dst, src, NO_INDEX, bac.DT_SIZE[node.dt] == 8)
		rm := mod_rm(.Direct, dst, src)
		#partial switch node.dt {
		case .I8:
			// pextrb $dst, $src, $auc
			emit(ctx.code, {0x66, rx, 0x0f, 0x3A, 0x14, rm, aux})
		case .I16:
			// pextrw $dst, $src, $auc
			emit(ctx.code, {0x66, rx, 0x0f, 0xC5, rm, aux})
		case .I32, .I64:
			// pextrd $dst, $src, $auc
			emit(ctx.code, {0x66, rx, 0x0f, 0x3A, 0x16, rm, aux})
		}
	case .Ctz:
		// tzcnt $dst, $src (dst == src in place)
		dst := reg_of(ctx, instr)
		src := reg_of(ctx, node.inps[0])

		emit(ctx.code, {0xf3})

		if node.dt == .I16 {
			emit(ctx.code, {0x66})
		}

		rx := rex(dst, src, RAX, node.dt == .I64)
		emit(ctx.code, {rx, 0x0f, 0xbc, mod_rm(.Direct, dst, src)})
	case .Popcnt:
		// popcnt $dst, $src
		dst := reg_of(ctx, instr)
		src := reg_of(ctx, node.inps[0])
		sdt := get_node(ctx, node.inps[0]).dt

		emit(ctx.code, {0xf3})

		if sdt == .I16 {
			emit(ctx.code, {0x66})
		}

		rx := rex(dst, src, RAX, sdt == .I64)
		emit(ctx.code, {rx, 0x0f, 0xb8, mod_rm(.Direct, dst, src)})
	case .Global_Addr:
		dst := reg_of(ctx, instr)
		if !bac.is_thread_local_global(ctx, node.inps[0]) {
			addr, dis, id := reg_and_disp_of(ctx, node.inps[0])
			// lea $dst, [rip + $offset]
			emit(ctx.code, {rex(dst, addr, RAX, true), 0x8d})
			emit_indirect_addr(ctx, dst, addr, NO_INDEX, 1, dis, id)
			break
		}

		// mov $dst, qword fs:[0]
		emit(ctx.code, {0x64, rex(dst, RAX, RAX, true), 0x8b})
		emit(ctx.code, {mod_rm(.Indirect, dst, RSP), sib(RBP, NO_INDEX, 1)})
		bac.emit_anys(ctx.code, u32(0))

		// lea $dst, [$dst + tpoff($global)]
		emit(ctx.code, {rex(dst, dst, RAX, true), 0x8d})
		if dst.index & 0b111 == RSP.index {
			emit(
				ctx.code,
				{mod_rm(.Indirect_Disp32, dst, RSP), sib(dst, NO_INDEX, 1)},
			)
		} else {
			emit(ctx.code, {mod_rm(.Indirect_Disp32, dst, dst)})
		}
		bac.emit_anys(ctx.code, u32(0))
		bac.add_reloc(ctx.relocs)^ = {
			offset = u32(ctx.code.pos - ctx.code_start),
			kind   = .Tls,
			size   = .r32,
			id     = bac.get_extra(ctx, node.inps[0], bac.Global).idx,
		}
	case .Local_Addr:
		dst := reg_of(ctx, instr)
		addr, dis, id := reg_and_disp_of(ctx, node.inps[0])
		// lea $dst, [rsp + $offset]
		emit(ctx.code, {rex(dst, addr, RAX, true), 0x8d})
		emit_indirect_addr(ctx, dst, addr, NO_INDEX, 1, dis, id)
	case .Proc_Addr:
		id := bac.get_extra(ctx, instr, bac.Tup).idx + 1
		dst := reg_of(ctx, instr)
		// lea $dst, [rip + $offset]
		emit(ctx.code, {rex(dst, RIP, NO_INDEX, true), 0x8d})
		emit_indirect_addr(ctx, dst, RIP, NO_INDEX, 1, 0, id, kind = .Text)
	case .AMD64_Lea:
		dst := reg_of(ctx, instr)
		bse, sdis, id := reg_and_disp_of(ctx, node.inps[0])
		dis := mem_op.dis

		// lea $dst, [$bse + $idx * $scl + $sdis + $dis]
		rx := rex(dst, bse, idx, true)
		emit(ctx.code, {rx, 0x8D})
		emit_indirect_addr(ctx, dst, bse, idx, scl, sdis + dis, id)
	case .Store, .AMD64_Store, .AMD64_Atomic_Store:
		bse, sdis, id := reg_and_disp_of(ctx, node.inps[2])
		dis := mem_op.dis
		dt := mem_op.dt

		if 3 + imm_boundary < len(node.inps) {
			vdt := get_node(ctx, node.inps[3]).dt
			val := reg_of(ctx, node.inps[3])

			if vdt in bac.FLOAT_DTS {
				// movss/movsd [$bse + ...], $val
				fpfx: u8 = vdt == .F64 ? 0xF2 : 0xF3
				rx := rex(val, bse, idx, false)
				emit(ctx.code, {fpfx, rx, 0x0f, 0x11})
				emit_indirect_addr(ctx, val, bse, idx, scl, dis + sdis, id)
				break
			}

			if vdt == .V128 || vdt == .V256 || vdt == .V512 {
				assert(vdt == .V128, "TODO")
				// movups [$bse + ...], $val
				rx := rex(val, bse, idx, false)
				emit(ctx.code, {rx, 0x0f, 0x11})
				emit_indirect_addr(ctx, val, bse, idx, scl, dis + sdis, id)
				break
			}

			rx := rex(val, bse, idx, bac.DT_SIZE[vdt] == 8)
			emit_sized_opcode(ctx.code, vdt, rx, 0x89)
			emit_indirect_addr(ctx, val, bse, idx, scl, dis + sdis, id)
		} else {
			imm := mem_op.imm
			rx := rex(RAX, bse, idx, bac.DT_SIZE[dt] == 8)
			emit_sized_opcode(ctx.code, dt, rx, 0xC7)
			emit_indirect_addr(
				ctx,
				RAX,
				bse,
				idx,
				scl,
				dis + sdis,
				id,
				bac.DT_SIZE[dt],
			)
			emit_imm_for_dt(ctx.code, dt, imm)
		}
	case .Load, .AMD64_Load, .AMD64_Atomic_Load:
		dt := mem_op.dt
		bse, sdis, id := reg_and_disp_of(ctx, node.inps[2])
		val := reg_of(ctx, instr)
		dis := mem_op.dis
		signed := mem_op.signed

		if dt in bac.FLOAT_DTS {
			// movss/movsd $val, [$bse + ...]
			rx := rex(val, bse, idx, false)
			emit(ctx.code, {pfx, rx, 0x0f, 0x10})
			emit_indirect_addr(ctx, val, bse, idx, scl, dis + sdis, id)
			break
		}

		if dt == .V128 || dt == .V256 || dt == .V512 {
			assert(dt == .V128, "TODO")

			// movups $val, [$bse + ...]
			rx := rex(val, bse, idx, false)
			emit(ctx.code, {rx, 0x0f, 0x10})
			emit_indirect_addr(ctx, val, bse, idx, scl, dis + sdis, id)
			break
		}

		rx := rex(val, bse, idx, bac.DT_SIZE[dt] == 8 || signed)
		if signed {
			#partial switch dt {
			case .Void:
			case .I8:
				// movsx $val, [$bse]
				emit(ctx.code, {rx, 0x0f, 0xbe})
			case .I16:
				// movsx $val, [$bse]
				emit(ctx.code, {rx, 0x0f, 0xbf})
			case .I32:
				// movsxd $val, [$bse]
				emit(ctx.code, {rx, 0x63})
			case .I64:
				// mov $val, [$bse]
				emit(ctx.code, {rx, 0x8b})
			}
		} else {
			#partial switch dt {
			case .Void:
			case .I8:
				// movzx $val, [$bse]
				emit(ctx.code, {rx, 0x0f, 0xb6})
			case .I16:
				// movzx $val, [$bse]
				emit(ctx.code, {rx, 0x0f, 0xb7})
			case .I32, .I64:
				// mov $val, [$bse]
				emit(ctx.code, {rx, 0x8b})
			}
		}

		emit_indirect_addr(ctx, val, bse, idx, scl, dis + sdis, id)
	case .Conv, .U_Conv:
		sdt := get_node(ctx, node.inps[0]).dt
		assert(sdt != node.dt)
		dst := reg_of(ctx, instr)
		src := reg_of(ctx, node.inps[0])
		src_float := sdt in bac.FLOAT_DTS
		dst_float := node.dt in bac.FLOAT_DTS

		if src_float && dst_float {
			rx := rex(dst, src, RAX, false)
			fpfx: u8 = node.dt == .F64 ? 0xF3 : 0xF2
			emit(ctx.code, {fpfx, rx, 0x0f, 0x5a, mod_rm(.Direct, dst, src)})
			break
		}

		if src_float || dst_float {
			assert(type == .Conv)
			fdt := src_float ? sdt : node.dt
			idt := src_float ? node.dt : sdt
			fpfx: u8 = fdt == .F64 ? 0xF2 : 0xF3
			rx := rex(dst, src, RAX, bac.DT_SIZE[idt] == 8)
			op: u8 = src_float ? 0x2c : 0x2a
			emit(ctx.code, {fpfx, rx, 0x0f, op, mod_rm(.Direct, dst, src)})
			break
		}

		if bac.DT_SIZE[sdt] > bac.DT_SIZE[node.dt] {
			if src != dst {
				rx := rex(src, dst, RAX, true)
				emit(ctx.code, {rx, 0x89, mod_rm(.Direct, src, dst)})
			}
			break
		}

		signed := type == .Conv
		rx := rex(dst, src, RAX, signed || bac.DT_SIZE[sdt] == 8)
		#partial switch sdt {
		case .I8:
			op: u8 = signed ? 0xbe : 0xb6
			emit(ctx.code, {rx, 0x0f, op})
		case .I16:
			op: u8 = signed ? 0xbf : 0xb7
			emit(ctx.code, {rx, 0x0f, op})
		case .I32:
			op: u8 = signed ? 0x63 : 0x8b
			emit(ctx.code, {rx, op})
		case .I64:
			emit(ctx.code, {rx, 0x8b})
		}
		emit(ctx.code, {mod_rm(.Direct, dst, src)})
	case .Cast:
		dst := reg_of(ctx, instr)
		src := reg_of(ctx, node.inps[0])

		assert(src.kind != dst.kind)
		table := [RK_COUNT]u8 {
			RK_VECTOR  = 0x6E,
			RK_GENERAL = 0x7E,
		}
		op := table[dst.kind]
		a, b := dst, src
		if dst.kind == RK_GENERAL do a, b = b, a
		rx := rex(a, b, NO_INDEX, bac.DT_SIZE[node.dt] == 8)
		emit(ctx.code, {0x66, rx, 0x0f, op, mod_rm(.Direct, a, b)})
	case .If:
		cc, unordered := condition_for(ctx, node.inps[1])
		if is_consecutive do cc ~= 1
		dest := get_node(ctx, node.outs[int(is_consecutive)].id).gvn - block_base
		v := get_node(ctx, node.outs[int(is_consecutive)].id)
		if unordered {
			if cc == 4 {
				// jp $after_jcc
				emit(ctx.code, {0x7A, 6})
			} else {
				emit_branch(ctx, 0xA, dest)
			}
		}
		emit_branch(ctx, cc, dest)

		if !is_consecutive do break

		next_sloc(ctx)
		fallthrough
	case .Always:
		fallthrough
	case .Jump:
		if is_consecutive do break

		// jmp
		append(
			&ctx.local_relocs,
			Local_Reloc {
				dest = get_node(ctx, node.outs[0].id).gvn - block_base,
				offset = u32(ctx.code.pos) + 1,
			},
		)

		emit(ctx.code, {0xe9, 0, 0, 0, 0})
	case .Trap:
		emit(ctx.code, {0x0F, 0x0B})
	case .Call:
		call := bac.get_extra(ctx, node, bac.Call)

		cc := ctx.cc_table[call.ccid]
		if cc.is_syscall {
			// syscall
			emit(ctx.code, {0x0F, 0x05})
		} else if bac.is_indirect_call(node) {
			// call $ptr
			idx := len(node.inps) - 1
			for ; get_node(ctx, node.inps[idx]).itype == .Local; idx -= 1 {}
			ptr := reg_of(ctx, node.inps[idx])
			rx := rex(RAX, ptr, NO_INDEX, false)
			emit(ctx.code, {rx, 0xFF, mod_sm(.Direct, 0b010, ptr)})
		} else if call.imported && ctx.emit_got_imports {
			// call [rip + $lib_call.id]
			emit(ctx.code, {0xFF, mod_sm(.Indirect, 0b010, RIP), 0, 0, 0, 0})
			bac.add_reloc(ctx.relocs)^ = {
				offset = u32(ctx.code.pos - ctx.code_start),
				kind   = .Got,
				size   = .r32,
				id     = call.cid,
			}
		} else {
			// call $call.cid
			emit(ctx.code, {0xe8, 0, 0, 0, 0})
			bac.add_reloc(ctx.relocs)^ = {
				offset = u32(ctx.code.pos - ctx.code_start),
				kind   = .Text,
				size   = .r32,
				id     = call.cid,
			}
		}
	case .Copy, .Set:
		lib_call: bac.Lib_Call
		#partial switch node.itype {
		case .Copy:
			lib_call = ctx.lib_calls.copy
		case .Set:
			lib_call = ctx.lib_calls.set
		case:
			fmt.panicf("wuwut")
		}

		if lib_call.absolute {
			// call [rip + $lib_call.id]
			emit(ctx.code, {0xFF, mod_sm(.Indirect, 0b010, RIP), 0, 0, 0, 0})
			bac.add_reloc(ctx.relocs)^ = {
				offset = u32(ctx.code.pos - ctx.code_start),
				kind   = .Got,
				size   = .r32,
				id     = lib_call.id,
			}
		} else {
			// call $lib_call.id
			emit(ctx.code, {0xe8, 0, 0, 0, 0})
			bac.add_reloc(ctx.relocs)^ = {
				offset = u32(ctx.code.pos - ctx.code_start),
				kind   = .Text,
				size   = .r32,
				id     = lib_call.id,
			}
		}
	case .CInt:
		dst := reg_of(ctx, instr)
		imm := bac.get_extra(ctx, node, bac.CInt).value

		if imm == 0 && dst.kind == RK_VECTOR {
			// pxor $dst, $dst
			rx := rex(dst, dst, NO_INDEX, false)
			emit(ctx.code, {0x66, rx, 0x0f, 0xEF, mod_rm(.Direct, dst, dst)})
			break
		}

		if imm == 0 {
			// xor $dst, $dst
			rx := rex(dst, dst, NO_INDEX, false)
			emit(ctx.code, {rx, 0x33, mod_rm(.Direct, dst, dst)})
			break
		}

		switch node.dt {
		case .Void, .Mem:
			fmt.panicf("")
		case .I8:
			emit_single_op(ctx.code, 0xb0, dst)
			emit(ctx.code, {u8(imm)})
		case .I16 ..= .I64:
			if i64(i32(imm)) == imm {
				rx := rex(RAX, dst, RAX, true)
				emit(ctx.code, {rx, 0xC7, mod_sm(.Direct, 0, dst)})
				bac.emit_anys(ctx.code, i32(imm))
				break
			}

			// mov $dst, $imm
			emit_single_op(ctx.code, 0xb8, dst)
			bac.emit_anys(ctx.code, imm)
		case .F32, .F64, .V128, .V256, .V512:
			fmt.panicf("")
		}
	case .AMD64_Add ..=
	     .AMD64_Xor,
	     .AMD64_Shl ..=
	     .AMD64_U_Shr,
	     .AMD64_Mul,
	     .AMD64_Div:
		if .AMD64_Shl <= type &&
		   type <= .AMD64_U_Shr &&
		   mem_op.mem_mode == .None &&
		   len(node.inps) == 2 {
			dst := reg_of(ctx, instr)
			src := reg_of(ctx, node.inps[0])
			count := reg_of(ctx, node.inps[1])
			@(static, rodata)
			PREFIXES := [3]Vex_PP{.P66, .F3, .F2}
			// shlx/sarx/shrx $dst, $src, $count
			emit(
				ctx.code,
				{
					vex3(
						dst,
						src,
						NO_INDEX,
						count,
						node.dt == .I64,
						._0F38,
						PREFIXES[int(type) - int(Node_Type.AMD64_Shl)],
						false,
					),
					0xF7,
					mod_rm(.Direct, dst, src),
				},
			)
			break
		}
		if mem_op.dt in bac.FLOAT_DTS {
			assert(mem_op.mem_mode == .Src)
			is_cload := get_node(ctx, node.inps[0]).itype == .Global
			mem_idx := is_cload ? 0 : 2

			dst := reg_of(ctx, node.inps[mem_idx + 1])
			bse, sdis, id := reg_and_disp_of(ctx, node.inps[mem_idx])
			dis := mem_op.dis

			rx := rex(dst, bse, idx, false)
			op := FLOAT_OPCODE_TABLE[type].opcode
			prefix: u8 = mem_op.dt == .F64 ? 0xF2 : 0xF3
			emit(ctx.code, {prefix, rx, 0x0f, op})
			emit_indirect_addr(ctx, dst, bse, idx, scl, dis + sdis, id)
			break
		}

		if type == .AMD64_Mul {
			dst := reg_of(ctx, instr)
			lhs := reg_of(ctx, node.inps[0])
			imm := mem_op.imm

			rx := rex(dst, lhs, RAX, bac.DT_SIZE[node.dt] == 8)
			emit_sized_opcode(ctx.code, node.dt, rx, 0x69)
			emit(ctx.code, {mod_rm(.Direct, dst, lhs)})
			emit_imm_for_dt(ctx.code, node.dt, imm)
			break
		}
		assert(type != .AMD64_Div)

		imm := mem_op.imm

		is_shift := .AMD64_Shl <= atype(node) && atype(node) <= .AMD64_U_Shr

		switch mem_op.mem_mode {
		case .None:
			op := OPCODE_TABLE[atype(node)]
			dst := reg_of(ctx, node.inps[0])

			// add/sub/and/or/xor $dst, $imm
			rx := rex(RAX, dst, RAX, bac.DT_SIZE[node.dt] == 8)
			emit_sized_opcode(ctx.code, node.dt, rx, op.opcode)
			emit(ctx.code, {mod_sm(.Direct, op.ext, dst)})
			if is_shift {
				emit(ctx.code, {u8(imm)})
			} else {
				emit_imm_for_dt(ctx.code, node.dt, imm)
			}
		case .Dest:
			dst, sdis, id := reg_and_disp_of(ctx, node.inps[2])
			dis := mem_op.dis

			op := OPCODE_TABLE[atype(node)]
			src := Reg(op.ext)
			if 3 + imm_boundary < len(node.inps) {
				op = DEST_MODE_OPCODE_TABLE[atype(node)]
				if !is_shift {
					src = reg_of(ctx, node.inps[3])
				}
			}

			tb: int = 0
			if 3 + imm_boundary >= len(node.inps) {
				tb = is_shift ? 1 : bac.DT_SIZE[mem_op.dt]
			}

			if mem_op.locked {
				// lock
				emit(ctx.code, {0xF0})
			}

			// add/sub/and/or/xor [$dst + $idx * $scl + $sdis + $dis], $src/$imm
			rx := rex(src, dst, idx, bac.DT_SIZE[mem_op.dt] == 8)
			emit_sized_opcode(ctx.code, mem_op.dt, rx, op.opcode)
			emit_indirect_addr(ctx, src, dst, idx, scl, dis + sdis, id, tb)

			if 3 + imm_boundary >= len(node.inps) {
				if is_shift {
					emit(ctx.code, {u8(imm)})
				} else {
					emit_imm_for_dt(ctx.code, mem_op.dt, imm)
				}
			}
		case .Src:
			dst := reg_of(ctx, node.inps[3])

			bse, sdis, id := reg_and_disp_of(ctx, node.inps[2])
			dis := mem_op.dis

			if node.dt == .V128 {
				// paddb $dst, [$bse + $idx * $scl + $sdis + $dis]
				rx := rex(dst, bse, idx, false)
				op := SIMD_OPCODE_TABLE[type][node.lane]
				assert(op != 0)
				emit(ctx.code, {0x66, rx, 0x0f, op})
				emit_indirect_addr(ctx, dst, bse, idx, scl, dis + sdis, id)
				break
			}
			op := SRC_MODE_OPCODE_TABLE[atype(node)]

			// add/sub/and/or/xor $dst, [$bse + $sdis + $dis]
			rx := rex(dst, bse, idx, bac.DT_SIZE[node.dt] == 8)
			emit_sized_opcode(ctx.code, node.dt, rx, op.opcode)
			emit_indirect_addr(ctx, dst, bse, idx, scl, dis + sdis, id)
		}
	case .Add ..= .Xor:
		dst := reg_of(ctx, node.inps[0])
		rhs := reg_of(ctx, node.inps[1])

		if node.dt in bac.FLOAT_DTS {
			rx := rex(dst, rhs, RAX, false)
			op := FLOAT_OPCODE_TABLE[type].opcode
			emit(ctx.code, {pfx, rx, 0x0f, op, mod_rm(.Direct, dst, rhs)})
			break
		}

		if node.dt == .V128 {
			opcode := SIMD_OPCODE_TABLE[type][node.lane]
			fmt.assertf(opcode != 0, "%v %v", type, node.lane)

			// paddb $dst, $rhs
			rx := rex(dst, rhs, NO_INDEX, false)
			emit(ctx.code, {0x66, rx, 0x0f, opcode, mod_rm(.Direct, dst, rhs)})
			break
		}

		// add/sub/and/or/xor $dst, $rhs
		rx := rex(rhs, dst, RAX, bac.DT_SIZE[node.dt] == 8)
		op := OPCODE_TABLE[atype(node)].opcode
		emit_sized_opcode(ctx.code, node.dt, rx, op)
		emit(ctx.code, {mod_rm(.Direct, rhs, dst)})
	case .AMD64_Pcmpeq:
		dst := reg_of(ctx, node.inps[0])
		rhs := reg_of(ctx, node.inps[1])

		assert(node.dt == .V128)

		rx := rex(dst, rhs, RAX, false)
		if node.lane == .I64 {
			// pcmpeqq $dst, $rhs
			emit(ctx.code, {0x66, rx, 0x0f, 0x38, 0x29, mod_rm(.Direct, dst, rhs)})
			break
		}

		@(static, rodata)
		PCMPEQ := #partial [bac.Lane_Type]u8 {
			.I8  = 0x74,
			.I16 = 0x75,
			.I32 = 0x76,
		}
		fmt.assertf(PCMPEQ[node.lane] != 0, "%v", node)

		// pcmpeqb/pcmpeqw/pcmpeqd $dst, $rhs
		emit(
			ctx.code,
			{0x66, rx, 0x0f, PCMPEQ[node.lane], mod_rm(.Direct, dst, rhs)},
		)
	case .Eq ..= .U_Ge, .AMD64_Eq ..= .AMD64_U_Ge:
		is_float := mem_op.dt in bac.FLOAT_DTS
		#partial switch type {
		case .Eq ..= .Ge:
			is_float = get_node(ctx, node.inps[0]).dt in bac.FLOAT_DTS
		}

		if is_float {
			switch mem_op.mem_mode {
			case .Dest:
				fmt.panicf("never")
			case .Src:
				is_cload := get_node(ctx, node.inps[0]).itype == .Global
				lhs_idx := is_cload ? 1 : 3
				lhs := reg_of(ctx, node.inps[lhs_idx])
				mem_idx := is_cload ? 0 : 2
				bse, sdis, id := reg_and_disp_of(ctx, node.inps[mem_idx])
				dis := mem_op.dis

				if mem_op.dt == .F64 do emit(ctx.code, {0x66})
				rx := rex(lhs, bse, idx, false)
				emit(ctx.code, {rx, 0x0f, 0x2e})
				emit_indirect_addr(ctx, lhs, bse, idx, scl, dis + sdis, id)
			case .None:
				lhs := reg_of(ctx, node.inps[0])
				rhs := reg_of(ctx, node.inps[1])
				odt := get_node(ctx, node.inps[0]).dt
				a, b := lhs, rhs
				if type == .Lt || type == .Le do a, b = rhs, lhs
				if odt == .F64 do emit(ctx.code, {0x66})
				rx := rex(a, b, RAX, false)
				emit(ctx.code, {rx, 0x0f, 0x2e, mod_rm(.Direct, a, b)})
			}
		} else {
			switch mem_op.mem_mode {
			case .Dest:
				bse, sdis, id := reg_and_disp_of(ctx, node.inps[2])
				dis := mem_op.dis
				op_dt := mem_op.dt

				// cmp [$bse + $idx * $scl + $sdis + $dis], $imm
				rx := rex(RAX, bse, idx, bac.DT_SIZE[op_dt] == 8)
				emit_sized_opcode(ctx.code, op_dt, rx, 0x81)
				tb := bac.DT_SIZE[op_dt]
				emit_indirect_addr(ctx, 0b111, bse, idx, scl, dis + sdis, id, tb)
				emit_imm_for_dt(ctx.code, op_dt, mem_op.imm)
			case .Src:
				lhs := reg_of(ctx, node.inps[3])

				bse, sdis, id := reg_and_disp_of(ctx, node.inps[2])
				dis := mem_op.dis

				// cmp $dst, [$bse + $idx * $scl + $sdis + $dis]
				rx := rex(lhs, bse, idx, bac.DT_SIZE[mem_op.dt] == 8)
				emit_sized_opcode(ctx.code, mem_op.dt, rx, 0x3b)
				emit_indirect_addr(ctx, lhs, bse, idx, scl, dis + sdis, id)
			case .None:
				lhs := reg_of(ctx, node.inps[0])
				op_dt := get_node(ctx, node.inps[0]).dt
				if 1 < len(node.inps) {
					// cmp $lhs, $rhs
					rhs := reg_of(ctx, node.inps[1])
					rx := rex(lhs, rhs, RAX, bac.DT_SIZE[op_dt] == 8)
					emit_sized_opcode(ctx.code, op_dt, rx, 0x3b)
					emit(ctx.code, {mod_rm(.Direct, lhs, rhs)})
				} else {
					// cmp $lhs, $imm
					rx := rex(RAX, lhs, RAX, bac.DT_SIZE[op_dt] == 8)
					emit_sized_opcode(ctx.code, op_dt, rx, 0x81)
					emit(ctx.code, {mod_sm(.Direct, 0b111, lhs)})
					emit_imm_for_dt(ctx.code, op_dt, mem_op.imm)
				}
			}
		}
	case .Select:
		dst := reg_of(ctx, instr)
		src := reg_of(ctx, node.inps[0])
		cc, unordered := condition_for(ctx, node.inps[2])
		if unordered && cc == 4 {
			// jp $after_cmov
			emit(ctx.code, {0x7A, 4})
		}
		// cmovcc $dst, $src
		rx := rex(dst, src, NO_INDEX, node.dt == .I64)
		emit(ctx.code, {rx, 0x0F, 0x40 | cc, mod_rm(.Direct, dst, src)})
		if unordered && cc == 5 {
			// cmovp $dst, $src
			emit(ctx.code, {rx, 0x0F, 0x4A, mod_rm(.Direct, dst, src)})
		}
	case .Shl ..= .U_Shr:
		assert(node.dt == .V128)
		assert(node.itype == .Shl)
		op := SIMD_OPCODE_TABLE[type][node.lane]
		dst := reg_of(ctx, instr)
		a := reg_of(ctx, node.inps[0])
		b := reg_of(ctx, node.inps[1])
		// vpsllw $dst, $a, $b
		emit(
			ctx.code,
			{
				vex3(dst, b, idx, a, false, ._0F, .P66, false),
				op,
				mod_rm(.Direct, dst, b),
			},
		)
	case .AMD64_Neg ..= .AMD64_Not:
		assert(mem_op.mem_mode == .Dest)
		dis := mem_op.dis
		dst, sdis, id := reg_and_disp_of(ctx, node.inps[2])

		op := DEST_MODE_OPCODE_TABLE[atype(node)]

		// neg/not [$dst + $idx * $scl + $sdis + $dis]
		rx := rex(RAX, dst, idx, bac.DT_SIZE[mem_op.dt] == 8)
		emit_sized_opcode(ctx.code, mem_op.dt, rx, op.opcode)
		emit_indirect_addr(ctx, op.ext, dst, idx, scl, dis + sdis, id)
	case .Neg ..= .Not:
		// neg/not $dst
		dst := reg_of(ctx, node.inps[0])
		op := OPCODE_TABLE[atype(node)]
		rx := rex(RAX, dst, RAX, bac.DT_SIZE[node.dt] == 8)
		emit_sized_opcode(ctx.code, node.dt, rx, op.opcode)
		emit(ctx.code, {mod_sm(.Direct, op.ext, dst)})
	case .Mul:
		dst := reg_of(ctx, node.inps[0])
		rhs := reg_of(ctx, node.inps[1])

		if node.dt in bac.FLOAT_DTS {
			rx := rex(dst, rhs, RAX, false)
			op := FLOAT_OPCODE_TABLE[type].opcode
			emit(ctx.code, {pfx, rx, 0x0f, op, mod_rm(.Direct, dst, rhs)})
			break
		}

		// imul $dst, $rhs
		rx := rex(dst, rhs, RAX, bac.DT_SIZE[node.dt] == 8)
		emit_extended_sized_opcode(ctx.code, node.dt, rx, 0xaf)
		emit(ctx.code, {mod_rm(.Direct, dst, rhs)})
	case .AMD64_Mul8:
		// imul $op
		dst := reg_of(ctx, node.inps[0])
		rx := rex(RAX, dst, NO_INDEX, false)
		emit(ctx.code, {rx, 0xf6, mod_sm(.Direct, 0b101, dst)})
	case .AMD64_Fma_213:
		switch mem_op.mem_mode {
		case .None:
			dst := reg_of(ctx, node.inps[0])
			smul := reg_of(ctx, node.inps[1])
			sadd := reg_of(ctx, node.inps[2])
			emit(
				ctx.code,
				{
					vex3(dst, sadd, idx, smul, wide, ._0F38, .P66, false),
					0xa9,
					mod_rm(.Direct, dst, sadd),
				},
			)
		case .Src:
			dst := reg_of(ctx, node.inps[1])
			smul := reg_of(ctx, node.inps[2])
			mem_idx := get_node(ctx, node.inps[0]).itype == .Global ? 0 : 2
			sadd, sdis, id := reg_and_disp_of(ctx, node.inps[mem_idx])
			dis := mem_op.dis
			emit(
				ctx.code,
				{vex3(dst, sadd, idx, smul, wide, ._0F38, .P66, false), 0xa9},
			)
			emit_indirect_addr(ctx, dst, sadd, idx, scl, sdis + dis, id)
			if mem_idx == 2 {
				fmt.panicf("bra")
			}
		case .Dest:
			fmt.panicf("")
		}
	case .Div, .Rem:
		rhs := reg_of(ctx, node.inps[1])
		if type == .Div && node.dt in bac.FLOAT_DTS {
			dst := reg_of(ctx, node.inps[0])
			rx := rex(dst, rhs, RAX, false)
			op := FLOAT_OPCODE_TABLE[type].opcode
			emit(ctx.code, {pfx, rx, 0x0f, op, mod_rm(.Direct, dst, rhs)})
			break
		}
		#partial switch node.dt {
		case .Void:
			fmt.panicf("")
		case .I8:
			// cbw
			emit(ctx.code, {0x66, 0x98})
		case .I16:
			// cwd
			emit(ctx.code, {0x66, 0x99})
		case .I32:
			// cdq
			emit(ctx.code, {0x99})
		case .I64:
			// cqo
			emit(ctx.code, {0x48, 0x99})
		}

		// idiv $rhs
		rx := rex(RAX, rhs, RAX, bac.DT_SIZE[node.dt] == 8)
		emit_sized_opcode(ctx.code, node.dt, rx, 0xf7)
		emit(ctx.code, {mod_sm(.Direct, 0b111, rhs)})
		if node.itype == .Rem && node.dt == .I8 {
			next_sloc(ctx)
			// movzx edx, ah
			emit(ctx.code, {0x0F, 0xB6, 0xD4})
		}
	case .U_Div, .U_Rem:
		rhs := reg_of(ctx, node.inps[1])
		if node.dt != .I8 {
			// xor rdx, rdx
			rx := rex(RDX, RDX, RAX, true)
			emit(ctx.code, {rx, 0x31, mod_rm(.Direct, RDX, RDX)})
		} else {
			// movzx ax, al
			emit(ctx.code, {0x0F, 0xB6, 0xC0})
		}

		next_sloc(ctx)

		// div $rhs
		rx := rex(RAX, rhs, RAX, bac.DT_SIZE[node.dt] == 8)
		emit_sized_opcode(ctx.code, node.dt, rx, 0xf7)
		emit(ctx.code, {mod_sm(.Direct, 0b110, rhs)})
		if node.itype == .U_Rem && node.dt == .I8 {
			next_sloc(ctx)

			// movsx edx, ah
			emit(ctx.code, {0x0F, 0xBE, 0xD4})
		}
	case .U_Mul_Hi:
		assert(node.dt in bac.INT_DTS)
		rhs := reg_of(ctx, node.inps[1])

		// mul $rhs
		rx := rex(RAX, rhs, RAX, node.dt == .I64)
		emit_sized_opcode(ctx.code, node.dt, rx, 0xf7)
		emit(ctx.code, {mod_sm(.Direct, 0b100, rhs)})
		if node.dt == .I8 {
			next_sloc(ctx)

			// movzx edx, ah
			emit(ctx.code, {0x0F, 0xB6, 0xD4})
		}
	case .Split:
		dst := reg_of(ctx, instr)
		src := reg_of(ctx, node.inps[0])
		dst_off := bac.spill_slot_offset(ctx, dst)
		src_off := bac.spill_slot_offset(ctx, src)
		assert(dst.kind == src.kind)

		d_spill := int(dst.index) >= ctx.spill_boundary[dst.kind]
		s_spill := int(src.index) >= ctx.spill_boundary[src.kind]

		if dst == FLAGS {
			if s_spill {
				// cmp byte/word/dword/qword [rsp + $src_off], 0
				rx := rex(RAX, RSP, NO_INDEX, node.dt == .I64)
				emit_sized_opcode(ctx.code, node.dt, rx, 0x81)
				spill_indirect_addr(ctx, Reg(7), src_off)
				emit_imm_for_dt(ctx.code, node.dt, 0)
			} else {
				// test $src, $src
				rx := rex(src, src, NO_INDEX, node.dt == .I64)
				emit_sized_opcode(ctx.code, node.dt, rx, 0x85)
				emit(ctx.code, {mod_rm(.Direct, src, src)})
			}
			break
		}
		if src == FLAGS {
			cc, unordered := condition_for(ctx, node.inps[0])
			if d_spill {
				// mov qword [rsp + $dst_off], 0
				emit(ctx.code, {0x48, 0xC7})
				spill_indirect_addr(ctx, RAX, dst_off)
				bac.emit_anys(ctx.code, u32(0))
				// setcc byte [rsp + $dst_off]
				emit(ctx.code, {0x0F, 0x90 | cc})
				spill_indirect_addr(ctx, RAX, dst_off)
			} else {
				// setcc $dst
				rx := rex(RAX, dst, NO_INDEX, false)
				emit(ctx.code, {rx, 0x0F, 0x90 | cc, mod_sm(.Direct, 0, dst)})
			}
			if unordered {
				// jnp $after_unordered
				emit(ctx.code, {0x7B, 0})
				patch := ctx.code.pos - 1
				if d_spill {
					// mov byte [rsp + $dst_off], $unordered_result
					emit(ctx.code, {0xC6})
					spill_indirect_addr(ctx, RAX, dst_off)
					emit(ctx.code, {u8(cc == 5)})
				} else {
					// mov $dst(byte), $unordered_result
					rx := rex(RAX, dst, NO_INDEX, false)
					emit(ctx.code, {rx, 0xB0 + u8(dst.index & 7), u8(cc == 5)})
				}
				ctx.code.ptr[patch] = u8(ctx.code.pos - patch - 1)
			}
			if !d_spill {
				// movzx $dst, $dst(byte)
				rx := rex(dst, dst, NO_INDEX, false)
				emit(ctx.code, {rx, 0x0F, 0xB6, mod_rm(.Direct, dst, dst)})
			}
			break
		}

		if dst.kind == RK_VECTOR && node.dt == .V128 {
			if d_spill && s_spill {
				TMP :: XMM15

				// movups [rsp + $temp_slot_offset], $TMP
				emit(ctx.code, {rex(TMP, RSP, RAX, false), 0x0f, 0x11})
				spill_indirect_addr(ctx, TMP, ctx.temp_slot_offset)

				// movups $TMP, [rsp + $src_off]
				emit(ctx.code, {rex(TMP, RSP, RAX, false), 0x0f, 0x10})
				spill_indirect_addr(ctx, TMP, src_off)

				// movups [rsp + $dst_off], $TMP
				emit(ctx.code, {rex(TMP, RSP, RAX, false), 0x0f, 0x11})
				spill_indirect_addr(ctx, TMP, dst_off)

				// movups $TMP, [rsp + $temp_slot_offset]
				emit(ctx.code, {rex(TMP, RSP, RAX, false), 0x0f, 0x10})
				spill_indirect_addr(ctx, TMP, ctx.temp_slot_offset)
			} else if d_spill {
				// movups [rsp + $dst_off], $src
				emit(ctx.code, {rex(src, RSP, RAX, false), 0x0f, 0x11})
				spill_indirect_addr(ctx, src, dst_off)
			} else if s_spill {
				// movups $dst, [rsp + $src_off]
				emit(ctx.code, {rex(dst, RSP, RAX, false), 0x0f, 0x10})
				spill_indirect_addr(ctx, dst, src_off)
			} else {
				// movups $dst, $src
				rx := rex(dst, src, RAX, false)
				emit(ctx.code, {rx, 0x0f, 0x10, mod_rm(.Direct, dst, src)})
			}
			break
		}

		if dst.kind == RK_VECTOR {
			// movss/movsd based moves for xmm live ranges
			fpfx: u8 = node.dt == .F64 ? 0xF2 : 0xF3

			if d_spill && s_spill {

				TMP :: XMM15

				// movss/movsd [rsp + $temp_slot_offset], $TMP
				emit(ctx.code, {fpfx, rex(TMP, RSP, RAX, false), 0x0f, 0x11})
				spill_indirect_addr(ctx, TMP, ctx.temp_slot_offset)

				// movss/movsd $TMP, [rsp + $src_off]
				emit(ctx.code, {fpfx, rex(TMP, RSP, RAX, false), 0x0f, 0x10})
				spill_indirect_addr(ctx, TMP, src_off)

				// movss/movsd [rsp + $dst_off], $TMP
				emit(ctx.code, {fpfx, rex(TMP, RSP, RAX, false), 0x0f, 0x11})
				spill_indirect_addr(ctx, TMP, dst_off)

				// movss/movsd $TMP, [rsp + $temp_slot_offset]
				emit(ctx.code, {fpfx, rex(TMP, RSP, RAX, false), 0x0f, 0x10})
				spill_indirect_addr(ctx, TMP, ctx.temp_slot_offset)
			} else if d_spill {
				// movss/movsd [rsp + $dst_off], $src
				emit(ctx.code, {fpfx, rex(src, RSP, RAX, false), 0x0f, 0x11})
				spill_indirect_addr(ctx, src, dst_off)
			} else if s_spill {
				// movss/movsd $dst, [rsp + $src_off]
				emit(ctx.code, {fpfx, rex(dst, RSP, RAX, false), 0x0f, 0x10})
				spill_indirect_addr(ctx, dst, src_off)
			} else {
				// movss/movsd $dst, $src
				rx := rex(dst, src, RAX, false)
				emit(ctx.code, {fpfx, rx, 0x0f, 0x10, mod_rm(.Direct, dst, src)})
			}
			break
		}

		if d_spill && s_spill {
			TMP :: R15

			// mov [rsp + $temp_slot_offset], $TMP
			emit(ctx.code, {rex(TMP, RSP, RAX, true), 0x89})
			spill_indirect_addr(ctx, TMP, ctx.temp_slot_offset)

			// mov $TMP, [rsp + $src_offset]
			emit(ctx.code, {rex(TMP, RSP, RAX, true), 0x8b})
			spill_indirect_addr(ctx, TMP, src_off)

			// mov [rsp + $dst_offset], $src
			emit(ctx.code, {rex(TMP, RSP, RAX, true), 0x89})
			spill_indirect_addr(ctx, TMP, dst_off)

			// mov $TMP, [rsp + $src_offset]
			emit(ctx.code, {rex(TMP, RSP, RAX, true), 0x8b})
			spill_indirect_addr(ctx, TMP, ctx.temp_slot_offset)
		} else if d_spill {
			// mov [rsp + $dst_offset], $src
			fmt.assertf(int(src) < 16, "%v", node.node)

			emit(ctx.code, {rex(src, RSP, RAX, true), 0x89})
			spill_indirect_addr(ctx, src, dst_off)
		} else if s_spill {
			// mov $dst, [rsp + $src_offset]
			emit(ctx.code, {rex(dst, RSP, RAX, true), 0x8b})
			spill_indirect_addr(ctx, dst, src_off)
		} else {
			// mov $dst, $src
			rx := rex(src, dst, RAX, true)
			emit(ctx.code, {rx, 0x89, mod_rm(.Direct, src, dst)})
		}

		spill_indirect_addr :: proc(ctx: ^Ctx, reg: Reg, off: i32) {
			emit_indirect_addr(ctx, reg, RSP, NO_INDEX, 1, off, 0)
		}

	case .Return:
		emit_cfi(ctx, .Remember_State)

		cfa := u32(ctx.pushed) + AMD64_CFI_SPEC.initial_cfa_offset

		if ctx.stack_size != 0 {
			// sub rsp, -$ctx.stack_size
			emit_imm_op(ctx.code, 0x81, 0b000, RSP, ctx.stack_size)
			next_sloc(ctx)
			emit_cfi(ctx, .Def_Cfa_Offset, arg = cfa)
		}

		#reverse for reg in ctx.callee_saved[RK_GENERAL] {
			if bit_arr.contains(ctx.used, int(reg)) {
				// pop $reg
				emit_single_op(ctx.code, 0x58, reg)
				next_sloc(ctx)

				cfa -= 8
				emit_cfi(ctx, .Restore_Reg, reg = u8(reg.index))
				emit_cfi(ctx, .Def_Cfa_Offset, arg = cfa)
			}
		}

		// ret
		emit(ctx.code, {0xc3})
		emit_cfi(ctx, .Restore_State)
	}

	next_sloc(ctx)
}

condition_for :: proc(ctx: ^$C/Ctx, id: Node_ID) -> (cc: u8, unordered: bool) {
	id := id
	@(static, rodata)
	CONDITIONS := #partial [Node_Type][2]u8 {
		.Eq         = {4, 4},
		.Ne         = {5, 5},
		.Lt         = {0xC, 7},
		.Le         = {0xE, 3},
		.Gt         = {0xF, 7},
		.Ge         = {0xD, 3},
		.U_Lt       = {2, 2},
		.U_Le       = {6, 6},
		.U_Gt       = {7, 7},
		.U_Ge       = {3, 3},
		.AMD64_Eq   = {4, 4},
		.AMD64_Ne   = {5, 5},
		.AMD64_Lt   = {0xC, 2},
		.AMD64_Le   = {0xE, 6},
		.AMD64_Gt   = {0xF, 7},
		.AMD64_Ge   = {0xD, 3},
		.AMD64_U_Lt = {2, 2},
		.AMD64_U_Le = {6, 6},
		.AMD64_U_Gt = {7, 7},
		.AMD64_U_Ge = {3, 3},
	}
	node := expand_node(ctx, id)
	for node.itype == .Split {
		id = node.inps[0]
		if reg_of(ctx, id) != FLAGS do return 5, false
		node = expand_node(ctx, id)
	}
	dt := get_node(ctx, node.inps[0]).dt
	mem_op := aextra(ctx, node, Mem_Op)
	if mem_op != nil && mem_op.mem_mode != .None do dt = mem_op.dt
	is_float := dt in bac.FLOAT_DTS
	cc = CONDITIONS[atype(node)][int(is_float)]
	unordered = is_float && (cc == 4 || cc == 5)
	return
}

emit_branch :: proc(ctx: ^Ctx, cc: u8, dest: u32) {
	append(
		&ctx.local_relocs,
		Local_Reloc{dest = dest, offset = u32(ctx.code.pos) + 2},
	)
	// jcc $dest
	emit(ctx.code, {0x0F, 0x80 | cc, 0, 0, 0, 0})
}

reg_and_disp_of :: proc(ctx: ^Ctx, id: Node_ID) -> (Reg, i32, u32) {
	node := get_node(ctx, id)
	if node.itype == .Global {
		bac.emit_big_constant_from_global(ctx, node)

		// bias by one so that global 0 is distinguishable from the "no
		// relocation" sentinel used by emit_indirect_addr
		assert(!bac.is_thread_local_global(ctx, id))
		return RIP, 0, bac.get_extra(ctx, node, bac.Global).idx + 1
	}
	if node.itype == .Local {
		return RSP, i32(bac.get_extra(ctx, node, bac.Local).offset), 0
	}
	fmt.assertf(int(node.gvn) < len(ctx.allocs), "%v", node)
	return ctx.allocs[node.gvn], 0, 0
}

emit_single_op :: proc(code: ^arna.Allocator, op_base: u8, dst: Reg) {
	emit(code, {rex(RAX, dst, RAX, true), op_base + u8(dst.index & 0b111)})
}

mod_from_dis :: proc(dis: i64) -> Mod {
	switch dis {
	case 0:
		return .Indirect
	case -128 ..< 127:
		return .Indirect_Disp8
	case:
		return .Indirect_Disp32
	}
}

emit_indirect_addr :: proc {
	emit_indirect_addr_reg,
	emit_indirect_addr_op,
}

emit_indirect_addr_op :: #force_inline proc(
	ctx: ^Ctx,
	op: u8,
	base: Reg,
	index: Reg,
	#any_int scale: u64,
	#any_int dis: i64,
	reloc: u32,
	#any_int tb: i64 = 0,
) {
	emit_indirect_addr(ctx, Reg(op), base, index, scale, dis, reloc, tb)
}

emit_indirect_addr_reg :: proc(
	ctx: ^Ctx,
	reg: Reg,
	base: Reg,
	index: Reg,
	#any_int scale: u64,
	#any_int dis: i64,
	reloc: u32,
	#any_int trailing_imm: i64 = 0,
	kind: bac.Reloc_Kind = .Global,
) {
	scl := max(scale, 1)
	timm := min(trailing_imm, 4)

	mod := mod_from_dis(dis)

	assert(mod != .Direct)

	ill_base := base == RSP || base == R12

	rip_relative := reloc != 0
	if rip_relative {
		assert(base == RIP)
		mod = .Indirect
	} else if mod == .Indirect && (base == R13 || base == RBP) {
		mod = .Indirect_Disp8
	}

	if index != NO_INDEX || ill_base || scl != 1 {
		emit(ctx.code, {mod_rm(mod, reg, RSP), sib(base, index, scl)})
	} else {
		emit(ctx.code, {mod_rm(mod, reg, base)})
	}

	switch mod {
	case .Indirect:
		if rip_relative do bac.emit_anys(ctx.code, u32(dis - timm))
	case .Indirect_Disp8:
		emit(ctx.code, {u8(dis)})
	case .Indirect_Disp32:
		bac.emit_anys(ctx.code, u32(dis))
	case .Direct:
		fallthrough
	case:
		fmt.panicf("unreachable")
	}

	if reloc != 0 {
		bac.add_reloc(ctx.relocs)^ = {
			offset = u32(ctx.code.pos - ctx.code_start),
			kind   = kind,
			size   = .r32,
			id     = reloc - 1,
		}
	}
}

emit_imm_op :: proc(
	code: ^arna.Allocator,
	op: u8,
	mod: u8,
	dst: Reg,
	#any_int imm: i64,
) {
	is_small_imm := imm >= -128 && imm <= 127

	rx := rex(dst, RAX, RAX, true)
	emit(code, {rx, op + 2 * u8(is_small_imm), mod_rm(.Direct, Reg(mod), dst)})

	if is_small_imm {
		emit(code, {u8(imm)})
	} else {
		bac.emit_anys(code, u32(imm))
	}
}

Mod :: enum u8 {
	Indirect,
	Indirect_Disp8,
	Indirect_Disp32,
	Direct,
}

mod_rm :: proc(mod: Mod, reg: Reg, r_m: Reg) -> u8 {
	Mod_Rm :: bit_field u8 {
		r_m: u16 | 3,
		reg: u16 | 3,
		mod: Mod | 2,
	}

	return u8(Mod_Rm{mod = mod, reg = reg.index, r_m = r_m.index})
}

mod_sm :: #force_inline proc(mod: Mod, #any_int sub: int, r_m: Reg) -> u8 {
	return mod_rm(mod, Reg(sub), r_m)
}

sib :: proc(base: Reg, index: Reg, #any_int scale: int) -> u8 {
	Sib :: bit_field u8 {
		base:  u16 | 3,
		index: u16 | 3,
		scale: u8  | 2,
	}

	assert(intrinsics.count_ones(scale) == 1 && scale <= 8)

	return u8(
		Sib {
			base = base.index,
			index = index.index,
			scale = u8(intrinsics.count_trailing_zeros(scale)),
		},
	)
}

rex :: proc(reg, ptr, idx: Reg, wide: bool) -> u8 {
	res: u8 = NOOP_REX

	if wide do res |= 0b0000_1000
	if reg.index >= 8 do res |= 0b0000_0100
	if idx.index >= 8 do res |= 0b0000_0010
	if ptr.index >= 8 do res |= 0b0000_0001

	return res
}

VEX3 :: struct {
	b0, b1, b2: u8,
}

Vex_Map :: enum u8 {
	_0F   = 1,
	_0F38 = 2,
	_0F3A = 3,
}

Vex_PP :: enum u8 {
	None = 0,
	P66  = 1,
	F3   = 2,
	F2   = 3,
}

vex3 :: proc(
	reg, ptr, idx, vvvv: Reg,
	wide: bool,
	mapa: Vex_Map,
	pp: Vex_PP,
	l: bool,
) -> (
	b0: u8 = 0xC4,
	b1: u8,
	b2: u8,
) {
	if reg.index < 8 do b1 |= 0b1000_0000
	if idx.index < 8 do b1 |= 0b0100_0000
	if ptr.index < 8 do b1 |= 0b0010_0000

	b1 |= u8(mapa) & 0b1_1111

	if wide do b2 |= 0b1000_0000

	b2 |= (u8(~vvvv.index) & 0b1111) << 3

	if l do b2 |= 0b0000_0100

	b2 |= u8(pp)

	return 0xC4, b1, b2
}

emit_imm_for_dt :: proc(
	code: ^arna.Allocator,
	dt: bac.Node_Datatype,
	imm: i32,
) {
	switch dt {
	case .Void, .Mem:
		fmt.panicf("")
	case .I8:
		bac.emit_anys(code, i8(imm))
	case .I16:
		bac.emit_anys(code, i16(imm))
	case .I64, .I32, .F32:
		bac.emit_anys(code, imm)
	case .F64, .V128, .V256, .V512:
		fmt.panicf("no")
	}
}

emit_extended_sized_opcode :: proc(
	code: ^arna.Allocator,
	dt: bac.Node_Datatype,
	rx: u8,
	op: u8,
) {
	switch dt {
	case .Void, .Mem:
		fmt.panicf("")
	case .I8:
		emit(code, {rx, 0x0f, op - 1})
	case .I16:
		emit(code, {0x66, rx, 0x0f, op})
	case .I32, .I64:
		emit(code, {rx, 0x0f, op})
	case .F32, .F64, .V128, .V256, .V512:
		fmt.panicf("no")
	}
}

emit_sized_opcode :: proc(
	code: ^arna.Allocator,
	dt: bac.Node_Datatype,
	rx: u8,
	op: u8,
) {
	switch dt {
	case .Void, .Mem:
		fmt.panicf("")
	case .I8:
		emit(code, {rx, op - 1})
	case .I16:
		emit(code, {0x66, rx, op})
	case .I32, .I64, .F32:
		emit(code, {rx, op})
	case .F64, .V128, .V256, .V512:
		fmt.panicf("no")
	}
}

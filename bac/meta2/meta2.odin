package bac_meta2

import ".."
import "../amd64"
import "../arm64"
import "../intel_xelp"
import "../meta"
import "../ssa"
import "../wasm"

main :: proc() {
	when ssa.SPEC_NOT_PRESENT {
		SSA_CLASSES := [ssa.Node_Type]meta.Class_Spec {
			.Scope = {
				id = ssa.Scope,
				args = {"cfg"},
				default_type = .Void,
				api = true,
			},
			.Lazy_Phi = {args = {"reg", "lhs"}, extra_capacity = 1},
			.Mem_Scaffold = {
				id = ssa.Mem_Scaffold,
				args = {"prev", "direct_to"},
				default_type = .Mem,
				extra_args = {"id"},
			},
		}

		meta.generate_spec(
			meta.Spec_Gen_Input {
				header_import = {
					"import bac \"..\"",
					"Reg_Kind :: bac.Reg_Kind",
					"Class_Flag :: bac.Class_Flag",
				},
				classes = {
					meta.class_array(&meta.IDEAL_CLASSES, gen_ctors = false),
					meta.class_array(&SSA_CLASSES),
				},
			},
			"bac/ssa",
		)
	}

	when intel_xelp.SPEC_NOT_PRESENT {
		XELP_CLASSES := [intel_xelp.Node_Type]meta.Class_Spec {
			.Inv = {no_ctor = true, flags = {.Interned}},
			.Value_Eq ..= .Value_U_Ge = {no_ctor = true, flags = {.Interned}},
			.Extract_Lane = {id = bac.Tup, no_ctor = true, flags = {.Interned}},
			.Pair_Undef = {no_ctor = true, flags = {.Clonable}},
			.Insert_Half = {id = bac.Tup, no_ctor = true},
			.Store_A64 = {no_ctor = true, flags = {.Store}},
			.Lane_Sequence = {no_ctor = true, flags = {.Interned}},
			.Mul_Lo16 ..= .Mul_Hi16 = {no_ctor = true, flags = {.Interned}},
		}

		meta.generate_spec(
			meta.Spec_Gen_Input {
				header_import = {
					"import bac \"..\"",
					"Reg_Kind :: bac.Reg_Kind",
					"Class_Flag :: bac.Class_Flag",
				},
				classes = {
					meta.class_array(&meta.IDEAL_CLASSES, gen_ctors = false),
					meta.class_array(&XELP_CLASSES),
				},
				datatype_to_reg_kind = #partial{.I8 ..= .V512 = intel_xelp.RK_GRF},
				spill_boundary = {intel_xelp.GRF_COUNT, intel_xelp.FLAG_COUNT},
				common_reg_specs = {
					// TODO: this is not ideal to reserve so many registers for shit
					// and instead support this in the regalloc but that is a big task
					{"GRF", intel_xelp.RK_GRF, {~i64(1), ~i64(0x3 << 54)}},
					{
						"GRF_PAIR",
						intel_xelp.RK_GRF,
						{~i64(1), ~i64(0x7 << 53) & max(i64)},
					},
					{"FLAG", intel_xelp.RK_FLAG, {0xf, 0}},
				},
			},
			"bac/intel_xelp",
		)
	}

	when amd64.SPEC_NOT_PRESENT {
		AMD64_SIMPLE_BIN_OP_SPEC :: meta.Class_Spec {
			id      = amd64.Mem_Op,
			no_ctor = true,
		}

		AMD64_COMPARISON_SPEC :: meta.Class_Spec {
			id      = amd64.Mem_Op,
			no_ctor = true,
			flags   = {.Clonable},
		}

		AMD64_SIMPLE_SHIFT_OP_SPEC :: meta.Class_Spec {
			id      = amd64.Mem_Op,
			no_ctor = true,
		}

		AMD64_SIMPLE_UN_OP_SPEC :: meta.Class_Spec {
			id      = amd64.Mem_Op,
			no_ctor = true,
		}

		AMD64_CLASSES := [amd64.Node_Type]meta.Class_Spec {
			.AMD64_Add ..= .AMD64_Xor = AMD64_SIMPLE_BIN_OP_SPEC,
			.AMD64_Eq ..= .AMD64_U_Ge = AMD64_COMPARISON_SPEC,
			.AMD64_Shl ..= .AMD64_U_Shr = AMD64_SIMPLE_SHIFT_OP_SPEC,
			.AMD64_Neg ..= .AMD64_Not = AMD64_SIMPLE_UN_OP_SPEC,
			.AMD64_Pcmpeq = {no_ctor = true, flags = {.Interned}},
			.AMD64_Padd ..= .AMD64_Psub = AMD64_SIMPLE_BIN_OP_SPEC,
			.AMD64_Psadbw ..= .AMD64_Packsswb = {args = {"lhs", "rhs"}},
			.AMD64_Pshufd = {id = amd64.Mem_Op, no_ctor = true},
			.AMD64_Pshuflw = {id = amd64.Mem_Op, no_ctor = true},
			.AMD64_Pshufb = {id = amd64.Mem_Op, no_ctor = true},
			.AMD64_Pextr = {id = amd64.Mem_Op, no_ctor = true},
			.AMD64_Mul ..= .AMD64_Div = AMD64_SIMPLE_BIN_OP_SPEC,
			.AMD64_Lea = {id = amd64.Mem_Op, no_ctor = true},
			.AMD64_Load = {id = amd64.Mem_Op, flags = {.Load}, no_ctor = true},
			.AMD64_Store = {id = amd64.Mem_Op, flags = {.Store}, no_ctor = true},
			.AMD64_Mul8 = {no_ctor = true, flags = {.Interned}},
			.AMD64_Fma_213 = {id = amd64.Mem_Op, no_ctor = true},
			.AMD64_Atomic_Load ..= .AMD64_Cmpxchg = {id = amd64.Mem_Op, flags = {.Store}, no_ctor = true},
		}

		meta.generate_spec(
			meta.Spec_Gen_Input {
				// %w-formatted table values bake in bare Reg_Kind/Class_Flag
				// names, so alias them locally instead of teaching the
				// generator about every %w call site
				header_import = {
					"import bac \"..\"",
					"Reg_Kind :: bac.Reg_Kind",
					"Class_Flag :: bac.Class_Flag",
				},
				classes = {
					meta.class_array(&meta.IDEAL_CLASSES, gen_ctors = false),
					meta.class_array(&AMD64_CLASSES),
				},
				datatype_to_reg_kind = #partial{
					.I8 ..= .I64 = amd64.RK_GENERAL,
					.F32 ..= .V512 = amd64.RK_VECTOR,
				},
				spill_boundary = {int(amd64.FLAGS) + 1, 16},
				common_reg_specs = {
					{"GPA", amd64.RK_GENERAL, {0xFFFF & ~i64(1 << uint(amd64.RSP))}},
					{
						"GPA_SPILL",
						amd64.RK_GENERAL,
						{~i64(1 << uint(amd64.RSP) | 1 << uint(amd64.FLAGS))},
					},
					{"GPA_SPLIT", amd64.RK_GENERAL, {~i64(1 << uint(amd64.RSP))}},
					{"XMM", amd64.RK_VECTOR, {0xFFFF}},
					{"XMM_SPILL", amd64.RK_VECTOR, {~i64(0)}},
				},
			},
			"bac/amd64",
		)
	}

	when wasm.SPEC_NOT_PRESENT {
		WASM_CLASSES := [wasm.Node_Type]meta.Class_Spec {
			.WASM_Store = {id = wasm.Mem_Op, no_ctor = true, flags = {.Store}},
			.WASM_Load = {id = wasm.Mem_Op, no_ctor = true, flags = {.Load}},
			.Get_Local = {no_ctor = true},
			.Set_Local = {no_ctor = true},
			.Tee_Local = {no_ctor = true},
			.Drop = {no_ctor = true},
			.Stub = {no_ctor = true},
			.Extract_Lane_U = {
				id = wasm.Lane_Op,
				args = {"vec"},
				extra_args = {"laneidx"},
				pass_lane = true,
			},
			.WASM_Shl ..= .WASM_U_Shr = {no_ctor = true},
			.WASM_Read ..= .WASM_Atomic_Cas = {id = wasm.Mem_Op, no_ctor = true, flags = {.Store}},
		}

		meta.generate_spec(
			meta.Spec_Gen_Input {
				// %w-formatted table values bake in bare Reg_Kind/Class_Flag
				// names, so alias them locally instead of teaching the
				// generator about every %w call site
				header_import = {
					"import bac \"..\"\n",
					"Reg_Kind :: bac.Reg_Kind\n",
					"Class_Flag :: bac.Class_Flag\n",
				},
				classes = {
					meta.class_array(&meta.IDEAL_CLASSES, gen_ctors = false),
					meta.class_array(&WASM_CLASSES),
				},
				datatype_to_reg_kind = #partial{
					.I8 ..= .I32 = wasm.RK_I32,
					.I64 = wasm.RK_I64,
					.F32 = wasm.RK_F32,
					.F64 = wasm.RK_F64,
					.V128 = wasm.RK_V128,
				},
				spill_boundary = {0 ..= wasm.RK_COUNT = 64},
			},
			"bac/wasm",
		)
	}

	when arm64.SPEC_NOT_PRESENT {
		ARM64_CLASSES := [arm64.Node_Type]meta.Class_Spec {
			.Msub = {args = {"multiplicant", "multiplier", "subtractant"}},
			.Cmlt = {args = {"lhs"}, pass_lane = true, default_type = .V128},
			.Ext = {
				id = arm64.Arm64_Op,
				default_type = .V128,
				args = {"lhs", "rhs"},
				extra_args = {"aux"},
				pass_lane = true,
			},
			.Zip1 = {default_type = .V128, args = {"lsh", "rhs"}, pass_lane = true},
			.Addv128 = {args = {"vec"}, pass_lane = true},
			.Umov = {id = arm64.Arm64_Op, args = {"vec"}, extra_args = {"aux"}},
			.Cnt = {args = {"vec"}},
			.Lslv ..= .Lsrv = {no_ctor = true},
			.Bic = {args = {"lhs", "rhs"}},
			.Ldclr = {id = bac.Atomic, no_ctor = true, flags = {.Store}},
		}

		meta.generate_spec(
			meta.Spec_Gen_Input {
				header_import = {
					"import bac \"..\"\n",
					"Reg_Kind :: bac.Reg_Kind\n",
					"Class_Flag :: bac.Class_Flag\n",
				},
				classes = {
					meta.class_array(&meta.IDEAL_CLASSES, gen_ctors = false),
					meta.class_array(&ARM64_CLASSES),
				},
				datatype_to_reg_kind = #partial{
					.I8 ..= .I64 = arm64.RK_GENERAL,
					.F32 ..= .V512 = arm64.RK_VECTOR,
				},
				spill_boundary = {int(arm64.FLAGS) + 1, 32},
				common_reg_specs = {
					{"GPA", arm64.RK_GENERAL, {0x3FFFFFFF}},
					{
						"GPA_SPILL",
						arm64.RK_GENERAL,
						{~i64(1 << uint(arm64.SP) | 1 << 30 | 1 << uint(arm64.FLAGS))},
					},
					{
						"GPA_SPLIT",
						arm64.RK_GENERAL,
						{~i64(1 << uint(arm64.SP) | 1 << 30)},
					},
					{"VEC", arm64.RK_VECTOR, {0xFFFFFFFF}},
					{"VEC_SPILL", arm64.RK_VECTOR, {~i64(0)}},
				},
			},
			"bac/arm64",
		)
	}
}

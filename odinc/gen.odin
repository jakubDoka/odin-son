package odin_son

import "../bac"
import "../bac/amd64"
import "../bac/arm64"
import "../bac/intel_xelp"
import "../bac/regalloc"
import "../bac/ssa"
import "../bac/wasm"
import "../utils/arna"
import "base:runtime"
import "core:fmt"
import "core:mem"
import "core:odin/ast"
import "core:odin/tokenizer"
import "core:slice"
import "core:strconv"
import "typecheck"

CALL_PREFIX :: bac.CALL_PREFIX
get_node_type :: typecheck.get_node_type
type_to_dt :: typecheck.type_to_dt
type_size :: typecheck.type_size
type_align :: typecheck.type_align
unpack_type :: typecheck.unpack_type

Gen_Ctx :: typecheck.Gen_Ctx
Type :: typecheck.Type
Node_ID :: bac.Node_ID
expand_node :: bac.expand_node
get_node :: bac.get_node
index_offset :: ssa.compute_index_offset

Opt_Level :: struct {
	name:        string,
	flags:       bac.Opt_Flags,
	ralloc_mode: regalloc.Mode,
}

OPT_LEVELS :: [?]Opt_Level {
	{"none-quick", {}, .with_scan},
	{"none", {}, .with_coloring},
	{"moderate-quick", {.Widen, .Local_Peeps}, .with_scan},
	{"moderate", {.Widen, .Local_Peeps}, .with_coloring},
	{"all", {.Widen, .Local_Peeps, .Mem_Opt, .Loop_Opt}, .with_coloring},
	{"aggresive", ~{}, .with_coloring},
}

Target_ID :: enum {
	AMD64,
	Wasm64,
	Arm64,
	Intel_Xelp,
}

TARGETS := [Target_ID]typecheck.Target {
	.AMD64      = {
		"amd64",
		&amd64.CC_TABLE[amd64.AMD64_SYSTEMV_CC],
		&amd64.SPEC,
		amd64.OPT_HINTS,
		emit_elf,
	},
	.Wasm64     = {
		"wasm64",
		&wasm.CC_TABLE[wasm.WASM_SYSTEMV_CC],
		&wasm.SPEC,
		wasm.OPT_HINTS,
		emit_wasm_module,
	},
	.Arm64      = {
		"arm64",
		&arm64.CC_TABLE[arm64.ARM64_SYSTEMV_CC],
		&arm64.SPEC,
		arm64.OPT_HINTS,
		emit_elf,
	},
	.Intel_Xelp = {
		"intel_xelp",
		&intel_xelp.CC_TABLE[intel_xelp.XELP_CC],
		&intel_xelp.SPEC,
		{},
		emit_shader,
	},
}

emit_shader :: proc(ctx: ^Gen_Ctx, allocator := context.allocator) -> []u8 {
	for prc in ctx.procs {
		if typecheck.is_shader_entry(ctx, prc) {
			return slice.clone(prc.out.code, allocator)
		}
	}
	panic("missing shader entrypoint")
}

Abi_Param :: struct {
	by_ptr:     bool,
	using base: ssa.Abi_Param,
}

Abi_Type :: enum int {
	Odin,
	C,
}

Abi_Sm :: struct {
	type:      Abi_Type,
	used_regs: []int,
}

X86_Reg_Class :: enum u8 {
	No_Class,
	Sse_32,
	Sse,
	Sse_Up,
	Integer,
}

Param_Gen :: struct {
	using sm:  Abi_Sm,
	using gen: ssa.Param_Gen,
}

arg_gen_next :: proc(
	ctx: ^Gen_Ctx,
	gen: ^Param_Gen,
	ty: Type,
	name: string,
) -> (
	apa: Abi_Param,
	value: Node_ID,
	ok: bool,
) {
	apa = abi_sm_add(ctx, gen, ty) or_return
	ok = true
	mem: Node_ID
	mem, value = ssa.arg_gen_next(ctx, ctx_mem(ctx), gen, name, &apa)
	ctx_set_mem(ctx, mem)
	return
}

x86_reg_class_classify :: proc(
	ty: Type,
) -> (
	slots: [dynamic; 2]bac.Node_Datatype,
	ok: bool,
) {
	MAX_SIZE :: 512 / 64
	class_slots: [MAX_SIZE]X86_Reg_Class

	size := type_size(ty)

	if size > MAX_SIZE * 8 do return

	// NOTE: the vector is a single SSE + SSEUP pair, passed whole in one register
	if _, is_simd := unpack_type(typecheck.strip_named(ty)).(^typecheck.Simd);
	   is_simd && size == 16 {
		append(&slots, bac.Node_Datatype.V128)
		ok = true
		return
	}

	classify(ty, class_slots[:]) or_return

	relevant := class_slots[:(size + 7) / 8]

	assert(!slice.contains(relevant, X86_Reg_Class.Sse_Up), "TODO")

	if len(relevant) > 2 do return

	@(static, rodata)
	X86_REG_CLASS_TO_DT := #partial [X86_Reg_Class]bac.Node_Datatype {
		.Integer = .I64,
		.Sse_32  = .F32,
		.Sse     = .F64,
	}

	for v in relevant {
		dt := X86_REG_CLASS_TO_DT[v]
		append(&slots, dt)
	}

	ok = true
	return

	classify :: proc(ty: Type, slots: []X86_Reg_Class, offset: int = 0) -> bool {
		ty := typecheck.strip_named(ty)
		mem.is_aligned(rawptr(uintptr(offset)), typecheck.type_align(ty)) or_return

		@(static, rodata)
		TYPE_TO_REGLCASS := #partial [Type]X86_Reg_Class {
			.Void   = .No_Class,
			.Typeid = .Integer,
			.Bool ..= .Rawptr        = .Integer,
			.String = .Integer,
			.F32    = .Sse_32,
			.F64    = .Sse,
			.I128   = .Integer,
			.U128   = .Integer,
		}

		class: X86_Reg_Class

		#partial switch t in unpack_type(ty) {

		case typecheck.Pointer, ^typecheck.Proc_Type, typecheck.Multi_Pointer:
			slots[offset / 8] = .Integer
			return true
		case ^typecheck.Slice:
			slots[offset / 8] = .Integer
			slots[offset / 8 + 1] = .Integer
			return true
		case ^typecheck.Struct:
			// raw union fields overlap, the padding starts past the furthest
			// field end
			covered := 0
			for f, i in t.fields {
				classify(f.ty, slots, offset + f.offset) or_return

				// NOTE: better save then sorry, but we should optimize in the
				// future
				next_offset := t.size
				if i + 1 < len(t.fields) {
					next_offset = t.fields[i + 1].offset
				}
				covered = max(covered, f.offset + type_size(f.ty))
				for j in covered ..< next_offset {
					classify(.I8, slots, offset + j)
				}
			}
			return true
		case ^typecheck.Array:
			step := type_size(t.elem)
			for i in 0 ..< t.len {
				classify(t.elem, slots, offset + i * step) or_return
			}
			return true
		case ^typecheck.Enum:
			classify(t.backing, slots, offset) or_return
			return true
		case ^typecheck.Bit_Set:
			classify(t.underlying, slots, offset) or_return
			return true
		case ^typecheck.Bit_Field:
			classify(t.backing, slots, offset) or_return
			return true
		case ^typecheck.Union:
			for f in t.variants {
				classify(f, slots, offset) or_return
			}
			classify(t.tag_ty, slots, t.tag_offset)
			return true
		case ^typecheck.Simd:
			class = .Sse
		case:
			class = TYPE_TO_REGLCASS[ty]
		}

		if slots[offset / 8] == .Sse_32 do slots[offset / 8] = .Sse
		slots[offset / 8] = max(slots[offset / 8], class)
		if ty == .String || typecheck.in_set(ty, typecheck.WIDE_TYPES) {
			slots[offset / 8 + 1] = .Integer
		}

		return true
	}
}

abi_sm_add :: proc(
	ctx: ^Gen_Ctx,
	sm: ^Abi_Sm,
	ty: Type,
) -> (
	par: Abi_Param,
	ok: bool,
) {
	if len(sm.used_regs) != len(ctx.target.cc.args) {
		sm.used_regs = make([]int, len(ctx.target.cc.args))
	}

	cata, oka := x86_reg_class_classify(ty)

	par.dt = cata

	par.size = type_size(ty)
	par.real_size = par.size
	forced_stack := type_to_dt(ty) == .Void
	par.scalar = !forced_stack

	if !oka {
		switch sm.type {
		case .Odin:
			par.by_ptr = true
			par.scalar = true
			par.dt = {.I64}
			par.size = 0
		case .C:
			par.spilled = true
			par.size = 0
		}
		ok = true
		return
	}

	if len(ctx.target.cc.args) != 0 {
		for p in cata {
			rk := ctx.target.spec.datatype_to_reg_kind[p]
			par.spilled |= sm.used_regs[rk] >= len(ctx.target.cc.args[rk])
			sm.used_regs[rk] += 1
		}
	}

	if par.spilled {
		for p in cata {
			rk := ctx.target.spec.datatype_to_reg_kind[p]
			sm.used_regs[rk] -= 1
		}
	}

	par.copied |= len(par.dt) > 1 && !par.spilled
	par.copied |= len(par.dt) == 1 && forced_stack

	ok = len(par.dt) != 0
	if !par.copied do par.size = 0
	if par.scalar do par.dt = {type_to_dt(ty)}
	return
}

Prop :: struct {
	dest: Node_ID,
}

ctx_ctrl :: proc(ctx: ^Gen_Ctx) -> Node_ID {
	return bac.get_inputs(ctx, ctx.node_scope)[0]
}

ctx_mem :: proc(ctx: ^Gen_Ctx) -> Node_ID {
	return ssa.get_scope_value(ctx, ctx.node_scope, ctx.mem_slot)
}

ctx_set_mem :: proc(ctx: ^Gen_Ctx, mem: Node_ID) {
	ssa.set_scope_value(ctx, ctx.node_scope, ctx.mem_slot, mem)
}

Value :: bit_field u32 {
	id:        Node_ID | 31,
	is_lvalue: bool    | 1,
}

to_rvalue_ty :: proc(ctx: ^Gen_Ctx, value: Value, ty: Type) -> Node_ID {
	if !value.is_lvalue do return value.id
	dt := type_to_dt(ty)
	fmt.assertf(dt != .Void, "%v", ty)
	return field_load(ctx, "ultr", dt, value.id)
}

to_rvalue :: proc {
	to_rvalue_ty,
	to_rvalue_expr,
}

to_rvalue_expr :: proc(
	ctx: ^Gen_Ctx,
	value: Value,
	node: ^ast.Node,
) -> Node_ID {
	return to_rvalue(ctx, value, get_node_type(node))
}

emit_float_const :: proc(
	ctx: ^Gen_Ctx,
	dt: bac.Node_Datatype,
	value: f64,
) -> Node_ID {
	return bac.add_c_int(ctx, "fbits", dt, transmute(i64)value)
}

Sym :: union #no_nil {
	Value,
	int,
}

emit_lvalue :: proc(ctx: ^Gen_Ctx, expr: ^ast.Node) -> Sym {
	meta := typecheck.get_node_meta(expr)
	id, ok := expr.derived.(^ast.Ident)
	if !ok {
		return emit_nodes(ctx, {}, expr)
	}

	idmt := typecheck.get_ident_meta(id)

	switch idmt.kind {
	case .Poly:
		vl := ctx.poly_types[idmt.index]
		assert(vl.meta.type == .Int)
		return Value(
			bac.add_c_int(ctx, "cnst", type_to_dt(meta.type), i64(vl.meta.int)),
		)
	case .Local:
		fmt.assertf(idmt.index < len(ctx.scope), "%#v", id)
		switch idx in ctx.scope[idmt.index].idx {
		case int:
			return idx
		case Node_ID:
			return Value{id = idx, is_lvalue = true}
		case typecheck.Lit, ^typecheck.Decl:
			fmt.panicf("TODO %#v", expr.derived)
		}
	case .Decl:
		gv := idmt.decl

		if gv.is_mutable {
			g := bac.add_global(
				ctx,
				gv.name,
				{idx = gv.global_idx, thread_local = gv.thread_local},
			)
			ptr := bac.add_global_addr(ctx, gv.name, g)
			return Value{id = ptr, is_lvalue = true}
		} else {
			panic("no")
		}
	case .Const:
		if typecheck.strip_named(meta.type) == .String {
			return Value{id = emit_string(ctx, {}, meta.string^), is_lvalue = true}
		}

		return Value(bac.add_c_int(ctx, "cnst", type_to_dt(meta.type), idmt.value))
	case .Nil:
		#partial switch t in unpack_type(meta.type) {
		case ^typecheck.Slice:
			return Value{id = alloca(ctx, "nilslc", meta.type), is_lvalue = true}
		case:
			fmt.panicf("TODO: %v", meta.type)
		}
	case .Module:
	case .Builtin:
		return Value(bac.add_c_int(ctx, "cnst", type_to_dt(meta.type), idmt.value))
	}

	fmt.panicf(
		"TODO: undefined variable: %v %v %#v",
		id.name,
		idmt,
		expr.derived,
	)
}

store_value :: proc {
	store_value_ty,
	store_value_expr,
}

store_value_expr :: proc(
	ctx: ^Gen_Ctx,
	name: string,
	ptr: Node_ID,
	value: Value,
	node: ^ast.Node,
) {
	store_value(ctx, name, ptr, value, get_node_type(node))
}

store_value_ty :: proc(
	ctx: ^Gen_Ctx,
	name: string,
	ptr: Node_ID,
	value: Value,
	ty: Type,
) {
	if ptr == value.id && value.is_lvalue {
		return
	}

	if type_to_dt(ty) == .Void {
		fmt.assertf(value.is_lvalue, "%v %v", value, ty)
		ctx_set_mem(
			ctx,
			bac.add_copy(
				ctx,
				name,
				ctx_ctrl(ctx),
				ctx_mem(ctx),
				ptr,
				value.id,
				bac.add_c_int(ctx, "msize", .I64, i64(type_size(ty))),
			),
		)
	} else {
		field_store(ctx, name, ptr, 0, to_rvalue(ctx, value, ty))
	}
}

store_union :: proc(
	ctx: ^Gen_Ctx,
	dest: Node_ID,
	member_val: Value,
	u: ^typecheck.Union,
	member_ty: Type,
) {
	idx, ok := typecheck.union_variant_index(u, member_ty)
	assert(ok)
	store_value(ctx, "unionv", dest, member_val, member_ty)
	tag := bac.add_c_int(ctx, "utag", type_to_dt(u.tag_ty), i64(idx + 1))
	field_store(ctx, "utagst", dest, u.tag_offset, tag)
}

alloca :: proc(
	ctx: ^Gen_Ctx,
	name: string,
	ty: Type,
	zeroed := true,
	is_arg := false,
) -> Node_ID {
	root := is_arg ? ctx.entry : bac.find_node(ctx, .Mem)
	alloca := bac.add_local(ctx, name, root, is_arg ? 0 : ctx.local_scope)

	size := i32(min(type_size(ty), int(max(i32))))
	align := u32(min(type_align(ty), int(max(u32))))

	bac.set_local_layout(ctx, alloca, size, align)
	ptr := bac.add_local_addr(ctx, name, alloca)

	if zeroed {
		zero := bac.add_c_int(ctx, "zero", .I8, 0)
		size := bac.add_c_int(ctx, "size", .I64, i64(size))
		ctx_set_mem(
			ctx,
			bac.add_set(ctx, "zinit", ctx_ctrl(ctx), ctx_mem(ctx), ptr, zero, size),
		)
	}

	return ptr
}

field_offset :: ssa.add_field_offset

field_load :: proc(
	ctx: ^Gen_Ctx,
	name: string,
	dt: bac.Node_Datatype,
	base: Node_ID,
	offset: int = 0,
) -> Node_ID {
	return ssa.add_field_load(
		ctx,
		name,
		dt,
		ctx_ctrl(ctx),
		ctx_mem(ctx),
		base,
		offset,
	)
}

field_store :: proc(
	ctx: ^Gen_Ctx,
	name: string,
	base: Node_ID,
	offset: int,
	value: Node_ID,
) {
	ctx_set_mem(
		ctx,
		ssa.add_field_store(
			ctx,
			name,
			ctx_ctrl(ctx),
			ctx_mem(ctx),
			base,
			offset,
			value,
		),
	)
}

inline_and_optimize :: proc(
	ctx: ^Gen_Ctx,
	emit_ctx: ^bac.Codegen_Emit_Ctx,
) -> bool {
	perm := context.allocator
	context.allocator, _ = arna.scrath()

	S_Ctx :: struct {
		caller_to_callee: [][]u32,
		callee_to_caller: [][]u32,
		scc_asoc:         []SCC_Asoc,
		sccs:             [dynamic]SCC,
		stack:            [dynamic]u32,
		index:            int,
	}

	scc_order: [dynamic]int

	sctx: S_Ctx
	sctx.caller_to_callee = make([][]u32, len(ctx.procs))

	for src, i in ctx.procs {
		if len(src.stencil.mem) == 0 do continue

		slot: arna.Allocator
		prc: bac.Proc
		prc.node_spec = &ssa.SPEC
		prc.mem = &slot
		prc.temps = &arna.scratch
		bac.mount_stencil(&prc, src.stencil)

		sym, sc := bac.get_sym_count(&prc)
		sctx.caller_to_callee[i] = make([]u32, sc)
		for j := sc; sr in bac.sym_iter_next(&prc, sym, &j) {
			assert(sr.type == .Func)
			sctx.caller_to_callee[i][j] = sr.id
		}
	}

	sctx.callee_to_caller = make([][]u32, len(ctx.procs))

	for egs in sctx.caller_to_callee {
		for e in egs {
			slt := &sctx.callee_to_caller[e]
			slt^ = raw_data(slt^)[:len(slt^) + 1]
		}
	}

	for &egs in sctx.callee_to_caller {
		egs = make([]u32, len(egs))
		egs = egs[:0]
	}

	for egs, i in sctx.caller_to_callee {
		for e in egs {
			slt := &sctx.callee_to_caller[e]
			slt^ = raw_data(slt^)[:len(slt^) + 1]
			slt^[len(slt^) - 1] = u32(i)
		}
	}

	SCC :: struct {
		members: []u32,
		rc:      int,
	}

	SCC_Asoc :: struct {
		index, lowlink: int,
		scc_id:         int,
		on_stack:       bool,
	}

	sctx.scc_asoc = make([]SCC_Asoc, len(ctx.procs))

	for &scc, i in sctx.scc_asoc {
		if scc.index == 0 {
			strong_connect(&sctx, u32(i))
		}
	}

	strong_connect :: proc(sctx: ^S_Ctx, caller: u32) {
		stack_mark := len(sctx.stack)
		sctx.index += 1
		sctx.scc_asoc[caller].index = sctx.index
		sctx.scc_asoc[caller].lowlink = sctx.index
		sctx.scc_asoc[caller].on_stack = true
		append(&sctx.stack, caller)

		for callee in sctx.caller_to_callee[caller] {
			if sctx.scc_asoc[callee].index == 0 {
				strong_connect(sctx, callee)
				sctx.scc_asoc[caller].lowlink = min(
					sctx.scc_asoc[caller].lowlink,
					sctx.scc_asoc[callee].lowlink,
				)
			} else if sctx.scc_asoc[callee].on_stack {
				sctx.scc_asoc[caller].lowlink = min(
					sctx.scc_asoc[caller].lowlink,
					sctx.scc_asoc[callee].index,
				)
			}
		}

		if sctx.scc_asoc[caller].index == sctx.scc_asoc[caller].lowlink {
			for n in sctx.stack[stack_mark:] {
				sctx.scc_asoc[n].scc_id = len(sctx.sccs)
				sctx.scc_asoc[n].on_stack = false
			}
			scc: SCC
			scc.members = slice.clone(sctx.stack[stack_mark:])
			resize(&sctx.stack, stack_mark)
			append(&sctx.sccs, scc)
		}
	}

	for &scc, i in sctx.sccs {
		for m in scc.members {
			for edg in sctx.callee_to_caller[m] {
				id := sctx.scc_asoc[edg].scc_id
				oscc := &sctx.sccs[id]
				oscc.rc += int(id != i)
			}
		}
	}

	for scc, i in sctx.sccs {
		if scc.rc == 0 {
			append(&scc_order, i)
		}
	}

	for i := 0; i < len(scc_order); i += 1 {
		scc := &sctx.sccs[scc_order[i]]
		assert(scc.rc == 0)

		for m in scc.members {
			for edg in sctx.callee_to_caller[m] {
				id := sctx.scc_asoc[edg].scc_id
				oscc := &sctx.sccs[id]
				oscc.rc -= 1
				if oscc.rc == 0 do append(&scc_order, id)
			}
		}
	}

	Weight_Category :: enum {
		Light,
		Light_Medium,
		Medium,
		Medium_Heavy,
		Heavy,
	}

	weight_cata :: proc(weight: int) -> Weight_Category {
		switch weight {
		case 0 ..< 10:
			return .Light
		case 10 ..< 30:
			return .Light_Medium
		case 30 ..< 50:
			return .Medium
		case 50 ..< 100:
			return .Medium_Heavy
		case:
			return .Heavy
		}
	}

	weight_cata_can_merge :: proc(caller, callee: Weight_Category) -> bool {
		if caller < .Medium && callee > .Medium do return false
		return callee < .Medium || (caller == callee && caller == .Medium)
	}

	inline_count := 0
	for si in scc_order do for m in sctx.sccs[si].members {
		caller := &ctx.procs[m]
		if len(caller.stencil.mem) == 0 do continue
		bac.mount_stencil(ctx, caller.stencil)

		caller_wct := weight_cata(ctx.weight)

		sym, sc := bac.get_sym_count(ctx)
		for j := sc; sim in bac.sym_iter_next(ctx, sym, &j) {
			assert(sim.type == .Func)
			callee := &ctx.procs[sim.id]
			if len(callee.stencil.mem) == 0 do continue

			if sctx.scc_asoc[sim.id].scc_id == sctx.scc_asoc[m].scc_id {
				continue
			}

			slt := &sctx.callee_to_caller[sim.id]

			if callee.stencil.weight > 1000 do continue

			callee_wct := weight_cata(callee.stencil.weight * len(slt))
			if !weight_cata_can_merge(caller_wct, callee_wct) && len(slt) > 1 {
				continue
			}

			ssa.inline_call(ctx, sim.node, callee.stencil)
			inline_count += 1

			slt^ = slt^[:len(slt^) - 1]
			if len(slt) == 0 {
				delete(callee.stencil.mem, perm)
				bac.add_efficiency_stat(ctx, .duplicated_nodes, -int(callee.stencil.gvn))
				callee.stencil = {}
			}
		}

		ssa.opt({ctx, ctx.target.opt_hints})
		bac.compact(ctx)

		delete(caller.stencil.mem, perm)
		caller.stencil = bac.get_stencil(ctx)
		caller.stencil.mem = slice.clone(caller.stencil.mem, perm)
	}

	for &prc in ctx.procs {
		if len(prc.stencil.mem) == 0 do continue
		bac.mount_stencil(ctx, prc.stencil)
		emit_proc_code(ctx, emit_ctx, &prc)
	}

	return inline_count != 0
}

add_var :: proc(ctx: ^Gen_Ctx, var: typecheck.Variable) {
	if node, ok := var.idx.(typecheck.Node_ID); ok {
		ssa.decl_local(ctx, node, var.name, u64(var.type))
	}
	append(&ctx.scope, var)
	//append(&ctx.decls, typecheck.Local_Decl{var.name, var.type})
}

push_scope_value :: proc(ctx: ^Gen_Ctx, value: Node_ID) -> int {
	return ssa.push_scope_value(ctx, ctx.node_scope, value)
}

// NOTE: bac only describes variables that live in memory, so debug builds keep
// every named variable in a stack slot
spill_var :: proc(
	ctx: ^Gen_Ctx,
	name: string,
	value: Node_ID,
	ty: Type,
) -> Node_ID {
	ptr := alloca(ctx, name, ty, zeroed = false)
	store_value(ctx, name, ptr, Value{id = value}, ty)
	return ptr
}

emit_proc :: proc(
	ctx: ^Gen_Ctx,
	i: int,
	level: Opt_Level,
	emit_ctx: ^bac.Codegen_Emit_Ctx,
) {
	glob := context.allocator
	context.allocator, _ = arna.scrath()

	prc := &ctx.procs[i]
	if prc.sig == nil || prc.hidden do return

	ctx.prc_id = auto_cast i
	ctx.module = prc.module
	ctx.file = prc.file
	ctx.file_id = prc.file_id
	ctx.opt_flags = level.flags

	ctx.mems.scratch.pos = 0
	ctx.scope = make(
		[dynamic]typecheck.Variable,
		arna.allocator(&ctx.mems.scratch),
	)

	clear(&ctx.poly_types)
	for e in prc.polys {
		append(&ctx.poly_types, e)
	}

	rmem := ssa.start_proc(ctx, &ctx.mems.prc, &arna.scratch)

	ctx.node_scope = ssa.add_scope(ctx, "scope", ctx.entry)
	ctx.local_scope = bac.add_local_scope(ctx, "lscope", ctx.entry)
	ctx.mem_slot = push_scope_value(ctx, rmem)

	rabi := typecheck.ret_abi(prc.rets[:])
	ctx.ret_ptrs = nil

	gen: Param_Gen
	apa: Abi_Param

	ctx.ret_ptrs = make([]Node_ID, len(rabi.extras))

	for j in rabi.srets_start ..< len(rabi.extras) {
		apa, ctx.ret_ptrs[j] =
			arg_gen_next(ctx, &gen, .I64, "sret") or_else panic("")
		bac.pin(ctx, ctx.ret_ptrs[j])
		assert(!apa.spilled && !apa.by_ptr)
	}

	ctx.shader_params = nil
	shader_entry := typecheck.is_shader_entry(ctx, prc^)

	for ast_par, j in typecheck.preprocess_list(prc.lit.type.params) {
		if ast_par.is_const do continue
		name := ast_par.name
		par := prc.sig.params[j]

		if shader_entry {
			if kind, builtin := typecheck.shader_builtin(name.name); builtin {
				value := bac.add_raw(ctx, name.name, u16(kind), .I32, {ctx.entry})
				idx := push_scope_value(ctx, value)
				add_var(ctx, {name.name, idx, par, nil, {}})
				continue
			}
			if uniform, ok := unpack_type(par).(^typecheck.Struct); ok {
				ctx.shader_params = make([]Node_ID, (uniform.size + 31) / 32)
				for &param in ctx.shader_params {
					_, param = ssa.arg_gen_next(
						ctx,
						ctx_mem(ctx),
						&gen,
						name.name,
						{dt = {.V256}, scalar = true},
					)
				}
				add_var(ctx, {name.name, 0, par, nil, {.Shader_Uniform}})
				continue
			}
		}

		apar, value := arg_gen_next(ctx, &gen, par, "arg") or_continue

		value_idx: typecheck.Varuable_Idx
		if apar.scalar && !apar.by_ptr && ctx.has_dbg {
			value_idx = spill_var(ctx, name.name, value, par)
		} else if apar.scalar && !apar.by_ptr {
			value_idx = push_scope_value(ctx, value)
		} else {
			value_idx = value
		}

		add_var(ctx, {name.name, value_idx, par, nil, {}})
	}

	for j in 0 ..< rabi.srets_start {
		_, ctx.ret_ptrs[j] =
			arg_gen_next(ctx, &gen, .I64, "retp") or_else panic("")
		bac.pin(ctx, ctx.ret_ptrs[j])
	}

	{context.allocator = ctx.types.allocator
		prc.param_types = ssa.arg_gen_finalize(ctx, &gen)}

	if prc.lit.body == nil do return

	emit_stmts(ctx, {prc.lit.body})
	prc = &ctx.procs[i]

	for ptr in ctx.ret_ptrs {
		bac.unpin(ctx, ptr)
	}

	if ctx.node_scope != 0 {
		assert(len(prc.rets) == 0)
		values := [2]Node_ID{ctx_ctrl(ctx), ctx_mem(ctx)}
		ssa.merge_return(ctx, values[:])
		ssa.delete_scope(ctx, ctx.node_scope)
		ctx.node_scope = 0
	}

	ssa.opt({ctx, ctx.target.opt_hints})

	if .Inline in level.flags {
		bac.compact(ctx)
		prc.stencil = bac.get_stencil(ctx)
		prc.stencil.mem = slice.clone(prc.stencil.mem, glob)
	} else {
		emit_proc_code(ctx, emit_ctx, prc)
	}
}

emit_proc_code :: proc(
	ctx: ^Gen_Ctx,
	emit_ctx: ^bac.Codegen_Emit_Ctx,
	prc: ^typecheck.Proc,
) {
	context.allocator, _ = arna.scrath()

	ctx.node_spec = ctx.target.spec
	if ctx.check {
		panic("")
	}

	peep_ctx: bac.Peep_Ctx
	peep_ctx.prc = ctx

	// We are doing this with different spec now
	bac.apply_peeps(peep_ctx)

	bac.compact(ctx)

	schedule: bac.Schedule
	bac.schedule_graph(ctx, &schedule, .for_regalloc)

	bac.schedule_peeps(ctx, &schedule)

	dbg_data: bac.Dbg_Data
	bac.take_dbg_data(ctx, &schedule, &dbg_data)

	ra: bac.Regalloc
	ra.spec = ctx.node_spec
	ra.cc = ctx.target.cc
	ra.param_specs = prc.param_types

	regs := regalloc.regalloc(&ra, ctx, &schedule, ctx.ralloc_mode)

	emit_ctx.prc = ctx
	emit_ctx.schedule = &schedule
	emit_ctx.dbg_data = &dbg_data
	emit_ctx.abi = ra.cc
	emit_ctx.cc_table = ra.cc_table
	emit_ctx.buf = {
		code      = &ctx.mems.code,
		constants = &ctx.mems.constants,
		relocs    = &ctx.mems.reloc,
		slocs     = &ctx.mems.sloc,
		cfi       = &ctx.mems.cfi,
		dbg_locs  = &ctx.mems.dbg_loc,
	}
	emit_ctx.ra_out = regs
	emit_ctx.param_specs = prc.param_types

	prc.out = ssa.compile(emit_ctx^)

	emit_ctx.schedule = {}
	emit_ctx.dbg_data = {}
}

Scope_Base :: struct {
	gen:  int,
	node: u16,
}

ctx_scope_base :: proc(ctx: ^Gen_Ctx) -> Scope_Base {
	return {len(ctx.scope), get_node(ctx, ctx.node_scope).input_count}
}

emit_stmts :: proc(
	ctx: ^Gen_Ctx,
	stmts: []^ast.Stmt,
	scope_base_override: Maybe(Scope_Base) = nil,
) {
	base := scope_base_override.? or_else ctx_scope_base(ctx)
	for stmt in stmts {
		emit_nodes(ctx, {}, stmt)
		if ctx.node_scope == 0 do break
	}

	// TODO: preallocate this
	for v in ctx.scope[base.gen:] {
		if n, ok := v.idx.(Node_ID); ok {
			bac.unpin(ctx, n)
		}

	}
	assert(base.gen <= len(ctx.scope))

	resize(&ctx.scope, base.gen)
	ssa.truncate_scope(ctx, ctx.node_scope, base.node)
}

ctx_sloc_of :: proc(ctx: ^Gen_Ctx, node: ^ast.Node) -> bac.Sloc {
	if node == nil do return {}

	return {
		file = u32(ctx.file_id),
		line = u32(node.pos.line),
		col = u32(node.pos.column),
	}
}

emit_rvalue :: proc(ctx: ^Gen_Ctx, prop: Prop, node: ^ast.Node) -> Node_ID {
	return to_rvalue(ctx, emit_nodes(ctx, prop, node), node)
}

emit_known :: proc(
	ctx: ^Gen_Ctx,
	prop: Prop,
	meta: ^typecheck.Check_Meta,
) -> Value {
	if meta.lvalue {
		global := bac.add_global(ctx, "const", {idx = meta.idx})
		ptr := bac.add_global_addr(ctx, "const", global)
		ptr = field_offset(ctx, ptr, int(meta.offset))
		return {id = ptr, is_lvalue = true}
	}

	if typecheck.is_wide(meta.type) {
		lo := bac.add_c_int(ctx, "wclo", .I64, i64(meta.int))
		hi := bac.add_c_int(ctx, "wchi", .I64, i64(meta.int >> 64))
		return wide_store(ctx, prop.dest, meta.type, {lo, hi})
	}

	dt := type_to_dt(meta.type)
	if typecheck.in_set(meta.type, typecheck.NUMBER_TYPES) ||
	   typecheck.is_of(meta.type, ^typecheck.Enum) ||
	   typecheck.is_of(meta.type, ^typecheck.Bit_Set) ||
	   typecheck.is_of(meta.type, ^typecheck.Bit_Field) {
		return Value(bac.add_c_int(ctx, "cnst", dt, i64(meta.int)))
	}

	#partial switch t in unpack_type(meta.type) {
	case typecheck.Typeid_Type:
		return Value(bac.add_c_int(ctx, "cnst", dt, i64(meta.int)))
	case typecheck.Rawptr_Type, typecheck.Pointer, typecheck.Multi_Pointer:
		global := ctx.globals[meta.idx]
		if global.align == 0 {
			value: i64
			copy(mem.ptr_to_bytes(&value), global.bytes)
			value += i64(meta.offset)
			return Value(bac.add_c_int(ctx, "cnst", dt, value))
		}

		g := bac.add_global(ctx, "ptr", {idx = meta.idx})
		ptr := bac.add_global_addr(ctx, "ptr", g)
		return Value(field_offset(ctx, ptr, int(meta.offset)))
	case typecheck.String_Type:
		return {id = emit_string(ctx, prop, meta.string^), is_lvalue = true}
	case ^typecheck.Proc_Type:
		if meta.procid == 0 do return Value(bac.add_c_int(ctx, "nilproc", dt, 0))

		res := bac.add_proc_addr(ctx, "fptr", u32(meta.procid))
		return Value(res)
	case:
		fmt.panicf("TODO: %v", meta)
	}
}

emit_nodes :: proc(ctx: ^Gen_Ctx, prop: Prop, node: ^ast.Node) -> Value {
	if node == nil do return {}

	meta := typecheck.get_node_meta(node)
	ty := meta.type
	dt := type_to_dt(ty)

	sloc := ctx_sloc_of(ctx, node)

	if meta.known {
		return emit_known(ctx, prop, meta)
	}

	res: Node_ID
	lvalue: bool

	unpack :: proc(vl: Value) -> (Node_ID, bool) {
		return vl.id, vl.is_lvalue
	}

	bac.sloc_scope(ctx, sloc)
	context.allocator, _ = arna.scrath()

	#partial match: switch d in node.derived {
	case ^ast.Block_Stmt:
		base := ctx_scope_base(ctx)

		for stmt in d.stmts {
			decl := stmt.derived.(^ast.Value_Decl) or_continue

			if len(decl.names) == 0 do continue
			if decl.is_mutable do continue

			for name, i in decl.names {
				vmeta := typecheck.get_node_meta(decl.values[i])
				append(
					&ctx.scope,
					typecheck.Variable {
						name = typecheck.src_of(ctx.file^, name),
						type = vmeta.type,
						idx = vmeta.lit,
						ident = name,
					},
				)
			}
		}

		emit_stmts(ctx, d.stmts, base)
	case ^ast.Expr_Stmt:
		node := emit_nodes(ctx, {}, d.expr)
		bac.delete_node(ctx, node.id)
	case ^ast.Assign_Stmt:
		if len(d.rhs) == 1 && len(d.lhs) > 1 {
			assert(d.op.kind == .Eq)
			prc_id, ok := call_proc_of(ctx, d.rhs[0])
			prc := ctx.procs[prc_id]
			assert(ok)
			assert(len(prc.rets) == len(d.lhs))
			rabi := typecheck.ret_abi(prc.rets[:])

			syms := make([]Sym, len(d.lhs))
			out_slots := make([]Node_ID, len(d.lhs))
			for lhs, i in d.lhs {
				if id, iok := lhs.derived.(^ast.Ident); iok && id.name == "_" {
					continue
				}
				if _, _, _, is_bf := typecheck.bit_field_selector(lhs); is_bf {
					continue
				}
				syms[i] = emit_lvalue(ctx, lhs)
				if v, vok := syms[i].(Value);
				   vok && typecheck.ret_is_by_pointer(rabi, i) {
					out_slots[i] = v.id
				}
			}

			results := emit_call(
				ctx,
				d.rhs[0].derived.(^ast.Call_Expr),
				nil,
				prc_id,
				0,
				out_slots,
				context.allocator,
			)

			for r, i in results {
				if id, iok := d.lhs[i].derived.(^ast.Ident); iok && id.name == "_" {
					continue
				}
				vty := prc.rets[i]
				if _, _, _, is_bf := typecheck.bit_field_selector(d.lhs[i]); is_bf {
					rv := to_rvalue_ty(ctx, r, vty)
					bac.pin(ctx, rv)
					emit_bit_field_store(ctx, d.lhs[i], rv)
					bac.unpin(ctx, rv)
					continue
				}
				switch sym in syms[i] {
				case int:
					rv := to_rvalue_ty(ctx, r, vty)
					ssa.set_scope_value(ctx, ctx.node_scope, sym, rv)
				case Value:
					store_value(ctx, "masss", sym.id, r, vty)
				}
			}
			break
		}

		assert(len(d.lhs) == len(d.rhs))
		Value_Slot :: struct {
			idx: int,
			vl:  Node_ID,
		}
		values := make([dynamic]Value_Slot, 0, len(d.lhs))
		Mem_Store :: struct {
			ptr: Node_ID,
			vl:  Value,
			lhs: ^ast.Node,
		}
		mem_stores := make([dynamic]Mem_Store, 0, len(d.lhs))
		// a bit_field field has no address, it is written like the mem
		// stores, after all of the values are computed
		Bit_Field_Store :: struct {
			lhs: ^ast.Expr,
			vl:  Node_ID,
		}
		bit_field_stores := make([dynamic]Bit_Field_Store, 0, len(d.lhs))

		for i in 0 ..< len(d.lhs) {
			lhs := d.lhs[i]
			rhs := d.rhs[i]
			if id, iok := lhs.derived.(^ast.Ident); iok && id.name == "_" {
				node := emit_nodes(ctx, {}, rhs)
				bac.delete_node(ctx, node.id)
				continue
			}
			if _, _, _, is_bf := typecheck.bit_field_selector(lhs); is_bf {
				value: Node_ID
				if d.op.kind == .Eq {
					value = emit_rvalue(ctx, {}, rhs)
				} else {
					old := emit_rvalue(ctx, {}, lhs)
					bac.pin(ctx, old)
					value = emit_tok_bin_op(
						ctx,
						get_node_type(rhs),
						d.op.kind,
						type_to_dt(get_node_type(lhs)),
						old,
						emit_rvalue(ctx, {}, rhs),
					)
					bac.unpin(ctx, old)
				}
				bac.pin(ctx, value)
				append(&bit_field_stores, Bit_Field_Store{lhs, value})
				continue
			}
			sym := emit_lvalue(ctx, lhs)
			switch sym in sym {
			case int:
				value := emit_rvalue(ctx, {}, rhs)
				if d.op.kind != .Eq {
					value = emit_tok_bin_op(
						ctx,
						get_node_type(rhs),
						d.op.kind,
						type_to_dt(get_node_type(lhs)),
						ssa.get_scope_value(ctx, ctx.node_scope, sym),
						value,
					)
				}

				bac.pin(ctx, value)

				append(&values, Value_Slot{sym, value})
			case Value:
				assert(sym.is_lvalue)
				lhs_ty := get_node_type(lhs)
				if u, uok := unpack_type(lhs_ty).(^typecheck.Union);
				   uok && d.op.kind == .Eq && get_node_type(rhs) != lhs_ty {
					value := emit_nodes(ctx, {dest = sym.id}, rhs)
					store_union(ctx, sym.id, value, u, get_node_type(rhs))
					continue
				}
				if d.op.kind == .Eq {
					if len(d.lhs) == 1 {
						fmt.assertf(
							get_node_type(lhs) == get_node_type(rhs),
							"%v %v",
							get_node_type(lhs),
							get_node_type(rhs),
						)
						value := emit_nodes(ctx, {dest = sym.id}, rhs)
						store_value(ctx, "asss", sym.id, value, lhs)
					} else {
						value := emit_nodes(ctx, {}, rhs)
						// a memory backed value is copied out, the stores of the
						// other pairs could overwrite it
						if type_to_dt(lhs_ty) == .Void {
							tmp := alloca(ctx, "masst", lhs_ty, zeroed = false)
							store_value(ctx, "masst", tmp, value, lhs_ty)
							value = {
								id        = tmp,
								is_lvalue = true,
							}
						} else {
							value = Value(to_rvalue(ctx, value, rhs))
						}
						bac.pin(ctx, value.id)
						append(&mem_stores, Mem_Store{sym.id, value, lhs})
					}
				} else if typecheck.is_wide(lhs_ty) {
					bac.pin(ctx, sym.id)
					rhsv := emit_wide_operand(ctx, d.op.kind, rhs)
					emit_wide_binary(ctx, sym.id, d.op.kind, lhs_ty, sym, rhsv, rhs)
					bac.unpin(ctx, sym.id)
				} else {
					vl := to_rvalue(ctx, sym, rhs)
					bac.pin(ctx, vl)
					value := emit_tok_bin_op(
						ctx,
						get_node_type(rhs),
						d.op.kind,
						type_to_dt(get_node_type(lhs)),
						vl,
						emit_rvalue(ctx, {}, rhs),
					)
					bac.unpin(ctx, vl)
					store_value(ctx, "asss", sym.id, Value(value), lhs)
				}
			}
		}

		for s in values {
			ssa.set_scope_value(ctx, ctx.node_scope, s.idx, s.vl)
			bac.unpin(ctx, s.vl)
		}

		for s in mem_stores {
			store_value(ctx, "asss", s.ptr, s.vl, s.lhs)
			bac.unpin(ctx, s.vl.id)
		}

		for s in bit_field_stores {
			emit_bit_field_store(ctx, s.lhs, s.vl)
			bac.unpin(ctx, s.vl)
		}
	case ^ast.Binary_Expr:
		if d.op.kind == .Cmp_And || d.op.kind == .Cmp_Or {
			lhs := emit_rvalue(ctx, {}, d.left)
			base := get_node(ctx, ctx.node_scope).input_count
			slot := push_scope_value(ctx, lhs)
			state: ssa.If_State
			ssa.start_if(ctx, ctx.node_scope, &state, lhs)
			if d.op.kind == .Cmp_Or {
				ssa.start_else(ctx, &ctx.node_scope, &state)
			}
			rhs := emit_rvalue(ctx, {}, d.right)
			ssa.set_scope_value(ctx, ctx.node_scope, slot, rhs)
			if d.op.kind == .Cmp_Or {
				ssa.end_else(ctx, &ctx.node_scope, &state)
			} else {
				ssa.end_if(ctx, &ctx.node_scope, &state)
			}
			res = ssa.get_scope_value(ctx, ctx.node_scope, slot)
			bac.pin(ctx, res)
			ssa.truncate_scope(ctx, ctx.node_scope, base)
			bac.unpin(ctx, res, no_delete = true)
			break
		}

		if typecheck.is_nil_lit(d.left) || typecheck.is_nil_lit(d.right) {
			union_expr := typecheck.is_nil_lit(d.left) ? d.right : d.left
			if u, ok := unpack_type(get_node_type(union_expr)).(^typecheck.Union);
			   ok {
				uv := emit_nodes(ctx, {}, union_expr)
				assert(uv.is_lvalue)
				tag_dt := type_to_dt(u.tag_ty)
				tag := field_load(ctx, "ntag", tag_dt, uv.id, u.tag_offset)
				zero := bac.add_c_int(ctx, "nzero", tag_dt, 0)
				op: bac.Bin_Op = d.op.kind == .Cmp_Eq ? .Eq : .Ne
				res = bac.add_bin_op(ctx, "ncmp", op, dt, tag, zero)
				break
			}
		}

		if d.op.kind == .In || d.op.kind == .Not_In {
			set_ty := get_node_type(d.right)
			bs := unpack_type(set_ty).(^typecheck.Bit_Set)
			set_dt := type_to_dt(set_ty)

			elem := emit_rvalue(ctx, {}, d.left)
			bac.pin(ctx, elem)
			set := emit_rvalue(ctx, {}, d.right)
			idx := set_bit_index(ctx, bs, elem)
			bac.unpin(ctx, elem)

			shifted := bac.add_bin_op(ctx, "bsin", .U_Shr, set_dt, set, idx)
			one := bac.add_c_int(ctx, "bs1", set_dt, 1)
			bit := bac.add_bin_op(ctx, "bsbit", .And, set_dt, shifted, one)
			zero := bac.add_c_int(ctx, "bs0", set_dt, 0)
			op: bac.Bin_Op = d.op.kind == .In ? .Ne : .Eq
			res = bac.add_bin_op(ctx, "bstest", op, dt, bit, zero)
			break
		}

		lhsv := emit_nodes(ctx, {}, d.left)
		bac.pin(ctx, lhsv.id)
		lhs_ty := get_node_type(d.left)
		if typecheck.is_wide(lhs_ty) {
			rhsv := emit_wide_operand(ctx, d.op.kind, d.right)
			wide := emit_wide_binary(
				ctx,
				prop.dest,
				d.op.kind,
				lhs_ty,
				lhsv,
				rhsv,
				d.right,
			)
			bac.unpin(ctx, lhsv.id)
			res, lvalue = unpack(wide)
			break
		}
		rhsv := emit_nodes(ctx, {}, d.right)
		lhs, rhs := to_rvalue(ctx, lhsv, d.left), to_rvalue(ctx, rhsv, d.right)
		if typecheck.is_of(lhs_ty, ^typecheck.Bit_Set) &&
		   .Lt <= d.op.kind &&
		   d.op.kind < .B_Comparison_End {
			set_dt := type_to_dt(lhs_ty)
			sub, super := lhs, rhs
			if d.op.kind == .Gt || d.op.kind == .Gt_Eq do sub, super = rhs, lhs
			diff := emit_tok_bin_op(ctx, lhs_ty, d.op.kind, set_dt, sub, super)
			zero := bac.add_c_int(ctx, "bs0", set_dt, 0)
			res = bac.add_bin_op(ctx, "subeq", .Eq, dt, diff, zero)
			if d.op.kind == .Lt || d.op.kind == .Gt {
				differ := bac.add_bin_op(ctx, "subne", .Ne, dt, lhs, rhs)
				res = bac.add_bin_op(ctx, "subst", .And, dt, res, differ)
			}
		} else {
			res = emit_tok_bin_op(ctx, lhs_ty, d.op.kind, dt, lhs, rhs)
		}
		bac.unpin(ctx, lhsv.id)
	case ^ast.Unary_Expr:
		#partial switch d.op.kind {
		case .Add:
			if typecheck.is_wide(ty) {
				res, lvalue = unpack(emit_nodes(ctx, prop, d.expr))
				break
			}
			res = emit_rvalue(ctx, {}, d.expr)
		case .And:
			node := emit_nodes(ctx, {}, d.expr)
			assert(node.is_lvalue)
			res = node.id
		case .Not:
			operand := emit_rvalue(ctx, {}, d.expr)
			zero := bac.add_c_int(ctx, "zero", dt, 0)
			res = bac.add_bin_op(ctx, "lnot", .Eq, dt, operand, zero)
		case .Sub, .Xor:
			if typecheck.is_wide(ty) {
				operand := emit_nodes(ctx, {}, d.expr)
				res, lvalue = unpack(
					emit_wide_unary(ctx, prop.dest, d.op.kind, ty, operand),
				)
				break
			}
			operand := emit_rvalue(ctx, {}, d.expr)

			if d.op.kind == .Sub && dt in bac.FLOAT_DTS {
				zero := emit_float_const(ctx, dt, 0)
				res = bac.add_bin_op(ctx, "fneg", .Sub, dt, zero, operand)
				break
			}

			op: bac.Un_Op = d.op.kind == .Sub ? .Neg : .Not
			name := d.op.kind == .Sub ? "neg" : "not"
			res = bac.add_un_op(ctx, name, op, dt, operand)
			if bs, is_set := unpack_type(ty).(^typecheck.Bit_Set); is_set {
				mask := bac.add_c_int(
					ctx,
					"bsmask",
					dt,
					i64(typecheck.bit_set_mask(bs)),
				)
				res = bac.add_bin_op(ctx, "bsnot", .And, dt, res, mask)
			}
		case:
			fmt.panicf("TODO: %#v", node.derived)
		}
	case ^ast.Deref_Expr:
		res = emit_rvalue(ctx, {}, d.expr)
		lvalue = true
	case ^ast.Return_Stmt:
		rets := ctx.procs[ctx.prc_id].rets
		rabi := typecheck.ret_abi(rets)

		values := make([]Node_ID, 4)
		i := 2

		emit_reg_ret :: proc(
			ctx: ^Gen_Ctx,
			values: []Node_ID,
			i: ^int,
			r: ^ast.Node,
		) {
			ty := get_node_type(r)
			regs := x86_reg_class_classify(ty) or_else panic("")
			vl := emit_nodes(ctx, {}, r)
			if type_to_dt(ty) == .Void {
				assert(vl.is_lvalue)
				size := type_size(ty)
				values[i^] = emit_arbitrary_load(ctx, vl.id, size, unit = regs[0])
				i^ += 1
				if size > 8 {
					values[i^] = emit_arbitrary_load(ctx, vl.id, size, 8, unit = regs[1])
					i^ += 1
				}
			} else {
				values[i^] = to_rvalue(ctx, vl, r)
				i^ += 1
			}
		}

		for ptr, j in ctx.ret_ptrs {
			r := d.results[j]
			vl := emit_nodes(ctx, {dest = ptr}, r)
			store_value(ctx, "rpst", ptr, vl, get_node_type(r))
		}

		for j in 0 ..< len(rabi.reg_rets) {
			emit_reg_ret(ctx, values, &i, d.results[len(ctx.ret_ptrs) + j])
		}

		values[0] = ctx_ctrl(ctx)
		values[1] = ctx_mem(ctx)
		ssa.merge_return(ctx, values[:i])
		ssa.delete_scope(ctx, ctx.node_scope)
		ctx.node_scope = 0
	case ^ast.Value_Decl:
		if !d.is_mutable do break

		if len(d.values) == 1 && len(d.names) > 1 {
			call := d.values[0].derived.(^ast.Call_Expr)
			if get_node_type(call.expr) == .Intrinsic {
				want_ok := typecheck.src_of(ctx.file^, d.names[1]) != "_"
				values: [2]Node_ID
				values[0], values[1] = emit_atomic(ctx, call, want_ok)
				types := [2]Type{get_node_type(call), .Bool}

				for name_node, i in d.names {
					name := typecheck.src_of(ctx.file^, name_node)
					if name == "_" do continue
					flags := typecheck.get_node_vflags(name_node)
					get_node(ctx, values[i]).name = name
					idx: typecheck.Varuable_Idx
					if ctx.has_dbg {
						ptr := spill_var(ctx, name, values[i], types[i])
						bac.pin(ctx, ptr)
						idx = ptr
					} else {
						idx = push_scope_value(ctx, values[i])
					}
					add_var(ctx, {name, idx, types[i], name_node, flags})
				}
				break
			}

			prc_id, ok := call_proc_of(ctx, d.values[0])
			assert(ok)
			assert(len(ctx.procs[prc_id].rets) == len(d.names))

			results := emit_call(
				ctx,
				d.values[0].derived.(^ast.Call_Expr),
				nil,
				prc_id,
				0,
				nil,
				context.allocator,
			)

			for r, i in results {
				name := typecheck.src_of(ctx.file^, d.names[i])
				if name == "_" do continue
				flags := typecheck.get_node_vflags(d.names[i])
				vty := ctx.procs[prc_id].rets[i]

				if r.is_lvalue {
					bac.pin(ctx, r.id)
					add_var(ctx, {name, r.id, vty, d.names[i], flags})
				} else if ctx.has_dbg {
					ptr := spill_var(ctx, name, r.id, vty)
					bac.pin(ctx, ptr)
					add_var(ctx, {name, ptr, vty, d.names[i], flags})
				} else {
					get_node(ctx, r.id).name = name
					idx := push_scope_value(ctx, r.id)
					add_var(ctx, {name, idx, vty, d.names[i], flags})
				}
			}
			break
		}

		if len(d.values) == 0 {
			vty := typecheck.get_node_meta(d.type).typeida
			for i in 0 ..< len(d.names) {
				name := typecheck.src_of(ctx.file^, d.names[i])
				flags := typecheck.get_node_vflags(d.names[i])

				if typecheck.has_attribute(d, "static") {
					size := type_size(vty)
					bytes := make([]u8, size, ctx.globals.allocator)

					idx := typecheck.add_global(ctx, bytes, typecheck.type_align(vty))
					g := bac.add_global(ctx, name, {idx = idx})
					ptr := bac.add_global_addr(ctx, name, g)
					bac.pin(ctx, ptr)

					add_var(ctx, {name, ptr, vty, d.names[i], flags})
				} else {
					ptr := alloca(ctx, name, vty, zeroed = true)
					bac.pin(ctx, ptr)
					add_var(ctx, {name, ptr, vty, d.names[i], flags})
				}
			}
			break
		}

		assert(len(d.names) == len(d.values))
		for i in 0 ..< len(d.names) {
			name := typecheck.src_of(ctx.file^, d.names[i])
			assert(name != "")
			decl_ty := typecheck.get_node_meta(d.type).typeida
			vty := decl_ty != .Void ? decl_ty : get_node_type(d.values[i])
			flags := typecheck.get_node_vflags(d.names[i])

			if typecheck.has_attribute(d, "static") {
				size := type_size(vty)
				bytes := make([]u8, size, ctx.globals.allocator)
				idx := typecheck.add_global(ctx, bytes, typecheck.type_align(vty))
				typecheck.global_store(
					ctx,
					{idx, 0},
					typecheck.get_node_meta(d.values[i]),
				)

				g := bac.add_global(ctx, name, {idx = idx})
				ptr := bac.add_global_addr(ctx, name, g)
				bac.pin(ctx, ptr)

				add_var(ctx, {name, ptr, vty, d.names[i], flags})
			} else if .Referenced in flags ||
			   type_to_dt(vty) == .Void ||
			   ctx.has_dbg {
				ptr := alloca(ctx, name, vty, zeroed = type_to_dt(vty) == .Void)
				bac.pin(ctx, ptr)

				value := emit_nodes(ctx, {dest = ptr}, d.values[i])
				if u, uok := unpack_type(vty).(^typecheck.Union);
				   uok && get_node_type(d.values[i]) != vty {
					store_union(ctx, ptr, value, u, get_node_type(d.values[i]))
				} else {
					store_value(ctx, "init", ptr, value, vty)
				}

				add_var(ctx, {name, ptr, vty, d.names[i], flags})
			} else {
				value := emit_rvalue(ctx, {}, d.values[i])

				get_node(ctx, value).name = name
				idx := push_scope_value(ctx, value)
				add_var(ctx, {name, idx, vty, d.names[i], flags})
			}
		}
	case ^ast.Comp_Lit:
		if bs, is_set := unpack_type(ty).(^typecheck.Bit_Set); is_set {
			known: u64
			for elem in d.elems {
				emeta := typecheck.get_node_meta(elem)
				if emeta.known {
					known |= 1 << u64(i64(emeta.int) - bs.lower)
					continue
				}

				if res != 0 do bac.pin(ctx, res)
				idx := set_bit_index(ctx, bs, emit_rvalue(ctx, {}, elem))
				one := bac.add_c_int(ctx, "bs1", dt, 1)
				bit := bac.add_bin_op(ctx, "bsbit", .Shl, dt, one, idx)
				if res == 0 {
					res = bit
				} else {
					next := bac.add_bin_op(ctx, "bsor", .Or, dt, res, bit)
					bac.unpin(ctx, res)
					res = next
				}
			}

			if known != 0 {
				mask := bac.add_c_int(ctx, "bsknown", dt, i64(known))
				res = bac.add_bin_op(ctx, "bsor", .Or, dt, res, mask)
			}
			break
		}

		if bf, is_bf := unpack_type(ty).(^typecheck.Bit_Field); is_bf {
			unsigned_ty := typecheck.int_type_for_size(type_size(bf.backing))
			known: u64
			for elem in d.elems {
				fv := elem.derived.(^ast.Field_Value)
				member := bf.fields[typecheck.get_node_data(fv.field, int)]
				mask := typecheck.bit_field_mask(member)
				emeta := typecheck.get_node_meta(fv.value)
				if emeta.known {
					known |= (u64(emeta.uint) & mask) << u64(member.offset)
					continue
				}

				if res != 0 do bac.pin(ctx, res)
				value := emit_rvalue(ctx, {}, fv.value)
				bits := emit_conversion(ctx, unsigned_ty, member.ty, value)
				off := bac.add_c_int(ctx, "bfoff", dt, i64(member.offset))
				bits = bac.add_bin_op(ctx, "bfshl", .Shl, dt, bits, off)
				maskc := bac.add_c_int(
					ctx,
					"bfmask",
					dt,
					i64(mask << u64(member.offset)),
				)
				bits = bac.add_bin_op(ctx, "bfbits", .And, dt, bits, maskc)
				if res == 0 {
					res = bits
				} else {
					next := bac.add_bin_op(ctx, "bfor", .Or, dt, res, bits)
					bac.unpin(ctx, res)
					res = next
				}
			}

			if known != 0 {
				knownc := bac.add_c_int(ctx, "bfknown", dt, i64(known))
				res = bac.add_bin_op(ctx, "bfor", .Or, dt, res, knownc)
			}
			break
		}

		dest := prop.dest != 0 ? prop.dest : alloca(ctx, "comp", ty)

		#partial switch t in unpack_type(ty) {
		case ^typecheck.Struct:
			for elem, i in d.elems {
				offset: int
				ast_value: ^ast.Node
				#partial switch e in elem.derived {
				case ^ast.Field_Value:
					offset = typecheck.get_node_data(e.field, int)
					ast_value = e.value
				case:
					offset = t.fields[i].offset
					ast_value = elem
				}

				field_ptr := field_offset(ctx, dest, offset)
				value := emit_nodes(ctx, {dest = field_ptr}, ast_value)
				store_value(ctx, "finit", field_ptr, value, ast_value)
			}
			res, lvalue = dest, true
		case ^typecheck.Array:
			stride := type_size(t.elem)
			for elem, i in d.elems {
				elem_ptr := field_offset(ctx, dest, i * stride)
				value := emit_nodes(ctx, {dest = elem_ptr}, elem)
				store_value(ctx, "ainit", elem_ptr, value, t.elem)
			}
			res, lvalue = dest, true
		case:
			fmt.panicf("TODO: %#v", d)
		}
	case ^ast.Selector_Expr:
		if get_node_type(d.expr) == .Module {
			decl := typecheck.get_node_data(d.field, ^typecheck.Decl)
			g := bac.add_global(
				ctx,
				decl.name,
				{idx = decl.global_idx, thread_local = decl.thread_local},
			)
			res = bac.add_global_addr(ctx, decl.name, g)
			lvalue = true
			break
		}

		if typecheck.is_shader_uniform(ctx, d.expr) {
			offset := typecheck.get_node_data(d.field, int)
			res = bac.add_raw(
				ctx,
				"uniform",
				u16(bac.Node_Type.Uniform_Addr),
				.I64,
				{ctx.shader_params[offset / 32]},
				extra = &bac.Tup{u32(offset % 32)},
			)
			lvalue = true
			break
		}

		if typecheck.is_of(
			typecheck.get_node_meta(d.expr).typeida,
			^typecheck.Enum,
		) {
			val := typecheck.get_node_data(d.field, int)
			res = bac.add_c_int(ctx, "enumv", dt, i64(val))
			break
		}
		base := emit_nodes(ctx, {}, d.expr)
		base_ty := unpack_type(get_node_type(d.expr))
		#partial switch f in d.field.derived {
		case ^ast.Ident:
			if pty, ok := base_ty.(typecheck.Pointer); ok {
				base.id = to_rvalue(ctx, base, typecheck.pack_type(base_ty))
				base_ty = unpack_type(pty^)
				base.is_lvalue = true
			}

			#partial switch t in base_ty {
			case ^typecheck.Struct:
				assert(base.is_lvalue)
				offset := typecheck.get_node_data(d.field, int)
				field_ptr := field_offset(ctx, base.id, offset)
				res, lvalue = field_ptr, true
			case ^typecheck.Bit_Field:
				member := t.fields[typecheck.get_node_data(d.field, int)]
				packed := to_rvalue(ctx, base, t.backing)
				size := type_size(t.backing)
				bdt := type_to_dt(t.backing)
				signed := typecheck.bit_field_signed(member)
				if signed {
					up := i64(size * 8 - member.offset - member.size)
					upc := bac.add_c_int(ctx, "bfup", bdt, up)
					res = bac.add_bin_op(ctx, "bfshl", .Shl, bdt, packed, upc)
					down := bac.add_c_int(
						ctx,
						"bfdown",
						bdt,
						i64(size * 8 - member.size),
					)
					res = bac.add_bin_op(ctx, "bfsar", .Shr, bdt, res, down)
				} else {
					off := bac.add_c_int(ctx, "bfoff", bdt, i64(member.offset))
					res = bac.add_bin_op(ctx, "bfshr", .U_Shr, bdt, packed, off)
					mask := i64(typecheck.bit_field_mask(member))
					maskc := bac.add_c_int(ctx, "bfmask", bdt, mask)
					res = bac.add_bin_op(ctx, "bfand", .And, bdt, res, maskc)
				}
				src_ty := typecheck.int_type_for_size(size, signed)
				res = emit_conversion(ctx, ty, src_ty, res)
			case:
				fmt.panicf("TODO: %#v", t)
			}
		case:
			fmt.panicf("TODO: %#v", d.field.derived)
		}
	case ^ast.Implicit_Selector_Expr:
		val := typecheck.get_node_data(d.field, int)
		res = bac.add_c_int(ctx, "enumv", dt, i64(val))
	case ^ast.Type_Assertion:
		base := emit_nodes(ctx, {}, d.expr)
		assert(base.is_lvalue)
		res, lvalue = base.id, true
	case ^ast.Index_Expr:
		base := emit_nodes(ctx, {}, d.expr)

		if typecheck.is_of(get_node_type(d.expr), typecheck.Multi_Pointer) ||
		   typecheck.is_of(get_node_type(d.expr), typecheck.Pointer) {
			base = Value(to_rvalue(ctx, base, d.expr))
		} else {
			assert(base.is_lvalue)
		}

		base_ptr := base.id
		if typecheck.is_of(get_node_type(d.expr), ^typecheck.Slice) ||
		   typecheck.strip_named(get_node_type(d.expr)) == .String {
			base_ptr = field_load(ctx, "sdti", .I64, base.id)
		}

		idx := emit_rvalue(ctx, {}, d.index)

		stride := type_size(ty)
		res = index_offset(ctx, base_ptr, idx, stride)
		lvalue = true
	case ^ast.Slice_Expr:
		base := emit_nodes(ctx, {}, d.expr)

		stride: int
		#partial switch t in unpack_type(ty) {
		case ^typecheck.Slice:
			stride = type_size(t.elem)
		case typecheck.String_Type:
			stride = 1
		case:
			fmt.panicf("TODO: slice result %#v", t)
		}

		base_ptr: Node_ID
		src_len: Node_ID
		#partial switch t in unpack_type(get_node_type(d.expr)) {
		case typecheck.Pointer:
			#partial switch nt in unpack_type(t^) {
			case ^typecheck.Array:
				base_ptr = to_rvalue(ctx, base, get_node_type(d.expr))
				src_len = bac.add_c_int(ctx, "alen", .I64, i64(nt.len))
			case:
				fmt.panicf("TODO: index ptr to type of %#v", t)
			}
		case ^typecheck.Array:
			base_ptr = base.id
			src_len = bac.add_c_int(ctx, "alen", .I64, i64(t.len))
		case typecheck.String_Type:
			assert(base.is_lvalue)
			base_ptr = field_load(ctx, "sdtstr", .I64, base.id)
			src_len = field_load(ctx, "slen", .I64, base.id, 8)
		case ^typecheck.Slice:
			assert(base.is_lvalue)
			base_ptr = field_load(ctx, "sdts", .I64, base.id)
			src_len = field_load(ctx, "slen", .I64, base.id, 8)
		case typecheck.Multi_Pointer:
			base_ptr = to_rvalue(ctx, base, d.expr)
		case:
			fmt.panicf("TODO: slice of %#v", t)
		}

		bac.pin(ctx, base_ptr)
		bac.pin(ctx, src_len)

		low: Node_ID = bac.add_c_int(ctx, "slo", .I64, 0)
		if d.low != nil {
			low = emit_rvalue(ctx, {}, d.low)
		}
		bac.pin(ctx, low)

		high := src_len
		if d.high != nil {
			high = emit_rvalue(ctx, {}, d.high)
		}
		bac.pin(ctx, high)

		new_data := index_offset(ctx, base_ptr, low, stride)

		dest := new_data
		if high != 0 {
			dest = prop.dest != 0 ? prop.dest : alloca(ctx, "slice", ty)
			field_store(ctx, "sptr", dest, 0, new_data)
			new_len := bac.add_bin_op(ctx, "snl", .Sub, .I64, high, low)
			field_store(ctx, "sptr", dest, 8, new_len)
		}

		bac.unpin(ctx, base_ptr)
		bac.unpin(ctx, src_len)
		bac.unpin(ctx, low)
		bac.unpin(ctx, high)

		res, lvalue = dest, high != 0
	case ^ast.Ident:
		sym := emit_lvalue(ctx, d)
		switch sym in sym {
		case int:
			res = ssa.get_scope_value(ctx, ctx.node_scope, sym)
			assert(ssa.Node_Type(get_node(ctx, res).rtype) != .Scope)
		case Value:
			res, lvalue = unpack(sym)
		}
	case ^ast.Paren_Expr:
		res, lvalue = unpack(emit_nodes(ctx, prop, d.expr))
	case ^ast.Ternary_When_Expr:
		cond := typecheck.get_node_meta(d.cond)
		res, lvalue = unpack(emit_nodes(ctx, prop, cond.int != 0 ? d.x : d.y))
	case ^ast.Ternary_If_Expr:
		cond := typecheck.get_node_meta(d.cond)
		if cond.known {
			res, lvalue = unpack(emit_nodes(ctx, prop, cond.int != 0 ? d.x : d.y))
			break
		}

		condition := emit_rvalue(ctx, {}, d.cond)

		base := get_node(ctx, ctx.node_scope).input_count
		slot: int
		dest: Node_ID
		if dt == .Void {
			dest = prop.dest != 0 ? prop.dest : alloca(ctx, "ternary", ty)
			bac.pin(ctx, dest)
		} else {
			zero := bac.add_c_int(ctx, "zero", dt, 0)
			slot = push_scope_value(ctx, zero)
		}

		state: ssa.If_State
		ssa.start_if(ctx, ctx.node_scope, &state, condition)
		for arm, i in ([2]^ast.Expr{d.x, d.y}) {
			if i == 1 do ssa.start_else(ctx, &ctx.node_scope, &state)
			value := emit_nodes(ctx, {dest = dest}, arm)
			if dt == .Void {
				store_value(ctx, "ternary", dest, value, ty)
			} else {
				ssa.set_scope_value(
					ctx,
					ctx.node_scope,
					slot,
					to_rvalue(ctx, value, ty),
				)
			}
		}
		ssa.end_else(ctx, &ctx.node_scope, &state)

		if dt == .Void {
			res, lvalue = dest, true
			bac.unpin(ctx, dest, no_delete = true)
		} else {
			res = ssa.get_scope_value(ctx, ctx.node_scope, slot)
			bac.pin(ctx, res)
			ssa.truncate_scope(ctx, ctx.node_scope, base)
			bac.unpin(ctx, res, no_delete = true)
		}
	case ^ast.Type_Cast:
		inner := emit_nodes(ctx, {}, d.expr)
		src_ty := get_node_type(d.expr)
		if d.tok.kind != .Transmute &&
		   (typecheck.is_wide(ty) || typecheck.is_wide(src_ty)) {
			res, lvalue = unpack(
				emit_wide_conversion(ctx, prop.dest, ty, src_ty, inner),
			)
		} else if dt == .Void {
			res, lvalue = inner.id, true
			// a #simd vector lives in a register
			if !inner.is_lvalue {
				res = alloca(ctx, "tmut", ty, zeroed = false)
				field_store(ctx, "tmutst", res, 0, inner.id)
			}
		} else if d.tok.kind == .Cast {
			res = emit_conversion(
				ctx,
				ty,
				get_node_type(d.expr),
				to_rvalue(ctx, inner, d.expr),
			)
		} else {
			res = to_rvalue(ctx, inner, ty)
			if !inner.is_lvalue && type_to_dt(get_node_type(d.expr)) != dt {
				res = bac.add_un_op(ctx, "bitc", .Cast, dt, res)
			}
		}
	case ^ast.If_Stmt:
		sbase := ctx_scope_base(ctx)
		emit_nodes(ctx, {}, d.init)
		cond := emit_rvalue(ctx, {}, d.cond)

		if_state: ssa.If_State
		ssa.start_if(ctx, ctx.node_scope, &if_state, cond)
		emit_stmts(ctx, {d.body})
		ssa.start_else(ctx, &ctx.node_scope, &if_state)
		emit_stmts(ctx, {d.else_stmt})
		ssa.end_else(ctx, &ctx.node_scope, &if_state)
		emit_stmts(ctx, {}, sbase)
	case ^ast.Switch_Stmt:
		cond_ty := get_node_type(d.cond)
		wide := typecheck.is_wide(cond_ty)
		scrutinee := emit_nodes(ctx, {}, d.cond)
		condv := wide ? scrutinee.id : to_rvalue(ctx, scrutinee, d.cond)
		bac.pin(ctx, condv)

		body := d.body.derived.(^ast.Block_Stmt)
		sw: ssa.Block_State
		ssa.start_block(&sw)
		state := typecheck.Loop_State {
			parent      = ctx.loop,
			label       = typecheck.src_of(ctx.file^, d.label),
			block       = &sw,
			scope_count = get_node(ctx, ctx.node_scope).input_count,
		}
		ctx.loop = &state
		default_clause: ^ast.Case_Clause
		for clause_node in body.stmts {
			clause := clause_node.derived.(^ast.Case_Clause)
			if len(clause.list) == 0 {
				default_clause = clause
				continue
			}

			cond: Node_ID
			for v in clause.list {
				eq: Node_ID
				if wide {
					condw := Value {
						id        = condv,
						is_lvalue = true,
					}
					cv := emit_nodes(ctx, {}, v)
					eq = emit_wide_binary(ctx, 0, .Cmp_Eq, cond_ty, condw, cv, v).id
				} else {
					cv := emit_rvalue(ctx, {}, v)
					eq = bac.add_bin_op(ctx, "seq", .Eq, .I8, condv, cv)
				}
				cond = cond == 0 ? eq : bac.add_bin_op(ctx, "sor", .Or, .I8, cond, eq)
			}

			arm: ssa.If_State
			ssa.start_if(ctx, ctx.node_scope, &arm, cond)
			emit_stmts(ctx, clause.body)
			ssa.break_block(ctx, &ctx.node_scope, &sw)
			ssa.end_if(ctx, &ctx.node_scope, &arm)
		}

		if default_clause != nil {
			emit_stmts(ctx, default_clause.body)
		}

		ssa.end_block(ctx, &ctx.node_scope, &sw)
		ctx.loop = state.parent

		bac.unpin(ctx, condv)
	case ^ast.Type_Switch_Stmt:
		tag := d.tag.derived.(^ast.Assign_Stmt)
		binding := typecheck.src_of(ctx.file^, tag.lhs[0])
		u := unpack_type(get_node_type(tag.rhs[0])).(^typecheck.Union)

		uv := emit_nodes(ctx, {}, tag.rhs[0])
		assert(uv.is_lvalue)
		ptr := uv.id
		bac.pin(ctx, ptr)

		tag_dt := type_to_dt(u.tag_ty)
		tagv := field_load(ctx, "tstag", tag_dt, ptr, u.tag_offset)
		bac.pin(ctx, tagv)

		body := d.body.derived.(^ast.Block_Stmt)
		sw: ssa.Block_State
		ssa.start_block(&sw)
		state := typecheck.Loop_State {
			parent      = ctx.loop,
			label       = typecheck.src_of(ctx.file^, d.label),
			block       = &sw,
			scope_count = get_node(ctx, ctx.node_scope).input_count,
		}
		ctx.loop = &state
		default_clause: ^ast.Case_Clause
		for clause_node in body.stmts {
			clause := clause_node.derived.(^ast.Case_Clause)
			if len(clause.list) == 0 {
				default_clause = clause
				continue
			}

			case_ty := typecheck.get_node_meta(clause.list[0]).typeida
			idx, _ := typecheck.union_variant_index(u, case_ty)
			cval := bac.add_c_int(ctx, "tsc", tag_dt, i64(idx + 1))
			cond := bac.add_bin_op(ctx, "tseq", .Eq, .I8, tagv, cval)

			arm: ssa.If_State
			ssa.start_if(ctx, ctx.node_scope, &arm, cond)
			{
				base := ctx_scope_base(ctx)
				bac.pin(ctx, ptr)
				add_var(ctx, {binding, ptr, case_ty, tag.lhs[0], {.Referenced}})
				emit_stmts(ctx, clause.body, base)
				ssa.break_block(ctx, &ctx.node_scope, &sw)
			}
			ssa.end_if(ctx, &ctx.node_scope, &arm)
		}

		if default_clause != nil {
			base := ctx_scope_base(ctx)
			bac.pin(ctx, ptr)
			add_var(
				ctx,
				{binding, ptr, get_node_type(tag.rhs[0]), tag.lhs[0], {.Referenced}},
			)
			emit_stmts(ctx, default_clause.body, base)
		}

		ssa.end_block(ctx, &ctx.node_scope, &sw)
		ctx.loop = state.parent

		bac.unpin(ctx, tagv)
		bac.unpin(ctx, ptr)
	case ^ast.For_Stmt:
		sbase := ctx_scope_base(ctx)
		emit_nodes(ctx, {}, d.init)

		loop_state: typecheck.Loop_State
		loop_state.label = typecheck.src_of(ctx.file^, d.label)
		loop_state.parent = ctx.loop
		ctx.loop = &loop_state

		ssa.start_loop(ctx, ctx.node_scope, &loop_state.bstate)
		if d.cond != nil {
			cond := emit_rvalue(ctx, {}, d.cond)
			if_state: ssa.If_State
			ssa.start_if(ctx, ctx.node_scope, &if_state, cond)

			emit_stmts(ctx, {d.body})

			ssa.start_else(ctx, &ctx.node_scope, &if_state)
			ssa.loop_control(.Break, ctx, ctx.node_scope, &loop_state.bstate)
			ctx.node_scope = 0
			ssa.end_else(ctx, &ctx.node_scope, &if_state)
		} else {
			emit_stmts(ctx, {d.body})
		}

		ssa.start_loop_increment(ctx, &ctx.node_scope, &loop_state.bstate)
		if ctx.node_scope != 0 do emit_nodes(ctx, {}, d.post)
		ssa.end_loop(ctx, &ctx.node_scope, &loop_state.bstate)

		ctx.loop = ctx.loop.parent
		emit_stmts(ctx, {}, sbase)
	case ^ast.Range_Stmt:
		sbase := ctx_scope_base(ctx)
		emit_nodes(ctx, {}, d.init)

		interval, is_interval := ast.unparen_expr(d.expr).derived.(^ast.Binary_Expr)
		if is_interval &&
		   (interval.op.kind == .Range_Half || interval.op.kind == .Range_Full) {
			elem_ty := get_node_type(interval.left)
			dt := type_to_dt(elem_ty)
			first := emit_rvalue(ctx, {}, interval.left)
			value_slot := push_scope_value(ctx, first)

			idx_slot := -1
			if len(d.vals) > 1 {
				zero := bac.add_c_int(ctx, "rz", .I64, 0)
				idx_slot = push_scope_value(ctx, zero)
			}

			loop_state := typecheck.Loop_State {
				label  = typecheck.src_of(ctx.file^, d.label),
				parent = ctx.loop,
			}
			ctx.loop = &loop_state
			ssa.start_loop(ctx, ctx.node_scope, &loop_state.bstate)

			limit := emit_rvalue(ctx, {}, interval.right)
			value := ssa.get_scope_value(ctx, ctx.node_scope, value_slot)
			tok: tokenizer.Token_Kind =
				interval.op.kind == .Range_Half ? .Gt_Eq : .Gt
			op, name, _, _ := typecheck.tok_to_binop(elem_ty, tok) or_else panic("")
			stop := bac.add_bin_op(ctx, name, op, .I8, value, limit)
			break_if(ctx, &loop_state, stop)

			for v, i in d.vals {
				slot := i == 0 ? value_slot : idx_slot
				vty := i == 0 ? elem_ty : .Int
				flags := typecheck.get_node_vflags(v)
				add_var(ctx, {typecheck.src_of(ctx.file^, v), slot, vty, v, flags})
			}
			emit_stmts(ctx, {d.body})

			ssa.start_loop_increment(ctx, &ctx.node_scope, &loop_state.bstate)
			if ctx.node_scope != 0 {
				value = ssa.get_scope_value(ctx, ctx.node_scope, value_slot)
				if interval.op.kind == .Range_Full {
					// The final inclusive value may not have a representable successor.
					max := ~u64(0) >> uint(64 - type_size(elem_ty) * 8)
					if typecheck.in_set(elem_ty, typecheck.SIGNED_TYPES) do max >>= 1
					last := bac.add_c_int(ctx, "rmax", dt, i64(max))
					done := bac.add_bin_op(ctx, "rdone", .Eq, .I8, value, last)
					break_if(ctx, &loop_state, done)
				}
				one := bac.add_c_int(ctx, "r1", dt, 1)
				next := bac.add_bin_op(ctx, "rinc", .Add, dt, value, one)
				ssa.set_scope_value(ctx, ctx.node_scope, value_slot, next)

				if idx_slot >= 0 {
					idx := ssa.get_scope_value(ctx, ctx.node_scope, idx_slot)
					one := bac.add_c_int(ctx, "ri1", .I64, 1)
					next := bac.add_bin_op(ctx, "riinc", .Add, .I64, idx, one)
					ssa.set_scope_value(ctx, ctx.node_scope, idx_slot, next)
				}
			}

			ssa.end_loop(ctx, &ctx.node_scope, &loop_state.bstate)
			ctx.loop = ctx.loop.parent
			emit_stmts(ctx, {}, sbase)
			break
		}

		expr_ty := get_node_type(d.expr)
		if bs, is_set := unpack_type(expr_ty).(^typecheck.Bit_Set); is_set {
			set_dt := type_to_dt(expr_ty)
			elem_dt := type_to_dt(bs.elem)
			rest_slot := push_scope_value(ctx, emit_rvalue(ctx, {}, d.expr))
			elem_slot := push_scope_value(
				ctx,
				bac.add_c_int(ctx, "bsez", elem_dt, 0),
			)

			loop_state := typecheck.Loop_State {
				label  = typecheck.src_of(ctx.file^, d.label),
				parent = ctx.loop,
			}
			ctx.loop = &loop_state
			ssa.start_loop(ctx, ctx.node_scope, &loop_state.bstate)

			rest := ssa.get_scope_value(ctx, ctx.node_scope, rest_slot)
			zero := bac.add_c_int(ctx, "bs0", set_dt, 0)
			break_if(
				ctx,
				&loop_state,
				bac.add_bin_op(ctx, "bsdone", .Eq, .I8, rest, zero),
			)

			// the lowest element is dropped before the body, so a continue
			// needs no increment
			rest = ssa.get_scope_value(ctx, ctx.node_scope, rest_slot)
			low := bac.add_un_op(ctx, "bslow", .Ctz, set_dt, rest)
			elem := emit_conversion(ctx, bs.elem, bs.underlying, low)
			if bs.lower != 0 {
				lower := bac.add_c_int(ctx, "bslo", elem_dt, bs.lower)
				elem = bac.add_bin_op(ctx, "bselem", .Add, elem_dt, elem, lower)
			}
			ssa.set_scope_value(ctx, ctx.node_scope, elem_slot, elem)

			one := bac.add_c_int(ctx, "bs1", set_dt, 1)
			below := bac.add_bin_op(ctx, "bsdec", .Sub, set_dt, rest, one)
			next := bac.add_bin_op(ctx, "bsnext", .And, set_dt, rest, below)
			ssa.set_scope_value(ctx, ctx.node_scope, rest_slot, next)

			for v in d.vals {
				flags := typecheck.get_node_vflags(v)
				add_var(
					ctx,
					{typecheck.src_of(ctx.file^, v), elem_slot, bs.elem, v, flags},
				)
			}
			emit_stmts(ctx, {d.body})

			ssa.start_loop_increment(ctx, &ctx.node_scope, &loop_state.bstate)
			ssa.end_loop(ctx, &ctx.node_scope, &loop_state.bstate)
			ctx.loop = ctx.loop.parent
			emit_stmts(ctx, {}, sbase)
			break
		}

		base := emit_nodes(ctx, {}, d.expr)

		data_ptr, length: Node_ID
		elem_ty: Type
		#partial switch t in unpack_type(expr_ty) {
		case ^typecheck.Slice:
			assert(base.is_lvalue)
			data_ptr = field_load(ctx, "rdata", .I64, base.id, 0)
			length = field_load(ctx, "rlen", .I64, base.id, 8)
			elem_ty = t.elem
		case ^typecheck.Array:
			assert(base.is_lvalue)
			data_ptr = base.id
			length = bac.add_c_int(ctx, "rlen", .I64, i64(t.len))
			elem_ty = t.elem
		case:
			fmt.panicf("TODO: range over %v", expr_ty)
		}

		bac.pin(ctx, data_ptr)
		bac.pin(ctx, length)

		stride := type_size(elem_ty)
		iinit := bac.add_c_int(ctx, "rz", .I64, 0)
		idx_slot := push_scope_value(ctx, iinit)

		loop_state: typecheck.Loop_State
		loop_state.label = typecheck.src_of(ctx.file^, d.label)
		loop_state.parent = ctx.loop
		ctx.loop = &loop_state

		ssa.start_loop(ctx, ctx.node_scope, &loop_state.bstate)

		idxv := ssa.get_scope_value(ctx, ctx.node_scope, idx_slot)
		cond := bac.add_bin_op(ctx, "rge", .Ge, .I8, idxv, length)

		break_if(ctx, &loop_state, cond)

		elem_addr := index_offset(ctx, data_ptr, idxv, stride)

		v := d.vals[0]
		bac.pin(ctx, elem_addr)
		add_var(ctx, {typecheck.src_of(ctx.file^, v), elem_addr, elem_ty, v, {}})

		if 1 < len(d.vals) {
			iv := d.vals[1]
			name := typecheck.src_of(ctx.file^, iv)
			flags := typecheck.get_node_vflags(iv)
			add_var(ctx, {name, idx_slot, .Int, iv, flags})
		}

		emit_stmts(ctx, {d.body})

		ssa.start_loop_increment(ctx, &ctx.node_scope, &loop_state.bstate)

		if ctx.node_scope != 0 {
			idxv3 := ssa.get_scope_value(ctx, ctx.node_scope, idx_slot)
			one := bac.add_c_int(ctx, "r1", .I64, 1)
			nidx := bac.add_bin_op(ctx, "rinc", .Add, .I64, idxv3, one)
			ssa.set_scope_value(ctx, ctx.node_scope, idx_slot, nidx)
		}

		ssa.end_loop(ctx, &ctx.node_scope, &loop_state.bstate)
		ctx.loop = ctx.loop.parent

		emit_stmts(ctx, {}, sbase)

		bac.unpin(ctx, data_ptr)
		bac.unpin(ctx, length)
	case ^ast.Call_Expr:
		if _, ok := d.expr.derived.(^ast.Basic_Directive); ok do break
		switch typecheck.get_builtin_proc(d.expr) {
		case .nil:
		case .len:
			#partial switch t in unpack_type(get_node_type(d.args[0])) {
			case ^typecheck.Array:
				res = bac.add_c_int(ctx, "len", dt, i64(t.len))
			case ^typecheck.Slice:
				slc := emit_nodes(ctx, {}, d.args[0])
				assert(slc.is_lvalue)
				res = field_load(ctx, "slen", dt, slc.id, 8)
			case typecheck.String_Type:
				slc := emit_nodes(ctx, {}, d.args[0])
				assert(slc.is_lvalue)
				res = field_load(ctx, "slen", dt, slc.id, 8)
			case typecheck.Pointer:
				#partial switch nt in unpack_type(t^) {
				case ^typecheck.Array:
					res = bac.add_c_int(ctx, "len", dt, i64(nt.len))
				case:
					fmt.panicf("TODO: index ptr to type of %#v", t)
				}
			case:
				fmt.panicf("TODO: len of %#v", t)
			}
			break match
		case .card:
			bs := unpack_type(get_node_type(d.args[0])).(^typecheck.Bit_Set)
			set := emit_rvalue(ctx, {}, d.args[0])
			count := bac.add_un_op(
				ctx,
				"card",
				.Popcnt,
				type_to_dt(bs.underlying),
				set,
			)
			res = emit_conversion(ctx, ty, bs.underlying, count)
			break match
		case .raw_data:
			#partial switch t in unpack_type(get_node_type(d.args[0])) {
			case ^typecheck.Array:
				slc := emit_nodes(ctx, {}, d.args[0])
				assert(slc.is_lvalue)
				res = slc.id
			case ^typecheck.Slice:
				slc := emit_nodes(ctx, {}, d.args[0])
				assert(slc.is_lvalue)
				res = field_load(ctx, "slen", dt, slc.id, 0)
			case typecheck.String_Type:
				slc := emit_nodes(ctx, {}, d.args[0])
				assert(slc.is_lvalue)
				res = field_load(ctx, "slen", dt, slc.id, 0)
			case typecheck.Pointer:
				#partial switch nt in unpack_type(t^) {
				case ^typecheck.Array:
					slc := emit_nodes(ctx, {}, d.args[0])
					res = to_rvalue(ctx, slc, d.args[0])
				case:
					fmt.panicf("TODO: index ptr to type of %#v", t)
				}
			case:
				fmt.panicf("TODO: raw_data of %#v", t)
			}
			break match
		case .size_of:
			res = bac.add_c_int(
				ctx,
				"cnst",
				dt,
				i64(type_size(typecheck.get_node_meta(d.args[0]).typeida)),
			)
			break match
		case .align_of:
			res = bac.add_c_int(
				ctx,
				"cnst",
				dt,
				i64(typecheck.type_align(typecheck.get_node_meta(d.args[0]).typeida)),
			)
			break match
		}

		base_meta := typecheck.get_node_meta(d.expr)
		base_ty := base_meta.type

		switch {
		case typecheck.is_of(base_ty, ^typecheck.Proc_Type):
			prc := base_meta.lit.procid
			fptr: Node_ID
			siga: ^typecheck.Proc_Type
			if base_meta.lit.procid == 0 {
				fptr = emit_rvalue(ctx, {}, d.expr)
				siga = unpack_type(base_ty).(^typecheck.Proc_Type)
			}

			results := emit_call(
				ctx,
				d,
				siga,
				prc,
				fptr,
				nil,
				context.allocator,
				prop.dest,
			)
			if len(results) > 0 {
				last := results[len(results) - 1]
				res, lvalue = last.id, last.is_lvalue
			}
		case base_ty == .Intrinsic:
			switch base_meta.lit.intrinsic {
			case .syscall:
				args := make([]Node_ID, CALL_PREFIX + len(d.args))
				for arg, i in d.args {
					vl := emit_nodes(ctx, {}, arg)
					args[CALL_PREFIX + i] = to_rvalue(ctx, vl, arg)
					bac.pin(ctx, args[CALL_PREFIX + i])
				}

				args[0] = ctx_ctrl(ctx)
				args[1] = ctx_mem(ctx)
				args[2] = ctx.local_scope

				// NOTE: we pass garbage cid, to verify backend is sane
				call_end, mem := ssa.make_call(
					ctx,
					args,
					{cid = ~u32(0), flags = {ccid = amd64.AMD64_LINUX_SYSCALL_CC}},
				)
				for arg in args[CALL_PREFIX:] {
					bac.unpin(ctx, arg)
				}

				bac.set_input(ctx, ctx.node_scope, 0, call_end)
				ctx_set_mem(ctx, mem)

				res = ssa.add_call_ret(ctx, call_end, .I64)

				break match
			case .trap:
				trap := bac.add_trap(ctx, "trap", {ctx_ctrl(ctx), ctx_mem(ctx)})
				bac.connect(ctx, ctx.end, trap)
				ssa.delete_scope(ctx, ctx.node_scope)
				ctx.node_scope = 0
			case .simd_lanes_eq:
				a := emit_rvalue(ctx, {}, d.args[0])
				b := emit_rvalue(ctx, {}, d.args[1])
				aty := get_node_type(d.args[0])
				res = bac.add_bin_op(
					ctx,
					"seq",
					.Eq,
					.V128,
					a,
					b,
					typecheck.simd_lane_of(unpack_type(aty).(^typecheck.Simd).elem),
				)
				break match
			case .simd_extract_lsbs, .simd_extract_msbs, .simd_reduce_add_bisect:
				un_op := #partial [typecheck.Intrinsic]bac.Un_Op {
					.simd_extract_lsbs      = .Simd_Extract_Lsbs,
					.simd_extract_msbs      = .Simd_Extract_Msbs,
					.simd_reduce_add_bisect = .Simd_Reduce_Add_Bisect,
				}

				a := emit_rvalue(ctx, {}, d.args[0])
				aty := get_node_type(d.args[0])
				res = bac.add_un_op(
					ctx,
					"elsb",
					un_op[base_meta.lit.intrinsic],
					type_to_dt(get_node_type(node)),
					a,
					typecheck.simd_lane_of(unpack_type(aty).(^typecheck.Simd).elem),
				)

				break match
			case .count_trailing_zeros, .count_ones:
				un_op := #partial [typecheck.Intrinsic]bac.Un_Op {
					.count_trailing_zeros = .Ctz,
					.count_ones           = .Popcnt,
				}

				a := emit_rvalue(ctx, {}, d.args[0])
				res = bac.add_un_op(
					ctx,
					"bitc",
					un_op[base_meta.lit.intrinsic],
					type_to_dt(get_node_type(node)),
					a,
				)
				break match
			case .fixed_point_mul:
				dt := type_to_dt(get_node_type(node))
				a := emit_rvalue(ctx, {}, d.args[0])
				b := emit_rvalue(ctx, {}, d.args[1])
				scale := i64(typecheck.get_node_meta(d.args[2]).uint)
				bits := i64(bac.DT_SIZE[dt] * 8)

				res = bac.add_bin_op(ctx, "fpmh", .U_Mul_Hi, dt, a, b)
				if scale == bits do break match

				high := bac.add_bin_op(
					ctx,
					"fpmh",
					.Shl,
					dt,
					res,
					bac.add_c_int(ctx, "fpmc", dt, bits - scale),
				)
				low := bac.add_bin_op(
					ctx,
					"fpml",
					.U_Shr,
					dt,
					bac.add_bin_op(ctx, "fpml", .Mul, dt, a, b),
					bac.add_c_int(ctx, "fpmc", dt, scale),
				)
				res = bac.add_bin_op(ctx, "fpm", .Or, dt, high, low)
				break match
			case .volatile_load, .volatile_store:
				operands: [2]Node_ID
				for &operand, i in operands[:len(d.args)] {
					operand = emit_rvalue(ctx, {}, d.args[i])
					bac.pin(ctx, operand)
				}
				defer for operand in operands[:len(d.args)] {
					bac.unpin(ctx, operand)
				}

				ctrl, mem := ctx_ctrl(ctx), ctx_mem(ctx)
				if base_meta.lit.intrinsic == .volatile_load {
					dt := type_to_dt(get_node_type(node))
					res, mem = ssa.make_read(ctx, "vload", dt, ctrl, mem, operands[0])
				} else {
					mem = bac.add_write(
						ctx,
						"vstore",
						ctrl,
						mem,
						operands[0],
						operands[1],
					)
				}
				ctx_set_mem(ctx, mem)
				break match
			case .atomic_thread_fence ..= .atomic_compare_exchange_weak_explicit:
				res, _ = emit_atomic(ctx, d)
				break match
			}
		case base_ty == .Module:
			panic("calling a module?")
		case base_ty == .Typeid:
			dest_dt := type_to_dt(base_meta.typeida)
			src_ty := get_node_type(d.args[0])
			if typecheck.is_wide(base_meta.typeida) || typecheck.is_wide(src_ty) {
				inner := emit_nodes(ctx, {}, d.args[0])
				res, lvalue = unpack(
					emit_wide_conversion(
						ctx,
						prop.dest,
						base_meta.typeida,
						src_ty,
						inner,
					),
				)
				break match
			}
			if dest_dt == .Void {
				res, lvalue = unpack(emit_nodes(ctx, {}, d.args[0]))
				break match
			}
			arg := emit_rvalue(ctx, {}, d.args[0])

			if s, ok := unpack_type(base_meta.typeida).(^typecheck.Simd);
			   ok && !typecheck.is_of(src_ty, ^typecheck.Simd) {
				res = bac.add_un_op(
					ctx,
					"splat",
					.Splat,
					dest_dt,
					arg,
					typecheck.simd_lane_of(s.elem),
				)
				break match
			}

			res = emit_conversion(ctx, base_meta.typeida, src_ty, arg)
		case:
			fmt.panicf("TODO: %v %v", base_ty, node)
		}
	case ^ast.Branch_Stmt:
		loop := typecheck.find_loop(ctx, d.label, d.tok.kind == .Continue)
		if loop.block != nil {
			assert(d.tok.kind == .Break)
			ssa.truncate_scope(ctx, ctx.node_scope, loop.scope_count)
			ssa.break_block(ctx, &ctx.node_scope, loop.block)
			break
		}

		variant := ssa.Loop_Control(-1)
		#partial switch d.tok.kind {
		case .Break:
			variant = .Break
		case .Continue:
			variant = .Continue
		case:
			fmt.panicf("TODO: %#v", node.derived)
		}

		ssa.loop_control(variant, ctx, ctx.node_scope, &loop.bstate)
		ctx.node_scope = 0
	case:
		fmt.panicf("TODO: %v %#v", meta, node.derived)
	}

	res = bac.apply_peep(ctx, res)

	return {id = res, is_lvalue = lvalue}

	break_if :: proc(ctx: ^Gen_Ctx, loop: ^typecheck.Loop_State, cond: Node_ID) {
		state: ssa.If_State
		ssa.start_if(ctx, ctx.node_scope, &state, cond)
		ssa.loop_control(.Break, ctx, ctx.node_scope, &loop.bstate)
		ctx.node_scope = 0
		ssa.end_if(ctx, &ctx.node_scope, &state)
	}

	set_bit_index :: proc(
		ctx: ^Gen_Ctx,
		bs: ^typecheck.Bit_Set,
		elem: Node_ID,
	) -> Node_ID {
		elem := elem
		if bs.lower != 0 {
			elem_dt := type_to_dt(bs.elem)
			lower := bac.add_c_int(ctx, "bslo", elem_dt, bs.lower)
			elem = bac.add_bin_op(ctx, "bsoff", .Sub, elem_dt, elem, lower)
		}
		return emit_conversion(ctx, bs.underlying, bs.elem, elem)
	}
}

// emit_bit_field_store writes the bits of the field into its container, the
// value is computed before the container is read so it needs to stay pinned
emit_bit_field_store :: proc(ctx: ^Gen_Ctx, lhs: ^ast.Expr, value: Node_ID) {
	sel, bf, idx, _ := typecheck.bit_field_selector(lhs)
	member := bf.fields[idx]
	bdt := type_to_dt(bf.backing)

	container: Sym
	if typecheck.is_of(get_node_type(sel.expr), typecheck.Pointer) {
		container = Value {
			id        = emit_rvalue(ctx, {}, sel.expr),
			is_lvalue = true,
		}
	} else {
		container = emit_lvalue(ctx, sel.expr)
	}

	old: Node_ID
	switch c in container {
	case int:
		old = ssa.get_scope_value(ctx, ctx.node_scope, c)
	case Value:
		assert(c.is_lvalue)
		old = field_load(ctx, "bfold", bdt, c.id)
	}
	bac.pin(ctx, old)

	mask := i64(typecheck.bit_field_mask(member) << u64(member.offset))
	unsigned_ty := typecheck.int_type_for_size(type_size(bf.backing))
	bits := emit_conversion(ctx, unsigned_ty, member.ty, value)
	off := bac.add_c_int(ctx, "bfoff", bdt, i64(member.offset))
	bits = bac.add_bin_op(ctx, "bfshl", .Shl, bdt, bits, off)
	maskc := bac.add_c_int(ctx, "bfmask", bdt, mask)
	bits = bac.add_bin_op(ctx, "bfbits", .And, bdt, bits, maskc)
	bac.pin(ctx, bits)

	keepc := bac.add_c_int(ctx, "bfkeepc", bdt, ~mask)
	kept := bac.add_bin_op(ctx, "bfkeep", .And, bdt, old, keepc)
	bac.unpin(ctx, old)
	new := bac.add_bin_op(ctx, "bfnew", .Or, bdt, kept, bits)
	bac.unpin(ctx, bits)

	switch c in container {
	case int:
		ssa.set_scope_value(ctx, ctx.node_scope, c, new)
	case Value:
		field_store(ctx, "bfst", c.id, 0, new)
	}
}

emit_conversion :: proc(
	ctx: ^Gen_Ctx,
	dst, src: Type,
	arg: Node_ID,
) -> Node_ID {
	dst, src := dst, src
	if bf, ok := unpack_type(dst).(^typecheck.Bit_Field); ok do dst = bf.backing
	if bf, ok := unpack_type(src).(^typecheck.Bit_Field); ok do src = bf.backing

	dest_dt, src_dt := type_to_dt(dst), type_to_dt(src)
	if typecheck.strip_named(dst) == .Bool {
		zero := bac.add_c_int(ctx, "zero", src_dt, 0)
		return bac.add_bin_op(ctx, "tobool", .Ne, dest_dt, arg, zero)
	}
	if dest_dt == src_dt do return arg
	op: bac.Un_Op = .Conv
	if src_dt in bac.FLOAT_DTS {
		if typecheck.in_set(
			typecheck.constant_base_type(dst),
			typecheck.UNSIGNED_TYPES,
		) {
			op = .U_Conv
		}
	} else if !typecheck.in_set(
		   typecheck.constant_base_type(src),
		   typecheck.SIGNED_TYPES,
	   ) &&
	   (dest_dt not_in bac.FLOAT_DTS ||
			   bac.DT_SIZE[src_dt] < 8 ||
			   typecheck.in_set(
				   typecheck.constant_base_type(src),
				   typecheck.UNSIGNED_TYPES,
			   )) {
		op = .U_Conv
	}
	return bac.add_un_op(ctx, "cnv", op, dest_dt, arg)
}

// the ok of a compare exchange is only built on request, an unused node would
// be left dangling in the graph
emit_atomic :: proc(
	ctx: ^Gen_Ctx,
	call: ^ast.Call_Expr,
	want_ok := false,
) -> (
	res: Node_ID,
	ok: Node_ID,
) {
	intr := typecheck.get_node_meta(call.expr).lit.intrinsic
	info := typecheck.ATOMIC_INTRINSICS[intr]

	operands: [3]Node_ID
	for &operand, i in operands[:info.operands] {
		operand = emit_rvalue(ctx, {}, call.args[i])
		bac.pin(ctx, operand)
	}
	defer for operand in operands[:info.operands] {
		bac.unpin(ctx, operand)
	}

	orders := [2]bac.Memory_Order {
		.Sequentially_Consistent,
		.Sequentially_Consistent,
	}
	for &order, i in orders[:info.orders] {
		meta := typecheck.get_node_meta(call.args[info.operands + i])
		order = bac.Memory_Order(meta.int)
	}

	ctrl, mem := ctx_ctrl(ctx), ctx_mem(ctx)
	ptr := operands[0]
	dt := type_to_dt(get_node_type(call))

	switch info.kind {
	case .Fence:
		if intr == .atomic_signal_fence do orders[0] = .Relaxed
		mem = bac.add_fence(ctx, "fence", ctrl, mem, orders[0])
	case .Load:
		res, mem = ssa.make_atomic_load(
			ctx,
			"aload",
			dt,
			ctrl,
			mem,
			ptr,
			orders[0],
		)
	case .Store:
		mem = bac.add_atomic_store(
			ctx,
			"astore",
			ctrl,
			mem,
			ptr,
			operands[1],
			orders[0],
		)
	case .Rmw:
		res, mem = ssa.make_atomic_rmw(
			ctx,
			"armw",
			info.op,
			ctrl,
			mem,
			ptr,
			operands[1],
			orders[0],
		)
	case .Cas:
		res, mem = ssa.make_atomic_cas(
			ctx,
			"acas",
			ctrl,
			mem,
			ptr,
			operands[1],
			operands[2],
			orders[0],
			orders[1],
		)
		if want_ok {
			ok = bac.add_bin_op(ctx, "acasok", .Eq, .I8, res, operands[1])
		}
	}

	ctx_set_mem(ctx, mem)
	return
}

call_proc_of :: proc(
	ctx: ^Gen_Ctx,
	node: ^ast.Node,
) -> (
	typecheck.Proc_ID,
	bool,
) {
	call, cok := node.derived.(^ast.Call_Expr)
	if !cok do return {}, false
	m := typecheck.get_node_meta(call.expr)
	if !typecheck.is_of(m.type, ^typecheck.Proc_Type) do return {}, false
	return m.lit.procid, m.lit.procid != 0
}

emit_call :: proc(
	ctx: ^Gen_Ctx,
	d: ^ast.Call_Expr,
	sig: ^typecheck.Proc_Type,
	prc_id: typecheck.Proc_ID,
	ptr: Node_ID,
	out_slots: []Node_ID,
	res_scratch: runtime.Allocator,
	dest: Node_ID = 0,
) -> []Value {
	context.allocator, _ = arna.scrath(res_scratch)
	sig := sig

	imported := ctx.procs[prc_id].lit.body == nil
	if prc_id != 0 do sig = ctx.procs[prc_id].sig

	rets := sig.rets
	rabi := typecheck.ret_abi(rets)

	results := make([]Value, len(rets), res_scratch)

	slots := make([]Node_ID, len(rets))
	for j in 0 ..< len(rets) {
		if out_slots != nil && out_slots[j] != 0 {
			slots[j] = out_slots[j]
		}
		if typecheck.ret_is_by_pointer(rabi, j) && slots[j] == 0 {
			slots[j] = alloca(ctx, "rtmp", rets[j], zeroed = false)
		}
		bac.pin(ctx, slots[j])
	}

	arg_count := len(d.args)
	spread_prc: typecheck.Proc_ID
	if len(d.args) == 1 && len(d.args) != len(sig.params) {
		spread_prc = call_proc_of(ctx, d.args[0]) or_else panic("")
		arg_count = len(ctx.procs[spread_prc].rets)
	}

	bac.pin(ctx, ptr)

	args := make(
		[]Node_ID,
		CALL_PREFIX + (arg_count + len(rets) + 1) * 2 + int(ptr != 0),
	)

	lctx: Lower_Ctx
	lctx.i = CALL_PREFIX
	lctx.ri = len(args)
	if imported do lctx.sm.type = .C

	for j in rabi.srets_start ..< len(rabi.extras) {
		lower_call_arg(ctx, args, &lctx, .I64, Value(slots[j]))
	}

	if spread_prc != 0 {
		sresults := emit_call(
			ctx,
			d.args[0].derived.(^ast.Call_Expr),
			nil,
			spread_prc,
			0,
			nil,
			context.allocator,
		)
		for r, j in sresults {
			lower_call_arg(ctx, args, &lctx, ctx.procs[spread_prc].rets[j], r)
		}
	} else {
		for arg, i in d.args {
			if prc_id != 0 {
				par := typecheck.preprocess_list(ctx.procs[prc_id].lit.type.params)[i]
				if par.is_const {
					continue
				}
			}

			ty := get_node_type(arg)
			vl := emit_nodes(ctx, {}, arg)
			par_ty := sig.params[i]
			if u, ok := unpack_type(par_ty).(^typecheck.Union); ok && ty != par_ty {
				ptr := alloca(ctx, "uarg", par_ty)
				store_union(ctx, ptr, vl, u, ty)
				ty, vl = par_ty, {
						id        = ptr,
						is_lvalue = true,
					}
			}
			lower_call_arg(ctx, args, &lctx, ty, vl)
		}
	}

	if ptr != 0 do lower_call_arg(ctx, args, &lctx, .I64, Value(ptr))
	bac.unpin(ctx, ptr)

	for j in 0 ..< rabi.srets_start {
		lower_call_arg(ctx, args, &lctx, .I64, Value(slots[j]))
	}

	for j in 0 ..< len(rabi.extras) {
		results[j] = Value {
			id        = slots[j],
			is_lvalue = true,
		}
	}

	args[0] = ctx_ctrl(ctx)
	args[1] = ctx_mem(ctx)
	args[2] = 0
	if ptr == 0 do args[2] = bac.find_or_create_node(ctx, .Sym)

	slice.reverse(args[lctx.ri:])
	copy(args[lctx.i:], args[lctx.ri:])
	ln := lctx.i + len(args) - lctx.ri

	call_end, mem := ssa.make_call(
		ctx,
		args[:ln],
		{flags = {imported = imported}, cid = u32(prc_id)},
	)

	for arg in args[CALL_PREFIX:ln] {
		bac.unpin(ctx, arg)
	}

	bac.set_input(ctx, ctx.node_scope, 0, call_end)
	ctx_set_mem(ctx, mem)

	for s in slots {
		bac.unpin(ctx, s)
	}

	for j in 0 ..< len(rabi.reg_rets) {
		res_idx := len(rabi.extras) + j

		ty := rets[res_idx]
		dest := out_slots != nil ? out_slots[res_idx] : dest
		dt := type_to_dt(ty)

		if dt == .Void {
			size := type_size(ty)
			d := dest != 0 ? dest : alloca(ctx, "sret", ty, zeroed = false)

			class, _ := x86_reg_class_classify(ty)

			for i in 0 ..< (size + 7) / 8 {
				rid := u32(i)
				vl := ssa.add_call_ret(ctx, call_end, class[i])
				emit_arbitrary_store(ctx, d, vl, size, i * 8)
			}

			results[res_idx] = {
				id        = d,
				is_lvalue = true,
			}
		} else {
			vl := ssa.add_call_ret(ctx, call_end, dt)
			results[res_idx] = Value(vl)
		}
	}

	return results

	Lower_Ctx :: struct {
		i, ri: int,
		sm:    Abi_Sm,
	}

	lower_call_arg :: proc(
		ctx: ^Gen_Ctx,
		args: []Node_ID,
		lctx: ^Lower_Ctx,
		ty: Type,
		vl: Value,
	) -> bool {
		assert(vl.id != 0)

		apa := abi_sm_add(ctx, &lctx.sm, ty) or_return

		for dt, i in apa.dt[:(apa.size + 7) / 8] {
			assert(!apa.spilled)
			args[lctx.i] = emit_arbitrary_load(ctx, vl.id, apa.size, i * 8, dt)
			bac.pin(ctx, args[lctx.i])
			lctx.i += 1
		}

		if apa.by_ptr {
			assert(vl.is_lvalue)
			args[lctx.i] = vl.id
		} else if apa.scalar {
			args[lctx.i] = to_rvalue(ctx, vl, ty)
		}

		if apa.spilled {
			slot := alloca(ctx, "aspl", ty, zeroed = false, is_arg = true)
			store_value(ctx, "ast", slot, vl, ty)
			local := bac.get_inputs(ctx, slot)[0]
			lctx.ri -= 1
			args[lctx.ri] = local
			bac.pin(ctx, local)
		} else if apa.by_ptr || apa.scalar {
			bac.pin(ctx, args[lctx.i])
			lctx.i += 1
		}

		return true
	}

}

emit_arbitrary_load :: proc(
	ctx: ^Gen_Ctx,
	addr: Node_ID,
	size: int,
	extra_offset := 0,
	unit: bac.Node_Datatype = .I64,
) -> Node_ID {
	return ssa.add_arbitrary_load(
		ctx,
		ctx_ctrl(ctx),
		ctx_mem(ctx),
		addr,
		size,
		extra_offset,
		unit,
	)
}

emit_arbitrary_store :: proc(
	ctx: ^Gen_Ctx,
	addr: Node_ID,
	value: Node_ID,
	size: int,
	extra_offset := 0,
	unit: bac.Node_Datatype = .I64,
) {
	ctx_set_mem(
		ctx,
		ssa.add_arbitrary_store(
			ctx,
			ctx_ctrl(ctx),
			ctx_mem(ctx),
			addr,
			value,
			size,
			extra_offset,
			unit,
		),
	)
}

emit_string :: proc(ctx: ^Gen_Ctx, prop: Prop, value: string) -> Node_ID {
	str, _, err := strconv.unquote_string(value, ctx.types.allocator)
	assert(err == nil)

	idx := typecheck.add_global(ctx, transmute([]u8)str, 1)
	g := bac.add_global(ctx, "str", {idx = idx})
	addr := bac.add_global_addr(ctx, "str", g)

	slot := prop.dest
	if slot == 0 do slot = alloca(ctx, "str", .String, zeroed = false)

	field_store(ctx, "sptrst", slot, 0, addr)
	len := bac.add_c_int(ctx, "slenc", .I64, i64(len(str)))
	field_store(ctx, "slenst", slot, 8, len)

	return slot
}

// a 128-bit integer is memory backed, the halves are only loaded around the
// operations, low half first
Wide :: [2]Node_ID

wide_load :: proc(ctx: ^Gen_Ctx, value: Value) -> Wide {
	assert(value.is_lvalue)
	return {
		field_load(ctx, "wlo", .I64, value.id),
		field_load(ctx, "whi", .I64, value.id, 8),
	}
}

wide_store :: proc(ctx: ^Gen_Ctx, dest: Node_ID, ty: Type, w: Wide) -> Value {
	dest := dest != 0 ? dest : alloca(ctx, "wide", ty, zeroed = false)
	field_store(ctx, "wlost", dest, 0, w[0])
	field_store(ctx, "whist", dest, 8, w[1])
	return {id = dest, is_lvalue = true}
}

emit_libcall :: proc(
	ctx: ^Gen_Ctx,
	call: typecheck.Libcall,
	args: []Node_ID,
	rets: []bac.Node_Datatype,
	results: []Node_ID,
) {
	prc_id := ctx.libcalls[call]
	assert(prc_id != 0)

	inputs := make([]Node_ID, CALL_PREFIX + len(args))
	copy(inputs[CALL_PREFIX:], args)
	for arg in args do bac.pin(ctx, arg)

	inputs[0] = ctx_ctrl(ctx)
	inputs[1] = ctx_mem(ctx)
	inputs[2] = bac.find_or_create_node(ctx, .Sym)
	call_end, mem := ssa.make_call(
		ctx,
		inputs,
		{flags = {imported = true}, cid = u32(prc_id)},
	)

	for arg in args do bac.unpin(ctx, arg)

	bac.set_input(ctx, ctx.node_scope, 0, call_end)
	ctx_set_mem(ctx, mem)

	for &r, i in results do r = ssa.add_call_ret(ctx, call_end, rets[i])
}

emit_tok_bin_op :: proc(
	ctx: ^Gen_Ctx,
	ty: Type,
	tok: tokenizer.Token_Kind,
	dt: bac.Node_Datatype,
	lhs, rhs: Node_ID,
) -> Node_ID {
	op, name, lane, not_rhs := typecheck.tok_to_binop(ty, tok) or_else panic("")
	rhs := rhs
	if not_rhs do rhs = bac.add_un_op(ctx, name, .Not, dt, rhs, lane)
	return bac.add_bin_op(ctx, name, op, dt, lhs, rhs, lane)
}

emit_wide_binary :: proc(
	ctx: ^Gen_Ctx,
	dest: Node_ID,
	tok: tokenizer.Token_Kind,
	ty: Type,
	lhs, rhs: Value,
	rhs_node: ^ast.Node,
) -> Value {
	op, _, _, not_rhs := typecheck.tok_to_binop(ty, tok) or_else panic("")
	a := wide_load(ctx, lhs)

	if op == .Shl || op == .Shr || op == .U_Shr {
		return wide_store(
			ctx,
			dest,
			ty,
			emit_wide_shift(ctx, op, a, rhs, rhs_node),
		)
	}

	b := wide_load(ctx, rhs)
	r: Wide
	#partial switch op {
	case .Add:
		r[0] = bac.add_bin_op(ctx, "wadd", .Add, .I64, a[0], b[0])
		carry := bac.add_bin_op(ctx, "wcarry", .U_Lt, .I8, r[0], a[0])
		carry = bac.add_un_op(ctx, "wcarry", .U_Conv, .I64, carry)
		r[1] = bac.add_bin_op(ctx, "wadd", .Add, .I64, a[1], b[1])
		r[1] = bac.add_bin_op(ctx, "wadd", .Add, .I64, r[1], carry)
	case .Sub:
		r[0] = bac.add_bin_op(ctx, "wsub", .Sub, .I64, a[0], b[0])
		borrow := bac.add_bin_op(ctx, "wborrow", .U_Lt, .I8, a[0], b[0])
		borrow = bac.add_un_op(ctx, "wborrow", .U_Conv, .I64, borrow)
		r[1] = bac.add_bin_op(ctx, "wsub", .Sub, .I64, a[1], b[1])
		r[1] = bac.add_bin_op(ctx, "wsub", .Sub, .I64, r[1], borrow)
	case .Mul:
		r[0] = bac.add_bin_op(ctx, "wmul", .Mul, .I64, a[0], b[0])
		r[1] = bac.add_bin_op(ctx, "wmulh", .U_Mul_Hi, .I64, a[0], b[0])
		cross := bac.add_bin_op(ctx, "wmulx", .Mul, .I64, a[0], b[1])
		r[1] = bac.add_bin_op(ctx, "wmulh", .Add, .I64, r[1], cross)
		cross = bac.add_bin_op(ctx, "wmulx", .Mul, .I64, a[1], b[0])
		r[1] = bac.add_bin_op(ctx, "wmulh", .Add, .I64, r[1], cross)
	case .Div, .U_Div, .Rem, .U_Rem:
		call := typecheck.division_libcall(ty, tok) or_else panic("")
		emit_libcall(ctx, call, {a[0], a[1], b[0], b[1]}, {.I64, .I64}, r[:])
	case .And, .Or, .Xor:
		if not_rhs {
			b[0] = bac.add_un_op(ctx, "wnot", .Not, .I64, b[0])
			b[1] = bac.add_un_op(ctx, "wnot", .Not, .I64, b[1])
		}
		r[0] = bac.add_bin_op(ctx, "wbit", op, .I64, a[0], b[0])
		r[1] = bac.add_bin_op(ctx, "wbit", op, .I64, a[1], b[1])
	case .Eq:
		lo := bac.add_bin_op(ctx, "weq", .Eq, .I8, a[0], b[0])
		hi := bac.add_bin_op(ctx, "weq", .Eq, .I8, a[1], b[1])
		return Value(bac.add_bin_op(ctx, "weq", .And, .I8, lo, hi))
	case .Ne:
		lo := bac.add_bin_op(ctx, "wne", .Ne, .I8, a[0], b[0])
		hi := bac.add_bin_op(ctx, "wne", .Ne, .I8, a[1], b[1])
		return Value(bac.add_bin_op(ctx, "wne", .Or, .I8, lo, hi))
	case .Lt, .Le, .Gt, .Ge, .U_Lt, .U_Le, .U_Gt, .U_Ge:
		@(static, rodata)
		STRICT := #partial [bac.Bin_Op]bac.Bin_Op {
			.Lt   = .Lt,
			.Le   = .Lt,
			.Gt   = .Gt,
			.Ge   = .Gt,
			.U_Lt = .U_Lt,
			.U_Le = .U_Lt,
			.U_Gt = .U_Gt,
			.U_Ge = .U_Gt,
		}
		@(static, rodata)
		UNSIGNED := #partial [bac.Bin_Op]bac.Bin_Op {
			.Lt   = .U_Lt,
			.Le   = .U_Le,
			.Gt   = .U_Gt,
			.Ge   = .U_Ge,
			.U_Lt = .U_Lt,
			.U_Le = .U_Le,
			.U_Gt = .U_Gt,
			.U_Ge = .U_Ge,
		}

		decided := bac.add_bin_op(ctx, "wcmph", STRICT[op], .I8, a[1], b[1])
		tied := bac.add_bin_op(ctx, "wcmpt", .Eq, .I8, a[1], b[1])
		lo := bac.add_bin_op(ctx, "wcmpl", UNSIGNED[op], .I8, a[0], b[0])
		lo = bac.add_bin_op(ctx, "wcmpl", .And, .I8, tied, lo)
		return Value(bac.add_bin_op(ctx, "wcmp", .Or, .I8, decided, lo))
	case:
		fmt.panicf("TODO: %v", op)
	}

	return wide_store(ctx, dest, ty, r)
}

emit_wide_shift :: proc(
	ctx: ^Gen_Ctx,
	op: bac.Bin_Op,
	a: Wide,
	rhs: Value,
	rhs_node: ^ast.Node,
) -> (
	r: Wide,
) {
	rmeta := typecheck.get_node_meta(rhs_node)
	if rmeta.known {
		// the native shifts are never given a 0 count, it would be folded
		// away anyway and some targets do not expect it
		n := u128(typecheck.constant_int(rmeta))
		switch {
		case n == 0:
			return a
		case n < 64 && op == .Shl:
			r[0] = bac.add_bin_op(ctx, "wshl", .Shl, .I64, a[0], c(ctx, n))
			r[1] = bac.add_bin_op(ctx, "wshl", .Shl, .I64, a[1], c(ctx, n))
			carry := bac.add_bin_op(ctx, "wshl", .U_Shr, .I64, a[0], c(ctx, 64 - n))
			r[1] = bac.add_bin_op(ctx, "wshl", .Or, .I64, r[1], carry)
		case n < 64:
			r[0] = bac.add_bin_op(ctx, "wshr", .U_Shr, .I64, a[0], c(ctx, n))
			carry := bac.add_bin_op(ctx, "wshr", .Shl, .I64, a[1], c(ctx, 64 - n))
			r[0] = bac.add_bin_op(ctx, "wshr", .Or, .I64, r[0], carry)
			r[1] = bac.add_bin_op(ctx, "wshr", op, .I64, a[1], c(ctx, n))
		case n == 64 && op == .Shl:
			r = {c(ctx, 0), a[0]}
		case n == 64:
			r = {a[1], sign(ctx, op, a)}
		case n < 128 && op == .Shl:
			r = {
				c(ctx, 0),
				bac.add_bin_op(ctx, "wshl", .Shl, .I64, a[0], c(ctx, n - 64)),
			}
		case n < 128:
			r = {
				bac.add_bin_op(ctx, "wshr", op, .I64, a[1], c(ctx, n - 64)),
				sign(ctx, op, a),
			}
		case:
			r = {sign(ctx, op, a), sign(ctx, op, a)}
		}
		return
	}

	// the native shifts produce 0 (or the sign) for counts past the width,
	// which lets the halves be combined without checking which side the
	// count falls on
	n: Node_ID
	if rty := get_node_type(rhs_node); typecheck.is_wide(rty) {
		b := wide_load(ctx, rhs)
		huge := bac.add_bin_op(ctx, "wshbig", .Ne, .I8, b[1], c(ctx, 0))
		n = bac.add_select(ctx, "wshn", .I64, c(ctx, ~u128(0)), b[0], huge)
	} else {
		n = emit_conversion(ctx, .U64, rty, to_rvalue(ctx, rhs, rty))
	}
	bac.pin(ctx, n)

	up := bac.add_bin_op(ctx, "wshup", .Sub, .I64, c(ctx, 64), n)
	down := bac.add_bin_op(ctx, "wshdown", .Sub, .I64, n, c(ctx, 64))
	if op == .Shl {
		r[0] = bac.add_bin_op(ctx, "wshl", .Shl, .I64, a[0], n)
		r[1] = bac.add_bin_op(ctx, "wshl", .Shl, .I64, a[1], n)
		carry := bac.add_bin_op(ctx, "wshl", .U_Shr, .I64, a[0], up)
		r[1] = bac.add_bin_op(ctx, "wshl", .Or, .I64, r[1], carry)
		carry = bac.add_bin_op(ctx, "wshl", .Shl, .I64, a[0], down)
		r[1] = bac.add_bin_op(ctx, "wshl", .Or, .I64, r[1], carry)
	} else {
		r[0] = bac.add_bin_op(ctx, "wshr", .U_Shr, .I64, a[0], n)
		carry := bac.add_bin_op(ctx, "wshr", .Shl, .I64, a[1], up)
		r[0] = bac.add_bin_op(ctx, "wshr", .Or, .I64, r[0], carry)
		far := bac.add_bin_op(ctx, "wshr", op, .I64, a[1], down)
		if op == .Shr {
			// a signed shift fills the low half with the sign when the count is
			// below 64, so the far part has to be selected instead
			near := bac.add_bin_op(ctx, "wshnear", .U_Lt, .I8, n, c(ctx, 64))
			r[0] = bac.add_select(ctx, "wshr", .I64, r[0], far, near)
		} else {
			r[0] = bac.add_bin_op(ctx, "wshr", .Or, .I64, r[0], far)
		}
		r[1] = bac.add_bin_op(ctx, "wshr", op, .I64, a[1], n)
	}
	bac.unpin(ctx, n)
	return

	c :: proc(ctx: ^Gen_Ctx, value: u128) -> Node_ID {
		return bac.add_c_int(ctx, "wsh", .I64, i64(value))
	}

	sign :: proc(ctx: ^Gen_Ctx, op: bac.Bin_Op, a: Wide) -> Node_ID {
		if op != .Shr do return c(ctx, 0)
		return bac.add_bin_op(ctx, "wsign", .Shr, .I64, a[1], c(ctx, 63))
	}
}

emit_wide_unary :: proc(
	ctx: ^Gen_Ctx,
	dest: Node_ID,
	tok: tokenizer.Token_Kind,
	ty: Type,
	operand: Value,
) -> Value {
	a := wide_load(ctx, operand)
	r: Wide
	if tok == .Xor {
		r[0] = bac.add_un_op(ctx, "wnot", .Not, .I64, a[0])
		r[1] = bac.add_un_op(ctx, "wnot", .Not, .I64, a[1])
	} else {
		assert(tok == .Sub)
		r[0] = bac.add_un_op(ctx, "wneg", .Neg, .I64, a[0])
		zero := bac.add_c_int(ctx, "wneg", .I64, 0)
		borrow := bac.add_bin_op(ctx, "wborrow", .Ne, .I8, a[0], zero)
		borrow = bac.add_un_op(ctx, "wborrow", .U_Conv, .I64, borrow)
		r[1] = bac.add_un_op(ctx, "wneg", .Neg, .I64, a[1])
		r[1] = bac.add_bin_op(ctx, "wneg", .Sub, .I64, r[1], borrow)
	}
	return wide_store(ctx, dest, ty, r)
}

emit_wide_conversion :: proc(
	ctx: ^Gen_Ctx,
	dest: Node_ID,
	dst, src: Type,
	value: Value,
) -> Value {
	if typecheck.is_wide(dst) && typecheck.is_wide(src) do return value

	if call, ok := typecheck.float_libcall(dst, src); ok {
		if typecheck.is_wide(src) {
			a := wide_load(ctx, value)
			res: [1]Node_ID
			emit_libcall(ctx, call, a[:], {type_to_dt(dst)}, res[:])
			return Value(res[0])
		}

		r: Wide
		arg := to_rvalue(ctx, value, src)
		emit_libcall(ctx, call, {arg}, {.I64, .I64}, r[:])
		return wide_store(ctx, dest, dst, r)
	}

	if typecheck.is_wide(src) {
		a := wide_load(ctx, value)
		signed := typecheck.in_set(
			typecheck.constant_base_type(src),
			typecheck.SIGNED_TYPES,
		)
		low := a[0]
		if typecheck.strip_named(dst) == .Bool {
			low = bac.add_bin_op(ctx, "wbool", .Or, .I64, a[0], a[1])
		}
		return Value(emit_conversion(ctx, dst, signed ? .I64 : .U64, low))
	}

	base := src
	if bf, ok := unpack_type(src).(^typecheck.Bit_Field); ok do base = bf.backing
	signed := typecheck.in_set(
		typecheck.constant_base_type(base),
		typecheck.SIGNED_TYPES,
	)

	r: Wide
	r[0] = emit_conversion(
		ctx,
		signed ? .I64 : .U64,
		src,
		to_rvalue(ctx, value, src),
	)
	if signed {
		r[1] = bac.add_bin_op(
			ctx,
			"wsext",
			.Shr,
			.I64,
			r[0],
			bac.add_c_int(ctx, "wsext", .I64, 63),
		)
	} else {
		r[1] = bac.add_c_int(ctx, "wzext", .I64, 0)
	}
	return wide_store(ctx, dest, dst, r)
}

// a constant shift count is folded into the lowering, so it is not
// materialized
emit_wide_operand :: proc(
	ctx: ^Gen_Ctx,
	tok: tokenizer.Token_Kind,
	node: ^ast.Node,
) -> Value {
	is_shift := tok == .Shl || tok == .Shr || tok == .Shl_Eq || tok == .Shr_Eq
	if is_shift && typecheck.get_node_meta(node).known do return {}
	return emit_nodes(ctx, {}, node)
}

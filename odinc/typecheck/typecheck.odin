package typecheck

import "../../bac"
import "../../bac/intel_xelp"
import ra "../../bac/regalloc"
import "../../bac/ssa"
import "../../bac/wasm"
import "../../utils/arna"
import "base:intrinsics"
import "base:runtime"
import "core:fmt"
import "core:hash"
import "core:io"
import "core:math"
import "core:mem"
import "core:odin/ast"
import "core:odin/tokenizer"
import "core:reflect"
import "core:slice"
import "core:strconv"
import "core:strings"

Call :: bac.Call
Node_ID :: bac.Node_ID
Call_Conv :: bac.Call_Conv

MODULE_INTRINSICS :: 0

Ty_Propagation :: struct {
	inferred_ty:  Type,
	dest:         Lit,
	referencing:  bool,
	field_access: bool,
	decl:         ^Decl,
}

Mems :: struct {
	prc:       arna.Allocator,
	regalloc:  arna.Allocator,
	scratch:   arna.Allocator,
	code:      arna.Allocator,
	constants: arna.Allocator,
	reloc:     arna.Allocator,
	sloc:      arna.Allocator,
	cfi:       arna.Allocator,
	dbg_loc:   arna.Allocator,
	type:      arna.Allocator,
}

Target :: struct {
	name:      string,
	cc:        ^Call_Conv,
	spec:      ^bac.Node_Spec,
	opt_hints: bac.Opt_Config,
	emit:      proc(ctx: ^Gen_Ctx, allocator := context.allocator) -> []u8,
}

Sloc_Key :: struct {
	using sloc: bac.Sloc,
}

Gen_Ctx :: struct {
	using global:  ^Global_Ctx,
	using types:   ^Types,
	using prc:     bac.Proc,
	node_scope:    Node_ID,
	local_scope:   Node_ID,
	mem_slot:      int,
	loop:          ^Loop_State,
	file:          ^ast.File,
	file_id:       File_ID,
	module:        Module_ID,
	prc_id:        Proc_ID,
	ret_ptrs:      []Node_ID,
	poly_types:    #soa[dynamic]Poly_Entry,
	eval_depth:    int,
	type_depth:    int,
	error_cnt:     int,
	reachable:     ^bool,
	errors:        io.Writer,
	stack_top:     uintptr,
	depht:         int,
	ralloc_mode:   ra.Mode,
	decls:         [dynamic]Local_Decl,
	shader_params: []Node_ID,
}

Local_Decl :: struct {
	name: string,
	type: Type,
}

Poly_Entry :: struct {
	name: string,
	meta: Check_Meta,
}

Loop_Control :: enum int {
	Break,
	Continue,
}

Loop_State :: struct {
	parent:       ^Loop_State,
	label:        string,
	broken:       bool,
	block:        ^ssa.Block_State,
	scope_count:  u16,
	using bstate: ssa.Loop_State,
}

Lit :: struct #raw_union {
	procid:     Proc_ID,
	module:     Module_ID,
	typeida:    Type,
	intrinsic:  Intrinsic,
	int:        i128,
	uint:       u128,
	rune:       rune,
	float:      f64,
	float32:    f32,
	string:     ^string,
	using dest: Global_Dest,
}

Global_Dest :: struct {
	idx:    u32,
	offset: u32,
}

Check_Meta :: struct {
	type:      Type,
	known:     bool,
	lvalue:    bool,
	// a constant that did not commit to its type yet, only those adopt the
	// type a declaration is used as
	untyped:   bool,
	using lit: Lit,
}

Ident_Meta_Kind :: enum int {
	Local,
	Poly,
	Module,
	Decl,
	Const,
	Builtin,
	Nil,
}

Ident_Meta :: struct {
	kind:    Ident_Meta_Kind,
	using _: struct #raw_union {
		index: int,
		decl:  ^Decl,
		value: i64,
		lit:   Lit,
	},
}

Proc_ID :: distinct int

Type :: enum u64 {
	Void,
	Invalid_Type,
	Typeid,
	Intrinsic,
	Module,
	Bool,
	I8,
	I16,
	I32,
	I64,
	Int,
	U8,
	U16,
	U32,
	U64,
	Uint,
	Uintptr,
	Rawptr,
	String,
	F32,
	F64,
	I128,
	U128,
}

@(rodata)
TYPE_SIZES := #partial [Type]int {
	.Void    = 0,
	.Typeid  = 8,
	.Bool    = 1,
	.Int     = 8,
	.I64     = 8,
	.I32     = 4,
	.I16     = 2,
	.I8      = 1,
	.Uint    = 8,
	.U64     = 8,
	.U32     = 4,
	.U16     = 2,
	.U8      = 1,
	.Uintptr = 8,
	.Rawptr  = 8,
	.String  = 16,
	.F32     = 4,
	.F64     = 8,
	.I128    = 16,
	.U128    = 16,
}

Ast_Field :: struct {
	is_const: bool,
	name:     ^ast.Ident,
	type:     ^ast.Expr,
	default:  ^ast.Expr,
	tag:      string,
}

preprocess_list :: proc(
	list: ^ast.Field_List,
	alloc := context.allocator,
	broadcast_type := false,
) -> []Ast_Field {
	context.allocator = alloc

	if list == nil do return {}

	listr: [dynamic]Ast_Field

	for l in list.list {
		type := l.type
		dv := l.default_value
		if len(l.names) == 0 {
			@(rodata, static)
			SENTINEL := ast.Ident{}
			cnt := append(&listr, Ast_Field{false, &SENTINEL, type, dv, l.tag.text})
			assert(cnt == 1)
		}
		for n in l.names {
			if poly, ok := n.derived.(^ast.Poly_Type); ok {
				append(&listr, Ast_Field{true, poly.type, type, dv, l.tag.text})
			} else {
				append(
					&listr,
					Ast_Field{false, n.derived.(^ast.Ident), type, dv, l.tag.text},
				)
			}
			if !broadcast_type {
				type = nil
				dv = nil
			}
		}
	}

	return listr[:]
}

// error reports `msg` at `node` and yields the poison meta, so that callers can
// simply `return error(...)` and let the invalid type flow through the rest of
// the check. Any diagnostic mentioning an already poisoned type is a follow up
// of an earlier one and is dropped, which is what keeps the recovery quiet.
error :: proc(
	ctx: ^Gen_Ctx,
	node: ^ast.Node,
	msg: string,
	args: ..any,
) -> ^Check_Meta {

	for arg in args {
		if ty, ok := arg.(Type); ok && ty == .Invalid_Type do return &INVALID
	}

	ctx.error_cnt += 1
	if node != nil {
		pos := node.pos
		fmt.wprintf(ctx.errors, "%s(%d:%d): ", pos.file, pos.line, pos.column)
		fmt.wprintf(ctx.errors, msg, ..args)
		fmt.wprintf(ctx.errors, "\n")
	}
	return &INVALID
}

assignable :: proc(want, got: Type) -> bool {
	if want == got do return true
	if want == .Void || want == .Invalid_Type || got == .Invalid_Type do return true
	if u, ok := unpack_type(want).(^Union); ok {
		_, found := union_variant_index(u, got)
		return found
	}
	return false
}

expect :: proc(
	ctx: ^Gen_Ctx,
	node: ^ast.Node,
	got: ^Check_Meta,
	want: Type,
) -> ^Check_Meta {
	if node == nil do return got
	if want == got.type do return got
	if want == .Void ||
	   want == .Invalid_Type ||
	   got.type == .Invalid_Type {return got}

	if u, ok := unpack_type(want).(^Union); ok {
		if idx, found := union_variant_index(u, got.type); found {
			return got
		}
	}

	return error(ctx, node, "expected %v, found %v", want, got.type)
}

typecheck_as :: proc(
	ctx: ^Gen_Ctx,
	want: Type,
	node: ^ast.Node,
	prop: Ty_Propagation = {},
) -> ^Check_Meta {
	prop := prop
	prop.inferred_ty = want
	return expect(ctx, node, typecheck(ctx, prop, node), want)
}

// unwrap_type is the recovering counterpart of `unpack_type(ty).(T)`: on a
// mismatch it reports `msg` (which receives the offending type) and the caller
// bails out with the poison meta.
unwrap_type :: proc(
	ctx: ^Gen_Ctx,
	node: ^ast.Node,
	ty: Type,
	$T: typeid,
	msg: string,
	err: ^^Check_Meta,
) -> (
	res: T,
	ok: bool,
) {
	res, ok = unpack_type(ty).(T)
	if !ok {
		err^ = error(ctx, node, msg, ty)
	}
	return
}

type_align :: proc(ty: Type) -> int {
	ty := strip_named(ty)
	#partial switch t in unpack_type(ty) {
	case Invalid_Type, Void_Type:
		return 1
	case ^Proc_Type, Pointer, Multi_Pointer, String_Type:
		return 8
	case ^Struct:
		layout_struct(t)
		return t.align
	case ^Array:
		return type_align(t.elem)
	case ^Slice:
		return 8
	case ^Enum:
		return type_align(t.backing)
	case ^Bit_Set:
		return type_align(t.underlying)
	case ^Bit_Field:
		return type_align(t.backing)
	case ^Union:
		layout_union(t)
		return t.align
	case ^Simd:
		return type_size(t.elem) * t.len
	}
	// a poisoned type still gets laid out, and a 0 alignment would trip the
	// alignment math
	return TYPE_SIZES[ty]
}

type_size :: proc(ty: Type) -> (res: int) {
	ty := strip_named(ty)
	#partial switch t in unpack_type(ty) {
	case ^Proc_Type, Pointer, Multi_Pointer:
		return 8
	case ^Struct:
		layout_struct(t)
		return t.size
	case ^Array:
		return int(min(uint(type_size(t.elem) * t.len), uint(max(int))))
	case ^Slice:
		return 16
	case ^Enum:
		return type_size(t.backing)
	case ^Bit_Set:
		return type_size(t.underlying)
	case ^Bit_Field:
		return type_size(t.backing)
	case ^Union:
		layout_union(t)
		return t.size
	case ^Simd:
		return int(min(uint(type_size(t.elem) * t.len), uint(max(int))))
	}
	assert(ty <= .U128)
	return TYPE_SIZES[ty]
}

type_ensure_layout :: type_size

// begin_layout tells whether the layout still needs computing, a type that
// is requested while busy contains itself by value and is laid out as empty
begin_layout :: proc(state: ^Layout_State) -> bool {
	switch state^ {
	case .Checking, .Busy:
		state^ = .Recursive
	case .Pending:
		state^ = .Busy
		return true
	case .Done, .Recursive:
	}
	return false
}

end_layout :: proc(state: ^Layout_State) {
	if state^ == .Busy do state^ = .Done
}

layout_struct :: proc(s: ^Struct) {
	// generic bases keep the field asts and only their instances get laid out
	if len(s.param_names) != 0 do return
	if !begin_layout(&s.layout) do return

	s.size = 0
	s.align = 1
	for &field in s.fields {
		align := s.packed ? 1 : type_align(field.ty)
		if s.raw_union {
			field.offset = 0
			s.size = max(s.size, type_size(field.ty))
		} else {
			field.offset = mem.align_forward_int(s.size, align)
			s.size = field.offset + type_size(field.ty)
		}
		s.align = max(s.align, align)
	}
	if s.req_align != 0 do s.align = s.req_align
	s.size = mem.align_forward_int(s.size, s.align)

	end_layout(&s.layout)
}

layout_union :: proc(u: ^Union) {
	if !begin_layout(&u.layout) do return

	max_size := 0
	max_align := 1
	for vt in u.variants {
		max_size = max(max_size, type_size(vt))
		max_align = max(max_align, type_align(vt))
	}
	tag_size := type_size(u.tag_ty)
	u.tag_offset = mem.align_forward_int(max_size, tag_size)
	u.align = max(max_align, tag_size)
	u.size = mem.align_forward_int(u.tag_offset + tag_size, u.align)

	end_layout(&u.layout)
}

// finish_layout defers the layout until the outermost type body is checked,
// a type nested in the body may contain the outer one by value and that is
// only recursive if the outer one, whose fields are still unknown, contains
// it by value too
finish_layout :: proc(
	ctx: ^Gen_Ctx,
	node: ^ast.Node,
	ty: Type,
	state: ^Layout_State,
) {
	assert(state^ == .Checking || state^ == .Recursive)
	if state^ == .Checking do state^ = .Pending
	append(&ctx.due_layouts, Due_Layout{node, ty, state})

	close_type(ctx)
}

close_type :: proc(ctx: ^Gen_Ctx) {
	ctx.open_types -= 1
	if ctx.open_types != 0 do return

	// outermost first, so the type the recursion is entered through is the
	// one that gets reported
	#reverse for pending in ctx.due_layouts {
		type_ensure_layout(pending.ty)
		if pending.state^ == .Recursive {
			error(ctx, pending.node, "recursive type, it contains itself by value")
		}
	}
	clear(&ctx.due_layouts)
}

@(rodata)
TYPE_NAMES := #partial [Type]string {
	.Void         = "void",
	.Invalid_Type = "invalid type",
	.Typeid       = "typeid",
	.Bool         = "bool",
	.Int          = "int",
	.I64          = "i64",
	.I32          = "i32",
	.I16          = "i16",
	.I8           = "i8",
	.Uint         = "uint",
	.U64          = "u64",
	.U32          = "u32",
	.U16          = "u16",
	.U8           = "u8",
	.Uintptr      = "uintptr",
	.Rawptr       = "rawptr",
	.String       = "string",
	.F32          = "f32",
	.F64          = "f64",
	.I128         = "i128",
	.U128         = "u128",
}

type_to_dt :: proc(ty: Type) -> bac.Node_Datatype {
	@(static)
	@(rodata)
	TYPE_TO_DT := #partial [Type]bac.Node_Datatype {
		.Void    = .Void,
		.Typeid  = .I64,
		.Bool    = .I8,
		.Int     = .I64,
		.I64     = .I64,
		.I32     = .I32,
		.I16     = .I16,
		.I8      = .I8,
		.Uint    = .I64,
		.U64     = .I64,
		.U32     = .I32,
		.U16     = .I16,
		.U8      = .I8,
		.Uintptr = .I64,
		.Rawptr  = .I64,
		.String  = .Void,
		.F32     = .F32,
		.F64     = .F64,
	}

	ty := strip_named(ty)
	#partial switch t in unpack_type(ty) {
	case ^Proc_Type, Pointer, Multi_Pointer:
		return .I64
	case ^Enum:
		return type_to_dt(t.backing)
	case ^Bit_Set:
		return type_to_dt(t.underlying)
	case ^Bit_Field:
		return type_to_dt(t.backing)
	case ^Struct, ^Array, ^Slice, ^Union:
		return .Void
	case ^Simd:
		return simd_dt(type_size(t.elem) * t.len)
	}

	fmt.assertf(ty <= .U128, "%v", u64(ty))
	return TYPE_TO_DT[ty]
}

// a Type doubles as a tagged pointer for the composite types, so only the
// small enum members can ever be inside one of the sets below
in_set :: proc(ty: Type, set: bit_set[Type]) -> bool {
	ty := strip_named(ty)
	return ty <= .U128 && ty in set
}

UNSIGNED_TYPES :: bit_set[Type] {
	.Uint,
	.U64,
	.U32,
	.U16,
	.U8,
	.Bool,
	.Uintptr,
	.U128,
}
SIGNED_TYPES :: bit_set[Type]{.Int, .I64, .I32, .I16, .I8, .I128}
// the 128-bit integers have no backend datatype, they live in memory as a
// pair of 64-bit halves, low half first
WIDE_TYPES :: bit_set[Type]{.I128, .U128}

is_wide :: proc(ty: Type) -> bool {
	return in_set(constant_base_type(ty), WIDE_TYPES)
}
INTEGER_TYPES :: UNSIGNED_TYPES | SIGNED_TYPES
FLOAT_TYPES :: bit_set[Type]{.F32, .F64}
NUMBER_TYPES :: INTEGER_TYPES | FLOAT_TYPES

Raw_Type :: bit_field u64 {
	tag:  int     | 16,
	data: uintptr | min(48, size_of(uintptr) * 8),
}

Multi_Pointer :: distinct ^Type
Pointer :: distinct ^Type
Builtin :: distinct Type

Void_Type :: struct {}
Invalid_Type :: struct {}
Typeid_Type :: struct {}
Intrinsic_Type :: struct {}
Module_Type :: struct {}
Bool_Type :: struct {}
Int_Type :: struct {}
I64_Type :: struct {}
I32_Type :: struct {}
I16_Type :: struct {}
I8_Type :: struct {}
Uint_Type :: struct {}
U64_Type :: struct {}
U32_Type :: struct {}
U16_Type :: struct {}
U8_Type :: struct {}
Uintptr_Type :: struct {}
Rawptr_Type :: struct {}
String_Type :: struct {}
F32_Type :: struct {}
F64_Type :: struct {}
I128_Type :: struct {}
U128_Type :: struct {}

Type_Data :: union #no_nil {
	Void_Type,
	Invalid_Type,
	Typeid_Type,
	Intrinsic_Type,
	Module_Type,
	Bool_Type,
	Int_Type,
	I64_Type,
	I32_Type,
	I16_Type,
	I8_Type,
	Uint_Type,
	U64_Type,
	U32_Type,
	U16_Type,
	U8_Type,
	Uintptr_Type,
	Rawptr_Type,
	String_Type,
	F32_Type,
	F64_Type,
	I128_Type,
	U128_Type,
	Pointer,
	Multi_Pointer,
	^Proc_Type,
	^Struct,
	^Array,
	^Slice,
	^Enum,
	^Union,
	^Simd,
	^Bit_Set,
	^Bit_Field,
	^Named,
}

Raw_Type_Data :: struct {
	data: uintptr,
	tag:  int,
}

init_type_fmt :: proc() {
	fmt.register_user_formatter(
		Type,
		proc(fi: ^fmt.Info, value: any, r: rune) -> bool {
			type_display(fi.writer, value.(Type))
			return true
		},
	)

	fmt.register_user_formatter(
		Type_Data,
		proc(fi: ^fmt.Info, value: any, r: rune) -> bool {
			type_display(fi.writer, pack_type(value.(Type_Data)))
			return true
		},
	)

	fmt.register_user_formatter(
		bac.Lattice,
		proc(fi: ^fmt.Info, value: any, r: rune) -> bool {
			value := value.(bac.Lattice)
			fmt.wprint(fi.writer, value.type)
			if value.widens != 0 {
				fmt.wprintf(fi.writer, "[%v]", value.widens)
			}
			switch value.type {
			case .Top:
			case .Int:
				if value.min == value.max {
					fmt.wprintf(fi.writer, ":%v", value.min)
				} else {
					fmt.wprintf(fi.writer, ":%v..=%v", value.min, value.max)
				}
			case .Float:
				fmt.wprint(fi.writer, ".cant_be_nan" if value.is_not_nan else "")
			case .Ctlr:
				fmt.wprint(fi.writer, ".dead" if value.dead else "")
			case .Mem:
			case .Bot:
			}
			return true
		},
	)
}

type_display :: proc(w: io.Writer, ty: Type) {
	#partial switch t in unpack_type_raw(ty) {
	case ^Named:
		io.write_string(w, t.full_name)
	case Pointer:
		io.write_rune(w, '^')
		type_display(w, (^Type)(t)^)
	case Multi_Pointer:
		fmt.wprint(w, "[^]")
		type_display(w, (^Type)(t)^)
	case ^Slice:
		fmt.wprint(w, "[]")
		type_display(w, t.elem)
	case ^Array:
		fmt.wprintf(w, "[%v]", t.len)
		type_display(w, t.elem)
	case ^Simd:
		fmt.wprintf(w, "#simd[%v]", t.len)
		type_display(w, t.elem)
	case ^Struct:
		if len(t.param_names) != 0 {
			io.write_string(w, "struct()")
			break
		}

		io.write_string(w, "struct ")
		if t.packed do io.write_string(w, "#packed ")
		if t.raw_union do io.write_string(w, "#raw_union ")
		if t.req_align != 0 do fmt.wprintf(w, "#align(%v) ", t.req_align)
		io.write_rune(w, '{')
		for field, i in t.fields {
			if i != 0 do io.write_string(w, ", ")
			fmt.wprintf(w, "%v: ", field.name)
			type_display(w, field.ty)
		}
		io.write_rune(w, '}')
	case ^Enum:
		io.write_string(w, "enum {")
		for v, i in t.variants {
			if i != 0 do io.write_string(w, ", ")
			fmt.wprintf(w, "%v = %v", v.name, v.value)
		}
		io.write_rune(w, '}')
	case ^Bit_Set:
		io.write_string(w, "bit_set[")
		if is_of(t.elem, ^Enum) {
			type_display(w, t.elem)
		} else {
			fmt.wprintf(w, "%v..=%v", t.lower, t.upper)
		}
		io.write_string(w, "; ")
		type_display(w, t.underlying)
		io.write_rune(w, ']')
	case ^Bit_Field:
		io.write_string(w, "bit_field ")
		type_display(w, t.backing)
		io.write_string(w, " {")
		for f, i in t.fields {
			if i != 0 do io.write_string(w, ", ")
			fmt.wprintf(w, "%v: ", f.name)
			type_display(w, f.ty)
			fmt.wprintf(w, " | %v", f.size)
		}
		io.write_rune(w, '}')
	case ^Union:
		io.write_string(w, "union {")
		for v, i in t.variants {
			if i != 0 do io.write_string(w, ", ")
			type_display(w, v)
		}
		io.write_rune(w, '}')
	case ^Proc_Type:
		if t == nil {
			io.write_string(w, "generic proc")
			break
		}

		io.write_string(w, "proc(")
		for a, i in t.params {
			if i != 0 do io.write_string(w, ", ")
			type_display(w, a)
		}
		io.write_rune(w, ')')

		if len(t.rets) > 0 {
			io.write_string(w, " -> ")
			for a, i in t.rets {
				if i != 0 do io.write_string(w, ", ")
				type_display(w, a)
			}
		}
	case:
		norm := Type(u16(ty))
		fmt.assertf(norm <= .U128, "%v", u64(ty))
		fmt.wprint(w, TYPE_NAMES[norm])
	}
}

pack_type :: proc(typ: Type_Data) -> Type {
	raw := transmute(Raw_Type_Data)typ
	return Type(Raw_Type{tag = raw.tag, data = raw.data})
}

// unpack_type sees through the nominal layer, which is what nearly every
// question about the shape of a type wants
unpack_type :: proc(typ: Type) -> Type_Data {
	return unpack_type_raw(strip_named(typ))
}

unpack_type_raw :: proc(typ: Type) -> Type_Data {
	raw := Raw_Type(typ)
	return transmute(Type_Data)Raw_Type_Data{data = raw.data, tag = int(raw.tag)}
}

strip_named :: proc(typ: Type) -> Type {
	typ := typ
	for {
		named, ok := unpack_type_raw(typ).(^Named)
		if !ok do return typ
		typ = named.base
	}
}

new_named :: proc(
	ctx: ^Gen_Ctx,
	prop: Ty_Propagation,
	node: ^ast.Node,
	base: Type,
) -> ^Named {
	name := "anon"
	if prop.decl != nil && prop.decl.value == node do name = prop.decl.name
	return new_clone(
		Named {
			name = name,
			full_name = unique_type_name(ctx, ctx.module, ctx.prc_id, name),
			module = ctx.module,
			file = ctx.file_id,
			parent = ctx.prc_id,
			base = base,
		},
		ctx.types.allocator,
	)
}

intern_type_slice :: proc(ctx: ^Gen_Ctx, tys: []Type) -> []Type {
	key := string(mem.slice_data_cast([]u8, tys))
	existing :=
		ctx.type_slices[key] or_else slice.clone(tys, ctx.types.allocator)
	ctx.type_slices[string(mem.slice_data_cast([]u8, existing))] = existing
	return existing
}

intern_proc_type :: proc(ctx: ^Gen_Ctx, ty: ^Proc_Type) -> ^Proc_Type {
	key := string(mem.ptr_to_bytes(ty))
	existing := ctx.proc_types[key] or_else new_clone(ty^, ctx.types.allocator)
	ctx.proc_types[string(mem.ptr_to_bytes(existing))] = existing
	return existing
}

intern_multi_pointer :: proc(ctx: ^Gen_Ctx, ty: Type) -> Type {
	existing :=
		ctx.multi_pointers[ty] or_else Multi_Pointer(
			new_clone(ty, ctx.types.allocator),
		)
	ctx.multi_pointers[ty] = existing
	return pack_type(existing)
}

intern_pointer :: proc(ctx: ^Gen_Ctx, ty: Type) -> Type {
	existing :=
		ctx.pointers[ty] or_else Pointer(new_clone(ty, ctx.types.allocator))
	ctx.pointers[ty] = existing
	return pack_type(existing)
}

intern_array :: proc(ctx: ^Gen_Ctx, elem: Type, length: int) -> Type {
	key := Array{elem, length}
	existing := ctx.arrays[key] or_else new_clone(key, ctx.types.allocator)
	ctx.arrays[key] = existing
	return pack_type(existing)
}

intern_slice :: proc(ctx: ^Gen_Ctx, elem: Type) -> Type {
	key := Slice{elem}
	existing := ctx.slices[key] or_else new_clone(key, ctx.types.allocator)
	ctx.slices[key] = existing
	return pack_type(existing)
}

intern_bit_set :: proc(ctx: ^Gen_Ctx, key: Bit_Set) -> Type {
	existing := ctx.bit_sets[key] or_else new_clone(key, ctx.types.allocator)
	ctx.bit_sets[key] = existing
	return pack_type(existing)
}

// bit_set_mask has the bits of the elements the set can hold, an enum may not
// have a variant for every value in its range
bit_set_mask :: proc(bs: ^Bit_Set) -> (mask: u64) {
	if e, ok := unpack_type(bs.elem).(^Enum); ok {
		for v in e.variants do mask |= 1 << u64(v.value - bs.lower)
		return
	}
	return ~u64(0) >> u64(63 - (bs.upper - bs.lower))
}

bit_field_mask :: proc(f: Bit_Field_Member) -> u64 {
	return ~u64(0) >> u64(64 - f.size)
}

bit_field_signed :: proc(f: Bit_Field_Member) -> bool {
	return in_set(constant_base_type(f.ty), SIGNED_TYPES)
}

bit_field_extract :: proc(f: Bit_Field_Member, packed: u64) -> (value: Lit) {
	bits := packed >> u64(f.offset) & bit_field_mask(f)
	value.uint = u128(bits)
	if bit_field_signed(f) {
		shift := u64(64 - f.size)
		value.int = i128(i64(bits << shift) >> shift)
	} else if strip_named(f.ty) == .Bool {
		value.uint = u128(bits != 0)
	}
	return
}

// bit_field_fits checks a constant against the range the field can hold, odin
// rejects the constants that would get truncated
bit_field_fits :: proc(
	ctx: ^Gen_Ctx,
	node: ^ast.Node,
	f: Bit_Field_Member,
	value: ^Check_Meta,
) -> bool {
	if !value.known do return true

	fits: bool
	if bit_field_signed(f) {
		shift := u64(64 - f.size)
		fits = (i64(value.int) << shift) >> shift == i64(value.int)
	} else {
		fits = u64(value.uint) & ~bit_field_mask(f) == 0
	}
	if !fits {
		error(
			ctx,
			node,
			"%v does not fit into the %v bits of the bit_field field %q",
			bit_field_signed(f) ? i64(value.int) : i64(value.uint),
			f.size,
			f.name,
		)
	}
	return fits
}

intern_simd :: proc(ctx: ^Gen_Ctx, elem: Type, length: int) -> Type {
	fmt.assertf(math.is_power_of_two(length), "%v", length)
	key := Simd{elem, length}
	existing := ctx.simds[key] or_else new_clone(key, ctx.types.allocator)
	ctx.simds[key] = existing
	return pack_type(existing)
}

simd_dt :: proc(size: int) -> bac.Node_Datatype {
	fmt.assertf(math.is_power_of_two(size), "%v", size)
	fmt.assertf(16 <= size, "%v", size)
	assert(size <= 64)
	return bac.Node_Datatype(
		int(bac.Node_Datatype.V128) +
		intrinsics.count_trailing_zeros(size) -
		intrinsics.count_trailing_zeros(16),
	)
}

int_type_for_size :: proc(size: int, signed := false) -> Type {
	assert(math.is_power_of_two(size))
	assert(size <= 8)
	return Type(
		int(signed ? Type.I8 : Type.U8) + intrinsics.count_trailing_zeros(size),
	)
}

instantiate_struct :: proc(
	ctx: ^Gen_Ctx,
	node: ^ast.Node,
	generic: ^Named,
	uargs: []Type,
) -> Type {
	context.allocator, _ = arna.scrath()

	base := unpack_type_raw(generic.base).(^Struct)
	assert(len(base.param_names) != 0)

	args := intern_type_slice(ctx, uargs)
	key := Struct_Inst_Key{generic, string(mem.slice_data_cast([]u8, args))}
	if existing, ok := ctx.struct_insts[key]; ok {
		return pack_type(existing)
	}

	structa := new_clone(
		Struct {
			custom_layout = base.custom_layout,
			raw_union = base.raw_union,
			packed = base.packed,
			params = args,
			fields = make([]Struct_Field, len(base.fields), ctx.types.allocator),
		},
		ctx.types.allocator,
	)

	name: strings.Builder
	name.buf.allocator = ctx.types.allocator
	// the generic's own `#n` keeps instances of same-named generics apart
	full := generic.full_name
	fmt.sbprintf(&name, "%v(", full[strings.last_index_byte(full, '.') + 1:])
	for arg, i in args {
		if i != 0 do strings.write_string(&name, ", ")
		fmt.sbprintf(&name, "%v", arg)
	}
	strings.write_byte(&name, ')')

	named := new_clone(
		Named {
			name = string(name.buf[:]),
			full_name = unique_type_name(
				ctx,
				generic.module,
				generic.parent,
				string(name.buf[:]),
			),
			module = generic.module,
			file = generic.file,
			parent = generic.parent,
			base = pack_type(structa),
		},
		ctx.types.allocator,
	)
	ctx.struct_insts[key] = named

	prev_module, prev_file_id, prev_prc_id := ctx.module, ctx.file_id, ctx.prc_id
	prev_scope, prev_polys := ctx.scope, ctx.poly_types
	defer {
		ctx.module, ctx.file_id, ctx.prc_id =
			prev_module, prev_file_id, prev_prc_id
		ctx.file = &ctx.files[prev_file_id]
		ctx.scope, ctx.poly_types = prev_scope, prev_polys
	}

	// the fields belong to the declaration, the caller's locals and
	// polymorphic parameters must not leak into them
	ctx.module, ctx.file_id, ctx.prc_id =
		generic.module, generic.file, generic.parent
	ctx.file = &ctx.files[generic.file]
	if prev_prc_id != generic.parent {
		ctx.scope = make([dynamic]Variable, prev_scope.allocator)
	}
	ctx.poly_types = make(#soa[dynamic]Poly_Entry, ctx.types.allocator)
	for entry in ctx.procs[generic.parent].polys {
		append(&ctx.poly_types, entry)
	}
	for param, i in base.param_names {
		append(
			&ctx.poly_types,
			Poly_Entry {
				name = param,
				meta = {type = .Typeid, known = true, typeida = args[i]},
			},
		)
	}

	resolve_struct_fields(
		ctx,
		node,
		pack_type(named),
		structa,
		base.fields,
		ast.clone(base.align_ast),
	)

	return pack_type(named)
}

resolve_struct_fields :: proc(
	ctx: ^Gen_Ctx,
	node: ^ast.Node,
	ty: Type,
	structa: ^Struct,
	asts: []Struct_Field,
	align_ast: ^ast.Expr,
) {
	ctx.open_types += 1

	if align_ast != nil {
		res := typecheck_eval(ctx, {inferred_ty = .Int}, align_ast)
		if strip_named(res.type) != .Int {
			error(ctx, align_ast, "#align must be an integer, found %v", res.type)
		} else if !math.is_power_of_two(int(res.lit.int)) {
			error(
				ctx,
				align_ast,
				"#align must be a power of two, found %v",
				res.lit.int,
			)
		} else {
			structa.req_align = int(res.lit.int)
		}
	}

	last_field := Type.Void
	for &field, i in structa.fields {
		field = asts[i]
		if field.ty_ast == nil {
			field.ty = last_field
		} else {
			field.ty = emit_type(ctx, ast.clone(field.ty_ast))
		}
		last_field = field.ty
	}

	finish_layout(ctx, node, ty, &structa.layout)
}

field_tag :: proc(ctx: ^Gen_Ctx, node: ^ast.Node, text: string) -> string {
	if text == "" do return ""
	tag, _, err := strconv.unquote_string(text, ctx.types.allocator)
	if err != nil do error(ctx, node, "invalid field tag %v", text)
	return tag
}

tmeta :: proc(ctx: ^Gen_Ctx, ty: Type) -> ^Check_Meta {
	return new_clone(Check_Meta{type = ty}, ctx.types.allocator)
}

lcmeta :: proc(ctx: ^Gen_Ctx, ty: Type, dest: Global_Dest) -> ^Check_Meta {
	return new_clone(
		Check_Meta{type = ty, known = true, lvalue = true, lit = {dest = dest}},
		ctx.types.allocator,
	)
}

tcmeta :: proc(
	ctx: ^Gen_Ctx,
	ty: Type,
	value: Lit,
	global := false,
) -> ^Check_Meta {
	value := value
	if strip_named(ty) == .F32 do value.float = f64(f32(value.float))
	return new_clone(
		Check_Meta{type = ty, known = true, lit = value},
		ctx.types.allocator,
	)
}

tpmeta :: proc(ctx: ^Gen_Ctx, ty: Type) -> ^Check_Meta {
	return new_clone(
		Check_Meta{type = .Typeid, known = true, typeida = ty},
		ctx.types.allocator,
	)
}

proc_meta :: proc(ctx: ^Gen_Ctx, pid: Proc_ID) -> ^Check_Meta {
	m := new(Check_Meta, ctx.types.allocator)
	m.type = pack_type(ctx.procs[pid].sig)
	m.known = true
	m.lit.procid = pid
	return m
}

module_meta :: proc(ctx: ^Gen_Ctx, mid: Module_ID) -> ^Check_Meta {
	m := new(Check_Meta, ctx.types.allocator)
	m.type = .Module
	m.lit.module = mid
	return m
}

intrinsic_meta :: proc(ctx: ^Gen_Ctx, intr: Intrinsic) -> ^Check_Meta {
	m := new(Check_Meta, ctx.types.allocator)
	m.type = .Intrinsic
	m.lit.intrinsic = intr
	return m
}

hash_name :: proc(name: string) -> u8 {
	return max(u8(hash.fnv32a(transmute([]u8)name)), 1)
}

// unique_type_name makes `module.proc.name` unique by suffixing `#n`, since
// polymorphic instances share the segment of their proc and sibling scopes can
// reuse a name
unique_type_name :: proc(
	ctx: ^Gen_Ctx,
	mid: Module_ID,
	parent: Proc_ID,
	name: string,
) -> string {
	context.allocator, _ = arna.scrath()

	segments: [dynamic]string
	append(&segments, name)
	for p := parent; p != 0; p = ctx.procs[p].parent {
		fmt.assertf(ctx.procs[p].module == mid, "%v %v", ctx.procs[p].module, mid)
		append(&segments, ctx.procs[p].segment)
	}
	append(&segments, ctx.modules[mid].name)
	slice.reverse(segments[:])

	full := strings.join(segments[:], ".", ctx.types.allocator)
	count := ctx.name_counts[full] + 1
	ctx.name_counts[full] = count
	if count == 1 do return full
	return fmt.aprintf("%v#%v", full, count, allocator = ctx.types.allocator)
}

find_module_decl :: proc(
	ctx: ^Gen_Ctx,
	mod: Module_ID,
	name: string,
) -> (
	sdecl: ^Decl,
	ok: bool,
) {
	needle := hash_name(name)

	module := &ctx.modules[mod]
	for iter := bac.simd_iter_from(module.decl_idx.hash[:len(module.decl_idx)], needle); idx in bac.simd_iter_next(&iter) {
		decl := &module.decl_idx.id[idx]
		if decl.name != name do continue
		if !decl_enabled(ctx, mod, decl) do continue
		typecheck_decl(ctx, mod, decl)
		return decl, true
	}

	return
}

integrate_inferrence :: proc(
	ctx: ^Gen_Ctx,
	mod: Module_ID,
	decl: ^Decl,
	inferred: Type,
) -> ^Check_Meta {
	meta := get_node_meta(decl.value)
	if meta == &INVALID do return error(ctx, decl.value, "Accessing invalid global")

	for open, i in ctx.open_distincts {
		if meta.type != .Typeid || meta.typeida != pack_type(open.named) do continue
		// each distinct opened later adds one level, anything above that is
		// a struct or union body, which may refer back through a pointer
		if ctx.open_types == open.level + len(ctx.open_distincts) - 1 - i {
			return error(
				ctx,
				decl.value,
				"illegal declaration cycle of %v",
				open.named.full_name,
			)
		}
	}

	if decl.is_mutable {
		if ctx.eval_depth > 0 && decl.global_idx != 0 {
			return lcmeta(ctx, decl.resolved_ty, {decl.global_idx, 0})
		}

		return tmeta(ctx, decl.resolved_ty)
	}

	if inferred == .Void || meta.type == inferred || !meta.untyped do return meta
	if strip_named(inferred) == strip_named(meta.type) {
		res := new_clone(meta^, ctx.types.allocator)
		res.type = inferred
		return res
	}
	if !in_set(inferred, NUMBER_TYPES) || !in_set(meta.type, NUMBER_TYPES) {
		return meta
	}

	return typecheck_conversion(ctx, decl.value, inferred, meta)
}

typecheck_decl :: proc(
	ctx: ^Gen_Ctx,
	mid: Module_ID,
	decl: ^Decl,
) -> ^Check_Meta {
	if len(decl.value.end.file) == 0 && decl.value != &nil_node {
		// the value node caches the result, so it must not be shared with a
		// decl from a different context
		fmt.assertf(decl.evaluated, "%v", decl)
		fmt.assertf(get_node_meta(decl.value) != nil, "%v", decl)
		return get_node_meta(decl.value)
	}

	fmt.assertf(!decl.evaluated, "%v", decl)
	decl.evaluated = true

	prev_module := ctx.module
	prev_file_id := ctx.file_id
	prev_prc_id := ctx.prc_id

	defer {
		ctx.module = prev_module
		ctx.file_id = prev_file_id
		ctx.file = &ctx.files[prev_file_id]
		ctx.prc_id = prev_prc_id
	}

	ctx.module = Module_ID(mid)
	ctx.prc_id = decl.parent

	ctx.file_id = decl.file
	ctx.file = &ctx.files[ctx.file_id]

	if decl.value == &nil_node {
		decl.value = new_clone(nil_node, ctx.types.allocator)
	}
	set_node_data(decl.value, &INVALID)

	context.allocator, _ = arna.scrath()

	dty := ast.clone(decl.ty)
	decl.resolved_ty = emit_type(ctx, dty)
	if decl.is_mutable && decl.resolved_ty == .Void {
		if comp, ok := decl.value.derived.(^ast.Comp_Lit); ok {
			decl.resolved_ty = emit_type(ctx, comp.type)
		}
	}

	prop := Ty_Propagation {
		inferred_ty = decl.resolved_ty,
		decl        = decl,
	}
	if decl.is_mutable &&
	   decl.resolved_ty != .Void &&
	   decl.resolved_ty != .Invalid_Type {
		// Cyclic address references need storage before the initializer is evaluated.
		decl.global_idx = alloc_global(ctx, decl.resolved_ty, decl.value)
		if decl.global_idx == 0 do return &INVALID
		ctx.globals[decl.global_idx].thread_local = decl.thread_local

		prop.dest.dest = {decl.global_idx, 0}
		set_node_data(decl.value, lcmeta(ctx, decl.resolved_ty, prop.dest.dest))
	}

	vl := typecheck_eval(ctx, prop, decl.value)
	if decl.resolved_ty == .Void do decl.resolved_ty = vl.type

	assert(get_node_meta(decl.value) != nil)
	if get_node_meta(decl.value) == &VOID {
		set_node_data(decl.value, &INVALID)
		return error(ctx, decl.value, "the call returns no value")
	}

	vl = expect(ctx, decl.value, vl, decl.resolved_ty)
	if !decl.is_mutable && decl.ty != nil && vl.untyped {
		vl = new_clone(vl^, ctx.types.allocator)
		vl.untyped = false
		set_node_data(decl.value, vl)
	}
	if !decl.is_mutable || vl.type == .Invalid_Type do return vl

	if decl.global_idx == 0 {
		decl.global_idx = alloc_global(ctx, decl.resolved_ty, decl.value)
		if decl.global_idx == 0 do return &INVALID
		ctx.globals[decl.global_idx].thread_local = decl.thread_local
	}

	ctx.eval_depth += 1
	defer ctx.eval_depth -= 1

	prop.dest.dest = {decl.global_idx, 0}
	init := gi_init(ctx, prop, vl.type)
	gi_ensure_stored(ctx, init, vl)
	return vl
}

module_add_decls :: proc(ctx: ^Gen_Ctx, mid: Module_ID, decls: []Decl) {
	mod := &ctx.modules[mid]

	bac.grow_search_space(
		&mod.decl_idx,
		mem.align_forward_int(len(decls), align_of(bac.Intern_Vec)),
		ctx.types.allocator,
	)

	for dcl, i in decls {
		mod.decl_idx[i] = {hash_name(dcl.name), dcl}
	}
}

nil_node: ast.Bad_Expr = {}

collect_decls :: proc(f: ast.File, decls: ^[dynamic]Decl, file_id: File_ID) {
	collect_stmt_decls(f, decls, file_id, f.decls[:])
}

collect_stmt_decls :: proc(
	f: ast.File,
	decls: ^[dynamic]Decl,
	file_id: File_ID,
	stmts: []^ast.Stmt,
	condition: ^Decl_Condition = nil,
) {
	// TODO: put this into the global init once this ICE is fixed
	nil_node.derived = &nil_node
	nil_node.derived_expr = &nil_node

	for stmt in stmts {
		if branch, ok := stmt.derived.(^ast.When_Stmt); ok {
			for body, i in ([2]^ast.Stmt{branch.body, branch.else_stmt}) {
				if body == nil do continue
				gate := new_clone(
					Decl_Condition{condition, branch.cond, i == 0},
					decls.allocator,
				)
				if block, ok := body.derived.(^ast.Block_Stmt); ok {
					collect_stmt_decls(f, decls, file_id, block.stmts, gate)
				} else {
					collect_stmt_decls(f, decls, file_id, {body}, gate)
				}
			}
			continue
		}
		if decl, ok := stmt.derived_stmt.(^ast.Value_Decl); ok {
			for name, i in decl.names {
				vl := &nil_node.node
				if i < len(decl.values) do vl = decl.values[i]

				append(
					decls,
					Decl {
						name = src_of(f, name),
						ty = decl.type,
						value = vl,
						file = file_id,
						is_mutable = decl.is_mutable,
						thread_local = has_attribute(decl, "thread_local"),
						condition = condition,
					},
				)
			}
		}

		if block, ok := stmt.derived_stmt.(^ast.Foreign_Block_Decl); ok {
			body := block.body.derived.(^ast.Block_Stmt) or_continue
			for vl in body.stmts {
				decl := vl.derived.(^ast.Value_Decl) or_continue
				if len(decl.values) == 0 do continue
				cln: ^ast.Expr
				append(
					decls,
					Decl {
						name = src_of(f, decl.names[0]),
						ty = cln,
						value = decl.values[0],
						file = file_id,
						condition = condition,
					},
				)
			}
		}
	}
}

has_polys :: proc(ctx: ^Gen_Ctx, root: ^ast.Expr) -> (found: bool) {
	context.user_ptr = &found
	ast.inspect(root, proc(n: ^ast.Node) -> bool {
			if n == nil do return false
			found := (^bool)(context.user_ptr)
			_, ok := n.derived.(^ast.Poly_Type)
			found^ |= ok
			return !found^
		})
	return
}

extract_polys :: proc(
	ctx: ^Gen_Ctx,
	slots: ^#soa[dynamic]Poly_Entry,
	croot: Check_Meta,
	proot: ^ast.Expr,
) -> bool {
	if proot == nil do return true

	#partial switch d in proot.derived {
	case ^ast.Pointer_Type:
		if croot.type != .Typeid do return false
		ptr := unpack_type(croot.typeida).(Pointer) or_return
		return extract_polys(ctx, slots, {type = .Typeid, typeida = ptr^}, d.elem)
	case ^ast.Multi_Pointer_Type:
		if croot.type != .Typeid do return false
		ptr := unpack_type(croot.typeida).(Multi_Pointer) or_return
		return extract_polys(ctx, slots, {type = .Typeid, typeida = ptr^}, d.elem)
	case ^ast.Call_Expr:
		if croot.type != .Typeid do return false
		stru := unpack_type(croot.typeida).(^Struct) or_return
		if len(stru.params) != len(d.args) do return false
		for arg, i in stru.params {
			extract_polys(
				ctx,
				slots,
				{type = .Typeid, typeida = arg},
				d.args[i],
			) or_return
		}
	case ^ast.Array_Type:
		if croot.type != .Typeid do return false
		if d.len == nil {
			slc := unpack_type(croot.typeida).(^Slice) or_return
			return extract_polys(
				ctx,
				slots,
				{type = .Typeid, typeida = slc.elem},
				d.elem,
			)
		}

		if d.tag != nil {
			if tag, is_tag := d.tag.derived.(^ast.Basic_Directive);
			   is_tag && tag.name == "simd" {
				simd := unpack_type(croot.typeida).(^Simd) or_return
				return(
					extract_polys(
						ctx,
						slots,
						{type = .Int, int = i128(simd.len)},
						d.len,
					) &&
					extract_polys(
						ctx,
						slots,
						{type = .Typeid, typeida = simd.elem},
						d.elem,
					) \
				)
			}
		}
	case ^ast.Poly_Type:
		croot := croot
		croot.known = true
		append(slots, Poly_Entry{d.type.name, croot})
		if d.specialization != nil {
			extract_polys(ctx, slots, croot, d.specialization)
		}
	case:
	}

	return true
}

emit_type :: proc(ctx: ^Gen_Ctx, expr: ^ast.Node) -> (ret: Type) {
	ctx.type_depth += 1
	defer ctx.type_depth -= 1
	res := typecheck(ctx, {inferred_ty = .Typeid}, expr)

	if res.type == .Void do return .Void
	if res.type != .Typeid {
		error(ctx, expr, "expected a type, found a value of type %v", res.type)
		return .Invalid_Type
	}
	return res.lit.typeida
}

Proc :: struct {
	name:        string,
	// the `::` name, `name` gets mangled for polymorphic instances
	segment:     string,
	// enclosing proc, 0 at package level
	parent:      Proc_ID,
	polys:       #soa[]Poly_Entry,
	param_types: []bac.Param_Spec,
	using sig:   ^Proc_Type,
	lit:         ^ast.Proc_Lit,
	module:      Module_ID,
	file:        ^ast.File,
	file_id:     File_ID,
	hidden:      bool,
	stencil:     bac.Stencil,
	out:         bac.Codegen_Output,
}

// A module level (global) mutable variable. The backing data lives in
// ctx.globals; `idx` is assigned lazily at emit time (see emit_module_globals)
// because ctx.globals is cleared between typechecking and codegen.
Global_Var :: struct {
	name:   string,
	module: Module_ID,
	type:   Type,
	idx:    u32,
	init:   ^ast.Expr,
}

Param :: struct {
	name: string,
	type: Type,
}

Ret_ABI :: struct {
	extras:      []Type,
	srets_start: int,
	reg_rets:    []Type,
}

ret_abi :: proc(rets: []Type) -> (rabi: Ret_ABI) {
	if len(rets) == 0 do return
	last := rets[len(rets) - 1]
	is_sret := int(type_size(last) > 16)
	rabi.extras = rets[:len(rets) - 1 + is_sret]
	rabi.srets_start = len(rabi.extras) - is_sret
	rabi.reg_rets = rets[len(rabi.extras):]

	return
}

ret_is_by_pointer :: proc(abi: Ret_ABI, idx: int) -> bool {
	return idx < len(abi.extras) || abi.srets_start < len(abi.extras)
}

call_sig :: proc(ctx: ^Gen_Ctx, node: ^ast.Node) -> (v: ^Proc_Type, ok: bool) {
	call := node.derived.(^ast.Call_Expr) or_return
	ty := get_node_type(call.expr)

	if ty == .Intrinsic {
		intr := get_node_meta(call.expr).lit.intrinsic
		if ATOMIC_INTRINSICS[intr].kind != .Cas do return
		rets := intern_type_slice(ctx, {get_node_type(call), .Bool})
		return intern_proc_type(ctx, &Proc_Type{rets = rets}), true
	}

	prc := unpack_type(ty).(^Proc_Type) or_return
	if prc == nil do return
	return prc, true
}

expect_integer :: proc(
	ctx: ^Gen_Ctx,
	node: ^ast.Node,
	allow_wide := false,
) -> ^Check_Meta {
	got := typecheck(ctx, {inferred_ty = .Int}, node)
	if node == nil || got.type == .Invalid_Type do return got
	if is_wide(got.type) && !allow_wide {
		return error(ctx, node, "TODO: %v as an index", got.type)
	}
	if in_set(got.type, INTEGER_TYPES) do return got
	return error(ctx, node, "expected an integer, found %v", got.type)
}

expect_boolean :: proc(
	ctx: ^Gen_Ctx,
	node: ^ast.Node,
	inferred := Type.Bool,
) -> ^Check_Meta {
	got := typecheck(ctx, {inferred_ty = inferred}, node)
	if got.type == .Invalid_Type || strip_named(got.type) == .Bool do return got
	return error(ctx, node, "expected bool, found %v", got.type)
}

expect_args :: proc(
	ctx: ^Gen_Ctx,
	node: ^ast.Node,
	args: []^ast.Expr,
	count: int,
	ty: ^^Check_Meta,
) -> (
	res: []^ast.Expr,
	ok: bool,
) {
	if len(args) != count {
		ty^ = error(ctx, node, "expected %v arguments, found %v", count, len(args))
		return nil, false
	}
	return args, true
}

destructured_sig :: proc(
	ctx: ^Gen_Ctx,
	node: ^ast.Node,
	count: int,
) -> (
	sig: ^Proc_Type,
	err: ^Check_Meta,
) {
	ok: bool
	if sig, ok = call_sig(ctx, node); !ok {
		return nil, error(ctx, node, "expected a call returning %v values", count)
	}
	if len(sig.rets) != count {
		return nil, error(
			ctx,
			node,
			"expected %v values, the call returns %v",
			count,
			len(sig.rets),
		)
	}
	return
}

Varuable_Idx :: union #no_nil {
	int,
	Node_ID,
	Lit,
	^Decl,
}

Variable :: struct {
	name:  string,
	idx:   Varuable_Idx,
	type:  Type,
	ident: ^ast.Expr,
	flags: Var_Flags,
}

Module_ID :: distinct int

Intrinsic :: enum int {
	syscall,
	trap,
	simd_lanes_eq,
	simd_extract_lsbs,
	simd_extract_msbs,
	simd_reduce_add_bisect,
	count_trailing_zeros,
	count_ones,
	fixed_point_mul,
	volatile_load,
	volatile_store,
	atomic_thread_fence,
	atomic_signal_fence,
	atomic_load,
	atomic_load_explicit,
	atomic_store,
	atomic_store_explicit,
	atomic_exchange,
	atomic_exchange_explicit,
	atomic_add,
	atomic_add_explicit,
	atomic_sub,
	atomic_sub_explicit,
	atomic_and,
	atomic_and_explicit,
	atomic_nand,
	atomic_nand_explicit,
	atomic_or,
	atomic_or_explicit,
	atomic_xor,
	atomic_xor_explicit,
	atomic_compare_exchange_strong,
	atomic_compare_exchange_strong_explicit,
	atomic_compare_exchange_weak,
	atomic_compare_exchange_weak_explicit,
}

Atomic_Kind :: enum u8 {
	Fence,
	Load,
	Store,
	Rmw,
	Cas,
}

Atomic_Intrinsic :: struct {
	kind:     Atomic_Kind,
	op:       bac.Atomic_Op,
	// the leading pointer and values, the memory orders follow
	operands: int,
	orders:   int,
}

@(rodata)
ATOMIC_INTRINSICS := #partial [Intrinsic]Atomic_Intrinsic {
	.atomic_thread_fence                     = {.Fence, {}, 0, 1},
	.atomic_signal_fence                     = {.Fence, {}, 0, 1},
	.atomic_load                             = {.Load, {}, 1, 0},
	.atomic_load_explicit                    = {.Load, {}, 1, 1},
	.atomic_store                            = {.Store, {}, 2, 0},
	.atomic_store_explicit                   = {.Store, {}, 2, 1},
	.atomic_exchange                         = {.Rmw, .Exchange, 2, 0},
	.atomic_exchange_explicit                = {.Rmw, .Exchange, 2, 1},
	.atomic_add                              = {.Rmw, .Add, 2, 0},
	.atomic_add_explicit                     = {.Rmw, .Add, 2, 1},
	.atomic_sub                              = {.Rmw, .Sub, 2, 0},
	.atomic_sub_explicit                     = {.Rmw, .Sub, 2, 1},
	.atomic_and                              = {.Rmw, .And, 2, 0},
	.atomic_and_explicit                     = {.Rmw, .And, 2, 1},
	.atomic_nand                             = {.Rmw, .Nand, 2, 0},
	.atomic_nand_explicit                    = {.Rmw, .Nand, 2, 1},
	.atomic_or                               = {.Rmw, .Or, 2, 0},
	.atomic_or_explicit                      = {.Rmw, .Or, 2, 1},
	.atomic_xor                              = {.Rmw, .Xor, 2, 0},
	.atomic_xor_explicit                     = {.Rmw, .Xor, 2, 1},
	.atomic_compare_exchange_strong          = {.Cas, {}, 3, 0},
	.atomic_compare_exchange_strong_explicit = {.Cas, {}, 3, 2},
	.atomic_compare_exchange_weak            = {.Cas, {}, 3, 0},
	.atomic_compare_exchange_weak_explicit   = {.Cas, {}, 3, 2},
}

// the intrinsics.Atomic_Memory_Order, the variants match bac.Memory_Order
atomic_order_type :: proc(ctx: ^Gen_Ctx) -> Type {
	if ctx.atomic_order != .Void do return ctx.atomic_order

	VARIANTS :: [?]Enum_Variant {
		{"Relaxed", 0},
		{"Consume", 1},
		{"Acquire", 2},
		{"Release", 3},
		{"Acq_Rel", 4},
		{"Seq_Cst", 5},
	}
	#assert(len(VARIANTS) == len(bac.Memory_Order))

	variants := VARIANTS
	e := new_clone(
		Enum {
			backing = .Int,
			variants = slice.clone(variants[:], ctx.types.allocator),
		},
		ctx.types.allocator,
	)
	named := new_clone(
		Named {
			name = "Atomic_Memory_Order",
			full_name = "intrinsics.Atomic_Memory_Order",
			module = MODULE_INTRINSICS,
			base = pack_type(e),
		},
		ctx.types.allocator,
	)
	ctx.atomic_order = pack_type(named)
	return ctx.atomic_order
}

// the libgcc helpers the 128-bit integers lower to, each is declared as a
// foreign procedure on its first use, the order is what the pickers index
Libcall :: enum {
	udivti3,
	divti3,
	umodti3,
	modti3,
	floattidf,
	floatuntidf,
	floattisf,
	floatuntisf,
	fixdfti,
	fixunsdfti,
	fixsfti,
	fixunssfti,
}

Builtin_Proc :: enum int {
	nil,
	len,
	raw_data,
	size_of,
	align_of,
	card,
}

get_builtin_proc :: proc(node: ^ast.Node) -> Builtin_Proc {
	#partial switch d in node.derived {
	case ^ast.Ident:
		return reflect.enum_from_name(Builtin_Proc, d.name) or_else {}
	}
	return {}
}

Decl :: struct {
	name:         string,
	ty:           ^ast.Expr,
	value:        ^ast.Expr,
	resolved_ty:  Type,
	file:         File_ID,
	is_mutable:   bool,
	thread_local: bool,
	global_idx:   u32,
	condition:    ^Decl_Condition,
	// proc whose body declares this, 0 at package level
	parent:       Proc_ID,
	evaluated:    bool,
}

Module :: struct {
	name:       string,
	dir:        string,
	decl_idx:   #soa[]bac.SS_Entry(Decl),
	file_start: int,
	file_count: int,
	// range into ctx.procs occupied by this module's procedures
	proc_start: int,
	proc_count: int,
	// local import name -> module index
	imports:    map[string]Module_ID,
}

Global_Ctx :: struct {
	root:         string,
	entry_module: Module_ID,
	entry_point:  string,
	configs:      map[string]string,
	collections:  map[string]string,
	modules:      [dynamic]Module,
	// every loaded file, indexable by File_ID
	files:        [dynamic]ast.File,
}

Proc_Type_Key :: string
Type_Slice_Key :: string

Struct_Inst_Key :: struct {
	generic: ^Named,
	args:    string,
}

Proc_Inst_Key :: struct {
	base:  Proc_ID,
	polys: string,
}

Param_Type_Key :: struct {
	prc:   Proc_ID,
	index: int,
	polys: string,
}

Types :: struct {
	target:         Target,
	check:          bool,
	mems:           Mems,
	allocator:      runtime.Allocator,
	procs:          [dynamic]Proc,
	scope:          [dynamic]Variable,
	proc_insts:     map[Proc_Inst_Key]Proc_ID,
	param_types:    map[Param_Type_Key]Type,
	pointers:       map[Type]Pointer,
	multi_pointers: map[Type]Multi_Pointer,
	struct_insts:   map[Struct_Inst_Key]^Named,
	arrays:         map[Array]^Array,
	simds:          map[Simd]^Simd,
	bit_sets:       map[Bit_Set]^Bit_Set,
	slices:         map[Slice]^Slice,
	proc_types:     map[Proc_Type_Key]^Proc_Type,
	type_slices:    map[Type_Slice_Key][]Type,
	globals:        [dynamic]Global_Data,
	global_vars:    [dynamic]Global_Var,
	name_counts:    map[string]int,
	due_layouts:    [dynamic]Due_Layout,
	// type bodies currently being checked, layouts wait until this drops to 0
	open_types:     int,
	open_distincts: [dynamic]Open_Distinct,
	owns_scratch:   bool,
	libcalls:       [Libcall]Proc_ID,
	atomic_order:   Type,
}

types_init :: proc(types: ^Types) {
	buf: [dynamic; 16]^arna.Allocator
	if arna.scratch == {} {
		arna.scratch[0].reserved = 4096 * 1024
		arna.scratch[1].reserved = 4096 * 1024
		append(&buf, &arna.scratch[0], &arna.scratch[1])
		types.owns_scratch = true
	}
	for &arena in mem.slice_data_cast([]arna.Allocator, mem.ptr_to_bytes(&types.mems)) {
		append(&buf, &arena)
	}

	_ = arna.bulk_init(..buf[:])

	types_bind_allocators(types)
}

types_reset :: proc(types: ^Types) {
	for &arena in mem.slice_data_cast([]arna.Allocator, mem.ptr_to_bytes(&types.mems)) {
		arna.reset(&arena, false)
	}

	types^ = {
		mems = types.mems,
	}
	types_bind_allocators(types)
}

types_bind_allocators :: proc(types: ^Types) {
	types.allocator = arna.allocator(&types.mems.type)

	for field in reflect.struct_fields_zipped(Types) {
		vl := reflect.struct_field_value(types^, field)

		#partial switch t in type_info_of(vl.id).variant {
		case ^runtime.Type_Info_Dynamic_Array:
			(^runtime.Raw_Dynamic_Array)(vl.data).allocator = types.allocator
		case ^runtime.Type_Info_Map:
			(^runtime.Raw_Map)(vl.data).allocator = types.allocator
		}
	}
}

types_deinit :: proc(types: ^Types) {
	buf: [dynamic; 16]^arna.Allocator
	if types.owns_scratch {
		append(&buf, &arna.scratch[0], &arna.scratch[1])
		types.owns_scratch = false
	}
	for &arena in mem.slice_data_cast([]arna.Allocator, mem.ptr_to_bytes(&types.mems)) {
		append(&buf, &arena)
	}

	arna.bulk_destroy(..buf[:])
}

Global_Data :: struct {
	bytes:        []u8,
	align:        int,
	relocs:       [dynamic]Global_Reloc,
	thread_local: bool,
}

Global_Reloc :: struct {
	in_offset: u32,
	to:        u32,
	to_offset: u32,
}

Array :: struct {
	elem: Type,
	len:  int,
}

Slice :: struct {
	elem: Type,
}

Simd :: struct {
	elem: Type,
	len:  int,
}

File_ID :: distinct u32

Struct :: struct {
	param_names:   []string,
	params:        []Type,
	fields:        []Struct_Field,
	size:          int,
	align:         int,
	layout:        Layout_State,
	custom_layout: bool,
	raw_union:     bool,
	packed:        bool,
	req_align:     int,
	// generic instances evaluate it again, it can depend on the parameters
	align_ast:     ^ast.Expr,
}

Layout_State :: enum u8 {
	// a request in this or the `Busy` state means the type contains itself by
	// value
	Checking,
	Pending,
	Busy,
	Done,
	Recursive,
}

Due_Layout :: struct {
	node:  ^ast.Node,
	ty:    Type,
	state: ^Layout_State,
}

Named :: struct {
	// the `::` name, or `anon` for a literal that is not the direct value of
	// a declaration
	name:      string,
	// `module.proc.name` made unique, this is what diagnostics print
	full_name: string,
	module:    Module_ID,
	file:      File_ID,
	// proc whose body declares this, 0 at package level
	parent:    Proc_ID,
	// exactly as written, never normalized, so the chains of `distinct` stay
	// visible to type info
	base:      Type,
}

Open_Distinct :: struct {
	named: ^Named,
	// `open_types` right after the distinct opened
	level: int,
}

Struct_Field :: struct {
	name:    string,
	using _: struct #raw_union {
		ty:     Type,
		ty_ast: ^ast.Expr,
	},
	offset:  int,
	// interpreted like the string literal it is written as
	tag:     string,
}

Enum :: struct {
	backing:  Type,
	variants: []Enum_Variant,
}

Enum_Variant :: struct {
	name:  string,
	value: i64,
}

Bit_Set :: struct {
	elem:       Type,
	underlying: Type,
	lower:      i64,
	upper:      i64,
}

Bit_Field :: struct {
	backing: Type,
	fields:  []Bit_Field_Member,
}

// offset and size are in bits, the fields are packed from the lowest bit in
// the declaration order
Bit_Field_Member :: struct {
	name:   string,
	ty:     Type,
	offset: int,
	size:   int,
	tag:    string,
}

Proc_Type :: struct {
	params: []Type,
	rets:   []Type,
}

Union :: struct {
	variants:   []Type,
	tag_ty:     Type,
	tag_offset: int,
	size:       int,
	align:      int,
	layout:     Layout_State,
}

union_variant_index :: proc(u: ^Union, ty: Type) -> (int, bool) {
	return slice.linear_search(u.variants, ty)
}

@(rodata)
VOID := Check_Meta {
	type = .Void,
}

@(rodata)
INVALID := Check_Meta {
	type  = .Invalid_Type,
	known = true,
}

typecheck_eval_as :: proc(
	ctx: ^Gen_Ctx,
	node: ^ast.Node,
	ty: Type,
) -> (
	res: ^Check_Meta,
) {
	res = typecheck_eval(ctx, {inferred_ty = ty}, node)
	return expect(ctx, node, res, ty)
}

typecheck_eval :: proc(
	ctx: ^Gen_Ctx,
	prop: Ty_Propagation,
	node: ^ast.Node,
) -> (
	ty: ^Check_Meta,
) {
	ctx.eval_depth += 1
	defer ctx.eval_depth -= 1
	res := typecheck(ctx, prop, node)
	if !res.known {
		res = error(ctx, node, "expression is not constant")
		set_node_data(node, res)
	}
	return res
}

get_stack_pointer :: #force_no_inline proc() -> uintptr {
	marker: [0]u8
	return uintptr(&marker)
}

typecheck :: proc(
	ctx: ^Gen_Ctx,
	prop: Ty_Propagation,
	node: ^ast.Node,
) -> (
	ty: ^Check_Meta,
) {
	context.allocator, _ = arna.scrath()

	should_be_known := ctx.eval_depth > 0

	if node == nil do return &VOID

	STACK_LIMIT :: 1024 * 1024 - 1024 * 16

	if ctx.stack_top - get_stack_pointer() > STACK_LIMIT {
		return error(ctx, node, "reached the stack limit when typechecking this")
	}

	for p in ctx.procs[1:] {
		assert(p.lit.type != nil)
	}

	for v in ctx.scope {
		fmt.assertf(v.type != .Void, "%v %#v", v.name, node.derived)
	}

	lvalue := false
	defer {
		fmt.assertf(ty != nil, "%#v", node.derived)
		// direct set is not safe since we use global sentinels
		if lvalue && ty != &INVALID {
			ty.lvalue = true
		}
		set_node_data(node, ty)
	}

	#partial match: switch d in node.derived {
	case ^ast.Bad_Expr:
		if d.derived == &nil_node && prop.inferred_ty != .Void {
			ty, lvalue = global_zero(ctx, prop)
		} else {
			ty = error(ctx, node, "bad expr")
		}
	case ^ast.Struct_Type:
		structa := new(Struct, ctx.types.allocator)
		named := new_named(ctx, prop, node, pack_type(structa))
		ty = tpmeta(ctx, pack_type(named))
		// bound before the fields are checked, the decl lookup of a self
		// reference reads it
		set_node_data(node, ty)
		structa.custom_layout =
			d.is_packed ||
			d.is_raw_union ||
			d.align != nil ||
			d.min_field_align != nil ||
			d.max_field_align != nil
		structa.raw_union = d.is_raw_union
		structa.packed = d.is_packed
		if d.is_packed && d.align != nil {
			error(ctx, d.align, "#align cannot be applied with #packed")
		}

		params: ast.Field_List
		if d.poly_params != nil do params = d.poly_params^
		structa.param_names = make([]string, len(params.list), ctx.types.allocator)
		for param, i in params.list {
			fld, is_fld := param.derived.(^ast.Field)
			if !is_fld {
				ty = error(ctx, param, "expected field expr")
				break match
			}
			if len(fld.names) != 1 {
				ty = error(ctx, param, "TODO: support multiple identifiers")
				break match
			}
			pd, is_poly := fld.names[0].derived.(^ast.Poly_Type)
			if !is_poly {
				ty = error(ctx, param, "TODO: only $T struct parameters are supported")
				break match
			}
			structa.param_names[i] = pd.type.name
		}

		fields := preprocess_list(d.fields)
		structa.fields = make([]Struct_Field, len(fields), ctx.types.allocator)
		for &field, i in structa.fields {
			ast_field := fields[i]
			field.name = ast_field.name.name
			field.ty_ast = ast_field.type
			field.tag = field_tag(ctx, ast_field.name, ast_field.tag)
		}

		structa.align_ast = d.align
		if len(structa.param_names) == 0 {
			resolve_struct_fields(
				ctx,
				node,
				ty.typeida,
				structa,
				structa.fields,
				d.align,
			)
		}
	case ^ast.Enum_Type:
		e := new(Enum, ctx.types.allocator)
		ty = tpmeta(ctx, pack_type(new_named(ctx, prop, node, pack_type(e))))
		set_node_data(node, ty)

		e.backing = d.base_type != nil ? emit_type(ctx, d.base_type) : .Int
		if in_set(e.backing, WIDE_TYPES) {
			ty = error(ctx, d.base_type, "TODO: enums backed by %v", e.backing)
			break match
		}
		e.variants = make([]Enum_Variant, len(d.fields), ctx.types.allocator)
		next := i64(0)
		for f, i in d.fields {
			vname: string
			vval := next
			#partial switch fd in f.derived {
			case ^ast.Ident:
				vname = fd.name
			case ^ast.Field_Value:
				fname, is_ident := fd.field.derived.(^ast.Ident)
				if !is_ident {
					ty = error(ctx, fd.field, "expected a variant name")
					break match
				}
				vname = fname.name
				cv := typecheck_eval(ctx, {inferred_ty = e.backing}, fd.value)
				if !in_set(cv.type, INTEGER_TYPES) {
					ty = error(
						ctx,
						fd.value,
						"enum variant value must be a constant integer",
					)
					break match
				}
				vval = i64(cv.int)
			case:
				ty = error(ctx, f, "expected an enum variant")
				break match
			}
			e.variants[i] = {vname, vval}
			next = vval + 1
		}
	case ^ast.Bit_Set_Type:
		bs: Bit_Set
		interval, is_interval := ast.unparen_expr(d.elem).derived.(^ast.Binary_Expr)
		if is_interval &&
		   (interval.op.kind == .Range_Half || interval.op.kind == .Range_Full) {
			lhs, rhs: ^Check_Meta
			if is_num_lit(interval.left) && !is_num_lit(interval.right) {
				rhs = typecheck_eval(ctx, {}, interval.right)
				lhs = typecheck_eval(ctx, {inferred_ty = rhs.type}, interval.left)
			} else {
				lhs = typecheck_eval(ctx, {}, interval.left)
				rhs = typecheck_eval(ctx, {inferred_ty = lhs.type}, interval.right)
			}
			if expect(ctx, interval.right, rhs, lhs.type) == &INVALID {
				ty = &INVALID
				break match
			}
			if !in_set(lhs.type, INTEGER_TYPES) || strip_named(lhs.type) == .Bool {
				ty = error(
					ctx,
					d.elem,
					"expected an integer range, found %v",
					lhs.type,
				)
				break match
			}
			bs.elem = lhs.type
			bs.lower = i64(lhs.int)
			bs.upper = i64(rhs.int) - i64(interval.op.kind == .Range_Half)
			if bs.upper < bs.lower {
				ty = error(ctx, d.elem, "a bit_set range can not be empty")
				break match
			}
		} else {
			bs.elem = emit_type(ctx, d.elem)
			e := unwrap_type(
				ctx,
				d.elem,
				bs.elem,
				^Enum,
				"a bit_set needs an enum or an integer range, found %v",
				&ty,
			) or_break match
			bs.upper = -1
			for v, i in e.variants {
				bs.lower = i == 0 ? v.value : min(bs.lower, v.value)
				bs.upper = i == 0 ? v.value : max(bs.upper, v.value)
			}
		}

		bits := u64(bs.upper - bs.lower) + 1
		if d.underlying == nil {
			if bits > 64 {
				ty = error(
					ctx,
					d.elem,
					"a bit_set needs %v bits, at most 64 are supported",
					bits,
				)
				break match
			}
			bs.underlying = int_type_for_size(
				max(1, int(math.next_power_of_two(int((bits + 7) / 8)))),
			)
		} else {
			bs.underlying = emit_type(ctx, d.underlying)
			if is_wide(bs.underlying) {
				ty = error(
					ctx,
					d.underlying,
					"TODO: bit_sets backed by %v",
					bs.underlying,
				)
				break match
			}
			if !in_set(bs.underlying, INTEGER_TYPES) ||
			   strip_named(bs.underlying) == .Bool {
				ty = error(
					ctx,
					d.underlying,
					"the underlying type of a bit_set must be an integer, found %v",
					bs.underlying,
				)
				break match
			}
			if bits > u64(type_size(bs.underlying) * 8) {
				ty = error(
					ctx,
					d.elem,
					"the bit_set needs %v bits, %v has only %v",
					bits,
					bs.underlying,
					type_size(bs.underlying) * 8,
				)
				break match
			}
		}
		ty = tpmeta(ctx, intern_bit_set(ctx, bs))
	case ^ast.Bit_Field_Type:
		bf := new(Bit_Field, ctx.types.allocator)
		ty = tpmeta(ctx, pack_type(new_named(ctx, prop, node, pack_type(bf))))
		set_node_data(node, ty)

		bf.backing = emit_type(ctx, d.backing_type)
		if bf.backing == .Invalid_Type {
			ty = &INVALID
			break match
		}
		if is_of(bf.backing, ^Array) {
			ty = error(ctx, d.backing_type, "TODO: bit_fields backed by an array")
			break match
		}
		if is_wide(bf.backing) {
			ty = error(
				ctx,
				d.backing_type,
				"TODO: bit_fields backed by %v",
				bf.backing,
			)
			break match
		}
		if !in_set(bf.backing, INTEGER_TYPES) || strip_named(bf.backing) == .Bool {
			ty = error(
				ctx,
				d.backing_type,
				"the backing type of a bit_field must be an integer, found %v",
				bf.backing,
			)
			break match
		}

		bf.fields = make([]Bit_Field_Member, len(d.fields), ctx.types.allocator)
		offset := 0
		for f, i in d.fields {
			name, is_ident := f.name.derived.(^ast.Ident)
			if !is_ident {
				ty = error(ctx, f.name, "expected a field name")
				break match
			}

			field_ty := emit_type(ctx, f.type)
			if field_ty == .Invalid_Type {
				ty = &INVALID
				break match
			}
			if is_wide(field_ty) {
				ty = error(ctx, f.type, "TODO: bit_field fields of %v", field_ty)
				break match
			}
			if !in_set(field_ty, INTEGER_TYPES) && !is_of(field_ty, ^Enum) {
				ty = error(
					ctx,
					f.type,
					"the type of a bit_field field must be an integer, an enum or a boolean, found %v",
					field_ty,
				)
				break match
			}

			size := typecheck_eval(ctx, {inferred_ty = .Int}, f.bit_size)
			if !in_set(size.type, INTEGER_TYPES) || strip_named(size.type) == .Bool {
				ty = error(
					ctx,
					f.bit_size,
					"the bit size of a bit_field field must be a constant integer",
				)
				break match
			}
			if size.int <= 0 {
				ty = error(
					ctx,
					f.bit_size,
					"the bit size of a bit_field field must be positive, found %v",
					size.int,
				)
				break match
			}
			if size.int > i128(type_size(field_ty) * 8) {
				ty = error(
					ctx,
					f.bit_size,
					"the bit size %v exceeds the %v bits of %v",
					size.int,
					type_size(field_ty) * 8,
					field_ty,
				)
				break match
			}

			bf.fields[i] = {
				name.name,
				field_ty,
				offset,
				int(size.int),
				field_tag(ctx, f, f.tag.text),
			}
			offset += int(size.int)
		}

		if offset > type_size(bf.backing) * 8 {
			ty = error(
				ctx,
				node,
				"the bit_field needs %v bits, %v has only %v",
				offset,
				bf.backing,
				type_size(bf.backing) * 8,
			)
			break match
		}
	case ^ast.Union_Type:
		u := new(Union, ctx.types.allocator)
		ty = tpmeta(ctx, pack_type(new_named(ctx, prop, node, pack_type(u))))
		set_node_data(node, ty)

		ctx.open_types += 1
		u.variants = make([]Type, len(d.variants), ctx.types.allocator)
		for v, i in d.variants {
			u.variants[i] = emit_type(ctx, v)
		}
		u.tag_ty = .I64
		finish_layout(ctx, node, ty.typeida, &u.layout)
	case ^ast.Distinct_Type:
		if prop.decl == nil || prop.decl.value != node {
			ty = error(ctx, node, "invalid use of a distinct type")
			break match
		}
		named := new_named(ctx, prop, node, .Invalid_Type)
		ty = tpmeta(ctx, pack_type(named))
		// bound before the base is checked, a struct or union in the base may
		// refer back to it, every other reference is a declaration cycle
		set_node_data(node, ty)

		// the layouts of the bodies in the base wait for the base to be bound
		ctx.open_types += 1
		append(&ctx.open_distincts, Open_Distinct{named, ctx.open_types})
		base := emit_type(ctx, d.type)
		pop(&ctx.open_distincts)

		if s, ok := unpack_type(base).(^Struct); ok && len(s.param_names) != 0 {
			error(
				ctx,
				d.type,
				"invalid use of the non-specialized polymorphic type %v",
				base,
			)
		} else if is_of(base, ^Proc_Type) {
			error(ctx, node, "TODO: distinct proc types")
		} else if is_of(base, ^Simd) || strip_named(base) == .Typeid {
			error(ctx, node, "'distinct' can not be applied to %v", base)
		} else {
			named.base = base
		}
		close_type(ctx)
	case ^ast.Multi_Pointer_Type:
		ty = tpmeta(ctx, intern_multi_pointer(ctx, emit_type(ctx, d.elem)))
	case ^ast.Pointer_Type:
		ty = tpmeta(ctx, intern_pointer(ctx, emit_type(ctx, d.elem)))
	case ^ast.Array_Type:
		elem := emit_type(ctx, d.elem)
		if d.len == nil {
			ty = tpmeta(ctx, intern_slice(ctx, elem))
			break match
		}
		res := typecheck_eval(ctx, {inferred_ty = .Int}, d.len)
		if strip_named(res.type) != .Int || res.lit.int < 0 {
			ty = error(
				ctx,
				d.len,
				"array length must be a non negative integer, found %v",
				res.type,
			)
			break match
		}
		if d.tag != nil {
			if tag, is_tag := d.tag.derived.(^ast.Basic_Directive);
			   is_tag && tag.name == "simd" {
				length := int(res.lit.int)
				if !math.is_power_of_two(length) {
					ty = error(
						ctx,
						d.len,
						"a #simd length must be a power of two, found %v",
						length,
					)
					break match
				}
				size := type_size(elem) * length
				if size < 16 || size > 64 {
					ty = error(
						ctx,
						node,
						"a #simd vector must be 16 to 64 bytes, this one is %v",
						size,
					)
					break match
				}
				ty = tpmeta(ctx, intern_simd(ctx, elem, length))
				break match
			}
		}
		ty = tpmeta(ctx, intern_array(ctx, elem, int(res.lit.int)))
	case ^ast.Poly_Type:
		ty = error(ctx, node, "$%v is not bound here", d.type.name)
	case ^ast.Proc_Type:
		sig, concrete := typecheck_sig(ctx, d)
		if !concrete {
			ty = error(ctx, node, "a proc type can not be polymorphic")
		} else {
			ty = tpmeta(ctx, pack_type(sig))
		}
	case ^ast.Block_Stmt:
		prev_scope_len := push_scope(ctx)
		typecheck_block_constants(ctx, d.stmts)

		stmts: [dynamic]^ast.Stmt
		stmts.allocator = ctx.types.allocator
		expand_when_stmts(ctx, d.stmts, &stmts)
		d.stmts = stmts[:]

		for i := prev_scope_len; i < len(ctx.scope); i += 1 {
			if decl, ok := ctx.scope[i].idx.(^Decl); ok {
				res := typecheck_decl(ctx, ctx.module, decl)
				ctx.scope[i].type = res.type
			}
		}

		for stmt in d.stmts {
			typecheck(ctx, {}, stmt)
		}
	case ^ast.Value_Decl:
		if !d.is_mutable {
			break match
		}

		if len(d.values) == 1 && len(d.names) > 1 {
			typecheck(ctx, {}, d.values[0])
			sig, err := destructured_sig(ctx, d.values[0], len(d.names))
			if err != nil {
				ty = err
				break match
			}
			rabi := ret_abi(sig.rets)

			for i in 0 ..< len(d.names) {
				ident := extract_var_ident(ctx, d.names[i]) or_continue
				if ident.name == "_" do continue
				flags: Var_Flags
				if ret_is_by_pointer(rabi, i) {
					flags |= {.Referenced}
				}
				set_node_data(d.names[i], flags)
				append(
					&ctx.scope,
					Variable {
						name = ident.name,
						type = sig.rets[i],
						ident = ident,
						flags = flags,
					},
				)
			}
			ty = &VOID
			break match
		}

		inferred_ty := emit_type(ctx, d.type)

		if len(d.values) == 0 {
			if inferred_ty == .Void {
				ty = error(ctx, node, "a variable needs a type or a value")
				break match
			}
			flags: Var_Flags
			if type_to_dt(inferred_ty) == .Void do flags |= {.Referenced}
			for i in 0 ..< len(d.names) {
				ident := extract_var_ident(ctx, d.names[i]) or_continue
				if ident.name == "_" do continue
				set_node_data(d.names[i], flags)
				append(
					&ctx.scope,
					Variable {
						name = ident.name,
						type = inferred_ty,
						ident = ident,
						flags = flags,
					},
				)
			}
			ty = &VOID
			break match
		}

		if len(d.names) != len(d.values) {
			ty = error(
				ctx,
				node,
				"expected %v values, found %v",
				len(d.names),
				len(d.values),
			)
			break match
		}

		is_static := has_attribute(d, "static")

		for i in 0 ..< len(d.names) {
			ident := extract_var_ident(ctx, d.names[i]) or_continue

			if is_of(inferred_ty, ^Union) {
				value_ty := typecheck(ctx, {}, d.values[i])
				expect(ctx, d.values[i], value_ty, inferred_ty)
				flags := Var_Flags{.Referenced}
				set_node_data(d.names[i], flags)
				append(
					&ctx.scope,
					Variable {
						name = ident.name,
						type = inferred_ty,
						ident = ident,
						flags = flags,
					},
				)
				continue
			}

			value_ty: Type
			if is_static {
				value_ty =
					typecheck_eval(ctx, {inferred_ty = inferred_ty}, d.values[i]).type
			} else {
				value_ty = typecheck_as(ctx, inferred_ty, d.values[i]).type
			}

			if value_ty == .Void {
				error(ctx, d.values[i], "expected this to have a type")
				continue
			}
			if ident.name == "_" do continue
			set_node_data(d.names[i], Var_Flags{})
			append(
				&ctx.scope,
				Variable{name = ident.name, type = value_ty, ident = ident},
			)
		}
	case ^ast.Proc_Lit:
		if ctx.type_depth > 0 {
			ty = error(ctx, node, "not allowed in types")
		} else {
			// symbols keep the name of the declaration that holds the literal
			name := prop.decl != nil ? prop.decl.name : ""
			ty = proc_meta(ctx, typecheck_proc(ctx, ctx.module, name, d))
		}
	case ^ast.Basic_Lit:
		tp := prop.inferred_ty

		value: Lit

		#partial switch d.tok.kind {
		case .Integer:
			if tp == .Void do tp = .Int

			if !in_set(tp, NUMBER_TYPES) || strip_named(tp) == .Bool {
				ty = error(ctx, node, "an integer literal can not be a %v", tp)
				break match
			}

			if in_set(tp, WIDE_TYPES) {
				vl, ok := strconv.parse_u128(d.tok.text)
				if !ok {
					ty = error(ctx, node, "malformed integer literal")
					break match
				}
				// the magnitude of the minimum is let through, the literal can
				// still be negated
				if strip_named(tp) == .I128 && vl > u128(1) << 127 {
					ty = error(ctx, node, "%v does not fit into %v", d.tok.text, tp)
					break match
				}
				value.uint = vl
				break
			}

			vl, ok := strconv.parse_u64(d.tok.text)
			if !ok {
				ty = error(ctx, node, "malformed integer literal")
				break match
			}

			if in_set(tp, INTEGER_TYPES) {
				value.uint = u128(vl)
			} else {
				value.float = f64(vl)
			}
		case .Float:
			if tp != .Void && !in_set(tp, NUMBER_TYPES) {
				ty = error(ctx, node, "a float literal can not be a %v", tp)
				break match
			}
			if !in_set(tp, FLOAT_TYPES) do tp = .F64
			vl, ok := strconv.parse_f64(d.tok.text)
			if !ok {
				ty = error(ctx, node, "malformed float literal")
				break match
			}
			value.float = f64(vl)
		case .Rune:
			if tp != .Void && !in_set(tp, INTEGER_TYPES) {
				ty = error(ctx, node, "a rune literal can not be a %v", tp)
				break match
			}
			if tp == .Void do tp = .U8
			if len(d.tok.text) < 3 {
				ty = error(ctx, node, "char literal cant be empty")
				break match
			}
			inner := d.tok.text[1:len(d.tok.text) - 1]
			r, _, _, err := strconv.unquote_char(inner, '\'')
			if err != nil {
				ty = error(ctx, node, "malformed rune literal")
				break match
			}
			value.rune = r
		case .String:
			_, _, err := strconv.unquote_string(d.tok.text)
			if err != nil {
				ty = error(ctx, node, "invalid string literal")
				break match
			}
			str_ty := strip_named(tp) == .String ? tp : .String
			ty = tcmeta(ctx, str_ty, {string = &d.tok.text})
			ty.untyped = true
			ty = expect(ctx, node, ty, tp)
			break match
		case:
			ty = error(ctx, node, "TODO: %v literals", d.tok.kind)
			break match
		}
		ty = tcmeta(ctx, tp, value)
		ty.untyped = true
	case ^ast.Comp_Lit:
		comp_ty: Type
		if d.type != nil && len(d.type.end.file) == 0 {
			comp_ty = get_node_meta(d.type).typeida
		} else {
			comp_ty = emit_type(ctx, d.type)
		}

		// a set is a scalar, so it folds to its mask instead of a global
		set_ty := comp_ty == .Void ? prop.inferred_ty : comp_ty
		if bs, is_bs := unpack_type(set_ty).(^Bit_Set); is_bs {
			mask: u64
			known := true
			for elem in d.elems {
				res := typecheck_as(ctx, bs.elem, elem)
				if res.type == .Invalid_Type do continue
				if !res.known {
					known = false
					continue
				}
				if i64(res.int) < bs.lower || i64(res.int) > bs.upper {
					error(
						ctx,
						elem,
						"%v is out of the range %v..=%v of %v",
						res.int,
						bs.lower,
						bs.upper,
						set_ty,
					)
					continue
				}
				mask |= 1 << u64(i64(res.int) - bs.lower)
			}
			ty =
				known ? tcmeta(ctx, set_ty, {uint = u128(mask)}) : tmeta(ctx, set_ty)
			break match
		}

		if bf, is_bf := unpack_type(set_ty).(^Bit_Field); is_bf {
			packed: u64
			known := true
			fields: for elem in d.elems {
				fv, is_fv := elem.derived.(^ast.Field_Value)
				if !is_fv {
					error(
						ctx,
						elem,
						"%v literals can only contain 'field = value' elements",
						set_ty,
					)
					continue
				}

				name := src_of(ctx.file^, fv.field)
				for f, i in bf.fields {
					if f.name != name do continue

					set_node_data(fv.field, i)
					res := typecheck_as(ctx, f.ty, fv.value)
					if res.type == .Invalid_Type do continue fields
					if !res.known {
						known = false
						continue fields
					}
					if bit_field_fits(ctx, fv.value, f, res) {
						packed |= (u64(res.uint) & bit_field_mask(f)) << u64(f.offset)
					}
					continue fields
				}
				error(ctx, fv.field, "%v has no field %q", set_ty, name)
			}
			ty =
				known ? tcmeta(ctx, set_ty, {uint = u128(packed)}) : tmeta(ctx, set_ty)
			break match
		}

		prop := gi_init(ctx, prop, comp_ty)

		#partial switch t in unpack_type(prop.inferred_ty) {
		case ^Struct:
			// the offsets are read here, and the type may still wait for its
			// deferred layout
			type_ensure_layout(prop.inferred_ty)
			if t.raw_union && len(d.elems) > 1 {
				error(
					ctx,
					node,
					"%v literals can contain at most 1 'field = value' element, found %v",
					prop.inferred_ty,
					len(d.elems),
				)
			}
			for elem, i in d.elems {
				field: ^Struct_Field
				value: ^ast.Expr

				#partial matchf: switch e in elem.derived {
				case ^ast.Field_Value:
					name := src_of(ctx.file^, e.field)
					for &fld in t.fields {
						if fld.name == name {
							field = &fld
							value = e.value
							set_node_data(e.field, field.offset)
							break matchf
						}
					}
					error(ctx, e.field, "%v has no field %q", prop.inferred_ty, name)
					continue
				case:
					if t.raw_union {
						error(
							ctx,
							elem,
							"%v literals can only contain 'field = value' elements",
							prop.inferred_ty,
						)
						continue
					}
					if i >= len(t.fields) {
						error(
							ctx,
							elem,
							"%v has only %v fields",
							prop.inferred_ty,
							len(t.fields),
						)
						continue
					}
					field = &t.fields[i]
					value = elem
				}

				gi_set_offset(&prop, field.offset)
				res := typecheck_as(ctx, field.ty, value, prop)
				gi_ensure_stored(ctx, prop, res)
			}
		case ^Array:
			if len(d.elems) > t.len {
				error(
					ctx,
					node,
					"%v holds only %v elements, found %v",
					prop.inferred_ty,
					t.len,
					len(d.elems),
				)
			}
			for elem, i in d.elems {
				gi_set_offset(&prop, i * type_size(t.elem))
				res := typecheck_as(ctx, t.elem, elem, prop)
				gi_ensure_stored(ctx, prop, res)
			}
		case ^Slice:
			array_ty := intern_array(ctx, t.elem, len(d.elems))
			backing := gi_init(ctx, {inferred_ty = array_ty}, .Void)
			for elem, i in d.elems {
				gi_set_offset(&backing, i * type_size(t.elem))
				res := typecheck_as(ctx, t.elem, elem, backing)
				gi_ensure_stored(ctx, backing, res)
			}

			data := tcmeta(
				ctx,
				intern_multi_pointer(ctx, t.elem),
				{dest = {backing.dest.idx, 0}},
			)
			gi_ensure_stored(ctx, prop, data)

			gi_set_offset(&prop, 8)
			gi_ensure_stored(
				ctx,
				prop,
				tcmeta(ctx, .Int, {int = i128(len(d.elems))}),
			)
		case:
			ty = error(
				ctx,
				node,
				"a compound literal can not construct a %v",
				prop.inferred_ty,
			)
			break match
		}

		ty, lvalue = gi_end(ctx, prop)
	case ^ast.Index_Expr:
		base := typecheck(ctx, {referencing = prop.referencing}, d.expr)
		index := expect_integer(ctx, d.index)
		if should_be_known && base.known && index.known {
			ty = global_index(ctx, node, base, i64(index.int))
			lvalue = ty.lvalue
			break match
		}

		#partial switch t in unpack_type(base.type) {
		case ^Array:
			lvalue = base.lvalue
			ty = tmeta(ctx, t.elem)
			break match
		case ^Slice:
			lvalue = true
			ty = tmeta(ctx, t.elem)
			break match
		case String_Type:
			ty = tmeta(ctx, .U8)
			break match
		case Pointer:
			if nt, ok := unpack_type(t^).(^Array); ok {
				lvalue = true
				ty = tmeta(ctx, nt.elem)
				break match
			}
		case Multi_Pointer:
			lvalue = true
			ty = tmeta(ctx, t^)
			break match
		}
		ty = error(ctx, d.expr, "can not index a %v", base.type)
	case ^ast.Slice_Expr:
		base := typecheck(ctx, {}, d.expr)
		low := expect_integer(ctx, d.low)
		high := expect_integer(ctx, d.high)
		if should_be_known &&
		   base.known &&
		   (d.low == nil || low.known) &&
		   (d.high == nil || high.known) {
			ty = global_slice(ctx, prop, d, base, low, high)
			lvalue = ty.lvalue
			break match
		}

		#partial switch t in unpack_type(base.type) {
		case ^Array:
			ty = tmeta(ctx, intern_slice(ctx, t.elem))
			break match
		case ^Slice:
			ty = new_clone(base^, ctx.types.allocator)
			break match
		case String_Type:
			ty = tmeta(ctx, base.type)
			break match
		case Pointer:
			if nt, ok := unpack_type(t^).(^Array); ok {
				ty = tmeta(ctx, intern_slice(ctx, nt.elem))
				break match
			}
		case Multi_Pointer:
			if d.high == nil {
				ty = base
			} else {
				ty = tmeta(ctx, intern_slice(ctx, t^))
			}
			break match
		}
		ty = error(ctx, d.expr, "can not slice a %v", base.type)
	case ^ast.Selector_Expr:
		base := typecheck(
			ctx,
			{field_access = true, referencing = prop.referencing},
			d.expr,
		)

		f, is_ident := d.field.derived.(^ast.Ident)
		if !is_ident {
			ty = error(ctx, d.field, "expected a field name")
			break match
		}

		if base.type == .Module {
			mid := base.lit.module
			if mid == MODULE_INTRINSICS {
				if f.name == "Atomic_Memory_Order" {
					ty = tpmeta(ctx, atomic_order_type(ctx))
					break match
				}

				intr, iok := reflect.enum_from_name(Intrinsic, f.name)
				if !iok {
					ty = error(ctx, d.field, "unknown intrinsic %q", f.name)
					break match
				}
				ty = intrinsic_meta(ctx, intr)
				break match
			}

			pid, pok := find_module_decl(ctx, mid, f.name)
			if !pok {
				ty = error(
					ctx,
					d.field,
					"module %q has no symbol %q",
					ctx.modules[mid].name,
					f.name,
				)
				break match
			}
			lvalue = pid.is_mutable
			ty = integrate_inferrence(ctx, mid, pid, prop.inferred_ty)
			set_node_data(d.field, pid)
			break match
		}

		base_ty := base.type
		through_ptr := false
		if p, ok := unpack_type(base_ty).(Pointer); ok {
			base_ty = p^
			through_ptr = true
			if should_be_known && base.known {
				base = global_load(ctx, base)
				base = lcmeta(ctx, base_ty, base.dest)
			}
		}

		if base.type == .Typeid {
			base_ty = base.lit.typeida
		}

		#partial switch t in unpack_type(base_ty) {
		case ^Enum:
			for v in t.variants {
				if v.name == f.name {
					set_node_data(d.field, int(v.value))
					ty = tcmeta(ctx, base_ty, {int = i128(v.value)})
					break match
				}
			}
		case ^Struct:
			type_ensure_layout(base_ty)
			for &field in t.fields {
				if field.name == f.name {
					set_node_data(d.field, field.offset)
					lvalue = through_ptr || base.lvalue
					ty = tmeta(ctx, field.ty)
					if should_be_known && base.known {
						ty = global_field(ctx, base, field.ty, field.offset)
					}
					break match
				}
			}
		case ^Bit_Field:
			for member, i in t.fields {
				if member.name != f.name do continue

				set_node_data(d.field, i)
				if prop.referencing {
					ty = error(ctx, node, "cannot take the address of a bit_field field")
					break match
				}
				if base.type == .Typeid {
					ty = error(
						ctx,
						node,
						"a bit_field field needs a value, found the type %v",
						base_ty,
					)
					break match
				}

				if base.known && (should_be_known || !base.lvalue && !through_ptr) {
					packed := global_load(ctx, base)
					ty = tcmeta(
						ctx,
						member.ty,
						bit_field_extract(member, u64(packed.uint)),
					)
					break match
				}

				lvalue = through_ptr || base.lvalue
				ty = tmeta(ctx, member.ty)
				break match
			}
		}
		ty = error(ctx, d.field, "%v has no field %q", base_ty, f.name)
	case ^ast.Implicit_Selector_Expr:
		e := unwrap_type(
			ctx,
			node,
			prop.inferred_ty,
			^Enum,
			"an implicit selector needs an enum context, found %v",
			&ty,
		) or_break match
		for v in e.variants {
			if v.name == d.field.name {
				set_node_data(d.field, int(v.value))
				ty = tcmeta(ctx, prop.inferred_ty, {int = i128(v.value)})
				break match
			}
		}
		ty = error(
			ctx,
			d.field,
			"%v has no variant %q",
			prop.inferred_ty,
			d.field.name,
		)
	case ^ast.Type_Assertion:
		base := typecheck(ctx, {}, d.expr)
		u := unwrap_type(
			ctx,
			d.expr,
			base.type,
			^Union,
			"can not type assert a %v",
			&ty,
		) or_break match
		target := emit_type(ctx, d.type)
		if _, found := union_variant_index(u, target); !found {
			ty = error(ctx, d.type, "%v is not a variant of %v", target, base.type)
			break match
		}
		ty = tmeta(ctx, target)
	case ^ast.Binary_Expr:
		bool_ty :=
			strip_named(prop.inferred_ty) == .Bool ? prop.inferred_ty : .Bool

		if d.op.kind == .Cmp_And || d.op.kind == .Cmp_Or {
			lhs := expect_boolean(ctx, d.left, bool_ty)
			// like in odin the operands may be different booleans
			rhs := expect_boolean(ctx, d.right, lhs.type)
			res_ty := lhs.untyped ? rhs.type : lhs.type
			if lhs.type == .Invalid_Type || rhs.type == .Invalid_Type {
				ty = &INVALID
			} else if lhs.known && rhs.known {
				value :=
					d.op.kind == .Cmp_And ? lhs.int != 0 && rhs.int != 0 : lhs.int != 0 || rhs.int != 0
				ty = tcmeta(ctx, res_ty, {int = i128(value)})
				ty.untyped = lhs.untyped && rhs.untyped
			} else {
				ty = tmeta(ctx, res_ty)
			}
			break match
		}

		if d.op.kind == .In || d.op.kind == .Not_In {
			set := typecheck(ctx, {}, d.right)
			bs := unwrap_type(
				ctx,
				d.right,
				set.type,
				^Bit_Set,
				"expected a bit_set, found %v",
				&ty,
			) or_break match
			elem := typecheck_as(ctx, bs.elem, d.left)
			if elem.type == .Invalid_Type {
				ty = &INVALID
			} else if elem.known && set.known {
				bit := u64(i64(elem.int) - bs.lower)
				present := bit < 64 && set.uint >> bit & 1 != 0
				ty = tcmeta(ctx, bool_ty, {int = i128(present == (d.op.kind == .In))})
				ty.untyped = true
			} else {
				ty = tmeta(ctx, bool_ty)
			}
			break match
		}

		is_comparison :=
			.B_Comparison_Begin < d.op.kind && d.op.kind < .B_Comparison_End

		// the result type of a comparison says nothing about its operands
		validate := true
		prop := prop
		if is_comparison do prop.inferred_ty = .Void

		rhs_ty, lhs_ty: ^Check_Meta

		if is_nil_lit(d.left) || is_nil_lit(d.right) {
			operand := is_nil_lit(d.left) ? d.right : d.left
			oty := typecheck(ctx, {}, operand)
			if is_data_pointer(oty.type) || is_of(oty.type, ^Proc_Type) {
				nil_expr := is_nil_lit(d.left) ? d.left : d.right
				nil_ty := typecheck_as(ctx, oty.type, nil_expr)
				lhs_ty = is_nil_lit(d.left) ? nil_ty : oty
				rhs_ty = is_nil_lit(d.left) ? oty : nil_ty
			} else {
				_ = unwrap_type(
					ctx,
					operand,
					oty.type,
					^Union,
					"a %v can not be compared to nil",
					&ty,
				) or_break match

				rhs_ty = oty
				lhs_ty = oty
			}

			validate = false
		}

		if d.op.kind != .Shl &&
		   d.op.kind != .Shr &&
		   is_num_lit(d.left) &&
		   !is_num_lit(d.right) {
			rhs_ty = typecheck(ctx, prop, d.right)
			lhs_ty = typecheck_as(ctx, rhs_ty.type, d.left)
		}

		if rhs_ty == nil {
			lhs_ty = typecheck(ctx, prop, d.left)
			if d.op.kind == .Shl || d.op.kind == .Shr {
				rhs_ty = expect_integer(ctx, d.right, allow_wide = true)
			} else {
				rhs_ty = typecheck_as(ctx, lhs_ty.type, d.right)
			}
		}

		if d.op.kind != .Shl && d.op.kind != .Shr {
			if expect(ctx, node, lhs_ty, rhs_ty.type) == &INVALID {
				ty = &INVALID
				break match
			}
		}
		if lhs_ty.type == .Invalid_Type || rhs_ty.type == .Invalid_Type {
			ty = &INVALID
			break match
		}

		constant_only :=
			lhs_ty.known &&
			rhs_ty.known &&
			(is_comparison && strip_named(lhs_ty.type) == .String ||
					d.op.kind == .Mod_Mod &&
						in_set(constant_base_type(lhs_ty.type), INTEGER_TYPES))
		if validate && !constant_only {
			ty = valid_binop(ctx, lhs_ty.type, node, d.op.kind)
			if ty != nil do break match
		}

		if lhs_ty.known && rhs_ty.known {
			ty = constant_binary(ctx, d, lhs_ty, rhs_ty)
			if is_comparison && ty != &INVALID do ty.type = bool_ty
		} else {
			if call, ok := division_libcall(lhs_ty.type, d.op.kind); ok {
				require_libcall(ctx, node, call)
			}
			ty = tmeta(ctx, is_comparison ? bool_ty : lhs_ty.type)
		}
	case ^ast.Unary_Expr:
		#partial switch d.op.kind {
		case .And:
			inferred_ty := Type.Void
			if ptr, ok := unpack_type(prop.inferred_ty).(Pointer); ok {
				inferred_ty = ptr^
			}

			res := typecheck(
				ctx,
				{inferred_ty = inferred_ty, referencing = true},
				d.expr,
			)
			if res.type == .Invalid_Type {
				ty = &INVALID
				break match
			}
			if !res.lvalue {
				ty = error(ctx, d.expr, "cant reference this")
				break match
			}

			inner_ty := expect(ctx, d.expr, res, inferred_ty)
			ty = tmeta(ctx, intern_pointer(ctx, inner_ty.type))
			if res.known {
				ty = tcmeta(ctx, ty.type, {dest = res.dest})
			}
		case .Not:
			bool_ty :=
				strip_named(prop.inferred_ty) == .Bool ? prop.inferred_ty : .Bool
			vl := expect_boolean(ctx, d.expr, bool_ty)
			if vl.type == .Invalid_Type {
				ty = vl
				break match
			}
			// like a comparison the result is an untyped boolean
			ty = new_clone(vl^, ctx.types.allocator)
			ty.type = bool_ty
			ty.lvalue = false
			if vl.known do ty.int = i128(vl.int == 0)
		case .Xor:
			vl := typecheck(ctx, prop, d.expr)
			if bs, is_bs := unpack_type(vl.type).(^Bit_Set); is_bs {
				if vl.known {
					vl = new_clone(vl^, ctx.types.allocator)
					vl.uint = ~vl.uint & u128(bit_set_mask(bs))
				}
				ty = vl
				break match
			}
			if !in_set(vl.type, INTEGER_TYPES) {
				ty = error(ctx, node, "only integers support this, TODO: vectors")
				break match
			}
			if vl.known {
				vl = new_clone(vl^, ctx.types.allocator)
				vl.int ~= -1
				if in_set(vl.type, UNSIGNED_TYPES) && type_size(vl.type) < 8 {
					vl.uint &= (u128(1) << uint(type_size(vl.type) * 8)) - 1
				}
			}
			ty = vl
		case .Sub, .Add:
			vl := typecheck(ctx, prop, d.expr)
			is_float := in_set(vl.type, FLOAT_TYPES)
			if !in_set(vl.type, NUMBER_TYPES) {
				ty = error(ctx, node, "only numbers support this, TODO: %v", vl.type)
				break match
			}
			if vl.known && d.op.kind == .Sub {
				vl = new_clone(vl^, ctx.types.allocator)
				if is_float {
					vl.float = -vl.float
				} else if in_set(vl.type, UNSIGNED_TYPES) {
					ty = error(ctx, node, "unsigned constant can not be negated")
					break match
				} else {
					vl.int *= -1
				}
			}
			ty = vl
		case:
			ty = error(ctx, node, "TODO: unary %v", d.op.text)
		}
	case ^ast.Deref_Expr:
		inferred_ty := Type.Void
		if prop.inferred_ty != .Void {
			inferred_ty = intern_pointer(ctx, prop.inferred_ty)
		}

		inner := typecheck(ctx, {inferred_ty = inferred_ty}, d.expr)
		ptr := unwrap_type(
			ctx,
			d.expr,
			inner.type,
			Pointer,
			"can not dereference a %v",
			&ty,
		) or_break match
		lvalue = true
		ty = tmeta(ctx, ptr^)
		if should_be_known && inner.known {
			ty = lcmeta(ctx, ptr^, inner.dest)
		}
	case ^ast.Expr_Stmt:
		ty = typecheck(ctx, {}, d.expr)
	case ^ast.If_Stmt:
		push_scope(ctx)

		typecheck(ctx, {}, d.init)
		expect_boolean(ctx, d.cond)
		then_reachable := typecheck_branch(ctx, d.body)
		if d.else_stmt != nil {
			if !typecheck_branch(ctx, d.else_stmt) && !then_reachable {
				mark_unreachable(ctx)
			}
		}
		ty = &VOID
	case ^ast.Switch_Stmt:
		if d.init != nil {
			error(ctx, d.init, "TODO: a switch with an initializer")
		}
		cond_ty := typecheck(ctx, {}, d.cond)
		body := d.body.derived.(^ast.Block_Stmt) or_else nil
		if body == nil {
			ty = error(ctx, d.body, "expected a switch body")
			break match
		}
		block: ssa.Block_State
		sw := Loop_State {
			parent = ctx.loop,
			label  = src_of(ctx.file^, d.label),
			block  = &block,
		}
		ctx.loop = &sw
		defer ctx.loop = sw.parent
		reachable, has_default: bool
		for clause_node in body.stmts {
			clause := clause_node.derived.(^ast.Case_Clause) or_else nil
			if clause == nil do continue
			for v in clause.list {
				typecheck(ctx, {inferred_ty = cond_ty.type}, v)
			}
			push_scope(ctx)
			if len(clause.list) == 0 do has_default = true
			if typecheck_clause(ctx, clause.body) do reachable = true
		}
		if has_default && !reachable && !sw.broken do mark_unreachable(ctx)
		ty = &VOID
	case ^ast.Type_Switch_Stmt:
		tag, is_assign := d.tag.derived.(^ast.Assign_Stmt)
		if !is_assign {
			ty = error(ctx, d.tag, "TODO: a type switch needs a binding")
			break match
		}
		if _, ok := tag.lhs[0].derived.(^ast.Ident); !ok {
			ty = error(ctx, tag.lhs[0], "Expected identifier here")
			break match
		}
		binding := src_of(ctx.file^, tag.lhs[0])
		union_ty := typecheck(ctx, {}, tag.rhs[0])
		uni := unwrap_type(
			ctx,
			tag.rhs[0],
			union_ty.type,
			^Union,
			"can not type switch on a %v",
			&ty,
		) or_break match
		body := d.body.derived.(^ast.Block_Stmt) or_else nil
		if body == nil {
			ty = error(ctx, d.body, "expected a switch body")
			break match
		}
		block: ssa.Block_State
		sw := Loop_State {
			parent = ctx.loop,
			label  = src_of(ctx.file^, d.label),
			block  = &block,
		}
		ctx.loop = &sw
		defer ctx.loop = sw.parent
		reachable, has_default: bool
		covered := 0
		for clause_node in body.stmts {
			clause := clause_node.derived.(^ast.Case_Clause) or_else nil
			if clause == nil do continue
			bind_ty := union_ty.type
			if len(clause.list) == 0 {
				has_default = true
			} else {
				bind_ty = emit_type(ctx, clause.list[0])
				if _, found := union_variant_index(uni, bind_ty); found {
					covered += 1
				} else {
					error(
						ctx,
						clause.list[0],
						"%v is not a variant of %v",
						bind_ty,
						union_ty.type,
					)
				}
			}
			push_scope(ctx)
			set_node_data(tag.lhs[0], Var_Flags{.Referenced})
			append(
				&ctx.scope,
				Variable {
					name = binding,
					type = bind_ty,
					ident = tag.lhs[0],
					flags = {.Referenced},
				},
			)
			if typecheck_clause(ctx, clause.body) do reachable = true
		}
		exhaustive := has_default || covered == len(uni.variants)
		if exhaustive && !reachable && !sw.broken do mark_unreachable(ctx)
		ty = &VOID
	case ^ast.For_Stmt:
		push_scope(ctx)

		typecheck(ctx, {}, d.init)
		if d.cond != nil do expect_boolean(ctx, d.cond)

		loop := Loop_State {
			parent = ctx.loop,
			label  = src_of(ctx.file^, d.label),
			broken = d.cond != nil,
		}
		ctx.loop = &loop
		defer ctx.loop = loop.parent

		typecheck_branch(ctx, d.body)
		typecheck_branch(ctx, d.post)
		if !loop.broken do mark_unreachable(ctx)
	case ^ast.Range_Stmt:
		push_scope(ctx)
		typecheck(ctx, {}, d.init)

		interval, is_interval := ast.unparen_expr(d.expr).derived.(^ast.Binary_Expr)
		is_interval =
			is_interval &&
			(interval.op.kind == .Range_Half || interval.op.kind == .Range_Full)
		elem: Type
		is_set := false
		if is_interval {
			if d.reverse {
				error(ctx, node, "#reverse is not supported with integer ranges")
			}

			lhs, rhs: ^Check_Meta
			if is_num_lit(interval.left) && !is_num_lit(interval.right) {
				rhs = typecheck(ctx, {}, interval.right)
				lhs = typecheck_as(ctx, rhs.type, interval.left)
			} else {
				lhs = typecheck(ctx, {}, interval.left)
				rhs = typecheck_as(ctx, lhs.type, interval.right)
			}
			if expect(ctx, interval.right, rhs, lhs.type) == &INVALID {
				ty = &INVALID
				break match
			}
			if !in_set(lhs.type, INTEGER_TYPES) || strip_named(lhs.type) == .Bool {
				ty = error(
					ctx,
					d.expr,
					"expected an integer range, found %v",
					lhs.type,
				)
				break match
			}
			if is_wide(lhs.type) {
				ty = error(ctx, d.expr, "TODO: ranging over %v", lhs.type)
				break match
			}
			elem = lhs.type
			set_node_data(d.expr, tmeta(ctx, elem))
		} else {
			expr_meta := typecheck(ctx, {}, d.expr)
			#partial switch t in unpack_type(expr_meta.type) {
			case ^Slice:
				elem = t.elem
			case ^Array:
				elem = t.elem
			case String_Type:
				elem = .U8
			case ^Bit_Set:
				elem = t.elem
				is_set = true
				if d.reverse {
					error(ctx, node, "#reverse is not supported with bit_sets")
				}
			case:
				ty = error(ctx, d.expr, "can not range over a %v", expr_meta.type)
				break match
			}
		}

		loop := Loop_State {
			parent = ctx.loop,
			label  = src_of(ctx.file^, d.label),
			broken = true,
		}
		ctx.loop = &loop
		defer ctx.loop = loop.parent

		val_types := [2]Type{elem, .Int}
		for v, i in d.vals {
			if i >= (is_set ? 1 : len(val_types)) {
				error(ctx, v, "a range yields at most %v values", is_set ? 1 : 2)
				break
			}
			inner := v
			if un, is_un := v.derived.(^ast.Unary_Expr); is_un && i == 0 {
				if is_interval || is_set {
					kind := is_set ? "bit_sets" : "integer ranges"
					error(ctx, v, "%v can not be iterated by reference", kind)
					continue
				}
				inner = un.expr
			}
			id, is_ident := inner.derived.(^ast.Ident)
			if !is_ident {
				error(ctx, v, "expected a binding name")
				continue
			}
			flags: Var_Flags
			if is_interval || is_set do flags |= {.Immutable}
			append(
				&ctx.scope,
				Variable {
					name = id.name,
					type = val_types[i],
					ident = inner,
					flags = flags,
				},
			)
		}
		typecheck_branch(ctx, d.body)
		if !loop.broken do mark_unreachable(ctx)
	case ^ast.Branch_Stmt:
		if d.tok.kind != .Break && d.tok.kind != .Continue {
			ty = error(ctx, node, "TODO: %v", d.tok.text)
			break match
		}
		loop := find_loop(ctx, d.label, d.tok.kind == .Continue)
		if loop == nil {
			error(ctx, node, "no matchin loop for the control")
		} else {
			if d.tok.kind == .Break && (ctx.reachable == nil || ctx.reachable^) {
				loop.broken = true
			}
			mark_unreachable(ctx)
		}
		ty = &VOID
	case ^ast.Paren_Expr:
		ty = typecheck(ctx, prop, d.expr)
	case ^ast.Ternary_When_Expr:
		cond := typecheck_eval_as(ctx, d.cond, .Bool)
		if cond.type != .Bool do break match
		ty = typecheck(ctx, prop, cond.int != 0 ? d.x : d.y)
	case ^ast.Ternary_If_Expr:
		expect_boolean(ctx, d.cond)
		x := typecheck(ctx, prop, d.x)
		typecheck_as(ctx, x.type, d.y)
		ty = tmeta(ctx, x.type)
	case ^ast.Type_Cast:
		if d.tok.kind == .Cast {
			dst := emit_type(ctx, d.type)
			src := typecheck(ctx, {}, d.expr)
			ty = typecheck_conversion(ctx, node, dst, src)
			break match
		}
		if d.tok.kind != .Transmute {
			ty = error(ctx, node, "TODO: %v", d.tok.text)
			break match
		}
		dst := emit_type(ctx, d.type)
		src := typecheck(ctx, {}, d.expr)
		if type_size(dst) != type_size(src.type) {
			ty = error(
				ctx,
				node,
				"can not transmute %v (%v bytes) into %v (%v bytes)",
				src.type,
				type_size(src.type),
				dst,
				type_size(dst),
			)
			break match
		}
		ty = tmeta(ctx, dst)
	case ^ast.Ident:
		meta := new(Ident_Meta, ctx.types.allocator)
		defer {
			assert(ty != nil)
			assert(ty != &VOID)
			set_ident_meta(d, meta)
		}

		fmt.assertf(len(d.name) != 0, "%v %#v", get_ident_meta(d), d)

		#reverse for &var, i in ctx.scope {
			if var.name == d.name {
				if .Shader_Uniform in var.flags && !prop.field_access {
					ty = error(
						ctx,
						node,
						"shader uniforms may only be accessed through their fields",
					)
					break match
				}

				if prop.referencing {
					var.flags |= {.Referenced}
				}
				meta.kind = .Local
				meta.index = i

				if decl, ok := var.idx.(^Decl); ok {
					res := typecheck_decl(ctx, ctx.module, decl)
					ctx.scope[i].type = res.type
					meta.kind = .Const
					if res.type == .Invalid_Type {
						ty = error(ctx, node, "accessing an invalid constant declaration")
						break match
					}
					ty = integrate_inferrence(ctx, ctx.module, decl, prop.inferred_ty)
					meta.lit = ty.lit
					break match
				}

				if lit, ok := var.idx.(Lit); ok {
					meta.kind = .Const
					meta.lit = lit
					ty = tcmeta(ctx, var.type, lit)
					break match
				}

				lvalue = .Immutable not_in var.flags
				ty = tmeta(ctx, var.type)
				break match
			}
		}

		for entry, i in ctx.poly_types {
			if entry.name == d.name {
				meta.kind = .Poly
				meta.index = i
				ty = new_clone(entry.meta, ctx.types.allocator)
				break match
			}
		}

		if mid, ok := ctx.modules[ctx.module].imports[d.name]; ok {
			meta.kind = .Module
			ty = module_meta(ctx, Module_ID(mid))
			break match
		}

		if decl, ok := find_module_decl(ctx, ctx.module, d.name); ok {
			meta.kind = .Decl
			meta.decl = decl
			res := integrate_inferrence(ctx, ctx.module, decl, prop.inferred_ty)
			if !decl.is_mutable {
				meta.kind = .Const
				meta.value = i64(res.int)
			} else {
				lvalue = true
			}
			ty = res
			break match
		}

		if d.name == "false" || d.name == "true" {
			meta.kind = .Const
			meta.value = i64(d.name == "true")
			bool_ty :=
				strip_named(prop.inferred_ty) == .Bool ? prop.inferred_ty : .Bool
			ty = tcmeta(ctx, bool_ty, {int = i128(meta.value)})
			ty.untyped = true
			break match
		}

		if d.name == "nil" {
			if prop.inferred_ty == .Void {
				ty = error(ctx, node, "can not infer the type of nil")
				break match
			}
			if !is_of(prop.inferred_ty, ^Union) &&
			   !is_of(prop.inferred_ty, ^Slice) &&
			   !is_data_pointer(prop.inferred_ty) &&
			   !is_of(prop.inferred_ty, ^Proc_Type) {
				ty = error(ctx, d, "TODO: suport materializing %v", prop.inferred_ty)
				break match
			}

			meta.kind = .Nil
			ty, lvalue = global_zero(ctx, prop)
			break match
		}

		for name, kind in TYPE_NAMES {
			if name == d.name {
				meta.kind = .Builtin
				ty = tpmeta(ctx, kind)
				break match
			}
		}

		ty = error(ctx, node, "undeclared identifier %q", d.name)
	case ^ast.Call_Expr:
		if directive, ok := d.expr.derived.(^ast.Basic_Directive); ok {
			ty = typecheck_directive(ctx, prop, d, directive)
			break match
		}
		bprc := get_builtin_proc(d.expr)
		switch bprc {
		case .nil:
		case .len:
			args := expect_args(ctx, node, d.args, 1, &ty) or_break match
			arg_ty := typecheck(ctx, {}, args[0])
			#partial switch t in unpack_type(arg_ty.type) {
			case ^Array:
				ty = tcmeta(ctx, .Int, {int = i128(t.len)})
				break match
			case String_Type:
				if arg_ty.known {
					if arg_ty.lvalue {
						ty = global_load(ctx, global_field(ctx, arg_ty, .Int, 8))
					} else {
						ty = tcmeta(
							ctx,
							.Int,
							{int = i128(len(constant_string(ctx, arg_ty)))},
						)
					}
				} else {
					ty = tmeta(ctx, .Int)
				}
				break match
			case ^Slice:
				ty = tmeta(ctx, .Int)
				if arg_ty.known {
					ty = global_load(ctx, global_field(ctx, arg_ty, .Int, 8))
				}
				break match
			}
			ty = error(ctx, args[0], "can not take the len of a %v", arg_ty.type)
			break match
		case .raw_data:
			args := expect_args(ctx, node, d.args, 1, &ty) or_break match
			arg_ty := typecheck(ctx, {}, args[0])
			if should_be_known && arg_ty.known {
				ty = global_raw_data(ctx, node, arg_ty)
				break match
			}

			#partial switch t in unpack_type(arg_ty.type) {
			case ^Slice:
				ty = tmeta(ctx, intern_multi_pointer(ctx, t.elem))
				break match
			case String_Type:
				ty = tmeta(ctx, intern_multi_pointer(ctx, .U8))
				break match
			case Pointer:
				if nt, ok := unpack_type(t^).(^Array); ok {
					ty = tmeta(ctx, intern_multi_pointer(ctx, nt.elem))
					break match
				}
			}
			ty = error(
				ctx,
				args[0],
				"can not take the raw_data of a %v",
				arg_ty.type,
			)
			break match
		case .size_of, .align_of:
			args := expect_args(ctx, node, d.args, 1, &ty) or_break match
			tp := emit_type(ctx, args[0])
			ty = tcmeta(
				ctx,
				prop.inferred_ty != .Void ? prop.inferred_ty : .Int,
				{int = i128(bprc == .size_of ? type_size(tp) : type_align(tp))},
			)
			break match
		case .card:
			args := expect_args(ctx, node, d.args, 1, &ty) or_break match
			set := typecheck(ctx, {}, args[0])
			_ = unwrap_type(
				ctx,
				args[0],
				set.type,
				^Bit_Set,
				"can not take the card of a %v",
				&ty,
			) or_break match
			ty = tmeta(ctx, .Int)
			if set.known {
				ty = tcmeta(
					ctx,
					.Int,
					{int = i128(intrinsics.count_ones(u64(set.uint)))},
				)
			}
			break match
		}

		callee := typecheck(ctx, {}, d.expr)

		sig: ^Proc_Type
		proc_id: Proc_ID
		#partial switch v in unpack_type(callee.type) {
		case ^Proc_Type:
			sig = v
			proc_id = callee.lit.procid
			if sig == nil && proc_id == 0 {
				ty = error(ctx, d.expr, "can not call this expression")
				break match
			}
		case Intrinsic_Type:
			switch callee.lit.intrinsic {
			case .syscall:
				for arg in d.args {
					typecheck_as(ctx, .Uintptr, arg)
				}
				ty = tmeta(ctx, .Uintptr)
				break match
			case .trap:
				expect_args(ctx, node, d.args, 0, &ty) or_break match
				break match
			case .simd_lanes_eq:
				args := expect_args(ctx, node, d.args, 2, &ty) or_break match
				a := typecheck(ctx, {}, args[0])
				typecheck_as(ctx, a.type, args[1])
				_ = unwrap_type(
					ctx,
					args[0],
					a.type,
					^Simd,
					"expected a #simd vector, found %v",
					&ty,
				) or_break match
				ty = tmeta(ctx, a.type)
				break match
			case .simd_extract_lsbs, .simd_extract_msbs:
				args := expect_args(ctx, node, d.args, 1, &ty) or_break match
				a := typecheck(ctx, {}, args[0])
				sd := unwrap_type(
					ctx,
					args[0],
					a.type,
					^Simd,
					"expected a #simd vector, found %v",
					&ty,
				) or_break match
				bytes := (sd.len + 7) / 8
				ty = tmeta(ctx, int_type_for_size(bytes))
				break match
			case .count_trailing_zeros, .count_ones:
				args := expect_args(ctx, node, d.args, 1, &ty) or_break match
				a := typecheck(ctx, {inferred_ty = prop.inferred_ty}, args[0])
				if !in_set(a.type, INTEGER_TYPES) {
					ty = error(ctx, args[0], "expected an integer, found %v", a.type)
					break match
				}
				if is_wide(a.type) {
					ty = error(
						ctx,
						args[0],
						"TODO: %v of %v",
						callee.lit.intrinsic,
						a.type,
					)
					break match
				}
				ty = tmeta(ctx, a.type)
				break match
			case .fixed_point_mul:
				args := expect_args(ctx, node, d.args, 3, &ty) or_break match
				a := typecheck(ctx, {inferred_ty = prop.inferred_ty}, args[0])
				typecheck_as(ctx, a.type, args[1])
				scale := typecheck_as(ctx, .Uint, args[2])
				if !in_set(a.type, UNSIGNED_TYPES) || is_wide(a.type) {
					ty = error(ctx, args[0], "TODO: fixed_point_mul of %v", a.type)
					break match
				}
				bits := u64(type_size(a.type) * 8)
				if !scale.known || scale.uint == 0 || scale.uint > u128(bits) {
					ty = error(ctx, args[2], "expected a constant scale in 1..=%v", bits)
					break match
				}
				ty = tmeta(ctx, a.type)
				break match
			case .simd_reduce_add_bisect:
				args := expect_args(ctx, node, d.args, 1, &ty) or_break match
				a := typecheck(ctx, {}, args[0])
				sd := unwrap_type(
					ctx,
					args[0],
					a.type,
					^Simd,
					"expected a #simd vector, found %v",
					&ty,
				) or_break match
				ty = tmeta(ctx, sd.elem)
				break match
			case .volatile_load, .volatile_store:
				is_store := callee.lit.intrinsic == .volatile_store
				args := expect_args(
					ctx,
					node,
					d.args,
					1 + int(is_store),
					&ty,
				) or_break match
				p := typecheck(ctx, {}, args[0])
				ptr := unwrap_type(
					ctx,
					args[0],
					p.type,
					Pointer,
					"expected a pointer, found %v",
					&ty,
				) or_break match
				elem := ptr^

				dt := type_to_dt(elem)
				if (dt not_in bac.INT_DTS && dt not_in bac.FLOAT_DTS) ||
				   is_wide(elem) {
					ty = error(ctx, args[0], "TODO: volatile access of %v", elem)
					break match
				}

				if is_store {
					typecheck_as(ctx, elem, args[1])
					ty = &VOID
				} else {
					ty = tmeta(ctx, elem)
				}
				break match
			case .atomic_thread_fence ..= .atomic_compare_exchange_weak_explicit:
				info := ATOMIC_INTRINSICS[callee.lit.intrinsic]
				args := expect_args(
					ctx,
					node,
					d.args,
					info.operands + info.orders,
					&ty,
				) or_break match

				elem := Type.Void
				if info.operands != 0 {
					p := typecheck(ctx, {}, args[0])
					ptr := unwrap_type(
						ctx,
						args[0],
						p.type,
						Pointer,
						"expected a pointer, found %v",
						&ty,
					) or_break match
					elem = ptr^

					if type_to_dt(elem) not_in bac.INT_DTS || is_wide(elem) {
						ty = error(ctx, args[0], "TODO: atomics on %v", elem)
						break match
					}
					arithmetic := info.kind == .Rmw && info.op != .Exchange
					if arithmetic && !in_set(elem, INTEGER_TYPES) {
						ty = error(ctx, args[0], "expected an integer, found %v", elem)
						break match
					}

					for arg in args[1:info.operands] {
						typecheck_as(ctx, elem, arg)
					}
				}

				for arg in args[info.operands:] {
					order := typecheck_as(ctx, atomic_order_type(ctx), arg)
					if order.type != .Invalid_Type && !order.known {
						ty = error(ctx, arg, "expected a constant memory order")
						break match
					}
				}

				ty =
					info.kind == .Fence || info.kind == .Store ? &VOID : tmeta(ctx, elem)
				break match
			}
		case Module_Type:
			ty = error(ctx, d.expr, "can not call a module")
			break match
		case Typeid_Type:
			dst := callee.lit.typeida
			if t, ok := unpack_type(dst).(^Struct); ok && len(t.param_names) != 0 {
				// a distinct of a generic is rejected, so only its declaration
				// can wrap it
				generic := unpack_type_raw(dst).(^Named)
				if len(d.args) != len(t.param_names) {
					ty = error(
						ctx,
						node,
						"expected %v type arguments, found %v",
						len(t.param_names),
						len(d.args),
					)
					break match
				}
				args := make([]Type, len(d.args))
				for arg, i in d.args {
					args[i] = emit_type(ctx, arg)
				}
				ty = tpmeta(ctx, instantiate_struct(ctx, node, generic, args))
				break match
			}

			expect_args(ctx, d, d.args, 1, &ty) or_break match
			if t, ok := unpack_type(dst).(^Simd); ok {
				src := typecheck(ctx, {inferred_ty = t.elem}, d.args[0])
				if !is_of(src.type, ^Simd) {
					expect(ctx, d.args[0], src, t.elem)
					ty = tmeta(ctx, dst)
					break match
				}
				ty = typecheck_conversion(ctx, node, dst, src)
				break match
			}
			inferred :=
				is_num_lit(d.args[0]) && in_set(dst, NUMBER_TYPES) ? dst : .Void
			src := typecheck(ctx, {inferred_ty = inferred}, d.args[0])
			ty = typecheck_conversion(ctx, node, dst, src)
			break match
		case:
			ty = error(ctx, d.expr, "can not call a %v", callee.type)
			break match
		}

		if sig != nil && len(d.args) == 1 && len(d.args) != len(sig.params) {
			typecheck(ctx, {}, d.args[0])
			_, ty = destructured_sig(ctx, d.args[0], len(sig.params))
			if ty != nil do break match
			inner_sig, _ := call_sig(ctx, d.args[0])
			for param, i in sig.params {
				expect(ctx, d.args[0], tmeta(ctx, inner_sig.rets[i]), param)
			}
		} else {
			prc := ctx.procs[proc_id]
			if prc.sig == nil && proc_id != 0 {
				assert(len(prc.polys) == 0)

				prev_polys := len(ctx.poly_types)
				// the signature belongs to where the proc is declared, not to the caller
				caller := ctx.prc_id

				ar_params := preprocess_list(prc.lit.type.params)

				params := make([]Type, len(ar_params))

				if len(d.args) != len(params) {
					ty = error(
						ctx,
						node,
						"expected %v arguments, found %v",
						len(params),
						len(d.args),
					)
					break match
				}

				last_type := Type.Void
				for param_ast, i in ar_params {
					inferred_ty := Type.Void

					if param_ast.type == nil {
						inferred_ty = last_type
					} else if !has_polys(ctx, param_ast.type) {
						// the type can name the polymorphic parameters bound so
						// far, and each evaluation of a type literal makes a new
						// type, so the calls agreeing on them share one
						bound := ctx.poly_types.meta[prev_polys:len(ctx.poly_types)]
						key := Param_Type_Key {
							prc   = proc_id,
							index = i,
							polys = string(mem.slice_data_cast([]u8, bound)),
						}
						cached, is_cached := ctx.param_types[key]
						if is_cached {
							inferred_ty = cached
						} else {
							ast := ast.clone(param_ast.type)
							ctx.prc_id = prc.parent
							inferred_ty = emit_type(ctx, ast)
							ctx.prc_id = caller
							key.polys = strings.clone(key.polys, ctx.types.allocator)
							ctx.param_types[key] = inferred_ty
						}
					}

					res: ^Check_Meta
					if param_ast.is_const {
						res = typecheck_eval(ctx, {inferred_ty = inferred_ty}, d.args[i])
						entry := Poly_Entry{param_ast.name.name, res^}
						// the metas key the instances bytewise
						entry.meta.untyped = false
						append(&ctx.poly_types, entry)
					} else {
						res = typecheck(ctx, {inferred_ty = inferred_ty}, d.args[i])
						res = expect(ctx, d.args[i], res, inferred_ty)
					}

					if !extract_polys(
						ctx,
						&ctx.poly_types,
						{type = .Typeid, typeida = res.type},
						param_ast.type,
					) {
						ty = error(
							ctx,
							d.args[i],
							"can not infer the polymorphic parameters from %v",
							res.type,
						)
						break match
					}

					params[i] = inferred_ty
					if inferred_ty == .Void || param_ast.is_const do params[i] = res.type
					last_type = params[i]
				}

				names := ctx.poly_types.name[prev_polys:len(ctx.poly_types)]
				polys := ctx.poly_types.meta[prev_polys:len(ctx.poly_types)]
				if len(polys) == 0 {
					ty = error(
						ctx,
						d.expr,
						"the polymorphic parameters can not be inferred from the arguments",
					)
					break match
				}
				poly_bytes := string(mem.slice_data_cast([]u8, polys))
				key := Proc_Inst_Key{proc_id, poly_bytes}

				existing, ok := ctx.proc_insts[key]
				if !ok {
					name: strings.Builder
					name.buf.allocator = ctx.types.allocator
					append(&name.buf, prc.name)
					for slot in polys {
						if slot.type == .Typeid {
							fmt.sbprintf(&name, " %v", slot.lit.typeida)
						} else {
							fmt.sbprintf(&name, " =%v", slot.lit.int)
						}
					}
					prc.name = string(name.buf[:])
					{context.allocator = ctx.types.allocator
						prc.lit = ast.clone(prc.lit).derived.(^ast.Proc_Lit)}

					ar_rets := preprocess_list(
						prc.lit.type.results,
						broadcast_type = true,
					)

					rets := make([]Type, len(ar_rets))

					ctx.prc_id = prc.parent
					for ret, i in ar_rets {
						rets[i] = emit_type(ctx, ret.type)
					}
					ctx.prc_id = caller

					params = intern_type_slice(ctx, params)
					rets = intern_type_slice(ctx, rets)
					ptype := Proc_Type{params, rets}
					prc.sig = intern_proc_type(ctx, &ptype)

					names = slice.clone(names, ctx.types.allocator)
					polys = slice.clone(polys, ctx.types.allocator)
					prc.polys = soa_zip(name = names, meta = polys)
					key.polys = string(mem.slice_data_cast([]u8, polys))

					existing = Proc_ID(len(ctx.types.procs))
					append(&ctx.types.procs, prc)
					ctx.proc_insts[key] = existing
				}

				sig = ctx.procs[existing].sig

				resize(&ctx.poly_types, prev_polys)

				callee = new_clone(callee^, ctx.types.allocator)
				callee.type = pack_type(sig)
				callee.lit.procid = existing
				set_node_data(d.expr, callee)
			} else {
				args := expect_args(
					ctx,
					node,
					d.args,
					len(sig.params),
					&ty,
				) or_break match
				for param, i in sig.params {
					typecheck_as(ctx, param, args[i])
				}
			}
		}

		if sig == nil {
			ty = &INVALID
		} else if len(sig.rets) == 1 {
			ty = tmeta(ctx, sig.rets[0])
		} else {
			ty = &VOID
		}
	case ^ast.Return_Stmt:
		assert(ctx.prc_id != 0)
		prc := &ctx.procs[ctx.prc_id]
		mark_unreachable(ctx)
		if len(d.results) != len(prc.rets) {
			ty = error(
				ctx,
				node,
				"expected %v return values, found %v",
				len(prc.rets),
				len(d.results),
			)
			break match
		}
		for i in 0 ..< len(d.results) {
			typecheck_as(ctx, prc.rets[i], d.results[i])
		}
	case ^ast.Assign_Stmt:
		if len(d.rhs) == 1 && len(d.lhs) > 1 {
			typecheck(ctx, {}, d.rhs[0])
			if call, is_call := d.rhs[0].derived.(^ast.Call_Expr);
			   is_call && get_node_type(call.expr) == .Intrinsic {
				ty = error(ctx, node, "TODO: assigning the results of an intrinsic")
				break match
			}
			sig, err := destructured_sig(ctx, d.rhs[0], len(d.lhs))
			if err != nil {
				ty = err
				break match
			}
			for i in 0 ..< len(d.lhs) {
				if id, ok := d.lhs[i].derived.(^ast.Ident);
				   ok && id.name == "_" {continue}
				lhs_ty := typecheck(ctx, {}, d.lhs[i])
				if !lhs_ty.lvalue do return error(ctx, d.lhs[i], "cant assign to this")
				expect(ctx, d.lhs[i], lhs_ty, sig.rets[i])
			}
			ty = &VOID
			break match
		}

		if len(d.lhs) != len(d.rhs) {
			ty = error(
				ctx,
				node,
				"expected %v values, found %v",
				len(d.lhs),
				len(d.rhs),
			)
			break match
		}
		for i in 0 ..< len(d.lhs) {
			if id, ok := d.lhs[i].derived.(^ast.Ident); ok && id.name == "_" {
				typecheck(ctx, {}, d.rhs[i])
				continue
			}
			lhs_ty := typecheck(ctx, {}, d.lhs[i])
			if !lhs_ty.lvalue do return error(ctx, d.lhs[i], "cant assign to this")
			if is_of(lhs_ty.type, ^Union) {
				rhs_ty := typecheck(ctx, {}, d.rhs[i])
				expect(ctx, d.rhs[i], rhs_ty, lhs_ty.type)
				continue
			}
			rhs_ty := typecheck_as(ctx, lhs_ty.type, d.rhs[i])
			if _, bf, idx, ok := bit_field_selector(d.lhs[i]);
			   ok && d.op.kind == .Eq {
				bit_field_fits(ctx, d.rhs[i], bf.fields[idx], rhs_ty)
			}
			ty = valid_binop(ctx, lhs_ty.type, node, d.op.kind)
			if ty != nil do break match
			if call, ok := division_libcall(lhs_ty.type, d.op.kind); ok {
				require_libcall(ctx, node, call)
			}
		}
	case:
		ty = error(
			ctx,
			node,
			"TODO: %v",
			reflect.union_variant_typeid(node.derived),
		)
	}

	if ty == nil do ty = &VOID

	if should_be_known && !prop.referencing {
		ty = global_load(ctx, ty)
		lvalue = ty.lvalue
	}

	return
}

Var_Flag :: enum uintptr {
	Referenced,
	Immutable,
	Shader_Uniform,
}

Var_Flags :: bit_set[Var_Flag;uintptr]

// bit_field_selector finds the writes to a bit_field field, those can not
// go through an address since the field does not start at a byte
bit_field_selector :: proc(
	node: ^ast.Expr,
) -> (
	sel: ^ast.Selector_Expr,
	bf: ^Bit_Field,
	idx: int,
	ok: bool,
) {
	sel = ast.unparen_expr(node).derived.(^ast.Selector_Expr) or_return
	base_ty := get_node_type(sel.expr)
	if p, is_ptr := unpack_type(base_ty).(Pointer); is_ptr do base_ty = p^
	bf = unpack_type(base_ty).(^Bit_Field) or_return
	return sel, bf, get_node_data(sel.field, int), true
}

get_node_meta :: proc(node: ^ast.Node) -> ^Check_Meta {
	if node == nil do return &VOID
	return get_node_data(node, ^Check_Meta)
}

get_node_type :: proc(node: ^ast.Node) -> Type {
	return get_node_meta(node).type
}

get_node_vflags :: proc(node: ^ast.Node) -> Var_Flags {
	_ = node.derived.(^ast.Ident)
	return get_node_data(node, Var_Flags)
}

get_node_data :: proc(node: ^ast.Node, $T: typeid) -> T {
	return transmute(T)raw_data(node.end.file)
}

set_ident_meta :: proc(node: ^ast.Ident, value: ^Ident_Meta) {
	raw := (^runtime.Raw_Slice)(&node.name)
	raw.data = value
	raw.len = 0
}

get_ident_meta :: proc(node: ^ast.Ident) -> ^Ident_Meta {
	return transmute(^Ident_Meta)raw_data(node.name)
}

set_node_data :: proc(node: ^ast.Node, value: $T) {
	when T == Var_Flags {
		_ = node.derived.(^ast.Ident)
	}
	raw := (^runtime.Raw_Slice)(&node.end.file)
	raw.data = transmute(rawptr)value
	raw.len = 0
}

is_num_lit :: proc(node: ^ast.Node) -> bool {
	n := node
	for {
		if n == nil do return false
		#partial switch d in n.derived {
		case ^ast.Paren_Expr:
			n = d.expr
			continue
		case ^ast.Unary_Expr:
			if d.op.kind == .Sub || d.op.kind == .Add {
				n = d.expr
				continue
			}
			return false
		case ^ast.Basic_Lit:
			return d.tok.kind == .Integer || d.tok.kind == .Float
		}
		return false
	}
}

is_nil_lit :: proc(node: ^ast.Node) -> bool {
	n := node
	if p, ok := n.derived.(^ast.Paren_Expr); ok do n = p.expr
	id, ok := n.derived.(^ast.Ident)
	return ok && id.name == "nil"
}

is_of :: proc(vl: Type, $K: typeid) -> bool {
	_, ok := unpack_type(vl).(K)
	return ok
}

typecheck_sig :: proc(
	ctx: ^Gen_Ctx,
	prc: ^ast.Proc_Type,
) -> (
	ty: ^Proc_Type,
	concrete: bool,
) {
	context.allocator, _ = arna.scrath()

	lists := []^ast.Field_List{prc.params, prc.results}

	if has_polys(ctx, prc) do return

	typs := [2][]Type{}

	for list, j in lists {
		list := preprocess_list(list)
		tys := make([]Type, len(list))

		last_type := Type.Void
		for param, i in list {
			if param.type == nil {
				tys[i] = last_type
			} else {
				tys[i] = emit_type(ctx, param.type)
			}
			last_type = tys[i]
		}
		typs[j] = tys
	}

	sig := Proc_Type {
		params = intern_type_slice(ctx, typs[0]),
		rets   = intern_type_slice(ctx, typs[1]),
	}

	return intern_proc_type(ctx, &sig), true
}

typecheck_proc :: proc(
	ctx: ^Gen_Ctx,
	mid: Module_ID,
	name: string,
	prc: ^ast.Proc_Lit,
) -> Proc_ID {
	context.allocator, _ = arna.scrath()

	isig, _ := typecheck_sig(ctx, prc.type)

	assert(prc.type != nil)

	segment := name
	if segment == "" {
		full := unique_type_name(ctx, mid, ctx.prc_id, "anon")
		segment = full[strings.last_index_byte(full, '.') + 1:]
	}

	append(
		&ctx.procs,
		Proc {
			name = name,
			segment = segment,
			parent = ctx.prc_id,
			lit = prc,
			module = mid,
			file = ctx.file,
			file_id = ctx.file_id,
			sig = isig,
		},
	)

	clear(&ctx.poly_types)

	return Proc_ID(len(ctx.procs) - 1)
}

has_attribute :: proc(d: ^ast.Value_Decl, name: string) -> bool {
	for attr in d.attributes {
		for elem in attr.elems {
			if id, ok := elem.derived.(^ast.Ident); ok {
				if id.name == name do return true
			}
		}
	}
	return false
}

is_shader_entry :: proc(ctx: ^Gen_Ctx, prc: Proc) -> bool {
	name := ctx.entry_point != "" ? ctx.entry_point : "main"
	return(
		ctx.target.spec == &intel_xelp.SPEC &&
		prc.module == ctx.entry_module &&
		prc.name == name \
	)
}

shader_builtin :: proc(name: string) -> (kind: bac.Node_Type, ok: bool) {
	switch name {
	case "thread_id":
		return .Thread_Id, true
	case "lane_id":
		return .Lane_Id, true
	}
	return
}

is_shader_uniform :: proc(ctx: ^Gen_Ctx, node: ^ast.Node) -> bool {
	node := node
	for {
		if paren, ok := node.derived.(^ast.Paren_Expr); ok {
			node = paren.expr
			continue
		}
		break
	}
	id := node.derived.(^ast.Ident) or_return
	meta := get_ident_meta(id)
	return meta.kind == .Local && .Shader_Uniform in ctx.scope[meta.index].flags
}

is_shader_uniform_type :: proc(ty: Type) -> bool {
	#partial switch t in unpack_type(ty) {
	case Pointer, Multi_Pointer:
		return true
	case ^Enum:
		return is_shader_uniform_type(t.backing)
	case ^Bit_Set:
		return is_shader_uniform_type(t.underlying)
	case ^Bit_Field:
		return is_shader_uniform_type(t.backing)
	}
	return in_set(
		ty,
		{.I32, .U32, .I64, .U64, .Int, .Uint, .Uintptr, .Rawptr, .F32},
	)
}

typecheck_program :: proc(ctx: ^Gen_Ctx) {
	ctx.stack_top = get_stack_pointer()

	ctx.poly_types.allocator = ctx.types.allocator

	@(static) stt: ast.Proc_Lit
	append(&ctx.procs, Proc{lit = &stt})
	append(&ctx.globals, Global_Data{})

	for mid in 0 ..< len(ctx.modules) {
		ctx.module = Module_ID(mid)
		mod := &ctx.modules[mid]

		for &decl in mod.decl_idx {
			if decl.hash == 0 do break
			if !decl_enabled(ctx, ctx.module, &decl.id) do continue

			typecheck_decl(ctx, ctx.module, &decl.id)
		}

		for i in 0 ..< mod.file_count {
			ctx.file_id = File_ID(mod.file_start + i)
			ctx.file = &ctx.files[ctx.file_id]
			typecheck_package_stmts(ctx, ctx.file.decls[:])
		}
	}

	has_shader_entry := false
	for i := 1; i < len(ctx.procs); i += 1 {
		prc := ctx.procs[i]
		if prc.sig == nil || prc.hidden do continue

		ctx.prc_id = auto_cast i
		ctx.module = prc.module
		ctx.file = prc.file
		ctx.file_id = prc.file_id
		ctx.mems.scratch.pos = 0
		ctx.scope = make([dynamic]Variable, arna.allocator(&ctx.mems.scratch))

		clear(&ctx.poly_types)
		for e in prc.polys {
			append(&ctx.poly_types, e)
		}

		shader_entry := is_shader_entry(ctx, prc)
		has_shader_entry |= shader_entry
		has_uniforms := false
		shader_param_count := 0

		pparams := preprocess_list(prc.lit.type.params, ctx.scope.allocator)

		for par, j in prc.params {
			asta := pparams[j]
			name := asta.name
			if par == .Void do continue

			if asta.is_const do continue
			flags := Var_Flags{.Immutable}
			if shader_entry {
				if _, builtin := shader_builtin(name.name); builtin {
					if par != .U32 {
						error(ctx, asta.name, "shader builtin %q must have type u32", name)
					}
				} else if uniform, ok := unpack_type(par).(^Struct); ok {
					if has_uniforms {
						error(
							ctx,
							asta.name,
							"a shader entrypoint accepts at most one uniform struct",
						)
					}
					has_uniforms = true
					flags |= {.Shader_Uniform}
					if uniform.custom_layout {
						error(
							ctx,
							asta.name,
							"shader uniforms require a struct with natural layout",
						)
					}
					for field in uniform.fields {
						if !is_shader_uniform_type(field.ty) {
							error(
								ctx,
								asta.name,
								"uniform field %q requires a 32-bit scalar or 64-bit integer/pointer, found %v",
								field.name,
								field.ty,
							)
						}
					}
					shader_param_count += (uniform.size + 31) / 32
				} else {
					shader_param_count += 1
				}
			}

			append(&ctx.scope, Variable{name = name.name, type = par, flags = flags})
		}

		if shader_entry && shader_param_count > 8 {
			error(ctx, prc.lit.type.params, "shader inputs exceed eight registers")
		}

		if prc.lit.body == nil do continue

		if typecheck_branch(ctx, prc.lit.body) && prc.lit.type.results != nil {
			error(ctx, prc.lit.type.results, "expected return value")
		}
	}

	if ctx.target.spec == &intel_xelp.SPEC && !has_shader_entry {
		file := &ctx.files[ctx.modules[ctx.entry_module].file_start]
		name := ctx.entry_point != "" ? ctx.entry_point : "main"
		error(ctx, file.pkg_decl, "missing shader entrypoint %q", name)
	}
}

typecheck_branch :: #force_inline proc(
	ctx: ^Gen_Ctx,
	node: ^ast.Node,
) -> (
	reachable: bool,
) {
	reachable = ctx.reachable == nil || ctx.reachable^
	prev := begin_branch(ctx, &reachable)
	typecheck(ctx, {}, node)
	end_branch(ctx, prev)
	return
}

typecheck_clause :: proc(
	ctx: ^Gen_Ctx,
	stmts: []^ast.Stmt,
) -> (
	reachable: bool,
) {
	reachable = ctx.reachable == nil || ctx.reachable^
	prev := begin_branch(ctx, &reachable)
	for stmt in stmts do typecheck(ctx, {}, stmt)
	end_branch(ctx, prev)
	return
}

begin_branch :: proc(ctx: ^Gen_Ctx, branch: ^bool) -> (prev: ^bool) {
	prev = ctx.reachable
	ctx.reachable = transmute(^bool)branch
	return
}

end_branch :: proc(ctx: ^Gen_Ctx, prev: ^bool) {
	ctx.reachable = prev
}

@(deferred_in_out = pop_scope)
push_scope :: proc(ctx: ^Gen_Ctx) -> int {
	return len(ctx.scope)
}

pop_scope :: proc(ctx: ^Gen_Ctx, prev: int) {
	for var in ctx.scope[prev:] do set_node_data(var.ident, var.flags)
	resize(&ctx.scope, prev)
}

mark_unreachable :: proc(ctx: ^Gen_Ctx) {
	// constant expressions are evaluated outside of any proc body
	if ctx.reachable == nil do return
	ctx.reachable^ = false
}

src_of :: proc(f: ast.File, node: ^ast.Node) -> string {
	if node == nil do return ""
	return f.src[node.pos.offset:node.end.offset]
}

add_global :: proc(ctx: ^Gen_Ctx, bytes: []u8, align: int) -> u32 {
	idx := u32(len(ctx.globals))
	append(
		&ctx.globals,
		Global_Data {
			bytes = bytes,
			align = align,
			relocs = make([dynamic]Global_Reloc, ctx.types.allocator),
		},
	)
	return idx
}

find_loop :: proc(
	ctx: ^Gen_Ctx,
	label: ^ast.Node,
	skip_blocks := false,
) -> ^Loop_State {
	label := src_of(ctx.file^, label)

	loop := ctx.loop
	for ; loop != nil; loop = loop.parent {
		if skip_blocks && loop.block != nil do continue
		if loop.label == label || label == "" {
			break
		}
	}

	return loop
}

simd_lane_of :: proc(simd_ty: Type) -> bac.Lane_Type {
	return(
		bac.lane_from_dt(type_to_dt(simd_ty)) or_else panic(
			"wrong simd lane type",
		) \
	)
}

valid_binop :: proc(
	ctx: ^Gen_Ctx,
	ty: Type,
	node: ^ast.Node,
	tok: tokenizer.Token_Kind,
) -> ^Check_Meta {
	if tok == .Eq do return nil
	_, _, _, _, ok := tok_to_binop(ty, tok)
	if ok do return nil
	return error(ctx, node, "operator %v not supported for %v", tok, ty)
}

tok_to_binop :: proc(
	ty: Type,
	tok: tokenizer.Token_Kind,
) -> (
	kind: bac.Bin_Op,
	name: string,
	lane: bac.Lane_Type,
	not_rhs: bool,
	ok: bool,
) {
	ty := ty
	has_lane := false
	if e, eok := unpack_type(ty).(^Enum); eok do ty = e.backing
	if bf, bok := unpack_type(ty).(^Bit_Field); bok {
		if tok != .Cmp_Eq && tok != .Not_Eq do return
		ty = bf.backing
	}
	if s, sok := unpack_type(ty).(^Simd); sok {
		ty = s.elem
		lane = simd_lane_of(s.elem)
		has_lane = true
	}
	ty = strip_named(ty)

	if type_to_dt(ty) == .Void && !in_set(ty, WIDE_TYPES) {
		return
	}

	Op_Info :: struct {
		kind: bac.Bin_Op,
		name: string,
	}

	@(static, rodata)
	SIGNED_TABLE := #partial [tokenizer.Token_Kind]Op_Info {
		.Add        = {.Add, "add"},
		.Add_Eq     = {.Add, "adde"},
		.Sub        = {.Sub, "sub"},
		.Sub_Eq     = {.Sub, "sube"},
		.Mul        = {.Mul, "mul"},
		.Mul_Eq     = {.Mul, "mule"},
		.Cmp_Eq     = {.Eq, "eq"},
		.Not_Eq     = {.Ne, "ne"},
		.Lt         = {.Lt, "lt"},
		.Lt_Eq      = {.Le, "le"},
		.Gt         = {.Gt, "gt"},
		.Gt_Eq      = {.Ge, "ge"},
		.Quo        = {.Div, "div"},
		.Quo_Eq     = {.Div, "dive"},
		.Mod        = {.Rem, "rem"},
		.Mod_Eq     = {.Rem, "reme"},
		.And        = {.And, "and"},
		.And_Eq     = {.And, "ande"},
		.Or         = {.Or, "or"},
		.Or_Eq      = {.Or, "ore"},
		.Xor        = {.Xor, "xor"},
		.Xor_Eq     = {.Xor, "xore"},
		.And_Not    = {.And, "andn"},
		.And_Not_Eq = {.And, "andne"},
		.Shl        = {.Shl, "shl"},
		.Shl_Eq     = {.Shl, "shle"},
		.Shr        = {.Shr, "shr"},
		.Shr_Eq     = {.Shr, "shre"},
	}

	@(static, rodata)
	UNSIGNED_TABLE := #partial [tokenizer.Token_Kind]Op_Info {
		.Lt     = {.U_Lt, "ltu"},
		.Lt_Eq  = {.U_Le, "leu"},
		.Gt     = {.U_Gt, "gtu"},
		.Gt_Eq  = {.U_Ge, "geu"},
		.Quo    = {.U_Div, "divu"},
		.Quo_Eq = {.U_Div, "diveu"},
		.Mod    = {.U_Rem, "remu"},
		.Mod_Eq = {.U_Rem, "remeu"},
		.Shr    = {.U_Shr, "shru"},
		.Shr_Eq = {.U_Shr, "shreu"},
	}

	@(static, rodata)
	FLOAT_TABLE := #partial [tokenizer.Token_Kind]Op_Info {
		.Add    = {.Add, "fadd"},
		.Add_Eq = {.Add, "fadde"},
		.Sub    = {.Sub, "fsub"},
		.Sub_Eq = {.Sub, "fsube"},
		.Mul    = {.Mul, "fmul"},
		.Mul_Eq = {.Mul, "fmule"},
		.Quo    = {.Div, "fdiv"},
		.Quo_Eq = {.Div, "fdive"},
		.Cmp_Eq = {.Eq, "feq"},
		.Not_Eq = {.Ne, "fne"},
		.Lt     = {.Lt, "flt"},
		.Lt_Eq  = {.Le, "fle"},
		.Gt     = {.Gt, "fgt"},
		.Gt_Eq  = {.Ge, "fge"},
	}

	@(static, rodata)
	ALLOWED_SIMD := #partial [bac.Lane_Type]bit_set[bac.Bin_Op] {
		.I8 ..= .I64 = {.Add, .Sub, .And, .Xor, .Or},
	}

	// the subset comparisons are lowered around the difference of the sets
	@(static, rodata)
	BIT_SET_TABLE := #partial [tokenizer.Token_Kind]Op_Info {
		.Add        = {.Or, "or"},
		.Add_Eq     = {.Or, "ore"},
		.Or         = {.Or, "or"},
		.Or_Eq      = {.Or, "ore"},
		.Sub        = {.And, "andn"},
		.Sub_Eq     = {.And, "andne"},
		.And_Not    = {.And, "andn"},
		.And_Not_Eq = {.And, "andne"},
		.And        = {.And, "and"},
		.And_Eq     = {.And, "ande"},
		.Xor        = {.Xor, "xor"},
		.Xor_Eq     = {.Xor, "xore"},
		.Cmp_Eq     = {.Eq, "eq"},
		.Not_Eq     = {.Ne, "ne"},
		.Lt         = {.And, "subs"},
		.Lt_Eq      = {.And, "subs"},
		.Gt         = {.And, "sups"},
		.Gt_Eq      = {.And, "sups"},
	}

	NOT_RHS :: bit_set[tokenizer.Token_Kind]{.And_Not, .And_Not_Eq}
	BIT_SET_NOT_RHS :: NOT_RHS + {.Sub, .Sub_Eq, .Lt, .Lt_Eq, .Gt, .Gt_Eq}

	info: Op_Info
	not_rhs = tok in NOT_RHS

	if is_of(ty, ^Bit_Set) {
		info = BIT_SET_TABLE[tok]
		not_rhs = tok in BIT_SET_NOT_RHS
	} else if ty in FLOAT_TYPES {
		info = FLOAT_TABLE[tok]
	} else {
		info = SIGNED_TABLE[tok]
		uinfo := UNSIGNED_TABLE[tok]
		if ty in UNSIGNED_TYPES && uinfo.kind != {} {
			info = uinfo
		}
	}

	valid := int(info.kind) != 0
	valid &= !has_lane || (info.kind in ALLOWED_SIMD[lane] && !not_rhs)

	return info.kind, info.name, lane, not_rhs, valid
}

division_libcall :: proc(
	ty: Type,
	op: tokenizer.Token_Kind,
) -> (
	call: Libcall,
	ok: bool,
) {
	is_mod := op == .Mod || op == .Mod_Eq
	if !is_wide(ty) || !is_mod && op != .Quo && op != .Quo_Eq do return
	signed := in_set(constant_base_type(ty), SIGNED_TYPES)
	return Libcall(int(Libcall.udivti3) + int(signed) + 2 * int(is_mod)), true
}

float_libcall :: proc(dst, src: Type) -> (call: Libcall, ok: bool) {
	to_float := in_set(dst, FLOAT_TYPES)
	float, wide := to_float ? dst : src, to_float ? src : dst
	if !is_wide(wide) || !in_set(float, FLOAT_TYPES) do return

	base := to_float ? Libcall.floattidf : .fixdfti
	unsigned := in_set(constant_base_type(wide), UNSIGNED_TYPES)
	is_f32 := strip_named(float) == .F32
	return Libcall(int(base) + int(unsigned) + 2 * int(is_f32)), true
}

require_libcall :: proc(ctx: ^Gen_Ctx, node: ^ast.Node, call: Libcall) {
	if ctx.libcalls[call] != 0 do return

	if ctx.target.spec == &wasm.SPEC {
		error(
			ctx,
			node,
			"TODO: this 128-bit operation calls __%v from libgcc, wasm can not link it",
			call,
		)
		return
	}

	@(static, rodata)
	SIGS := [Libcall]struct {
		param, ret: Type,
	} {
		.udivti3     = {.U128, .U128},
		.divti3      = {.I128, .I128},
		.umodti3     = {.U128, .U128},
		.modti3      = {.I128, .I128},
		.floattidf   = {.I128, .F64},
		.floatuntidf = {.U128, .F64},
		.floattisf   = {.I128, .F32},
		.floatuntisf = {.U128, .F32},
		.fixdfti     = {.F64, .I128},
		.fixunsdfti  = {.F64, .U128},
		.fixsfti     = {.F32, .I128},
		.fixunssfti  = {.F32, .U128},
	}

	sig := SIGS[call]
	params := []Type{sig.param, sig.param}
	param_count := call <= .modti3 ? 2 : 1

	append(
		&ctx.procs,
		Proc {
			name = fmt.aprintf("__%v", call, allocator = ctx.types.allocator),
			hidden = true,
			lit = new_clone(
				ast.Proc_Lit{type = new(ast.Proc_Type, ctx.types.allocator)},
				ctx.types.allocator,
			),
			sig = intern_proc_type(
				ctx,
				&{
					params = intern_type_slice(ctx, params[:param_count]),
					rets = intern_type_slice(ctx, {sig.ret}),
				},
			),
		},
	)
	ctx.libcalls[call] = Proc_ID(len(ctx.procs) - 1)
}

extract_var_ident :: proc(
	ctx: ^Gen_Ctx,
	name: ^ast.Node,
) -> (
	^ast.Ident,
	bool,
) {
	ident, ok := name.derived.(^ast.Ident)
	if !ok {
		error(ctx, name, "expected identifier")
		return nil, false
	}
	return ident, true
}

Global_Init :: struct {
	prev_offset: u32,
	root_ty:     Type,
	using prop:  Ty_Propagation,
}

gi_init :: proc(
	ctx: ^Gen_Ctx,
	prop: Ty_Propagation,
	ty: Type,
) -> (
	res: Global_Init,
) {
	res.prop = prop
	res.prev_offset = prop.dest.offset
	res.root_ty = res.inferred_ty

	uni: ^Union
	tag: int
	if ty != .Void {
		res.root_ty = ty
		ok: bool
		if uni, ok = unpack_type(res.inferred_ty).(^Union); ok {
			type_ensure_layout(res.inferred_ty)
			if tag, ok = slice.linear_search(uni.variants, ty); ok {
				tag += 1
				res.root_ty = res.inferred_ty
			}
		}
		res.inferred_ty = ty
	}

	if ctx.eval_depth > 0 && res.dest.dest.idx == 0 {
		size := type_size(res.root_ty)
		align := type_align(res.root_ty)
		res.dest.dest = {
			add_global(ctx, make([]u8, size, ctx.types.allocator), align),
			0,
		}
	}

	if ctx.eval_depth > 0 && uni != nil && tag != 0 {
		gi_set_offset(&res, uni.tag_offset)
		gi_ensure_stored(
			ctx,
			res,
			&Check_Meta{type = uni.tag_ty, known = true, lit = {int = i128(tag)}},
		)
		gi_set_offset(&res, 0)
	}

	return
}

gi_set_offset :: proc(prop: ^Global_Init, #any_int rel: u32) {
	prop.dest.offset = prop.prev_offset + rel
}

gi_ensure_stored :: proc(ctx: ^Gen_Ctx, prop: Global_Init, res: ^Check_Meta) {
	if ctx.eval_depth == 0 || res.type == .Invalid_Type || prop.dest.idx == 0 do return

	assert(res.known)
	global_store(ctx, prop.dest.dest, res)
}

gi_end :: proc(
	ctx: ^Gen_Ctx,
	prop: Global_Init,
) -> (
	^Check_Meta,
	bool,
) #optional_ok {
	if prop.dest.dest.idx != 0 {
		return lcmeta(ctx, prop.root_ty, {prop.dest.dest.idx, prop.prev_offset}),
			true
	} else {
		return tmeta(ctx, prop.inferred_ty), true
	}
}

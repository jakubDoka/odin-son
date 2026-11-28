package bac_wasm_main

import jit ".."
import "../../bac"
import "../../utils/arna"
import "../typecheck"
import "base:runtime"
import "core:odin/ast"
import "core:odin/parser"
import "core:strings"

SOURCE_CAPACITY :: 1024 * 1024
OUTPUT_CAPACITY :: 16 * 1024 * 1024

@(export, link_name = "__ashrti3", linkage = "strong")
__ashrti3 :: proc "c" (a: i128, b: u32) -> i128 {
	bits :: 64

	ti_int :: struct #raw_union {
		using s: struct {
			lo, hi: u64,
		},
		all:     i128,
	}

	input, result: ti_int
	input.all = a
	hi := i64(input.hi)
	if b & bits != 0 {
		result.hi = u64(hi >> (bits - 1))
		result.lo = u64(hi >> (b - bits))
	} else if b == 0 {
		return a
	} else {
		result.hi = u64(hi >> b)
		result.lo = (input.hi << (bits - b)) | (input.lo >> b)
	}

	return result.all
}

@(export)
source_buffer: [SOURCE_CAPACITY]u8

@(export)
output_buffer: [OUTPUT_CAPACITY]u8

Status :: enum i32 {
	Success,
	Not_Initialized,
	Source_Too_Large,
	Parse_Error,
	Type_Error,
	Out_Of_Memory,
}

Compiler_State :: struct {
	types:       typecheck.Types,
	global:      typecheck.Global_Ctx,
	ctx:         jit.Gen_Ctx,
	source_size: int,
	output_size: int,
	initialized: bool,
}

state: Compiler_State

init_arenas :: proc() {
	state.types.mems.prc.reserved = 8 * 1024 * 1024
	state.types.mems.regalloc.reserved = 4 * 1024 * 1024
	state.types.mems.scratch.reserved = 2 * 1024 * 1024
	state.types.mems.code.reserved = 4 * 1024 * 1024
	state.types.mems.constants.reserved = 1024 * 1024
	state.types.mems.reloc.reserved = 2 * 1024 * 1024
	state.types.mems.sloc.reserved = 4 * 1024 * 1024
	state.types.mems.cfi.reserved = 2 * 1024 * 1024
	state.types.mems.dbg_loc.reserved = 2 * 1024 * 1024
	state.types.mems.type.reserved = 32 * 1024 * 1024

	typecheck.types_init(&state.types)
}

reset_arenas :: proc() {
	arna.reset(&arna.scratch[0], false)
	arna.reset(&arna.scratch[1], false)
	typecheck.types_reset(&state.types)
}

@(export)
compiler_init :: proc "c" (source_size: u32) -> Status {
	context = runtime.default_context()
	context.temp_allocator = context.allocator

	if source_size > SOURCE_CAPACITY {
		return .Source_Too_Large
	}

	if !state.initialized {
		runtime._startup_runtime()
		init_arenas()
		if state.types.mems.type.ptr == nil {
			return .Out_Of_Memory
		}

		allocator := context.allocator
		bac.init_custom_fmt()
		typecheck.init_type_fmt()
		context.allocator = allocator
		state.initialized = true
	} else {
		reset_arenas()
	}

	state.global = {}
	state.ctx = {}
	state.source_size = int(source_size)
	state.output_size = 0
	return .Success
}

init_single_file_program :: proc(ctx: ^jit.Gen_Ctx, file: ^ast.File) {
	ctx.files.allocator = ctx.types.allocator
	ctx.modules.allocator = ctx.types.allocator
	if file.pkg_name == "" do file.pkg_name = "main"
	append(&ctx.files, file^)
	append(&ctx.modules, typecheck.Module{name = file.pkg_name, file_count = 1})
	ctx.modules[0].imports.allocator = ctx.types.allocator
	ctx.modules[0].imports["intrinsics"] = typecheck.MODULE_INTRINSICS

	decls := make([dynamic]typecheck.Decl, ctx.types.allocator)
	typecheck.collect_decls(file^, &decls, 0)
	typecheck.module_add_decls(ctx, 0, decls[:])
}

set_output :: proc(out: ^[]u8, bytes: []u8) {
	out^ = out[:min(len(bytes), OUTPUT_CAPACITY)]
	copy(out^, bytes)
}

Target :: enum int {
	AMD64,
	Wasm,
	Arm64,
}

@(export)
compiler_compile_bufs :: proc "c" (
	target: Target,
	source: []u8,
	out: ^[]u8,
) -> Status {
	context = runtime.default_context()
	context.temp_allocator = context.allocator
	if !state.initialized {
		return .Not_Initialized
	}

	context.allocator = state.types.allocator
	context.temp_allocator = state.types.allocator
	state.output_size = 0

	file := ast.File {
		src      = string(source),
		fullpath = "input.odin",
	}
	parse := parser.Parser{}
	if !parser.parse_file(&parse, &file) {
		return .Parse_Error
	}

	diagnostics: strings.Builder
	diagnostics.buf.allocator = state.types.allocator

	tar := jit.TARGETS[jit.Target_ID(target)]

	state.ctx.types = &state.types
	state.ctx.global = &state.global
	state.ctx.target = tar
	state.ctx.errors = strings.to_writer(&diagnostics)
	defer state.ctx.errors = {}

	init_single_file_program(&state.ctx, &file)
	typecheck.typecheck_program(&state.ctx)
	if state.ctx.error_cnt > 0 {
		set_output(out, diagnostics.buf[:])
		return .Type_Error
	}

	emit_ctx := bac.Codegen_Emit_Ctx {
		lib_calls = {copy = {id = jit.MEMCPY_ID}, set = {id = jit.MEMSET_ID}},
	}
	level := jit.OPT_LEVELS[len(jit.OPT_LEVELS) - 1]
	for _, i in state.ctx.procs {
		jit.emit_proc(&state.ctx, i, level, &emit_ctx)
	}
	if .Inline in level.flags {
		jit.inline_and_optimize(&state.ctx, &emit_ctx)
	}

	output_arena := arna.init_from_buffer(out^[:])
	out^ = tar.emit(&state.ctx, arna.allocator(&output_arena))
	return .Success
}

@(export)
compiler_compile :: proc "c" (target: Target) -> Status {
	out := output_buffer[:]
	res := compiler_compile_bufs(target, source_buffer[:state.source_size], &out)
	state.output_size = len(out)
	return res
}

@(export)
compiler_output_size :: proc "c" () -> u32 {
	return u32(state.output_size)
}

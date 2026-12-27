#!/usr/bin/env bash

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE="$ROOT/test-programs/debug-info/main.odin"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

export ODIN_ROOT="${ODIN_ROOT:-$HOME/odin}"

if [ "$#" -gt 0 ]; then
	LEVELS=("$@")
else
	LEVELS=(none-quick none moderate-quick moderate all aggresive)
fi

for tool in odin zig gdb readelf objdump; do
	if ! command -v "$tool" >/dev/null; then
		echo "missing required tool: $tool" >&2
		exit 1
	fi
done

if [ -n "${JIT:-}" ]; then
	echo "using jit compiler: $JIT"
else
	JIT="$WORK/jit"
	echo "building jit compiler..."
	odin build "$ROOT" -out:"$JIT" -debug
fi

ODIN_SOURCE="$WORK/odin-source"
mkdir "$ODIN_SOURCE"
cp "$SOURCE" "$ODIN_SOURCE/main.odin"
sed -i 's/^main :: proc() -> int {/_main :: proc() -> int {/' "$ODIN_SOURCE/main.odin"
sed -i '0,/^package main$/s//package main\nimport __os "core:os"/' "$ODIN_SOURCE/main.odin"
printf '\nmain :: proc() { __os.exit(_main()) }\n' >>"$ODIN_SOURCE/main.odin"

ODIN_BIN="$WORK/odin-bin"
odin build "$ODIN_SOURCE" -out:"$ODIN_BIN" -debug -o:none

GDB_COMMANDS="$WORK/debug.gdb"
cat >"$GDB_COMMANDS" <<EOF
set pagination off
set confirm off
set debuginfod enabled off
set disable-randomization off
rbreak observe$
commands \$bpnum
silent
up-silently
printf "PARSE %lld %lld %lld\\n", parse_acc, parse_count, parse_i
down-silently
continue
end
run
EOF

run_gdb() {
	local binary="$1"
	local output="$2"
	local raw="$output.raw"

	if ! gdb -q -nx -batch -x "$GDB_COMMANDS" "$binary" >"$raw" 2>&1; then
		cat "$raw" >&2
		return 1
	fi
	sed -n -e '/^PARSE /p' "$raw" >"$output"
	if [ "$(wc -l <"$output")" -ne 4 ]; then
		echo "expected four parser GDB snapshots from $binary" >&2
		cat "$raw" >&2
		return 1
	fi
}

check_struct_type() {
	local binary="$1"
	local commands="$WORK/struct.gdb"
	local raw="$WORK/struct.raw"

	cat >"$commands" <<EOF
set pagination off
set confirm off
set debuginfod enabled off
set disable-randomization off
rbreak debug_checkpoint$
commands \$bpnum
silent
up-silently
printf "STRUCT %lld %lld %lld %lld %lld %lld %lld %lld %lld %lld %lld\\n", debug_record.prefix, debug_record.count, debug_record.code, debug_record.leaf.delta, debug_record.leaf.enabled, sizeof(debug_record), sizeof(debug_record.prefix), sizeof(debug_record.count), sizeof(debug_record.code), sizeof(debug_record.leaf.delta), sizeof(debug_record.leaf.enabled)
down-silently
continue
end
run
EOF
	if ! gdb -q -nx -batch -x "$commands" "$binary" >"$raw" 2>&1; then
		cat "$raw" >&2
		return 1
	fi
	if [ "$(grep -c '^STRUCT 165 1234 270544960 -321 1 24 1 8 4 2 1$' "$raw")" -ne 4 ]; then
		echo "struct fields, offsets, or types are incorrect in $binary" >&2
		cat "$raw" >&2
		return 1
	fi
}

EXPECTED="$WORK/odin.states"
run_gdb "$ODIN_BIN" "$EXPECTED"

for level in "${LEVELS[@]}"; do
	obj="$WORK/jit-$level.o"
	bin="$WORK/jit-$level"
	actual="$WORK/jit-$level.states"
	dwarf="$WORK/jit-$level.dwarf"
	dwarf_info="$WORK/jit-$level.info"

	"$JIT" "$SOURCE" -g "-o:$level" -o "$obj"
	zig cc "$obj" -o "$bin"
	readelf --debug-dump=loc "$obj" >"$dwarf"
	readelf --debug-dump=info "$obj" >"$dwarf_info"
	if ! grep -q 'DW_OP_breg' "$dwarf"; then
		echo "[$level] expected stack slot locations" >&2
		exit 1
	fi
	if ! grep -q 'DW_TAG_structure_type' "$dwarf_info" ||
	   ! grep -q 'DW_AT_data_member_location' "$dwarf_info" ||
	   ! grep -q 'DW_AT_encoding.*boolean' "$dwarf_info"; then
		echo "[$level] expected struct and member debug types" >&2
		exit 1
	fi

	run_gdb "$bin" "$actual"
	check_struct_type "$bin"
	if ! diff -u "$EXPECTED" "$actual"; then
		echo "[$level] GDB state differs from Odin" >&2
		exit 1
	fi
	echo "[$level] OK"
done

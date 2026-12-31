#+build !wasm32
#+analysis !atomic
package tests
// NOTE: this file is generated: odin run bac/tag-gen

import "core:testing"
import "base:intrinsics"
import "../gpu-dispatch/gpu"
@(test) gpu_simplest :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> f32 {
	return a + b
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^f32)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_simplest`, `
package main

main :: proc(a: f32, b: f32) -> f32 {
	return a + b
}
`, 2, {f32}, wide_main, 0)
}
@(test) gpu_float_subtract :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> f32 {
	return a - b
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^f32)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_float_subtract`, `
package main

main :: proc(a: f32, b: f32) -> f32 {
	return a - b
}
`, 2, {f32}, wide_main, 0)
}
@(test) gpu_float_multiply :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> f32 {
	return a * b
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^f32)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_float_multiply`, `
package main

main :: proc(a: f32, b: f32) -> f32 {
	return a * b
}
`, 2, {f32}, wide_main, 0)
}
@(test) gpu_float_divide :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> f32 {
	return a / b
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^f32)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_float_divide`, `
package main

main :: proc(a: f32, b: f32) -> f32 {
	return a / b
}
`, 2, {f32}, wide_main, 2)
}
@(test) gpu_float_negate :: proc(t: ^testing.T) {



main_ :: proc(a: f32) -> f32 {
	return -a
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^f32)(&results[0][i])^ = main_((^f32)(&params[0][i])^)
		}
	}
	run_gpu_test(t, `gpu_float_negate`, `
package main

main :: proc(a: f32) -> f32 {
	return -a
}
`, 1, {f32}, wide_main, 0)
}
@(test) gpu_float_positive :: proc(t: ^testing.T) {



main_ :: proc(a: f32) -> f32 {
	// COMPILER BUG: the frontend does not accept unary plus yet.
	// return +a
	return a
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^f32)(&results[0][i])^ = main_((^f32)(&params[0][i])^)
		}
	}
	run_gpu_test(t, `gpu_float_positive`, `
package main

main :: proc(a: f32) -> f32 {
	// COMPILER BUG: the frontend does not accept unary plus yet.
	// return +a
	return a
}
`, 1, {f32}, wide_main, 0)
}
@(test) gpu_float_equal :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> bool {
	return a == b
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^bool)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_float_equal`, `
package main

main :: proc(a: f32, b: f32) -> bool {
	return a == b
}
`, 2, {bool}, wide_main, 0)
}
@(test) gpu_float_not_equal :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> bool {
	return a != b
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^bool)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_float_not_equal`, `
package main

main :: proc(a: f32, b: f32) -> bool {
	return a != b
}
`, 2, {bool}, wide_main, 0)
}
@(test) gpu_float_less :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> bool {
	return a < b
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^bool)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_float_less`, `
package main

main :: proc(a: f32, b: f32) -> bool {
	return a < b
}
`, 2, {bool}, wide_main, 0)
}
@(test) gpu_float_less_equal :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> bool {
	return a <= b
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^bool)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_float_less_equal`, `
package main

main :: proc(a: f32, b: f32) -> bool {
	return a <= b
}
`, 2, {bool}, wide_main, 0)
}
@(test) gpu_float_greater :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> bool {
	return a > b
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^bool)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_float_greater`, `
package main

main :: proc(a: f32, b: f32) -> bool {
	return a > b
}
`, 2, {bool}, wide_main, 0)
}
@(test) gpu_float_greater_equal :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> bool {
	return a >= b
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^bool)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_float_greater_equal`, `
package main

main :: proc(a: f32, b: f32) -> bool {
	return a >= b
}
`, 2, {bool}, wide_main, 0)
}
@(test) gpu_float_equal_operands :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> bool {
	c := a + b
	d := b + a
	return c <= d
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^bool)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_float_equal_operands`, `
package main

main :: proc(a: f32, b: f32) -> bool {
	c := a + b
	d := b + a
	return c <= d
}
`, 2, {bool}, wide_main, 0)
}
@(test) gpu_float_arithmetic_chain :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32, c: f32) -> f32 {
	return -((a - b) * (b + c) / c)
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^f32)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^, (^f32)(&params[2][i])^)
		}
	}
	run_gpu_test(t, `gpu_float_arithmetic_chain`, `
package main

main :: proc(a: f32, b: f32, c: f32) -> f32 {
	return -((a - b) * (b + c) / c)
}
`, 3, {f32}, wide_main, 2)
}
@(test) gpu_if_else :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> f32 {
	result: f32
	if a < b {
		result = a - b
	} else {
		result = a + b
	}
	return result * b
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^f32)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_if_else`, `
package main

main :: proc(a: f32, b: f32) -> f32 {
	result: f32
	if a < b {
		result = a - b
	} else {
		result = a + b
	}
	return result * b
}
`, 2, {f32}, wide_main, 0)
}
@(test) gpu_nested_if :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32, c: f32) -> f32 {
	result := a
	if a < b {
		if b < c {
			result = a + c
		} else {
			result = b - c
		}
	} else if a == b {
		result = a * c
	}
	return result
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^f32)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^, (^f32)(&params[2][i])^)
		}
	}
	run_gpu_test(t, `gpu_nested_if`, `
package main

main :: proc(a: f32, b: f32, c: f32) -> f32 {
	result := a
	if a < b {
		if b < c {
			result = a + c
		} else {
			result = b - c
		}
	} else if a == b {
		result = a * c
	}
	return result
}
`, 3, {f32}, wide_main, 0)
}
@(test) gpu_loop :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> f32 {
	result := a
	for i: f32 = 0; i < 4; i += 1 {
		result += b
	}
	return result
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^f32)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_loop`, `
package main

main :: proc(a: f32, b: f32) -> f32 {
	result := a
	for i: f32 = 0; i < 4; i += 1 {
		result += b
	}
	return result
}
`, 2, {f32}, wide_main, 0)
}
@(test) gpu_divergent_loop_break :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> f32 {
	result := a
	for i: f32 = 0; i < 4; i += 1 {
		result += b
		if result > 1 {
			break
		}
	}
	return result
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^f32)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_divergent_loop_break`, `
package main

main :: proc(a: f32, b: f32) -> f32 {
	result := a
	for i: f32 = 0; i < 4; i += 1 {
		result += b
		if result > 1 {
			break
		}
	}
	return result
}
`, 2, {f32}, wide_main, 0)
}
@(test) gpu_loop_continue :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> f32 {
	result := a
	for i: f32 = 0; i < 4; i += 1 {
		iteration := i
		if iteration < b {
			continue
		}
		result += b
	}
	return result
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^f32)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_loop_continue`, `
package main

main :: proc(a: f32, b: f32) -> f32 {
	result := a
	for i: f32 = 0; i < 4; i += 1 {
		iteration := i
		if iteration < b {
			continue
		}
		result += b
	}
	return result
}
`, 2, {f32}, wide_main, 0)
}
@(test) gpu_nested_loops :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> f32 {
	result := a
	i: f32 = 0
	for {
		if i >= 3 do break
		i += 1
		j: f32 = 0
		for {
			if j >= 3 do break
			j += 1
			if result > b {
				break
			}
			result += 0.25
		}
		result -= b
	}
	return result
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^f32)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_nested_loops`, `
package main

main :: proc(a: f32, b: f32) -> f32 {
	result := a
	i: f32 = 0
	for {
		if i >= 3 do break
		i += 1
		j: f32 = 0
		for {
			if j >= 3 do break
			j += 1
			if result > b {
				break
			}
			result += 0.25
		}
		result -= b
	}
	return result
}
`, 2, {f32}, wide_main, 0)
}
@(test) gpu_comparison_flag_and_value :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> bool {
	less := a < b
	result := a
	if less {
		result += b
	}
	return (result < b) == less
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^bool)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_comparison_flag_and_value`, `
package main

main :: proc(a: f32, b: f32) -> bool {
	less := a < b
	result := a
	if less {
		result += b
	}
	return (result < b) == less
}
`, 2, {bool}, wide_main, 0)
}
@(test) gpu_boolean_phi_condition :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32, c: f32) -> f32 {
	condition := a < b
	if b < c {
		condition = a == c
	}
	result := a
	if condition {
		result += c
	}
	return result
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^f32)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^, (^f32)(&params[2][i])^)
		}
	}
	run_gpu_test(t, `gpu_boolean_phi_condition`, `
package main

main :: proc(a: f32, b: f32, c: f32) -> f32 {
	condition := a < b
	if b < c {
		condition = a == c
	}
	result := a
	if condition {
		result += c
	}
	return result
}
`, 3, {f32}, wide_main, 0)
}
@(test) gpu_early_return :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> f32 {
	if a < b {
		return a * b
	}
	return a - b
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^f32)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_early_return`, `
package main

main :: proc(a: f32, b: f32) -> f32 {
	if a < b {
		return a * b
	}
	return a - b
}
`, 2, {f32}, wide_main, 0)
}
@(test) gpu_loop_nested_break_continue :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> f32 {
	result := a
	i: f32 = 0
	for {
		i += 1
		if i > 5 do break
		if a < b {
			result += 0.25
			if result > b do break
			continue
		}
		result -= 0.125
		if result < b {
			result += b
		}
	}
	return result
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^f32)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_loop_nested_break_continue`, `
package main

main :: proc(a: f32, b: f32) -> f32 {
	result := a
	i: f32 = 0
	for {
		i += 1
		if i > 5 do break
		if a < b {
			result += 0.25
			if result > b do break
			continue
		}
		result -= 0.125
		if result < b {
			result += b
		}
	}
	return result
}
`, 2, {f32}, wide_main, 0)
}
@(test) gpu_labeled_loop_break :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> f32 {
	result := a
	i: f32 = 0
	outer: for {
		i += 1
		if i > 3 do break
		j: f32 = 0
		for {
			j += 1
			if j > 3 do break
			result += 0.25
			if result > b do break outer
		}
		result -= 0.125
	}
	return result
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^f32)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_labeled_loop_break`, `
package main

main :: proc(a: f32, b: f32) -> f32 {
	result := a
	i: f32 = 0
	outer: for {
		i += 1
		if i > 3 do break
		j: f32 = 0
		for {
			j += 1
			if j > 3 do break
			result += 0.25
			if result > b do break outer
		}
		result -= 0.125
	}
	return result
}
`, 2, {f32}, wide_main, 0)
}
@(test) gpu_divergent_loop_count :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> f32 {
	result := a
	i: f32 = 0
	for {
		if i > b + 2 do break
		i += 1
		result += 0.25
	}
	return result
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^f32)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_divergent_loop_count`, `
package main

main :: proc(a: f32, b: f32) -> f32 {
	result := a
	i: f32 = 0
	for {
		if i > b + 2 do break
		i += 1
		result += 0.25
	}
	return result
}
`, 2, {f32}, wide_main, 0)
}
@(test) gpu_flag_survives_materialized_comparison :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> bool {
	condition := a < b
	value := false
	i: f32 = 0
	for {
		i += 1
		value = value == (i * 0.125 < b)
		if condition {
			if i > 4 do break
		} else {
			if i > 3 do break
		}
	}
	return value
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^bool)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_flag_survives_materialized_comparison`, `
package main

main :: proc(a: f32, b: f32) -> bool {
	condition := a < b
	value := false
	i: f32 = 0
	for {
		i += 1
		value = value == (i * 0.125 < b)
		if condition {
			if i > 4 do break
		} else {
			if i > 3 do break
		}
	}
	return value
}
`, 2, {bool}, wide_main, 0)
}
@(test) gpu_loop_shared_break_value :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> f32 {
	i: f32 = 0
	for {
		i += 1
		if i > 4 do break
		if i > b {
			if a < b do break
		}
	}
	return i
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^f32)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_loop_shared_break_value`, `
package main

main :: proc(a: f32, b: f32) -> f32 {
	i: f32 = 0
	for {
		i += 1
		if i > 4 do break
		if i > b {
			if a < b do break
		}
	}
	return i
}
`, 2, {f32}, wide_main, 0)
}
@(test) gpu_loop_break_reconvergence :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> f32 {
	i: f32 = 0
	for {
		i += 1
		if i > 4 do break
		if a < b do break
	}
	return a + b
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^f32)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_loop_break_reconvergence`, `
package main

main :: proc(a: f32, b: f32) -> f32 {
	i: f32 = 0
	for {
		i += 1
		if i > 4 do break
		if a < b do break
	}
	return a + b
}
`, 2, {f32}, wide_main, 0)
}
@(test) gpu_loop_branch_exits :: proc(t: ^testing.T) {



main_ :: proc(a: f32, b: f32) -> f32 {
	i: f32 = 0
	for {
		i += 1
		if a < b {
			if i > 4 do break
		} else {
			if i > 3 do break
		}
	}
	return i
}
	wide_main :: proc(params: []gpu.Reg, results: []gpu.Reg) {
		for i in 0 ..< len(gpu.Reg) {
			(^f32)(&results[0][i])^ = main_((^f32)(&params[0][i])^, (^f32)(&params[1][i])^)
		}
	}
	run_gpu_test(t, `gpu_loop_branch_exits`, `
package main

main :: proc(a: f32, b: f32) -> f32 {
	i: f32 = 0
	for {
		i += 1
		if a < b {
			if i > 4 do break
		} else {
			if i > 3 do break
		}
	}
	return i
}
`, 2, {f32}, wide_main, 0)
}
@(test) simplest :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	return 69
}

run_test(t, `simplest`, `
package main

opt_level :: "none"

main :: proc() -> int {
	return 69
}
`, main_())
}
@(test) basic_arithmetic :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	return 1 + 2 * 3
}

run_test(t, `basic_arithmetic`, `
package main

opt_level :: "none"

main :: proc() -> int {
	return 1 + 2 * 3
}
`, main_())
}
@(test) comptime_integer_operations :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	A :: -0x25
	B :: 0x7
	#assert(A / B == -5)
	#assert(A % B == -2)
	#assert(0xffff_ffff_ffff_ffff / u64(3) == 0x5555_5555_5555_5555)
	#assert(0xffff_ffff_ffff_ffff % u64(3) == 0)
	#assert((0xa5 & 0x3c) == 0x24)
	#assert((0xa5 | 0x3c) == 0xbd)
	#assert((0xa5 ~ 0x3c) == 0x99)
	#assert((0xa5 &~ 0x3c) == 0x81)
	#assert((1 << 12) == 0x1000)
	#assert((-0x20 >> 3) == -4)
	#assert((u64(0x8000_0000_0000_0000) >> 63) == 1)
	#assert(~u8(0xf0) == 0x0f)
	#assert(+B == 7)
	#assert(A < B && A <= -0x25 && B > A && B >= 7)
	#assert(A != B && B == 7 && !false && true)
	#assert(u64(0xffff_ffff_ffff_ffff) > u64(1))
	N :: ((0x30 >> 2) + B) & 0xf
	a: [N]int
	return len(a) + int(A / B) + int(A % B)
}

run_test(t, `comptime_integer_operations`, `
package main

main :: proc() -> int {
	A :: -0x25
	B :: 0x7
	#assert(A / B == -5)
	#assert(A % B == -2)
	#assert(0xffff_ffff_ffff_ffff / u64(3) == 0x5555_5555_5555_5555)
	#assert(0xffff_ffff_ffff_ffff % u64(3) == 0)
	#assert((0xa5 & 0x3c) == 0x24)
	#assert((0xa5 | 0x3c) == 0xbd)
	#assert((0xa5 ~ 0x3c) == 0x99)
	#assert((0xa5 &~ 0x3c) == 0x81)
	#assert((1 << 12) == 0x1000)
	#assert((-0x20 >> 3) == -4)
	#assert((u64(0x8000_0000_0000_0000) >> 63) == 1)
	#assert(~u8(0xf0) == 0x0f)
	#assert(+B == 7)
	#assert(A < B && A <= -0x25 && B > A && B >= 7)
	#assert(A != B && B == 7 && !false && true)
	#assert(u64(0xffff_ffff_ffff_ffff) > u64(1))
	N :: ((0x30 >> 2) + B) & 0xf
	a: [N]int
	return len(a) + int(A / B) + int(A % B)
}
`, main_())
}
@(test) comptime_scalar_conversions :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	A :: i16(-123)
	B :: f64(A)
	C :: int(-7.0)
	D :: cast(i32)0x7f
	#assert(B == -123.0)
	#assert(C == -7)
	#assert(D == 0x7f)
	#assert(int == int && i32 != u32)
	#assert(f64(u64(0xffff_ffff_ffff_ffff)) > 0.0)
	#assert(f32(1.5) * f32(2.0) == f32(3.0))
	#assert(-7.5 / 2.5 == -3.0)
	#assert(1.25 < 2.5 && 2.5 >= 2.5 && 1.25 != 2.5)
	#assert(bool(true) && int(true) == 1 && int(false) == 0)
	return int(B) + C
}

run_test(t, `comptime_scalar_conversions`, `
package main

main :: proc() -> int {
	A :: i16(-123)
	B :: f64(A)
	C :: int(-7.0)
	D :: cast(i32)0x7f
	#assert(B == -123.0)
	#assert(C == -7)
	#assert(D == 0x7f)
	#assert(int == int && i32 != u32)
	#assert(f64(u64(0xffff_ffff_ffff_ffff)) > 0.0)
	#assert(f32(1.5) * f32(2.0) == f32(3.0))
	#assert(-7.5 / 2.5 == -3.0)
	#assert(1.25 < 2.5 && 2.5 >= 2.5 && 1.25 != 2.5)
	#assert(bool(true) && int(true) == 1 && int(false) == 0)
	return int(B) + C
}
`, main_())
}
@(test) comptime_initializers :: proc(t: ^testing.T) {



BASE :: 0x10
Flags :: enum {
	A = BASE << 1,
	B = BASE | 3,
}

@(static) global: int = (BASE + 7) / 3
@(static) fraction: f32 = 1.5 + 0.75
@(static) enabled: bool = BASE > 0

main_ :: proc() -> int {
	@(static) local := (BASE ~ 3) + 1
	#assert(Flags.A == Flags.A)
	#assert(int(Flags.B) == 0x13)
	return global + local + int(fraction) + int(enabled)
}

run_test(t, `comptime_initializers`, `
package main

BASE :: 0x10
Flags :: enum {
	A = BASE << 1,
	B = BASE | 3,
}

@(static) global: int = (BASE + 7) / 3
@(static) fraction: f32 = 1.5 + 0.75
@(static) enabled: bool = BASE > 0

main :: proc() -> int {
	@(static) local := (BASE ~ 3) + 1
	#assert(Flags.A == Flags.A)
	#assert(int(Flags.B) == 0x13)
	return global + local + int(fraction) + int(enabled)
}
`, main_())
}
@(test) comptime_when_declarations :: proc(t: ^testing.T) {



when SELECTED {
	VALUE :: LATER + 2
	when VALUE == 0x22 {
		selected :: proc() -> int { return VALUE }
	} else {
		selected :: proc() -> int { return missing }
	}
} else {
	VALUE :: missing
}

SELECTED :: (1 << 4) == 0x10
LATER :: 0x20

#assert(VALUE == 0x22)

main_ :: proc() -> int {
	when N == 0 {
		#panic("inactive")
	} else when N > 2 {
		OFFSET :: N + 3
	} else {
		OFFSET :: missing
	}
	N :: 4
	AFTER :: OFFSET + 1
	when false {
		return missing
	}
	when true {
		return selected() + AFTER
	}
}

run_test(t, `comptime_when_declarations`, `
package main

when SELECTED {
	VALUE :: LATER + 2
	when VALUE == 0x22 {
		selected :: proc() -> int { return VALUE }
	} else {
		selected :: proc() -> int { return missing }
	}
} else {
	VALUE :: missing
}

SELECTED :: (1 << 4) == 0x10
LATER :: 0x20

#assert(VALUE == 0x22)

main :: proc() -> int {
	when N == 0 {
		#panic("inactive")
	} else when N > 2 {
		OFFSET :: N + 3
	} else {
		OFFSET :: missing
	}
	N :: 4
	AFTER :: OFFSET + 1
	when false {
		return missing
	}
	when true {
		return selected() + AFTER
	}
}
`, main_())
}
@(test) comptime_top_level_when :: proc(t: ^testing.T) {



when false {
	#panic("inactive first branch")
	main_ :: proc() -> int { return missing }
} else when !ENABLED {
	#assert(false)
	main_ :: proc() -> int { return missing }
} else {
	main_ :: proc() -> int {
		value := Value{VALUE}
		return value.number + seed
	}
}

when ENABLED {
	Value :: struct { number: int }
	@(static) seed: int = 7
	when true {
		VALUE :: 0x20
	}
	#assert(VALUE == 0x20)
} else {
	when missing {
		#panic("inactive nested branch")
	}
}

when true {}
ENABLED :: true
#assert(size_of(Value) == 8)

run_test(t, `comptime_top_level_when`, `
package main

when false {
	#panic("inactive first branch")
	main :: proc() -> int { return missing }
} else when !ENABLED {
	#assert(false)
	main :: proc() -> int { return missing }
} else {
	main :: proc() -> int {
		value := Value{VALUE}
		return value.number + seed
	}
}

when ENABLED {
	Value :: struct { number: int }
	@(static) seed: int = 7
	when true {
		VALUE :: 0x20
	}
	#assert(VALUE == 0x20)
} else {
	when missing {
		#panic("inactive nested branch")
	}
}

when true {}
ENABLED :: true
#assert(size_of(Value) == 8)
`, main_())
}
@(test) comptime_polymorphic_when :: proc(t: ^testing.T) {



choose :: proc(x: $T, $ENABLED: bool) -> int {
	when !ENABLED {
		return 0
	} else when T == i32 {
		return int(x) + 1
	} else when T == u64 {
		return int(x) + 2
	} else {
		return missing
	}
}

main_ :: proc() -> int {
	return choose(i32(3), true) + choose(u64(4), true) + choose(1.0, false)
}

run_test(t, `comptime_polymorphic_when`, `
package main

choose :: proc(x: $T, $ENABLED: bool) -> int {
	when !ENABLED {
		return 0
	} else when T == i32 {
		return int(x) + 1
	} else when T == u64 {
		return int(x) + 2
	} else {
		return missing
	}
}

main :: proc() -> int {
	return choose(i32(3), true) + choose(u64(4), true) + choose(1.0, false)
}
`, main_())
}
@(test) comptime_conditional_expressions :: proc(t: ^testing.T) {



N :: #config(COMPTIME_TEST_N, 0x20)
VALUE :: 0x12 when N == 0x20 else missing
TEXT :: "li\x6eux"
#assert(TEXT == "linux")
#assert("a" < "b" && "b" >= "b" && "x" != "y")
#assert(len(TEXT) == 5)

main_ :: proc() -> int {
	A := 7 if N > 0 else 9
	B := true ? 3 : 4
	return VALUE + A + B
}

run_test(t, `comptime_conditional_expressions`, `
package main

N :: #config(COMPTIME_TEST_N, 0x20)
VALUE :: 0x12 when N == 0x20 else missing
TEXT :: "li\x6eux"
#assert(TEXT == "linux")
#assert("a" < "b" && "b" >= "b" && "x" != "y")
#assert(len(TEXT) == 5)

main :: proc() -> int {
	A := 7 if N > 0 else 9
	B := true ? 3 : 4
	return VALUE + A + B
}
`, main_())
}
@(test) comptime_integer_literal_boundaries :: proc(t: ^testing.T) {



MINIMUM :: -0x8000_0000_0000_0000
MAXIMUM: int : 0x7fff_ffff_ffff_ffff
UNSIGNED: u64 : 0xffff_ffff_ffff_ffff
SIGNED_BYTE: i8 : -(0x80)
UNSIGNED_BYTE: u8 : 0xff

#assert(MINIMUM == -0x8000_0000_0000_0000)
#assert(MAXIMUM == 0x7fff_ffff_ffff_ffff)
#assert(UNSIGNED >> 63 == 1)
#assert(SIGNED_BYTE == -0x80)
#assert(UNSIGNED_BYTE == 0xff)

main_ :: proc() -> int {
	return int(UNSIGNED >> 63) + int(SIGNED_BYTE) + int(UNSIGNED_BYTE)
}

run_test(t, `comptime_integer_literal_boundaries`, `
package main

MINIMUM :: -0x8000_0000_0000_0000
MAXIMUM: int : 0x7fff_ffff_ffff_ffff
UNSIGNED: u64 : 0xffff_ffff_ffff_ffff
SIGNED_BYTE: i8 : -(0x80)
UNSIGNED_BYTE: u8 : 0xff

#assert(MINIMUM == -0x8000_0000_0000_0000)
#assert(MAXIMUM == 0x7fff_ffff_ffff_ffff)
#assert(UNSIGNED >> 63 == 1)
#assert(SIGNED_BYTE == -0x80)
#assert(UNSIGNED_BYTE == 0xff)

main :: proc() -> int {
	return int(UNSIGNED >> 63) + int(SIGNED_BYTE) + int(UNSIGNED_BYTE)
}
`, main_())
}
@(test) fail_comptime_integer_literal_ranges :: proc(t: ^testing.T) {
run_test(t, `fail_comptime_integer_literal_ranges`, `
package main

SIGNED_OVERFLOW: int : 0xffff_ffff_ffff_ffff
NEGATIVE_UNSIGNED: u64 : -1
NEGATIVE_OVERFLOW: int : -0xffff_ffff_ffff_ffff
BYTE_OVERFLOW: u8 : 0x100
NEGATIVE_BYTE: u8 : -1
MINIMUM :: -0x8000_0000_0000_0000
NEGATED_MINIMUM :: -MINIMUM

main :: proc() -> int { return 0 }
`, 0)
}
@(test) fail_comptime_division_by_zero :: proc(t: ^testing.T) {
run_test(t, `fail_comptime_division_by_zero`, `
package main

main :: proc() -> int {
	QUOTIENT :: 1 / 0
	REMAINDER :: 1 % 0
	FLOAT :: 1.0 / 0.0
	return 0
}
`, 0)
}
@(test) fail_comptime_negative_shift :: proc(t: ^testing.T) {
run_test(t, `fail_comptime_negative_shift`, `
package main

main :: proc() -> int {
	VALUE :: 1 << -1
	return 0
}
`, 0)
}
@(test) fail_comptime_when_conditions :: proc(t: ^testing.T) {
run_test(t, `fail_comptime_when_conditions`, `
package main

when 1 { VALUE :: 1 }

main :: proc(x: int) -> int {
	when x > 0 { return 1 }
	return 0
}
`, 0)
}
@(test) fail_comptime_assertions :: proc(t: ^testing.T) {
run_test(t, `fail_comptime_assertions`, `
package main

#assert(false)
#assert(false, "custom assertion failure")
when true { #assert(false, "active top-level assertion") }

main :: proc(x: int) -> int {
	#assert(false)
	#assert(x > 0)
	return 0
}
`, 0)
}
@(test) fail_comptime_panics :: proc(t: ^testing.T) {
run_test(t, `fail_comptime_panics`, `
package main

#panic("comptime failure")
when false {} else when true { #panic("active top-level panic") }

main :: proc() -> int { return 0 }
`, 0)
}
@(test) fail_comptime_config_defaults :: proc(t: ^testing.T) {
run_test(t, `fail_comptime_config_defaults`, `
package main

TYPE :: #config(TEST_CONFIG_INTEGER, int)

main :: proc(x: int) -> int {
	NAME :: #config("bad", 1)
	VALUE :: #config(TEST_CONFIG_INTEGER, x)
	return 0
}
`, 0)
}
@(test) fail_comptime_conversions :: proc(t: ^testing.T) {
run_test(t, `fail_comptime_conversions`, `
package main

main :: proc(x: int) -> int {
	VALUE :: int(x)
	NARROW :: u8(0x100)
	return 0
}
`, 0)
}
@(test) fail_comptime_operand_types :: proc(t: ^testing.T) {
run_test(t, `fail_comptime_operand_types`, `
package main

main :: proc() -> int {
	VALUE :: "text" == 1
	return 0
}
`, 0)
}
@(test) fail_comptime_config_types :: proc(t: ^testing.T) {
run_test(t, `fail_comptime_config_types`, `
package main

BOOLEAN :: #config(TEST_CONFIG_INTEGER, false)
INTEGER :: #config(TEST_CONFIG_TEXT, 0)

main :: proc() -> int { return 0 }
`, 0)
}
@(test) fail_comptime_config_ranges :: proc(t: ^testing.T) {
run_test(t, `fail_comptime_config_ranges`, `
package main

BYTE_OVERFLOW :: #config(TEST_CONFIG_BYTE_OVERFLOW, u8(0))
NEGATIVE_BYTE :: #config(TEST_CONFIG_NEGATIVE, u8(0))
SIGNED_OVERFLOW :: #config(TEST_CONFIG_UNSIGNED_MAX, 0)
FRACTION :: #config(TEST_CONFIG_FRACTION, 0)
NEGATIVE_UNSIGNED :: #config(TEST_CONFIG_NEGATIVE, u64(0))
NEGATIVE_OVERFLOW :: #config(TEST_CONFIG_NEGATIVE_OVERFLOW, 0)

main :: proc() -> int { return 0 }
`, 0)
}
@(test) fail_comptime_config_syntax :: proc(t: ^testing.T) {
run_test(t, `fail_comptime_config_syntax`, `
package main

UNTERMINATED :: #config(TEST_CONFIG_UNTERMINATED, "fallback")
TRAILING_TOKENS :: #config(TEST_CONFIG_TRAILING_TOKENS, 0)
STATEMENT :: #config(TEST_CONFIG_STATEMENT, 0)
INVALID_ESCAPE :: #config(TEST_CONFIG_INVALID_ESCAPE, "fallback")
INVALID_INTEGER :: #config(TEST_CONFIG_INVALID_INTEGER, 0)
EMPTY :: #config(TEST_CONFIG_EMPTY, 0)

main :: proc() -> int { return 0 }
`, 0)
}
@(test) all_integer_operators :: proc(t: ^testing.T) {



opt_level :: "none"

batch :: proc(a, b, n: $T) -> int {
	r := 0

	r += int(a * b)
	r += int(a / b)
	r += int(a % b)
	r += int(n / b)
	r += int(n % b)
	r += int(a & b)
	r += int(a | b)
	r += int(a ~ b)
	r += int(a &~ b)
	r += int(a << 2)
	r += int(a >> 2)
	r += int(n >> 2)

	if a > b do r += 1
	if b < a do r += 2
	if a >= b do r += 4
	if a <= b do r += 8
	if a == a do r += 16
	if a != b do r += 32
	if n < b do r += 64

	return r
}

main_ :: proc() -> int {

	r := 0
	r += batch(20, 6, -7)
	r += batch(u8(20), 6, 7)
	r += batch(u16(20), 6, 7)
	r += batch(u32(20), 6, 7)
	r += batch(i8(20), 6, -7)
	r += batch(i16(20), 6, -7)
	r += batch(i32(20), 6, -7)

	return r
}

run_test(t, `all_integer_operators`, `
package main

opt_level :: "none"

batch :: proc(a, b, n: $T) -> int {
	r := 0

	r += int(a * b)
	r += int(a / b)
	r += int(a % b)
	r += int(n / b)
	r += int(n % b)
	r += int(a & b)
	r += int(a | b)
	r += int(a ~ b)
	r += int(a &~ b)
	r += int(a << 2)
	r += int(a >> 2)
	r += int(n >> 2)

	if a > b do r += 1
	if b < a do r += 2
	if a >= b do r += 4
	if a <= b do r += 8
	if a == a do r += 16
	if a != b do r += 32
	if n < b do r += 64

	return r
}

main :: proc() -> int {

	r := 0
	r += batch(20, 6, -7)
	r += batch(u8(20), 6, 7)
	r += batch(u16(20), 6, 7)
	r += batch(u32(20), 6, 7)
	r += batch(i8(20), 6, -7)
	r += batch(i16(20), 6, -7)
	r += batch(i32(20), 6, -7)

	return r
}
`, main_())
}
@(test) narrow_unsigned_integer_widening :: proc(t: ^testing.T) {



check :: proc(a: $T, b: T, max_value: T) -> int {
	r := 0
	c := a + b
	if c / 2 == 2 do r += 1
	if c % 3 == 1 do r += 2
	if T(200) / (c + 1) == 40 do r += 4
	if (T(0) - b) / 2 == (max_value - b + 1) / 2 do r += 8
	if (~a) / 2 == 2 do r += 16
	if (a * b) / 7 == (max_value - 59) / 7 do r += 32
	if (a << 1) / 2 == (max_value - 11) / 2 do r += 64
	if (c &~ T(1)) / 2 == 2 do r += 128
	if c == 4 do r += 256
	if c < b do r += 512
	return r
}

main_ :: proc() -> int {
	return check(u8(250), u8(10), u8(255)) +
	       check(u16(65530), u16(10), u16(65535))
}

run_test(t, `narrow_unsigned_integer_widening`, `
package main

check :: proc(a: $T, b: T, max_value: T) -> int {
	r := 0
	c := a + b
	if c / 2 == 2 do r += 1
	if c % 3 == 1 do r += 2
	if T(200) / (c + 1) == 40 do r += 4
	if (T(0) - b) / 2 == (max_value - b + 1) / 2 do r += 8
	if (~a) / 2 == 2 do r += 16
	if (a * b) / 7 == (max_value - 59) / 7 do r += 32
	if (a << 1) / 2 == (max_value - 11) / 2 do r += 64
	if (c &~ T(1)) / 2 == 2 do r += 128
	if c == 4 do r += 256
	if c < b do r += 512
	return r
}

main :: proc() -> int {
	return check(u8(250), u8(10), u8(255)) +
	       check(u16(65530), u16(10), u16(65535))
}
`, main_())
}
@(test) narrow_signed_integer_widening :: proc(t: ^testing.T) {



check :: proc(a: $T, b: T, expected: int) -> int {
	r := 0
	c := a + b
	if c == T(expected) do r += 1
	if c < 0 do r += 2
	if int(c) <= expected do r += 4
	if int(c / 3) == expected / 3 do r += 8
	if int(c % 5) == expected % 5 do r += 16
	if int(c >> 2) == expected >> 2 do r += 32
	if -c == T(-expected) do r += 64
	if (c ~ b) == T(expected ~ int(b)) do r += 128
	return r
}

main_ :: proc() -> int {
	return check(i8(120), i8(10), -126) +
	       check(i16(32760), i16(10), -32766)
}

run_test(t, `narrow_signed_integer_widening`, `
package main

check :: proc(a: $T, b: T, expected: int) -> int {
	r := 0
	c := a + b
	if c == T(expected) do r += 1
	if c < 0 do r += 2
	if int(c) <= expected do r += 4
	if int(c / 3) == expected / 3 do r += 8
	if int(c % 5) == expected % 5 do r += 16
	if int(c >> 2) == expected >> 2 do r += 32
	if -c == T(-expected) do r += 64
	if (c ~ b) == T(expected ~ int(b)) do r += 128
	return r
}

main :: proc() -> int {
	return check(i8(120), i8(10), -126) +
	       check(i16(32760), i16(10), -32766)
}
`, main_())
}
@(test) narrow_integer_widening_memory_boundaries :: proc(t: ^testing.T) {



update :: proc(p: ^$T, b: T) -> T {
	p^ = (p^ + b) * 3
	return p^ / 2
}

main_ :: proc() -> int {
	a: [4]u8 = {11, 250, 10, 77}
	b: [4]u16 = {13, 65530, 10, 79}
	r := 0
	if update(&a[1], a[2]) == 6 do r += 1
	if update(&b[1], b[2]) == 6 do r += 2
	if a[0] == 11 do r += 4
	if a[1] == 12 do r += 8
	if a[2] == 10 do r += 16
	if a[3] == 77 do r += 32
	if b[0] == 13 do r += 64
	if b[1] == 12 do r += 128
	if b[2] == 10 do r += 256
	if b[3] == 79 do r += 512
	return r
}

run_test(t, `narrow_integer_widening_memory_boundaries`, `
package main

update :: proc(p: ^$T, b: T) -> T {
	p^ = (p^ + b) * 3
	return p^ / 2
}

main :: proc() -> int {
	a: [4]u8 = {11, 250, 10, 77}
	b: [4]u16 = {13, 65530, 10, 79}
	r := 0
	if update(&a[1], a[2]) == 6 do r += 1
	if update(&b[1], b[2]) == 6 do r += 2
	if a[0] == 11 do r += 4
	if a[1] == 12 do r += 8
	if a[2] == 10 do r += 16
	if a[3] == 77 do r += 32
	if b[0] == 13 do r += 64
	if b[1] == 12 do r += 128
	if b[2] == 10 do r += 256
	if b[3] == 79 do r += 512
	return r
}
`, main_())
}
@(test) all_unsigned_integer_operators :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a: uint = 20
	b: uint = 6
	n: uint = 0
	n -= 7 // huge unsigned value (2^64 - 7)

	r := 0

	if a / b == 3 do r += 1
	if a % b == 2 do r += 2
	if n / b > a do r += 4
	if n % b == 3 do r += 8
	if n >> 60 == 15 do r += 16
	if a >> 2 == 5 do r += 32
	if n > b do r += 64
	if n >= a do r += 128
	if b < n do r += 256
	if b <= n do r += 512
	if a < n do r += 1024

	return r
}

run_test(t, `all_unsigned_integer_operators`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a: uint = 20
	b: uint = 6
	n: uint = 0
	n -= 7 // huge unsigned value (2^64 - 7)

	r := 0

	if a / b == 3 do r += 1
	if a % b == 2 do r += 2
	if n / b > a do r += 4
	if n % b == 3 do r += 8
	if n >> 60 == 15 do r += 16
	if a >> 2 == 5 do r += 32
	if n > b do r += 64
	if n >= a do r += 128
	if b < n do r += 256
	if b <= n do r += 512
	if a < n do r += 1024

	return r
}
`, main_())
}
@(test) all_signed_integer_operators :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a := 20
	b := 0 - 6
	c := 0 - 7

	r := 0

	r += a / b
	r += a % b
	r += c / b
	r += c % b

	r += c >> 1
	r += b >> 1

	if b < a  do r += 1
	if c < b  do r += 2
	if a > b  do r += 4
	if b <= c do r += 8
	if a >= b do r += 16

	return r
}

run_test(t, `all_signed_integer_operators`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a := 20
	b := 0 - 6
	c := 0 - 7

	r := 0

	r += a / b
	r += a % b
	r += c / b
	r += c % b

	r += c >> 1
	r += b >> 1

	if b < a  do r += 1
	if c < b  do r += 2
	if a > b  do r += 4
	if b <= c do r += 8
	if a >= b do r += 16

	return r
}
`, main_())
}
@(test) bitwise_ops_with_constants :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a := opaqe(12)

	r := opaqe(0)

	r += a & 10
	r += a | 3
	r += a ~ 6

	return r
}

opaqe :: proc(i: int) -> int {
	return i
}

run_test(t, `bitwise_ops_with_constants`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a := opaqe(12)

	r := opaqe(0)

	r += a & 10
	r += a | 3
	r += a ~ 6

	return r
}

opaqe :: proc(i: int) -> int {
	return i
}
`, main_())
}
@(test) bitwise_ops_through_pointers :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a := 12
	ptr := &a
	ptr^ = ptr^ & 10

	b := 10
	c := 6

	or_into(&b, 5)
	xor_into(&c, 3)

	return a + b + c
}

or_into :: proc(ptr: ^int, v: int) -> int {
	ptr^ = ptr^ | v
	return ptr^
}

xor_into :: proc(ptr: ^int, v: int) -> int {
	ptr^ = ptr^ ~ v
	return ptr^
}

run_test(t, `bitwise_ops_through_pointers`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a := 12
	ptr := &a
	ptr^ = ptr^ & 10

	b := 10
	c := 6

	or_into(&b, 5)
	xor_into(&c, 3)

	return a + b + c
}

or_into :: proc(ptr: ^int, v: int) -> int {
	ptr^ = ptr^ | v
	return ptr^
}

xor_into :: proc(ptr: ^int, v: int) -> int {
	ptr^ = ptr^ ~ v
	return ptr^
}
`, main_())
}
@(test) bitwise_ops_sized_through_pointers :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a8: i8 = 12
	a16: i16 = 12
	a32: i32 = 13

	pa8 := &a8
	pa16 := &a16
	pa32 := &a32

	pa8^ = pa8^ & 10
	pa16^ = pa16^ | 3
	pa32^ = pa32^ ~ 6

	b8: i8 = 10
	b16: i16 = 15
	b32: i32 = 11

	or8(&b8, 5)
	xor16(&b16, 6)
	and32(&b32, 6)

	return int(a8) + int(a16) + int(a32) + int(b8) + int(b16) + int(b32)
}

or8 :: proc(ptr: ^i8, v: i8) -> i8 {
	ptr^ = ptr^ | v
	return ptr^
}

xor16 :: proc(ptr: ^i16, v: i16) -> i16 {
	ptr^ = ptr^ ~ v
	return ptr^
}

and32 :: proc(ptr: ^i32, v: i32) -> i32 {
	ptr^ = ptr^ & v
	return ptr^
}

run_test(t, `bitwise_ops_sized_through_pointers`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a8: i8 = 12
	a16: i16 = 12
	a32: i32 = 13

	pa8 := &a8
	pa16 := &a16
	pa32 := &a32

	pa8^ = pa8^ & 10
	pa16^ = pa16^ | 3
	pa32^ = pa32^ ~ 6

	b8: i8 = 10
	b16: i16 = 15
	b32: i32 = 11

	or8(&b8, 5)
	xor16(&b16, 6)
	and32(&b32, 6)

	return int(a8) + int(a16) + int(a32) + int(b8) + int(b16) + int(b32)
}

or8 :: proc(ptr: ^i8, v: i8) -> i8 {
	ptr^ = ptr^ | v
	return ptr^
}

xor16 :: proc(ptr: ^i16, v: i16) -> i16 {
	ptr^ = ptr^ ~ v
	return ptr^
}

and32 :: proc(ptr: ^i32, v: i32) -> i32 {
	ptr^ = ptr^ & v
	return ptr^
}
`, main_())
}
@(test) simple_2_adress_self_conflict :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	v := 2
	return 2 + v * 2
}

run_test(t, `simple_2_adress_self_conflict`, `
package main

opt_level :: "none"

main :: proc() -> int {
	v := 2
	return 2 + v * 2
}
`, main_())
}
@(test) more_complex_2_adress_self_conflict :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	v := 2
	return v + v * v + v * v + v * v + v * v
}

run_test(t, `more_complex_2_adress_self_conflict`, `
package main

opt_level :: "none"

main :: proc() -> int {
	v := 2
	return v + v * v + v * v + v * v + v * v
}
`, main_())
}
@(test) force_spill_with_simple_addition :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	return ((((1 + 1) + (1 + 1)) + ((1 + 1) + (1 + 1))) +
        (((1 + 1) + (1 + 1)) + ((1 + 1) + (1 + 1)))) +
        ((((1 + 1) + (1 + 1)) + ((1 + 1) + (1 + 1))) +
        (((1 + 1) + (1 + 1)) + ((1 + 1) + (1 + 1))))
}

run_test(t, `force_spill_with_simple_addition`, `
package main

opt_level :: "none"

main :: proc() -> int {
	return ((((1 + 1) + (1 + 1)) + ((1 + 1) + (1 + 1))) +
        (((1 + 1) + (1 + 1)) + ((1 + 1) + (1 + 1)))) +
        ((((1 + 1) + (1 + 1)) + ((1 + 1) + (1 + 1))) +
        (((1 + 1) + (1 + 1)) + ((1 + 1) + (1 + 1))))
}
`, main_())
}
@(test) simple_varialbes :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a := 2
	b, c := 7, 3 * a
	return b * c
}

run_test(t, `simple_varialbes`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a := 2
	b, c := 7, 3 * a
	return b * c
}
`, main_())
}
@(test) variables_that_create_register_pressure :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	x := 0

	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16

	b0 := a0  * a15 + a1
	b1 := a1  * a14 + a2
	b2 := a2  * a13 + a3
	b3 := a3  * a12 + a4
	b4 := a4  * a11 + a5
	b5 := a5  * a10 + a6
	b6 := a6  * a9  + a7
	b7 := a7  * a8  + a0

	c0 := b0 * b4 + b1
	c1 := b1 * b5 + b2
	c2 := b2 * b6 + b3
	c3 := b3 * b7 + b0

	d0 := c0 * c2 + c1
	d1 := c1 * c3 + c2

	e0 := d0 * d1 + c3

	return e0 +
		a0 + a1 + a2 + a3 +
		a4 + a5 + a6 + a7 +
		a8 + a9 + a10 + a11 +
		a12 + a13 + a14 + a15
}

run_test(t, `variables_that_create_register_pressure`, `
package main

opt_level :: "none"

main :: proc() -> int {
	x := 0

	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16

	b0 := a0  * a15 + a1
	b1 := a1  * a14 + a2
	b2 := a2  * a13 + a3
	b3 := a3  * a12 + a4
	b4 := a4  * a11 + a5
	b5 := a5  * a10 + a6
	b6 := a6  * a9  + a7
	b7 := a7  * a8  + a0

	c0 := b0 * b4 + b1
	c1 := b1 * b5 + b2
	c2 := b2 * b6 + b3
	c3 := b3 * b7 + b0

	d0 := c0 * c2 + c1
	d1 := c1 * c3 + c2

	e0 := d0 * d1 + c3

	return e0 +
		a0 + a1 + a2 + a3 +
		a4 + a5 + a6 + a7 +
		a8 + a9 + a10 + a11 +
		a12 + a13 + a14 + a15
}
`, main_())
}
@(test) variables_that_create_even_more_register_pressure :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	x := 0
	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16
	a16 := x + 17
	a17 := x + 18
	a18 := x + 19
	a19 := x + 20

	b0 := a0*a10 + a19
	b1 := a1*a11 + a18
	b2 := a2*a12 + a17
	b3 := a3*a13 + a16
	b4 := a4*a14 + a15
	b5 := a5*a15 + a14
	b6 := a6*a16 + a13
	b7 := a7*a17 + a12
	b8 := a8*a18 + a11
	b9 := a9*a19 + a10

	c0 := b0*b5 + a0 + a19
	c1 := b1*b6 + a1 + a18
	c2 := b2*b7 + a2 + a17
	c3 := b3*b8 + a3 + a16
	c4 := b4*b9 + a4 + a15

	return (
		a0+a1+a2+a3+a4+a5+a6+a7+a8+a9+
		a10+a11+a12+a13+a14+a15+a16+a17+a18+a19+
		b0+b1+b2+b3+b4+b5+b6+b7+b8+b9+
		c0+c1+c2+c3+c4\
	)
}

run_test(t, `variables_that_create_even_more_register_pressure`, `
package main

opt_level :: "none"

main :: proc() -> int {
	x := 0
	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16
	a16 := x + 17
	a17 := x + 18
	a18 := x + 19
	a19 := x + 20

	b0 := a0*a10 + a19
	b1 := a1*a11 + a18
	b2 := a2*a12 + a17
	b3 := a3*a13 + a16
	b4 := a4*a14 + a15
	b5 := a5*a15 + a14
	b6 := a6*a16 + a13
	b7 := a7*a17 + a12
	b8 := a8*a18 + a11
	b9 := a9*a19 + a10

	c0 := b0*b5 + a0 + a19
	c1 := b1*b6 + a1 + a18
	c2 := b2*b7 + a2 + a17
	c3 := b3*b8 + a3 + a16
	c4 := b4*b9 + a4 + a15

	return (
		a0+a1+a2+a3+a4+a5+a6+a7+a8+a9+
		a10+a11+a12+a13+a14+a15+a16+a17+a18+a19+
		b0+b1+b2+b3+b4+b5+b6+b7+b8+b9+
		c0+c1+c2+c3+c4\
	)
}
`, main_())
}
@(test) simple_if_statement :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a := 0
	if a == 0 {
		a = 100
	} else {
		a = 2
	}
	return a
}

run_test(t, `simple_if_statement`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a := 0
	if a == 0 {
		a = 100
	} else {
		a = 2
	}
	return a
}
`, main_())
}
@(test) if_with_initializer :: proc(t: ^testing.T) {



next :: proc(v: ^int) -> int {
	v^ += 0x10
	return v^
}

classify :: proc(n: int) -> int {
	if x := n * 3; x > 0x30 {
		return x - 0x30
	} else if y := x + n; y > 0x10 {
		return y + x
	} else if z := y - 1; z < 0 {
		return z * x
	} else {
		return x + y + z
	}
}

main_ :: proc() -> int {
	@(static) seed := 0
	r := 0
	for i in seed - 2 ..< seed + 0x14 {
		r += classify(i)
	}

	x := 0x100
	if x := seed + 5; x != 0 {
		r += x
	}
	r += x

	counter := seed
	if counter = next(&counter); counter == 0x10 {
		r += 0x1000
	}
	if next(&counter); counter == 0x20 {
		r += 0x2000
	}
	r += counter

	if a := seed + 1; a > 0 {
		if b := a * 2; b == 2 {
			if a := b + 0x40; a == 0x42 {
				r += a
			}
			r += a + b
		}
	}
	return r
}

run_test(t, `if_with_initializer`, `
package main

next :: proc(v: ^int) -> int {
	v^ += 0x10
	return v^
}

classify :: proc(n: int) -> int {
	if x := n * 3; x > 0x30 {
		return x - 0x30
	} else if y := x + n; y > 0x10 {
		return y + x
	} else if z := y - 1; z < 0 {
		return z * x
	} else {
		return x + y + z
	}
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	for i in seed - 2 ..< seed + 0x14 {
		r += classify(i)
	}

	x := 0x100
	if x := seed + 5; x != 0 {
		r += x
	}
	r += x

	counter := seed
	if counter = next(&counter); counter == 0x10 {
		r += 0x1000
	}
	if next(&counter); counter == 0x20 {
		r += 0x2000
	}
	r += counter

	if a := seed + 1; a > 0 {
		if b := a * 2; b == 2 {
			if a := b + 0x40; a == 0x42 {
				r += a
			}
			r += a + b
		}
	}
	return r
}
`, main_())
}
@(test) fail_if_initializer_scope :: proc(t: ^testing.T) {
run_test(t, `fail_if_initializer_scope`, `
package main

main :: proc() -> int {
	if x := 1; x > 0 {
	} else if y := x; y > 0 {
	}
	return x + y
}
`, 0)
}
@(test) wasm_if_nested_diamonds :: proc(t: ^testing.T) {



choose :: proc(a: int, b: int, c: int) -> int {
	r := 0
	if a != 0 {
		if b != 0 {
			r = 0x11
		} else {
			r = 0x23
		}
		r += 0x40
	} else {
		if c != 0 {
			r = 0x35
		} else {
			r = 0x47
		}
		r += 0x80
	}
	return r * 3 + a + b + c
}

main_ :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 8 do break
		r += choose(i & 1, i & 2, i & 4)
	}
	return r
}

run_test(t, `wasm_if_nested_diamonds`, `
package main

choose :: proc(a: int, b: int, c: int) -> int {
	r := 0
	if a != 0 {
		if b != 0 {
			r = 0x11
		} else {
			r = 0x23
		}
		r += 0x40
	} else {
		if c != 0 {
			r = 0x35
		} else {
			r = 0x47
		}
		r += 0x80
	}
	return r * 3 + a + b + c
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 8 do break
		r += choose(i & 1, i & 2, i & 4)
	}
	return r
}
`, main_())
}
@(test) wasm_if_loop_in_then :: proc(t: ^testing.T) {



choose :: proc(a: int, n: int) -> int {
	r := 0
	if a != 0 {
		i := -1
		for {
			i += 1
			if i >= n do break
			r = r * 3 + i + 1
		}
	} else {
		r = 0x51
	}
	return r + 0x100
}

main_ :: proc() -> int {
	@(static) seed := 0
	return choose(seed, 4) + choose(seed + 1, 4) + choose(seed + 1, 0)
}

run_test(t, `wasm_if_loop_in_then`, `
package main

choose :: proc(a: int, n: int) -> int {
	r := 0
	if a != 0 {
		i := -1
		for {
			i += 1
			if i >= n do break
			r = r * 3 + i + 1
		}
	} else {
		r = 0x51
	}
	return r + 0x100
}

main :: proc() -> int {
	@(static) seed := 0
	return choose(seed, 4) + choose(seed + 1, 4) + choose(seed + 1, 0)
}
`, main_())
}
@(test) wasm_if_loops_in_both_arms :: proc(t: ^testing.T) {



choose :: proc(a: int, n: int) -> int {
	r := 0
	if a != 0 {
		i := -1
		for {
			i += 1
			if i >= n do break
			if i == 2 do continue
			r = r * 3 + i + 1
		}
	} else {
		i := -1
		for {
			i += 1
			if i >= n do break
			if i == 3 do break
			r = r * 5 + i + 1
		}
	}
	return r + 0x100
}

main_ :: proc() -> int {
	@(static) seed := 0
	return choose(seed, 4) + choose(seed + 1, 4) + choose(seed + 1, 0)
}

run_test(t, `wasm_if_loops_in_both_arms`, `
package main

choose :: proc(a: int, n: int) -> int {
	r := 0
	if a != 0 {
		i := -1
		for {
			i += 1
			if i >= n do break
			if i == 2 do continue
			r = r * 3 + i + 1
		}
	} else {
		i := -1
		for {
			i += 1
			if i >= n do break
			if i == 3 do break
			r = r * 5 + i + 1
		}
	}
	return r + 0x100
}

main :: proc() -> int {
	@(static) seed := 0
	return choose(seed, 4) + choose(seed + 1, 4) + choose(seed + 1, 0)
}
`, main_())
}
@(test) wasm_if_nested_early_returns :: proc(t: ^testing.T) {



choose :: proc(a: int, b: int, c: int) -> int {
	r := 0
	if a != 0 {
		if b != 0 do return 0x11
		r = 0x23
	} else {
		if c != 0 do return 0x35
		r = 0x47
	}
	if b == c {
		r = r * 3 + 1
	} else {
		r = r * 5 + 2
	}
	return r + 0x100
}

main_ :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 8 do break
		r += choose(i & 1, i & 2, i & 4)
	}
	return r
}

run_test(t, `wasm_if_nested_early_returns`, `
package main

choose :: proc(a: int, b: int, c: int) -> int {
	r := 0
	if a != 0 {
		if b != 0 do return 0x11
		r = 0x23
	} else {
		if c != 0 do return 0x35
		r = 0x47
	}
	if b == c {
		r = r * 3 + 1
	} else {
		r = r * 5 + 2
	}
	return r + 0x100
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 8 do break
		r += choose(i & 1, i & 2, i & 4)
	}
	return r
}
`, main_())
}
@(test) wasm_if_nested_break_and_continue :: proc(t: ^testing.T) {



choose :: proc(a: int, b: int) -> int {
	r := 0
	i := -1
	for {
		i += 1
		if i >= 5 do break
		if a != 0 {
			if i == b do break
			r += 0x11
		} else {
			if i == b do continue
			r += 0x23
		}
		r = r * 3 + 1
	}
	return r + 0x100
}

main_ :: proc() -> int {
	@(static) seed := 0
	return choose(seed, 2) + choose(seed + 1, 2)
}

run_test(t, `wasm_if_nested_break_and_continue`, `
package main

choose :: proc(a: int, b: int) -> int {
	r := 0
	i := -1
	for {
		i += 1
		if i >= 5 do break
		if a != 0 {
			if i == b do break
			r += 0x11
		} else {
			if i == b do continue
			r += 0x23
		}
		r = r * 3 + 1
	}
	return r + 0x100
}

main :: proc() -> int {
	@(static) seed := 0
	return choose(seed, 2) + choose(seed + 1, 2)
}
`, main_())
}
@(test) wasm_if_short_circuit_joins :: proc(t: ^testing.T) {



choose :: proc(a: int, b: int, c: int) -> int {
	r := 0
	if a != 0 && (b != 0 || c != 0) {
		if b == c {
			r = 0x11
		} else {
			r = 0x23
		}
	} else {
		r = 0x35
	}
	if (a != 0 || b != 0) && c != 0 {
		r = r * 3 + 1
	} else {
		r = r * 5 + 2
	}
	return r
}

main_ :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 8 do break
		r += choose(i & 1, i & 2, i & 4)
	}
	return r
}

run_test(t, `wasm_if_short_circuit_joins`, `
package main

choose :: proc(a: int, b: int, c: int) -> int {
	r := 0
	if a != 0 && (b != 0 || c != 0) {
		if b == c {
			r = 0x11
		} else {
			r = 0x23
		}
	} else {
		r = 0x35
	}
	if (a != 0 || b != 0) && c != 0 {
		r = r * 3 + 1
	} else {
		r = r * 5 + 2
	}
	return r
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 8 do break
		r += choose(i & 1, i & 2, i & 4)
	}
	return r
}
`, main_())
}
@(test) wasm_if_calls_in_both_arms :: proc(t: ^testing.T) {



step :: proc(p: ^int, n: int) -> int {
	p^ = p^ * 3 + n
	return p^
}

choose :: proc(p: ^int, a: int, b: int) -> int {
	r := 0
	if step(p, a) & 1 != 0 {
		r = step(p, 0x11)
		if b != 0 do r += step(p, 0x23)
	} else {
		r = step(p, 0x35)
		if b == 0 do r += step(p, 0x47)
	}
	return r + step(p, 0x59)
}

main_ :: proc() -> int {
	p := 0
	r := choose(&p, 0, 0)
	r += choose(&p, 1, 1)
	return r + p
}

run_test(t, `wasm_if_calls_in_both_arms`, `
package main

step :: proc(p: ^int, n: int) -> int {
	p^ = p^ * 3 + n
	return p^
}

choose :: proc(p: ^int, a: int, b: int) -> int {
	r := 0
	if step(p, a) & 1 != 0 {
		r = step(p, 0x11)
		if b != 0 do r += step(p, 0x23)
	} else {
		r = step(p, 0x35)
		if b == 0 do r += step(p, 0x47)
	}
	return r + step(p, 0x59)
}

main :: proc() -> int {
	p := 0
	r := choose(&p, 0, 0)
	r += choose(&p, 1, 1)
	return r + p
}
`, main_())
}
@(test) wasm_if_labelled_loop_exits :: proc(t: ^testing.T) {



choose :: proc(a: int, b: int) -> int {
	r := 0
	i := -1
	outer: for {
		i += 1
		if i >= 4 do break
		j := -1
		for {
			j += 1
			if j >= 4 do break
			if a != 0 {
				if j == b do continue outer
				r += 0x11
			} else {
				if j == b do break outer
				r += 0x23
			}
			r = r * 3 + 1
		}
		r += 0x51
	}
	return r + 0x100
}

main_ :: proc() -> int {
	@(static) seed := 0
	return choose(seed, 2) + choose(seed + 1, 2)
}

run_test(t, `wasm_if_labelled_loop_exits`, `
package main

choose :: proc(a: int, b: int) -> int {
	r := 0
	i := -1
	outer: for {
		i += 1
		if i >= 4 do break
		j := -1
		for {
			j += 1
			if j >= 4 do break
			if a != 0 {
				if j == b do continue outer
				r += 0x11
			} else {
				if j == b do break outer
				r += 0x23
			}
			r = r * 3 + 1
		}
		r += 0x51
	}
	return r + 0x100
}

main :: proc() -> int {
	@(static) seed := 0
	return choose(seed, 2) + choose(seed + 1, 2)
}
`, main_())
}
@(test) wasm_if_side_effecting_nested_diamonds :: proc(t: ^testing.T) {



step :: proc(p: ^int, digit: int) {
	p^ = p^ * 0x10 + digit
}

choose :: proc(bits: int) -> int {
	p := 0
	if bits & 1 != 0 {
		step(&p, 1)
		if bits & 2 != 0 {
			step(&p, 2)
		} else {
			step(&p, 3)
		}
		step(&p, 4)
	} else {
		step(&p, 5)
		if bits & 4 != 0 {
			step(&p, 6)
		} else {
			step(&p, 7)
		}
		step(&p, 8)
	}
	step(&p, 9)
	return p
}

main_ :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 8 do break
		r = (r * 0x101 + choose(i)) & 0x7fff_ffff
	}
	return r
}

run_test(t, `wasm_if_side_effecting_nested_diamonds`, `
package main

step :: proc(p: ^int, digit: int) {
	p^ = p^ * 0x10 + digit
}

choose :: proc(bits: int) -> int {
	p := 0
	if bits & 1 != 0 {
		step(&p, 1)
		if bits & 2 != 0 {
			step(&p, 2)
		} else {
			step(&p, 3)
		}
		step(&p, 4)
	} else {
		step(&p, 5)
		if bits & 4 != 0 {
			step(&p, 6)
		} else {
			step(&p, 7)
		}
		step(&p, 8)
	}
	step(&p, 9)
	return p
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 8 do break
		r = (r * 0x101 + choose(i)) & 0x7fff_ffff
	}
	return r
}
`, main_())
}
@(test) wasm_if_sequential_joins_after_calls :: proc(t: ^testing.T) {



step :: proc(p: ^int, digit: int) -> int {
	p^ = p^ * 7 + digit
	return p^
}

choose :: proc(bits: int) -> int {
	p := 0
	r := 0
	if step(&p, bits) & 1 != 0 {
		r = step(&p, 0x11)
	} else {
		r = step(&p, 0x23)
	}
	s := step(&p, 0x35)
	if bits & 2 != 0 {
		r += step(&p, s & 0xf)
	} else {
		r -= step(&p, s & 7)
	}
	if bits & 4 != 0 {
		step(&p, 0x47)
	} else {
		step(&p, 0x59)
	}
	return r + p
}

main_ :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 8 do break
		r = (r * 0x101 + choose(i)) & 0x7fff_ffff
	}
	return r
}

run_test(t, `wasm_if_sequential_joins_after_calls`, `
package main

step :: proc(p: ^int, digit: int) -> int {
	p^ = p^ * 7 + digit
	return p^
}

choose :: proc(bits: int) -> int {
	p := 0
	r := 0
	if step(&p, bits) & 1 != 0 {
		r = step(&p, 0x11)
	} else {
		r = step(&p, 0x23)
	}
	s := step(&p, 0x35)
	if bits & 2 != 0 {
		r += step(&p, s & 0xf)
	} else {
		r -= step(&p, s & 7)
	}
	if bits & 4 != 0 {
		step(&p, 0x47)
	} else {
		step(&p, 0x59)
	}
	return r + p
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 8 do break
		r = (r * 0x101 + choose(i)) & 0x7fff_ffff
	}
	return r
}
`, main_())
}
@(test) wasm_if_nested_memory_effects :: proc(t: ^testing.T) {



choose :: proc(p: ^int, bits: int) -> int {
	p^ = 0
	if bits & 1 != 0 {
		p^ = p^ * 0x10 + 1
		if bits & 2 != 0 {
			p^ = p^ * 0x10 + 2
		} else {
			p^ = p^ * 0x10 + 3
		}
		p^ = p^ * 0x10 + 4
	} else {
		p^ = p^ * 0x10 + 5
		if bits & 4 != 0 {
			p^ = p^ * 0x10 + 6
		} else {
			p^ = p^ * 0x10 + 7
		}
		p^ = p^ * 0x10 + 8
	}
	if bits & 8 != 0 {
		p^ = p^ * 0x10 + 9
	} else {
		p^ = p^ * 0x10 + 0xa
	}
	return p^
}

main_ :: proc() -> int {
	@(static) seed := 0
	p := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 0x10 do break
		r = (r * 0x101 + choose(&p, i)) & 0x7fff_ffff
	}
	return r + p
}

run_test(t, `wasm_if_nested_memory_effects`, `
package main

choose :: proc(p: ^int, bits: int) -> int {
	p^ = 0
	if bits & 1 != 0 {
		p^ = p^ * 0x10 + 1
		if bits & 2 != 0 {
			p^ = p^ * 0x10 + 2
		} else {
			p^ = p^ * 0x10 + 3
		}
		p^ = p^ * 0x10 + 4
	} else {
		p^ = p^ * 0x10 + 5
		if bits & 4 != 0 {
			p^ = p^ * 0x10 + 6
		} else {
			p^ = p^ * 0x10 + 7
		}
		p^ = p^ * 0x10 + 8
	}
	if bits & 8 != 0 {
		p^ = p^ * 0x10 + 9
	} else {
		p^ = p^ * 0x10 + 0xa
	}
	return p^
}

main :: proc() -> int {
	@(static) seed := 0
	p := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 0x10 do break
		r = (r * 0x101 + choose(&p, i)) & 0x7fff_ffff
	}
	return r + p
}
`, main_())
}
@(test) wasm_if_guarded_division_stays_conditional :: proc(t: ^testing.T) {



choose :: proc(divisor: int, flag: int) -> int {
	r := 0
	if divisor != 0 {
		r = 0x100 / divisor + 7
	} else {
		r = 0x11
	}
	if flag != 0 {
		r = r * 3 + 0x100 % divisor
	} else {
		r = r * 5 + 0x23
	}
	return r
}

main_ :: proc() -> int {
	@(static) seed := 0
	r := choose(seed, seed)
	r = r * 0x101 + choose(seed + 3, seed + 1)
	r = r * 0x101 + choose(seed - 3, seed + 1)
	return r
}

run_test(t, `wasm_if_guarded_division_stays_conditional`, `
package main

choose :: proc(divisor: int, flag: int) -> int {
	r := 0
	if divisor != 0 {
		r = 0x100 / divisor + 7
	} else {
		r = 0x11
	}
	if flag != 0 {
		r = r * 3 + 0x100 % divisor
	} else {
		r = r * 5 + 0x23
	}
	return r
}

main :: proc() -> int {
	@(static) seed := 0
	r := choose(seed, seed)
	r = r * 0x101 + choose(seed + 3, seed + 1)
	r = r * 0x101 + choose(seed - 3, seed + 1)
	return r
}
`, main_())
}
@(test) wasm_if_empty_arms_and_else_if :: proc(t: ^testing.T) {



step :: proc(p: ^int, digit: int) {
	p^ = p^ * 0x10 + digit
}

choose :: proc(bits: int) -> int {
	p := 1
	if bits & 1 != 0 {
	} else {
		step(&p, 2)
	}
	if bits & 2 != 0 {
		step(&p, 3)
	} else {
	}
	if bits & 4 != 0 {
		step(&p, 4)
	} else if bits & 8 != 0 {
		step(&p, 5)
	} else if bits & 1 != 0 {
		step(&p, 6)
	} else {
		step(&p, 7)
	}
	step(&p, 8)
	return p
}

main_ :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 0x10 do break
		r = (r * 0x101 + choose(i)) & 0x7fff_ffff
	}
	return r
}

run_test(t, `wasm_if_empty_arms_and_else_if`, `
package main

step :: proc(p: ^int, digit: int) {
	p^ = p^ * 0x10 + digit
}

choose :: proc(bits: int) -> int {
	p := 1
	if bits & 1 != 0 {
	} else {
		step(&p, 2)
	}
	if bits & 2 != 0 {
		step(&p, 3)
	} else {
	}
	if bits & 4 != 0 {
		step(&p, 4)
	} else if bits & 8 != 0 {
		step(&p, 5)
	} else if bits & 1 != 0 {
		step(&p, 6)
	} else {
		step(&p, 7)
	}
	step(&p, 8)
	return p
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 0x10 do break
		r = (r * 0x101 + choose(i)) & 0x7fff_ffff
	}
	return r
}
`, main_())
}
@(test) wasm_if_conditional_loop_backedges :: proc(t: ^testing.T) {



step :: proc(p: ^int, digit: int) {
	p^ = p^ * 3 + digit
}

choose :: proc(bits: int, n: int) -> int {
	p := 0
	if bits & 1 != 0 {
		i := 0
		for {
			if (i + bits) & 2 != 0 {
				step(&p, 0x11)
			} else {
				step(&p, 0x23)
			}
			i += 1
			if i >= n do break
		}
	} else {
		i := 0
		for {
			if (i + bits) & 2 != 0 {
				step(&p, 0x35)
			} else {
				step(&p, 0x47)
			}
			i += 1
			if i >= n do break
		}
	}
	step(&p, 0x59)
	return p
}

main_ :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 4 do break
		n := -1
		for {
			n += 1
			if n >= 5 do break
			r = (r * 0x101 + choose(i, n)) & 0x7fff_ffff
		}
	}
	return r
}

run_test(t, `wasm_if_conditional_loop_backedges`, `
package main

step :: proc(p: ^int, digit: int) {
	p^ = p^ * 3 + digit
}

choose :: proc(bits: int, n: int) -> int {
	p := 0
	if bits & 1 != 0 {
		i := 0
		for {
			if (i + bits) & 2 != 0 {
				step(&p, 0x11)
			} else {
				step(&p, 0x23)
			}
			i += 1
			if i >= n do break
		}
	} else {
		i := 0
		for {
			if (i + bits) & 2 != 0 {
				step(&p, 0x35)
			} else {
				step(&p, 0x47)
			}
			i += 1
			if i >= n do break
		}
	}
	step(&p, 0x59)
	return p
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 4 do break
		n := -1
		for {
			n += 1
			if n >= 5 do break
			r = (r * 0x101 + choose(i, n)) & 0x7fff_ffff
		}
	}
	return r
}
`, main_())
}
@(test) wasm_if_shared_loop_exits :: proc(t: ^testing.T) {



step :: proc(p: ^int, digit: int) {
	p^ = (p^ * 3 + digit) & 0xffff
}

choose :: proc(bits: int) -> int {
	p := 0
	i := -1
	for {
		i += 1
		if i >= 5 do break
		if bits & 1 != 0 {
			if i == 1 do continue
			if bits & 2 != 0 {
				step(&p, 0x11)
				if i == 3 do break
			} else {
				step(&p, 0x23)
				if i == 2 do break
			}
		} else {
			if i == 2 do continue
			if bits & 4 != 0 {
				step(&p, 0x35)
				if i == 3 do break
			} else {
				step(&p, 0x47)
				if i == 4 do break
			}
		}
		step(&p, 0x59)
	}
	step(&p, 0x6b)
	return p
}

main_ :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 8 do break
		r = (r * 0x101 + choose(i)) & 0x7fff_ffff
	}
	return r
}

run_test(t, `wasm_if_shared_loop_exits`, `
package main

step :: proc(p: ^int, digit: int) {
	p^ = (p^ * 3 + digit) & 0xffff
}

choose :: proc(bits: int) -> int {
	p := 0
	i := -1
	for {
		i += 1
		if i >= 5 do break
		if bits & 1 != 0 {
			if i == 1 do continue
			if bits & 2 != 0 {
				step(&p, 0x11)
				if i == 3 do break
			} else {
				step(&p, 0x23)
				if i == 2 do break
			}
		} else {
			if i == 2 do continue
			if bits & 4 != 0 {
				step(&p, 0x35)
				if i == 3 do break
			} else {
				step(&p, 0x47)
				if i == 4 do break
			}
		}
		step(&p, 0x59)
	}
	step(&p, 0x6b)
	return p
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 8 do break
		r = (r * 0x101 + choose(i)) & 0x7fff_ffff
	}
	return r
}
`, main_())
}
@(test) wasm_if_switch_joins :: proc(t: ^testing.T) {



step :: proc(p: ^int, digit: int) {
	p^ = p^ * 0x10 + digit
}

choose :: proc(bits: int) -> int {
	p := 0
	if bits & 1 != 0 {
		switch bits & 6 {
		case 0:
			step(&p, 1)
		case 2:
			step(&p, 2)
		case:
			step(&p, 3)
		}
		step(&p, 4)
	} else {
		step(&p, 5)
		switch bits & 6 {
		case 0:
			step(&p, 6)
		case 4:
			step(&p, 7)
		case:
			step(&p, 8)
		}
	}
	if bits & 8 != 0 {
		step(&p, 9)
	} else {
		step(&p, 0xa)
	}
	return p
}

main_ :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 0x10 do break
		r = (r * 0x101 + choose(i)) & 0x7fff_ffff
	}
	return r
}

run_test(t, `wasm_if_switch_joins`, `
package main

step :: proc(p: ^int, digit: int) {
	p^ = p^ * 0x10 + digit
}

choose :: proc(bits: int) -> int {
	p := 0
	if bits & 1 != 0 {
		switch bits & 6 {
		case 0:
			step(&p, 1)
		case 2:
			step(&p, 2)
		case:
			step(&p, 3)
		}
		step(&p, 4)
	} else {
		step(&p, 5)
		switch bits & 6 {
		case 0:
			step(&p, 6)
		case 4:
			step(&p, 7)
		case:
			step(&p, 8)
		}
	}
	if bits & 8 != 0 {
		step(&p, 9)
	} else {
		step(&p, 0xa)
	}
	return p
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 0x10 do break
		r = (r * 0x101 + choose(i)) & 0x7fff_ffff
	}
	return r
}
`, main_())
}
@(test) wasm_if_loop_carried_parallel_values :: proc(t: ^testing.T) {



step :: proc(p: ^int, digit: int) {
	p^ = (p^ * 3 + digit) & 0xffff
}

choose :: proc(bits: int) -> int {
	p := 0
	a, b, c := 1, 3, 7
	x: i32 = 0x11
	y: f64 = 0x23
	i := -1
	for {
		i += 1
		if i >= 5 do break
		if (bits + i) & 1 != 0 {
			a, b, c = b, c, a
			x += i32(a)
			y += f64(b)
			step(&p, a)
		} else {
			a, b, c = c, a, b
			x -= i32(b)
			y -= f64(c)
			step(&p, c)
		}
		if (bits + i) & 2 != 0 {
			step(&p, int(x))
		} else {
			step(&p, int(y))
		}
	}
	return p + a * 0x100 + b * 0x10 + c + int(x) + int(y)
}

main_ :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 4 do break
		r = (r * 0x101 + choose(i)) & 0x7fff_ffff
	}
	return r
}

run_test(t, `wasm_if_loop_carried_parallel_values`, `
package main

step :: proc(p: ^int, digit: int) {
	p^ = (p^ * 3 + digit) & 0xffff
}

choose :: proc(bits: int) -> int {
	p := 0
	a, b, c := 1, 3, 7
	x: i32 = 0x11
	y: f64 = 0x23
	i := -1
	for {
		i += 1
		if i >= 5 do break
		if (bits + i) & 1 != 0 {
			a, b, c = b, c, a
			x += i32(a)
			y += f64(b)
			step(&p, a)
		} else {
			a, b, c = c, a, b
			x -= i32(b)
			y -= f64(c)
			step(&p, c)
		}
		if (bits + i) & 2 != 0 {
			step(&p, int(x))
		} else {
			step(&p, int(y))
		}
	}
	return p + a * 0x100 + b * 0x10 + c + int(x) + int(y)
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 4 do break
		r = (r * 0x101 + choose(i)) & 0x7fff_ffff
	}
	return r
}
`, main_())
}
@(test) wasm_if_returns_inside_loop_arms :: proc(t: ^testing.T) {



step :: proc(p: ^int, digit: int) {
	p^ = p^ * 3 + digit
}

choose :: proc(bits: int, limit: int) -> int {
	p := 0
	if bits & 1 != 0 {
		i := -1
		for {
			i += 1
			if i >= 4 do break
			if i == limit do return p + 0x100
			if (bits + i) & 2 != 0 {
				step(&p, 0x11)
			} else {
				step(&p, 0x23)
			}
		}
		step(&p, 0x35)
	} else {
		i := -1
		for {
			i += 1
			if i >= 4 do break
			if i == limit do return p + 0x200
			if (bits + i) & 2 != 0 {
				step(&p, 0x47)
			} else {
				step(&p, 0x59)
			}
		}
		step(&p, 0x6b)
	}
	step(&p, 0x7d)
	return p
}

main_ :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 4 do break
		limit := -1
		for {
			limit += 1
			if limit >= 5 do break
			r = (r * 0x101 + choose(i, limit)) & 0x7fff_ffff
		}
	}
	return r
}

run_test(t, `wasm_if_returns_inside_loop_arms`, `
package main

step :: proc(p: ^int, digit: int) {
	p^ = p^ * 3 + digit
}

choose :: proc(bits: int, limit: int) -> int {
	p := 0
	if bits & 1 != 0 {
		i := -1
		for {
			i += 1
			if i >= 4 do break
			if i == limit do return p + 0x100
			if (bits + i) & 2 != 0 {
				step(&p, 0x11)
			} else {
				step(&p, 0x23)
			}
		}
		step(&p, 0x35)
	} else {
		i := -1
		for {
			i += 1
			if i >= 4 do break
			if i == limit do return p + 0x200
			if (bits + i) & 2 != 0 {
				step(&p, 0x47)
			} else {
				step(&p, 0x59)
			}
		}
		step(&p, 0x6b)
	}
	step(&p, 0x7d)
	return p
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 4 do break
		limit := -1
		for {
			limit += 1
			if limit >= 5 do break
			r = (r * 0x101 + choose(i, limit)) & 0x7fff_ffff
		}
	}
	return r
}
`, main_())
}
@(test) wasm_if_continue_opposite_early_return :: proc(t: ^testing.T) {



choose :: proc(p: ^int, bits: int) -> int {
	p^ = 0
	i := -1
	for {
		i += 1
		if i >= 2 do break
		if (bits + p^) & 3 != 1 {
			if (bits + p^) & 3 == 0 do continue
		} else {
			if (bits + p^) & 0xe == 0 do return p^
		}
		p^ = (p^ * 3 + 0x43) & 0xffff
	}
	return p^
}

main_ :: proc() -> int {
	@(static) seed := 0
	p := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 0x10 do break
		r = (r * 0x101 + choose(&p, i)) & 0x7fff_ffff
	}
	return r + p
}

run_test(t, `wasm_if_continue_opposite_early_return`, `
package main

choose :: proc(p: ^int, bits: int) -> int {
	p^ = 0
	i := -1
	for {
		i += 1
		if i >= 2 do break
		if (bits + p^) & 3 != 1 {
			if (bits + p^) & 3 == 0 do continue
		} else {
			if (bits + p^) & 0xe == 0 do return p^
		}
		p^ = (p^ * 3 + 0x43) & 0xffff
	}
	return p^
}

main :: proc() -> int {
	@(static) seed := 0
	p := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 0x10 do break
		r = (r * 0x101 + choose(&p, i)) & 0x7fff_ffff
	}
	return r + p
}
`, main_())
}
@(test) if_statement_with_register_pressure :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	x := 0
	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16

	b0 := a0*a8  + a15
	b1 := a1*a9  + a14
	b2 := a2*a10 + a13
	b3 := a3*a11 + a12
	b4 := a4*a12 + a11
	b5 := a5*a13 + a10
	b6 := a6*a14 + a9
	b7 := a7*a15 + a8

	c0 := b0 + b4
	c1 := b1 + b5
	c2 := b2 + b6
	c3 := b3 + b7

	d0 := c0
	d1 := c1
	d2 := c2
	d3 := c3

	if x == x {
		d0 = d0*a0 + a15
		d1 = d1*a1 + a14
		d2 = d2*a2 + a13
		d3 = d3*a3 + a12
	}

	e0 := d0*d1 + b0 + b1
	e1 := d2*d3 + b2 + b3
	e2 := d0*d2 + b4 + b5
	e3 := d1*d3 + b6 + b7

	f0 := e0
	f1 := e1
	f2 := e2
	f3 := e3

	if a0 == a0 {
		f0 = f0*a4 + a11
		f1 = f1*a5 + a10
		f2 = f2*a6 + a9
		f3 = f3*a7 + a8
	}

	return a0+a1+a2+a3+a4+a5+a6+a7+
		a8+a9+a10+a11+a12+a13+a14+a15+
		b0+b1+b2+b3+b4+b5+b6+b7+
		c0+c1+c2+c3+
		d0+d1+d2+d3+
		e0+e1+e2+e3+
		f0+f1+f2+f3
}

run_test(t, `if_statement_with_register_pressure`, `
package main

opt_level :: "none"

main :: proc() -> int {
	x := 0
	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16

	b0 := a0*a8  + a15
	b1 := a1*a9  + a14
	b2 := a2*a10 + a13
	b3 := a3*a11 + a12
	b4 := a4*a12 + a11
	b5 := a5*a13 + a10
	b6 := a6*a14 + a9
	b7 := a7*a15 + a8

	c0 := b0 + b4
	c1 := b1 + b5
	c2 := b2 + b6
	c3 := b3 + b7

	d0 := c0
	d1 := c1
	d2 := c2
	d3 := c3

	if x == x {
		d0 = d0*a0 + a15
		d1 = d1*a1 + a14
		d2 = d2*a2 + a13
		d3 = d3*a3 + a12
	}

	e0 := d0*d1 + b0 + b1
	e1 := d2*d3 + b2 + b3
	e2 := d0*d2 + b4 + b5
	e3 := d1*d3 + b6 + b7

	f0 := e0
	f1 := e1
	f2 := e2
	f3 := e3

	if a0 == a0 {
		f0 = f0*a4 + a11
		f1 = f1*a5 + a10
		f2 = f2*a6 + a9
		f3 = f3*a7 + a8
	}

	return a0+a1+a2+a3+a4+a5+a6+a7+
		a8+a9+a10+a11+a12+a13+a14+a15+
		b0+b1+b2+b3+b4+b5+b6+b7+
		c0+c1+c2+c3+
		d0+d1+d2+d3+
		e0+e1+e2+e3+
		f0+f1+f2+f3
}
`, main_())
}
@(test) if_statement_peepholes :: proc(t: ^testing.T) {



opt_level :: "none"

opaques :: proc(x: int) -> int {
	return x
}

test_signed :: proc(a: int, b: int) -> int {
	if a == b do return 1
	if a != b do return 2

	if a < b do return 3
	if a >= b do return 4

	if a > b do return 5
	if a <= b do return 6

	return 0
}

test_unsigned :: proc(a: uint, b: uint) -> uint {
	if a == b do return 10
	if a != b do return 20

	if a < b do return 30
	if a >= b do return 40

	if a > b do return 50
	if a <= b do return 60

	return 0
}

test_mixed_patterns :: proc(x: int) -> int {
	a := opaques(x)
	b := opaques(x + 1)

	if a < b {
		if a <= b {
			if a != b {
				return 100
			}
		}
	}

	if a > b {
		if a >= b {
			if a == b {
				return 200
			}
		}
	}

	return 0
}

main_ :: proc() -> int {
	r := 0

	r += test_signed(10, 20)
	r += test_signed(20, 20)
	r += test_signed(30, 10)

	r += int(test_unsigned(10, 20))
	r += int(test_unsigned(20, 20))
	r += int(test_unsigned(30, 10))

	r += test_mixed_patterns(42)

	return r
}

run_test(t, `if_statement_peepholes`, `
package main

opt_level :: "none"

opaques :: proc(x: int) -> int {
	return x
}

test_signed :: proc(a: int, b: int) -> int {
	if a == b do return 1
	if a != b do return 2

	if a < b do return 3
	if a >= b do return 4

	if a > b do return 5
	if a <= b do return 6

	return 0
}

test_unsigned :: proc(a: uint, b: uint) -> uint {
	if a == b do return 10
	if a != b do return 20

	if a < b do return 30
	if a >= b do return 40

	if a > b do return 50
	if a <= b do return 60

	return 0
}

test_mixed_patterns :: proc(x: int) -> int {
	a := opaques(x)
	b := opaques(x + 1)

	if a < b {
		if a <= b {
			if a != b {
				return 100
			}
		}
	}

	if a > b {
		if a >= b {
			if a == b {
				return 200
			}
		}
	}

	return 0
}

main :: proc() -> int {
	r := 0

	r += test_signed(10, 20)
	r += test_signed(20, 20)
	r += test_signed(30, 10)

	r += int(test_unsigned(10, 20))
	r += int(test_unsigned(20, 20))
	r += int(test_unsigned(30, 10))

	r += test_mixed_patterns(42)

	return r
}
`, main_())
}
@(test) different_shift_peeps :: proc(t: ^testing.T) {



opt_level :: "none"

test_imm_shifts :: proc(a: int) -> int {
	return a << 3 + a >> 3 + int(u64(a) >> 5)
}

test_imm_inplace_shifts :: proc(a: ^int, b: ^uint) -> int {
	a^ = a^ << 2
	a^ = a^ >> 5
	b^ = b^ >> 4
	return a^ + int(b^)
}

test_inplace_shifts :: proc(a: ^int, b: ^uint, v: uint) -> int {
	a^ = a^ << v
	a^ = a^ >> v
	b^ = b^ >> v
	return a^ + int(b^)
}

main_ :: proc() -> int {
	a: int = 0 - 5
	b: uint = 20

	return test_imm_shifts(0 - 1) +
		test_imm_inplace_shifts(&a, &b) +
		test_inplace_shifts(&a, &b, 4)
}

run_test(t, `different_shift_peeps`, `
package main

opt_level :: "none"

test_imm_shifts :: proc(a: int) -> int {
	return a << 3 + a >> 3 + int(u64(a) >> 5)
}

test_imm_inplace_shifts :: proc(a: ^int, b: ^uint) -> int {
	a^ = a^ << 2
	a^ = a^ >> 5
	b^ = b^ >> 4
	return a^ + int(b^)
}

test_inplace_shifts :: proc(a: ^int, b: ^uint, v: uint) -> int {
	a^ = a^ << v
	a^ = a^ >> v
	b^ = b^ >> v
	return a^ + int(b^)
}

main :: proc() -> int {
	a: int = 0 - 5
	b: uint = 20

	return test_imm_shifts(0 - 1) +
		test_imm_inplace_shifts(&a, &b) +
		test_inplace_shifts(&a, &b, 4)
}
`, main_())
}
@(test) exhaustive_mem_shift_peeps :: proc(t: ^testing.T) {



opt_level :: "none"

test_mem_shifts :: proc(
	si8: ^$A,
	su8: ^$B,
	v: uint,
) -> int {
	r := 0

	si8^ = si8^ << v
	si8^ = si8^ >> v
	r += int(si8^)

	su8^ = su8^ >> v
	su8^ = su8^ << v
	r += int(su8^)

	return r
}

test_mem_imm_shifts :: proc(
	si8: ^$A,
	su8: ^$B,
) -> int {
	r := 0

	si8^ = si8^ << 3
	si8^ = si8^ >> 3
	r += int(si8^)

	su8^ = su8^ >> 2
	su8^ = su8^ << 2
	r += int(su8^)

	return r
}

main_ :: proc() -> int {
	si8: i8 = 0-33
	su8: u8 = 201

	si16: i16 = 0-1234
	su16: u16 = 54321

	si32: i32 = 0-123456
	su32: u32 = 123456

	si64: i64 = 0-123456789
	su64: u64 = 123456789

	v := uint(3)

	return (
		test_mem_shifts(&si8, &su8, v) +
		test_mem_shifts(&si16, &su16, v) +
		test_mem_shifts(&si32, &su32, v) +
		test_mem_shifts(&si64, &su64, v) +
		test_mem_imm_shifts(&si8, &su8) +
		test_mem_imm_shifts(&si16, &su16) +
		test_mem_imm_shifts(&si32, &su32) +
		test_mem_imm_shifts(&si64, &su64) \
	)
}

run_test(t, `exhaustive_mem_shift_peeps`, `
package main

opt_level :: "none"

test_mem_shifts :: proc(
	si8: ^$A,
	su8: ^$B,
	v: uint,
) -> int {
	r := 0

	si8^ = si8^ << v
	si8^ = si8^ >> v
	r += int(si8^)

	su8^ = su8^ >> v
	su8^ = su8^ << v
	r += int(su8^)

	return r
}

test_mem_imm_shifts :: proc(
	si8: ^$A,
	su8: ^$B,
) -> int {
	r := 0

	si8^ = si8^ << 3
	si8^ = si8^ >> 3
	r += int(si8^)

	su8^ = su8^ >> 2
	su8^ = su8^ << 2
	r += int(su8^)

	return r
}

main :: proc() -> int {
	si8: i8 = 0-33
	su8: u8 = 201

	si16: i16 = 0-1234
	su16: u16 = 54321

	si32: i32 = 0-123456
	su32: u32 = 123456

	si64: i64 = 0-123456789
	su64: u64 = 123456789

	v := uint(3)

	return (
		test_mem_shifts(&si8, &su8, v) +
		test_mem_shifts(&si16, &su16, v) +
		test_mem_shifts(&si32, &su32, v) +
		test_mem_shifts(&si64, &su64, v) +
		test_mem_imm_shifts(&si8, &su8) +
		test_mem_imm_shifts(&si16, &su16) +
		test_mem_imm_shifts(&si32, &su32) +
		test_mem_imm_shifts(&si64, &su64) \
	)
}
`, main_())
}
@(test) unary_ops :: proc(t: ^testing.T) {



opt_level :: "none"

test_not_reg :: proc(x: bool) -> bool {
	return !x
}

test_not_i8 :: proc(x: ^bool) -> bool {
	x^ = !x^
	return x^
}

test_bitnot_reg :: proc(x: int) -> int {
	return ~x
}

test_bitnot :: proc(x: ^$T) -> int {
	x^ = ~x^
	return int(x^)
}

test_neg_reg :: proc(x: int) -> int {
	return -x
}

test_bitnot_reg_u8 :: proc(x: u8) -> int {
	return int(~x)
}

test_neg :: proc(x: ^$T) -> int {
	x^ = -x^
	return int(x^)
}

main_ :: proc() -> int {
	a8: i8 = -5
	b8: u8 = 200

	a16: i16 = -1000
	b16: u16 = 40000

	a32: i32 = -100000
	b32: u32 = 100000

	a64: i64 = -100000000
	b64: u64 = 100000000

	r := 0

	r += int(test_not_reg(false))
	r += int(test_not_reg(true))

	r += test_bitnot_reg(123)
	r += test_bitnot_reg_u8(123)
	r += test_bitnot(&a8)
	r += test_bitnot(&b8)
	r += test_bitnot(&a16)
	r += test_bitnot(&b16)
	r += test_bitnot(&a32)
	r += test_bitnot(&b32)
	r += test_bitnot(&a64)
	r += test_bitnot(&b64)

	r += test_neg_reg(7)
	r += test_neg(&a8)
	r += test_neg(&b8)
	r += test_neg(&a16)
	r += test_neg(&b16)
	r += test_neg(&a32)
	r += test_neg(&b32)
	r += test_neg(&a64)
	r += test_neg(&b64)

	return r
}

run_test(t, `unary_ops`, `
package main

opt_level :: "none"

test_not_reg :: proc(x: bool) -> bool {
	return !x
}

test_not_i8 :: proc(x: ^bool) -> bool {
	x^ = !x^
	return x^
}

test_bitnot_reg :: proc(x: int) -> int {
	return ~x
}

test_bitnot :: proc(x: ^$T) -> int {
	x^ = ~x^
	return int(x^)
}

test_neg_reg :: proc(x: int) -> int {
	return -x
}

test_bitnot_reg_u8 :: proc(x: u8) -> int {
	return int(~x)
}

test_neg :: proc(x: ^$T) -> int {
	x^ = -x^
	return int(x^)
}

main :: proc() -> int {
	a8: i8 = -5
	b8: u8 = 200

	a16: i16 = -1000
	b16: u16 = 40000

	a32: i32 = -100000
	b32: u32 = 100000

	a64: i64 = -100000000
	b64: u64 = 100000000

	r := 0

	r += int(test_not_reg(false))
	r += int(test_not_reg(true))

	r += test_bitnot_reg(123)
	r += test_bitnot_reg_u8(123)
	r += test_bitnot(&a8)
	r += test_bitnot(&b8)
	r += test_bitnot(&a16)
	r += test_bitnot(&b16)
	r += test_bitnot(&a32)
	r += test_bitnot(&b32)
	r += test_bitnot(&a64)
	r += test_bitnot(&b64)

	r += test_neg_reg(7)
	r += test_neg(&a8)
	r += test_neg(&b8)
	r += test_neg(&a16)
	r += test_neg(&b16)
	r += test_neg(&a32)
	r += test_neg(&b32)
	r += test_neg(&a64)
	r += test_neg(&b64)

	return r
}
`, main_())
}
@(test) integer_conversion_narrowing_across_widths :: proc(t: ^testing.T) {



opt_level :: "none"

narrow :: proc(x: i64, y: u64) -> int {
	a := i32(x)
	b := i16(a)
	c := i8(b)
	d := u32(y)
	e := u16(d)
	f := u8(e)

	return int(a) + int(b) + int(c) +
		int(i16(x)) + int(i8(x)) + int(i8(a)) +
		int(d) + int(e) + int(f) +
		int(u16(y)) + int(u8(y)) + int(u8(d))
}

main_ :: proc() -> int {
	return narrow(-257, 0x1234_5678_89ab_cdef)
}

run_test(t, `integer_conversion_narrowing_across_widths`, `
package main

opt_level :: "none"

narrow :: proc(x: i64, y: u64) -> int {
	a := i32(x)
	b := i16(a)
	c := i8(b)
	d := u32(y)
	e := u16(d)
	f := u8(e)

	return int(a) + int(b) + int(c) +
		int(i16(x)) + int(i8(x)) + int(i8(a)) +
		int(d) + int(e) + int(f) +
		int(u16(y)) + int(u8(y)) + int(u8(d))
}

main :: proc() -> int {
	return narrow(-257, 0x1234_5678_89ab_cdef)
}
`, main_())
}
@(test) extend_reduce_integer_chain :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	vl: i16 = -1000
	return int(u8(vl))
}

run_test(t, `extend_reduce_integer_chain`, `
package main

opt_level :: "none"

main :: proc() -> int {
	vl: i16 = -1000
	return int(u8(vl))
}
`, main_())
}
@(test) loops :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	n := 10
	a := 0
	b := 1
	for {
		c := a + b
		a = b
		b = c
		if n == 0 do break
		n -= 1
	}

	return a
}

run_test(t, `loops`, `
package main

opt_level :: "none"

main :: proc() -> int {
	n := 10
	a := 0
	b := 1
	for {
		c := a + b
		a = b
		b = c
		if n == 0 do break
		n -= 1
	}

	return a
}
`, main_())
}
@(test) c_style_for_loops :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	sum := 0
	for i := 0; i < 6; i += 1 {
		sum += i
	}
	for i := 3; i > 0; i -= 1 {
		sum += i * 10
	}
	for i := 4; i < 4; i += 1 {
		sum += 0x1000
	}
	return sum
}

run_test(t, `c_style_for_loops`, `
package main

main :: proc() -> int {
	sum := 0
	for i := 0; i < 6; i += 1 {
		sum += i
	}
	for i := 3; i > 0; i -= 1 {
		sum += i * 10
	}
	for i := 4; i < 4; i += 1 {
		sum += 0x1000
	}
	return sum
}
`, main_())
}
@(test) c_style_for_omitted_clauses :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	i := 0
	sum := 0
	for i < 4 {
		i += 1
		if i == 2 do continue
		sum += i
	}
	for ; i < 6; {
		i += 1
		sum += i
	}
	for ; ; i += 1 {
		if i == 8 do break
		sum += i
	}
	for j := 0; ; j += 1 {
		if j == 3 do break
		sum += j
	}
	for false {
		sum += 0x1000
	}
	return sum + i
}

run_test(t, `c_style_for_omitted_clauses`, `
package main

main :: proc() -> int {
	i := 0
	sum := 0
	for i < 4 {
		i += 1
		if i == 2 do continue
		sum += i
	}
	for ; i < 6; {
		i += 1
		sum += i
	}
	for ; ; i += 1 {
		if i == 8 do break
		sum += i
	}
	for j := 0; ; j += 1 {
		if j == 3 do break
		sum += j
	}
	for false {
		sum += 0x1000
	}
	return sum + i
}
`, main_())
}
@(test) c_style_for_continue_and_break :: proc(t: ^testing.T) {



step :: proc(i: int, calls: ^int) -> int {
	calls^ += 1
	return i + 1
}

main_ :: proc() -> int {
	calls := 0
	i := 0
	sum := 0
	for ; i < 8; i = step(i, &calls) {
		if i == 1 do continue
		if i == 5 do break
		sum += i
	}
	return sum + calls * 10 + i * 100
}

run_test(t, `c_style_for_continue_and_break`, `
package main

step :: proc(i: int, calls: ^int) -> int {
	calls^ += 1
	return i + 1
}

main :: proc() -> int {
	calls := 0
	i := 0
	sum := 0
	for ; i < 8; i = step(i, &calls) {
		if i == 1 do continue
		if i == 5 do break
		sum += i
	}
	return sum + calls * 10 + i * 100
}
`, main_())
}
@(test) c_style_for_initializer_scope :: proc(t: ^testing.T) {



less :: proc(i: ^int) -> bool { return i^ < 4 }
step :: proc(i: ^int) -> int { return i^ + 1 }

main_ :: proc() -> int {
	i := 0x20
	sum := 0
	for i := 0; less(&i); i = step(&i) {
		j := i + 1
		sum += j
	}
	for i := 0; i < 2; i += 1 {
		i := 7
		sum += i
	}
	return sum + i
}

run_test(t, `c_style_for_initializer_scope`, `
package main

less :: proc(i: ^int) -> bool { return i^ < 4 }
step :: proc(i: ^int) -> int { return i^ + 1 }

main :: proc() -> int {
	i := 0x20
	sum := 0
	for i := 0; less(&i); i = step(&i) {
		j := i + 1
		sum += j
	}
	for i := 0; i < 2; i += 1 {
		i := 7
		sum += i
	}
	return sum + i
}
`, main_())
}
@(test) c_style_for_labelled_control :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	sum := 0
	outer: for i := 0; i < 4; i += 1 {
		x := i + 10
		for j := 0; j < 3; j += 1 {
			y := x + j
			switch j {
			case 1:
				if i == 2 do break outer
				continue outer
			case:
				sum += y
			}
		}
	}
	return sum
}

run_test(t, `c_style_for_labelled_control`, `
package main

main :: proc() -> int {
	sum := 0
	outer: for i := 0; i < 4; i += 1 {
		x := i + 10
		for j := 0; j < 3; j += 1 {
			y := x + j
			switch j {
			case 1:
				if i == 2 do break outer
				continue outer
			case:
				sum += y
			}
		}
	}
	return sum
}
`, main_())
}
@(test) c_style_for_returning_body :: proc(t: ^testing.T) {



choose :: proc(n: int) -> int {
	for i := 0; i < n; i += 1 {
		return i + 7
	}
	return 3
}

main_ :: proc() -> int {
	return choose(0) + choose(4)
}

run_test(t, `c_style_for_returning_body`, `
package main

choose :: proc(n: int) -> int {
	for i := 0; i < n; i += 1 {
		return i + 7
	}
	return 3
}

main :: proc() -> int {
	return choose(0) + choose(4)
}
`, main_())
}
@(test) integer_range_iteration :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	sum := 0
	for v, i in -3 ..< 4 {
		sum += v * 10 + i
	}
	for v in 2 ..= 5 {
		sum += v
	}
	for _, i in 8 ..< 11 {
		sum += i * 100
	}
	return sum
}

run_test(t, `integer_range_iteration`, `
package main

main :: proc() -> int {
	sum := 0
	for v, i in -3 ..< 4 {
		sum += v * 10 + i
	}
	for v in 2 ..= 5 {
		sum += v
	}
	for _, i in 8 ..< 11 {
		sum += i * 100
	}
	return sum
}
`, main_())
}
@(test) integer_range_empty_and_singleton :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	lo := 5
	hi := 3
	sum := 0
	for v in lo ..< lo {
		sum += v + 0x1000
	}
	for v in lo ..< hi {
		sum += v + 0x1000
	}
	for v in lo ..= hi {
		sum += v + 0x1000
	}
	for v, i in lo ..= lo {
		sum += v + i
	}
	return sum
}

run_test(t, `integer_range_empty_and_singleton`, `
package main

main :: proc() -> int {
	lo := 5
	hi := 3
	sum := 0
	for v in lo ..< lo {
		sum += v + 0x1000
	}
	for v in lo ..< hi {
		sum += v + 0x1000
	}
	for v in lo ..= hi {
		sum += v + 0x1000
	}
	for v, i in lo ..= lo {
		sum += v + i
	}
	return sum
}
`, main_())
}
@(test) integer_range_typed_bounds :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	lo: u64 = 0x8000_0000_0000_0000
	hi := lo + 3
	sum := 0
	for v, i in lo ..< hi {
		x: u64 = v - lo
		y: int = i
		sum += int(x) + y * 10
	}
	end: u8 = 4
	for v in 1 ..< end {
		x: u8 = v
		sum += int(x)
	}
	for v in i8(-3) ..= 1 {
		x: i8 = v
		sum += int(x)
	}
	return sum
}

run_test(t, `integer_range_typed_bounds`, `
package main

main :: proc() -> int {
	lo: u64 = 0x8000_0000_0000_0000
	hi := lo + 3
	sum := 0
	for v, i in lo ..< hi {
		x: u64 = v - lo
		y: int = i
		sum += int(x) + y * 10
	}
	end: u8 = 4
	for v in 1 ..< end {
		x: u8 = v
		sum += int(x)
	}
	for v in i8(-3) ..= 1 {
		x: i8 = v
		sum += int(x)
	}
	return sum
}
`, main_())
}
@(test) integer_range_bound_evaluation :: proc(t: ^testing.T) {



bound :: proc(calls: ^int, value: int) -> int {
	calls^ += 1
	return value
}

main_ :: proc() -> int {
	starts := 0
	ends := 0
	sum := 0
	for v in bound(&starts, 2) ..< bound(&ends, 5) {
		sum += v
	}
	hi := 3
	for v in 0 ..= hi {
		if v == 1 do hi = 4
		sum += v
	}
	return sum + starts * 100 + ends * 10
}

run_test(t, `integer_range_bound_evaluation`, `
package main

bound :: proc(calls: ^int, value: int) -> int {
	calls^ += 1
	return value
}

main :: proc() -> int {
	starts := 0
	ends := 0
	sum := 0
	for v in bound(&starts, 2) ..< bound(&ends, 5) {
		sum += v
	}
	hi := 3
	for v in 0 ..= hi {
		if v == 1 do hi = 4
		sum += v
	}
	return sum + starts * 100 + ends * 10
}
`, main_())
}
@(test) integer_range_continue_and_labelled_control :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	sum := 0
	outer: for v, i in 2 ..< 6 {
		for j in 0 ..= 3 {
			x := v + j
			if j == 1 do continue outer
			sum += x + i * 10
		}
	}
	for v, i in 0 ..= 5 {
		if v == 1 do continue
		if v == 4 do break
		sum += v + i
	}
	return sum
}

run_test(t, `integer_range_continue_and_labelled_control`, `
package main

main :: proc() -> int {
	sum := 0
	outer: for v, i in 2 ..< 6 {
		for j in 0 ..= 3 {
			x := v + j
			if j == 1 do continue outer
			sum += x + i * 10
		}
	}
	for v, i in 0 ..= 5 {
		if v == 1 do continue
		if v == 4 do break
		sum += v + i
	}
	return sum
}
`, main_())
}
@(test) integer_range_inclusive_limits :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	sum := 0
	count := 0
	for v in u8(0xfe) ..= u8(0xff) {
		sum += int(v)
		count += 1
		if count > 3 do break
		continue
	}
	for v in i8(0x7e) ..= i8(0x7f) {
		sum += int(v)
		count += 1
		if count > 6 do break
	}
	for v, i in u64(0xffff_ffff_ffff_fffe) ..= u64(0xffff_ffff_ffff_ffff) {
		sum += int(v & 0xff) + i
		count += 1
		if count > 9 do break
	}
	for v in i64(0x7fff_ffff_ffff_fffe) ..= i64(0x7fff_ffff_ffff_ffff) {
		sum += int(v & 0xff)
		count += 1
		if count > 12 do break
	}
	return sum + count * 1000
}

run_test(t, `integer_range_inclusive_limits`, `
package main

main :: proc() -> int {
	sum := 0
	count := 0
	for v in u8(0xfe) ..= u8(0xff) {
		sum += int(v)
		count += 1
		if count > 3 do break
		continue
	}
	for v in i8(0x7e) ..= i8(0x7f) {
		sum += int(v)
		count += 1
		if count > 6 do break
	}
	for v, i in u64(0xffff_ffff_ffff_fffe) ..= u64(0xffff_ffff_ffff_ffff) {
		sum += int(v & 0xff) + i
		count += 1
		if count > 9 do break
	}
	for v in i64(0x7fff_ffff_ffff_fffe) ..= i64(0x7fff_ffff_ffff_ffff) {
		sum += int(v & 0xff)
		count += 1
		if count > 12 do break
	}
	return sum + count * 1000
}
`, main_())
}
@(test) integer_range_initializer_scope :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	n := 0x20
	sum := 0
	for n := 4; v, i in 1 ..= n {
		sum += v + i
	}
	return sum + n
}

run_test(t, `integer_range_initializer_scope`, `
package main

main :: proc() -> int {
	n := 0x20
	sum := 0
	for n := 4; v, i in 1 ..= n {
		sum += v + i
	}
	return sum + n
}
`, main_())
}
@(test) fail_c_style_for_condition :: proc(t: ^testing.T) {
run_test(t, `fail_c_style_for_condition`, `
package main

main :: proc() -> int {
	for i := 0; i; i += 1 {}
	return 0
}
`, 0)
}
@(test) fail_c_style_for_initializer_scope :: proc(t: ^testing.T) {
run_test(t, `fail_c_style_for_initializer_scope`, `
package main

main :: proc() -> int {
	for i := 0; i < 1; i += 1 {}
	return i
}
`, 0)
}
@(test) fail_c_style_for_post_scope :: proc(t: ^testing.T) {
run_test(t, `fail_c_style_for_post_scope`, `
package main

main :: proc() -> int {
	for i := 0; i < 1; i += step {
		step := 1
	}
	return 0
}
`, 0)
}
@(test) fail_integer_range_bounds :: proc(t: ^testing.T) {
run_test(t, `fail_integer_range_bounds`, `
package main

main :: proc() -> int {
	for v in 1.0 ..< 3.0 {}
	for v in false ..= true {}
	for v in i32(0) ..< u32(3) {}
	return 0
}
`, 0)
}
@(test) fail_integer_range_bindings :: proc(t: ^testing.T) {
run_test(t, `fail_integer_range_bindings`, `
package main

main :: proc() -> int {
	for v, i in 0 ..< 3 {
		v = 1
		i = 2
	}
	for v, i, extra in 0 ..< 3 {}
	for &v in 0 ..< 3 {}
	return 0
}
`, 0)
}
@(test) fail_integer_range_scope :: proc(t: ^testing.T) {
run_test(t, `fail_integer_range_scope`, `
package main

main :: proc() -> int {
	for n := 3; v, i in 0 ..< n {}
	return n + v + i
}
`, 0)
}
@(test) fail_integer_range_reverse :: proc(t: ^testing.T) {
run_test(t, `fail_integer_range_reverse`, `
package main

main :: proc() -> int {
	#reverse for v in 0 ..< 3 {}
	return 0
}
`, 0)
}
@(test) nested_loops :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	x := 3
	sum := 0
	i := 0
	for {
		if i == x do break
		j := 0
		for {
			if j == x do break
			sum += i * j
			j += 1
		}
		i += 1
	}

	return sum
}

run_test(t, `nested_loops`, `
package main

opt_level :: "none"

main :: proc() -> int {
	x := 3
	sum := 0
	i := 0
	for {
		if i == x do break
		j := 0
		for {
			if j == x do break
			sum += i * j
			j += 1
		}
		i += 1
	}

	return sum
}
`, main_())
}
@(test) rotated_nested_loops :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	x := 3
	sum := 0
	i := 0
	for {
		j := 0
		for {
			sum += i * j
			j += 1
			if j > x do break
		}
		i += 1
		if i > x do break
	}

	return sum
}

run_test(t, `rotated_nested_loops`, `
package main

opt_level :: "none"

main :: proc() -> int {
	x := 3
	sum := 0
	i := 0
	for {
		j := 0
		for {
			sum += i * j
			j += 1
			if j > x do break
		}
		i += 1
		if i > x do break
	}

	return sum
}
`, main_())
}
@(test) exemplar_affine_loop :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	arr: [8]int
	i := 0
	for {
		if i < len(arr) {
			arr[i] = i
			i += 1
		} else do break
	}

	return 0
}

run_test(t, `exemplar_affine_loop`, `
package main

opt_level :: "none"

main :: proc() -> int {
	arr: [8]int
	i := 0
	for {
		if i < len(arr) {
			arr[i] = i
			i += 1
		} else do break
	}

	return 0
}
`, main_())
}
@(test) affine_loop_different_liverange_induction :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	arr: [8]int
	i := 0
	for {
		if i < len(arr) {
			arr[i] = i
			i += 1
			if i > 4 {
				i /= 2
				i *= 2
				i += 1
			}
		} else do break
	}

	return 0
}

run_test(t, `affine_loop_different_liverange_induction`, `
package main

opt_level :: "none"

main :: proc() -> int {
	arr: [8]int
	i := 0
	for {
		if i < len(arr) {
			arr[i] = i
			i += 1
			if i > 4 {
				i /= 2
				i *= 2
				i += 1
			}
		} else do break
	}

	return 0
}
`, main_())
}
@(test) consecutive_loops :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	i := 0

	if false {
		i = 0
		for {
			i += 1
			if i == 1 {
				break
			}
		}
	}

	i = 0
	outher: for {
		i += 1
		if i == 3 {
			break
		}

		j := 0
		for {
			j += 1
			if j == 3 {
				break
			}
		}

		j = 0
		for {
			j += 1
			if j == 2 {
				break outher
			}
			if j == 3 {
				continue outher
			}
		}
	}

	return 0
}

run_test(t, `consecutive_loops`, `
package main

opt_level :: "none"

main :: proc() -> int {
	i := 0

	if false {
		i = 0
		for {
			i += 1
			if i == 1 {
				break
			}
		}
	}

	i = 0
	outher: for {
		i += 1
		if i == 3 {
			break
		}

		j := 0
		for {
			j += 1
			if j == 3 {
				break
			}
		}

		j = 0
		for {
			j += 1
			if j == 2 {
				break outher
			}
			if j == 3 {
				continue outher
			}
		}
	}

	return 0
}
`, main_())
}
@(test) loop_edge_cases :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	for {
		break
	}

	r := 0

	i := 0
	for {
		i += 1
		if i == 2 {
			break
		}
		if i == 1 {
			continue
		}
		i += 1
		r = 1
	}

	if r == 0 {
		i = 0
		for {
			i += 1
			if i == 3 {
				break
			}
			if i == 2 {
				continue
			}
			if i == 1 {
				continue
			}
			i += 1
			r = 2
		}
	}

	if r != 0 {
		i = 0
		for {
			i += 1
			if i == 3 {
				r = 1
				break
			}
			i += 1
			if i == 4 {
				r = 3
				break
			}
		}
	}

	return r
}

run_test(t, `loop_edge_cases`, `
package main

opt_level :: "none"

main :: proc() -> int {
	for {
		break
	}

	r := 0

	i := 0
	for {
		i += 1
		if i == 2 {
			break
		}
		if i == 1 {
			continue
		}
		i += 1
		r = 1
	}

	if r == 0 {
		i = 0
		for {
			i += 1
			if i == 3 {
				break
			}
			if i == 2 {
				continue
			}
			if i == 1 {
				continue
			}
			i += 1
			r = 2
		}
	}

	if r != 0 {
		i = 0
		for {
			i += 1
			if i == 3 {
				r = 1
				break
			}
			i += 1
			if i == 4 {
				r = 3
				break
			}
		}
	}

	return r
}
`, main_())
}
@(test) infinite_loops :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	if false {
		i := 0
		for {
			i += 1
		}
	}

	return 0
}

run_test(t, `infinite_loops`, `
package main

opt_level :: "none"

main :: proc() -> int {
	if false {
		i := 0
		for {
			i += 1
		}
	}

	return 0
}
`, main_())
}
@(test) inner_loop_only_breaks_outer :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	sum := 0
	i := 0
	outer: for {
		i += 1
		if i == 4 do break
		j := 0
		for {
			j += 1
			if j == 4 do break
			if j == 2 {
				k := 0
				for {
					k += 1
					sum += 1
					if k == 5 do break outer
				}
			}
		}
	}
	return sum
}

run_test(t, `inner_loop_only_breaks_outer`, `
package main

opt_level :: "none"

main :: proc() -> int {
	sum := 0
	i := 0
	outer: for {
		i += 1
		if i == 4 do break
		j := 0
		for {
			j += 1
			if j == 4 do break
			if j == 2 {
				k := 0
				for {
					k += 1
					sum += 1
					if k == 5 do break outer
				}
			}
		}
	}
	return sum
}
`, main_())
}
@(test) inner_loop_continues_outer :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	sum := 0
	i := 0
	outer: for {
		i += 1
		if i == 5 do break
		j := 0
		for {
			j += 1
			if j == 5 do break
			k := 0
			for {
				k += 1
				sum += 1
				if k == 2 do continue outer
			}
		}
	}
	return sum
}

run_test(t, `inner_loop_continues_outer`, `
package main

opt_level :: "none"

main :: proc() -> int {
	sum := 0
	i := 0
	outer: for {
		i += 1
		if i == 5 do break
		j := 0
		for {
			j += 1
			if j == 5 do break
			k := 0
			for {
				k += 1
				sum += 1
				if k == 2 do continue outer
			}
		}
	}
	return sum
}
`, main_())
}
@(test) loop_unreachable_tail_after_labelled_break_crash :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	sum := 0
	for {
		if sum == 2 do break
		sum += 1
	}
	return sum
}

run_test(t, `loop_unreachable_tail_after_labelled_break_crash`, `
package main

opt_level :: "none"

main :: proc() -> int {
	sum := 0
	for {
		if sum == 2 do break
		sum += 1
	}
	return sum
}
`, main_())
}
@(test) loop_sibling_continue_outer_regalloc_blowup :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	sum := 0
	i := 0
	A: for {
		i += 1
		if i == 8 do break
		j := 0
		for {
			j += 1
			if j == 5 do break
			if j == 2 do continue A
			sum += 1
		}
		k := 0
		for {
			k += 1
			if k == 5 do break
			if k == 3 do continue A
			sum += 2
		}
		sum += 100
	}
	return sum
}

run_test(t, `loop_sibling_continue_outer_regalloc_blowup`, `
package main

opt_level :: "none"

main :: proc() -> int {
	sum := 0
	i := 0
	A: for {
		i += 1
		if i == 8 do break
		j := 0
		for {
			j += 1
			if j == 5 do break
			if j == 2 do continue A
			sum += 1
		}
		k := 0
		for {
			k += 1
			if k == 5 do break
			if k == 3 do continue A
			sum += 2
		}
		sum += 100
	}
	return sum
}
`, main_())
}
@(test) nested_infinite_loop :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
      sum := 0; i := 0
      A: for {
              i += 1
              if i == 2 do break
	      // infinite inner; tail below is unreachable
              if i == 3 { for { sum += 1 } }
              sum += 10
      }
      return sum
}

run_test(t, `nested_infinite_loop`, `
package main

opt_level :: "none"

main :: proc() -> int {
      sum := 0; i := 0
      A: for {
              i += 1
              if i == 2 do break
	      // infinite inner; tail below is unreachable
              if i == 3 { for { sum += 1 } }
              sum += 10
      }
      return sum
}
`, main_())
}
@(test) infinite_loop_with_control_flow :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	if false {
		i := 0
		for {
			if false {
				i -= 1
			}
		}
	}
	return 0
}

run_test(t, `infinite_loop_with_control_flow`, `
package main

opt_level :: "none"

main :: proc() -> int {
	if false {
		i := 0
		for {
			if false {
				i -= 1
			}
		}
	}
	return 0
}
`, main_())
}
@(test) induction_strength_reduction :: proc(t: ^testing.T) {



opt_level :: "none"

Stru :: struct {
	a: u32,
	b: u32,
	c: u32,
	d: u32,
	e: u32,
	f: u32,
	g: u32,
}

main_ :: proc() -> int {
	strus: [32]Stru

	i := 0
	for {
		if i >= len(strus) do break
		strus[i].a = u32(i)
		i += 1
	}

	sum := 0
	i = 0
	for {
		if i >= len(strus) do break
		sum += int(strus[i].a)
		i += 1
	}

	return sum
}

run_test(t, `induction_strength_reduction`, `
package main

opt_level :: "none"

Stru :: struct {
	a: u32,
	b: u32,
	c: u32,
	d: u32,
	e: u32,
	f: u32,
	g: u32,
}

main :: proc() -> int {
	strus: [32]Stru

	i := 0
	for {
		if i >= len(strus) do break
		strus[i].a = u32(i)
		i += 1
	}

	sum := 0
	i = 0
	for {
		if i >= len(strus) do break
		sum += int(strus[i].a)
		i += 1
	}

	return sum
}
`, main_())
}
@(test) functions :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	return fib(10)
}

fib :: proc(x: int) -> int {
	x := x
	if x <= 2 {
		x = 1
	} else {
		x = fib(x - 1) + fib(x - 2)
	}
	return x
}

run_test(t, `functions`, `
package main

opt_level :: "none"

main :: proc() -> int {
	return fib(10)
}

fib :: proc(x: int) -> int {
	x := x
	if x <= 2 {
		x = 1
	} else {
		x = fib(x - 1) + fib(x - 2)
	}
	return x
}
`, main_())
}
@(test) regalloc_pressure_across_calls :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	x := 0

	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16

	call(a15)

	b0 := a0  * a15 + a1
	b1 := a1  * a14 + a2
	b2 := a2  * a13 + a3
	b3 := a3  * a12 + a4
	b4 := a4  * a11 + a5
	b5 := a5  * a10 + a6
	b6 := a6  * a9  + a7
	b7 := a7  * a8  + a0

	call(b7)

	c0 := b0 * b4 + b1
	c1 := b1 * b5 + b2
	c2 := b2 * b6 + b3
	c3 := b3 * b7 + b0

	call(c3)

	d0 := c0 * c2 + c1
	d1 := c1 * c3 + c2

	call(d1)

	e0 := d0 * d1 + c3

	call(e0)

	return e0 +
		a0 + a1 + a2 + a3 +
		a4 + a5 + a6 + a7 +
		a8 + a9 + a10 + a11 +
		a12 + a13 + a14 + a15
}

call :: proc(vl: int) -> int {
	return vl
}

run_test(t, `regalloc_pressure_across_calls`, `
package main

opt_level :: "none"

main :: proc() -> int {
	x := 0

	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16

	call(a15)

	b0 := a0  * a15 + a1
	b1 := a1  * a14 + a2
	b2 := a2  * a13 + a3
	b3 := a3  * a12 + a4
	b4 := a4  * a11 + a5
	b5 := a5  * a10 + a6
	b6 := a6  * a9  + a7
	b7 := a7  * a8  + a0

	call(b7)

	c0 := b0 * b4 + b1
	c1 := b1 * b5 + b2
	c2 := b2 * b6 + b3
	c3 := b3 * b7 + b0

	call(c3)

	d0 := c0 * c2 + c1
	d1 := c1 * c3 + c2

	call(d1)

	e0 := d0 * d1 + c3

	call(e0)

	return e0 +
		a0 + a1 + a2 + a3 +
		a4 + a5 + a6 + a7 +
		a8 + a9 + a10 + a11 +
		a12 + a13 + a14 + a15
}

call :: proc(vl: int) -> int {
	return vl
}
`, main_())
}
@(test) some_nested_fuction_calls :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	return a(1, 2)
}

a :: proc(u: int, v: int) -> int {
	return b(u) + c(v)
}

b :: proc(u: int) -> int {
	return u * 2
}

c :: proc(v: int) -> int {
	return v * 3
}

run_test(t, `some_nested_fuction_calls`, `
package main

opt_level :: "none"

main :: proc() -> int {
	return a(1, 2)
}

a :: proc(u: int, v: int) -> int {
	return b(u) + c(v)
}

b :: proc(u: int) -> int {
	return u * 2
}

c :: proc(v: int) -> int {
	return v * 3
}
`, main_())
}
@(test) multiple_returns :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	return a(1, 2)
}

a :: proc(u: int, v: int) -> int {
	if u == 0 do return 0
	if v == 2 do return v * 6
	if u == 1 do return b(u) + c(v * 2)
	return b(u) + c(v)
}

b :: proc(u: int) -> int {
	return u * 2
}

c :: proc(v: int) -> int {
	return v * 3
}

run_test(t, `multiple_returns`, `
package main

opt_level :: "none"

main :: proc() -> int {
	return a(1, 2)
}

a :: proc(u: int, v: int) -> int {
	if u == 0 do return 0
	if v == 2 do return v * 6
	if u == 1 do return b(u) + c(v * 2)
	return b(u) + c(v)
}

b :: proc(u: int) -> int {
	return u * 2
}

c :: proc(v: int) -> int {
	return v * 3
}
`, main_())
}
@(test) pointers :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	vl := 0
	ptr := &vl

	set(ptr)

	return vl
}

set :: proc(ptr: ^int) -> int {
	ptr^ = 1
	return ptr^
}

run_test(t, `pointers`, `
package main

opt_level :: "none"

main :: proc() -> int {
	vl := 0
	ptr := &vl

	set(ptr)

	return vl
}

set :: proc(ptr: ^int) -> int {
	ptr^ = 1
	return ptr^
}
`, main_())
}
@(test) pointers_dynamic_add_opt :: proc(t: ^testing.T) {



opt_level :: "none"

Vls :: struct {
	a: int,
	b: i32,
	c: i16,
	d: i8,
}

main_ :: proc() -> int {
	vls := Vls{}

	add(&vls.a, 1)
	add(&vls.b, 1)
	add(&vls.c, 1)
	add(&vls.d, 1)

	return vls.a + int(vls.b) + int(vls.c) + int(vls.d)
}

add :: proc(ptr: ^$T, v: T) -> T {
	ptr^ = ptr^ + v
	return ptr^
}

run_test(t, `pointers_dynamic_add_opt`, `
package main

opt_level :: "none"

Vls :: struct {
	a: int,
	b: i32,
	c: i16,
	d: i8,
}

main :: proc() -> int {
	vls := Vls{}

	add(&vls.a, 1)
	add(&vls.b, 1)
	add(&vls.c, 1)
	add(&vls.d, 1)

	return vls.a + int(vls.b) + int(vls.c) + int(vls.d)
}

add :: proc(ptr: ^$T, v: T) -> T {
	ptr^ = ptr^ + v
	return ptr^
}
`, main_())
}
@(test) loads_and_stores_of_different_sizes :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	{
		vl: u8 = 0 
		ptr := &vl
		ptr^ = 1
		if ptr^ != 1 do return 1
	}

	{
		vl: u16 = 0
		ptr := &vl
		ptr^ = 1
		if ptr^ != 1 do return 2
	}

	{
		vl: u32 = 0
		ptr := &vl
		ptr^ = 1
		if ptr^ != 1 do return 3
	}

	{
		vl: u64 = 0
		ptr := &vl
		ptr^ = 1
		if ptr^ != 1 do return 4
	}

	{
		vl: i8 = 0 
		ptr := &vl
		ptr^ = 0 - 1
		if ptr^ != 0 - 1 do return 5
	}

	{
		vl: i16 = 0
		ptr := &vl
		ptr^ = 0 - 1
		if ptr^ != 0 - 1 do return 6
	}

	{
		vl: i32 = 0
		ptr := &vl
		ptr^ = 0 - 1
		if ptr^ != 0 - 1 do return 7
	}

	{
		vl: i64 = 0
		ptr := &vl
		ptr^ = 0 - 1
		if ptr^ != 0 - 1 do return 8
	}

	return 0
}

run_test(t, `loads_and_stores_of_different_sizes`, `
package main

opt_level :: "none"

main :: proc() -> int {
	{
		vl: u8 = 0 
		ptr := &vl
		ptr^ = 1
		if ptr^ != 1 do return 1
	}

	{
		vl: u16 = 0
		ptr := &vl
		ptr^ = 1
		if ptr^ != 1 do return 2
	}

	{
		vl: u32 = 0
		ptr := &vl
		ptr^ = 1
		if ptr^ != 1 do return 3
	}

	{
		vl: u64 = 0
		ptr := &vl
		ptr^ = 1
		if ptr^ != 1 do return 4
	}

	{
		vl: i8 = 0 
		ptr := &vl
		ptr^ = 0 - 1
		if ptr^ != 0 - 1 do return 5
	}

	{
		vl: i16 = 0
		ptr := &vl
		ptr^ = 0 - 1
		if ptr^ != 0 - 1 do return 6
	}

	{
		vl: i32 = 0
		ptr := &vl
		ptr^ = 0 - 1
		if ptr^ != 0 - 1 do return 7
	}

	{
		vl: i64 = 0
		ptr := &vl
		ptr^ = 0 - 1
		if ptr^ != 0 - 1 do return 8
	}

	return 0
}
`, main_())
}
@(test) structs :: proc(t: ^testing.T) {



opt_level :: "none"

Stru :: struct {
	a: int,
	b: StruB,
}

StruB :: struct {
	c: int,
	d: int,
}

main_ :: proc() -> int {
	st := Stru{b = {2, 3}}
	stcpy := st
	return stcpy.a + stcpy.b.c + stcpy.b.d
}

run_test(t, `structs`, `
package main

opt_level :: "none"

Stru :: struct {
	a: int,
	b: StruB,
}

StruB :: struct {
	c: int,
	d: int,
}

main :: proc() -> int {
	st := Stru{b = {2, 3}}
	stcpy := st
	return stcpy.a + stcpy.b.c + stcpy.b.d
}
`, main_())
}
@(test) structs_with_differnt_datatypes :: proc(t: ^testing.T) {



opt_level :: "none"

Inner :: struct {
	u8v:  u8,
	u16v: u16,
	i8v:  i8,
	i16v: i16,
}

Outer :: struct {
	u32v: u32,
	u64v: u64,
	i32v: i32,
	i64v: i64,
	inner: Inner,
}

main_ :: proc() -> int {
	st := Outer{
		u32v  = 10,
		u64v  = 20,
		i32v  = 0 - 30,
		i64v  = 0 - 40,
		inner = {
			1,
			2,
			0 - 3,
			0 - 4,
		},
	}

	ptr := &st

	ptr.u32v = ptr.u32v + 1
	ptr.u64v = ptr.u64v + 2
	ptr.i32v = ptr.i32v - 3
	ptr.i64v = ptr.i64v - 4

	ptr.inner.u8v  = ptr.inner.u8v + 5
	ptr.inner.u16v = ptr.inner.u16v + 6
	ptr.inner.i8v  = ptr.inner.i8v - 7
	ptr.inner.i16v = ptr.inner.i16v - 8

	stcpy := st

	return int(
		u64(stcpy.u32v) +
		u64(stcpy.u64v) +
		u64(stcpy.i32v) +
		u64(stcpy.i64v) +
		u64(stcpy.inner.u8v) +
		u64(stcpy.inner.u16v) +
		u64(stcpy.inner.i8v) +
		u64(stcpy.inner.i16v),
	)
}

run_test(t, `structs_with_differnt_datatypes`, `
package main

opt_level :: "none"

Inner :: struct {
	u8v:  u8,
	u16v: u16,
	i8v:  i8,
	i16v: i16,
}

Outer :: struct {
	u32v: u32,
	u64v: u64,
	i32v: i32,
	i64v: i64,
	inner: Inner,
}

main :: proc() -> int {
	st := Outer{
		u32v  = 10,
		u64v  = 20,
		i32v  = 0 - 30,
		i64v  = 0 - 40,
		inner = {
			1,
			2,
			0 - 3,
			0 - 4,
		},
	}

	ptr := &st

	ptr.u32v = ptr.u32v + 1
	ptr.u64v = ptr.u64v + 2
	ptr.i32v = ptr.i32v - 3
	ptr.i64v = ptr.i64v - 4

	ptr.inner.u8v  = ptr.inner.u8v + 5
	ptr.inner.u16v = ptr.inner.u16v + 6
	ptr.inner.i8v  = ptr.inner.i8v - 7
	ptr.inner.i16v = ptr.inner.i16v - 8

	stcpy := st

	return int(
		u64(stcpy.u32v) +
		u64(stcpy.u64v) +
		u64(stcpy.i32v) +
		u64(stcpy.i64v) +
		u64(stcpy.inner.u8v) +
		u64(stcpy.inner.u16v) +
		u64(stcpy.inner.i8v) +
		u64(stcpy.inner.i16v),
	)
}
`, main_())
}
@(test) structs_trigger_displacement_bug :: proc(t: ^testing.T) {



opt_level :: "none"

Stru :: struct {
	a: int,
	b: int,
}

main_ :: proc() -> int {
	stru := Stru{1, 2}
	stru.a = stru.b + 1
	return stru.a + stru.b
}

run_test(t, `structs_trigger_displacement_bug`, `
package main

opt_level :: "none"

Stru :: struct {
	a: int,
	b: int,
}

main :: proc() -> int {
	stru := Stru{1, 2}
	stru.a = stru.b + 1
	return stru.a + stru.b
}
`, main_())
}
@(test) frontend_peepholes_on_function_args :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	return funnel(2, 2 + 2, 2 + 2 + 2)
}

funnel :: proc(a: int, b: int, c: int) -> int {
	return a + b + c
}

run_test(t, `frontend_peepholes_on_function_args`, `
package main

opt_level :: "none"

main :: proc() -> int {
	return funnel(2, 2 + 2, 2 + 2 + 2)
}

funnel :: proc(a: int, b: int, c: int) -> int {
	return a + b + c
}
`, main_())
}
@(test) stress_testing_structs :: proc(t: ^testing.T) {



opt_level :: "none"

Stru :: struct {
	a: int,
	b: int,
	c: C,
}

C :: struct {
	a: int,
	b: int,
	c: D,
}

D :: struct {
	a: int,
	b: int,
}

main_ :: proc() -> int {
	vl := Stru{c = {c = {0, 0}}}
	vl.a = 3
	vl.b = 2
	vl.c = {1, 1, {vl.c.a + vl.c.b, 8}}
	vl.c.c = {vl.a, vl.b}
	return vl.a + vl.b + vl.c.a + vl.c.b + vl.c.c.a + vl.c.c.b
}

run_test(t, `stress_testing_structs`, `
package main

opt_level :: "none"

Stru :: struct {
	a: int,
	b: int,
	c: C,
}

C :: struct {
	a: int,
	b: int,
	c: D,
}

D :: struct {
	a: int,
	b: int,
}

main :: proc() -> int {
	vl := Stru{c = {c = {0, 0}}}
	vl.a = 3
	vl.b = 2
	vl.c = {1, 1, {vl.c.a + vl.c.b, 8}}
	vl.c.c = {vl.a, vl.b}
	return vl.a + vl.b + vl.c.a + vl.c.b + vl.c.c.a + vl.c.c.b
}
`, main_())
}
@(test) mixed_2_register_op :: proc(t: ^testing.T) {



opt_level :: "none"

Stru :: struct {
	v: f32,
	b: int,
}

main_ :: proc() -> int {
	return fn(ofn())
}

ofn :: proc() -> Stru {
	return {0, 1}
}

fn :: proc(s: Stru) -> int {
	return int(s.v) + s.b
}

run_test(t, `mixed_2_register_op`, `
package main

opt_level :: "none"

Stru :: struct {
	v: f32,
	b: int,
}

main :: proc() -> int {
	return fn(ofn())
}

ofn :: proc() -> Stru {
	return {0, 1}
}

fn :: proc(s: Stru) -> int {
	return int(s.v) + s.b
}
`, main_())
}
@(test) pass_stack_in_calls :: proc(t: ^testing.T) {



opt_level :: "none"

Stru :: struct {
	a: int,
	b: int,
}

Stru2 :: struct {
	a: int,
	b: int,
	c: int,
}

Stru3 :: struct {
	a: u8,
	b: u8,
	c: u8,
	d: u8,
	e: u8,
	f: u8,
	g: u8,
}

Stru4 :: struct {
	a: Stru3,
	b: Stru3,
	c: u8,
}

main_ :: proc() -> int {
	vl := 0
	vl += fortran({16, 20}, {30, 46, 50})
	vl += load_of_args(1, 2, 3, 4, 5, 6, 7, 8, 9)
	vl += brahma(1, 2, 3, 4, 5, {6, 7})
	vl += int(compose({{1, 2, 3, 4, 5, 6, 7},
		{8, 9, 10, 11, 12, 13, 14}, 15}))
	vl += return_stru(1, 2).a
	vl += int(return_stru3().f)
	vl += int(return_stru3().c)
	vl += stringa_dinga("", 1, "22", "333", 4, "55555",
		"666666", 7, "88888888", "999999999", 10)
	return vl
}

compose :: proc(a: Stru4) -> u8 {
	return kentus(a.a) + kentus(a.b) + a.c
}

kentus :: proc(a: Stru3) -> u8 {
	return a.a + a.b + a.c + a.d + a.e + a.f + a.g
}

fortran :: proc(a: Stru, b: Stru2) -> int {
	return a.a + a.b + b.a + b.b + b.c
}

brahma :: proc(a: int, b: int, c: int, d: int, e: int, f: Stru) -> int {
	return a + b + c + d + e + f.a + f.b
}

stringa_dinga :: proc(
	a: string,
	l: int,
	b: string,
	c: string,
	m: int,
	d: string,
	e: string,
	z: int,
	f: string,
	g: string,
	h: int,
) -> int {
	return len(a) + 3 * l + 8 * len(b) + 12 * len(c) + 24 * m +
		50 * len(d) + 100 * len(e) + 200 * z +
		400 * len(f) + 500 * len(g) + 1000 * h
}

load_of_args :: proc(
	a: int,
	b: int,
	c: int,
	d: int,
	e: int,
	f: int,
	g: int,
	h: int,
	i: int,
) -> int {
	return a + b + c + d + e + f + g + h + i
}

return_stru :: proc(a: int, b: int) -> Stru {
	return {a, b}
}

return_stru3 :: proc() -> Stru3 {
	return {1, 2, 3, 4, 5, 6, 7}
}

return_stru4 :: proc() -> Stru4 {
	return {return_stru3(), return_stru3(), 70}
}

run_test(t, `pass_stack_in_calls`, `
package main

opt_level :: "none"

Stru :: struct {
	a: int,
	b: int,
}

Stru2 :: struct {
	a: int,
	b: int,
	c: int,
}

Stru3 :: struct {
	a: u8,
	b: u8,
	c: u8,
	d: u8,
	e: u8,
	f: u8,
	g: u8,
}

Stru4 :: struct {
	a: Stru3,
	b: Stru3,
	c: u8,
}

main :: proc() -> int {
	vl := 0
	vl += fortran({16, 20}, {30, 46, 50})
	vl += load_of_args(1, 2, 3, 4, 5, 6, 7, 8, 9)
	vl += brahma(1, 2, 3, 4, 5, {6, 7})
	vl += int(compose({{1, 2, 3, 4, 5, 6, 7},
		{8, 9, 10, 11, 12, 13, 14}, 15}))
	vl += return_stru(1, 2).a
	vl += int(return_stru3().f)
	vl += int(return_stru3().c)
	vl += stringa_dinga("", 1, "22", "333", 4, "55555",
		"666666", 7, "88888888", "999999999", 10)
	return vl
}

compose :: proc(a: Stru4) -> u8 {
	return kentus(a.a) + kentus(a.b) + a.c
}

kentus :: proc(a: Stru3) -> u8 {
	return a.a + a.b + a.c + a.d + a.e + a.f + a.g
}

fortran :: proc(a: Stru, b: Stru2) -> int {
	return a.a + a.b + b.a + b.b + b.c
}

brahma :: proc(a: int, b: int, c: int, d: int, e: int, f: Stru) -> int {
	return a + b + c + d + e + f.a + f.b
}

stringa_dinga :: proc(
	a: string,
	l: int,
	b: string,
	c: string,
	m: int,
	d: string,
	e: string,
	z: int,
	f: string,
	g: string,
	h: int,
) -> int {
	return len(a) + 3 * l + 8 * len(b) + 12 * len(c) + 24 * m +
		50 * len(d) + 100 * len(e) + 200 * z +
		400 * len(f) + 500 * len(g) + 1000 * h
}

load_of_args :: proc(
	a: int,
	b: int,
	c: int,
	d: int,
	e: int,
	f: int,
	g: int,
	h: int,
	i: int,
) -> int {
	return a + b + c + d + e + f + g + h + i
}

return_stru :: proc(a: int, b: int) -> Stru {
	return {a, b}
}

return_stru3 :: proc() -> Stru3 {
	return {1, 2, 3, 4, 5, 6, 7}
}

return_stru4 :: proc() -> Stru4 {
	return {return_stru3(), return_stru3(), 70}
}
`, main_())
}
@(test) struct_passed_by_value_is_copied :: proc(t: ^testing.T) {



opt_level :: "none"

Stru :: struct {
	a: int,
	b: int,
}

main_ :: proc() -> int {
	s := Stru{1, 2}
	mutate(s)
	return s.a + s.b
}

mutate :: proc(s: Stru) -> int {
	s := s
	s.a = 100
	s.b = 200
	return s.a + s.b
}

run_test(t, `struct_passed_by_value_is_copied`, `
package main

opt_level :: "none"

Stru :: struct {
	a: int,
	b: int,
}

main :: proc() -> int {
	s := Stru{1, 2}
	mutate(s)
	return s.a + s.b
}

mutate :: proc(s: Stru) -> int {
	s := s
	s.a = 100
	s.b = 200
	return s.a + s.b
}
`, main_())
}
@(test) nested_struct_passed_by_value :: proc(t: ^testing.T) {



opt_level :: "none"

Inner :: struct {
	x: int,
	y: int,
}

Outer :: struct {
	a: Inner,
	b: int,
}

main_ :: proc() -> int {
	o := Outer{Inner{1, 2}, 3}
	return sum(o)
}

sum :: proc(o: Outer) -> int {
	return o.a.x + o.a.y + o.b
}

run_test(t, `nested_struct_passed_by_value`, `
package main

opt_level :: "none"

Inner :: struct {
	x: int,
	y: int,
}

Outer :: struct {
	a: Inner,
	b: int,
}

main :: proc() -> int {
	o := Outer{Inner{1, 2}, 3}
	return sum(o)
}

sum :: proc(o: Outer) -> int {
	return o.a.x + o.a.y + o.b
}
`, main_())
}
@(test) bool_values_stored_and_negated :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a := 5
	b := 10
	x := a < b
	y := a == b
	r := 0
	if x do r += 1
	if !y do r += 2
	z := !x
	if z do r += 4
	return r
}

run_test(t, `bool_values_stored_and_negated`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a := 5
	b := 10
	x := a < b
	y := a == b
	r := 0
	if x do r += 1
	if !y do r += 2
	z := !x
	if z do r += 4
	return r
}
`, main_())
}
@(test) comparison_result_as_integer :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a := 5
	b := 10
	x := int(a < b)
	y := int(a > b)
	return x * 100 + y
}

run_test(t, `comparison_result_as_integer`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a := 5
	b := 10
	x := int(a < b)
	y := int(a > b)
	return x * 100 + y
}
`, main_())
}
@(test) nested_pointer_double_deref :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a := 42
	p := &a
	pp := &p
	pp^^ = 100
	return a
}

run_test(t, `nested_pointer_double_deref`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a := 42
	p := &a
	pp := &p
	pp^^ = 100
	return a
}
`, main_())
}
@(test) integer_multiplication_truncation :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a: i32 = 100000
	b: i32 = 100000
	c := a * b

	x: u32 = 100000
	y: u32 = 100000
	z := x * y

	return int(c) + int(z)
}

run_test(t, `integer_multiplication_truncation`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a: i32 = 100000
	b: i32 = 100000
	c := a * b

	x: u32 = 100000
	y: u32 = 100000
	z := x * y

	return int(c) + int(z)
}
`, main_())
}
@(test) subword_register_multiply :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a := opaque(0 - 5)
	b: i16 = i16(a)
	c := b * 3

	d: i32 = i32(a)
	e := d * 3

	return int(c) + int(e)
}

opaque :: proc(x: int) -> int {
	return x
}

run_test(t, `subword_register_multiply`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a := opaque(0 - 5)
	b: i16 = i16(a)
	c := b * 3

	d: i32 = i32(a)
	e := d * 3

	return int(c) + int(e)
}

opaque :: proc(x: int) -> int {
	return x
}
`, main_())
}
@(test) subword_signed_division :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a := opaque(0 - 100)
	b: i8 = i8(a)
	c := b / 3
	return int(c)
}

opaque :: proc(x: int) -> int {
	return x
}

run_test(t, `subword_signed_division`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a := opaque(0 - 100)
	b: i8 = i8(a)
	c := b / 3
	return int(c)
}

opaque :: proc(x: int) -> int {
	return x
}
`, main_())
}
@(test) compound_divide_and_modulo_assign :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a := 100
	a /= 7
	a %= 4

	b: uint = 100
	b /= 7
	b %= 4

	return a + int(b)
}

run_test(t, `compound_divide_and_modulo_assign`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a := 100
	a /= 7
	a %= 4

	b: uint = 100
	b /= 7
	b %= 4

	return a + int(b)
}
`, main_())
}
@(test) compound_and_not_assign :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a := 15
	a &~= 6
	a |= 1
	a ~= 2
	a &= 254
	return a
}

run_test(t, `compound_and_not_assign`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a := 15
	a &~= 6
	a |= 1
	a ~= 2
	a &= 254
	return a
}
`, main_())
}
@(test) unsigned_negation_wraps :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a := opaque(1)
	b: u16 = u16(a)
	c := -b
	return int(c)
}

opaque :: proc(x: int) -> int {
	return x
}

run_test(t, `unsigned_negation_wraps`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a := opaque(1)
	b: u16 = u16(a)
	c := -b
	return int(c)
}

opaque :: proc(x: int) -> int {
	return x
}
`, main_())
}
@(test) unsigned_cast_wraps_to_max :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a: i32 = 0 - 1
	return int(u32(a))
}

run_test(t, `unsigned_cast_wraps_to_max`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a: i32 = 0 - 1
	return int(u32(a))
}
`, main_())
}
@(test) subword_return_values :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	return int(get8()) + int(get16())
}

get8 :: proc() -> i8 {
	return 0 - 10
}

get16 :: proc() -> i16 {
	return 0 - 1000
}

run_test(t, `subword_return_values`, `
package main

opt_level :: "none"

main :: proc() -> int {
	return int(get8()) + int(get16())
}

get8 :: proc() -> i8 {
	return 0 - 10
}

get16 :: proc() -> i16 {
	return 0 - 1000
}
`, main_())
}
@(test) signed_subword_division_widening_bug :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a: i32 = 0 - 100
	b: i32 = 7
	r := 0
	r += int(a / b)
	r += int(a % b)

	c: i16 = 0 - 100
	d: i16 = 7
	r += int(c / d)
	r += int(c % d)

	return r
}

run_test(t, `signed_subword_division_widening_bug`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a: i32 = 0 - 100
	b: i32 = 7
	r := 0
	r += int(a / b)
	r += int(a % b)

	c: i16 = 0 - 100
	d: i16 = 7
	r += int(c / d)
	r += int(c % d)

	return r
}
`, main_())
}
@(test) signed_widening_cast_bug :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	x: i16 = 0 - 1000
	y: i8 = 0 - 50
	return int(x) + int(y)
}

run_test(t, `signed_widening_cast_bug`, `
package main

opt_level :: "none"

main :: proc() -> int {
	x: i16 = 0 - 1000
	y: i8 = 0 - 50
	return int(x) + int(y)
}
`, main_())
}
@(test) signed_cast_through_truncation_bug :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	b: u8 = 200
	c: u64 = 0
	c -= 1
	return int(i8(b)) + int(i32(c))
}

run_test(t, `signed_cast_through_truncation_bug`, `
package main

opt_level :: "none"

main :: proc() -> int {
	b: u8 = 200
	c: u64 = 0
	c -= 1
	return int(i8(b)) + int(i32(c))
}
`, main_())
}
@(test) signed_subword_multiply_widening_bug :: proc(t: ^testing.T) {



opt_level :: "none"

Stru :: struct {
	b: i16,
}

main_ :: proc() -> int {
	s := Stru{0 - 1000}
	return int(s.b * 2)
}

run_test(t, `signed_subword_multiply_widening_bug`, `
package main

opt_level :: "none"

Stru :: struct {
	b: i16,
}

main :: proc() -> int {
	s := Stru{0 - 1000}
	return int(s.b * 2)
}
`, main_())
}
@(test) parallel_assignment_swap_bug :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a := 3
	b := 7
	a, b = b, a
	return a * 10 + b
}

run_test(t, `parallel_assignment_swap_bug`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a := 3
	b := 7
	a, b = b, a
	return a * 10 + b
}
`, main_())
}
@(test) eight_bit_register_multiply_crash :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a: i8 = 0 - 5
	b := a * 2

	c := opaque(20)
	d: u8 = u8(c)
	e := d * 3

	return int(b) + int(e)
}

opaque :: proc(x: int) -> int {
	return x
}

run_test(t, `eight_bit_register_multiply_crash`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a: i8 = 0 - 5
	b := a * 2

	c := opaque(20)
	d: u8 = u8(c)
	e := d * 3

	return int(b) + int(e)
}

opaque :: proc(x: int) -> int {
	return x
}
`, main_())
}
@(test) signed_i8_division_needs_cbw_not_cqo :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a := opaque(200)
	b: i8 = i8(a)
	d := opaque(3)
	e: i8 = i8(d)
	c := b / e
	return int(c)
}

opaque :: proc(x: int) -> int {
	return x
}

run_test(t, `signed_i8_division_needs_cbw_not_cqo`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a := opaque(200)
	b: i8 = i8(a)
	d := opaque(3)
	e: i8 = i8(d)
	c := b / e
	return int(c)
}

opaque :: proc(x: int) -> int {
	return x
}
`, main_())
}
@(test) signed_i32_division_needs_cdq_not_cqo :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	x := i32(opaque(10))
	y := i32(opaque(30))
	b := x - y
	c := i32(opaque(3))
	d := b / c
	return int(d)
}

opaque :: proc(x: int) -> int {
	return x
}

run_test(t, `signed_i32_division_needs_cdq_not_cqo`, `
package main

opt_level :: "none"

main :: proc() -> int {
	x := i32(opaque(10))
	y := i32(opaque(30))
	b := x - y
	c := i32(opaque(3))
	d := b / c
	return int(d)
}

opaque :: proc(x: int) -> int {
	return x
}
`, main_())
}
@(test) comparison_ge_gt_not_commutative :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	x := opaque(3)
	return int(5 >= x)
}

opaque :: proc(x: int) -> int {
	return x
}

run_test(t, `comparison_ge_gt_not_commutative`, `
package main

opt_level :: "none"

main :: proc() -> int {
	x := opaque(3)
	return int(5 >= x)
}

opaque :: proc(x: int) -> int {
	return x
}
`, main_())
}
@(test) load_must_not_sink_past_aliasing_store :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a := opaque(10)
	p := opaque_ptr(&a)
	x := p^
	a = 99
	if opaque(1) == 1 {
		return x
	}
	return 0
}

opaque_ptr :: proc(p: ^int) -> ^int {
	return p
}

opaque :: proc(x: int) -> int {
	return x
}

run_test(t, `load_must_not_sink_past_aliasing_store`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a := opaque(10)
	p := opaque_ptr(&a)
	x := p^
	a = 99
	if opaque(1) == 1 {
		return x
	}
	return 0
}

opaque_ptr :: proc(p: ^int) -> ^int {
	return p
}

opaque :: proc(x: int) -> int {
	return x
}
`, main_())
}
@(test) narrowing_cast_leaves_dirty_upper_bits :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a := opaque(511)
	b: u8 = u8(a)
	c := b / 2
	return int(c)
}

opaque :: proc(x: int) -> int {
	return x
}

run_test(t, `narrowing_cast_leaves_dirty_upper_bits`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a := opaque(511)
	b: u8 = u8(a)
	c := b / 2
	return int(c)
}

opaque :: proc(x: int) -> int {
	return x
}
`, main_())
}
@(test) two_register_struct_arg_fuel_accounting :: proc(t: ^testing.T) {



opt_level :: "none"

Vec :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

consume :: proc(s: Vec, a: int, b: int, c: int, d: int, e: int, f: int) -> int {
	return s.x + s.y + a + b + c + d + e + f
}

main_ :: proc() -> int {
	v := Vec{opaque(10), opaque(20)}
	return consume(
		v,
		opaque(1),
		opaque(2),
		opaque(3),
		opaque(4),
		opaque(5),
		opaque(6),
	)
}

run_test(t, `two_register_struct_arg_fuel_accounting`, `
package main

opt_level :: "none"

Vec :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

consume :: proc(s: Vec, a: int, b: int, c: int, d: int, e: int, f: int) -> int {
	return s.x + s.y + a + b + c + d + e + f
}

main :: proc() -> int {
	v := Vec{opaque(10), opaque(20)}
	return consume(
		v,
		opaque(1),
		opaque(2),
		opaque(3),
		opaque(4),
		opaque(5),
		opaque(6),
	)
}
`, main_())
}
@(test) eliminate_phi_with_direct_cycle :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	i := 0
	b := 0
	j := 0
	for {
		i += b
		j += 1
		if j >= 3 do break
	}

	return j
}

run_test(t, `eliminate_phi_with_direct_cycle`, `
package main

opt_level :: "none"

main :: proc() -> int {
	i := 0
	b := 0
	j := 0
	for {
		i += b
		j += 1
		if j >= 3 do break
	}

	return j
}
`, main_())
}
@(test) proper_stack_alignemnt :: proc(t: ^testing.T) {



opt_level :: "none"

Stru :: struct {
	a: u8,
}

main_ :: proc() -> int {
	a: Stru = {}
	b: Stru = {}

	copy(&a, &b)

	return 0
}

copy :: proc(a: ^Stru, b: ^Stru) -> int {
	a^ = b^
	return 0
}

run_test(t, `proper_stack_alignemnt`, `
package main

opt_level :: "none"

Stru :: struct {
	a: u8,
}

main :: proc() -> int {
	a: Stru = {}
	b: Stru = {}

	copy(&a, &b)

	return 0
}

copy :: proc(a: ^Stru, b: ^Stru) -> int {
	a^ = b^
	return 0
}
`, main_())
}
@(test) trigger_comparison_with_load :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	v := 1
	c := -1
	return cmps(-1, &v) + cmps(1, &v) +
		cmps(-1, &c) + cmps(1, &c) +
		imm_cmps(&v) + imm_cmps(&v) +
		imm_cmps(&c) + imm_cmps(&c)
}

imm_cmps :: proc(b: ^int) -> int {
	r := 0

	if 0 == b^ do r += 1
	if 0 != b^ do r += 2
	if 0 >= b^ do r += 4
	if 0 <= b^ do r += 8
	if 0 > b^ do r += 16
	if 0 < b^ do r += 32

	return r
}

cmps :: proc(a: int, b: ^int) -> int {
	r := 0

	if a == b^ do r += 1
	if a != b^ do r += 2
	if a >= b^ do r += 4
	if a <= b^ do r += 8
	if a > b^ do r += 16
	if a < b^ do r += 32

	return r
}

run_test(t, `trigger_comparison_with_load`, `
package main

opt_level :: "none"

main :: proc() -> int {
	v := 1
	c := -1
	return cmps(-1, &v) + cmps(1, &v) +
		cmps(-1, &c) + cmps(1, &c) +
		imm_cmps(&v) + imm_cmps(&v) +
		imm_cmps(&c) + imm_cmps(&c)
}

imm_cmps :: proc(b: ^int) -> int {
	r := 0

	if 0 == b^ do r += 1
	if 0 != b^ do r += 2
	if 0 >= b^ do r += 4
	if 0 <= b^ do r += 8
	if 0 > b^ do r += 16
	if 0 < b^ do r += 32

	return r
}

cmps :: proc(a: int, b: ^int) -> int {
	r := 0

	if a == b^ do r += 1
	if a != b^ do r += 2
	if a >= b^ do r += 4
	if a <= b^ do r += 8
	if a > b^ do r += 16
	if a < b^ do r += 32

	return r
}
`, main_())
}
@(test) basic_arrays :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	arr: [32]u8 = {}

	i := 0
	for {
		if i >= len(arr) do break
		arr[i] = u8(i)
		i += 1
	}

	i = 0
	sum := 0
	for {
		if i >= len(arr) do break
		sum += int(arr[i])
		i += 1
	}

	sarr := [4]int{16, 25, 31, 64}

	i = 0
	for {
		if i >= len(sarr) do break
		sarr[i] += i
		i += 1
	}

	i = 0
	for {
		if i >= len(sarr) do break
		sarr[i] += 1
		i += 1
	}

	j := 1
	i = 0
	for {
		if j >= len(sarr) do break
		sarr[i] = sarr[j] + 1
		i += 1
		j += 1
	}

	i = 0
	for {
		if i >= len(sarr) do break
		sum += sarr[i]
		i += 1
	}

	d: [3][3]int = {}

	i = 0
	for {
		if i >= len(d) do break
		j = 0
		for {
			if j >= len(d) do break
			d[i][j] = i * j
			j += 1
		}
		i += 1
	}

	i = 0
	for {
		if i >= len(d) do break
		j = 0
		for {
			if j >= len(d) do break
			sum += d[i][j]
			j += 1
		}
		i += 1
	}

	return sum
}

run_test(t, `basic_arrays`, `
package main

opt_level :: "none"

main :: proc() -> int {
	arr: [32]u8 = {}

	i := 0
	for {
		if i >= len(arr) do break
		arr[i] = u8(i)
		i += 1
	}

	i = 0
	sum := 0
	for {
		if i >= len(arr) do break
		sum += int(arr[i])
		i += 1
	}

	sarr := [4]int{16, 25, 31, 64}

	i = 0
	for {
		if i >= len(sarr) do break
		sarr[i] += i
		i += 1
	}

	i = 0
	for {
		if i >= len(sarr) do break
		sarr[i] += 1
		i += 1
	}

	j := 1
	i = 0
	for {
		if j >= len(sarr) do break
		sarr[i] = sarr[j] + 1
		i += 1
		j += 1
	}

	i = 0
	for {
		if i >= len(sarr) do break
		sum += sarr[i]
		i += 1
	}

	d: [3][3]int = {}

	i = 0
	for {
		if i >= len(d) do break
		j = 0
		for {
			if j >= len(d) do break
			d[i][j] = i * j
			j += 1
		}
		i += 1
	}

	i = 0
	for {
		if i >= len(d) do break
		j = 0
		for {
			if j >= len(d) do break
			sum += d[i][j]
			j += 1
		}
		i += 1
	}

	return sum
}
`, main_())
}
@(test) scaled_index_sib_operations :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	arr := [8]int{3, 14, 25, 8, 40, 17, 55, 2}

	cnt := 0
	i := 0
	for {
		if i >= len(arr) do break
		if arr[i] > 20 do cnt += 1
		i += 1
	}

	i = 0
	for {
		if i >= len(arr) do break
		arr[i] = -arr[i]
		i += 1
	}

	i = 0
	for {
		if i >= len(arr) do break
		arr[i] = ~arr[i]
		i += 1
	}

	i = 0
	for {
		if i >= len(arr) do break
		arr[i] += 7
		i += 1
	}

	i = 0
	for {
		if i >= len(arr) do break
		if i & 1 == 0 do arr[i] = 100
		i += 1
	}

	sum := 0
	i = 0
	for {
		if i >= len(arr) do break
		sum += arr[i]
		i += 1
	}

	return sum + cnt
}

run_test(t, `scaled_index_sib_operations`, `
package main

opt_level :: "none"

main :: proc() -> int {
	arr := [8]int{3, 14, 25, 8, 40, 17, 55, 2}

	cnt := 0
	i := 0
	for {
		if i >= len(arr) do break
		if arr[i] > 20 do cnt += 1
		i += 1
	}

	i = 0
	for {
		if i >= len(arr) do break
		arr[i] = -arr[i]
		i += 1
	}

	i = 0
	for {
		if i >= len(arr) do break
		arr[i] = ~arr[i]
		i += 1
	}

	i = 0
	for {
		if i >= len(arr) do break
		arr[i] += 7
		i += 1
	}

	i = 0
	for {
		if i >= len(arr) do break
		if i & 1 == 0 do arr[i] = 100
		i += 1
	}

	sum := 0
	i = 0
	for {
		if i >= len(arr) do break
		sum += arr[i]
		i += 1
	}

	return sum + cnt
}
`, main_())
}
@(test) basic_slices :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	arr := [8]int{3, 14, 25, 8, 40, 17, 55, 2}
	sum := 0
	i := 0

	slc: []int = arr[:]
	for {
		if i >= len(slc) do break
		sum += slc[i]
		i += 1
	}

	slc = slc[1:]
	i = 0
	for {
		if i >= len(slc) do break
		sum += slc[i]
		i += 1
	}

	slc = slc[:5]
	i = 0
	for {
		if i >= len(slc) do break
		sum += slc[i]
		i += 1
	}

	slc = slc[1:3]
	i = 0
	for {
		if i >= len(slc) do break
		sum += slc[i]
		i += 1
	}

	arra := [4]int{0, 1, 2, 3}
	slc = arra[4 - 4:]
	i = 0
	for {
		if i >= len(slc) do break
		sum += slc[i]
		i += 1
	}

	quick_sort(arr[:])

	i = 0
	for {
		if i >= len(arr) do break
		sum += arr[i] << uint(i)
		arr[i] = -arr[i]
		i += 1
	}

	bubble_sort(arr[:])

	i = 0
	for {
		if i >= len(arr) do break
		arr[i] = -arr[i]
		sum += arr[i] << uint(i)
		i += 1
	}

	return sum
}


bubble_sort :: proc(array: []int) -> int {
	count := len(array)

	init_j, last_j := 0, count - 1

	for {
		init_swap, prev_swap := -1, -1

		j := init_j
		for {
			if j >= last_j do break

			if array[j] > array[j + 1] {
				tmp := array[j + 1]
				array[j + 1] = array[j]
				array[j] = tmp
				prev_swap = j
				if init_swap == -1 {
					init_swap = j
				}
			}

			j += 1
		}

		if prev_swap == -1 {
			return 0
		}

		init_j = init_swap - 1
		if init_j < 0 do init_j = 0
		last_j = prev_swap
	}
}

quick_sort :: proc(array: []int) -> int {
	a := array
	n := len(a)
	if n < 2 {
		return 0
	}

	p := a[n / 2]
	i, j := 0, n - 1

	loop: for {
		for {if a[i] >= p do break; i += 1}
		for {if p >= a[j] do break; j -= 1}

		if i >= j {
			break loop
		}
		
		tmp := a[j]
		a[j] = a[i]
		a[i] = tmp

		i += 1
		j -= 1
	}

	quick_sort(a[0:i])
	quick_sort(a[i:n])

	return 0
}

run_test(t, `basic_slices`, `
package main

opt_level :: "none"

main :: proc() -> int {
	arr := [8]int{3, 14, 25, 8, 40, 17, 55, 2}
	sum := 0
	i := 0

	slc: []int = arr[:]
	for {
		if i >= len(slc) do break
		sum += slc[i]
		i += 1
	}

	slc = slc[1:]
	i = 0
	for {
		if i >= len(slc) do break
		sum += slc[i]
		i += 1
	}

	slc = slc[:5]
	i = 0
	for {
		if i >= len(slc) do break
		sum += slc[i]
		i += 1
	}

	slc = slc[1:3]
	i = 0
	for {
		if i >= len(slc) do break
		sum += slc[i]
		i += 1
	}

	arra := [4]int{0, 1, 2, 3}
	slc = arra[4 - 4:]
	i = 0
	for {
		if i >= len(slc) do break
		sum += slc[i]
		i += 1
	}

	quick_sort(arr[:])

	i = 0
	for {
		if i >= len(arr) do break
		sum += arr[i] << uint(i)
		arr[i] = -arr[i]
		i += 1
	}

	bubble_sort(arr[:])

	i = 0
	for {
		if i >= len(arr) do break
		arr[i] = -arr[i]
		sum += arr[i] << uint(i)
		i += 1
	}

	return sum
}


bubble_sort :: proc(array: []int) -> int {
	count := len(array)

	init_j, last_j := 0, count - 1

	for {
		init_swap, prev_swap := -1, -1

		j := init_j
		for {
			if j >= last_j do break

			if array[j] > array[j + 1] {
				tmp := array[j + 1]
				array[j + 1] = array[j]
				array[j] = tmp
				prev_swap = j
				if init_swap == -1 {
					init_swap = j
				}
			}

			j += 1
		}

		if prev_swap == -1 {
			return 0
		}

		init_j = init_swap - 1
		if init_j < 0 do init_j = 0
		last_j = prev_swap
	}
}

quick_sort :: proc(array: []int) -> int {
	a := array
	n := len(a)
	if n < 2 {
		return 0
	}

	p := a[n / 2]
	i, j := 0, n - 1

	loop: for {
		for {if a[i] >= p do break; i += 1}
		for {if p >= a[j] do break; j -= 1}

		if i >= j {
			break loop
		}
		
		tmp := a[j]
		a[j] = a[i]
		a[i] = tmp

		i += 1
		j -= 1
	}

	quick_sort(a[0:i])
	quick_sort(a[i:n])

	return 0
}
`, main_())
}
@(test) basic_strings :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	vl := "Edward"
	return int(vl[0]) + int(vl[1:][0]) +
	int(vl[:1][0]) + int(vl[2:4][1])
}

run_test(t, `basic_strings`, `
package main

opt_level :: "none"

main :: proc() -> int {
	vl := "Edward"
	return int(vl[0]) + int(vl[1:][0]) +
	int(vl[:1][0]) + int(vl[2:4][1])
}
`, main_())
}
@(test) mutable_global :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	@(static) g := 5
	g += 10
	return g
}

run_test(t, `mutable_global`, `
package main

opt_level :: "none"

main :: proc() -> int {
	@(static) g := 5
	g += 10
	return g
}
`, main_())
}
@(test) global_peepholes :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	@(static) acc := 40
	@(static) cnt := 0
	@(static) flag := 0

	if acc == 40 do cnt += 1
	acc = -acc
	acc = ~acc
	acc += 3
	flag = 9

	return acc + cnt + flag
}

run_test(t, `global_peepholes`, `
package main

opt_level :: "none"

main :: proc() -> int {
	@(static) acc := 40
	@(static) cnt := 0
	@(static) flag := 0

	if acc == 40 do cnt += 1
	acc = -acc
	acc = ~acc
	acc += 3
	flag = 9

	return acc + cnt + flag
}
`, main_())
}
@(test) json_validator :: proc(t: ^testing.T) {



opt_level :: "none"

Parser :: struct {
	data: string,
	pos:  int,
}

peek :: proc(p: ^Parser) -> u8 {
	if p.pos >= len(p.data) do return 0
	return p.data[p.pos]
}

advance :: proc(p: ^Parser) -> u8 {
	c := peek(p)
	p.pos += 1
	return c
}

is_digit :: proc(c: u8) -> bool {
	if (c >= '0') & (c <= '9') do return true
	return false
}

is_hex :: proc(c: u8) -> bool {
	if (c >= '0') & (c <= '9') do return true
	if (c >= 'a') & (c <= 'f') do return true
	if (c >= 'A') & (c <= 'F') do return true
	return false
}

skip_ws :: proc(p: ^Parser) -> bool {
	for {
		c := peek(p)
		if (c == ' ') | (c == '\t') | (c == '\n') | (c == '\r') {
			p.pos += 1
		} else {
			break
		}
	}
	return true
}

parse_lit :: proc(p: ^Parser, lit: string) -> bool {
	i := 0
	for {
		if i >= len(lit) do break
		if peek(p) != lit[i] do return false
		p.pos += 1
		i += 1
	}
	return true
}

parse_string :: proc(p: ^Parser) -> bool {
	if advance(p) != '"' do return false
	for {
		c := advance(p)
		if c == '"' do return true
		if c == 0 do return false
		if c == '\\' {
			e := advance(p)
			if e == '"' do continue
			if e == '\\' do continue
			if e == '/' do continue
			if e == 'b' do continue
			if e == 'f' do continue
			if e == 'n' do continue
			if e == 'r' do continue
			if e == 't' do continue
			if e == 'u' {
				j := 0
				for {
					if j >= 4 do break
					if !is_hex(advance(p)) do return false
					j += 1
				}
				continue
			}
			return false
		}
		if c < 0x20 do return false
	}
}

parse_number :: proc(p: ^Parser) -> bool {
	if peek(p) == '-' do p.pos += 1
	c := peek(p)
	if c == '0' {
		p.pos += 1
	} else if (c >= '1') & (c <= '9') {
		p.pos += 1
		for {
			if !is_digit(peek(p)) do break
			p.pos += 1
		}
	} else {
		return false
	}
	if peek(p) == '.' {
		p.pos += 1
		if !is_digit(peek(p)) do return false
		for {
			if !is_digit(peek(p)) do break
			p.pos += 1
		}
	}
	c = peek(p)
	if (c == 'e') | (c == 'E') {
		p.pos += 1
		c = peek(p)
		if (c == '+') | (c == '-') do p.pos += 1
		if !is_digit(peek(p)) do return false
		for {
			if !is_digit(peek(p)) do break
			p.pos += 1
		}
	}
	return true
}

parse_array :: proc(p: ^Parser) -> bool {
	if advance(p) != '[' do return false
	skip_ws(p)
	if peek(p) == ']' {
		p.pos += 1
		return true
	}
	for {
		if !parse_value(p) do return false
		skip_ws(p)
		c := advance(p)
		if c == ']' do return true
		if c != ',' do return false
	}
}

parse_object :: proc(p: ^Parser) -> bool {
	if advance(p) != '{' do return false
	skip_ws(p)
	if peek(p) == '}' {
		p.pos += 1
		return true
	}
	for {
		skip_ws(p)
		if peek(p) != '"' do return false
		if !parse_string(p) do return false
		skip_ws(p)
		if advance(p) != ':' do return false
		if !parse_value(p) do return false
		skip_ws(p)
		c := advance(p)
		if c == '}' do return true
		if c != ',' do return false
	}
}

parse_value :: proc(p: ^Parser) -> bool {
	skip_ws(p)
	c := peek(p)
	if c == '{' do return parse_object(p)
	if c == '[' do return parse_array(p)
	if c == '"' do return parse_string(p)
	if c == 't' do return parse_lit(p, "true")
	if c == 'f' do return parse_lit(p, "false")
	if c == 'n' do return parse_lit(p, "null")
	if (c == '-') | is_digit(c) do return parse_number(p)
	return false
}

validate :: proc(input: string) -> bool {
	p := Parser{data = input, pos = 0}
	skip_ws(&p)
	if !parse_value(&p) do return false
	skip_ws(&p)
	if p.pos != len(p.data) do return false
	return true
}

main_ :: proc() -> int {
	score := 0

	if validate("true") do score += 1
	if validate("false") do score += 2
	if validate("null") do score += 4
	if validate("123") do score += 8
	if validate("-0.5e10") do score += 16
	if validate("\"hello\"") do score += 32
	if validate("[1, 2, 3]") do score += 64
	if validate("{\"a\": 1, \"b\": [true, null]}") do score += 128
	if validate("  {  }  ") do score += 256
	if validate("[]") do score += 512

	if !validate("") do score += 1024
	if !validate("{") do score += 2048
	if !validate("[1,]") do score += 4096
	if !validate("truex") do score += 8192
	if !validate("01") do score += 16384
	if !validate("\"un\\x\"") do score += 32768
	if !validate("{\"a\" 1}") do score += 65536
	if !validate("nul") do score += 131072

	return score
}

run_test(t, `json_validator`, `
package main

opt_level :: "none"

Parser :: struct {
	data: string,
	pos:  int,
}

peek :: proc(p: ^Parser) -> u8 {
	if p.pos >= len(p.data) do return 0
	return p.data[p.pos]
}

advance :: proc(p: ^Parser) -> u8 {
	c := peek(p)
	p.pos += 1
	return c
}

is_digit :: proc(c: u8) -> bool {
	if (c >= '0') & (c <= '9') do return true
	return false
}

is_hex :: proc(c: u8) -> bool {
	if (c >= '0') & (c <= '9') do return true
	if (c >= 'a') & (c <= 'f') do return true
	if (c >= 'A') & (c <= 'F') do return true
	return false
}

skip_ws :: proc(p: ^Parser) -> bool {
	for {
		c := peek(p)
		if (c == ' ') | (c == '\t') | (c == '\n') | (c == '\r') {
			p.pos += 1
		} else {
			break
		}
	}
	return true
}

parse_lit :: proc(p: ^Parser, lit: string) -> bool {
	i := 0
	for {
		if i >= len(lit) do break
		if peek(p) != lit[i] do return false
		p.pos += 1
		i += 1
	}
	return true
}

parse_string :: proc(p: ^Parser) -> bool {
	if advance(p) != '"' do return false
	for {
		c := advance(p)
		if c == '"' do return true
		if c == 0 do return false
		if c == '\\' {
			e := advance(p)
			if e == '"' do continue
			if e == '\\' do continue
			if e == '/' do continue
			if e == 'b' do continue
			if e == 'f' do continue
			if e == 'n' do continue
			if e == 'r' do continue
			if e == 't' do continue
			if e == 'u' {
				j := 0
				for {
					if j >= 4 do break
					if !is_hex(advance(p)) do return false
					j += 1
				}
				continue
			}
			return false
		}
		if c < 0x20 do return false
	}
}

parse_number :: proc(p: ^Parser) -> bool {
	if peek(p) == '-' do p.pos += 1
	c := peek(p)
	if c == '0' {
		p.pos += 1
	} else if (c >= '1') & (c <= '9') {
		p.pos += 1
		for {
			if !is_digit(peek(p)) do break
			p.pos += 1
		}
	} else {
		return false
	}
	if peek(p) == '.' {
		p.pos += 1
		if !is_digit(peek(p)) do return false
		for {
			if !is_digit(peek(p)) do break
			p.pos += 1
		}
	}
	c = peek(p)
	if (c == 'e') | (c == 'E') {
		p.pos += 1
		c = peek(p)
		if (c == '+') | (c == '-') do p.pos += 1
		if !is_digit(peek(p)) do return false
		for {
			if !is_digit(peek(p)) do break
			p.pos += 1
		}
	}
	return true
}

parse_array :: proc(p: ^Parser) -> bool {
	if advance(p) != '[' do return false
	skip_ws(p)
	if peek(p) == ']' {
		p.pos += 1
		return true
	}
	for {
		if !parse_value(p) do return false
		skip_ws(p)
		c := advance(p)
		if c == ']' do return true
		if c != ',' do return false
	}
}

parse_object :: proc(p: ^Parser) -> bool {
	if advance(p) != '{' do return false
	skip_ws(p)
	if peek(p) == '}' {
		p.pos += 1
		return true
	}
	for {
		skip_ws(p)
		if peek(p) != '"' do return false
		if !parse_string(p) do return false
		skip_ws(p)
		if advance(p) != ':' do return false
		if !parse_value(p) do return false
		skip_ws(p)
		c := advance(p)
		if c == '}' do return true
		if c != ',' do return false
	}
}

parse_value :: proc(p: ^Parser) -> bool {
	skip_ws(p)
	c := peek(p)
	if c == '{' do return parse_object(p)
	if c == '[' do return parse_array(p)
	if c == '"' do return parse_string(p)
	if c == 't' do return parse_lit(p, "true")
	if c == 'f' do return parse_lit(p, "false")
	if c == 'n' do return parse_lit(p, "null")
	if (c == '-') | is_digit(c) do return parse_number(p)
	return false
}

validate :: proc(input: string) -> bool {
	p := Parser{data = input, pos = 0}
	skip_ws(&p)
	if !parse_value(&p) do return false
	skip_ws(&p)
	if p.pos != len(p.data) do return false
	return true
}

main :: proc() -> int {
	score := 0

	if validate("true") do score += 1
	if validate("false") do score += 2
	if validate("null") do score += 4
	if validate("123") do score += 8
	if validate("-0.5e10") do score += 16
	if validate("\"hello\"") do score += 32
	if validate("[1, 2, 3]") do score += 64
	if validate("{\"a\": 1, \"b\": [true, null]}") do score += 128
	if validate("  {  }  ") do score += 256
	if validate("[]") do score += 512

	if !validate("") do score += 1024
	if !validate("{") do score += 2048
	if !validate("[1,]") do score += 4096
	if !validate("truex") do score += 8192
	if !validate("01") do score += 16384
	if !validate("\"un\\x\"") do score += 32768
	if !validate("{\"a\" 1}") do score += 65536
	if !validate("nul") do score += 131072

	return score
}
`, main_())
}
@(test) mem2reg_local_struct_scalar_promotion :: proc(t: ^testing.T) {



opt_level :: "none"

Vec3 :: struct {
	x: int,
	y: int,
	z: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main_ :: proc() -> int {
	s := Vec3{opaque(10), opaque(20), opaque(30)}
	s.x = s.x + s.y
	s.z = s.z + s.x
	return s.x + s.y + s.z
}

run_test(t, `mem2reg_local_struct_scalar_promotion`, `
package main

opt_level :: "none"

Vec3 :: struct {
	x: int,
	y: int,
	z: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := Vec3{opaque(10), opaque(20), opaque(30)}
	s.x = s.x + s.y
	s.z = s.z + s.x
	return s.x + s.y + s.z
}
`, main_())
}
@(test) mem2reg_struct_field_conditional_phi :: proc(t: ^testing.T) {



opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main_ :: proc() -> int {
	s := Vec2{opaque(5), opaque(7)}
	if opaque(1) > 0 {
		s.x = s.x + 100
	} else {
		s.x = s.x - 100
	}
	return s.x + s.y
}

run_test(t, `mem2reg_struct_field_conditional_phi`, `
package main

opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := Vec2{opaque(5), opaque(7)}
	if opaque(1) > 0 {
		s.x = s.x + 100
	} else {
		s.x = s.x - 100
	}
	return s.x + s.y
}
`, main_())
}
@(test) mem2reg_struct_accumulator_in_loop :: proc(t: ^testing.T) {



opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main_ :: proc() -> int {
	acc := Vec2{0, 0}
	i := 0
	n := opaque(5)
	for {
		if i >= n do break
		acc.x = acc.x + i
		acc.y = acc.y + 1
		i += 1
	}
	return acc.x * 100 + acc.y
}

run_test(t, `mem2reg_struct_accumulator_in_loop`, `
package main

opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	acc := Vec2{0, 0}
	i := 0
	n := opaque(5)
	for {
		if i >= n do break
		acc.x = acc.x + i
		acc.y = acc.y + 1
		i += 1
	}
	return acc.x * 100 + acc.y
}
`, main_())
}
@(test) mem2reg_nested_struct_promotion :: proc(t: ^testing.T) {



opt_level :: "none"

Inner :: struct {
	x: int,
	y: int,
}

Outer :: struct {
	p: Inner,
	q: Inner,
}

opaque :: proc(x: int) -> int {
	return x
}

main_ :: proc() -> int {
	o := Outer{Inner{opaque(1), opaque(2)}, Inner{opaque(3), opaque(4)}}
	o.p.x = o.q.y
	o.q.x = o.p.y
	return o.p.x * 1000 + o.p.y * 100 + o.q.x * 10 + o.q.y
}

run_test(t, `mem2reg_nested_struct_promotion`, `
package main

opt_level :: "none"

Inner :: struct {
	x: int,
	y: int,
}

Outer :: struct {
	p: Inner,
	q: Inner,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	o := Outer{Inner{opaque(1), opaque(2)}, Inner{opaque(3), opaque(4)}}
	o.p.x = o.q.y
	o.q.x = o.p.y
	return o.p.x * 1000 + o.p.y * 100 + o.q.x * 10 + o.q.y
}
`, main_())
}
@(test) mem2reg_struct_copy_promotion :: proc(t: ^testing.T) {



opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main_ :: proc() -> int {
	s := Vec2{opaque(3), opaque(4)}
	t := s
	t.x = t.x + 1
	t.y = t.y + 1
	return s.x * 1000 + s.y * 100 + t.x * 10 + t.y
}

run_test(t, `mem2reg_struct_copy_promotion`, `
package main

opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := Vec2{opaque(3), opaque(4)}
	t := s
	t.x = t.x + 1
	t.y = t.y + 1
	return s.x * 1000 + s.y * 100 + t.x * 10 + t.y
}
`, main_())
}
@(test) mem2reg_multiple_structs_register_pressure :: proc(t: ^testing.T) {



opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main_ :: proc() -> int {
	a := Vec2{opaque(1), opaque(2)}
	b := Vec2{opaque(3), opaque(4)}
	c := Vec2{opaque(5), opaque(6)}
	d := Vec2{opaque(7), opaque(8)}
	a.x = a.x + b.x + c.x + d.x
	b.y = b.y + c.y + d.y + a.y
	return a.x * 100 + b.y + c.x + d.y
}

run_test(t, `mem2reg_multiple_structs_register_pressure`, `
package main

opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	a := Vec2{opaque(1), opaque(2)}
	b := Vec2{opaque(3), opaque(4)}
	c := Vec2{opaque(5), opaque(6)}
	d := Vec2{opaque(7), opaque(8)}
	a.x = a.x + b.x + c.x + d.x
	b.y = b.y + c.y + d.y + a.y
	return a.x * 100 + b.y + c.x + d.y
}
`, main_())
}
@(test) mem2reg_partially_initialized_struct :: proc(t: ^testing.T) {



opt_level :: "none"

Vec3 :: struct {
	x: int,
	y: int,
	z: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main_ :: proc() -> int {
	s := Vec3{}
	s.y = opaque(42)
	return s.x + s.y + s.z
}

run_test(t, `mem2reg_partially_initialized_struct`, `
package main

opt_level :: "none"

Vec3 :: struct {
	x: int,
	y: int,
	z: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := Vec3{}
	s.y = opaque(42)
	return s.x + s.y + s.z
}
`, main_())
}
@(test) mem2reg_struct_returned_then_mutated :: proc(t: ^testing.T) {



opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

mk :: proc(a: int, b: int) -> Vec2 {
	return {a, b}
}

main_ :: proc() -> int {
	s := mk(opaque(6), opaque(9))
	s.x = s.x + s.y
	return s.x * 100 + s.y
}

run_test(t, `mem2reg_struct_returned_then_mutated`, `
package main

opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

mk :: proc(a: int, b: int) -> Vec2 {
	return {a, b}
}

main :: proc() -> int {
	s := mk(opaque(6), opaque(9))
	s.x = s.x + s.y
	return s.x * 100 + s.y
}
`, main_())
}
@(test) mem2reg_mixed_size_field_promotion :: proc(t: ^testing.T) {



opt_level :: "none"

Mixed :: struct {
	a: u8,
	b: u16,
	c: u32,
	d: i64,
}

opaque :: proc(x: int) -> int {
	return x
}

main_ :: proc() -> int {
	m := Mixed {
		u8(opaque(100)),
		u16(opaque(300)),
		u32(opaque(70000)),
		i64(opaque(500)),
	}
	m.a = m.a + 1
	m.b = m.b + 2
	m.c = m.c + 3
	m.d = m.d + 4
	return int(u64(m.a) + u64(m.b) + u64(m.c) + u64(m.d))
}

run_test(t, `mem2reg_mixed_size_field_promotion`, `
package main

opt_level :: "none"

Mixed :: struct {
	a: u8,
	b: u16,
	c: u32,
	d: i64,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	m := Mixed {
		u8(opaque(100)),
		u16(opaque(300)),
		u32(opaque(70000)),
		i64(opaque(500)),
	}
	m.a = m.a + 1
	m.b = m.b + 2
	m.c = m.c + 3
	m.d = m.d + 4
	return int(u64(m.a) + u64(m.b) + u64(m.c) + u64(m.d))
}
`, main_())
}
@(test) mem2reg_struct_feeds_another_struct :: proc(t: ^testing.T) {



opt_level :: "none"

Vec3 :: struct {
	x: int,
	y: int,
	z: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main_ :: proc() -> int {
	s := Vec3{opaque(2), opaque(3), opaque(4)}
	t := Vec3{s.x + s.y, s.y + s.z, s.z + s.x}
	s.x = t.x + t.z
	return s.x * 100 + t.y * 10 + t.x
}

run_test(t, `mem2reg_struct_feeds_another_struct`, `
package main

opt_level :: "none"

Vec3 :: struct {
	x: int,
	y: int,
	z: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := Vec3{opaque(2), opaque(3), opaque(4)}
	t := Vec3{s.x + s.y, s.y + s.z, s.z + s.x}
	s.x = t.x + t.z
	return s.x * 100 + t.y * 10 + t.x
}
`, main_())
}
@(test) mem2reg_struct_field_swap :: proc(t: ^testing.T) {



opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main_ :: proc() -> int {
	s := Vec2{opaque(3), opaque(8)}
	s.x, s.y = s.y, s.x
	return s.x * 100 + s.y
}

run_test(t, `mem2reg_struct_field_swap`, `
package main

opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := Vec2{opaque(3), opaque(8)}
	s.x, s.y = s.y, s.x
	return s.x * 100 + s.y
}
`, main_())
}
@(test) mem2reg_local_pointer_to_struct_non_escaping :: proc(t: ^testing.T) {



opt_level :: "none"

Vec3 :: struct {
	x: int,
	y: int,
	z: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main_ :: proc() -> int {
	s := Vec3{opaque(1), opaque(2), opaque(3)}
	ptr := &s
	ptr.x = ptr.x + ptr.y
	ptr.z = ptr.z + ptr.x
	return s.x + s.y + s.z
}

run_test(t, `mem2reg_local_pointer_to_struct_non_escaping`, `
package main

opt_level :: "none"

Vec3 :: struct {
	x: int,
	y: int,
	z: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := Vec3{opaque(1), opaque(2), opaque(3)}
	ptr := &s
	ptr.x = ptr.x + ptr.y
	ptr.z = ptr.z + ptr.x
	return s.x + s.y + s.z
}
`, main_())
}
@(test) mem2reg_nested_struct_loop_with_conditional :: proc(t: ^testing.T) {



opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

Particle :: struct {
	pos: Vec2,
	vel: Vec2,
}

opaque :: proc(x: int) -> int {
	return x
}

main_ :: proc() -> int {
	p := Particle{Vec2{opaque(0), opaque(0)}, Vec2{opaque(1), opaque(2)}}
	i := 0
	for {
		if i >= 10 do break
		p.pos.x = p.pos.x + p.vel.x
		p.pos.y = p.pos.y + p.vel.y
		if p.pos.x > 5 {
			p.vel.x = p.vel.x + 1
		}
		i += 1
	}
	return p.pos.x * 1000 + p.pos.y
}

run_test(t, `mem2reg_nested_struct_loop_with_conditional`, `
package main

opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

Particle :: struct {
	pos: Vec2,
	vel: Vec2,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	p := Particle{Vec2{opaque(0), opaque(0)}, Vec2{opaque(1), opaque(2)}}
	i := 0
	for {
		if i >= 10 do break
		p.pos.x = p.pos.x + p.vel.x
		p.pos.y = p.pos.y + p.vel.y
		if p.pos.x > 5 {
			p.vel.x = p.vel.x + 1
		}
		i += 1
	}
	return p.pos.x * 1000 + p.pos.y
}
`, main_())
}
@(test) mem2reg_conditional_store_no_else :: proc(t: ^testing.T) {



opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main_ :: proc() -> int {
	s := Vec2{opaque(3), opaque(5)}
	if opaque(1) > 0 {
	} else {
		s.x = 100
	}
	return s.x
}

run_test(t, `mem2reg_conditional_store_no_else`, `
package main

opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := Vec2{opaque(3), opaque(5)}
	if opaque(1) > 0 {
	} else {
		s.x = 100
	}
	return s.x
}
`, main_())
}
@(test) mem2reg_conditional_store_empty_then_reads_both :: proc(t: ^testing.T) {



opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main_ :: proc() -> int {
	s := Vec2{opaque(5), opaque(7)}
	if opaque(1) > 0 {
	} else {
		s.x = opaque(10)
	}
	return s.x * 100 + s.y
}

run_test(t, `mem2reg_conditional_store_empty_then_reads_both`, `
package main

opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := Vec2{opaque(5), opaque(7)}
	if opaque(1) > 0 {
	} else {
		s.x = opaque(10)
	}
	return s.x * 100 + s.y
}
`, main_())
}
@(test) mem2reg_conditional_store_cross_field_after_merge :: proc(t: ^testing.T) {



opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main_ :: proc() -> int {
	s := Vec2{opaque(3), opaque(4)}
	if opaque(1) == 1 {
		s.x = opaque(10)
	}
	s.y = s.x + s.y
	return s.x + s.y
}

run_test(t, `mem2reg_conditional_store_cross_field_after_merge`, `
package main

opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := Vec2{opaque(3), opaque(4)}
	if opaque(1) == 1 {
		s.x = opaque(10)
	}
	s.y = s.x + s.y
	return s.x + s.y
}
`, main_())
}
@(test) mem2reg_conditional_store_then_call_reads_merge :: proc(t: ^testing.T) {



opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main_ :: proc() -> int {
	s := Vec2{opaque(3), opaque(4)}
	if opaque(1) == 1 {
		s.x = opaque(10)
	}
	a := opaque(s.x)
	return s.x + s.y + a
}

run_test(t, `mem2reg_conditional_store_then_call_reads_merge`, `
package main

opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := Vec2{opaque(3), opaque(4)}
	if opaque(1) == 1 {
		s.x = opaque(10)
	}
	a := opaque(s.x)
	return s.x + s.y + a
}
`, main_())
}
@(test) mem2reg_loop_continue_carries_field :: proc(t: ^testing.T) {



opt_level :: "none"

S :: struct {
	a: int,
	b: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main_ :: proc() -> int {
	s := S{opaque(1), opaque(0)}
	i := 0
	n := opaque(9)
	for {
		if i >= n do break
		i += 1
		s.a = s.a + 1
		if s.a % 2 == 0 {
			continue
		}
		s.b = s.b + s.a
	}
	return s.a * 100 + s.b
}

run_test(t, `mem2reg_loop_continue_carries_field`, `
package main

opt_level :: "none"

S :: struct {
	a: int,
	b: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := S{opaque(1), opaque(0)}
	i := 0
	n := opaque(9)
	for {
		if i >= n do break
		i += 1
		s.a = s.a + 1
		if s.a % 2 == 0 {
			continue
		}
		s.b = s.b + s.a
	}
	return s.a * 100 + s.b
}
`, main_())
}
@(test) zero_initialized_static_aggregate :: proc(t: ^testing.T) {



opt_level :: "none"

Counters :: struct {
	hits:   int,
	misses: int,
}

main_ :: proc() -> int {
	@(static) buf : [16]u8
	@(static) c : Counters
	@(static) scale := 3

	i := 0
	for {
		if i >= 16 do break
		buf[i] = u8(i)
		i += 1
	}

	sum := 0
	j := 0
	for {
		if j >= 16 do break
		sum += int(buf[j])
		j += 1
	}

	c.hits = 7
	c.misses = 2

	return sum * scale + c.hits - c.misses
}

run_test(t, `zero_initialized_static_aggregate`, `
package main

opt_level :: "none"

Counters :: struct {
	hits:   int,
	misses: int,
}

main :: proc() -> int {
	@(static) buf : [16]u8
	@(static) c : Counters
	@(static) scale := 3

	i := 0
	for {
		if i >= 16 do break
		buf[i] = u8(i)
		i += 1
	}

	sum := 0
	j := 0
	for {
		if j >= 16 do break
		sum += int(buf[j])
		j += 1
	}

	c.hits = 7
	c.misses = 2

	return sum * scale + c.hits - c.misses
}
`, main_())
}
@(test) free_list_allocator :: proc(t: ^testing.T) {



opt_level :: "none"

MAX_BLOCKS :: 64

Block :: struct {
	offset: int,
	size:   int,
	free:   bool,
}

Allocator :: struct {
	buf:    []u8,
	blocks: [MAX_BLOCKS]Block,
	count:  int,
}

alloc_init :: proc(a: ^Allocator, buf: []u8) {
	a.buf = buf
	a.count = 1
	a.blocks[0] = Block{offset = 0, size = len(buf), free = true}
}

align_up :: proc(x: int, align: int) -> int {
	return (x + align - 1) &~ (align - 1)
}

alloc_off :: proc(a: ^Allocator, size: int, align: int) -> int {
	if size <= 0 do return -1

	i := 0
	for {
		if i >= a.count do break
		b := a.blocks[i]
		if b.free {
			aligned := align_up(b.offset, align)
			pad := aligned - b.offset
			total := pad + size
			if b.size >= total {
				rem := b.size - total

				parts := [3]Block{}
				n := 0
				if pad > 0 {
					parts[n] = Block{offset = b.offset, size = pad, free = true}
					n += 1
				}
				parts[n] = Block{offset = aligned, size = size, free = false}
				n += 1
				if rem > 0 {
					parts[n] = Block {
						offset = aligned + size,
						size   = rem,
						free   = true,
					}
					n += 1
				}

				splice(a, i, n, parts)
				return aligned
			}
		}
		i += 1
	}

	return -1
}

splice :: proc(a: ^Allocator, idx: int, n: int, parts: [3]Block) {
	added := n - 1
	if added > 0 {
		j := a.count - 1
		for {
			if j <= idx do break
			a.blocks[j + added] = a.blocks[j]
			j -= 1
		}
	}
	k := 0
	for {
		if k >= n do break
		a.blocks[idx + k] = parts[k]
		k += 1
	}
	a.count += added
}

alloc_free :: proc(a: ^Allocator, offset: int) -> bool {
	i := 0
	for {
		if i >= a.count do break
		if (a.blocks[i].offset == offset) & (!a.blocks[i].free) {
			a.blocks[i].free = true
			coalesce(a)
			return true
		}
		i += 1
	}
	return false
}

coalesce :: proc(a: ^Allocator) {
	if a.count == 0 do return
	w := 0
	r := 1
	for {
		if r >= a.count do break
		if a.blocks[w].free & a.blocks[r].free {
			a.blocks[w].size += a.blocks[r].size
		} else {
			w += 1
			a.blocks[w] = a.blocks[r]
		}
		r += 1
	}
	a.count = w + 1
}

write_pattern :: proc(s: []u8, seed: u8) {
	i := 0
	for {
		if i >= len(s) do break
		s[i] = u8(int(seed) + i)
		i += 1
	}
}

check_pattern :: proc(s: []u8, seed: u8) -> bool {
	i := 0
	for {
		if i >= len(s) do break
		if s[i] != u8(int(seed) + i) do return false
		i += 1
	}
	return true
}

free_block_count :: proc(a: ^Allocator) -> int {
	c := 0
	i := 0
	for {
		if i >= a.count do break
		if a.blocks[i].free do c += 1
		i += 1
	}
	return c
}

test_coalesce :: proc(buf: []u8) -> bool {
	a: Allocator = {}
	alloc_init(&a, buf)

	x := alloc_off(&a, 100, 1)
	y := alloc_off(&a, 100, 1)
	z := alloc_off(&a, 100, 1)
	if (x != 0) | (y != 100) | (z != 200) do return false

	alloc_free(&a, x)
	alloc_free(&a, z)
	if free_block_count(&a) != 2 do return false

	alloc_free(&a, y)
	if free_block_count(&a) != 1 do return false

	whole := alloc_off(&a, len(buf), 1)
	return whole == 0
}

main_ :: proc() -> int {
	@(static) backing : [1024]u8
	@(static) coalesce_buf : [512]u8

	a: Allocator = {}
	alloc_init(&a, backing[:])

	score := 0

	o1 := alloc_off(&a, 100, 8)
	o2 := alloc_off(&a, 40, 16)
	o3 := alloc_off(&a, 7, 1)
	o4 := alloc_off(&a, 200, 32)

	if o1 >= 0 do score += 1
	if o2 >= 0 do score += 2
	if o3 >= 0 do score += 4
	if o4 >= 0 do score += 8

	if o2 & 15 == 0 do score += 16
	if o4 & 31 == 0 do score += 32

	s1 := backing[o1:o1 + 100]
	s2 := backing[o2:o2 + 40]
	s3 := backing[o3:o3 + 7]
	s4 := backing[o4:o4 + 200]

	write_pattern(s1, 1)
	write_pattern(s2, 50)
	write_pattern(s3, 100)
	write_pattern(s4, 7)

	if check_pattern(s1, 1) do score += 64
	if check_pattern(s2, 50) do score += 128
	if check_pattern(s3, 100) do score += 256
	if check_pattern(s4, 7) do score += 512

	alloc_free(&a, o2)
	alloc_free(&a, o3)

	if test_coalesce(coalesce_buf[:]) do score += 1024

	o5 := alloc_off(&a, 45, 8)
	if o5 >= 0 do score += 2048
	s5 := backing[o5:o5 + 45]
	write_pattern(s5, 200)
	if check_pattern(s5, 200) do score += 4096

	if check_pattern(s1, 1) do score += 8192

	if alloc_off(&a, 100000, 8) < 0 do score += 16384

	return score
}

run_test(t, `free_list_allocator`, `
package main

opt_level :: "none"

MAX_BLOCKS :: 64

Block :: struct {
	offset: int,
	size:   int,
	free:   bool,
}

Allocator :: struct {
	buf:    []u8,
	blocks: [MAX_BLOCKS]Block,
	count:  int,
}

alloc_init :: proc(a: ^Allocator, buf: []u8) {
	a.buf = buf
	a.count = 1
	a.blocks[0] = Block{offset = 0, size = len(buf), free = true}
}

align_up :: proc(x: int, align: int) -> int {
	return (x + align - 1) &~ (align - 1)
}

alloc_off :: proc(a: ^Allocator, size: int, align: int) -> int {
	if size <= 0 do return -1

	i := 0
	for {
		if i >= a.count do break
		b := a.blocks[i]
		if b.free {
			aligned := align_up(b.offset, align)
			pad := aligned - b.offset
			total := pad + size
			if b.size >= total {
				rem := b.size - total

				parts := [3]Block{}
				n := 0
				if pad > 0 {
					parts[n] = Block{offset = b.offset, size = pad, free = true}
					n += 1
				}
				parts[n] = Block{offset = aligned, size = size, free = false}
				n += 1
				if rem > 0 {
					parts[n] = Block {
						offset = aligned + size,
						size   = rem,
						free   = true,
					}
					n += 1
				}

				splice(a, i, n, parts)
				return aligned
			}
		}
		i += 1
	}

	return -1
}

splice :: proc(a: ^Allocator, idx: int, n: int, parts: [3]Block) {
	added := n - 1
	if added > 0 {
		j := a.count - 1
		for {
			if j <= idx do break
			a.blocks[j + added] = a.blocks[j]
			j -= 1
		}
	}
	k := 0
	for {
		if k >= n do break
		a.blocks[idx + k] = parts[k]
		k += 1
	}
	a.count += added
}

alloc_free :: proc(a: ^Allocator, offset: int) -> bool {
	i := 0
	for {
		if i >= a.count do break
		if (a.blocks[i].offset == offset) & (!a.blocks[i].free) {
			a.blocks[i].free = true
			coalesce(a)
			return true
		}
		i += 1
	}
	return false
}

coalesce :: proc(a: ^Allocator) {
	if a.count == 0 do return
	w := 0
	r := 1
	for {
		if r >= a.count do break
		if a.blocks[w].free & a.blocks[r].free {
			a.blocks[w].size += a.blocks[r].size
		} else {
			w += 1
			a.blocks[w] = a.blocks[r]
		}
		r += 1
	}
	a.count = w + 1
}

write_pattern :: proc(s: []u8, seed: u8) {
	i := 0
	for {
		if i >= len(s) do break
		s[i] = u8(int(seed) + i)
		i += 1
	}
}

check_pattern :: proc(s: []u8, seed: u8) -> bool {
	i := 0
	for {
		if i >= len(s) do break
		if s[i] != u8(int(seed) + i) do return false
		i += 1
	}
	return true
}

free_block_count :: proc(a: ^Allocator) -> int {
	c := 0
	i := 0
	for {
		if i >= a.count do break
		if a.blocks[i].free do c += 1
		i += 1
	}
	return c
}

test_coalesce :: proc(buf: []u8) -> bool {
	a: Allocator = {}
	alloc_init(&a, buf)

	x := alloc_off(&a, 100, 1)
	y := alloc_off(&a, 100, 1)
	z := alloc_off(&a, 100, 1)
	if (x != 0) | (y != 100) | (z != 200) do return false

	alloc_free(&a, x)
	alloc_free(&a, z)
	if free_block_count(&a) != 2 do return false

	alloc_free(&a, y)
	if free_block_count(&a) != 1 do return false

	whole := alloc_off(&a, len(buf), 1)
	return whole == 0
}

main :: proc() -> int {
	@(static) backing : [1024]u8
	@(static) coalesce_buf : [512]u8

	a: Allocator = {}
	alloc_init(&a, backing[:])

	score := 0

	o1 := alloc_off(&a, 100, 8)
	o2 := alloc_off(&a, 40, 16)
	o3 := alloc_off(&a, 7, 1)
	o4 := alloc_off(&a, 200, 32)

	if o1 >= 0 do score += 1
	if o2 >= 0 do score += 2
	if o3 >= 0 do score += 4
	if o4 >= 0 do score += 8

	if o2 & 15 == 0 do score += 16
	if o4 & 31 == 0 do score += 32

	s1 := backing[o1:o1 + 100]
	s2 := backing[o2:o2 + 40]
	s3 := backing[o3:o3 + 7]
	s4 := backing[o4:o4 + 200]

	write_pattern(s1, 1)
	write_pattern(s2, 50)
	write_pattern(s3, 100)
	write_pattern(s4, 7)

	if check_pattern(s1, 1) do score += 64
	if check_pattern(s2, 50) do score += 128
	if check_pattern(s3, 100) do score += 256
	if check_pattern(s4, 7) do score += 512

	alloc_free(&a, o2)
	alloc_free(&a, o3)

	if test_coalesce(coalesce_buf[:]) do score += 1024

	o5 := alloc_off(&a, 45, 8)
	if o5 >= 0 do score += 2048
	s5 := backing[o5:o5 + 45]
	write_pattern(s5, 200)
	if check_pattern(s5, 200) do score += 4096

	if check_pattern(s1, 1) do score += 8192

	if alloc_off(&a, 100000, 8) < 0 do score += 16384

	return score
}
`, main_())
}
@(test) multi_return_two_scalars_destructured :: proc(t: ^testing.T) {



opt_level :: "none"

divmod :: proc(a: int, b: int) -> (int, int) {
	return a / b, a % b
}

main_ :: proc() -> int {
	q, r := divmod(47, 5)
	return q * 100 + r
}

run_test(t, `multi_return_two_scalars_destructured`, `
package main

opt_level :: "none"

divmod :: proc(a: int, b: int) -> (int, int) {
	return a / b, a % b
}

main :: proc() -> int {
	q, r := divmod(47, 5)
	return q * 100 + r
}
`, main_())
}
@(test) multi_return_two_scalars_into_existing_vars :: proc(t: ^testing.T) {



opt_level :: "none"

swap2 :: proc(a: int, b: int) -> (int, int) {
	return b, a
}

main_ :: proc() -> int {
	x := 3
	y := 7
	x, y = swap2(x, y)
	return x * 100 + y
}

run_test(t, `multi_return_two_scalars_into_existing_vars`, `
package main

opt_level :: "none"

swap2 :: proc(a: int, b: int) -> (int, int) {
	return b, a
}

main :: proc() -> int {
	x := 3
	y := 7
	x, y = swap2(x, y)
	return x * 100 + y
}
`, main_())
}
@(test) multi_return_four_i32_fit_in_registers :: proc(t: ^testing.T) {



opt_level :: "none"

four32 :: proc(base: i32) -> (i32, i32, i32, i32) {
	return base + 1, base + 2, base + 3, base + 4
}

main_ :: proc() -> int {
	a, b, c, d := four32(10)
	return int(a) * 1000 + int(b) * 100 + int(c) * 10 + int(d)
}

run_test(t, `multi_return_four_i32_fit_in_registers`, `
package main

opt_level :: "none"

four32 :: proc(base: i32) -> (i32, i32, i32, i32) {
	return base + 1, base + 2, base + 3, base + 4
}

main :: proc() -> int {
	a, b, c, d := four32(10)
	return int(a) * 1000 + int(b) * 100 + int(c) * 10 + int(d)
}
`, main_())
}
@(test) multi_return_three_ints_overflow_registers :: proc(t: ^testing.T) {



opt_level :: "none"

three :: proc(a: int, b: int, c: int) -> (int, int, int) {
	return a + b, b + c, a + c
}

main_ :: proc() -> int {
	x, y, z := three(1, 2, 3)
	return x * 100 + y * 10 + z
}

run_test(t, `multi_return_three_ints_overflow_registers`, `
package main

opt_level :: "none"

three :: proc(a: int, b: int, c: int) -> (int, int, int) {
	return a + b, b + c, a + c
}

main :: proc() -> int {
	x, y, z := three(1, 2, 3)
	return x * 100 + y * 10 + z
}
`, main_())
}
@(test) multi_return_four_ints_overflow_registers :: proc(t: ^testing.T) {



opt_level :: "none"

four :: proc(a: int) -> (int, int, int, int) {
	return a, a * 2, a * 3, a * 4
}

main_ :: proc() -> int {
	p, q, r, s := four(5)
	return p + q + r + s
}

run_test(t, `multi_return_four_ints_overflow_registers`, `
package main

opt_level :: "none"

four :: proc(a: int) -> (int, int, int, int) {
	return a, a * 2, a * 3, a * 4
}

main :: proc() -> int {
	p, q, r, s := four(5)
	return p + q + r + s
}
`, main_())
}
@(test) multi_return_last_value_large_struct :: proc(t: ^testing.T) {



opt_level :: "none"

Big :: struct {
	a: int,
	b: int,
	c: int,
	d: int,
}

split :: proc(seed: int) -> (int, int, Big) {
	return seed + 1, seed + 2, Big{seed + 3, seed + 4, seed + 5, seed + 6}
}

main_ :: proc() -> int {
	first, second, big := split(10)
	return first * 1000 + second * 100 + big.a + big.b + big.c + big.d
}

run_test(t, `multi_return_last_value_large_struct`, `
package main

opt_level :: "none"

Big :: struct {
	a: int,
	b: int,
	c: int,
	d: int,
}

split :: proc(seed: int) -> (int, int, Big) {
	return seed + 1, seed + 2, Big{seed + 3, seed + 4, seed + 5, seed + 6}
}

main :: proc() -> int {
	first, second, big := split(10)
	return first * 1000 + second * 100 + big.a + big.b + big.c + big.d
}
`, main_())
}
@(test) multi_return_scalar_and_small_struct :: proc(t: ^testing.T) {



opt_level :: "none"

Pair :: struct {
	x: i32,
	y: i32,
}

mix :: proc(n: int) -> (int, Pair) {
	return n * 2, Pair{i32(n), i32(n + 1)}
}

main_ :: proc() -> int {
	scalar, pair := mix(7)
	return scalar * 100 + int(pair.x) * 10 + int(pair.y)
}

run_test(t, `multi_return_scalar_and_small_struct`, `
package main

opt_level :: "none"

Pair :: struct {
	x: i32,
	y: i32,
}

mix :: proc(n: int) -> (int, Pair) {
	return n * 2, Pair{i32(n), i32(n + 1)}
}

main :: proc() -> int {
	scalar, pair := mix(7)
	return scalar * 100 + int(pair.x) * 10 + int(pair.y)
}
`, main_())
}
@(test) multi_return_ignore_some_values :: proc(t: ^testing.T) {



opt_level :: "none"

stats :: proc(a: int, b: int, c: int) -> (int, int, int) {
	return a + b + c, a * b * c, a - b - c
}

main_ :: proc() -> int {
	sum, _, _ := stats(2, 3, 4)
	_, prod, _ := stats(2, 3, 4)
	return sum * 100 + prod
}

run_test(t, `multi_return_ignore_some_values`, `
package main

opt_level :: "none"

stats :: proc(a: int, b: int, c: int) -> (int, int, int) {
	return a + b + c, a * b * c, a - b - c
}

main :: proc() -> int {
	sum, _, _ := stats(2, 3, 4)
	_, prod, _ := stats(2, 3, 4)
	return sum * 100 + prod
}
`, main_())
}
@(test) multi_return_feeds_directly_into_call :: proc(t: ^testing.T) {



opt_level :: "none"

produce :: proc(seed: int) -> (int, int, int) {
	return seed, seed + 1, seed + 2
}

consume :: proc(a: int, b: int, c: int) -> int {
	return a * 100 + b * 10 + c
}

main_ :: proc() -> int {
	return consume(produce(4))
}

run_test(t, `multi_return_feeds_directly_into_call`, `
package main

opt_level :: "none"

produce :: proc(seed: int) -> (int, int, int) {
	return seed, seed + 1, seed + 2
}

consume :: proc(a: int, b: int, c: int) -> int {
	return a * 100 + b * 10 + c
}

main :: proc() -> int {
	return consume(produce(4))
}
`, main_())
}
@(test) multi_return_with_input_params :: proc(t: ^testing.T) {



opt_level :: "none"

with_args :: proc(a: int, b: int, c: int, d: int) -> (int, int, int) {
	return a + b, c + d, a + d
}

main_ :: proc() -> int {
	x, y, z := with_args(1, 2, 3, 4)
	return x * 100 + y * 10 + z
}

run_test(t, `multi_return_with_input_params`, `
package main

opt_level :: "none"

with_args :: proc(a: int, b: int, c: int, d: int) -> (int, int, int) {
	return a + b, c + d, a + d
}

main :: proc() -> int {
	x, y, z := with_args(1, 2, 3, 4)
	return x * 100 + y * 10 + z
}
`, main_())
}
@(test) multi_return_two_small_structs :: proc(t: ^testing.T) {



opt_level :: "none"

Small :: struct {
	a: i32,
	b: i32,
}

two_small :: proc(n: i32) -> (Small, Small) {
	return Small{n, n + 1}, Small{n + 2, n + 3}
}

main_ :: proc() -> int {
	p, q := two_small(10)
	return int(p.a) * 1000 + int(p.b) * 100 + int(q.a) * 10 + int(q.b)
}

run_test(t, `multi_return_two_small_structs`, `
package main

opt_level :: "none"

Small :: struct {
	a: i32,
	b: i32,
}

two_small :: proc(n: i32) -> (Small, Small) {
	return Small{n, n + 1}, Small{n + 2, n + 3}
}

main :: proc() -> int {
	p, q := two_small(10)
	return int(p.a) * 1000 + int(p.b) * 100 + int(q.a) * 10 + int(q.b)
}
`, main_())
}
@(test) multi_return_used_in_expression :: proc(t: ^testing.T) {



opt_level :: "none"

opaque :: proc(x: int) -> int {
	return x
}

minmax :: proc(a: int, b: int) -> (int, int) {
	if a < b do return a, b
	return b, a
}

main_ :: proc() -> int {
	lo, hi := minmax(opaque(9), opaque(4))
	span := (hi - lo) * 2 + lo
	return span
}

run_test(t, `multi_return_used_in_expression`, `
package main

opt_level :: "none"

opaque :: proc(x: int) -> int {
	return x
}

minmax :: proc(a: int, b: int) -> (int, int) {
	if a < b do return a, b
	return b, a
}

main :: proc() -> int {
	lo, hi := minmax(opaque(9), opaque(4))
	span := (hi - lo) * 2 + lo
	return span
}
`, main_())
}
@(test) multi_return_mixed_sizes_with_large_tail :: proc(t: ^testing.T) {



opt_level :: "none"

Big :: struct {
	a: int,
	b: int,
	c: int,
}

many :: proc(base: int, extra: int) -> (int, i32, Big) {
	return base + extra, i32(base), Big{base, base + 1, extra}
}

main_ :: proc() -> int {
	first, second, big := many(5, 100)
	return first + int(second) * 10 + big.a + big.b + big.c
}

run_test(t, `multi_return_mixed_sizes_with_large_tail`, `
package main

opt_level :: "none"

Big :: struct {
	a: int,
	b: int,
	c: int,
}

many :: proc(base: int, extra: int) -> (int, i32, Big) {
	return base + extra, i32(base), Big{base, base + 1, extra}
}

main :: proc() -> int {
	first, second, big := many(5, 100)
	return first + int(second) * 10 + big.a + big.b + big.c
}
`, main_())
}
@(test) multi_pointers :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	arr: [4]int = {1, 2, 3, 4}
	ptr := raw_data(&arr)
	slc := ptr[:2]
	ptr = raw_data(slc)
	return ptr[0] + ptr[1]
}

run_test(t, `multi_pointers`, `
package main

opt_level :: "none"

main :: proc() -> int {
	arr: [4]int = {1, 2, 3, 4}
	ptr := raw_data(&arr)
	slc := ptr[:2]
	ptr = raw_data(slc)
	return ptr[0] + ptr[1]
}
`, main_())
}
@(test) memopt_crash_on_indexing_digits :: proc(t: ^testing.T) {



opt_level :: "none"

f :: proc(buf: []u8, value: u64, base: int) -> int {
	digits := "0123456789abcdefghijklmnopqrstuvxyz"

	b := u64(base)
	tmp: [65]u8 = {}
	v := value
	n := 0
	for {
		if v == 0 do break
		d := v % b
		tmp[n] = digits[int(d)]
		v /= b
		n += 1
	}
	i := 0
	for {
		if i >= n do break
		buf[i] = tmp[n - 1 - i]
		i += 1
	}
	return n
}

main_ :: proc() -> int {
	buf: [65]u8 = {}
	n := f(buf[:], 255, 16)
	return int(buf[0]) + int(buf[1]) + n  // 'f'+'f'+2 = 102+102+2=206
}

run_test(t, `memopt_crash_on_indexing_digits`, `
package main

opt_level :: "none"

f :: proc(buf: []u8, value: u64, base: int) -> int {
	digits := "0123456789abcdefghijklmnopqrstuvxyz"

	b := u64(base)
	tmp: [65]u8 = {}
	v := value
	n := 0
	for {
		if v == 0 do break
		d := v % b
		tmp[n] = digits[int(d)]
		v /= b
		n += 1
	}
	i := 0
	for {
		if i >= n do break
		buf[i] = tmp[n - 1 - i]
		i += 1
	}
	return n
}

main :: proc() -> int {
	buf: [65]u8 = {}
	n := f(buf[:], 255, 16)
	return int(buf[0]) + int(buf[1]) + n  // 'f'+'f'+2 = 102+102+2=206
}
`, main_())
}
@(test) basic_float_arithmetic :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	return int(1.5 + 2.5 * 3.0)
}

run_test(t, `basic_float_arithmetic`, `
package main

opt_level :: "none"

main :: proc() -> int {
	return int(1.5 + 2.5 * 3.0)
}
`, main_())
}
@(test) float_force_spill_with_simple_addition :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	x: f64 = 1
	return int(
		((((x + x) + (x + x)) + ((x + x) + (x + x))) +
		(((x + x) + (x + x)) + ((x + x) + (x + x)))) +
		((((x + x) + (x + x)) + ((x + x) + (x + x))) +
		(((x + x) + (x + x)) + ((x + x) + (x + x)))),
	)
}

run_test(t, `float_force_spill_with_simple_addition`, `
package main

opt_level :: "none"

main :: proc() -> int {
	x: f64 = 1
	return int(
		((((x + x) + (x + x)) + ((x + x) + (x + x))) +
		(((x + x) + (x + x)) + ((x + x) + (x + x)))) +
		((((x + x) + (x + x)) + ((x + x) + (x + x))) +
		(((x + x) + (x + x)) + ((x + x) + (x + x)))),
	)
}
`, main_())
}
@(test) all_f32_operators :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	r: f32 = 0

	a: f32 = 20
	b: f32 = 6
	n: f32 = 0 - 7

	r += a + b
	r += a - b
	r += a * b
	r += a / b
	r += n / b
	r += n * b
	r += -a
	r += -n

	if a > b do r += 1
	if b < a do r += 2
	if a >= b do r += 4
	if a <= b do r += 8
	if a == a do r += 16
	if a != b do r += 32
	if n < b do r += 64
	if n <= n do r += 128

	return int(r)
}

run_test(t, `all_f32_operators`, `
package main

opt_level :: "none"

main :: proc() -> int {
	r: f32 = 0

	a: f32 = 20
	b: f32 = 6
	n: f32 = 0 - 7

	r += a + b
	r += a - b
	r += a * b
	r += a / b
	r += n / b
	r += n * b
	r += -a
	r += -n

	if a > b do r += 1
	if b < a do r += 2
	if a >= b do r += 4
	if a <= b do r += 8
	if a == a do r += 16
	if a != b do r += 32
	if n < b do r += 64
	if n <= n do r += 128

	return int(r)
}
`, main_())
}
@(test) all_f64_operators :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	r: f64 = 0

	a: f64 = 20
	b: f64 = 6
	n: f64 = 0 - 7

	r += a + b
	r += a - b
	r += a * b
	r += a / b
	r += n / b
	r += n * b
	r += -a
	r += -n

	if a > b do r += 1
	if b < a do r += 2
	if a >= b do r += 4
	if a <= b do r += 8
	if a == a do r += 16
	if a != b do r += 32
	if n < b do r += 64
	if n <= n do r += 128

	return int(r)
}

run_test(t, `all_f64_operators`, `
package main

opt_level :: "none"

main :: proc() -> int {
	r: f64 = 0

	a: f64 = 20
	b: f64 = 6
	n: f64 = 0 - 7

	r += a + b
	r += a - b
	r += a * b
	r += a / b
	r += n / b
	r += n * b
	r += -a
	r += -n

	if a > b do r += 1
	if b < a do r += 2
	if a >= b do r += 4
	if a <= b do r += 8
	if a == a do r += 16
	if a != b do r += 32
	if n < b do r += 64
	if n <= n do r += 128

	return int(r)
}
`, main_())
}
@(test) float_ops_with_constants :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a := opaque(12)

	r: f32 = 0

	r += a * 2.0
	r += a + 3.0
	r += a - 1.5
	r += a / 4.0

	return int(r)
}

opaque :: proc(i: f32) -> f32 {
	return i
}

run_test(t, `float_ops_with_constants`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a := opaque(12)

	r: f32 = 0

	r += a * 2.0
	r += a + 3.0
	r += a - 1.5
	r += a / 4.0

	return int(r)
}

opaque :: proc(i: f32) -> f32 {
	return i
}
`, main_())
}
@(test) float_ops_through_pointers :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	a: f32 = 12
	pa := &a
	pa^ = pa^ * 2.0

	b: f64 = 10
	c: f64 = 6

	add_into(&b, 5.0)
	mul_into(&c, 3.0)

	return int(a + f32(b) + f32(c))
}

add_into :: proc(ptr: ^f64, v: f64) -> f64 {
	ptr^ = ptr^ + v
	return ptr^
}

mul_into :: proc(ptr: ^f64, v: f64) -> f64 {
	ptr^ = ptr^ * v
	return ptr^
}

run_test(t, `float_ops_through_pointers`, `
package main

opt_level :: "none"

main :: proc() -> int {
	a: f32 = 12
	pa := &a
	pa^ = pa^ * 2.0

	b: f64 = 10
	c: f64 = 6

	add_into(&b, 5.0)
	mul_into(&c, 3.0)

	return int(a + f32(b) + f32(c))
}

add_into :: proc(ptr: ^f64, v: f64) -> f64 {
	ptr^ = ptr^ + v
	return ptr^
}

mul_into :: proc(ptr: ^f64, v: f64) -> f64 {
	ptr^ = ptr^ * v
	return ptr^
}
`, main_())
}
@(test) float_ops_sized_through_pointers :: proc(t: ^testing.T) {



opt_level :: "none"

add32 :: proc(ptr: ^f32, v: f32) -> f32 {
	ptr^ = ptr^ + v
	return ptr^
}

sub32 :: proc(ptr: ^f32, v: f32) -> f32 {
	ptr^ = ptr^ - v
	return ptr^
}

mul32 :: proc(ptr: ^f32, v: f32) -> f32 {
	ptr^ = ptr^ * v
	return ptr^
}

div32 :: proc(ptr: ^f32, v: f32) -> f32 {
	ptr^ = ptr^ / v
	return ptr^
}

add64 :: proc(ptr: ^f64, v: f64) -> f64 {
	ptr^ = ptr^ + v
	return ptr^
}

sub64 :: proc(ptr: ^f64, v: f64) -> f64 {
	ptr^ = ptr^ - v
	return ptr^
}

mul64 :: proc(ptr: ^f64, v: f64) -> f64 {
	ptr^ = ptr^ * v
	return ptr^
}

div64 :: proc(ptr: ^f64, v: f64) -> f64 {
	ptr^ = ptr^ / v
	return ptr^
}

main_ :: proc() -> int {
	a: f32 = 8
	add32(&a, 4)
	sub32(&a, 2)
	mul32(&a, 3)
	div32(&a, 5)

	b: f64 = 100
	add64(&b, 20)
	sub64(&b, 40)
	mul64(&b, 2)
	div64(&b, 4)

	return int(a + f32(b))
}

run_test(t, `float_ops_sized_through_pointers`, `
package main

opt_level :: "none"

add32 :: proc(ptr: ^f32, v: f32) -> f32 {
	ptr^ = ptr^ + v
	return ptr^
}

sub32 :: proc(ptr: ^f32, v: f32) -> f32 {
	ptr^ = ptr^ - v
	return ptr^
}

mul32 :: proc(ptr: ^f32, v: f32) -> f32 {
	ptr^ = ptr^ * v
	return ptr^
}

div32 :: proc(ptr: ^f32, v: f32) -> f32 {
	ptr^ = ptr^ / v
	return ptr^
}

add64 :: proc(ptr: ^f64, v: f64) -> f64 {
	ptr^ = ptr^ + v
	return ptr^
}

sub64 :: proc(ptr: ^f64, v: f64) -> f64 {
	ptr^ = ptr^ - v
	return ptr^
}

mul64 :: proc(ptr: ^f64, v: f64) -> f64 {
	ptr^ = ptr^ * v
	return ptr^
}

div64 :: proc(ptr: ^f64, v: f64) -> f64 {
	ptr^ = ptr^ / v
	return ptr^
}

main :: proc() -> int {
	a: f32 = 8
	add32(&a, 4)
	sub32(&a, 2)
	mul32(&a, 3)
	div32(&a, 5)

	b: f64 = 100
	add64(&b, 20)
	sub64(&b, 40)
	mul64(&b, 2)
	div64(&b, 4)

	return int(a + f32(b))
}
`, main_())
}
@(test) float_unary_neg :: proc(t: ^testing.T) {



opt_level :: "none"

neg32_reg :: proc(x: f32) -> f32 {
	return -x
}

neg64_reg :: proc(x: f64) -> f64 {
	return -x
}

neg32 :: proc(x: ^f32) -> f32 {
	x^ = -x^
	return x^
}

neg64 :: proc(x: ^f64) -> f64 {
	x^ = -x^
	return x^
}

main_ :: proc() -> int {
	a: f32 = 5.5
	b: f64 = 10.25

	r: f64 = 0

	r += f64(neg32_reg(7.5))
	r += neg64_reg(3.25)
	r += f64(neg32(&a))
	r += neg64(&b)
	r += f64(a)
	r += b

	return int(r)
}

run_test(t, `float_unary_neg`, `
package main

opt_level :: "none"

neg32_reg :: proc(x: f32) -> f32 {
	return -x
}

neg64_reg :: proc(x: f64) -> f64 {
	return -x
}

neg32 :: proc(x: ^f32) -> f32 {
	x^ = -x^
	return x^
}

neg64 :: proc(x: ^f64) -> f64 {
	x^ = -x^
	return x^
}

main :: proc() -> int {
	a: f32 = 5.5
	b: f64 = 10.25

	r: f64 = 0

	r += f64(neg32_reg(7.5))
	r += neg64_reg(3.25)
	r += f64(neg32(&a))
	r += neg64(&b)
	r += f64(a)
	r += b

	return int(r)
}
`, main_())
}
@(test) float_comparison_peepholes :: proc(t: ^testing.T) {



opt_level :: "none"

opaque32 :: proc(x: f32) -> f32 {
	return x
}

test_f32 :: proc(a: f32, b: f32) -> int {
	if a == b do return 1
	if a != b do return 2

	if a < b do return 3
	if a >= b do return 4

	if a > b do return 5
	if a <= b do return 6

	return 0
}

test_f64 :: proc(a: f64, b: f64) -> int {
	if a == b do return 10
	if a != b do return 20

	if a < b do return 30
	if a >= b do return 40

	if a > b do return 50
	if a <= b do return 60

	return 0
}

test_mixed_patterns :: proc(x: f32) -> int {
	a := opaque32(x)
	b := opaque32(x + 1)

	if a < b {
		if a <= b {
			if a != b {
				return 100
			}
		}
	}

	if a > b {
		if a >= b {
			if a == b {
				return 200
			}
		}
	}

	return 0
}

main_ :: proc() -> int {
	r := 0

	r += test_f32(10, 20)
	r += test_f32(20, 20)
	r += test_f32(30, 10)

	r += test_f64(10, 20)
	r += test_f64(20, 20)
	r += test_f64(30, 10)

	r += test_mixed_patterns(42)

	return r
}

run_test(t, `float_comparison_peepholes`, `
package main

opt_level :: "none"

opaque32 :: proc(x: f32) -> f32 {
	return x
}

test_f32 :: proc(a: f32, b: f32) -> int {
	if a == b do return 1
	if a != b do return 2

	if a < b do return 3
	if a >= b do return 4

	if a > b do return 5
	if a <= b do return 6

	return 0
}

test_f64 :: proc(a: f64, b: f64) -> int {
	if a == b do return 10
	if a != b do return 20

	if a < b do return 30
	if a >= b do return 40

	if a > b do return 50
	if a <= b do return 60

	return 0
}

test_mixed_patterns :: proc(x: f32) -> int {
	a := opaque32(x)
	b := opaque32(x + 1)

	if a < b {
		if a <= b {
			if a != b {
				return 100
			}
		}
	}

	if a > b {
		if a >= b {
			if a == b {
				return 200
			}
		}
	}

	return 0
}

main :: proc() -> int {
	r := 0

	r += test_f32(10, 20)
	r += test_f32(20, 20)
	r += test_f32(30, 10)

	r += test_f64(10, 20)
	r += test_f64(20, 20)
	r += test_f64(30, 10)

	r += test_mixed_patterns(42)

	return r
}
`, main_())
}
@(test) float_comparison_with_load :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	v: f32 = 1
	c: f32 = 0 - 1
	return cmps(0 - 1, &v) + cmps(1, &v) +
		cmps(0 - 1, &c) + cmps(1, &c) +
		imm_cmps(&v) + imm_cmps(&c)
}

imm_cmps :: proc(b: ^f32) -> int {
	r := 0

	if 0 == b^ do r += 1
	if 0 != b^ do r += 2
	if 0 >= b^ do r += 4
	if 0 <= b^ do r += 8
	if 0 > b^ do r += 16
	if 0 < b^ do r += 32

	return r
}

cmps :: proc(a: f32, b: ^f32) -> int {
	r := 0

	if a == b^ do r += 1
	if a != b^ do r += 2
	if a >= b^ do r += 4
	if a <= b^ do r += 8
	if a > b^ do r += 16
	if a < b^ do r += 32

	return r
}

run_test(t, `float_comparison_with_load`, `
package main

opt_level :: "none"

main :: proc() -> int {
	v: f32 = 1
	c: f32 = 0 - 1
	return cmps(0 - 1, &v) + cmps(1, &v) +
		cmps(0 - 1, &c) + cmps(1, &c) +
		imm_cmps(&v) + imm_cmps(&c)
}

imm_cmps :: proc(b: ^f32) -> int {
	r := 0

	if 0 == b^ do r += 1
	if 0 != b^ do r += 2
	if 0 >= b^ do r += 4
	if 0 <= b^ do r += 8
	if 0 > b^ do r += 16
	if 0 < b^ do r += 32

	return r
}

cmps :: proc(a: f32, b: ^f32) -> int {
	r := 0

	if a == b^ do r += 1
	if a != b^ do r += 2
	if a >= b^ do r += 4
	if a <= b^ do r += 8
	if a > b^ do r += 16
	if a < b^ do r += 32

	return r
}
`, main_())
}
@(test) float_conversions :: proc(t: ^testing.T) {



opt_level :: "none"

opaque :: proc(x: int) -> int {
	return x
}

main_ :: proc() -> int {
	r := 0

	{
		a: f32 = 3.5
		b: f64 = f64(a)
		c: f32 = f32(b + 2.5)
		r += int(c)
	}

	{
		i8v: i8 = i8(opaque(0 - 100))
		i16v: i16 = i16(opaque(0 - 3000))
		i32v: i32 = i32(opaque(0 - 70000))
		i64v: i64 = i64(opaque(0 - 5000000))

		r += int(f32(i8v))
		r += int(f64(i8v))
		r += int(f32(i16v))
		r += int(f64(i16v))
		r += int(f32(i32v))
		r += int(f64(i32v))
		r += int(f32(i64v))
		r += int(f64(i64v))
	}

	{
		u8v: u8 = u8(opaque(200))
		u16v: u16 = u16(opaque(60000))
		u32v: u32 = u32(opaque(4000000))
		u64v: u64 = u64(opaque(7000000))

		r += int(f32(u8v))
		r += int(f64(u8v))
		r += int(f32(u16v))
		r += int(f64(u16v))
		r += int(f32(u32v))
		r += int(f64(u32v))
		r += int(f32(u64v))
		r += int(f64(u64v))
	}

	{
		a: f32 = 7.9
		b: f64 = 0 - 12.7
		r += int(i32(a))
		r += int(i64(a))
		r += int(i32(b))
		r += int(i64(b))
	}

	{
		a: f64 = 250.6
		b: f32 = 65000.0
		r += int(u8(a))
		r += int(u16(b))
		r += int(u32(a))
		r += int(u64(a))
	}

	return r
}

run_test(t, `float_conversions`, `
package main

opt_level :: "none"

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	r := 0

	{
		a: f32 = 3.5
		b: f64 = f64(a)
		c: f32 = f32(b + 2.5)
		r += int(c)
	}

	{
		i8v: i8 = i8(opaque(0 - 100))
		i16v: i16 = i16(opaque(0 - 3000))
		i32v: i32 = i32(opaque(0 - 70000))
		i64v: i64 = i64(opaque(0 - 5000000))

		r += int(f32(i8v))
		r += int(f64(i8v))
		r += int(f32(i16v))
		r += int(f64(i16v))
		r += int(f32(i32v))
		r += int(f64(i32v))
		r += int(f32(i64v))
		r += int(f64(i64v))
	}

	{
		u8v: u8 = u8(opaque(200))
		u16v: u16 = u16(opaque(60000))
		u32v: u32 = u32(opaque(4000000))
		u64v: u64 = u64(opaque(7000000))

		r += int(f32(u8v))
		r += int(f64(u8v))
		r += int(f32(u16v))
		r += int(f64(u16v))
		r += int(f32(u32v))
		r += int(f64(u32v))
		r += int(f32(u64v))
		r += int(f64(u64v))
	}

	{
		a: f32 = 7.9
		b: f64 = 0 - 12.7
		r += int(i32(a))
		r += int(i64(a))
		r += int(i32(b))
		r += int(i64(b))
	}

	{
		a: f64 = 250.6
		b: f32 = 65000.0
		r += int(u8(a))
		r += int(u16(b))
		r += int(u32(a))
		r += int(u64(a))
	}

	return r
}
`, main_())
}
@(test) frontend_emits_Conv_float_to_int :: proc(t: ^testing.T) {



opt_level :: "none"

convert :: proc(x: f64) -> i64 {
	return i64(x)
}

main_ :: proc() -> int {
	return int(convert(0 - 42.75))
}

run_test(t, `frontend_emits_Conv_float_to_int`, `
package main

opt_level :: "none"

convert :: proc(x: f64) -> i64 {
	return i64(x)
}

main :: proc() -> int {
	return int(convert(0 - 42.75))
}
`, main_())
}
@(test) frontend_emits_U_Conv_float_to_int :: proc(t: ^testing.T) {



opt_level :: "none"

to_u32 :: proc(x: f64) -> u32 {
	return u32(x)
}

to_u64 :: proc(x: f64) -> u64 {
	return u64(x)
}

to_u64_f32 :: proc(x: f32) -> u64 {
	return u64(x)
}

main_ :: proc() -> int {
	a := to_u32(4.0e9) / 1_000_000_000
	b := to_u64(1.5e19) / 1_000_000_000_000_000_000
	c := to_u64_f32(1.5e19) / 1_000_000_000_000_000_000
	return int(a) + int(b) * 10 + int(c) * 100
}

run_test(t, `frontend_emits_U_Conv_float_to_int`, `
package main

opt_level :: "none"

to_u32 :: proc(x: f64) -> u32 {
	return u32(x)
}

to_u64 :: proc(x: f64) -> u64 {
	return u64(x)
}

to_u64_f32 :: proc(x: f32) -> u64 {
	return u64(x)
}

main :: proc() -> int {
	a := to_u32(4.0e9) / 1_000_000_000
	b := to_u64(1.5e19) / 1_000_000_000_000_000_000
	c := to_u64_f32(1.5e19) / 1_000_000_000_000_000_000
	return int(a) + int(b) * 10 + int(c) * 100
}
`, main_())
}
@(test) frontend_emits_Conv_int_to_float :: proc(t: ^testing.T) {



opt_level :: "none"

convert :: proc(x: i64) -> f64 {
	return f64(x)
}

main_ :: proc() -> int {
	if convert(0 - 5_000_000_000) == 0 - 5.0e9 do return 1
	return 0
}

run_test(t, `frontend_emits_Conv_int_to_float`, `
package main

opt_level :: "none"

convert :: proc(x: i64) -> f64 {
	return f64(x)
}

main :: proc() -> int {
	if convert(0 - 5_000_000_000) == 0 - 5.0e9 do return 1
	return 0
}
`, main_())
}
@(test) enum_int_to_float_preserves_signed_conversion :: proc(t: ^testing.T) {



opt_level :: "none"

Kind :: enum i64 {
	Negative = -1,
}

to_f64 :: proc(x: Kind) -> f64 {
	return f64(x)
}

to_f32 :: proc(x: Kind) -> f32 {
	return f32(x)
}

main_ :: proc() -> int {
	if to_f64(.Negative) != f64(-1) do return 1
	if to_f32(.Negative) != f32(-1) do return 2
	return 0
}

run_test(t, `enum_int_to_float_preserves_signed_conversion`, `
package main

opt_level :: "none"

Kind :: enum i64 {
	Negative = -1,
}

to_f64 :: proc(x: Kind) -> f64 {
	return f64(x)
}

to_f32 :: proc(x: Kind) -> f32 {
	return f32(x)
}

main :: proc() -> int {
	if to_f64(.Negative) != f64(-1) do return 1
	if to_f32(.Negative) != f32(-1) do return 2
	return 0
}
`, main_())
}
@(test) frontend_emits_U_Conv_int_to_float :: proc(t: ^testing.T) {



opt_level :: "none"

convert :: proc(x: u64) -> f64 {
	return f64(x)
}

convert_f32 :: proc(x: u64) -> f32 {
	return f32(x)
}

main_ :: proc() -> int {
	x := u64(18_446_744_073_709_551_615)
	if convert(u64(9_223_372_036_854_776_833)) !=
	   9_223_372_036_854_777_856.0 {
		return 0
	}
	if convert_f32(u64(9_223_372_586_609_164_289)) !=
	   9_223_373_136_366_403_584.0 {
		return 0
	}
	return int(convert(x) / 1.0e18) + int(convert_f32(x) / 1.0e18) * 10
}

run_test(t, `frontend_emits_U_Conv_int_to_float`, `
package main

opt_level :: "none"

convert :: proc(x: u64) -> f64 {
	return f64(x)
}

convert_f32 :: proc(x: u64) -> f32 {
	return f32(x)
}

main :: proc() -> int {
	x := u64(18_446_744_073_709_551_615)
	if convert(u64(9_223_372_036_854_776_833)) !=
	   9_223_372_036_854_777_856.0 {
		return 0
	}
	if convert_f32(u64(9_223_372_586_609_164_289)) !=
	   9_223_373_136_366_403_584.0 {
		return 0
	}
	return int(convert(x) / 1.0e18) + int(convert_f32(x) / 1.0e18) * 10
}
`, main_())
}
@(test) frontend_emits_Conv_f32_to_f64 :: proc(t: ^testing.T) {



opt_level :: "none"

convert :: proc(x: f32) -> f64 {
	return f64(x)
}

main_ :: proc() -> int {
	if convert(1.5) == 1.5 do return 1
	return 0
}

run_test(t, `frontend_emits_Conv_f32_to_f64`, `
package main

opt_level :: "none"

convert :: proc(x: f32) -> f64 {
	return f64(x)
}

main :: proc() -> int {
	if convert(1.5) == 1.5 do return 1
	return 0
}
`, main_())
}
@(test) frontend_emits_Conv_f64_to_f32 :: proc(t: ^testing.T) {



opt_level :: "none"

convert :: proc(x: f64) -> f32 {
	return f32(x)
}

main_ :: proc() -> int {
	if convert(16_777_217.0) == 16_777_216.0 do return 1
	return 0
}

run_test(t, `frontend_emits_Conv_f64_to_f32`, `
package main

opt_level :: "none"

convert :: proc(x: f64) -> f32 {
	return f32(x)
}

main :: proc() -> int {
	if convert(16_777_217.0) == 16_777_216.0 do return 1
	return 0
}
`, main_())
}
@(test) float_loads_and_stores_of_different_sizes :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	{
		vl: f32 = 0
		ptr := &vl
		ptr^ = 1.5
		if ptr^ != 1.5 do return 1
	}

	{
		vl: f64 = 0
		ptr := &vl
		ptr^ = 2.25
		if ptr^ != 2.25 do return 2
	}

	{
		vl: f32 = 0
		ptr := &vl
		ptr^ = 0 - 3.5
		if ptr^ != 0 - 3.5 do return 3
	}

	{
		vl: f64 = 0
		ptr := &vl
		ptr^ = 0 - 4.75
		if ptr^ != 0 - 4.75 do return 4
	}

	return 0
}

run_test(t, `float_loads_and_stores_of_different_sizes`, `
package main

opt_level :: "none"

main :: proc() -> int {
	{
		vl: f32 = 0
		ptr := &vl
		ptr^ = 1.5
		if ptr^ != 1.5 do return 1
	}

	{
		vl: f64 = 0
		ptr := &vl
		ptr^ = 2.25
		if ptr^ != 2.25 do return 2
	}

	{
		vl: f32 = 0
		ptr := &vl
		ptr^ = 0 - 3.5
		if ptr^ != 0 - 3.5 do return 3
	}

	{
		vl: f64 = 0
		ptr := &vl
		ptr^ = 0 - 4.75
		if ptr^ != 0 - 4.75 do return 4
	}

	return 0
}
`, main_())
}
@(test) float_variables_that_create_register_pressure :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	x: f64 = 0

	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16

	b0 := (a0  + a15) * 0.5 + a1
	b1 := (a1  + a14) * 0.5 + a2
	b2 := (a2  + a13) * 0.5 + a3
	b3 := (a3  + a12) * 0.5 + a4
	b4 := (a4  + a11) * 0.5 + a5
	b5 := (a5  + a10) * 0.5 + a6
	b6 := (a6  + a9 ) * 0.5 + a7
	b7 := (a7  + a8 ) * 0.5 + a0

	c0 := (b0 + b4) * 0.5 + b1
	c1 := (b1 + b5) * 0.5 + b2
	c2 := (b2 + b6) * 0.5 + b3
	c3 := (b3 + b7) * 0.5 + b0

	d0 := (c0 + c2) * 0.5 + c1
	d1 := (c1 + c3) * 0.5 + c2

	e0 := (d0 + d1) * 0.5 + c3

	return int(e0 +
		a0 + a1 + a2 + a3 +
		a4 + a5 + a6 + a7 +
		a8 + a9 + a10 + a11 +
		a12 + a13 + a14 + a15)
}

run_test(t, `float_variables_that_create_register_pressure`, `
package main

opt_level :: "none"

main :: proc() -> int {
	x: f64 = 0

	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16

	b0 := (a0  + a15) * 0.5 + a1
	b1 := (a1  + a14) * 0.5 + a2
	b2 := (a2  + a13) * 0.5 + a3
	b3 := (a3  + a12) * 0.5 + a4
	b4 := (a4  + a11) * 0.5 + a5
	b5 := (a5  + a10) * 0.5 + a6
	b6 := (a6  + a9 ) * 0.5 + a7
	b7 := (a7  + a8 ) * 0.5 + a0

	c0 := (b0 + b4) * 0.5 + b1
	c1 := (b1 + b5) * 0.5 + b2
	c2 := (b2 + b6) * 0.5 + b3
	c3 := (b3 + b7) * 0.5 + b0

	d0 := (c0 + c2) * 0.5 + c1
	d1 := (c1 + c3) * 0.5 + c2

	e0 := (d0 + d1) * 0.5 + c3

	return int(e0 +
		a0 + a1 + a2 + a3 +
		a4 + a5 + a6 + a7 +
		a8 + a9 + a10 + a11 +
		a12 + a13 + a14 + a15)
}
`, main_())
}
@(test) float_variables_that_create_even_more_register_pressure :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	x: f64 = 0
	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16
	a16 := x + 17
	a17 := x + 18
	a18 := x + 19
	a19 := x + 20

	b0 := (a0 + a10 + a19) * 0.5
	b1 := (a1 + a11 + a18) * 0.5
	b2 := (a2 + a12 + a17) * 0.5
	b3 := (a3 + a13 + a16) * 0.5
	b4 := (a4 + a14 + a15) * 0.5
	b5 := (a5 + a15 + a14) * 0.5
	b6 := (a6 + a16 + a13) * 0.5
	b7 := (a7 + a17 + a12) * 0.5
	b8 := (a8 + a18 + a11) * 0.5
	b9 := (a9 + a19 + a10) * 0.5

	c0 := (b0 + b5 + a0 + a19) * 0.5
	c1 := (b1 + b6 + a1 + a18) * 0.5
	c2 := (b2 + b7 + a2 + a17) * 0.5
	c3 := (b3 + b8 + a3 + a16) * 0.5
	c4 := (b4 + b9 + a4 + a15) * 0.5

	return int(
		a0+a1+a2+a3+a4+a5+a6+a7+a8+a9+
		a10+a11+a12+a13+a14+a15+a16+a17+a18+a19+
		b0+b1+b2+b3+b4+b5+b6+b7+b8+b9+
		c0+c1+c2+c3+c4\
	)
}

run_test(t, `float_variables_that_create_even_more_register_pressure`, `
package main

opt_level :: "none"

main :: proc() -> int {
	x: f64 = 0
	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16
	a16 := x + 17
	a17 := x + 18
	a18 := x + 19
	a19 := x + 20

	b0 := (a0 + a10 + a19) * 0.5
	b1 := (a1 + a11 + a18) * 0.5
	b2 := (a2 + a12 + a17) * 0.5
	b3 := (a3 + a13 + a16) * 0.5
	b4 := (a4 + a14 + a15) * 0.5
	b5 := (a5 + a15 + a14) * 0.5
	b6 := (a6 + a16 + a13) * 0.5
	b7 := (a7 + a17 + a12) * 0.5
	b8 := (a8 + a18 + a11) * 0.5
	b9 := (a9 + a19 + a10) * 0.5

	c0 := (b0 + b5 + a0 + a19) * 0.5
	c1 := (b1 + b6 + a1 + a18) * 0.5
	c2 := (b2 + b7 + a2 + a17) * 0.5
	c3 := (b3 + b8 + a3 + a16) * 0.5
	c4 := (b4 + b9 + a4 + a15) * 0.5

	return int(
		a0+a1+a2+a3+a4+a5+a6+a7+a8+a9+
		a10+a11+a12+a13+a14+a15+a16+a17+a18+a19+
		b0+b1+b2+b3+b4+b5+b6+b7+b8+b9+
		c0+c1+c2+c3+c4\
	)
}
`, main_())
}
@(test) float_if_statement_with_register_pressure :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	x: f64 = 0
	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16

	b0 := (a0 + a8 ) * 0.5 + a15
	b1 := (a1 + a9 ) * 0.5 + a14
	b2 := (a2 + a10) * 0.5 + a13
	b3 := (a3 + a11) * 0.5 + a12
	b4 := (a4 + a12) * 0.5 + a11
	b5 := (a5 + a13) * 0.5 + a10
	b6 := (a6 + a14) * 0.5 + a9
	b7 := (a7 + a15) * 0.5 + a8

	c0 := b0 + b4
	c1 := b1 + b5
	c2 := b2 + b6
	c3 := b3 + b7

	d0 := c0
	d1 := c1
	d2 := c2
	d3 := c3

	if x == x {
		d0 = (d0 + a0) * 0.5 + a15
		d1 = (d1 + a1) * 0.5 + a14
		d2 = (d2 + a2) * 0.5 + a13
		d3 = (d3 + a3) * 0.5 + a12
	}

	e0 := (d0 + d1) * 0.5 + b0 + b1
	e1 := (d2 + d3) * 0.5 + b2 + b3
	e2 := (d0 + d2) * 0.5 + b4 + b5
	e3 := (d1 + d3) * 0.5 + b6 + b7

	f0 := e0
	f1 := e1
	f2 := e2
	f3 := e3

	if a0 == a0 {
		f0 = (f0 + a4) * 0.5 + a11
		f1 = (f1 + a5) * 0.5 + a10
		f2 = (f2 + a6) * 0.5 + a9
		f3 = (f3 + a7) * 0.5 + a8
	}

	return int(a0+a1+a2+a3+a4+a5+a6+a7+
		a8+a9+a10+a11+a12+a13+a14+a15+
		b0+b1+b2+b3+b4+b5+b6+b7+
		c0+c1+c2+c3+
		d0+d1+d2+d3+
		e0+e1+e2+e3+
		f0+f1+f2+f3)
}

run_test(t, `float_if_statement_with_register_pressure`, `
package main

opt_level :: "none"

main :: proc() -> int {
	x: f64 = 0
	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16

	b0 := (a0 + a8 ) * 0.5 + a15
	b1 := (a1 + a9 ) * 0.5 + a14
	b2 := (a2 + a10) * 0.5 + a13
	b3 := (a3 + a11) * 0.5 + a12
	b4 := (a4 + a12) * 0.5 + a11
	b5 := (a5 + a13) * 0.5 + a10
	b6 := (a6 + a14) * 0.5 + a9
	b7 := (a7 + a15) * 0.5 + a8

	c0 := b0 + b4
	c1 := b1 + b5
	c2 := b2 + b6
	c3 := b3 + b7

	d0 := c0
	d1 := c1
	d2 := c2
	d3 := c3

	if x == x {
		d0 = (d0 + a0) * 0.5 + a15
		d1 = (d1 + a1) * 0.5 + a14
		d2 = (d2 + a2) * 0.5 + a13
		d3 = (d3 + a3) * 0.5 + a12
	}

	e0 := (d0 + d1) * 0.5 + b0 + b1
	e1 := (d2 + d3) * 0.5 + b2 + b3
	e2 := (d0 + d2) * 0.5 + b4 + b5
	e3 := (d1 + d3) * 0.5 + b6 + b7

	f0 := e0
	f1 := e1
	f2 := e2
	f3 := e3

	if a0 == a0 {
		f0 = (f0 + a4) * 0.5 + a11
		f1 = (f1 + a5) * 0.5 + a10
		f2 = (f2 + a6) * 0.5 + a9
		f3 = (f3 + a7) * 0.5 + a8
	}

	return int(a0+a1+a2+a3+a4+a5+a6+a7+
		a8+a9+a10+a11+a12+a13+a14+a15+
		b0+b1+b2+b3+b4+b5+b6+b7+
		c0+c1+c2+c3+
		d0+d1+d2+d3+
		e0+e1+e2+e3+
		f0+f1+f2+f3)
}
`, main_())
}
@(test) float_regalloc_pressure_across_calls :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	x: f64 = 0

	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16

	call(a15)

	b0 := (a0  + a15) * 0.5 + a1
	b1 := (a1  + a14) * 0.5 + a2
	b2 := (a2  + a13) * 0.5 + a3
	b3 := (a3  + a12) * 0.5 + a4
	b4 := (a4  + a11) * 0.5 + a5
	b5 := (a5  + a10) * 0.5 + a6
	b6 := (a6  + a9 ) * 0.5 + a7
	b7 := (a7  + a8 ) * 0.5 + a0

	call(b7)

	c0 := (b0 + b4) * 0.5 + b1
	c1 := (b1 + b5) * 0.5 + b2
	c2 := (b2 + b6) * 0.5 + b3
	c3 := (b3 + b7) * 0.5 + b0

	call(c3)

	d0 := (c0 + c2) * 0.5 + c1
	d1 := (c1 + c3) * 0.5 + c2

	call(d1)

	e0 := (d0 + d1) * 0.5 + c3

	call(e0)

	return int(e0 +
		a0 + a1 + a2 + a3 +
		a4 + a5 + a6 + a7 +
		a8 + a9 + a10 + a11 +
		a12 + a13 + a14 + a15)
}

call :: proc(vl: f64) -> f64 {
	return vl
}

run_test(t, `float_regalloc_pressure_across_calls`, `
package main

opt_level :: "none"

main :: proc() -> int {
	x: f64 = 0

	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16

	call(a15)

	b0 := (a0  + a15) * 0.5 + a1
	b1 := (a1  + a14) * 0.5 + a2
	b2 := (a2  + a13) * 0.5 + a3
	b3 := (a3  + a12) * 0.5 + a4
	b4 := (a4  + a11) * 0.5 + a5
	b5 := (a5  + a10) * 0.5 + a6
	b6 := (a6  + a9 ) * 0.5 + a7
	b7 := (a7  + a8 ) * 0.5 + a0

	call(b7)

	c0 := (b0 + b4) * 0.5 + b1
	c1 := (b1 + b5) * 0.5 + b2
	c2 := (b2 + b6) * 0.5 + b3
	c3 := (b3 + b7) * 0.5 + b0

	call(c3)

	d0 := (c0 + c2) * 0.5 + c1
	d1 := (c1 + c3) * 0.5 + c2

	call(d1)

	e0 := (d0 + d1) * 0.5 + c3

	call(e0)

	return int(e0 +
		a0 + a1 + a2 + a3 +
		a4 + a5 + a6 + a7 +
		a8 + a9 + a10 + a11 +
		a12 + a13 + a14 + a15)
}

call :: proc(vl: f64) -> f64 {
	return vl
}
`, main_())
}
@(test) float_args_passed_on_stack :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	vl: f64 = 0
	vl += load_of_args(1, 2, 3, 4, 5, 6, 7, 8, 9, 10)
	vl += mixed(1, 2.0, 3, 4.0, 5, 6.0, 7, 8.0, 9, 10.0)
	return int(vl)
}

load_of_args :: proc(
	a: f64,
	b: f64,
	c: f64,
	d: f64,
	e: f64,
	f: f64,
	g: f64,
	h: f64,
	i: f64,
	j: f64,
) -> f64 {
	return a + b + c + d + e + f + g + h + i + j
}

mixed :: proc(
	a: int,
	b: f64,
	c: int,
	d: f64,
	e: int,
	f: f64,
	g: int,
	h: f64,
	i: int,
	j: f64,
) -> f64 {
	return f64(a) + b + f64(c) + d + f64(e) + f + f64(g) + h + f64(i) + j
}

run_test(t, `float_args_passed_on_stack`, `
package main

opt_level :: "none"

main :: proc() -> int {
	vl: f64 = 0
	vl += load_of_args(1, 2, 3, 4, 5, 6, 7, 8, 9, 10)
	vl += mixed(1, 2.0, 3, 4.0, 5, 6.0, 7, 8.0, 9, 10.0)
	return int(vl)
}

load_of_args :: proc(
	a: f64,
	b: f64,
	c: f64,
	d: f64,
	e: f64,
	f: f64,
	g: f64,
	h: f64,
	i: f64,
	j: f64,
) -> f64 {
	return a + b + c + d + e + f + g + h + i + j
}

mixed :: proc(
	a: int,
	b: f64,
	c: int,
	d: f64,
	e: int,
	f: f64,
	g: int,
	h: f64,
	i: int,
	j: f64,
) -> f64 {
	return f64(a) + b + f64(c) + d + f64(e) + f + f64(g) + h + f64(i) + j
}
`, main_())
}
@(test) float_subword_conversions_round_trip :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	r := 0

	{
		a: f32 = 100.5
		b := f64(a)
		c := f32(b)
		r += int(c)
	}

	{
		a: f64 = 0 - 250.75
		b := f32(a)
		c := f64(b)
		r += int(c)
	}

	{
		i := opaque(0 - 42)
		fa := f32(i)
		fb := f64(i)
		r += int(fa) + int(fb)
	}

	{
		f: f64 = 123.9
		r += int(i8(f))
		r += int(i16(f))
		r += int(i32(f))
		r += int(i64(f))
	}

	return r
}

opaque :: proc(x: int) -> int {
	return x
}

run_test(t, `float_subword_conversions_round_trip`, `
package main

opt_level :: "none"

main :: proc() -> int {
	r := 0

	{
		a: f32 = 100.5
		b := f64(a)
		c := f32(b)
		r += int(c)
	}

	{
		a: f64 = 0 - 250.75
		b := f32(a)
		c := f64(b)
		r += int(c)
	}

	{
		i := opaque(0 - 42)
		fa := f32(i)
		fb := f64(i)
		r += int(fa) + int(fb)
	}

	{
		f: f64 = 123.9
		r += int(i8(f))
		r += int(i16(f))
		r += int(i32(f))
		r += int(i64(f))
	}

	return r
}

opaque :: proc(x: int) -> int {
	return x
}
`, main_())
}
@(test) signed_integer_materialized_compares :: proc(t: ^testing.T) {



opt_level :: "none"

s8 :: proc(a: i8, b: i8) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

s16 :: proc(a: i16, b: i16) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

s32 :: proc(a: i32, b: i32) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

s64 :: proc(a: i64, b: i64) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

sint :: proc(a: int, b: int) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

main_ :: proc() -> int {
	r := 0

	r += s8(0 - 1, 1) + s8(5, 5) + s8(7, 0 - 3)
	r += s16(0 - 1, 1) + s16(5, 5) + s16(7, 0 - 3)
	r += s32(0 - 1, 1) + s32(5, 5) + s32(7, 0 - 3)
	r += s64(0 - 1, 1) + s64(5, 5) + s64(7, 0 - 3)
	r += sint(0 - 1, 1) + sint(5, 5) + sint(7, 0 - 3)

	return r
}

run_test(t, `signed_integer_materialized_compares`, `
package main

opt_level :: "none"

s8 :: proc(a: i8, b: i8) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

s16 :: proc(a: i16, b: i16) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

s32 :: proc(a: i32, b: i32) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

s64 :: proc(a: i64, b: i64) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

sint :: proc(a: int, b: int) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

main :: proc() -> int {
	r := 0

	r += s8(0 - 1, 1) + s8(5, 5) + s8(7, 0 - 3)
	r += s16(0 - 1, 1) + s16(5, 5) + s16(7, 0 - 3)
	r += s32(0 - 1, 1) + s32(5, 5) + s32(7, 0 - 3)
	r += s64(0 - 1, 1) + s64(5, 5) + s64(7, 0 - 3)
	r += sint(0 - 1, 1) + sint(5, 5) + sint(7, 0 - 3)

	return r
}
`, main_())
}
@(test) unsigned_integer_materialized_compares :: proc(t: ^testing.T) {



opt_level :: "none"

u8c :: proc(a: u8, b: u8) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

u16c :: proc(a: u16, b: u16) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

u32c :: proc(a: u32, b: u32) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

u64c :: proc(a: u64, b: u64) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

uintc :: proc(a: uint, b: uint) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

main_ :: proc() -> int {
	r := 0

	// high bit set operands so a signed comparison would give a different answer
	r += u8c(200, 5) + u8c(100, 100) + u8c(5, 200)
	r += u16c(50000, 5) + u16c(100, 100) + u16c(5, 50000)
	r += u32c(4000000, 5) + u32c(100, 100) + u32c(5, 4000000)
	r += u64c(100000000000000, 5) + u64c(100, 100) + u64c(5, 1000000000000000)
	r += uintc(100000000000000, 5) + uintc(100, 100) + uintc(5, 1000000000000000)

	return r
}

run_test(t, `unsigned_integer_materialized_compares`, `
package main

opt_level :: "none"

u8c :: proc(a: u8, b: u8) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

u16c :: proc(a: u16, b: u16) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

u32c :: proc(a: u32, b: u32) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

u64c :: proc(a: u64, b: u64) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

uintc :: proc(a: uint, b: uint) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

main :: proc() -> int {
	r := 0

	// high bit set operands so a signed comparison would give a different answer
	r += u8c(200, 5) + u8c(100, 100) + u8c(5, 200)
	r += u16c(50000, 5) + u16c(100, 100) + u16c(5, 50000)
	r += u32c(4000000, 5) + u32c(100, 100) + u32c(5, 4000000)
	r += u64c(100000000000000, 5) + u64c(100, 100) + u64c(5, 1000000000000000)
	r += uintc(100000000000000, 5) + uintc(100, 100) + uintc(5, 1000000000000000)

	return r
}
`, main_())
}
@(test) float_materialized_compares :: proc(t: ^testing.T) {



opt_level :: "none"

f32c :: proc(a: f32, b: f32) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

f64c :: proc(a: f64, b: f64) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

main_ :: proc() -> int {
	r := 0

	r += f32c(1, 2) + f32c(2, 2) + f32c(3, 2)
	r += f64c(1, 2) + f64c(2, 2) + f64c(3, 2)

	return r
}

run_test(t, `float_materialized_compares`, `
package main

opt_level :: "none"

f32c :: proc(a: f32, b: f32) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

f64c :: proc(a: f64, b: f64) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

main :: proc() -> int {
	r := 0

	r += f32c(1, 2) + f32c(2, 2) + f32c(3, 2)
	r += f64c(1, 2) + f64c(2, 2) + f64c(3, 2)

	return r
}
`, main_())
}
@(test) integer_materialized_compares_with_immediate :: proc(t: ^testing.T) {



opt_level :: "none"

si :: proc(a: i32) -> int {
	r := 0
	r += int(a == 7)
	r += int(a != 7) * 2
	r += int(a < 7) * 4
	r += int(a <= 7) * 8
	r += int(a > 7) * 16
	r += int(a >= 7) * 32
	return r
}

sil :: proc(a: i64) -> int {
	r := 0
	r += int(a == 7)
	r += int(a != 7) * 2
	r += int(a < 7) * 4
	r += int(a <= 7) * 8
	r += int(a > 7) * 16
	r += int(a >= 7) * 32
	return r
}

ui :: proc(a: u32) -> int {
	r := 0
	r += int(a == 7)
	r += int(a != 7) * 2
	r += int(a < 7) * 4
	r += int(a <= 7) * 8
	r += int(a > 7) * 16
	r += int(a >= 7) * 32
	return r
}

uil :: proc(a: u64) -> int {
	r := 0
	r += int(a == 7)
	r += int(a != 7) * 2
	r += int(a < 7) * 4
	r += int(a <= 7) * 8
	r += int(a > 7) * 16
	r += int(a >= 7) * 32
	return r
}

main_ :: proc() -> int {
	r := 0

	r += si(3) + si(7) + si(0 - 3)
	r += sil(3) + sil(7) + sil(0 - 3)
	r += ui(3) + ui(7) + ui(40000000)
	r += uil(3) + uil(7) + uil(10000000000000)

	return r
}

run_test(t, `integer_materialized_compares_with_immediate`, `
package main

opt_level :: "none"

si :: proc(a: i32) -> int {
	r := 0
	r += int(a == 7)
	r += int(a != 7) * 2
	r += int(a < 7) * 4
	r += int(a <= 7) * 8
	r += int(a > 7) * 16
	r += int(a >= 7) * 32
	return r
}

sil :: proc(a: i64) -> int {
	r := 0
	r += int(a == 7)
	r += int(a != 7) * 2
	r += int(a < 7) * 4
	r += int(a <= 7) * 8
	r += int(a > 7) * 16
	r += int(a >= 7) * 32
	return r
}

ui :: proc(a: u32) -> int {
	r := 0
	r += int(a == 7)
	r += int(a != 7) * 2
	r += int(a < 7) * 4
	r += int(a <= 7) * 8
	r += int(a > 7) * 16
	r += int(a >= 7) * 32
	return r
}

uil :: proc(a: u64) -> int {
	r := 0
	r += int(a == 7)
	r += int(a != 7) * 2
	r += int(a < 7) * 4
	r += int(a <= 7) * 8
	r += int(a > 7) * 16
	r += int(a >= 7) * 32
	return r
}

main :: proc() -> int {
	r := 0

	r += si(3) + si(7) + si(0 - 3)
	r += sil(3) + sil(7) + sil(0 - 3)
	r += ui(3) + ui(7) + ui(40000000)
	r += uil(3) + uil(7) + uil(10000000000000)

	return r
}
`, main_())
}
@(test) integer_materialized_compares_with_load :: proc(t: ^testing.T) {



opt_level :: "none"

sld :: proc(a: i32, p: ^i32) -> int {
	r := 0
	r += int(a == p^)
	r += int(a != p^) * 2
	r += int(a < p^) * 4
	r += int(a <= p^) * 8
	r += int(a > p^) * 16
	r += int(a >= p^) * 32
	return r
}

uld :: proc(a: u32, p: ^u32) -> int {
	r := 0
	r += int(a == p^)
	r += int(a != p^) * 2
	r += int(a < p^) * 4
	r += int(a <= p^) * 8
	r += int(a > p^) * 16
	r += int(a >= p^) * 32
	return r
}

main_ :: proc() -> int {
	r := 0

	sv: i32 = 5
	r += sld(3, &sv) + sld(5, &sv) + sld(9, &sv)

	uv: u32 = 4000000
	r += uld(5, &uv) + uld(4000000, &uv) + uld(4000000, &uv)

	return r
}

run_test(t, `integer_materialized_compares_with_load`, `
package main

opt_level :: "none"

sld :: proc(a: i32, p: ^i32) -> int {
	r := 0
	r += int(a == p^)
	r += int(a != p^) * 2
	r += int(a < p^) * 4
	r += int(a <= p^) * 8
	r += int(a > p^) * 16
	r += int(a >= p^) * 32
	return r
}

uld :: proc(a: u32, p: ^u32) -> int {
	r := 0
	r += int(a == p^)
	r += int(a != p^) * 2
	r += int(a < p^) * 4
	r += int(a <= p^) * 8
	r += int(a > p^) * 16
	r += int(a >= p^) * 32
	return r
}

main :: proc() -> int {
	r := 0

	sv: i32 = 5
	r += sld(3, &sv) + sld(5, &sv) + sld(9, &sv)

	uv: u32 = 4000000
	r += uld(5, &uv) + uld(4000000, &uv) + uld(4000000, &uv)

	return r
}
`, main_())
}
@(test) float_materialized_compares_with_load :: proc(t: ^testing.T) {



opt_level :: "none"

fld32 :: proc(a: f32, p: ^f32) -> int {
	r := 0
	r += int(a == p^)
	r += int(a != p^) * 2
	r += int(a < p^) * 4
	r += int(a <= p^) * 8
	r += int(a > p^) * 16
	r += int(a >= p^) * 32
	return r
}

fld64 :: proc(a: f64, p: ^f64) -> int {
	r := 0
	r += int(a == p^)
	r += int(a != p^) * 2
	r += int(a < p^) * 4
	r += int(a <= p^) * 8
	r += int(a > p^) * 16
	r += int(a >= p^) * 32
	return r
}

main_ :: proc() -> int {
	r := 0

	v32: f32 = 2
	r += fld32(1, &v32) + fld32(2, &v32) + fld32(3, &v32)

	v64: f64 = 2
	r += fld64(1, &v64) + fld64(2, &v64) + fld64(3, &v64)

	return r
}

run_test(t, `float_materialized_compares_with_load`, `
package main

opt_level :: "none"

fld32 :: proc(a: f32, p: ^f32) -> int {
	r := 0
	r += int(a == p^)
	r += int(a != p^) * 2
	r += int(a < p^) * 4
	r += int(a <= p^) * 8
	r += int(a > p^) * 16
	r += int(a >= p^) * 32
	return r
}

fld64 :: proc(a: f64, p: ^f64) -> int {
	r := 0
	r += int(a == p^)
	r += int(a != p^) * 2
	r += int(a < p^) * 4
	r += int(a <= p^) * 8
	r += int(a > p^) * 16
	r += int(a >= p^) * 32
	return r
}

main :: proc() -> int {
	r := 0

	v32: f32 = 2
	r += fld32(1, &v32) + fld32(2, &v32) + fld32(3, &v32)

	v64: f64 = 2
	r += fld64(1, &v64) + fld64(2, &v64) + fld64(3, &v64)

	return r
}
`, main_())
}
@(test) integer_materialized_compares_with_folded_load :: proc(t: ^testing.T) {



opt_level :: "none"

Si6 :: struct {
	a: i32,
	b: i32,
	c: i32,
	d: i32,
	e: i32,
	f: i32,
}

Ui6 :: struct {
	a: u32,
	b: u32,
	c: u32,
	d: u32,
	e: u32,
	f: u32,
}

// each field is a distinct single use load so it folds into the cmp's memory operand
msrc :: proc(a: i32, p: ^Si6) -> int {
	r := 0
	r += int(a == p.a)
	r += int(a != p.b) * 2
	r += int(a < p.c) * 4
	r += int(a <= p.d) * 8
	r += int(a > p.e) * 16
	r += int(a >= p.f) * 32
	return r
}

usrc :: proc(a: u32, p: ^Ui6) -> int {
	r := 0
	r += int(a == p.a)
	r += int(a != p.b) * 2
	r += int(a < p.c) * 4
	r += int(a <= p.d) * 8
	r += int(a > p.e) * 16
	r += int(a >= p.f) * 32
	return r
}

mdst :: proc(p: ^Si6) -> int {
	r := 0
	r += int(p.a == 7)
	r += int(p.b != 7) * 2
	r += int(p.c < 7) * 4
	r += int(p.d <= 7) * 8
	r += int(p.e > 7) * 16
	r += int(p.f >= 7) * 32
	return r
}

udst :: proc(p: ^Ui6) -> int {
	r := 0
	r += int(p.a == 7)
	r += int(p.b != 7) * 2
	r += int(p.c < 7) * 4
	r += int(p.d <= 7) * 8
	r += int(p.e > 7) * 16
	r += int(p.f >= 7) * 32
	return r
}

main_ :: proc() -> int {
	r := 0

	si := Si6{0 - 5, 0 - 5, 0 - 5, 0 - 5, 0 - 5, 0 - 5}
	r += msrc(0 - 9, &si) + msrc(0 - 5, &si) + msrc(3, &si)

	ui := Ui6{40000000, 40000000, 40000000, 40000000, 40000000, 40000000}
	r += usrc(5, &ui) + usrc(40000000, &ui) + usrc(40000001, &ui)

	di := Si6{3, 3, 3, 3, 3, 3}
	r += mdst(&di)
	dj := Si6{9, 9, 9, 9, 9, 9}
	r += mdst(&dj)

	du := Ui6{3, 3, 3, 3, 3, 3}
	r += udst(&du)
	dv := Ui6{40000000, 40000000, 40000000, 40000000, 40000000, 40000000}
	r += udst(&dv)

	return r
}

run_test(t, `integer_materialized_compares_with_folded_load`, `
package main

opt_level :: "none"

Si6 :: struct {
	a: i32,
	b: i32,
	c: i32,
	d: i32,
	e: i32,
	f: i32,
}

Ui6 :: struct {
	a: u32,
	b: u32,
	c: u32,
	d: u32,
	e: u32,
	f: u32,
}

// each field is a distinct single use load so it folds into the cmp's memory operand
msrc :: proc(a: i32, p: ^Si6) -> int {
	r := 0
	r += int(a == p.a)
	r += int(a != p.b) * 2
	r += int(a < p.c) * 4
	r += int(a <= p.d) * 8
	r += int(a > p.e) * 16
	r += int(a >= p.f) * 32
	return r
}

usrc :: proc(a: u32, p: ^Ui6) -> int {
	r := 0
	r += int(a == p.a)
	r += int(a != p.b) * 2
	r += int(a < p.c) * 4
	r += int(a <= p.d) * 8
	r += int(a > p.e) * 16
	r += int(a >= p.f) * 32
	return r
}

mdst :: proc(p: ^Si6) -> int {
	r := 0
	r += int(p.a == 7)
	r += int(p.b != 7) * 2
	r += int(p.c < 7) * 4
	r += int(p.d <= 7) * 8
	r += int(p.e > 7) * 16
	r += int(p.f >= 7) * 32
	return r
}

udst :: proc(p: ^Ui6) -> int {
	r := 0
	r += int(p.a == 7)
	r += int(p.b != 7) * 2
	r += int(p.c < 7) * 4
	r += int(p.d <= 7) * 8
	r += int(p.e > 7) * 16
	r += int(p.f >= 7) * 32
	return r
}

main :: proc() -> int {
	r := 0

	si := Si6{0 - 5, 0 - 5, 0 - 5, 0 - 5, 0 - 5, 0 - 5}
	r += msrc(0 - 9, &si) + msrc(0 - 5, &si) + msrc(3, &si)

	ui := Ui6{40000000, 40000000, 40000000, 40000000, 40000000, 40000000}
	r += usrc(5, &ui) + usrc(40000000, &ui) + usrc(40000001, &ui)

	di := Si6{3, 3, 3, 3, 3, 3}
	r += mdst(&di)
	dj := Si6{9, 9, 9, 9, 9, 9}
	r += mdst(&dj)

	du := Ui6{3, 3, 3, 3, 3, 3}
	r += udst(&du)
	dv := Ui6{40000000, 40000000, 40000000, 40000000, 40000000, 40000000}
	r += udst(&dv)

	return r
}
`, main_())
}
@(test) float_materialized_compares_with_folded_load :: proc(t: ^testing.T) {



opt_level :: "none"

F32x6 :: struct {
	a: f32,
	b: f32,
	c: f32,
	d: f32,
	e: f32,
	f: f32,
}

F64x6 :: struct {
	a: f64,
	b: f64,
	c: f64,
	d: f64,
	e: f64,
	f: f64,
}

fsrc32 :: proc(a: f32, p: ^F32x6) -> int {
	r := 0
	r += int(a == p.a)
	r += int(a != p.b) * 2
	r += int(a < p.c) * 4
	r += int(a <= p.d) * 8
	r += int(a > p.e) * 16
	r += int(a >= p.f) * 32
	return r
}

fsrc64 :: proc(a: f64, p: ^F64x6) -> int {
	r := 0
	r += int(a == p.a)
	r += int(a != p.b) * 2
	r += int(a < p.c) * 4
	r += int(a <= p.d) * 8
	r += int(a > p.e) * 16
	r += int(a >= p.f) * 32
	return r
}

main_ :: proc() -> int {
	r := 0

	a32 := F32x6{2, 2, 2, 2, 2, 2}
	r += fsrc32(1, &a32) + fsrc32(2, &a32) + fsrc32(3, &a32)

	a64 := F64x6{2, 2, 2, 2, 2, 2}
	r += fsrc64(1, &a64) + fsrc64(2, &a64) + fsrc64(3, &a64)

	return r
}

run_test(t, `float_materialized_compares_with_folded_load`, `
package main

opt_level :: "none"

F32x6 :: struct {
	a: f32,
	b: f32,
	c: f32,
	d: f32,
	e: f32,
	f: f32,
}

F64x6 :: struct {
	a: f64,
	b: f64,
	c: f64,
	d: f64,
	e: f64,
	f: f64,
}

fsrc32 :: proc(a: f32, p: ^F32x6) -> int {
	r := 0
	r += int(a == p.a)
	r += int(a != p.b) * 2
	r += int(a < p.c) * 4
	r += int(a <= p.d) * 8
	r += int(a > p.e) * 16
	r += int(a >= p.f) * 32
	return r
}

fsrc64 :: proc(a: f64, p: ^F64x6) -> int {
	r := 0
	r += int(a == p.a)
	r += int(a != p.b) * 2
	r += int(a < p.c) * 4
	r += int(a <= p.d) * 8
	r += int(a > p.e) * 16
	r += int(a >= p.f) * 32
	return r
}

main :: proc() -> int {
	r := 0

	a32 := F32x6{2, 2, 2, 2, 2, 2}
	r += fsrc32(1, &a32) + fsrc32(2, &a32) + fsrc32(3, &a32)

	a64 := F64x6{2, 2, 2, 2, 2, 2}
	r += fsrc64(1, &a64) + fsrc64(2, &a64) + fsrc64(3, &a64)

	return r
}
`, main_())
}
@(test) crash_in_gcm_on_two_loops_nested_in_a_loop :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	i := 0
	total := 0
	for {
		if i >= 4 do break

		a := 0
		j := 0
		for {
			if j >= 4 do break
			a += j
			j += 1
		}

		b := 0
		k := 0
		for {
			if k >= 4 do break
			b += k * 2
			k += 1
		}

		total += a + b
		i += 1
	}
	return total % 251
}

run_test(t, `crash_in_gcm_on_two_loops_nested_in_a_loop`, `
package main

main :: proc() -> int {
	i := 0
	total := 0
	for {
		if i >= 4 do break

		a := 0
		j := 0
		for {
			if j >= 4 do break
			a += j
			j += 1
		}

		b := 0
		k := 0
		for {
			if k >= 4 do break
			b += k * 2
			k += 1
		}

		total += a + b
		i += 1
	}
	return total % 251
}
`, main_())
}
@(test) foreign_block :: proc(t: ^testing.T) {



foreign {
	malloc :: proc(size: int) -> rawptr ---
	free :: proc(size: rawptr) ---
}

main_ :: proc() -> int {
	slt := (^int)(malloc(8))
	slt^ = 0
	vl := slt^
	free(rawptr(slt))
	return vl
}

run_test(t, `foreign_block`, `
package main

foreign {
	malloc :: proc(size: int) -> rawptr ---
	free :: proc(size: rawptr) ---
}

main :: proc() -> int {
	slt := (^int)(malloc(8))
	slt^ = 0
	vl := slt^
	free(rawptr(slt))
	return vl
}
`, main_())
}
@(test) enum_basic_values :: proc(t: ^testing.T) {



opt_level :: "none"

Color :: enum {
	Red,
	Green,
	Blue,
}

main_ :: proc() -> int {
	c := Color.Green
	return int(c)
}

run_test(t, `enum_basic_values`, `
package main

opt_level :: "none"

Color :: enum {
	Red,
	Green,
	Blue,
}

main :: proc() -> int {
	c := Color.Green
	return int(c)
}
`, main_())
}
@(test) enum_explicit_values :: proc(t: ^testing.T) {



opt_level :: "none"

Code :: enum {
	A = 3,
	B,
	C = 10,
}

main_ :: proc() -> int {
	return int(Code.B) + int(Code.C)
}

run_test(t, `enum_explicit_values`, `
package main

opt_level :: "none"

Code :: enum {
	A = 3,
	B,
	C = 10,
}

main :: proc() -> int {
	return int(Code.B) + int(Code.C)
}
`, main_())
}
@(test) enum_backing_type :: proc(t: ^testing.T) {



opt_level :: "none"

Flag :: enum u8 {
	X = 200,
	Y,
}

main_ :: proc() -> int {
	f := Flag.Y
	return int(f)
}

run_test(t, `enum_backing_type`, `
package main

opt_level :: "none"

Flag :: enum u8 {
	X = 200,
	Y,
}

main :: proc() -> int {
	f := Flag.Y
	return int(f)
}
`, main_())
}
@(test) enum_comparison :: proc(t: ^testing.T) {



opt_level :: "none"

Dir :: enum {
	N,
	E,
	S,
	W,
}

main_ :: proc() -> int {
	d := Dir.S
	r := 0
	if d == Dir.S do r += 1
	if d != Dir.N do r += 2
	return r
}

run_test(t, `enum_comparison`, `
package main

opt_level :: "none"

Dir :: enum {
	N,
	E,
	S,
	W,
}

main :: proc() -> int {
	d := Dir.S
	r := 0
	if d == Dir.S do r += 1
	if d != Dir.N do r += 2
	return r
}
`, main_())
}
@(test) enum_implicit_selector :: proc(t: ^testing.T) {



opt_level :: "none"

State :: enum {
	Off,
	On,
}

main_ :: proc() -> int {
	s: State = .On
	if s == .On do return 5
	return 0
}

run_test(t, `enum_implicit_selector`, `
package main

opt_level :: "none"

State :: enum {
	Off,
	On,
}

main :: proc() -> int {
	s: State = .On
	if s == .On do return 5
	return 0
}
`, main_())
}
@(test) enum_in_struct :: proc(t: ^testing.T) {



opt_level :: "none"

Kind :: enum {
	A,
	B,
}

Box :: struct {
	k: Kind,
	n: int,
}

main_ :: proc() -> int {
	b := Box{k = Kind.B, n = 7}
	return int(b.k) + b.n
}

run_test(t, `enum_in_struct`, `
package main

opt_level :: "none"

Kind :: enum {
	A,
	B,
}

Box :: struct {
	k: Kind,
	n: int,
}

main :: proc() -> int {
	b := Box{k = Kind.B, n = 7}
	return int(b.k) + b.n
}
`, main_())
}
@(test) enum_value_switch :: proc(t: ^testing.T) {



opt_level :: "none"

Op :: enum {
	Add,
	Sub,
	Mul,
}

main_ :: proc() -> int {
	o := Op.Mul
	r := 0
	switch o {
	case .Add:
		r = 1
	case .Sub:
		r = 2
	case .Mul:
		r = 3
	}
	return r
}

run_test(t, `enum_value_switch`, `
package main

opt_level :: "none"

Op :: enum {
	Add,
	Sub,
	Mul,
}

main :: proc() -> int {
	o := Op.Mul
	r := 0
	switch o {
	case .Add:
		r = 1
	case .Sub:
		r = 2
	case .Mul:
		r = 3
	}
	return r
}
`, main_())
}
@(test) enum_as_param :: proc(t: ^testing.T) {



opt_level :: "none"

Sign :: enum {
	Pos,
	Neg,
}

apply :: proc(s: Sign, x: int) -> int {
	if s == .Neg do return 100 - x
	return x
}

main_ :: proc() -> int {
	return apply(.Neg, 9)
}

run_test(t, `enum_as_param`, `
package main

opt_level :: "none"

Sign :: enum {
	Pos,
	Neg,
}

apply :: proc(s: Sign, x: int) -> int {
	if s == .Neg do return 100 - x
	return x
}

main :: proc() -> int {
	return apply(.Neg, 9)
}
`, main_())
}
@(test) union_assert :: proc(t: ^testing.T) {



opt_level :: "none"

V :: union {
	int,
	f32,
}

main_ :: proc() -> int {
	v: V = 42
	return v.(int)
}

run_test(t, `union_assert`, `
package main

opt_level :: "none"

V :: union {
	int,
	f32,
}

main :: proc() -> int {
	v: V = 42
	return v.(int)
}
`, main_())
}
@(test) union_type_switch :: proc(t: ^testing.T) {



opt_level :: "none"

V :: union {
	int,
	bool,
}

main_ :: proc() -> int {
	v: V = 7
	r := 0
	switch x in v {
	case int:
		r = x
	case bool:
		if x do r = 100
	}
	return r
}

run_test(t, `union_type_switch`, `
package main

opt_level :: "none"

V :: union {
	int,
	bool,
}

main :: proc() -> int {
	v: V = 7
	r := 0
	switch x in v {
	case int:
		r = x
	case bool:
		if x do r = 100
	}
	return r
}
`, main_())
}
@(test) union_nil_check :: proc(t: ^testing.T) {



opt_level :: "none"

V :: union {
	int,
}

main_ :: proc() -> int {
	v: V
	r := 0
	if v == nil do r += 1
	v = 5
	if v != nil do r += 2
	return r
}

run_test(t, `union_nil_check`, `
package main

opt_level :: "none"

V :: union {
	int,
}

main :: proc() -> int {
	v: V
	r := 0
	if v == nil do r += 1
	v = 5
	if v != nil do r += 2
	return r
}
`, main_())
}
@(test) union_reassign_variant :: proc(t: ^testing.T) {



opt_level :: "none"

V :: union {
	int,
	i32,
}

main_ :: proc() -> int {
	v: V = int(3)
	v = i32(9)
	return int(v.(i32))
}

run_test(t, `union_reassign_variant`, `
package main

opt_level :: "none"

V :: union {
	int,
	i32,
}

main :: proc() -> int {
	v: V = int(3)
	v = i32(9)
	return int(v.(i32))
}
`, main_())
}
@(test) union_struct_member :: proc(t: ^testing.T) {



opt_level :: "none"

P :: struct {
	x: int,
	y: int,
}

V :: union {
	int,
	P,
}

main_ :: proc() -> int {
	v: V = P{x = 4, y = 5}
	p := v.(P)
	return p.x + p.y
}

run_test(t, `union_struct_member`, `
package main

opt_level :: "none"

P :: struct {
	x: int,
	y: int,
}

V :: union {
	int,
	P,
}

main :: proc() -> int {
	v: V = P{x = 4, y = 5}
	p := v.(P)
	return p.x + p.y
}
`, main_())
}
@(test) forwarded_union_payload_copy_keeps_the_neighbouring_field :: proc(t: ^testing.T) {



P :: struct {
	x: int,
	y: int,
}

V :: union {
	int,
	P,
}

Pair :: struct {
	p:     P,
	guard: int,
}

main_ :: proc() -> int {
	pr: Pair
	pr.guard = 0x70
	v: V = P{x = 4, y = 5}
	pr.p = v.(P)
	return pr.p.x + pr.p.y + pr.guard
}

run_test(t, `forwarded_union_payload_copy_keeps_the_neighbouring_field`, `
package main

P :: struct {
	x: int,
	y: int,
}

V :: union {
	int,
	P,
}

Pair :: struct {
	p:     P,
	guard: int,
}

main :: proc() -> int {
	pr: Pair
	pr.guard = 0x70
	v: V = P{x = 4, y = 5}
	pr.p = v.(P)
	return pr.p.x + pr.p.y + pr.guard
}
`, main_())
}
@(test) union_type_switch_default :: proc(t: ^testing.T) {



opt_level :: "none"

V :: union {
	int,
	bool,
}

main_ :: proc() -> int {
	v: V = true
	r := 0
	#partial switch x in v {
	case int:
		r = 1
	case:
		r = 2
	}
	return r
}

run_test(t, `union_type_switch_default`, `
package main

opt_level :: "none"

V :: union {
	int,
	bool,
}

main :: proc() -> int {
	v: V = true
	r := 0
	#partial switch x in v {
	case int:
		r = 1
	case:
		r = 2
	}
	return r
}
`, main_())
}
@(test) generic_fuctions :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	return int(fib(i32(10))) + fib(10)
}

fib :: proc(x: $T) -> T {
	if x <= 2 {
		return 1
	}
	return fib(x - 1) + fib(x - 2)
}

run_test(t, `generic_fuctions`, `
package main

opt_level :: "none"

main :: proc() -> int {
	return int(fib(i32(10))) + fib(10)
}

fib :: proc(x: $T) -> T {
	if x <= 2 {
		return 1
	}
	return fib(x - 1) + fib(x - 2)
}
`, main_())
}
@(test) function_pointers :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	return d(proc() -> int {return 10})
}

d :: proc(f: proc() -> int) -> int {
	return f()
}

run_test(t, `function_pointers`, `
package main

opt_level :: "none"

main :: proc() -> int {
	return d(proc() -> int {return 10})
}

d :: proc(f: proc() -> int) -> int {
	return f()
}
`, main_())
}
@(test) BUG2_alias_through_pointer_stored_in_struct_field :: proc(t: ^testing.T) {



opt_level :: "none"

Inner :: struct {
	x: int,
}

Holder :: struct {
	p: ^Inner,
}

main_ :: proc() -> int {
	local := Inner{1}
	h: Holder
	h.p = &local
	h.p.x = 42
	return local.x
}

run_test(t, `BUG2_alias_through_pointer_stored_in_struct_field`, `
package main

opt_level :: "none"

Inner :: struct {
	x: int,
}

Holder :: struct {
	p: ^Inner,
}

main :: proc() -> int {
	local := Inner{1}
	h: Holder
	h.p = &local
	h.p.x = 42
	return local.x
}
`, main_())
}
@(test) parametrized_structs :: proc(t: ^testing.T) {



opt_level :: "none"

Vec :: struct($T: typeid) {
	data: [^]T,
	len:  int,
}

Pair :: struct {
	a: int,
	b: int,
}

vec_push :: proc(v: ^Vec($T), x: ^T) {
	v.data[v.len] = x^
	v.len += 1
}

vec_at :: proc(v: ^Vec($T), i: int) -> ^T {
	return &v.data[i]
}

sum_ints :: proc(v: ^Vec(int)) -> int {
	s := 0
	i := 0
	for {
		if i >= v.len do break
		s += vec_at(v, i)^
		i += 1
	}
	return s
}

main_ :: proc() -> int {
	ibuf: [8]int = {}
	pbuf: [8]Pair = {}

	iv: Vec(int) = {}
	iv.data = raw_data(ibuf[:])
	a := 11
	b := 31
	vec_push(&iv, &a)
	vec_push(&iv, &b)

	pv: Vec(Pair) = {}
	pv.data = raw_data(pbuf[:])
	p := Pair{3, 4}
	vec_push(&pv, &p)

	q := vec_at(&pv, 0)
	return sum_ints(&iv) + q.a + q.b + iv.len + pv.len
}

run_test(t, `parametrized_structs`, `
package main

opt_level :: "none"

Vec :: struct($T: typeid) {
	data: [^]T,
	len:  int,
}

Pair :: struct {
	a: int,
	b: int,
}

vec_push :: proc(v: ^Vec($T), x: ^T) {
	v.data[v.len] = x^
	v.len += 1
}

vec_at :: proc(v: ^Vec($T), i: int) -> ^T {
	return &v.data[i]
}

sum_ints :: proc(v: ^Vec(int)) -> int {
	s := 0
	i := 0
	for {
		if i >= v.len do break
		s += vec_at(v, i)^
		i += 1
	}
	return s
}

main :: proc() -> int {
	ibuf: [8]int = {}
	pbuf: [8]Pair = {}

	iv: Vec(int) = {}
	iv.data = raw_data(ibuf[:])
	a := 11
	b := 31
	vec_push(&iv, &a)
	vec_push(&iv, &b)

	pv: Vec(Pair) = {}
	pv.data = raw_data(pbuf[:])
	p := Pair{3, 4}
	vec_push(&pv, &p)

	q := vec_at(&pv, 0)
	return sum_ints(&iv) + q.a + q.b + iv.len + pv.len
}
`, main_())
}
@(test) bad_arg_pass :: proc(t: ^testing.T) {



opt_level :: "none"

@(static)
f := 0

w_call :: proc(
	a: int,
	m: int,
	data: string,
	name: string,
	a0: int,
	a1: int,
	nargs: int,
) -> int {
	fidx := w_find_func(a, m, data, name)
	if fidx < 0 {
		print("<no export>\n")
		return 0
	}
	if nargs >= 1 do wpush(a0)
	if nargs >= 2 do wpush(a1)
	return w_finish(a, m, fidx)
}

print :: proc(s: string) {}

w_find_func :: proc(a: int, b: int, c: string, d: string) -> int {
	return 10
}

wpush :: proc(i: int) {
	f += i
	f <<= 10
}

w_finish :: proc(a: int, b: int, c: int) -> int {
	return a + b * c
}

main_ :: proc() -> int {
	f = 0
	return w_call(0, 1, "", "", 2, 3, 4) + f
}

run_test(t, `bad_arg_pass`, `
package main

opt_level :: "none"

@(static)
f := 0

w_call :: proc(
	a: int,
	m: int,
	data: string,
	name: string,
	a0: int,
	a1: int,
	nargs: int,
) -> int {
	fidx := w_find_func(a, m, data, name)
	if fidx < 0 {
		print("<no export>\n")
		return 0
	}
	if nargs >= 1 do wpush(a0)
	if nargs >= 2 do wpush(a1)
	return w_finish(a, m, fidx)
}

print :: proc(s: string) {}

w_find_func :: proc(a: int, b: int, c: string, d: string) -> int {
	return 10
}

wpush :: proc(i: int) {
	f += i
	f <<= 10
}

w_finish :: proc(a: int, b: int, c: int) -> int {
	return a + b * c
}

main :: proc() -> int {
	f = 0
	return w_call(0, 1, "", "", 2, 3, 4) + f
}
`, main_())
}
@(test) float_const :: proc(t: ^testing.T) {



opt_level :: "none"

VL :: 1.0

main_ :: proc() -> int {
	vl: f32
	return int(vl + VL)
}

run_test(t, `float_const`, `
package main

opt_level :: "none"

VL :: 1.0

main :: proc() -> int {
	vl: f32
	return int(vl + VL)
}
`, main_())
}
@(test) basic_simd :: proc(t: ^testing.T) {



opt_level :: "none"

LANES :: 16

T :: u8

from_slice :: proc(slice: []$E) -> #simd[LANES]E {
	array: [LANES]E
	i := 0
	#no_bounds_check for {
		if i >= LANES do break
		array[i] = slice[i]
		i += 1
	}
	return transmute(#simd[LANES]E)array
}


linear_search :: proc (array: []$T, key: T) -> (index: int, found: bool) {
	for x, i in array {
		if x == key {
			return i, true
		}
	}
	return -1, false
}

simd_search :: proc(haistack: []$T, needle: T) -> (int, bool) {
	//LANES :: 16 / size_of(T)

	i := 0
	for {
		if i >= len(haistack) / LANES do break
		chunk := from_slice(haistack[i * LANES:][:LANES])
		mask := intrinsics.simd_lanes_eq(chunk, (#simd[LANES]T)(needle))
		bits := transmute(u16)intrinsics.simd_extract_lsbs(mask)
		if bits != 0 {
			return i * LANES +
				int(intrinsics.count_trailing_zeros(bits)), true
		}
		i += 1
	}

	idx, _ := linear_search(
		haistack[len(haistack) / LANES * LANES:],
		needle,
	)
	if idx < 0 do return -1, false
	return len(haistack) / LANES * LANES + idx, true
}

sum :: proc(slc: []u8) -> u8 {
	acc: #simd[LANES]u8

	i := 0
	for {
		if i + LANES >= len(slc) do break
		acc += from_slice(slc[i:i + LANES])
		i += LANES
	}

	sacc: u8
	for el in slc {
		sacc += el
	}

	return intrinsics.simd_reduce_add_bisect(acc) + sacc
}

main_ :: proc() -> int {
	haystack := "0123456789abcdefghijklmnopqrstuvxyz"
	res, _ := simd_search(transmute([]u8)haystack, 'z')
	res2, _ := simd_search(transmute([]u8)haystack, 'a')
	res3 := sum(transmute([]u8)haystack)
	return res + res2 * 10 + int(res3) * 100
}

run_test(t, `basic_simd`, `
package main

opt_level :: "none"

LANES :: 16

T :: u8

from_slice :: proc(slice: []$E) -> #simd[LANES]E {
	array: [LANES]E
	i := 0
	#no_bounds_check for {
		if i >= LANES do break
		array[i] = slice[i]
		i += 1
	}
	return transmute(#simd[LANES]E)array
}


linear_search :: proc (array: []$T, key: T) -> (index: int, found: bool) {
	for x, i in array {
		if x == key {
			return i, true
		}
	}
	return -1, false
}

simd_search :: proc(haistack: []$T, needle: T) -> (int, bool) {
	//LANES :: 16 / size_of(T)

	i := 0
	for {
		if i >= len(haistack) / LANES do break
		chunk := from_slice(haistack[i * LANES:][:LANES])
		mask := intrinsics.simd_lanes_eq(chunk, (#simd[LANES]T)(needle))
		bits := transmute(u16)intrinsics.simd_extract_lsbs(mask)
		if bits != 0 {
			return i * LANES +
				int(intrinsics.count_trailing_zeros(bits)), true
		}
		i += 1
	}

	idx, _ := linear_search(
		haistack[len(haistack) / LANES * LANES:],
		needle,
	)
	if idx < 0 do return -1, false
	return len(haistack) / LANES * LANES + idx, true
}

sum :: proc(slc: []u8) -> u8 {
	acc: #simd[LANES]u8

	i := 0
	for {
		if i + LANES >= len(slc) do break
		acc += from_slice(slc[i:i + LANES])
		i += LANES
	}

	sacc: u8
	for el in slc {
		sacc += el
	}

	return intrinsics.simd_reduce_add_bisect(acc) + sacc
}

main :: proc() -> int {
	haystack := "0123456789abcdefghijklmnopqrstuvxyz"
	res, _ := simd_search(transmute([]u8)haystack, 'z')
	res2, _ := simd_search(transmute([]u8)haystack, 'a')
	res3 := sum(transmute([]u8)haystack)
	return res + res2 * 10 + int(res3) * 100
}
`, main_())
}
@(test) exhaustive_simd_accs :: proc(t: ^testing.T) {



from_slice :: proc($LANES: int, slice: []$E) -> #simd[LANES]E {
	array: [LANES]E
	i := 0
	#no_bounds_check for {
		if i >= LANES do break
		array[i] = slice[i]
		i += 1
	}
	return transmute(#simd[LANES]E)array
}

simd_fold :: proc(slc: []$T) -> T {
	LANES :: 16 / size_of(T)
	acc: #simd[LANES]T

	i := 0
	for {
		if i + LANES >= len(slc) do break
		acc += from_slice(LANES, slc[i:i + LANES])
		acc &= from_slice(LANES, slc[i:i + LANES])
		acc ~= from_slice(LANES, slc[i:i + LANES])
		acc |= from_slice(LANES, slc[i:i + LANES])
		acc -= from_slice(LANES, slc[i:i + LANES])
		i += LANES
	}

	sacc: T
	for el in slc[i:] {
		sacc += el
		sacc &= el
		sacc ~= el
		sacc |= el
		sacc -= el
	}

	return intrinsics.simd_reduce_add_bisect(acc) + sacc
}

init_inc :: proc(slc: []$T) {
	for &v, i in slc {
		v = T(i)
	}
}

main_ :: proc() -> int {
	vu8: [33]u8
	init_inc(vu8[:])
	vu16: [17]u16
	init_inc(vu16[:])
	vu32: [9]u32
	init_inc(vu32[:])
	vu64: [5]u64
	init_inc(vu64[:])

	res := 0
	res += int(simd_fold(vu8[:]))
	res += int(simd_fold(vu16[:]))
	res += int(simd_fold(vu32[:]))
	res += int(simd_fold(vu64[:]))

	return res
}

run_test(t, `exhaustive_simd_accs`, `
package main

from_slice :: proc($LANES: int, slice: []$E) -> #simd[LANES]E {
	array: [LANES]E
	i := 0
	#no_bounds_check for {
		if i >= LANES do break
		array[i] = slice[i]
		i += 1
	}
	return transmute(#simd[LANES]E)array
}

simd_fold :: proc(slc: []$T) -> T {
	LANES :: 16 / size_of(T)
	acc: #simd[LANES]T

	i := 0
	for {
		if i + LANES >= len(slc) do break
		acc += from_slice(LANES, slc[i:i + LANES])
		acc &= from_slice(LANES, slc[i:i + LANES])
		acc ~= from_slice(LANES, slc[i:i + LANES])
		acc |= from_slice(LANES, slc[i:i + LANES])
		acc -= from_slice(LANES, slc[i:i + LANES])
		i += LANES
	}

	sacc: T
	for el in slc[i:] {
		sacc += el
		sacc &= el
		sacc ~= el
		sacc |= el
		sacc -= el
	}

	return intrinsics.simd_reduce_add_bisect(acc) + sacc
}

init_inc :: proc(slc: []$T) {
	for &v, i in slc {
		v = T(i)
	}
}

main :: proc() -> int {
	vu8: [33]u8
	init_inc(vu8[:])
	vu16: [17]u16
	init_inc(vu16[:])
	vu32: [9]u32
	init_inc(vu32[:])
	vu64: [5]u64
	init_inc(vu64[:])

	res := 0
	res += int(simd_fold(vu8[:]))
	res += int(simd_fold(vu16[:]))
	res += int(simd_fold(vu32[:]))
	res += int(simd_fold(vu64[:]))

	return res
}
`, main_())
}
@(test) inlined_trap_before_normal_control_flow :: proc(t: ^testing.T) {



opt_level :: "none"


main_ :: proc() -> int {
	@(static)
	c := 0
	if c != 0 {
		foo()
		
		@(static)
		g := 0

		if g == 0 {
			return 1
		} else {
			return 0
		}
	}

	return 0
}

foo :: proc() {
	intrinsics.trap()
}

run_test(t, `inlined_trap_before_normal_control_flow`, `
package main

opt_level :: "none"


main :: proc() -> int {
	@(static)
	c := 0
	if c != 0 {
		foo()
		
		@(static)
		g := 0

		if g == 0 {
			return 1
		} else {
			return 0
		}
	}

	return 0
}

foo :: proc() {
	intrinsics.trap()
}
`, main_())
}
@(test) ne_with_zero_is_not_identity :: proc(t: ^testing.T) {



opt_level :: "mininal"

opaque :: proc(x: int) -> int {
	return x
}

main_ :: proc() -> int {
	a := opaque(5)
	return int(a != 0)
}

run_test(t, `ne_with_zero_is_not_identity`, `
package main

opt_level :: "mininal"

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	a := opaque(5)
	return int(a != 0)
}
`, main_())
}
@(test) store_feeding_a_memcpy_source_is_wrongly_dead_store_eliminated :: proc(t: ^testing.T) {



opt_level :: "moderate"

V :: struct {
	a: i64,
	b: i64,
}

Pair :: struct {
	x: V,
	y: V,
}

ident :: proc(p: ^Pair) -> ^Pair {
	return p
}

main_ :: proc() -> int {
	pr: Pair
	p := ident(&pr)
	p.x.a = 5
	p.x.b = 6
	p.y = p.x
	p.x.a = 7
	return int(p.y.a) + int(p.y.b) * 10 + int(p.x.a) * 100
}

run_test(t, `store_feeding_a_memcpy_source_is_wrongly_dead_store_eliminated`, `
package main

opt_level :: "moderate"

V :: struct {
	a: i64,
	b: i64,
}

Pair :: struct {
	x: V,
	y: V,
}

ident :: proc(p: ^Pair) -> ^Pair {
	return p
}

main :: proc() -> int {
	pr: Pair
	p := ident(&pr)
	p.x.a = 5
	p.x.b = 6
	p.y = p.x
	p.x.a = 7
	return int(p.y.a) + int(p.y.b) * 10 + int(p.x.a) * 100
}
`, main_())
}
@(test) memcpify_ignores_the_loop_start_index :: proc(t: ^testing.T) {



opt_level :: "moderate"

cpy :: proc(dst: [^]u8, src: [^]u8, n: int) {
	i := 2
	for {
		if i >= n do break
		dst[i] = src[i]
		i += 1
	}
}

main_ :: proc() -> int {
	a: [8]u8
	b: [8]u8
	i := 0
	for {
		if i >= 8 do break
		a[i] = u8(i + 1)
		b[i] = 100
		i += 1
	}
	cpy(([^]u8)(&b[0]), ([^]u8)(&a[0]), 8)
	r := 0
	i = 0
	for {
		if i >= 8 do break
		r += int(b[i]) * (i + 1)
		i += 1
	}
	return r % 251
}

run_test(t, `memcpify_ignores_the_loop_start_index`, `
package main

opt_level :: "moderate"

cpy :: proc(dst: [^]u8, src: [^]u8, n: int) {
	i := 2
	for {
		if i >= n do break
		dst[i] = src[i]
		i += 1
	}
}

main :: proc() -> int {
	a: [8]u8
	b: [8]u8
	i := 0
	for {
		if i >= 8 do break
		a[i] = u8(i + 1)
		b[i] = 100
		i += 1
	}
	cpy(([^]u8)(&b[0]), ([^]u8)(&a[0]), 8)
	r := 0
	i = 0
	for {
		if i >= 8 do break
		r += int(b[i]) * (i + 1)
		i += 1
	}
	return r % 251
}
`, main_())
}
@(test) memcpify_turns_a_strided_loop_into_a_contiguous_copy :: proc(t: ^testing.T) {



opt_level :: "moderate"

cpy :: proc(dst: [^]u8, src: [^]u8, n: int) {
	i := 0
	for {
		if i >= n do break
		dst[i * 2] = src[i * 2]
		i += 1
	}
}

main_ :: proc() -> int {
	a: [8]u8
	b: [8]u8
	i := 0
	for {
		if i >= 8 do break
		a[i] = u8(i + 1)
		b[i] = 100
		i += 1
	}
	cpy(([^]u8)(&b[0]), ([^]u8)(&a[0]), 4)
	r := 0
	i = 0
	for {
		if i >= 8 do break
		r += int(b[i]) * (i + 1)
		i += 1
	}
	return r % 251
}

run_test(t, `memcpify_turns_a_strided_loop_into_a_contiguous_copy`, `
package main

opt_level :: "moderate"

cpy :: proc(dst: [^]u8, src: [^]u8, n: int) {
	i := 0
	for {
		if i >= n do break
		dst[i * 2] = src[i * 2]
		i += 1
	}
}

main :: proc() -> int {
	a: [8]u8
	b: [8]u8
	i := 0
	for {
		if i >= 8 do break
		a[i] = u8(i + 1)
		b[i] = 100
		i += 1
	}
	cpy(([^]u8)(&b[0]), ([^]u8)(&a[0]), 4)
	r := 0
	i = 0
	for {
		if i >= 8 do break
		r += int(b[i]) * (i + 1)
		i += 1
	}
	return r % 251
}
`, main_())
}
@(test) constant_folding_a_division_by_zero_crashes_the_compiler :: proc(t: ^testing.T) {



opt_level :: "aggresive"

dv :: proc(a: int, b: int) -> int {
	return a / b
}

pick :: proc(x: int) -> int {
	return x
}

main_ :: proc() -> int {
	n := pick(3)
	if n > 100 {
		return dv(1, 0)
	}
	return 7
}

run_test(t, `constant_folding_a_division_by_zero_crashes_the_compiler`, `
package main

opt_level :: "aggresive"

dv :: proc(a: int, b: int) -> int {
	return a / b
}

pick :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	n := pick(3)
	if n > 100 {
		return dv(1, 0)
	}
	return 7
}
`, main_())
}
@(test) sroa_of_a_partially_initialized_struct_crashes_the_compiler :: proc(t: ^testing.T) {



opt_level :: "aggresive"

S :: struct {
	a: u8,
	c: u16,
}

sink :: proc(p: ^S) -> int {
	return int(p.a) + int(p.c) * 4
}

main_ :: proc() -> int {
	s: S
	s.a = 1
	return sink(&s)
}

run_test(t, `sroa_of_a_partially_initialized_struct_crashes_the_compiler`, `
package main

opt_level :: "aggresive"

S :: struct {
	a: u8,
	c: u16,
}

sink :: proc(p: ^S) -> int {
	return int(p.a) + int(p.c) * 4
}

main :: proc() -> int {
	s: S
	s.a = 1
	return sink(&s)
}
`, main_())
}
@(test) i8_multiply_missing_REX_on_imul_r_m8 :: proc(t: ^testing.T) {



opt_level :: "none"

mul8 :: proc(a: i8, b: i8) -> i8 {
	return a * b
}

main_ :: proc() -> int {
	return int(mul8(7, 9))
}

run_test(t, `i8_multiply_missing_REX_on_imul_r_m8`, `
package main

opt_level :: "none"

mul8 :: proc(a: i8, b: i8) -> i8 {
	return a * b
}

main :: proc() -> int {
	return int(mul8(7, 9))
}
`, main_())
}
@(test) indirect_call_through_high_register_missing_REX_B :: proc(t: ^testing.T) {



opt_level :: "none"

d :: proc(a: int, b: int, c: int, e: int, f: proc() -> int) -> int {
	r := f()
	r += a
	r += b
	r += c
	r += e
	r += f()
	return r
}

main_ :: proc() -> int {
	return d(1, 2, 4, 8, proc() -> int {return 10})
}

run_test(t, `indirect_call_through_high_register_missing_REX_B`, `
package main

opt_level :: "none"

d :: proc(a: int, b: int, c: int, e: int, f: proc() -> int) -> int {
	r := f()
	r += a
	r += b
	r += c
	r += e
	r += f()
	return r
}

main :: proc() -> int {
	return d(1, 2, 4, 8, proc() -> int {return 10})
}
`, main_())
}
@(test) shift_count_larger_than_operand_width :: proc(t: ^testing.T) {



opt_level :: "none"

sh :: proc(a: uint, n: uint) -> uint {
	return a << n
}

main_ :: proc() -> int {
	return int(sh(1, 64) + sh(3, 65))
}

run_test(t, `shift_count_larger_than_operand_width`, `
package main

opt_level :: "none"

sh :: proc(a: uint, n: uint) -> uint {
	return a << n
}

main :: proc() -> int {
	return int(sh(1, 64) + sh(3, 65))
}
`, main_())
}
@(test) float_equality_with_NaN_ignores_the_parity_flag :: proc(t: ^testing.T) {



opt_level :: "none"

nan :: proc(x: f64) -> f64 {
	return x / (x - x)
}

main_ :: proc() -> int {
	n := nan(0)
	return int(n == 1) + 2 * int(n != 1)
}

run_test(t, `float_equality_with_NaN_ignores_the_parity_flag`, `
package main

opt_level :: "none"

nan :: proc(x: f64) -> f64 {
	return x / (x - x)
}

main :: proc() -> int {
	n := nan(0)
	return int(n == 1) + 2 * int(n != 1)
}
`, main_())
}
@(test) constant_shift_amount_larger_than_operand_width :: proc(t: ^testing.T) {



opt_level :: "none"

shifts :: proc(x: u32) -> u32 {
	return (x << 40) + (x >> 33)
}

main_ :: proc() -> int {
	return int(shifts(7))
}

run_test(t, `constant_shift_amount_larger_than_operand_width`, `
package main

opt_level :: "none"

shifts :: proc(x: u32) -> u32 {
	return (x << 40) + (x >> 33)
}

main :: proc() -> int {
	return int(shifts(7))
}
`, main_())
}
@(test) scalar_shift_boundaries :: proc(t: ^testing.T) {



opt_level :: "none"

shifts :: proc(x: $T, n: uint) -> int {
	left := x << n
	right := x >> n
	return int(left) ~ int(right) ~ int(x) ~ int(n)
}

main_ :: proc() -> int {
	// COMPILER BUG: inferred array lengths are rejected by the frontend.
	// counts := [?]uint{0, 1, 7, 8, 15, 16, 31, 32, 63, 64, 65}
	counts := [11]uint{0, 1, 7, 8, 15, 16, 31, 32, 63, 64, 65}
	r := 0
	for n in counts {
		r = r * 3 + shifts(u8(165), n)
		r = r * 3 + shifts(i8(-85), n)
		r = r * 3 + shifts(u16(42405), n)
		r = r * 3 + shifts(i16(-21845), n)
		r = r * 3 + shifts(u32(2779096485), n)
		r = r * 3 + shifts(i32(-1431655765), n)
		r = r * 3 + shifts(u64(11936128518282651045), n)
		r = r * 3 + shifts(i64(-6148914691236517205), n)
	}
	return r
}

run_test(t, `scalar_shift_boundaries`, `
package main

opt_level :: "none"

shifts :: proc(x: $T, n: uint) -> int {
	left := x << n
	right := x >> n
	return int(left) ~ int(right) ~ int(x) ~ int(n)
}

main :: proc() -> int {
	// COMPILER BUG: inferred array lengths are rejected by the frontend.
	// counts := [?]uint{0, 1, 7, 8, 15, 16, 31, 32, 63, 64, 65}
	counts := [11]uint{0, 1, 7, 8, 15, 16, 31, 32, 63, 64, 65}
	r := 0
	for n in counts {
		r = r * 3 + shifts(u8(165), n)
		r = r * 3 + shifts(i8(-85), n)
		r = r * 3 + shifts(u16(42405), n)
		r = r * 3 + shifts(i16(-21845), n)
		r = r * 3 + shifts(u32(2779096485), n)
		r = r * 3 + shifts(i32(-1431655765), n)
		r = r * 3 + shifts(u64(11936128518282651045), n)
		r = r * 3 + shifts(i64(-6148914691236517205), n)
	}
	return r
}
`, main_())
}
@(test) division_and_remainder_by_powers_of_two_at_every_width :: proc(t: ^testing.T) {



opt_level :: "none"

signed :: proc(x: $T) -> int {
	return(
		int(x / 2) * 3 +
		int(x % 2) * 5 +
		int(x / 8) * 7 +
		int(x % 8) * 11 +
		int(x / -4) * 13 +
		int(x % -4) * 17 \
	)
}

unsigned :: proc(x: $T) -> int {
	return int(x / 2) * 3 + int(x % 2) * 5 + int(x / 16) * 7 + int(x % 16) * 11
}

main_ :: proc() -> int {
	// COMPILER BUG: inferred array lengths are rejected by the frontend.
	// values := [?]i64{...}
	values := [14]i64{
		0,
		1,
		-1,
		7,
		-7,
		8,
		-8,
		0x7f,
		-0x80,
		0x7fff,
		-0x8000,
		0x7fff_ffff,
		-0x8000_0000,
		-0x7fff_ffff_ffff_ffff - 1,
	}
	r := 0
	for v in values {
		r = r * 3 + signed(i8(v))
		r = r * 3 + signed(i16(v))
		r = r * 3 + signed(i32(v))
		r = r * 3 + signed(i64(v))
		r = r * 3 + unsigned(u8(v))
		r = r * 3 + unsigned(u16(v))
		r = r * 3 + unsigned(u32(v))
		r = r * 3 + unsigned(u64(v))
	}
	return r
}

run_test(t, `division_and_remainder_by_powers_of_two_at_every_width`, `
package main

opt_level :: "none"

signed :: proc(x: $T) -> int {
	return(
		int(x / 2) * 3 +
		int(x % 2) * 5 +
		int(x / 8) * 7 +
		int(x % 8) * 11 +
		int(x / -4) * 13 +
		int(x % -4) * 17 \
	)
}

unsigned :: proc(x: $T) -> int {
	return int(x / 2) * 3 + int(x % 2) * 5 + int(x / 16) * 7 + int(x % 16) * 11
}

main :: proc() -> int {
	// COMPILER BUG: inferred array lengths are rejected by the frontend.
	// values := [?]i64{...}
	values := [14]i64{
		0,
		1,
		-1,
		7,
		-7,
		8,
		-8,
		0x7f,
		-0x80,
		0x7fff,
		-0x8000,
		0x7fff_ffff,
		-0x8000_0000,
		-0x7fff_ffff_ffff_ffff - 1,
	}
	r := 0
	for v in values {
		r = r * 3 + signed(i8(v))
		r = r * 3 + signed(i16(v))
		r = r * 3 + signed(i32(v))
		r = r * 3 + signed(i64(v))
		r = r * 3 + unsigned(u8(v))
		r = r * 3 + unsigned(u16(v))
		r = r * 3 + unsigned(u32(v))
		r = r * 3 + unsigned(u64(v))
	}
	return r
}
`, main_())
}
@(test) boolean_chains_test_the_comparison_directly :: proc(t: ^testing.T) {



opt_level :: "none"

chain :: proc(a, b: int, p: ^bool) -> int {
	r := 0
	if a < b && b != 7 do r += 1
	if !(a == b) do r += 2
	if p^ && a > 3 do r += 4
	c := a < b
	d := !c
	if d == false do r += 8
	if (a > 0) == (b > 0) do r += 16
	if (a != 0) != c do r += 32
	if c && !(b == 3) || a == 5 do r += 64
	return r
}

main_ :: proc() -> int {
	t := true
	f := false
	r := 0
	// COMPILER BUG: on wasm the inner backedge re-enters the outer loop and
	// reruns the inner initializer, so nested loops never terminate.
	// for a := -2; a <= 8; a += 1 {
	// 	for b := -2; b <= 8; b += 1 {
	for k := 0; k < 121; k += 1 {
		a := k / 11 - 2
		b := k % 11 - 2
		r = r * 7 + chain(a, b, &t)
		r = r * 7 + chain(a, b, &f)
	}
	return r
}

run_test(t, `boolean_chains_test_the_comparison_directly`, `
package main

opt_level :: "none"

chain :: proc(a, b: int, p: ^bool) -> int {
	r := 0
	if a < b && b != 7 do r += 1
	if !(a == b) do r += 2
	if p^ && a > 3 do r += 4
	c := a < b
	d := !c
	if d == false do r += 8
	if (a > 0) == (b > 0) do r += 16
	if (a != 0) != c do r += 32
	if c && !(b == 3) || a == 5 do r += 64
	return r
}

main :: proc() -> int {
	t := true
	f := false
	r := 0
	// COMPILER BUG: on wasm the inner backedge re-enters the outer loop and
	// reruns the inner initializer, so nested loops never terminate.
	// for a := -2; a <= 8; a += 1 {
	// 	for b := -2; b <= 8; b += 1 {
	for k := 0; k < 121; k += 1 {
		a := k / 11 - 2
		b := k % 11 - 2
		r = r * 7 + chain(a, b, &t)
		r = r * 7 + chain(a, b, &f)
	}
	return r
}
`, main_())
}
@(test) byte_lane_equality_masks_and_their_lowest_bits :: proc(t: ^testing.T) {



opt_level :: "none"

V :: #simd[16]u8

bits :: proc(h: V, n: u8) -> int {
	mask := intrinsics.simd_lanes_eq(h, V(n))
	// COMPILER BUG: arm64 has no lowering for extracting the most significant bits.
	// msbs := int(transmute(u16)intrinsics.simd_extract_msbs(mask))
	return int(transmute(u16)intrinsics.simd_extract_lsbs(mask))
}

// COMPILER BUG: nested loops never terminate on wasm, so the lanes are walked
// the way bac's simd_iter_next does it, in a single loop.
// for h, i in hs {
// 	m := transmute(u16)intrinsics.simd_extract_lsbs(intrinsics.simd_lanes_eq(h, V(n)))
// 	for m != 0 {
first_lanes :: proc(hs: []V, n: u8) -> int {
	r := 0
	i := 0
	m: u16 = 0
	for {
		if m != 0 {
			r = r * 31 + (i - 1) * 16 + int(intrinsics.count_trailing_zeros(m))
			m &= m - 1
		} else if i < len(hs) {
			m = transmute(u16)intrinsics.simd_extract_lsbs(intrinsics.simd_lanes_eq(hs[i], V(n)))
			i += 1
		} else {
			break
		}
	}
	return r
}

main_ :: proc() -> int {
	bytes := [4][16]u8{
		{7, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15},
		{0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 7},
		{7, 7, 0x80, 7, 0xff, 7, 6, 7, 0x87, 9, 7, 11, 12, 7, 14, 7},
		{0, 1, 2, 3, 4, 5, 6, 0x80, 8, 9, 10, 11, 12, 13, 14, 0xff},
	}
	hs: [4]V
	for i := 0; i < 4; i += 1 {
		hs[i] = transmute(V)bytes[i]
	}
	needles := [5]u8{7, 0x80, 0xff, 0, 200}
	r := 0
	for k := 0; k < 20; k += 1 {
		r = r * 5 + bits(hs[k / 5], needles[k % 5])
	}
	// COMPILER BUG: inlining first_lanes into a loop nests the loops again.
	// for n in needles {
	// 	r = r * 5 + first_lanes(hs[:], n)
	// }
	r = r * 5 + first_lanes(hs[:], 7)
	r = r * 5 + first_lanes(hs[:], 0x80)
	r = r * 5 + first_lanes(hs[:], 0xff)
	r = r * 5 + first_lanes(hs[:], 0)
	r = r * 5 + first_lanes(hs[:], 200)
	return r
}

run_test(t, `byte_lane_equality_masks_and_their_lowest_bits`, `
package main

opt_level :: "none"

V :: #simd[16]u8

bits :: proc(h: V, n: u8) -> int {
	mask := intrinsics.simd_lanes_eq(h, V(n))
	// COMPILER BUG: arm64 has no lowering for extracting the most significant bits.
	// msbs := int(transmute(u16)intrinsics.simd_extract_msbs(mask))
	return int(transmute(u16)intrinsics.simd_extract_lsbs(mask))
}

// COMPILER BUG: nested loops never terminate on wasm, so the lanes are walked
// the way bac's simd_iter_next does it, in a single loop.
// for h, i in hs {
// 	m := transmute(u16)intrinsics.simd_extract_lsbs(intrinsics.simd_lanes_eq(h, V(n)))
// 	for m != 0 {
first_lanes :: proc(hs: []V, n: u8) -> int {
	r := 0
	i := 0
	m: u16 = 0
	for {
		if m != 0 {
			r = r * 31 + (i - 1) * 16 + int(intrinsics.count_trailing_zeros(m))
			m &= m - 1
		} else if i < len(hs) {
			m = transmute(u16)intrinsics.simd_extract_lsbs(intrinsics.simd_lanes_eq(hs[i], V(n)))
			i += 1
		} else {
			break
		}
	}
	return r
}

main :: proc() -> int {
	bytes := [4][16]u8{
		{7, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15},
		{0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 7},
		{7, 7, 0x80, 7, 0xff, 7, 6, 7, 0x87, 9, 7, 11, 12, 7, 14, 7},
		{0, 1, 2, 3, 4, 5, 6, 0x80, 8, 9, 10, 11, 12, 13, 14, 0xff},
	}
	hs: [4]V
	for i := 0; i < 4; i += 1 {
		hs[i] = transmute(V)bytes[i]
	}
	needles := [5]u8{7, 0x80, 0xff, 0, 200}
	r := 0
	for k := 0; k < 20; k += 1 {
		r = r * 5 + bits(hs[k / 5], needles[k % 5])
	}
	// COMPILER BUG: inlining first_lanes into a loop nests the loops again.
	// for n in needles {
	// 	r = r * 5 + first_lanes(hs[:], n)
	// }
	r = r * 5 + first_lanes(hs[:], 7)
	r = r * 5 + first_lanes(hs[:], 0x80)
	r = r * 5 + first_lanes(hs[:], 0xff)
	r = r * 5 + first_lanes(hs[:], 0)
	r = r * 5 + first_lanes(hs[:], 200)
	return r
}
`, main_())
}
@(test) mixed_width_shift_counts :: proc(t: ^testing.T) {



opt_level :: "none"

shifts :: proc(x: $T, n: $C) -> int {
	return int(x << uint(n)) ~ int(x >> uint(n))
}

main_ :: proc() -> int {
	r := shifts(u64(165), u8(7)) +
	       shifts(i64(-85), u8(65)) +
	       shifts(u32(42405), u16(31)) +
	       shifts(i32(-21845), u16(65535)) +
	       shifts(u64(2779096485), u32(63)) +
	       shifts(i64(-1431655765), u32(64)) +
	       shifts(u64(165), u64((1 << 32) + 1)) +
	       shifts(i64(-85), u64((1 << 32) + 1)) +
	       shifts(u64(165), u64(4294967296)) +
	       shifts(i64(-85), u64(18446744073709551615))
	return r
}

run_test(t, `mixed_width_shift_counts`, `
package main

opt_level :: "none"

shifts :: proc(x: $T, n: $C) -> int {
	return int(x << uint(n)) ~ int(x >> uint(n))
}

main :: proc() -> int {
	r := shifts(u64(165), u8(7)) +
	       shifts(i64(-85), u8(65)) +
	       shifts(u32(42405), u16(31)) +
	       shifts(i32(-21845), u16(65535)) +
	       shifts(u64(2779096485), u32(63)) +
	       shifts(i64(-1431655765), u32(64)) +
	       shifts(u64(165), u64((1 << 32) + 1)) +
	       shifts(i64(-85), u64((1 << 32) + 1)) +
	       shifts(u64(165), u64(4294967296)) +
	       shifts(i64(-85), u64(18446744073709551615))
	return r
}
`, main_())
}
@(test) u64_to_f64_conversion_uses_signed_cvtsi2sd :: proc(t: ^testing.T) {



opt_level :: "none"

id :: proc(x: $T) -> T {return x}

main_ :: proc() -> int {
	c := id(u64(18446744073709551615))
	return int(f64(c) / 1e18)
}

run_test(t, `u64_to_f64_conversion_uses_signed_cvtsi2sd`, `
package main

opt_level :: "none"

id :: proc(x: $T) -> T {return x}

main :: proc() -> int {
	c := id(u64(18446744073709551615))
	return int(f64(c) / 1e18)
}
`, main_())
}
@(test) f64_to_u32_conversion_uses_signed_cvttsd2si :: proc(t: ^testing.T) {



opt_level :: "none"

id :: proc(x: $T) -> T {return x}

main_ :: proc() -> int {
	d := id(f64(4.0e9))
	return int(u32(d) / 1000000)
}

run_test(t, `f64_to_u32_conversion_uses_signed_cvttsd2si`, `
package main

opt_level :: "none"

id :: proc(x: $T) -> T {return x}

main :: proc() -> int {
	d := id(f64(4.0e9))
	return int(u32(d) / 1000000)
}
`, main_())
}
@(test) float_spill_to_spill_move_writes_8_bytes_below_the_slot :: proc(t: ^testing.T) {



opt_level :: "none"

src :: proc(x: f64) -> f64 {
	return x * 1.5 + 1.0
}

main_ :: proc() -> int {
	a := src(1)
	b := src(2)
	c := src(3)
	d := src(4)
	e := src(5)
	f := src(6)
	g := src(7)
	h := src(8)
	i := src(9)
	j := src(10)
	k := src(11)
	l := src(12)
	m := src(13)
	n := src(14)
	o := src(15)
	p := src(16)
	q := 0
	for {
		if q == 2 do break
		t := a
		a = b; b = c; c = d; d = e; e = f; f = g; g = h; h = i
		i = j; j = k; k = l; l = m; m = n; n = o; o = p; p = t
		q += 1
	}
	return int(a + b*2 + c*3 + d*4 + e*5 + f*6 + g*7 + h*8 + i*9 + j*10 + k*11 + l*12 + m*13 + n*14 + o*15 + p*16) % 241
}

run_test(t, `float_spill_to_spill_move_writes_8_bytes_below_the_slot`, `
package main

opt_level :: "none"

src :: proc(x: f64) -> f64 {
	return x * 1.5 + 1.0
}

main :: proc() -> int {
	a := src(1)
	b := src(2)
	c := src(3)
	d := src(4)
	e := src(5)
	f := src(6)
	g := src(7)
	h := src(8)
	i := src(9)
	j := src(10)
	k := src(11)
	l := src(12)
	m := src(13)
	n := src(14)
	o := src(15)
	p := src(16)
	q := 0
	for {
		if q == 2 do break
		t := a
		a = b; b = c; c = d; d = e; e = f; f = g; g = h; h = i
		i = j; j = k; k = l; l = m; m = n; n = o; o = p; p = t
		q += 1
	}
	return int(a + b*2 + c*3 + d*4 + e*5 + f*6 + g*7 + h*8 + i*9 + j*10 + k*11 + l*12 + m*13 + n*14 + o*15 + p*16) % 241
}
`, main_())
}
@(test) float_compare_against_indexed_memory_drops_REX_X :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	@(static)
	garr: [8]f64
	@(static)
	gi: [12]int

	i := 0
	for {
		if i == 8 do break
		garr[i] = f64(i)
		i += 1
	}
	a0 := gi[0]
	a1 := gi[1]
	a2 := gi[2]
	a3 := gi[3]
	a4 := gi[4]
	a5 := gi[5]
	a6 := gi[6]
	a7 := gi[7]
	a8 := gi[8]
	a9 := gi[9]
	x := f64(3.5)
	r := 0
	j := 0
	for {
		if j == 8 do break
		if x > garr[j] do r += 1
		j += 1
	}
	return r + a0 + a1 + a2 + a3 + a4 + a5 + a6 + a7 + a8 + a9
}

run_test(t, `float_compare_against_indexed_memory_drops_REX_X`, `
package main

opt_level :: "none"

main :: proc() -> int {
	@(static)
	garr: [8]f64
	@(static)
	gi: [12]int

	i := 0
	for {
		if i == 8 do break
		garr[i] = f64(i)
		i += 1
	}
	a0 := gi[0]
	a1 := gi[1]
	a2 := gi[2]
	a3 := gi[3]
	a4 := gi[4]
	a5 := gi[5]
	a6 := gi[6]
	a7 := gi[7]
	a8 := gi[8]
	a9 := gi[9]
	x := f64(3.5)
	r := 0
	j := 0
	for {
		if j == 8 do break
		if x > garr[j] do r += 1
		j += 1
	}
	return r + a0 + a1 + a2 + a3 + a4 + a5 + a6 + a7 + a8 + a9
}
`, main_())
}
@(test) regalloc_split_cleanup_removes_wrong_phi_from_schedule :: proc(t: ^testing.T) {



opt_level :: "none"

opaque :: proc(x: int) -> int {
	return x * 3 + 1
}

main_ :: proc() -> int {
	v0 := 1
	v1 := 2
	v2 := 3
	v3 := 4
	v4 := 5
	v5 := 6
	v6 := 7
	v7 := 8
	i := 0
	for {
		if i == 5 do break
		i += 1
		t := opaque(v0 + i)
		v0 = v0 + v1 + t
		v1 = v1 + v2 + t
		v2 = v2 + v3 + t
		v3 = v3 + v4 + t
		v4 = v4 + v5 + t
		v5 = v5 + v6 + t
		v6 = v6 + v7 + t
		v7 = v7 + v0 + t
	}
	return (v0 + v1 * 2 + v2 * 3 + v3 * 4 + v4 * 5 + v5 * 6 + v6 * 7 + v7 * 8) % 251
}

run_test(t, `regalloc_split_cleanup_removes_wrong_phi_from_schedule`, `
package main

opt_level :: "none"

opaque :: proc(x: int) -> int {
	return x * 3 + 1
}

main :: proc() -> int {
	v0 := 1
	v1 := 2
	v2 := 3
	v3 := 4
	v4 := 5
	v5 := 6
	v6 := 7
	v7 := 8
	i := 0
	for {
		if i == 5 do break
		i += 1
		t := opaque(v0 + i)
		v0 = v0 + v1 + t
		v1 = v1 + v2 + t
		v2 = v2 + v3 + t
		v3 = v3 + v4 + t
		v4 = v4 + v5 + t
		v5 = v5 + v6 + t
		v6 = v6 + v7 + t
		v7 = v7 + v0 + t
	}
	return (v0 + v1 * 2 + v2 * 3 + v3 * 4 + v4 * 5 + v5 * 6 + v6 * 7 + v7 * 8) % 251
}
`, main_())
}
@(test) too_many_loop_carried_values_panics_regalloc :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	v1 := 1
	v2 := 2
	v3 := 3
	v4 := 4
	v5 := 5
	v6 := 6
	v7 := 7
	v8 := 8
	v9 := 9
	v10 := 10
	v11 := 11
	v12 := 12
	v13 := 13
	v14 := 14
	v15 := 15
	i := 0
	for {
		if i == 7 do break
		i += 1
		v1 = v1 + v2
		v2 = v2 ~ v3
		v3 = v3 + v4
		v4 = v4 ~ v5
		v5 = v5 + v6
		v6 = v6 ~ v7
		v7 = v7 + v8
		v8 = v8 ~ v9
		v9 = v9 + v10
		v10 = v10 ~ v11
		v11 = v11 + v12
		v12 = v12 ~ v13
		v13 = v13 + v14
		v14 = v14 ~ v15
		v15 = v15 ~ v1
	}
	r := 0
	r += v1 * 1
	r += v2 * 2
	r += v3 * 3
	r += v4 * 4
	r += v5 * 5
	r += v6 * 6
	r += v7 * 7
	r += v8 * 8
	r += v9 * 9
	r += v10 * 10
	r += v11 * 11
	r += v12 * 12
	r += v13 * 13
	r += v14 * 14
	r += v15 * 15
	return r % 251
}

run_test(t, `too_many_loop_carried_values_panics_regalloc`, `
package main

opt_level :: "none"

main :: proc() -> int {
	v1 := 1
	v2 := 2
	v3 := 3
	v4 := 4
	v5 := 5
	v6 := 6
	v7 := 7
	v8 := 8
	v9 := 9
	v10 := 10
	v11 := 11
	v12 := 12
	v13 := 13
	v14 := 14
	v15 := 15
	i := 0
	for {
		if i == 7 do break
		i += 1
		v1 = v1 + v2
		v2 = v2 ~ v3
		v3 = v3 + v4
		v4 = v4 ~ v5
		v5 = v5 + v6
		v6 = v6 ~ v7
		v7 = v7 + v8
		v8 = v8 ~ v9
		v9 = v9 + v10
		v10 = v10 ~ v11
		v11 = v11 + v12
		v12 = v12 ~ v13
		v13 = v13 + v14
		v14 = v14 ~ v15
		v15 = v15 ~ v1
	}
	r := 0
	r += v1 * 1
	r += v2 * 2
	r += v3 * 3
	r += v4 * 4
	r += v5 * 5
	r += v6 * 6
	r += v7 * 7
	r += v8 * 8
	r += v9 * 9
	r += v10 * 10
	r += v11 * 11
	r += v12 * 12
	r += v13 * 13
	r += v14 * 14
	r += v15 * 15
	return r % 251
}
`, main_())
}
@(test) loop_variable_only_written_inside_loop_keeps_pre_loop_value :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	v4 := 42
	c := 0
	for {
		if c == 3 do break
		c += 1
		v4 = c + 7
	}
	return v4
}

run_test(t, `loop_variable_only_written_inside_loop_keeps_pre_loop_value`, `
package main

opt_level :: "none"

main :: proc() -> int {
	v4 := 42
	c := 0
	for {
		if c == 3 do break
		c += 1
		v4 = c + 7
	}
	return v4
}
`, main_())
}
@(test) regalloc_coalescing_merges_interfering_live_ranges :: proc(t: ^testing.T) {



opt_level :: "moderate"
opaque :: proc(x: int, y: int) -> int {
	return (x * 3 + y * 5 + 1) & 0xffff
}
main_ :: proc() -> int {
	v0 := 25
	v1 := 49
	v2 := 33
	v3 := 22
	v4 := 34
	v5 := 13
	v6 := 6
	v7 := 19
	v8 := 16
	v9 := 23
	v10 := 1
	v11 := 25
	v12 := 41
	v13 := 13
	c1 := 0
	for {
		if c1 == 5 do break
		c1 += 1
		v2, v4, v13, v5, v6, v3 = v4, v13, v5, v6, v3, v2
		v6 = (v6 * ((v13 | v1))) & 0xffff
		v6, v1, v7 = v1, v7, v6
	}
	c2 := 0
	for {
		if c2 == 5 do break
		c2 += 1
		v6 = (v6 * ((v0 - v5))) & 0xffff
		c3 := 0
		for {
			if c3 == 2 do break
			c3 += 1
			v10, v1, v5, v11, v4, v13 = v1, v5, v11, v4, v13, v10
			v4 = (v4 - ((v7 << uint(v0 & 7)))) & 0xffff
		}
		v12, v1, v8, v4, v13 = v1, v8, v4, v13, v12
		v13 = (v13 * ((v13 - v10))) & 0xffff
		v6 = (v6 & ((v8 >> uint(v9 & 7)))) & 0xffff
	}
	v5 = (v5 + ((v5 / (v1 & 7 + 1)))) & 0xffff
	r := 0
	r += v1 * 2
	r += v2 * 3
	r += v3 * 4
	r += v4 * 5
	r += v5 * 6
	r += v6 * 7
	r += v7 * 8
	r += v8 * 9
	r += v9 * 10
	r += v10 * 11
	r += v11 * 12
	r += v12 * 13
	r += v13 * 14
	return r % 251
}

run_test(t, `regalloc_coalescing_merges_interfering_live_ranges`, `
package main

opt_level :: "moderate"
opaque :: proc(x: int, y: int) -> int {
	return (x * 3 + y * 5 + 1) & 0xffff
}
main :: proc() -> int {
	v0 := 25
	v1 := 49
	v2 := 33
	v3 := 22
	v4 := 34
	v5 := 13
	v6 := 6
	v7 := 19
	v8 := 16
	v9 := 23
	v10 := 1
	v11 := 25
	v12 := 41
	v13 := 13
	c1 := 0
	for {
		if c1 == 5 do break
		c1 += 1
		v2, v4, v13, v5, v6, v3 = v4, v13, v5, v6, v3, v2
		v6 = (v6 * ((v13 | v1))) & 0xffff
		v6, v1, v7 = v1, v7, v6
	}
	c2 := 0
	for {
		if c2 == 5 do break
		c2 += 1
		v6 = (v6 * ((v0 - v5))) & 0xffff
		c3 := 0
		for {
			if c3 == 2 do break
			c3 += 1
			v10, v1, v5, v11, v4, v13 = v1, v5, v11, v4, v13, v10
			v4 = (v4 - ((v7 << uint(v0 & 7)))) & 0xffff
		}
		v12, v1, v8, v4, v13 = v1, v8, v4, v13, v12
		v13 = (v13 * ((v13 - v10))) & 0xffff
		v6 = (v6 & ((v8 >> uint(v9 & 7)))) & 0xffff
	}
	v5 = (v5 + ((v5 / (v1 & 7 + 1)))) & 0xffff
	r := 0
	r += v1 * 2
	r += v2 * 3
	r += v3 * 4
	r += v4 * 5
	r += v5 * 6
	r += v6 * 7
	r += v7 * 8
	r += v8 * 9
	r += v9 * 10
	r += v10 * 11
	r += v11 * 12
	r += v12 * 13
	r += v13 * 14
	return r % 251
}
`, main_())
}
@(test) loop_write_only_variable_lost_on_early_break :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	b := 2
	i := 0
	for {
		i += 1
		if i > 1 do break
		b = 5
	}
	return b + 100
}

run_test(t, `loop_write_only_variable_lost_on_early_break`, `
package main

opt_level :: "none"

main :: proc() -> int {
	b := 2
	i := 0
	for {
		i += 1
		if i > 1 do break
		b = 5
	}
	return b + 100
}
`, main_())
}
@(test) break_inside_switch_case_exits_the_enclosing_loop :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	s := 0
	i := 0
	for {
		i += 1
		if i > 3 do break
		switch i {
		case 1:
			s += 1
			break
		case:
			s += 2
		}
		s += 10
	}
	return s
}

run_test(t, `break_inside_switch_case_exits_the_enclosing_loop`, `
package main

opt_level :: "none"

main :: proc() -> int {
	s := 0
	i := 0
	for {
		i += 1
		if i > 3 do break
		switch i {
		case 1:
			s += 1
			break
		case:
			s += 2
		}
		s += 10
	}
	return s
}
`, main_())
}
@(test) switch_break_labels_and_continue_target_the_correct_scope :: proc(t: ^testing.T) {



V :: union {int, bool}

standalone :: proc(n: int) -> int {
	s := 0
	switch n {
	case 1:
		return 100
	case:
		tmp := 4
		s = tmp
		break
	}
	return s
}

typed :: proc(v: V) -> int {
	s := 0
	switch x in v {
	case int:
		tmp := x
		s = tmp
		break
	case bool:
		return 100
	}
	return s
}

main_ :: proc() -> int {
	s := 0
	i := 0
	Outer: for {
		i += 1
		if i > 4 do break
		Pick: switch i {
		case 1:
			tmp := 20
			switch i {
			case 1:
				s += tmp
				break
			case:
				s += 100
			}
			s += 2
			break Pick
		case 2:
			continue
		case 3:
			break Outer
		case:
			s += 100
		}
		s += 1
	}
	v: V = 7
	return s + standalone(0) + typed(v)
}

run_test(t, `switch_break_labels_and_continue_target_the_correct_scope`, `
package main

V :: union {int, bool}

standalone :: proc(n: int) -> int {
	s := 0
	switch n {
	case 1:
		return 100
	case:
		tmp := 4
		s = tmp
		break
	}
	return s
}

typed :: proc(v: V) -> int {
	s := 0
	switch x in v {
	case int:
		tmp := x
		s = tmp
		break
	case bool:
		return 100
	}
	return s
}

main :: proc() -> int {
	s := 0
	i := 0
	Outer: for {
		i += 1
		if i > 4 do break
		Pick: switch i {
		case 1:
			tmp := 20
			switch i {
			case 1:
				s += tmp
				break
			case:
				s += 100
			}
			s += 2
			break Pick
		case 2:
			continue
		case 3:
			break Outer
		case:
			s += 100
		}
		s += 1
	}
	v: V = 7
	return s + standalone(0) + typed(v)
}
`, main_())
}
@(test) fail_switch_fallthrough_is_unsupported :: proc(t: ^testing.T) {
run_test(t, `fail_switch_fallthrough_is_unsupported`, `
package main

main :: proc() -> int {
	switch 1 {
	case 1:
		fallthrough
	case:
	}
	return 0
}
`, 0)
}
@(test) signed_constant_folding_on_narrowed_integers :: proc(t: ^testing.T) {



opt_level :: "mininal"

main_ :: proc() -> int {
	a: i64 = -8
	b := i32(a)
	r := 0
	if b < 0 do r += 1
	if b > 5 do r += 2
	if (b >> 1) == -4 do r += 16
	r += int(b % 3)
	return r + 100
}

run_test(t, `signed_constant_folding_on_narrowed_integers`, `
package main

opt_level :: "mininal"

main :: proc() -> int {
	a: i64 = -8
	b := i32(a)
	r := 0
	if b < 0 do r += 1
	if b > 5 do r += 2
	if (b >> 1) == -4 do r += 16
	r += int(b % 3)
	return r + 100
}
`, main_())
}
@(test) f32_demotion_of_a_constant_does_not_round :: proc(t: ^testing.T) {



opt_level :: "mininal"

main_ :: proc() -> int {
	x: f64 = 0.1
	y := f32(x)
	z := f64(y)
	return int((z - 0.1) * 1e18) % 251
}

run_test(t, `f32_demotion_of_a_constant_does_not_round`, `
package main

opt_level :: "mininal"

main :: proc() -> int {
	x: f64 = 0.1
	y := f32(x)
	z := f64(y)
	return int((z - 0.1) * 1e18) % 251
}
`, main_())
}
@(test) zero_init_slot_splitting_index_out_of_range :: proc(t: ^testing.T) {



opt_level :: "moderate"

S :: struct {
	a: [4]int,
	m: int,
	b: [4]int,
}

main_ :: proc() -> int {
	x := S{}
	x.m = 5
	return x.a[0] + x.m + x.b[3] + 10
}

run_test(t, `zero_init_slot_splitting_index_out_of_range`, `
package main

opt_level :: "moderate"

S :: struct {
	a: [4]int,
	m: int,
	b: [4]int,
}

main :: proc() -> int {
	x := S{}
	x.m = 5
	return x.a[0] + x.m + x.b[3] + 10
}
`, main_())
}
@(test) zero_init_only_partially_zeroes_non_power_of_two_run :: proc(t: ^testing.T) {



opt_level :: "aggresive"

S :: struct {
	a: [3]int,
	m: int,
	b: [2]int,
}

dirty :: proc() -> int {
	junk: [64]int
	i := 0
	for {
		if i >= 64 do break
		junk[i] = 0x55
		i += 1
	}
	return junk[3]
}

main_ :: proc() -> int {
	d := dirty()
	x := S{}
	x.m = 5
	s := x.a[0] + x.a[1] + x.a[2] + x.m + x.b[0] + x.b[1]
	return (s + d) % 251
}

run_test(t, `zero_init_only_partially_zeroes_non_power_of_two_run`, `
package main

opt_level :: "aggresive"

S :: struct {
	a: [3]int,
	m: int,
	b: [2]int,
}

dirty :: proc() -> int {
	junk: [64]int
	i := 0
	for {
		if i >= 64 do break
		junk[i] = 0x55
		i += 1
	}
	return junk[3]
}

main :: proc() -> int {
	d := dirty()
	x := S{}
	x.m = 5
	s := x.a[0] + x.a[1] + x.a[2] + x.m + x.b[0] + x.b[1]
	return (s + d) % 251
}
`, main_())
}
@(test) short_circuit_and_or_crashes_the_compiler :: proc(t: ^testing.T) {



opt_level :: "none"

main_ :: proc() -> int {
	r := 3
	x := 0
	if r > 0 && r < 5 do x += 1
	return x + 10
}

run_test(t, `short_circuit_and_or_crashes_the_compiler`, `
package main

opt_level :: "none"

main :: proc() -> int {
	r := 3
	x := 0
	if r > 0 && r < 5 do x += 1
	return x + 10
}
`, main_())
}
@(test) short_circuit_expressions_preserve_side_effects :: proc(t: ^testing.T) {



bump :: proc(p: ^int, value: bool) -> bool {
	p^ += 1
	return value
}

main_ :: proc() -> int {
	n := 0
	r := 0
	if false && bump(&n, true) do r += 100
	if true || bump(&n, false) do r += 1
	if true && bump(&n, true) do r += 2
	if false || bump(&n, true) do r += 4
	x := bump(&n, false) && bump(&n, true)
	y := bump(&n, true) || bump(&n, false)
	z := (bump(&n, false) || bump(&n, true)) && bump(&n, true)
	if !x && y && z do r += 8
	return r + n * 10
}

run_test(t, `short_circuit_expressions_preserve_side_effects`, `
package main

bump :: proc(p: ^int, value: bool) -> bool {
	p^ += 1
	return value
}

main :: proc() -> int {
	n := 0
	r := 0
	if false && bump(&n, true) do r += 100
	if true || bump(&n, false) do r += 1
	if true && bump(&n, true) do r += 2
	if false || bump(&n, true) do r += 4
	x := bump(&n, false) && bump(&n, true)
	y := bump(&n, true) || bump(&n, false)
	z := (bump(&n, false) || bump(&n, true)) && bump(&n, true)
	if !x && y && z do r += 8
	return r + n * 10
}
`, main_())
}
@(test) load_forwarding_past_overlapping_store_of_different_size :: proc(t: ^testing.T) {



opt_level :: "moderate"

main_ :: proc() -> int {
	arr: [16]u8
	p := transmute(^u64)&arr[0]
	p^ = 0
	arr[4] = 1
	return int(p^ % 251)
}

run_test(t, `load_forwarding_past_overlapping_store_of_different_size`, `
package main

opt_level :: "moderate"

main :: proc() -> int {
	arr: [16]u8
	p := transmute(^u64)&arr[0]
	p^ = 0
	arr[4] = 1
	return int(p^ % 251)
}
`, main_())
}
@(test) memopt_renames_local_with_mismatched_access_sizes :: proc(t: ^testing.T) {



opt_level :: "all"

main_ :: proc() -> int {
	x: u64 = 0x1234
	p := transmute(^u8)&x
	return int(p^) % 251
}

run_test(t, `memopt_renames_local_with_mismatched_access_sizes`, `
package main

opt_level :: "all"

main :: proc() -> int {
	x: u64 = 0x1234
	p := transmute(^u8)&x
	return int(p^) % 251
}
`, main_())
}
@(test) memopt_narrow_store_into_wide_slot :: proc(t: ^testing.T) {



opt_level :: "all"

main_ :: proc() -> int {
	x: u64 = 0x1234
	p := transmute(^u8)&x
	p^ = 3
	return int(x % 251)
}

run_test(t, `memopt_narrow_store_into_wide_slot`, `
package main

opt_level :: "all"

main :: proc() -> int {
	x: u64 = 0x1234
	p := transmute(^u8)&x
	p^ = 3
	return int(x % 251)
}
`, main_())
}
@(test) load_forwarding_does_not_reach_a_peephole_fixpoint :: proc(t: ^testing.T) {



opt_level :: "moderate"

main_ :: proc() -> int {
	arr: [3]int
	arr[2] = arr[1]
	arr[1] = arr[0]
	return arr[2]
}

run_test(t, `load_forwarding_does_not_reach_a_peephole_fixpoint`, `
package main

opt_level :: "moderate"

main :: proc() -> int {
	arr: [3]int
	arr[2] = arr[1]
	arr[1] = arr[0]
	return arr[2]
}
`, main_())
}
@(test) fail_type_mismatches :: proc(t: ^testing.T) {
run_test(t, `fail_type_mismatches`, `
package main

Foo :: struct {
	a: int,
	b: f32,
}

takes_int :: proc(a: int) -> int {
	return a
}

main :: proc() -> int {
	a: int = "hello"
	b: f32 = takes_int(1)
	c := takes_int("nope")
	d := takes_int()
	e := takes_int(1, 2)
	f: Foo = {a = "x", c = 1}
	g := f.missing
	return b
}
`, 0)
}
@(test) fail_undeclared_names :: proc(t: ^testing.T) {
run_test(t, `fail_undeclared_names`, `
package main

main :: proc() -> int {
	x := undefined_thing
	y: NotAType = 0
	z := undefined_proc(1)
	w := x + y + z
	return 0
}
`, 0)
}
@(test) fail_bad_control_flow :: proc(t: ^testing.T) {
run_test(t, `fail_bad_control_flow`, `
package main

main :: proc() -> int {
	s := "not a bool"
	if s {
	}

	n := 1
	for v in n {
	}

	for i := 0; i < 10; i += 1 {
	}

	return 0
}
`, 0)
}
@(test) fail_bad_operands :: proc(t: ^testing.T) {
run_test(t, `fail_bad_operands`, `
package main

main :: proc() -> int {
	a := 1
	b := a[0]
	c := a[1:2]
	d := a^
	e := transmute(i32)a
	f := !a
	g := a + "str"
	return 0
}
`, 0)
}
@(test) fail_bad_enums_and_unions :: proc(t: ^testing.T) {
run_test(t, `fail_bad_enums_and_unions`, `
package main

En :: enum {
	A,
	B,
}

Un :: union {
	int,
	f32,
}

main :: proc() -> int {
	e := En.C
	f: En = .D
	u: Un = "str"
	v := u.(bool)
	w := 1
	switch x in w {
	case int:
	}
	switch y in u {
	case bool:
	}
	return 0
}
`, 0)
}
@(test) fail_recursive_types_by_value :: proc(t: ^testing.T) {
run_test(t, `fail_recursive_types_by_value`, `
package main

Direct :: struct {
	d: Direct,
}

Through_Union :: struct {
	x: int,
	u: Variant,
}

Variant :: union {
	Through_Union,
}

Linked :: struct {
	next: ^Linked,
	v:    int,
}

main :: proc() -> int {
	Local :: struct {
		l: [2]Local,
	}
	l: Linked
	return size_of(Linked) + l.v
}
`, 0)
}
@(test) fail_bad_generics :: proc(t: ^testing.T) {
run_test(t, `fail_bad_generics`, `
package main

Vec :: struct($T: typeid) {
	x: T,
}

sum :: proc(a: $T, b: T) -> T {
	return a + b
}

main :: proc() -> int {
	v: Vec(int, f32)
	s := sum(1, "two")
	t := sum(1)
	return 0
}
`, 0)
}
@(test) size_of_check :: proc(t: ^testing.T) {



Stru :: struct {
    v: int    
}

main_ :: proc() -> int {
    return 69 + size_of(Stru)
}

run_test(t, `size_of_check`, `
package main

Stru :: struct {
    v: int    
}

main :: proc() -> int {
    return 69 + size_of(Stru)
}
`, main_())
}
@(test) fail_bad_returns_and_builtins :: proc(t: ^testing.T) {
run_test(t, `fail_bad_returns_and_builtins`, `
package main

pair :: proc() -> (int, int) {
	return 1, 2
}

main :: proc() -> int {
	return 1, 2
}

other :: proc() -> int {
	a := len(1)
	b := raw_data(1)
	c := size_of()
	d, e, f := pair()
	g := 1(2)
	return 0
}
`, 0)
}
@(test) fail_bad_literals_and_types :: proc(t: ^testing.T) {
run_test(t, `fail_bad_literals_and_types`, `
package main

En :: enum {
	A = "no",
}

main :: proc() -> int {
	a: bool = 1.5
	b: string = 'c'
	c: [4]u8 = {1, 2, 3, 4, 5}
	d: #simd[3]u8
	e: #simd[2]u8
	f := nil
	g: ^int = nil
	h := g == nil
	i := En.A
	return 0
}
`, 0)
}
@(test) fail_unsupported_constructs :: proc(t: ^testing.T) {
run_test(t, `fail_unsupported_constructs`, `
package main

Bad :: struct {
	a, b: int,
}

two_names :: proc(a, b: int) -> int {
	return a
}

main :: proc() -> int {
	x := intrinsics.nonexistent(1)
	y := intrinsics(1)
	s := "str"
	z := s[s]
	w := cast(int)1
	v := +s
	switch r := 1; 2 {
	case:
	}
	return 0
}
`, 0)
}
@(test) fail_uninferable_polymorphism :: proc(t: ^testing.T) {
run_test(t, `fail_uninferable_polymorphism`, `
package main

only_ret :: proc(a: int) -> $T {
	return 0
}

main :: proc() -> int {
	return only_ret(1)
}
`, 0)
}
@(test) nested_ifs_with_identical_condition :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	@(static) v1 := 0
	g := v1

	if g == 1 do return 0
	if g == 1 do return 1

	g = v1
	for {
		if g == 0 do break
		if g == 0 do break
	}

	return 10
}

run_test(t, `nested_ifs_with_identical_condition`, `
package main

main :: proc() -> int {
	@(static) v1 := 0
	g := v1

	if g == 1 do return 0
	if g == 1 do return 1

	g = v1
	for {
		if g == 0 do break
		if g == 0 do break
	}

	return 10
}
`, main_())
}
@(test) empty_loops_get_killed :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	i := 0
	for {
		if i >= 10 do break
		i += 1
	}

	mem: [16]u8

	i = 0
	for {
		if i >= len(mem) do break
		mem[i] = 1
		i += 1
	}

	return 0
}

run_test(t, `empty_loops_get_killed`, `
package main

main :: proc() -> int {
	i := 0
	for {
		if i >= 10 do break
		i += 1
	}

	mem: [16]u8

	i = 0
	for {
		if i >= len(mem) do break
		mem[i] = 1
		i += 1
	}

	return 0
}
`, main_())
}
@(test) sccp_trivial :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	v := 1
	for {
		v = 2 - v
		if v == 1 do break
	}
	return v
}

run_test(t, `sccp_trivial`, `
package main

main :: proc() -> int {
	v := 1
	for {
		v = 2 - v
		if v == 1 do break
	}
	return v
}
`, main_())
}
@(test) sccp_more_interesting :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	x := 1;
	for {
		if x == 1 {
			x = 2 - x
		} else {
			x = 99
		}
		if x == 1 do break
	}
	return x
}

run_test(t, `sccp_more_interesting`, `
package main

main :: proc() -> int {
	x := 1;
	for {
		if x == 1 {
			x = 2 - x
		} else {
			x = 99
		}
		if x == 1 do break
	}
	return x
}
`, main_())
}
@(test) sccp_integer_range_folding :: proc(t: ^testing.T) {



check :: proc(x: int, flag: bool) -> int {
	a := x & 7
	b := 2
	if flag do b = 4
	r := 0
	if a + b < 12 do r += 1
	if a - b >= -4 do r += 2
	if a * b <= 28 do r += 4
	if a / b <= 3 do r += 8
	if a % b < 4 do r += 16
	if (a & b) <= 7 do r += 32
	if (a | b) <= 7 do r += 64
	if (a ~ b) <= 7 do r += 128
	if (a &~ b) <= 7 do r += 256
	if (a << uint(b)) <= 112 do r += 512
	if (a >> uint(b)) <= 1 do r += 1024
	if a < b do return r + a + 3
	return r + b + 5
}

main_ :: proc() -> int {
	@(static) seed := -9
	return (check(seed, true) + check(0, false) +
		check(127, true) + check(-128, false)) % 251
}

run_test(t, `sccp_integer_range_folding`, `
package main

check :: proc(x: int, flag: bool) -> int {
	a := x & 7
	b := 2
	if flag do b = 4
	r := 0
	if a + b < 12 do r += 1
	if a - b >= -4 do r += 2
	if a * b <= 28 do r += 4
	if a / b <= 3 do r += 8
	if a % b < 4 do r += 16
	if (a & b) <= 7 do r += 32
	if (a | b) <= 7 do r += 64
	if (a ~ b) <= 7 do r += 128
	if (a &~ b) <= 7 do r += 256
	if (a << uint(b)) <= 112 do r += 512
	if (a >> uint(b)) <= 1 do r += 1024
	if a < b do return r + a + 3
	return r + b + 5
}

main :: proc() -> int {
	@(static) seed := -9
	return (check(seed, true) + check(0, false) +
		check(127, true) + check(-128, false)) % 251
}
`, main_())
}
@(test) sccp_unsigned_range_folding :: proc(t: ^testing.T) {



check :: proc(x: u8, flag: bool) -> int {
	a := x | 128
	b: u8 = 2
	if flag do b = 4
	r := 0
	if a >= 128 do r += 1
	if a / b < 128 do r += 2
	if a % b < 4 do r += 4
	if (a >> 1) < 128 do r += 8
	if (a & 127) < 128 do r += 16
	if (a ~ 255) < 128 do r += 32
	if (a &~ 128) < 128 do r += 64
	if a > b do r += 128
	c := x & 7
	if flag do c = 255
	if c < 128 do r += 256
	return r + int(c / 2) + int(c % 3) + int(c >> 1)
}

main_ :: proc() -> int {
	@(static) seed: u8 = 255
	return (check(seed, true) + check(0, false) +
		check(127, false) + check(128, true)) % 251
}

run_test(t, `sccp_unsigned_range_folding`, `
package main

check :: proc(x: u8, flag: bool) -> int {
	a := x | 128
	b: u8 = 2
	if flag do b = 4
	r := 0
	if a >= 128 do r += 1
	if a / b < 128 do r += 2
	if a % b < 4 do r += 4
	if (a >> 1) < 128 do r += 8
	if (a & 127) < 128 do r += 16
	if (a ~ 255) < 128 do r += 32
	if (a &~ 128) < 128 do r += 64
	if a > b do r += 128
	c := x & 7
	if flag do c = 255
	if c < 128 do r += 256
	return r + int(c / 2) + int(c % 3) + int(c >> 1)
}

main :: proc() -> int {
	@(static) seed: u8 = 255
	return (check(seed, true) + check(0, false) +
		check(127, false) + check(128, true)) % 251
}
`, main_())
}
@(test) sccp_float_nan_folding :: proc(t: ^testing.T) {



check :: proc(a: $T, b: T) -> int {
	sum := a + b
	r := 0
	if sum == sum do r += 1
	if sum != sum do r += 2
	if sum < sum do r += 4
	if sum >= sum do r += 8
	return r
}

finite :: proc(flag: bool) -> int {
	a: f64 = 1
	if flag do a = 3
	if a == a do return 1
	return 0
}

run :: proc(zero: $T) -> int {
	inf := T(1) / zero
	nan := zero / zero
	return check(T(1), T(1)) + 3 * check(nan, T(1)) + 5 *
		check(inf, -inf) + 7 * check(inf, T(1))
}

main_ :: proc() -> int {
	@(static) zero: f64 = 0
	return (run(zero) + run(f32(zero)) + finite(zero == 0)) % 251
}

run_test(t, `sccp_float_nan_folding`, `
package main

check :: proc(a: $T, b: T) -> int {
	sum := a + b
	r := 0
	if sum == sum do r += 1
	if sum != sum do r += 2
	if sum < sum do r += 4
	if sum >= sum do r += 8
	return r
}

finite :: proc(flag: bool) -> int {
	a: f64 = 1
	if flag do a = 3
	if a == a do return 1
	return 0
}

run :: proc(zero: $T) -> int {
	inf := T(1) / zero
	nan := zero / zero
	return check(T(1), T(1)) + 3 * check(nan, T(1)) + 5 *
		check(inf, -inf) + 7 * check(inf, T(1))
}

main :: proc() -> int {
	@(static) zero: f64 = 0
	return (run(zero) + run(f32(zero)) + finite(zero == 0)) % 251
}
`, main_())
}
@(test) arm_negative_constant_preserves_zero_halfwords :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	@(static) expected: i64 = -0x100000000
	x: i64 = -0x100000000
	return int(x == expected)
}

run_test(t, `arm_negative_constant_preserves_zero_halfwords`, `
package main

main :: proc() -> int {
	@(static) expected: i64 = -0x100000000
	x: i64 = -0x100000000
	return int(x == expected)
}
`, main_())
}
@(test) wasm_u32_constant_uses_signed_i32_leb_encoding :: proc(t: ^testing.T) {



id :: proc(x: u32) -> u32 {
	return x
}

main_ :: proc() -> int {
	return int(id(0x80000001) & 255)
}

run_test(t, `wasm_u32_constant_uses_signed_i32_leb_encoding`, `
package main

id :: proc(x: u32) -> u32 {
	return x
}

main :: proc() -> int {
	return int(id(0x80000001) & 255)
}
`, main_())
}
@(test) memcpy_conversion_preserves_overlapping_loop_dependencies :: proc(t: ^testing.T) {



copy_forward :: proc(dst: [^]u8, src: [^]u8, n: int) {
	i := 0
	for {
		if i >= n do break
		dst[i] = src[i]
		i += 1
	}
}

main_ :: proc() -> int {
	a: [8]u8 = {1, 2, 3, 4, 5, 6, 7, 8}
	copy_forward(([^]u8)(&a[1]), ([^]u8)(&a[0]), 7)
	return int(a[7])
}

run_test(t, `memcpy_conversion_preserves_overlapping_loop_dependencies`, `
package main

copy_forward :: proc(dst: [^]u8, src: [^]u8, n: int) {
	i := 0
	for {
		if i >= n do break
		dst[i] = src[i]
		i += 1
	}
}

main :: proc() -> int {
	a: [8]u8 = {1, 2, 3, 4, 5, 6, 7, 8}
	copy_forward(([^]u8)(&a[1]), ([^]u8)(&a[0]), 7)
	return int(a[7])
}
`, main_())
}
@(test) count_trailing_zeros_examines_all_64_bits :: proc(t: ^testing.T) {



ctz :: proc(x: u64) -> int {
	return int(intrinsics.count_trailing_zeros(x))
}

main_ :: proc() -> int {
	return ctz(1099511627776)
}

run_test(t, `count_trailing_zeros_examines_all_64_bits`, `
package main

ctz :: proc(x: u64) -> int {
	return int(intrinsics.count_trailing_zeros(x))
}

main :: proc() -> int {
	return ctz(1099511627776)
}
`, main_())
}
@(test) count_trailing_zeros_of_a_narrow_zero_uses_its_own_width :: proc(t: ^testing.T) {



ctz :: proc(x: u8) -> int {
	return int(intrinsics.count_trailing_zeros(x))
}

main_ :: proc() -> int {
	return ctz(0)
}

run_test(t, `count_trailing_zeros_of_a_narrow_zero_uses_its_own_width`, `
package main

ctz :: proc(x: u8) -> int {
	return int(intrinsics.count_trailing_zeros(x))
}

main :: proc() -> int {
	return ctz(0)
}
`, main_())
}
@(test) count_ones_of_every_integer_width :: proc(t: ^testing.T) {



pc8 :: proc(a, b: u8) -> u8 {
	return intrinsics.count_ones(a + b)
}

pc16 :: proc(a, b: u16) -> u16 {
	return intrinsics.count_ones(a + b)
}

pc32 :: proc(x: u32) -> u32 {
	return intrinsics.count_ones(x)
}

pc64 :: proc(x: u64) -> u64 {
	return intrinsics.count_ones(x)
}

pci8 :: proc(x: i8) -> i8 {
	return intrinsics.count_ones(x)
}

pci16 :: proc(x: i16) -> i16 {
	return intrinsics.count_ones(x)
}

pci32 :: proc(x: i32) -> i32 {
	return intrinsics.count_ones(x)
}

pci64 :: proc(x: i64) -> i64 {
	return intrinsics.count_ones(x)
}

main_ :: proc() -> int {
	r := 0
	r = r * 65 + int(pc8(0xf0, 0x20))
	r = r * 65 + int(pc8(0xff, 0x00))
	r = r * 65 + int(pc8(0x00, 0x00))
	r = r * 65 + int(pc16(0xff00, 0x0200))
	r = r * 65 + int(pc16(0xffff, 0x0000))
	r = r * 65 + int(pc32(0x00000000))
	r = r * 65 + int(pc32(0xffffffff))
	r = r * 65 + int(pc32(0x80000001))
	r = r * 65 + int(pc64(0x0000000000000000))
	r = r * 65 + int(pc64(0xffffffffffffffff))
	r = r * 65 + int(pc64(0x8000000100000001))
	r = r * 65 + int(pci8(-0x01))
	r = r * 65 + int(pci8(-0x80))
	r = r * 65 + int(pci16(-0x01))
	r = r * 65 + int(pci16(-0x8000))
	r = r * 65 + int(pci32(-0x01))
	r = r * 65 + int(pci32(0x0f0f0f0f))
	r = r * 65 + int(pci64(-0x01))
	r = r * 65 + int(pci64(-0x7fffffffffffffff - 1))

	c8: u8 = 0xa5
	c64: u64 = 0xdeadbeefcafebabe
	ci16: i16 = -0x0100
	r = r * 65 + int(intrinsics.count_ones(c8))
	r = r * 65 + int(intrinsics.count_ones(c64))
	r = r * 65 + int(intrinsics.count_ones(ci16))
	return r
}

run_test(t, `count_ones_of_every_integer_width`, `
package main

pc8 :: proc(a, b: u8) -> u8 {
	return intrinsics.count_ones(a + b)
}

pc16 :: proc(a, b: u16) -> u16 {
	return intrinsics.count_ones(a + b)
}

pc32 :: proc(x: u32) -> u32 {
	return intrinsics.count_ones(x)
}

pc64 :: proc(x: u64) -> u64 {
	return intrinsics.count_ones(x)
}

pci8 :: proc(x: i8) -> i8 {
	return intrinsics.count_ones(x)
}

pci16 :: proc(x: i16) -> i16 {
	return intrinsics.count_ones(x)
}

pci32 :: proc(x: i32) -> i32 {
	return intrinsics.count_ones(x)
}

pci64 :: proc(x: i64) -> i64 {
	return intrinsics.count_ones(x)
}

main :: proc() -> int {
	r := 0
	r = r * 65 + int(pc8(0xf0, 0x20))
	r = r * 65 + int(pc8(0xff, 0x00))
	r = r * 65 + int(pc8(0x00, 0x00))
	r = r * 65 + int(pc16(0xff00, 0x0200))
	r = r * 65 + int(pc16(0xffff, 0x0000))
	r = r * 65 + int(pc32(0x00000000))
	r = r * 65 + int(pc32(0xffffffff))
	r = r * 65 + int(pc32(0x80000001))
	r = r * 65 + int(pc64(0x0000000000000000))
	r = r * 65 + int(pc64(0xffffffffffffffff))
	r = r * 65 + int(pc64(0x8000000100000001))
	r = r * 65 + int(pci8(-0x01))
	r = r * 65 + int(pci8(-0x80))
	r = r * 65 + int(pci16(-0x01))
	r = r * 65 + int(pci16(-0x8000))
	r = r * 65 + int(pci32(-0x01))
	r = r * 65 + int(pci32(0x0f0f0f0f))
	r = r * 65 + int(pci64(-0x01))
	r = r * 65 + int(pci64(-0x7fffffffffffffff - 1))

	c8: u8 = 0xa5
	c64: u64 = 0xdeadbeefcafebabe
	ci16: i16 = -0x0100
	r = r * 65 + int(intrinsics.count_ones(c8))
	r = r * 65 + int(intrinsics.count_ones(c64))
	r = r * 65 + int(intrinsics.count_ones(ci16))
	return r
}
`, main_())
}
@(test) simd_byte_mask_extracts_least_significant_bits :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	a: [16]u8 = {1, 0, 1, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0}
	v := transmute(#simd[16]u8)a
	return int(transmute(u16)intrinsics.simd_extract_lsbs(v))
}

run_test(t, `simd_byte_mask_extracts_least_significant_bits`, `
package main

main :: proc() -> int {
	a: [16]u8 = {1, 0, 1, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0}
	v := transmute(#simd[16]u8)a
	return int(transmute(u16)intrinsics.simd_extract_lsbs(v))
}
`, main_())
}
@(test) simd_word_mask_extracts_one_bit_per_lane :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	a: [8]u16 = {65535, 0, 65535, 0, 65535, 0, 65535, 0}
	v := transmute(#simd[8]u16)a
	return int(transmute(u8)intrinsics.simd_extract_lsbs(v))
}

run_test(t, `simd_word_mask_extracts_one_bit_per_lane`, `
package main

main :: proc() -> int {
	a: [8]u16 = {65535, 0, 65535, 0, 65535, 0, 65535, 0}
	v := transmute(#simd[8]u16)a
	return int(transmute(u8)intrinsics.simd_extract_lsbs(v))
}
`, main_())
}
@(test) simd_byte_reduction_wraps_before_widening :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	a: [16]u8 = {200, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0}
	v := transmute(#simd[16]u8)a
	return int(intrinsics.simd_reduce_add_bisect(v))
}

run_test(t, `simd_byte_reduction_wraps_before_widening`, `
package main

main :: proc() -> int {
	a: [16]u8 = {200, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0}
	v := transmute(#simd[16]u8)a
	return int(intrinsics.simd_reduce_add_bisect(v))
}
`, main_())
}
@(test) memset_conversion_preserves_reads_inside_the_loop :: proc(t: ^testing.T) {



fill_sum :: proc(p: [^]u8, n: int) -> int {
	i := 0
	r := 0
	for {
		if i >= n do break
		p[i] = 7
		r += int(p[n - 1])
		i += 1
	}
	return r
}

main_ :: proc() -> int {
	a: [4]u8
	return fill_sum(([^]u8)(&a[0]), 4)
}

run_test(t, `memset_conversion_preserves_reads_inside_the_loop`, `
package main

fill_sum :: proc(p: [^]u8, n: int) -> int {
	i := 0
	r := 0
	for {
		if i >= n do break
		p[i] = 7
		r += int(p[n - 1])
		i += 1
	}
	return r
}

main :: proc() -> int {
	a: [4]u8
	return fill_sum(([^]u8)(&a[0]), 4)
}
`, main_())
}
@(test) copy_from_an_interior_offset_preserves_destination_layout :: proc(t: ^testing.T) {



copy_tail :: #force_no_inline proc(dst: ^[1]u64, value: u64) {
	tmp: [2]u64 = {0, value}
	src := cast(^[1]u64)&tmp[1]
	dst^ = src^
}

main_ :: proc() -> int {
	dst: [2]u64 = {11, 23}
	copy_tail(cast(^[1]u64)&dst[0], 37)
	return int(dst[0] * 100 + dst[1])
}

run_test(t, `copy_from_an_interior_offset_preserves_destination_layout`, `
package main

copy_tail :: #force_no_inline proc(dst: ^[1]u64, value: u64) {
	tmp: [2]u64 = {0, value}
	src := cast(^[1]u64)&tmp[1]
	dst^ = src^
}

main :: proc() -> int {
	dst: [2]u64 = {11, 23}
	copy_tail(cast(^[1]u64)&dst[0], 37)
	return int(dst[0] * 100 + dst[1])
}
`, main_())
}
@(test) partial_copy_preserves_bytes_after_its_end :: proc(t: ^testing.T) {



copy_prefix :: #force_no_inline proc(dst: ^[1]u32, value: u64) {
	tmp := value
	src := cast(^[1]u32)&tmp
	dst^ = src^
}

main_ :: proc() -> int {
	dst: [2]u32 = {11, 23}
	copy_prefix(cast(^[1]u32)&dst[0], 0x0000_0047_0000_0025)
	return int(dst[0] * 100 + dst[1])
}

run_test(t, `partial_copy_preserves_bytes_after_its_end`, `
package main

copy_prefix :: #force_no_inline proc(dst: ^[1]u32, value: u64) {
	tmp := value
	src := cast(^[1]u32)&tmp
	dst^ = src^
}

main :: proc() -> int {
	dst: [2]u32 = {11, 23}
	copy_prefix(cast(^[1]u32)&dst[0], 0x0000_0047_0000_0025)
	return int(dst[0] * 100 + dst[1])
}
`, main_())
}
@(test) conditional_copy_preserves_destination_on_the_other_branch :: proc(t: ^testing.T) {



@(static) dst: [2]u64 = {11, 23}
@(static) other: u64

copy_or_read :: #force_no_inline proc(copy_it: bool, value: u64) -> u64 {
	tmp: [2]u64 = {value, 59}
	if copy_it {
		dst = tmp
		return 0
	}
	other = 17
	return dst[0]
}

main_ :: proc() -> int {
	dst = {11, 23}
	other = 0
	before := copy_or_read(false, 37)
	copy_or_read(true, 41)
	return int(before * 10_000 + other * 100 + dst[0])
}

run_test(t, `conditional_copy_preserves_destination_on_the_other_branch`, `
package main

@(static) dst: [2]u64 = {11, 23}
@(static) other: u64

copy_or_read :: #force_no_inline proc(copy_it: bool, value: u64) -> u64 {
	tmp: [2]u64 = {value, 59}
	if copy_it {
		dst = tmp
		return 0
	}
	other = 17
	return dst[0]
}

main :: proc() -> int {
	dst = {11, 23}
	other = 0
	before := copy_or_read(false, 37)
	copy_or_read(true, 41)
	return int(before * 10_000 + other * 100 + dst[0])
}
`, main_())
}
@(test) parameter_offset_does_not_hide_an_alias_to_an_escaped_local :: proc(t: ^testing.T) {



read_after_store :: #force_no_inline proc(offset: uintptr, output, input: ^uintptr) -> u64 {
	local: u64
	output^ = uintptr(&local)
	ptr := (^u64)(offset + input^)
	ptr^ = 11
	local = 37
	return ptr^
}

main_ :: proc() -> int {
	cell: uintptr
	return int(read_after_store(0, &cell, &cell))
}

run_test(t, `parameter_offset_does_not_hide_an_alias_to_an_escaped_local`, `
package main

read_after_store :: #force_no_inline proc(offset: uintptr, output, input: ^uintptr) -> u64 {
	local: u64
	output^ = uintptr(&local)
	ptr := (^u64)(offset + input^)
	ptr^ = 11
	local = 37
	return ptr^
}

main :: proc() -> int {
	cell: uintptr
	return int(read_after_store(0, &cell, &cell))
}
`, main_())
}
@(test) global_compound_literals :: proc(t: ^testing.T) {



Stru :: struct {
	x: int,
	y: int,
}

Uni :: union {
	u8,
	int,
}

@(static) stru := Stru{1, 2}
@(static) arr := [3]int{4, 2, 5}
@(static) stru_arr := [2]Stru{{8, 7}, {9, 3}}
@(static) uni: Uni = int(1)

main_ :: proc() -> int {
	return stru.x + stru.y + arr[1] + arr[2] + stru_arr[0].x + stru_arr[1].y + uni.(int)
}

run_test(t, `global_compound_literals`, `
package main

Stru :: struct {
	x: int,
	y: int,
}

Uni :: union {
	u8,
	int,
}

@(static) stru := Stru{1, 2}
@(static) arr := [3]int{4, 2, 5}
@(static) stru_arr := [2]Stru{{8, 7}, {9, 3}}
@(static) uni: Uni = int(1)

main :: proc() -> int {
	return stru.x + stru.y + arr[1] + arr[2] + stru_arr[0].x + stru_arr[1].y + uni.(int)
}
`, main_())
}
@(test) global_absolute_pointers_and_zero_initialization :: proc(t: ^testing.T) {



Pointers :: struct {
	single: ^int,
	multi:  [^]u8,
	raw:    rawptr,
}

@(static) pointers := Pointers{cast(^int)uintptr(0x1230), cast([^]u8)uintptr(0x4560), rawptr(uintptr(0x7890))}
@(static) zero: Pointers
@(static) single: ^int
@(static) multi: [^]u8
@(static) raw: rawptr

main_ :: proc() -> int {
	address := uintptr(pointers.single)
	converted := cast([^]u8)pointers.raw
	matches := pointers.single == cast(^int)uintptr(0x1230) &&
		pointers.multi != nil && uintptr(pointers.raw) == 0x7890
	return int(address) + int(uintptr(converted)) + int(matches) +
		int(single == nil) + int(nil == multi) + int(raw == nil) +
		int(zero.single == nil) + int(zero.multi == nil) + int(zero.raw == nil)
}

run_test(t, `global_absolute_pointers_and_zero_initialization`, `
package main

Pointers :: struct {
	single: ^int,
	multi:  [^]u8,
	raw:    rawptr,
}

@(static) pointers := Pointers{cast(^int)uintptr(0x1230), cast([^]u8)uintptr(0x4560), rawptr(uintptr(0x7890))}
@(static) zero: Pointers
@(static) single: ^int
@(static) multi: [^]u8
@(static) raw: rawptr

main :: proc() -> int {
	address := uintptr(pointers.single)
	converted := cast([^]u8)pointers.raw
	matches := pointers.single == cast(^int)uintptr(0x1230) &&
		pointers.multi != nil && uintptr(pointers.raw) == 0x7890
	return int(address) + int(uintptr(converted)) + int(matches) +
		int(single == nil) + int(nil == multi) + int(raw == nil) +
		int(zero.single == nil) + int(zero.multi == nil) + int(zero.raw == nil)
}
`, main_())
}
@(test) global_nested_slice_literals :: proc(t: ^testing.T) {



Views :: struct {
	before: int,
	items:  [2][]int,
	empty:  []int,
}

@(static) views := Views{0x11, {[]int{0x20, 0x30}, []int{0x40, 0x50, 0x60}}, nil}

main_ :: proc() -> int {
	copy := views
	copy.items[0][1] += 3
	views.items[1][2] += 5
	return views.before + views.items[0][1] + copy.items[1][2] +
		len(copy.items[0]) + len(copy.items[1]) + len(views.empty) +
		int(raw_data(views.empty) == nil)
}

run_test(t, `global_nested_slice_literals`, `
package main

Views :: struct {
	before: int,
	items:  [2][]int,
	empty:  []int,
}

@(static) views := Views{0x11, {[]int{0x20, 0x30}, []int{0x40, 0x50, 0x60}}, nil}

main :: proc() -> int {
	copy := views
	copy.items[0][1] += 3
	views.items[1][2] += 5
	return views.before + views.items[0][1] + copy.items[1][2] +
		len(copy.items[0]) + len(copy.items[1]) + len(views.empty) +
		int(raw_data(views.empty) == nil)
}
`, main_())
}
@(test) global_string_aggregates :: proc(t: ^testing.T) {



Record :: struct {
	before: int,
	text:   string,
	after:  int,
}

@(static) texts := [3]string{"a\x62\x00cdef", "second", ""}
@(static) record := Record{0x11, "_first_"[1:6], 0x22}
@(static) substrings := [3]string{"a\x62\x00cdef"[1:5], ("abcdef"[1:5])[2:], "xyz"[3:]}
@(static) matches := "a\x62\x00cdef"[1:5] == "b\x00cd"

main_ :: proc() -> int {
	copy := record
	record.text = texts[1]
	data := raw_data(texts[0])
	return copy.before + copy.after + int(copy.text[0]) + int(record.text[1]) +
		int(data[3]) + int(texts[0][2]) + len(texts[0]) + len(texts[2]) +
		len(copy.text) + len(record.text) + int(substrings[0][3]) +
		int(substrings[1][0]) + len(substrings[2]) + int(matches)
}

run_test(t, `global_string_aggregates`, `
package main

Record :: struct {
	before: int,
	text:   string,
	after:  int,
}

@(static) texts := [3]string{"a\x62\x00cdef", "second", ""}
@(static) record := Record{0x11, "_first_"[1:6], 0x22}
@(static) substrings := [3]string{"a\x62\x00cdef"[1:5], ("abcdef"[1:5])[2:], "xyz"[3:]}
@(static) matches := "a\x62\x00cdef"[1:5] == "b\x00cd"

main :: proc() -> int {
	copy := record
	record.text = texts[1]
	data := raw_data(texts[0])
	return copy.before + copy.after + int(copy.text[0]) + int(record.text[1]) +
		int(data[3]) + int(texts[0][2]) + len(texts[0]) + len(texts[2]) +
		len(copy.text) + len(record.text) + int(substrings[0][3]) +
		int(substrings[1][0]) + len(substrings[2]) + int(matches)
}
`, main_())
}
@(test) global_procedure_pointer_tables :: proc(t: ^testing.T) {



Table :: struct {
	before:    int,
	callbacks: [3]proc(x: int) -> int,
	after:     int,
}

@(static) table := Table{0x11, {
	proc(x: int) -> int { return x + 3 },
	proc(x: int) -> int { return x * 2 },
	nil,
}, 0x22}
@(static) absent: proc(x: int) -> int

main_ :: proc() -> int {
	copy := table
	result := table.callbacks[0](4) + copy.callbacks[1](5)
	table.callbacks[0] = copy.callbacks[1]
	return result + table.callbacks[0](6) + copy.callbacks[0](7) +
		copy.before + copy.after + int(absent == nil) +
		int(nil == copy.callbacks[2]) + int(table.callbacks[0] != nil)
}

run_test(t, `global_procedure_pointer_tables`, `
package main

Table :: struct {
	before:    int,
	callbacks: [3]proc(x: int) -> int,
	after:     int,
}

@(static) table := Table{0x11, {
	proc(x: int) -> int { return x + 3 },
	proc(x: int) -> int { return x * 2 },
	nil,
}, 0x22}
@(static) absent: proc(x: int) -> int

main :: proc() -> int {
	copy := table
	result := table.callbacks[0](4) + copy.callbacks[1](5)
	table.callbacks[0] = copy.callbacks[1]
	return result + table.callbacks[0](6) + copy.callbacks[0](7) +
		copy.before + copy.after + int(absent == nil) +
		int(nil == copy.callbacks[2]) + int(table.callbacks[0] != nil)
}
`, main_())
}
@(test) local_static_pointer_aggregates :: proc(t: ^testing.T) {



State :: struct {
	value: ^int,
	items: []int,
	text:  string,
}

step :: proc() -> int {
	@(static) state := State{nil, []int{2, 3}, "_abc_"[1:4]}
	state.items[0] += 1
	return state.items[0] + state.items[1] + int(state.text[1]) +
		int(state.value == nil)
}

main_ :: proc() -> int {
	first := step()
	return first + step()
}

run_test(t, `local_static_pointer_aggregates`, `
package main

State :: struct {
	value: ^int,
	items: []int,
	text:  string,
}

step :: proc() -> int {
	@(static) state := State{nil, []int{2, 3}, "_abc_"[1:4]}
	state.items[0] += 1
	return state.items[0] + state.items[1] + int(state.text[1]) +
		int(state.value == nil)
}

main :: proc() -> int {
	first := step()
	return first + step()
}
`, main_())
}
@(test) fail_global_dangling_pointer_read :: proc(t: ^testing.T) {
run_test(t, `fail_global_dangling_pointer_read`, `
package main

pointer: ^int = cast(^int)uintptr(0x1230)
value := pointer^

main :: proc() -> int {
	return value
}
`, 0)
}
@(test) fail_global_constant_index_out_of_bounds :: proc(t: ^testing.T) {
run_test(t, `fail_global_constant_index_out_of_bounds`, `
package main

values := [2]int{1, 2}
value := values[2]

main :: proc() -> int {
	return value
}
`, 0)
}
@(test) fail_global_constant_slice_out_of_bounds :: proc(t: ^testing.T) {
run_test(t, `fail_global_constant_slice_out_of_bounds`, `
package main

values := [2]int{1, 2}
view := values[1:3]

main :: proc() -> int {
	return len(view)
}
`, 0)
}
@(test) fail_global_relocatable_pointer_to_integer :: proc(t: ^testing.T) {
run_test(t, `fail_global_relocatable_pointer_to_integer`, `
package main

value: int = 1
address := uintptr(&value)

main :: proc() -> int {
	return int(address)
}
`, 0)
}
@(test) global_self_referential_pointer_initializer :: proc(t: ^testing.T) {



// Odin rejects self-referential initializers, so its reference initializes at runtime.
// pointer: rawptr = rawptr(&pointer)
when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
	@(static) pointer: rawptr
} else {
	pointer: rawptr = rawptr(&pointer)
}

main_ :: proc() -> int {
	when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
		pointer = rawptr(&pointer)
	}

	if pointer != rawptr(&pointer) do return -1
	alias := cast(^rawptr)pointer
	if alias^ != pointer do return -2
	alias^ = nil
	return int(pointer == nil) + int(alias == &pointer)
}

run_test(t, `global_self_referential_pointer_initializer`, `
package main

// Odin rejects self-referential initializers, so its reference initializes at runtime.
// pointer: rawptr = rawptr(&pointer)
when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
	@(static) pointer: rawptr
} else {
	pointer: rawptr = rawptr(&pointer)
}

main :: proc() -> int {
	when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
		pointer = rawptr(&pointer)
	}

	if pointer != rawptr(&pointer) do return -1
	alias := cast(^rawptr)pointer
	if alias^ != pointer do return -2
	alias^ = nil
	return int(pointer == nil) + int(alias == &pointer)
}
`, main_())
}
@(test) global_self_referential_aggregate_initializer :: proc(t: ^testing.T) {



Node :: struct {
	next:  ^Node,
	value: int,
	field: ^int,
	items: [3]int,
	view:  []int,
}

// Odin rejects self-referential initializers, so its reference initializes at runtime.
// root: Node = {&root, 0x12, &root.value, {0x20, 0x30, 0x40}, root.items[1:]}
when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
	@(static) root: Node
	@(static) initial: int
} else {
	root: Node = {&root, 0x12, &root.value, {0x20, 0x30, 0x40}, root.items[1:]}
	initial := root.next.value
}

main_ :: proc() -> int {
	when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
		root = Node{&root, 0x12, &root.value, {0x20, 0x30, 0x40}, root.items[1:]}
		initial = root.next.value
	}

	if root.next != &root || root.field != &root.value do return -1
	if len(root.view) != 2 || &root.view[0] != &root.items[1] do return -2
	if initial != 0x12 do return -3
	root.next.value += 3
	root.field^ += 5
	root.view[1] += 7
	return initial + root.value + root.next.next.value + root.field^ +
		root.items[2] + root.view[1] + len(root.view)
}

run_test(t, `global_self_referential_aggregate_initializer`, `
package main

Node :: struct {
	next:  ^Node,
	value: int,
	field: ^int,
	items: [3]int,
	view:  []int,
}

// Odin rejects self-referential initializers, so its reference initializes at runtime.
// root: Node = {&root, 0x12, &root.value, {0x20, 0x30, 0x40}, root.items[1:]}
when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
	@(static) root: Node
	@(static) initial: int
} else {
	root: Node = {&root, 0x12, &root.value, {0x20, 0x30, 0x40}, root.items[1:]}
	initial := root.next.value
}

main :: proc() -> int {
	when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
		root = Node{&root, 0x12, &root.value, {0x20, 0x30, 0x40}, root.items[1:]}
		initial = root.next.value
	}

	if root.next != &root || root.field != &root.value do return -1
	if len(root.view) != 2 || &root.view[0] != &root.items[1] do return -2
	if initial != 0x12 do return -3
	root.next.value += 3
	root.field^ += 5
	root.view[1] += 7
	return initial + root.value + root.next.next.value + root.field^ +
		root.items[2] + root.view[1] + len(root.view)
}
`, main_())
}
@(test) global_mutually_referential_initializers :: proc(t: ^testing.T) {



Node :: struct {
	value: int,
	next:  ^Node,
}

// Odin rejects cyclic initializers, so its reference initializes at runtime.
// left: Node = {0x12, &right}; right := Node{0x23, &left}
when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
	@(static) left: Node
	@(static) right: Node
	@(static) links: [2]^Node
	@(static) initial: int
} else {
	left: Node = {0x12, &right}
	right := Node{0x23, &left}
	links := [2]^Node{&left, &right}
	initial := left.next.next.value + right.next.next.value
}

main_ :: proc() -> int {
	when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
		left = Node{0x12, &right}
		right = Node{0x23, &left}
		links = {&left, &right}
		initial = left.next.next.value + right.next.next.value
	}

	if left.next != &right || right.next != &left do return -1
	if left.next.next != &left || right.next.next != &right do return -2
	if links[0] != &left || links[1] != &right do return -3
	if initial != 0x35 do return -4
	links[0].next.value += 3
	links[1].next.value += 5
	return initial + left.value + right.value +
		links[0].next.value + links[1].next.value
}

run_test(t, `global_mutually_referential_initializers`, `
package main

Node :: struct {
	value: int,
	next:  ^Node,
}

// Odin rejects cyclic initializers, so its reference initializes at runtime.
// left: Node = {0x12, &right}; right := Node{0x23, &left}
when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
	@(static) left: Node
	@(static) right: Node
	@(static) links: [2]^Node
	@(static) initial: int
} else {
	left: Node = {0x12, &right}
	right := Node{0x23, &left}
	links := [2]^Node{&left, &right}
	initial := left.next.next.value + right.next.next.value
}

main :: proc() -> int {
	when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
		left = Node{0x12, &right}
		right = Node{0x23, &left}
		links = {&left, &right}
		initial = left.next.next.value + right.next.next.value
	}

	if left.next != &right || right.next != &left do return -1
	if left.next.next != &left || right.next.next != &right do return -2
	if links[0] != &left || links[1] != &right do return -3
	if initial != 0x35 do return -4
	links[0].next.value += 3
	links[1].next.value += 5
	return initial + left.value + right.value +
		links[0].next.value + links[1].next.value
}
`, main_())
}
@(test) named_self_referential_struct :: proc(t: ^testing.T) {



Node :: struct {
	next:  ^Node,
	value: int,
}

main_ :: proc() -> int {
	c := Node{nil, 0x3}
	b := Node{&c, 0x20}
	a := Node{&b, 0x100}
	sum := 0
	for p := &a; p != nil; p = p.next {
		sum += p.value
	}
	return sum + size_of(Node)
}

run_test(t, `named_self_referential_struct`, `
package main

Node :: struct {
	next:  ^Node,
	value: int,
}

main :: proc() -> int {
	c := Node{nil, 0x3}
	b := Node{&c, 0x20}
	a := Node{&b, 0x100}
	sum := 0
	for p := &a; p != nil; p = p.next {
		sum += p.value
	}
	return sum + size_of(Node)
}
`, main_())
}
@(test) named_mutually_recursive_structs :: proc(t: ^testing.T) {



Outer :: struct {
	inner: ^Inner,
	x:     int,
}

Inner :: struct {
	outer: Outer,
	y:     int,
}

Left :: struct {
	right: ^Right,
	v:     int,
}

Right :: struct {
	left: ^Left,
	v:    int,
}

main_ :: proc() -> int {
	i: Inner
	i.outer = Outer{&i, 0x5}
	i.y = 0x7
	l := Left{nil, 0x10}
	r := Right{&l, 0x20}
	l.right = &r
	return i.outer.inner.outer.x + i.y + l.right.left.v + r.left.right.v +
		size_of(Inner) + size_of(Left)
}

run_test(t, `named_mutually_recursive_structs`, `
package main

Outer :: struct {
	inner: ^Inner,
	x:     int,
}

Inner :: struct {
	outer: Outer,
	y:     int,
}

Left :: struct {
	right: ^Right,
	v:     int,
}

Right :: struct {
	left: ^Left,
	v:    int,
}

main :: proc() -> int {
	i: Inner
	i.outer = Outer{&i, 0x5}
	i.y = 0x7
	l := Left{nil, 0x10}
	r := Right{&l, 0x20}
	l.right = &r
	return i.outer.inner.outer.x + i.y + l.right.left.v + r.left.right.v +
		size_of(Inner) + size_of(Left)
}
`, main_())
}
@(test) named_struct_union_through_pointer :: proc(t: ^testing.T) {



Tree :: struct {
	child: ^Branch,
	value: int,
}

Branch :: union {
	Tree,
	int,
}

walk :: proc(b: ^Branch) -> int {
	switch v in b^ {
	case Tree:
		if v.child == nil do return v.value
		return v.value + walk(v.child)
	case int:
		return v
	}
	return 0
}

main_ :: proc() -> int {
	leaf: Branch = 0x30
	mid: Branch = Tree{&leaf, 0x4}
	root: Branch = Tree{&mid, 0x200}
	return walk(&root) + size_of(Branch)
}

run_test(t, `named_struct_union_through_pointer`, `
package main

Tree :: struct {
	child: ^Branch,
	value: int,
}

Branch :: union {
	Tree,
	int,
}

walk :: proc(b: ^Branch) -> int {
	switch v in b^ {
	case Tree:
		if v.child == nil do return v.value
		return v.value + walk(v.child)
	case int:
		return v
	}
	return 0
}

main :: proc() -> int {
	leaf: Branch = 0x30
	mid: Branch = Tree{&leaf, 0x4}
	root: Branch = Tree{&mid, 0x200}
	return walk(&root) + size_of(Branch)
}
`, main_())
}
@(test) fail_anonymous_structs_are_distinct :: proc(t: ^testing.T) {
run_test(t, `fail_anonymous_structs_are_distinct`, `
package main

main :: proc() -> int {
	a: struct {
		x: int,
	}
	b: struct {
		x: int,
	}
	a = b
	c: enum {
		A,
	}
	d: enum {
		A,
	}
	c = d
	return a.x
}
`, 0)
}
@(test) named_local_types_per_proc :: proc(t: ^testing.T) {



Foo :: struct {
	a: u8,
}

first :: proc() -> int {
	Foo :: struct {
		x: int,
	}
	f := Foo{0x10}
	return f.x + size_of(Foo)
}

second :: proc() -> int {
	Foo :: struct {
		x, y: int,
		z:    u8,
	}
	f := Foo{1, 2, 3}
	return f.x + f.y + int(f.z) + size_of(Foo)
}

main_ :: proc() -> int {
	f := Foo{0x4}
	return first() + second() + int(f.a) + size_of(Foo)
}

run_test(t, `named_local_types_per_proc`, `
package main

Foo :: struct {
	a: u8,
}

first :: proc() -> int {
	Foo :: struct {
		x: int,
	}
	f := Foo{0x10}
	return f.x + size_of(Foo)
}

second :: proc() -> int {
	Foo :: struct {
		x, y: int,
		z:    u8,
	}
	f := Foo{1, 2, 3}
	return f.x + f.y + int(f.z) + size_of(Foo)
}

main :: proc() -> int {
	f := Foo{0x4}
	return first() + second() + int(f.a) + size_of(Foo)
}
`, main_())
}
@(test) named_local_types_in_generic_procs :: proc(t: ^testing.T) {



boxed :: proc(v: $T) -> int {
	Box :: struct {
		value: T,
		tag:   u8,
	}
	b := Box{v, 0x2}
	return int(b.value) + int(b.tag) + size_of(Box)
}

main_ :: proc() -> int {
	return boxed(int(0x10)) + boxed(u8(0x20)) + boxed(int(0x40))
}

run_test(t, `named_local_types_in_generic_procs`, `
package main

boxed :: proc(v: $T) -> int {
	Box :: struct {
		value: T,
		tag:   u8,
	}
	b := Box{v, 0x2}
	return int(b.value) + int(b.tag) + size_of(Box)
}

main :: proc() -> int {
	return boxed(int(0x10)) + boxed(u8(0x20)) + boxed(int(0x40))
}
`, main_())
}
@(test) named_types_in_nested_procs :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	Foo :: struct {
		x: int,
	}
	helper :: proc() -> int {
		Foo :: struct {
			x, y: int,
		}
		inner :: proc() -> int {
			Foo :: struct {
				z: u8,
			}
			f := Foo{0x7}
			return int(f.z) + size_of(Foo)
		}
		f := Foo{1, 2}
		return f.x + f.y + inner() + size_of(Foo)
	}
	f := Foo{0x30}
	return f.x + helper() + size_of(Foo)
}

run_test(t, `named_types_in_nested_procs`, `
package main

main :: proc() -> int {
	Foo :: struct {
		x: int,
	}
	helper :: proc() -> int {
		Foo :: struct {
			x, y: int,
		}
		inner :: proc() -> int {
			Foo :: struct {
				z: u8,
			}
			f := Foo{0x7}
			return int(f.z) + size_of(Foo)
		}
		f := Foo{1, 2}
		return f.x + f.y + inner() + size_of(Foo)
	}
	f := Foo{0x30}
	return f.x + helper() + size_of(Foo)
}
`, main_())
}
@(test) fail_named_type_display :: proc(t: ^testing.T) {
run_test(t, `fail_named_type_display`, `
package main

Vec :: struct($T: typeid) {
	data: [4]T,
	len:  int,
}

Foo :: struct {
	x: int,
}

Node :: struct {
	next: ^Node,
}

Shape :: union {
	Foo,
	Node,
}

Kind :: enum u8 {
	A,
	B,
}

boxed :: proc(v: $T) -> int {
	Box :: struct {
		value: T,
	}
	b: Box
	s: string = b
	return 0
}

local :: proc() -> int {
	Foo :: struct {
		x: int,
	}
	f: Foo
	g: Outer_Foo = f
	return 0
}

Outer_Foo :: Foo

main :: proc() -> int {
	helper :: proc() -> int {
		Inner :: struct {
			a: int,
		}
		i: Inner
		s: string = i
		return 0
	}
	v: Vec(int)
	w: Vec(Foo)
	w = v
	s: string = v
	n: Node
	t: string = n.next
	sh: Shape
	u: string = sh
	k: string = Kind.A
	x: Vec(int) = w
	literal := proc() -> int {
		Lit :: struct {
			a: int,
		}
		l: Lit
		s: string = l
		return 0
	}
	return boxed(int(1)) + boxed(f32(1)) + local() + helper() + literal()
}
`, 0)
}
@(test) named_poly_struct_identity :: proc(t: ^testing.T) {



Vec :: struct($T: typeid) {
	data: [4]T,
	len:  int,
}

push :: proc(v: ^Vec($T), x: T) {
	v.data[v.len] = x
	v.len += 1
}

sum :: proc(v: Vec(int)) -> int {
	return v.data[0] + v.data[1] + v.data[2] + v.data[3] + v.len
}

// the polymorphic T of the caller must not leak into the fields of Vec(u8)
fill :: proc(x: $T) -> int {
	v: Vec(u8)
	push(&v, u8(x))
	Pair :: struct($U: typeid) {
		a: T,
		b: U,
	}
	p := Pair(u8){x, 0x1}
	return size_of(Vec(u8)) * 0x100 + size_of(Pair(u8)) + int(p.b) + int(v.data[0])
}

main_ :: proc() -> int {
	a: Vec(int)
	push(&a, 0x10)
	push(&a, 0x20)
	b: Vec(int) = a
	push(&b, 0x3)
	c: Vec(u8)
	push(&c, 0x4)
	return sum(a) + sum(b) + int(c.data[0]) + size_of(Vec(int)) +
		size_of(Vec(u8)) + align_of(Vec(u8)) + fill(int(0x2)) + fill(u8(0x3))
}

run_test(t, `named_poly_struct_identity`, `
package main

Vec :: struct($T: typeid) {
	data: [4]T,
	len:  int,
}

push :: proc(v: ^Vec($T), x: T) {
	v.data[v.len] = x
	v.len += 1
}

sum :: proc(v: Vec(int)) -> int {
	return v.data[0] + v.data[1] + v.data[2] + v.data[3] + v.len
}

// the polymorphic T of the caller must not leak into the fields of Vec(u8)
fill :: proc(x: $T) -> int {
	v: Vec(u8)
	push(&v, u8(x))
	Pair :: struct($U: typeid) {
		a: T,
		b: U,
	}
	p := Pair(u8){x, 0x1}
	return size_of(Vec(u8)) * 0x100 + size_of(Pair(u8)) + int(p.b) + int(v.data[0])
}

main :: proc() -> int {
	a: Vec(int)
	push(&a, 0x10)
	push(&a, 0x20)
	b: Vec(int) = a
	push(&b, 0x3)
	c: Vec(u8)
	push(&c, 0x4)
	return sum(a) + sum(b) + int(c.data[0]) + size_of(Vec(int)) +
		size_of(Vec(u8)) + align_of(Vec(u8)) + fill(int(0x2)) + fill(u8(0x3))
}
`, main_())
}
@(test) named_enums :: proc(t: ^testing.T) {



Color :: enum u8 {
	Red,
	Green = 0x4,
	Blue,
}

Pixel :: struct {
	color: Color,
	alpha: u8,
}

Value :: union {
	Color,
	int,
}

pick :: proc(c: Color) -> int {
	switch c {
	case .Red:
		return 0x1
	case .Green:
		return 0x10
	case .Blue:
		return 0x100
	}
	return 0
}

main_ :: proc() -> int {
	c: Color = .Green
	p := Pixel{.Blue, 0x7}
	total := pick(c) + pick(p.color) + pick(.Red)
	if c == .Green do total += 0x1000
	if p.color != c do total += 0x2000
	if Color.Red < Color.Blue do total += 0x4000
	total += int(Color.Blue) + int(p.alpha)
	back := Color(0)
	if back == .Red do total += 0x8000
	v: Value = Color.Green
	switch x in v {
	case Color:
		total += int(x) * 0x10000
	case int:
		total += x
	}
	return total + size_of(Pixel)
}

run_test(t, `named_enums`, `
package main

Color :: enum u8 {
	Red,
	Green = 0x4,
	Blue,
}

Pixel :: struct {
	color: Color,
	alpha: u8,
}

Value :: union {
	Color,
	int,
}

pick :: proc(c: Color) -> int {
	switch c {
	case .Red:
		return 0x1
	case .Green:
		return 0x10
	case .Blue:
		return 0x100
	}
	return 0
}

main :: proc() -> int {
	c: Color = .Green
	p := Pixel{.Blue, 0x7}
	total := pick(c) + pick(p.color) + pick(.Red)
	if c == .Green do total += 0x1000
	if p.color != c do total += 0x2000
	if Color.Red < Color.Blue do total += 0x4000
	total += int(Color.Blue) + int(p.alpha)
	back := Color(0)
	if back == .Red do total += 0x8000
	v: Value = Color.Green
	switch x in v {
	case Color:
		total += int(x) * 0x10000
	case int:
		total += x
	}
	return total + size_of(Pixel)
}
`, main_())
}
@(test) named_unions_and_type_switch :: proc(t: ^testing.T) {



Circle :: struct {
	r: int,
}

Rect :: struct {
	w, h: int,
}

Shape :: union {
	Circle,
	Rect,
}

area :: proc(s: Shape) -> int {
	switch v in s {
	case Circle:
		return 3 * v.r * v.r
	case Rect:
		return v.w * v.h
	}
	return 0
}

main_ :: proc() -> int {
	a: Shape = Circle{2}
	b: Shape = Rect{3, 4}
	none: Shape
	total := area(a) + area(b) + area(none)
	c := a.(Circle)
	total += c.r * 0x10
	return total + size_of(Shape)
}

run_test(t, `named_unions_and_type_switch`, `
package main

Circle :: struct {
	r: int,
}

Rect :: struct {
	w, h: int,
}

Shape :: union {
	Circle,
	Rect,
}

area :: proc(s: Shape) -> int {
	switch v in s {
	case Circle:
		return 3 * v.r * v.r
	case Rect:
		return v.w * v.h
	}
	return 0
}

main :: proc() -> int {
	a: Shape = Circle{2}
	b: Shape = Rect{3, 4}
	none: Shape
	total := area(a) + area(b) + area(none)
	c := a.(Circle)
	total += c.r * 0x10
	return total + size_of(Shape)
}
`, main_())
}
@(test) named_structs_by_value :: proc(t: ^testing.T) {



Small :: struct {
	a: i32,
	b: i32,
}

Pair :: struct {
	x: int,
	y: f64,
}

Big :: struct {
	a, b, c: int,
}

swap :: proc(s: Small) -> Small {
	return Small{s.b, s.a}
}

scale :: proc(p: Pair, k: int) -> Pair {
	return Pair{p.x * k, p.y * f64(k)}
}

grow :: proc(b: Big) -> Big {
	return Big{b.a + 1, b.b + 2, b.c + 3}
}

main_ :: proc() -> int {
	s := swap(Small{0x3, 0x5})
	p := scale(Pair{0x2, 1.5}, 4)
	b := grow(Big{0x10, 0x20, 0x30})
	return int(s.a) * 0x10 + int(s.b) + p.x + int(p.y) + b.a + b.b + b.c
}

run_test(t, `named_structs_by_value`, `
package main

Small :: struct {
	a: i32,
	b: i32,
}

Pair :: struct {
	x: int,
	y: f64,
}

Big :: struct {
	a, b, c: int,
}

swap :: proc(s: Small) -> Small {
	return Small{s.b, s.a}
}

scale :: proc(p: Pair, k: int) -> Pair {
	return Pair{p.x * k, p.y * f64(k)}
}

grow :: proc(b: Big) -> Big {
	return Big{b.a + 1, b.b + 2, b.c + 3}
}

main :: proc() -> int {
	s := swap(Small{0x3, 0x5})
	p := scale(Pair{0x2, 1.5}, 4)
	b := grow(Big{0x10, 0x20, 0x30})
	return int(s.a) * 0x10 + int(s.b) + p.x + int(p.y) + b.a + b.b + b.c
}
`, main_())
}
@(test) named_type_globals :: proc(t: ^testing.T) {



Mode :: enum {
	Off,
	On = 0x3,
}

Point :: struct {
	x, y: int,
	mode: Mode,
}

Slot :: union {
	Point,
	int,
}

when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
	@(static) origin: Point
	@(static) mode: Mode
	@(static) slot: Slot
	@(static) other: Slot
} else {
	origin := Point{0x10, 0x20, .On}
	mode: Mode = .On
	slot: Slot = Point{0x1, 0x2, .Off}
	other: Slot = int(0x40)
}

main_ :: proc() -> int {
	when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
		origin = Point{0x10, 0x20, .On}
		mode = .On
		slot = Point{0x1, 0x2, .Off}
		other = int(0x40)
	}

	total := origin.x + origin.y + int(origin.mode) + int(mode)
	p := slot.(Point)
	total += p.x + p.y + other.(int)
	origin.x += 1
	mode = .Off
	return total + origin.x + int(mode)
}

run_test(t, `named_type_globals`, `
package main

Mode :: enum {
	Off,
	On = 0x3,
}

Point :: struct {
	x, y: int,
	mode: Mode,
}

Slot :: union {
	Point,
	int,
}

when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
	@(static) origin: Point
	@(static) mode: Mode
	@(static) slot: Slot
	@(static) other: Slot
} else {
	origin := Point{0x10, 0x20, .On}
	mode: Mode = .On
	slot: Slot = Point{0x1, 0x2, .Off}
	other: Slot = int(0x40)
}

main :: proc() -> int {
	when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
		origin = Point{0x10, 0x20, .On}
		mode = .On
		slot = Point{0x1, 0x2, .Off}
		other = int(0x40)
	}

	total := origin.x + origin.y + int(origin.mode) + int(mode)
	p := slot.(Point)
	total += p.x + p.y + other.(int)
	origin.x += 1
	mode = .Off
	return total + origin.x + int(mode)
}
`, main_())
}
@(test) distinct_scalar_types :: proc(t: ^testing.T) {



My_Int :: distinct int
My_F :: distinct f32
My_B :: distinct bool
My_S :: distinct string
II :: distinct My_Int

N :: 5
STR :: "abc"

add :: proc(a, b: My_Int) -> My_Int {
	return a + b
}

main_ :: proc() -> int {
	x: My_Int = 3
	y: My_Int = N
	z := x + y
	z += 2
	z = z * 2 - 1
	w := -z
	k := ~x
	sh := x << 2
	f: My_F = 1.5
	f2 := f * 2
	b: My_B = true
	nb: My_B = !b
	c := x < y
	bb := b && nb
	mixed := c && b
	s: My_S = "hello"
	s2: My_S = STR
	r := 0
	if b do r += 1
	if bb do r += 0x100
	if c do r += 2
	if mixed do r += 0x10
	ii := II(x)
	back := int(ii)
	r += len(s) + len(s2) + int(s[1]) + len(s[1:])
	r += int(add(x, 4))
	r += int(f2)
	r += back
	r += int(w) + int(k) + int(sh)
	for i: My_Int = 0; i < 3; i += 1 {
		r += int(i)
	}
	return r
}

run_test(t, `distinct_scalar_types`, `
package main

My_Int :: distinct int
My_F :: distinct f32
My_B :: distinct bool
My_S :: distinct string
II :: distinct My_Int

N :: 5
STR :: "abc"

add :: proc(a, b: My_Int) -> My_Int {
	return a + b
}

main :: proc() -> int {
	x: My_Int = 3
	y: My_Int = N
	z := x + y
	z += 2
	z = z * 2 - 1
	w := -z
	k := ~x
	sh := x << 2
	f: My_F = 1.5
	f2 := f * 2
	b: My_B = true
	nb: My_B = !b
	c := x < y
	bb := b && nb
	mixed := c && b
	s: My_S = "hello"
	s2: My_S = STR
	r := 0
	if b do r += 1
	if bb do r += 0x100
	if c do r += 2
	if mixed do r += 0x10
	ii := II(x)
	back := int(ii)
	r += len(s) + len(s2) + int(s[1]) + len(s[1:])
	r += int(add(x, 4))
	r += int(f2)
	r += back
	r += int(w) + int(k) + int(sh)
	for i: My_Int = 0; i < 3; i += 1 {
		r += int(i)
	}
	return r
}
`, main_())
}
@(test) distinct_composite_types :: proc(t: ^testing.T) {



Vec :: struct {
	x, y: int,
}
D_Vec :: distinct Vec
DD_Vec :: distinct D_Vec
Arr :: distinct [4]int
Sl :: distinct []int
Ptr :: distinct ^int
MP :: distinct [^]int
Kind :: enum {
	A,
	B = 4,
	C,
}
D_Kind :: distinct Kind
Shape :: union {
	int,
	Vec,
}
D_Shape :: distinct Shape
F4 :: #simd[4]i32
Big :: distinct [5]int

Node :: distinct struct {
	next:  ^Node,
	value: int,
}

My_Int :: distinct int
Var :: union {
	int,
	My_Int,
}

sum_big :: proc(b: Big) -> Big {
	r := b
	for &v in r do v *= 2
	return r
}

mk :: proc(x: int) -> DD_Vec {
	return DD_Vec{x, x + 1}
}

which :: proc(v: Var) -> int {
	switch t in v {
	case int:
		return t
	case My_Int:
		return int(t) * 0x10
	}
	return -1
}

main_ :: proc() -> int {
	r := 0
	v := D_Vec{1, 2}
	r += v.x + v.y
	dv := mk(3)
	r += dv.x * dv.y
	p := Vec(dv)
	r += p.x
	q := DD_Vec(p)
	r += q.y
	a := Arr{1, 2, 3, 4}
	for e in a do r += e
	r += a[2] + len(a)
	plain := cast([4]int)a
	r += plain[3]
	s := Sl(a[:])
	r += len(s) + s[1]
	s2 := s[1:]
	r += s2[0]
	x := 7
	ptr := Ptr(&x)
	ptr^ += 1
	r += x
	if ptr != nil do r += 1
	mp := MP(&x)
	r += mp[0]
	k: D_Kind = .B
	if k == .B do r += 0x20
	r += int(k)
	r += int(D_Kind.C)
	sh: D_Shape = Vec{5, 6}
	switch t in sh {
	case int:
		r += t
	case Vec:
		r += t.y
	}
	f := transmute(F4)[4]i32{1, 2, 3, 4}
	g := f + f
	arr := transmute([4]i32)g
	r += int(arr[3])
	big := sum_big(Big{1, 2, 3, 4, 5})
	r += big[4]
	n2 := Node{nil, 0x40}
	n1 := Node{&n2, 0x1}
	r += n1.next.value
	r += which(int(3)) + which(My_Int(2))
	return r
}

run_test(t, `distinct_composite_types`, `
package main

Vec :: struct {
	x, y: int,
}
D_Vec :: distinct Vec
DD_Vec :: distinct D_Vec
Arr :: distinct [4]int
Sl :: distinct []int
Ptr :: distinct ^int
MP :: distinct [^]int
Kind :: enum {
	A,
	B = 4,
	C,
}
D_Kind :: distinct Kind
Shape :: union {
	int,
	Vec,
}
D_Shape :: distinct Shape
F4 :: #simd[4]i32
Big :: distinct [5]int

Node :: distinct struct {
	next:  ^Node,
	value: int,
}

My_Int :: distinct int
Var :: union {
	int,
	My_Int,
}

sum_big :: proc(b: Big) -> Big {
	r := b
	for &v in r do v *= 2
	return r
}

mk :: proc(x: int) -> DD_Vec {
	return DD_Vec{x, x + 1}
}

which :: proc(v: Var) -> int {
	switch t in v {
	case int:
		return t
	case My_Int:
		return int(t) * 0x10
	}
	return -1
}

main :: proc() -> int {
	r := 0
	v := D_Vec{1, 2}
	r += v.x + v.y
	dv := mk(3)
	r += dv.x * dv.y
	p := Vec(dv)
	r += p.x
	q := DD_Vec(p)
	r += q.y
	a := Arr{1, 2, 3, 4}
	for e in a do r += e
	r += a[2] + len(a)
	plain := cast([4]int)a
	r += plain[3]
	s := Sl(a[:])
	r += len(s) + s[1]
	s2 := s[1:]
	r += s2[0]
	x := 7
	ptr := Ptr(&x)
	ptr^ += 1
	r += x
	if ptr != nil do r += 1
	mp := MP(&x)
	r += mp[0]
	k: D_Kind = .B
	if k == .B do r += 0x20
	r += int(k)
	r += int(D_Kind.C)
	sh: D_Shape = Vec{5, 6}
	switch t in sh {
	case int:
		r += t
	case Vec:
		r += t.y
	}
	f := transmute(F4)[4]i32{1, 2, 3, 4}
	g := f + f
	arr := transmute([4]i32)g
	r += int(arr[3])
	big := sum_big(Big{1, 2, 3, 4, 5})
	r += big[4]
	n2 := Node{nil, 0x40}
	n1 := Node{&n2, 0x1}
	r += n1.next.value
	r += which(int(3)) + which(My_Int(2))
	return r
}
`, main_())
}
@(test) distinct_constants_globals_and_generics :: proc(t: ^testing.T) {



My_Int :: distinct int
My_F :: distinct f64
Vec :: struct($T: typeid) {
	x, y: T,
}
D_Vec :: distinct Vec(int)
Left :: distinct struct {
	right: ^Right,
	v:     int,
}
Right :: distinct struct {
	left: ^Left,
	v:    int,
}
Pair :: distinct [2]My_Int

LIMIT :: My_Int(0x10)
DOUBLE :: LIMIT * 2 + 1
HALF :: My_F(2.5)
UNTYPED :: 7
#assert(DOUBLE == 0x21)
#assert(HALF * 2 == 5.0)

when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
	@(static) counter: My_Int
	@(static) table: Pair
	@(static) origin: D_Vec
} else {
	counter: My_Int = 3
	table := Pair{4, 5}
	origin := D_Vec{1, 2}
}

pick :: proc(a, b: $T) -> T {
	return a < b ? b : a
}

swap :: proc(p: Pair) -> Pair {
	return Pair{p[1], p[0]}
}

grow :: proc(v: D_Vec, by: My_Int) -> D_Vec {
	return D_Vec{v.x + int(by), v.y * 2}
}

main_ :: proc() -> int {
	when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
		counter = 3
		table = Pair{4, 5}
		origin = D_Vec{1, 2}
	}

	r := 0
	counter += LIMIT
	r += int(counter)
	arr: [DOUBLE]u8
	r += len(arr)
	u: My_Int = UNTYPED
	r += int(u + UNTYPED)
	f: My_F = UNTYPED
	r += int(f + HALF)
	r += int(pick(My_Int(3), 9))
	s := swap(table)
	r += int(s[0]) * 2 + int(s[1])
	g := grow(origin, 4)
	r += g.x + g.y
	plain := Vec(int)(g)
	r += plain.y
	l := Left{nil, 1}
	rr := Right{&l, 2}
	l.right = &rr
	r += l.right.left.right.v
	return r
}

run_test(t, `distinct_constants_globals_and_generics`, `
package main

My_Int :: distinct int
My_F :: distinct f64
Vec :: struct($T: typeid) {
	x, y: T,
}
D_Vec :: distinct Vec(int)
Left :: distinct struct {
	right: ^Right,
	v:     int,
}
Right :: distinct struct {
	left: ^Left,
	v:    int,
}
Pair :: distinct [2]My_Int

LIMIT :: My_Int(0x10)
DOUBLE :: LIMIT * 2 + 1
HALF :: My_F(2.5)
UNTYPED :: 7
#assert(DOUBLE == 0x21)
#assert(HALF * 2 == 5.0)

when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
	@(static) counter: My_Int
	@(static) table: Pair
	@(static) origin: D_Vec
} else {
	counter: My_Int = 3
	table := Pair{4, 5}
	origin := D_Vec{1, 2}
}

pick :: proc(a, b: $T) -> T {
	return a < b ? b : a
}

swap :: proc(p: Pair) -> Pair {
	return Pair{p[1], p[0]}
}

grow :: proc(v: D_Vec, by: My_Int) -> D_Vec {
	return D_Vec{v.x + int(by), v.y * 2}
}

main :: proc() -> int {
	when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
		counter = 3
		table = Pair{4, 5}
		origin = D_Vec{1, 2}
	}

	r := 0
	counter += LIMIT
	r += int(counter)
	arr: [DOUBLE]u8
	r += len(arr)
	u: My_Int = UNTYPED
	r += int(u + UNTYPED)
	f: My_F = UNTYPED
	r += int(f + HALF)
	r += int(pick(My_Int(3), 9))
	s := swap(table)
	r += int(s[0]) * 2 + int(s[1])
	g := grow(origin, 4)
	r += g.x + g.y
	plain := Vec(int)(g)
	r += plain.y
	l := Left{nil, 1}
	rr := Right{&l, 2}
	l.right = &rr
	r += l.right.left.right.v
	return r
}
`, main_())
}
@(test) distinct_conversions_and_transmutes :: proc(t: ^testing.T) {



Bits :: distinct u32
Real :: distinct f32
Flag :: distinct bool
Name :: distinct string
P :: struct {
	x, y: int,
}
Q :: struct {
	x, y: int,
}
D_P :: distinct P
Mat :: distinct [2][2]int
Shape :: union {
	P,
	D_P,
}

GREETING :: Name("hey")
ORIGIN :: D_P{3, 4}
when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
	@(static) greeting: Name
	@(static) global_flag: Flag
} else {
	greeting := GREETING
	global_flag: Flag = true
}

classify :: proc(s: Shape) -> int {
	switch v in s {
	case P:
		return v.x
	case D_P:
		return v.y * 0x10
	}
	return 0
}

main_ :: proc() -> int {
	when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
		greeting = GREETING
		global_flag = true
	}

	r := 0
	f := Real(1.0)
	bits := transmute(Bits)f
	if bits == 0x3f80_0000 do r += 1
	back := transmute(Real)bits
	if back == 1.0 do r += 2
	raw := transmute(u32)back
	if Bits(raw) == bits do r += 4
	q := Q(P{5, 6})
	r += q.x
	dp := D_P(q)
	r += dp.y
	m := Mat{{1, 2}, {3, 4}}
	plain := cast([2][2]int)m
	r += plain[1][0] + m[1][1]
	fl := Flag(r > 3)
	for i := 0; fl; i += 1 {
		r += 1
		fl = Flag(i < 2)
	}
	r += 1 if global_flag else 0
	n: Name = "hey"
	#assert(GREETING == "hey" && GREETING != Name("nope"))
	r += len(greeting) * 0x10
	r += len(n[1:])
	r += classify(P{2, 0}) + classify(D_P{0, 3})
	c := ORIGIN
	r += c.x * c.y
	x: Bits = 0xf0
	x |= 0x0f
	x >>= 4
	r += int(x)
	return r
}

run_test(t, `distinct_conversions_and_transmutes`, `
package main

Bits :: distinct u32
Real :: distinct f32
Flag :: distinct bool
Name :: distinct string
P :: struct {
	x, y: int,
}
Q :: struct {
	x, y: int,
}
D_P :: distinct P
Mat :: distinct [2][2]int
Shape :: union {
	P,
	D_P,
}

GREETING :: Name("hey")
ORIGIN :: D_P{3, 4}
when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
	@(static) greeting: Name
	@(static) global_flag: Flag
} else {
	greeting := GREETING
	global_flag: Flag = true
}

classify :: proc(s: Shape) -> int {
	switch v in s {
	case P:
		return v.x
	case D_P:
		return v.y * 0x10
	}
	return 0
}

main :: proc() -> int {
	when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
		greeting = GREETING
		global_flag = true
	}

	r := 0
	f := Real(1.0)
	bits := transmute(Bits)f
	if bits == 0x3f80_0000 do r += 1
	back := transmute(Real)bits
	if back == 1.0 do r += 2
	raw := transmute(u32)back
	if Bits(raw) == bits do r += 4
	q := Q(P{5, 6})
	r += q.x
	dp := D_P(q)
	r += dp.y
	m := Mat{{1, 2}, {3, 4}}
	plain := cast([2][2]int)m
	r += plain[1][0] + m[1][1]
	fl := Flag(r > 3)
	for i := 0; fl; i += 1 {
		r += 1
		fl = Flag(i < 2)
	}
	r += 1 if global_flag else 0
	n: Name = "hey"
	#assert(GREETING == "hey" && GREETING != Name("nope"))
	r += len(greeting) * 0x10
	r += len(n[1:])
	r += classify(P{2, 0}) + classify(D_P{0, 3})
	c := ORIGIN
	r += c.x * c.y
	x: Bits = 0xf0
	x |= 0x0f
	x >>= 4
	r += int(x)
	return r
}
`, main_())
}
@(test) transmute_between_floats_and_integers :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	f := f64(-2.0)
	bits := transmute(i64)f
	g := transmute(f64)(bits + 0)
	u := u32(0x4040_0000)
	h := transmute(f32)u
	r := 0
	if bits == transmute(i64)u64(0xc000_0000_0000_0000) do r += 1
	if g == -2.0 do r += 2
	if h == 3.0 do r += 4
	return r
}

run_test(t, `transmute_between_floats_and_integers`, `
package main

main :: proc() -> int {
	f := f64(-2.0)
	bits := transmute(i64)f
	g := transmute(f64)(bits + 0)
	u := u32(0x4040_0000)
	h := transmute(f32)u
	r := 0
	if bits == transmute(i64)u64(0xc000_0000_0000_0000) do r += 1
	if g == -2.0 do r += 2
	if h == 3.0 do r += 4
	return r
}
`, main_())
}
@(test) union_params_from_variant_values :: proc(t: ^testing.T) {



Var :: union {
	int,
	u8,
}

which :: proc(v: Var) -> int {
	switch t in v {
	case int:
		return t
	case u8:
		return int(t) * 0x10
	}
	return 0x50
}

main_ :: proc() -> int {
	x := int(3)
	y := u8(2)
	v: Var = x
	return which(x) + which(y) + which(int(1)) + which(v)
}

run_test(t, `union_params_from_variant_values`, `
package main

Var :: union {
	int,
	u8,
}

which :: proc(v: Var) -> int {
	switch t in v {
	case int:
		return t
	case u8:
		return int(t) * 0x10
	}
	return 0x50
}

main :: proc() -> int {
	x := int(3)
	y := u8(2)
	v: Var = x
	return which(x) + which(y) + which(int(1)) + which(v)
}
`, main_())
}
@(test) generic_param_type_literals_are_shared :: proc(t: ^testing.T) {



get :: proc(v: $T, x: struct {
		a: int,
	}, e: enum {
		A,
		B,
	}) -> int {
	return int(v) + x.a * (int(e) + 1)
}

main_ :: proc() -> int {
	r := get(1, {2}, .A)
	r += get(4, {5}, .B)
	r += get(u8(7), {8}, .B)
	r += get(u8(9), {1}, .A)
	return r
}

run_test(t, `generic_param_type_literals_are_shared`, `
package main

get :: proc(v: $T, x: struct {
		a: int,
	}, e: enum {
		A,
		B,
	}) -> int {
	return int(v) + x.a * (int(e) + 1)
}

main :: proc() -> int {
	r := get(1, {2}, .A)
	r += get(4, {5}, .B)
	r += get(u8(7), {8}, .B)
	r += get(u8(9), {1}, .A)
	return r
}
`, main_())
}
@(test) fail_generic_param_type_literals_are_shared :: proc(t: ^testing.T) {
run_test(t, `fail_generic_param_type_literals_are_shared`, `
package main

get :: proc(v: $T, x: struct {
		a: int,
	}) -> int {
	return x.a
}

main :: proc() -> int {
	r := get(1, {2})
	r += get(3, "same instance")
	r += get(u8(4), {5})
	r += get(u8(6), "other instance")
	return r
}
`, 0)
}
@(test) fail_distinct_assignability :: proc(t: ^testing.T) {
run_test(t, `fail_distinct_assignability`, `
package main

My_Int :: distinct int
Other :: distinct int
My_Str :: distinct string
Flag :: distinct bool
P :: struct {
	x, y: int,
}
Q :: struct {
	y, x: int,
}
D_P :: distinct P
TYPED :: int(5)
TYPED_S : string : "x"

main :: proc() -> int {
	a: My_Int = 1
	b: int = 2
	a = b
	b = a
	c := a + b
	o: Other = 3
	o = a
	t: My_Int = TYPED
	s: My_Str = TYPED_S
	f: Flag = true
	plain := false
	g: bool = f && plain
	p := P{1, 2}
	q := Q(p)
	dp: D_P = p
	ds := cast([]P)[]D_P{}
	return int(a) + c
}
`, 0)
}
@(test) fail_distinct_declarations :: proc(t: ^testing.T) {
run_test(t, `fail_distinct_declarations`, `
package main

A :: distinct A
B :: distinct C
C :: distinct B
D :: distinct ^D
E :: distinct [size_of(E)]int
F :: distinct struct {
	f: F,
}
P :: distinct proc(x: int)
V :: struct($T: typeid) {
	x: T,
}
D_V :: distinct V
SIMD :: distinct #simd[4]i32
INLINE :: [2]distinct int

main :: proc() -> int {
	L :: distinct L
	x: distinct int
	return 0
}
`, 0)
}
@(test) raw_union_and_align_layouts :: proc(t: ^testing.T) {



U :: struct #raw_union {
	a: u8,
	b: u64,
	c: [3]u32,
}
Small :: struct #raw_union {
	a: u8,
	b: [3]u8,
}
A2 :: struct #align(2) {
	x: u64,
	y: u8,
}
A32 :: struct #align(32) {
	x: u64,
	y: u8,
}
UA :: struct #raw_union #align(16) {
	a: u8,
	b: [3]u8,
}
P :: struct #packed {
	a: u8,
	b: u64,
	c: u16,
}
PU :: struct #raw_union #packed {
	a: u8,
	b: u64,
}
E :: struct #align(8) {}
G :: struct($T: typeid) #align(2 * align_of(T)) {
	a: T,
}
Holder :: struct {
	tag: u8,
	u:   U,
}

#assert(size_of(U) == 16 && align_of(U) == 8)
#assert(size_of(Small) == 3 && align_of(Small) == 1)
#assert(size_of(A2) == 10 && align_of(A2) == 2)
#assert(size_of(A32) == 32 && align_of(A32) == 32)
#assert(size_of(UA) == 16 && align_of(UA) == 16)
#assert(size_of(P) == 11 && align_of(P) == 1)
#assert(size_of(PU) == 8 && align_of(PU) == 1)
#assert(size_of(E) == 0 && align_of(E) == 8)
#assert(size_of(G(u32)) == 8 && align_of(G(u32)) == 8)
#assert(size_of(G(u16)) == 4 && align_of(G(u16)) == 4)
#assert(size_of(Holder) == 24)
#assert(size_of([3]U) == 48)

main_ :: proc() -> int {
	p := P{1, 0x0102_0304_0506_0708, 0x0a0b}
	p.b += 1
	r := int(p.a) + int(p.b & 0xff) + int(p.c)
	g: G(u16)
	g.a = 7
	return r + int(g.a) + size_of(A2) + align_of(A32)
}

run_test(t, `raw_union_and_align_layouts`, `
package main

U :: struct #raw_union {
	a: u8,
	b: u64,
	c: [3]u32,
}
Small :: struct #raw_union {
	a: u8,
	b: [3]u8,
}
A2 :: struct #align(2) {
	x: u64,
	y: u8,
}
A32 :: struct #align(32) {
	x: u64,
	y: u8,
}
UA :: struct #raw_union #align(16) {
	a: u8,
	b: [3]u8,
}
P :: struct #packed {
	a: u8,
	b: u64,
	c: u16,
}
PU :: struct #raw_union #packed {
	a: u8,
	b: u64,
}
E :: struct #align(8) {}
G :: struct($T: typeid) #align(2 * align_of(T)) {
	a: T,
}
Holder :: struct {
	tag: u8,
	u:   U,
}

#assert(size_of(U) == 16 && align_of(U) == 8)
#assert(size_of(Small) == 3 && align_of(Small) == 1)
#assert(size_of(A2) == 10 && align_of(A2) == 2)
#assert(size_of(A32) == 32 && align_of(A32) == 32)
#assert(size_of(UA) == 16 && align_of(UA) == 16)
#assert(size_of(P) == 11 && align_of(P) == 1)
#assert(size_of(PU) == 8 && align_of(PU) == 1)
#assert(size_of(E) == 0 && align_of(E) == 8)
#assert(size_of(G(u32)) == 8 && align_of(G(u32)) == 8)
#assert(size_of(G(u16)) == 4 && align_of(G(u16)) == 4)
#assert(size_of(Holder) == 24)
#assert(size_of([3]U) == 48)

main :: proc() -> int {
	p := P{1, 0x0102_0304_0506_0708, 0x0a0b}
	p.b += 1
	r := int(p.a) + int(p.b & 0xff) + int(p.c)
	g: G(u16)
	g.a = 7
	return r + int(g.a) + size_of(A2) + align_of(A32)
}
`, main_())
}
@(test) raw_union_type_punning :: proc(t: ^testing.T) {



F_Bits :: struct #raw_union {
	f: f32,
	u: u32,
}
D_Bits :: struct #raw_union {
	f: f64,
	u: u64,
	h: [2]u32,
}

to_bits :: proc(f: f32) -> u32 {
	b: F_Bits
	b.f = f
	return b.u
}

from_bits :: proc(u: u32) -> f32 {
	b := F_Bits{u = u}
	return b.f
}

main_ :: proc() -> int {
	r := 0
	if to_bits(1.0) == 0x3f80_0000 do r += 1
	if to_bits(-2.0) == 0xc000_0000 do r += 2
	if from_bits(0x4040_0000) == 3.0 do r += 4
	r += size_of(F_Bits)

	d: D_Bits
	d.f = 1.0
	if d.u == 0x3ff0_0000_0000_0000 do r += 8
	if d.h[1] == 0x3ff0_0000 && d.h[0] == 0 do r += 0x10
	d.h[0] = 1
	if d.u == 0x3ff0_0000_0000_0001 do r += 0x20
	d.u = 0xc000_0000_0000_0000
	if d.f == -2.0 do r += 0x40
	return r
}

run_test(t, `raw_union_type_punning`, `
package main

F_Bits :: struct #raw_union {
	f: f32,
	u: u32,
}
D_Bits :: struct #raw_union {
	f: f64,
	u: u64,
	h: [2]u32,
}

to_bits :: proc(f: f32) -> u32 {
	b: F_Bits
	b.f = f
	return b.u
}

from_bits :: proc(u: u32) -> f32 {
	b := F_Bits{u = u}
	return b.f
}

main :: proc() -> int {
	r := 0
	if to_bits(1.0) == 0x3f80_0000 do r += 1
	if to_bits(-2.0) == 0xc000_0000 do r += 2
	if from_bits(0x4040_0000) == 3.0 do r += 4
	r += size_of(F_Bits)

	d: D_Bits
	d.f = 1.0
	if d.u == 0x3ff0_0000_0000_0000 do r += 8
	if d.h[1] == 0x3ff0_0000 && d.h[0] == 0 do r += 0x10
	d.h[0] = 1
	if d.u == 0x3ff0_0000_0000_0001 do r += 0x20
	d.u = 0xc000_0000_0000_0000
	if d.f == -2.0 do r += 0x40
	return r
}
`, main_())
}
@(test) raw_union_nested_in_structs_and_arrays :: proc(t: ^testing.T) {



U :: struct #raw_union {
	i: i32,
	b: [4]u8,
}
Holder :: struct {
	tag: u8,
	u:   U,
	us:  [2]U,
}

main_ :: proc() -> int {
	h: Holder
	h.tag = 3
	h.u.i = 0x0403_0201
	h.us[0].b[0] = 0xff
	h.us[1].i = -1
	r := int(h.tag) + int(h.u.b[0]) + int(h.u.b[3]) + int(h.us[0].i) + int(h.us[1].b[2])

	arr: [3]U
	for &e, i in arr do e.i = i32(i) * 0x100
	for e in arr do r += int(e.b[1])
	return r
}

run_test(t, `raw_union_nested_in_structs_and_arrays`, `
package main

U :: struct #raw_union {
	i: i32,
	b: [4]u8,
}
Holder :: struct {
	tag: u8,
	u:   U,
	us:  [2]U,
}

main :: proc() -> int {
	h: Holder
	h.tag = 3
	h.u.i = 0x0403_0201
	h.us[0].b[0] = 0xff
	h.us[1].i = -1
	r := int(h.tag) + int(h.u.b[0]) + int(h.u.b[3]) + int(h.us[0].i) + int(h.us[1].b[2])

	arr: [3]U
	for &e, i in arr do e.i = i32(i) * 0x100
	for e in arr do r += int(e.b[1])
	return r
}
`, main_())
}
@(test) raw_union_and_aligned_structs_by_value :: proc(t: ^testing.T) {



D :: struct #raw_union {
	f: f64,
	i: u64,
}

swap_d :: proc(d: D) -> D {
	return D{i = d.i ~ 0x8000_0000_0000_0000}
}

Halves :: struct #raw_union {
	wide:   u64,
	halves: [2]u32,
}
// the bigger field is not the last one
Mix :: struct #raw_union {
	big:   [3]u32,
	small: u16,
}
Wide :: struct #raw_union {
	a: [3]u64,
	b: u8,
}
Aligned :: struct #align(32) {
	x: int,
	y: f32,
}
Padded :: struct #align(16) {
	x: u32,
}
Wrap :: struct {
	u: Halves,
	n: int,
}

flip :: proc(h: Halves) -> Halves {
	return Halves{halves = {h.halves[1], h.halves[0]}}
}

mix :: proc(m: Mix) -> Mix {
	r := m
	r.big[2] += u32(r.small)
	return r
}

wide :: proc(w: Wide) -> Wide {
	r := w
	r.a[2] = u64(r.b) + r.a[1]
	return r
}

aligned :: proc(a: Aligned, k: int) -> Aligned {
	return Aligned{a.x * k, a.y + 1}
}

padded :: proc(p: Padded, q: Padded) -> Padded {
	return Padded{p.x * 0x10 + q.x}
}

wrap :: proc(w: Wrap) -> Wrap {
	return Wrap{Halves{wide = w.u.wide << 4}, w.n + 1}
}

main_ :: proc() -> int {
	r := 0
	h := flip(Halves{wide = 0x0000_0002_0000_0001})
	if h.wide == 0x0000_0001_0000_0002 do r += 1
	m := mix(Mix{big = {0x1_0005, 2, 3}})
	if m.big[2] == 8 && m.small == 5 do r += 2
	w := wide(Wide{a = {5, 6, 7}})
	if w.a[2] == 11 do r += 4
	a := aligned(Aligned{3, 0.5}, 4)
	if a.x == 12 && a.y == 1.5 do r += 8
	wr := wrap(Wrap{Halves{wide = 0x10}, 9})
	if wr.u.halves[0] == 0x100 && wr.n == 10 do r += 0x10
	p := padded(Padded{3}, Padded{4})
	if p.x == 0x34 do r += 0x20
	if swap_d(D{f = 2.0}).f == -2.0 do r += 0x40
	return r
}

run_test(t, `raw_union_and_aligned_structs_by_value`, `
package main

D :: struct #raw_union {
	f: f64,
	i: u64,
}

swap_d :: proc(d: D) -> D {
	return D{i = d.i ~ 0x8000_0000_0000_0000}
}

Halves :: struct #raw_union {
	wide:   u64,
	halves: [2]u32,
}
// the bigger field is not the last one
Mix :: struct #raw_union {
	big:   [3]u32,
	small: u16,
}
Wide :: struct #raw_union {
	a: [3]u64,
	b: u8,
}
Aligned :: struct #align(32) {
	x: int,
	y: f32,
}
Padded :: struct #align(16) {
	x: u32,
}
Wrap :: struct {
	u: Halves,
	n: int,
}

flip :: proc(h: Halves) -> Halves {
	return Halves{halves = {h.halves[1], h.halves[0]}}
}

mix :: proc(m: Mix) -> Mix {
	r := m
	r.big[2] += u32(r.small)
	return r
}

wide :: proc(w: Wide) -> Wide {
	r := w
	r.a[2] = u64(r.b) + r.a[1]
	return r
}

aligned :: proc(a: Aligned, k: int) -> Aligned {
	return Aligned{a.x * k, a.y + 1}
}

padded :: proc(p: Padded, q: Padded) -> Padded {
	return Padded{p.x * 0x10 + q.x}
}

wrap :: proc(w: Wrap) -> Wrap {
	return Wrap{Halves{wide = w.u.wide << 4}, w.n + 1}
}

main :: proc() -> int {
	r := 0
	h := flip(Halves{wide = 0x0000_0002_0000_0001})
	if h.wide == 0x0000_0001_0000_0002 do r += 1
	m := mix(Mix{big = {0x1_0005, 2, 3}})
	if m.big[2] == 8 && m.small == 5 do r += 2
	w := wide(Wide{a = {5, 6, 7}})
	if w.a[2] == 11 do r += 4
	a := aligned(Aligned{3, 0.5}, 4)
	if a.x == 12 && a.y == 1.5 do r += 8
	wr := wrap(Wrap{Halves{wide = 0x10}, 9})
	if wr.u.halves[0] == 0x100 && wr.n == 10 do r += 0x10
	p := padded(Padded{3}, Padded{4})
	if p.x == 0x34 do r += 0x20
	if swap_d(D{f = 2.0}).f == -2.0 do r += 0x40
	return r
}
`, main_())
}
@(test) raw_union_composite_literals :: proc(t: ^testing.T) {



U :: struct #raw_union {
	a: u8,
	b: u32,
}
Pair :: struct {
	x: U,
	y: U,
}

make_u :: proc(x: u32) -> U {
	return {b = x}
}

main_ :: proc() -> int {
	z := U{}
	u := U{a = 0xff}
	p := Pair{x = {b = 0x10}, y = U{a = 2}}
	g := make_u(0x0102_0304)
	return int(z.b) + int(u.b) + int(p.x.a) + int(p.y.b) + int(g.a)
}

run_test(t, `raw_union_composite_literals`, `
package main

U :: struct #raw_union {
	a: u8,
	b: u32,
}
Pair :: struct {
	x: U,
	y: U,
}

make_u :: proc(x: u32) -> U {
	return {b = x}
}

main :: proc() -> int {
	z := U{}
	u := U{a = 0xff}
	p := Pair{x = {b = 0x10}, y = U{a = 2}}
	g := make_u(0x0102_0304)
	return int(z.b) + int(u.b) + int(p.x.a) + int(p.y.b) + int(g.a)
}
`, main_())
}
@(test) fail_struct_directives :: proc(t: ^testing.T) {
run_test(t, `fail_struct_directives`, `
package main

H :: struct #align(3) {
	a: u8,
}
I :: struct #align(0) {
	a: u8,
}
J :: struct #align(true) {
	a: u8,
}
K :: struct #packed #align(4) {
	a: u8,
}
U :: struct #raw_union {
	a: u8,
	b: u64,
}

main :: proc() -> int {
	c := U{a = 1, b = 2}
	d := U{1}
	_ = c
	_ = d
	return 0
}
`, 0)
}
@(test) float_int_store_forwarding_f32_store_u32_load :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	b: u32
	(^f32)(&b)^ = 1.0
	return int(b)
}

run_test(t, `float_int_store_forwarding_f32_store_u32_load`, `
package main

main :: proc() -> int {
	b: u32
	(^f32)(&b)^ = 1.0
	return int(b)
}
`, main_())
}
@(test) float_int_store_forwarding_u32_store_f32_load :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	f: f32
	(^u32)(&f)^ = 0x4040_0000
	return f == 3.0 ? 1 : 0
}

run_test(t, `float_int_store_forwarding_u32_store_f32_load`, `
package main

main :: proc() -> int {
	f: f32
	(^u32)(&f)^ = 0x4040_0000
	return f == 3.0 ? 1 : 0
}
`, main_())
}
@(test) float_int_store_forwarding_f64_store_u64_load :: proc(t: ^testing.T) {



bits :: proc(f: f64) -> u64 {
	b: u64
	(^f64)(&b)^ = f
	return b
}

main_ :: proc() -> int {
	return int(bits(2.0) >> 52)
}

run_test(t, `float_int_store_forwarding_f64_store_u64_load`, `
package main

bits :: proc(f: f64) -> u64 {
	b: u64
	(^f64)(&b)^ = f
	return b
}

main :: proc() -> int {
	return int(bits(2.0) >> 52)
}
`, main_())
}
@(test) float_int_store_forwarding_u64_store_f64_load :: proc(t: ^testing.T) {



from_bits :: proc(u: u64) -> f64 {
	f: f64
	(^u64)(&f)^ = u
	return f
}

main_ :: proc() -> int {
	return from_bits(0xc000_0000_0000_0000) == -2.0 ? 1 : 0
}

run_test(t, `float_int_store_forwarding_u64_store_f64_load`, `
package main

from_bits :: proc(u: u64) -> f64 {
	f: f64
	(^u64)(&f)^ = u
	return f
}

main :: proc() -> int {
	return from_bits(0xc000_0000_0000_0000) == -2.0 ? 1 : 0
}
`, main_())
}
@(test) float_int_store_forwarding_f64_struct_by_value :: proc(t: ^testing.T) {



D :: struct {
	f: f64,
}

twice :: proc(d: D) -> D {
	return D{d.f * 2}
}

main_ :: proc() -> int {
	return twice(D{2.0}).f == 4.0 ? 1 : 0
}

run_test(t, `float_int_store_forwarding_f64_struct_by_value`, `
package main

D :: struct {
	f: f64,
}

twice :: proc(d: D) -> D {
	return D{d.f * 2}
}

main :: proc() -> int {
	return twice(D{2.0}).f == 4.0 ? 1 : 0
}
`, main_())
}
@(test) float_int_store_forwarding_f32_pair_struct_by_value :: proc(t: ^testing.T) {



Pair :: struct {
	big: [2]f32,
}

sum :: proc(p: Pair) -> Pair {
	r := p
	r.big[1] += r.big[0]
	return r
}

main_ :: proc() -> int {
	return sum(Pair{{1, 2}}).big[1] == 3 ? 1 : 0
}

run_test(t, `float_int_store_forwarding_f32_pair_struct_by_value`, `
package main

Pair :: struct {
	big: [2]f32,
}

sum :: proc(p: Pair) -> Pair {
	r := p
	r.big[1] += r.big[0]
	return r
}

main :: proc() -> int {
	return sum(Pair{{1, 2}}).big[1] == 3 ? 1 : 0
}
`, main_())
}
@(test) float_int_store_forwarding_raw_union_punning :: proc(t: ^testing.T) {



Bits :: struct #raw_union {
	f: f32,
	u: u32,
}

main_ :: proc() -> int {
	b: Bits
	b.f = -2.0
	return int(b.u >> 16)
}

run_test(t, `float_int_store_forwarding_raw_union_punning`, `
package main

Bits :: struct #raw_union {
	f: f32,
	u: u32,
}

main :: proc() -> int {
	b: Bits
	b.f = -2.0
	return int(b.u >> 16)
}
`, main_())
}
@(test) mixed_access_sizes_after_zero_init :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	r := 0
	d: u64
	(^f64)(&d)^ = 1.0
	if d == 0x3ff0_0000_0000_0000 do r += 1
	if (^[2]u32)(&d)[1] == 0x3ff0_0000 && (^[2]u32)(&d)[0] == 0 do r += 2
	(^[2]u32)(&d)[0] = 1
	if d == 0x3ff0_0000_0000_0001 do r += 4
	return r
}

run_test(t, `mixed_access_sizes_after_zero_init`, `
package main

main :: proc() -> int {
	r := 0
	d: u64
	(^f64)(&d)^ = 1.0
	if d == 0x3ff0_0000_0000_0000 do r += 1
	if (^[2]u32)(&d)[1] == 0x3ff0_0000 && (^[2]u32)(&d)[0] == 0 do r += 2
	(^[2]u32)(&d)[0] = 1
	if d == 0x3ff0_0000_0000_0001 do r += 4
	return r
}
`, main_())
}
@(test) two_locals_read_through_loops_dead_node :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	h: i32
	h = 0x0403_0201
	arr: [3]i32
	for &e, i in arr do e = i32(i) * 0x100
	r := int((^[4]u8)(&h)[3])
	for &e in arr do r += int((^[4]u8)(&e)[1])
	return r
}

run_test(t, `two_locals_read_through_loops_dead_node`, `
package main

main :: proc() -> int {
	h: i32
	h = 0x0403_0201
	arr: [3]i32
	for &e, i in arr do e = i32(i) * 0x100
	r := int((^[4]u8)(&h)[3])
	for &e in arr do r += int((^[4]u8)(&e)[1])
	return r
}
`, main_())
}
@(test) address_taken_locals_in_switch_clauses :: proc(t: ^testing.T) {



V :: union {
	int,
	bool,
}

bump :: proc(p: ^int) {
	p^ += 0x100
}

pick :: proc(k: int) -> int {
	switch k {
	case 1:
		x := 0x10
		p := &x
		p^ += 0x1
		return x
	case 2:
		y := 0x20
		bump(&y)
		return y
	}
	return 0
}

main_ :: proc() -> int {
	r := pick(1) + pick(2)
	v: V = 3
	switch t in v {
	case int:
		z := t
		p := &z
		p^ += 0x1000
		bump(&z)
		r += z
	case bool:
		w := 0x5
		bump(&w)
		r += w
	}
	return r & 0xffff
}

run_test(t, `address_taken_locals_in_switch_clauses`, `
package main

V :: union {
	int,
	bool,
}

bump :: proc(p: ^int) {
	p^ += 0x100
}

pick :: proc(k: int) -> int {
	switch k {
	case 1:
		x := 0x10
		p := &x
		p^ += 0x1
		return x
	case 2:
		y := 0x20
		bump(&y)
		return y
	}
	return 0
}

main :: proc() -> int {
	r := pick(1) + pick(2)
	v: V = 3
	switch t in v {
	case int:
		z := t
		p := &z
		p^ += 0x1000
		bump(&z)
		r += z
	case bool:
		w := 0x5
		bump(&w)
		r += w
	}
	return r & 0xffff
}
`, main_())
}
@(test) bit_set_enum_operators :: proc(t: ^testing.T) {



Color :: enum {
	Red,
	Green = 3,
	Blue,
	Black = 7,
}

Colors :: bit_set[Color]

combine :: proc(a, b: Colors) -> int {
	r := 0
	r = r * 0x100 + int(transmute(u8)(a + b))
	r = r * 0x100 + int(transmute(u8)(a - b))
	r = r * 0x100 + int(transmute(u8)(a & b))
	r = r * 0x100 + int(transmute(u8)(a | b))
	r = r * 0x100 + int(transmute(u8)(a ~ b))
	r = r * 0x100 + int(transmute(u8)(a &~ b))
	return r
}

compare :: proc(a, b: Colors) -> int {
	r := 0
	if a == b do r |= 0x01
	if a != b do r |= 0x02
	if a <= b do r |= 0x04
	if a < b do r |= 0x08
	if a >= b do r |= 0x10
	if a > b do r |= 0x20
	return r
}

membership :: proc(s: Colors, c: Color) -> int {
	r := 0
	if c in s do r |= 0x1
	if c not_in s do r |= 0x2
	return r
}

invert :: proc(s: Colors) -> Colors {
	return ~s
}

main_ :: proc() -> int {
	#assert(size_of(Colors) == 1)
	#assert(Colors{.Red, .Blue} + Colors{.Green} == Colors{.Red, .Green, .Blue})
	#assert(Colors{.Red, .Blue} - Colors{.Blue, .Black} == Colors{.Red})
	#assert(Colors{.Red, .Blue} & Colors{.Blue, .Black} == Colors{.Blue})
	#assert(Colors{.Red, .Blue} | Colors{.Black} == Colors{.Red, .Blue, .Black})
	#assert(Colors{.Red, .Blue} ~ Colors{.Blue, .Black} == Colors{.Red, .Black})
	#assert(Colors{.Red, .Blue} &~ Colors{.Red} == Colors{.Blue})
	#assert(Colors{.Red} != Colors{.Blue})
	#assert(Colors{.Red} <= Colors{.Red, .Blue} && Colors{.Red} < Colors{.Red, .Blue})
	#assert(Colors{.Red} <= Colors{.Red} && !(Colors{.Red} < Colors{.Red}))
	#assert(Colors{.Red, .Blue} >= Colors{.Blue} && Colors{.Red, .Blue} > Colors{.Blue})
	#assert(!(Colors{.Red} >= Colors{.Blue}))
	#assert(.Green in Colors{.Green} && .Red not_in Colors{.Green})
	#assert(~Colors{.Red, .Green} == Colors{.Blue, .Black})

	r := card(Colors{.Red, .Blue, .Black}) * 0x10 + card(Colors{})
	r = r * 0x1000000 + combine({.Red, .Blue}, {.Blue, .Black})
	r ~= combine({}, {.Green})
	r = r * 0x40 + compare({.Red}, {.Red, .Blue})
	r = r * 0x40 + compare({.Red, .Blue}, {.Red})
	r = r * 0x40 + compare({.Blue}, {.Blue})
	r = r * 0x40 + compare({.Green}, {.Blue})
	r = r * 0x4 + membership({.Green, .Black}, .Black)
	r = r * 0x4 + membership({.Green, .Black}, .Red)
	r = r * 0x4 + membership({}, .Green)

	s := Colors{.Red}
	s += {.Blue}
	s |= {.Black}
	s -= {.Red}
	s ~= {.Green}
	s &= Colors{.Green, .Blue}
	s &~= {.Green}
	r = r * 0x100 + int(transmute(u8)s)
	r = r * 0x100 + int(transmute(u8)invert(s))
	r = r * 0x100 + int(transmute(u8)invert({}))
	r = r * 0x10 + card(s) + card(invert(s)) * 0x4
	return r
}

run_test(t, `bit_set_enum_operators`, `
package main

Color :: enum {
	Red,
	Green = 3,
	Blue,
	Black = 7,
}

Colors :: bit_set[Color]

combine :: proc(a, b: Colors) -> int {
	r := 0
	r = r * 0x100 + int(transmute(u8)(a + b))
	r = r * 0x100 + int(transmute(u8)(a - b))
	r = r * 0x100 + int(transmute(u8)(a & b))
	r = r * 0x100 + int(transmute(u8)(a | b))
	r = r * 0x100 + int(transmute(u8)(a ~ b))
	r = r * 0x100 + int(transmute(u8)(a &~ b))
	return r
}

compare :: proc(a, b: Colors) -> int {
	r := 0
	if a == b do r |= 0x01
	if a != b do r |= 0x02
	if a <= b do r |= 0x04
	if a < b do r |= 0x08
	if a >= b do r |= 0x10
	if a > b do r |= 0x20
	return r
}

membership :: proc(s: Colors, c: Color) -> int {
	r := 0
	if c in s do r |= 0x1
	if c not_in s do r |= 0x2
	return r
}

invert :: proc(s: Colors) -> Colors {
	return ~s
}

main :: proc() -> int {
	#assert(size_of(Colors) == 1)
	#assert(Colors{.Red, .Blue} + Colors{.Green} == Colors{.Red, .Green, .Blue})
	#assert(Colors{.Red, .Blue} - Colors{.Blue, .Black} == Colors{.Red})
	#assert(Colors{.Red, .Blue} & Colors{.Blue, .Black} == Colors{.Blue})
	#assert(Colors{.Red, .Blue} | Colors{.Black} == Colors{.Red, .Blue, .Black})
	#assert(Colors{.Red, .Blue} ~ Colors{.Blue, .Black} == Colors{.Red, .Black})
	#assert(Colors{.Red, .Blue} &~ Colors{.Red} == Colors{.Blue})
	#assert(Colors{.Red} != Colors{.Blue})
	#assert(Colors{.Red} <= Colors{.Red, .Blue} && Colors{.Red} < Colors{.Red, .Blue})
	#assert(Colors{.Red} <= Colors{.Red} && !(Colors{.Red} < Colors{.Red}))
	#assert(Colors{.Red, .Blue} >= Colors{.Blue} && Colors{.Red, .Blue} > Colors{.Blue})
	#assert(!(Colors{.Red} >= Colors{.Blue}))
	#assert(.Green in Colors{.Green} && .Red not_in Colors{.Green})
	#assert(~Colors{.Red, .Green} == Colors{.Blue, .Black})

	r := card(Colors{.Red, .Blue, .Black}) * 0x10 + card(Colors{})
	r = r * 0x1000000 + combine({.Red, .Blue}, {.Blue, .Black})
	r ~= combine({}, {.Green})
	r = r * 0x40 + compare({.Red}, {.Red, .Blue})
	r = r * 0x40 + compare({.Red, .Blue}, {.Red})
	r = r * 0x40 + compare({.Blue}, {.Blue})
	r = r * 0x40 + compare({.Green}, {.Blue})
	r = r * 0x4 + membership({.Green, .Black}, .Black)
	r = r * 0x4 + membership({.Green, .Black}, .Red)
	r = r * 0x4 + membership({}, .Green)

	s := Colors{.Red}
	s += {.Blue}
	s |= {.Black}
	s -= {.Red}
	s ~= {.Green}
	s &= Colors{.Green, .Blue}
	s &~= {.Green}
	r = r * 0x100 + int(transmute(u8)s)
	r = r * 0x100 + int(transmute(u8)invert(s))
	r = r * 0x100 + int(transmute(u8)invert({}))
	r = r * 0x10 + card(s) + card(invert(s)) * 0x4
	return r
}
`, main_())
}
@(test) bit_set_integer_ranges :: proc(t: ^testing.T) {



Digits :: bit_set[3 ..< 10]
Around :: bit_set[-2 ..= 5]
Late :: bit_set[60 ..< 70]
Nine :: bit_set[0 ..= 8]
Huge :: bit_set[0 ..< 64]

digits :: proc(a, b: int) -> Digits {
	return Digits{3, a, b}
}

around :: proc(a: int) -> Around {
	return {a, -2, a + 1}
}

late :: proc(a: int) -> Late {
	return {a, 69}
}

huge :: proc(a, b: int) -> Huge {
	return {a, b}
}

tests :: proc(s: Digits, e: int) -> int {
	r := 0
	if e in s do r |= 0x1
	if e not_in s do r |= 0x2
	if s <= (Digits{3, 5, 9}) do r |= 0x4
	if s > (Digits{3}) do r |= 0x8
	return r
}

main_ :: proc() -> int {
	#assert(size_of(Digits) == 1)
	#assert(size_of(Around) == 1)
	#assert(size_of(Late) == 2)
	#assert(size_of(Nine) == 2)
	#assert(size_of(Huge) == 8)
	#assert(~Digits{3, 5} == Digits{4, 6, 7, 8, 9})
	#assert(4 in Digits{4} && 9 not_in Digits{4})
	#assert(Around{-2, 5} - Around{5} == Around{-2})

	r := card(~Digits{}) * 0x100 + card(~Huge{})
	r = r * 0x100 + int(transmute(u8)digits(5, 9))
	r = r * 0x100 + int(transmute(u8)around(0))
	r = r * 0x100 + int(transmute(u8)around(4))
	r = r * 0x10000 + int(transmute(u16)late(61))
	r ~= int(transmute(u64)huge(63, 0) >> 0x30)
	r ~= int(transmute(u64)huge(0x20, 7))
	r = r * 0x10 + tests(digits(5, 9), 5)
	r = r * 0x10 + tests(digits(4, 9), 6)
	r = r * 0x10 + tests(Digits{3}, 3)
	r = r * 0x100 + int(transmute(u8)~digits(4, 4))
	r = r * 0x100 + int(transmute(u16)~Nine{8})
	r = r * 0x10 + card(digits(6, 7)) + card(huge(1, 1))
	return r
}

run_test(t, `bit_set_integer_ranges`, `
package main

Digits :: bit_set[3 ..< 10]
Around :: bit_set[-2 ..= 5]
Late :: bit_set[60 ..< 70]
Nine :: bit_set[0 ..= 8]
Huge :: bit_set[0 ..< 64]

digits :: proc(a, b: int) -> Digits {
	return Digits{3, a, b}
}

around :: proc(a: int) -> Around {
	return {a, -2, a + 1}
}

late :: proc(a: int) -> Late {
	return {a, 69}
}

huge :: proc(a, b: int) -> Huge {
	return {a, b}
}

tests :: proc(s: Digits, e: int) -> int {
	r := 0
	if e in s do r |= 0x1
	if e not_in s do r |= 0x2
	if s <= (Digits{3, 5, 9}) do r |= 0x4
	if s > (Digits{3}) do r |= 0x8
	return r
}

main :: proc() -> int {
	#assert(size_of(Digits) == 1)
	#assert(size_of(Around) == 1)
	#assert(size_of(Late) == 2)
	#assert(size_of(Nine) == 2)
	#assert(size_of(Huge) == 8)
	#assert(~Digits{3, 5} == Digits{4, 6, 7, 8, 9})
	#assert(4 in Digits{4} && 9 not_in Digits{4})
	#assert(Around{-2, 5} - Around{5} == Around{-2})

	r := card(~Digits{}) * 0x100 + card(~Huge{})
	r = r * 0x100 + int(transmute(u8)digits(5, 9))
	r = r * 0x100 + int(transmute(u8)around(0))
	r = r * 0x100 + int(transmute(u8)around(4))
	r = r * 0x10000 + int(transmute(u16)late(61))
	r ~= int(transmute(u64)huge(63, 0) >> 0x30)
	r ~= int(transmute(u64)huge(0x20, 7))
	r = r * 0x10 + tests(digits(5, 9), 5)
	r = r * 0x10 + tests(digits(4, 9), 6)
	r = r * 0x10 + tests(Digits{3}, 3)
	r = r * 0x100 + int(transmute(u8)~digits(4, 4))
	r = r * 0x100 + int(transmute(u16)~Nine{8})
	r = r * 0x10 + card(digits(6, 7)) + card(huge(1, 1))
	return r
}
`, main_())
}
@(test) bit_set_iteration :: proc(t: ^testing.T) {



Color :: enum u8 {
	Red = 2,
	Green,
	Blue = 6,
	Black,
}

Colors :: bit_set[Color]
Digits :: bit_set[3 ..< 10]
Around :: bit_set[-2 ..= 5]
Huge :: bit_set[0 ..< 64]

colors :: proc(s: Colors) -> int {
	r := 0
	for c in s {
		r = r * 0x10 + int(c)
	}
	return r
}

digits :: proc(s: Digits) -> int {
	r := 0
	for d in s {
		if d == 7 do continue
		if d > 8 do break
		r = r * 0x10 + d
	}
	return r
}

around :: proc(s: Around) -> int {
	r := 0
	for e in s {
		r = r * 0x10 + e + 2
	}
	return r
}

huge :: proc(s: Huge) -> int {
	r := 0
	for e in s {
		r = r * 0x40 + e
	}
	return r
}

nested :: proc(a: Digits, b: Colors) -> int {
	r := 0
	for d in a {
		for c in b {
			r += d * int(c)
		}
	}
	return r
}

main_ :: proc() -> int {
	r := colors({.Red, .Blue, .Black})
	r = r * 0x1000 + colors({})
	r = r * 0x1000 + digits({3, 6, 7, 8, 9})
	r ~= around({-2, 0, 5}) << 0x10
	r ~= huge({0, 0x21, 63}) << 0x8
	r ~= nested({3, 4}, {.Green, .Black})
	return r
}

run_test(t, `bit_set_iteration`, `
package main

Color :: enum u8 {
	Red = 2,
	Green,
	Blue = 6,
	Black,
}

Colors :: bit_set[Color]
Digits :: bit_set[3 ..< 10]
Around :: bit_set[-2 ..= 5]
Huge :: bit_set[0 ..< 64]

colors :: proc(s: Colors) -> int {
	r := 0
	for c in s {
		r = r * 0x10 + int(c)
	}
	return r
}

digits :: proc(s: Digits) -> int {
	r := 0
	for d in s {
		if d == 7 do continue
		if d > 8 do break
		r = r * 0x10 + d
	}
	return r
}

around :: proc(s: Around) -> int {
	r := 0
	for e in s {
		r = r * 0x10 + e + 2
	}
	return r
}

huge :: proc(s: Huge) -> int {
	r := 0
	for e in s {
		r = r * 0x40 + e
	}
	return r
}

nested :: proc(a: Digits, b: Colors) -> int {
	r := 0
	for d in a {
		for c in b {
			r += d * int(c)
		}
	}
	return r
}

main :: proc() -> int {
	r := colors({.Red, .Blue, .Black})
	r = r * 0x1000 + colors({})
	r = r * 0x1000 + digits({3, 6, 7, 8, 9})
	r ~= around({-2, 0, 5}) << 0x10
	r ~= huge({0, 0x21, 63}) << 0x8
	r ~= nested({3, 4}, {.Green, .Black})
	return r
}
`, main_())
}
@(test) bit_set_storage_and_conversions :: proc(t: ^testing.T) {



Color :: enum {
	Red,
	Green = 3,
	Blue,
	Black = 7,
}

Colors :: bit_set[Color]
Wide :: bit_set[Color; u16]
Narrow :: bit_set[0 ..< 4; u32]
PRIMARY :: Colors{.Red, .Green, .Blue}

Pixel :: struct {
	mask:  Colors,
	wide:  Wide,
	small: Narrow,
	tag:   u8,
}

@(static) g_colors := Colors{.Green, .Black}
@(static) g_wide: Wide

paint :: proc(p: ^Pixel, c: Color) {
	p.mask += {c}
	p.wide |= {c}
	p.small ~= {3}
}

pack :: proc(p: Pixel) -> int {
	r := int(transmute(u8)p.mask)
	r = r * 0x10000 + int(transmute(u16)p.wide)
	r = r * 0x100 + int(transmute(u32)p.small)
	return r * 0x100 + int(p.tag)
}

main_ :: proc() -> int {
	#assert(size_of(Wide) == 2 && align_of(Wide) == 2)
	#assert(size_of(Narrow) == 4)
	#assert(size_of(Pixel) == 12)

	p := Pixel{mask = {.Red}, small = {1}, tag = 0x5a}
	paint(&p, .Blue)
	paint(&p, .Black)
	r := pack(p)

	g_colors += {.Red}
	g_colors -= {.Black}
	g_wide = transmute(Wide)u16(0x88)
	r = r * 0x100 + int(transmute(u8)g_colors)
	r ~= int(transmute(u16)g_wide) << 0x10

	c := PRIMARY
	c &= transmute(Colors)u8(0x19)
	z: Colors
	z ~= {.Black}
	r = r * 0x100 + int(transmute(u8)c)
	r = r * 0x100 + int(transmute(u8)z)
	if .Black in g_wide do r += 0x1
	if PRIMARY <= g_colors do r += 0x2
	return r
}

run_test(t, `bit_set_storage_and_conversions`, `
package main

Color :: enum {
	Red,
	Green = 3,
	Blue,
	Black = 7,
}

Colors :: bit_set[Color]
Wide :: bit_set[Color; u16]
Narrow :: bit_set[0 ..< 4; u32]
PRIMARY :: Colors{.Red, .Green, .Blue}

Pixel :: struct {
	mask:  Colors,
	wide:  Wide,
	small: Narrow,
	tag:   u8,
}

@(static) g_colors := Colors{.Green, .Black}
@(static) g_wide: Wide

paint :: proc(p: ^Pixel, c: Color) {
	p.mask += {c}
	p.wide |= {c}
	p.small ~= {3}
}

pack :: proc(p: Pixel) -> int {
	r := int(transmute(u8)p.mask)
	r = r * 0x10000 + int(transmute(u16)p.wide)
	r = r * 0x100 + int(transmute(u32)p.small)
	return r * 0x100 + int(p.tag)
}

main :: proc() -> int {
	#assert(size_of(Wide) == 2 && align_of(Wide) == 2)
	#assert(size_of(Narrow) == 4)
	#assert(size_of(Pixel) == 12)

	p := Pixel{mask = {.Red}, small = {1}, tag = 0x5a}
	paint(&p, .Blue)
	paint(&p, .Black)
	r := pack(p)

	g_colors += {.Red}
	g_colors -= {.Black}
	g_wide = transmute(Wide)u16(0x88)
	r = r * 0x100 + int(transmute(u8)g_colors)
	r ~= int(transmute(u16)g_wide) << 0x10

	c := PRIMARY
	c &= transmute(Colors)u8(0x19)
	z: Colors
	z ~= {.Black}
	r = r * 0x100 + int(transmute(u8)c)
	r = r * 0x100 + int(transmute(u8)z)
	if .Black in g_wide do r += 0x1
	if PRIMARY <= g_colors do r += 0x2
	return r
}
`, main_())
}
@(test) fail_bit_set_declarations_and_conversions :: proc(t: ^testing.T) {
run_test(t, `fail_bit_set_declarations_and_conversions`, `
package main

Color :: enum {
	Red,
	Green,
}

Colors :: bit_set[Color]
Wide :: bit_set[0 ..< 65]
Tight :: bit_set[0 ..< 10; u8]
Floats :: bit_set[f32]

main :: proc() -> int {
	s := Colors{.Red}
	x := u8(s)
	y := Colors{1}
	z := 3 in s
	o := bit_set[0 ..< 4]{5}
	return card(x)
}
`, 0)
}
@(test) card_and_count_ones_converted_to_other_widths :: proc(t: ^testing.T) {



Small :: bit_set[0 ..< 8]
Mid :: bit_set[0 ..< 16]
Big :: bit_set[0 ..< 32]

card8 :: proc(s: Small) -> int {
	return card(s)
}

card16 :: proc(s: Mid) -> int {
	return card(s)
}

card32 :: proc(s: Big) -> int {
	return card(s)
}

card8_to_u16 :: proc(s: Small) -> u16 {
	return u16(card(s))
}

pc8_int :: proc(x: u8) -> int {
	return int(intrinsics.count_ones(x))
}

pc8_u32 :: proc(x: u8) -> u32 {
	return u32(intrinsics.count_ones(x))
}

pc16_int :: proc(x: u16) -> int {
	return int(intrinsics.count_ones(x))
}

pc16_u8 :: proc(x: u16) -> u8 {
	return u8(intrinsics.count_ones(x))
}

pc32_int :: proc(x: u32) -> int {
	return int(intrinsics.count_ones(x))
}

pc32_u8 :: proc(x: u32) -> u8 {
	return u8(intrinsics.count_ones(x))
}

pc32_u16 :: proc(x: u32) -> u16 {
	return u16(intrinsics.count_ones(x))
}

pci8_i64 :: proc(x: i8) -> i64 {
	return i64(intrinsics.count_ones(x))
}

pc8_store :: proc(x: u8, buf: ^[4]u8, i: int) {
	buf[i] = intrinsics.count_ones(x)
}

main_ :: proc() -> int {
	r := 0
	r = r * 65 + card8(transmute(Small)u8(0xa5))
	r = r * 65 + card8(transmute(Small)u8(0xff))
	r = r * 65 + card16(transmute(Mid)u16(0xf00f))
	r = r * 65 + card16(transmute(Mid)u16(0xffff))
	r = r * 65 + card32(transmute(Big)u32(0x80000001))
	r = r * 65 + card32(transmute(Big)u32(0xffffffff))
	r = r * 65 + int(card8_to_u16(transmute(Small)u8(0x7e)))
	r = r * 65 + pc8_int(0xf1)
	r = r * 65 + int(pc8_u32(0x81))
	r = r * 65 + pc16_int(0xfffe)
	r = r * 65 + int(pc16_u8(0x0f0f))
	r = r * 65 + pc32_int(0xdeadbeef)
	r = r * 65 + int(pc32_u8(0xffffffff))
	r = r * 65 + int(pc32_u16(0x00ff00ff))
	r = r * 65 + int(pci8_i64(-0x01))

	buf := [4]u8{0x11, 0x22, 0x33, 0x44}
	pc8_store(0xff, &buf, 1)
	pc8_store(0x03, &buf, 2)
	r ~= int(transmute(u32)buf) << 0x10
	return r
}

run_test(t, `card_and_count_ones_converted_to_other_widths`, `
package main

Small :: bit_set[0 ..< 8]
Mid :: bit_set[0 ..< 16]
Big :: bit_set[0 ..< 32]

card8 :: proc(s: Small) -> int {
	return card(s)
}

card16 :: proc(s: Mid) -> int {
	return card(s)
}

card32 :: proc(s: Big) -> int {
	return card(s)
}

card8_to_u16 :: proc(s: Small) -> u16 {
	return u16(card(s))
}

pc8_int :: proc(x: u8) -> int {
	return int(intrinsics.count_ones(x))
}

pc8_u32 :: proc(x: u8) -> u32 {
	return u32(intrinsics.count_ones(x))
}

pc16_int :: proc(x: u16) -> int {
	return int(intrinsics.count_ones(x))
}

pc16_u8 :: proc(x: u16) -> u8 {
	return u8(intrinsics.count_ones(x))
}

pc32_int :: proc(x: u32) -> int {
	return int(intrinsics.count_ones(x))
}

pc32_u8 :: proc(x: u32) -> u8 {
	return u8(intrinsics.count_ones(x))
}

pc32_u16 :: proc(x: u32) -> u16 {
	return u16(intrinsics.count_ones(x))
}

pci8_i64 :: proc(x: i8) -> i64 {
	return i64(intrinsics.count_ones(x))
}

pc8_store :: proc(x: u8, buf: ^[4]u8, i: int) {
	buf[i] = intrinsics.count_ones(x)
}

main :: proc() -> int {
	r := 0
	r = r * 65 + card8(transmute(Small)u8(0xa5))
	r = r * 65 + card8(transmute(Small)u8(0xff))
	r = r * 65 + card16(transmute(Mid)u16(0xf00f))
	r = r * 65 + card16(transmute(Mid)u16(0xffff))
	r = r * 65 + card32(transmute(Big)u32(0x80000001))
	r = r * 65 + card32(transmute(Big)u32(0xffffffff))
	r = r * 65 + int(card8_to_u16(transmute(Small)u8(0x7e)))
	r = r * 65 + pc8_int(0xf1)
	r = r * 65 + int(pc8_u32(0x81))
	r = r * 65 + pc16_int(0xfffe)
	r = r * 65 + int(pc16_u8(0x0f0f))
	r = r * 65 + pc32_int(0xdeadbeef)
	r = r * 65 + int(pc32_u8(0xffffffff))
	r = r * 65 + int(pc32_u16(0x00ff00ff))
	r = r * 65 + int(pci8_i64(-0x01))

	buf := [4]u8{0x11, 0x22, 0x33, 0x44}
	pc8_store(0xff, &buf, 1)
	pc8_store(0x03, &buf, 2)
	r ~= int(transmute(u32)buf) << 0x10
	return r
}
`, main_())
}
@(test) bit_field_reads_of_every_field_kind :: proc(t: ^testing.T) {



Kind :: enum u8 {
	Zero,
	One,
	Two,
	Seven = 7,
}

Signed_Kind :: enum i8 {
	Neg = -2,
	Pos = 1,
}

Flags :: bit_field u32 {
	low:   u8   | 3,
	small: i16  | 5,
	on:    bool | 1,
	kind:  Kind | 3,
	high:  u32  | 20,
}

Mixed :: bit_field u16 {
	sk:   Signed_Kind | 2,
	n:    i8          | 4,
	b:    bool        | 2,
	rest: u16         | 8,
}

Full :: bit_field u16 {
	all: u16 | 16,
}

Wide :: bit_field u64 {
	lo:  u32 | 31,
	mid: i64 | 30,
	hi:  u8  | 3,
}

Tiny :: bit_field i8 {
	a: i8 | 4,
	b: u8 | 4,
}

#assert(size_of(Flags) == 4 && align_of(Flags) == 4)
#assert(size_of(Mixed) == 2 && size_of(Full) == 2)
#assert(size_of(Wide) == 8 && align_of(Wide) == 8)
#assert(size_of(Tiny) == 1)

mix :: proc(r: int, v: int) -> int {
	return r * 0x100 + (v & 0xff)
}

read_flags :: proc(f: Flags) -> int {
	r := int(f.low)
	r = mix(r, int(f.small))
	r = mix(r, int(f.on))
	r = mix(r, int(f.kind))
	return r ~ int(f.high) << 0x20
}

read_mixed :: proc(m: Mixed) -> int {
	r := int(m.sk)
	r = mix(r, int(m.n))
	r = mix(r, int(m.b))
	return mix(r, int(m.rest))
}

main_ :: proc() -> int {
	r := read_flags(transmute(Flags)u32(0xabcd_efed))
	r ~= read_flags(transmute(Flags)u32(0x0000_0c7b)) * 0x3
	r ~= read_mixed(transmute(Mixed)u16(0xa5e2)) << 0x8
	r ~= read_mixed(transmute(Mixed)u16(0x01b1))

	full := transmute(Full)u16(0xfedc)
	r ~= int(full.all) << 0x4

	w := transmute(Wide)u64(0xdead_beef_1234_5678)
	r ~= int(w.lo) ~ int(w.mid) << 0x3 ~ int(w.hi) << 0x30
	w = transmute(Wide)u64(0x4000_0000_8000_0000)
	r ~= int(w.mid) << 0x1

	t := transmute(Tiny)i8(-0x37)
	r ~= int(t.a) << 0x10 ~ int(t.b) << 0x18
	return r
}

run_test(t, `bit_field_reads_of_every_field_kind`, `
package main

Kind :: enum u8 {
	Zero,
	One,
	Two,
	Seven = 7,
}

Signed_Kind :: enum i8 {
	Neg = -2,
	Pos = 1,
}

Flags :: bit_field u32 {
	low:   u8   | 3,
	small: i16  | 5,
	on:    bool | 1,
	kind:  Kind | 3,
	high:  u32  | 20,
}

Mixed :: bit_field u16 {
	sk:   Signed_Kind | 2,
	n:    i8          | 4,
	b:    bool        | 2,
	rest: u16         | 8,
}

Full :: bit_field u16 {
	all: u16 | 16,
}

Wide :: bit_field u64 {
	lo:  u32 | 31,
	mid: i64 | 30,
	hi:  u8  | 3,
}

Tiny :: bit_field i8 {
	a: i8 | 4,
	b: u8 | 4,
}

#assert(size_of(Flags) == 4 && align_of(Flags) == 4)
#assert(size_of(Mixed) == 2 && size_of(Full) == 2)
#assert(size_of(Wide) == 8 && align_of(Wide) == 8)
#assert(size_of(Tiny) == 1)

mix :: proc(r: int, v: int) -> int {
	return r * 0x100 + (v & 0xff)
}

read_flags :: proc(f: Flags) -> int {
	r := int(f.low)
	r = mix(r, int(f.small))
	r = mix(r, int(f.on))
	r = mix(r, int(f.kind))
	return r ~ int(f.high) << 0x20
}

read_mixed :: proc(m: Mixed) -> int {
	r := int(m.sk)
	r = mix(r, int(m.n))
	r = mix(r, int(m.b))
	return mix(r, int(m.rest))
}

main :: proc() -> int {
	r := read_flags(transmute(Flags)u32(0xabcd_efed))
	r ~= read_flags(transmute(Flags)u32(0x0000_0c7b)) * 0x3
	r ~= read_mixed(transmute(Mixed)u16(0xa5e2)) << 0x8
	r ~= read_mixed(transmute(Mixed)u16(0x01b1))

	full := transmute(Full)u16(0xfedc)
	r ~= int(full.all) << 0x4

	w := transmute(Wide)u64(0xdead_beef_1234_5678)
	r ~= int(w.lo) ~ int(w.mid) << 0x3 ~ int(w.hi) << 0x30
	w = transmute(Wide)u64(0x4000_0000_8000_0000)
	r ~= int(w.mid) << 0x1

	t := transmute(Tiny)i8(-0x37)
	r ~= int(t.a) << 0x10 ~ int(t.b) << 0x18
	return r
}
`, main_())
}
@(test) bit_field_writes_and_truncation :: proc(t: ^testing.T) {



Kind :: enum u8 {
	Zero,
	One,
	Two,
	Seven = 7,
}

Flags :: bit_field u32 {
	low:   u8   | 3,
	small: i16  | 5,
	on:    bool | 1,
	kind:  Kind | 3,
	high:  u32  | 20,
}

Byte :: bit_field u8 {
	lo: u8 | 4,
	hi: i8 | 4,
}

Wide :: bit_field u64 {
	lo:  u32 | 31,
	mid: i64 | 30,
	hi:  u8  | 3,
}

pair :: proc(a, b: int) -> (u8, i16) {
	return u8(a), i16(b)
}

main_ :: proc() -> int {
	f: Flags
	f.low = 5
	f.small = -3
	f.on = true
	f.kind = .Seven
	f.high = 0xabcde
	r := int(transmute(u32)f)

	wide := u8(0xff)
	f.low = wide
	big_small, big_high := i16(0x7ff1), u32(0x1234_5678)
	f.small = big_small
	f.high = big_high
	r = r * 0x3 ~ int(transmute(u32)f)

	f.low += 0x6
	f.small -= 0x3
	f.high *= 0x3
	f.high |= 0x10
	f.on = !f.on
	r = r * 0x3 ~ int(transmute(u32)f)

	f.low, f.small = u8(f.small), i16(f.low)
	r = r * 0x3 ~ int(transmute(u32)f)

	f.low, f.small = pair(0x1f, -0x9)
	r = r * 0x3 ~ int(transmute(u32)f)

	b: Byte
	for i in 0 ..< 0x15 {
		b.lo += 0x3
		b.hi -= 0x5
		r = r * 0x5 + int(transmute(u8)b) + int(b.hi)
	}

	w: Wide
	w.mid = -1
	w.hi = 0x5
	r ~= int(transmute(u64)w) >> 0x4
	w.lo = 0x7fff_ffff
	w.mid >>= 0x2
	r ~= int(transmute(u64)w)
	return r
}

run_test(t, `bit_field_writes_and_truncation`, `
package main

Kind :: enum u8 {
	Zero,
	One,
	Two,
	Seven = 7,
}

Flags :: bit_field u32 {
	low:   u8   | 3,
	small: i16  | 5,
	on:    bool | 1,
	kind:  Kind | 3,
	high:  u32  | 20,
}

Byte :: bit_field u8 {
	lo: u8 | 4,
	hi: i8 | 4,
}

Wide :: bit_field u64 {
	lo:  u32 | 31,
	mid: i64 | 30,
	hi:  u8  | 3,
}

pair :: proc(a, b: int) -> (u8, i16) {
	return u8(a), i16(b)
}

main :: proc() -> int {
	f: Flags
	f.low = 5
	f.small = -3
	f.on = true
	f.kind = .Seven
	f.high = 0xabcde
	r := int(transmute(u32)f)

	wide := u8(0xff)
	f.low = wide
	big_small, big_high := i16(0x7ff1), u32(0x1234_5678)
	f.small = big_small
	f.high = big_high
	r = r * 0x3 ~ int(transmute(u32)f)

	f.low += 0x6
	f.small -= 0x3
	f.high *= 0x3
	f.high |= 0x10
	f.on = !f.on
	r = r * 0x3 ~ int(transmute(u32)f)

	f.low, f.small = u8(f.small), i16(f.low)
	r = r * 0x3 ~ int(transmute(u32)f)

	f.low, f.small = pair(0x1f, -0x9)
	r = r * 0x3 ~ int(transmute(u32)f)

	b: Byte
	for i in 0 ..< 0x15 {
		b.lo += 0x3
		b.hi -= 0x5
		r = r * 0x5 + int(transmute(u8)b) + int(b.hi)
	}

	w: Wide
	w.mid = -1
	w.hi = 0x5
	r ~= int(transmute(u64)w) >> 0x4
	w.lo = 0x7fff_ffff
	w.mid >>= 0x2
	r ~= int(transmute(u64)w)
	return r
}
`, main_())
}
@(test) bit_field_through_pointers_and_nested_containers :: proc(t: ^testing.T) {



Reg :: bit_field u16 {
	mode:  u8   | 3,
	delta: i8   | 6,
	en:    bool | 1,
	id:    u16  | 6,
}

Device :: struct {
	tag:  u8,
	reg:  Reg,
	regs: [3]Reg,
	tail: u32,
}

@(static) g_reg: Reg
@(static) g_device: Device
@(static) g_init := Reg{mode = 0x5, id = 0x2a}

poke :: proc(r: ^Reg, mode: u8, delta: i8) {
	r.mode = mode
	r^.delta = delta
	r.id += 0x7
	r.en = !r.en
}

poke_device :: proc(d: ^Device, i: int) {
	d.reg.delta -= 0x11
	d.regs[i].mode = u8(i) + 0x2
	d.regs[i].id = u16(i) * 0x9
	poke(&d.regs[(i + 1) % 3], 0x6, -0x4)
}

bits :: proc(r: Reg) -> int {
	return int(transmute(u16)r)
}

main_ :: proc() -> int {
	r: Reg
	poke(&r, 0x3, -0x1f)
	acc := bits(r)

	p := &r
	p.delta = 0x15
	p^.mode |= 0x4
	acc = acc * 0x3 ~ bits(r)

	d: Device
	d.tag = 0xaa
	d.tail = 0xdead_beef
	for i in 0 ..< 3 do poke_device(&d, i)
	acc = acc * 0x3 ~ bits(d.reg)
	for reg in d.regs {
		acc = acc * 0x3 ~ bits(reg) + int(reg.delta)
	}
	acc = acc * 0x3 ~ int(d.tag) ~ int(d.tail)

	arr: [4]Reg
	for &a, i in arr {
		a.id = u16(i) + 0x30
		a.delta = i8(i) - 0x2
	}
	arr[2].en = true
	for a in arr do acc = acc * 0x5 + bits(a)

	g_reg.delta = -0x20
	g_reg.id = 0x3f
	poke(&g_reg, 0x1, 0x1f)
	g_device.regs[1].mode = 0x7
	g_device.reg.id = g_init.id + 0x1
	acc = acc * 0x7 ~ bits(g_reg) ~ bits(g_device.regs[1]) << 0x10
	acc = acc * 0x7 ~ bits(g_device.reg) + int(g_init.mode)

	@(static) counter: Reg
	for _ in 0 ..< 0x5 {
		counter.id += 0xd
		counter.delta -= 0x9
	}
	return acc * 0x7 ~ bits(counter)
}

run_test(t, `bit_field_through_pointers_and_nested_containers`, `
package main

Reg :: bit_field u16 {
	mode:  u8   | 3,
	delta: i8   | 6,
	en:    bool | 1,
	id:    u16  | 6,
}

Device :: struct {
	tag:  u8,
	reg:  Reg,
	regs: [3]Reg,
	tail: u32,
}

@(static) g_reg: Reg
@(static) g_device: Device
@(static) g_init := Reg{mode = 0x5, id = 0x2a}

poke :: proc(r: ^Reg, mode: u8, delta: i8) {
	r.mode = mode
	r^.delta = delta
	r.id += 0x7
	r.en = !r.en
}

poke_device :: proc(d: ^Device, i: int) {
	d.reg.delta -= 0x11
	d.regs[i].mode = u8(i) + 0x2
	d.regs[i].id = u16(i) * 0x9
	poke(&d.regs[(i + 1) % 3], 0x6, -0x4)
}

bits :: proc(r: Reg) -> int {
	return int(transmute(u16)r)
}

main :: proc() -> int {
	r: Reg
	poke(&r, 0x3, -0x1f)
	acc := bits(r)

	p := &r
	p.delta = 0x15
	p^.mode |= 0x4
	acc = acc * 0x3 ~ bits(r)

	d: Device
	d.tag = 0xaa
	d.tail = 0xdead_beef
	for i in 0 ..< 3 do poke_device(&d, i)
	acc = acc * 0x3 ~ bits(d.reg)
	for reg in d.regs {
		acc = acc * 0x3 ~ bits(reg) + int(reg.delta)
	}
	acc = acc * 0x3 ~ int(d.tag) ~ int(d.tail)

	arr: [4]Reg
	for &a, i in arr {
		a.id = u16(i) + 0x30
		a.delta = i8(i) - 0x2
	}
	arr[2].en = true
	for a in arr do acc = acc * 0x5 + bits(a)

	g_reg.delta = -0x20
	g_reg.id = 0x3f
	poke(&g_reg, 0x1, 0x1f)
	g_device.regs[1].mode = 0x7
	g_device.reg.id = g_init.id + 0x1
	acc = acc * 0x7 ~ bits(g_reg) ~ bits(g_device.regs[1]) << 0x10
	acc = acc * 0x7 ~ bits(g_device.reg) + int(g_init.mode)

	@(static) counter: Reg
	for _ in 0 ..< 0x5 {
		counter.id += 0xd
		counter.delta -= 0x9
	}
	return acc * 0x7 ~ bits(counter)
}
`, main_())
}
@(test) bit_field_constants_literals_and_conversions :: proc(t: ^testing.T) {



Kind :: enum i8 {
	Neg = -2,
	Pos = 1,
}

Packet :: bit_field u32 {
	ver:   u8   | 4,
	kind:  Kind | 2,
	adj:   i16  | 7,
	flag:  bool | 1,
	len:   u32  | 18,
}

Pair :: bit_field u8 {
	a: u8 | 4,
	b: u8 | 4,
}

HEADER :: Packet{ver = 0x9, kind = .Neg, adj = -0x31, flag = true, len = 0x2_abcd}
EMPTY :: Packet{}

#assert(HEADER.ver == 0x9)
#assert(HEADER.kind == .Neg)
#assert(HEADER.adj == -0x31)
#assert(HEADER.flag)
#assert(HEADER.len == 0x2_abcd)

make_packet :: proc(ver: u8, adj: i16, len: u32) -> Packet {
	return Packet{ver = ver, kind = .Pos, adj = adj, len = len}
}

swap :: proc(p: Pair) -> Pair {
	return Pair{a = p.b, b = p.a}
}

main_ :: proc() -> int {
	h := HEADER
	r := int(transmute(u32)h)
	r = r * 0x3 + int(HEADER.adj) + int(HEADER.len)

	p := make_packet(0x1f, -0x99, 0x7_ffff)
	r = r * 0x3 ~ int(transmute(u32)p)
	r = r * 0x3 ~ int(p.adj) ~ int(p.kind)

	q := make_packet(0x3, -0x2, 0x10)
	if p == q do r += 0x1
	q.ver = 0xf
	q.adj = 0x3f
	q.len = 0x3_ffff
	if p == q do r += 0x10
	if p != h do r += 0x100

	x := Pair{a = 0x5}
	x.b = x.a + 0x6
	y := swap(x)
	r = r * 0x5 + int(transmute(u8)y) + int(y.a)

	raw := u32(0x8765_4321)
	t := transmute(Packet)raw
	r = r * 0x3 ~ int(t.adj) ~ int(t.len) << 0x8
	t = Packet(raw >> 0x4)
	r = r * 0x3 ~ int(u32(t)) ~ int(i64(t))
	wide := 0x1234
	small := Pair{a = 0x9}
	r = r * 0x3 ~ int(Pair(wide).b) ~ int(u16(small))
	e := EMPTY
	if e == EMPTY do r += 0x1000
	if (x == Pair{b = 0xb, a = 0x5}) do r += 0x2000

	vals := [3]Packet{HEADER, p, {ver = 0x2, flag = true}}
	for v in vals {
		r = r * 0x7 + int(v.ver) + int(v.adj) + int(v.flag)
	}
	return r
}

run_test(t, `bit_field_constants_literals_and_conversions`, `
package main

Kind :: enum i8 {
	Neg = -2,
	Pos = 1,
}

Packet :: bit_field u32 {
	ver:   u8   | 4,
	kind:  Kind | 2,
	adj:   i16  | 7,
	flag:  bool | 1,
	len:   u32  | 18,
}

Pair :: bit_field u8 {
	a: u8 | 4,
	b: u8 | 4,
}

HEADER :: Packet{ver = 0x9, kind = .Neg, adj = -0x31, flag = true, len = 0x2_abcd}
EMPTY :: Packet{}

#assert(HEADER.ver == 0x9)
#assert(HEADER.kind == .Neg)
#assert(HEADER.adj == -0x31)
#assert(HEADER.flag)
#assert(HEADER.len == 0x2_abcd)

make_packet :: proc(ver: u8, adj: i16, len: u32) -> Packet {
	return Packet{ver = ver, kind = .Pos, adj = adj, len = len}
}

swap :: proc(p: Pair) -> Pair {
	return Pair{a = p.b, b = p.a}
}

main :: proc() -> int {
	h := HEADER
	r := int(transmute(u32)h)
	r = r * 0x3 + int(HEADER.adj) + int(HEADER.len)

	p := make_packet(0x1f, -0x99, 0x7_ffff)
	r = r * 0x3 ~ int(transmute(u32)p)
	r = r * 0x3 ~ int(p.adj) ~ int(p.kind)

	q := make_packet(0x3, -0x2, 0x10)
	if p == q do r += 0x1
	q.ver = 0xf
	q.adj = 0x3f
	q.len = 0x3_ffff
	if p == q do r += 0x10
	if p != h do r += 0x100

	x := Pair{a = 0x5}
	x.b = x.a + 0x6
	y := swap(x)
	r = r * 0x5 + int(transmute(u8)y) + int(y.a)

	raw := u32(0x8765_4321)
	t := transmute(Packet)raw
	r = r * 0x3 ~ int(t.adj) ~ int(t.len) << 0x8
	t = Packet(raw >> 0x4)
	r = r * 0x3 ~ int(u32(t)) ~ int(i64(t))
	wide := 0x1234
	small := Pair{a = 0x9}
	r = r * 0x3 ~ int(Pair(wide).b) ~ int(u16(small))
	e := EMPTY
	if e == EMPTY do r += 0x1000
	if (x == Pair{b = 0xb, a = 0x5}) do r += 0x2000

	vals := [3]Packet{HEADER, p, {ver = 0x2, flag = true}}
	for v in vals {
		r = r * 0x7 + int(v.ver) + int(v.adj) + int(v.flag)
	}
	return r
}
`, main_())
}
@(test) fail_bit_field_declarations_and_accesses :: proc(t: ^testing.T) {
run_test(t, `fail_bit_field_declarations_and_accesses`, `
package main

Kind :: enum u8 {
	A,
	B,
}

Good :: bit_field u16 {
	a: u8   | 3,
	k: Kind | 2,
}

Too_Wide_Field :: bit_field u32 {
	a: u8 | 9,
}

Too_Wide_Total :: bit_field u8 {
	a: u8 | 5,
	b: u8 | 4,
}

Float_Field :: bit_field u32 {
	a: f32 | 9,
}

Array_Backing :: bit_field [4]u8 {
	a: u8 | 3,
}

Zero_Size :: bit_field u32 {
	a: u8 | 0,
}

Bool_Backing :: bit_field bool {
	a: bool | 1,
}

main :: proc() -> int {
	g: Good
	p := &g.a
	g.a = 0x8
	o := Good{0x1, .B}
	q := Good{c = 0x1}
	w := Good{a = 0x9}
	if g < g do return 1
	return int(g.c)
}
`, 0)
}
@(test) field_tags :: proc(t: ^testing.T) {



Tagged :: struct {
	a:    int "json:\"a\"",
	b, c: u8 "x\ty",
	d:    u16,
}

Plain :: struct {
	a:    int,
	b, c: u8,
	d:    u16,
}

Tagged_Union :: struct #raw_union {
	whole: u32 "whole",
	half:  u16 "half",
}

Tagged_Bits :: bit_field u16 {
	lo:  u8   | 4 "lo",
	mid: u8   | 7 "mid\x41",
	on:  bool | 1,
}

Pair :: struct($T: typeid) {
	first:  T "first",
	second: T "second",
}

main_ :: proc() -> int {
	t := Tagged{0x10, 0x2, 0x3, 0x400}
	p := Plain{0x10, 0x2, 0x3, 0x400}
	#assert(size_of(Tagged) == size_of(Plain))

	u: Tagged_Union
	u.whole = 0x1234_5678

	bits := Tagged_Bits{lo = 0x5, mid = 0x41, on = true}
	bits.mid += 1

	pair := Pair(u16){0x7, 0x8}
	return(
		t.a + int(t.b) + int(t.c) + int(t.d) - p.a - int(p.d) +
		int(u.half) +
		int(bits.lo) + int(bits.mid) + int(bits.on) +
		int(pair.first) * 0x10 + int(pair.second) \
	)
}

run_test(t, `field_tags`, `
package main

Tagged :: struct {
	a:    int "json:\"a\"",
	b, c: u8 "x\ty",
	d:    u16,
}

Plain :: struct {
	a:    int,
	b, c: u8,
	d:    u16,
}

Tagged_Union :: struct #raw_union {
	whole: u32 "whole",
	half:  u16 "half",
}

Tagged_Bits :: bit_field u16 {
	lo:  u8   | 4 "lo",
	mid: u8   | 7 "mid\x41",
	on:  bool | 1,
}

Pair :: struct($T: typeid) {
	first:  T "first",
	second: T "second",
}

main :: proc() -> int {
	t := Tagged{0x10, 0x2, 0x3, 0x400}
	p := Plain{0x10, 0x2, 0x3, 0x400}
	#assert(size_of(Tagged) == size_of(Plain))

	u: Tagged_Union
	u.whole = 0x1234_5678

	bits := Tagged_Bits{lo = 0x5, mid = 0x41, on = true}
	bits.mid += 1

	pair := Pair(u16){0x7, 0x8}
	return(
		t.a + int(t.b) + int(t.c) + int(t.d) - p.a - int(p.d) +
		int(u.half) +
		int(bits.lo) + int(bits.mid) + int(bits.on) +
		int(pair.first) * 0x10 + int(pair.second) \
	)
}
`, main_())
}
@(test) field_tags_in_struct_conversions :: proc(t: ^testing.T) {



Raw :: struct {
	a: int "t",
	b: u8 "a\\n",
}

Quoted :: struct {
	a: int "\x74",
	b: u8 "a\x5cn",
}

Raw_Union :: struct #raw_union {
	whole: u32 "w",
	half:  u16,
}

Quoted_Union :: struct #raw_union {
	whole: u32 "\u0077",
	half:  u16,
}

Pair :: struct($T: typeid) {
	first:  T "first",
	second: T "second",
}

Int_Pair :: struct {
	first:  int "first",
	second: int "second",
}

main_ :: proc() -> int {
	q := Quoted(Raw{0x10, 0x2})
	u := Quoted_Union(Raw_Union{whole = 0x30})
	ip := Int_Pair(Pair(int){0x400, 0x500})
	return q.a + int(q.b) + int(u.whole) + ip.first + ip.second
}

run_test(t, `field_tags_in_struct_conversions`, `
package main

Raw :: struct {
	a: int "t",
	b: u8 "a\\n",
}

Quoted :: struct {
	a: int "\x74",
	b: u8 "a\x5cn",
}

Raw_Union :: struct #raw_union {
	whole: u32 "w",
	half:  u16,
}

Quoted_Union :: struct #raw_union {
	whole: u32 "\u0077",
	half:  u16,
}

Pair :: struct($T: typeid) {
	first:  T "first",
	second: T "second",
}

Int_Pair :: struct {
	first:  int "first",
	second: int "second",
}

main :: proc() -> int {
	q := Quoted(Raw{0x10, 0x2})
	u := Quoted_Union(Raw_Union{whole = 0x30})
	ip := Int_Pair(Pair(int){0x400, 0x500})
	return q.a + int(q.b) + int(u.whole) + ip.first + ip.second
}
`, main_())
}
@(test) fail_field_tags_in_struct_conversions :: proc(t: ^testing.T) {
run_test(t, `fail_field_tags_in_struct_conversions`, `
package main

Raw :: struct {
	a: int "a\\n",
}

Quoted :: struct {
	a: int "a\n",
}

Untagged :: struct {
	a: int,
}

Pair :: struct($T: typeid) {
	first: T "first",
}

Other_Pair :: struct {
	first: int "second",
}

Raw_Union :: struct #raw_union {
	whole: u32 "w",
}

Other_Union :: struct #raw_union {
	whole: u32 "v",
}

Bad_Escape :: struct {
	a: int "\q",
}

Bad_Bits :: bit_field u8 {
	a: u8 | 3 "\q",
}

main :: proc() -> int {
	q := Quoted(Raw{1})
	n := Untagged(Raw{1})
	o := Other_Pair(Pair(int){1})
	u := Other_Union(Raw_Union{whole = 1})
	e: Bad_Escape
	b: Bad_Bits
	return q.a + n.a + o.first + int(u.whole) + e.a + int(b.a)
}
`, 0)
}
@(test) unsigned_fixed_point_multiply_of_every_integer_width :: proc(t: ^testing.T) {



mh8 :: proc(a, b: u8) -> u8 {
	return intrinsics.fixed_point_mul(a + 1, b, 8)
}

mh16 :: proc(a, b: u16) -> u16 {
	return intrinsics.fixed_point_mul(a, b + 1, 16)
}

mh32 :: proc(a, b: u32) -> u32 {
	return intrinsics.fixed_point_mul(a, b, 32)
}

mh64 :: proc(a, b: u64) -> u64 {
	return intrinsics.fixed_point_mul(a, b, 64)
}

mh8_wide :: proc(a, b: u8) -> u64 {
	return u64(intrinsics.fixed_point_mul(a, b, 8))
}

mh16_wide :: proc(a, b: u16) -> u64 {
	return u64(intrinsics.fixed_point_mul(a, b, 16))
}

fix32 :: proc(a, b: u32) -> u32 {
	return intrinsics.fixed_point_mul(a, b, 13)
}

fix64 :: proc(a, b: u64) -> u64 {
	return intrinsics.fixed_point_mul(a, b, 37)
}

trivia :: proc(a: u64) -> u64 {
	z, o: u64 = 0, 1
	return intrinsics.fixed_point_mul(a, z, 64) + intrinsics.fixed_point_mul(o, a, 64)
}

main_ :: proc() -> int {
	vals := [10]u64 {
		0x0000000000000000,
		0x0000000000000001,
		0x00000000000000ff,
		0x0000000000008000,
		0x000000000000ffff,
		0x00000000deadbeef,
		0x00000000ffffffff,
		0x8000000000000000,
		0xffffffffffffffff,
		0x123456789abcdef0,
	}

	r := 0
	for a in vals {
		for b in vals {
			r = r * 31 + int(mh8(u8(a), u8(b)))
			r = r * 31 + int(mh16(u16(a), u16(b)))
			r = r * 31 + int(mh32(u32(a), u32(b)))
			r = r * 31 + int(mh64(a, b))
			r = r * 31 + int(mh8_wide(u8(a), u8(b)))
			r = r * 31 + int(mh16_wide(u16(a), u16(b)))
			r = r * 31 + int(fix32(u32(a), u32(b)))
			r = r * 31 + int(fix64(a, b))
		}
		r = r * 31 + int(trivia(a))
	}

	c8: u8 = 0xc8
	c16: u16 = 0xfffe
	c32: u32 = 0xfffffffe
	c64: u64 = 0xdeadbeefcafebabe
	r = r * 31 + int(intrinsics.fixed_point_mul(c8, 0xfa, 8))
	r = r * 31 + int(intrinsics.fixed_point_mul(c16, 0xfffd, 16))
	r = r * 31 + int(intrinsics.fixed_point_mul(c32, 0xffffffff, 32))
	r = r * 31 + int(intrinsics.fixed_point_mul(c64, 0x123456789abcdef0, 64))
	r = r * 31 + int(intrinsics.fixed_point_mul(c64, 0xffffffffffffffff, 64))
	r = r * 31 + int(intrinsics.fixed_point_mul(c64, 0x123456789abcdef0, 21))
	return r
}

run_test(t, `unsigned_fixed_point_multiply_of_every_integer_width`, `
package main

mh8 :: proc(a, b: u8) -> u8 {
	return intrinsics.fixed_point_mul(a + 1, b, 8)
}

mh16 :: proc(a, b: u16) -> u16 {
	return intrinsics.fixed_point_mul(a, b + 1, 16)
}

mh32 :: proc(a, b: u32) -> u32 {
	return intrinsics.fixed_point_mul(a, b, 32)
}

mh64 :: proc(a, b: u64) -> u64 {
	return intrinsics.fixed_point_mul(a, b, 64)
}

mh8_wide :: proc(a, b: u8) -> u64 {
	return u64(intrinsics.fixed_point_mul(a, b, 8))
}

mh16_wide :: proc(a, b: u16) -> u64 {
	return u64(intrinsics.fixed_point_mul(a, b, 16))
}

fix32 :: proc(a, b: u32) -> u32 {
	return intrinsics.fixed_point_mul(a, b, 13)
}

fix64 :: proc(a, b: u64) -> u64 {
	return intrinsics.fixed_point_mul(a, b, 37)
}

trivia :: proc(a: u64) -> u64 {
	z, o: u64 = 0, 1
	return intrinsics.fixed_point_mul(a, z, 64) + intrinsics.fixed_point_mul(o, a, 64)
}

main :: proc() -> int {
	vals := [10]u64 {
		0x0000000000000000,
		0x0000000000000001,
		0x00000000000000ff,
		0x0000000000008000,
		0x000000000000ffff,
		0x00000000deadbeef,
		0x00000000ffffffff,
		0x8000000000000000,
		0xffffffffffffffff,
		0x123456789abcdef0,
	}

	r := 0
	for a in vals {
		for b in vals {
			r = r * 31 + int(mh8(u8(a), u8(b)))
			r = r * 31 + int(mh16(u16(a), u16(b)))
			r = r * 31 + int(mh32(u32(a), u32(b)))
			r = r * 31 + int(mh64(a, b))
			r = r * 31 + int(mh8_wide(u8(a), u8(b)))
			r = r * 31 + int(mh16_wide(u16(a), u16(b)))
			r = r * 31 + int(fix32(u32(a), u32(b)))
			r = r * 31 + int(fix64(a, b))
		}
		r = r * 31 + int(trivia(a))
	}

	c8: u8 = 0xc8
	c16: u16 = 0xfffe
	c32: u32 = 0xfffffffe
	c64: u64 = 0xdeadbeefcafebabe
	r = r * 31 + int(intrinsics.fixed_point_mul(c8, 0xfa, 8))
	r = r * 31 + int(intrinsics.fixed_point_mul(c16, 0xfffd, 16))
	r = r * 31 + int(intrinsics.fixed_point_mul(c32, 0xffffffff, 32))
	r = r * 31 + int(intrinsics.fixed_point_mul(c64, 0x123456789abcdef0, 64))
	r = r * 31 + int(intrinsics.fixed_point_mul(c64, 0xffffffffffffffff, 64))
	r = r * 31 + int(intrinsics.fixed_point_mul(c64, 0x123456789abcdef0, 21))
	return r
}
`, main_())
}
@(test) int128_add_and_sub_carry_across_the_halves :: proc(t: ^testing.T) {



add :: proc(a, b: u128) -> u128 {
	return a + b
}

sub :: proc(a, b: i128) -> i128 {
	return a - b
}

fold :: proc(x: u128) -> int {
	return int(u64(x) ~ u64(x >> 64) * 3)
}

main_ :: proc() -> int {
	vals := [6]u128 {
		0x0,
		0x1,
		0xffff_ffff_ffff_ffff,
		0x1_0000_0000_0000_0000,
		0x8000_0000_0000_0000_0000_0000_0000_0000,
		0xffff_ffff_ffff_ffff_ffff_ffff_ffff_ffff,
	}

	r := 0
	for a in vals {
		for b in vals {
			r = r * 31 + fold(add(a, b))
			r = r * 31 + fold(u128(sub(i128(a), i128(b))))
		}
	}

	x: u128 = 0xffff_ffff_ffff_ffff
	x += 1
	y: i128 = 0
	y -= 1
	z := -i128(x)
	w := ~x
	r = r * 31 + fold(x) + fold(u128(y)) + fold(u128(z)) + fold(w)
	return r
}

run_test(t, `int128_add_and_sub_carry_across_the_halves`, `
package main

add :: proc(a, b: u128) -> u128 {
	return a + b
}

sub :: proc(a, b: i128) -> i128 {
	return a - b
}

fold :: proc(x: u128) -> int {
	return int(u64(x) ~ u64(x >> 64) * 3)
}

main :: proc() -> int {
	vals := [6]u128 {
		0x0,
		0x1,
		0xffff_ffff_ffff_ffff,
		0x1_0000_0000_0000_0000,
		0x8000_0000_0000_0000_0000_0000_0000_0000,
		0xffff_ffff_ffff_ffff_ffff_ffff_ffff_ffff,
	}

	r := 0
	for a in vals {
		for b in vals {
			r = r * 31 + fold(add(a, b))
			r = r * 31 + fold(u128(sub(i128(a), i128(b))))
		}
	}

	x: u128 = 0xffff_ffff_ffff_ffff
	x += 1
	y: i128 = 0
	y -= 1
	z := -i128(x)
	w := ~x
	r = r * 31 + fold(x) + fold(u128(y)) + fold(u128(z)) + fold(w)
	return r
}
`, main_())
}
@(test) int128_comparisons_around_the_sign_bit_and_equal_high_halves :: proc(t: ^testing.T) {



cmp_s :: proc(a, b: i128) -> int {
	return int(a < b) | int(a <= b) << 1 | int(a > b) << 2 | int(a >= b) << 3 | int(a == b) << 4 | int(a != b) << 5
}

cmp_u :: proc(a, b: u128) -> int {
	return int(a < b) | int(a <= b) << 1 | int(a > b) << 2 | int(a >= b) << 3 | int(a == b) << 4 | int(a != b) << 5
}

main_ :: proc() -> int {
	vals := [8]u128 {
		0x0,
		0x1,
		0x8000_0000_0000_0000,
		0xffff_ffff_ffff_ffff,
		0x5_0000_0000_0000_0001,
		0x5_ffff_ffff_ffff_ffff,
		0x8000_0000_0000_0000_0000_0000_0000_0000,
		0xffff_ffff_ffff_ffff_ffff_ffff_ffff_ffff,
	}

	r := 0
	for a in vals {
		for b in vals {
			r = r * 7 + cmp_s(i128(a), i128(b))
			r = r * 7 + cmp_u(a, b)
		}
	}

	big: u128 = 0x7_0000_0000_0000_0000
	switch big {
	case 0x7:
		r += 1
	case 0x7_0000_0000_0000_0000:
		r += 2
	case:
		r += 3
	}
	if big > 0xffff_ffff_ffff_ffff do r += 5
	return r
}

run_test(t, `int128_comparisons_around_the_sign_bit_and_equal_high_halves`, `
package main

cmp_s :: proc(a, b: i128) -> int {
	return int(a < b) | int(a <= b) << 1 | int(a > b) << 2 | int(a >= b) << 3 | int(a == b) << 4 | int(a != b) << 5
}

cmp_u :: proc(a, b: u128) -> int {
	return int(a < b) | int(a <= b) << 1 | int(a > b) << 2 | int(a >= b) << 3 | int(a == b) << 4 | int(a != b) << 5
}

main :: proc() -> int {
	vals := [8]u128 {
		0x0,
		0x1,
		0x8000_0000_0000_0000,
		0xffff_ffff_ffff_ffff,
		0x5_0000_0000_0000_0001,
		0x5_ffff_ffff_ffff_ffff,
		0x8000_0000_0000_0000_0000_0000_0000_0000,
		0xffff_ffff_ffff_ffff_ffff_ffff_ffff_ffff,
	}

	r := 0
	for a in vals {
		for b in vals {
			r = r * 7 + cmp_s(i128(a), i128(b))
			r = r * 7 + cmp_u(a, b)
		}
	}

	big: u128 = 0x7_0000_0000_0000_0000
	switch big {
	case 0x7:
		r += 1
	case 0x7_0000_0000_0000_0000:
		r += 2
	case:
		r += 3
	}
	if big > 0xffff_ffff_ffff_ffff do r += 5
	return r
}
`, main_())
}
@(test) int128_shifts_by_constant_and_runtime_counts :: proc(t: ^testing.T) {



shl :: proc(a: u128, n: uint) -> u128 {
	return a << n
}

shr :: proc(a: i128, n: uint) -> i128 {
	return a >> n
}

shru :: proc(a: u128, n: uint) -> u128 {
	return a >> n
}

shw :: proc(a: u128, n: u128) -> u128 {
	return a << n ~ a >> n
}

fold :: proc(x: u128) -> int {
	return int(u64(x) ~ u64(x >> 64) * 3)
}

consts :: proc(a: u128) -> int {
	s := i128(a)
	r := fold(a << 0) + fold(a << 1) + fold(a << 63) + fold(a << 64) + fold(a << 65) + fold(a << 127) + fold(a << 128)
	r = r * 31 + fold(a >> 0) + fold(a >> 1) + fold(a >> 63) + fold(a >> 64) + fold(a >> 65) + fold(a >> 127) + fold(a >> 128)
	r = r * 31 + fold(u128(s >> 0)) + fold(u128(s >> 1)) + fold(u128(s >> 63)) + fold(u128(s >> 64))
	r = r * 31 + fold(u128(s >> 65)) + fold(u128(s >> 127)) + fold(u128(s >> 128))
	return r
}

main_ :: proc() -> int {
	vals := [3]u128 {
		0x8000_0000_0000_0001_8000_0000_0000_0001,
		0x7123_4567_89ab_cdef_fedc_ba98_7654_3210,
		0x1,
	}
	counts := [10]uint{0, 1, 63, 64, 65, 127, 128, 129, 200, 0xffff_ffff_ffff_ffff}

	r := 0
	for a in vals {
		for n in counts {
			r = r * 31 + fold(shl(a, n))
			r = r * 31 + fold(u128(shr(i128(a), n)))
			r = r * 31 + fold(shru(a, n))
		}
		r = r * 31 + fold(shw(a, 3)) + fold(shw(a, 0x1_0000_0000_0000_0000))
		r = r * 31 + consts(a)
	}

	x: i128 = -5
	x <<= 70
	x >>= 3
	y: u128 = 0x1234
	y <<= 100
	y >>= 90
	r = r * 31 + fold(u128(x)) + fold(y)
	return r
}

run_test(t, `int128_shifts_by_constant_and_runtime_counts`, `
package main

shl :: proc(a: u128, n: uint) -> u128 {
	return a << n
}

shr :: proc(a: i128, n: uint) -> i128 {
	return a >> n
}

shru :: proc(a: u128, n: uint) -> u128 {
	return a >> n
}

shw :: proc(a: u128, n: u128) -> u128 {
	return a << n ~ a >> n
}

fold :: proc(x: u128) -> int {
	return int(u64(x) ~ u64(x >> 64) * 3)
}

consts :: proc(a: u128) -> int {
	s := i128(a)
	r := fold(a << 0) + fold(a << 1) + fold(a << 63) + fold(a << 64) + fold(a << 65) + fold(a << 127) + fold(a << 128)
	r = r * 31 + fold(a >> 0) + fold(a >> 1) + fold(a >> 63) + fold(a >> 64) + fold(a >> 65) + fold(a >> 127) + fold(a >> 128)
	r = r * 31 + fold(u128(s >> 0)) + fold(u128(s >> 1)) + fold(u128(s >> 63)) + fold(u128(s >> 64))
	r = r * 31 + fold(u128(s >> 65)) + fold(u128(s >> 127)) + fold(u128(s >> 128))
	return r
}

main :: proc() -> int {
	vals := [3]u128 {
		0x8000_0000_0000_0001_8000_0000_0000_0001,
		0x7123_4567_89ab_cdef_fedc_ba98_7654_3210,
		0x1,
	}
	counts := [10]uint{0, 1, 63, 64, 65, 127, 128, 129, 200, 0xffff_ffff_ffff_ffff}

	r := 0
	for a in vals {
		for n in counts {
			r = r * 31 + fold(shl(a, n))
			r = r * 31 + fold(u128(shr(i128(a), n)))
			r = r * 31 + fold(shru(a, n))
		}
		r = r * 31 + fold(shw(a, 3)) + fold(shw(a, 0x1_0000_0000_0000_0000))
		r = r * 31 + consts(a)
	}

	x: i128 = -5
	x <<= 70
	x >>= 3
	y: u128 = 0x1234
	y <<= 100
	y >>= 90
	r = r * 31 + fold(u128(x)) + fold(y)
	return r
}
`, main_())
}
@(test) int128_multiply_overflowing_into_the_high_half :: proc(t: ^testing.T) {



mul :: proc(a, b: i128) -> i128 {
	return a * b
}

mulu :: proc(a, b: u128) -> u128 {
	return a * b
}

fold :: proc(x: u128) -> int {
	return int(u64(x) ~ u64(x >> 64) * 3)
}

main_ :: proc() -> int {
	vals := [7]i128 {
		0x0,
		0x1,
		-0x1,
		0xffff_ffff_ffff_ffff,
		-0x1234_5678_9abc_def0_1234,
		0x7fff_ffff_ffff_ffff_ffff_ffff_ffff_ffff,
		0x3_0000_0000_0000_0007,
	}

	r := 0
	for a in vals {
		for b in vals {
			r = r * 31 + fold(u128(mul(a, b)))
			r = r * 31 + fold(mulu(u128(a), u128(b)))
		}
	}

	x: u128 = 0xdead_beef_cafe_babe
	x *= x
	x *= 0x1_0000_0001
	r = r * 31 + fold(x)

	p, q: u128 = 0x1_0000_0000_0000_0003, 0x5
	for _ in 0 ..< 6 do p, q = q, p * q + 1
	r = r * 31 + fold(p) + fold(q) * 3
	for v in vals do r = r * 31 + fold(u128(v * v))
	return r
}

run_test(t, `int128_multiply_overflowing_into_the_high_half`, `
package main

mul :: proc(a, b: i128) -> i128 {
	return a * b
}

mulu :: proc(a, b: u128) -> u128 {
	return a * b
}

fold :: proc(x: u128) -> int {
	return int(u64(x) ~ u64(x >> 64) * 3)
}

main :: proc() -> int {
	vals := [7]i128 {
		0x0,
		0x1,
		-0x1,
		0xffff_ffff_ffff_ffff,
		-0x1234_5678_9abc_def0_1234,
		0x7fff_ffff_ffff_ffff_ffff_ffff_ffff_ffff,
		0x3_0000_0000_0000_0007,
	}

	r := 0
	for a in vals {
		for b in vals {
			r = r * 31 + fold(u128(mul(a, b)))
			r = r * 31 + fold(mulu(u128(a), u128(b)))
		}
	}

	x: u128 = 0xdead_beef_cafe_babe
	x *= x
	x *= 0x1_0000_0001
	r = r * 31 + fold(x)

	p, q: u128 = 0x1_0000_0000_0000_0003, 0x5
	for _ in 0 ..< 6 do p, q = q, p * q + 1
	r = r * 31 + fold(p) + fold(q) * 3
	for v in vals do r = r * 31 + fold(u128(v * v))
	return r
}
`, main_())
}
@(test) int128_transmute_and_memory_layout :: proc(t: ^testing.T) {



Pair :: struct {
	tag: u8,
	v:   i128,
	w:   u128,
}

swap_halves :: proc(x: u128) -> u128 {
	h := transmute([2]u64)x
	return transmute(u128)[2]u64{h[1], h[0]}
}

main_ :: proc() -> int {
	x: i128 = -2
	h := transmute([2]u64)x
	b := transmute([16]u8)u128(0x0f0e_0d0c_0b0a_0908_0706_0504_0302_0100)
	r := int(h[0] & 0xff) + int(h[1] >> 60) + int(b[3]) * 3 + int(b[15]) * 5
	r = r * 31 + size_of(i128) + align_of(u128) * 2 + size_of(Pair) * 3 + align_of(Pair) * 5
	r = r * 31 + int(u64(swap_halves(0x1_0000_0000_0000_0002)))
	p := Pair{3, -7, 0x9_0000_0000_0000_0000}
	q := p
	q.v += 1
	r = r * 31 + int(u64(q.v)) + int(u64(q.w >> 64)) + int(q.tag)
	return r
}

run_test(t, `int128_transmute_and_memory_layout`, `
package main

Pair :: struct {
	tag: u8,
	v:   i128,
	w:   u128,
}

swap_halves :: proc(x: u128) -> u128 {
	h := transmute([2]u64)x
	return transmute(u128)[2]u64{h[1], h[0]}
}

main :: proc() -> int {
	x: i128 = -2
	h := transmute([2]u64)x
	b := transmute([16]u8)u128(0x0f0e_0d0c_0b0a_0908_0706_0504_0302_0100)
	r := int(h[0] & 0xff) + int(h[1] >> 60) + int(b[3]) * 3 + int(b[15]) * 5
	r = r * 31 + size_of(i128) + align_of(u128) * 2 + size_of(Pair) * 3 + align_of(Pair) * 5
	r = r * 31 + int(u64(swap_halves(0x1_0000_0000_0000_0002)))
	p := Pair{3, -7, 0x9_0000_0000_0000_0000}
	q := p
	q.v += 1
	r = r * 31 + int(u64(q.v)) + int(u64(q.w >> 64)) + int(q.tag)
	return r
}
`, main_())
}
@(test) int128_conversions_to_and_from_every_integer_width :: proc(t: ^testing.T) {



fold :: proc(x: u128) -> int {
	return int(u64(x) ~ u64(x >> 64) * 3)
}

widen :: proc(v: u64) -> int {
	r := fold(u128(u8(v))) + fold(u128(i8(v))) * 3
	r = r * 31 + fold(u128(u16(v))) + fold(u128(i16(v))) * 3
	r = r * 31 + fold(u128(u32(v))) + fold(u128(i32(v))) * 3
	r = r * 31 + fold(u128(v)) + fold(u128(i64(v))) * 3
	r = r * 31 + fold(u128(uint(v))) + fold(u128(int(v))) * 3 + fold(u128(uintptr(v))) * 5
	r = r * 31 + fold(u128(i128(i8(v)))) + fold(u128(i128(i64(v)))) * 3
	r = r * 31 + fold(u128(i128(u8(v)))) + fold(u128(i128(bool(v != 0)))) * 3
	return r
}

narrow :: proc(w: i128) -> int {
	r := int(u8(w)) + int(i8(w)) * 3 + int(u16(w)) * 5 + int(i16(w)) * 7
	r = r * 31 + int(u32(w)) + int(i32(w)) * 3 + int(u64(w)) * 5 + int(i64(w)) * 7
	r = r * 31 + int(uint(w)) + int(uintptr(w)) * 3 + int(bool(w)) * 5 + int(bool(u128(w))) * 7
	r = r * 31 + int(u8(u128(w))) + int(i32(u128(w))) * 3
	return r
}

main_ :: proc() -> int {
	vals := [6]u64 {
		0x0,
		0x7f,
		0x80,
		0xffff_8000,
		0x8000_0000_0000_0000,
		0xffff_ffff_ffff_ffff,
	}
	wides := [5]i128 {
		0x0,
		-0x1,
		0x1_0000_0000_0000_0000,
		-0x1234_5678_9abc_def0_8765_4321,
		0x7fff_ffff_ffff_ffff_8000_0000_0000_0080,
	}

	r := 0
	for v in vals do r = r * 31 + widen(v)
	for w in wides do r = r * 31 + narrow(w)
	return r
}

run_test(t, `int128_conversions_to_and_from_every_integer_width`, `
package main

fold :: proc(x: u128) -> int {
	return int(u64(x) ~ u64(x >> 64) * 3)
}

widen :: proc(v: u64) -> int {
	r := fold(u128(u8(v))) + fold(u128(i8(v))) * 3
	r = r * 31 + fold(u128(u16(v))) + fold(u128(i16(v))) * 3
	r = r * 31 + fold(u128(u32(v))) + fold(u128(i32(v))) * 3
	r = r * 31 + fold(u128(v)) + fold(u128(i64(v))) * 3
	r = r * 31 + fold(u128(uint(v))) + fold(u128(int(v))) * 3 + fold(u128(uintptr(v))) * 5
	r = r * 31 + fold(u128(i128(i8(v)))) + fold(u128(i128(i64(v)))) * 3
	r = r * 31 + fold(u128(i128(u8(v)))) + fold(u128(i128(bool(v != 0)))) * 3
	return r
}

narrow :: proc(w: i128) -> int {
	r := int(u8(w)) + int(i8(w)) * 3 + int(u16(w)) * 5 + int(i16(w)) * 7
	r = r * 31 + int(u32(w)) + int(i32(w)) * 3 + int(u64(w)) * 5 + int(i64(w)) * 7
	r = r * 31 + int(uint(w)) + int(uintptr(w)) * 3 + int(bool(w)) * 5 + int(bool(u128(w))) * 7
	r = r * 31 + int(u8(u128(w))) + int(i32(u128(w))) * 3
	return r
}

main :: proc() -> int {
	vals := [6]u64 {
		0x0,
		0x7f,
		0x80,
		0xffff_8000,
		0x8000_0000_0000_0000,
		0xffff_ffff_ffff_ffff,
	}
	wides := [5]i128 {
		0x0,
		-0x1,
		0x1_0000_0000_0000_0000,
		-0x1234_5678_9abc_def0_8765_4321,
		0x7fff_ffff_ffff_ffff_8000_0000_0000_0080,
	}

	r := 0
	for v in vals do r = r * 31 + widen(v)
	for w in wides do r = r * 31 + narrow(w)
	return r
}
`, main_())
}
@(test) int128_globals_constants_fields_arrays_params_and_returns :: proc(t: ^testing.T) {



BIG :: u128(0xfedc_ba98_7654_3210_0123_4567_89ab_cdef)
NEG :: i128(-0x1_0000_0000_0000_0001)
SUM :: BIG + 1 << 100

@(static) counter: u128 = 0xffff_ffff_ffff_ffff
@(static) table := [3]i128{-1, 0x1_0000_0000_0000_0000, NEG}

Acc :: struct {
	lo:  u8,
	sum: u128,
	all: [2]i128,
}

Small :: struct {
	v: i128,
}

bump :: proc(acc: ^Acc, by: u128) {
	acc.sum += by
	acc.all[1] -= i128(by)
}

pair :: proc(a: u128, b: i128) -> (u128, i128) {
	return a + 1, b - 1
}

many :: proc(a, b, c, d: i128, e: u8) -> i128 {
	return a + b * 2 + c * 3 + d * 4 + i128(e)
}

wrap :: proc(v: i128) -> Small {
	return Small{v * 3}
}

pick :: proc(c: bool, a, b: u128) -> u128 {
	return c ? a : b
}

fold :: proc(x: u128) -> int {
	return int(u64(x) ~ u64(x >> 64) * 3)
}

main_ :: proc() -> int {
	counter += 1
	table[2] += 5

	acc: Acc
	acc.all = {NEG, 0}
	bump(&acc, BIG)
	bump(&acc, counter)

	a, b := pair(BIG, NEG)
	s := wrap(-0x5_0000_0000_0000_0003)
	arr: [4]u128
	for i in 0 ..< 4 do arr[i] = u128(i) << u128(i * 40)

	r := fold(counter) + fold(u128(table[2])) * 3 + fold(SUM) * 5
	r = r * 31 + fold(acc.sum) + fold(u128(acc.all[0])) + fold(u128(acc.all[1]))
	r = r * 31 + fold(a) + fold(u128(b)) + fold(u128(s.v))
	r = r * 31 + fold(u128(many(NEG, 0x7, -0x9_0000_0000_0000_0000, 0x3, 0xff)))
	r = r * 31 + fold(arr[0] + arr[1] + arr[2] + arr[3])
	r = r * 31 + fold(pick(true, BIG, 0)) + fold(pick(false, BIG, 9)) * 3
	return r
}

run_test(t, `int128_globals_constants_fields_arrays_params_and_returns`, `
package main

BIG :: u128(0xfedc_ba98_7654_3210_0123_4567_89ab_cdef)
NEG :: i128(-0x1_0000_0000_0000_0001)
SUM :: BIG + 1 << 100

@(static) counter: u128 = 0xffff_ffff_ffff_ffff
@(static) table := [3]i128{-1, 0x1_0000_0000_0000_0000, NEG}

Acc :: struct {
	lo:  u8,
	sum: u128,
	all: [2]i128,
}

Small :: struct {
	v: i128,
}

bump :: proc(acc: ^Acc, by: u128) {
	acc.sum += by
	acc.all[1] -= i128(by)
}

pair :: proc(a: u128, b: i128) -> (u128, i128) {
	return a + 1, b - 1
}

many :: proc(a, b, c, d: i128, e: u8) -> i128 {
	return a + b * 2 + c * 3 + d * 4 + i128(e)
}

wrap :: proc(v: i128) -> Small {
	return Small{v * 3}
}

pick :: proc(c: bool, a, b: u128) -> u128 {
	return c ? a : b
}

fold :: proc(x: u128) -> int {
	return int(u64(x) ~ u64(x >> 64) * 3)
}

main :: proc() -> int {
	counter += 1
	table[2] += 5

	acc: Acc
	acc.all = {NEG, 0}
	bump(&acc, BIG)
	bump(&acc, counter)

	a, b := pair(BIG, NEG)
	s := wrap(-0x5_0000_0000_0000_0003)
	arr: [4]u128
	for i in 0 ..< 4 do arr[i] = u128(i) << u128(i * 40)

	r := fold(counter) + fold(u128(table[2])) * 3 + fold(SUM) * 5
	r = r * 31 + fold(acc.sum) + fold(u128(acc.all[0])) + fold(u128(acc.all[1]))
	r = r * 31 + fold(a) + fold(u128(b)) + fold(u128(s.v))
	r = r * 31 + fold(u128(many(NEG, 0x7, -0x9_0000_0000_0000_0000, 0x3, 0xff)))
	r = r * 31 + fold(arr[0] + arr[1] + arr[2] + arr[3])
	r = r * 31 + fold(pick(true, BIG, 0)) + fold(pick(false, BIG, 9)) * 3
	return r
}
`, main_())
}
@(test) int128_constant_folding :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	A :: i128(-0x25)
	B :: i128(0x7)
	#assert(A / B == -5)
	#assert(A % B == -2)
	#assert(A %% B == 5)
	#assert(u128(0xffff_ffff_ffff_ffff_ffff_ffff_ffff_ffff) / 3 == 0x5555_5555_5555_5555_5555_5555_5555_5555)
	#assert(u128(0xffff_ffff_ffff_ffff) + 1 == 0x1_0000_0000_0000_0000)
	#assert(i128(-1) >> 127 == -1 && i128(-1) >> 200 == -1)
	#assert(u128(1) << 127 == 0x8000_0000_0000_0000_0000_0000_0000_0000)
	#assert(i128(-0x8000_0000_0000_0000_0000_0000_0000_0000) < i128(0x7fff_ffff_ffff_ffff_ffff_ffff_ffff_ffff))
	#assert(u128(0x8000_0000_0000_0000_0000_0000_0000_0000) > u128(0x7fff_ffff_ffff_ffff_ffff_ffff_ffff_ffff))
	#assert(~u128(0) == 0xffff_ffff_ffff_ffff_ffff_ffff_ffff_ffff)
	#assert(i128(i64(-3)) == -3 && u128(u64(0xffff_ffff_ffff_ffff)) == 0xffff_ffff_ffff_ffff)
	#assert(i128(-1) * i128(-1) == 1)
	#assert(f64(u128(1) << 100) == 1267650600228229401496703205376.0)
	#assert(i128(-1208925819614629174706176.0) == -(1 << 80))
	C :: 1 << 100
	c: u128 = C
	d := i128(C >> 36)
	big := [2]u128{1 << 70, C}
	e := big[1] >> 99
	return int(c >> 98) + int(d >> 60) * 3 + int(big[0] >> 68) * 5 + int(e) * 7
}

run_test(t, `int128_constant_folding`, `
package main

main :: proc() -> int {
	A :: i128(-0x25)
	B :: i128(0x7)
	#assert(A / B == -5)
	#assert(A % B == -2)
	#assert(A %% B == 5)
	#assert(u128(0xffff_ffff_ffff_ffff_ffff_ffff_ffff_ffff) / 3 == 0x5555_5555_5555_5555_5555_5555_5555_5555)
	#assert(u128(0xffff_ffff_ffff_ffff) + 1 == 0x1_0000_0000_0000_0000)
	#assert(i128(-1) >> 127 == -1 && i128(-1) >> 200 == -1)
	#assert(u128(1) << 127 == 0x8000_0000_0000_0000_0000_0000_0000_0000)
	#assert(i128(-0x8000_0000_0000_0000_0000_0000_0000_0000) < i128(0x7fff_ffff_ffff_ffff_ffff_ffff_ffff_ffff))
	#assert(u128(0x8000_0000_0000_0000_0000_0000_0000_0000) > u128(0x7fff_ffff_ffff_ffff_ffff_ffff_ffff_ffff))
	#assert(~u128(0) == 0xffff_ffff_ffff_ffff_ffff_ffff_ffff_ffff)
	#assert(i128(i64(-3)) == -3 && u128(u64(0xffff_ffff_ffff_ffff)) == 0xffff_ffff_ffff_ffff)
	#assert(i128(-1) * i128(-1) == 1)
	#assert(f64(u128(1) << 100) == 1267650600228229401496703205376.0)
	#assert(i128(-1208925819614629174706176.0) == -(1 << 80))
	C :: 1 << 100
	c: u128 = C
	d := i128(C >> 36)
	big := [2]u128{1 << 70, C}
	e := big[1] >> 99
	return int(c >> 98) + int(d >> 60) * 3 + int(big[0] >> 68) * 5 + int(e) * 7
}
`, main_())
}
@(test) int128_divide_and_modulo_through_libgcc :: proc(t: ^testing.T) {



div :: proc(a, b: i128) -> i128 {
	return a / b
}

rem :: proc(a, b: i128) -> i128 {
	return a % b
}

divu :: proc(a, b: u128) -> u128 {
	return a / b
}

remu :: proc(a, b: u128) -> u128 {
	return a % b
}

fold :: proc(x: u128) -> int {
	return int(u64(x) ~ u64(x >> 64) * 3)
}

main_ :: proc() -> int {
	vals := [6]i128 {
		0x1,
		-0x1,
		0x7,
		-0x3_0000_0000_0000_0005,
		0x1234_5678_9abc_def0_0fed_cba9_8765_4321,
		-0x8000_0000_0000_0000_0000_0000_0000_0000,
	}

	r := 0
	for a in vals {
		for b in vals {
			r = r * 31 + fold(u128(div(a, b)))
			r = r * 31 + fold(u128(rem(a, b)))
			r = r * 31 + fold(divu(u128(a), u128(b)))
			r = r * 31 + fold(remu(u128(a), u128(b)))
		}
	}

	x: u128 = 0xffff_ffff_ffff_ffff_ffff_ffff_ffff_ffff
	x /= 0x1_0000_0000
	x %= 0x1_0000_0000_0000_0007
	y: i128 = -0x100_0000_0000_0000_0000
	y /= 3
	y %= 0x7_0000_0000_0001
	r = r * 31 + fold(x) + fold(u128(y))
	return r
}

run_test(t, `int128_divide_and_modulo_through_libgcc`, `
package main

div :: proc(a, b: i128) -> i128 {
	return a / b
}

rem :: proc(a, b: i128) -> i128 {
	return a % b
}

divu :: proc(a, b: u128) -> u128 {
	return a / b
}

remu :: proc(a, b: u128) -> u128 {
	return a % b
}

fold :: proc(x: u128) -> int {
	return int(u64(x) ~ u64(x >> 64) * 3)
}

main :: proc() -> int {
	vals := [6]i128 {
		0x1,
		-0x1,
		0x7,
		-0x3_0000_0000_0000_0005,
		0x1234_5678_9abc_def0_0fed_cba9_8765_4321,
		-0x8000_0000_0000_0000_0000_0000_0000_0000,
	}

	r := 0
	for a in vals {
		for b in vals {
			r = r * 31 + fold(u128(div(a, b)))
			r = r * 31 + fold(u128(rem(a, b)))
			r = r * 31 + fold(divu(u128(a), u128(b)))
			r = r * 31 + fold(remu(u128(a), u128(b)))
		}
	}

	x: u128 = 0xffff_ffff_ffff_ffff_ffff_ffff_ffff_ffff
	x /= 0x1_0000_0000
	x %= 0x1_0000_0000_0000_0007
	y: i128 = -0x100_0000_0000_0000_0000
	y /= 3
	y %= 0x7_0000_0000_0001
	r = r * 31 + fold(x) + fold(u128(y))
	return r
}
`, main_())
}
@(test) int128_float_conversions_through_libgcc :: proc(t: ^testing.T) {



to_f64 :: proc(a: i128) -> f64 {
	return f64(a)
}

to_f32 :: proc(a: u128) -> f32 {
	return f32(a)
}

from_f64 :: proc(a: f64) -> i128 {
	return i128(a)
}

from_f32 :: proc(a: f32) -> u128 {
	return u128(a)
}

fold :: proc(x: u128) -> int {
	return int(u64(x) ~ u64(x >> 64) * 3)
}

main_ :: proc() -> int {
	ints := [5]i128 {
		0x0,
		-0x1,
		0x1_0000_0000_0000_0001,
		-0x1234_5678_9abc_def0_0fed_cba9_8765,
		0x7fff_ffff_ffff_ffff_ffff_ffff_ffff_ffff,
	}
	floats := [5]f64{0.0, -1.5, 18446744073709551616.0, -3.25e30, 1.0e38}

	r := 0
	for a in ints {
		r = r * 31 + int(to_f64(a) / 1.0e20)
		r = r * 31 + int(f64(to_f32(u128(a))) / 1.0e20)
		r = r * 31 + int(u64(transmute(u64)to_f64(a) >> 40))
	}
	for f in floats {
		r = r * 31 + fold(u128(from_f64(f)))
		if f >= 0 do r = r * 31 + fold(from_f32(f32(f)))
	}

	w: u128 = 0xffff_ffff_ffff_ffff_ffff
	g := f64(w)
	h := u128(g * 4)
	r = r * 31 + int(g / 1.0e10) + fold(h)
	return r
}

run_test(t, `int128_float_conversions_through_libgcc`, `
package main

to_f64 :: proc(a: i128) -> f64 {
	return f64(a)
}

to_f32 :: proc(a: u128) -> f32 {
	return f32(a)
}

from_f64 :: proc(a: f64) -> i128 {
	return i128(a)
}

from_f32 :: proc(a: f32) -> u128 {
	return u128(a)
}

fold :: proc(x: u128) -> int {
	return int(u64(x) ~ u64(x >> 64) * 3)
}

main :: proc() -> int {
	ints := [5]i128 {
		0x0,
		-0x1,
		0x1_0000_0000_0000_0001,
		-0x1234_5678_9abc_def0_0fed_cba9_8765,
		0x7fff_ffff_ffff_ffff_ffff_ffff_ffff_ffff,
	}
	floats := [5]f64{0.0, -1.5, 18446744073709551616.0, -3.25e30, 1.0e38}

	r := 0
	for a in ints {
		r = r * 31 + int(to_f64(a) / 1.0e20)
		r = r * 31 + int(f64(to_f32(u128(a))) / 1.0e20)
		r = r * 31 + int(u64(transmute(u64)to_f64(a) >> 40))
	}
	for f in floats {
		r = r * 31 + fold(u128(from_f64(f)))
		if f >= 0 do r = r * 31 + fold(from_f32(f32(f)))
	}

	w: u128 = 0xffff_ffff_ffff_ffff_ffff
	g := f64(w)
	h := u128(g * 4)
	r = r * 31 + int(g / 1.0e10) + fold(h)
	return r
}
`, main_())
}
@(test) fail_int128_literals_and_unsupported_uses :: proc(t: ^testing.T) {
run_test(t, `fail_int128_literals_and_unsupported_uses`, `
package main

Wide_Enum :: enum i128 {
	A,
}

Wide_Set :: bit_set[0 ..< 100; u128]

Wide_Bits :: bit_field u128 {
	a: u8 | 8,
}

main :: proc() -> int {
	too_big: i128 = 0x8000_0000_0000_0000_0000_0000_0000_0001
	too_wide: u128 = 0x1_0000_0000_0000_0000_0000_0000_0000_0000
	not_int: int = 0x1_0000_0000_0000_0000
	arr: [4]int
	idx: i128 = 1
	v := arr[idx]
	for i in idx ..< 4 {
	}
	c := intrinsics.count_ones(u128(3))
	return v
}
`, 0)
}
@(test) widen_elimination :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	@(static) v: u8 = 10
	return int(v + v * v - v & v ~ v | v)
}

run_test(t, `widen_elimination`, `
package main

main :: proc() -> int {
	@(static) v: u8 = 10
	return int(v + v * v - v & v ~ v | v)
}
`, main_())
}
@(test) atomic_load_and_store_of_every_width :: proc(t: ^testing.T) {



@(static) g8: u8
@(static) g16: u16
@(static) g32: u32
@(static) g64: u64

main_ :: proc() -> int {
	a8: u8
	a16: u16
	a32: u32
	a64: u64

	intrinsics.atomic_store(&a8, 0xa5)
	intrinsics.atomic_store_explicit(&a16, 0xbeef, .Relaxed)
	intrinsics.atomic_store_explicit(&a32, 0xdead_beef, .Release)
	intrinsics.atomic_store_explicit(&a64, 0x0123_4567_89ab_cdef, .Seq_Cst)
	intrinsics.atomic_store(&g8, 0x5a)
	intrinsics.atomic_store_explicit(&g16, 0x1234, .Release)
	intrinsics.atomic_store_explicit(&g32, 0x8765_4321, .Relaxed)
	intrinsics.atomic_store(&g64, 0xfedc_ba98_7654_3210)

	sum := u64(intrinsics.atomic_load(&a8))
	sum += u64(intrinsics.atomic_load_explicit(&a16, .Relaxed))
	sum += u64(intrinsics.atomic_load_explicit(&a32, .Acquire))
	sum ~= intrinsics.atomic_load_explicit(&a64, .Seq_Cst)
	sum += u64(intrinsics.atomic_load_explicit(&g8, .Consume))
	sum += u64(intrinsics.atomic_load(&g16)) << 8
	sum += u64(intrinsics.atomic_load_explicit(&g32, .Acquire)) << 16
	sum ~= intrinsics.atomic_load(&g64)
	return int(sum % 0xffff_fff1)
}

run_test(t, `atomic_load_and_store_of_every_width`, `
package main

@(static) g8: u8
@(static) g16: u16
@(static) g32: u32
@(static) g64: u64

main :: proc() -> int {
	a8: u8
	a16: u16
	a32: u32
	a64: u64

	intrinsics.atomic_store(&a8, 0xa5)
	intrinsics.atomic_store_explicit(&a16, 0xbeef, .Relaxed)
	intrinsics.atomic_store_explicit(&a32, 0xdead_beef, .Release)
	intrinsics.atomic_store_explicit(&a64, 0x0123_4567_89ab_cdef, .Seq_Cst)
	intrinsics.atomic_store(&g8, 0x5a)
	intrinsics.atomic_store_explicit(&g16, 0x1234, .Release)
	intrinsics.atomic_store_explicit(&g32, 0x8765_4321, .Relaxed)
	intrinsics.atomic_store(&g64, 0xfedc_ba98_7654_3210)

	sum := u64(intrinsics.atomic_load(&a8))
	sum += u64(intrinsics.atomic_load_explicit(&a16, .Relaxed))
	sum += u64(intrinsics.atomic_load_explicit(&a32, .Acquire))
	sum ~= intrinsics.atomic_load_explicit(&a64, .Seq_Cst)
	sum += u64(intrinsics.atomic_load_explicit(&g8, .Consume))
	sum += u64(intrinsics.atomic_load(&g16)) << 8
	sum += u64(intrinsics.atomic_load_explicit(&g32, .Acquire)) << 16
	sum ~= intrinsics.atomic_load(&g64)
	return int(sum % 0xffff_fff1)
}
`, main_())
}
@(test) atomic_rmw_ops_return_the_old_value :: proc(t: ^testing.T) {



@(static) g: u32 = 0xf0f0_1234

main_ :: proc() -> int {
	x: u32 = 0x0000_00ff
	sum: u32

	sum += intrinsics.atomic_add(&x, 0x101)
	sum += intrinsics.atomic_sub_explicit(&x, 0x10, .Acquire)
	sum ~= intrinsics.atomic_and(&x, 0xf0f0)
	sum += intrinsics.atomic_or_explicit(&x, 0x0f00_0003, .Release)
	sum ~= intrinsics.atomic_xor(&x, 0xffff_0000)
	sum += intrinsics.atomic_nand_explicit(&x, 0x00ff_ff00, .Acq_Rel)
	sum ~= intrinsics.atomic_exchange_explicit(&x, 0x1357_9bdf, .Relaxed)
	sum += intrinsics.atomic_load(&x)

	sum += intrinsics.atomic_add_explicit(&g, sum, .Seq_Cst)
	sum ~= intrinsics.atomic_nand(&g, sum)
	sum += intrinsics.atomic_exchange(&g, 7)
	sum += intrinsics.atomic_sub(&g, 9)
	sum ~= g

	return int(sum % 0xffff_fff1)
}

run_test(t, `atomic_rmw_ops_return_the_old_value`, `
package main

@(static) g: u32 = 0xf0f0_1234

main :: proc() -> int {
	x: u32 = 0x0000_00ff
	sum: u32

	sum += intrinsics.atomic_add(&x, 0x101)
	sum += intrinsics.atomic_sub_explicit(&x, 0x10, .Acquire)
	sum ~= intrinsics.atomic_and(&x, 0xf0f0)
	sum += intrinsics.atomic_or_explicit(&x, 0x0f00_0003, .Release)
	sum ~= intrinsics.atomic_xor(&x, 0xffff_0000)
	sum += intrinsics.atomic_nand_explicit(&x, 0x00ff_ff00, .Acq_Rel)
	sum ~= intrinsics.atomic_exchange_explicit(&x, 0x1357_9bdf, .Relaxed)
	sum += intrinsics.atomic_load(&x)

	sum += intrinsics.atomic_add_explicit(&g, sum, .Seq_Cst)
	sum ~= intrinsics.atomic_nand(&g, sum)
	sum += intrinsics.atomic_exchange(&g, 7)
	sum += intrinsics.atomic_sub(&g, 9)
	sum ~= g

	return int(sum % 0xffff_fff1)
}
`, main_())
}
@(test) atomic_rmw_ops_of_every_width_with_discarded_results :: proc(t: ^testing.T) {



@(static) g8: u8 = 0x81
@(static) g16: i16 = -0x1234
@(static) g64: u64 = 0x0123_4567_89ab_cdef

bump :: proc(p: ^u32, v: u32) {
	intrinsics.atomic_add(p, v)
	intrinsics.atomic_sub(p, 3)
	intrinsics.atomic_xor_explicit(p, v << 3, .Release)
}

main_ :: proc() -> int {
	a32: u32 = 0x10
	v := u32(len("hello"))

	bump(&a32, v)
	bump(&a32, 0x1_0000)
	intrinsics.atomic_or(&a32, v << 20)
	intrinsics.atomic_and(&a32, 0xfff0_ffff)
	intrinsics.atomic_nand(&a32, 0x0f0f_0f0f)
	intrinsics.atomic_exchange(&a32, ~intrinsics.atomic_load(&a32))

	intrinsics.atomic_add(&g8, 0x7f)
	intrinsics.atomic_sub(&g8, u8(v))
	intrinsics.atomic_or(&g8, 0x40)
	intrinsics.atomic_and(&g8, 0xf7)
	intrinsics.atomic_xor(&g8, u8(v))
	intrinsics.atomic_nand_explicit(&g8, 0x3c, .Relaxed)

	intrinsics.atomic_add(&g16, -0x100)
	intrinsics.atomic_sub(&g16, i16(v))
	intrinsics.atomic_or(&g16, 0x0110)
	intrinsics.atomic_and(&g16, -0x0f01)
	intrinsics.atomic_xor(&g16, 0x5555)
	intrinsics.atomic_nand(&g16, i16(v) << 4)

	intrinsics.atomic_add(&g64, 0x1_0000_0000)
	intrinsics.atomic_sub(&g64, 0xffff_ffff_0000)
	intrinsics.atomic_or(&g64, u64(v) << 40)
	intrinsics.atomic_and(&g64, 0xffff_00ff_ffff_ffff)
	intrinsics.atomic_xor(&g64, 0x8000_0000_0000_0001)
	intrinsics.atomic_nand(&g64, 0x00ff_00ff_00ff_00ff)
	intrinsics.atomic_exchange_explicit(&g64, g64 + 1, .Acquire)

	sum := u64(a32) ~ u64(g8) << 8 ~ u64(u16(g16)) << 16 ~ g64
	return int(sum % 0xffff_fff1)
}

run_test(t, `atomic_rmw_ops_of_every_width_with_discarded_results`, `
package main

@(static) g8: u8 = 0x81
@(static) g16: i16 = -0x1234
@(static) g64: u64 = 0x0123_4567_89ab_cdef

bump :: proc(p: ^u32, v: u32) {
	intrinsics.atomic_add(p, v)
	intrinsics.atomic_sub(p, 3)
	intrinsics.atomic_xor_explicit(p, v << 3, .Release)
}

main :: proc() -> int {
	a32: u32 = 0x10
	v := u32(len("hello"))

	bump(&a32, v)
	bump(&a32, 0x1_0000)
	intrinsics.atomic_or(&a32, v << 20)
	intrinsics.atomic_and(&a32, 0xfff0_ffff)
	intrinsics.atomic_nand(&a32, 0x0f0f_0f0f)
	intrinsics.atomic_exchange(&a32, ~intrinsics.atomic_load(&a32))

	intrinsics.atomic_add(&g8, 0x7f)
	intrinsics.atomic_sub(&g8, u8(v))
	intrinsics.atomic_or(&g8, 0x40)
	intrinsics.atomic_and(&g8, 0xf7)
	intrinsics.atomic_xor(&g8, u8(v))
	intrinsics.atomic_nand_explicit(&g8, 0x3c, .Relaxed)

	intrinsics.atomic_add(&g16, -0x100)
	intrinsics.atomic_sub(&g16, i16(v))
	intrinsics.atomic_or(&g16, 0x0110)
	intrinsics.atomic_and(&g16, -0x0f01)
	intrinsics.atomic_xor(&g16, 0x5555)
	intrinsics.atomic_nand(&g16, i16(v) << 4)

	intrinsics.atomic_add(&g64, 0x1_0000_0000)
	intrinsics.atomic_sub(&g64, 0xffff_ffff_0000)
	intrinsics.atomic_or(&g64, u64(v) << 40)
	intrinsics.atomic_and(&g64, 0xffff_00ff_ffff_ffff)
	intrinsics.atomic_xor(&g64, 0x8000_0000_0000_0001)
	intrinsics.atomic_nand(&g64, 0x00ff_00ff_00ff_00ff)
	intrinsics.atomic_exchange_explicit(&g64, g64 + 1, .Acquire)

	sum := u64(a32) ~ u64(g8) << 8 ~ u64(u16(g16)) << 16 ~ g64
	return int(sum % 0xffff_fff1)
}
`, main_())
}
@(test) atomic_rmw_ops_of_narrow_widths_keep_the_result :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	b: u8 = 0xc3
	h: i16 = 0x7ff0
	q: i64 = -1
	sum: int

	sum += int(intrinsics.atomic_and(&b, 0x5a))
	sum += int(intrinsics.atomic_or(&b, 0x81))
	sum += int(intrinsics.atomic_xor(&b, 0xff))
	sum += int(intrinsics.atomic_nand(&b, 0x0f))
	sum += int(intrinsics.atomic_add(&b, 0xf0))
	sum += int(intrinsics.atomic_sub(&b, 0x22))
	sum += int(b)

	sum += int(intrinsics.atomic_add(&h, 0x20))
	sum += int(intrinsics.atomic_sub(&h, -0x7000))
	sum += int(intrinsics.atomic_nand(&h, 0x0ff0))
	sum += int(intrinsics.atomic_or(&h, 0x0101))
	sum += int(h)

	sum += int(intrinsics.atomic_and(&q, 0x7fff_ffff_ffff_0000) >> 32)
	sum += int(intrinsics.atomic_xor(&q, 0x1_0000_0000) >> 16)
	sum += int(intrinsics.atomic_nand(&q, -0x100) >> 8)
	sum += int(q >> 4)

	return sum
}

run_test(t, `atomic_rmw_ops_of_narrow_widths_keep_the_result`, `
package main

main :: proc() -> int {
	b: u8 = 0xc3
	h: i16 = 0x7ff0
	q: i64 = -1
	sum: int

	sum += int(intrinsics.atomic_and(&b, 0x5a))
	sum += int(intrinsics.atomic_or(&b, 0x81))
	sum += int(intrinsics.atomic_xor(&b, 0xff))
	sum += int(intrinsics.atomic_nand(&b, 0x0f))
	sum += int(intrinsics.atomic_add(&b, 0xf0))
	sum += int(intrinsics.atomic_sub(&b, 0x22))
	sum += int(b)

	sum += int(intrinsics.atomic_add(&h, 0x20))
	sum += int(intrinsics.atomic_sub(&h, -0x7000))
	sum += int(intrinsics.atomic_nand(&h, 0x0ff0))
	sum += int(intrinsics.atomic_or(&h, 0x0101))
	sum += int(h)

	sum += int(intrinsics.atomic_and(&q, 0x7fff_ffff_ffff_0000) >> 32)
	sum += int(intrinsics.atomic_xor(&q, 0x1_0000_0000) >> 16)
	sum += int(intrinsics.atomic_nand(&q, -0x100) >> 8)
	sum += int(q >> 4)

	return sum
}
`, main_())
}
@(test) atomic_compare_exchange_success_and_failure :: proc(t: ^testing.T) {



@(static) flag: bool
@(static) word: u64 = 0xdead_beef_0000_0001

main_ :: proc() -> int {
	x: u32 = 5
	b: u8 = 0x10
	res: int

	old, ok := intrinsics.atomic_compare_exchange_strong(&x, 5, 9)
	res += int(old) + int(ok) * 0x10
	old, ok = 0, false
	old2, ok2 := intrinsics.atomic_compare_exchange_strong(&x, 5, 11)
	res += int(old2) * 0x100 + int(ok2) * 0x1000
	old3, ok3 := intrinsics.atomic_compare_exchange_weak(&x, 9, 13)
	res += int(old3) * 0x1_0000 + int(ok3) * 0x10_0000

	prev := intrinsics.atomic_compare_exchange_strong_explicit(&b, 0x10, 0xff, .Acquire, .Relaxed)
	res += int(prev) + int(b)
	prev = intrinsics.atomic_compare_exchange_weak_explicit(&b, 0x10, 0x20, .Seq_Cst, .Seq_Cst)
	res += int(prev) + int(b)

	f_old, f_ok := intrinsics.atomic_compare_exchange_strong(&flag, false, true)
	res += int(f_old) + int(f_ok) * 2 + int(flag) * 4
	f_old, f_ok = false, false
	f_old2, f_ok2 := intrinsics.atomic_compare_exchange_weak_explicit(&flag, false, true, .Release, .Relaxed)
	res += int(f_old2) * 8 + int(f_ok2) * 16

	w_old, w_ok := intrinsics.atomic_compare_exchange_strong_explicit(
		&word,
		0xdead_beef_0000_0001,
		0x1234_5678_9abc_def0,
		.Acq_Rel,
		.Acquire,
	)
	res += int(w_old >> 32) + int(w_ok)
	_, w_ok2 := intrinsics.atomic_compare_exchange_strong(&word, 0, 1)
	res += int(w_ok2) * 2 + int(word & 0xffff)

	return res + int(x)
}

run_test(t, `atomic_compare_exchange_success_and_failure`, `
package main

@(static) flag: bool
@(static) word: u64 = 0xdead_beef_0000_0001

main :: proc() -> int {
	x: u32 = 5
	b: u8 = 0x10
	res: int

	old, ok := intrinsics.atomic_compare_exchange_strong(&x, 5, 9)
	res += int(old) + int(ok) * 0x10
	old, ok = 0, false
	old2, ok2 := intrinsics.atomic_compare_exchange_strong(&x, 5, 11)
	res += int(old2) * 0x100 + int(ok2) * 0x1000
	old3, ok3 := intrinsics.atomic_compare_exchange_weak(&x, 9, 13)
	res += int(old3) * 0x1_0000 + int(ok3) * 0x10_0000

	prev := intrinsics.atomic_compare_exchange_strong_explicit(&b, 0x10, 0xff, .Acquire, .Relaxed)
	res += int(prev) + int(b)
	prev = intrinsics.atomic_compare_exchange_weak_explicit(&b, 0x10, 0x20, .Seq_Cst, .Seq_Cst)
	res += int(prev) + int(b)

	f_old, f_ok := intrinsics.atomic_compare_exchange_strong(&flag, false, true)
	res += int(f_old) + int(f_ok) * 2 + int(flag) * 4
	f_old, f_ok = false, false
	f_old2, f_ok2 := intrinsics.atomic_compare_exchange_weak_explicit(&flag, false, true, .Release, .Relaxed)
	res += int(f_old2) * 8 + int(f_ok2) * 16

	w_old, w_ok := intrinsics.atomic_compare_exchange_strong_explicit(
		&word,
		0xdead_beef_0000_0001,
		0x1234_5678_9abc_def0,
		.Acq_Rel,
		.Acquire,
	)
	res += int(w_old >> 32) + int(w_ok)
	_, w_ok2 := intrinsics.atomic_compare_exchange_strong(&word, 0, 1)
	res += int(w_ok2) * 2 + int(word & 0xffff)

	return res + int(x)
}
`, main_())
}
@(test) atomic_compare_exchange_keeps_the_expected_value_alive :: proc(t: ^testing.T) {



@(static) cell: i64 = 0x55

swap :: proc(p: ^i64, expected, desired: i64) -> i64 {
	old, ok := intrinsics.atomic_compare_exchange_strong(p, expected, desired)
	return old * 3 + expected * 5 + desired * 7 + (ok ? 0x1000 : 0x2000)
}

main_ :: proc() -> int {
	a := swap(&cell, 0x55, 0x66)
	b := swap(&cell, 0x55, 0x77)
	c := swap(&cell, cell, cell + 1)
	return int(a + b * 2 + c * 4 + cell)
}

run_test(t, `atomic_compare_exchange_keeps_the_expected_value_alive`, `
package main

@(static) cell: i64 = 0x55

swap :: proc(p: ^i64, expected, desired: i64) -> i64 {
	old, ok := intrinsics.atomic_compare_exchange_strong(p, expected, desired)
	return old * 3 + expected * 5 + desired * 7 + (ok ? 0x1000 : 0x2000)
}

main :: proc() -> int {
	a := swap(&cell, 0x55, 0x66)
	b := swap(&cell, 0x55, 0x77)
	c := swap(&cell, cell, cell + 1)
	return int(a + b * 2 + c * 4 + cell)
}
`, main_())
}
@(test) atomic_store_keeps_the_stored_value_alive :: proc(t: ^testing.T) {



@(static) g: u64
@(static) h: u16

publish :: proc(v: u64) -> u64 {
	intrinsics.atomic_store(&g, v)
	intrinsics.atomic_store(&h, u16(v))
	return v * 3 + u64(intrinsics.atomic_load(&h))
}

main_ :: proc() -> int {
	sum := publish(0x1234)
	sum += publish(sum)
	return int((sum + g) % 0xffff_fff1)
}

run_test(t, `atomic_store_keeps_the_stored_value_alive`, `
package main

@(static) g: u64
@(static) h: u16

publish :: proc(v: u64) -> u64 {
	intrinsics.atomic_store(&g, v)
	intrinsics.atomic_store(&h, u16(v))
	return v * 3 + u64(intrinsics.atomic_load(&h))
}

main :: proc() -> int {
	sum := publish(0x1234)
	sum += publish(sum)
	return int((sum + g) % 0xffff_fff1)
}
`, main_())
}
@(test) atomic_ops_inside_bounded_loops :: proc(t: ^testing.T) {



@(static) counter: u32
@(static) slots: [16]u16

main_ :: proc() -> int {
	x: int
	total := 0
	for i in 0 ..< 10 {
		x = i * 3
		total += intrinsics.atomic_load(&x)
		intrinsics.atomic_store_explicit(&x, total, .Release)
		total += x
	}

	for i in 0 ..< 100 {
		intrinsics.atomic_add(&counter, u32(i))
	}

	for i in 0 ..< 50 {
		for _ in 0 ..< 4 {
			cur := intrinsics.atomic_load_explicit(&counter, .Relaxed)
			if _, ok := intrinsics.atomic_compare_exchange_weak(&counter, cur, cur * 3 + 1); ok {
				break
			}
		}
	}

	for i in 0 ..< 40 {
		idx := (i * 7) % len(slots)
		old := intrinsics.atomic_add(&slots[idx], u16(i + 1))
		intrinsics.atomic_or(&slots[(idx + 3) % len(slots)], u16(old & 0x101))
		total += int(intrinsics.atomic_nand(&slots[i % len(slots)], 0x7) & 0xff)
	}

	acc: u64
	for s in slots do acc = acc * 31 + u64(s)

	return int((u64(total) + u64(counter) + acc) % 0xffff_fff1)
}

run_test(t, `atomic_ops_inside_bounded_loops`, `
package main

@(static) counter: u32
@(static) slots: [16]u16

main :: proc() -> int {
	x: int
	total := 0
	for i in 0 ..< 10 {
		x = i * 3
		total += intrinsics.atomic_load(&x)
		intrinsics.atomic_store_explicit(&x, total, .Release)
		total += x
	}

	for i in 0 ..< 100 {
		intrinsics.atomic_add(&counter, u32(i))
	}

	for i in 0 ..< 50 {
		for _ in 0 ..< 4 {
			cur := intrinsics.atomic_load_explicit(&counter, .Relaxed)
			if _, ok := intrinsics.atomic_compare_exchange_weak(&counter, cur, cur * 3 + 1); ok {
				break
			}
		}
	}

	for i in 0 ..< 40 {
		idx := (i * 7) % len(slots)
		old := intrinsics.atomic_add(&slots[idx], u16(i + 1))
		intrinsics.atomic_or(&slots[(idx + 3) % len(slots)], u16(old & 0x101))
		total += int(intrinsics.atomic_nand(&slots[i % len(slots)], 0x7) & 0xff)
	}

	acc: u64
	for s in slots do acc = acc * 31 + u64(s)

	return int((u64(total) + u64(counter) + acc) % 0xffff_fff1)
}
`, main_())
}
@(test) atomic_ops_through_pointers_and_fields :: proc(t: ^testing.T) {



Node :: struct {
	tag:   u8,
	count: u32,
	next:  ^Node,
	bits:  [4]u64,
}

push :: proc(head: ^^Node, n: ^Node) -> int {
	for _ in 0 ..< 8 {
		cur := intrinsics.atomic_load_explicit(head, .Acquire)
		n.next = cur
		if _, ok := intrinsics.atomic_compare_exchange_strong_explicit(head, cur, n, .Release, .Relaxed); ok {
			return 1
		}
	}
	return 0
}

touch :: proc(n: ^Node, i: int) -> u64 {
	intrinsics.atomic_add(&n.count, 2)
	intrinsics.atomic_store(&n.tag, u8(i))
	old := intrinsics.atomic_or(&n.bits[i & 3], u64(1) << u64(i))
	intrinsics.atomic_xor(&n.bits[(i + 1) & 3], 0xff00)
	return old
}

main_ :: proc() -> int {
	nodes: [5]Node
	head: ^Node
	pushed := 0
	for &n, i in nodes {
		n.count = u32(i)
		pushed += push(&head, &n)
	}

	sum: u64
	for i in 0 ..< 20 {
		sum += touch(&nodes[i % len(nodes)], i)
	}

	walked := 0
	for n := intrinsics.atomic_load(&head); n != nil && walked < 10; n = n.next {
		sum = sum * 7 + u64(n.count) + u64(n.tag) + n.bits[0] ~ n.bits[3]
		walked += 1
	}

	prev := intrinsics.atomic_exchange(&head, nil)
	sum += u64(prev == &nodes[4])
	sum += u64(intrinsics.atomic_load(&head) == nil)

	return int((sum + u64(pushed) + u64(walked)) % 0xffff_fff1)
}

run_test(t, `atomic_ops_through_pointers_and_fields`, `
package main

Node :: struct {
	tag:   u8,
	count: u32,
	next:  ^Node,
	bits:  [4]u64,
}

push :: proc(head: ^^Node, n: ^Node) -> int {
	for _ in 0 ..< 8 {
		cur := intrinsics.atomic_load_explicit(head, .Acquire)
		n.next = cur
		if _, ok := intrinsics.atomic_compare_exchange_strong_explicit(head, cur, n, .Release, .Relaxed); ok {
			return 1
		}
	}
	return 0
}

touch :: proc(n: ^Node, i: int) -> u64 {
	intrinsics.atomic_add(&n.count, 2)
	intrinsics.atomic_store(&n.tag, u8(i))
	old := intrinsics.atomic_or(&n.bits[i & 3], u64(1) << u64(i))
	intrinsics.atomic_xor(&n.bits[(i + 1) & 3], 0xff00)
	return old
}

main :: proc() -> int {
	nodes: [5]Node
	head: ^Node
	pushed := 0
	for &n, i in nodes {
		n.count = u32(i)
		pushed += push(&head, &n)
	}

	sum: u64
	for i in 0 ..< 20 {
		sum += touch(&nodes[i % len(nodes)], i)
	}

	walked := 0
	for n := intrinsics.atomic_load(&head); n != nil && walked < 10; n = n.next {
		sum = sum * 7 + u64(n.count) + u64(n.tag) + n.bits[0] ~ n.bits[3]
		walked += 1
	}

	prev := intrinsics.atomic_exchange(&head, nil)
	sum += u64(prev == &nodes[4])
	sum += u64(intrinsics.atomic_load(&head) == nil)

	return int((sum + u64(pushed) + u64(walked)) % 0xffff_fff1)
}
`, main_())
}
@(test) atomic_fences_between_plain_memory_ops :: proc(t: ^testing.T) {



@(static) data: [4]int
@(static) ready: bool

main_ :: proc() -> int {
	local: [3]u32
	for i in 0 ..< len(data) {
		data[i] = i * i + 1
	}
	intrinsics.atomic_thread_fence(.Release)
	intrinsics.atomic_store_explicit(&ready, true, .Relaxed)

	local[0] = 7
	intrinsics.atomic_signal_fence(.Seq_Cst)
	local[1] = local[0] * 2
	intrinsics.atomic_thread_fence(.Seq_Cst)
	local[2] = local[1] + local[0]
	intrinsics.atomic_thread_fence(.Acq_Rel)
	intrinsics.atomic_signal_fence(.Acquire)

	sum := 0
	if intrinsics.atomic_load_explicit(&ready, .Relaxed) {
		intrinsics.atomic_thread_fence(.Acquire)
		for v in data do sum += v
	}
	return sum + int(local[0] + local[1] + local[2])
}

run_test(t, `atomic_fences_between_plain_memory_ops`, `
package main

@(static) data: [4]int
@(static) ready: bool

main :: proc() -> int {
	local: [3]u32
	for i in 0 ..< len(data) {
		data[i] = i * i + 1
	}
	intrinsics.atomic_thread_fence(.Release)
	intrinsics.atomic_store_explicit(&ready, true, .Relaxed)

	local[0] = 7
	intrinsics.atomic_signal_fence(.Seq_Cst)
	local[1] = local[0] * 2
	intrinsics.atomic_thread_fence(.Seq_Cst)
	local[2] = local[1] + local[0]
	intrinsics.atomic_thread_fence(.Acq_Rel)
	intrinsics.atomic_signal_fence(.Acquire)

	sum := 0
	if intrinsics.atomic_load_explicit(&ready, .Relaxed) {
		intrinsics.atomic_thread_fence(.Acquire)
		for v in data do sum += v
	}
	return sum + int(local[0] + local[1] + local[2])
}
`, main_())
}
@(test) atomic_ops_mixed_with_plain_loads_and_stores :: proc(t: ^testing.T) {



Pair :: struct {
	a, b: i32,
}

main_ :: proc() -> int {
	p: Pair
	p.a = 3
	p.b = 4
	before := p.a + p.b
	old := intrinsics.atomic_add(&p.a, 10)
	after := p.a
	p.a = 100
	swapped := intrinsics.atomic_exchange(&p.b, p.a)
	p.a += 1
	intrinsics.atomic_sub(&p.b, 1)
	loaded := intrinsics.atomic_load(&p.b)
	p.b = loaded * 2
	v, ok := intrinsics.atomic_compare_exchange_strong(&p.a, 101, p.b)
	final := intrinsics.atomic_load(&p.a)

	arr: [8]u8
	for i in 0 ..< len(arr) do arr[i] = u8(i)
	intrinsics.atomic_add(&arr[3], 0x40)
	arr[4] = arr[3] + 1
	intrinsics.atomic_store(&arr[5], arr[4] * 2)
	plain := int(arr[3]) + int(arr[4]) + int(arr[5])

	return int(before) * 1 + int(old) * 3 + int(after) * 5 + int(swapped) * 7 + int(loaded) * 11 + int(v) * 13 + int(ok) * 17 + int(final) * 19 + plain
}

run_test(t, `atomic_ops_mixed_with_plain_loads_and_stores`, `
package main

Pair :: struct {
	a, b: i32,
}

main :: proc() -> int {
	p: Pair
	p.a = 3
	p.b = 4
	before := p.a + p.b
	old := intrinsics.atomic_add(&p.a, 10)
	after := p.a
	p.a = 100
	swapped := intrinsics.atomic_exchange(&p.b, p.a)
	p.a += 1
	intrinsics.atomic_sub(&p.b, 1)
	loaded := intrinsics.atomic_load(&p.b)
	p.b = loaded * 2
	v, ok := intrinsics.atomic_compare_exchange_strong(&p.a, 101, p.b)
	final := intrinsics.atomic_load(&p.a)

	arr: [8]u8
	for i in 0 ..< len(arr) do arr[i] = u8(i)
	intrinsics.atomic_add(&arr[3], 0x40)
	arr[4] = arr[3] + 1
	intrinsics.atomic_store(&arr[5], arr[4] * 2)
	plain := int(arr[3]) + int(arr[4]) + int(arr[5])

	return int(before) * 1 + int(old) * 3 + int(after) * 5 + int(swapped) * 7 + int(loaded) * 11 + int(v) * 13 + int(ok) * 17 + int(final) * 19 + plain
}
`, main_())
}
@(test) atomic_ops_on_signed_narrow_fields_at_offsets :: proc(t: ^testing.T) {



Packed :: struct {
	pad: u8,
	b:   i8,
	h:   i16,
	w:   i32,
	q:   [4]u32,
}

main_ :: proc() -> int {
	p: Packed
	p.pad = 0x11
	intrinsics.atomic_store(&p.b, -5)
	intrinsics.atomic_store_explicit(&p.h, -0x1234, .Release)
	intrinsics.atomic_store_explicit(&p.w, -0x1234_5678, .Relaxed)

	sum := int(intrinsics.atomic_load(&p.b))
	sum += int(intrinsics.atomic_load_explicit(&p.h, .Acquire)) * 3
	sum += int(intrinsics.atomic_load_explicit(&p.w, .Relaxed)) * 5

	old, ok := intrinsics.atomic_compare_exchange_strong(&p.b, -5, -0x80)
	sum += int(old) * 7 + int(ok) * 11
	old2, ok2 := intrinsics.atomic_compare_exchange_strong_explicit(&p.h, -0x1234, 0x7fff, .Acquire, .Acquire)
	sum += int(old2) * 13 + int(ok2) * 17
	old3, ok3 := intrinsics.atomic_compare_exchange_strong(&p.h, -0x1234, 0)
	sum += int(old3) * 19 + int(ok3) * 23

	sum += int(intrinsics.atomic_add(&p.b, -1)) * 29
	sum += int(intrinsics.atomic_exchange_explicit(&p.h, -1, .Release)) * 31
	sum += int(intrinsics.atomic_sub(&p.w, 0x7fff_ffff))

	back := 2
	tail := ([^]u32)(&p.q[3])
	intrinsics.atomic_store(&tail[-back], 0xdead)
	sum += int(intrinsics.atomic_add(&tail[1 - back], 0x10))
	sum += int(intrinsics.atomic_load(&tail[-back]))

	return sum + int(p.b) + int(p.h) + int(p.w) + int(p.pad) + int(p.q[1]) + int(p.q[2])
}

run_test(t, `atomic_ops_on_signed_narrow_fields_at_offsets`, `
package main

Packed :: struct {
	pad: u8,
	b:   i8,
	h:   i16,
	w:   i32,
	q:   [4]u32,
}

main :: proc() -> int {
	p: Packed
	p.pad = 0x11
	intrinsics.atomic_store(&p.b, -5)
	intrinsics.atomic_store_explicit(&p.h, -0x1234, .Release)
	intrinsics.atomic_store_explicit(&p.w, -0x1234_5678, .Relaxed)

	sum := int(intrinsics.atomic_load(&p.b))
	sum += int(intrinsics.atomic_load_explicit(&p.h, .Acquire)) * 3
	sum += int(intrinsics.atomic_load_explicit(&p.w, .Relaxed)) * 5

	old, ok := intrinsics.atomic_compare_exchange_strong(&p.b, -5, -0x80)
	sum += int(old) * 7 + int(ok) * 11
	old2, ok2 := intrinsics.atomic_compare_exchange_strong_explicit(&p.h, -0x1234, 0x7fff, .Acquire, .Acquire)
	sum += int(old2) * 13 + int(ok2) * 17
	old3, ok3 := intrinsics.atomic_compare_exchange_strong(&p.h, -0x1234, 0)
	sum += int(old3) * 19 + int(ok3) * 23

	sum += int(intrinsics.atomic_add(&p.b, -1)) * 29
	sum += int(intrinsics.atomic_exchange_explicit(&p.h, -1, .Release)) * 31
	sum += int(intrinsics.atomic_sub(&p.w, 0x7fff_ffff))

	back := 2
	tail := ([^]u32)(&p.q[3])
	intrinsics.atomic_store(&tail[-back], 0xdead)
	sum += int(intrinsics.atomic_add(&tail[1 - back], 0x10))
	sum += int(intrinsics.atomic_load(&tail[-back]))

	return sum + int(p.b) + int(p.h) + int(p.w) + int(p.pad) + int(p.q[1]) + int(p.q[2])
}
`, main_())
}
@(test) thread_local_scalars_load_store_and_address :: proc(t: ^testing.T) {



@(thread_local) counter: u32
@(thread_local) wide: u64
@(thread_local) small: u8
@(thread_local) half: i16
@(thread_local) slots: [8]u16

bump :: proc(p: ^u32, by: u32) {
	p^ += by
}

main_ :: proc() -> int {
	wide = 0x1122_3344_5566_7788
	small = 0x7f
	half = -0x1234
	for i in 0 ..< 8 {
		slots[i] = u16(i * 3)
		counter += u32(i)
	}
	bump(&counter, 0x10)
	idx := int(counter) % 8
	p := &slots[idx]
	p^ += 0x100
	small += 1
	half -= 1
	wide ~= 0xff
	return int(counter) + int(slots[idx]) + int(small) + int(half) + int(wide & 0xffff)
}

run_test(t, `thread_local_scalars_load_store_and_address`, `
package main

@(thread_local) counter: u32
@(thread_local) wide: u64
@(thread_local) small: u8
@(thread_local) half: i16
@(thread_local) slots: [8]u16

bump :: proc(p: ^u32, by: u32) {
	p^ += by
}

main :: proc() -> int {
	wide = 0x1122_3344_5566_7788
	small = 0x7f
	half = -0x1234
	for i in 0 ..< 8 {
		slots[i] = u16(i * 3)
		counter += u32(i)
	}
	bump(&counter, 0x10)
	idx := int(counter) % 8
	p := &slots[idx]
	p^ += 0x100
	small += 1
	half -= 1
	wide ~= 0xff
	return int(counter) + int(slots[idx]) + int(small) + int(half) + int(wide & 0xffff)
}
`, main_())
}
@(test) thread_local_struct_through_pointers_inside_loops :: proc(t: ^testing.T) {



Acc :: struct {
	sum:   i64,
	count: i32,
	flag:  bool,
}

@(thread_local) acc: Acc
@(thread_local) seen: [32]i32
@(static) plain: Acc

record :: proc(a: ^Acc, v: i64) {
	a.sum += v
	a.count += 1
}

main_ :: proc() -> int {
	acc.sum = -5
	for i in 0 ..< 32 {
		seen[(i * 7) % 32] += i32(i)
		record(&acc, i64(i))
		record(&plain, 1)
		if acc.sum > 100 do acc.flag = true
	}
	total := acc.sum + i64(acc.count) + plain.sum
	for i in 0 ..< 32 do total += i64(seen[i]) * i64(i)
	if acc.flag do total += 0x1000
	return int(total % 0xffff)
}

run_test(t, `thread_local_struct_through_pointers_inside_loops`, `
package main

Acc :: struct {
	sum:   i64,
	count: i32,
	flag:  bool,
}

@(thread_local) acc: Acc
@(thread_local) seen: [32]i32
@(static) plain: Acc

record :: proc(a: ^Acc, v: i64) {
	a.sum += v
	a.count += 1
}

main :: proc() -> int {
	acc.sum = -5
	for i in 0 ..< 32 {
		seen[(i * 7) % 32] += i32(i)
		record(&acc, i64(i))
		record(&plain, 1)
		if acc.sum > 100 do acc.flag = true
	}
	total := acc.sum + i64(acc.count) + plain.sum
	for i in 0 ..< 32 do total += i64(seen[i]) * i64(i)
	if acc.flag do total += 0x1000
	return int(total % 0xffff)
}
`, main_())
}
@(test) volatile_load_and_store_of_every_width :: proc(t: ^testing.T) {



@(static) g8: i8
@(static) g16: u16
@(static) g32: i32
@(static) g64: u64
@(static) gf32: f32
@(static) gf64: f64

main_ :: proc() -> int {
	a8: u8
	a16: i16
	a32: u32
	a64: i64
	af32: f32
	af64: f64
	ab: bool

	intrinsics.volatile_store(&a8, 0xa5)
	intrinsics.volatile_store(&a16, -0x1234)
	intrinsics.volatile_store(&a32, 0xdead_beef)
	intrinsics.volatile_store(&a64, -0x0123_4567_89ab_cdef)
	intrinsics.volatile_store(&af32, 1.5)
	intrinsics.volatile_store(&af64, -2.25)
	intrinsics.volatile_store(&ab, true)
	intrinsics.volatile_store(&g8, -0x5a)
	intrinsics.volatile_store(&g16, 0xbeef)
	intrinsics.volatile_store(&g32, -0x7654_3210)
	intrinsics.volatile_store(&g64, 0xfedc_ba98_7654_3210)
	intrinsics.volatile_store(&gf32, 0.75)
	intrinsics.volatile_store(&gf64, 1e10)

	sum := i64(intrinsics.volatile_load(&a8))
	sum += i64(intrinsics.volatile_load(&a16))
	sum += i64(intrinsics.volatile_load(&a32))
	sum ~= intrinsics.volatile_load(&a64)
	sum += i64(intrinsics.volatile_load(&af32) * 4)
	sum += i64(intrinsics.volatile_load(&af64) * 4)
	if intrinsics.volatile_load(&ab) do sum += 0x100
	sum += i64(intrinsics.volatile_load(&g8)) << 8
	sum += i64(intrinsics.volatile_load(&g16)) << 4
	sum += i64(intrinsics.volatile_load(&g32))
	sum ~= i64(intrinsics.volatile_load(&g64))
	sum += i64(intrinsics.volatile_load(&gf32) * 8)
	sum += i64(intrinsics.volatile_load(&gf64) / 1e6)
	return int(sum % 0xffff_fff1)
}

run_test(t, `volatile_load_and_store_of_every_width`, `
package main

@(static) g8: i8
@(static) g16: u16
@(static) g32: i32
@(static) g64: u64
@(static) gf32: f32
@(static) gf64: f64

main :: proc() -> int {
	a8: u8
	a16: i16
	a32: u32
	a64: i64
	af32: f32
	af64: f64
	ab: bool

	intrinsics.volatile_store(&a8, 0xa5)
	intrinsics.volatile_store(&a16, -0x1234)
	intrinsics.volatile_store(&a32, 0xdead_beef)
	intrinsics.volatile_store(&a64, -0x0123_4567_89ab_cdef)
	intrinsics.volatile_store(&af32, 1.5)
	intrinsics.volatile_store(&af64, -2.25)
	intrinsics.volatile_store(&ab, true)
	intrinsics.volatile_store(&g8, -0x5a)
	intrinsics.volatile_store(&g16, 0xbeef)
	intrinsics.volatile_store(&g32, -0x7654_3210)
	intrinsics.volatile_store(&g64, 0xfedc_ba98_7654_3210)
	intrinsics.volatile_store(&gf32, 0.75)
	intrinsics.volatile_store(&gf64, 1e10)

	sum := i64(intrinsics.volatile_load(&a8))
	sum += i64(intrinsics.volatile_load(&a16))
	sum += i64(intrinsics.volatile_load(&a32))
	sum ~= intrinsics.volatile_load(&a64)
	sum += i64(intrinsics.volatile_load(&af32) * 4)
	sum += i64(intrinsics.volatile_load(&af64) * 4)
	if intrinsics.volatile_load(&ab) do sum += 0x100
	sum += i64(intrinsics.volatile_load(&g8)) << 8
	sum += i64(intrinsics.volatile_load(&g16)) << 4
	sum += i64(intrinsics.volatile_load(&g32))
	sum ~= i64(intrinsics.volatile_load(&g64))
	sum += i64(intrinsics.volatile_load(&gf32) * 8)
	sum += i64(intrinsics.volatile_load(&gf64) / 1e6)
	return int(sum % 0xffff_fff1)
}
`, main_())
}
@(test) volatile_accesses_of_the_same_address_are_not_merged :: proc(t: ^testing.T) {



@(static) port: u32
@(static) wide: u64

main_ :: proc() -> int {
	intrinsics.volatile_store(&port, 1)
	intrinsics.volatile_store(&port, 2)
	intrinsics.volatile_store(&port, 3)
	a := intrinsics.volatile_load(&port)
	b := intrinsics.volatile_load(&port)
	c := intrinsics.volatile_load(&port)

	x: u16 = 7
	intrinsics.volatile_store(&x, 8)
	intrinsics.volatile_store(&x, 8)
	d := intrinsics.volatile_load(&x)
	e := intrinsics.volatile_load(&x)

	intrinsics.volatile_store(&wide, 0x1111_2222_3333_4444)
	_ = intrinsics.volatile_load(&wide)
	intrinsics.volatile_store(&wide, 0x5555_6666_7777_8888)
	f := intrinsics.volatile_load(&wide)
	return int(a + b * 3 + c * 5) + int(d) * int(e) + int(f >> 48)
}

run_test(t, `volatile_accesses_of_the_same_address_are_not_merged`, `
package main

@(static) port: u32
@(static) wide: u64

main :: proc() -> int {
	intrinsics.volatile_store(&port, 1)
	intrinsics.volatile_store(&port, 2)
	intrinsics.volatile_store(&port, 3)
	a := intrinsics.volatile_load(&port)
	b := intrinsics.volatile_load(&port)
	c := intrinsics.volatile_load(&port)

	x: u16 = 7
	intrinsics.volatile_store(&x, 8)
	intrinsics.volatile_store(&x, 8)
	d := intrinsics.volatile_load(&x)
	e := intrinsics.volatile_load(&x)

	intrinsics.volatile_store(&wide, 0x1111_2222_3333_4444)
	_ = intrinsics.volatile_load(&wide)
	intrinsics.volatile_store(&wide, 0x5555_6666_7777_8888)
	f := intrinsics.volatile_load(&wide)
	return int(a + b * 3 + c * 5) + int(d) * int(e) + int(f >> 48)
}
`, main_())
}
@(test) volatile_ops_inside_bounded_loops :: proc(t: ^testing.T) {



@(static) counter: int

main_ :: proc() -> int {
	buf: [16]u32
	sum: u32
	for i in 0 ..< len(buf) {
		intrinsics.volatile_store(&buf[i], u32(i) * 3 + 1)
		sum += intrinsics.volatile_load(&buf[i])
	}

	for _ in 0 ..< 10 {
		intrinsics.volatile_store(&counter, intrinsics.volatile_load(&counter) + 2)
	}

	poll := 0
	for i in 0 ..< 8 {
		poll += int(intrinsics.volatile_load(&buf[3]))
		if i == 5 do intrinsics.volatile_store(&buf[3], 100)
	}

	return int(sum) + counter * 0x100 + poll * 0x10000
}

run_test(t, `volatile_ops_inside_bounded_loops`, `
package main

@(static) counter: int

main :: proc() -> int {
	buf: [16]u32
	sum: u32
	for i in 0 ..< len(buf) {
		intrinsics.volatile_store(&buf[i], u32(i) * 3 + 1)
		sum += intrinsics.volatile_load(&buf[i])
	}

	for _ in 0 ..< 10 {
		intrinsics.volatile_store(&counter, intrinsics.volatile_load(&counter) + 2)
	}

	poll := 0
	for i in 0 ..< 8 {
		poll += int(intrinsics.volatile_load(&buf[3]))
		if i == 5 do intrinsics.volatile_store(&buf[3], 100)
	}

	return int(sum) + counter * 0x100 + poll * 0x10000
}
`, main_())
}
@(test) loop_stores_are_not_turned_into_memset_or_memcpy_around_volatile_ops :: proc(t: ^testing.T) {



@(static) sink: i64

main_ :: proc() -> int {
	a: [17]u8
	for i in 0 ..< len(a) do a[i] = u8(i + 1)
	sum := 0
	for i in 0 ..< 16 {
		a[i] = 0
		sum += int(intrinsics.volatile_load(&a[i + 1]))
	}

	b: [9]i64
	for i in 0 ..< len(b) do b[i] = i64(i) * 0x10
	for i in 0 ..< 8 {
		b[i] = 0
		intrinsics.volatile_store(&sink, intrinsics.volatile_load(&sink) + b[i + 1])
	}

	c: [9]u32
	d: [9]u32
	for i in 0 ..< len(d) do d[i] = u32(i) + 0x40
	for i in 0 ..< 8 {
		c[i] = d[i]
		intrinsics.volatile_store(&d[i + 1], c[i] + 1)
	}
	return sum + int(sink) * 0x100 + int(c[7]) * 0x10000
}

run_test(t, `loop_stores_are_not_turned_into_memset_or_memcpy_around_volatile_ops`, `
package main

@(static) sink: i64

main :: proc() -> int {
	a: [17]u8
	for i in 0 ..< len(a) do a[i] = u8(i + 1)
	sum := 0
	for i in 0 ..< 16 {
		a[i] = 0
		sum += int(intrinsics.volatile_load(&a[i + 1]))
	}

	b: [9]i64
	for i in 0 ..< len(b) do b[i] = i64(i) * 0x10
	for i in 0 ..< 8 {
		b[i] = 0
		intrinsics.volatile_store(&sink, intrinsics.volatile_load(&sink) + b[i + 1])
	}

	c: [9]u32
	d: [9]u32
	for i in 0 ..< len(d) do d[i] = u32(i) + 0x40
	for i in 0 ..< 8 {
		c[i] = d[i]
		intrinsics.volatile_store(&d[i + 1], c[i] + 1)
	}
	return sum + int(sink) * 0x100 + int(c[7]) * 0x10000
}
`, main_())
}
@(test) volatile_ops_through_pointers_and_fields :: proc(t: ^testing.T) {



Regs :: struct {
	ctrl:   u8,
	status: i16,
	data:   u32,
	addr:   uintptr,
	scale:  f32,
	acc:    f64,
}

Bank :: struct {
	regs: [3]Regs,
	tag:  i8,
}

poke :: proc(r: ^Regs, v: u32) {
	intrinsics.volatile_store(&r.ctrl, u8(v))
	intrinsics.volatile_store(&r.status, i16(v) - 0x100)
	intrinsics.volatile_store(&r.data, v * 0x10001)
	intrinsics.volatile_store(&r.addr, uintptr(v) << 32)
	intrinsics.volatile_store(&r.scale, f32(v) * 0.5)
	intrinsics.volatile_store(&r.acc, f64(v) + 0.25)
}

peek :: proc(r: ^Regs) -> u64 {
	s := u64(intrinsics.volatile_load(&r.ctrl))
	s += u64(i64(intrinsics.volatile_load(&r.status)))
	s ~= u64(intrinsics.volatile_load(&r.data))
	s += u64(intrinsics.volatile_load(&r.addr)) >> 16
	s += u64(intrinsics.volatile_load(&r.scale) * 2)
	s += u64(intrinsics.volatile_load(&r.acc) * 4)
	return s
}

main_ :: proc() -> int {
	bank: Bank
	for i in 0 ..< len(bank.regs) {
		poke(&bank.regs[i], u32(i) * 0x31 + 7)
	}
	intrinsics.volatile_store(&bank.tag, -3)

	p := &bank.regs[1]
	pp := &p
	intrinsics.volatile_store(&pp^.data, 0xcafe)

	total: u64
	for i in 0 ..< len(bank.regs) do total += peek(&bank.regs[i])

	s := bank.regs[:]
	idx := len(s) - 1
	intrinsics.volatile_store(&s[idx].ctrl, intrinsics.volatile_load(&s[0].ctrl) + 1)
	total += u64(s[idx].ctrl)
	total += u64(i64(intrinsics.volatile_load(&bank.tag)))

	q := intrinsics.volatile_load(pp)
	total += u64(intrinsics.volatile_load(&q.data))
	return int(total % 0xffff_fff1)
}

run_test(t, `volatile_ops_through_pointers_and_fields`, `
package main

Regs :: struct {
	ctrl:   u8,
	status: i16,
	data:   u32,
	addr:   uintptr,
	scale:  f32,
	acc:    f64,
}

Bank :: struct {
	regs: [3]Regs,
	tag:  i8,
}

poke :: proc(r: ^Regs, v: u32) {
	intrinsics.volatile_store(&r.ctrl, u8(v))
	intrinsics.volatile_store(&r.status, i16(v) - 0x100)
	intrinsics.volatile_store(&r.data, v * 0x10001)
	intrinsics.volatile_store(&r.addr, uintptr(v) << 32)
	intrinsics.volatile_store(&r.scale, f32(v) * 0.5)
	intrinsics.volatile_store(&r.acc, f64(v) + 0.25)
}

peek :: proc(r: ^Regs) -> u64 {
	s := u64(intrinsics.volatile_load(&r.ctrl))
	s += u64(i64(intrinsics.volatile_load(&r.status)))
	s ~= u64(intrinsics.volatile_load(&r.data))
	s += u64(intrinsics.volatile_load(&r.addr)) >> 16
	s += u64(intrinsics.volatile_load(&r.scale) * 2)
	s += u64(intrinsics.volatile_load(&r.acc) * 4)
	return s
}

main :: proc() -> int {
	bank: Bank
	for i in 0 ..< len(bank.regs) {
		poke(&bank.regs[i], u32(i) * 0x31 + 7)
	}
	intrinsics.volatile_store(&bank.tag, -3)

	p := &bank.regs[1]
	pp := &p
	intrinsics.volatile_store(&pp^.data, 0xcafe)

	total: u64
	for i in 0 ..< len(bank.regs) do total += peek(&bank.regs[i])

	s := bank.regs[:]
	idx := len(s) - 1
	intrinsics.volatile_store(&s[idx].ctrl, intrinsics.volatile_load(&s[0].ctrl) + 1)
	total += u64(s[idx].ctrl)
	total += u64(i64(intrinsics.volatile_load(&bank.tag)))

	q := intrinsics.volatile_load(pp)
	total += u64(intrinsics.volatile_load(&q.data))
	return int(total % 0xffff_fff1)
}
`, main_())
}
@(test) volatile_ops_mixed_with_plain_loads_and_stores :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	x: int = 1
	intrinsics.volatile_store(&x, 2)
	a := x

	x = 7
	b := intrinsics.volatile_load(&x)

	x = 10
	c := intrinsics.volatile_load(&x)
	x = 11
	d := x

	arr: [4]u16
	arr[1] = 0x10
	intrinsics.volatile_store(&arr[1], 0x20)
	arr[2] = arr[1] + 1
	intrinsics.volatile_store(&arr[3], arr[2])
	arr[1] = 5
	e := intrinsics.volatile_load(&arr[3]) + intrinsics.volatile_load(&arr[1])

	y: u32 = 0xff
	p := &y
	p^ = 0x100
	intrinsics.volatile_store(p, p^ + 1)
	p^ += 1
	f := intrinsics.volatile_load(&y)
	return a + b * 0x10 + c * 0x100 + d * 0x1000 + int(e) * 0x10000 + int(f) * 0x1000000
}

run_test(t, `volatile_ops_mixed_with_plain_loads_and_stores`, `
package main

main :: proc() -> int {
	x: int = 1
	intrinsics.volatile_store(&x, 2)
	a := x

	x = 7
	b := intrinsics.volatile_load(&x)

	x = 10
	c := intrinsics.volatile_load(&x)
	x = 11
	d := x

	arr: [4]u16
	arr[1] = 0x10
	intrinsics.volatile_store(&arr[1], 0x20)
	arr[2] = arr[1] + 1
	intrinsics.volatile_store(&arr[3], arr[2])
	arr[1] = 5
	e := intrinsics.volatile_load(&arr[3]) + intrinsics.volatile_load(&arr[1])

	y: u32 = 0xff
	p := &y
	p^ = 0x100
	intrinsics.volatile_store(p, p^ + 1)
	p^ += 1
	f := intrinsics.volatile_load(&y)
	return a + b * 0x10 + c * 0x100 + d * 0x1000 + int(e) * 0x10000 + int(f) * 0x1000000
}
`, main_())
}
@(test) conditional_volatile_ops_are_not_speculated :: proc(t: ^testing.T) {



@(static) hits: int

touch :: proc(p: ^int, enabled: bool) -> int {
	if enabled {
		return intrinsics.volatile_load(p)
	}
	return -1
}

main_ :: proc() -> int {
	x := 41
	sum := touch(&x, true)
	sum += touch(nil, false)
	q: ^int
	if sum > 100 do q = &x
	for i in 0 ..< 4 {
		if q != nil do intrinsics.volatile_store(q, i)
		if i % 2 == 0 do intrinsics.volatile_store(&hits, intrinsics.volatile_load(&hits) + 1)
	}
	return sum + hits * 0x100 + x * 0x10000
}

run_test(t, `conditional_volatile_ops_are_not_speculated`, `
package main

@(static) hits: int

touch :: proc(p: ^int, enabled: bool) -> int {
	if enabled {
		return intrinsics.volatile_load(p)
	}
	return -1
}

main :: proc() -> int {
	x := 41
	sum := touch(&x, true)
	sum += touch(nil, false)
	q: ^int
	if sum > 100 do q = &x
	for i in 0 ..< 4 {
		if q != nil do intrinsics.volatile_store(q, i)
		if i % 2 == 0 do intrinsics.volatile_store(&hits, intrinsics.volatile_load(&hits) + 1)
	}
	return sum + hits * 0x100 + x * 0x10000
}
`, main_())
}
@(test) sccp_extension_ranges :: proc(t: ^testing.T) {



check :: proc(x: u16, y: u8, z: i8, big: int) -> int {
	w := int(x)
	r := 0
	if w >= 0 do r += 1
	if 0 <= w do r += 2
	if uint(w) < 0x1_0000 do r += 4
	if int(y) <= 0xff do r += 8
	if i32(z) >= -0x80 && i32(z) < 0x80 do r += 0x10
	if u32(u8(z)) <= 0xff do r += 0x20
	if u32(z) > 0x7f do r += 0x40
	if u16(big) == 0x1234 do r += 0x80
	if i16(i8(big)) < 0 do r += 0x100
	return r + w + int(y)
}

main_ :: proc() -> int {
	@(static) xs := [3]u16{0, 0x7fff, 0xffff}
	@(static) zs := [3]i8{-0x80, -1, 0x7f}
	r := 0
	for i in 0 ..< 3 {
		r = r * 7 + check(xs[i], u8(xs[i] >> 4), zs[i], 0x5_1234 + int(zs[i]))
	}
	return r % 0xffff
}

run_test(t, `sccp_extension_ranges`, `
package main

check :: proc(x: u16, y: u8, z: i8, big: int) -> int {
	w := int(x)
	r := 0
	if w >= 0 do r += 1
	if 0 <= w do r += 2
	if uint(w) < 0x1_0000 do r += 4
	if int(y) <= 0xff do r += 8
	if i32(z) >= -0x80 && i32(z) < 0x80 do r += 0x10
	if u32(u8(z)) <= 0xff do r += 0x20
	if u32(z) > 0x7f do r += 0x40
	if u16(big) == 0x1234 do r += 0x80
	if i16(i8(big)) < 0 do r += 0x100
	return r + w + int(y)
}

main :: proc() -> int {
	@(static) xs := [3]u16{0, 0x7fff, 0xffff}
	@(static) zs := [3]i8{-0x80, -1, 0x7f}
	r := 0
	for i in 0 ..< 3 {
		r = r * 7 + check(xs[i], u8(xs[i] >> 4), zs[i], 0x5_1234 + int(zs[i]))
	}
	return r % 0xffff
}
`, main_())
}
@(test) folded_load_is_not_moved_into_the_loop_below_a_store :: proc(t: ^testing.T) {



run :: proc(p: ^[8]int, n: int) -> int {
	y0 := n - p[0]
	y1 := n - p[1]
	y2 := n - p[2]
	y3 := n - p[3]
	y4 := n - p[4]
	y5 := n - p[5]
	y6 := n - p[6]
	y7 := n - p[7]
	a, b, c, d, e, f, g, h: int = 1, 2, 3, 4, 5, 6, 7, 8
	for it in 0 ..< n {
		p[it & 7] = it * 0x100
		a = a * 3 + y0
		b = b * 5 + a + y1
		c = c * 7 + b + y2
		d = d * 3 + c + y3
		e = e * 5 + d + y4
		f = f * 7 + e + y5
		g = g * 3 + f + y6
		h = h * 5 + g + y7
	}
	return a ~ b ~ c ~ d ~ e ~ f ~ g ~ h
}

main_ :: proc() -> int {
	@(static) arr: [8]int
	for i in 0 ..< 8 do arr[i] = i * 0x11 + 3
	return run(&arr, 11) & 0x7f
}

run_test(t, `folded_load_is_not_moved_into_the_loop_below_a_store`, `
package main

run :: proc(p: ^[8]int, n: int) -> int {
	y0 := n - p[0]
	y1 := n - p[1]
	y2 := n - p[2]
	y3 := n - p[3]
	y4 := n - p[4]
	y5 := n - p[5]
	y6 := n - p[6]
	y7 := n - p[7]
	a, b, c, d, e, f, g, h: int = 1, 2, 3, 4, 5, 6, 7, 8
	for it in 0 ..< n {
		p[it & 7] = it * 0x100
		a = a * 3 + y0
		b = b * 5 + a + y1
		c = c * 7 + b + y2
		d = d * 3 + c + y3
		e = e * 5 + d + y4
		f = f * 7 + e + y5
		g = g * 3 + f + y6
		h = h * 5 + g + y7
	}
	return a ~ b ~ c ~ d ~ e ~ f ~ g ~ h
}

main :: proc() -> int {
	@(static) arr: [8]int
	for i in 0 ..< 8 do arr[i] = i * 0x11 + 3
	return run(&arr, 11) & 0x7f
}
`, main_())
}
@(test) simd_word_lanes_compare_whole_words :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	a: [8]u16 = {0x102, 0x201, 0x102, 0x102, 0x7, 0x102, 0x0, 0x302}
	n: u16 = 0x102
	v := transmute(#simd[8]u16)a
	m := intrinsics.simd_lanes_eq(v, (#simd[8]u16)(n))
	return int(transmute(u8)intrinsics.simd_extract_lsbs(m))
}

run_test(t, `simd_word_lanes_compare_whole_words`, `
package main

main :: proc() -> int {
	a: [8]u16 = {0x102, 0x201, 0x102, 0x102, 0x7, 0x102, 0x0, 0x302}
	n: u16 = 0x102
	v := transmute(#simd[8]u16)a
	m := intrinsics.simd_lanes_eq(v, (#simd[8]u16)(n))
	return int(transmute(u8)intrinsics.simd_extract_lsbs(m))
}
`, main_())
}
@(test) simd_dword_lanes_compare_whole_dwords :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	a: [4]u32 = {0x10002, 0x20002, 0x10002, 0x10003}
	n: u32 = 0x10002
	v := transmute(#simd[4]u32)a
	m := intrinsics.simd_lanes_eq(v, (#simd[4]u32)(n))
	return int(transmute(u8)intrinsics.simd_extract_lsbs(m))
}

run_test(t, `simd_dword_lanes_compare_whole_dwords`, `
package main

main :: proc() -> int {
	a: [4]u32 = {0x10002, 0x20002, 0x10002, 0x10003}
	n: u32 = 0x10002
	v := transmute(#simd[4]u32)a
	m := intrinsics.simd_lanes_eq(v, (#simd[4]u32)(n))
	return int(transmute(u8)intrinsics.simd_extract_lsbs(m))
}
`, main_())
}
@(test) simd_qword_lanes_compare_whole_qwords :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	a: [2]u64 = {0x1_0000_0002, 0x2_0000_0002}
	b: [2]u64 = {0x2_0000_0002, 0x2_0000_0002}
	m := intrinsics.simd_lanes_eq(transmute(#simd[2]u64)a, transmute(#simd[2]u64)b)
	return int(transmute(u8)intrinsics.simd_extract_lsbs(m))
}

run_test(t, `simd_qword_lanes_compare_whole_qwords`, `
package main

main :: proc() -> int {
	a: [2]u64 = {0x1_0000_0002, 0x2_0000_0002}
	b: [2]u64 = {0x2_0000_0002, 0x2_0000_0002}
	m := intrinsics.simd_lanes_eq(transmute(#simd[2]u64)a, transmute(#simd[2]u64)b)
	return int(transmute(u8)intrinsics.simd_extract_lsbs(m))
}
`, main_())
}
@(test) simd_byte_compare_mask_extracted_as_wider_lanes :: proc(t: ^testing.T) {



main_ :: proc() -> int {
	a: [16]u8 = {1, 2, 1, 9, 9, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0}
	m := intrinsics.simd_lanes_eq(transmute(#simd[16]u8)a, (#simd[16]u8)(1))
	words := int(transmute(u8)intrinsics.simd_extract_lsbs(transmute(#simd[8]u16)m))
	dwords := int(transmute(u8)intrinsics.simd_extract_lsbs(transmute(#simd[4]u32)m))
	return words + dwords * 0x100
}

run_test(t, `simd_byte_compare_mask_extracted_as_wider_lanes`, `
package main

main :: proc() -> int {
	a: [16]u8 = {1, 2, 1, 9, 9, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0}
	m := intrinsics.simd_lanes_eq(transmute(#simd[16]u8)a, (#simd[16]u8)(1))
	words := int(transmute(u8)intrinsics.simd_extract_lsbs(transmute(#simd[8]u16)m))
	dwords := int(transmute(u8)intrinsics.simd_extract_lsbs(transmute(#simd[4]u32)m))
	return words + dwords * 0x100
}
`, main_())
}
@(test) simd_arithmetic_on_vectors_at_odd_offsets :: proc(t: ^testing.T) {



V :: #simd[16]u8

S :: struct {
	pad: u8,
	a:   [16]u8,
	b:   [16]u8,
}

run :: proc(s: ^S) -> int {
	x := transmute(V)s.a
	y := transmute(V)s.b
	z := x + y
	w := z ~ x
	m := intrinsics.simd_lanes_eq(z, (V)(0x10))
	r := int(transmute(u16)intrinsics.simd_extract_lsbs(m))
	r = r * 0x100 + int(intrinsics.simd_reduce_add_bisect(z))
	r = r * 0x100 + int(intrinsics.simd_reduce_add_bisect(w))
	return r
}

main_ :: proc() -> int {
	s: S
	for i in 0 ..< 16 {
		s.a[i] = u8(i)
		s.b[i] = u8(i * 3)
	}
	return run(&s)
}

run_test(t, `simd_arithmetic_on_vectors_at_odd_offsets`, `
package main

V :: #simd[16]u8

S :: struct {
	pad: u8,
	a:   [16]u8,
	b:   [16]u8,
}

run :: proc(s: ^S) -> int {
	x := transmute(V)s.a
	y := transmute(V)s.b
	z := x + y
	w := z ~ x
	m := intrinsics.simd_lanes_eq(z, (V)(0x10))
	r := int(transmute(u16)intrinsics.simd_extract_lsbs(m))
	r = r * 0x100 + int(intrinsics.simd_reduce_add_bisect(z))
	r = r * 0x100 + int(intrinsics.simd_reduce_add_bisect(w))
	return r
}

main :: proc() -> int {
	s: S
	for i in 0 ..< 16 {
		s.a[i] = u8(i)
		s.b[i] = u8(i * 3)
	}
	return run(&s)
}
`, main_())
}
@(test) commutative_mul_hi_keeps_its_rax_operand_in_place :: proc(t: ^testing.T) {



mix :: proc(p, q, r: ^u64) {
	x := p^
	r^ = x
	q^ = intrinsics.fixed_point_mul(x, 0xabcc77118461cefd, 64)
}

main_ :: proc() -> int {
	vals := [3]u64{0x5543df729c000, 0x1234_5678_9abc, 0xffff_ffff_ffff}
	r := 0
	for &v in vals {
		h, c: u64
		mix(&v, &h, &c)
		r = r * 31 + int(h & 0xffff) + int(c & 0xff)
	}
	return r
}

run_test(t, `commutative_mul_hi_keeps_its_rax_operand_in_place`, `
package main

mix :: proc(p, q, r: ^u64) {
	x := p^
	r^ = x
	q^ = intrinsics.fixed_point_mul(x, 0xabcc77118461cefd, 64)
}

main :: proc() -> int {
	vals := [3]u64{0x5543df729c000, 0x1234_5678_9abc, 0xffff_ffff_ffff}
	r := 0
	for &v in vals {
		h, c: u64
		mix(&v, &h, &c)
		r = r * 31 + int(h & 0xffff) + int(c & 0xff)
	}
	return r
}
`, main_())
}
@(test) fuzz_0092546c2ab7b49f :: proc(t: ^testing.T) {
run_test(t, "fuzz_0092546c2ab7b49f", string(#load("../fuzz/crashes/0092546c2ab7b49f.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_00f1be4a1ea4c499 :: proc(t: ^testing.T) {
run_test(t, "fuzz_00f1be4a1ea4c499", string(#load("../fuzz/crashes/00f1be4a1ea4c499.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_0203aad88c140351 :: proc(t: ^testing.T) {
run_test(t, "fuzz_0203aad88c140351", string(#load("../fuzz/crashes/0203aad88c140351.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_020e7d7b509381a0 :: proc(t: ^testing.T) {
run_test(t, "fuzz_020e7d7b509381a0", string(#load("../fuzz/crashes/020e7d7b509381a0.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_02673e56f2159a4e :: proc(t: ^testing.T) {
run_test(t, "fuzz_02673e56f2159a4e", string(#load("../fuzz/crashes/02673e56f2159a4e.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_0300bc5a94ebd3af :: proc(t: ^testing.T) {
run_test(t, "fuzz_0300bc5a94ebd3af", string(#load("../fuzz/crashes/0300bc5a94ebd3af.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_044a9f73f8db9d13 :: proc(t: ^testing.T) {
run_test(t, "fuzz_044a9f73f8db9d13", string(#load("../fuzz/crashes/044a9f73f8db9d13.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_048509bec2ef3bb9 :: proc(t: ^testing.T) {
run_test(t, "fuzz_048509bec2ef3bb9", string(#load("../fuzz/crashes/048509bec2ef3bb9.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_0639bf08564343ff :: proc(t: ^testing.T) {
run_test(t, "fuzz_0639bf08564343ff", string(#load("../fuzz/crashes/0639bf08564343ff.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_068fc5df76c88f61 :: proc(t: ^testing.T) {
run_test(t, "fuzz_068fc5df76c88f61", string(#load("../fuzz/crashes/068fc5df76c88f61.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_069a251c71fc3043 :: proc(t: ^testing.T) {
run_test(t, "fuzz_069a251c71fc3043", string(#load("../fuzz/crashes/069a251c71fc3043.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_0721e65acd7c7baa :: proc(t: ^testing.T) {
run_test(t, "fuzz_0721e65acd7c7baa", string(#load("../fuzz/crashes/0721e65acd7c7baa.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_076e66b03bf6584e :: proc(t: ^testing.T) {
run_test(t, "fuzz_076e66b03bf6584e", string(#load("../fuzz/crashes/076e66b03bf6584e.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_081d97c336cd27bb :: proc(t: ^testing.T) {
run_test(t, "fuzz_081d97c336cd27bb", string(#load("../fuzz/crashes/081d97c336cd27bb.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_088773ea2bbe5965 :: proc(t: ^testing.T) {
run_test(t, "fuzz_088773ea2bbe5965", string(#load("../fuzz/crashes/088773ea2bbe5965.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_088bf8698eb2da5a :: proc(t: ^testing.T) {
run_test(t, "fuzz_088bf8698eb2da5a", string(#load("../fuzz/crashes/088bf8698eb2da5a.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_08960d11e8c26acb :: proc(t: ^testing.T) {
run_test(t, "fuzz_08960d11e8c26acb", string(#load("../fuzz/crashes/08960d11e8c26acb.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_09a19b37d950fc2e :: proc(t: ^testing.T) {
run_test(t, "fuzz_09a19b37d950fc2e", string(#load("../fuzz/crashes/09a19b37d950fc2e.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_0a3c7f02d65f8033 :: proc(t: ^testing.T) {
run_test(t, "fuzz_0a3c7f02d65f8033", string(#load("../fuzz/crashes/0a3c7f02d65f8033.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_0c008bb460b13098 :: proc(t: ^testing.T) {
run_test(t, "fuzz_0c008bb460b13098", string(#load("../fuzz/crashes/0c008bb460b13098.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_0c29003c756e499f :: proc(t: ^testing.T) {
run_test(t, "fuzz_0c29003c756e499f", string(#load("../fuzz/crashes/0c29003c756e499f.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_0da73fc427a77604 :: proc(t: ^testing.T) {
run_test(t, "fuzz_0da73fc427a77604", string(#load("../fuzz/crashes/0da73fc427a77604.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_0e1349de81e29ee5 :: proc(t: ^testing.T) {
run_test(t, "fuzz_0e1349de81e29ee5", string(#load("../fuzz/crashes/0e1349de81e29ee5.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_0e663438dc44ecbf :: proc(t: ^testing.T) {
run_test(t, "fuzz_0e663438dc44ecbf", string(#load("../fuzz/crashes/0e663438dc44ecbf.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_0e9da6ef50b197b9 :: proc(t: ^testing.T) {
run_test(t, "fuzz_0e9da6ef50b197b9", string(#load("../fuzz/crashes/0e9da6ef50b197b9.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_0f85d4dd001b9431 :: proc(t: ^testing.T) {
run_test(t, "fuzz_0f85d4dd001b9431", string(#load("../fuzz/crashes/0f85d4dd001b9431.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_0fb906ca568cdee0 :: proc(t: ^testing.T) {
run_test(t, "fuzz_0fb906ca568cdee0", string(#load("../fuzz/crashes/0fb906ca568cdee0.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_0fd938d1b418c758 :: proc(t: ^testing.T) {
run_test(t, "fuzz_0fd938d1b418c758", string(#load("../fuzz/crashes/0fd938d1b418c758.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_1128e8299edbd793 :: proc(t: ^testing.T) {
run_test(t, "fuzz_1128e8299edbd793", string(#load("../fuzz/crashes/1128e8299edbd793.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_1165d2dfb8a513a3 :: proc(t: ^testing.T) {
run_test(t, "fuzz_1165d2dfb8a513a3", string(#load("../fuzz/crashes/1165d2dfb8a513a3.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_126b4ef223591fc9 :: proc(t: ^testing.T) {
run_test(t, "fuzz_126b4ef223591fc9", string(#load("../fuzz/crashes/126b4ef223591fc9.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_12a994b2014ac1cd :: proc(t: ^testing.T) {
run_test(t, "fuzz_12a994b2014ac1cd", string(#load("../fuzz/crashes/12a994b2014ac1cd.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_138174df7dd90a57 :: proc(t: ^testing.T) {
run_test(t, "fuzz_138174df7dd90a57", string(#load("../fuzz/crashes/138174df7dd90a57.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_13b6eff7bae728c5 :: proc(t: ^testing.T) {
run_test(t, "fuzz_13b6eff7bae728c5", string(#load("../fuzz/crashes/13b6eff7bae728c5.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_143ba6c4d15b7e71 :: proc(t: ^testing.T) {
run_test(t, "fuzz_143ba6c4d15b7e71", string(#load("../fuzz/crashes/143ba6c4d15b7e71.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_15731d5e0aec9b44 :: proc(t: ^testing.T) {
run_test(t, "fuzz_15731d5e0aec9b44", string(#load("../fuzz/crashes/15731d5e0aec9b44.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_15d35511bb00b118 :: proc(t: ^testing.T) {
run_test(t, "fuzz_15d35511bb00b118", string(#load("../fuzz/crashes/15d35511bb00b118.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_16007f507fa7313c :: proc(t: ^testing.T) {
run_test(t, "fuzz_16007f507fa7313c", string(#load("../fuzz/crashes/16007f507fa7313c.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_1618cdf5939ed310 :: proc(t: ^testing.T) {
run_test(t, "fuzz_1618cdf5939ed310", string(#load("../fuzz/crashes/1618cdf5939ed310.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_1855af8e09d37924 :: proc(t: ^testing.T) {
run_test(t, "fuzz_1855af8e09d37924", string(#load("../fuzz/crashes/1855af8e09d37924.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_19ed1211a3af552b :: proc(t: ^testing.T) {
run_test(t, "fuzz_19ed1211a3af552b", string(#load("../fuzz/crashes/19ed1211a3af552b.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_1a283fe9c6771942 :: proc(t: ^testing.T) {
run_test(t, "fuzz_1a283fe9c6771942", string(#load("../fuzz/crashes/1a283fe9c6771942.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_1a78995eb6d569de :: proc(t: ^testing.T) {
run_test(t, "fuzz_1a78995eb6d569de", string(#load("../fuzz/crashes/1a78995eb6d569de.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_1b73310311298bd7 :: proc(t: ^testing.T) {
run_test(t, "fuzz_1b73310311298bd7", string(#load("../fuzz/crashes/1b73310311298bd7.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_1b80b8ed7c18cc63 :: proc(t: ^testing.T) {
run_test(t, "fuzz_1b80b8ed7c18cc63", string(#load("../fuzz/crashes/1b80b8ed7c18cc63.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_1b9796c125f9c23c :: proc(t: ^testing.T) {
run_test(t, "fuzz_1b9796c125f9c23c", string(#load("../fuzz/crashes/1b9796c125f9c23c.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_1b990e07ea5f40a9 :: proc(t: ^testing.T) {
run_test(t, "fuzz_1b990e07ea5f40a9", string(#load("../fuzz/crashes/1b990e07ea5f40a9.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_1c0d080360e500fa :: proc(t: ^testing.T) {
run_test(t, "fuzz_1c0d080360e500fa", string(#load("../fuzz/crashes/1c0d080360e500fa.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_1c6e8391c36411bb :: proc(t: ^testing.T) {
run_test(t, "fuzz_1c6e8391c36411bb", string(#load("../fuzz/crashes/1c6e8391c36411bb.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_1d2d301480f63b51 :: proc(t: ^testing.T) {
run_test(t, "fuzz_1d2d301480f63b51", string(#load("../fuzz/crashes/1d2d301480f63b51.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_1db67484c727f010 :: proc(t: ^testing.T) {
run_test(t, "fuzz_1db67484c727f010", string(#load("../fuzz/crashes/1db67484c727f010.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_1e13b7033be8b60d :: proc(t: ^testing.T) {
run_test(t, "fuzz_1e13b7033be8b60d", string(#load("../fuzz/crashes/1e13b7033be8b60d.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_1e92fe38344efb51 :: proc(t: ^testing.T) {
run_test(t, "fuzz_1e92fe38344efb51", string(#load("../fuzz/crashes/1e92fe38344efb51.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_1eacbfeb5cf75727 :: proc(t: ^testing.T) {
run_test(t, "fuzz_1eacbfeb5cf75727", string(#load("../fuzz/crashes/1eacbfeb5cf75727.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_1ee069b9a37f28bd :: proc(t: ^testing.T) {
run_test(t, "fuzz_1ee069b9a37f28bd", string(#load("../fuzz/crashes/1ee069b9a37f28bd.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_1fb209daadec6826 :: proc(t: ^testing.T) {
run_test(t, "fuzz_1fb209daadec6826", string(#load("../fuzz/crashes/1fb209daadec6826.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_1fc74b88d64644e5 :: proc(t: ^testing.T) {
run_test(t, "fuzz_1fc74b88d64644e5", string(#load("../fuzz/crashes/1fc74b88d64644e5.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_2117fcce8bd2b93a :: proc(t: ^testing.T) {
run_test(t, "fuzz_2117fcce8bd2b93a", string(#load("../fuzz/crashes/2117fcce8bd2b93a.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_217a98acdaee5a33 :: proc(t: ^testing.T) {
run_test(t, "fuzz_217a98acdaee5a33", string(#load("../fuzz/crashes/217a98acdaee5a33.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_21e7b1c4e9fe9be9 :: proc(t: ^testing.T) {
run_test(t, "fuzz_21e7b1c4e9fe9be9", string(#load("../fuzz/crashes/21e7b1c4e9fe9be9.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_21ef248e190e758a :: proc(t: ^testing.T) {
run_test(t, "fuzz_21ef248e190e758a", string(#load("../fuzz/crashes/21ef248e190e758a.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_22a8cf775f123a89 :: proc(t: ^testing.T) {
run_test(t, "fuzz_22a8cf775f123a89", string(#load("../fuzz/crashes/22a8cf775f123a89.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_230f522f6aecda3f :: proc(t: ^testing.T) {
run_test(t, "fuzz_230f522f6aecda3f", string(#load("../fuzz/crashes/230f522f6aecda3f.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_23110c58f5712061 :: proc(t: ^testing.T) {
run_test(t, "fuzz_23110c58f5712061", string(#load("../fuzz/crashes/23110c58f5712061.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_239d268ed3d47b00 :: proc(t: ^testing.T) {
run_test(t, "fuzz_239d268ed3d47b00", string(#load("../fuzz/crashes/239d268ed3d47b00.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_2445bb70534299d3 :: proc(t: ^testing.T) {
run_test(t, "fuzz_2445bb70534299d3", string(#load("../fuzz/crashes/2445bb70534299d3.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_249b0ac791d5b057 :: proc(t: ^testing.T) {
run_test(t, "fuzz_249b0ac791d5b057", string(#load("../fuzz/crashes/249b0ac791d5b057.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_249ce1e746c14e61 :: proc(t: ^testing.T) {
run_test(t, "fuzz_249ce1e746c14e61", string(#load("../fuzz/crashes/249ce1e746c14e61.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_24b8480a09b4802d :: proc(t: ^testing.T) {
run_test(t, "fuzz_24b8480a09b4802d", string(#load("../fuzz/crashes/24b8480a09b4802d.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_25e5f177ed580c1e :: proc(t: ^testing.T) {
run_test(t, "fuzz_25e5f177ed580c1e", string(#load("../fuzz/crashes/25e5f177ed580c1e.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_26dcbdc912b96b8c :: proc(t: ^testing.T) {
run_test(t, "fuzz_26dcbdc912b96b8c", string(#load("../fuzz/crashes/26dcbdc912b96b8c.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_27dd55a810f5fd1a :: proc(t: ^testing.T) {
run_test(t, "fuzz_27dd55a810f5fd1a", string(#load("../fuzz/crashes/27dd55a810f5fd1a.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_280ceaf20119fbbe :: proc(t: ^testing.T) {
run_test(t, "fuzz_280ceaf20119fbbe", string(#load("../fuzz/crashes/280ceaf20119fbbe.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_28bb3ccdb42d53f4 :: proc(t: ^testing.T) {
run_test(t, "fuzz_28bb3ccdb42d53f4", string(#load("../fuzz/crashes/28bb3ccdb42d53f4.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_2915d05b950657f9 :: proc(t: ^testing.T) {
run_test(t, "fuzz_2915d05b950657f9", string(#load("../fuzz/crashes/2915d05b950657f9.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_29fba7ecfb5edbb4 :: proc(t: ^testing.T) {
run_test(t, "fuzz_29fba7ecfb5edbb4", string(#load("../fuzz/crashes/29fba7ecfb5edbb4.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_2af086ae67895e5b :: proc(t: ^testing.T) {
run_test(t, "fuzz_2af086ae67895e5b", string(#load("../fuzz/crashes/2af086ae67895e5b.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_2b03b533ea8e11c3 :: proc(t: ^testing.T) {
run_test(t, "fuzz_2b03b533ea8e11c3", string(#load("../fuzz/crashes/2b03b533ea8e11c3.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_2bb8196a143d300d :: proc(t: ^testing.T) {
run_test(t, "fuzz_2bb8196a143d300d", string(#load("../fuzz/crashes/2bb8196a143d300d.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_2bbac7f57028c127 :: proc(t: ^testing.T) {
run_test(t, "fuzz_2bbac7f57028c127", string(#load("../fuzz/crashes/2bbac7f57028c127.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_2c701dbd10c82f30 :: proc(t: ^testing.T) {
run_test(t, "fuzz_2c701dbd10c82f30", string(#load("../fuzz/crashes/2c701dbd10c82f30.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_2d70765ec813fbda :: proc(t: ^testing.T) {
run_test(t, "fuzz_2d70765ec813fbda", string(#load("../fuzz/crashes/2d70765ec813fbda.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_2d92e1c8947b7ef5 :: proc(t: ^testing.T) {
run_test(t, "fuzz_2d92e1c8947b7ef5", string(#load("../fuzz/crashes/2d92e1c8947b7ef5.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_2ddb05ec4c680ea0 :: proc(t: ^testing.T) {
run_test(t, "fuzz_2ddb05ec4c680ea0", string(#load("../fuzz/crashes/2ddb05ec4c680ea0.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_2e17ddfd8d478784 :: proc(t: ^testing.T) {
run_test(t, "fuzz_2e17ddfd8d478784", string(#load("../fuzz/crashes/2e17ddfd8d478784.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_2fad23e9030f5586 :: proc(t: ^testing.T) {
run_test(t, "fuzz_2fad23e9030f5586", string(#load("../fuzz/crashes/2fad23e9030f5586.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_30ca0993dc9f6db2 :: proc(t: ^testing.T) {
run_test(t, "fuzz_30ca0993dc9f6db2", string(#load("../fuzz/crashes/30ca0993dc9f6db2.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_326fadd3736dc694 :: proc(t: ^testing.T) {
run_test(t, "fuzz_326fadd3736dc694", string(#load("../fuzz/crashes/326fadd3736dc694.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_35306c83802798aa :: proc(t: ^testing.T) {
run_test(t, "fuzz_35306c83802798aa", string(#load("../fuzz/crashes/35306c83802798aa.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_3694d612238b7386 :: proc(t: ^testing.T) {
run_test(t, "fuzz_3694d612238b7386", string(#load("../fuzz/crashes/3694d612238b7386.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_3695c625229fd001 :: proc(t: ^testing.T) {
run_test(t, "fuzz_3695c625229fd001", string(#load("../fuzz/crashes/3695c625229fd001.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_3803231e08409fc2 :: proc(t: ^testing.T) {
run_test(t, "fuzz_3803231e08409fc2", string(#load("../fuzz/crashes/3803231e08409fc2.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_381d75b8095cc524 :: proc(t: ^testing.T) {
run_test(t, "fuzz_381d75b8095cc524", string(#load("../fuzz/crashes/381d75b8095cc524.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_38a20d655454e587 :: proc(t: ^testing.T) {
run_test(t, "fuzz_38a20d655454e587", string(#load("../fuzz/crashes/38a20d655454e587.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_38ba14359fb7afac :: proc(t: ^testing.T) {
run_test(t, "fuzz_38ba14359fb7afac", string(#load("../fuzz/crashes/38ba14359fb7afac.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_38fe5865904d7b82 :: proc(t: ^testing.T) {
run_test(t, "fuzz_38fe5865904d7b82", string(#load("../fuzz/crashes/38fe5865904d7b82.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_39c4666c970103c1 :: proc(t: ^testing.T) {
run_test(t, "fuzz_39c4666c970103c1", string(#load("../fuzz/crashes/39c4666c970103c1.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_3a7d87cfa469724c :: proc(t: ^testing.T) {
run_test(t, "fuzz_3a7d87cfa469724c", string(#load("../fuzz/crashes/3a7d87cfa469724c.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_3adeef555cffaa37 :: proc(t: ^testing.T) {
run_test(t, "fuzz_3adeef555cffaa37", string(#load("../fuzz/crashes/3adeef555cffaa37.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_3af9528b9ce7cb0b :: proc(t: ^testing.T) {
run_test(t, "fuzz_3af9528b9ce7cb0b", string(#load("../fuzz/crashes/3af9528b9ce7cb0b.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_3b58882c836ff6fb :: proc(t: ^testing.T) {
run_test(t, "fuzz_3b58882c836ff6fb", string(#load("../fuzz/crashes/3b58882c836ff6fb.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_3c4e76e6f0f02506 :: proc(t: ^testing.T) {
run_test(t, "fuzz_3c4e76e6f0f02506", string(#load("../fuzz/crashes/3c4e76e6f0f02506.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_3d4d5dfc9cdf482e :: proc(t: ^testing.T) {
run_test(t, "fuzz_3d4d5dfc9cdf482e", string(#load("../fuzz/crashes/3d4d5dfc9cdf482e.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_3d64d7eb5f6b9335 :: proc(t: ^testing.T) {
run_test(t, "fuzz_3d64d7eb5f6b9335", string(#load("../fuzz/crashes/3d64d7eb5f6b9335.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_3d770803ed79939d :: proc(t: ^testing.T) {
run_test(t, "fuzz_3d770803ed79939d", string(#load("../fuzz/crashes/3d770803ed79939d.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_3e3050d7cd2b15e9 :: proc(t: ^testing.T) {
run_test(t, "fuzz_3e3050d7cd2b15e9", string(#load("../fuzz/crashes/3e3050d7cd2b15e9.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_3edba3e2b0bc9681 :: proc(t: ^testing.T) {
run_test(t, "fuzz_3edba3e2b0bc9681", string(#load("../fuzz/crashes/3edba3e2b0bc9681.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_3f7c88eb2c7a7fd8 :: proc(t: ^testing.T) {
run_test(t, "fuzz_3f7c88eb2c7a7fd8", string(#load("../fuzz/crashes/3f7c88eb2c7a7fd8.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_3fd1d1e8d47643ac :: proc(t: ^testing.T) {
run_test(t, "fuzz_3fd1d1e8d47643ac", string(#load("../fuzz/crashes/3fd1d1e8d47643ac.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_405a628c1c0b8ed6 :: proc(t: ^testing.T) {
run_test(t, "fuzz_405a628c1c0b8ed6", string(#load("../fuzz/crashes/405a628c1c0b8ed6.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_40affc6de18ecd36 :: proc(t: ^testing.T) {
run_test(t, "fuzz_40affc6de18ecd36", string(#load("../fuzz/crashes/40affc6de18ecd36.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_40bd31b0c24b08fc :: proc(t: ^testing.T) {
run_test(t, "fuzz_40bd31b0c24b08fc", string(#load("../fuzz/crashes/40bd31b0c24b08fc.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_417892a93d85da25 :: proc(t: ^testing.T) {
run_test(t, "fuzz_417892a93d85da25", string(#load("../fuzz/crashes/417892a93d85da25.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_41e6d69d11160a54 :: proc(t: ^testing.T) {
run_test(t, "fuzz_41e6d69d11160a54", string(#load("../fuzz/crashes/41e6d69d11160a54.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_4218fb108a4b7066 :: proc(t: ^testing.T) {
run_test(t, "fuzz_4218fb108a4b7066", string(#load("../fuzz/crashes/4218fb108a4b7066.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_42d391c83249c4b5 :: proc(t: ^testing.T) {
run_test(t, "fuzz_42d391c83249c4b5", string(#load("../fuzz/crashes/42d391c83249c4b5.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_44e67e02ec76d835 :: proc(t: ^testing.T) {
run_test(t, "fuzz_44e67e02ec76d835", string(#load("../fuzz/crashes/44e67e02ec76d835.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_452be132408e7ca3 :: proc(t: ^testing.T) {
run_test(t, "fuzz_452be132408e7ca3", string(#load("../fuzz/crashes/452be132408e7ca3.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_45304486798098df :: proc(t: ^testing.T) {
run_test(t, "fuzz_45304486798098df", string(#load("../fuzz/crashes/45304486798098df.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_4575111653a305f0 :: proc(t: ^testing.T) {
run_test(t, "fuzz_4575111653a305f0", string(#load("../fuzz/crashes/4575111653a305f0.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_460039c96c6a5c7f :: proc(t: ^testing.T) {
run_test(t, "fuzz_460039c96c6a5c7f", string(#load("../fuzz/crashes/460039c96c6a5c7f.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_460659a4dfc0f365 :: proc(t: ^testing.T) {
run_test(t, "fuzz_460659a4dfc0f365", string(#load("../fuzz/crashes/460659a4dfc0f365.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_470207f2655715f6 :: proc(t: ^testing.T) {
run_test(t, "fuzz_470207f2655715f6", string(#load("../fuzz/crashes/470207f2655715f6.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_48764a68702cdeef :: proc(t: ^testing.T) {
run_test(t, "fuzz_48764a68702cdeef", string(#load("../fuzz/crashes/48764a68702cdeef.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_491a3ef3d1338b50 :: proc(t: ^testing.T) {
run_test(t, "fuzz_491a3ef3d1338b50", string(#load("../fuzz/crashes/491a3ef3d1338b50.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_492be58db3d27ba4 :: proc(t: ^testing.T) {
run_test(t, "fuzz_492be58db3d27ba4", string(#load("../fuzz/crashes/492be58db3d27ba4.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_4a34eeedb271c985 :: proc(t: ^testing.T) {
run_test(t, "fuzz_4a34eeedb271c985", string(#load("../fuzz/crashes/4a34eeedb271c985.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_4afc2a59d454f384 :: proc(t: ^testing.T) {
run_test(t, "fuzz_4afc2a59d454f384", string(#load("../fuzz/crashes/4afc2a59d454f384.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_4b0077f8373bf5f2 :: proc(t: ^testing.T) {
run_test(t, "fuzz_4b0077f8373bf5f2", string(#load("../fuzz/crashes/4b0077f8373bf5f2.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_4b032e8fba38315b :: proc(t: ^testing.T) {
run_test(t, "fuzz_4b032e8fba38315b", string(#load("../fuzz/crashes/4b032e8fba38315b.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_4b6164d028fc95ee :: proc(t: ^testing.T) {
run_test(t, "fuzz_4b6164d028fc95ee", string(#load("../fuzz/crashes/4b6164d028fc95ee.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_4b64ac357600a6c9 :: proc(t: ^testing.T) {
run_test(t, "fuzz_4b64ac357600a6c9", string(#load("../fuzz/crashes/4b64ac357600a6c9.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_4bb848413363b221 :: proc(t: ^testing.T) {
run_test(t, "fuzz_4bb848413363b221", string(#load("../fuzz/crashes/4bb848413363b221.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_4c3f41acb4d28e26 :: proc(t: ^testing.T) {
run_test(t, "fuzz_4c3f41acb4d28e26", string(#load("../fuzz/crashes/4c3f41acb4d28e26.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_4c97ce05daec0e0b :: proc(t: ^testing.T) {
run_test(t, "fuzz_4c97ce05daec0e0b", string(#load("../fuzz/crashes/4c97ce05daec0e0b.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_4cd81617d34c8bbd :: proc(t: ^testing.T) {
run_test(t, "fuzz_4cd81617d34c8bbd", string(#load("../fuzz/crashes/4cd81617d34c8bbd.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_4d66871ae5ce9558 :: proc(t: ^testing.T) {
run_test(t, "fuzz_4d66871ae5ce9558", string(#load("../fuzz/crashes/4d66871ae5ce9558.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_4e86264ac19ef2fc :: proc(t: ^testing.T) {
run_test(t, "fuzz_4e86264ac19ef2fc", string(#load("../fuzz/crashes/4e86264ac19ef2fc.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_4ea5de0da090777d :: proc(t: ^testing.T) {
run_test(t, "fuzz_4ea5de0da090777d", string(#load("../fuzz/crashes/4ea5de0da090777d.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_4eb78b4440de8e76 :: proc(t: ^testing.T) {
run_test(t, "fuzz_4eb78b4440de8e76", string(#load("../fuzz/crashes/4eb78b4440de8e76.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_4efb0edab9b1cfe1 :: proc(t: ^testing.T) {
run_test(t, "fuzz_4efb0edab9b1cfe1", string(#load("../fuzz/crashes/4efb0edab9b1cfe1.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_4ff67888e732768d :: proc(t: ^testing.T) {
run_test(t, "fuzz_4ff67888e732768d", string(#load("../fuzz/crashes/4ff67888e732768d.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_50993f42196b8123 :: proc(t: ^testing.T) {
run_test(t, "fuzz_50993f42196b8123", string(#load("../fuzz/crashes/50993f42196b8123.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_517bc3714f1680fd :: proc(t: ^testing.T) {
run_test(t, "fuzz_517bc3714f1680fd", string(#load("../fuzz/crashes/517bc3714f1680fd.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_545f27c8e429b07a :: proc(t: ^testing.T) {
run_test(t, "fuzz_545f27c8e429b07a", string(#load("../fuzz/crashes/545f27c8e429b07a.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_548b0b164a585630 :: proc(t: ^testing.T) {
run_test(t, "fuzz_548b0b164a585630", string(#load("../fuzz/crashes/548b0b164a585630.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_54ef1e094482dea3 :: proc(t: ^testing.T) {
run_test(t, "fuzz_54ef1e094482dea3", string(#load("../fuzz/crashes/54ef1e094482dea3.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_5548ff415bcc962a :: proc(t: ^testing.T) {
run_test(t, "fuzz_5548ff415bcc962a", string(#load("../fuzz/crashes/5548ff415bcc962a.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_5550031bfa15fd73 :: proc(t: ^testing.T) {
run_test(t, "fuzz_5550031bfa15fd73", string(#load("../fuzz/crashes/5550031bfa15fd73.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_55c5b58651ebdb08 :: proc(t: ^testing.T) {
run_test(t, "fuzz_55c5b58651ebdb08", string(#load("../fuzz/crashes/55c5b58651ebdb08.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_56c9b37c378020c3 :: proc(t: ^testing.T) {
run_test(t, "fuzz_56c9b37c378020c3", string(#load("../fuzz/crashes/56c9b37c378020c3.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_57ed050ce842d3d9 :: proc(t: ^testing.T) {
run_test(t, "fuzz_57ed050ce842d3d9", string(#load("../fuzz/crashes/57ed050ce842d3d9.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_58138253e0fbcf01 :: proc(t: ^testing.T) {
run_test(t, "fuzz_58138253e0fbcf01", string(#load("../fuzz/crashes/58138253e0fbcf01.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_583bdae3ebb07ccb :: proc(t: ^testing.T) {
run_test(t, "fuzz_583bdae3ebb07ccb", string(#load("../fuzz/crashes/583bdae3ebb07ccb.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_592d96053ad2bcae :: proc(t: ^testing.T) {
run_test(t, "fuzz_592d96053ad2bcae", string(#load("../fuzz/crashes/592d96053ad2bcae.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_5a3cc60282a7ceb7 :: proc(t: ^testing.T) {
run_test(t, "fuzz_5a3cc60282a7ceb7", string(#load("../fuzz/crashes/5a3cc60282a7ceb7.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_5aaf244ff7ba6a61 :: proc(t: ^testing.T) {
run_test(t, "fuzz_5aaf244ff7ba6a61", string(#load("../fuzz/crashes/5aaf244ff7ba6a61.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_5adc0761d1b5d5fb :: proc(t: ^testing.T) {
run_test(t, "fuzz_5adc0761d1b5d5fb", string(#load("../fuzz/crashes/5adc0761d1b5d5fb.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_5bb5d90d19412b98 :: proc(t: ^testing.T) {
run_test(t, "fuzz_5bb5d90d19412b98", string(#load("../fuzz/crashes/5bb5d90d19412b98.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_5c2db720e498b777 :: proc(t: ^testing.T) {
run_test(t, "fuzz_5c2db720e498b777", string(#load("../fuzz/crashes/5c2db720e498b777.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_5cddd212dc714a98 :: proc(t: ^testing.T) {
run_test(t, "fuzz_5cddd212dc714a98", string(#load("../fuzz/crashes/5cddd212dc714a98.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_5e66f501c1ca8a38 :: proc(t: ^testing.T) {
run_test(t, "fuzz_5e66f501c1ca8a38", string(#load("../fuzz/crashes/5e66f501c1ca8a38.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_5e827ebb0a4fb9ae :: proc(t: ^testing.T) {
run_test(t, "fuzz_5e827ebb0a4fb9ae", string(#load("../fuzz/crashes/5e827ebb0a4fb9ae.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_5f84cbf2490ef96d :: proc(t: ^testing.T) {
run_test(t, "fuzz_5f84cbf2490ef96d", string(#load("../fuzz/crashes/5f84cbf2490ef96d.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_5f99aa3ed1eca8d7 :: proc(t: ^testing.T) {
run_test(t, "fuzz_5f99aa3ed1eca8d7", string(#load("../fuzz/crashes/5f99aa3ed1eca8d7.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_5fbd68babed33315 :: proc(t: ^testing.T) {
run_test(t, "fuzz_5fbd68babed33315", string(#load("../fuzz/crashes/5fbd68babed33315.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_5fc14a55ff58a080 :: proc(t: ^testing.T) {
run_test(t, "fuzz_5fc14a55ff58a080", string(#load("../fuzz/crashes/5fc14a55ff58a080.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_6069c4c3375a242b :: proc(t: ^testing.T) {
run_test(t, "fuzz_6069c4c3375a242b", string(#load("../fuzz/crashes/6069c4c3375a242b.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_60c0f6e637d06ea6 :: proc(t: ^testing.T) {
run_test(t, "fuzz_60c0f6e637d06ea6", string(#load("../fuzz/crashes/60c0f6e637d06ea6.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_6134f434691cc1de :: proc(t: ^testing.T) {
run_test(t, "fuzz_6134f434691cc1de", string(#load("../fuzz/crashes/6134f434691cc1de.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_61b129a0f6184749 :: proc(t: ^testing.T) {
run_test(t, "fuzz_61b129a0f6184749", string(#load("../fuzz/crashes/61b129a0f6184749.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_63ec86085f114052 :: proc(t: ^testing.T) {
run_test(t, "fuzz_63ec86085f114052", string(#load("../fuzz/crashes/63ec86085f114052.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_63f5f663b19dc6bd :: proc(t: ^testing.T) {
run_test(t, "fuzz_63f5f663b19dc6bd", string(#load("../fuzz/crashes/63f5f663b19dc6bd.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_642e1fe1201fdefd :: proc(t: ^testing.T) {
run_test(t, "fuzz_642e1fe1201fdefd", string(#load("../fuzz/crashes/642e1fe1201fdefd.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_64c42df6eb6c1d9a :: proc(t: ^testing.T) {
run_test(t, "fuzz_64c42df6eb6c1d9a", string(#load("../fuzz/crashes/64c42df6eb6c1d9a.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_67370eada956f876 :: proc(t: ^testing.T) {
run_test(t, "fuzz_67370eada956f876", string(#load("../fuzz/crashes/67370eada956f876.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_6804b64ee0c79299 :: proc(t: ^testing.T) {
run_test(t, "fuzz_6804b64ee0c79299", string(#load("../fuzz/crashes/6804b64ee0c79299.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_6a0f4bdd81a92b71 :: proc(t: ^testing.T) {
run_test(t, "fuzz_6a0f4bdd81a92b71", string(#load("../fuzz/crashes/6a0f4bdd81a92b71.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_6b88fb018f1555d4 :: proc(t: ^testing.T) {
run_test(t, "fuzz_6b88fb018f1555d4", string(#load("../fuzz/crashes/6b88fb018f1555d4.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_6bf96799eae2e2ff :: proc(t: ^testing.T) {
run_test(t, "fuzz_6bf96799eae2e2ff", string(#load("../fuzz/crashes/6bf96799eae2e2ff.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_6ca1dc1325565c32 :: proc(t: ^testing.T) {
run_test(t, "fuzz_6ca1dc1325565c32", string(#load("../fuzz/crashes/6ca1dc1325565c32.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_6cc8d6b79cdf929b :: proc(t: ^testing.T) {
run_test(t, "fuzz_6cc8d6b79cdf929b", string(#load("../fuzz/crashes/6cc8d6b79cdf929b.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_6d45aa83b67e183f :: proc(t: ^testing.T) {
run_test(t, "fuzz_6d45aa83b67e183f", string(#load("../fuzz/crashes/6d45aa83b67e183f.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_6e095db8e71d7dae :: proc(t: ^testing.T) {
run_test(t, "fuzz_6e095db8e71d7dae", string(#load("../fuzz/crashes/6e095db8e71d7dae.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_6f0a1ecc7b3b8fc9 :: proc(t: ^testing.T) {
run_test(t, "fuzz_6f0a1ecc7b3b8fc9", string(#load("../fuzz/crashes/6f0a1ecc7b3b8fc9.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_6fead3d00de19a0c :: proc(t: ^testing.T) {
run_test(t, "fuzz_6fead3d00de19a0c", string(#load("../fuzz/crashes/6fead3d00de19a0c.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_706e77973e3c3dec :: proc(t: ^testing.T) {
run_test(t, "fuzz_706e77973e3c3dec", string(#load("../fuzz/crashes/706e77973e3c3dec.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_707fcf00cb971bba :: proc(t: ^testing.T) {
run_test(t, "fuzz_707fcf00cb971bba", string(#load("../fuzz/crashes/707fcf00cb971bba.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_71c25f004d4563d6 :: proc(t: ^testing.T) {
run_test(t, "fuzz_71c25f004d4563d6", string(#load("../fuzz/crashes/71c25f004d4563d6.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_722c698b882de32e :: proc(t: ^testing.T) {
run_test(t, "fuzz_722c698b882de32e", string(#load("../fuzz/crashes/722c698b882de32e.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_72473105c3e4c555 :: proc(t: ^testing.T) {
run_test(t, "fuzz_72473105c3e4c555", string(#load("../fuzz/crashes/72473105c3e4c555.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_725439d16b44056b :: proc(t: ^testing.T) {
run_test(t, "fuzz_725439d16b44056b", string(#load("../fuzz/crashes/725439d16b44056b.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_735d851c185d40c5 :: proc(t: ^testing.T) {
run_test(t, "fuzz_735d851c185d40c5", string(#load("../fuzz/crashes/735d851c185d40c5.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_74cc6ac359dd6458 :: proc(t: ^testing.T) {
run_test(t, "fuzz_74cc6ac359dd6458", string(#load("../fuzz/crashes/74cc6ac359dd6458.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_77a7dc0e448981bf :: proc(t: ^testing.T) {
run_test(t, "fuzz_77a7dc0e448981bf", string(#load("../fuzz/crashes/77a7dc0e448981bf.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_78605c532de962b3 :: proc(t: ^testing.T) {
run_test(t, "fuzz_78605c532de962b3", string(#load("../fuzz/crashes/78605c532de962b3.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_7927dc0a94ee3164 :: proc(t: ^testing.T) {
run_test(t, "fuzz_7927dc0a94ee3164", string(#load("../fuzz/crashes/7927dc0a94ee3164.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_7944b1e820d86ce9 :: proc(t: ^testing.T) {
run_test(t, "fuzz_7944b1e820d86ce9", string(#load("../fuzz/crashes/7944b1e820d86ce9.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_7b636e7734c2b4a2 :: proc(t: ^testing.T) {
run_test(t, "fuzz_7b636e7734c2b4a2", string(#load("../fuzz/crashes/7b636e7734c2b4a2.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_7c273592f5d50f65 :: proc(t: ^testing.T) {
run_test(t, "fuzz_7c273592f5d50f65", string(#load("../fuzz/crashes/7c273592f5d50f65.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_7c6463154d91a3b4 :: proc(t: ^testing.T) {
run_test(t, "fuzz_7c6463154d91a3b4", string(#load("../fuzz/crashes/7c6463154d91a3b4.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_7d7901ea81980500 :: proc(t: ^testing.T) {
run_test(t, "fuzz_7d7901ea81980500", string(#load("../fuzz/crashes/7d7901ea81980500.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_7dc40d58a2522572 :: proc(t: ^testing.T) {
run_test(t, "fuzz_7dc40d58a2522572", string(#load("../fuzz/crashes/7dc40d58a2522572.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_7e0442e8e9b88ece :: proc(t: ^testing.T) {
run_test(t, "fuzz_7e0442e8e9b88ece", string(#load("../fuzz/crashes/7e0442e8e9b88ece.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_7e843b94a774720d :: proc(t: ^testing.T) {
run_test(t, "fuzz_7e843b94a774720d", string(#load("../fuzz/crashes/7e843b94a774720d.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_7f4cce536a7a51ce :: proc(t: ^testing.T) {
run_test(t, "fuzz_7f4cce536a7a51ce", string(#load("../fuzz/crashes/7f4cce536a7a51ce.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_80042fa7ee761fda :: proc(t: ^testing.T) {
run_test(t, "fuzz_80042fa7ee761fda", string(#load("../fuzz/crashes/80042fa7ee761fda.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_8009e3779fb87e3c :: proc(t: ^testing.T) {
run_test(t, "fuzz_8009e3779fb87e3c", string(#load("../fuzz/crashes/8009e3779fb87e3c.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_80c6049b0e0e7895 :: proc(t: ^testing.T) {
run_test(t, "fuzz_80c6049b0e0e7895", string(#load("../fuzz/crashes/80c6049b0e0e7895.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_8507b15ab03cecb7 :: proc(t: ^testing.T) {
run_test(t, "fuzz_8507b15ab03cecb7", string(#load("../fuzz/crashes/8507b15ab03cecb7.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_8568bca44b2b44e9 :: proc(t: ^testing.T) {
run_test(t, "fuzz_8568bca44b2b44e9", string(#load("../fuzz/crashes/8568bca44b2b44e9.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_870fd24112b967b3 :: proc(t: ^testing.T) {
run_test(t, "fuzz_870fd24112b967b3", string(#load("../fuzz/crashes/870fd24112b967b3.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_87665ff3ff8f1443 :: proc(t: ^testing.T) {
run_test(t, "fuzz_87665ff3ff8f1443", string(#load("../fuzz/crashes/87665ff3ff8f1443.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_89eff21a6ad4b645 :: proc(t: ^testing.T) {
run_test(t, "fuzz_89eff21a6ad4b645", string(#load("../fuzz/crashes/89eff21a6ad4b645.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_8aa863b2e1d9d59b :: proc(t: ^testing.T) {
run_test(t, "fuzz_8aa863b2e1d9d59b", string(#load("../fuzz/crashes/8aa863b2e1d9d59b.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_8accac92a8efcb8b :: proc(t: ^testing.T) {
run_test(t, "fuzz_8accac92a8efcb8b", string(#load("../fuzz/crashes/8accac92a8efcb8b.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_8af43123f3b798a0 :: proc(t: ^testing.T) {
run_test(t, "fuzz_8af43123f3b798a0", string(#load("../fuzz/crashes/8af43123f3b798a0.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_8b66bf9a2399ad32 :: proc(t: ^testing.T) {
run_test(t, "fuzz_8b66bf9a2399ad32", string(#load("../fuzz/crashes/8b66bf9a2399ad32.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_8c20a31d0c96cf4c :: proc(t: ^testing.T) {
run_test(t, "fuzz_8c20a31d0c96cf4c", string(#load("../fuzz/crashes/8c20a31d0c96cf4c.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_8c9085f0b8f40963 :: proc(t: ^testing.T) {
run_test(t, "fuzz_8c9085f0b8f40963", string(#load("../fuzz/crashes/8c9085f0b8f40963.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_8ce7fcfddfd1f168 :: proc(t: ^testing.T) {
run_test(t, "fuzz_8ce7fcfddfd1f168", string(#load("../fuzz/crashes/8ce7fcfddfd1f168.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_8d02688eedadc9ba :: proc(t: ^testing.T) {
run_test(t, "fuzz_8d02688eedadc9ba", string(#load("../fuzz/crashes/8d02688eedadc9ba.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_8d645f424162a9b7 :: proc(t: ^testing.T) {
run_test(t, "fuzz_8d645f424162a9b7", string(#load("../fuzz/crashes/8d645f424162a9b7.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_8da68f3f1084091f :: proc(t: ^testing.T) {
run_test(t, "fuzz_8da68f3f1084091f", string(#load("../fuzz/crashes/8da68f3f1084091f.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_8e7adf24c72ed700 :: proc(t: ^testing.T) {
run_test(t, "fuzz_8e7adf24c72ed700", string(#load("../fuzz/crashes/8e7adf24c72ed700.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_8faeef21704268cf :: proc(t: ^testing.T) {
run_test(t, "fuzz_8faeef21704268cf", string(#load("../fuzz/crashes/8faeef21704268cf.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_90b77c99055ea7b3 :: proc(t: ^testing.T) {
run_test(t, "fuzz_90b77c99055ea7b3", string(#load("../fuzz/crashes/90b77c99055ea7b3.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_90fa93de6d007eb3 :: proc(t: ^testing.T) {
run_test(t, "fuzz_90fa93de6d007eb3", string(#load("../fuzz/crashes/90fa93de6d007eb3.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_9115484d44c722df :: proc(t: ^testing.T) {
run_test(t, "fuzz_9115484d44c722df", string(#load("../fuzz/crashes/9115484d44c722df.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_917e1314776fedd6 :: proc(t: ^testing.T) {
run_test(t, "fuzz_917e1314776fedd6", string(#load("../fuzz/crashes/917e1314776fedd6.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_91d990f04a81e2e8 :: proc(t: ^testing.T) {
run_test(t, "fuzz_91d990f04a81e2e8", string(#load("../fuzz/crashes/91d990f04a81e2e8.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_924e995f1998bc23 :: proc(t: ^testing.T) {
run_test(t, "fuzz_924e995f1998bc23", string(#load("../fuzz/crashes/924e995f1998bc23.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_9282598c7f5c620e :: proc(t: ^testing.T) {
run_test(t, "fuzz_9282598c7f5c620e", string(#load("../fuzz/crashes/9282598c7f5c620e.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_92a52a9658d2196c :: proc(t: ^testing.T) {
run_test(t, "fuzz_92a52a9658d2196c", string(#load("../fuzz/crashes/92a52a9658d2196c.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_93a52c762ce83861 :: proc(t: ^testing.T) {
run_test(t, "fuzz_93a52c762ce83861", string(#load("../fuzz/crashes/93a52c762ce83861.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_93e30f0e59337a33 :: proc(t: ^testing.T) {
run_test(t, "fuzz_93e30f0e59337a33", string(#load("../fuzz/crashes/93e30f0e59337a33.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_9488f608cdc5b1e4 :: proc(t: ^testing.T) {
run_test(t, "fuzz_9488f608cdc5b1e4", string(#load("../fuzz/crashes/9488f608cdc5b1e4.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_95726bd66f2aec21 :: proc(t: ^testing.T) {
run_test(t, "fuzz_95726bd66f2aec21", string(#load("../fuzz/crashes/95726bd66f2aec21.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_95c899471dc3037f :: proc(t: ^testing.T) {
run_test(t, "fuzz_95c899471dc3037f", string(#load("../fuzz/crashes/95c899471dc3037f.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_96a3c1d927d6ee5e :: proc(t: ^testing.T) {
run_test(t, "fuzz_96a3c1d927d6ee5e", string(#load("../fuzz/crashes/96a3c1d927d6ee5e.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_974a8f7be9387890 :: proc(t: ^testing.T) {
run_test(t, "fuzz_974a8f7be9387890", string(#load("../fuzz/crashes/974a8f7be9387890.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_98f10333f52e869d :: proc(t: ^testing.T) {
run_test(t, "fuzz_98f10333f52e869d", string(#load("../fuzz/crashes/98f10333f52e869d.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_98fe50aa29548290 :: proc(t: ^testing.T) {
run_test(t, "fuzz_98fe50aa29548290", string(#load("../fuzz/crashes/98fe50aa29548290.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_994094487cc5227c :: proc(t: ^testing.T) {
run_test(t, "fuzz_994094487cc5227c", string(#load("../fuzz/crashes/994094487cc5227c.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_99b020bebb52f46d :: proc(t: ^testing.T) {
run_test(t, "fuzz_99b020bebb52f46d", string(#load("../fuzz/crashes/99b020bebb52f46d.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_9a1c839e37124141 :: proc(t: ^testing.T) {
run_test(t, "fuzz_9a1c839e37124141", string(#load("../fuzz/crashes/9a1c839e37124141.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_9b04148563c8200c :: proc(t: ^testing.T) {
run_test(t, "fuzz_9b04148563c8200c", string(#load("../fuzz/crashes/9b04148563c8200c.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_9b8f5b72fd34bd97 :: proc(t: ^testing.T) {
run_test(t, "fuzz_9b8f5b72fd34bd97", string(#load("../fuzz/crashes/9b8f5b72fd34bd97.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_9b9b678b75d388b3 :: proc(t: ^testing.T) {
run_test(t, "fuzz_9b9b678b75d388b3", string(#load("../fuzz/crashes/9b9b678b75d388b3.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_9bd189c149839efe :: proc(t: ^testing.T) {
run_test(t, "fuzz_9bd189c149839efe", string(#load("../fuzz/crashes/9bd189c149839efe.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_9d123cf5a99514de :: proc(t: ^testing.T) {
run_test(t, "fuzz_9d123cf5a99514de", string(#load("../fuzz/crashes/9d123cf5a99514de.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_9d4d5f4f78d0a648 :: proc(t: ^testing.T) {
run_test(t, "fuzz_9d4d5f4f78d0a648", string(#load("../fuzz/crashes/9d4d5f4f78d0a648.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_9dccdd62c52fbeae :: proc(t: ^testing.T) {
run_test(t, "fuzz_9dccdd62c52fbeae", string(#load("../fuzz/crashes/9dccdd62c52fbeae.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_9e263e94b816795e :: proc(t: ^testing.T) {
run_test(t, "fuzz_9e263e94b816795e", string(#load("../fuzz/crashes/9e263e94b816795e.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_9f4f60810b1bac5d :: proc(t: ^testing.T) {
run_test(t, "fuzz_9f4f60810b1bac5d", string(#load("../fuzz/crashes/9f4f60810b1bac5d.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_9f9194380b1709b8 :: proc(t: ^testing.T) {
run_test(t, "fuzz_9f9194380b1709b8", string(#load("../fuzz/crashes/9f9194380b1709b8.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_a06e8fdabab09abd :: proc(t: ^testing.T) {
run_test(t, "fuzz_a06e8fdabab09abd", string(#load("../fuzz/crashes/a06e8fdabab09abd.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_a20e3d48f26e9c2c :: proc(t: ^testing.T) {
run_test(t, "fuzz_a20e3d48f26e9c2c", string(#load("../fuzz/crashes/a20e3d48f26e9c2c.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_a2d0e3e918825b8f :: proc(t: ^testing.T) {
run_test(t, "fuzz_a2d0e3e918825b8f", string(#load("../fuzz/crashes/a2d0e3e918825b8f.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_a36ac16665f69210 :: proc(t: ^testing.T) {
run_test(t, "fuzz_a36ac16665f69210", string(#load("../fuzz/crashes/a36ac16665f69210.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_a3ef5ed25b542d9c :: proc(t: ^testing.T) {
run_test(t, "fuzz_a3ef5ed25b542d9c", string(#load("../fuzz/crashes/a3ef5ed25b542d9c.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_a55313ed17ebaee2 :: proc(t: ^testing.T) {
run_test(t, "fuzz_a55313ed17ebaee2", string(#load("../fuzz/crashes/a55313ed17ebaee2.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_a727fc8ea03e906c :: proc(t: ^testing.T) {
run_test(t, "fuzz_a727fc8ea03e906c", string(#load("../fuzz/crashes/a727fc8ea03e906c.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_a73fcadf68c872c6 :: proc(t: ^testing.T) {
run_test(t, "fuzz_a73fcadf68c872c6", string(#load("../fuzz/crashes/a73fcadf68c872c6.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_a9422986dd614f75 :: proc(t: ^testing.T) {
run_test(t, "fuzz_a9422986dd614f75", string(#load("../fuzz/crashes/a9422986dd614f75.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_ac2b7b7753b87469 :: proc(t: ^testing.T) {
run_test(t, "fuzz_ac2b7b7753b87469", string(#load("../fuzz/crashes/ac2b7b7753b87469.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_ac38b2453f627b36 :: proc(t: ^testing.T) {
run_test(t, "fuzz_ac38b2453f627b36", string(#load("../fuzz/crashes/ac38b2453f627b36.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_acc2e4aa72367b6e :: proc(t: ^testing.T) {
run_test(t, "fuzz_acc2e4aa72367b6e", string(#load("../fuzz/crashes/acc2e4aa72367b6e.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_acde951ece530f20 :: proc(t: ^testing.T) {
run_test(t, "fuzz_acde951ece530f20", string(#load("../fuzz/crashes/acde951ece530f20.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_ad74c3dace87a3f5 :: proc(t: ^testing.T) {
run_test(t, "fuzz_ad74c3dace87a3f5", string(#load("../fuzz/crashes/ad74c3dace87a3f5.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_aedab8f30ffabea7 :: proc(t: ^testing.T) {
run_test(t, "fuzz_aedab8f30ffabea7", string(#load("../fuzz/crashes/aedab8f30ffabea7.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_af5db22cd162f162 :: proc(t: ^testing.T) {
run_test(t, "fuzz_af5db22cd162f162", string(#load("../fuzz/crashes/af5db22cd162f162.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_b00d8f97d74ec39b :: proc(t: ^testing.T) {
run_test(t, "fuzz_b00d8f97d74ec39b", string(#load("../fuzz/crashes/b00d8f97d74ec39b.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_b043053bf06bec8d :: proc(t: ^testing.T) {
run_test(t, "fuzz_b043053bf06bec8d", string(#load("../fuzz/crashes/b043053bf06bec8d.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_b0ded71d46eaf18a :: proc(t: ^testing.T) {
run_test(t, "fuzz_b0ded71d46eaf18a", string(#load("../fuzz/crashes/b0ded71d46eaf18a.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_b13ce60d8c1c678d :: proc(t: ^testing.T) {
run_test(t, "fuzz_b13ce60d8c1c678d", string(#load("../fuzz/crashes/b13ce60d8c1c678d.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_b3cd0ca461d38b69 :: proc(t: ^testing.T) {
run_test(t, "fuzz_b3cd0ca461d38b69", string(#load("../fuzz/crashes/b3cd0ca461d38b69.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_b449ed1a6d11d34e :: proc(t: ^testing.T) {
run_test(t, "fuzz_b449ed1a6d11d34e", string(#load("../fuzz/crashes/b449ed1a6d11d34e.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_b49cfe9645c11ec8 :: proc(t: ^testing.T) {
run_test(t, "fuzz_b49cfe9645c11ec8", string(#load("../fuzz/crashes/b49cfe9645c11ec8.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_b52fafa9a9cd67ca :: proc(t: ^testing.T) {
run_test(t, "fuzz_b52fafa9a9cd67ca", string(#load("../fuzz/crashes/b52fafa9a9cd67ca.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_b73ac5f02a10fb25 :: proc(t: ^testing.T) {
run_test(t, "fuzz_b73ac5f02a10fb25", string(#load("../fuzz/crashes/b73ac5f02a10fb25.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_b7b42a7bff3a01be :: proc(t: ^testing.T) {
run_test(t, "fuzz_b7b42a7bff3a01be", string(#load("../fuzz/crashes/b7b42a7bff3a01be.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_b866701a7cd788b6 :: proc(t: ^testing.T) {
run_test(t, "fuzz_b866701a7cd788b6", string(#load("../fuzz/crashes/b866701a7cd788b6.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_b9eb46765a26b5e3 :: proc(t: ^testing.T) {
run_test(t, "fuzz_b9eb46765a26b5e3", string(#load("../fuzz/crashes/b9eb46765a26b5e3.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_ba2f517f1932aa02 :: proc(t: ^testing.T) {
run_test(t, "fuzz_ba2f517f1932aa02", string(#load("../fuzz/crashes/ba2f517f1932aa02.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_bad95fc637825862 :: proc(t: ^testing.T) {
run_test(t, "fuzz_bad95fc637825862", string(#load("../fuzz/crashes/bad95fc637825862.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_bb0c9af0d8d881aa :: proc(t: ^testing.T) {
run_test(t, "fuzz_bb0c9af0d8d881aa", string(#load("../fuzz/crashes/bb0c9af0d8d881aa.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_bc04d4970fae3ee1 :: proc(t: ^testing.T) {
run_test(t, "fuzz_bc04d4970fae3ee1", string(#load("../fuzz/crashes/bc04d4970fae3ee1.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_bc22ab2bb9993674 :: proc(t: ^testing.T) {
run_test(t, "fuzz_bc22ab2bb9993674", string(#load("../fuzz/crashes/bc22ab2bb9993674.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_bcea93632dfba648 :: proc(t: ^testing.T) {
run_test(t, "fuzz_bcea93632dfba648", string(#load("../fuzz/crashes/bcea93632dfba648.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_bd1fc6166433ba24 :: proc(t: ^testing.T) {
run_test(t, "fuzz_bd1fc6166433ba24", string(#load("../fuzz/crashes/bd1fc6166433ba24.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_bd2b626142b501d2 :: proc(t: ^testing.T) {
run_test(t, "fuzz_bd2b626142b501d2", string(#load("../fuzz/crashes/bd2b626142b501d2.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_bd3b43f3f2392971 :: proc(t: ^testing.T) {
run_test(t, "fuzz_bd3b43f3f2392971", string(#load("../fuzz/crashes/bd3b43f3f2392971.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_bdde1d3fa0594177 :: proc(t: ^testing.T) {
run_test(t, "fuzz_bdde1d3fa0594177", string(#load("../fuzz/crashes/bdde1d3fa0594177.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_be2975afc69253ad :: proc(t: ^testing.T) {
run_test(t, "fuzz_be2975afc69253ad", string(#load("../fuzz/crashes/be2975afc69253ad.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_bf4e22cd4d209240 :: proc(t: ^testing.T) {
run_test(t, "fuzz_bf4e22cd4d209240", string(#load("../fuzz/crashes/bf4e22cd4d209240.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_c06dda413ce7ba25 :: proc(t: ^testing.T) {
run_test(t, "fuzz_c06dda413ce7ba25", string(#load("../fuzz/crashes/c06dda413ce7ba25.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_c090b7953da1f4fb :: proc(t: ^testing.T) {
run_test(t, "fuzz_c090b7953da1f4fb", string(#load("../fuzz/crashes/c090b7953da1f4fb.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_c129c12d2884540a :: proc(t: ^testing.T) {
run_test(t, "fuzz_c129c12d2884540a", string(#load("../fuzz/crashes/c129c12d2884540a.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_c1e7b611bfd6fce8 :: proc(t: ^testing.T) {
run_test(t, "fuzz_c1e7b611bfd6fce8", string(#load("../fuzz/crashes/c1e7b611bfd6fce8.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_c2e168b560def363 :: proc(t: ^testing.T) {
run_test(t, "fuzz_c2e168b560def363", string(#load("../fuzz/crashes/c2e168b560def363.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_c3d7e368e0c8fcb1 :: proc(t: ^testing.T) {
run_test(t, "fuzz_c3d7e368e0c8fcb1", string(#load("../fuzz/crashes/c3d7e368e0c8fcb1.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_c3ed70ba68c6b76a :: proc(t: ^testing.T) {
run_test(t, "fuzz_c3ed70ba68c6b76a", string(#load("../fuzz/crashes/c3ed70ba68c6b76a.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_c5c4f7e949792e16 :: proc(t: ^testing.T) {
run_test(t, "fuzz_c5c4f7e949792e16", string(#load("../fuzz/crashes/c5c4f7e949792e16.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_c63bf3c83306196f :: proc(t: ^testing.T) {
run_test(t, "fuzz_c63bf3c83306196f", string(#load("../fuzz/crashes/c63bf3c83306196f.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_c711b1d5276e1be0 :: proc(t: ^testing.T) {
run_test(t, "fuzz_c711b1d5276e1be0", string(#load("../fuzz/crashes/c711b1d5276e1be0.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_c767196d5f4fa9b5 :: proc(t: ^testing.T) {
run_test(t, "fuzz_c767196d5f4fa9b5", string(#load("../fuzz/crashes/c767196d5f4fa9b5.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_c82a9a4e80e2cb24 :: proc(t: ^testing.T) {
run_test(t, "fuzz_c82a9a4e80e2cb24", string(#load("../fuzz/crashes/c82a9a4e80e2cb24.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_c88b9c5155543d67 :: proc(t: ^testing.T) {
run_test(t, "fuzz_c88b9c5155543d67", string(#load("../fuzz/crashes/c88b9c5155543d67.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_c8df2a6263c56e3d :: proc(t: ^testing.T) {
run_test(t, "fuzz_c8df2a6263c56e3d", string(#load("../fuzz/crashes/c8df2a6263c56e3d.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_c9a56471e2f6761e :: proc(t: ^testing.T) {
run_test(t, "fuzz_c9a56471e2f6761e", string(#load("../fuzz/crashes/c9a56471e2f6761e.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_c9ddac9381eb506c :: proc(t: ^testing.T) {
run_test(t, "fuzz_c9ddac9381eb506c", string(#load("../fuzz/crashes/c9ddac9381eb506c.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_cabc65bbec5e50c5 :: proc(t: ^testing.T) {
run_test(t, "fuzz_cabc65bbec5e50c5", string(#load("../fuzz/crashes/cabc65bbec5e50c5.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_cb45d5fed93f0bf1 :: proc(t: ^testing.T) {
run_test(t, "fuzz_cb45d5fed93f0bf1", string(#load("../fuzz/crashes/cb45d5fed93f0bf1.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_cb8dea2ed1fe4209 :: proc(t: ^testing.T) {
run_test(t, "fuzz_cb8dea2ed1fe4209", string(#load("../fuzz/crashes/cb8dea2ed1fe4209.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_cce4ac5ccf91570e :: proc(t: ^testing.T) {
run_test(t, "fuzz_cce4ac5ccf91570e", string(#load("../fuzz/crashes/cce4ac5ccf91570e.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_cd1d4a2ac8aeaa43 :: proc(t: ^testing.T) {
run_test(t, "fuzz_cd1d4a2ac8aeaa43", string(#load("../fuzz/crashes/cd1d4a2ac8aeaa43.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_cd38ccd3eec386e9 :: proc(t: ^testing.T) {
run_test(t, "fuzz_cd38ccd3eec386e9", string(#load("../fuzz/crashes/cd38ccd3eec386e9.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_cd9e76ff5d4ccb08 :: proc(t: ^testing.T) {
run_test(t, "fuzz_cd9e76ff5d4ccb08", string(#load("../fuzz/crashes/cd9e76ff5d4ccb08.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_cde1b58350dba290 :: proc(t: ^testing.T) {
run_test(t, "fuzz_cde1b58350dba290", string(#load("../fuzz/crashes/cde1b58350dba290.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_ce5e146810c2a4eb :: proc(t: ^testing.T) {
run_test(t, "fuzz_ce5e146810c2a4eb", string(#load("../fuzz/crashes/ce5e146810c2a4eb.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_ce850b6fc6aa74f1 :: proc(t: ^testing.T) {
run_test(t, "fuzz_ce850b6fc6aa74f1", string(#load("../fuzz/crashes/ce850b6fc6aa74f1.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_ce93d6680b2917fe :: proc(t: ^testing.T) {
run_test(t, "fuzz_ce93d6680b2917fe", string(#load("../fuzz/crashes/ce93d6680b2917fe.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_d0df1afc43f8f7ab :: proc(t: ^testing.T) {
run_test(t, "fuzz_d0df1afc43f8f7ab", string(#load("../fuzz/crashes/d0df1afc43f8f7ab.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_d1475af90d064241 :: proc(t: ^testing.T) {
run_test(t, "fuzz_d1475af90d064241", string(#load("../fuzz/crashes/d1475af90d064241.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_d14a3c5e2154af44 :: proc(t: ^testing.T) {
run_test(t, "fuzz_d14a3c5e2154af44", string(#load("../fuzz/crashes/d14a3c5e2154af44.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_d161160fa4c6303f :: proc(t: ^testing.T) {
run_test(t, "fuzz_d161160fa4c6303f", string(#load("../fuzz/crashes/d161160fa4c6303f.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_d164fd17ac21c8ea :: proc(t: ^testing.T) {
run_test(t, "fuzz_d164fd17ac21c8ea", string(#load("../fuzz/crashes/d164fd17ac21c8ea.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_d18ae924631ef2d6 :: proc(t: ^testing.T) {
run_test(t, "fuzz_d18ae924631ef2d6", string(#load("../fuzz/crashes/d18ae924631ef2d6.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_d1c8b5078a5790a9 :: proc(t: ^testing.T) {
run_test(t, "fuzz_d1c8b5078a5790a9", string(#load("../fuzz/crashes/d1c8b5078a5790a9.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_d2521611869c67b6 :: proc(t: ^testing.T) {
run_test(t, "fuzz_d2521611869c67b6", string(#load("../fuzz/crashes/d2521611869c67b6.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_d28f2e934a0decea :: proc(t: ^testing.T) {
run_test(t, "fuzz_d28f2e934a0decea", string(#load("../fuzz/crashes/d28f2e934a0decea.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_d2c71f5cbd55aedd :: proc(t: ^testing.T) {
run_test(t, "fuzz_d2c71f5cbd55aedd", string(#load("../fuzz/crashes/d2c71f5cbd55aedd.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_d2daef927e060d10 :: proc(t: ^testing.T) {
run_test(t, "fuzz_d2daef927e060d10", string(#load("../fuzz/crashes/d2daef927e060d10.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_d36b5f0a7fbd433f :: proc(t: ^testing.T) {
run_test(t, "fuzz_d36b5f0a7fbd433f", string(#load("../fuzz/crashes/d36b5f0a7fbd433f.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_d3fe01054a47d6e5 :: proc(t: ^testing.T) {
run_test(t, "fuzz_d3fe01054a47d6e5", string(#load("../fuzz/crashes/d3fe01054a47d6e5.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_d47316af2a62c2db :: proc(t: ^testing.T) {
run_test(t, "fuzz_d47316af2a62c2db", string(#load("../fuzz/crashes/d47316af2a62c2db.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_d67bd4eb54293ee7 :: proc(t: ^testing.T) {
run_test(t, "fuzz_d67bd4eb54293ee7", string(#load("../fuzz/crashes/d67bd4eb54293ee7.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_d6880499ad8ac698 :: proc(t: ^testing.T) {
run_test(t, "fuzz_d6880499ad8ac698", string(#load("../fuzz/crashes/d6880499ad8ac698.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_d6ac7f3312a5dda3 :: proc(t: ^testing.T) {
run_test(t, "fuzz_d6ac7f3312a5dda3", string(#load("../fuzz/crashes/d6ac7f3312a5dda3.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_d743f917c8cd795c :: proc(t: ^testing.T) {
run_test(t, "fuzz_d743f917c8cd795c", string(#load("../fuzz/crashes/d743f917c8cd795c.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_d784407fd6e86720 :: proc(t: ^testing.T) {
run_test(t, "fuzz_d784407fd6e86720", string(#load("../fuzz/crashes/d784407fd6e86720.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_d9da63bf78d87fc8 :: proc(t: ^testing.T) {
run_test(t, "fuzz_d9da63bf78d87fc8", string(#load("../fuzz/crashes/d9da63bf78d87fc8.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_da06348f37ddaaed :: proc(t: ^testing.T) {
run_test(t, "fuzz_da06348f37ddaaed", string(#load("../fuzz/crashes/da06348f37ddaaed.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_daf713e04d17a412 :: proc(t: ^testing.T) {
run_test(t, "fuzz_daf713e04d17a412", string(#load("../fuzz/crashes/daf713e04d17a412.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_daf9a84b15161174 :: proc(t: ^testing.T) {
run_test(t, "fuzz_daf9a84b15161174", string(#load("../fuzz/crashes/daf9a84b15161174.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_db8b5569a41bdb2f :: proc(t: ^testing.T) {
run_test(t, "fuzz_db8b5569a41bdb2f", string(#load("../fuzz/crashes/db8b5569a41bdb2f.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_de1f4c01961b4e38 :: proc(t: ^testing.T) {
run_test(t, "fuzz_de1f4c01961b4e38", string(#load("../fuzz/crashes/de1f4c01961b4e38.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_de50705907fab825 :: proc(t: ^testing.T) {
run_test(t, "fuzz_de50705907fab825", string(#load("../fuzz/crashes/de50705907fab825.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_de8dfc348cc54b01 :: proc(t: ^testing.T) {
run_test(t, "fuzz_de8dfc348cc54b01", string(#load("../fuzz/crashes/de8dfc348cc54b01.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_ded5db472e604e9e :: proc(t: ^testing.T) {
run_test(t, "fuzz_ded5db472e604e9e", string(#load("../fuzz/crashes/ded5db472e604e9e.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_df1b699c04e1092b :: proc(t: ^testing.T) {
run_test(t, "fuzz_df1b699c04e1092b", string(#load("../fuzz/crashes/df1b699c04e1092b.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_dfe5b139345145eb :: proc(t: ^testing.T) {
run_test(t, "fuzz_dfe5b139345145eb", string(#load("../fuzz/crashes/dfe5b139345145eb.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_e0033262afdd1459 :: proc(t: ^testing.T) {
run_test(t, "fuzz_e0033262afdd1459", string(#load("../fuzz/crashes/e0033262afdd1459.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_e09cf40d2f2ccca4 :: proc(t: ^testing.T) {
run_test(t, "fuzz_e09cf40d2f2ccca4", string(#load("../fuzz/crashes/e09cf40d2f2ccca4.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_e16451be2c9f0469 :: proc(t: ^testing.T) {
run_test(t, "fuzz_e16451be2c9f0469", string(#load("../fuzz/crashes/e16451be2c9f0469.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_e2cab6afc8c8c58a :: proc(t: ^testing.T) {
run_test(t, "fuzz_e2cab6afc8c8c58a", string(#load("../fuzz/crashes/e2cab6afc8c8c58a.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_e3579f2009d3104f :: proc(t: ^testing.T) {
run_test(t, "fuzz_e3579f2009d3104f", string(#load("../fuzz/crashes/e3579f2009d3104f.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_e4259a16e0a55908 :: proc(t: ^testing.T) {
run_test(t, "fuzz_e4259a16e0a55908", string(#load("../fuzz/crashes/e4259a16e0a55908.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_e445d0cbe28cae4f :: proc(t: ^testing.T) {
run_test(t, "fuzz_e445d0cbe28cae4f", string(#load("../fuzz/crashes/e445d0cbe28cae4f.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_e4d8d1e9a7531ae0 :: proc(t: ^testing.T) {
run_test(t, "fuzz_e4d8d1e9a7531ae0", string(#load("../fuzz/crashes/e4d8d1e9a7531ae0.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_e579f6cf891b7960 :: proc(t: ^testing.T) {
run_test(t, "fuzz_e579f6cf891b7960", string(#load("../fuzz/crashes/e579f6cf891b7960.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_e661944b53b90a82 :: proc(t: ^testing.T) {
run_test(t, "fuzz_e661944b53b90a82", string(#load("../fuzz/crashes/e661944b53b90a82.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_e6c46ad38d1a2e01 :: proc(t: ^testing.T) {
run_test(t, "fuzz_e6c46ad38d1a2e01", string(#load("../fuzz/crashes/e6c46ad38d1a2e01.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_e727bac22e0958c3 :: proc(t: ^testing.T) {
run_test(t, "fuzz_e727bac22e0958c3", string(#load("../fuzz/crashes/e727bac22e0958c3.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_e79e99ebe4f65338 :: proc(t: ^testing.T) {
run_test(t, "fuzz_e79e99ebe4f65338", string(#load("../fuzz/crashes/e79e99ebe4f65338.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_e919bc00358b8fbc :: proc(t: ^testing.T) {
run_test(t, "fuzz_e919bc00358b8fbc", string(#load("../fuzz/crashes/e919bc00358b8fbc.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_ea16c567a4848a3c :: proc(t: ^testing.T) {
run_test(t, "fuzz_ea16c567a4848a3c", string(#load("../fuzz/crashes/ea16c567a4848a3c.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_eb8493aa056d6d56 :: proc(t: ^testing.T) {
run_test(t, "fuzz_eb8493aa056d6d56", string(#load("../fuzz/crashes/eb8493aa056d6d56.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_ec9fd134c59b3d75 :: proc(t: ^testing.T) {
run_test(t, "fuzz_ec9fd134c59b3d75", string(#load("../fuzz/crashes/ec9fd134c59b3d75.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_eea748a29c1ddeda :: proc(t: ^testing.T) {
run_test(t, "fuzz_eea748a29c1ddeda", string(#load("../fuzz/crashes/eea748a29c1ddeda.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_f0700017d0e6c576 :: proc(t: ^testing.T) {
run_test(t, "fuzz_f0700017d0e6c576", string(#load("../fuzz/crashes/f0700017d0e6c576.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_f1cc9941ece725c4 :: proc(t: ^testing.T) {
run_test(t, "fuzz_f1cc9941ece725c4", string(#load("../fuzz/crashes/f1cc9941ece725c4.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_f2c49606aabf7050 :: proc(t: ^testing.T) {
run_test(t, "fuzz_f2c49606aabf7050", string(#load("../fuzz/crashes/f2c49606aabf7050.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_f2feb10670f573df :: proc(t: ^testing.T) {
run_test(t, "fuzz_f2feb10670f573df", string(#load("../fuzz/crashes/f2feb10670f573df.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_f3123c4720031b71 :: proc(t: ^testing.T) {
run_test(t, "fuzz_f3123c4720031b71", string(#load("../fuzz/crashes/f3123c4720031b71.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_f39adef3b23bf31b :: proc(t: ^testing.T) {
run_test(t, "fuzz_f39adef3b23bf31b", string(#load("../fuzz/crashes/f39adef3b23bf31b.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_f4f60aff3b537bae :: proc(t: ^testing.T) {
run_test(t, "fuzz_f4f60aff3b537bae", string(#load("../fuzz/crashes/f4f60aff3b537bae.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_f4f7251704b1d446 :: proc(t: ^testing.T) {
run_test(t, "fuzz_f4f7251704b1d446", string(#load("../fuzz/crashes/f4f7251704b1d446.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_f6968e0ce0abe6cd :: proc(t: ^testing.T) {
run_test(t, "fuzz_f6968e0ce0abe6cd", string(#load("../fuzz/crashes/f6968e0ce0abe6cd.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_f6b694f0aa08b5c5 :: proc(t: ^testing.T) {
run_test(t, "fuzz_f6b694f0aa08b5c5", string(#load("../fuzz/crashes/f6b694f0aa08b5c5.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_f7bee4971d7a92b2 :: proc(t: ^testing.T) {
run_test(t, "fuzz_f7bee4971d7a92b2", string(#load("../fuzz/crashes/f7bee4971d7a92b2.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_f7f5c532581bc10d :: proc(t: ^testing.T) {
run_test(t, "fuzz_f7f5c532581bc10d", string(#load("../fuzz/crashes/f7f5c532581bc10d.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_f80407ce532d78e3 :: proc(t: ^testing.T) {
run_test(t, "fuzz_f80407ce532d78e3", string(#load("../fuzz/crashes/f80407ce532d78e3.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_f833b39a3f4dbf42 :: proc(t: ^testing.T) {
run_test(t, "fuzz_f833b39a3f4dbf42", string(#load("../fuzz/crashes/f833b39a3f4dbf42.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_f86737812d889468 :: proc(t: ^testing.T) {
run_test(t, "fuzz_f86737812d889468", string(#load("../fuzz/crashes/f86737812d889468.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_f9b02badc3fda32f :: proc(t: ^testing.T) {
run_test(t, "fuzz_f9b02badc3fda32f", string(#load("../fuzz/crashes/f9b02badc3fda32f.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_faad85b0d958695d :: proc(t: ^testing.T) {
run_test(t, "fuzz_faad85b0d958695d", string(#load("../fuzz/crashes/faad85b0d958695d.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_faf945356a4f65be :: proc(t: ^testing.T) {
run_test(t, "fuzz_faf945356a4f65be", string(#load("../fuzz/crashes/faf945356a4f65be.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_fb70e0058412a6b0 :: proc(t: ^testing.T) {
run_test(t, "fuzz_fb70e0058412a6b0", string(#load("../fuzz/crashes/fb70e0058412a6b0.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_fbbd9582254d67ea :: proc(t: ^testing.T) {
run_test(t, "fuzz_fbbd9582254d67ea", string(#load("../fuzz/crashes/fbbd9582254d67ea.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_fc4d3b41b2747e89 :: proc(t: ^testing.T) {
run_test(t, "fuzz_fc4d3b41b2747e89", string(#load("../fuzz/crashes/fc4d3b41b2747e89.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_fd36a89532b7151f :: proc(t: ^testing.T) {
run_test(t, "fuzz_fd36a89532b7151f", string(#load("../fuzz/crashes/fd36a89532b7151f.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_fdd8fed95438fd67 :: proc(t: ^testing.T) {
run_test(t, "fuzz_fdd8fed95438fd67", string(#load("../fuzz/crashes/fdd8fed95438fd67.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_fe3ce23eb31cc8b0 :: proc(t: ^testing.T) {
run_test(t, "fuzz_fe3ce23eb31cc8b0", string(#load("../fuzz/crashes/fe3ce23eb31cc8b0.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_ff337c38918e4111 :: proc(t: ^testing.T) {
run_test(t, "fuzz_ff337c38918e4111", string(#load("../fuzz/crashes/ff337c38918e4111.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_ff353183407ba29c :: proc(t: ^testing.T) {
run_test(t, "fuzz_ff353183407ba29c", string(#load("../fuzz/crashes/ff353183407ba29c.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_ffd3458647088ce1 :: proc(t: ^testing.T) {
run_test(t, "fuzz_ffd3458647088ce1", string(#load("../fuzz/crashes/ffd3458647088ce1.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_infinite_loop_mangling :: proc(t: ^testing.T) {
run_test(t, "fuzz_infinite_loop_mangling", string(#load("../fuzz/crashes/infinite_loop_mangling.odin")), 0,
				diff = false, no_run = true)
}
@(test) fuzz_regalloc_ioob :: proc(t: ^testing.T) {
run_test(t, "fuzz_regalloc_ioob", string(#load("../fuzz/crashes/regalloc_ioob.odin")), 0,
				diff = false, no_run = true)
}
when #config(BENCH_TESTS, false) {
main :: proc() {
NAMES := []string{
`simplest`,
`basic_arithmetic`,
`comptime_integer_operations`,
`comptime_scalar_conversions`,
`comptime_initializers`,
`comptime_when_declarations`,
`comptime_top_level_when`,
`comptime_polymorphic_when`,
`comptime_conditional_expressions`,
`comptime_integer_literal_boundaries`,
`fail_comptime_integer_literal_ranges`,
`fail_comptime_division_by_zero`,
`fail_comptime_negative_shift`,
`fail_comptime_when_conditions`,
`fail_comptime_assertions`,
`fail_comptime_panics`,
`fail_comptime_config_defaults`,
`fail_comptime_conversions`,
`fail_comptime_operand_types`,
`fail_comptime_config_types`,
`fail_comptime_config_ranges`,
`fail_comptime_config_syntax`,
`all_integer_operators`,
`narrow_unsigned_integer_widening`,
`narrow_signed_integer_widening`,
`narrow_integer_widening_memory_boundaries`,
`all_unsigned_integer_operators`,
`all_signed_integer_operators`,
`bitwise_ops_with_constants`,
`bitwise_ops_through_pointers`,
`bitwise_ops_sized_through_pointers`,
`simple_2_adress_self_conflict`,
`more_complex_2_adress_self_conflict`,
`force_spill_with_simple_addition`,
`simple_varialbes`,
`variables_that_create_register_pressure`,
`variables_that_create_even_more_register_pressure`,
`simple_if_statement`,
`if_with_initializer`,
`fail_if_initializer_scope`,
`wasm_if_nested_diamonds`,
`wasm_if_loop_in_then`,
`wasm_if_loops_in_both_arms`,
`wasm_if_nested_early_returns`,
`wasm_if_nested_break_and_continue`,
`wasm_if_short_circuit_joins`,
`wasm_if_calls_in_both_arms`,
`wasm_if_labelled_loop_exits`,
`wasm_if_side_effecting_nested_diamonds`,
`wasm_if_sequential_joins_after_calls`,
`wasm_if_nested_memory_effects`,
`wasm_if_guarded_division_stays_conditional`,
`wasm_if_empty_arms_and_else_if`,
`wasm_if_conditional_loop_backedges`,
`wasm_if_shared_loop_exits`,
`wasm_if_switch_joins`,
`wasm_if_loop_carried_parallel_values`,
`wasm_if_returns_inside_loop_arms`,
`wasm_if_continue_opposite_early_return`,
`if_statement_with_register_pressure`,
`if_statement_peepholes`,
`different_shift_peeps`,
`exhaustive_mem_shift_peeps`,
`unary_ops`,
`integer_conversion_narrowing_across_widths`,
`extend_reduce_integer_chain`,
`loops`,
`c_style_for_loops`,
`c_style_for_omitted_clauses`,
`c_style_for_continue_and_break`,
`c_style_for_initializer_scope`,
`c_style_for_labelled_control`,
`c_style_for_returning_body`,
`integer_range_iteration`,
`integer_range_empty_and_singleton`,
`integer_range_typed_bounds`,
`integer_range_bound_evaluation`,
`integer_range_continue_and_labelled_control`,
`integer_range_inclusive_limits`,
`integer_range_initializer_scope`,
`fail_c_style_for_condition`,
`fail_c_style_for_initializer_scope`,
`fail_c_style_for_post_scope`,
`fail_integer_range_bounds`,
`fail_integer_range_bindings`,
`fail_integer_range_scope`,
`fail_integer_range_reverse`,
`nested_loops`,
`rotated_nested_loops`,
`exemplar_affine_loop`,
`affine_loop_different_liverange_induction`,
`consecutive_loops`,
`loop_edge_cases`,
`infinite_loops`,
`inner_loop_only_breaks_outer`,
`inner_loop_continues_outer`,
`loop_unreachable_tail_after_labelled_break_crash`,
`loop_sibling_continue_outer_regalloc_blowup`,
`nested_infinite_loop`,
`infinite_loop_with_control_flow`,
`induction_strength_reduction`,
`functions`,
`regalloc_pressure_across_calls`,
`some_nested_fuction_calls`,
`multiple_returns`,
`pointers`,
`pointers_dynamic_add_opt`,
`loads_and_stores_of_different_sizes`,
`structs`,
`structs_with_differnt_datatypes`,
`structs_trigger_displacement_bug`,
`frontend_peepholes_on_function_args`,
`stress_testing_structs`,
`mixed_2_register_op`,
`pass_stack_in_calls`,
`struct_passed_by_value_is_copied`,
`nested_struct_passed_by_value`,
`bool_values_stored_and_negated`,
`comparison_result_as_integer`,
`nested_pointer_double_deref`,
`integer_multiplication_truncation`,
`subword_register_multiply`,
`subword_signed_division`,
`compound_divide_and_modulo_assign`,
`compound_and_not_assign`,
`unsigned_negation_wraps`,
`unsigned_cast_wraps_to_max`,
`subword_return_values`,
`signed_subword_division_widening_bug`,
`signed_widening_cast_bug`,
`signed_cast_through_truncation_bug`,
`signed_subword_multiply_widening_bug`,
`parallel_assignment_swap_bug`,
`eight_bit_register_multiply_crash`,
`signed_i8_division_needs_cbw_not_cqo`,
`signed_i32_division_needs_cdq_not_cqo`,
`comparison_ge_gt_not_commutative`,
`load_must_not_sink_past_aliasing_store`,
`narrowing_cast_leaves_dirty_upper_bits`,
`two_register_struct_arg_fuel_accounting`,
`eliminate_phi_with_direct_cycle`,
`proper_stack_alignemnt`,
`trigger_comparison_with_load`,
`basic_arrays`,
`scaled_index_sib_operations`,
`basic_slices`,
`basic_strings`,
`mutable_global`,
`global_peepholes`,
`json_validator`,
`mem2reg_local_struct_scalar_promotion`,
`mem2reg_struct_field_conditional_phi`,
`mem2reg_struct_accumulator_in_loop`,
`mem2reg_nested_struct_promotion`,
`mem2reg_struct_copy_promotion`,
`mem2reg_multiple_structs_register_pressure`,
`mem2reg_partially_initialized_struct`,
`mem2reg_struct_returned_then_mutated`,
`mem2reg_mixed_size_field_promotion`,
`mem2reg_struct_feeds_another_struct`,
`mem2reg_struct_field_swap`,
`mem2reg_local_pointer_to_struct_non_escaping`,
`mem2reg_nested_struct_loop_with_conditional`,
`mem2reg_conditional_store_no_else`,
`mem2reg_conditional_store_empty_then_reads_both`,
`mem2reg_conditional_store_cross_field_after_merge`,
`mem2reg_conditional_store_then_call_reads_merge`,
`mem2reg_loop_continue_carries_field`,
`zero_initialized_static_aggregate`,
`free_list_allocator`,
`multi_return_two_scalars_destructured`,
`multi_return_two_scalars_into_existing_vars`,
`multi_return_four_i32_fit_in_registers`,
`multi_return_three_ints_overflow_registers`,
`multi_return_four_ints_overflow_registers`,
`multi_return_last_value_large_struct`,
`multi_return_scalar_and_small_struct`,
`multi_return_ignore_some_values`,
`multi_return_feeds_directly_into_call`,
`multi_return_with_input_params`,
`multi_return_two_small_structs`,
`multi_return_used_in_expression`,
`multi_return_mixed_sizes_with_large_tail`,
`multi_pointers`,
`memopt_crash_on_indexing_digits`,
`basic_float_arithmetic`,
`float_force_spill_with_simple_addition`,
`all_f32_operators`,
`all_f64_operators`,
`float_ops_with_constants`,
`float_ops_through_pointers`,
`float_ops_sized_through_pointers`,
`float_unary_neg`,
`float_comparison_peepholes`,
`float_comparison_with_load`,
`float_conversions`,
`frontend_emits_Conv_float_to_int`,
`frontend_emits_U_Conv_float_to_int`,
`frontend_emits_Conv_int_to_float`,
`enum_int_to_float_preserves_signed_conversion`,
`frontend_emits_U_Conv_int_to_float`,
`frontend_emits_Conv_f32_to_f64`,
`frontend_emits_Conv_f64_to_f32`,
`float_loads_and_stores_of_different_sizes`,
`float_variables_that_create_register_pressure`,
`float_variables_that_create_even_more_register_pressure`,
`float_if_statement_with_register_pressure`,
`float_regalloc_pressure_across_calls`,
`float_args_passed_on_stack`,
`float_subword_conversions_round_trip`,
`signed_integer_materialized_compares`,
`unsigned_integer_materialized_compares`,
`float_materialized_compares`,
`integer_materialized_compares_with_immediate`,
`integer_materialized_compares_with_load`,
`float_materialized_compares_with_load`,
`integer_materialized_compares_with_folded_load`,
`float_materialized_compares_with_folded_load`,
`crash_in_gcm_on_two_loops_nested_in_a_loop`,
`foreign_block`,
`enum_basic_values`,
`enum_explicit_values`,
`enum_backing_type`,
`enum_comparison`,
`enum_implicit_selector`,
`enum_in_struct`,
`enum_value_switch`,
`enum_as_param`,
`union_assert`,
`union_type_switch`,
`union_nil_check`,
`union_reassign_variant`,
`union_struct_member`,
`forwarded_union_payload_copy_keeps_the_neighbouring_field`,
`union_type_switch_default`,
`generic_fuctions`,
`function_pointers`,
`BUG2_alias_through_pointer_stored_in_struct_field`,
`parametrized_structs`,
`bad_arg_pass`,
`float_const`,
`basic_simd`,
`exhaustive_simd_accs`,
`inlined_trap_before_normal_control_flow`,
`ne_with_zero_is_not_identity`,
`store_feeding_a_memcpy_source_is_wrongly_dead_store_eliminated`,
`memcpify_ignores_the_loop_start_index`,
`memcpify_turns_a_strided_loop_into_a_contiguous_copy`,
`constant_folding_a_division_by_zero_crashes_the_compiler`,
`sroa_of_a_partially_initialized_struct_crashes_the_compiler`,
`i8_multiply_missing_REX_on_imul_r_m8`,
`indirect_call_through_high_register_missing_REX_B`,
`shift_count_larger_than_operand_width`,
`float_equality_with_NaN_ignores_the_parity_flag`,
`constant_shift_amount_larger_than_operand_width`,
`scalar_shift_boundaries`,
`division_and_remainder_by_powers_of_two_at_every_width`,
`boolean_chains_test_the_comparison_directly`,
`byte_lane_equality_masks_and_their_lowest_bits`,
`mixed_width_shift_counts`,
`u64_to_f64_conversion_uses_signed_cvtsi2sd`,
`f64_to_u32_conversion_uses_signed_cvttsd2si`,
`float_spill_to_spill_move_writes_8_bytes_below_the_slot`,
`float_compare_against_indexed_memory_drops_REX_X`,
`regalloc_split_cleanup_removes_wrong_phi_from_schedule`,
`too_many_loop_carried_values_panics_regalloc`,
`loop_variable_only_written_inside_loop_keeps_pre_loop_value`,
`regalloc_coalescing_merges_interfering_live_ranges`,
`loop_write_only_variable_lost_on_early_break`,
`break_inside_switch_case_exits_the_enclosing_loop`,
`switch_break_labels_and_continue_target_the_correct_scope`,
`fail_switch_fallthrough_is_unsupported`,
`signed_constant_folding_on_narrowed_integers`,
`f32_demotion_of_a_constant_does_not_round`,
`zero_init_slot_splitting_index_out_of_range`,
`zero_init_only_partially_zeroes_non_power_of_two_run`,
`short_circuit_and_or_crashes_the_compiler`,
`short_circuit_expressions_preserve_side_effects`,
`load_forwarding_past_overlapping_store_of_different_size`,
`memopt_renames_local_with_mismatched_access_sizes`,
`memopt_narrow_store_into_wide_slot`,
`load_forwarding_does_not_reach_a_peephole_fixpoint`,
`fail_type_mismatches`,
`fail_undeclared_names`,
`fail_bad_control_flow`,
`fail_bad_operands`,
`fail_bad_enums_and_unions`,
`fail_recursive_types_by_value`,
`fail_bad_generics`,
`size_of_check`,
`fail_bad_returns_and_builtins`,
`fail_bad_literals_and_types`,
`fail_unsupported_constructs`,
`fail_uninferable_polymorphism`,
`nested_ifs_with_identical_condition`,
`empty_loops_get_killed`,
`sccp_trivial`,
`sccp_more_interesting`,
`sccp_integer_range_folding`,
`sccp_unsigned_range_folding`,
`sccp_float_nan_folding`,
`arm_negative_constant_preserves_zero_halfwords`,
`wasm_u32_constant_uses_signed_i32_leb_encoding`,
`memcpy_conversion_preserves_overlapping_loop_dependencies`,
`count_trailing_zeros_examines_all_64_bits`,
`count_trailing_zeros_of_a_narrow_zero_uses_its_own_width`,
`count_ones_of_every_integer_width`,
`simd_byte_mask_extracts_least_significant_bits`,
`simd_word_mask_extracts_one_bit_per_lane`,
`simd_byte_reduction_wraps_before_widening`,
`memset_conversion_preserves_reads_inside_the_loop`,
`copy_from_an_interior_offset_preserves_destination_layout`,
`partial_copy_preserves_bytes_after_its_end`,
`conditional_copy_preserves_destination_on_the_other_branch`,
`parameter_offset_does_not_hide_an_alias_to_an_escaped_local`,
`global_compound_literals`,
`global_absolute_pointers_and_zero_initialization`,
`global_nested_slice_literals`,
`global_string_aggregates`,
`global_procedure_pointer_tables`,
`local_static_pointer_aggregates`,
`fail_global_dangling_pointer_read`,
`fail_global_constant_index_out_of_bounds`,
`fail_global_constant_slice_out_of_bounds`,
`fail_global_relocatable_pointer_to_integer`,
`global_self_referential_pointer_initializer`,
`global_self_referential_aggregate_initializer`,
`global_mutually_referential_initializers`,
`named_self_referential_struct`,
`named_mutually_recursive_structs`,
`named_struct_union_through_pointer`,
`fail_anonymous_structs_are_distinct`,
`named_local_types_per_proc`,
`named_local_types_in_generic_procs`,
`named_types_in_nested_procs`,
`fail_named_type_display`,
`named_poly_struct_identity`,
`named_enums`,
`named_unions_and_type_switch`,
`named_structs_by_value`,
`named_type_globals`,
`distinct_scalar_types`,
`distinct_composite_types`,
`distinct_constants_globals_and_generics`,
`distinct_conversions_and_transmutes`,
`transmute_between_floats_and_integers`,
`union_params_from_variant_values`,
`generic_param_type_literals_are_shared`,
`fail_generic_param_type_literals_are_shared`,
`fail_distinct_assignability`,
`fail_distinct_declarations`,
`raw_union_and_align_layouts`,
`raw_union_type_punning`,
`raw_union_nested_in_structs_and_arrays`,
`raw_union_and_aligned_structs_by_value`,
`raw_union_composite_literals`,
`fail_struct_directives`,
`float_int_store_forwarding_f32_store_u32_load`,
`float_int_store_forwarding_u32_store_f32_load`,
`float_int_store_forwarding_f64_store_u64_load`,
`float_int_store_forwarding_u64_store_f64_load`,
`float_int_store_forwarding_f64_struct_by_value`,
`float_int_store_forwarding_f32_pair_struct_by_value`,
`float_int_store_forwarding_raw_union_punning`,
`mixed_access_sizes_after_zero_init`,
`two_locals_read_through_loops_dead_node`,
`address_taken_locals_in_switch_clauses`,
`bit_set_enum_operators`,
`bit_set_integer_ranges`,
`bit_set_iteration`,
`bit_set_storage_and_conversions`,
`fail_bit_set_declarations_and_conversions`,
`card_and_count_ones_converted_to_other_widths`,
`bit_field_reads_of_every_field_kind`,
`bit_field_writes_and_truncation`,
`bit_field_through_pointers_and_nested_containers`,
`bit_field_constants_literals_and_conversions`,
`fail_bit_field_declarations_and_accesses`,
`field_tags`,
`field_tags_in_struct_conversions`,
`fail_field_tags_in_struct_conversions`,
`unsigned_fixed_point_multiply_of_every_integer_width`,
`int128_add_and_sub_carry_across_the_halves`,
`int128_comparisons_around_the_sign_bit_and_equal_high_halves`,
`int128_shifts_by_constant_and_runtime_counts`,
`int128_multiply_overflowing_into_the_high_half`,
`int128_transmute_and_memory_layout`,
`int128_conversions_to_and_from_every_integer_width`,
`int128_globals_constants_fields_arrays_params_and_returns`,
`int128_constant_folding`,
`int128_divide_and_modulo_through_libgcc`,
`int128_float_conversions_through_libgcc`,
`fail_int128_literals_and_unsupported_uses`,
`widen_elimination`,
`atomic_load_and_store_of_every_width`,
`atomic_rmw_ops_return_the_old_value`,
`atomic_rmw_ops_of_every_width_with_discarded_results`,
`atomic_rmw_ops_of_narrow_widths_keep_the_result`,
`atomic_compare_exchange_success_and_failure`,
`atomic_compare_exchange_keeps_the_expected_value_alive`,
`atomic_store_keeps_the_stored_value_alive`,
`atomic_ops_inside_bounded_loops`,
`atomic_ops_through_pointers_and_fields`,
`atomic_fences_between_plain_memory_ops`,
`atomic_ops_mixed_with_plain_loads_and_stores`,
`atomic_ops_on_signed_narrow_fields_at_offsets`,
`thread_local_scalars_load_store_and_address`,
`thread_local_struct_through_pointers_inside_loops`,
`volatile_load_and_store_of_every_width`,
`volatile_accesses_of_the_same_address_are_not_merged`,
`volatile_ops_inside_bounded_loops`,
`loop_stores_are_not_turned_into_memset_or_memcpy_around_volatile_ops`,
`volatile_ops_through_pointers_and_fields`,
`volatile_ops_mixed_with_plain_loads_and_stores`,
`conditional_volatile_ops_are_not_speculated`,
`sccp_extension_ranges`,
`folded_load_is_not_moved_into_the_loop_below_a_store`,
`simd_word_lanes_compare_whole_words`,
`simd_dword_lanes_compare_whole_dwords`,
`simd_qword_lanes_compare_whole_qwords`,
`simd_byte_compare_mask_extracted_as_wider_lanes`,
`simd_arithmetic_on_vectors_at_odd_offsets`,
`commutative_mul_hi_keeps_its_rax_operand_in_place`,
`fuzz_0092546c2ab7b49f`,
`fuzz_00f1be4a1ea4c499`,
`fuzz_0203aad88c140351`,
`fuzz_020e7d7b509381a0`,
`fuzz_02673e56f2159a4e`,
`fuzz_0300bc5a94ebd3af`,
`fuzz_044a9f73f8db9d13`,
`fuzz_048509bec2ef3bb9`,
`fuzz_0639bf08564343ff`,
`fuzz_068fc5df76c88f61`,
`fuzz_069a251c71fc3043`,
`fuzz_0721e65acd7c7baa`,
`fuzz_076e66b03bf6584e`,
`fuzz_081d97c336cd27bb`,
`fuzz_088773ea2bbe5965`,
`fuzz_088bf8698eb2da5a`,
`fuzz_08960d11e8c26acb`,
`fuzz_09a19b37d950fc2e`,
`fuzz_0a3c7f02d65f8033`,
`fuzz_0c008bb460b13098`,
`fuzz_0c29003c756e499f`,
`fuzz_0da73fc427a77604`,
`fuzz_0e1349de81e29ee5`,
`fuzz_0e663438dc44ecbf`,
`fuzz_0e9da6ef50b197b9`,
`fuzz_0f85d4dd001b9431`,
`fuzz_0fb906ca568cdee0`,
`fuzz_0fd938d1b418c758`,
`fuzz_1128e8299edbd793`,
`fuzz_1165d2dfb8a513a3`,
`fuzz_126b4ef223591fc9`,
`fuzz_12a994b2014ac1cd`,
`fuzz_138174df7dd90a57`,
`fuzz_13b6eff7bae728c5`,
`fuzz_143ba6c4d15b7e71`,
`fuzz_15731d5e0aec9b44`,
`fuzz_15d35511bb00b118`,
`fuzz_16007f507fa7313c`,
`fuzz_1618cdf5939ed310`,
`fuzz_1855af8e09d37924`,
`fuzz_19ed1211a3af552b`,
`fuzz_1a283fe9c6771942`,
`fuzz_1a78995eb6d569de`,
`fuzz_1b73310311298bd7`,
`fuzz_1b80b8ed7c18cc63`,
`fuzz_1b9796c125f9c23c`,
`fuzz_1b990e07ea5f40a9`,
`fuzz_1c0d080360e500fa`,
`fuzz_1c6e8391c36411bb`,
`fuzz_1d2d301480f63b51`,
`fuzz_1db67484c727f010`,
`fuzz_1e13b7033be8b60d`,
`fuzz_1e92fe38344efb51`,
`fuzz_1eacbfeb5cf75727`,
`fuzz_1ee069b9a37f28bd`,
`fuzz_1fb209daadec6826`,
`fuzz_1fc74b88d64644e5`,
`fuzz_2117fcce8bd2b93a`,
`fuzz_217a98acdaee5a33`,
`fuzz_21e7b1c4e9fe9be9`,
`fuzz_21ef248e190e758a`,
`fuzz_22a8cf775f123a89`,
`fuzz_230f522f6aecda3f`,
`fuzz_23110c58f5712061`,
`fuzz_239d268ed3d47b00`,
`fuzz_2445bb70534299d3`,
`fuzz_249b0ac791d5b057`,
`fuzz_249ce1e746c14e61`,
`fuzz_24b8480a09b4802d`,
`fuzz_25e5f177ed580c1e`,
`fuzz_26dcbdc912b96b8c`,
`fuzz_27dd55a810f5fd1a`,
`fuzz_280ceaf20119fbbe`,
`fuzz_28bb3ccdb42d53f4`,
`fuzz_2915d05b950657f9`,
`fuzz_29fba7ecfb5edbb4`,
`fuzz_2af086ae67895e5b`,
`fuzz_2b03b533ea8e11c3`,
`fuzz_2bb8196a143d300d`,
`fuzz_2bbac7f57028c127`,
`fuzz_2c701dbd10c82f30`,
`fuzz_2d70765ec813fbda`,
`fuzz_2d92e1c8947b7ef5`,
`fuzz_2ddb05ec4c680ea0`,
`fuzz_2e17ddfd8d478784`,
`fuzz_2fad23e9030f5586`,
`fuzz_30ca0993dc9f6db2`,
`fuzz_326fadd3736dc694`,
`fuzz_35306c83802798aa`,
`fuzz_3694d612238b7386`,
`fuzz_3695c625229fd001`,
`fuzz_3803231e08409fc2`,
`fuzz_381d75b8095cc524`,
`fuzz_38a20d655454e587`,
`fuzz_38ba14359fb7afac`,
`fuzz_38fe5865904d7b82`,
`fuzz_39c4666c970103c1`,
`fuzz_3a7d87cfa469724c`,
`fuzz_3adeef555cffaa37`,
`fuzz_3af9528b9ce7cb0b`,
`fuzz_3b58882c836ff6fb`,
`fuzz_3c4e76e6f0f02506`,
`fuzz_3d4d5dfc9cdf482e`,
`fuzz_3d64d7eb5f6b9335`,
`fuzz_3d770803ed79939d`,
`fuzz_3e3050d7cd2b15e9`,
`fuzz_3edba3e2b0bc9681`,
`fuzz_3f7c88eb2c7a7fd8`,
`fuzz_3fd1d1e8d47643ac`,
`fuzz_405a628c1c0b8ed6`,
`fuzz_40affc6de18ecd36`,
`fuzz_40bd31b0c24b08fc`,
`fuzz_417892a93d85da25`,
`fuzz_41e6d69d11160a54`,
`fuzz_4218fb108a4b7066`,
`fuzz_42d391c83249c4b5`,
`fuzz_44e67e02ec76d835`,
`fuzz_452be132408e7ca3`,
`fuzz_45304486798098df`,
`fuzz_4575111653a305f0`,
`fuzz_460039c96c6a5c7f`,
`fuzz_460659a4dfc0f365`,
`fuzz_470207f2655715f6`,
`fuzz_48764a68702cdeef`,
`fuzz_491a3ef3d1338b50`,
`fuzz_492be58db3d27ba4`,
`fuzz_4a34eeedb271c985`,
`fuzz_4afc2a59d454f384`,
`fuzz_4b0077f8373bf5f2`,
`fuzz_4b032e8fba38315b`,
`fuzz_4b6164d028fc95ee`,
`fuzz_4b64ac357600a6c9`,
`fuzz_4bb848413363b221`,
`fuzz_4c3f41acb4d28e26`,
`fuzz_4c97ce05daec0e0b`,
`fuzz_4cd81617d34c8bbd`,
`fuzz_4d66871ae5ce9558`,
`fuzz_4e86264ac19ef2fc`,
`fuzz_4ea5de0da090777d`,
`fuzz_4eb78b4440de8e76`,
`fuzz_4efb0edab9b1cfe1`,
`fuzz_4ff67888e732768d`,
`fuzz_50993f42196b8123`,
`fuzz_517bc3714f1680fd`,
`fuzz_545f27c8e429b07a`,
`fuzz_548b0b164a585630`,
`fuzz_54ef1e094482dea3`,
`fuzz_5548ff415bcc962a`,
`fuzz_5550031bfa15fd73`,
`fuzz_55c5b58651ebdb08`,
`fuzz_56c9b37c378020c3`,
`fuzz_57ed050ce842d3d9`,
`fuzz_58138253e0fbcf01`,
`fuzz_583bdae3ebb07ccb`,
`fuzz_592d96053ad2bcae`,
`fuzz_5a3cc60282a7ceb7`,
`fuzz_5aaf244ff7ba6a61`,
`fuzz_5adc0761d1b5d5fb`,
`fuzz_5bb5d90d19412b98`,
`fuzz_5c2db720e498b777`,
`fuzz_5cddd212dc714a98`,
`fuzz_5e66f501c1ca8a38`,
`fuzz_5e827ebb0a4fb9ae`,
`fuzz_5f84cbf2490ef96d`,
`fuzz_5f99aa3ed1eca8d7`,
`fuzz_5fbd68babed33315`,
`fuzz_5fc14a55ff58a080`,
`fuzz_6069c4c3375a242b`,
`fuzz_60c0f6e637d06ea6`,
`fuzz_6134f434691cc1de`,
`fuzz_61b129a0f6184749`,
`fuzz_63ec86085f114052`,
`fuzz_63f5f663b19dc6bd`,
`fuzz_642e1fe1201fdefd`,
`fuzz_64c42df6eb6c1d9a`,
`fuzz_67370eada956f876`,
`fuzz_6804b64ee0c79299`,
`fuzz_6a0f4bdd81a92b71`,
`fuzz_6b88fb018f1555d4`,
`fuzz_6bf96799eae2e2ff`,
`fuzz_6ca1dc1325565c32`,
`fuzz_6cc8d6b79cdf929b`,
`fuzz_6d45aa83b67e183f`,
`fuzz_6e095db8e71d7dae`,
`fuzz_6f0a1ecc7b3b8fc9`,
`fuzz_6fead3d00de19a0c`,
`fuzz_706e77973e3c3dec`,
`fuzz_707fcf00cb971bba`,
`fuzz_71c25f004d4563d6`,
`fuzz_722c698b882de32e`,
`fuzz_72473105c3e4c555`,
`fuzz_725439d16b44056b`,
`fuzz_735d851c185d40c5`,
`fuzz_74cc6ac359dd6458`,
`fuzz_77a7dc0e448981bf`,
`fuzz_78605c532de962b3`,
`fuzz_7927dc0a94ee3164`,
`fuzz_7944b1e820d86ce9`,
`fuzz_7b636e7734c2b4a2`,
`fuzz_7c273592f5d50f65`,
`fuzz_7c6463154d91a3b4`,
`fuzz_7d7901ea81980500`,
`fuzz_7dc40d58a2522572`,
`fuzz_7e0442e8e9b88ece`,
`fuzz_7e843b94a774720d`,
`fuzz_7f4cce536a7a51ce`,
`fuzz_80042fa7ee761fda`,
`fuzz_8009e3779fb87e3c`,
`fuzz_80c6049b0e0e7895`,
`fuzz_8507b15ab03cecb7`,
`fuzz_8568bca44b2b44e9`,
`fuzz_870fd24112b967b3`,
`fuzz_87665ff3ff8f1443`,
`fuzz_89eff21a6ad4b645`,
`fuzz_8aa863b2e1d9d59b`,
`fuzz_8accac92a8efcb8b`,
`fuzz_8af43123f3b798a0`,
`fuzz_8b66bf9a2399ad32`,
`fuzz_8c20a31d0c96cf4c`,
`fuzz_8c9085f0b8f40963`,
`fuzz_8ce7fcfddfd1f168`,
`fuzz_8d02688eedadc9ba`,
`fuzz_8d645f424162a9b7`,
`fuzz_8da68f3f1084091f`,
`fuzz_8e7adf24c72ed700`,
`fuzz_8faeef21704268cf`,
`fuzz_90b77c99055ea7b3`,
`fuzz_90fa93de6d007eb3`,
`fuzz_9115484d44c722df`,
`fuzz_917e1314776fedd6`,
`fuzz_91d990f04a81e2e8`,
`fuzz_924e995f1998bc23`,
`fuzz_9282598c7f5c620e`,
`fuzz_92a52a9658d2196c`,
`fuzz_93a52c762ce83861`,
`fuzz_93e30f0e59337a33`,
`fuzz_9488f608cdc5b1e4`,
`fuzz_95726bd66f2aec21`,
`fuzz_95c899471dc3037f`,
`fuzz_96a3c1d927d6ee5e`,
`fuzz_974a8f7be9387890`,
`fuzz_98f10333f52e869d`,
`fuzz_98fe50aa29548290`,
`fuzz_994094487cc5227c`,
`fuzz_99b020bebb52f46d`,
`fuzz_9a1c839e37124141`,
`fuzz_9b04148563c8200c`,
`fuzz_9b8f5b72fd34bd97`,
`fuzz_9b9b678b75d388b3`,
`fuzz_9bd189c149839efe`,
`fuzz_9d123cf5a99514de`,
`fuzz_9d4d5f4f78d0a648`,
`fuzz_9dccdd62c52fbeae`,
`fuzz_9e263e94b816795e`,
`fuzz_9f4f60810b1bac5d`,
`fuzz_9f9194380b1709b8`,
`fuzz_a06e8fdabab09abd`,
`fuzz_a20e3d48f26e9c2c`,
`fuzz_a2d0e3e918825b8f`,
`fuzz_a36ac16665f69210`,
`fuzz_a3ef5ed25b542d9c`,
`fuzz_a55313ed17ebaee2`,
`fuzz_a727fc8ea03e906c`,
`fuzz_a73fcadf68c872c6`,
`fuzz_a9422986dd614f75`,
`fuzz_ac2b7b7753b87469`,
`fuzz_ac38b2453f627b36`,
`fuzz_acc2e4aa72367b6e`,
`fuzz_acde951ece530f20`,
`fuzz_ad74c3dace87a3f5`,
`fuzz_aedab8f30ffabea7`,
`fuzz_af5db22cd162f162`,
`fuzz_b00d8f97d74ec39b`,
`fuzz_b043053bf06bec8d`,
`fuzz_b0ded71d46eaf18a`,
`fuzz_b13ce60d8c1c678d`,
`fuzz_b3cd0ca461d38b69`,
`fuzz_b449ed1a6d11d34e`,
`fuzz_b49cfe9645c11ec8`,
`fuzz_b52fafa9a9cd67ca`,
`fuzz_b73ac5f02a10fb25`,
`fuzz_b7b42a7bff3a01be`,
`fuzz_b866701a7cd788b6`,
`fuzz_b9eb46765a26b5e3`,
`fuzz_ba2f517f1932aa02`,
`fuzz_bad95fc637825862`,
`fuzz_bb0c9af0d8d881aa`,
`fuzz_bc04d4970fae3ee1`,
`fuzz_bc22ab2bb9993674`,
`fuzz_bcea93632dfba648`,
`fuzz_bd1fc6166433ba24`,
`fuzz_bd2b626142b501d2`,
`fuzz_bd3b43f3f2392971`,
`fuzz_bdde1d3fa0594177`,
`fuzz_be2975afc69253ad`,
`fuzz_bf4e22cd4d209240`,
`fuzz_c06dda413ce7ba25`,
`fuzz_c090b7953da1f4fb`,
`fuzz_c129c12d2884540a`,
`fuzz_c1e7b611bfd6fce8`,
`fuzz_c2e168b560def363`,
`fuzz_c3d7e368e0c8fcb1`,
`fuzz_c3ed70ba68c6b76a`,
`fuzz_c5c4f7e949792e16`,
`fuzz_c63bf3c83306196f`,
`fuzz_c711b1d5276e1be0`,
`fuzz_c767196d5f4fa9b5`,
`fuzz_c82a9a4e80e2cb24`,
`fuzz_c88b9c5155543d67`,
`fuzz_c8df2a6263c56e3d`,
`fuzz_c9a56471e2f6761e`,
`fuzz_c9ddac9381eb506c`,
`fuzz_cabc65bbec5e50c5`,
`fuzz_cb45d5fed93f0bf1`,
`fuzz_cb8dea2ed1fe4209`,
`fuzz_cce4ac5ccf91570e`,
`fuzz_cd1d4a2ac8aeaa43`,
`fuzz_cd38ccd3eec386e9`,
`fuzz_cd9e76ff5d4ccb08`,
`fuzz_cde1b58350dba290`,
`fuzz_ce5e146810c2a4eb`,
`fuzz_ce850b6fc6aa74f1`,
`fuzz_ce93d6680b2917fe`,
`fuzz_d0df1afc43f8f7ab`,
`fuzz_d1475af90d064241`,
`fuzz_d14a3c5e2154af44`,
`fuzz_d161160fa4c6303f`,
`fuzz_d164fd17ac21c8ea`,
`fuzz_d18ae924631ef2d6`,
`fuzz_d1c8b5078a5790a9`,
`fuzz_d2521611869c67b6`,
`fuzz_d28f2e934a0decea`,
`fuzz_d2c71f5cbd55aedd`,
`fuzz_d2daef927e060d10`,
`fuzz_d36b5f0a7fbd433f`,
`fuzz_d3fe01054a47d6e5`,
`fuzz_d47316af2a62c2db`,
`fuzz_d67bd4eb54293ee7`,
`fuzz_d6880499ad8ac698`,
`fuzz_d6ac7f3312a5dda3`,
`fuzz_d743f917c8cd795c`,
`fuzz_d784407fd6e86720`,
`fuzz_d9da63bf78d87fc8`,
`fuzz_da06348f37ddaaed`,
`fuzz_daf713e04d17a412`,
`fuzz_daf9a84b15161174`,
`fuzz_db8b5569a41bdb2f`,
`fuzz_de1f4c01961b4e38`,
`fuzz_de50705907fab825`,
`fuzz_de8dfc348cc54b01`,
`fuzz_ded5db472e604e9e`,
`fuzz_df1b699c04e1092b`,
`fuzz_dfe5b139345145eb`,
`fuzz_e0033262afdd1459`,
`fuzz_e09cf40d2f2ccca4`,
`fuzz_e16451be2c9f0469`,
`fuzz_e2cab6afc8c8c58a`,
`fuzz_e3579f2009d3104f`,
`fuzz_e4259a16e0a55908`,
`fuzz_e445d0cbe28cae4f`,
`fuzz_e4d8d1e9a7531ae0`,
`fuzz_e579f6cf891b7960`,
`fuzz_e661944b53b90a82`,
`fuzz_e6c46ad38d1a2e01`,
`fuzz_e727bac22e0958c3`,
`fuzz_e79e99ebe4f65338`,
`fuzz_e919bc00358b8fbc`,
`fuzz_ea16c567a4848a3c`,
`fuzz_eb8493aa056d6d56`,
`fuzz_ec9fd134c59b3d75`,
`fuzz_eea748a29c1ddeda`,
`fuzz_f0700017d0e6c576`,
`fuzz_f1cc9941ece725c4`,
`fuzz_f2c49606aabf7050`,
`fuzz_f2feb10670f573df`,
`fuzz_f3123c4720031b71`,
`fuzz_f39adef3b23bf31b`,
`fuzz_f4f60aff3b537bae`,
`fuzz_f4f7251704b1d446`,
`fuzz_f6968e0ce0abe6cd`,
`fuzz_f6b694f0aa08b5c5`,
`fuzz_f7bee4971d7a92b2`,
`fuzz_f7f5c532581bc10d`,
`fuzz_f80407ce532d78e3`,
`fuzz_f833b39a3f4dbf42`,
`fuzz_f86737812d889468`,
`fuzz_f9b02badc3fda32f`,
`fuzz_faad85b0d958695d`,
`fuzz_faf945356a4f65be`,
`fuzz_fb70e0058412a6b0`,
`fuzz_fbbd9582254d67ea`,
`fuzz_fc4d3b41b2747e89`,
`fuzz_fd36a89532b7151f`,
`fuzz_fdd8fed95438fd67`,
`fuzz_fe3ce23eb31cc8b0`,
`fuzz_ff337c38918e4111`,
`fuzz_ff353183407ba29c`,
`fuzz_ffd3458647088ce1`,
`fuzz_infinite_loop_mangling`,
`fuzz_regalloc_ioob`,
}
CODE := []string{
`
package main

opt_level :: "none"

main :: proc() -> int {
	return 69
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	return 1 + 2 * 3
}
`,
`
package main

main :: proc() -> int {
	A :: -0x25
	B :: 0x7
	#assert(A / B == -5)
	#assert(A % B == -2)
	#assert(0xffff_ffff_ffff_ffff / u64(3) == 0x5555_5555_5555_5555)
	#assert(0xffff_ffff_ffff_ffff % u64(3) == 0)
	#assert((0xa5 & 0x3c) == 0x24)
	#assert((0xa5 | 0x3c) == 0xbd)
	#assert((0xa5 ~ 0x3c) == 0x99)
	#assert((0xa5 &~ 0x3c) == 0x81)
	#assert((1 << 12) == 0x1000)
	#assert((-0x20 >> 3) == -4)
	#assert((u64(0x8000_0000_0000_0000) >> 63) == 1)
	#assert(~u8(0xf0) == 0x0f)
	#assert(+B == 7)
	#assert(A < B && A <= -0x25 && B > A && B >= 7)
	#assert(A != B && B == 7 && !false && true)
	#assert(u64(0xffff_ffff_ffff_ffff) > u64(1))
	N :: ((0x30 >> 2) + B) & 0xf
	a: [N]int
	return len(a) + int(A / B) + int(A % B)
}
`,
`
package main

main :: proc() -> int {
	A :: i16(-123)
	B :: f64(A)
	C :: int(-7.0)
	D :: cast(i32)0x7f
	#assert(B == -123.0)
	#assert(C == -7)
	#assert(D == 0x7f)
	#assert(int == int && i32 != u32)
	#assert(f64(u64(0xffff_ffff_ffff_ffff)) > 0.0)
	#assert(f32(1.5) * f32(2.0) == f32(3.0))
	#assert(-7.5 / 2.5 == -3.0)
	#assert(1.25 < 2.5 && 2.5 >= 2.5 && 1.25 != 2.5)
	#assert(bool(true) && int(true) == 1 && int(false) == 0)
	return int(B) + C
}
`,
`
package main

BASE :: 0x10
Flags :: enum {
	A = BASE << 1,
	B = BASE | 3,
}

@(static) global: int = (BASE + 7) / 3
@(static) fraction: f32 = 1.5 + 0.75
@(static) enabled: bool = BASE > 0

main :: proc() -> int {
	@(static) local := (BASE ~ 3) + 1
	#assert(Flags.A == Flags.A)
	#assert(int(Flags.B) == 0x13)
	return global + local + int(fraction) + int(enabled)
}
`,
`
package main

when SELECTED {
	VALUE :: LATER + 2
	when VALUE == 0x22 {
		selected :: proc() -> int { return VALUE }
	} else {
		selected :: proc() -> int { return missing }
	}
} else {
	VALUE :: missing
}

SELECTED :: (1 << 4) == 0x10
LATER :: 0x20

#assert(VALUE == 0x22)

main :: proc() -> int {
	when N == 0 {
		#panic("inactive")
	} else when N > 2 {
		OFFSET :: N + 3
	} else {
		OFFSET :: missing
	}
	N :: 4
	AFTER :: OFFSET + 1
	when false {
		return missing
	}
	when true {
		return selected() + AFTER
	}
}
`,
`
package main

when false {
	#panic("inactive first branch")
	main :: proc() -> int { return missing }
} else when !ENABLED {
	#assert(false)
	main :: proc() -> int { return missing }
} else {
	main :: proc() -> int {
		value := Value{VALUE}
		return value.number + seed
	}
}

when ENABLED {
	Value :: struct { number: int }
	@(static) seed: int = 7
	when true {
		VALUE :: 0x20
	}
	#assert(VALUE == 0x20)
} else {
	when missing {
		#panic("inactive nested branch")
	}
}

when true {}
ENABLED :: true
#assert(size_of(Value) == 8)
`,
`
package main

choose :: proc(x: $T, $ENABLED: bool) -> int {
	when !ENABLED {
		return 0
	} else when T == i32 {
		return int(x) + 1
	} else when T == u64 {
		return int(x) + 2
	} else {
		return missing
	}
}

main :: proc() -> int {
	return choose(i32(3), true) + choose(u64(4), true) + choose(1.0, false)
}
`,
`
package main

N :: #config(COMPTIME_TEST_N, 0x20)
VALUE :: 0x12 when N == 0x20 else missing
TEXT :: "li\x6eux"
#assert(TEXT == "linux")
#assert("a" < "b" && "b" >= "b" && "x" != "y")
#assert(len(TEXT) == 5)

main :: proc() -> int {
	A := 7 if N > 0 else 9
	B := true ? 3 : 4
	return VALUE + A + B
}
`,
`
package main

MINIMUM :: -0x8000_0000_0000_0000
MAXIMUM: int : 0x7fff_ffff_ffff_ffff
UNSIGNED: u64 : 0xffff_ffff_ffff_ffff
SIGNED_BYTE: i8 : -(0x80)
UNSIGNED_BYTE: u8 : 0xff

#assert(MINIMUM == -0x8000_0000_0000_0000)
#assert(MAXIMUM == 0x7fff_ffff_ffff_ffff)
#assert(UNSIGNED >> 63 == 1)
#assert(SIGNED_BYTE == -0x80)
#assert(UNSIGNED_BYTE == 0xff)

main :: proc() -> int {
	return int(UNSIGNED >> 63) + int(SIGNED_BYTE) + int(UNSIGNED_BYTE)
}
`,
`
package main

SIGNED_OVERFLOW: int : 0xffff_ffff_ffff_ffff
NEGATIVE_UNSIGNED: u64 : -1
NEGATIVE_OVERFLOW: int : -0xffff_ffff_ffff_ffff
BYTE_OVERFLOW: u8 : 0x100
NEGATIVE_BYTE: u8 : -1
MINIMUM :: -0x8000_0000_0000_0000
NEGATED_MINIMUM :: -MINIMUM

main :: proc() -> int { return 0 }
`,
`
package main

main :: proc() -> int {
	QUOTIENT :: 1 / 0
	REMAINDER :: 1 % 0
	FLOAT :: 1.0 / 0.0
	return 0
}
`,
`
package main

main :: proc() -> int {
	VALUE :: 1 << -1
	return 0
}
`,
`
package main

when 1 { VALUE :: 1 }

main :: proc(x: int) -> int {
	when x > 0 { return 1 }
	return 0
}
`,
`
package main

#assert(false)
#assert(false, "custom assertion failure")
when true { #assert(false, "active top-level assertion") }

main :: proc(x: int) -> int {
	#assert(false)
	#assert(x > 0)
	return 0
}
`,
`
package main

#panic("comptime failure")
when false {} else when true { #panic("active top-level panic") }

main :: proc() -> int { return 0 }
`,
`
package main

TYPE :: #config(TEST_CONFIG_INTEGER, int)

main :: proc(x: int) -> int {
	NAME :: #config("bad", 1)
	VALUE :: #config(TEST_CONFIG_INTEGER, x)
	return 0
}
`,
`
package main

main :: proc(x: int) -> int {
	VALUE :: int(x)
	NARROW :: u8(0x100)
	return 0
}
`,
`
package main

main :: proc() -> int {
	VALUE :: "text" == 1
	return 0
}
`,
`
package main

BOOLEAN :: #config(TEST_CONFIG_INTEGER, false)
INTEGER :: #config(TEST_CONFIG_TEXT, 0)

main :: proc() -> int { return 0 }
`,
`
package main

BYTE_OVERFLOW :: #config(TEST_CONFIG_BYTE_OVERFLOW, u8(0))
NEGATIVE_BYTE :: #config(TEST_CONFIG_NEGATIVE, u8(0))
SIGNED_OVERFLOW :: #config(TEST_CONFIG_UNSIGNED_MAX, 0)
FRACTION :: #config(TEST_CONFIG_FRACTION, 0)
NEGATIVE_UNSIGNED :: #config(TEST_CONFIG_NEGATIVE, u64(0))
NEGATIVE_OVERFLOW :: #config(TEST_CONFIG_NEGATIVE_OVERFLOW, 0)

main :: proc() -> int { return 0 }
`,
`
package main

UNTERMINATED :: #config(TEST_CONFIG_UNTERMINATED, "fallback")
TRAILING_TOKENS :: #config(TEST_CONFIG_TRAILING_TOKENS, 0)
STATEMENT :: #config(TEST_CONFIG_STATEMENT, 0)
INVALID_ESCAPE :: #config(TEST_CONFIG_INVALID_ESCAPE, "fallback")
INVALID_INTEGER :: #config(TEST_CONFIG_INVALID_INTEGER, 0)
EMPTY :: #config(TEST_CONFIG_EMPTY, 0)

main :: proc() -> int { return 0 }
`,
`
package main

opt_level :: "none"

batch :: proc(a, b, n: $T) -> int {
	r := 0

	r += int(a * b)
	r += int(a / b)
	r += int(a % b)
	r += int(n / b)
	r += int(n % b)
	r += int(a & b)
	r += int(a | b)
	r += int(a ~ b)
	r += int(a &~ b)
	r += int(a << 2)
	r += int(a >> 2)
	r += int(n >> 2)

	if a > b do r += 1
	if b < a do r += 2
	if a >= b do r += 4
	if a <= b do r += 8
	if a == a do r += 16
	if a != b do r += 32
	if n < b do r += 64

	return r
}

main :: proc() -> int {

	r := 0
	r += batch(20, 6, -7)
	r += batch(u8(20), 6, 7)
	r += batch(u16(20), 6, 7)
	r += batch(u32(20), 6, 7)
	r += batch(i8(20), 6, -7)
	r += batch(i16(20), 6, -7)
	r += batch(i32(20), 6, -7)

	return r
}
`,
`
package main

check :: proc(a: $T, b: T, max_value: T) -> int {
	r := 0
	c := a + b
	if c / 2 == 2 do r += 1
	if c % 3 == 1 do r += 2
	if T(200) / (c + 1) == 40 do r += 4
	if (T(0) - b) / 2 == (max_value - b + 1) / 2 do r += 8
	if (~a) / 2 == 2 do r += 16
	if (a * b) / 7 == (max_value - 59) / 7 do r += 32
	if (a << 1) / 2 == (max_value - 11) / 2 do r += 64
	if (c &~ T(1)) / 2 == 2 do r += 128
	if c == 4 do r += 256
	if c < b do r += 512
	return r
}

main :: proc() -> int {
	return check(u8(250), u8(10), u8(255)) +
	       check(u16(65530), u16(10), u16(65535))
}
`,
`
package main

check :: proc(a: $T, b: T, expected: int) -> int {
	r := 0
	c := a + b
	if c == T(expected) do r += 1
	if c < 0 do r += 2
	if int(c) <= expected do r += 4
	if int(c / 3) == expected / 3 do r += 8
	if int(c % 5) == expected % 5 do r += 16
	if int(c >> 2) == expected >> 2 do r += 32
	if -c == T(-expected) do r += 64
	if (c ~ b) == T(expected ~ int(b)) do r += 128
	return r
}

main :: proc() -> int {
	return check(i8(120), i8(10), -126) +
	       check(i16(32760), i16(10), -32766)
}
`,
`
package main

update :: proc(p: ^$T, b: T) -> T {
	p^ = (p^ + b) * 3
	return p^ / 2
}

main :: proc() -> int {
	a: [4]u8 = {11, 250, 10, 77}
	b: [4]u16 = {13, 65530, 10, 79}
	r := 0
	if update(&a[1], a[2]) == 6 do r += 1
	if update(&b[1], b[2]) == 6 do r += 2
	if a[0] == 11 do r += 4
	if a[1] == 12 do r += 8
	if a[2] == 10 do r += 16
	if a[3] == 77 do r += 32
	if b[0] == 13 do r += 64
	if b[1] == 12 do r += 128
	if b[2] == 10 do r += 256
	if b[3] == 79 do r += 512
	return r
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a: uint = 20
	b: uint = 6
	n: uint = 0
	n -= 7 // huge unsigned value (2^64 - 7)

	r := 0

	if a / b == 3 do r += 1
	if a % b == 2 do r += 2
	if n / b > a do r += 4
	if n % b == 3 do r += 8
	if n >> 60 == 15 do r += 16
	if a >> 2 == 5 do r += 32
	if n > b do r += 64
	if n >= a do r += 128
	if b < n do r += 256
	if b <= n do r += 512
	if a < n do r += 1024

	return r
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a := 20
	b := 0 - 6
	c := 0 - 7

	r := 0

	r += a / b
	r += a % b
	r += c / b
	r += c % b

	r += c >> 1
	r += b >> 1

	if b < a  do r += 1
	if c < b  do r += 2
	if a > b  do r += 4
	if b <= c do r += 8
	if a >= b do r += 16

	return r
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a := opaqe(12)

	r := opaqe(0)

	r += a & 10
	r += a | 3
	r += a ~ 6

	return r
}

opaqe :: proc(i: int) -> int {
	return i
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a := 12
	ptr := &a
	ptr^ = ptr^ & 10

	b := 10
	c := 6

	or_into(&b, 5)
	xor_into(&c, 3)

	return a + b + c
}

or_into :: proc(ptr: ^int, v: int) -> int {
	ptr^ = ptr^ | v
	return ptr^
}

xor_into :: proc(ptr: ^int, v: int) -> int {
	ptr^ = ptr^ ~ v
	return ptr^
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a8: i8 = 12
	a16: i16 = 12
	a32: i32 = 13

	pa8 := &a8
	pa16 := &a16
	pa32 := &a32

	pa8^ = pa8^ & 10
	pa16^ = pa16^ | 3
	pa32^ = pa32^ ~ 6

	b8: i8 = 10
	b16: i16 = 15
	b32: i32 = 11

	or8(&b8, 5)
	xor16(&b16, 6)
	and32(&b32, 6)

	return int(a8) + int(a16) + int(a32) + int(b8) + int(b16) + int(b32)
}

or8 :: proc(ptr: ^i8, v: i8) -> i8 {
	ptr^ = ptr^ | v
	return ptr^
}

xor16 :: proc(ptr: ^i16, v: i16) -> i16 {
	ptr^ = ptr^ ~ v
	return ptr^
}

and32 :: proc(ptr: ^i32, v: i32) -> i32 {
	ptr^ = ptr^ & v
	return ptr^
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	v := 2
	return 2 + v * 2
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	v := 2
	return v + v * v + v * v + v * v + v * v
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	return ((((1 + 1) + (1 + 1)) + ((1 + 1) + (1 + 1))) +
        (((1 + 1) + (1 + 1)) + ((1 + 1) + (1 + 1)))) +
        ((((1 + 1) + (1 + 1)) + ((1 + 1) + (1 + 1))) +
        (((1 + 1) + (1 + 1)) + ((1 + 1) + (1 + 1))))
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a := 2
	b, c := 7, 3 * a
	return b * c
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	x := 0

	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16

	b0 := a0  * a15 + a1
	b1 := a1  * a14 + a2
	b2 := a2  * a13 + a3
	b3 := a3  * a12 + a4
	b4 := a4  * a11 + a5
	b5 := a5  * a10 + a6
	b6 := a6  * a9  + a7
	b7 := a7  * a8  + a0

	c0 := b0 * b4 + b1
	c1 := b1 * b5 + b2
	c2 := b2 * b6 + b3
	c3 := b3 * b7 + b0

	d0 := c0 * c2 + c1
	d1 := c1 * c3 + c2

	e0 := d0 * d1 + c3

	return e0 +
		a0 + a1 + a2 + a3 +
		a4 + a5 + a6 + a7 +
		a8 + a9 + a10 + a11 +
		a12 + a13 + a14 + a15
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	x := 0
	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16
	a16 := x + 17
	a17 := x + 18
	a18 := x + 19
	a19 := x + 20

	b0 := a0*a10 + a19
	b1 := a1*a11 + a18
	b2 := a2*a12 + a17
	b3 := a3*a13 + a16
	b4 := a4*a14 + a15
	b5 := a5*a15 + a14
	b6 := a6*a16 + a13
	b7 := a7*a17 + a12
	b8 := a8*a18 + a11
	b9 := a9*a19 + a10

	c0 := b0*b5 + a0 + a19
	c1 := b1*b6 + a1 + a18
	c2 := b2*b7 + a2 + a17
	c3 := b3*b8 + a3 + a16
	c4 := b4*b9 + a4 + a15

	return (
		a0+a1+a2+a3+a4+a5+a6+a7+a8+a9+
		a10+a11+a12+a13+a14+a15+a16+a17+a18+a19+
		b0+b1+b2+b3+b4+b5+b6+b7+b8+b9+
		c0+c1+c2+c3+c4\
	)
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a := 0
	if a == 0 {
		a = 100
	} else {
		a = 2
	}
	return a
}
`,
`
package main

next :: proc(v: ^int) -> int {
	v^ += 0x10
	return v^
}

classify :: proc(n: int) -> int {
	if x := n * 3; x > 0x30 {
		return x - 0x30
	} else if y := x + n; y > 0x10 {
		return y + x
	} else if z := y - 1; z < 0 {
		return z * x
	} else {
		return x + y + z
	}
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	for i in seed - 2 ..< seed + 0x14 {
		r += classify(i)
	}

	x := 0x100
	if x := seed + 5; x != 0 {
		r += x
	}
	r += x

	counter := seed
	if counter = next(&counter); counter == 0x10 {
		r += 0x1000
	}
	if next(&counter); counter == 0x20 {
		r += 0x2000
	}
	r += counter

	if a := seed + 1; a > 0 {
		if b := a * 2; b == 2 {
			if a := b + 0x40; a == 0x42 {
				r += a
			}
			r += a + b
		}
	}
	return r
}
`,
`
package main

main :: proc() -> int {
	if x := 1; x > 0 {
	} else if y := x; y > 0 {
	}
	return x + y
}
`,
`
package main

choose :: proc(a: int, b: int, c: int) -> int {
	r := 0
	if a != 0 {
		if b != 0 {
			r = 0x11
		} else {
			r = 0x23
		}
		r += 0x40
	} else {
		if c != 0 {
			r = 0x35
		} else {
			r = 0x47
		}
		r += 0x80
	}
	return r * 3 + a + b + c
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 8 do break
		r += choose(i & 1, i & 2, i & 4)
	}
	return r
}
`,
`
package main

choose :: proc(a: int, n: int) -> int {
	r := 0
	if a != 0 {
		i := -1
		for {
			i += 1
			if i >= n do break
			r = r * 3 + i + 1
		}
	} else {
		r = 0x51
	}
	return r + 0x100
}

main :: proc() -> int {
	@(static) seed := 0
	return choose(seed, 4) + choose(seed + 1, 4) + choose(seed + 1, 0)
}
`,
`
package main

choose :: proc(a: int, n: int) -> int {
	r := 0
	if a != 0 {
		i := -1
		for {
			i += 1
			if i >= n do break
			if i == 2 do continue
			r = r * 3 + i + 1
		}
	} else {
		i := -1
		for {
			i += 1
			if i >= n do break
			if i == 3 do break
			r = r * 5 + i + 1
		}
	}
	return r + 0x100
}

main :: proc() -> int {
	@(static) seed := 0
	return choose(seed, 4) + choose(seed + 1, 4) + choose(seed + 1, 0)
}
`,
`
package main

choose :: proc(a: int, b: int, c: int) -> int {
	r := 0
	if a != 0 {
		if b != 0 do return 0x11
		r = 0x23
	} else {
		if c != 0 do return 0x35
		r = 0x47
	}
	if b == c {
		r = r * 3 + 1
	} else {
		r = r * 5 + 2
	}
	return r + 0x100
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 8 do break
		r += choose(i & 1, i & 2, i & 4)
	}
	return r
}
`,
`
package main

choose :: proc(a: int, b: int) -> int {
	r := 0
	i := -1
	for {
		i += 1
		if i >= 5 do break
		if a != 0 {
			if i == b do break
			r += 0x11
		} else {
			if i == b do continue
			r += 0x23
		}
		r = r * 3 + 1
	}
	return r + 0x100
}

main :: proc() -> int {
	@(static) seed := 0
	return choose(seed, 2) + choose(seed + 1, 2)
}
`,
`
package main

choose :: proc(a: int, b: int, c: int) -> int {
	r := 0
	if a != 0 && (b != 0 || c != 0) {
		if b == c {
			r = 0x11
		} else {
			r = 0x23
		}
	} else {
		r = 0x35
	}
	if (a != 0 || b != 0) && c != 0 {
		r = r * 3 + 1
	} else {
		r = r * 5 + 2
	}
	return r
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 8 do break
		r += choose(i & 1, i & 2, i & 4)
	}
	return r
}
`,
`
package main

step :: proc(p: ^int, n: int) -> int {
	p^ = p^ * 3 + n
	return p^
}

choose :: proc(p: ^int, a: int, b: int) -> int {
	r := 0
	if step(p, a) & 1 != 0 {
		r = step(p, 0x11)
		if b != 0 do r += step(p, 0x23)
	} else {
		r = step(p, 0x35)
		if b == 0 do r += step(p, 0x47)
	}
	return r + step(p, 0x59)
}

main :: proc() -> int {
	p := 0
	r := choose(&p, 0, 0)
	r += choose(&p, 1, 1)
	return r + p
}
`,
`
package main

choose :: proc(a: int, b: int) -> int {
	r := 0
	i := -1
	outer: for {
		i += 1
		if i >= 4 do break
		j := -1
		for {
			j += 1
			if j >= 4 do break
			if a != 0 {
				if j == b do continue outer
				r += 0x11
			} else {
				if j == b do break outer
				r += 0x23
			}
			r = r * 3 + 1
		}
		r += 0x51
	}
	return r + 0x100
}

main :: proc() -> int {
	@(static) seed := 0
	return choose(seed, 2) + choose(seed + 1, 2)
}
`,
`
package main

step :: proc(p: ^int, digit: int) {
	p^ = p^ * 0x10 + digit
}

choose :: proc(bits: int) -> int {
	p := 0
	if bits & 1 != 0 {
		step(&p, 1)
		if bits & 2 != 0 {
			step(&p, 2)
		} else {
			step(&p, 3)
		}
		step(&p, 4)
	} else {
		step(&p, 5)
		if bits & 4 != 0 {
			step(&p, 6)
		} else {
			step(&p, 7)
		}
		step(&p, 8)
	}
	step(&p, 9)
	return p
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 8 do break
		r = (r * 0x101 + choose(i)) & 0x7fff_ffff
	}
	return r
}
`,
`
package main

step :: proc(p: ^int, digit: int) -> int {
	p^ = p^ * 7 + digit
	return p^
}

choose :: proc(bits: int) -> int {
	p := 0
	r := 0
	if step(&p, bits) & 1 != 0 {
		r = step(&p, 0x11)
	} else {
		r = step(&p, 0x23)
	}
	s := step(&p, 0x35)
	if bits & 2 != 0 {
		r += step(&p, s & 0xf)
	} else {
		r -= step(&p, s & 7)
	}
	if bits & 4 != 0 {
		step(&p, 0x47)
	} else {
		step(&p, 0x59)
	}
	return r + p
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 8 do break
		r = (r * 0x101 + choose(i)) & 0x7fff_ffff
	}
	return r
}
`,
`
package main

choose :: proc(p: ^int, bits: int) -> int {
	p^ = 0
	if bits & 1 != 0 {
		p^ = p^ * 0x10 + 1
		if bits & 2 != 0 {
			p^ = p^ * 0x10 + 2
		} else {
			p^ = p^ * 0x10 + 3
		}
		p^ = p^ * 0x10 + 4
	} else {
		p^ = p^ * 0x10 + 5
		if bits & 4 != 0 {
			p^ = p^ * 0x10 + 6
		} else {
			p^ = p^ * 0x10 + 7
		}
		p^ = p^ * 0x10 + 8
	}
	if bits & 8 != 0 {
		p^ = p^ * 0x10 + 9
	} else {
		p^ = p^ * 0x10 + 0xa
	}
	return p^
}

main :: proc() -> int {
	@(static) seed := 0
	p := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 0x10 do break
		r = (r * 0x101 + choose(&p, i)) & 0x7fff_ffff
	}
	return r + p
}
`,
`
package main

choose :: proc(divisor: int, flag: int) -> int {
	r := 0
	if divisor != 0 {
		r = 0x100 / divisor + 7
	} else {
		r = 0x11
	}
	if flag != 0 {
		r = r * 3 + 0x100 % divisor
	} else {
		r = r * 5 + 0x23
	}
	return r
}

main :: proc() -> int {
	@(static) seed := 0
	r := choose(seed, seed)
	r = r * 0x101 + choose(seed + 3, seed + 1)
	r = r * 0x101 + choose(seed - 3, seed + 1)
	return r
}
`,
`
package main

step :: proc(p: ^int, digit: int) {
	p^ = p^ * 0x10 + digit
}

choose :: proc(bits: int) -> int {
	p := 1
	if bits & 1 != 0 {
	} else {
		step(&p, 2)
	}
	if bits & 2 != 0 {
		step(&p, 3)
	} else {
	}
	if bits & 4 != 0 {
		step(&p, 4)
	} else if bits & 8 != 0 {
		step(&p, 5)
	} else if bits & 1 != 0 {
		step(&p, 6)
	} else {
		step(&p, 7)
	}
	step(&p, 8)
	return p
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 0x10 do break
		r = (r * 0x101 + choose(i)) & 0x7fff_ffff
	}
	return r
}
`,
`
package main

step :: proc(p: ^int, digit: int) {
	p^ = p^ * 3 + digit
}

choose :: proc(bits: int, n: int) -> int {
	p := 0
	if bits & 1 != 0 {
		i := 0
		for {
			if (i + bits) & 2 != 0 {
				step(&p, 0x11)
			} else {
				step(&p, 0x23)
			}
			i += 1
			if i >= n do break
		}
	} else {
		i := 0
		for {
			if (i + bits) & 2 != 0 {
				step(&p, 0x35)
			} else {
				step(&p, 0x47)
			}
			i += 1
			if i >= n do break
		}
	}
	step(&p, 0x59)
	return p
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 4 do break
		n := -1
		for {
			n += 1
			if n >= 5 do break
			r = (r * 0x101 + choose(i, n)) & 0x7fff_ffff
		}
	}
	return r
}
`,
`
package main

step :: proc(p: ^int, digit: int) {
	p^ = (p^ * 3 + digit) & 0xffff
}

choose :: proc(bits: int) -> int {
	p := 0
	i := -1
	for {
		i += 1
		if i >= 5 do break
		if bits & 1 != 0 {
			if i == 1 do continue
			if bits & 2 != 0 {
				step(&p, 0x11)
				if i == 3 do break
			} else {
				step(&p, 0x23)
				if i == 2 do break
			}
		} else {
			if i == 2 do continue
			if bits & 4 != 0 {
				step(&p, 0x35)
				if i == 3 do break
			} else {
				step(&p, 0x47)
				if i == 4 do break
			}
		}
		step(&p, 0x59)
	}
	step(&p, 0x6b)
	return p
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 8 do break
		r = (r * 0x101 + choose(i)) & 0x7fff_ffff
	}
	return r
}
`,
`
package main

step :: proc(p: ^int, digit: int) {
	p^ = p^ * 0x10 + digit
}

choose :: proc(bits: int) -> int {
	p := 0
	if bits & 1 != 0 {
		switch bits & 6 {
		case 0:
			step(&p, 1)
		case 2:
			step(&p, 2)
		case:
			step(&p, 3)
		}
		step(&p, 4)
	} else {
		step(&p, 5)
		switch bits & 6 {
		case 0:
			step(&p, 6)
		case 4:
			step(&p, 7)
		case:
			step(&p, 8)
		}
	}
	if bits & 8 != 0 {
		step(&p, 9)
	} else {
		step(&p, 0xa)
	}
	return p
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 0x10 do break
		r = (r * 0x101 + choose(i)) & 0x7fff_ffff
	}
	return r
}
`,
`
package main

step :: proc(p: ^int, digit: int) {
	p^ = (p^ * 3 + digit) & 0xffff
}

choose :: proc(bits: int) -> int {
	p := 0
	a, b, c := 1, 3, 7
	x: i32 = 0x11
	y: f64 = 0x23
	i := -1
	for {
		i += 1
		if i >= 5 do break
		if (bits + i) & 1 != 0 {
			a, b, c = b, c, a
			x += i32(a)
			y += f64(b)
			step(&p, a)
		} else {
			a, b, c = c, a, b
			x -= i32(b)
			y -= f64(c)
			step(&p, c)
		}
		if (bits + i) & 2 != 0 {
			step(&p, int(x))
		} else {
			step(&p, int(y))
		}
	}
	return p + a * 0x100 + b * 0x10 + c + int(x) + int(y)
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 4 do break
		r = (r * 0x101 + choose(i)) & 0x7fff_ffff
	}
	return r
}
`,
`
package main

step :: proc(p: ^int, digit: int) {
	p^ = p^ * 3 + digit
}

choose :: proc(bits: int, limit: int) -> int {
	p := 0
	if bits & 1 != 0 {
		i := -1
		for {
			i += 1
			if i >= 4 do break
			if i == limit do return p + 0x100
			if (bits + i) & 2 != 0 {
				step(&p, 0x11)
			} else {
				step(&p, 0x23)
			}
		}
		step(&p, 0x35)
	} else {
		i := -1
		for {
			i += 1
			if i >= 4 do break
			if i == limit do return p + 0x200
			if (bits + i) & 2 != 0 {
				step(&p, 0x47)
			} else {
				step(&p, 0x59)
			}
		}
		step(&p, 0x6b)
	}
	step(&p, 0x7d)
	return p
}

main :: proc() -> int {
	@(static) seed := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 4 do break
		limit := -1
		for {
			limit += 1
			if limit >= 5 do break
			r = (r * 0x101 + choose(i, limit)) & 0x7fff_ffff
		}
	}
	return r
}
`,
`
package main

choose :: proc(p: ^int, bits: int) -> int {
	p^ = 0
	i := -1
	for {
		i += 1
		if i >= 2 do break
		if (bits + p^) & 3 != 1 {
			if (bits + p^) & 3 == 0 do continue
		} else {
			if (bits + p^) & 0xe == 0 do return p^
		}
		p^ = (p^ * 3 + 0x43) & 0xffff
	}
	return p^
}

main :: proc() -> int {
	@(static) seed := 0
	p := 0
	r := 0
	i := seed - 1
	for {
		i += 1
		if i >= 0x10 do break
		r = (r * 0x101 + choose(&p, i)) & 0x7fff_ffff
	}
	return r + p
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	x := 0
	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16

	b0 := a0*a8  + a15
	b1 := a1*a9  + a14
	b2 := a2*a10 + a13
	b3 := a3*a11 + a12
	b4 := a4*a12 + a11
	b5 := a5*a13 + a10
	b6 := a6*a14 + a9
	b7 := a7*a15 + a8

	c0 := b0 + b4
	c1 := b1 + b5
	c2 := b2 + b6
	c3 := b3 + b7

	d0 := c0
	d1 := c1
	d2 := c2
	d3 := c3

	if x == x {
		d0 = d0*a0 + a15
		d1 = d1*a1 + a14
		d2 = d2*a2 + a13
		d3 = d3*a3 + a12
	}

	e0 := d0*d1 + b0 + b1
	e1 := d2*d3 + b2 + b3
	e2 := d0*d2 + b4 + b5
	e3 := d1*d3 + b6 + b7

	f0 := e0
	f1 := e1
	f2 := e2
	f3 := e3

	if a0 == a0 {
		f0 = f0*a4 + a11
		f1 = f1*a5 + a10
		f2 = f2*a6 + a9
		f3 = f3*a7 + a8
	}

	return a0+a1+a2+a3+a4+a5+a6+a7+
		a8+a9+a10+a11+a12+a13+a14+a15+
		b0+b1+b2+b3+b4+b5+b6+b7+
		c0+c1+c2+c3+
		d0+d1+d2+d3+
		e0+e1+e2+e3+
		f0+f1+f2+f3
}
`,
`
package main

opt_level :: "none"

opaques :: proc(x: int) -> int {
	return x
}

test_signed :: proc(a: int, b: int) -> int {
	if a == b do return 1
	if a != b do return 2

	if a < b do return 3
	if a >= b do return 4

	if a > b do return 5
	if a <= b do return 6

	return 0
}

test_unsigned :: proc(a: uint, b: uint) -> uint {
	if a == b do return 10
	if a != b do return 20

	if a < b do return 30
	if a >= b do return 40

	if a > b do return 50
	if a <= b do return 60

	return 0
}

test_mixed_patterns :: proc(x: int) -> int {
	a := opaques(x)
	b := opaques(x + 1)

	if a < b {
		if a <= b {
			if a != b {
				return 100
			}
		}
	}

	if a > b {
		if a >= b {
			if a == b {
				return 200
			}
		}
	}

	return 0
}

main :: proc() -> int {
	r := 0

	r += test_signed(10, 20)
	r += test_signed(20, 20)
	r += test_signed(30, 10)

	r += int(test_unsigned(10, 20))
	r += int(test_unsigned(20, 20))
	r += int(test_unsigned(30, 10))

	r += test_mixed_patterns(42)

	return r
}
`,
`
package main

opt_level :: "none"

test_imm_shifts :: proc(a: int) -> int {
	return a << 3 + a >> 3 + int(u64(a) >> 5)
}

test_imm_inplace_shifts :: proc(a: ^int, b: ^uint) -> int {
	a^ = a^ << 2
	a^ = a^ >> 5
	b^ = b^ >> 4
	return a^ + int(b^)
}

test_inplace_shifts :: proc(a: ^int, b: ^uint, v: uint) -> int {
	a^ = a^ << v
	a^ = a^ >> v
	b^ = b^ >> v
	return a^ + int(b^)
}

main :: proc() -> int {
	a: int = 0 - 5
	b: uint = 20

	return test_imm_shifts(0 - 1) +
		test_imm_inplace_shifts(&a, &b) +
		test_inplace_shifts(&a, &b, 4)
}
`,
`
package main

opt_level :: "none"

test_mem_shifts :: proc(
	si8: ^$A,
	su8: ^$B,
	v: uint,
) -> int {
	r := 0

	si8^ = si8^ << v
	si8^ = si8^ >> v
	r += int(si8^)

	su8^ = su8^ >> v
	su8^ = su8^ << v
	r += int(su8^)

	return r
}

test_mem_imm_shifts :: proc(
	si8: ^$A,
	su8: ^$B,
) -> int {
	r := 0

	si8^ = si8^ << 3
	si8^ = si8^ >> 3
	r += int(si8^)

	su8^ = su8^ >> 2
	su8^ = su8^ << 2
	r += int(su8^)

	return r
}

main :: proc() -> int {
	si8: i8 = 0-33
	su8: u8 = 201

	si16: i16 = 0-1234
	su16: u16 = 54321

	si32: i32 = 0-123456
	su32: u32 = 123456

	si64: i64 = 0-123456789
	su64: u64 = 123456789

	v := uint(3)

	return (
		test_mem_shifts(&si8, &su8, v) +
		test_mem_shifts(&si16, &su16, v) +
		test_mem_shifts(&si32, &su32, v) +
		test_mem_shifts(&si64, &su64, v) +
		test_mem_imm_shifts(&si8, &su8) +
		test_mem_imm_shifts(&si16, &su16) +
		test_mem_imm_shifts(&si32, &su32) +
		test_mem_imm_shifts(&si64, &su64) \
	)
}
`,
`
package main

opt_level :: "none"

test_not_reg :: proc(x: bool) -> bool {
	return !x
}

test_not_i8 :: proc(x: ^bool) -> bool {
	x^ = !x^
	return x^
}

test_bitnot_reg :: proc(x: int) -> int {
	return ~x
}

test_bitnot :: proc(x: ^$T) -> int {
	x^ = ~x^
	return int(x^)
}

test_neg_reg :: proc(x: int) -> int {
	return -x
}

test_bitnot_reg_u8 :: proc(x: u8) -> int {
	return int(~x)
}

test_neg :: proc(x: ^$T) -> int {
	x^ = -x^
	return int(x^)
}

main :: proc() -> int {
	a8: i8 = -5
	b8: u8 = 200

	a16: i16 = -1000
	b16: u16 = 40000

	a32: i32 = -100000
	b32: u32 = 100000

	a64: i64 = -100000000
	b64: u64 = 100000000

	r := 0

	r += int(test_not_reg(false))
	r += int(test_not_reg(true))

	r += test_bitnot_reg(123)
	r += test_bitnot_reg_u8(123)
	r += test_bitnot(&a8)
	r += test_bitnot(&b8)
	r += test_bitnot(&a16)
	r += test_bitnot(&b16)
	r += test_bitnot(&a32)
	r += test_bitnot(&b32)
	r += test_bitnot(&a64)
	r += test_bitnot(&b64)

	r += test_neg_reg(7)
	r += test_neg(&a8)
	r += test_neg(&b8)
	r += test_neg(&a16)
	r += test_neg(&b16)
	r += test_neg(&a32)
	r += test_neg(&b32)
	r += test_neg(&a64)
	r += test_neg(&b64)

	return r
}
`,
`
package main

opt_level :: "none"

narrow :: proc(x: i64, y: u64) -> int {
	a := i32(x)
	b := i16(a)
	c := i8(b)
	d := u32(y)
	e := u16(d)
	f := u8(e)

	return int(a) + int(b) + int(c) +
		int(i16(x)) + int(i8(x)) + int(i8(a)) +
		int(d) + int(e) + int(f) +
		int(u16(y)) + int(u8(y)) + int(u8(d))
}

main :: proc() -> int {
	return narrow(-257, 0x1234_5678_89ab_cdef)
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	vl: i16 = -1000
	return int(u8(vl))
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	n := 10
	a := 0
	b := 1
	for {
		c := a + b
		a = b
		b = c
		if n == 0 do break
		n -= 1
	}

	return a
}
`,
`
package main

main :: proc() -> int {
	sum := 0
	for i := 0; i < 6; i += 1 {
		sum += i
	}
	for i := 3; i > 0; i -= 1 {
		sum += i * 10
	}
	for i := 4; i < 4; i += 1 {
		sum += 0x1000
	}
	return sum
}
`,
`
package main

main :: proc() -> int {
	i := 0
	sum := 0
	for i < 4 {
		i += 1
		if i == 2 do continue
		sum += i
	}
	for ; i < 6; {
		i += 1
		sum += i
	}
	for ; ; i += 1 {
		if i == 8 do break
		sum += i
	}
	for j := 0; ; j += 1 {
		if j == 3 do break
		sum += j
	}
	for false {
		sum += 0x1000
	}
	return sum + i
}
`,
`
package main

step :: proc(i: int, calls: ^int) -> int {
	calls^ += 1
	return i + 1
}

main :: proc() -> int {
	calls := 0
	i := 0
	sum := 0
	for ; i < 8; i = step(i, &calls) {
		if i == 1 do continue
		if i == 5 do break
		sum += i
	}
	return sum + calls * 10 + i * 100
}
`,
`
package main

less :: proc(i: ^int) -> bool { return i^ < 4 }
step :: proc(i: ^int) -> int { return i^ + 1 }

main :: proc() -> int {
	i := 0x20
	sum := 0
	for i := 0; less(&i); i = step(&i) {
		j := i + 1
		sum += j
	}
	for i := 0; i < 2; i += 1 {
		i := 7
		sum += i
	}
	return sum + i
}
`,
`
package main

main :: proc() -> int {
	sum := 0
	outer: for i := 0; i < 4; i += 1 {
		x := i + 10
		for j := 0; j < 3; j += 1 {
			y := x + j
			switch j {
			case 1:
				if i == 2 do break outer
				continue outer
			case:
				sum += y
			}
		}
	}
	return sum
}
`,
`
package main

choose :: proc(n: int) -> int {
	for i := 0; i < n; i += 1 {
		return i + 7
	}
	return 3
}

main :: proc() -> int {
	return choose(0) + choose(4)
}
`,
`
package main

main :: proc() -> int {
	sum := 0
	for v, i in -3 ..< 4 {
		sum += v * 10 + i
	}
	for v in 2 ..= 5 {
		sum += v
	}
	for _, i in 8 ..< 11 {
		sum += i * 100
	}
	return sum
}
`,
`
package main

main :: proc() -> int {
	lo := 5
	hi := 3
	sum := 0
	for v in lo ..< lo {
		sum += v + 0x1000
	}
	for v in lo ..< hi {
		sum += v + 0x1000
	}
	for v in lo ..= hi {
		sum += v + 0x1000
	}
	for v, i in lo ..= lo {
		sum += v + i
	}
	return sum
}
`,
`
package main

main :: proc() -> int {
	lo: u64 = 0x8000_0000_0000_0000
	hi := lo + 3
	sum := 0
	for v, i in lo ..< hi {
		x: u64 = v - lo
		y: int = i
		sum += int(x) + y * 10
	}
	end: u8 = 4
	for v in 1 ..< end {
		x: u8 = v
		sum += int(x)
	}
	for v in i8(-3) ..= 1 {
		x: i8 = v
		sum += int(x)
	}
	return sum
}
`,
`
package main

bound :: proc(calls: ^int, value: int) -> int {
	calls^ += 1
	return value
}

main :: proc() -> int {
	starts := 0
	ends := 0
	sum := 0
	for v in bound(&starts, 2) ..< bound(&ends, 5) {
		sum += v
	}
	hi := 3
	for v in 0 ..= hi {
		if v == 1 do hi = 4
		sum += v
	}
	return sum + starts * 100 + ends * 10
}
`,
`
package main

main :: proc() -> int {
	sum := 0
	outer: for v, i in 2 ..< 6 {
		for j in 0 ..= 3 {
			x := v + j
			if j == 1 do continue outer
			sum += x + i * 10
		}
	}
	for v, i in 0 ..= 5 {
		if v == 1 do continue
		if v == 4 do break
		sum += v + i
	}
	return sum
}
`,
`
package main

main :: proc() -> int {
	sum := 0
	count := 0
	for v in u8(0xfe) ..= u8(0xff) {
		sum += int(v)
		count += 1
		if count > 3 do break
		continue
	}
	for v in i8(0x7e) ..= i8(0x7f) {
		sum += int(v)
		count += 1
		if count > 6 do break
	}
	for v, i in u64(0xffff_ffff_ffff_fffe) ..= u64(0xffff_ffff_ffff_ffff) {
		sum += int(v & 0xff) + i
		count += 1
		if count > 9 do break
	}
	for v in i64(0x7fff_ffff_ffff_fffe) ..= i64(0x7fff_ffff_ffff_ffff) {
		sum += int(v & 0xff)
		count += 1
		if count > 12 do break
	}
	return sum + count * 1000
}
`,
`
package main

main :: proc() -> int {
	n := 0x20
	sum := 0
	for n := 4; v, i in 1 ..= n {
		sum += v + i
	}
	return sum + n
}
`,
`
package main

main :: proc() -> int {
	for i := 0; i; i += 1 {}
	return 0
}
`,
`
package main

main :: proc() -> int {
	for i := 0; i < 1; i += 1 {}
	return i
}
`,
`
package main

main :: proc() -> int {
	for i := 0; i < 1; i += step {
		step := 1
	}
	return 0
}
`,
`
package main

main :: proc() -> int {
	for v in 1.0 ..< 3.0 {}
	for v in false ..= true {}
	for v in i32(0) ..< u32(3) {}
	return 0
}
`,
`
package main

main :: proc() -> int {
	for v, i in 0 ..< 3 {
		v = 1
		i = 2
	}
	for v, i, extra in 0 ..< 3 {}
	for &v in 0 ..< 3 {}
	return 0
}
`,
`
package main

main :: proc() -> int {
	for n := 3; v, i in 0 ..< n {}
	return n + v + i
}
`,
`
package main

main :: proc() -> int {
	#reverse for v in 0 ..< 3 {}
	return 0
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	x := 3
	sum := 0
	i := 0
	for {
		if i == x do break
		j := 0
		for {
			if j == x do break
			sum += i * j
			j += 1
		}
		i += 1
	}

	return sum
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	x := 3
	sum := 0
	i := 0
	for {
		j := 0
		for {
			sum += i * j
			j += 1
			if j > x do break
		}
		i += 1
		if i > x do break
	}

	return sum
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	arr: [8]int
	i := 0
	for {
		if i < len(arr) {
			arr[i] = i
			i += 1
		} else do break
	}

	return 0
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	arr: [8]int
	i := 0
	for {
		if i < len(arr) {
			arr[i] = i
			i += 1
			if i > 4 {
				i /= 2
				i *= 2
				i += 1
			}
		} else do break
	}

	return 0
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	i := 0

	if false {
		i = 0
		for {
			i += 1
			if i == 1 {
				break
			}
		}
	}

	i = 0
	outher: for {
		i += 1
		if i == 3 {
			break
		}

		j := 0
		for {
			j += 1
			if j == 3 {
				break
			}
		}

		j = 0
		for {
			j += 1
			if j == 2 {
				break outher
			}
			if j == 3 {
				continue outher
			}
		}
	}

	return 0
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	for {
		break
	}

	r := 0

	i := 0
	for {
		i += 1
		if i == 2 {
			break
		}
		if i == 1 {
			continue
		}
		i += 1
		r = 1
	}

	if r == 0 {
		i = 0
		for {
			i += 1
			if i == 3 {
				break
			}
			if i == 2 {
				continue
			}
			if i == 1 {
				continue
			}
			i += 1
			r = 2
		}
	}

	if r != 0 {
		i = 0
		for {
			i += 1
			if i == 3 {
				r = 1
				break
			}
			i += 1
			if i == 4 {
				r = 3
				break
			}
		}
	}

	return r
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	if false {
		i := 0
		for {
			i += 1
		}
	}

	return 0
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	sum := 0
	i := 0
	outer: for {
		i += 1
		if i == 4 do break
		j := 0
		for {
			j += 1
			if j == 4 do break
			if j == 2 {
				k := 0
				for {
					k += 1
					sum += 1
					if k == 5 do break outer
				}
			}
		}
	}
	return sum
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	sum := 0
	i := 0
	outer: for {
		i += 1
		if i == 5 do break
		j := 0
		for {
			j += 1
			if j == 5 do break
			k := 0
			for {
				k += 1
				sum += 1
				if k == 2 do continue outer
			}
		}
	}
	return sum
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	sum := 0
	for {
		if sum == 2 do break
		sum += 1
	}
	return sum
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	sum := 0
	i := 0
	A: for {
		i += 1
		if i == 8 do break
		j := 0
		for {
			j += 1
			if j == 5 do break
			if j == 2 do continue A
			sum += 1
		}
		k := 0
		for {
			k += 1
			if k == 5 do break
			if k == 3 do continue A
			sum += 2
		}
		sum += 100
	}
	return sum
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
      sum := 0; i := 0
      A: for {
              i += 1
              if i == 2 do break
	      // infinite inner; tail below is unreachable
              if i == 3 { for { sum += 1 } }
              sum += 10
      }
      return sum
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	if false {
		i := 0
		for {
			if false {
				i -= 1
			}
		}
	}
	return 0
}
`,
`
package main

opt_level :: "none"

Stru :: struct {
	a: u32,
	b: u32,
	c: u32,
	d: u32,
	e: u32,
	f: u32,
	g: u32,
}

main :: proc() -> int {
	strus: [32]Stru

	i := 0
	for {
		if i >= len(strus) do break
		strus[i].a = u32(i)
		i += 1
	}

	sum := 0
	i = 0
	for {
		if i >= len(strus) do break
		sum += int(strus[i].a)
		i += 1
	}

	return sum
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	return fib(10)
}

fib :: proc(x: int) -> int {
	x := x
	if x <= 2 {
		x = 1
	} else {
		x = fib(x - 1) + fib(x - 2)
	}
	return x
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	x := 0

	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16

	call(a15)

	b0 := a0  * a15 + a1
	b1 := a1  * a14 + a2
	b2 := a2  * a13 + a3
	b3 := a3  * a12 + a4
	b4 := a4  * a11 + a5
	b5 := a5  * a10 + a6
	b6 := a6  * a9  + a7
	b7 := a7  * a8  + a0

	call(b7)

	c0 := b0 * b4 + b1
	c1 := b1 * b5 + b2
	c2 := b2 * b6 + b3
	c3 := b3 * b7 + b0

	call(c3)

	d0 := c0 * c2 + c1
	d1 := c1 * c3 + c2

	call(d1)

	e0 := d0 * d1 + c3

	call(e0)

	return e0 +
		a0 + a1 + a2 + a3 +
		a4 + a5 + a6 + a7 +
		a8 + a9 + a10 + a11 +
		a12 + a13 + a14 + a15
}

call :: proc(vl: int) -> int {
	return vl
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	return a(1, 2)
}

a :: proc(u: int, v: int) -> int {
	return b(u) + c(v)
}

b :: proc(u: int) -> int {
	return u * 2
}

c :: proc(v: int) -> int {
	return v * 3
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	return a(1, 2)
}

a :: proc(u: int, v: int) -> int {
	if u == 0 do return 0
	if v == 2 do return v * 6
	if u == 1 do return b(u) + c(v * 2)
	return b(u) + c(v)
}

b :: proc(u: int) -> int {
	return u * 2
}

c :: proc(v: int) -> int {
	return v * 3
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	vl := 0
	ptr := &vl

	set(ptr)

	return vl
}

set :: proc(ptr: ^int) -> int {
	ptr^ = 1
	return ptr^
}
`,
`
package main

opt_level :: "none"

Vls :: struct {
	a: int,
	b: i32,
	c: i16,
	d: i8,
}

main :: proc() -> int {
	vls := Vls{}

	add(&vls.a, 1)
	add(&vls.b, 1)
	add(&vls.c, 1)
	add(&vls.d, 1)

	return vls.a + int(vls.b) + int(vls.c) + int(vls.d)
}

add :: proc(ptr: ^$T, v: T) -> T {
	ptr^ = ptr^ + v
	return ptr^
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	{
		vl: u8 = 0 
		ptr := &vl
		ptr^ = 1
		if ptr^ != 1 do return 1
	}

	{
		vl: u16 = 0
		ptr := &vl
		ptr^ = 1
		if ptr^ != 1 do return 2
	}

	{
		vl: u32 = 0
		ptr := &vl
		ptr^ = 1
		if ptr^ != 1 do return 3
	}

	{
		vl: u64 = 0
		ptr := &vl
		ptr^ = 1
		if ptr^ != 1 do return 4
	}

	{
		vl: i8 = 0 
		ptr := &vl
		ptr^ = 0 - 1
		if ptr^ != 0 - 1 do return 5
	}

	{
		vl: i16 = 0
		ptr := &vl
		ptr^ = 0 - 1
		if ptr^ != 0 - 1 do return 6
	}

	{
		vl: i32 = 0
		ptr := &vl
		ptr^ = 0 - 1
		if ptr^ != 0 - 1 do return 7
	}

	{
		vl: i64 = 0
		ptr := &vl
		ptr^ = 0 - 1
		if ptr^ != 0 - 1 do return 8
	}

	return 0
}
`,
`
package main

opt_level :: "none"

Stru :: struct {
	a: int,
	b: StruB,
}

StruB :: struct {
	c: int,
	d: int,
}

main :: proc() -> int {
	st := Stru{b = {2, 3}}
	stcpy := st
	return stcpy.a + stcpy.b.c + stcpy.b.d
}
`,
`
package main

opt_level :: "none"

Inner :: struct {
	u8v:  u8,
	u16v: u16,
	i8v:  i8,
	i16v: i16,
}

Outer :: struct {
	u32v: u32,
	u64v: u64,
	i32v: i32,
	i64v: i64,
	inner: Inner,
}

main :: proc() -> int {
	st := Outer{
		u32v  = 10,
		u64v  = 20,
		i32v  = 0 - 30,
		i64v  = 0 - 40,
		inner = {
			1,
			2,
			0 - 3,
			0 - 4,
		},
	}

	ptr := &st

	ptr.u32v = ptr.u32v + 1
	ptr.u64v = ptr.u64v + 2
	ptr.i32v = ptr.i32v - 3
	ptr.i64v = ptr.i64v - 4

	ptr.inner.u8v  = ptr.inner.u8v + 5
	ptr.inner.u16v = ptr.inner.u16v + 6
	ptr.inner.i8v  = ptr.inner.i8v - 7
	ptr.inner.i16v = ptr.inner.i16v - 8

	stcpy := st

	return int(
		u64(stcpy.u32v) +
		u64(stcpy.u64v) +
		u64(stcpy.i32v) +
		u64(stcpy.i64v) +
		u64(stcpy.inner.u8v) +
		u64(stcpy.inner.u16v) +
		u64(stcpy.inner.i8v) +
		u64(stcpy.inner.i16v),
	)
}
`,
`
package main

opt_level :: "none"

Stru :: struct {
	a: int,
	b: int,
}

main :: proc() -> int {
	stru := Stru{1, 2}
	stru.a = stru.b + 1
	return stru.a + stru.b
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	return funnel(2, 2 + 2, 2 + 2 + 2)
}

funnel :: proc(a: int, b: int, c: int) -> int {
	return a + b + c
}
`,
`
package main

opt_level :: "none"

Stru :: struct {
	a: int,
	b: int,
	c: C,
}

C :: struct {
	a: int,
	b: int,
	c: D,
}

D :: struct {
	a: int,
	b: int,
}

main :: proc() -> int {
	vl := Stru{c = {c = {0, 0}}}
	vl.a = 3
	vl.b = 2
	vl.c = {1, 1, {vl.c.a + vl.c.b, 8}}
	vl.c.c = {vl.a, vl.b}
	return vl.a + vl.b + vl.c.a + vl.c.b + vl.c.c.a + vl.c.c.b
}
`,
`
package main

opt_level :: "none"

Stru :: struct {
	v: f32,
	b: int,
}

main :: proc() -> int {
	return fn(ofn())
}

ofn :: proc() -> Stru {
	return {0, 1}
}

fn :: proc(s: Stru) -> int {
	return int(s.v) + s.b
}
`,
`
package main

opt_level :: "none"

Stru :: struct {
	a: int,
	b: int,
}

Stru2 :: struct {
	a: int,
	b: int,
	c: int,
}

Stru3 :: struct {
	a: u8,
	b: u8,
	c: u8,
	d: u8,
	e: u8,
	f: u8,
	g: u8,
}

Stru4 :: struct {
	a: Stru3,
	b: Stru3,
	c: u8,
}

main :: proc() -> int {
	vl := 0
	vl += fortran({16, 20}, {30, 46, 50})
	vl += load_of_args(1, 2, 3, 4, 5, 6, 7, 8, 9)
	vl += brahma(1, 2, 3, 4, 5, {6, 7})
	vl += int(compose({{1, 2, 3, 4, 5, 6, 7},
		{8, 9, 10, 11, 12, 13, 14}, 15}))
	vl += return_stru(1, 2).a
	vl += int(return_stru3().f)
	vl += int(return_stru3().c)
	vl += stringa_dinga("", 1, "22", "333", 4, "55555",
		"666666", 7, "88888888", "999999999", 10)
	return vl
}

compose :: proc(a: Stru4) -> u8 {
	return kentus(a.a) + kentus(a.b) + a.c
}

kentus :: proc(a: Stru3) -> u8 {
	return a.a + a.b + a.c + a.d + a.e + a.f + a.g
}

fortran :: proc(a: Stru, b: Stru2) -> int {
	return a.a + a.b + b.a + b.b + b.c
}

brahma :: proc(a: int, b: int, c: int, d: int, e: int, f: Stru) -> int {
	return a + b + c + d + e + f.a + f.b
}

stringa_dinga :: proc(
	a: string,
	l: int,
	b: string,
	c: string,
	m: int,
	d: string,
	e: string,
	z: int,
	f: string,
	g: string,
	h: int,
) -> int {
	return len(a) + 3 * l + 8 * len(b) + 12 * len(c) + 24 * m +
		50 * len(d) + 100 * len(e) + 200 * z +
		400 * len(f) + 500 * len(g) + 1000 * h
}

load_of_args :: proc(
	a: int,
	b: int,
	c: int,
	d: int,
	e: int,
	f: int,
	g: int,
	h: int,
	i: int,
) -> int {
	return a + b + c + d + e + f + g + h + i
}

return_stru :: proc(a: int, b: int) -> Stru {
	return {a, b}
}

return_stru3 :: proc() -> Stru3 {
	return {1, 2, 3, 4, 5, 6, 7}
}

return_stru4 :: proc() -> Stru4 {
	return {return_stru3(), return_stru3(), 70}
}
`,
`
package main

opt_level :: "none"

Stru :: struct {
	a: int,
	b: int,
}

main :: proc() -> int {
	s := Stru{1, 2}
	mutate(s)
	return s.a + s.b
}

mutate :: proc(s: Stru) -> int {
	s := s
	s.a = 100
	s.b = 200
	return s.a + s.b
}
`,
`
package main

opt_level :: "none"

Inner :: struct {
	x: int,
	y: int,
}

Outer :: struct {
	a: Inner,
	b: int,
}

main :: proc() -> int {
	o := Outer{Inner{1, 2}, 3}
	return sum(o)
}

sum :: proc(o: Outer) -> int {
	return o.a.x + o.a.y + o.b
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a := 5
	b := 10
	x := a < b
	y := a == b
	r := 0
	if x do r += 1
	if !y do r += 2
	z := !x
	if z do r += 4
	return r
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a := 5
	b := 10
	x := int(a < b)
	y := int(a > b)
	return x * 100 + y
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a := 42
	p := &a
	pp := &p
	pp^^ = 100
	return a
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a: i32 = 100000
	b: i32 = 100000
	c := a * b

	x: u32 = 100000
	y: u32 = 100000
	z := x * y

	return int(c) + int(z)
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a := opaque(0 - 5)
	b: i16 = i16(a)
	c := b * 3

	d: i32 = i32(a)
	e := d * 3

	return int(c) + int(e)
}

opaque :: proc(x: int) -> int {
	return x
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a := opaque(0 - 100)
	b: i8 = i8(a)
	c := b / 3
	return int(c)
}

opaque :: proc(x: int) -> int {
	return x
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a := 100
	a /= 7
	a %= 4

	b: uint = 100
	b /= 7
	b %= 4

	return a + int(b)
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a := 15
	a &~= 6
	a |= 1
	a ~= 2
	a &= 254
	return a
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a := opaque(1)
	b: u16 = u16(a)
	c := -b
	return int(c)
}

opaque :: proc(x: int) -> int {
	return x
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a: i32 = 0 - 1
	return int(u32(a))
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	return int(get8()) + int(get16())
}

get8 :: proc() -> i8 {
	return 0 - 10
}

get16 :: proc() -> i16 {
	return 0 - 1000
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a: i32 = 0 - 100
	b: i32 = 7
	r := 0
	r += int(a / b)
	r += int(a % b)

	c: i16 = 0 - 100
	d: i16 = 7
	r += int(c / d)
	r += int(c % d)

	return r
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	x: i16 = 0 - 1000
	y: i8 = 0 - 50
	return int(x) + int(y)
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	b: u8 = 200
	c: u64 = 0
	c -= 1
	return int(i8(b)) + int(i32(c))
}
`,
`
package main

opt_level :: "none"

Stru :: struct {
	b: i16,
}

main :: proc() -> int {
	s := Stru{0 - 1000}
	return int(s.b * 2)
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a := 3
	b := 7
	a, b = b, a
	return a * 10 + b
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a: i8 = 0 - 5
	b := a * 2

	c := opaque(20)
	d: u8 = u8(c)
	e := d * 3

	return int(b) + int(e)
}

opaque :: proc(x: int) -> int {
	return x
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a := opaque(200)
	b: i8 = i8(a)
	d := opaque(3)
	e: i8 = i8(d)
	c := b / e
	return int(c)
}

opaque :: proc(x: int) -> int {
	return x
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	x := i32(opaque(10))
	y := i32(opaque(30))
	b := x - y
	c := i32(opaque(3))
	d := b / c
	return int(d)
}

opaque :: proc(x: int) -> int {
	return x
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	x := opaque(3)
	return int(5 >= x)
}

opaque :: proc(x: int) -> int {
	return x
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a := opaque(10)
	p := opaque_ptr(&a)
	x := p^
	a = 99
	if opaque(1) == 1 {
		return x
	}
	return 0
}

opaque_ptr :: proc(p: ^int) -> ^int {
	return p
}

opaque :: proc(x: int) -> int {
	return x
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a := opaque(511)
	b: u8 = u8(a)
	c := b / 2
	return int(c)
}

opaque :: proc(x: int) -> int {
	return x
}
`,
`
package main

opt_level :: "none"

Vec :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

consume :: proc(s: Vec, a: int, b: int, c: int, d: int, e: int, f: int) -> int {
	return s.x + s.y + a + b + c + d + e + f
}

main :: proc() -> int {
	v := Vec{opaque(10), opaque(20)}
	return consume(
		v,
		opaque(1),
		opaque(2),
		opaque(3),
		opaque(4),
		opaque(5),
		opaque(6),
	)
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	i := 0
	b := 0
	j := 0
	for {
		i += b
		j += 1
		if j >= 3 do break
	}

	return j
}
`,
`
package main

opt_level :: "none"

Stru :: struct {
	a: u8,
}

main :: proc() -> int {
	a: Stru = {}
	b: Stru = {}

	copy(&a, &b)

	return 0
}

copy :: proc(a: ^Stru, b: ^Stru) -> int {
	a^ = b^
	return 0
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	v := 1
	c := -1
	return cmps(-1, &v) + cmps(1, &v) +
		cmps(-1, &c) + cmps(1, &c) +
		imm_cmps(&v) + imm_cmps(&v) +
		imm_cmps(&c) + imm_cmps(&c)
}

imm_cmps :: proc(b: ^int) -> int {
	r := 0

	if 0 == b^ do r += 1
	if 0 != b^ do r += 2
	if 0 >= b^ do r += 4
	if 0 <= b^ do r += 8
	if 0 > b^ do r += 16
	if 0 < b^ do r += 32

	return r
}

cmps :: proc(a: int, b: ^int) -> int {
	r := 0

	if a == b^ do r += 1
	if a != b^ do r += 2
	if a >= b^ do r += 4
	if a <= b^ do r += 8
	if a > b^ do r += 16
	if a < b^ do r += 32

	return r
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	arr: [32]u8 = {}

	i := 0
	for {
		if i >= len(arr) do break
		arr[i] = u8(i)
		i += 1
	}

	i = 0
	sum := 0
	for {
		if i >= len(arr) do break
		sum += int(arr[i])
		i += 1
	}

	sarr := [4]int{16, 25, 31, 64}

	i = 0
	for {
		if i >= len(sarr) do break
		sarr[i] += i
		i += 1
	}

	i = 0
	for {
		if i >= len(sarr) do break
		sarr[i] += 1
		i += 1
	}

	j := 1
	i = 0
	for {
		if j >= len(sarr) do break
		sarr[i] = sarr[j] + 1
		i += 1
		j += 1
	}

	i = 0
	for {
		if i >= len(sarr) do break
		sum += sarr[i]
		i += 1
	}

	d: [3][3]int = {}

	i = 0
	for {
		if i >= len(d) do break
		j = 0
		for {
			if j >= len(d) do break
			d[i][j] = i * j
			j += 1
		}
		i += 1
	}

	i = 0
	for {
		if i >= len(d) do break
		j = 0
		for {
			if j >= len(d) do break
			sum += d[i][j]
			j += 1
		}
		i += 1
	}

	return sum
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	arr := [8]int{3, 14, 25, 8, 40, 17, 55, 2}

	cnt := 0
	i := 0
	for {
		if i >= len(arr) do break
		if arr[i] > 20 do cnt += 1
		i += 1
	}

	i = 0
	for {
		if i >= len(arr) do break
		arr[i] = -arr[i]
		i += 1
	}

	i = 0
	for {
		if i >= len(arr) do break
		arr[i] = ~arr[i]
		i += 1
	}

	i = 0
	for {
		if i >= len(arr) do break
		arr[i] += 7
		i += 1
	}

	i = 0
	for {
		if i >= len(arr) do break
		if i & 1 == 0 do arr[i] = 100
		i += 1
	}

	sum := 0
	i = 0
	for {
		if i >= len(arr) do break
		sum += arr[i]
		i += 1
	}

	return sum + cnt
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	arr := [8]int{3, 14, 25, 8, 40, 17, 55, 2}
	sum := 0
	i := 0

	slc: []int = arr[:]
	for {
		if i >= len(slc) do break
		sum += slc[i]
		i += 1
	}

	slc = slc[1:]
	i = 0
	for {
		if i >= len(slc) do break
		sum += slc[i]
		i += 1
	}

	slc = slc[:5]
	i = 0
	for {
		if i >= len(slc) do break
		sum += slc[i]
		i += 1
	}

	slc = slc[1:3]
	i = 0
	for {
		if i >= len(slc) do break
		sum += slc[i]
		i += 1
	}

	arra := [4]int{0, 1, 2, 3}
	slc = arra[4 - 4:]
	i = 0
	for {
		if i >= len(slc) do break
		sum += slc[i]
		i += 1
	}

	quick_sort(arr[:])

	i = 0
	for {
		if i >= len(arr) do break
		sum += arr[i] << uint(i)
		arr[i] = -arr[i]
		i += 1
	}

	bubble_sort(arr[:])

	i = 0
	for {
		if i >= len(arr) do break
		arr[i] = -arr[i]
		sum += arr[i] << uint(i)
		i += 1
	}

	return sum
}


bubble_sort :: proc(array: []int) -> int {
	count := len(array)

	init_j, last_j := 0, count - 1

	for {
		init_swap, prev_swap := -1, -1

		j := init_j
		for {
			if j >= last_j do break

			if array[j] > array[j + 1] {
				tmp := array[j + 1]
				array[j + 1] = array[j]
				array[j] = tmp
				prev_swap = j
				if init_swap == -1 {
					init_swap = j
				}
			}

			j += 1
		}

		if prev_swap == -1 {
			return 0
		}

		init_j = init_swap - 1
		if init_j < 0 do init_j = 0
		last_j = prev_swap
	}
}

quick_sort :: proc(array: []int) -> int {
	a := array
	n := len(a)
	if n < 2 {
		return 0
	}

	p := a[n / 2]
	i, j := 0, n - 1

	loop: for {
		for {if a[i] >= p do break; i += 1}
		for {if p >= a[j] do break; j -= 1}

		if i >= j {
			break loop
		}
		
		tmp := a[j]
		a[j] = a[i]
		a[i] = tmp

		i += 1
		j -= 1
	}

	quick_sort(a[0:i])
	quick_sort(a[i:n])

	return 0
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	vl := "Edward"
	return int(vl[0]) + int(vl[1:][0]) +
	int(vl[:1][0]) + int(vl[2:4][1])
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	@(static) g := 5
	g += 10
	return g
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	@(static) acc := 40
	@(static) cnt := 0
	@(static) flag := 0

	if acc == 40 do cnt += 1
	acc = -acc
	acc = ~acc
	acc += 3
	flag = 9

	return acc + cnt + flag
}
`,
`
package main

opt_level :: "none"

Parser :: struct {
	data: string,
	pos:  int,
}

peek :: proc(p: ^Parser) -> u8 {
	if p.pos >= len(p.data) do return 0
	return p.data[p.pos]
}

advance :: proc(p: ^Parser) -> u8 {
	c := peek(p)
	p.pos += 1
	return c
}

is_digit :: proc(c: u8) -> bool {
	if (c >= '0') & (c <= '9') do return true
	return false
}

is_hex :: proc(c: u8) -> bool {
	if (c >= '0') & (c <= '9') do return true
	if (c >= 'a') & (c <= 'f') do return true
	if (c >= 'A') & (c <= 'F') do return true
	return false
}

skip_ws :: proc(p: ^Parser) -> bool {
	for {
		c := peek(p)
		if (c == ' ') | (c == '\t') | (c == '\n') | (c == '\r') {
			p.pos += 1
		} else {
			break
		}
	}
	return true
}

parse_lit :: proc(p: ^Parser, lit: string) -> bool {
	i := 0
	for {
		if i >= len(lit) do break
		if peek(p) != lit[i] do return false
		p.pos += 1
		i += 1
	}
	return true
}

parse_string :: proc(p: ^Parser) -> bool {
	if advance(p) != '"' do return false
	for {
		c := advance(p)
		if c == '"' do return true
		if c == 0 do return false
		if c == '\\' {
			e := advance(p)
			if e == '"' do continue
			if e == '\\' do continue
			if e == '/' do continue
			if e == 'b' do continue
			if e == 'f' do continue
			if e == 'n' do continue
			if e == 'r' do continue
			if e == 't' do continue
			if e == 'u' {
				j := 0
				for {
					if j >= 4 do break
					if !is_hex(advance(p)) do return false
					j += 1
				}
				continue
			}
			return false
		}
		if c < 0x20 do return false
	}
}

parse_number :: proc(p: ^Parser) -> bool {
	if peek(p) == '-' do p.pos += 1
	c := peek(p)
	if c == '0' {
		p.pos += 1
	} else if (c >= '1') & (c <= '9') {
		p.pos += 1
		for {
			if !is_digit(peek(p)) do break
			p.pos += 1
		}
	} else {
		return false
	}
	if peek(p) == '.' {
		p.pos += 1
		if !is_digit(peek(p)) do return false
		for {
			if !is_digit(peek(p)) do break
			p.pos += 1
		}
	}
	c = peek(p)
	if (c == 'e') | (c == 'E') {
		p.pos += 1
		c = peek(p)
		if (c == '+') | (c == '-') do p.pos += 1
		if !is_digit(peek(p)) do return false
		for {
			if !is_digit(peek(p)) do break
			p.pos += 1
		}
	}
	return true
}

parse_array :: proc(p: ^Parser) -> bool {
	if advance(p) != '[' do return false
	skip_ws(p)
	if peek(p) == ']' {
		p.pos += 1
		return true
	}
	for {
		if !parse_value(p) do return false
		skip_ws(p)
		c := advance(p)
		if c == ']' do return true
		if c != ',' do return false
	}
}

parse_object :: proc(p: ^Parser) -> bool {
	if advance(p) != '{' do return false
	skip_ws(p)
	if peek(p) == '}' {
		p.pos += 1
		return true
	}
	for {
		skip_ws(p)
		if peek(p) != '"' do return false
		if !parse_string(p) do return false
		skip_ws(p)
		if advance(p) != ':' do return false
		if !parse_value(p) do return false
		skip_ws(p)
		c := advance(p)
		if c == '}' do return true
		if c != ',' do return false
	}
}

parse_value :: proc(p: ^Parser) -> bool {
	skip_ws(p)
	c := peek(p)
	if c == '{' do return parse_object(p)
	if c == '[' do return parse_array(p)
	if c == '"' do return parse_string(p)
	if c == 't' do return parse_lit(p, "true")
	if c == 'f' do return parse_lit(p, "false")
	if c == 'n' do return parse_lit(p, "null")
	if (c == '-') | is_digit(c) do return parse_number(p)
	return false
}

validate :: proc(input: string) -> bool {
	p := Parser{data = input, pos = 0}
	skip_ws(&p)
	if !parse_value(&p) do return false
	skip_ws(&p)
	if p.pos != len(p.data) do return false
	return true
}

main :: proc() -> int {
	score := 0

	if validate("true") do score += 1
	if validate("false") do score += 2
	if validate("null") do score += 4
	if validate("123") do score += 8
	if validate("-0.5e10") do score += 16
	if validate("\"hello\"") do score += 32
	if validate("[1, 2, 3]") do score += 64
	if validate("{\"a\": 1, \"b\": [true, null]}") do score += 128
	if validate("  {  }  ") do score += 256
	if validate("[]") do score += 512

	if !validate("") do score += 1024
	if !validate("{") do score += 2048
	if !validate("[1,]") do score += 4096
	if !validate("truex") do score += 8192
	if !validate("01") do score += 16384
	if !validate("\"un\\x\"") do score += 32768
	if !validate("{\"a\" 1}") do score += 65536
	if !validate("nul") do score += 131072

	return score
}
`,
`
package main

opt_level :: "none"

Vec3 :: struct {
	x: int,
	y: int,
	z: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := Vec3{opaque(10), opaque(20), opaque(30)}
	s.x = s.x + s.y
	s.z = s.z + s.x
	return s.x + s.y + s.z
}
`,
`
package main

opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := Vec2{opaque(5), opaque(7)}
	if opaque(1) > 0 {
		s.x = s.x + 100
	} else {
		s.x = s.x - 100
	}
	return s.x + s.y
}
`,
`
package main

opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	acc := Vec2{0, 0}
	i := 0
	n := opaque(5)
	for {
		if i >= n do break
		acc.x = acc.x + i
		acc.y = acc.y + 1
		i += 1
	}
	return acc.x * 100 + acc.y
}
`,
`
package main

opt_level :: "none"

Inner :: struct {
	x: int,
	y: int,
}

Outer :: struct {
	p: Inner,
	q: Inner,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	o := Outer{Inner{opaque(1), opaque(2)}, Inner{opaque(3), opaque(4)}}
	o.p.x = o.q.y
	o.q.x = o.p.y
	return o.p.x * 1000 + o.p.y * 100 + o.q.x * 10 + o.q.y
}
`,
`
package main

opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := Vec2{opaque(3), opaque(4)}
	t := s
	t.x = t.x + 1
	t.y = t.y + 1
	return s.x * 1000 + s.y * 100 + t.x * 10 + t.y
}
`,
`
package main

opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	a := Vec2{opaque(1), opaque(2)}
	b := Vec2{opaque(3), opaque(4)}
	c := Vec2{opaque(5), opaque(6)}
	d := Vec2{opaque(7), opaque(8)}
	a.x = a.x + b.x + c.x + d.x
	b.y = b.y + c.y + d.y + a.y
	return a.x * 100 + b.y + c.x + d.y
}
`,
`
package main

opt_level :: "none"

Vec3 :: struct {
	x: int,
	y: int,
	z: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := Vec3{}
	s.y = opaque(42)
	return s.x + s.y + s.z
}
`,
`
package main

opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

mk :: proc(a: int, b: int) -> Vec2 {
	return {a, b}
}

main :: proc() -> int {
	s := mk(opaque(6), opaque(9))
	s.x = s.x + s.y
	return s.x * 100 + s.y
}
`,
`
package main

opt_level :: "none"

Mixed :: struct {
	a: u8,
	b: u16,
	c: u32,
	d: i64,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	m := Mixed {
		u8(opaque(100)),
		u16(opaque(300)),
		u32(opaque(70000)),
		i64(opaque(500)),
	}
	m.a = m.a + 1
	m.b = m.b + 2
	m.c = m.c + 3
	m.d = m.d + 4
	return int(u64(m.a) + u64(m.b) + u64(m.c) + u64(m.d))
}
`,
`
package main

opt_level :: "none"

Vec3 :: struct {
	x: int,
	y: int,
	z: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := Vec3{opaque(2), opaque(3), opaque(4)}
	t := Vec3{s.x + s.y, s.y + s.z, s.z + s.x}
	s.x = t.x + t.z
	return s.x * 100 + t.y * 10 + t.x
}
`,
`
package main

opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := Vec2{opaque(3), opaque(8)}
	s.x, s.y = s.y, s.x
	return s.x * 100 + s.y
}
`,
`
package main

opt_level :: "none"

Vec3 :: struct {
	x: int,
	y: int,
	z: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := Vec3{opaque(1), opaque(2), opaque(3)}
	ptr := &s
	ptr.x = ptr.x + ptr.y
	ptr.z = ptr.z + ptr.x
	return s.x + s.y + s.z
}
`,
`
package main

opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

Particle :: struct {
	pos: Vec2,
	vel: Vec2,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	p := Particle{Vec2{opaque(0), opaque(0)}, Vec2{opaque(1), opaque(2)}}
	i := 0
	for {
		if i >= 10 do break
		p.pos.x = p.pos.x + p.vel.x
		p.pos.y = p.pos.y + p.vel.y
		if p.pos.x > 5 {
			p.vel.x = p.vel.x + 1
		}
		i += 1
	}
	return p.pos.x * 1000 + p.pos.y
}
`,
`
package main

opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := Vec2{opaque(3), opaque(5)}
	if opaque(1) > 0 {
	} else {
		s.x = 100
	}
	return s.x
}
`,
`
package main

opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := Vec2{opaque(5), opaque(7)}
	if opaque(1) > 0 {
	} else {
		s.x = opaque(10)
	}
	return s.x * 100 + s.y
}
`,
`
package main

opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := Vec2{opaque(3), opaque(4)}
	if opaque(1) == 1 {
		s.x = opaque(10)
	}
	s.y = s.x + s.y
	return s.x + s.y
}
`,
`
package main

opt_level :: "none"

Vec2 :: struct {
	x: int,
	y: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := Vec2{opaque(3), opaque(4)}
	if opaque(1) == 1 {
		s.x = opaque(10)
	}
	a := opaque(s.x)
	return s.x + s.y + a
}
`,
`
package main

opt_level :: "none"

S :: struct {
	a: int,
	b: int,
}

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	s := S{opaque(1), opaque(0)}
	i := 0
	n := opaque(9)
	for {
		if i >= n do break
		i += 1
		s.a = s.a + 1
		if s.a % 2 == 0 {
			continue
		}
		s.b = s.b + s.a
	}
	return s.a * 100 + s.b
}
`,
`
package main

opt_level :: "none"

Counters :: struct {
	hits:   int,
	misses: int,
}

main :: proc() -> int {
	@(static) buf : [16]u8
	@(static) c : Counters
	@(static) scale := 3

	i := 0
	for {
		if i >= 16 do break
		buf[i] = u8(i)
		i += 1
	}

	sum := 0
	j := 0
	for {
		if j >= 16 do break
		sum += int(buf[j])
		j += 1
	}

	c.hits = 7
	c.misses = 2

	return sum * scale + c.hits - c.misses
}
`,
`
package main

opt_level :: "none"

MAX_BLOCKS :: 64

Block :: struct {
	offset: int,
	size:   int,
	free:   bool,
}

Allocator :: struct {
	buf:    []u8,
	blocks: [MAX_BLOCKS]Block,
	count:  int,
}

alloc_init :: proc(a: ^Allocator, buf: []u8) {
	a.buf = buf
	a.count = 1
	a.blocks[0] = Block{offset = 0, size = len(buf), free = true}
}

align_up :: proc(x: int, align: int) -> int {
	return (x + align - 1) &~ (align - 1)
}

alloc_off :: proc(a: ^Allocator, size: int, align: int) -> int {
	if size <= 0 do return -1

	i := 0
	for {
		if i >= a.count do break
		b := a.blocks[i]
		if b.free {
			aligned := align_up(b.offset, align)
			pad := aligned - b.offset
			total := pad + size
			if b.size >= total {
				rem := b.size - total

				parts := [3]Block{}
				n := 0
				if pad > 0 {
					parts[n] = Block{offset = b.offset, size = pad, free = true}
					n += 1
				}
				parts[n] = Block{offset = aligned, size = size, free = false}
				n += 1
				if rem > 0 {
					parts[n] = Block {
						offset = aligned + size,
						size   = rem,
						free   = true,
					}
					n += 1
				}

				splice(a, i, n, parts)
				return aligned
			}
		}
		i += 1
	}

	return -1
}

splice :: proc(a: ^Allocator, idx: int, n: int, parts: [3]Block) {
	added := n - 1
	if added > 0 {
		j := a.count - 1
		for {
			if j <= idx do break
			a.blocks[j + added] = a.blocks[j]
			j -= 1
		}
	}
	k := 0
	for {
		if k >= n do break
		a.blocks[idx + k] = parts[k]
		k += 1
	}
	a.count += added
}

alloc_free :: proc(a: ^Allocator, offset: int) -> bool {
	i := 0
	for {
		if i >= a.count do break
		if (a.blocks[i].offset == offset) & (!a.blocks[i].free) {
			a.blocks[i].free = true
			coalesce(a)
			return true
		}
		i += 1
	}
	return false
}

coalesce :: proc(a: ^Allocator) {
	if a.count == 0 do return
	w := 0
	r := 1
	for {
		if r >= a.count do break
		if a.blocks[w].free & a.blocks[r].free {
			a.blocks[w].size += a.blocks[r].size
		} else {
			w += 1
			a.blocks[w] = a.blocks[r]
		}
		r += 1
	}
	a.count = w + 1
}

write_pattern :: proc(s: []u8, seed: u8) {
	i := 0
	for {
		if i >= len(s) do break
		s[i] = u8(int(seed) + i)
		i += 1
	}
}

check_pattern :: proc(s: []u8, seed: u8) -> bool {
	i := 0
	for {
		if i >= len(s) do break
		if s[i] != u8(int(seed) + i) do return false
		i += 1
	}
	return true
}

free_block_count :: proc(a: ^Allocator) -> int {
	c := 0
	i := 0
	for {
		if i >= a.count do break
		if a.blocks[i].free do c += 1
		i += 1
	}
	return c
}

test_coalesce :: proc(buf: []u8) -> bool {
	a: Allocator = {}
	alloc_init(&a, buf)

	x := alloc_off(&a, 100, 1)
	y := alloc_off(&a, 100, 1)
	z := alloc_off(&a, 100, 1)
	if (x != 0) | (y != 100) | (z != 200) do return false

	alloc_free(&a, x)
	alloc_free(&a, z)
	if free_block_count(&a) != 2 do return false

	alloc_free(&a, y)
	if free_block_count(&a) != 1 do return false

	whole := alloc_off(&a, len(buf), 1)
	return whole == 0
}

main :: proc() -> int {
	@(static) backing : [1024]u8
	@(static) coalesce_buf : [512]u8

	a: Allocator = {}
	alloc_init(&a, backing[:])

	score := 0

	o1 := alloc_off(&a, 100, 8)
	o2 := alloc_off(&a, 40, 16)
	o3 := alloc_off(&a, 7, 1)
	o4 := alloc_off(&a, 200, 32)

	if o1 >= 0 do score += 1
	if o2 >= 0 do score += 2
	if o3 >= 0 do score += 4
	if o4 >= 0 do score += 8

	if o2 & 15 == 0 do score += 16
	if o4 & 31 == 0 do score += 32

	s1 := backing[o1:o1 + 100]
	s2 := backing[o2:o2 + 40]
	s3 := backing[o3:o3 + 7]
	s4 := backing[o4:o4 + 200]

	write_pattern(s1, 1)
	write_pattern(s2, 50)
	write_pattern(s3, 100)
	write_pattern(s4, 7)

	if check_pattern(s1, 1) do score += 64
	if check_pattern(s2, 50) do score += 128
	if check_pattern(s3, 100) do score += 256
	if check_pattern(s4, 7) do score += 512

	alloc_free(&a, o2)
	alloc_free(&a, o3)

	if test_coalesce(coalesce_buf[:]) do score += 1024

	o5 := alloc_off(&a, 45, 8)
	if o5 >= 0 do score += 2048
	s5 := backing[o5:o5 + 45]
	write_pattern(s5, 200)
	if check_pattern(s5, 200) do score += 4096

	if check_pattern(s1, 1) do score += 8192

	if alloc_off(&a, 100000, 8) < 0 do score += 16384

	return score
}
`,
`
package main

opt_level :: "none"

divmod :: proc(a: int, b: int) -> (int, int) {
	return a / b, a % b
}

main :: proc() -> int {
	q, r := divmod(47, 5)
	return q * 100 + r
}
`,
`
package main

opt_level :: "none"

swap2 :: proc(a: int, b: int) -> (int, int) {
	return b, a
}

main :: proc() -> int {
	x := 3
	y := 7
	x, y = swap2(x, y)
	return x * 100 + y
}
`,
`
package main

opt_level :: "none"

four32 :: proc(base: i32) -> (i32, i32, i32, i32) {
	return base + 1, base + 2, base + 3, base + 4
}

main :: proc() -> int {
	a, b, c, d := four32(10)
	return int(a) * 1000 + int(b) * 100 + int(c) * 10 + int(d)
}
`,
`
package main

opt_level :: "none"

three :: proc(a: int, b: int, c: int) -> (int, int, int) {
	return a + b, b + c, a + c
}

main :: proc() -> int {
	x, y, z := three(1, 2, 3)
	return x * 100 + y * 10 + z
}
`,
`
package main

opt_level :: "none"

four :: proc(a: int) -> (int, int, int, int) {
	return a, a * 2, a * 3, a * 4
}

main :: proc() -> int {
	p, q, r, s := four(5)
	return p + q + r + s
}
`,
`
package main

opt_level :: "none"

Big :: struct {
	a: int,
	b: int,
	c: int,
	d: int,
}

split :: proc(seed: int) -> (int, int, Big) {
	return seed + 1, seed + 2, Big{seed + 3, seed + 4, seed + 5, seed + 6}
}

main :: proc() -> int {
	first, second, big := split(10)
	return first * 1000 + second * 100 + big.a + big.b + big.c + big.d
}
`,
`
package main

opt_level :: "none"

Pair :: struct {
	x: i32,
	y: i32,
}

mix :: proc(n: int) -> (int, Pair) {
	return n * 2, Pair{i32(n), i32(n + 1)}
}

main :: proc() -> int {
	scalar, pair := mix(7)
	return scalar * 100 + int(pair.x) * 10 + int(pair.y)
}
`,
`
package main

opt_level :: "none"

stats :: proc(a: int, b: int, c: int) -> (int, int, int) {
	return a + b + c, a * b * c, a - b - c
}

main :: proc() -> int {
	sum, _, _ := stats(2, 3, 4)
	_, prod, _ := stats(2, 3, 4)
	return sum * 100 + prod
}
`,
`
package main

opt_level :: "none"

produce :: proc(seed: int) -> (int, int, int) {
	return seed, seed + 1, seed + 2
}

consume :: proc(a: int, b: int, c: int) -> int {
	return a * 100 + b * 10 + c
}

main :: proc() -> int {
	return consume(produce(4))
}
`,
`
package main

opt_level :: "none"

with_args :: proc(a: int, b: int, c: int, d: int) -> (int, int, int) {
	return a + b, c + d, a + d
}

main :: proc() -> int {
	x, y, z := with_args(1, 2, 3, 4)
	return x * 100 + y * 10 + z
}
`,
`
package main

opt_level :: "none"

Small :: struct {
	a: i32,
	b: i32,
}

two_small :: proc(n: i32) -> (Small, Small) {
	return Small{n, n + 1}, Small{n + 2, n + 3}
}

main :: proc() -> int {
	p, q := two_small(10)
	return int(p.a) * 1000 + int(p.b) * 100 + int(q.a) * 10 + int(q.b)
}
`,
`
package main

opt_level :: "none"

opaque :: proc(x: int) -> int {
	return x
}

minmax :: proc(a: int, b: int) -> (int, int) {
	if a < b do return a, b
	return b, a
}

main :: proc() -> int {
	lo, hi := minmax(opaque(9), opaque(4))
	span := (hi - lo) * 2 + lo
	return span
}
`,
`
package main

opt_level :: "none"

Big :: struct {
	a: int,
	b: int,
	c: int,
}

many :: proc(base: int, extra: int) -> (int, i32, Big) {
	return base + extra, i32(base), Big{base, base + 1, extra}
}

main :: proc() -> int {
	first, second, big := many(5, 100)
	return first + int(second) * 10 + big.a + big.b + big.c
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	arr: [4]int = {1, 2, 3, 4}
	ptr := raw_data(&arr)
	slc := ptr[:2]
	ptr = raw_data(slc)
	return ptr[0] + ptr[1]
}
`,
`
package main

opt_level :: "none"

f :: proc(buf: []u8, value: u64, base: int) -> int {
	digits := "0123456789abcdefghijklmnopqrstuvxyz"

	b := u64(base)
	tmp: [65]u8 = {}
	v := value
	n := 0
	for {
		if v == 0 do break
		d := v % b
		tmp[n] = digits[int(d)]
		v /= b
		n += 1
	}
	i := 0
	for {
		if i >= n do break
		buf[i] = tmp[n - 1 - i]
		i += 1
	}
	return n
}

main :: proc() -> int {
	buf: [65]u8 = {}
	n := f(buf[:], 255, 16)
	return int(buf[0]) + int(buf[1]) + n  // 'f'+'f'+2 = 102+102+2=206
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	return int(1.5 + 2.5 * 3.0)
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	x: f64 = 1
	return int(
		((((x + x) + (x + x)) + ((x + x) + (x + x))) +
		(((x + x) + (x + x)) + ((x + x) + (x + x)))) +
		((((x + x) + (x + x)) + ((x + x) + (x + x))) +
		(((x + x) + (x + x)) + ((x + x) + (x + x)))),
	)
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	r: f32 = 0

	a: f32 = 20
	b: f32 = 6
	n: f32 = 0 - 7

	r += a + b
	r += a - b
	r += a * b
	r += a / b
	r += n / b
	r += n * b
	r += -a
	r += -n

	if a > b do r += 1
	if b < a do r += 2
	if a >= b do r += 4
	if a <= b do r += 8
	if a == a do r += 16
	if a != b do r += 32
	if n < b do r += 64
	if n <= n do r += 128

	return int(r)
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	r: f64 = 0

	a: f64 = 20
	b: f64 = 6
	n: f64 = 0 - 7

	r += a + b
	r += a - b
	r += a * b
	r += a / b
	r += n / b
	r += n * b
	r += -a
	r += -n

	if a > b do r += 1
	if b < a do r += 2
	if a >= b do r += 4
	if a <= b do r += 8
	if a == a do r += 16
	if a != b do r += 32
	if n < b do r += 64
	if n <= n do r += 128

	return int(r)
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a := opaque(12)

	r: f32 = 0

	r += a * 2.0
	r += a + 3.0
	r += a - 1.5
	r += a / 4.0

	return int(r)
}

opaque :: proc(i: f32) -> f32 {
	return i
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	a: f32 = 12
	pa := &a
	pa^ = pa^ * 2.0

	b: f64 = 10
	c: f64 = 6

	add_into(&b, 5.0)
	mul_into(&c, 3.0)

	return int(a + f32(b) + f32(c))
}

add_into :: proc(ptr: ^f64, v: f64) -> f64 {
	ptr^ = ptr^ + v
	return ptr^
}

mul_into :: proc(ptr: ^f64, v: f64) -> f64 {
	ptr^ = ptr^ * v
	return ptr^
}
`,
`
package main

opt_level :: "none"

add32 :: proc(ptr: ^f32, v: f32) -> f32 {
	ptr^ = ptr^ + v
	return ptr^
}

sub32 :: proc(ptr: ^f32, v: f32) -> f32 {
	ptr^ = ptr^ - v
	return ptr^
}

mul32 :: proc(ptr: ^f32, v: f32) -> f32 {
	ptr^ = ptr^ * v
	return ptr^
}

div32 :: proc(ptr: ^f32, v: f32) -> f32 {
	ptr^ = ptr^ / v
	return ptr^
}

add64 :: proc(ptr: ^f64, v: f64) -> f64 {
	ptr^ = ptr^ + v
	return ptr^
}

sub64 :: proc(ptr: ^f64, v: f64) -> f64 {
	ptr^ = ptr^ - v
	return ptr^
}

mul64 :: proc(ptr: ^f64, v: f64) -> f64 {
	ptr^ = ptr^ * v
	return ptr^
}

div64 :: proc(ptr: ^f64, v: f64) -> f64 {
	ptr^ = ptr^ / v
	return ptr^
}

main :: proc() -> int {
	a: f32 = 8
	add32(&a, 4)
	sub32(&a, 2)
	mul32(&a, 3)
	div32(&a, 5)

	b: f64 = 100
	add64(&b, 20)
	sub64(&b, 40)
	mul64(&b, 2)
	div64(&b, 4)

	return int(a + f32(b))
}
`,
`
package main

opt_level :: "none"

neg32_reg :: proc(x: f32) -> f32 {
	return -x
}

neg64_reg :: proc(x: f64) -> f64 {
	return -x
}

neg32 :: proc(x: ^f32) -> f32 {
	x^ = -x^
	return x^
}

neg64 :: proc(x: ^f64) -> f64 {
	x^ = -x^
	return x^
}

main :: proc() -> int {
	a: f32 = 5.5
	b: f64 = 10.25

	r: f64 = 0

	r += f64(neg32_reg(7.5))
	r += neg64_reg(3.25)
	r += f64(neg32(&a))
	r += neg64(&b)
	r += f64(a)
	r += b

	return int(r)
}
`,
`
package main

opt_level :: "none"

opaque32 :: proc(x: f32) -> f32 {
	return x
}

test_f32 :: proc(a: f32, b: f32) -> int {
	if a == b do return 1
	if a != b do return 2

	if a < b do return 3
	if a >= b do return 4

	if a > b do return 5
	if a <= b do return 6

	return 0
}

test_f64 :: proc(a: f64, b: f64) -> int {
	if a == b do return 10
	if a != b do return 20

	if a < b do return 30
	if a >= b do return 40

	if a > b do return 50
	if a <= b do return 60

	return 0
}

test_mixed_patterns :: proc(x: f32) -> int {
	a := opaque32(x)
	b := opaque32(x + 1)

	if a < b {
		if a <= b {
			if a != b {
				return 100
			}
		}
	}

	if a > b {
		if a >= b {
			if a == b {
				return 200
			}
		}
	}

	return 0
}

main :: proc() -> int {
	r := 0

	r += test_f32(10, 20)
	r += test_f32(20, 20)
	r += test_f32(30, 10)

	r += test_f64(10, 20)
	r += test_f64(20, 20)
	r += test_f64(30, 10)

	r += test_mixed_patterns(42)

	return r
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	v: f32 = 1
	c: f32 = 0 - 1
	return cmps(0 - 1, &v) + cmps(1, &v) +
		cmps(0 - 1, &c) + cmps(1, &c) +
		imm_cmps(&v) + imm_cmps(&c)
}

imm_cmps :: proc(b: ^f32) -> int {
	r := 0

	if 0 == b^ do r += 1
	if 0 != b^ do r += 2
	if 0 >= b^ do r += 4
	if 0 <= b^ do r += 8
	if 0 > b^ do r += 16
	if 0 < b^ do r += 32

	return r
}

cmps :: proc(a: f32, b: ^f32) -> int {
	r := 0

	if a == b^ do r += 1
	if a != b^ do r += 2
	if a >= b^ do r += 4
	if a <= b^ do r += 8
	if a > b^ do r += 16
	if a < b^ do r += 32

	return r
}
`,
`
package main

opt_level :: "none"

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	r := 0

	{
		a: f32 = 3.5
		b: f64 = f64(a)
		c: f32 = f32(b + 2.5)
		r += int(c)
	}

	{
		i8v: i8 = i8(opaque(0 - 100))
		i16v: i16 = i16(opaque(0 - 3000))
		i32v: i32 = i32(opaque(0 - 70000))
		i64v: i64 = i64(opaque(0 - 5000000))

		r += int(f32(i8v))
		r += int(f64(i8v))
		r += int(f32(i16v))
		r += int(f64(i16v))
		r += int(f32(i32v))
		r += int(f64(i32v))
		r += int(f32(i64v))
		r += int(f64(i64v))
	}

	{
		u8v: u8 = u8(opaque(200))
		u16v: u16 = u16(opaque(60000))
		u32v: u32 = u32(opaque(4000000))
		u64v: u64 = u64(opaque(7000000))

		r += int(f32(u8v))
		r += int(f64(u8v))
		r += int(f32(u16v))
		r += int(f64(u16v))
		r += int(f32(u32v))
		r += int(f64(u32v))
		r += int(f32(u64v))
		r += int(f64(u64v))
	}

	{
		a: f32 = 7.9
		b: f64 = 0 - 12.7
		r += int(i32(a))
		r += int(i64(a))
		r += int(i32(b))
		r += int(i64(b))
	}

	{
		a: f64 = 250.6
		b: f32 = 65000.0
		r += int(u8(a))
		r += int(u16(b))
		r += int(u32(a))
		r += int(u64(a))
	}

	return r
}
`,
`
package main

opt_level :: "none"

convert :: proc(x: f64) -> i64 {
	return i64(x)
}

main :: proc() -> int {
	return int(convert(0 - 42.75))
}
`,
`
package main

opt_level :: "none"

to_u32 :: proc(x: f64) -> u32 {
	return u32(x)
}

to_u64 :: proc(x: f64) -> u64 {
	return u64(x)
}

to_u64_f32 :: proc(x: f32) -> u64 {
	return u64(x)
}

main :: proc() -> int {
	a := to_u32(4.0e9) / 1_000_000_000
	b := to_u64(1.5e19) / 1_000_000_000_000_000_000
	c := to_u64_f32(1.5e19) / 1_000_000_000_000_000_000
	return int(a) + int(b) * 10 + int(c) * 100
}
`,
`
package main

opt_level :: "none"

convert :: proc(x: i64) -> f64 {
	return f64(x)
}

main :: proc() -> int {
	if convert(0 - 5_000_000_000) == 0 - 5.0e9 do return 1
	return 0
}
`,
`
package main

opt_level :: "none"

Kind :: enum i64 {
	Negative = -1,
}

to_f64 :: proc(x: Kind) -> f64 {
	return f64(x)
}

to_f32 :: proc(x: Kind) -> f32 {
	return f32(x)
}

main :: proc() -> int {
	if to_f64(.Negative) != f64(-1) do return 1
	if to_f32(.Negative) != f32(-1) do return 2
	return 0
}
`,
`
package main

opt_level :: "none"

convert :: proc(x: u64) -> f64 {
	return f64(x)
}

convert_f32 :: proc(x: u64) -> f32 {
	return f32(x)
}

main :: proc() -> int {
	x := u64(18_446_744_073_709_551_615)
	if convert(u64(9_223_372_036_854_776_833)) !=
	   9_223_372_036_854_777_856.0 {
		return 0
	}
	if convert_f32(u64(9_223_372_586_609_164_289)) !=
	   9_223_373_136_366_403_584.0 {
		return 0
	}
	return int(convert(x) / 1.0e18) + int(convert_f32(x) / 1.0e18) * 10
}
`,
`
package main

opt_level :: "none"

convert :: proc(x: f32) -> f64 {
	return f64(x)
}

main :: proc() -> int {
	if convert(1.5) == 1.5 do return 1
	return 0
}
`,
`
package main

opt_level :: "none"

convert :: proc(x: f64) -> f32 {
	return f32(x)
}

main :: proc() -> int {
	if convert(16_777_217.0) == 16_777_216.0 do return 1
	return 0
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	{
		vl: f32 = 0
		ptr := &vl
		ptr^ = 1.5
		if ptr^ != 1.5 do return 1
	}

	{
		vl: f64 = 0
		ptr := &vl
		ptr^ = 2.25
		if ptr^ != 2.25 do return 2
	}

	{
		vl: f32 = 0
		ptr := &vl
		ptr^ = 0 - 3.5
		if ptr^ != 0 - 3.5 do return 3
	}

	{
		vl: f64 = 0
		ptr := &vl
		ptr^ = 0 - 4.75
		if ptr^ != 0 - 4.75 do return 4
	}

	return 0
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	x: f64 = 0

	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16

	b0 := (a0  + a15) * 0.5 + a1
	b1 := (a1  + a14) * 0.5 + a2
	b2 := (a2  + a13) * 0.5 + a3
	b3 := (a3  + a12) * 0.5 + a4
	b4 := (a4  + a11) * 0.5 + a5
	b5 := (a5  + a10) * 0.5 + a6
	b6 := (a6  + a9 ) * 0.5 + a7
	b7 := (a7  + a8 ) * 0.5 + a0

	c0 := (b0 + b4) * 0.5 + b1
	c1 := (b1 + b5) * 0.5 + b2
	c2 := (b2 + b6) * 0.5 + b3
	c3 := (b3 + b7) * 0.5 + b0

	d0 := (c0 + c2) * 0.5 + c1
	d1 := (c1 + c3) * 0.5 + c2

	e0 := (d0 + d1) * 0.5 + c3

	return int(e0 +
		a0 + a1 + a2 + a3 +
		a4 + a5 + a6 + a7 +
		a8 + a9 + a10 + a11 +
		a12 + a13 + a14 + a15)
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	x: f64 = 0
	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16
	a16 := x + 17
	a17 := x + 18
	a18 := x + 19
	a19 := x + 20

	b0 := (a0 + a10 + a19) * 0.5
	b1 := (a1 + a11 + a18) * 0.5
	b2 := (a2 + a12 + a17) * 0.5
	b3 := (a3 + a13 + a16) * 0.5
	b4 := (a4 + a14 + a15) * 0.5
	b5 := (a5 + a15 + a14) * 0.5
	b6 := (a6 + a16 + a13) * 0.5
	b7 := (a7 + a17 + a12) * 0.5
	b8 := (a8 + a18 + a11) * 0.5
	b9 := (a9 + a19 + a10) * 0.5

	c0 := (b0 + b5 + a0 + a19) * 0.5
	c1 := (b1 + b6 + a1 + a18) * 0.5
	c2 := (b2 + b7 + a2 + a17) * 0.5
	c3 := (b3 + b8 + a3 + a16) * 0.5
	c4 := (b4 + b9 + a4 + a15) * 0.5

	return int(
		a0+a1+a2+a3+a4+a5+a6+a7+a8+a9+
		a10+a11+a12+a13+a14+a15+a16+a17+a18+a19+
		b0+b1+b2+b3+b4+b5+b6+b7+b8+b9+
		c0+c1+c2+c3+c4\
	)
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	x: f64 = 0
	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16

	b0 := (a0 + a8 ) * 0.5 + a15
	b1 := (a1 + a9 ) * 0.5 + a14
	b2 := (a2 + a10) * 0.5 + a13
	b3 := (a3 + a11) * 0.5 + a12
	b4 := (a4 + a12) * 0.5 + a11
	b5 := (a5 + a13) * 0.5 + a10
	b6 := (a6 + a14) * 0.5 + a9
	b7 := (a7 + a15) * 0.5 + a8

	c0 := b0 + b4
	c1 := b1 + b5
	c2 := b2 + b6
	c3 := b3 + b7

	d0 := c0
	d1 := c1
	d2 := c2
	d3 := c3

	if x == x {
		d0 = (d0 + a0) * 0.5 + a15
		d1 = (d1 + a1) * 0.5 + a14
		d2 = (d2 + a2) * 0.5 + a13
		d3 = (d3 + a3) * 0.5 + a12
	}

	e0 := (d0 + d1) * 0.5 + b0 + b1
	e1 := (d2 + d3) * 0.5 + b2 + b3
	e2 := (d0 + d2) * 0.5 + b4 + b5
	e3 := (d1 + d3) * 0.5 + b6 + b7

	f0 := e0
	f1 := e1
	f2 := e2
	f3 := e3

	if a0 == a0 {
		f0 = (f0 + a4) * 0.5 + a11
		f1 = (f1 + a5) * 0.5 + a10
		f2 = (f2 + a6) * 0.5 + a9
		f3 = (f3 + a7) * 0.5 + a8
	}

	return int(a0+a1+a2+a3+a4+a5+a6+a7+
		a8+a9+a10+a11+a12+a13+a14+a15+
		b0+b1+b2+b3+b4+b5+b6+b7+
		c0+c1+c2+c3+
		d0+d1+d2+d3+
		e0+e1+e2+e3+
		f0+f1+f2+f3)
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	x: f64 = 0

	a0  := x + 1
	a1  := x + 2
	a2  := x + 3
	a3  := x + 4
	a4  := x + 5
	a5  := x + 6
	a6  := x + 7
	a7  := x + 8
	a8  := x + 9
	a9  := x + 10
	a10 := x + 11
	a11 := x + 12
	a12 := x + 13
	a13 := x + 14
	a14 := x + 15
	a15 := x + 16

	call(a15)

	b0 := (a0  + a15) * 0.5 + a1
	b1 := (a1  + a14) * 0.5 + a2
	b2 := (a2  + a13) * 0.5 + a3
	b3 := (a3  + a12) * 0.5 + a4
	b4 := (a4  + a11) * 0.5 + a5
	b5 := (a5  + a10) * 0.5 + a6
	b6 := (a6  + a9 ) * 0.5 + a7
	b7 := (a7  + a8 ) * 0.5 + a0

	call(b7)

	c0 := (b0 + b4) * 0.5 + b1
	c1 := (b1 + b5) * 0.5 + b2
	c2 := (b2 + b6) * 0.5 + b3
	c3 := (b3 + b7) * 0.5 + b0

	call(c3)

	d0 := (c0 + c2) * 0.5 + c1
	d1 := (c1 + c3) * 0.5 + c2

	call(d1)

	e0 := (d0 + d1) * 0.5 + c3

	call(e0)

	return int(e0 +
		a0 + a1 + a2 + a3 +
		a4 + a5 + a6 + a7 +
		a8 + a9 + a10 + a11 +
		a12 + a13 + a14 + a15)
}

call :: proc(vl: f64) -> f64 {
	return vl
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	vl: f64 = 0
	vl += load_of_args(1, 2, 3, 4, 5, 6, 7, 8, 9, 10)
	vl += mixed(1, 2.0, 3, 4.0, 5, 6.0, 7, 8.0, 9, 10.0)
	return int(vl)
}

load_of_args :: proc(
	a: f64,
	b: f64,
	c: f64,
	d: f64,
	e: f64,
	f: f64,
	g: f64,
	h: f64,
	i: f64,
	j: f64,
) -> f64 {
	return a + b + c + d + e + f + g + h + i + j
}

mixed :: proc(
	a: int,
	b: f64,
	c: int,
	d: f64,
	e: int,
	f: f64,
	g: int,
	h: f64,
	i: int,
	j: f64,
) -> f64 {
	return f64(a) + b + f64(c) + d + f64(e) + f + f64(g) + h + f64(i) + j
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	r := 0

	{
		a: f32 = 100.5
		b := f64(a)
		c := f32(b)
		r += int(c)
	}

	{
		a: f64 = 0 - 250.75
		b := f32(a)
		c := f64(b)
		r += int(c)
	}

	{
		i := opaque(0 - 42)
		fa := f32(i)
		fb := f64(i)
		r += int(fa) + int(fb)
	}

	{
		f: f64 = 123.9
		r += int(i8(f))
		r += int(i16(f))
		r += int(i32(f))
		r += int(i64(f))
	}

	return r
}

opaque :: proc(x: int) -> int {
	return x
}
`,
`
package main

opt_level :: "none"

s8 :: proc(a: i8, b: i8) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

s16 :: proc(a: i16, b: i16) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

s32 :: proc(a: i32, b: i32) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

s64 :: proc(a: i64, b: i64) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

sint :: proc(a: int, b: int) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

main :: proc() -> int {
	r := 0

	r += s8(0 - 1, 1) + s8(5, 5) + s8(7, 0 - 3)
	r += s16(0 - 1, 1) + s16(5, 5) + s16(7, 0 - 3)
	r += s32(0 - 1, 1) + s32(5, 5) + s32(7, 0 - 3)
	r += s64(0 - 1, 1) + s64(5, 5) + s64(7, 0 - 3)
	r += sint(0 - 1, 1) + sint(5, 5) + sint(7, 0 - 3)

	return r
}
`,
`
package main

opt_level :: "none"

u8c :: proc(a: u8, b: u8) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

u16c :: proc(a: u16, b: u16) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

u32c :: proc(a: u32, b: u32) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

u64c :: proc(a: u64, b: u64) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

uintc :: proc(a: uint, b: uint) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

main :: proc() -> int {
	r := 0

	// high bit set operands so a signed comparison would give a different answer
	r += u8c(200, 5) + u8c(100, 100) + u8c(5, 200)
	r += u16c(50000, 5) + u16c(100, 100) + u16c(5, 50000)
	r += u32c(4000000, 5) + u32c(100, 100) + u32c(5, 4000000)
	r += u64c(100000000000000, 5) + u64c(100, 100) + u64c(5, 1000000000000000)
	r += uintc(100000000000000, 5) + uintc(100, 100) + uintc(5, 1000000000000000)

	return r
}
`,
`
package main

opt_level :: "none"

f32c :: proc(a: f32, b: f32) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

f64c :: proc(a: f64, b: f64) -> int {
	r := 0
	r += int(a == b)
	r += int(a != b) * 2
	r += int(a < b) * 4
	r += int(a <= b) * 8
	r += int(a > b) * 16
	r += int(a >= b) * 32
	return r
}

main :: proc() -> int {
	r := 0

	r += f32c(1, 2) + f32c(2, 2) + f32c(3, 2)
	r += f64c(1, 2) + f64c(2, 2) + f64c(3, 2)

	return r
}
`,
`
package main

opt_level :: "none"

si :: proc(a: i32) -> int {
	r := 0
	r += int(a == 7)
	r += int(a != 7) * 2
	r += int(a < 7) * 4
	r += int(a <= 7) * 8
	r += int(a > 7) * 16
	r += int(a >= 7) * 32
	return r
}

sil :: proc(a: i64) -> int {
	r := 0
	r += int(a == 7)
	r += int(a != 7) * 2
	r += int(a < 7) * 4
	r += int(a <= 7) * 8
	r += int(a > 7) * 16
	r += int(a >= 7) * 32
	return r
}

ui :: proc(a: u32) -> int {
	r := 0
	r += int(a == 7)
	r += int(a != 7) * 2
	r += int(a < 7) * 4
	r += int(a <= 7) * 8
	r += int(a > 7) * 16
	r += int(a >= 7) * 32
	return r
}

uil :: proc(a: u64) -> int {
	r := 0
	r += int(a == 7)
	r += int(a != 7) * 2
	r += int(a < 7) * 4
	r += int(a <= 7) * 8
	r += int(a > 7) * 16
	r += int(a >= 7) * 32
	return r
}

main :: proc() -> int {
	r := 0

	r += si(3) + si(7) + si(0 - 3)
	r += sil(3) + sil(7) + sil(0 - 3)
	r += ui(3) + ui(7) + ui(40000000)
	r += uil(3) + uil(7) + uil(10000000000000)

	return r
}
`,
`
package main

opt_level :: "none"

sld :: proc(a: i32, p: ^i32) -> int {
	r := 0
	r += int(a == p^)
	r += int(a != p^) * 2
	r += int(a < p^) * 4
	r += int(a <= p^) * 8
	r += int(a > p^) * 16
	r += int(a >= p^) * 32
	return r
}

uld :: proc(a: u32, p: ^u32) -> int {
	r := 0
	r += int(a == p^)
	r += int(a != p^) * 2
	r += int(a < p^) * 4
	r += int(a <= p^) * 8
	r += int(a > p^) * 16
	r += int(a >= p^) * 32
	return r
}

main :: proc() -> int {
	r := 0

	sv: i32 = 5
	r += sld(3, &sv) + sld(5, &sv) + sld(9, &sv)

	uv: u32 = 4000000
	r += uld(5, &uv) + uld(4000000, &uv) + uld(4000000, &uv)

	return r
}
`,
`
package main

opt_level :: "none"

fld32 :: proc(a: f32, p: ^f32) -> int {
	r := 0
	r += int(a == p^)
	r += int(a != p^) * 2
	r += int(a < p^) * 4
	r += int(a <= p^) * 8
	r += int(a > p^) * 16
	r += int(a >= p^) * 32
	return r
}

fld64 :: proc(a: f64, p: ^f64) -> int {
	r := 0
	r += int(a == p^)
	r += int(a != p^) * 2
	r += int(a < p^) * 4
	r += int(a <= p^) * 8
	r += int(a > p^) * 16
	r += int(a >= p^) * 32
	return r
}

main :: proc() -> int {
	r := 0

	v32: f32 = 2
	r += fld32(1, &v32) + fld32(2, &v32) + fld32(3, &v32)

	v64: f64 = 2
	r += fld64(1, &v64) + fld64(2, &v64) + fld64(3, &v64)

	return r
}
`,
`
package main

opt_level :: "none"

Si6 :: struct {
	a: i32,
	b: i32,
	c: i32,
	d: i32,
	e: i32,
	f: i32,
}

Ui6 :: struct {
	a: u32,
	b: u32,
	c: u32,
	d: u32,
	e: u32,
	f: u32,
}

// each field is a distinct single use load so it folds into the cmp's memory operand
msrc :: proc(a: i32, p: ^Si6) -> int {
	r := 0
	r += int(a == p.a)
	r += int(a != p.b) * 2
	r += int(a < p.c) * 4
	r += int(a <= p.d) * 8
	r += int(a > p.e) * 16
	r += int(a >= p.f) * 32
	return r
}

usrc :: proc(a: u32, p: ^Ui6) -> int {
	r := 0
	r += int(a == p.a)
	r += int(a != p.b) * 2
	r += int(a < p.c) * 4
	r += int(a <= p.d) * 8
	r += int(a > p.e) * 16
	r += int(a >= p.f) * 32
	return r
}

mdst :: proc(p: ^Si6) -> int {
	r := 0
	r += int(p.a == 7)
	r += int(p.b != 7) * 2
	r += int(p.c < 7) * 4
	r += int(p.d <= 7) * 8
	r += int(p.e > 7) * 16
	r += int(p.f >= 7) * 32
	return r
}

udst :: proc(p: ^Ui6) -> int {
	r := 0
	r += int(p.a == 7)
	r += int(p.b != 7) * 2
	r += int(p.c < 7) * 4
	r += int(p.d <= 7) * 8
	r += int(p.e > 7) * 16
	r += int(p.f >= 7) * 32
	return r
}

main :: proc() -> int {
	r := 0

	si := Si6{0 - 5, 0 - 5, 0 - 5, 0 - 5, 0 - 5, 0 - 5}
	r += msrc(0 - 9, &si) + msrc(0 - 5, &si) + msrc(3, &si)

	ui := Ui6{40000000, 40000000, 40000000, 40000000, 40000000, 40000000}
	r += usrc(5, &ui) + usrc(40000000, &ui) + usrc(40000001, &ui)

	di := Si6{3, 3, 3, 3, 3, 3}
	r += mdst(&di)
	dj := Si6{9, 9, 9, 9, 9, 9}
	r += mdst(&dj)

	du := Ui6{3, 3, 3, 3, 3, 3}
	r += udst(&du)
	dv := Ui6{40000000, 40000000, 40000000, 40000000, 40000000, 40000000}
	r += udst(&dv)

	return r
}
`,
`
package main

opt_level :: "none"

F32x6 :: struct {
	a: f32,
	b: f32,
	c: f32,
	d: f32,
	e: f32,
	f: f32,
}

F64x6 :: struct {
	a: f64,
	b: f64,
	c: f64,
	d: f64,
	e: f64,
	f: f64,
}

fsrc32 :: proc(a: f32, p: ^F32x6) -> int {
	r := 0
	r += int(a == p.a)
	r += int(a != p.b) * 2
	r += int(a < p.c) * 4
	r += int(a <= p.d) * 8
	r += int(a > p.e) * 16
	r += int(a >= p.f) * 32
	return r
}

fsrc64 :: proc(a: f64, p: ^F64x6) -> int {
	r := 0
	r += int(a == p.a)
	r += int(a != p.b) * 2
	r += int(a < p.c) * 4
	r += int(a <= p.d) * 8
	r += int(a > p.e) * 16
	r += int(a >= p.f) * 32
	return r
}

main :: proc() -> int {
	r := 0

	a32 := F32x6{2, 2, 2, 2, 2, 2}
	r += fsrc32(1, &a32) + fsrc32(2, &a32) + fsrc32(3, &a32)

	a64 := F64x6{2, 2, 2, 2, 2, 2}
	r += fsrc64(1, &a64) + fsrc64(2, &a64) + fsrc64(3, &a64)

	return r
}
`,
`
package main

main :: proc() -> int {
	i := 0
	total := 0
	for {
		if i >= 4 do break

		a := 0
		j := 0
		for {
			if j >= 4 do break
			a += j
			j += 1
		}

		b := 0
		k := 0
		for {
			if k >= 4 do break
			b += k * 2
			k += 1
		}

		total += a + b
		i += 1
	}
	return total % 251
}
`,
`
package main

foreign {
	malloc :: proc(size: int) -> rawptr ---
	free :: proc(size: rawptr) ---
}

main :: proc() -> int {
	slt := (^int)(malloc(8))
	slt^ = 0
	vl := slt^
	free(rawptr(slt))
	return vl
}
`,
`
package main

opt_level :: "none"

Color :: enum {
	Red,
	Green,
	Blue,
}

main :: proc() -> int {
	c := Color.Green
	return int(c)
}
`,
`
package main

opt_level :: "none"

Code :: enum {
	A = 3,
	B,
	C = 10,
}

main :: proc() -> int {
	return int(Code.B) + int(Code.C)
}
`,
`
package main

opt_level :: "none"

Flag :: enum u8 {
	X = 200,
	Y,
}

main :: proc() -> int {
	f := Flag.Y
	return int(f)
}
`,
`
package main

opt_level :: "none"

Dir :: enum {
	N,
	E,
	S,
	W,
}

main :: proc() -> int {
	d := Dir.S
	r := 0
	if d == Dir.S do r += 1
	if d != Dir.N do r += 2
	return r
}
`,
`
package main

opt_level :: "none"

State :: enum {
	Off,
	On,
}

main :: proc() -> int {
	s: State = .On
	if s == .On do return 5
	return 0
}
`,
`
package main

opt_level :: "none"

Kind :: enum {
	A,
	B,
}

Box :: struct {
	k: Kind,
	n: int,
}

main :: proc() -> int {
	b := Box{k = Kind.B, n = 7}
	return int(b.k) + b.n
}
`,
`
package main

opt_level :: "none"

Op :: enum {
	Add,
	Sub,
	Mul,
}

main :: proc() -> int {
	o := Op.Mul
	r := 0
	switch o {
	case .Add:
		r = 1
	case .Sub:
		r = 2
	case .Mul:
		r = 3
	}
	return r
}
`,
`
package main

opt_level :: "none"

Sign :: enum {
	Pos,
	Neg,
}

apply :: proc(s: Sign, x: int) -> int {
	if s == .Neg do return 100 - x
	return x
}

main :: proc() -> int {
	return apply(.Neg, 9)
}
`,
`
package main

opt_level :: "none"

V :: union {
	int,
	f32,
}

main :: proc() -> int {
	v: V = 42
	return v.(int)
}
`,
`
package main

opt_level :: "none"

V :: union {
	int,
	bool,
}

main :: proc() -> int {
	v: V = 7
	r := 0
	switch x in v {
	case int:
		r = x
	case bool:
		if x do r = 100
	}
	return r
}
`,
`
package main

opt_level :: "none"

V :: union {
	int,
}

main :: proc() -> int {
	v: V
	r := 0
	if v == nil do r += 1
	v = 5
	if v != nil do r += 2
	return r
}
`,
`
package main

opt_level :: "none"

V :: union {
	int,
	i32,
}

main :: proc() -> int {
	v: V = int(3)
	v = i32(9)
	return int(v.(i32))
}
`,
`
package main

opt_level :: "none"

P :: struct {
	x: int,
	y: int,
}

V :: union {
	int,
	P,
}

main :: proc() -> int {
	v: V = P{x = 4, y = 5}
	p := v.(P)
	return p.x + p.y
}
`,
`
package main

P :: struct {
	x: int,
	y: int,
}

V :: union {
	int,
	P,
}

Pair :: struct {
	p:     P,
	guard: int,
}

main :: proc() -> int {
	pr: Pair
	pr.guard = 0x70
	v: V = P{x = 4, y = 5}
	pr.p = v.(P)
	return pr.p.x + pr.p.y + pr.guard
}
`,
`
package main

opt_level :: "none"

V :: union {
	int,
	bool,
}

main :: proc() -> int {
	v: V = true
	r := 0
	#partial switch x in v {
	case int:
		r = 1
	case:
		r = 2
	}
	return r
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	return int(fib(i32(10))) + fib(10)
}

fib :: proc(x: $T) -> T {
	if x <= 2 {
		return 1
	}
	return fib(x - 1) + fib(x - 2)
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	return d(proc() -> int {return 10})
}

d :: proc(f: proc() -> int) -> int {
	return f()
}
`,
`
package main

opt_level :: "none"

Inner :: struct {
	x: int,
}

Holder :: struct {
	p: ^Inner,
}

main :: proc() -> int {
	local := Inner{1}
	h: Holder
	h.p = &local
	h.p.x = 42
	return local.x
}
`,
`
package main

opt_level :: "none"

Vec :: struct($T: typeid) {
	data: [^]T,
	len:  int,
}

Pair :: struct {
	a: int,
	b: int,
}

vec_push :: proc(v: ^Vec($T), x: ^T) {
	v.data[v.len] = x^
	v.len += 1
}

vec_at :: proc(v: ^Vec($T), i: int) -> ^T {
	return &v.data[i]
}

sum_ints :: proc(v: ^Vec(int)) -> int {
	s := 0
	i := 0
	for {
		if i >= v.len do break
		s += vec_at(v, i)^
		i += 1
	}
	return s
}

main :: proc() -> int {
	ibuf: [8]int = {}
	pbuf: [8]Pair = {}

	iv: Vec(int) = {}
	iv.data = raw_data(ibuf[:])
	a := 11
	b := 31
	vec_push(&iv, &a)
	vec_push(&iv, &b)

	pv: Vec(Pair) = {}
	pv.data = raw_data(pbuf[:])
	p := Pair{3, 4}
	vec_push(&pv, &p)

	q := vec_at(&pv, 0)
	return sum_ints(&iv) + q.a + q.b + iv.len + pv.len
}
`,
`
package main

opt_level :: "none"

@(static)
f := 0

w_call :: proc(
	a: int,
	m: int,
	data: string,
	name: string,
	a0: int,
	a1: int,
	nargs: int,
) -> int {
	fidx := w_find_func(a, m, data, name)
	if fidx < 0 {
		print("<no export>\n")
		return 0
	}
	if nargs >= 1 do wpush(a0)
	if nargs >= 2 do wpush(a1)
	return w_finish(a, m, fidx)
}

print :: proc(s: string) {}

w_find_func :: proc(a: int, b: int, c: string, d: string) -> int {
	return 10
}

wpush :: proc(i: int) {
	f += i
	f <<= 10
}

w_finish :: proc(a: int, b: int, c: int) -> int {
	return a + b * c
}

main :: proc() -> int {
	f = 0
	return w_call(0, 1, "", "", 2, 3, 4) + f
}
`,
`
package main

opt_level :: "none"

VL :: 1.0

main :: proc() -> int {
	vl: f32
	return int(vl + VL)
}
`,
`
package main

opt_level :: "none"

LANES :: 16

T :: u8

from_slice :: proc(slice: []$E) -> #simd[LANES]E {
	array: [LANES]E
	i := 0
	#no_bounds_check for {
		if i >= LANES do break
		array[i] = slice[i]
		i += 1
	}
	return transmute(#simd[LANES]E)array
}


linear_search :: proc (array: []$T, key: T) -> (index: int, found: bool) {
	for x, i in array {
		if x == key {
			return i, true
		}
	}
	return -1, false
}

simd_search :: proc(haistack: []$T, needle: T) -> (int, bool) {
	//LANES :: 16 / size_of(T)

	i := 0
	for {
		if i >= len(haistack) / LANES do break
		chunk := from_slice(haistack[i * LANES:][:LANES])
		mask := intrinsics.simd_lanes_eq(chunk, (#simd[LANES]T)(needle))
		bits := transmute(u16)intrinsics.simd_extract_lsbs(mask)
		if bits != 0 {
			return i * LANES +
				int(intrinsics.count_trailing_zeros(bits)), true
		}
		i += 1
	}

	idx, _ := linear_search(
		haistack[len(haistack) / LANES * LANES:],
		needle,
	)
	if idx < 0 do return -1, false
	return len(haistack) / LANES * LANES + idx, true
}

sum :: proc(slc: []u8) -> u8 {
	acc: #simd[LANES]u8

	i := 0
	for {
		if i + LANES >= len(slc) do break
		acc += from_slice(slc[i:i + LANES])
		i += LANES
	}

	sacc: u8
	for el in slc {
		sacc += el
	}

	return intrinsics.simd_reduce_add_bisect(acc) + sacc
}

main :: proc() -> int {
	haystack := "0123456789abcdefghijklmnopqrstuvxyz"
	res, _ := simd_search(transmute([]u8)haystack, 'z')
	res2, _ := simd_search(transmute([]u8)haystack, 'a')
	res3 := sum(transmute([]u8)haystack)
	return res + res2 * 10 + int(res3) * 100
}
`,
`
package main

from_slice :: proc($LANES: int, slice: []$E) -> #simd[LANES]E {
	array: [LANES]E
	i := 0
	#no_bounds_check for {
		if i >= LANES do break
		array[i] = slice[i]
		i += 1
	}
	return transmute(#simd[LANES]E)array
}

simd_fold :: proc(slc: []$T) -> T {
	LANES :: 16 / size_of(T)
	acc: #simd[LANES]T

	i := 0
	for {
		if i + LANES >= len(slc) do break
		acc += from_slice(LANES, slc[i:i + LANES])
		acc &= from_slice(LANES, slc[i:i + LANES])
		acc ~= from_slice(LANES, slc[i:i + LANES])
		acc |= from_slice(LANES, slc[i:i + LANES])
		acc -= from_slice(LANES, slc[i:i + LANES])
		i += LANES
	}

	sacc: T
	for el in slc[i:] {
		sacc += el
		sacc &= el
		sacc ~= el
		sacc |= el
		sacc -= el
	}

	return intrinsics.simd_reduce_add_bisect(acc) + sacc
}

init_inc :: proc(slc: []$T) {
	for &v, i in slc {
		v = T(i)
	}
}

main :: proc() -> int {
	vu8: [33]u8
	init_inc(vu8[:])
	vu16: [17]u16
	init_inc(vu16[:])
	vu32: [9]u32
	init_inc(vu32[:])
	vu64: [5]u64
	init_inc(vu64[:])

	res := 0
	res += int(simd_fold(vu8[:]))
	res += int(simd_fold(vu16[:]))
	res += int(simd_fold(vu32[:]))
	res += int(simd_fold(vu64[:]))

	return res
}
`,
`
package main

opt_level :: "none"


main :: proc() -> int {
	@(static)
	c := 0
	if c != 0 {
		foo()
		
		@(static)
		g := 0

		if g == 0 {
			return 1
		} else {
			return 0
		}
	}

	return 0
}

foo :: proc() {
	intrinsics.trap()
}
`,
`
package main

opt_level :: "mininal"

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	a := opaque(5)
	return int(a != 0)
}
`,
`
package main

opt_level :: "moderate"

V :: struct {
	a: i64,
	b: i64,
}

Pair :: struct {
	x: V,
	y: V,
}

ident :: proc(p: ^Pair) -> ^Pair {
	return p
}

main :: proc() -> int {
	pr: Pair
	p := ident(&pr)
	p.x.a = 5
	p.x.b = 6
	p.y = p.x
	p.x.a = 7
	return int(p.y.a) + int(p.y.b) * 10 + int(p.x.a) * 100
}
`,
`
package main

opt_level :: "moderate"

cpy :: proc(dst: [^]u8, src: [^]u8, n: int) {
	i := 2
	for {
		if i >= n do break
		dst[i] = src[i]
		i += 1
	}
}

main :: proc() -> int {
	a: [8]u8
	b: [8]u8
	i := 0
	for {
		if i >= 8 do break
		a[i] = u8(i + 1)
		b[i] = 100
		i += 1
	}
	cpy(([^]u8)(&b[0]), ([^]u8)(&a[0]), 8)
	r := 0
	i = 0
	for {
		if i >= 8 do break
		r += int(b[i]) * (i + 1)
		i += 1
	}
	return r % 251
}
`,
`
package main

opt_level :: "moderate"

cpy :: proc(dst: [^]u8, src: [^]u8, n: int) {
	i := 0
	for {
		if i >= n do break
		dst[i * 2] = src[i * 2]
		i += 1
	}
}

main :: proc() -> int {
	a: [8]u8
	b: [8]u8
	i := 0
	for {
		if i >= 8 do break
		a[i] = u8(i + 1)
		b[i] = 100
		i += 1
	}
	cpy(([^]u8)(&b[0]), ([^]u8)(&a[0]), 4)
	r := 0
	i = 0
	for {
		if i >= 8 do break
		r += int(b[i]) * (i + 1)
		i += 1
	}
	return r % 251
}
`,
`
package main

opt_level :: "aggresive"

dv :: proc(a: int, b: int) -> int {
	return a / b
}

pick :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	n := pick(3)
	if n > 100 {
		return dv(1, 0)
	}
	return 7
}
`,
`
package main

opt_level :: "aggresive"

S :: struct {
	a: u8,
	c: u16,
}

sink :: proc(p: ^S) -> int {
	return int(p.a) + int(p.c) * 4
}

main :: proc() -> int {
	s: S
	s.a = 1
	return sink(&s)
}
`,
`
package main

opt_level :: "none"

mul8 :: proc(a: i8, b: i8) -> i8 {
	return a * b
}

main :: proc() -> int {
	return int(mul8(7, 9))
}
`,
`
package main

opt_level :: "none"

d :: proc(a: int, b: int, c: int, e: int, f: proc() -> int) -> int {
	r := f()
	r += a
	r += b
	r += c
	r += e
	r += f()
	return r
}

main :: proc() -> int {
	return d(1, 2, 4, 8, proc() -> int {return 10})
}
`,
`
package main

opt_level :: "none"

sh :: proc(a: uint, n: uint) -> uint {
	return a << n
}

main :: proc() -> int {
	return int(sh(1, 64) + sh(3, 65))
}
`,
`
package main

opt_level :: "none"

nan :: proc(x: f64) -> f64 {
	return x / (x - x)
}

main :: proc() -> int {
	n := nan(0)
	return int(n == 1) + 2 * int(n != 1)
}
`,
`
package main

opt_level :: "none"

shifts :: proc(x: u32) -> u32 {
	return (x << 40) + (x >> 33)
}

main :: proc() -> int {
	return int(shifts(7))
}
`,
`
package main

opt_level :: "none"

shifts :: proc(x: $T, n: uint) -> int {
	left := x << n
	right := x >> n
	return int(left) ~ int(right) ~ int(x) ~ int(n)
}

main :: proc() -> int {
	// COMPILER BUG: inferred array lengths are rejected by the frontend.
	// counts := [?]uint{0, 1, 7, 8, 15, 16, 31, 32, 63, 64, 65}
	counts := [11]uint{0, 1, 7, 8, 15, 16, 31, 32, 63, 64, 65}
	r := 0
	for n in counts {
		r = r * 3 + shifts(u8(165), n)
		r = r * 3 + shifts(i8(-85), n)
		r = r * 3 + shifts(u16(42405), n)
		r = r * 3 + shifts(i16(-21845), n)
		r = r * 3 + shifts(u32(2779096485), n)
		r = r * 3 + shifts(i32(-1431655765), n)
		r = r * 3 + shifts(u64(11936128518282651045), n)
		r = r * 3 + shifts(i64(-6148914691236517205), n)
	}
	return r
}
`,
`
package main

opt_level :: "none"

signed :: proc(x: $T) -> int {
	return(
		int(x / 2) * 3 +
		int(x % 2) * 5 +
		int(x / 8) * 7 +
		int(x % 8) * 11 +
		int(x / -4) * 13 +
		int(x % -4) * 17 \
	)
}

unsigned :: proc(x: $T) -> int {
	return int(x / 2) * 3 + int(x % 2) * 5 + int(x / 16) * 7 + int(x % 16) * 11
}

main :: proc() -> int {
	// COMPILER BUG: inferred array lengths are rejected by the frontend.
	// values := [?]i64{...}
	values := [14]i64{
		0,
		1,
		-1,
		7,
		-7,
		8,
		-8,
		0x7f,
		-0x80,
		0x7fff,
		-0x8000,
		0x7fff_ffff,
		-0x8000_0000,
		-0x7fff_ffff_ffff_ffff - 1,
	}
	r := 0
	for v in values {
		r = r * 3 + signed(i8(v))
		r = r * 3 + signed(i16(v))
		r = r * 3 + signed(i32(v))
		r = r * 3 + signed(i64(v))
		r = r * 3 + unsigned(u8(v))
		r = r * 3 + unsigned(u16(v))
		r = r * 3 + unsigned(u32(v))
		r = r * 3 + unsigned(u64(v))
	}
	return r
}
`,
`
package main

opt_level :: "none"

chain :: proc(a, b: int, p: ^bool) -> int {
	r := 0
	if a < b && b != 7 do r += 1
	if !(a == b) do r += 2
	if p^ && a > 3 do r += 4
	c := a < b
	d := !c
	if d == false do r += 8
	if (a > 0) == (b > 0) do r += 16
	if (a != 0) != c do r += 32
	if c && !(b == 3) || a == 5 do r += 64
	return r
}

main :: proc() -> int {
	t := true
	f := false
	r := 0
	// COMPILER BUG: on wasm the inner backedge re-enters the outer loop and
	// reruns the inner initializer, so nested loops never terminate.
	// for a := -2; a <= 8; a += 1 {
	// 	for b := -2; b <= 8; b += 1 {
	for k := 0; k < 121; k += 1 {
		a := k / 11 - 2
		b := k % 11 - 2
		r = r * 7 + chain(a, b, &t)
		r = r * 7 + chain(a, b, &f)
	}
	return r
}
`,
`
package main

opt_level :: "none"

V :: #simd[16]u8

bits :: proc(h: V, n: u8) -> int {
	mask := intrinsics.simd_lanes_eq(h, V(n))
	// COMPILER BUG: arm64 has no lowering for extracting the most significant bits.
	// msbs := int(transmute(u16)intrinsics.simd_extract_msbs(mask))
	return int(transmute(u16)intrinsics.simd_extract_lsbs(mask))
}

// COMPILER BUG: nested loops never terminate on wasm, so the lanes are walked
// the way bac's simd_iter_next does it, in a single loop.
// for h, i in hs {
// 	m := transmute(u16)intrinsics.simd_extract_lsbs(intrinsics.simd_lanes_eq(h, V(n)))
// 	for m != 0 {
first_lanes :: proc(hs: []V, n: u8) -> int {
	r := 0
	i := 0
	m: u16 = 0
	for {
		if m != 0 {
			r = r * 31 + (i - 1) * 16 + int(intrinsics.count_trailing_zeros(m))
			m &= m - 1
		} else if i < len(hs) {
			m = transmute(u16)intrinsics.simd_extract_lsbs(intrinsics.simd_lanes_eq(hs[i], V(n)))
			i += 1
		} else {
			break
		}
	}
	return r
}

main :: proc() -> int {
	bytes := [4][16]u8{
		{7, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15},
		{0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 7},
		{7, 7, 0x80, 7, 0xff, 7, 6, 7, 0x87, 9, 7, 11, 12, 7, 14, 7},
		{0, 1, 2, 3, 4, 5, 6, 0x80, 8, 9, 10, 11, 12, 13, 14, 0xff},
	}
	hs: [4]V
	for i := 0; i < 4; i += 1 {
		hs[i] = transmute(V)bytes[i]
	}
	needles := [5]u8{7, 0x80, 0xff, 0, 200}
	r := 0
	for k := 0; k < 20; k += 1 {
		r = r * 5 + bits(hs[k / 5], needles[k % 5])
	}
	// COMPILER BUG: inlining first_lanes into a loop nests the loops again.
	// for n in needles {
	// 	r = r * 5 + first_lanes(hs[:], n)
	// }
	r = r * 5 + first_lanes(hs[:], 7)
	r = r * 5 + first_lanes(hs[:], 0x80)
	r = r * 5 + first_lanes(hs[:], 0xff)
	r = r * 5 + first_lanes(hs[:], 0)
	r = r * 5 + first_lanes(hs[:], 200)
	return r
}
`,
`
package main

opt_level :: "none"

shifts :: proc(x: $T, n: $C) -> int {
	return int(x << uint(n)) ~ int(x >> uint(n))
}

main :: proc() -> int {
	r := shifts(u64(165), u8(7)) +
	       shifts(i64(-85), u8(65)) +
	       shifts(u32(42405), u16(31)) +
	       shifts(i32(-21845), u16(65535)) +
	       shifts(u64(2779096485), u32(63)) +
	       shifts(i64(-1431655765), u32(64)) +
	       shifts(u64(165), u64((1 << 32) + 1)) +
	       shifts(i64(-85), u64((1 << 32) + 1)) +
	       shifts(u64(165), u64(4294967296)) +
	       shifts(i64(-85), u64(18446744073709551615))
	return r
}
`,
`
package main

opt_level :: "none"

id :: proc(x: $T) -> T {return x}

main :: proc() -> int {
	c := id(u64(18446744073709551615))
	return int(f64(c) / 1e18)
}
`,
`
package main

opt_level :: "none"

id :: proc(x: $T) -> T {return x}

main :: proc() -> int {
	d := id(f64(4.0e9))
	return int(u32(d) / 1000000)
}
`,
`
package main

opt_level :: "none"

src :: proc(x: f64) -> f64 {
	return x * 1.5 + 1.0
}

main :: proc() -> int {
	a := src(1)
	b := src(2)
	c := src(3)
	d := src(4)
	e := src(5)
	f := src(6)
	g := src(7)
	h := src(8)
	i := src(9)
	j := src(10)
	k := src(11)
	l := src(12)
	m := src(13)
	n := src(14)
	o := src(15)
	p := src(16)
	q := 0
	for {
		if q == 2 do break
		t := a
		a = b; b = c; c = d; d = e; e = f; f = g; g = h; h = i
		i = j; j = k; k = l; l = m; m = n; n = o; o = p; p = t
		q += 1
	}
	return int(a + b*2 + c*3 + d*4 + e*5 + f*6 + g*7 + h*8 + i*9 + j*10 + k*11 + l*12 + m*13 + n*14 + o*15 + p*16) % 241
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	@(static)
	garr: [8]f64
	@(static)
	gi: [12]int

	i := 0
	for {
		if i == 8 do break
		garr[i] = f64(i)
		i += 1
	}
	a0 := gi[0]
	a1 := gi[1]
	a2 := gi[2]
	a3 := gi[3]
	a4 := gi[4]
	a5 := gi[5]
	a6 := gi[6]
	a7 := gi[7]
	a8 := gi[8]
	a9 := gi[9]
	x := f64(3.5)
	r := 0
	j := 0
	for {
		if j == 8 do break
		if x > garr[j] do r += 1
		j += 1
	}
	return r + a0 + a1 + a2 + a3 + a4 + a5 + a6 + a7 + a8 + a9
}
`,
`
package main

opt_level :: "none"

opaque :: proc(x: int) -> int {
	return x * 3 + 1
}

main :: proc() -> int {
	v0 := 1
	v1 := 2
	v2 := 3
	v3 := 4
	v4 := 5
	v5 := 6
	v6 := 7
	v7 := 8
	i := 0
	for {
		if i == 5 do break
		i += 1
		t := opaque(v0 + i)
		v0 = v0 + v1 + t
		v1 = v1 + v2 + t
		v2 = v2 + v3 + t
		v3 = v3 + v4 + t
		v4 = v4 + v5 + t
		v5 = v5 + v6 + t
		v6 = v6 + v7 + t
		v7 = v7 + v0 + t
	}
	return (v0 + v1 * 2 + v2 * 3 + v3 * 4 + v4 * 5 + v5 * 6 + v6 * 7 + v7 * 8) % 251
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	v1 := 1
	v2 := 2
	v3 := 3
	v4 := 4
	v5 := 5
	v6 := 6
	v7 := 7
	v8 := 8
	v9 := 9
	v10 := 10
	v11 := 11
	v12 := 12
	v13 := 13
	v14 := 14
	v15 := 15
	i := 0
	for {
		if i == 7 do break
		i += 1
		v1 = v1 + v2
		v2 = v2 ~ v3
		v3 = v3 + v4
		v4 = v4 ~ v5
		v5 = v5 + v6
		v6 = v6 ~ v7
		v7 = v7 + v8
		v8 = v8 ~ v9
		v9 = v9 + v10
		v10 = v10 ~ v11
		v11 = v11 + v12
		v12 = v12 ~ v13
		v13 = v13 + v14
		v14 = v14 ~ v15
		v15 = v15 ~ v1
	}
	r := 0
	r += v1 * 1
	r += v2 * 2
	r += v3 * 3
	r += v4 * 4
	r += v5 * 5
	r += v6 * 6
	r += v7 * 7
	r += v8 * 8
	r += v9 * 9
	r += v10 * 10
	r += v11 * 11
	r += v12 * 12
	r += v13 * 13
	r += v14 * 14
	r += v15 * 15
	return r % 251
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	v4 := 42
	c := 0
	for {
		if c == 3 do break
		c += 1
		v4 = c + 7
	}
	return v4
}
`,
`
package main

opt_level :: "moderate"
opaque :: proc(x: int, y: int) -> int {
	return (x * 3 + y * 5 + 1) & 0xffff
}
main :: proc() -> int {
	v0 := 25
	v1 := 49
	v2 := 33
	v3 := 22
	v4 := 34
	v5 := 13
	v6 := 6
	v7 := 19
	v8 := 16
	v9 := 23
	v10 := 1
	v11 := 25
	v12 := 41
	v13 := 13
	c1 := 0
	for {
		if c1 == 5 do break
		c1 += 1
		v2, v4, v13, v5, v6, v3 = v4, v13, v5, v6, v3, v2
		v6 = (v6 * ((v13 | v1))) & 0xffff
		v6, v1, v7 = v1, v7, v6
	}
	c2 := 0
	for {
		if c2 == 5 do break
		c2 += 1
		v6 = (v6 * ((v0 - v5))) & 0xffff
		c3 := 0
		for {
			if c3 == 2 do break
			c3 += 1
			v10, v1, v5, v11, v4, v13 = v1, v5, v11, v4, v13, v10
			v4 = (v4 - ((v7 << uint(v0 & 7)))) & 0xffff
		}
		v12, v1, v8, v4, v13 = v1, v8, v4, v13, v12
		v13 = (v13 * ((v13 - v10))) & 0xffff
		v6 = (v6 & ((v8 >> uint(v9 & 7)))) & 0xffff
	}
	v5 = (v5 + ((v5 / (v1 & 7 + 1)))) & 0xffff
	r := 0
	r += v1 * 2
	r += v2 * 3
	r += v3 * 4
	r += v4 * 5
	r += v5 * 6
	r += v6 * 7
	r += v7 * 8
	r += v8 * 9
	r += v9 * 10
	r += v10 * 11
	r += v11 * 12
	r += v12 * 13
	r += v13 * 14
	return r % 251
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	b := 2
	i := 0
	for {
		i += 1
		if i > 1 do break
		b = 5
	}
	return b + 100
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	s := 0
	i := 0
	for {
		i += 1
		if i > 3 do break
		switch i {
		case 1:
			s += 1
			break
		case:
			s += 2
		}
		s += 10
	}
	return s
}
`,
`
package main

V :: union {int, bool}

standalone :: proc(n: int) -> int {
	s := 0
	switch n {
	case 1:
		return 100
	case:
		tmp := 4
		s = tmp
		break
	}
	return s
}

typed :: proc(v: V) -> int {
	s := 0
	switch x in v {
	case int:
		tmp := x
		s = tmp
		break
	case bool:
		return 100
	}
	return s
}

main :: proc() -> int {
	s := 0
	i := 0
	Outer: for {
		i += 1
		if i > 4 do break
		Pick: switch i {
		case 1:
			tmp := 20
			switch i {
			case 1:
				s += tmp
				break
			case:
				s += 100
			}
			s += 2
			break Pick
		case 2:
			continue
		case 3:
			break Outer
		case:
			s += 100
		}
		s += 1
	}
	v: V = 7
	return s + standalone(0) + typed(v)
}
`,
`
package main

main :: proc() -> int {
	switch 1 {
	case 1:
		fallthrough
	case:
	}
	return 0
}
`,
`
package main

opt_level :: "mininal"

main :: proc() -> int {
	a: i64 = -8
	b := i32(a)
	r := 0
	if b < 0 do r += 1
	if b > 5 do r += 2
	if (b >> 1) == -4 do r += 16
	r += int(b % 3)
	return r + 100
}
`,
`
package main

opt_level :: "mininal"

main :: proc() -> int {
	x: f64 = 0.1
	y := f32(x)
	z := f64(y)
	return int((z - 0.1) * 1e18) % 251
}
`,
`
package main

opt_level :: "moderate"

S :: struct {
	a: [4]int,
	m: int,
	b: [4]int,
}

main :: proc() -> int {
	x := S{}
	x.m = 5
	return x.a[0] + x.m + x.b[3] + 10
}
`,
`
package main

opt_level :: "aggresive"

S :: struct {
	a: [3]int,
	m: int,
	b: [2]int,
}

dirty :: proc() -> int {
	junk: [64]int
	i := 0
	for {
		if i >= 64 do break
		junk[i] = 0x55
		i += 1
	}
	return junk[3]
}

main :: proc() -> int {
	d := dirty()
	x := S{}
	x.m = 5
	s := x.a[0] + x.a[1] + x.a[2] + x.m + x.b[0] + x.b[1]
	return (s + d) % 251
}
`,
`
package main

opt_level :: "none"

main :: proc() -> int {
	r := 3
	x := 0
	if r > 0 && r < 5 do x += 1
	return x + 10
}
`,
`
package main

bump :: proc(p: ^int, value: bool) -> bool {
	p^ += 1
	return value
}

main :: proc() -> int {
	n := 0
	r := 0
	if false && bump(&n, true) do r += 100
	if true || bump(&n, false) do r += 1
	if true && bump(&n, true) do r += 2
	if false || bump(&n, true) do r += 4
	x := bump(&n, false) && bump(&n, true)
	y := bump(&n, true) || bump(&n, false)
	z := (bump(&n, false) || bump(&n, true)) && bump(&n, true)
	if !x && y && z do r += 8
	return r + n * 10
}
`,
`
package main

opt_level :: "moderate"

main :: proc() -> int {
	arr: [16]u8
	p := transmute(^u64)&arr[0]
	p^ = 0
	arr[4] = 1
	return int(p^ % 251)
}
`,
`
package main

opt_level :: "all"

main :: proc() -> int {
	x: u64 = 0x1234
	p := transmute(^u8)&x
	return int(p^) % 251
}
`,
`
package main

opt_level :: "all"

main :: proc() -> int {
	x: u64 = 0x1234
	p := transmute(^u8)&x
	p^ = 3
	return int(x % 251)
}
`,
`
package main

opt_level :: "moderate"

main :: proc() -> int {
	arr: [3]int
	arr[2] = arr[1]
	arr[1] = arr[0]
	return arr[2]
}
`,
`
package main

Foo :: struct {
	a: int,
	b: f32,
}

takes_int :: proc(a: int) -> int {
	return a
}

main :: proc() -> int {
	a: int = "hello"
	b: f32 = takes_int(1)
	c := takes_int("nope")
	d := takes_int()
	e := takes_int(1, 2)
	f: Foo = {a = "x", c = 1}
	g := f.missing
	return b
}
`,
`
package main

main :: proc() -> int {
	x := undefined_thing
	y: NotAType = 0
	z := undefined_proc(1)
	w := x + y + z
	return 0
}
`,
`
package main

main :: proc() -> int {
	s := "not a bool"
	if s {
	}

	n := 1
	for v in n {
	}

	for i := 0; i < 10; i += 1 {
	}

	return 0
}
`,
`
package main

main :: proc() -> int {
	a := 1
	b := a[0]
	c := a[1:2]
	d := a^
	e := transmute(i32)a
	f := !a
	g := a + "str"
	return 0
}
`,
`
package main

En :: enum {
	A,
	B,
}

Un :: union {
	int,
	f32,
}

main :: proc() -> int {
	e := En.C
	f: En = .D
	u: Un = "str"
	v := u.(bool)
	w := 1
	switch x in w {
	case int:
	}
	switch y in u {
	case bool:
	}
	return 0
}
`,
`
package main

Direct :: struct {
	d: Direct,
}

Through_Union :: struct {
	x: int,
	u: Variant,
}

Variant :: union {
	Through_Union,
}

Linked :: struct {
	next: ^Linked,
	v:    int,
}

main :: proc() -> int {
	Local :: struct {
		l: [2]Local,
	}
	l: Linked
	return size_of(Linked) + l.v
}
`,
`
package main

Vec :: struct($T: typeid) {
	x: T,
}

sum :: proc(a: $T, b: T) -> T {
	return a + b
}

main :: proc() -> int {
	v: Vec(int, f32)
	s := sum(1, "two")
	t := sum(1)
	return 0
}
`,
`
package main

Stru :: struct {
    v: int    
}

main :: proc() -> int {
    return 69 + size_of(Stru)
}
`,
`
package main

pair :: proc() -> (int, int) {
	return 1, 2
}

main :: proc() -> int {
	return 1, 2
}

other :: proc() -> int {
	a := len(1)
	b := raw_data(1)
	c := size_of()
	d, e, f := pair()
	g := 1(2)
	return 0
}
`,
`
package main

En :: enum {
	A = "no",
}

main :: proc() -> int {
	a: bool = 1.5
	b: string = 'c'
	c: [4]u8 = {1, 2, 3, 4, 5}
	d: #simd[3]u8
	e: #simd[2]u8
	f := nil
	g: ^int = nil
	h := g == nil
	i := En.A
	return 0
}
`,
`
package main

Bad :: struct {
	a, b: int,
}

two_names :: proc(a, b: int) -> int {
	return a
}

main :: proc() -> int {
	x := intrinsics.nonexistent(1)
	y := intrinsics(1)
	s := "str"
	z := s[s]
	w := cast(int)1
	v := +s
	switch r := 1; 2 {
	case:
	}
	return 0
}
`,
`
package main

only_ret :: proc(a: int) -> $T {
	return 0
}

main :: proc() -> int {
	return only_ret(1)
}
`,
`
package main

main :: proc() -> int {
	@(static) v1 := 0
	g := v1

	if g == 1 do return 0
	if g == 1 do return 1

	g = v1
	for {
		if g == 0 do break
		if g == 0 do break
	}

	return 10
}
`,
`
package main

main :: proc() -> int {
	i := 0
	for {
		if i >= 10 do break
		i += 1
	}

	mem: [16]u8

	i = 0
	for {
		if i >= len(mem) do break
		mem[i] = 1
		i += 1
	}

	return 0
}
`,
`
package main

main :: proc() -> int {
	v := 1
	for {
		v = 2 - v
		if v == 1 do break
	}
	return v
}
`,
`
package main

main :: proc() -> int {
	x := 1;
	for {
		if x == 1 {
			x = 2 - x
		} else {
			x = 99
		}
		if x == 1 do break
	}
	return x
}
`,
`
package main

check :: proc(x: int, flag: bool) -> int {
	a := x & 7
	b := 2
	if flag do b = 4
	r := 0
	if a + b < 12 do r += 1
	if a - b >= -4 do r += 2
	if a * b <= 28 do r += 4
	if a / b <= 3 do r += 8
	if a % b < 4 do r += 16
	if (a & b) <= 7 do r += 32
	if (a | b) <= 7 do r += 64
	if (a ~ b) <= 7 do r += 128
	if (a &~ b) <= 7 do r += 256
	if (a << uint(b)) <= 112 do r += 512
	if (a >> uint(b)) <= 1 do r += 1024
	if a < b do return r + a + 3
	return r + b + 5
}

main :: proc() -> int {
	@(static) seed := -9
	return (check(seed, true) + check(0, false) +
		check(127, true) + check(-128, false)) % 251
}
`,
`
package main

check :: proc(x: u8, flag: bool) -> int {
	a := x | 128
	b: u8 = 2
	if flag do b = 4
	r := 0
	if a >= 128 do r += 1
	if a / b < 128 do r += 2
	if a % b < 4 do r += 4
	if (a >> 1) < 128 do r += 8
	if (a & 127) < 128 do r += 16
	if (a ~ 255) < 128 do r += 32
	if (a &~ 128) < 128 do r += 64
	if a > b do r += 128
	c := x & 7
	if flag do c = 255
	if c < 128 do r += 256
	return r + int(c / 2) + int(c % 3) + int(c >> 1)
}

main :: proc() -> int {
	@(static) seed: u8 = 255
	return (check(seed, true) + check(0, false) +
		check(127, false) + check(128, true)) % 251
}
`,
`
package main

check :: proc(a: $T, b: T) -> int {
	sum := a + b
	r := 0
	if sum == sum do r += 1
	if sum != sum do r += 2
	if sum < sum do r += 4
	if sum >= sum do r += 8
	return r
}

finite :: proc(flag: bool) -> int {
	a: f64 = 1
	if flag do a = 3
	if a == a do return 1
	return 0
}

run :: proc(zero: $T) -> int {
	inf := T(1) / zero
	nan := zero / zero
	return check(T(1), T(1)) + 3 * check(nan, T(1)) + 5 *
		check(inf, -inf) + 7 * check(inf, T(1))
}

main :: proc() -> int {
	@(static) zero: f64 = 0
	return (run(zero) + run(f32(zero)) + finite(zero == 0)) % 251
}
`,
`
package main

main :: proc() -> int {
	@(static) expected: i64 = -0x100000000
	x: i64 = -0x100000000
	return int(x == expected)
}
`,
`
package main

id :: proc(x: u32) -> u32 {
	return x
}

main :: proc() -> int {
	return int(id(0x80000001) & 255)
}
`,
`
package main

copy_forward :: proc(dst: [^]u8, src: [^]u8, n: int) {
	i := 0
	for {
		if i >= n do break
		dst[i] = src[i]
		i += 1
	}
}

main :: proc() -> int {
	a: [8]u8 = {1, 2, 3, 4, 5, 6, 7, 8}
	copy_forward(([^]u8)(&a[1]), ([^]u8)(&a[0]), 7)
	return int(a[7])
}
`,
`
package main

ctz :: proc(x: u64) -> int {
	return int(intrinsics.count_trailing_zeros(x))
}

main :: proc() -> int {
	return ctz(1099511627776)
}
`,
`
package main

ctz :: proc(x: u8) -> int {
	return int(intrinsics.count_trailing_zeros(x))
}

main :: proc() -> int {
	return ctz(0)
}
`,
`
package main

pc8 :: proc(a, b: u8) -> u8 {
	return intrinsics.count_ones(a + b)
}

pc16 :: proc(a, b: u16) -> u16 {
	return intrinsics.count_ones(a + b)
}

pc32 :: proc(x: u32) -> u32 {
	return intrinsics.count_ones(x)
}

pc64 :: proc(x: u64) -> u64 {
	return intrinsics.count_ones(x)
}

pci8 :: proc(x: i8) -> i8 {
	return intrinsics.count_ones(x)
}

pci16 :: proc(x: i16) -> i16 {
	return intrinsics.count_ones(x)
}

pci32 :: proc(x: i32) -> i32 {
	return intrinsics.count_ones(x)
}

pci64 :: proc(x: i64) -> i64 {
	return intrinsics.count_ones(x)
}

main :: proc() -> int {
	r := 0
	r = r * 65 + int(pc8(0xf0, 0x20))
	r = r * 65 + int(pc8(0xff, 0x00))
	r = r * 65 + int(pc8(0x00, 0x00))
	r = r * 65 + int(pc16(0xff00, 0x0200))
	r = r * 65 + int(pc16(0xffff, 0x0000))
	r = r * 65 + int(pc32(0x00000000))
	r = r * 65 + int(pc32(0xffffffff))
	r = r * 65 + int(pc32(0x80000001))
	r = r * 65 + int(pc64(0x0000000000000000))
	r = r * 65 + int(pc64(0xffffffffffffffff))
	r = r * 65 + int(pc64(0x8000000100000001))
	r = r * 65 + int(pci8(-0x01))
	r = r * 65 + int(pci8(-0x80))
	r = r * 65 + int(pci16(-0x01))
	r = r * 65 + int(pci16(-0x8000))
	r = r * 65 + int(pci32(-0x01))
	r = r * 65 + int(pci32(0x0f0f0f0f))
	r = r * 65 + int(pci64(-0x01))
	r = r * 65 + int(pci64(-0x7fffffffffffffff - 1))

	c8: u8 = 0xa5
	c64: u64 = 0xdeadbeefcafebabe
	ci16: i16 = -0x0100
	r = r * 65 + int(intrinsics.count_ones(c8))
	r = r * 65 + int(intrinsics.count_ones(c64))
	r = r * 65 + int(intrinsics.count_ones(ci16))
	return r
}
`,
`
package main

main :: proc() -> int {
	a: [16]u8 = {1, 0, 1, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0}
	v := transmute(#simd[16]u8)a
	return int(transmute(u16)intrinsics.simd_extract_lsbs(v))
}
`,
`
package main

main :: proc() -> int {
	a: [8]u16 = {65535, 0, 65535, 0, 65535, 0, 65535, 0}
	v := transmute(#simd[8]u16)a
	return int(transmute(u8)intrinsics.simd_extract_lsbs(v))
}
`,
`
package main

main :: proc() -> int {
	a: [16]u8 = {200, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0}
	v := transmute(#simd[16]u8)a
	return int(intrinsics.simd_reduce_add_bisect(v))
}
`,
`
package main

fill_sum :: proc(p: [^]u8, n: int) -> int {
	i := 0
	r := 0
	for {
		if i >= n do break
		p[i] = 7
		r += int(p[n - 1])
		i += 1
	}
	return r
}

main :: proc() -> int {
	a: [4]u8
	return fill_sum(([^]u8)(&a[0]), 4)
}
`,
`
package main

copy_tail :: #force_no_inline proc(dst: ^[1]u64, value: u64) {
	tmp: [2]u64 = {0, value}
	src := cast(^[1]u64)&tmp[1]
	dst^ = src^
}

main :: proc() -> int {
	dst: [2]u64 = {11, 23}
	copy_tail(cast(^[1]u64)&dst[0], 37)
	return int(dst[0] * 100 + dst[1])
}
`,
`
package main

copy_prefix :: #force_no_inline proc(dst: ^[1]u32, value: u64) {
	tmp := value
	src := cast(^[1]u32)&tmp
	dst^ = src^
}

main :: proc() -> int {
	dst: [2]u32 = {11, 23}
	copy_prefix(cast(^[1]u32)&dst[0], 0x0000_0047_0000_0025)
	return int(dst[0] * 100 + dst[1])
}
`,
`
package main

@(static) dst: [2]u64 = {11, 23}
@(static) other: u64

copy_or_read :: #force_no_inline proc(copy_it: bool, value: u64) -> u64 {
	tmp: [2]u64 = {value, 59}
	if copy_it {
		dst = tmp
		return 0
	}
	other = 17
	return dst[0]
}

main :: proc() -> int {
	dst = {11, 23}
	other = 0
	before := copy_or_read(false, 37)
	copy_or_read(true, 41)
	return int(before * 10_000 + other * 100 + dst[0])
}
`,
`
package main

read_after_store :: #force_no_inline proc(offset: uintptr, output, input: ^uintptr) -> u64 {
	local: u64
	output^ = uintptr(&local)
	ptr := (^u64)(offset + input^)
	ptr^ = 11
	local = 37
	return ptr^
}

main :: proc() -> int {
	cell: uintptr
	return int(read_after_store(0, &cell, &cell))
}
`,
`
package main

Stru :: struct {
	x: int,
	y: int,
}

Uni :: union {
	u8,
	int,
}

@(static) stru := Stru{1, 2}
@(static) arr := [3]int{4, 2, 5}
@(static) stru_arr := [2]Stru{{8, 7}, {9, 3}}
@(static) uni: Uni = int(1)

main :: proc() -> int {
	return stru.x + stru.y + arr[1] + arr[2] + stru_arr[0].x + stru_arr[1].y + uni.(int)
}
`,
`
package main

Pointers :: struct {
	single: ^int,
	multi:  [^]u8,
	raw:    rawptr,
}

@(static) pointers := Pointers{cast(^int)uintptr(0x1230), cast([^]u8)uintptr(0x4560), rawptr(uintptr(0x7890))}
@(static) zero: Pointers
@(static) single: ^int
@(static) multi: [^]u8
@(static) raw: rawptr

main :: proc() -> int {
	address := uintptr(pointers.single)
	converted := cast([^]u8)pointers.raw
	matches := pointers.single == cast(^int)uintptr(0x1230) &&
		pointers.multi != nil && uintptr(pointers.raw) == 0x7890
	return int(address) + int(uintptr(converted)) + int(matches) +
		int(single == nil) + int(nil == multi) + int(raw == nil) +
		int(zero.single == nil) + int(zero.multi == nil) + int(zero.raw == nil)
}
`,
`
package main

Views :: struct {
	before: int,
	items:  [2][]int,
	empty:  []int,
}

@(static) views := Views{0x11, {[]int{0x20, 0x30}, []int{0x40, 0x50, 0x60}}, nil}

main :: proc() -> int {
	copy := views
	copy.items[0][1] += 3
	views.items[1][2] += 5
	return views.before + views.items[0][1] + copy.items[1][2] +
		len(copy.items[0]) + len(copy.items[1]) + len(views.empty) +
		int(raw_data(views.empty) == nil)
}
`,
`
package main

Record :: struct {
	before: int,
	text:   string,
	after:  int,
}

@(static) texts := [3]string{"a\x62\x00cdef", "second", ""}
@(static) record := Record{0x11, "_first_"[1:6], 0x22}
@(static) substrings := [3]string{"a\x62\x00cdef"[1:5], ("abcdef"[1:5])[2:], "xyz"[3:]}
@(static) matches := "a\x62\x00cdef"[1:5] == "b\x00cd"

main :: proc() -> int {
	copy := record
	record.text = texts[1]
	data := raw_data(texts[0])
	return copy.before + copy.after + int(copy.text[0]) + int(record.text[1]) +
		int(data[3]) + int(texts[0][2]) + len(texts[0]) + len(texts[2]) +
		len(copy.text) + len(record.text) + int(substrings[0][3]) +
		int(substrings[1][0]) + len(substrings[2]) + int(matches)
}
`,
`
package main

Table :: struct {
	before:    int,
	callbacks: [3]proc(x: int) -> int,
	after:     int,
}

@(static) table := Table{0x11, {
	proc(x: int) -> int { return x + 3 },
	proc(x: int) -> int { return x * 2 },
	nil,
}, 0x22}
@(static) absent: proc(x: int) -> int

main :: proc() -> int {
	copy := table
	result := table.callbacks[0](4) + copy.callbacks[1](5)
	table.callbacks[0] = copy.callbacks[1]
	return result + table.callbacks[0](6) + copy.callbacks[0](7) +
		copy.before + copy.after + int(absent == nil) +
		int(nil == copy.callbacks[2]) + int(table.callbacks[0] != nil)
}
`,
`
package main

State :: struct {
	value: ^int,
	items: []int,
	text:  string,
}

step :: proc() -> int {
	@(static) state := State{nil, []int{2, 3}, "_abc_"[1:4]}
	state.items[0] += 1
	return state.items[0] + state.items[1] + int(state.text[1]) +
		int(state.value == nil)
}

main :: proc() -> int {
	first := step()
	return first + step()
}
`,
`
package main

pointer: ^int = cast(^int)uintptr(0x1230)
value := pointer^

main :: proc() -> int {
	return value
}
`,
`
package main

values := [2]int{1, 2}
value := values[2]

main :: proc() -> int {
	return value
}
`,
`
package main

values := [2]int{1, 2}
view := values[1:3]

main :: proc() -> int {
	return len(view)
}
`,
`
package main

value: int = 1
address := uintptr(&value)

main :: proc() -> int {
	return int(address)
}
`,
`
package main

// Odin rejects self-referential initializers, so its reference initializes at runtime.
// pointer: rawptr = rawptr(&pointer)
when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
	@(static) pointer: rawptr
} else {
	pointer: rawptr = rawptr(&pointer)
}

main :: proc() -> int {
	when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
		pointer = rawptr(&pointer)
	}

	if pointer != rawptr(&pointer) do return -1
	alias := cast(^rawptr)pointer
	if alias^ != pointer do return -2
	alias^ = nil
	return int(pointer == nil) + int(alias == &pointer)
}
`,
`
package main

Node :: struct {
	next:  ^Node,
	value: int,
	field: ^int,
	items: [3]int,
	view:  []int,
}

// Odin rejects self-referential initializers, so its reference initializes at runtime.
// root: Node = {&root, 0x12, &root.value, {0x20, 0x30, 0x40}, root.items[1:]}
when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
	@(static) root: Node
	@(static) initial: int
} else {
	root: Node = {&root, 0x12, &root.value, {0x20, 0x30, 0x40}, root.items[1:]}
	initial := root.next.value
}

main :: proc() -> int {
	when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
		root = Node{&root, 0x12, &root.value, {0x20, 0x30, 0x40}, root.items[1:]}
		initial = root.next.value
	}

	if root.next != &root || root.field != &root.value do return -1
	if len(root.view) != 2 || &root.view[0] != &root.items[1] do return -2
	if initial != 0x12 do return -3
	root.next.value += 3
	root.field^ += 5
	root.view[1] += 7
	return initial + root.value + root.next.next.value + root.field^ +
		root.items[2] + root.view[1] + len(root.view)
}
`,
`
package main

Node :: struct {
	value: int,
	next:  ^Node,
}

// Odin rejects cyclic initializers, so its reference initializes at runtime.
// left: Node = {0x12, &right}; right := Node{0x23, &left}
when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
	@(static) left: Node
	@(static) right: Node
	@(static) links: [2]^Node
	@(static) initial: int
} else {
	left: Node = {0x12, &right}
	right := Node{0x23, &left}
	links := [2]^Node{&left, &right}
	initial := left.next.next.value + right.next.next.value
}

main :: proc() -> int {
	when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
		left = Node{0x12, &right}
		right = Node{0x23, &left}
		links = {&left, &right}
		initial = left.next.next.value + right.next.next.value
	}

	if left.next != &right || right.next != &left do return -1
	if left.next.next != &left || right.next.next != &right do return -2
	if links[0] != &left || links[1] != &right do return -3
	if initial != 0x35 do return -4
	links[0].next.value += 3
	links[1].next.value += 5
	return initial + left.value + right.value +
		links[0].next.value + links[1].next.value
}
`,
`
package main

Node :: struct {
	next:  ^Node,
	value: int,
}

main :: proc() -> int {
	c := Node{nil, 0x3}
	b := Node{&c, 0x20}
	a := Node{&b, 0x100}
	sum := 0
	for p := &a; p != nil; p = p.next {
		sum += p.value
	}
	return sum + size_of(Node)
}
`,
`
package main

Outer :: struct {
	inner: ^Inner,
	x:     int,
}

Inner :: struct {
	outer: Outer,
	y:     int,
}

Left :: struct {
	right: ^Right,
	v:     int,
}

Right :: struct {
	left: ^Left,
	v:    int,
}

main :: proc() -> int {
	i: Inner
	i.outer = Outer{&i, 0x5}
	i.y = 0x7
	l := Left{nil, 0x10}
	r := Right{&l, 0x20}
	l.right = &r
	return i.outer.inner.outer.x + i.y + l.right.left.v + r.left.right.v +
		size_of(Inner) + size_of(Left)
}
`,
`
package main

Tree :: struct {
	child: ^Branch,
	value: int,
}

Branch :: union {
	Tree,
	int,
}

walk :: proc(b: ^Branch) -> int {
	switch v in b^ {
	case Tree:
		if v.child == nil do return v.value
		return v.value + walk(v.child)
	case int:
		return v
	}
	return 0
}

main :: proc() -> int {
	leaf: Branch = 0x30
	mid: Branch = Tree{&leaf, 0x4}
	root: Branch = Tree{&mid, 0x200}
	return walk(&root) + size_of(Branch)
}
`,
`
package main

main :: proc() -> int {
	a: struct {
		x: int,
	}
	b: struct {
		x: int,
	}
	a = b
	c: enum {
		A,
	}
	d: enum {
		A,
	}
	c = d
	return a.x
}
`,
`
package main

Foo :: struct {
	a: u8,
}

first :: proc() -> int {
	Foo :: struct {
		x: int,
	}
	f := Foo{0x10}
	return f.x + size_of(Foo)
}

second :: proc() -> int {
	Foo :: struct {
		x, y: int,
		z:    u8,
	}
	f := Foo{1, 2, 3}
	return f.x + f.y + int(f.z) + size_of(Foo)
}

main :: proc() -> int {
	f := Foo{0x4}
	return first() + second() + int(f.a) + size_of(Foo)
}
`,
`
package main

boxed :: proc(v: $T) -> int {
	Box :: struct {
		value: T,
		tag:   u8,
	}
	b := Box{v, 0x2}
	return int(b.value) + int(b.tag) + size_of(Box)
}

main :: proc() -> int {
	return boxed(int(0x10)) + boxed(u8(0x20)) + boxed(int(0x40))
}
`,
`
package main

main :: proc() -> int {
	Foo :: struct {
		x: int,
	}
	helper :: proc() -> int {
		Foo :: struct {
			x, y: int,
		}
		inner :: proc() -> int {
			Foo :: struct {
				z: u8,
			}
			f := Foo{0x7}
			return int(f.z) + size_of(Foo)
		}
		f := Foo{1, 2}
		return f.x + f.y + inner() + size_of(Foo)
	}
	f := Foo{0x30}
	return f.x + helper() + size_of(Foo)
}
`,
`
package main

Vec :: struct($T: typeid) {
	data: [4]T,
	len:  int,
}

Foo :: struct {
	x: int,
}

Node :: struct {
	next: ^Node,
}

Shape :: union {
	Foo,
	Node,
}

Kind :: enum u8 {
	A,
	B,
}

boxed :: proc(v: $T) -> int {
	Box :: struct {
		value: T,
	}
	b: Box
	s: string = b
	return 0
}

local :: proc() -> int {
	Foo :: struct {
		x: int,
	}
	f: Foo
	g: Outer_Foo = f
	return 0
}

Outer_Foo :: Foo

main :: proc() -> int {
	helper :: proc() -> int {
		Inner :: struct {
			a: int,
		}
		i: Inner
		s: string = i
		return 0
	}
	v: Vec(int)
	w: Vec(Foo)
	w = v
	s: string = v
	n: Node
	t: string = n.next
	sh: Shape
	u: string = sh
	k: string = Kind.A
	x: Vec(int) = w
	literal := proc() -> int {
		Lit :: struct {
			a: int,
		}
		l: Lit
		s: string = l
		return 0
	}
	return boxed(int(1)) + boxed(f32(1)) + local() + helper() + literal()
}
`,
`
package main

Vec :: struct($T: typeid) {
	data: [4]T,
	len:  int,
}

push :: proc(v: ^Vec($T), x: T) {
	v.data[v.len] = x
	v.len += 1
}

sum :: proc(v: Vec(int)) -> int {
	return v.data[0] + v.data[1] + v.data[2] + v.data[3] + v.len
}

// the polymorphic T of the caller must not leak into the fields of Vec(u8)
fill :: proc(x: $T) -> int {
	v: Vec(u8)
	push(&v, u8(x))
	Pair :: struct($U: typeid) {
		a: T,
		b: U,
	}
	p := Pair(u8){x, 0x1}
	return size_of(Vec(u8)) * 0x100 + size_of(Pair(u8)) + int(p.b) + int(v.data[0])
}

main :: proc() -> int {
	a: Vec(int)
	push(&a, 0x10)
	push(&a, 0x20)
	b: Vec(int) = a
	push(&b, 0x3)
	c: Vec(u8)
	push(&c, 0x4)
	return sum(a) + sum(b) + int(c.data[0]) + size_of(Vec(int)) +
		size_of(Vec(u8)) + align_of(Vec(u8)) + fill(int(0x2)) + fill(u8(0x3))
}
`,
`
package main

Color :: enum u8 {
	Red,
	Green = 0x4,
	Blue,
}

Pixel :: struct {
	color: Color,
	alpha: u8,
}

Value :: union {
	Color,
	int,
}

pick :: proc(c: Color) -> int {
	switch c {
	case .Red:
		return 0x1
	case .Green:
		return 0x10
	case .Blue:
		return 0x100
	}
	return 0
}

main :: proc() -> int {
	c: Color = .Green
	p := Pixel{.Blue, 0x7}
	total := pick(c) + pick(p.color) + pick(.Red)
	if c == .Green do total += 0x1000
	if p.color != c do total += 0x2000
	if Color.Red < Color.Blue do total += 0x4000
	total += int(Color.Blue) + int(p.alpha)
	back := Color(0)
	if back == .Red do total += 0x8000
	v: Value = Color.Green
	switch x in v {
	case Color:
		total += int(x) * 0x10000
	case int:
		total += x
	}
	return total + size_of(Pixel)
}
`,
`
package main

Circle :: struct {
	r: int,
}

Rect :: struct {
	w, h: int,
}

Shape :: union {
	Circle,
	Rect,
}

area :: proc(s: Shape) -> int {
	switch v in s {
	case Circle:
		return 3 * v.r * v.r
	case Rect:
		return v.w * v.h
	}
	return 0
}

main :: proc() -> int {
	a: Shape = Circle{2}
	b: Shape = Rect{3, 4}
	none: Shape
	total := area(a) + area(b) + area(none)
	c := a.(Circle)
	total += c.r * 0x10
	return total + size_of(Shape)
}
`,
`
package main

Small :: struct {
	a: i32,
	b: i32,
}

Pair :: struct {
	x: int,
	y: f64,
}

Big :: struct {
	a, b, c: int,
}

swap :: proc(s: Small) -> Small {
	return Small{s.b, s.a}
}

scale :: proc(p: Pair, k: int) -> Pair {
	return Pair{p.x * k, p.y * f64(k)}
}

grow :: proc(b: Big) -> Big {
	return Big{b.a + 1, b.b + 2, b.c + 3}
}

main :: proc() -> int {
	s := swap(Small{0x3, 0x5})
	p := scale(Pair{0x2, 1.5}, 4)
	b := grow(Big{0x10, 0x20, 0x30})
	return int(s.a) * 0x10 + int(s.b) + p.x + int(p.y) + b.a + b.b + b.c
}
`,
`
package main

Mode :: enum {
	Off,
	On = 0x3,
}

Point :: struct {
	x, y: int,
	mode: Mode,
}

Slot :: union {
	Point,
	int,
}

when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
	@(static) origin: Point
	@(static) mode: Mode
	@(static) slot: Slot
	@(static) other: Slot
} else {
	origin := Point{0x10, 0x20, .On}
	mode: Mode = .On
	slot: Slot = Point{0x1, 0x2, .Off}
	other: Slot = int(0x40)
}

main :: proc() -> int {
	when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
		origin = Point{0x10, 0x20, .On}
		mode = .On
		slot = Point{0x1, 0x2, .Off}
		other = int(0x40)
	}

	total := origin.x + origin.y + int(origin.mode) + int(mode)
	p := slot.(Point)
	total += p.x + p.y + other.(int)
	origin.x += 1
	mode = .Off
	return total + origin.x + int(mode)
}
`,
`
package main

My_Int :: distinct int
My_F :: distinct f32
My_B :: distinct bool
My_S :: distinct string
II :: distinct My_Int

N :: 5
STR :: "abc"

add :: proc(a, b: My_Int) -> My_Int {
	return a + b
}

main :: proc() -> int {
	x: My_Int = 3
	y: My_Int = N
	z := x + y
	z += 2
	z = z * 2 - 1
	w := -z
	k := ~x
	sh := x << 2
	f: My_F = 1.5
	f2 := f * 2
	b: My_B = true
	nb: My_B = !b
	c := x < y
	bb := b && nb
	mixed := c && b
	s: My_S = "hello"
	s2: My_S = STR
	r := 0
	if b do r += 1
	if bb do r += 0x100
	if c do r += 2
	if mixed do r += 0x10
	ii := II(x)
	back := int(ii)
	r += len(s) + len(s2) + int(s[1]) + len(s[1:])
	r += int(add(x, 4))
	r += int(f2)
	r += back
	r += int(w) + int(k) + int(sh)
	for i: My_Int = 0; i < 3; i += 1 {
		r += int(i)
	}
	return r
}
`,
`
package main

Vec :: struct {
	x, y: int,
}
D_Vec :: distinct Vec
DD_Vec :: distinct D_Vec
Arr :: distinct [4]int
Sl :: distinct []int
Ptr :: distinct ^int
MP :: distinct [^]int
Kind :: enum {
	A,
	B = 4,
	C,
}
D_Kind :: distinct Kind
Shape :: union {
	int,
	Vec,
}
D_Shape :: distinct Shape
F4 :: #simd[4]i32
Big :: distinct [5]int

Node :: distinct struct {
	next:  ^Node,
	value: int,
}

My_Int :: distinct int
Var :: union {
	int,
	My_Int,
}

sum_big :: proc(b: Big) -> Big {
	r := b
	for &v in r do v *= 2
	return r
}

mk :: proc(x: int) -> DD_Vec {
	return DD_Vec{x, x + 1}
}

which :: proc(v: Var) -> int {
	switch t in v {
	case int:
		return t
	case My_Int:
		return int(t) * 0x10
	}
	return -1
}

main :: proc() -> int {
	r := 0
	v := D_Vec{1, 2}
	r += v.x + v.y
	dv := mk(3)
	r += dv.x * dv.y
	p := Vec(dv)
	r += p.x
	q := DD_Vec(p)
	r += q.y
	a := Arr{1, 2, 3, 4}
	for e in a do r += e
	r += a[2] + len(a)
	plain := cast([4]int)a
	r += plain[3]
	s := Sl(a[:])
	r += len(s) + s[1]
	s2 := s[1:]
	r += s2[0]
	x := 7
	ptr := Ptr(&x)
	ptr^ += 1
	r += x
	if ptr != nil do r += 1
	mp := MP(&x)
	r += mp[0]
	k: D_Kind = .B
	if k == .B do r += 0x20
	r += int(k)
	r += int(D_Kind.C)
	sh: D_Shape = Vec{5, 6}
	switch t in sh {
	case int:
		r += t
	case Vec:
		r += t.y
	}
	f := transmute(F4)[4]i32{1, 2, 3, 4}
	g := f + f
	arr := transmute([4]i32)g
	r += int(arr[3])
	big := sum_big(Big{1, 2, 3, 4, 5})
	r += big[4]
	n2 := Node{nil, 0x40}
	n1 := Node{&n2, 0x1}
	r += n1.next.value
	r += which(int(3)) + which(My_Int(2))
	return r
}
`,
`
package main

My_Int :: distinct int
My_F :: distinct f64
Vec :: struct($T: typeid) {
	x, y: T,
}
D_Vec :: distinct Vec(int)
Left :: distinct struct {
	right: ^Right,
	v:     int,
}
Right :: distinct struct {
	left: ^Left,
	v:    int,
}
Pair :: distinct [2]My_Int

LIMIT :: My_Int(0x10)
DOUBLE :: LIMIT * 2 + 1
HALF :: My_F(2.5)
UNTYPED :: 7
#assert(DOUBLE == 0x21)
#assert(HALF * 2 == 5.0)

when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
	@(static) counter: My_Int
	@(static) table: Pair
	@(static) origin: D_Vec
} else {
	counter: My_Int = 3
	table := Pair{4, 5}
	origin := D_Vec{1, 2}
}

pick :: proc(a, b: $T) -> T {
	return a < b ? b : a
}

swap :: proc(p: Pair) -> Pair {
	return Pair{p[1], p[0]}
}

grow :: proc(v: D_Vec, by: My_Int) -> D_Vec {
	return D_Vec{v.x + int(by), v.y * 2}
}

main :: proc() -> int {
	when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
		counter = 3
		table = Pair{4, 5}
		origin = D_Vec{1, 2}
	}

	r := 0
	counter += LIMIT
	r += int(counter)
	arr: [DOUBLE]u8
	r += len(arr)
	u: My_Int = UNTYPED
	r += int(u + UNTYPED)
	f: My_F = UNTYPED
	r += int(f + HALF)
	r += int(pick(My_Int(3), 9))
	s := swap(table)
	r += int(s[0]) * 2 + int(s[1])
	g := grow(origin, 4)
	r += g.x + g.y
	plain := Vec(int)(g)
	r += plain.y
	l := Left{nil, 1}
	rr := Right{&l, 2}
	l.right = &rr
	r += l.right.left.right.v
	return r
}
`,
`
package main

Bits :: distinct u32
Real :: distinct f32
Flag :: distinct bool
Name :: distinct string
P :: struct {
	x, y: int,
}
Q :: struct {
	x, y: int,
}
D_P :: distinct P
Mat :: distinct [2][2]int
Shape :: union {
	P,
	D_P,
}

GREETING :: Name("hey")
ORIGIN :: D_P{3, 4}
when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
	@(static) greeting: Name
	@(static) global_flag: Flag
} else {
	greeting := GREETING
	global_flag: Flag = true
}

classify :: proc(s: Shape) -> int {
	switch v in s {
	case P:
		return v.x
	case D_P:
		return v.y * 0x10
	}
	return 0
}

main :: proc() -> int {
	when #config(TEST_NATIVE_GLOBAL_REFERENCE, true) {
		greeting = GREETING
		global_flag = true
	}

	r := 0
	f := Real(1.0)
	bits := transmute(Bits)f
	if bits == 0x3f80_0000 do r += 1
	back := transmute(Real)bits
	if back == 1.0 do r += 2
	raw := transmute(u32)back
	if Bits(raw) == bits do r += 4
	q := Q(P{5, 6})
	r += q.x
	dp := D_P(q)
	r += dp.y
	m := Mat{{1, 2}, {3, 4}}
	plain := cast([2][2]int)m
	r += plain[1][0] + m[1][1]
	fl := Flag(r > 3)
	for i := 0; fl; i += 1 {
		r += 1
		fl = Flag(i < 2)
	}
	r += 1 if global_flag else 0
	n: Name = "hey"
	#assert(GREETING == "hey" && GREETING != Name("nope"))
	r += len(greeting) * 0x10
	r += len(n[1:])
	r += classify(P{2, 0}) + classify(D_P{0, 3})
	c := ORIGIN
	r += c.x * c.y
	x: Bits = 0xf0
	x |= 0x0f
	x >>= 4
	r += int(x)
	return r
}
`,
`
package main

main :: proc() -> int {
	f := f64(-2.0)
	bits := transmute(i64)f
	g := transmute(f64)(bits + 0)
	u := u32(0x4040_0000)
	h := transmute(f32)u
	r := 0
	if bits == transmute(i64)u64(0xc000_0000_0000_0000) do r += 1
	if g == -2.0 do r += 2
	if h == 3.0 do r += 4
	return r
}
`,
`
package main

Var :: union {
	int,
	u8,
}

which :: proc(v: Var) -> int {
	switch t in v {
	case int:
		return t
	case u8:
		return int(t) * 0x10
	}
	return 0x50
}

main :: proc() -> int {
	x := int(3)
	y := u8(2)
	v: Var = x
	return which(x) + which(y) + which(int(1)) + which(v)
}
`,
`
package main

get :: proc(v: $T, x: struct {
		a: int,
	}, e: enum {
		A,
		B,
	}) -> int {
	return int(v) + x.a * (int(e) + 1)
}

main :: proc() -> int {
	r := get(1, {2}, .A)
	r += get(4, {5}, .B)
	r += get(u8(7), {8}, .B)
	r += get(u8(9), {1}, .A)
	return r
}
`,
`
package main

get :: proc(v: $T, x: struct {
		a: int,
	}) -> int {
	return x.a
}

main :: proc() -> int {
	r := get(1, {2})
	r += get(3, "same instance")
	r += get(u8(4), {5})
	r += get(u8(6), "other instance")
	return r
}
`,
`
package main

My_Int :: distinct int
Other :: distinct int
My_Str :: distinct string
Flag :: distinct bool
P :: struct {
	x, y: int,
}
Q :: struct {
	y, x: int,
}
D_P :: distinct P
TYPED :: int(5)
TYPED_S : string : "x"

main :: proc() -> int {
	a: My_Int = 1
	b: int = 2
	a = b
	b = a
	c := a + b
	o: Other = 3
	o = a
	t: My_Int = TYPED
	s: My_Str = TYPED_S
	f: Flag = true
	plain := false
	g: bool = f && plain
	p := P{1, 2}
	q := Q(p)
	dp: D_P = p
	ds := cast([]P)[]D_P{}
	return int(a) + c
}
`,
`
package main

A :: distinct A
B :: distinct C
C :: distinct B
D :: distinct ^D
E :: distinct [size_of(E)]int
F :: distinct struct {
	f: F,
}
P :: distinct proc(x: int)
V :: struct($T: typeid) {
	x: T,
}
D_V :: distinct V
SIMD :: distinct #simd[4]i32
INLINE :: [2]distinct int

main :: proc() -> int {
	L :: distinct L
	x: distinct int
	return 0
}
`,
`
package main

U :: struct #raw_union {
	a: u8,
	b: u64,
	c: [3]u32,
}
Small :: struct #raw_union {
	a: u8,
	b: [3]u8,
}
A2 :: struct #align(2) {
	x: u64,
	y: u8,
}
A32 :: struct #align(32) {
	x: u64,
	y: u8,
}
UA :: struct #raw_union #align(16) {
	a: u8,
	b: [3]u8,
}
P :: struct #packed {
	a: u8,
	b: u64,
	c: u16,
}
PU :: struct #raw_union #packed {
	a: u8,
	b: u64,
}
E :: struct #align(8) {}
G :: struct($T: typeid) #align(2 * align_of(T)) {
	a: T,
}
Holder :: struct {
	tag: u8,
	u:   U,
}

#assert(size_of(U) == 16 && align_of(U) == 8)
#assert(size_of(Small) == 3 && align_of(Small) == 1)
#assert(size_of(A2) == 10 && align_of(A2) == 2)
#assert(size_of(A32) == 32 && align_of(A32) == 32)
#assert(size_of(UA) == 16 && align_of(UA) == 16)
#assert(size_of(P) == 11 && align_of(P) == 1)
#assert(size_of(PU) == 8 && align_of(PU) == 1)
#assert(size_of(E) == 0 && align_of(E) == 8)
#assert(size_of(G(u32)) == 8 && align_of(G(u32)) == 8)
#assert(size_of(G(u16)) == 4 && align_of(G(u16)) == 4)
#assert(size_of(Holder) == 24)
#assert(size_of([3]U) == 48)

main :: proc() -> int {
	p := P{1, 0x0102_0304_0506_0708, 0x0a0b}
	p.b += 1
	r := int(p.a) + int(p.b & 0xff) + int(p.c)
	g: G(u16)
	g.a = 7
	return r + int(g.a) + size_of(A2) + align_of(A32)
}
`,
`
package main

F_Bits :: struct #raw_union {
	f: f32,
	u: u32,
}
D_Bits :: struct #raw_union {
	f: f64,
	u: u64,
	h: [2]u32,
}

to_bits :: proc(f: f32) -> u32 {
	b: F_Bits
	b.f = f
	return b.u
}

from_bits :: proc(u: u32) -> f32 {
	b := F_Bits{u = u}
	return b.f
}

main :: proc() -> int {
	r := 0
	if to_bits(1.0) == 0x3f80_0000 do r += 1
	if to_bits(-2.0) == 0xc000_0000 do r += 2
	if from_bits(0x4040_0000) == 3.0 do r += 4
	r += size_of(F_Bits)

	d: D_Bits
	d.f = 1.0
	if d.u == 0x3ff0_0000_0000_0000 do r += 8
	if d.h[1] == 0x3ff0_0000 && d.h[0] == 0 do r += 0x10
	d.h[0] = 1
	if d.u == 0x3ff0_0000_0000_0001 do r += 0x20
	d.u = 0xc000_0000_0000_0000
	if d.f == -2.0 do r += 0x40
	return r
}
`,
`
package main

U :: struct #raw_union {
	i: i32,
	b: [4]u8,
}
Holder :: struct {
	tag: u8,
	u:   U,
	us:  [2]U,
}

main :: proc() -> int {
	h: Holder
	h.tag = 3
	h.u.i = 0x0403_0201
	h.us[0].b[0] = 0xff
	h.us[1].i = -1
	r := int(h.tag) + int(h.u.b[0]) + int(h.u.b[3]) + int(h.us[0].i) + int(h.us[1].b[2])

	arr: [3]U
	for &e, i in arr do e.i = i32(i) * 0x100
	for e in arr do r += int(e.b[1])
	return r
}
`,
`
package main

D :: struct #raw_union {
	f: f64,
	i: u64,
}

swap_d :: proc(d: D) -> D {
	return D{i = d.i ~ 0x8000_0000_0000_0000}
}

Halves :: struct #raw_union {
	wide:   u64,
	halves: [2]u32,
}
// the bigger field is not the last one
Mix :: struct #raw_union {
	big:   [3]u32,
	small: u16,
}
Wide :: struct #raw_union {
	a: [3]u64,
	b: u8,
}
Aligned :: struct #align(32) {
	x: int,
	y: f32,
}
Padded :: struct #align(16) {
	x: u32,
}
Wrap :: struct {
	u: Halves,
	n: int,
}

flip :: proc(h: Halves) -> Halves {
	return Halves{halves = {h.halves[1], h.halves[0]}}
}

mix :: proc(m: Mix) -> Mix {
	r := m
	r.big[2] += u32(r.small)
	return r
}

wide :: proc(w: Wide) -> Wide {
	r := w
	r.a[2] = u64(r.b) + r.a[1]
	return r
}

aligned :: proc(a: Aligned, k: int) -> Aligned {
	return Aligned{a.x * k, a.y + 1}
}

padded :: proc(p: Padded, q: Padded) -> Padded {
	return Padded{p.x * 0x10 + q.x}
}

wrap :: proc(w: Wrap) -> Wrap {
	return Wrap{Halves{wide = w.u.wide << 4}, w.n + 1}
}

main :: proc() -> int {
	r := 0
	h := flip(Halves{wide = 0x0000_0002_0000_0001})
	if h.wide == 0x0000_0001_0000_0002 do r += 1
	m := mix(Mix{big = {0x1_0005, 2, 3}})
	if m.big[2] == 8 && m.small == 5 do r += 2
	w := wide(Wide{a = {5, 6, 7}})
	if w.a[2] == 11 do r += 4
	a := aligned(Aligned{3, 0.5}, 4)
	if a.x == 12 && a.y == 1.5 do r += 8
	wr := wrap(Wrap{Halves{wide = 0x10}, 9})
	if wr.u.halves[0] == 0x100 && wr.n == 10 do r += 0x10
	p := padded(Padded{3}, Padded{4})
	if p.x == 0x34 do r += 0x20
	if swap_d(D{f = 2.0}).f == -2.0 do r += 0x40
	return r
}
`,
`
package main

U :: struct #raw_union {
	a: u8,
	b: u32,
}
Pair :: struct {
	x: U,
	y: U,
}

make_u :: proc(x: u32) -> U {
	return {b = x}
}

main :: proc() -> int {
	z := U{}
	u := U{a = 0xff}
	p := Pair{x = {b = 0x10}, y = U{a = 2}}
	g := make_u(0x0102_0304)
	return int(z.b) + int(u.b) + int(p.x.a) + int(p.y.b) + int(g.a)
}
`,
`
package main

H :: struct #align(3) {
	a: u8,
}
I :: struct #align(0) {
	a: u8,
}
J :: struct #align(true) {
	a: u8,
}
K :: struct #packed #align(4) {
	a: u8,
}
U :: struct #raw_union {
	a: u8,
	b: u64,
}

main :: proc() -> int {
	c := U{a = 1, b = 2}
	d := U{1}
	_ = c
	_ = d
	return 0
}
`,
`
package main

main :: proc() -> int {
	b: u32
	(^f32)(&b)^ = 1.0
	return int(b)
}
`,
`
package main

main :: proc() -> int {
	f: f32
	(^u32)(&f)^ = 0x4040_0000
	return f == 3.0 ? 1 : 0
}
`,
`
package main

bits :: proc(f: f64) -> u64 {
	b: u64
	(^f64)(&b)^ = f
	return b
}

main :: proc() -> int {
	return int(bits(2.0) >> 52)
}
`,
`
package main

from_bits :: proc(u: u64) -> f64 {
	f: f64
	(^u64)(&f)^ = u
	return f
}

main :: proc() -> int {
	return from_bits(0xc000_0000_0000_0000) == -2.0 ? 1 : 0
}
`,
`
package main

D :: struct {
	f: f64,
}

twice :: proc(d: D) -> D {
	return D{d.f * 2}
}

main :: proc() -> int {
	return twice(D{2.0}).f == 4.0 ? 1 : 0
}
`,
`
package main

Pair :: struct {
	big: [2]f32,
}

sum :: proc(p: Pair) -> Pair {
	r := p
	r.big[1] += r.big[0]
	return r
}

main :: proc() -> int {
	return sum(Pair{{1, 2}}).big[1] == 3 ? 1 : 0
}
`,
`
package main

Bits :: struct #raw_union {
	f: f32,
	u: u32,
}

main :: proc() -> int {
	b: Bits
	b.f = -2.0
	return int(b.u >> 16)
}
`,
`
package main

main :: proc() -> int {
	r := 0
	d: u64
	(^f64)(&d)^ = 1.0
	if d == 0x3ff0_0000_0000_0000 do r += 1
	if (^[2]u32)(&d)[1] == 0x3ff0_0000 && (^[2]u32)(&d)[0] == 0 do r += 2
	(^[2]u32)(&d)[0] = 1
	if d == 0x3ff0_0000_0000_0001 do r += 4
	return r
}
`,
`
package main

main :: proc() -> int {
	h: i32
	h = 0x0403_0201
	arr: [3]i32
	for &e, i in arr do e = i32(i) * 0x100
	r := int((^[4]u8)(&h)[3])
	for &e in arr do r += int((^[4]u8)(&e)[1])
	return r
}
`,
`
package main

V :: union {
	int,
	bool,
}

bump :: proc(p: ^int) {
	p^ += 0x100
}

pick :: proc(k: int) -> int {
	switch k {
	case 1:
		x := 0x10
		p := &x
		p^ += 0x1
		return x
	case 2:
		y := 0x20
		bump(&y)
		return y
	}
	return 0
}

main :: proc() -> int {
	r := pick(1) + pick(2)
	v: V = 3
	switch t in v {
	case int:
		z := t
		p := &z
		p^ += 0x1000
		bump(&z)
		r += z
	case bool:
		w := 0x5
		bump(&w)
		r += w
	}
	return r & 0xffff
}
`,
`
package main

Color :: enum {
	Red,
	Green = 3,
	Blue,
	Black = 7,
}

Colors :: bit_set[Color]

combine :: proc(a, b: Colors) -> int {
	r := 0
	r = r * 0x100 + int(transmute(u8)(a + b))
	r = r * 0x100 + int(transmute(u8)(a - b))
	r = r * 0x100 + int(transmute(u8)(a & b))
	r = r * 0x100 + int(transmute(u8)(a | b))
	r = r * 0x100 + int(transmute(u8)(a ~ b))
	r = r * 0x100 + int(transmute(u8)(a &~ b))
	return r
}

compare :: proc(a, b: Colors) -> int {
	r := 0
	if a == b do r |= 0x01
	if a != b do r |= 0x02
	if a <= b do r |= 0x04
	if a < b do r |= 0x08
	if a >= b do r |= 0x10
	if a > b do r |= 0x20
	return r
}

membership :: proc(s: Colors, c: Color) -> int {
	r := 0
	if c in s do r |= 0x1
	if c not_in s do r |= 0x2
	return r
}

invert :: proc(s: Colors) -> Colors {
	return ~s
}

main :: proc() -> int {
	#assert(size_of(Colors) == 1)
	#assert(Colors{.Red, .Blue} + Colors{.Green} == Colors{.Red, .Green, .Blue})
	#assert(Colors{.Red, .Blue} - Colors{.Blue, .Black} == Colors{.Red})
	#assert(Colors{.Red, .Blue} & Colors{.Blue, .Black} == Colors{.Blue})
	#assert(Colors{.Red, .Blue} | Colors{.Black} == Colors{.Red, .Blue, .Black})
	#assert(Colors{.Red, .Blue} ~ Colors{.Blue, .Black} == Colors{.Red, .Black})
	#assert(Colors{.Red, .Blue} &~ Colors{.Red} == Colors{.Blue})
	#assert(Colors{.Red} != Colors{.Blue})
	#assert(Colors{.Red} <= Colors{.Red, .Blue} && Colors{.Red} < Colors{.Red, .Blue})
	#assert(Colors{.Red} <= Colors{.Red} && !(Colors{.Red} < Colors{.Red}))
	#assert(Colors{.Red, .Blue} >= Colors{.Blue} && Colors{.Red, .Blue} > Colors{.Blue})
	#assert(!(Colors{.Red} >= Colors{.Blue}))
	#assert(.Green in Colors{.Green} && .Red not_in Colors{.Green})
	#assert(~Colors{.Red, .Green} == Colors{.Blue, .Black})

	r := card(Colors{.Red, .Blue, .Black}) * 0x10 + card(Colors{})
	r = r * 0x1000000 + combine({.Red, .Blue}, {.Blue, .Black})
	r ~= combine({}, {.Green})
	r = r * 0x40 + compare({.Red}, {.Red, .Blue})
	r = r * 0x40 + compare({.Red, .Blue}, {.Red})
	r = r * 0x40 + compare({.Blue}, {.Blue})
	r = r * 0x40 + compare({.Green}, {.Blue})
	r = r * 0x4 + membership({.Green, .Black}, .Black)
	r = r * 0x4 + membership({.Green, .Black}, .Red)
	r = r * 0x4 + membership({}, .Green)

	s := Colors{.Red}
	s += {.Blue}
	s |= {.Black}
	s -= {.Red}
	s ~= {.Green}
	s &= Colors{.Green, .Blue}
	s &~= {.Green}
	r = r * 0x100 + int(transmute(u8)s)
	r = r * 0x100 + int(transmute(u8)invert(s))
	r = r * 0x100 + int(transmute(u8)invert({}))
	r = r * 0x10 + card(s) + card(invert(s)) * 0x4
	return r
}
`,
`
package main

Digits :: bit_set[3 ..< 10]
Around :: bit_set[-2 ..= 5]
Late :: bit_set[60 ..< 70]
Nine :: bit_set[0 ..= 8]
Huge :: bit_set[0 ..< 64]

digits :: proc(a, b: int) -> Digits {
	return Digits{3, a, b}
}

around :: proc(a: int) -> Around {
	return {a, -2, a + 1}
}

late :: proc(a: int) -> Late {
	return {a, 69}
}

huge :: proc(a, b: int) -> Huge {
	return {a, b}
}

tests :: proc(s: Digits, e: int) -> int {
	r := 0
	if e in s do r |= 0x1
	if e not_in s do r |= 0x2
	if s <= (Digits{3, 5, 9}) do r |= 0x4
	if s > (Digits{3}) do r |= 0x8
	return r
}

main :: proc() -> int {
	#assert(size_of(Digits) == 1)
	#assert(size_of(Around) == 1)
	#assert(size_of(Late) == 2)
	#assert(size_of(Nine) == 2)
	#assert(size_of(Huge) == 8)
	#assert(~Digits{3, 5} == Digits{4, 6, 7, 8, 9})
	#assert(4 in Digits{4} && 9 not_in Digits{4})
	#assert(Around{-2, 5} - Around{5} == Around{-2})

	r := card(~Digits{}) * 0x100 + card(~Huge{})
	r = r * 0x100 + int(transmute(u8)digits(5, 9))
	r = r * 0x100 + int(transmute(u8)around(0))
	r = r * 0x100 + int(transmute(u8)around(4))
	r = r * 0x10000 + int(transmute(u16)late(61))
	r ~= int(transmute(u64)huge(63, 0) >> 0x30)
	r ~= int(transmute(u64)huge(0x20, 7))
	r = r * 0x10 + tests(digits(5, 9), 5)
	r = r * 0x10 + tests(digits(4, 9), 6)
	r = r * 0x10 + tests(Digits{3}, 3)
	r = r * 0x100 + int(transmute(u8)~digits(4, 4))
	r = r * 0x100 + int(transmute(u16)~Nine{8})
	r = r * 0x10 + card(digits(6, 7)) + card(huge(1, 1))
	return r
}
`,
`
package main

Color :: enum u8 {
	Red = 2,
	Green,
	Blue = 6,
	Black,
}

Colors :: bit_set[Color]
Digits :: bit_set[3 ..< 10]
Around :: bit_set[-2 ..= 5]
Huge :: bit_set[0 ..< 64]

colors :: proc(s: Colors) -> int {
	r := 0
	for c in s {
		r = r * 0x10 + int(c)
	}
	return r
}

digits :: proc(s: Digits) -> int {
	r := 0
	for d in s {
		if d == 7 do continue
		if d > 8 do break
		r = r * 0x10 + d
	}
	return r
}

around :: proc(s: Around) -> int {
	r := 0
	for e in s {
		r = r * 0x10 + e + 2
	}
	return r
}

huge :: proc(s: Huge) -> int {
	r := 0
	for e in s {
		r = r * 0x40 + e
	}
	return r
}

nested :: proc(a: Digits, b: Colors) -> int {
	r := 0
	for d in a {
		for c in b {
			r += d * int(c)
		}
	}
	return r
}

main :: proc() -> int {
	r := colors({.Red, .Blue, .Black})
	r = r * 0x1000 + colors({})
	r = r * 0x1000 + digits({3, 6, 7, 8, 9})
	r ~= around({-2, 0, 5}) << 0x10
	r ~= huge({0, 0x21, 63}) << 0x8
	r ~= nested({3, 4}, {.Green, .Black})
	return r
}
`,
`
package main

Color :: enum {
	Red,
	Green = 3,
	Blue,
	Black = 7,
}

Colors :: bit_set[Color]
Wide :: bit_set[Color; u16]
Narrow :: bit_set[0 ..< 4; u32]
PRIMARY :: Colors{.Red, .Green, .Blue}

Pixel :: struct {
	mask:  Colors,
	wide:  Wide,
	small: Narrow,
	tag:   u8,
}

@(static) g_colors := Colors{.Green, .Black}
@(static) g_wide: Wide

paint :: proc(p: ^Pixel, c: Color) {
	p.mask += {c}
	p.wide |= {c}
	p.small ~= {3}
}

pack :: proc(p: Pixel) -> int {
	r := int(transmute(u8)p.mask)
	r = r * 0x10000 + int(transmute(u16)p.wide)
	r = r * 0x100 + int(transmute(u32)p.small)
	return r * 0x100 + int(p.tag)
}

main :: proc() -> int {
	#assert(size_of(Wide) == 2 && align_of(Wide) == 2)
	#assert(size_of(Narrow) == 4)
	#assert(size_of(Pixel) == 12)

	p := Pixel{mask = {.Red}, small = {1}, tag = 0x5a}
	paint(&p, .Blue)
	paint(&p, .Black)
	r := pack(p)

	g_colors += {.Red}
	g_colors -= {.Black}
	g_wide = transmute(Wide)u16(0x88)
	r = r * 0x100 + int(transmute(u8)g_colors)
	r ~= int(transmute(u16)g_wide) << 0x10

	c := PRIMARY
	c &= transmute(Colors)u8(0x19)
	z: Colors
	z ~= {.Black}
	r = r * 0x100 + int(transmute(u8)c)
	r = r * 0x100 + int(transmute(u8)z)
	if .Black in g_wide do r += 0x1
	if PRIMARY <= g_colors do r += 0x2
	return r
}
`,
`
package main

Color :: enum {
	Red,
	Green,
}

Colors :: bit_set[Color]
Wide :: bit_set[0 ..< 65]
Tight :: bit_set[0 ..< 10; u8]
Floats :: bit_set[f32]

main :: proc() -> int {
	s := Colors{.Red}
	x := u8(s)
	y := Colors{1}
	z := 3 in s
	o := bit_set[0 ..< 4]{5}
	return card(x)
}
`,
`
package main

Small :: bit_set[0 ..< 8]
Mid :: bit_set[0 ..< 16]
Big :: bit_set[0 ..< 32]

card8 :: proc(s: Small) -> int {
	return card(s)
}

card16 :: proc(s: Mid) -> int {
	return card(s)
}

card32 :: proc(s: Big) -> int {
	return card(s)
}

card8_to_u16 :: proc(s: Small) -> u16 {
	return u16(card(s))
}

pc8_int :: proc(x: u8) -> int {
	return int(intrinsics.count_ones(x))
}

pc8_u32 :: proc(x: u8) -> u32 {
	return u32(intrinsics.count_ones(x))
}

pc16_int :: proc(x: u16) -> int {
	return int(intrinsics.count_ones(x))
}

pc16_u8 :: proc(x: u16) -> u8 {
	return u8(intrinsics.count_ones(x))
}

pc32_int :: proc(x: u32) -> int {
	return int(intrinsics.count_ones(x))
}

pc32_u8 :: proc(x: u32) -> u8 {
	return u8(intrinsics.count_ones(x))
}

pc32_u16 :: proc(x: u32) -> u16 {
	return u16(intrinsics.count_ones(x))
}

pci8_i64 :: proc(x: i8) -> i64 {
	return i64(intrinsics.count_ones(x))
}

pc8_store :: proc(x: u8, buf: ^[4]u8, i: int) {
	buf[i] = intrinsics.count_ones(x)
}

main :: proc() -> int {
	r := 0
	r = r * 65 + card8(transmute(Small)u8(0xa5))
	r = r * 65 + card8(transmute(Small)u8(0xff))
	r = r * 65 + card16(transmute(Mid)u16(0xf00f))
	r = r * 65 + card16(transmute(Mid)u16(0xffff))
	r = r * 65 + card32(transmute(Big)u32(0x80000001))
	r = r * 65 + card32(transmute(Big)u32(0xffffffff))
	r = r * 65 + int(card8_to_u16(transmute(Small)u8(0x7e)))
	r = r * 65 + pc8_int(0xf1)
	r = r * 65 + int(pc8_u32(0x81))
	r = r * 65 + pc16_int(0xfffe)
	r = r * 65 + int(pc16_u8(0x0f0f))
	r = r * 65 + pc32_int(0xdeadbeef)
	r = r * 65 + int(pc32_u8(0xffffffff))
	r = r * 65 + int(pc32_u16(0x00ff00ff))
	r = r * 65 + int(pci8_i64(-0x01))

	buf := [4]u8{0x11, 0x22, 0x33, 0x44}
	pc8_store(0xff, &buf, 1)
	pc8_store(0x03, &buf, 2)
	r ~= int(transmute(u32)buf) << 0x10
	return r
}
`,
`
package main

Kind :: enum u8 {
	Zero,
	One,
	Two,
	Seven = 7,
}

Signed_Kind :: enum i8 {
	Neg = -2,
	Pos = 1,
}

Flags :: bit_field u32 {
	low:   u8   | 3,
	small: i16  | 5,
	on:    bool | 1,
	kind:  Kind | 3,
	high:  u32  | 20,
}

Mixed :: bit_field u16 {
	sk:   Signed_Kind | 2,
	n:    i8          | 4,
	b:    bool        | 2,
	rest: u16         | 8,
}

Full :: bit_field u16 {
	all: u16 | 16,
}

Wide :: bit_field u64 {
	lo:  u32 | 31,
	mid: i64 | 30,
	hi:  u8  | 3,
}

Tiny :: bit_field i8 {
	a: i8 | 4,
	b: u8 | 4,
}

#assert(size_of(Flags) == 4 && align_of(Flags) == 4)
#assert(size_of(Mixed) == 2 && size_of(Full) == 2)
#assert(size_of(Wide) == 8 && align_of(Wide) == 8)
#assert(size_of(Tiny) == 1)

mix :: proc(r: int, v: int) -> int {
	return r * 0x100 + (v & 0xff)
}

read_flags :: proc(f: Flags) -> int {
	r := int(f.low)
	r = mix(r, int(f.small))
	r = mix(r, int(f.on))
	r = mix(r, int(f.kind))
	return r ~ int(f.high) << 0x20
}

read_mixed :: proc(m: Mixed) -> int {
	r := int(m.sk)
	r = mix(r, int(m.n))
	r = mix(r, int(m.b))
	return mix(r, int(m.rest))
}

main :: proc() -> int {
	r := read_flags(transmute(Flags)u32(0xabcd_efed))
	r ~= read_flags(transmute(Flags)u32(0x0000_0c7b)) * 0x3
	r ~= read_mixed(transmute(Mixed)u16(0xa5e2)) << 0x8
	r ~= read_mixed(transmute(Mixed)u16(0x01b1))

	full := transmute(Full)u16(0xfedc)
	r ~= int(full.all) << 0x4

	w := transmute(Wide)u64(0xdead_beef_1234_5678)
	r ~= int(w.lo) ~ int(w.mid) << 0x3 ~ int(w.hi) << 0x30
	w = transmute(Wide)u64(0x4000_0000_8000_0000)
	r ~= int(w.mid) << 0x1

	t := transmute(Tiny)i8(-0x37)
	r ~= int(t.a) << 0x10 ~ int(t.b) << 0x18
	return r
}
`,
`
package main

Kind :: enum u8 {
	Zero,
	One,
	Two,
	Seven = 7,
}

Flags :: bit_field u32 {
	low:   u8   | 3,
	small: i16  | 5,
	on:    bool | 1,
	kind:  Kind | 3,
	high:  u32  | 20,
}

Byte :: bit_field u8 {
	lo: u8 | 4,
	hi: i8 | 4,
}

Wide :: bit_field u64 {
	lo:  u32 | 31,
	mid: i64 | 30,
	hi:  u8  | 3,
}

pair :: proc(a, b: int) -> (u8, i16) {
	return u8(a), i16(b)
}

main :: proc() -> int {
	f: Flags
	f.low = 5
	f.small = -3
	f.on = true
	f.kind = .Seven
	f.high = 0xabcde
	r := int(transmute(u32)f)

	wide := u8(0xff)
	f.low = wide
	big_small, big_high := i16(0x7ff1), u32(0x1234_5678)
	f.small = big_small
	f.high = big_high
	r = r * 0x3 ~ int(transmute(u32)f)

	f.low += 0x6
	f.small -= 0x3
	f.high *= 0x3
	f.high |= 0x10
	f.on = !f.on
	r = r * 0x3 ~ int(transmute(u32)f)

	f.low, f.small = u8(f.small), i16(f.low)
	r = r * 0x3 ~ int(transmute(u32)f)

	f.low, f.small = pair(0x1f, -0x9)
	r = r * 0x3 ~ int(transmute(u32)f)

	b: Byte
	for i in 0 ..< 0x15 {
		b.lo += 0x3
		b.hi -= 0x5
		r = r * 0x5 + int(transmute(u8)b) + int(b.hi)
	}

	w: Wide
	w.mid = -1
	w.hi = 0x5
	r ~= int(transmute(u64)w) >> 0x4
	w.lo = 0x7fff_ffff
	w.mid >>= 0x2
	r ~= int(transmute(u64)w)
	return r
}
`,
`
package main

Reg :: bit_field u16 {
	mode:  u8   | 3,
	delta: i8   | 6,
	en:    bool | 1,
	id:    u16  | 6,
}

Device :: struct {
	tag:  u8,
	reg:  Reg,
	regs: [3]Reg,
	tail: u32,
}

@(static) g_reg: Reg
@(static) g_device: Device
@(static) g_init := Reg{mode = 0x5, id = 0x2a}

poke :: proc(r: ^Reg, mode: u8, delta: i8) {
	r.mode = mode
	r^.delta = delta
	r.id += 0x7
	r.en = !r.en
}

poke_device :: proc(d: ^Device, i: int) {
	d.reg.delta -= 0x11
	d.regs[i].mode = u8(i) + 0x2
	d.regs[i].id = u16(i) * 0x9
	poke(&d.regs[(i + 1) % 3], 0x6, -0x4)
}

bits :: proc(r: Reg) -> int {
	return int(transmute(u16)r)
}

main :: proc() -> int {
	r: Reg
	poke(&r, 0x3, -0x1f)
	acc := bits(r)

	p := &r
	p.delta = 0x15
	p^.mode |= 0x4
	acc = acc * 0x3 ~ bits(r)

	d: Device
	d.tag = 0xaa
	d.tail = 0xdead_beef
	for i in 0 ..< 3 do poke_device(&d, i)
	acc = acc * 0x3 ~ bits(d.reg)
	for reg in d.regs {
		acc = acc * 0x3 ~ bits(reg) + int(reg.delta)
	}
	acc = acc * 0x3 ~ int(d.tag) ~ int(d.tail)

	arr: [4]Reg
	for &a, i in arr {
		a.id = u16(i) + 0x30
		a.delta = i8(i) - 0x2
	}
	arr[2].en = true
	for a in arr do acc = acc * 0x5 + bits(a)

	g_reg.delta = -0x20
	g_reg.id = 0x3f
	poke(&g_reg, 0x1, 0x1f)
	g_device.regs[1].mode = 0x7
	g_device.reg.id = g_init.id + 0x1
	acc = acc * 0x7 ~ bits(g_reg) ~ bits(g_device.regs[1]) << 0x10
	acc = acc * 0x7 ~ bits(g_device.reg) + int(g_init.mode)

	@(static) counter: Reg
	for _ in 0 ..< 0x5 {
		counter.id += 0xd
		counter.delta -= 0x9
	}
	return acc * 0x7 ~ bits(counter)
}
`,
`
package main

Kind :: enum i8 {
	Neg = -2,
	Pos = 1,
}

Packet :: bit_field u32 {
	ver:   u8   | 4,
	kind:  Kind | 2,
	adj:   i16  | 7,
	flag:  bool | 1,
	len:   u32  | 18,
}

Pair :: bit_field u8 {
	a: u8 | 4,
	b: u8 | 4,
}

HEADER :: Packet{ver = 0x9, kind = .Neg, adj = -0x31, flag = true, len = 0x2_abcd}
EMPTY :: Packet{}

#assert(HEADER.ver == 0x9)
#assert(HEADER.kind == .Neg)
#assert(HEADER.adj == -0x31)
#assert(HEADER.flag)
#assert(HEADER.len == 0x2_abcd)

make_packet :: proc(ver: u8, adj: i16, len: u32) -> Packet {
	return Packet{ver = ver, kind = .Pos, adj = adj, len = len}
}

swap :: proc(p: Pair) -> Pair {
	return Pair{a = p.b, b = p.a}
}

main :: proc() -> int {
	h := HEADER
	r := int(transmute(u32)h)
	r = r * 0x3 + int(HEADER.adj) + int(HEADER.len)

	p := make_packet(0x1f, -0x99, 0x7_ffff)
	r = r * 0x3 ~ int(transmute(u32)p)
	r = r * 0x3 ~ int(p.adj) ~ int(p.kind)

	q := make_packet(0x3, -0x2, 0x10)
	if p == q do r += 0x1
	q.ver = 0xf
	q.adj = 0x3f
	q.len = 0x3_ffff
	if p == q do r += 0x10
	if p != h do r += 0x100

	x := Pair{a = 0x5}
	x.b = x.a + 0x6
	y := swap(x)
	r = r * 0x5 + int(transmute(u8)y) + int(y.a)

	raw := u32(0x8765_4321)
	t := transmute(Packet)raw
	r = r * 0x3 ~ int(t.adj) ~ int(t.len) << 0x8
	t = Packet(raw >> 0x4)
	r = r * 0x3 ~ int(u32(t)) ~ int(i64(t))
	wide := 0x1234
	small := Pair{a = 0x9}
	r = r * 0x3 ~ int(Pair(wide).b) ~ int(u16(small))
	e := EMPTY
	if e == EMPTY do r += 0x1000
	if (x == Pair{b = 0xb, a = 0x5}) do r += 0x2000

	vals := [3]Packet{HEADER, p, {ver = 0x2, flag = true}}
	for v in vals {
		r = r * 0x7 + int(v.ver) + int(v.adj) + int(v.flag)
	}
	return r
}
`,
`
package main

Kind :: enum u8 {
	A,
	B,
}

Good :: bit_field u16 {
	a: u8   | 3,
	k: Kind | 2,
}

Too_Wide_Field :: bit_field u32 {
	a: u8 | 9,
}

Too_Wide_Total :: bit_field u8 {
	a: u8 | 5,
	b: u8 | 4,
}

Float_Field :: bit_field u32 {
	a: f32 | 9,
}

Array_Backing :: bit_field [4]u8 {
	a: u8 | 3,
}

Zero_Size :: bit_field u32 {
	a: u8 | 0,
}

Bool_Backing :: bit_field bool {
	a: bool | 1,
}

main :: proc() -> int {
	g: Good
	p := &g.a
	g.a = 0x8
	o := Good{0x1, .B}
	q := Good{c = 0x1}
	w := Good{a = 0x9}
	if g < g do return 1
	return int(g.c)
}
`,
`
package main

Tagged :: struct {
	a:    int "json:\"a\"",
	b, c: u8 "x\ty",
	d:    u16,
}

Plain :: struct {
	a:    int,
	b, c: u8,
	d:    u16,
}

Tagged_Union :: struct #raw_union {
	whole: u32 "whole",
	half:  u16 "half",
}

Tagged_Bits :: bit_field u16 {
	lo:  u8   | 4 "lo",
	mid: u8   | 7 "mid\x41",
	on:  bool | 1,
}

Pair :: struct($T: typeid) {
	first:  T "first",
	second: T "second",
}

main :: proc() -> int {
	t := Tagged{0x10, 0x2, 0x3, 0x400}
	p := Plain{0x10, 0x2, 0x3, 0x400}
	#assert(size_of(Tagged) == size_of(Plain))

	u: Tagged_Union
	u.whole = 0x1234_5678

	bits := Tagged_Bits{lo = 0x5, mid = 0x41, on = true}
	bits.mid += 1

	pair := Pair(u16){0x7, 0x8}
	return(
		t.a + int(t.b) + int(t.c) + int(t.d) - p.a - int(p.d) +
		int(u.half) +
		int(bits.lo) + int(bits.mid) + int(bits.on) +
		int(pair.first) * 0x10 + int(pair.second) \
	)
}
`,
`
package main

Raw :: struct {
	a: int "t",
	b: u8 "a\\n",
}

Quoted :: struct {
	a: int "\x74",
	b: u8 "a\x5cn",
}

Raw_Union :: struct #raw_union {
	whole: u32 "w",
	half:  u16,
}

Quoted_Union :: struct #raw_union {
	whole: u32 "\u0077",
	half:  u16,
}

Pair :: struct($T: typeid) {
	first:  T "first",
	second: T "second",
}

Int_Pair :: struct {
	first:  int "first",
	second: int "second",
}

main :: proc() -> int {
	q := Quoted(Raw{0x10, 0x2})
	u := Quoted_Union(Raw_Union{whole = 0x30})
	ip := Int_Pair(Pair(int){0x400, 0x500})
	return q.a + int(q.b) + int(u.whole) + ip.first + ip.second
}
`,
`
package main

Raw :: struct {
	a: int "a\\n",
}

Quoted :: struct {
	a: int "a\n",
}

Untagged :: struct {
	a: int,
}

Pair :: struct($T: typeid) {
	first: T "first",
}

Other_Pair :: struct {
	first: int "second",
}

Raw_Union :: struct #raw_union {
	whole: u32 "w",
}

Other_Union :: struct #raw_union {
	whole: u32 "v",
}

Bad_Escape :: struct {
	a: int "\q",
}

Bad_Bits :: bit_field u8 {
	a: u8 | 3 "\q",
}

main :: proc() -> int {
	q := Quoted(Raw{1})
	n := Untagged(Raw{1})
	o := Other_Pair(Pair(int){1})
	u := Other_Union(Raw_Union{whole = 1})
	e: Bad_Escape
	b: Bad_Bits
	return q.a + n.a + o.first + int(u.whole) + e.a + int(b.a)
}
`,
`
package main

mh8 :: proc(a, b: u8) -> u8 {
	return intrinsics.fixed_point_mul(a + 1, b, 8)
}

mh16 :: proc(a, b: u16) -> u16 {
	return intrinsics.fixed_point_mul(a, b + 1, 16)
}

mh32 :: proc(a, b: u32) -> u32 {
	return intrinsics.fixed_point_mul(a, b, 32)
}

mh64 :: proc(a, b: u64) -> u64 {
	return intrinsics.fixed_point_mul(a, b, 64)
}

mh8_wide :: proc(a, b: u8) -> u64 {
	return u64(intrinsics.fixed_point_mul(a, b, 8))
}

mh16_wide :: proc(a, b: u16) -> u64 {
	return u64(intrinsics.fixed_point_mul(a, b, 16))
}

fix32 :: proc(a, b: u32) -> u32 {
	return intrinsics.fixed_point_mul(a, b, 13)
}

fix64 :: proc(a, b: u64) -> u64 {
	return intrinsics.fixed_point_mul(a, b, 37)
}

trivia :: proc(a: u64) -> u64 {
	z, o: u64 = 0, 1
	return intrinsics.fixed_point_mul(a, z, 64) + intrinsics.fixed_point_mul(o, a, 64)
}

main :: proc() -> int {
	vals := [10]u64 {
		0x0000000000000000,
		0x0000000000000001,
		0x00000000000000ff,
		0x0000000000008000,
		0x000000000000ffff,
		0x00000000deadbeef,
		0x00000000ffffffff,
		0x8000000000000000,
		0xffffffffffffffff,
		0x123456789abcdef0,
	}

	r := 0
	for a in vals {
		for b in vals {
			r = r * 31 + int(mh8(u8(a), u8(b)))
			r = r * 31 + int(mh16(u16(a), u16(b)))
			r = r * 31 + int(mh32(u32(a), u32(b)))
			r = r * 31 + int(mh64(a, b))
			r = r * 31 + int(mh8_wide(u8(a), u8(b)))
			r = r * 31 + int(mh16_wide(u16(a), u16(b)))
			r = r * 31 + int(fix32(u32(a), u32(b)))
			r = r * 31 + int(fix64(a, b))
		}
		r = r * 31 + int(trivia(a))
	}

	c8: u8 = 0xc8
	c16: u16 = 0xfffe
	c32: u32 = 0xfffffffe
	c64: u64 = 0xdeadbeefcafebabe
	r = r * 31 + int(intrinsics.fixed_point_mul(c8, 0xfa, 8))
	r = r * 31 + int(intrinsics.fixed_point_mul(c16, 0xfffd, 16))
	r = r * 31 + int(intrinsics.fixed_point_mul(c32, 0xffffffff, 32))
	r = r * 31 + int(intrinsics.fixed_point_mul(c64, 0x123456789abcdef0, 64))
	r = r * 31 + int(intrinsics.fixed_point_mul(c64, 0xffffffffffffffff, 64))
	r = r * 31 + int(intrinsics.fixed_point_mul(c64, 0x123456789abcdef0, 21))
	return r
}
`,
`
package main

add :: proc(a, b: u128) -> u128 {
	return a + b
}

sub :: proc(a, b: i128) -> i128 {
	return a - b
}

fold :: proc(x: u128) -> int {
	return int(u64(x) ~ u64(x >> 64) * 3)
}

main :: proc() -> int {
	vals := [6]u128 {
		0x0,
		0x1,
		0xffff_ffff_ffff_ffff,
		0x1_0000_0000_0000_0000,
		0x8000_0000_0000_0000_0000_0000_0000_0000,
		0xffff_ffff_ffff_ffff_ffff_ffff_ffff_ffff,
	}

	r := 0
	for a in vals {
		for b in vals {
			r = r * 31 + fold(add(a, b))
			r = r * 31 + fold(u128(sub(i128(a), i128(b))))
		}
	}

	x: u128 = 0xffff_ffff_ffff_ffff
	x += 1
	y: i128 = 0
	y -= 1
	z := -i128(x)
	w := ~x
	r = r * 31 + fold(x) + fold(u128(y)) + fold(u128(z)) + fold(w)
	return r
}
`,
`
package main

cmp_s :: proc(a, b: i128) -> int {
	return int(a < b) | int(a <= b) << 1 | int(a > b) << 2 | int(a >= b) << 3 | int(a == b) << 4 | int(a != b) << 5
}

cmp_u :: proc(a, b: u128) -> int {
	return int(a < b) | int(a <= b) << 1 | int(a > b) << 2 | int(a >= b) << 3 | int(a == b) << 4 | int(a != b) << 5
}

main :: proc() -> int {
	vals := [8]u128 {
		0x0,
		0x1,
		0x8000_0000_0000_0000,
		0xffff_ffff_ffff_ffff,
		0x5_0000_0000_0000_0001,
		0x5_ffff_ffff_ffff_ffff,
		0x8000_0000_0000_0000_0000_0000_0000_0000,
		0xffff_ffff_ffff_ffff_ffff_ffff_ffff_ffff,
	}

	r := 0
	for a in vals {
		for b in vals {
			r = r * 7 + cmp_s(i128(a), i128(b))
			r = r * 7 + cmp_u(a, b)
		}
	}

	big: u128 = 0x7_0000_0000_0000_0000
	switch big {
	case 0x7:
		r += 1
	case 0x7_0000_0000_0000_0000:
		r += 2
	case:
		r += 3
	}
	if big > 0xffff_ffff_ffff_ffff do r += 5
	return r
}
`,
`
package main

shl :: proc(a: u128, n: uint) -> u128 {
	return a << n
}

shr :: proc(a: i128, n: uint) -> i128 {
	return a >> n
}

shru :: proc(a: u128, n: uint) -> u128 {
	return a >> n
}

shw :: proc(a: u128, n: u128) -> u128 {
	return a << n ~ a >> n
}

fold :: proc(x: u128) -> int {
	return int(u64(x) ~ u64(x >> 64) * 3)
}

consts :: proc(a: u128) -> int {
	s := i128(a)
	r := fold(a << 0) + fold(a << 1) + fold(a << 63) + fold(a << 64) + fold(a << 65) + fold(a << 127) + fold(a << 128)
	r = r * 31 + fold(a >> 0) + fold(a >> 1) + fold(a >> 63) + fold(a >> 64) + fold(a >> 65) + fold(a >> 127) + fold(a >> 128)
	r = r * 31 + fold(u128(s >> 0)) + fold(u128(s >> 1)) + fold(u128(s >> 63)) + fold(u128(s >> 64))
	r = r * 31 + fold(u128(s >> 65)) + fold(u128(s >> 127)) + fold(u128(s >> 128))
	return r
}

main :: proc() -> int {
	vals := [3]u128 {
		0x8000_0000_0000_0001_8000_0000_0000_0001,
		0x7123_4567_89ab_cdef_fedc_ba98_7654_3210,
		0x1,
	}
	counts := [10]uint{0, 1, 63, 64, 65, 127, 128, 129, 200, 0xffff_ffff_ffff_ffff}

	r := 0
	for a in vals {
		for n in counts {
			r = r * 31 + fold(shl(a, n))
			r = r * 31 + fold(u128(shr(i128(a), n)))
			r = r * 31 + fold(shru(a, n))
		}
		r = r * 31 + fold(shw(a, 3)) + fold(shw(a, 0x1_0000_0000_0000_0000))
		r = r * 31 + consts(a)
	}

	x: i128 = -5
	x <<= 70
	x >>= 3
	y: u128 = 0x1234
	y <<= 100
	y >>= 90
	r = r * 31 + fold(u128(x)) + fold(y)
	return r
}
`,
`
package main

mul :: proc(a, b: i128) -> i128 {
	return a * b
}

mulu :: proc(a, b: u128) -> u128 {
	return a * b
}

fold :: proc(x: u128) -> int {
	return int(u64(x) ~ u64(x >> 64) * 3)
}

main :: proc() -> int {
	vals := [7]i128 {
		0x0,
		0x1,
		-0x1,
		0xffff_ffff_ffff_ffff,
		-0x1234_5678_9abc_def0_1234,
		0x7fff_ffff_ffff_ffff_ffff_ffff_ffff_ffff,
		0x3_0000_0000_0000_0007,
	}

	r := 0
	for a in vals {
		for b in vals {
			r = r * 31 + fold(u128(mul(a, b)))
			r = r * 31 + fold(mulu(u128(a), u128(b)))
		}
	}

	x: u128 = 0xdead_beef_cafe_babe
	x *= x
	x *= 0x1_0000_0001
	r = r * 31 + fold(x)

	p, q: u128 = 0x1_0000_0000_0000_0003, 0x5
	for _ in 0 ..< 6 do p, q = q, p * q + 1
	r = r * 31 + fold(p) + fold(q) * 3
	for v in vals do r = r * 31 + fold(u128(v * v))
	return r
}
`,
`
package main

Pair :: struct {
	tag: u8,
	v:   i128,
	w:   u128,
}

swap_halves :: proc(x: u128) -> u128 {
	h := transmute([2]u64)x
	return transmute(u128)[2]u64{h[1], h[0]}
}

main :: proc() -> int {
	x: i128 = -2
	h := transmute([2]u64)x
	b := transmute([16]u8)u128(0x0f0e_0d0c_0b0a_0908_0706_0504_0302_0100)
	r := int(h[0] & 0xff) + int(h[1] >> 60) + int(b[3]) * 3 + int(b[15]) * 5
	r = r * 31 + size_of(i128) + align_of(u128) * 2 + size_of(Pair) * 3 + align_of(Pair) * 5
	r = r * 31 + int(u64(swap_halves(0x1_0000_0000_0000_0002)))
	p := Pair{3, -7, 0x9_0000_0000_0000_0000}
	q := p
	q.v += 1
	r = r * 31 + int(u64(q.v)) + int(u64(q.w >> 64)) + int(q.tag)
	return r
}
`,
`
package main

fold :: proc(x: u128) -> int {
	return int(u64(x) ~ u64(x >> 64) * 3)
}

widen :: proc(v: u64) -> int {
	r := fold(u128(u8(v))) + fold(u128(i8(v))) * 3
	r = r * 31 + fold(u128(u16(v))) + fold(u128(i16(v))) * 3
	r = r * 31 + fold(u128(u32(v))) + fold(u128(i32(v))) * 3
	r = r * 31 + fold(u128(v)) + fold(u128(i64(v))) * 3
	r = r * 31 + fold(u128(uint(v))) + fold(u128(int(v))) * 3 + fold(u128(uintptr(v))) * 5
	r = r * 31 + fold(u128(i128(i8(v)))) + fold(u128(i128(i64(v)))) * 3
	r = r * 31 + fold(u128(i128(u8(v)))) + fold(u128(i128(bool(v != 0)))) * 3
	return r
}

narrow :: proc(w: i128) -> int {
	r := int(u8(w)) + int(i8(w)) * 3 + int(u16(w)) * 5 + int(i16(w)) * 7
	r = r * 31 + int(u32(w)) + int(i32(w)) * 3 + int(u64(w)) * 5 + int(i64(w)) * 7
	r = r * 31 + int(uint(w)) + int(uintptr(w)) * 3 + int(bool(w)) * 5 + int(bool(u128(w))) * 7
	r = r * 31 + int(u8(u128(w))) + int(i32(u128(w))) * 3
	return r
}

main :: proc() -> int {
	vals := [6]u64 {
		0x0,
		0x7f,
		0x80,
		0xffff_8000,
		0x8000_0000_0000_0000,
		0xffff_ffff_ffff_ffff,
	}
	wides := [5]i128 {
		0x0,
		-0x1,
		0x1_0000_0000_0000_0000,
		-0x1234_5678_9abc_def0_8765_4321,
		0x7fff_ffff_ffff_ffff_8000_0000_0000_0080,
	}

	r := 0
	for v in vals do r = r * 31 + widen(v)
	for w in wides do r = r * 31 + narrow(w)
	return r
}
`,
`
package main

BIG :: u128(0xfedc_ba98_7654_3210_0123_4567_89ab_cdef)
NEG :: i128(-0x1_0000_0000_0000_0001)
SUM :: BIG + 1 << 100

@(static) counter: u128 = 0xffff_ffff_ffff_ffff
@(static) table := [3]i128{-1, 0x1_0000_0000_0000_0000, NEG}

Acc :: struct {
	lo:  u8,
	sum: u128,
	all: [2]i128,
}

Small :: struct {
	v: i128,
}

bump :: proc(acc: ^Acc, by: u128) {
	acc.sum += by
	acc.all[1] -= i128(by)
}

pair :: proc(a: u128, b: i128) -> (u128, i128) {
	return a + 1, b - 1
}

many :: proc(a, b, c, d: i128, e: u8) -> i128 {
	return a + b * 2 + c * 3 + d * 4 + i128(e)
}

wrap :: proc(v: i128) -> Small {
	return Small{v * 3}
}

pick :: proc(c: bool, a, b: u128) -> u128 {
	return c ? a : b
}

fold :: proc(x: u128) -> int {
	return int(u64(x) ~ u64(x >> 64) * 3)
}

main :: proc() -> int {
	counter += 1
	table[2] += 5

	acc: Acc
	acc.all = {NEG, 0}
	bump(&acc, BIG)
	bump(&acc, counter)

	a, b := pair(BIG, NEG)
	s := wrap(-0x5_0000_0000_0000_0003)
	arr: [4]u128
	for i in 0 ..< 4 do arr[i] = u128(i) << u128(i * 40)

	r := fold(counter) + fold(u128(table[2])) * 3 + fold(SUM) * 5
	r = r * 31 + fold(acc.sum) + fold(u128(acc.all[0])) + fold(u128(acc.all[1]))
	r = r * 31 + fold(a) + fold(u128(b)) + fold(u128(s.v))
	r = r * 31 + fold(u128(many(NEG, 0x7, -0x9_0000_0000_0000_0000, 0x3, 0xff)))
	r = r * 31 + fold(arr[0] + arr[1] + arr[2] + arr[3])
	r = r * 31 + fold(pick(true, BIG, 0)) + fold(pick(false, BIG, 9)) * 3
	return r
}
`,
`
package main

main :: proc() -> int {
	A :: i128(-0x25)
	B :: i128(0x7)
	#assert(A / B == -5)
	#assert(A % B == -2)
	#assert(A %% B == 5)
	#assert(u128(0xffff_ffff_ffff_ffff_ffff_ffff_ffff_ffff) / 3 == 0x5555_5555_5555_5555_5555_5555_5555_5555)
	#assert(u128(0xffff_ffff_ffff_ffff) + 1 == 0x1_0000_0000_0000_0000)
	#assert(i128(-1) >> 127 == -1 && i128(-1) >> 200 == -1)
	#assert(u128(1) << 127 == 0x8000_0000_0000_0000_0000_0000_0000_0000)
	#assert(i128(-0x8000_0000_0000_0000_0000_0000_0000_0000) < i128(0x7fff_ffff_ffff_ffff_ffff_ffff_ffff_ffff))
	#assert(u128(0x8000_0000_0000_0000_0000_0000_0000_0000) > u128(0x7fff_ffff_ffff_ffff_ffff_ffff_ffff_ffff))
	#assert(~u128(0) == 0xffff_ffff_ffff_ffff_ffff_ffff_ffff_ffff)
	#assert(i128(i64(-3)) == -3 && u128(u64(0xffff_ffff_ffff_ffff)) == 0xffff_ffff_ffff_ffff)
	#assert(i128(-1) * i128(-1) == 1)
	#assert(f64(u128(1) << 100) == 1267650600228229401496703205376.0)
	#assert(i128(-1208925819614629174706176.0) == -(1 << 80))
	C :: 1 << 100
	c: u128 = C
	d := i128(C >> 36)
	big := [2]u128{1 << 70, C}
	e := big[1] >> 99
	return int(c >> 98) + int(d >> 60) * 3 + int(big[0] >> 68) * 5 + int(e) * 7
}
`,
`
package main

div :: proc(a, b: i128) -> i128 {
	return a / b
}

rem :: proc(a, b: i128) -> i128 {
	return a % b
}

divu :: proc(a, b: u128) -> u128 {
	return a / b
}

remu :: proc(a, b: u128) -> u128 {
	return a % b
}

fold :: proc(x: u128) -> int {
	return int(u64(x) ~ u64(x >> 64) * 3)
}

main :: proc() -> int {
	vals := [6]i128 {
		0x1,
		-0x1,
		0x7,
		-0x3_0000_0000_0000_0005,
		0x1234_5678_9abc_def0_0fed_cba9_8765_4321,
		-0x8000_0000_0000_0000_0000_0000_0000_0000,
	}

	r := 0
	for a in vals {
		for b in vals {
			r = r * 31 + fold(u128(div(a, b)))
			r = r * 31 + fold(u128(rem(a, b)))
			r = r * 31 + fold(divu(u128(a), u128(b)))
			r = r * 31 + fold(remu(u128(a), u128(b)))
		}
	}

	x: u128 = 0xffff_ffff_ffff_ffff_ffff_ffff_ffff_ffff
	x /= 0x1_0000_0000
	x %= 0x1_0000_0000_0000_0007
	y: i128 = -0x100_0000_0000_0000_0000
	y /= 3
	y %= 0x7_0000_0000_0001
	r = r * 31 + fold(x) + fold(u128(y))
	return r
}
`,
`
package main

to_f64 :: proc(a: i128) -> f64 {
	return f64(a)
}

to_f32 :: proc(a: u128) -> f32 {
	return f32(a)
}

from_f64 :: proc(a: f64) -> i128 {
	return i128(a)
}

from_f32 :: proc(a: f32) -> u128 {
	return u128(a)
}

fold :: proc(x: u128) -> int {
	return int(u64(x) ~ u64(x >> 64) * 3)
}

main :: proc() -> int {
	ints := [5]i128 {
		0x0,
		-0x1,
		0x1_0000_0000_0000_0001,
		-0x1234_5678_9abc_def0_0fed_cba9_8765,
		0x7fff_ffff_ffff_ffff_ffff_ffff_ffff_ffff,
	}
	floats := [5]f64{0.0, -1.5, 18446744073709551616.0, -3.25e30, 1.0e38}

	r := 0
	for a in ints {
		r = r * 31 + int(to_f64(a) / 1.0e20)
		r = r * 31 + int(f64(to_f32(u128(a))) / 1.0e20)
		r = r * 31 + int(u64(transmute(u64)to_f64(a) >> 40))
	}
	for f in floats {
		r = r * 31 + fold(u128(from_f64(f)))
		if f >= 0 do r = r * 31 + fold(from_f32(f32(f)))
	}

	w: u128 = 0xffff_ffff_ffff_ffff_ffff
	g := f64(w)
	h := u128(g * 4)
	r = r * 31 + int(g / 1.0e10) + fold(h)
	return r
}
`,
`
package main

Wide_Enum :: enum i128 {
	A,
}

Wide_Set :: bit_set[0 ..< 100; u128]

Wide_Bits :: bit_field u128 {
	a: u8 | 8,
}

main :: proc() -> int {
	too_big: i128 = 0x8000_0000_0000_0000_0000_0000_0000_0001
	too_wide: u128 = 0x1_0000_0000_0000_0000_0000_0000_0000_0000
	not_int: int = 0x1_0000_0000_0000_0000
	arr: [4]int
	idx: i128 = 1
	v := arr[idx]
	for i in idx ..< 4 {
	}
	c := intrinsics.count_ones(u128(3))
	return v
}
`,
`
package main

main :: proc() -> int {
	@(static) v: u8 = 10
	return int(v + v * v - v & v ~ v | v)
}
`,
`
package main

@(static) g8: u8
@(static) g16: u16
@(static) g32: u32
@(static) g64: u64

main :: proc() -> int {
	a8: u8
	a16: u16
	a32: u32
	a64: u64

	intrinsics.atomic_store(&a8, 0xa5)
	intrinsics.atomic_store_explicit(&a16, 0xbeef, .Relaxed)
	intrinsics.atomic_store_explicit(&a32, 0xdead_beef, .Release)
	intrinsics.atomic_store_explicit(&a64, 0x0123_4567_89ab_cdef, .Seq_Cst)
	intrinsics.atomic_store(&g8, 0x5a)
	intrinsics.atomic_store_explicit(&g16, 0x1234, .Release)
	intrinsics.atomic_store_explicit(&g32, 0x8765_4321, .Relaxed)
	intrinsics.atomic_store(&g64, 0xfedc_ba98_7654_3210)

	sum := u64(intrinsics.atomic_load(&a8))
	sum += u64(intrinsics.atomic_load_explicit(&a16, .Relaxed))
	sum += u64(intrinsics.atomic_load_explicit(&a32, .Acquire))
	sum ~= intrinsics.atomic_load_explicit(&a64, .Seq_Cst)
	sum += u64(intrinsics.atomic_load_explicit(&g8, .Consume))
	sum += u64(intrinsics.atomic_load(&g16)) << 8
	sum += u64(intrinsics.atomic_load_explicit(&g32, .Acquire)) << 16
	sum ~= intrinsics.atomic_load(&g64)
	return int(sum % 0xffff_fff1)
}
`,
`
package main

@(static) g: u32 = 0xf0f0_1234

main :: proc() -> int {
	x: u32 = 0x0000_00ff
	sum: u32

	sum += intrinsics.atomic_add(&x, 0x101)
	sum += intrinsics.atomic_sub_explicit(&x, 0x10, .Acquire)
	sum ~= intrinsics.atomic_and(&x, 0xf0f0)
	sum += intrinsics.atomic_or_explicit(&x, 0x0f00_0003, .Release)
	sum ~= intrinsics.atomic_xor(&x, 0xffff_0000)
	sum += intrinsics.atomic_nand_explicit(&x, 0x00ff_ff00, .Acq_Rel)
	sum ~= intrinsics.atomic_exchange_explicit(&x, 0x1357_9bdf, .Relaxed)
	sum += intrinsics.atomic_load(&x)

	sum += intrinsics.atomic_add_explicit(&g, sum, .Seq_Cst)
	sum ~= intrinsics.atomic_nand(&g, sum)
	sum += intrinsics.atomic_exchange(&g, 7)
	sum += intrinsics.atomic_sub(&g, 9)
	sum ~= g

	return int(sum % 0xffff_fff1)
}
`,
`
package main

@(static) g8: u8 = 0x81
@(static) g16: i16 = -0x1234
@(static) g64: u64 = 0x0123_4567_89ab_cdef

bump :: proc(p: ^u32, v: u32) {
	intrinsics.atomic_add(p, v)
	intrinsics.atomic_sub(p, 3)
	intrinsics.atomic_xor_explicit(p, v << 3, .Release)
}

main :: proc() -> int {
	a32: u32 = 0x10
	v := u32(len("hello"))

	bump(&a32, v)
	bump(&a32, 0x1_0000)
	intrinsics.atomic_or(&a32, v << 20)
	intrinsics.atomic_and(&a32, 0xfff0_ffff)
	intrinsics.atomic_nand(&a32, 0x0f0f_0f0f)
	intrinsics.atomic_exchange(&a32, ~intrinsics.atomic_load(&a32))

	intrinsics.atomic_add(&g8, 0x7f)
	intrinsics.atomic_sub(&g8, u8(v))
	intrinsics.atomic_or(&g8, 0x40)
	intrinsics.atomic_and(&g8, 0xf7)
	intrinsics.atomic_xor(&g8, u8(v))
	intrinsics.atomic_nand_explicit(&g8, 0x3c, .Relaxed)

	intrinsics.atomic_add(&g16, -0x100)
	intrinsics.atomic_sub(&g16, i16(v))
	intrinsics.atomic_or(&g16, 0x0110)
	intrinsics.atomic_and(&g16, -0x0f01)
	intrinsics.atomic_xor(&g16, 0x5555)
	intrinsics.atomic_nand(&g16, i16(v) << 4)

	intrinsics.atomic_add(&g64, 0x1_0000_0000)
	intrinsics.atomic_sub(&g64, 0xffff_ffff_0000)
	intrinsics.atomic_or(&g64, u64(v) << 40)
	intrinsics.atomic_and(&g64, 0xffff_00ff_ffff_ffff)
	intrinsics.atomic_xor(&g64, 0x8000_0000_0000_0001)
	intrinsics.atomic_nand(&g64, 0x00ff_00ff_00ff_00ff)
	intrinsics.atomic_exchange_explicit(&g64, g64 + 1, .Acquire)

	sum := u64(a32) ~ u64(g8) << 8 ~ u64(u16(g16)) << 16 ~ g64
	return int(sum % 0xffff_fff1)
}
`,
`
package main

main :: proc() -> int {
	b: u8 = 0xc3
	h: i16 = 0x7ff0
	q: i64 = -1
	sum: int

	sum += int(intrinsics.atomic_and(&b, 0x5a))
	sum += int(intrinsics.atomic_or(&b, 0x81))
	sum += int(intrinsics.atomic_xor(&b, 0xff))
	sum += int(intrinsics.atomic_nand(&b, 0x0f))
	sum += int(intrinsics.atomic_add(&b, 0xf0))
	sum += int(intrinsics.atomic_sub(&b, 0x22))
	sum += int(b)

	sum += int(intrinsics.atomic_add(&h, 0x20))
	sum += int(intrinsics.atomic_sub(&h, -0x7000))
	sum += int(intrinsics.atomic_nand(&h, 0x0ff0))
	sum += int(intrinsics.atomic_or(&h, 0x0101))
	sum += int(h)

	sum += int(intrinsics.atomic_and(&q, 0x7fff_ffff_ffff_0000) >> 32)
	sum += int(intrinsics.atomic_xor(&q, 0x1_0000_0000) >> 16)
	sum += int(intrinsics.atomic_nand(&q, -0x100) >> 8)
	sum += int(q >> 4)

	return sum
}
`,
`
package main

@(static) flag: bool
@(static) word: u64 = 0xdead_beef_0000_0001

main :: proc() -> int {
	x: u32 = 5
	b: u8 = 0x10
	res: int

	old, ok := intrinsics.atomic_compare_exchange_strong(&x, 5, 9)
	res += int(old) + int(ok) * 0x10
	old, ok = 0, false
	old2, ok2 := intrinsics.atomic_compare_exchange_strong(&x, 5, 11)
	res += int(old2) * 0x100 + int(ok2) * 0x1000
	old3, ok3 := intrinsics.atomic_compare_exchange_weak(&x, 9, 13)
	res += int(old3) * 0x1_0000 + int(ok3) * 0x10_0000

	prev := intrinsics.atomic_compare_exchange_strong_explicit(&b, 0x10, 0xff, .Acquire, .Relaxed)
	res += int(prev) + int(b)
	prev = intrinsics.atomic_compare_exchange_weak_explicit(&b, 0x10, 0x20, .Seq_Cst, .Seq_Cst)
	res += int(prev) + int(b)

	f_old, f_ok := intrinsics.atomic_compare_exchange_strong(&flag, false, true)
	res += int(f_old) + int(f_ok) * 2 + int(flag) * 4
	f_old, f_ok = false, false
	f_old2, f_ok2 := intrinsics.atomic_compare_exchange_weak_explicit(&flag, false, true, .Release, .Relaxed)
	res += int(f_old2) * 8 + int(f_ok2) * 16

	w_old, w_ok := intrinsics.atomic_compare_exchange_strong_explicit(
		&word,
		0xdead_beef_0000_0001,
		0x1234_5678_9abc_def0,
		.Acq_Rel,
		.Acquire,
	)
	res += int(w_old >> 32) + int(w_ok)
	_, w_ok2 := intrinsics.atomic_compare_exchange_strong(&word, 0, 1)
	res += int(w_ok2) * 2 + int(word & 0xffff)

	return res + int(x)
}
`,
`
package main

@(static) cell: i64 = 0x55

swap :: proc(p: ^i64, expected, desired: i64) -> i64 {
	old, ok := intrinsics.atomic_compare_exchange_strong(p, expected, desired)
	return old * 3 + expected * 5 + desired * 7 + (ok ? 0x1000 : 0x2000)
}

main :: proc() -> int {
	a := swap(&cell, 0x55, 0x66)
	b := swap(&cell, 0x55, 0x77)
	c := swap(&cell, cell, cell + 1)
	return int(a + b * 2 + c * 4 + cell)
}
`,
`
package main

@(static) g: u64
@(static) h: u16

publish :: proc(v: u64) -> u64 {
	intrinsics.atomic_store(&g, v)
	intrinsics.atomic_store(&h, u16(v))
	return v * 3 + u64(intrinsics.atomic_load(&h))
}

main :: proc() -> int {
	sum := publish(0x1234)
	sum += publish(sum)
	return int((sum + g) % 0xffff_fff1)
}
`,
`
package main

@(static) counter: u32
@(static) slots: [16]u16

main :: proc() -> int {
	x: int
	total := 0
	for i in 0 ..< 10 {
		x = i * 3
		total += intrinsics.atomic_load(&x)
		intrinsics.atomic_store_explicit(&x, total, .Release)
		total += x
	}

	for i in 0 ..< 100 {
		intrinsics.atomic_add(&counter, u32(i))
	}

	for i in 0 ..< 50 {
		for _ in 0 ..< 4 {
			cur := intrinsics.atomic_load_explicit(&counter, .Relaxed)
			if _, ok := intrinsics.atomic_compare_exchange_weak(&counter, cur, cur * 3 + 1); ok {
				break
			}
		}
	}

	for i in 0 ..< 40 {
		idx := (i * 7) % len(slots)
		old := intrinsics.atomic_add(&slots[idx], u16(i + 1))
		intrinsics.atomic_or(&slots[(idx + 3) % len(slots)], u16(old & 0x101))
		total += int(intrinsics.atomic_nand(&slots[i % len(slots)], 0x7) & 0xff)
	}

	acc: u64
	for s in slots do acc = acc * 31 + u64(s)

	return int((u64(total) + u64(counter) + acc) % 0xffff_fff1)
}
`,
`
package main

Node :: struct {
	tag:   u8,
	count: u32,
	next:  ^Node,
	bits:  [4]u64,
}

push :: proc(head: ^^Node, n: ^Node) -> int {
	for _ in 0 ..< 8 {
		cur := intrinsics.atomic_load_explicit(head, .Acquire)
		n.next = cur
		if _, ok := intrinsics.atomic_compare_exchange_strong_explicit(head, cur, n, .Release, .Relaxed); ok {
			return 1
		}
	}
	return 0
}

touch :: proc(n: ^Node, i: int) -> u64 {
	intrinsics.atomic_add(&n.count, 2)
	intrinsics.atomic_store(&n.tag, u8(i))
	old := intrinsics.atomic_or(&n.bits[i & 3], u64(1) << u64(i))
	intrinsics.atomic_xor(&n.bits[(i + 1) & 3], 0xff00)
	return old
}

main :: proc() -> int {
	nodes: [5]Node
	head: ^Node
	pushed := 0
	for &n, i in nodes {
		n.count = u32(i)
		pushed += push(&head, &n)
	}

	sum: u64
	for i in 0 ..< 20 {
		sum += touch(&nodes[i % len(nodes)], i)
	}

	walked := 0
	for n := intrinsics.atomic_load(&head); n != nil && walked < 10; n = n.next {
		sum = sum * 7 + u64(n.count) + u64(n.tag) + n.bits[0] ~ n.bits[3]
		walked += 1
	}

	prev := intrinsics.atomic_exchange(&head, nil)
	sum += u64(prev == &nodes[4])
	sum += u64(intrinsics.atomic_load(&head) == nil)

	return int((sum + u64(pushed) + u64(walked)) % 0xffff_fff1)
}
`,
`
package main

@(static) data: [4]int
@(static) ready: bool

main :: proc() -> int {
	local: [3]u32
	for i in 0 ..< len(data) {
		data[i] = i * i + 1
	}
	intrinsics.atomic_thread_fence(.Release)
	intrinsics.atomic_store_explicit(&ready, true, .Relaxed)

	local[0] = 7
	intrinsics.atomic_signal_fence(.Seq_Cst)
	local[1] = local[0] * 2
	intrinsics.atomic_thread_fence(.Seq_Cst)
	local[2] = local[1] + local[0]
	intrinsics.atomic_thread_fence(.Acq_Rel)
	intrinsics.atomic_signal_fence(.Acquire)

	sum := 0
	if intrinsics.atomic_load_explicit(&ready, .Relaxed) {
		intrinsics.atomic_thread_fence(.Acquire)
		for v in data do sum += v
	}
	return sum + int(local[0] + local[1] + local[2])
}
`,
`
package main

Pair :: struct {
	a, b: i32,
}

main :: proc() -> int {
	p: Pair
	p.a = 3
	p.b = 4
	before := p.a + p.b
	old := intrinsics.atomic_add(&p.a, 10)
	after := p.a
	p.a = 100
	swapped := intrinsics.atomic_exchange(&p.b, p.a)
	p.a += 1
	intrinsics.atomic_sub(&p.b, 1)
	loaded := intrinsics.atomic_load(&p.b)
	p.b = loaded * 2
	v, ok := intrinsics.atomic_compare_exchange_strong(&p.a, 101, p.b)
	final := intrinsics.atomic_load(&p.a)

	arr: [8]u8
	for i in 0 ..< len(arr) do arr[i] = u8(i)
	intrinsics.atomic_add(&arr[3], 0x40)
	arr[4] = arr[3] + 1
	intrinsics.atomic_store(&arr[5], arr[4] * 2)
	plain := int(arr[3]) + int(arr[4]) + int(arr[5])

	return int(before) * 1 + int(old) * 3 + int(after) * 5 + int(swapped) * 7 + int(loaded) * 11 + int(v) * 13 + int(ok) * 17 + int(final) * 19 + plain
}
`,
`
package main

Packed :: struct {
	pad: u8,
	b:   i8,
	h:   i16,
	w:   i32,
	q:   [4]u32,
}

main :: proc() -> int {
	p: Packed
	p.pad = 0x11
	intrinsics.atomic_store(&p.b, -5)
	intrinsics.atomic_store_explicit(&p.h, -0x1234, .Release)
	intrinsics.atomic_store_explicit(&p.w, -0x1234_5678, .Relaxed)

	sum := int(intrinsics.atomic_load(&p.b))
	sum += int(intrinsics.atomic_load_explicit(&p.h, .Acquire)) * 3
	sum += int(intrinsics.atomic_load_explicit(&p.w, .Relaxed)) * 5

	old, ok := intrinsics.atomic_compare_exchange_strong(&p.b, -5, -0x80)
	sum += int(old) * 7 + int(ok) * 11
	old2, ok2 := intrinsics.atomic_compare_exchange_strong_explicit(&p.h, -0x1234, 0x7fff, .Acquire, .Acquire)
	sum += int(old2) * 13 + int(ok2) * 17
	old3, ok3 := intrinsics.atomic_compare_exchange_strong(&p.h, -0x1234, 0)
	sum += int(old3) * 19 + int(ok3) * 23

	sum += int(intrinsics.atomic_add(&p.b, -1)) * 29
	sum += int(intrinsics.atomic_exchange_explicit(&p.h, -1, .Release)) * 31
	sum += int(intrinsics.atomic_sub(&p.w, 0x7fff_ffff))

	back := 2
	tail := ([^]u32)(&p.q[3])
	intrinsics.atomic_store(&tail[-back], 0xdead)
	sum += int(intrinsics.atomic_add(&tail[1 - back], 0x10))
	sum += int(intrinsics.atomic_load(&tail[-back]))

	return sum + int(p.b) + int(p.h) + int(p.w) + int(p.pad) + int(p.q[1]) + int(p.q[2])
}
`,
`
package main

@(thread_local) counter: u32
@(thread_local) wide: u64
@(thread_local) small: u8
@(thread_local) half: i16
@(thread_local) slots: [8]u16

bump :: proc(p: ^u32, by: u32) {
	p^ += by
}

main :: proc() -> int {
	wide = 0x1122_3344_5566_7788
	small = 0x7f
	half = -0x1234
	for i in 0 ..< 8 {
		slots[i] = u16(i * 3)
		counter += u32(i)
	}
	bump(&counter, 0x10)
	idx := int(counter) % 8
	p := &slots[idx]
	p^ += 0x100
	small += 1
	half -= 1
	wide ~= 0xff
	return int(counter) + int(slots[idx]) + int(small) + int(half) + int(wide & 0xffff)
}
`,
`
package main

Acc :: struct {
	sum:   i64,
	count: i32,
	flag:  bool,
}

@(thread_local) acc: Acc
@(thread_local) seen: [32]i32
@(static) plain: Acc

record :: proc(a: ^Acc, v: i64) {
	a.sum += v
	a.count += 1
}

main :: proc() -> int {
	acc.sum = -5
	for i in 0 ..< 32 {
		seen[(i * 7) % 32] += i32(i)
		record(&acc, i64(i))
		record(&plain, 1)
		if acc.sum > 100 do acc.flag = true
	}
	total := acc.sum + i64(acc.count) + plain.sum
	for i in 0 ..< 32 do total += i64(seen[i]) * i64(i)
	if acc.flag do total += 0x1000
	return int(total % 0xffff)
}
`,
`
package main

@(static) g8: i8
@(static) g16: u16
@(static) g32: i32
@(static) g64: u64
@(static) gf32: f32
@(static) gf64: f64

main :: proc() -> int {
	a8: u8
	a16: i16
	a32: u32
	a64: i64
	af32: f32
	af64: f64
	ab: bool

	intrinsics.volatile_store(&a8, 0xa5)
	intrinsics.volatile_store(&a16, -0x1234)
	intrinsics.volatile_store(&a32, 0xdead_beef)
	intrinsics.volatile_store(&a64, -0x0123_4567_89ab_cdef)
	intrinsics.volatile_store(&af32, 1.5)
	intrinsics.volatile_store(&af64, -2.25)
	intrinsics.volatile_store(&ab, true)
	intrinsics.volatile_store(&g8, -0x5a)
	intrinsics.volatile_store(&g16, 0xbeef)
	intrinsics.volatile_store(&g32, -0x7654_3210)
	intrinsics.volatile_store(&g64, 0xfedc_ba98_7654_3210)
	intrinsics.volatile_store(&gf32, 0.75)
	intrinsics.volatile_store(&gf64, 1e10)

	sum := i64(intrinsics.volatile_load(&a8))
	sum += i64(intrinsics.volatile_load(&a16))
	sum += i64(intrinsics.volatile_load(&a32))
	sum ~= intrinsics.volatile_load(&a64)
	sum += i64(intrinsics.volatile_load(&af32) * 4)
	sum += i64(intrinsics.volatile_load(&af64) * 4)
	if intrinsics.volatile_load(&ab) do sum += 0x100
	sum += i64(intrinsics.volatile_load(&g8)) << 8
	sum += i64(intrinsics.volatile_load(&g16)) << 4
	sum += i64(intrinsics.volatile_load(&g32))
	sum ~= i64(intrinsics.volatile_load(&g64))
	sum += i64(intrinsics.volatile_load(&gf32) * 8)
	sum += i64(intrinsics.volatile_load(&gf64) / 1e6)
	return int(sum % 0xffff_fff1)
}
`,
`
package main

@(static) port: u32
@(static) wide: u64

main :: proc() -> int {
	intrinsics.volatile_store(&port, 1)
	intrinsics.volatile_store(&port, 2)
	intrinsics.volatile_store(&port, 3)
	a := intrinsics.volatile_load(&port)
	b := intrinsics.volatile_load(&port)
	c := intrinsics.volatile_load(&port)

	x: u16 = 7
	intrinsics.volatile_store(&x, 8)
	intrinsics.volatile_store(&x, 8)
	d := intrinsics.volatile_load(&x)
	e := intrinsics.volatile_load(&x)

	intrinsics.volatile_store(&wide, 0x1111_2222_3333_4444)
	_ = intrinsics.volatile_load(&wide)
	intrinsics.volatile_store(&wide, 0x5555_6666_7777_8888)
	f := intrinsics.volatile_load(&wide)
	return int(a + b * 3 + c * 5) + int(d) * int(e) + int(f >> 48)
}
`,
`
package main

@(static) counter: int

main :: proc() -> int {
	buf: [16]u32
	sum: u32
	for i in 0 ..< len(buf) {
		intrinsics.volatile_store(&buf[i], u32(i) * 3 + 1)
		sum += intrinsics.volatile_load(&buf[i])
	}

	for _ in 0 ..< 10 {
		intrinsics.volatile_store(&counter, intrinsics.volatile_load(&counter) + 2)
	}

	poll := 0
	for i in 0 ..< 8 {
		poll += int(intrinsics.volatile_load(&buf[3]))
		if i == 5 do intrinsics.volatile_store(&buf[3], 100)
	}

	return int(sum) + counter * 0x100 + poll * 0x10000
}
`,
`
package main

@(static) sink: i64

main :: proc() -> int {
	a: [17]u8
	for i in 0 ..< len(a) do a[i] = u8(i + 1)
	sum := 0
	for i in 0 ..< 16 {
		a[i] = 0
		sum += int(intrinsics.volatile_load(&a[i + 1]))
	}

	b: [9]i64
	for i in 0 ..< len(b) do b[i] = i64(i) * 0x10
	for i in 0 ..< 8 {
		b[i] = 0
		intrinsics.volatile_store(&sink, intrinsics.volatile_load(&sink) + b[i + 1])
	}

	c: [9]u32
	d: [9]u32
	for i in 0 ..< len(d) do d[i] = u32(i) + 0x40
	for i in 0 ..< 8 {
		c[i] = d[i]
		intrinsics.volatile_store(&d[i + 1], c[i] + 1)
	}
	return sum + int(sink) * 0x100 + int(c[7]) * 0x10000
}
`,
`
package main

Regs :: struct {
	ctrl:   u8,
	status: i16,
	data:   u32,
	addr:   uintptr,
	scale:  f32,
	acc:    f64,
}

Bank :: struct {
	regs: [3]Regs,
	tag:  i8,
}

poke :: proc(r: ^Regs, v: u32) {
	intrinsics.volatile_store(&r.ctrl, u8(v))
	intrinsics.volatile_store(&r.status, i16(v) - 0x100)
	intrinsics.volatile_store(&r.data, v * 0x10001)
	intrinsics.volatile_store(&r.addr, uintptr(v) << 32)
	intrinsics.volatile_store(&r.scale, f32(v) * 0.5)
	intrinsics.volatile_store(&r.acc, f64(v) + 0.25)
}

peek :: proc(r: ^Regs) -> u64 {
	s := u64(intrinsics.volatile_load(&r.ctrl))
	s += u64(i64(intrinsics.volatile_load(&r.status)))
	s ~= u64(intrinsics.volatile_load(&r.data))
	s += u64(intrinsics.volatile_load(&r.addr)) >> 16
	s += u64(intrinsics.volatile_load(&r.scale) * 2)
	s += u64(intrinsics.volatile_load(&r.acc) * 4)
	return s
}

main :: proc() -> int {
	bank: Bank
	for i in 0 ..< len(bank.regs) {
		poke(&bank.regs[i], u32(i) * 0x31 + 7)
	}
	intrinsics.volatile_store(&bank.tag, -3)

	p := &bank.regs[1]
	pp := &p
	intrinsics.volatile_store(&pp^.data, 0xcafe)

	total: u64
	for i in 0 ..< len(bank.regs) do total += peek(&bank.regs[i])

	s := bank.regs[:]
	idx := len(s) - 1
	intrinsics.volatile_store(&s[idx].ctrl, intrinsics.volatile_load(&s[0].ctrl) + 1)
	total += u64(s[idx].ctrl)
	total += u64(i64(intrinsics.volatile_load(&bank.tag)))

	q := intrinsics.volatile_load(pp)
	total += u64(intrinsics.volatile_load(&q.data))
	return int(total % 0xffff_fff1)
}
`,
`
package main

main :: proc() -> int {
	x: int = 1
	intrinsics.volatile_store(&x, 2)
	a := x

	x = 7
	b := intrinsics.volatile_load(&x)

	x = 10
	c := intrinsics.volatile_load(&x)
	x = 11
	d := x

	arr: [4]u16
	arr[1] = 0x10
	intrinsics.volatile_store(&arr[1], 0x20)
	arr[2] = arr[1] + 1
	intrinsics.volatile_store(&arr[3], arr[2])
	arr[1] = 5
	e := intrinsics.volatile_load(&arr[3]) + intrinsics.volatile_load(&arr[1])

	y: u32 = 0xff
	p := &y
	p^ = 0x100
	intrinsics.volatile_store(p, p^ + 1)
	p^ += 1
	f := intrinsics.volatile_load(&y)
	return a + b * 0x10 + c * 0x100 + d * 0x1000 + int(e) * 0x10000 + int(f) * 0x1000000
}
`,
`
package main

@(static) hits: int

touch :: proc(p: ^int, enabled: bool) -> int {
	if enabled {
		return intrinsics.volatile_load(p)
	}
	return -1
}

main :: proc() -> int {
	x := 41
	sum := touch(&x, true)
	sum += touch(nil, false)
	q: ^int
	if sum > 100 do q = &x
	for i in 0 ..< 4 {
		if q != nil do intrinsics.volatile_store(q, i)
		if i % 2 == 0 do intrinsics.volatile_store(&hits, intrinsics.volatile_load(&hits) + 1)
	}
	return sum + hits * 0x100 + x * 0x10000
}
`,
`
package main

check :: proc(x: u16, y: u8, z: i8, big: int) -> int {
	w := int(x)
	r := 0
	if w >= 0 do r += 1
	if 0 <= w do r += 2
	if uint(w) < 0x1_0000 do r += 4
	if int(y) <= 0xff do r += 8
	if i32(z) >= -0x80 && i32(z) < 0x80 do r += 0x10
	if u32(u8(z)) <= 0xff do r += 0x20
	if u32(z) > 0x7f do r += 0x40
	if u16(big) == 0x1234 do r += 0x80
	if i16(i8(big)) < 0 do r += 0x100
	return r + w + int(y)
}

main :: proc() -> int {
	@(static) xs := [3]u16{0, 0x7fff, 0xffff}
	@(static) zs := [3]i8{-0x80, -1, 0x7f}
	r := 0
	for i in 0 ..< 3 {
		r = r * 7 + check(xs[i], u8(xs[i] >> 4), zs[i], 0x5_1234 + int(zs[i]))
	}
	return r % 0xffff
}
`,
`
package main

run :: proc(p: ^[8]int, n: int) -> int {
	y0 := n - p[0]
	y1 := n - p[1]
	y2 := n - p[2]
	y3 := n - p[3]
	y4 := n - p[4]
	y5 := n - p[5]
	y6 := n - p[6]
	y7 := n - p[7]
	a, b, c, d, e, f, g, h: int = 1, 2, 3, 4, 5, 6, 7, 8
	for it in 0 ..< n {
		p[it & 7] = it * 0x100
		a = a * 3 + y0
		b = b * 5 + a + y1
		c = c * 7 + b + y2
		d = d * 3 + c + y3
		e = e * 5 + d + y4
		f = f * 7 + e + y5
		g = g * 3 + f + y6
		h = h * 5 + g + y7
	}
	return a ~ b ~ c ~ d ~ e ~ f ~ g ~ h
}

main :: proc() -> int {
	@(static) arr: [8]int
	for i in 0 ..< 8 do arr[i] = i * 0x11 + 3
	return run(&arr, 11) & 0x7f
}
`,
`
package main

main :: proc() -> int {
	a: [8]u16 = {0x102, 0x201, 0x102, 0x102, 0x7, 0x102, 0x0, 0x302}
	n: u16 = 0x102
	v := transmute(#simd[8]u16)a
	m := intrinsics.simd_lanes_eq(v, (#simd[8]u16)(n))
	return int(transmute(u8)intrinsics.simd_extract_lsbs(m))
}
`,
`
package main

main :: proc() -> int {
	a: [4]u32 = {0x10002, 0x20002, 0x10002, 0x10003}
	n: u32 = 0x10002
	v := transmute(#simd[4]u32)a
	m := intrinsics.simd_lanes_eq(v, (#simd[4]u32)(n))
	return int(transmute(u8)intrinsics.simd_extract_lsbs(m))
}
`,
`
package main

main :: proc() -> int {
	a: [2]u64 = {0x1_0000_0002, 0x2_0000_0002}
	b: [2]u64 = {0x2_0000_0002, 0x2_0000_0002}
	m := intrinsics.simd_lanes_eq(transmute(#simd[2]u64)a, transmute(#simd[2]u64)b)
	return int(transmute(u8)intrinsics.simd_extract_lsbs(m))
}
`,
`
package main

main :: proc() -> int {
	a: [16]u8 = {1, 2, 1, 9, 9, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0}
	m := intrinsics.simd_lanes_eq(transmute(#simd[16]u8)a, (#simd[16]u8)(1))
	words := int(transmute(u8)intrinsics.simd_extract_lsbs(transmute(#simd[8]u16)m))
	dwords := int(transmute(u8)intrinsics.simd_extract_lsbs(transmute(#simd[4]u32)m))
	return words + dwords * 0x100
}
`,
`
package main

V :: #simd[16]u8

S :: struct {
	pad: u8,
	a:   [16]u8,
	b:   [16]u8,
}

run :: proc(s: ^S) -> int {
	x := transmute(V)s.a
	y := transmute(V)s.b
	z := x + y
	w := z ~ x
	m := intrinsics.simd_lanes_eq(z, (V)(0x10))
	r := int(transmute(u16)intrinsics.simd_extract_lsbs(m))
	r = r * 0x100 + int(intrinsics.simd_reduce_add_bisect(z))
	r = r * 0x100 + int(intrinsics.simd_reduce_add_bisect(w))
	return r
}

main :: proc() -> int {
	s: S
	for i in 0 ..< 16 {
		s.a[i] = u8(i)
		s.b[i] = u8(i * 3)
	}
	return run(&s)
}
`,
`
package main

mix :: proc(p, q, r: ^u64) {
	x := p^
	r^ = x
	q^ = intrinsics.fixed_point_mul(x, 0xabcc77118461cefd, 64)
}

main :: proc() -> int {
	vals := [3]u64{0x5543df729c000, 0x1234_5678_9abc, 0xffff_ffff_ffff}
	r := 0
	for &v in vals {
		h, c: u64
		mix(&v, &h, &c)
		r = r * 31 + int(h & 0xffff) + int(c & 0xff)
	}
	return r
}
`,
`#load("../fuzz/crashes/0092546c2ab7b49f.odin")`,
`#load("../fuzz/crashes/00f1be4a1ea4c499.odin")`,
`#load("../fuzz/crashes/0203aad88c140351.odin")`,
`#load("../fuzz/crashes/020e7d7b509381a0.odin")`,
`#load("../fuzz/crashes/02673e56f2159a4e.odin")`,
`#load("../fuzz/crashes/0300bc5a94ebd3af.odin")`,
`#load("../fuzz/crashes/044a9f73f8db9d13.odin")`,
`#load("../fuzz/crashes/048509bec2ef3bb9.odin")`,
`#load("../fuzz/crashes/0639bf08564343ff.odin")`,
`#load("../fuzz/crashes/068fc5df76c88f61.odin")`,
`#load("../fuzz/crashes/069a251c71fc3043.odin")`,
`#load("../fuzz/crashes/0721e65acd7c7baa.odin")`,
`#load("../fuzz/crashes/076e66b03bf6584e.odin")`,
`#load("../fuzz/crashes/081d97c336cd27bb.odin")`,
`#load("../fuzz/crashes/088773ea2bbe5965.odin")`,
`#load("../fuzz/crashes/088bf8698eb2da5a.odin")`,
`#load("../fuzz/crashes/08960d11e8c26acb.odin")`,
`#load("../fuzz/crashes/09a19b37d950fc2e.odin")`,
`#load("../fuzz/crashes/0a3c7f02d65f8033.odin")`,
`#load("../fuzz/crashes/0c008bb460b13098.odin")`,
`#load("../fuzz/crashes/0c29003c756e499f.odin")`,
`#load("../fuzz/crashes/0da73fc427a77604.odin")`,
`#load("../fuzz/crashes/0e1349de81e29ee5.odin")`,
`#load("../fuzz/crashes/0e663438dc44ecbf.odin")`,
`#load("../fuzz/crashes/0e9da6ef50b197b9.odin")`,
`#load("../fuzz/crashes/0f85d4dd001b9431.odin")`,
`#load("../fuzz/crashes/0fb906ca568cdee0.odin")`,
`#load("../fuzz/crashes/0fd938d1b418c758.odin")`,
`#load("../fuzz/crashes/1128e8299edbd793.odin")`,
`#load("../fuzz/crashes/1165d2dfb8a513a3.odin")`,
`#load("../fuzz/crashes/126b4ef223591fc9.odin")`,
`#load("../fuzz/crashes/12a994b2014ac1cd.odin")`,
`#load("../fuzz/crashes/138174df7dd90a57.odin")`,
`#load("../fuzz/crashes/13b6eff7bae728c5.odin")`,
`#load("../fuzz/crashes/143ba6c4d15b7e71.odin")`,
`#load("../fuzz/crashes/15731d5e0aec9b44.odin")`,
`#load("../fuzz/crashes/15d35511bb00b118.odin")`,
`#load("../fuzz/crashes/16007f507fa7313c.odin")`,
`#load("../fuzz/crashes/1618cdf5939ed310.odin")`,
`#load("../fuzz/crashes/1855af8e09d37924.odin")`,
`#load("../fuzz/crashes/19ed1211a3af552b.odin")`,
`#load("../fuzz/crashes/1a283fe9c6771942.odin")`,
`#load("../fuzz/crashes/1a78995eb6d569de.odin")`,
`#load("../fuzz/crashes/1b73310311298bd7.odin")`,
`#load("../fuzz/crashes/1b80b8ed7c18cc63.odin")`,
`#load("../fuzz/crashes/1b9796c125f9c23c.odin")`,
`#load("../fuzz/crashes/1b990e07ea5f40a9.odin")`,
`#load("../fuzz/crashes/1c0d080360e500fa.odin")`,
`#load("../fuzz/crashes/1c6e8391c36411bb.odin")`,
`#load("../fuzz/crashes/1d2d301480f63b51.odin")`,
`#load("../fuzz/crashes/1db67484c727f010.odin")`,
`#load("../fuzz/crashes/1e13b7033be8b60d.odin")`,
`#load("../fuzz/crashes/1e92fe38344efb51.odin")`,
`#load("../fuzz/crashes/1eacbfeb5cf75727.odin")`,
`#load("../fuzz/crashes/1ee069b9a37f28bd.odin")`,
`#load("../fuzz/crashes/1fb209daadec6826.odin")`,
`#load("../fuzz/crashes/1fc74b88d64644e5.odin")`,
`#load("../fuzz/crashes/2117fcce8bd2b93a.odin")`,
`#load("../fuzz/crashes/217a98acdaee5a33.odin")`,
`#load("../fuzz/crashes/21e7b1c4e9fe9be9.odin")`,
`#load("../fuzz/crashes/21ef248e190e758a.odin")`,
`#load("../fuzz/crashes/22a8cf775f123a89.odin")`,
`#load("../fuzz/crashes/230f522f6aecda3f.odin")`,
`#load("../fuzz/crashes/23110c58f5712061.odin")`,
`#load("../fuzz/crashes/239d268ed3d47b00.odin")`,
`#load("../fuzz/crashes/2445bb70534299d3.odin")`,
`#load("../fuzz/crashes/249b0ac791d5b057.odin")`,
`#load("../fuzz/crashes/249ce1e746c14e61.odin")`,
`#load("../fuzz/crashes/24b8480a09b4802d.odin")`,
`#load("../fuzz/crashes/25e5f177ed580c1e.odin")`,
`#load("../fuzz/crashes/26dcbdc912b96b8c.odin")`,
`#load("../fuzz/crashes/27dd55a810f5fd1a.odin")`,
`#load("../fuzz/crashes/280ceaf20119fbbe.odin")`,
`#load("../fuzz/crashes/28bb3ccdb42d53f4.odin")`,
`#load("../fuzz/crashes/2915d05b950657f9.odin")`,
`#load("../fuzz/crashes/29fba7ecfb5edbb4.odin")`,
`#load("../fuzz/crashes/2af086ae67895e5b.odin")`,
`#load("../fuzz/crashes/2b03b533ea8e11c3.odin")`,
`#load("../fuzz/crashes/2bb8196a143d300d.odin")`,
`#load("../fuzz/crashes/2bbac7f57028c127.odin")`,
`#load("../fuzz/crashes/2c701dbd10c82f30.odin")`,
`#load("../fuzz/crashes/2d70765ec813fbda.odin")`,
`#load("../fuzz/crashes/2d92e1c8947b7ef5.odin")`,
`#load("../fuzz/crashes/2ddb05ec4c680ea0.odin")`,
`#load("../fuzz/crashes/2e17ddfd8d478784.odin")`,
`#load("../fuzz/crashes/2fad23e9030f5586.odin")`,
`#load("../fuzz/crashes/30ca0993dc9f6db2.odin")`,
`#load("../fuzz/crashes/326fadd3736dc694.odin")`,
`#load("../fuzz/crashes/35306c83802798aa.odin")`,
`#load("../fuzz/crashes/3694d612238b7386.odin")`,
`#load("../fuzz/crashes/3695c625229fd001.odin")`,
`#load("../fuzz/crashes/3803231e08409fc2.odin")`,
`#load("../fuzz/crashes/381d75b8095cc524.odin")`,
`#load("../fuzz/crashes/38a20d655454e587.odin")`,
`#load("../fuzz/crashes/38ba14359fb7afac.odin")`,
`#load("../fuzz/crashes/38fe5865904d7b82.odin")`,
`#load("../fuzz/crashes/39c4666c970103c1.odin")`,
`#load("../fuzz/crashes/3a7d87cfa469724c.odin")`,
`#load("../fuzz/crashes/3adeef555cffaa37.odin")`,
`#load("../fuzz/crashes/3af9528b9ce7cb0b.odin")`,
`#load("../fuzz/crashes/3b58882c836ff6fb.odin")`,
`#load("../fuzz/crashes/3c4e76e6f0f02506.odin")`,
`#load("../fuzz/crashes/3d4d5dfc9cdf482e.odin")`,
`#load("../fuzz/crashes/3d64d7eb5f6b9335.odin")`,
`#load("../fuzz/crashes/3d770803ed79939d.odin")`,
`#load("../fuzz/crashes/3e3050d7cd2b15e9.odin")`,
`#load("../fuzz/crashes/3edba3e2b0bc9681.odin")`,
`#load("../fuzz/crashes/3f7c88eb2c7a7fd8.odin")`,
`#load("../fuzz/crashes/3fd1d1e8d47643ac.odin")`,
`#load("../fuzz/crashes/405a628c1c0b8ed6.odin")`,
`#load("../fuzz/crashes/40affc6de18ecd36.odin")`,
`#load("../fuzz/crashes/40bd31b0c24b08fc.odin")`,
`#load("../fuzz/crashes/417892a93d85da25.odin")`,
`#load("../fuzz/crashes/41e6d69d11160a54.odin")`,
`#load("../fuzz/crashes/4218fb108a4b7066.odin")`,
`#load("../fuzz/crashes/42d391c83249c4b5.odin")`,
`#load("../fuzz/crashes/44e67e02ec76d835.odin")`,
`#load("../fuzz/crashes/452be132408e7ca3.odin")`,
`#load("../fuzz/crashes/45304486798098df.odin")`,
`#load("../fuzz/crashes/4575111653a305f0.odin")`,
`#load("../fuzz/crashes/460039c96c6a5c7f.odin")`,
`#load("../fuzz/crashes/460659a4dfc0f365.odin")`,
`#load("../fuzz/crashes/470207f2655715f6.odin")`,
`#load("../fuzz/crashes/48764a68702cdeef.odin")`,
`#load("../fuzz/crashes/491a3ef3d1338b50.odin")`,
`#load("../fuzz/crashes/492be58db3d27ba4.odin")`,
`#load("../fuzz/crashes/4a34eeedb271c985.odin")`,
`#load("../fuzz/crashes/4afc2a59d454f384.odin")`,
`#load("../fuzz/crashes/4b0077f8373bf5f2.odin")`,
`#load("../fuzz/crashes/4b032e8fba38315b.odin")`,
`#load("../fuzz/crashes/4b6164d028fc95ee.odin")`,
`#load("../fuzz/crashes/4b64ac357600a6c9.odin")`,
`#load("../fuzz/crashes/4bb848413363b221.odin")`,
`#load("../fuzz/crashes/4c3f41acb4d28e26.odin")`,
`#load("../fuzz/crashes/4c97ce05daec0e0b.odin")`,
`#load("../fuzz/crashes/4cd81617d34c8bbd.odin")`,
`#load("../fuzz/crashes/4d66871ae5ce9558.odin")`,
`#load("../fuzz/crashes/4e86264ac19ef2fc.odin")`,
`#load("../fuzz/crashes/4ea5de0da090777d.odin")`,
`#load("../fuzz/crashes/4eb78b4440de8e76.odin")`,
`#load("../fuzz/crashes/4efb0edab9b1cfe1.odin")`,
`#load("../fuzz/crashes/4ff67888e732768d.odin")`,
`#load("../fuzz/crashes/50993f42196b8123.odin")`,
`#load("../fuzz/crashes/517bc3714f1680fd.odin")`,
`#load("../fuzz/crashes/545f27c8e429b07a.odin")`,
`#load("../fuzz/crashes/548b0b164a585630.odin")`,
`#load("../fuzz/crashes/54ef1e094482dea3.odin")`,
`#load("../fuzz/crashes/5548ff415bcc962a.odin")`,
`#load("../fuzz/crashes/5550031bfa15fd73.odin")`,
`#load("../fuzz/crashes/55c5b58651ebdb08.odin")`,
`#load("../fuzz/crashes/56c9b37c378020c3.odin")`,
`#load("../fuzz/crashes/57ed050ce842d3d9.odin")`,
`#load("../fuzz/crashes/58138253e0fbcf01.odin")`,
`#load("../fuzz/crashes/583bdae3ebb07ccb.odin")`,
`#load("../fuzz/crashes/592d96053ad2bcae.odin")`,
`#load("../fuzz/crashes/5a3cc60282a7ceb7.odin")`,
`#load("../fuzz/crashes/5aaf244ff7ba6a61.odin")`,
`#load("../fuzz/crashes/5adc0761d1b5d5fb.odin")`,
`#load("../fuzz/crashes/5bb5d90d19412b98.odin")`,
`#load("../fuzz/crashes/5c2db720e498b777.odin")`,
`#load("../fuzz/crashes/5cddd212dc714a98.odin")`,
`#load("../fuzz/crashes/5e66f501c1ca8a38.odin")`,
`#load("../fuzz/crashes/5e827ebb0a4fb9ae.odin")`,
`#load("../fuzz/crashes/5f84cbf2490ef96d.odin")`,
`#load("../fuzz/crashes/5f99aa3ed1eca8d7.odin")`,
`#load("../fuzz/crashes/5fbd68babed33315.odin")`,
`#load("../fuzz/crashes/5fc14a55ff58a080.odin")`,
`#load("../fuzz/crashes/6069c4c3375a242b.odin")`,
`#load("../fuzz/crashes/60c0f6e637d06ea6.odin")`,
`#load("../fuzz/crashes/6134f434691cc1de.odin")`,
`#load("../fuzz/crashes/61b129a0f6184749.odin")`,
`#load("../fuzz/crashes/63ec86085f114052.odin")`,
`#load("../fuzz/crashes/63f5f663b19dc6bd.odin")`,
`#load("../fuzz/crashes/642e1fe1201fdefd.odin")`,
`#load("../fuzz/crashes/64c42df6eb6c1d9a.odin")`,
`#load("../fuzz/crashes/67370eada956f876.odin")`,
`#load("../fuzz/crashes/6804b64ee0c79299.odin")`,
`#load("../fuzz/crashes/6a0f4bdd81a92b71.odin")`,
`#load("../fuzz/crashes/6b88fb018f1555d4.odin")`,
`#load("../fuzz/crashes/6bf96799eae2e2ff.odin")`,
`#load("../fuzz/crashes/6ca1dc1325565c32.odin")`,
`#load("../fuzz/crashes/6cc8d6b79cdf929b.odin")`,
`#load("../fuzz/crashes/6d45aa83b67e183f.odin")`,
`#load("../fuzz/crashes/6e095db8e71d7dae.odin")`,
`#load("../fuzz/crashes/6f0a1ecc7b3b8fc9.odin")`,
`#load("../fuzz/crashes/6fead3d00de19a0c.odin")`,
`#load("../fuzz/crashes/706e77973e3c3dec.odin")`,
`#load("../fuzz/crashes/707fcf00cb971bba.odin")`,
`#load("../fuzz/crashes/71c25f004d4563d6.odin")`,
`#load("../fuzz/crashes/722c698b882de32e.odin")`,
`#load("../fuzz/crashes/72473105c3e4c555.odin")`,
`#load("../fuzz/crashes/725439d16b44056b.odin")`,
`#load("../fuzz/crashes/735d851c185d40c5.odin")`,
`#load("../fuzz/crashes/74cc6ac359dd6458.odin")`,
`#load("../fuzz/crashes/77a7dc0e448981bf.odin")`,
`#load("../fuzz/crashes/78605c532de962b3.odin")`,
`#load("../fuzz/crashes/7927dc0a94ee3164.odin")`,
`#load("../fuzz/crashes/7944b1e820d86ce9.odin")`,
`#load("../fuzz/crashes/7b636e7734c2b4a2.odin")`,
`#load("../fuzz/crashes/7c273592f5d50f65.odin")`,
`#load("../fuzz/crashes/7c6463154d91a3b4.odin")`,
`#load("../fuzz/crashes/7d7901ea81980500.odin")`,
`#load("../fuzz/crashes/7dc40d58a2522572.odin")`,
`#load("../fuzz/crashes/7e0442e8e9b88ece.odin")`,
`#load("../fuzz/crashes/7e843b94a774720d.odin")`,
`#load("../fuzz/crashes/7f4cce536a7a51ce.odin")`,
`#load("../fuzz/crashes/80042fa7ee761fda.odin")`,
`#load("../fuzz/crashes/8009e3779fb87e3c.odin")`,
`#load("../fuzz/crashes/80c6049b0e0e7895.odin")`,
`#load("../fuzz/crashes/8507b15ab03cecb7.odin")`,
`#load("../fuzz/crashes/8568bca44b2b44e9.odin")`,
`#load("../fuzz/crashes/870fd24112b967b3.odin")`,
`#load("../fuzz/crashes/87665ff3ff8f1443.odin")`,
`#load("../fuzz/crashes/89eff21a6ad4b645.odin")`,
`#load("../fuzz/crashes/8aa863b2e1d9d59b.odin")`,
`#load("../fuzz/crashes/8accac92a8efcb8b.odin")`,
`#load("../fuzz/crashes/8af43123f3b798a0.odin")`,
`#load("../fuzz/crashes/8b66bf9a2399ad32.odin")`,
`#load("../fuzz/crashes/8c20a31d0c96cf4c.odin")`,
`#load("../fuzz/crashes/8c9085f0b8f40963.odin")`,
`#load("../fuzz/crashes/8ce7fcfddfd1f168.odin")`,
`#load("../fuzz/crashes/8d02688eedadc9ba.odin")`,
`#load("../fuzz/crashes/8d645f424162a9b7.odin")`,
`#load("../fuzz/crashes/8da68f3f1084091f.odin")`,
`#load("../fuzz/crashes/8e7adf24c72ed700.odin")`,
`#load("../fuzz/crashes/8faeef21704268cf.odin")`,
`#load("../fuzz/crashes/90b77c99055ea7b3.odin")`,
`#load("../fuzz/crashes/90fa93de6d007eb3.odin")`,
`#load("../fuzz/crashes/9115484d44c722df.odin")`,
`#load("../fuzz/crashes/917e1314776fedd6.odin")`,
`#load("../fuzz/crashes/91d990f04a81e2e8.odin")`,
`#load("../fuzz/crashes/924e995f1998bc23.odin")`,
`#load("../fuzz/crashes/9282598c7f5c620e.odin")`,
`#load("../fuzz/crashes/92a52a9658d2196c.odin")`,
`#load("../fuzz/crashes/93a52c762ce83861.odin")`,
`#load("../fuzz/crashes/93e30f0e59337a33.odin")`,
`#load("../fuzz/crashes/9488f608cdc5b1e4.odin")`,
`#load("../fuzz/crashes/95726bd66f2aec21.odin")`,
`#load("../fuzz/crashes/95c899471dc3037f.odin")`,
`#load("../fuzz/crashes/96a3c1d927d6ee5e.odin")`,
`#load("../fuzz/crashes/974a8f7be9387890.odin")`,
`#load("../fuzz/crashes/98f10333f52e869d.odin")`,
`#load("../fuzz/crashes/98fe50aa29548290.odin")`,
`#load("../fuzz/crashes/994094487cc5227c.odin")`,
`#load("../fuzz/crashes/99b020bebb52f46d.odin")`,
`#load("../fuzz/crashes/9a1c839e37124141.odin")`,
`#load("../fuzz/crashes/9b04148563c8200c.odin")`,
`#load("../fuzz/crashes/9b8f5b72fd34bd97.odin")`,
`#load("../fuzz/crashes/9b9b678b75d388b3.odin")`,
`#load("../fuzz/crashes/9bd189c149839efe.odin")`,
`#load("../fuzz/crashes/9d123cf5a99514de.odin")`,
`#load("../fuzz/crashes/9d4d5f4f78d0a648.odin")`,
`#load("../fuzz/crashes/9dccdd62c52fbeae.odin")`,
`#load("../fuzz/crashes/9e263e94b816795e.odin")`,
`#load("../fuzz/crashes/9f4f60810b1bac5d.odin")`,
`#load("../fuzz/crashes/9f9194380b1709b8.odin")`,
`#load("../fuzz/crashes/a06e8fdabab09abd.odin")`,
`#load("../fuzz/crashes/a20e3d48f26e9c2c.odin")`,
`#load("../fuzz/crashes/a2d0e3e918825b8f.odin")`,
`#load("../fuzz/crashes/a36ac16665f69210.odin")`,
`#load("../fuzz/crashes/a3ef5ed25b542d9c.odin")`,
`#load("../fuzz/crashes/a55313ed17ebaee2.odin")`,
`#load("../fuzz/crashes/a727fc8ea03e906c.odin")`,
`#load("../fuzz/crashes/a73fcadf68c872c6.odin")`,
`#load("../fuzz/crashes/a9422986dd614f75.odin")`,
`#load("../fuzz/crashes/ac2b7b7753b87469.odin")`,
`#load("../fuzz/crashes/ac38b2453f627b36.odin")`,
`#load("../fuzz/crashes/acc2e4aa72367b6e.odin")`,
`#load("../fuzz/crashes/acde951ece530f20.odin")`,
`#load("../fuzz/crashes/ad74c3dace87a3f5.odin")`,
`#load("../fuzz/crashes/aedab8f30ffabea7.odin")`,
`#load("../fuzz/crashes/af5db22cd162f162.odin")`,
`#load("../fuzz/crashes/b00d8f97d74ec39b.odin")`,
`#load("../fuzz/crashes/b043053bf06bec8d.odin")`,
`#load("../fuzz/crashes/b0ded71d46eaf18a.odin")`,
`#load("../fuzz/crashes/b13ce60d8c1c678d.odin")`,
`#load("../fuzz/crashes/b3cd0ca461d38b69.odin")`,
`#load("../fuzz/crashes/b449ed1a6d11d34e.odin")`,
`#load("../fuzz/crashes/b49cfe9645c11ec8.odin")`,
`#load("../fuzz/crashes/b52fafa9a9cd67ca.odin")`,
`#load("../fuzz/crashes/b73ac5f02a10fb25.odin")`,
`#load("../fuzz/crashes/b7b42a7bff3a01be.odin")`,
`#load("../fuzz/crashes/b866701a7cd788b6.odin")`,
`#load("../fuzz/crashes/b9eb46765a26b5e3.odin")`,
`#load("../fuzz/crashes/ba2f517f1932aa02.odin")`,
`#load("../fuzz/crashes/bad95fc637825862.odin")`,
`#load("../fuzz/crashes/bb0c9af0d8d881aa.odin")`,
`#load("../fuzz/crashes/bc04d4970fae3ee1.odin")`,
`#load("../fuzz/crashes/bc22ab2bb9993674.odin")`,
`#load("../fuzz/crashes/bcea93632dfba648.odin")`,
`#load("../fuzz/crashes/bd1fc6166433ba24.odin")`,
`#load("../fuzz/crashes/bd2b626142b501d2.odin")`,
`#load("../fuzz/crashes/bd3b43f3f2392971.odin")`,
`#load("../fuzz/crashes/bdde1d3fa0594177.odin")`,
`#load("../fuzz/crashes/be2975afc69253ad.odin")`,
`#load("../fuzz/crashes/bf4e22cd4d209240.odin")`,
`#load("../fuzz/crashes/c06dda413ce7ba25.odin")`,
`#load("../fuzz/crashes/c090b7953da1f4fb.odin")`,
`#load("../fuzz/crashes/c129c12d2884540a.odin")`,
`#load("../fuzz/crashes/c1e7b611bfd6fce8.odin")`,
`#load("../fuzz/crashes/c2e168b560def363.odin")`,
`#load("../fuzz/crashes/c3d7e368e0c8fcb1.odin")`,
`#load("../fuzz/crashes/c3ed70ba68c6b76a.odin")`,
`#load("../fuzz/crashes/c5c4f7e949792e16.odin")`,
`#load("../fuzz/crashes/c63bf3c83306196f.odin")`,
`#load("../fuzz/crashes/c711b1d5276e1be0.odin")`,
`#load("../fuzz/crashes/c767196d5f4fa9b5.odin")`,
`#load("../fuzz/crashes/c82a9a4e80e2cb24.odin")`,
`#load("../fuzz/crashes/c88b9c5155543d67.odin")`,
`#load("../fuzz/crashes/c8df2a6263c56e3d.odin")`,
`#load("../fuzz/crashes/c9a56471e2f6761e.odin")`,
`#load("../fuzz/crashes/c9ddac9381eb506c.odin")`,
`#load("../fuzz/crashes/cabc65bbec5e50c5.odin")`,
`#load("../fuzz/crashes/cb45d5fed93f0bf1.odin")`,
`#load("../fuzz/crashes/cb8dea2ed1fe4209.odin")`,
`#load("../fuzz/crashes/cce4ac5ccf91570e.odin")`,
`#load("../fuzz/crashes/cd1d4a2ac8aeaa43.odin")`,
`#load("../fuzz/crashes/cd38ccd3eec386e9.odin")`,
`#load("../fuzz/crashes/cd9e76ff5d4ccb08.odin")`,
`#load("../fuzz/crashes/cde1b58350dba290.odin")`,
`#load("../fuzz/crashes/ce5e146810c2a4eb.odin")`,
`#load("../fuzz/crashes/ce850b6fc6aa74f1.odin")`,
`#load("../fuzz/crashes/ce93d6680b2917fe.odin")`,
`#load("../fuzz/crashes/d0df1afc43f8f7ab.odin")`,
`#load("../fuzz/crashes/d1475af90d064241.odin")`,
`#load("../fuzz/crashes/d14a3c5e2154af44.odin")`,
`#load("../fuzz/crashes/d161160fa4c6303f.odin")`,
`#load("../fuzz/crashes/d164fd17ac21c8ea.odin")`,
`#load("../fuzz/crashes/d18ae924631ef2d6.odin")`,
`#load("../fuzz/crashes/d1c8b5078a5790a9.odin")`,
`#load("../fuzz/crashes/d2521611869c67b6.odin")`,
`#load("../fuzz/crashes/d28f2e934a0decea.odin")`,
`#load("../fuzz/crashes/d2c71f5cbd55aedd.odin")`,
`#load("../fuzz/crashes/d2daef927e060d10.odin")`,
`#load("../fuzz/crashes/d36b5f0a7fbd433f.odin")`,
`#load("../fuzz/crashes/d3fe01054a47d6e5.odin")`,
`#load("../fuzz/crashes/d47316af2a62c2db.odin")`,
`#load("../fuzz/crashes/d67bd4eb54293ee7.odin")`,
`#load("../fuzz/crashes/d6880499ad8ac698.odin")`,
`#load("../fuzz/crashes/d6ac7f3312a5dda3.odin")`,
`#load("../fuzz/crashes/d743f917c8cd795c.odin")`,
`#load("../fuzz/crashes/d784407fd6e86720.odin")`,
`#load("../fuzz/crashes/d9da63bf78d87fc8.odin")`,
`#load("../fuzz/crashes/da06348f37ddaaed.odin")`,
`#load("../fuzz/crashes/daf713e04d17a412.odin")`,
`#load("../fuzz/crashes/daf9a84b15161174.odin")`,
`#load("../fuzz/crashes/db8b5569a41bdb2f.odin")`,
`#load("../fuzz/crashes/de1f4c01961b4e38.odin")`,
`#load("../fuzz/crashes/de50705907fab825.odin")`,
`#load("../fuzz/crashes/de8dfc348cc54b01.odin")`,
`#load("../fuzz/crashes/ded5db472e604e9e.odin")`,
`#load("../fuzz/crashes/df1b699c04e1092b.odin")`,
`#load("../fuzz/crashes/dfe5b139345145eb.odin")`,
`#load("../fuzz/crashes/e0033262afdd1459.odin")`,
`#load("../fuzz/crashes/e09cf40d2f2ccca4.odin")`,
`#load("../fuzz/crashes/e16451be2c9f0469.odin")`,
`#load("../fuzz/crashes/e2cab6afc8c8c58a.odin")`,
`#load("../fuzz/crashes/e3579f2009d3104f.odin")`,
`#load("../fuzz/crashes/e4259a16e0a55908.odin")`,
`#load("../fuzz/crashes/e445d0cbe28cae4f.odin")`,
`#load("../fuzz/crashes/e4d8d1e9a7531ae0.odin")`,
`#load("../fuzz/crashes/e579f6cf891b7960.odin")`,
`#load("../fuzz/crashes/e661944b53b90a82.odin")`,
`#load("../fuzz/crashes/e6c46ad38d1a2e01.odin")`,
`#load("../fuzz/crashes/e727bac22e0958c3.odin")`,
`#load("../fuzz/crashes/e79e99ebe4f65338.odin")`,
`#load("../fuzz/crashes/e919bc00358b8fbc.odin")`,
`#load("../fuzz/crashes/ea16c567a4848a3c.odin")`,
`#load("../fuzz/crashes/eb8493aa056d6d56.odin")`,
`#load("../fuzz/crashes/ec9fd134c59b3d75.odin")`,
`#load("../fuzz/crashes/eea748a29c1ddeda.odin")`,
`#load("../fuzz/crashes/f0700017d0e6c576.odin")`,
`#load("../fuzz/crashes/f1cc9941ece725c4.odin")`,
`#load("../fuzz/crashes/f2c49606aabf7050.odin")`,
`#load("../fuzz/crashes/f2feb10670f573df.odin")`,
`#load("../fuzz/crashes/f3123c4720031b71.odin")`,
`#load("../fuzz/crashes/f39adef3b23bf31b.odin")`,
`#load("../fuzz/crashes/f4f60aff3b537bae.odin")`,
`#load("../fuzz/crashes/f4f7251704b1d446.odin")`,
`#load("../fuzz/crashes/f6968e0ce0abe6cd.odin")`,
`#load("../fuzz/crashes/f6b694f0aa08b5c5.odin")`,
`#load("../fuzz/crashes/f7bee4971d7a92b2.odin")`,
`#load("../fuzz/crashes/f7f5c532581bc10d.odin")`,
`#load("../fuzz/crashes/f80407ce532d78e3.odin")`,
`#load("../fuzz/crashes/f833b39a3f4dbf42.odin")`,
`#load("../fuzz/crashes/f86737812d889468.odin")`,
`#load("../fuzz/crashes/f9b02badc3fda32f.odin")`,
`#load("../fuzz/crashes/faad85b0d958695d.odin")`,
`#load("../fuzz/crashes/faf945356a4f65be.odin")`,
`#load("../fuzz/crashes/fb70e0058412a6b0.odin")`,
`#load("../fuzz/crashes/fbbd9582254d67ea.odin")`,
`#load("../fuzz/crashes/fc4d3b41b2747e89.odin")`,
`#load("../fuzz/crashes/fd36a89532b7151f.odin")`,
`#load("../fuzz/crashes/fdd8fed95438fd67.odin")`,
`#load("../fuzz/crashes/fe3ce23eb31cc8b0.odin")`,
`#load("../fuzz/crashes/ff337c38918e4111.odin")`,
`#load("../fuzz/crashes/ff353183407ba29c.odin")`,
`#load("../fuzz/crashes/ffd3458647088ce1.odin")`,
`#load("../fuzz/crashes/infinite_loop_mangling.odin")`,
`#load("../fuzz/crashes/regalloc_ioob.odin")`,
}
IS_FUZZ := []bool{
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
false,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
true,
}
for i in 0 ..< len(CODE) {run_test(nil, NAMES[i], CODE[i], 0, diff = false, no_run = IS_FUZZ[i] || NO_RUN)
}
}
}

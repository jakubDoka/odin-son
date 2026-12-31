# Tests

The file contains unit tests, this file is read by `odin run meta` and
turned into a unit test file. Hope you can infer what each test should look
like, making an example is too much for me.

#### simplest
```odin
package main

opt_level :: "none"

main :: proc() -> int {
	return 69
}
```

#### basic arithmetic
```odin
package main

opt_level :: "none"

main :: proc() -> int {
	return 1 + 2 * 3
}
```

#### comptime integer operations
```odin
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
```

#### comptime scalar conversions
```odin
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
```

#### comptime initializers
```odin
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
```

#### comptime when declarations
```odin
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
```

#### comptime top level when
```odin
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
```

#### comptime polymorphic when
```odin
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
```

#### comptime conditional expressions
```odin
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
```

#### comptime integer literal boundaries
```odin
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
```

#### fail comptime integer literal ranges
```odin
package main

SIGNED_OVERFLOW: int : 0xffff_ffff_ffff_ffff
NEGATIVE_UNSIGNED: u64 : -1
NEGATIVE_OVERFLOW: int : -0xffff_ffff_ffff_ffff
BYTE_OVERFLOW: u8 : 0x100
NEGATIVE_BYTE: u8 : -1
MINIMUM :: -0x8000_0000_0000_0000
NEGATED_MINIMUM :: -MINIMUM

main :: proc() -> int { return 0 }
```

#### fail comptime division by zero
```odin
package main

main :: proc() -> int {
	QUOTIENT :: 1 / 0
	REMAINDER :: 1 % 0
	FLOAT :: 1.0 / 0.0
	return 0
}
```

#### fail comptime negative shift
```odin
package main

main :: proc() -> int {
	VALUE :: 1 << -1
	return 0
}
```

#### fail comptime when conditions
```odin
package main

when 1 { VALUE :: 1 }

main :: proc(x: int) -> int {
	when x > 0 { return 1 }
	return 0
}
```

#### fail comptime assertions
```odin
package main

#assert(false)
#assert(false, "custom assertion failure")
when true { #assert(false, "active top-level assertion") }

main :: proc(x: int) -> int {
	#assert(false)
	#assert(x > 0)
	return 0
}
```

#### fail comptime panics
```odin
package main

#panic("comptime failure")
when false {} else when true { #panic("active top-level panic") }

main :: proc() -> int { return 0 }
```

#### fail comptime config defaults
```odin
package main

TYPE :: #config(TEST_CONFIG_INTEGER, int)

main :: proc(x: int) -> int {
	NAME :: #config("bad", 1)
	VALUE :: #config(TEST_CONFIG_INTEGER, x)
	return 0
}
```

#### fail comptime conversions
```odin
package main

main :: proc(x: int) -> int {
	VALUE :: int(x)
	NARROW :: u8(0x100)
	return 0
}
```

#### fail comptime operand types
```odin
package main

main :: proc() -> int {
	VALUE :: "text" == 1
	return 0
}
```

#### fail comptime config types
```odin
package main

BOOLEAN :: #config(TEST_CONFIG_INTEGER, false)
INTEGER :: #config(TEST_CONFIG_TEXT, 0)

main :: proc() -> int { return 0 }
```

#### fail comptime config ranges
```odin
package main

BYTE_OVERFLOW :: #config(TEST_CONFIG_BYTE_OVERFLOW, u8(0))
NEGATIVE_BYTE :: #config(TEST_CONFIG_NEGATIVE, u8(0))
SIGNED_OVERFLOW :: #config(TEST_CONFIG_UNSIGNED_MAX, 0)
FRACTION :: #config(TEST_CONFIG_FRACTION, 0)
NEGATIVE_UNSIGNED :: #config(TEST_CONFIG_NEGATIVE, u64(0))
NEGATIVE_OVERFLOW :: #config(TEST_CONFIG_NEGATIVE_OVERFLOW, 0)

main :: proc() -> int { return 0 }
```

#### fail comptime config syntax
```odin
package main

UNTERMINATED :: #config(TEST_CONFIG_UNTERMINATED, "fallback")
TRAILING_TOKENS :: #config(TEST_CONFIG_TRAILING_TOKENS, 0)
STATEMENT :: #config(TEST_CONFIG_STATEMENT, 0)
INVALID_ESCAPE :: #config(TEST_CONFIG_INVALID_ESCAPE, "fallback")
INVALID_INTEGER :: #config(TEST_CONFIG_INVALID_INTEGER, 0)
EMPTY :: #config(TEST_CONFIG_EMPTY, 0)

main :: proc() -> int { return 0 }
```

#### all integer operators
```odin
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
```

#### narrow unsigned integer widening
```odin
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
```

#### narrow signed integer widening
```odin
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
```

#### narrow integer widening memory boundaries
```odin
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
```

#### all unsigned integer operators
```odin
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
```

#### all signed integer operators
```odin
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
```

#### bitwise ops with constants
```odin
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
```

#### bitwise ops through pointers
```odin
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
```

#### bitwise ops sized through pointers
```odin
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
```

#### simple 2 adress self conflict
```odin
package main

opt_level :: "none"

main :: proc() -> int {
	v := 2
	return 2 + v * 2
}
```

#### more complex 2 adress self conflict
```odin
package main

opt_level :: "none"

main :: proc() -> int {
	v := 2
	return v + v * v + v * v + v * v + v * v
}
```

#### force spill with simple addition
```odin
package main

opt_level :: "none"

main :: proc() -> int {
	return ((((1 + 1) + (1 + 1)) + ((1 + 1) + (1 + 1))) +
        (((1 + 1) + (1 + 1)) + ((1 + 1) + (1 + 1)))) +
        ((((1 + 1) + (1 + 1)) + ((1 + 1) + (1 + 1))) +
        (((1 + 1) + (1 + 1)) + ((1 + 1) + (1 + 1))))
}
```

#### simple varialbes
```odin
package main

opt_level :: "none"

main :: proc() -> int {
	a := 2
	b, c := 7, 3 * a
	return b * c
}
```

#### variables that create register pressure
```odin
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
```

#### variables that create even more register pressure
```odin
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
```

#### simple if statement
```odin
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
```

#### if with initializer
```odin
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
```

#### fail if initializer scope
```odin
package main

main :: proc() -> int {
	if x := 1; x > 0 {
	} else if y := x; y > 0 {
	}
	return x + y
}
```

#### wasm if nested diamonds
```odin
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
```

#### wasm if loop in then
```odin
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
```

#### wasm if loops in both arms
```odin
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
```

#### wasm if nested early returns
```odin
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
```

#### wasm if nested break and continue
```odin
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
```

#### wasm if short circuit joins
```odin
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
```

#### wasm if calls in both arms
```odin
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
```

#### wasm if labelled loop exits
```odin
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
```

#### wasm if side effecting nested diamonds
```odin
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
```

#### wasm if sequential joins after calls
```odin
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
```

#### wasm if nested memory effects
```odin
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
```

#### wasm if guarded division stays conditional
```odin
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
```

#### wasm if empty arms and else if
```odin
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
```

#### wasm if conditional loop backedges
```odin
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
```

#### wasm if shared loop exits
```odin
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
```

#### wasm if switch joins
```odin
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
```

#### wasm if loop carried parallel values
```odin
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
```

#### wasm if returns inside loop arms
```odin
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
```

#### wasm if continue opposite early return
```odin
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
```

#### if statement with register pressure
```odin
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
```

#### if statement peepholes
```odin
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
```

#### different shift peeps
```odin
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
```

#### exhaustive mem shift peeps
```odin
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
```

#### unary ops
```odin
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
```

#### integer conversion narrowing across widths
```odin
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
```

#### extend reduce integer chain
```odin
package main

opt_level :: "none"

main :: proc() -> int {
	vl: i16 = -1000
	return int(u8(vl))
}
```


#### loops
```odin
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
```

#### c style for loops
```odin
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
```

#### c style for omitted clauses
```odin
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
```

#### c style for continue and break
```odin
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
```

#### c style for initializer scope
```odin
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
```

#### c style for labelled control
```odin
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
```

#### c style for returning body
```odin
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
```

#### integer range iteration
```odin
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
```

#### integer range empty and singleton
```odin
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
```

#### integer range typed bounds
```odin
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
```

#### integer range bound evaluation
```odin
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
```

#### integer range continue and labelled control
```odin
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
```

#### integer range inclusive limits
```odin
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
```

#### integer range initializer scope
```odin
package main

main :: proc() -> int {
	n := 0x20
	sum := 0
	for n := 4; v, i in 1 ..= n {
		sum += v + i
	}
	return sum + n
}
```

#### fail c style for condition
```odin
package main

main :: proc() -> int {
	for i := 0; i; i += 1 {}
	return 0
}
```

#### fail c style for initializer scope
```odin
package main

main :: proc() -> int {
	for i := 0; i < 1; i += 1 {}
	return i
}
```

#### fail c style for post scope
```odin
package main

main :: proc() -> int {
	for i := 0; i < 1; i += step {
		step := 1
	}
	return 0
}
```

#### fail integer range bounds
```odin
package main

main :: proc() -> int {
	for v in 1.0 ..< 3.0 {}
	for v in false ..= true {}
	for v in i32(0) ..< u32(3) {}
	return 0
}
```

#### fail integer range bindings
```odin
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
```

#### fail integer range scope
```odin
package main

main :: proc() -> int {
	for n := 3; v, i in 0 ..< n {}
	return n + v + i
}
```

#### fail integer range reverse
```odin
package main

main :: proc() -> int {
	#reverse for v in 0 ..< 3 {}
	return 0
}
```

#### nested loops
```odin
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
```

#### rotated nested loops
```odin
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
```

#### exemplar affine loop
```odin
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
```

#### affine loop different liverange induction
```odin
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
```

#### consecutive loops
```odin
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
```

#### loop edge cases
```odin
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
```

#### infinite loops
```odin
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
```

#### inner loop only breaks outer
```odin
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
```

#### inner loop continues outer
```odin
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
```

#### loop unreachable tail after labelled break crash
```odin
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
```

#### loop sibling continue outer regalloc blowup
```odin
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
```

#### nested infinite loop
```odin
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
```

#### infinite loop with control flow
```odin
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
```

#### induction strength reduction
```odin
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
```

#### functions
```odin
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
```

#### regalloc pressure across calls
```odin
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
```

#### some nested fuction calls
```odin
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
```

#### multiple returns
```odin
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
```

#### pointers
```odin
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
```

#### pointers dynamic add opt
```odin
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
```

#### loads and stores of different sizes
```odin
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
```

#### structs
```odin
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
```

#### structs with differnt datatypes
```odin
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
```

#### structs trigger displacement bug
```odin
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
```

#### frontend peepholes on function args
```odin
package main

opt_level :: "none"

main :: proc() -> int {
	return funnel(2, 2 + 2, 2 + 2 + 2)
}

funnel :: proc(a: int, b: int, c: int) -> int {
	return a + b + c
}
```

#### stress testing structs
```odin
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
```

#### mixed 2 register op
```odin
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
```

#### pass stack in calls
```odin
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
```


#### struct passed by value is copied
```odin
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
```

#### nested struct passed by value
```odin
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
```

#### bool values stored and negated
```odin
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
```

#### comparison result as integer
```odin
package main

opt_level :: "none"

main :: proc() -> int {
	a := 5
	b := 10
	x := int(a < b)
	y := int(a > b)
	return x * 100 + y
}
```

#### nested pointer double deref
```odin
package main

opt_level :: "none"

main :: proc() -> int {
	a := 42
	p := &a
	pp := &p
	pp^^ = 100
	return a
}
```

#### integer multiplication truncation
```odin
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
```

#### subword register multiply
```odin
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
```

#### subword signed division
```odin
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
```

#### compound divide and modulo assign
```odin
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
```

#### compound and not assign
```odin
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
```

#### unsigned negation wraps
```odin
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
```

#### unsigned cast wraps to max
```odin
package main

opt_level :: "none"

main :: proc() -> int {
	a: i32 = 0 - 1
	return int(u32(a))
}
```

#### subword return values
```odin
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
```

#### signed subword division widening bug
```odin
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
```

#### signed widening cast bug
```odin
package main

opt_level :: "none"

main :: proc() -> int {
	x: i16 = 0 - 1000
	y: i8 = 0 - 50
	return int(x) + int(y)
}
```

#### signed cast through truncation bug
```odin
package main

opt_level :: "none"

main :: proc() -> int {
	b: u8 = 200
	c: u64 = 0
	c -= 1
	return int(i8(b)) + int(i32(c))
}
```

#### signed subword multiply widening bug
```odin
package main

opt_level :: "none"

Stru :: struct {
	b: i16,
}

main :: proc() -> int {
	s := Stru{0 - 1000}
	return int(s.b * 2)
}
```

#### parallel assignment swap bug
```odin
package main

opt_level :: "none"

main :: proc() -> int {
	a := 3
	b := 7
	a, b = b, a
	return a * 10 + b
}
```

#### eight bit register multiply crash
```odin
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
```

#### signed i8 division needs cbw not cqo
```odin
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
```

#### signed i32 division needs cdq not cqo
```odin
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
```

#### comparison ge gt not commutative
```odin
package main

opt_level :: "none"

main :: proc() -> int {
	x := opaque(3)
	return int(5 >= x)
}

opaque :: proc(x: int) -> int {
	return x
}
```

#### load must not sink past aliasing store
```odin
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
```

#### narrowing cast leaves dirty upper bits
```odin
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
```

#### two register struct arg fuel accounting
```odin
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
```

#### eliminate phi with direct cycle
```odin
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
```

#### proper stack alignemnt
```odin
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
```

#### trigger comparison with load
```odin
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
```

#### basic arrays
```odin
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
```

#### scaled index sib operations
```odin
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
```

#### basic slices
```odin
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
```

#### basic strings
```odin
package main

opt_level :: "none"

main :: proc() -> int {
	vl := "Edward"
	return int(vl[0]) + int(vl[1:][0]) +
	int(vl[:1][0]) + int(vl[2:4][1])
}
```

#### mutable global
```odin
package main

opt_level :: "none"

main :: proc() -> int {
	@(static) g := 5
	g += 10
	return g
}
```

#### global peepholes
```odin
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
```

#### json validator
```odin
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
```

#### mem2reg local struct scalar promotion
```odin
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
```

#### mem2reg struct field conditional phi
```odin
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
```

#### mem2reg struct accumulator in loop
```odin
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
```

#### mem2reg nested struct promotion
```odin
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
```

#### mem2reg struct copy promotion
```odin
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
```

#### mem2reg multiple structs register pressure
```odin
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
```

#### mem2reg partially initialized struct
```odin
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
```

#### mem2reg struct returned then mutated
```odin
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
```

#### mem2reg mixed size field promotion
```odin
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
```

#### mem2reg struct feeds another struct
```odin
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
```

#### mem2reg struct field swap
```odin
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
```

#### mem2reg local pointer to struct non escaping
```odin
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
```

#### mem2reg nested struct loop with conditional
```odin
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
```

#### mem2reg conditional store no else
```odin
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
```

#### mem2reg conditional store empty then reads both
```odin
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
```

#### mem2reg conditional store cross field after merge
```odin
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
```

#### mem2reg conditional store then call reads merge
```odin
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
```

#### mem2reg loop continue carries field
```odin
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
```

#### zero initialized static aggregate
```odin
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
```

#### free list allocator
```odin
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
```

#### multi return two scalars destructured
```odin
package main

opt_level :: "none"

divmod :: proc(a: int, b: int) -> (int, int) {
	return a / b, a % b
}

main :: proc() -> int {
	q, r := divmod(47, 5)
	return q * 100 + r
}
```

#### multi return two scalars into existing vars
```odin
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
```

#### multi return four i32 fit in registers
```odin
package main

opt_level :: "none"

four32 :: proc(base: i32) -> (i32, i32, i32, i32) {
	return base + 1, base + 2, base + 3, base + 4
}

main :: proc() -> int {
	a, b, c, d := four32(10)
	return int(a) * 1000 + int(b) * 100 + int(c) * 10 + int(d)
}
```

#### multi return three ints overflow registers
```odin
package main

opt_level :: "none"

three :: proc(a: int, b: int, c: int) -> (int, int, int) {
	return a + b, b + c, a + c
}

main :: proc() -> int {
	x, y, z := three(1, 2, 3)
	return x * 100 + y * 10 + z
}
```

#### multi return four ints overflow registers
```odin
package main

opt_level :: "none"

four :: proc(a: int) -> (int, int, int, int) {
	return a, a * 2, a * 3, a * 4
}

main :: proc() -> int {
	p, q, r, s := four(5)
	return p + q + r + s
}
```

#### multi return last value large struct
```odin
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
```

#### multi return scalar and small struct
```odin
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
```

#### multi return ignore some values
```odin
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
```

#### multi return feeds directly into call
```odin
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
```

#### multi return with input params
```odin
package main

opt_level :: "none"

with_args :: proc(a: int, b: int, c: int, d: int) -> (int, int, int) {
	return a + b, c + d, a + d
}

main :: proc() -> int {
	x, y, z := with_args(1, 2, 3, 4)
	return x * 100 + y * 10 + z
}
```

#### multi return two small structs
```odin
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
```

#### multi return used in expression
```odin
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
```

#### multi return mixed sizes with large tail
```odin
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
```

#### multi pointers
```odin
package main

opt_level :: "none"

main :: proc() -> int {
	arr: [4]int = {1, 2, 3, 4}
	ptr := raw_data(&arr)
	slc := ptr[:2]
	ptr = raw_data(slc)
	return ptr[0] + ptr[1]
}
```

#### memopt crash on indexing digits
```odin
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
```

#### basic float arithmetic
```odin
package main

opt_level :: "none"

main :: proc() -> int {
	return int(1.5 + 2.5 * 3.0)
}
```

#### float force spill with simple addition
```odin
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
```

#### all f32 operators
```odin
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
```

#### all f64 operators
```odin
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
```

#### float ops with constants
```odin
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
```

#### float ops through pointers
```odin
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
```

#### float ops sized through pointers
```odin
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
```

#### float unary neg
```odin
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
```

#### float comparison peepholes
```odin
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
```

#### float comparison with load
```odin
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
```

#### float conversions
```odin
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
```

#### frontend emits Conv float to int
```odin
package main

opt_level :: "none"

convert :: proc(x: f64) -> i64 {
	return i64(x)
}

main :: proc() -> int {
	return int(convert(0 - 42.75))
}
```

#### frontend emits U_Conv float to int
```odin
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
```

#### frontend emits Conv int to float
```odin
package main

opt_level :: "none"

convert :: proc(x: i64) -> f64 {
	return f64(x)
}

main :: proc() -> int {
	if convert(0 - 5_000_000_000) == 0 - 5.0e9 do return 1
	return 0
}
```

#### enum int to float preserves signed conversion
```odin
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
```

#### frontend emits U_Conv int to float
```odin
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
```

#### frontend emits Conv f32 to f64
```odin
package main

opt_level :: "none"

convert :: proc(x: f32) -> f64 {
	return f64(x)
}

main :: proc() -> int {
	if convert(1.5) == 1.5 do return 1
	return 0
}
```

#### frontend emits Conv f64 to f32
```odin
package main

opt_level :: "none"

convert :: proc(x: f64) -> f32 {
	return f32(x)
}

main :: proc() -> int {
	if convert(16_777_217.0) == 16_777_216.0 do return 1
	return 0
}
```

#### float loads and stores of different sizes
```odin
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
```

#### float variables that create register pressure
```odin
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
```

#### float variables that create even more register pressure
```odin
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
```

#### float if statement with register pressure
```odin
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
```

#### float regalloc pressure across calls
```odin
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
```

#### float args passed on stack
```odin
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
```

#### float subword conversions round trip
```odin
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
```

#### signed integer materialized compares
```odin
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
```

#### unsigned integer materialized compares
```odin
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
```

#### float materialized compares
```odin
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
```

#### integer materialized compares with immediate
```odin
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
```

#### integer materialized compares with load
```odin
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
```

#### float materialized compares with load
```odin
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
```

#### integer materialized compares with folded load
```odin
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
```

#### float materialized compares with folded load
```odin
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
```

#### crash in gcm on two loops nested in a loop
```odin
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
```

#### foreign block
```odin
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
```

#### enum basic values
```odin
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
```

#### enum explicit values
```odin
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
```

#### enum backing type
```odin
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
```

#### enum comparison
```odin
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
```

#### enum implicit selector
```odin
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
```

#### enum in struct
```odin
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
```

#### enum value switch
```odin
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
```

#### enum as param
```odin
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
```

#### union assert
```odin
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
```

#### union type switch
```odin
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
```

#### union nil check
```odin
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
```

#### union reassign variant
```odin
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
```

#### union struct member
```odin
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
```

#### forwarded union payload copy keeps the neighbouring field
```odin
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
```

#### union type switch default
```odin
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
```

#### generic fuctions
```odin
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
```

#### function pointers
```odin
package main

opt_level :: "none"

main :: proc() -> int {
	return d(proc() -> int {return 10})
}

d :: proc(f: proc() -> int) -> int {
	return f()
}
```

#### BUG2 alias through pointer stored in struct field
```odin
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
```

#### parametrized structs
```odin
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
```


#### bad arg pass
```odin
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
```

#### float const
```odin
package main

opt_level :: "none"

VL :: 1.0

main :: proc() -> int {
	vl: f32
	return int(vl + VL)
}
```

#### basic simd
```odin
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
```

#### exhaustive simd accs
```odin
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
```

#### inlined trap before normal control flow
```odin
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
```

<!-- bac/ssa/peep.odin:575-588 `.Ne` is listed in ZERO_IS_NEUTRAL, so `x != 0` is rewritten to `x` itself; correct only when the result is used as a branch condition, wrong when the boolean is materialized. expected 1, actual 5 -->

#### ne with zero is not identity
```odin
package main

opt_level :: "mininal"

opaque :: proc(x: int) -> int {
	return x
}

main :: proc() -> int {
	a := opaque(5)
	return int(a != 0)
}
```

<!-- bac/ssa/peep.odin:811-846 store elimination only compares the *destination* of a `.Copy` user (is_noalias_ops always uses inps[2]), so a `.Copy` that READS the stored location is treated as a pure write; the store is then deleted because a later store covers it. expected 253 (5 + 6*10 + 7*100 mod 256), actual 248 (0 + 6*10 + 7*100 mod 256) -->

#### store feeding a memcpy source is wrongly dead store eliminated
```odin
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
```

<!-- bac/ssa/peep.odin:430-522 the `memcpify:` loop-to-`Copy` idiom recognizer never checks that the induction phi starts at 0 (it only checks the step and the exit compare), so `for i := 2; i < n; i += 1 { dst[i] = src[i] }` becomes `copy(dst, src, n)` starting at element 0. expected 248, actual 204 -->

#### memcpify ignores the loop start index
```odin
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
```

<!-- bac/ssa/peep.odin:467-490 `memcpify` takes the index scale (`factor`) from the address `Mul` and emits `Copy` of `count * factor` bytes without ever checking that `factor` equals the element size, so a strided loop `dst[i*2] = src[i*2]` is turned into a contiguous copy of 2*n bytes. expected 76, actual 204 -->

#### memcpify turns a strided loop into a contiguous copy
```odin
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
```

<!-- bac/ssa/peep.odin:73-77 `fold_bin_op` evaluates `.Div`/`.Rem` (and `.U_Div`/`.U_Rem`) unconditionally, so constant folding a never-executed `1 / 0` (or `min(i64) / -1`) kills the compiler itself with SIGILL/SIGFPE. expected exit 7, actual: jit crashes while compiling -->

#### constant folding a division by zero crashes the compiler
```odin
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
```

<!-- NOT my area (memopt/SROA) but confirmed: bac/ssa/memopt.odin:255 calls bac.subsume with a 0 node id -> assert `id != 0` at bac/graph.odin:1608. expected exit 1, actual: jit crashes while compiling at -O:aggresive -->

#### sroa of a partially initialized struct crashes the compiler
```odin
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
```

<!-- amd64.odin:2578-2581 `.AMD64_Mul8` emits `{0xf6, mod_sm(...)}` with no REX prefix, so an 8-bit operand in rsi/rdi/rsp/rbp is encoded as dh/bh/ah/ch (and r8-r15 lose REX.B). `imul %bh` instead of `imul %dil`. expected 63, got 0 -->

#### i8 multiply missing REX on imul r m8
```odin
package main

opt_level :: "none"

mul8 :: proc(a: i8, b: i8) -> i8 {
	return a * b
}

main :: proc() -> int {
	return int(mul8(7, 9))
}
```

<!-- amd64.odin:2262-2265 indirect `.Call` emits `{0xFF, mod_sm(.Direct, 0b010, ptr)}` with no REX, so a callee-saved function pointer allocated to r8-r15 is called as the low register (`call *%rsi` instead of `call *%r14`). expected 35, got SIGSEGV -->

#### indirect call through high register missing REX B
```odin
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
```

<!-- amd64.odin:2535-2541 `.Shl ..= .U_Shr` lowers to a bare `shl/shr r, cl`, which masks the count to 5/6 bits, but Odin defines a shift by >= the operand width as 0. expected 0, got 7 -->

#### shift count larger than operand width
```odin
package main

opt_level :: "none"

sh :: proc(a: uint, n: uint) -> uint {
	return a << n
}

main :: proc() -> int {
	return int(sh(1, 64) + sh(3, 65))
}
```

<!-- amd64.odin:1858-1859/2674 float Eq/Ne map straight to sete/setne (and je/jne) after ucomisd; the unordered result sets ZF=1 so `NaN == x` yields true and `NaN != x` yields false (PF is never consulted). expected 2, got 1 -->

#### float equality with NaN ignores the parity flag
```odin
package main

opt_level :: "none"

nan :: proc(x: f64) -> f64 {
	return x / (x - x)
}

main :: proc() -> int {
	n := nan(0)
	return int(n == 1) + 2 * int(n != 1)
}
```

<!-- amd64.odin:608-616 folds a constant shift amount into AMD64_Shl/AMD64_Shr without range-checking it, and amd64.odin:2368/2397 emit it as a raw `shl/shr r, imm8`, which the CPU masks to 5/6 bits; Odin defines a shift by >= the operand width as 0. expected 0, got 3 -->

#### constant shift amount larger than operand width
```odin
package main

opt_level :: "none"

shifts :: proc(x: u32) -> u32 {
	return (x << 40) + (x >> 33)
}

main :: proc() -> int {
	return int(shifts(7))
}
```

#### scalar shift boundaries
```odin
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
```

#### division and remainder by powers of two at every width
```odin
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
```

#### boolean chains test the comparison directly
```odin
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
```

#### byte lane equality masks and their lowest bits
```odin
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
```

#### mixed width shift counts
```odin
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
```

<!-- `.U_F_I_Conv` integer-to-float used to emit the signed `cvtsi2sd`, so a u64 with bit 63 set converted to a negative double. expected 18, got 0 -->

#### u64 to f64 conversion uses signed cvtsi2sd
```odin
package main

opt_level :: "none"

id :: proc(x: $T) -> T {return x}

main :: proc() -> int {
	c := id(u64(18446744073709551615))
	return int(f64(c) / 1e18)
}
```

<!-- `.U_F_I_Conv` float-to-integer used to emit the signed `cvttsd2si`, so a float that does not fit the signed range of the destination yielded the "integer indefinite" value instead of the unsigned result. expected 160, got 99 -->

#### f64 to u32 conversion uses signed cvttsd2si
```odin
package main

opt_level :: "none"

id :: proc(x: $T) -> T {return x}

main :: proc() -> int {
	d := id(f64(4.0e9))
	return int(u32(d) / 1000000)
}
```

<!-- amd64.odin:2804 the xmm spill-to-spill move emits `pop [rsp + dst_off - 8]`, but POP with an rsp-relative destination computes the address *after* RSP is incremented, so no bias is needed (the GPR path at amd64.odin:2832 correctly uses dst_off); every float spill-to-spill copy writes 8 bytes below the intended slot. expected 116, got 49 -->

#### float spill to spill move writes 8 bytes below the slot
```odin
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
```

<!-- amd64.odin:2650 the memory-operand form of ucomiss/ucomisd builds its REX with `rex(lhs, bse, RAX, false)` while `emit_indirect_addr` is handed the real `idx`, so REX.X is dropped and an index register in r8-r15 is encoded as the matching low register (`ucomisd 0x0(%rbp,%rbp,8)` instead of `(%rbp,%r13,8)`). expected 4, got SIGSEGV -->

#### float compare against indexed memory drops REX X
```odin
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
```

<!-- regalloc.odin:750-752 removes `block.instrs[idx + 1]` assuming `split_after` put the new split right after `m`, but split_after (regalloc.odin:1269-1276) skips over trailing Phi/Mem instrs first; when `m` is a Phi followed by more Phis the wrong instr is unscheduled and the deleted split stays in the schedule -> `graph.odin:1621 node.rtype != DEAD_NODE_KIND`. expected exit 115, actual: compiler crash. -->
#### regalloc split cleanup removes wrong phi from schedule
```odin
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
```

<!-- regalloc.odin:30-38: with more loop-carried values than allocatable GPRs the split/recolor loop never converges and `regalloc` panics with "Ralloc took too many rounds"; loop-carried (phi) live ranges are never spilled to stack slots (straight-line code with the same pressure spills fine). expected exit 116, actual: compiler crash. -->
#### too many loop carried values panics regalloc
```odin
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
```

<!-- loop phi whose only use is after the loop collapses to its entry value (bac/ssa/ssa.odin get_scope_value / lazy-phi resolution): `v4` is written but never read inside the loop, and after the loop it still reads 42. expected exit 10, actual 42 (codegen emits `mov $0x2a,%rax`). -->
#### loop variable only written inside loop keeps pre loop value
```odin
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
```

<!-- regalloc split-coalescing (bac/regalloc/regalloc.odin:523-602) merges two live ranges that are actually simultaneously live: the interference graph is missing the edge, so `unify(ilrg, inlrg)` + `subsume` gives both values the same register. Disabling only that loop (`for &bb in sched.bbs { ... itype != .Split ... }`) makes the program produce the right answer at every -O level; making the coalescing heuristic maximally conservative (only `total < leeway`) does NOT help, so the interference info itself is incomplete. expected exit 147, actual 100. -->
#### regalloc coalescing merges interfering live ranges
```odin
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
```

<!-- bac/ssa/ssa.odin:206-216 end_loop: a break scope entry that still points at the loop Scope node (no Lazy_Phi was ever forced because the variable is never *read* inside the loop) is rewritten to init.inps[i], the loop-*entry* value, instead of the loop phi; a variable that is only written after the break site loses the write. expected 105, got 102 -->

#### loop write only variable lost on early break
```odin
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
```

<!-- gen.odin:2299-2320 (^ast.Branch_Stmt) always resolves an unlabelled `break` against ctx.loop; the enclosing switch's ssa.Block_State (gen.odin:1807) is never consulted, so `break` inside a switch case exits the loop. expected 35, got 1 -->

#### break inside switch case exits the enclosing loop
```odin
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
```

#### switch break labels and continue target the correct scope
```odin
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
```

#### fail switch fallthrough is unsupported
```odin
package main

main :: proc() -> int {
	switch 1 {
	case 1:
		fallthrough
	case:
	}
	return 0
}
```

<!-- bac/ssa/peep.odin:48 fold_un_op .Cast masks the constant to the destination width (so i32(-8) becomes 0xFFFFFFF8), but fold_bin_op never sign-extends: .Rem (line 80), .Shr (line 91) and the signed compares .Le/.Lt/.Gt/.Ge (lines 96-103) operate on the raw i64. Only .Div sign-extends. expected 115, got 104 -->

#### signed constant folding on narrowed integers
```odin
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
```

<!-- fold_un_op used to treat demoting .F_Conv as identity, but float constants are stored as f64 bits, so f32(x) of a folded constant kept full f64 precision instead of rounding to f32. expected 146, got 0 -->

#### f32 demotion of a constant does not round
```odin
package main

opt_level :: "mininal"

main :: proc() -> int {
	x: f64 = 0.1
	y := f32(x)
	z := f64(y)
	return int((z - 0.1) * 1e18) % 251
}
```

<!-- bac/ssa/peep.odin:1110-1121 (.Set zero-init peep) only splits the *last* merged slot down to MAX_STORE_UNIT; an earlier merged run of 32 bytes reaches peep.odin:1130-1132 where table[count_trailing_zeros(32)] = table[5] indexes the 5-element datatype table -> compiler crash "Index 5 is out of range 0..<5" -->

#### zero init slot splitting index out of range
```odin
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
```

<!-- bac/ssa/peep.odin:1096-1121 (.Set zero-init peep) merges adjacent uninitialised slots without re-splitting non-last runs, so a 24-byte run survives; peep.odin:1130-1133 then picks table[count_trailing_zeros(24)] = .I64 and emits a single 8-byte zero store for 24 bytes, leaving 16 bytes of the struct uninitialised. expected 90, got a garbage-dependent value (varies per run) -->

#### zero init only partially zeroes non power of two run
```odin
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
```

<!-- gen.odin:310-339 tok_to_binop has no entry for .Cmp_And / .Cmp_Or (and none for .Mod_Mod either), so the zero value Op_Info{.Add, ""} is used and gen.odin:1336 builds a bogus node with an empty tag; the compiler then dies in regalloc ("Index 13 is out of range 0..<4"). Any `&&`, `||` or `%%` in the source crashes the compiler instead of erroring out. -->

#### short circuit and or crashes the compiler
```odin
package main

opt_level :: "none"

main :: proc() -> int {
	r := 3
	x := 0
	if r > 0 && r < 5 do x += 1
	return x + 10
}
```

#### short circuit expressions preserve side effects
```odin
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
```

<!-- bac/ssa/peep.odin:720-727 passes the load size and the store size to `is_noalias` in the wrong order (address `cnode.inps[2]` is paired with `DT_SIZE[node.dt]`, the *load*'s size), so an overlapping store is judged non-aliasing and the load forwards past it; expected 123, got 0 at -O:moderate and above. -->
#### load_forwarding_past_overlapping_store_of_different_size
```odin
package main

opt_level :: "moderate"

main :: proc() -> int {
	arr: [16]u8
	p := transmute(^u64)&arr[0]
	p^ = 0
	arr[4] = 1
	return int(p^ % 251)
}
```

<!-- bac/ssa/memopt.odin:167-190 (`collect_rename_slot`) only requires every op on a local to sit at offset 0; it never requires the ops to have the same access size, so a `u8` load at offset 0 is renamed to the `u64` value stored there; expected 52, got 142 at -O:all. -->
#### memopt renames local with mismatched access sizes
```odin
package main

opt_level :: "all"

main :: proc() -> int {
	x: u64 = 0x1234
	p := transmute(^u8)&x
	return int(p^) % 251
}
```

<!-- Same root cause (bac/ssa/memopt.odin:167-190): the narrow store is treated as writing the whole slot, so the following wide load reads 3 instead of 0x1203; expected 93, got 3 at -O:all. -->
#### memopt narrow store into wide slot
```odin
package main

opt_level :: "all"

main :: proc() -> int {
	x: u64 = 0x1234
	p := transmute(^u8)&x
	p^ = 3
	return int(x % 251)
}
```

<!-- Iter-peeps fixpoint verification fails (bac/graph.odin:952): the load-forwarding peep in bac/ssa/peep.odin:713-743 (`florward_loads`) only registers triggers on the final `cursor` (and its address), not on the non-aliasing stores it walked over, so the load is never re-peeped after they change; expected exit 0, got a compiler assertion at -O:moderate and above. -->
#### load forwarding does not reach a peephole fixpoint
```odin
package main

opt_level :: "moderate"

main :: proc() -> int {
	arr: [3]int
	arr[2] = arr[1]
	arr[1] = arr[0]
	return arr[2]
}
```

<!-- The `fail ...` tests below are rejected by the typechecker, so they are
never compiled by odin nor run; the golden file only holds the diagnostics.
Every one of them checks recovery too: each statement is checked independently,
so all of the mistakes have to be reported in one run. -->

#### fail type mismatches
```odin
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
```

#### fail undeclared names
```odin
package main

main :: proc() -> int {
	x := undefined_thing
	y: NotAType = 0
	z := undefined_proc(1)
	w := x + y + z
	return 0
}
```

#### fail bad control flow
```odin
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
```

#### fail bad operands
```odin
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
```

#### fail bad enums and unions
```odin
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
```

#### fail recursive types by value
```odin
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
```

#### fail bad generics
```odin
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
```

#### size of check
```odin
package main

Stru :: struct {
    v: int    
}

main :: proc() -> int {
    return 69 + size_of(Stru)
}
```

#### fail bad returns and builtins
```odin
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
```

#### fail bad literals and types
```odin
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
```

#### fail unsupported constructs
```odin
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
```

#### fail uninferable polymorphism
```odin
package main

only_ret :: proc(a: int) -> $T {
	return 0
}

main :: proc() -> int {
	return only_ret(1)
}
```

#### nested ifs with identical condition
```odin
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
```

#### empty loops get killed
```odin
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
```

#### sccp trivial
```odin
package main

main :: proc() -> int {
	v := 1
	for {
		v = 2 - v
		if v == 1 do break
	}
	return v
}
```

#### sccp more interesting
```odin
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
```

#### sccp integer range folding
```odin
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
```

#### sccp unsigned range folding
```odin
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
```

#### sccp float nan folding
```odin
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
```

<!-- bac/arm64/arm64.odin emit_instr (.CInt): MOVN initializes the upper halfwords
to ones, but the MOVK loop skips zero halfwords that must overwrite those ones.
-4294967296 is materialized as -65536. Expected 1, got 0 on ARM64 at none-quick,
none, moderate-quick, moderate, and all. -->

#### arm negative constant preserves zero halfwords
```odin
package main

main :: proc() -> int {
	@(static) expected: i64 = -0x100000000
	x: i64 = -0x100000000
	return int(x == expected)
}
```

<!-- bac/wasm/wasm.odin emit_instr (.CInt): an I32 constant is encoded from the
untruncated i64 value, so positive u32 values above max(i32) produce an invalid
signed i32 LEB. Expected 1; WABT rejects the module with "unable to read i32
leb128: i32.const value" at every level except aggresive. -->

#### wasm u32 constant uses signed i32 leb encoding
```odin
package main

id :: proc(x: u32) -> u32 {
	return x
}

main :: proc() -> int {
	return int(id(0x80000001) & 255)
}
```

<!-- bac/amd64/amd64.odin peep (.Simd_Reduce_Add_Bisect, .I16): the second PSHUFD
reads the original vector instead of the first partial sum, dropping lanes 6
and 7. Expected 255, got 63 on amd64 at every level except aggresive, with and
without debug info. -->

#### simd u16 reduction includes every lane
```!odin
package main

main :: proc() -> int {
	a: [8]u16 = {1, 2, 4, 8, 16, 32, 64, 128}
	v := transmute(#simd[8]u16)a
	return int(intrinsics.simd_reduce_add_bisect(v))
}
```

<!-- bac/ssa/loopopt.odin loopopt: the memset size is bound - initial even
when the exit comparison uses the current induction phi after the store. The
iteration at i == n still stores, so this loop writes n + 1 bytes, not n.
Expected 28, got 21 on amd64, ARM64, and Wasm at all and aggresive. -->

#### memset conversion preserves store before loop exit
```odin
package main

fill :: proc(p: [^]u8, n: int) {
	i := 0
	for {
		p[i] = 7
		if i >= n do break
		i += 1
	}
}

main :: proc() -> int {
	a: [8]u8
	fill(([^]u8)(&a[0]), 3)
	return int(a[0]) + int(a[1]) + int(a[2]) + int(a[3])
}
```

<!-- Regression for bac/ssa/loopopt.odin copies_like_memmove: a forward byte
loop with dst == src + 1 reads the previous iteration's store, so it must not
become a Copy (memmove), which would return 7 instead of 1. -->

#### memcpy conversion preserves overlapping loop dependencies
```odin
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
```

<!-- bac/amd64/amd64.odin emit_instr (.Ctz) always clears REX.W, so TZCNT only
examines the low 32 bits even for I64 inputs. Expected 40 for 2^40, got 32 on
amd64 at every optimization level, with and without debug info. -->

#### count trailing zeros examines all 64 bits
```odin
package main

ctz :: proc(x: u64) -> int {
	return int(intrinsics.count_trailing_zeros(x))
}

main :: proc() -> int {
	return ctz(1099511627776)
}
```

<!-- bac/amd64/amd64.odin and bac/arm64/arm64.odin emit_instr (.Ctz), and the Ctz
opcode table in bac/wasm/isa.odin, use 32-bit operations for narrow inputs
without adjusting the zero case to the original width. Expected 8, got 32
on every target at every optimization level. -->

#### count trailing zeros of a narrow zero uses its own width
```odin
package main

ctz :: proc(x: u8) -> int {
	return int(intrinsics.count_trailing_zeros(x))
}

main :: proc() -> int {
	return ctz(0)
}
```

#### count ones of every integer width
```odin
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
```

<!-- bac/amd64/amd64.odin emit_instr (.Simd_Extract_Lsbs) emits PMOVMSKB, and
bac/wasm/isa.odin selects i8x16.bitmask; both extract MSBs without first moving
the LSBs into position. Comparison masks hide this because all bits in a lane
are equal. Expected 85, got 0 on amd64 and Wasm except at aggresive. -->

#### simd byte mask extracts least significant bits
```odin
package main

main :: proc() -> int {
	a: [16]u8 = {1, 0, 1, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0}
	v := transmute(#simd[16]u8)a
	return int(transmute(u16)intrinsics.simd_extract_lsbs(v))
}
```

<!-- bac/amd64/amd64.odin emit_instr (.Simd_Extract_Lsbs) extracts one bit per
byte instead of one per word, returning 51 instead of 85. On ARM64 the same
input reaches the .Ext assertion node.lane == .I8 in bac/arm64/arm64.odin because
the mask-lowering peep propagates the I16 lane type to a byte-only operation. -->

#### simd word mask extracts one bit per lane
```odin
package main

main :: proc() -> int {
	a: [8]u16 = {65535, 0, 65535, 0, 65535, 0, 65535, 0}
	v := transmute(#simd[8]u16)a
	return int(transmute(u8)intrinsics.simd_extract_lsbs(v))
}
```

<!-- bac/amd64/amd64.odin peep (.Simd_Reduce_Add_Bisect, .I8) returns a Cast to
I16 instead of the original I8 datatype, so widening the reduction exposes
the unwrapped PSADBW sum. Expected 144, got 400 on amd64 at every level except
aggresive, with and without debug info. -->

#### simd byte reduction wraps before widening
```odin
package main

main :: proc() -> int {
	a: [16]u8 = {200, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0}
	v := transmute(#simd[16]u8)a
	return int(intrinsics.simd_reduce_add_bisect(v))
}
```

<!-- bac/ssa/loopopt.odin loopopt converts the store to Set even when a
load inside the loop observes its progress. The check of snode.outs only
continues the inner scan instead of rejecting the candidate. Hoisting all
stores makes every iteration read 7, rather than only the last iteration.
Expected 7, got 28 on every target at all and aggresive. -->

#### memset conversion preserves reads inside the loop
```odin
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
```

<!-- bac/amd64/amd64.odin peep contracts floating-point Mul followed by Add to
AMD64_Fma_213 unconditionally, including at none. The reference rounds the
product to 1 before subtracting 1; the fused operation instead produces
-2^-54. Expected 1, got 0 on amd64 except at aggresive. -->

#### multiply add preserves intermediate rounding
```!odin
package main

check :: proc(a: f64, b: f64, c: f64) -> int {
	product := a * b
	sum := product + c
	return int(sum == 0)
}

main :: proc() -> int {
	return check(1.000000007450580596923828125, 0.999999992549419403076171875, -1)
}
```

<!-- bac/graph.odin apply_peeps fails its fixpoint verifier after a partial
aggregate Copy: a Store is still eliminable after worklist exhaustion. The
verifier calls the SSA peep again and asserts new_node == 0, but gets the
previous Store instead. Expected 13; compilation aborts with new/old Store. -->

#### partial aggregate copy reaches a dead store peephole fixpoint
```odin
package main

main :: proc() -> int {
	x: [2]int = {11, 22}
	y: [2]int = {1, 2}
	p := transmute(^[1]int)(&x[0])
	q := transmute(^[1]int)(&y[0])
	q^ = p^
	return y[0] + y[1]
}
```

#### copy from an interior offset preserves destination layout
```odin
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
```

#### partial copy preserves bytes after its end
```odin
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
```

#### conditional copy preserves destination on the other branch
```odin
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
```

#### parameter offset does not hide an alias to an escaped local
```odin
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
```

#### global compound literals
```odin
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
```

#### global absolute pointers and zero initialization
```odin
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
```

#### global nested slice literals
```odin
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
```

#### global string aggregates
```odin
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
```

#### global procedure pointer tables
```odin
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
```

#### local static pointer aggregates
```odin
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
```

#### fail global dangling pointer read
```odin
package main

pointer: ^int = cast(^int)uintptr(0x1230)
value := pointer^

main :: proc() -> int {
	return value
}
```

#### fail global constant index out of bounds
```odin
package main

values := [2]int{1, 2}
value := values[2]

main :: proc() -> int {
	return value
}
```

#### fail global constant slice out of bounds
```odin
package main

values := [2]int{1, 2}
view := values[1:3]

main :: proc() -> int {
	return len(view)
}
```

#### fail global relocatable pointer to integer
```odin
package main

value: int = 1
address := uintptr(&value)

main :: proc() -> int {
	return int(address)
}
```

#### global self referential pointer initializer
```odin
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
```

#### global self referential aggregate initializer
```odin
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
```

#### global mutually referential initializers
```odin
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
```

#### named self referential struct
```odin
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
```

#### named mutually recursive structs
```odin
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
```

#### named struct union through pointer
```odin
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
```

#### fail anonymous structs are distinct
```odin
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
```

#### named local types per proc
```odin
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
```

#### named local types in generic procs
```odin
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
```

#### named types in nested procs
```odin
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
```

#### fail named type display
```odin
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
```

#### named poly struct identity
```odin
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
```

#### named enums
```odin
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
```

#### named unions and type switch
```odin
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
```

#### named structs by value
```odin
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
```

#### named type globals
```odin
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
```

#### distinct scalar types
```odin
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
```

#### distinct composite types
```odin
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
```

#### distinct constants globals and generics
```odin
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
```

#### distinct conversions and transmutes
```odin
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
```

#### transmute between floats and integers
```odin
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
```

#### union params from variant values
```odin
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
```

#### generic param type literals are shared
```odin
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
```

#### fail generic param type literals are shared
```odin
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
```

#### fail distinct assignability
```odin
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
```

#### fail distinct declarations
```odin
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
```

#### raw union and align layouts
```odin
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
```

#### raw union type punning
```odin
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
```

#### raw union nested in structs and arrays
```odin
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
```

#### raw union and aligned structs by value
```odin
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
```

#### raw union composite literals
```odin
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
```

#### fail struct directives
```odin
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
```

#### float int store forwarding f32 store u32 load
```odin
package main

main :: proc() -> int {
	b: u32
	(^f32)(&b)^ = 1.0
	return int(b)
}
```

#### float int store forwarding u32 store f32 load
```odin
package main

main :: proc() -> int {
	f: f32
	(^u32)(&f)^ = 0x4040_0000
	return f == 3.0 ? 1 : 0
}
```

#### float int store forwarding f64 store u64 load
```odin
package main

bits :: proc(f: f64) -> u64 {
	b: u64
	(^f64)(&b)^ = f
	return b
}

main :: proc() -> int {
	return int(bits(2.0) >> 52)
}
```

#### float int store forwarding u64 store f64 load
```odin
package main

from_bits :: proc(u: u64) -> f64 {
	f: f64
	(^u64)(&f)^ = u
	return f
}

main :: proc() -> int {
	return from_bits(0xc000_0000_0000_0000) == -2.0 ? 1 : 0
}
```

#### float int store forwarding f64 struct by value
```odin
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
```

#### float int store forwarding f32 pair struct by value
```odin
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
```

#### float int store forwarding raw union punning
```odin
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
```

#### mixed access sizes after zero init
```odin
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
```

#### two locals read through loops dead node
```odin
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
```

#### address taken locals in switch clauses
```odin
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
```

#### bit set enum operators
```odin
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
```

#### bit set integer ranges
```odin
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
```

#### bit set iteration
```odin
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
```

#### bit set storage and conversions
```odin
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
```

#### fail bit set declarations and conversions
```odin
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
```

#### card and count ones converted to other widths
```odin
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
```

#### bit field reads of every field kind
```odin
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
```

#### bit field writes and truncation
```odin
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
```

#### bit field through pointers and nested containers
```odin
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
```

#### bit field constants literals and conversions
```odin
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
```

#### fail bit field declarations and accesses
```odin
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
```

#### field tags
```odin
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
```

#### field tags in struct conversions
```odin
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
```

#### fail field tags in struct conversions
```odin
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
```

#### unsigned fixed point multiply of every integer width
```odin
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
```

#### int128 add and sub carry across the halves
```odin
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
```

#### int128 comparisons around the sign bit and equal high halves
```odin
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
```

#### int128 shifts by constant and runtime counts
```odin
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
```

#### int128 multiply overflowing into the high half
```odin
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
```

#### int128 transmute and memory layout
```odin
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
```

#### int128 conversions to and from every integer width
```odin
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
```

#### int128 globals constants fields arrays params and returns
```odin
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
```

#### int128 constant folding
```odin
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
```

#### int128 divide and modulo through libgcc
```odin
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
```

#### int128 float conversions through libgcc
```odin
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
```

#### fail int128 literals and unsupported uses
```odin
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
```

#### widen elimination
```odin
package main

main :: proc() -> int {
	@(static) v: u8 = 10
	return int(v + v * v - v & v ~ v | v)
}
```

#### atomic load and store of every width
```odin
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
```

#### atomic rmw ops return the old value
```odin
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
```

#### atomic rmw ops of every width with discarded results
```odin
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
```

#### atomic rmw ops of narrow widths keep the result
```odin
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
```

#### atomic compare exchange success and failure
```odin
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
```

#### atomic compare exchange keeps the expected value alive
```odin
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
```

#### atomic store keeps the stored value alive
```odin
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
```

#### atomic ops inside bounded loops
```odin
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
```

#### atomic ops through pointers and fields
```odin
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
```

#### atomic fences between plain memory ops
```odin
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
```

#### atomic ops mixed with plain loads and stores
```odin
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
```

#### atomic ops on signed narrow fields at offsets
```odin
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
```


#### thread local scalars load store and address
```odin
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
```

#### thread local struct through pointers inside loops
```odin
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
```

#### volatile load and store of every width
```odin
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
```

#### volatile accesses of the same address are not merged
```odin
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
```

#### volatile ops inside bounded loops
```odin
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
```

#### loop stores are not turned into memset or memcpy around volatile ops
```odin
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
```

#### volatile ops through pointers and fields
```odin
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
```

#### volatile ops mixed with plain loads and stores
```odin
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
```

#### conditional volatile ops are not speculated
```odin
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
```

#### sccp extension ranges
```odin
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
```

#### folded load is not moved into the loop below a store
```odin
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
```

#### simd word lanes compare whole words
```odin
package main

main :: proc() -> int {
	a: [8]u16 = {0x102, 0x201, 0x102, 0x102, 0x7, 0x102, 0x0, 0x302}
	n: u16 = 0x102
	v := transmute(#simd[8]u16)a
	m := intrinsics.simd_lanes_eq(v, (#simd[8]u16)(n))
	return int(transmute(u8)intrinsics.simd_extract_lsbs(m))
}
```

#### simd dword lanes compare whole dwords
```odin
package main

main :: proc() -> int {
	a: [4]u32 = {0x10002, 0x20002, 0x10002, 0x10003}
	n: u32 = 0x10002
	v := transmute(#simd[4]u32)a
	m := intrinsics.simd_lanes_eq(v, (#simd[4]u32)(n))
	return int(transmute(u8)intrinsics.simd_extract_lsbs(m))
}
```

#### simd qword lanes compare whole qwords
```odin
package main

main :: proc() -> int {
	a: [2]u64 = {0x1_0000_0002, 0x2_0000_0002}
	b: [2]u64 = {0x2_0000_0002, 0x2_0000_0002}
	m := intrinsics.simd_lanes_eq(transmute(#simd[2]u64)a, transmute(#simd[2]u64)b)
	return int(transmute(u8)intrinsics.simd_extract_lsbs(m))
}
```

<!-- bac/amd64/amd64.odin peep (.Simd_Extract_Lsbs) reused a byte compare mask
for a wider extracted lane, extracting the sign of the high byte instead of the
lowest bit of the lane. Expected 0x10b, got 0x20c. -->

#### simd byte compare mask extracted as wider lanes
```odin
package main

main :: proc() -> int {
	a: [16]u8 = {1, 2, 1, 9, 9, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0}
	m := intrinsics.simd_lanes_eq(transmute(#simd[16]u8)a, (#simd[16]u8)(1))
	words := int(transmute(u8)intrinsics.simd_extract_lsbs(transmute(#simd[8]u16)m))
	dwords := int(transmute(u8)intrinsics.simd_extract_lsbs(transmute(#simd[4]u32)m))
	return words + dwords * 0x100
}
```

#### simd arithmetic on vectors at odd offsets
```odin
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
```

#### commutative mul hi keeps its rax operand in place
```odin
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
```

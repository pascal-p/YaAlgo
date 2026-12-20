# Unit 04: Exact Integer Math, `Base.widen`, `promote_type` & Overflow Safety

**[Index](../README.md)** | **[Glossary](../reference/glossary.md)** | **[Style Guide](../reference/style-guide.md)**

> **Grounded in:** `Assignments/01-karatsuba-int-mult/julia/src/Karatsuba.jl`, `Assignments/01-strassen-algo/julia/src/Strassen.jl`, `Assignments/01-merge-sort/julia/src/MergeSort.jl`

---

## 1. Silent Wrapping & Two's-Complement Traps (vs. Python, C & Rust)

Unlike Python's arbitrary-precision `int`, Julia's default `Int` is a fixed-width machine integer (`Int64` on 64-bit platforms) that **wraps silently modulo `2^N`** on overflow — no `OverflowError`, no automatic promotion to `BigInt`.

> **C & Rust Connection:** Julia's fixed-width integer arithmetic matches C's *unsigned* wrap-around and Rust's `--release` wrapping semantics (unlike C's *signed* overflow, which is [Undefined Behavior](../reference/glossary.md#undefined-behavior), or Rust's debug-mode overflow panics). Because Julia wraps deterministically rather than trapping, bugs hide silently unless you guard against them.

### Four Concrete Traps We Hit in `Assignments/`

1. **Multiplication wrap:** `typemax(Int64) * 2 == -2`. Multiplying two `Int64`s whose product exceeds `2^63 - 1` silently corrupts the answer.
2. **The `abs(typemin(Int64))` trap:** Under [Two's-Complement Wrapping & `typemin` Trap](../reference/glossary.md#twos-complement), `typemin(Int64) == -2^63` has no positive `Int64` counterpart (`typemax(Int64) == 2^63 - 1`), so:
   ```julia
   abs(typemin(Int64)) == typemin(Int64)   # true! Still negative!
   ```
   Calling `abs(x)` before widening broke `Karatsuba` on `typemin(Int64)`.
3. **Unsigned underflow:** `UInt8(3) - UInt8(5)` wraps to `0xfe` (`254`), not `-2`.
   - In `julia_orig/karatsuba-int-mult.jl`, subtracting unsigned halves (`x₀ - x₁`) silently wrapped; we fixed it with unsigned-safe absolute differences (`dx = x₀ ≥ x₁ ? x₀ - x₁ : x₁ - x₀`) and sign tracking.
   - In `Karatsuba._sub_digits`, we widen each digit to `Int` (`va = Int(a[ix])`) before computing `va - vb - borrow`. By contrast, in `_grade_school_mul`, `prod[idx] + xi * y[jx] + carry` stays safely in `UInt8` because the maximum possible value is `9 + 9×9 + 9 = 99 ≤ 255 = typemax(UInt8)`.
4. **Midpoint overflow:** `(lo + hi) ÷ 2` overflows when `lo + hi > typemax(Int)`. In `MergeSort._mergesort!`, we compute the midpoint with an overflow-proof logical right shift:
   ```julia
   mid = lo + ((hi - lo) >>> 1)
   ```

---

## 2. Allocation-Free Safety with `Base.widen` & `promote_type`

Jumping straight to `BigInt` solves overflow, but every `BigInt` is a heap-allocated GMP struct that adds GC pressure. For fixed-width integers, [`Base.widen`](../reference/glossary.md#widen) steps up exactly one width on the stack:

```text
Int8 → Int16 → Int32 → Int64 → Int128 → BigInt
UInt8 → UInt16 → UInt32 → UInt64 → UInt128 → BigInt
```

Because `Int128` and `UInt128` are register/stack value types (zero heap allocation), multiplying any two `Int64` values fits in `Int128` with room to spare (`(2^63)^2 = 2^126 < 2^127`).

### Real Example: Widening Once at Entry (`Karatsuba.jl`)

```julia
function karatsuba(x::Integer, y::Integer; cutoff::Int = 16)
    cutoff ≥ 1 || throw(ArgumentError("cutoff must be ≥ 1, got $cutoff"))
    neg = (x < 0) ⊻ (y < 0)
    W = widen(promote_type(typeof(x), typeof(y)))
    if W === Bool
        return x & y
    elseif W <: Unsigned && neg
        W = BigInt
    end
    xd = digits(UInt8, abs(W(x)); base = 10)
    yd = digits(UInt8, abs(W(y)); base = 10)
    prod_digits = _karatsuba(xd, yd, cutoff)
    res = _digits_to_int(W, prod_digits)
    neg ? -res : res
end
```

Notice the order of operations:
- `W = widen(promote_type(typeof(x), typeof(y)))` resolves the widened type using [`promote_type`](../reference/glossary.md#promote-type) first.
- `abs(W(x))` converts `x` to `W` *before* taking `abs`, so `abs(Int128(typemin(Int64)))` yields `Int128(9223372036854775808)` cleanly.
- The `W === Bool` guard avoids `widen(Bool) === Bool` edge cases, and `W <: Unsigned && neg` promotes mixed signed/unsigned negative products to `BigInt` so `-res` never wraps.

### Real Example: Mixed-Type Containers (`Strassen.jl`)

```julia
T = promote_type(eltype(X), eltype(Y))
(m == 0 || k == 0 || p == 0) && return zeros(T, m, p)
```

Allocating the output matrix as `Matrix{eltype(X)}` would throw `InexactError` when multiplying `Matrix{Int}` by `Matrix{Float64}`. Using `promote_type` keeps the output [Type Stability](../reference/glossary.md#type-stability) intact and guarantees exact container typing.

---

## 3. Exact Integer Operations Over Lossy Floats

IEEE-754 `Float64` has only **53 bits of significand** (`2^53 ≈ 9.0 × 10^15`). Any integer larger than `2^53` loses its low-order bits when converted to `Float64` — so `log2`, `ceil`, `sqrt`, and `/` silently produce wrong answers on large `Int64`, `Int128`, or `BigInt` inputs.

### Idiomatic Exact Integer Toolbox

| Avoid (Lossy / Allocating) | Prefer (Exact & Zero-Alloc) | Why |
| :--- | :--- | :--- |
| `2^ceil(Int, log2(n))` | [`nextpow`](../reference/glossary.md#nextpow)`(2, n)` | Exact for all `Int64`/`Int128`/`BigInt`; `log2(2^53 + 1)` rounds down (`Strassen.jl`) |
| `length(string(x))` | `ndigits(x; base = 10)` | Zero heap allocation; `julia_orig/karatsuba-int-mult.jl` allocated a `String` per split |
| `(x ÷ b, x % b)` | [`divrem`](../reference/glossary.md#divrem)`(x, b)` | Single CPU division instruction returning both quotient and remainder |
| `floor(Int, sqrt(n))` | `isqrt(n)` | Exact integer square root `⌊√n⌋` for arbitrarily large integers |
| `ceil(Int, n / k)` | `cld(n, k)` (`fld` for floor) | Exact ceiling/floor integer division without float conversion |
| `(lo + hi) ÷ 2` | `lo + ((hi - lo) >>> 1)` | Overflow-proof midpoint (`MergeSort.jl`); `>>>` is logical (unsigned) right shift |

> **Subtlety (`%` vs. `mod`):** In Julia, `%` (`rem`) keeps the **dividend's** sign (`-1 % 10 == -1`, matching C/Rust `%`), whereas `mod` keeps the **divisor's** sign (`mod(-1, 10) == 9`, matching Python `%`). For non-negative digits (`Karatsuba.jl`), `%` and `mod` agree, and `%` compiles directly to a single remainder op.

---

## 4. Choosing the Right Overflow Strategy

| Strategy | Mechanism | Runtime Cost | When to Use |
| :--- | :--- | :--- | :--- |
| **Static bound proof** | Prove max intermediate fits in `T` (`9 + 9×9 + 9 = 99 ≤ 255`) | Zero | Tight inner kernels (`Karatsuba._grade_school_mul`) |
| **Widen once at entry** | `W = widen(promote_type(...))` (`Int64 → Int128`) | Near-zero (stack/registers) | Products or `abs(typemin)` of fixed-width inputs (`Karatsuba`) |
| **Checked arithmetic** | [`Base.Checked`](../reference/glossary.md#checked-arithmetic) (`checked_mul`, `add_with_overflow`) | ~1 branch / CPU overflow flag | When silent wrap is unacceptable and widening is unwanted |
| **Arbitrary precision** | `BigInt` (or `Vector{UInt8}` digits) | Heap allocation / GMP | Unbounded inputs exceeding 128 bits |

---

## 5. Micro-Challenges (REPL Practice)

### Challenge 1 — Trigger & Fix the Silent Traps
Run these three snippets in the Julia REPL and compare the buggy vs. fixed expressions:

```julia
# 1. typemin trap
x = typemin(Int64)
(abs(x), abs(widen(x)))

# 2. Unsigned underflow
(UInt8(3) - UInt8(5), Int(UInt8(3)) - Int(UInt8(5)))

# 3. Float64 53-bit precision cliff
n = Int64(2)^53 + 1
(2^ceil(Int, log2(n)), nextpow(2, n))
```

<details>
<summary>Reveal Expected Outcome</summary>

1. `abs(typemin(Int64))` returns `-9223372036854775808` (still negative!), whereas `abs(widen(x))` returns `Int128(9223372036854775808)`.
2. `UInt8(3) - UInt8(5)` wraps silently to `0xfe` (`254`), whereas widening to `Int` gives `-2`.
3. `log2(Int64(2)^53 + 1)` rounds `n` down to `Float64(2^53)`, so `2^ceil(Int, log2(n))` returns `2^53` (wrong — smaller than `n`!), whereas `nextpow(2, n)` returns the exact `2^54`.

</details>

### Challenge 2 — Measure Allocations: `ndigits` vs. `string` & `widen` vs. `BigInt`
Compare heap allocations in the REPL (warm up each call once first):

```julia
x = Int64(10)^15 + 7
y = Int64(10)^15 + 9
@allocated length(string(x))
@allocated ndigits(x)
@allocated widen(x) * widen(y)
@allocated big(x) * big(y)
```

<details>
<summary>Reveal Expected Outcome</summary>

`ndigits(x)` and `widen(x) * widen(y)` both allocate **0 bytes** (pure stack/register math), while `length(string(x))` allocates a heap `String` (~32–48 bytes) and `big(x) * big(y)` allocates multiple GMP `BigInt` buffers (~100+ bytes).

</details>

---

## 6. Flashcards (Active Recall)

<details>
<summary>Card 1: Why does <code>abs(typemin(Int64))</code> return a negative number in Julia, and how do you fix it?</summary>

In two's complement, `typemin(Int64) == -2^63` has no positive `Int64` representation (`typemax(Int64) == 2^63 - 1`), so `-typemin(Int64)` wraps back to `typemin(Int64)`. Widen *before* calling `abs`: `abs(widen(x))` yields `Int128(2^63)`.

</details>

<details>
<summary>Card 2: What does <code>Base.widen</code> return for <code>Int64</code>, <code>UInt64</code>, and <code>Int128</code>?</summary>

`widen(Int64) === Int128`, `widen(UInt64) === UInt128`, and `widen(Int128) === BigInt`. Widening `Int64 → Int128` stays stack-allocated with zero heap allocations.

</details>

<details>
<summary>Card 3: Why does <code>2^ceil(Int, log2(n))</code> fail for large <code>Int64</code> values, and what should you use instead?</summary>

`Float64` has only 53 bits of significand, so `log2(Int64(2)^53 + 1)` silently rounds `n` down to `2^53` and returns `2^53` instead of `2^54`. Use `nextpow(2, n)` for exact integer results.

</details>

<details>
<summary>Card 4: Why is <code>mid = lo + ((hi - lo) &gt;&gt;&gt; 1)</code> preferred over <code>(lo + hi) ÷ 2</code> in <code>MergeSort._mergesort!</code>?</summary>

When `lo` and `hi` are large positive indices, `lo + hi` can overflow `Int` and wrap negative. Subtracting `hi - lo` first cannot overflow for `hi ≥ lo ≥ 0`, and logical right shift `>>> 1` divides by 2 safely.

</details>

<details>
<summary>Card 5: How do <code>%</code> (<code>rem</code>) and <code>mod</code> differ on negative numbers in Julia?</summary>

`%` (`rem`) keeps the sign of the **dividend** (`-1 % 10 == -1`, like C/Rust `%`), whereas `mod` keeps the sign of the **divisor** (`mod(-1, 10) == 9`, like Python `%`).

</details>

<details>
<summary>Card 6: When should you reach for <code>Base.Checked</code> instead of <code>Base.widen</code>?</summary>

Use `Base.Checked` (`checked_add`, `checked_mul`, `add_with_overflow`) when you want fixed-width arithmetic to **detect or throw `OverflowError`** rather than silently wrap or widen the return type.

</details>

---

## 7. Retrieval Quiz

### Question 1 of 5 • Two's-Complement `typemin` Trap
What does `abs(typemin(Int64))` evaluate to in Julia?
- **A.** It automatically promotes the result to `Int128(9223372036854775808)`.
- **B.** It throws an `OverflowError` because `2^63` exceeds `typemax(Int64)`.
- **C.** It silently wraps back to `typemin(Int64)`, remaining negative.
- **D.** It returns `typemax(Int64)` by clamping the magnitude to `2^63 - 1`.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: C.** Julia's fixed-width integers wrap silently in two's complement; `-(-2^63)` has no `Int64` representation and wraps back to `-2^63` (`typemin(Int64)`). Always widen first (`abs(widen(x))`).

</details>

### Question 2 of 5 • `Base.widen` & Heap Allocations
Why does `Karatsuba.karatsuba(x::Integer, y::Integer)` compute `W = widen(promote_type(typeof(x), typeof(y)))` instead of always converting inputs to `BigInt`?
- **A.** Widening `Int64` to `Int128` prevents overflow while staying stack-allocated and GC-free.
- **B.** `BigInt` does not support `divrem` or `digits` for base-10 conversion in Julia.
- **C.** `Base.widen` throws an `OverflowError` automatically whenever a product exceeds `Int64`.
- **D.** Converting to `BigInt` causes silent wrapping when multiplying two negative numbers.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: A.** `widen(Int64)` is `Int128`, a register/stack value type that holds any product of two `Int64`s with zero GMP heap allocations, while still falling back to `BigInt` for `Int128` or mixed signed/unsigned negative products.

</details>

### Question 3 of 5 • Exact Integer Math vs. `Float64`
Why did we replace `2^ceil(Int, log2(n))` with `nextpow(2, n)` in `Strassen.jl`?
- **A.** Because `log2` allocates a temporary `Vector{Float64}` on every matrix padding call.
- **B.** Because `ceil(Int, ...)` is deprecated in Julia 1.10 in favor of `cld`.
- **C.** Because `2^k` returns a `Float64` whenever `k` exceeds thirty-two bits.
- **D.** Because `Float64` has only 53 bits of precision and rounds large `Int64` values inaccurately.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: D.** Any integer above `2^53` loses low-order bits when converted to `Float64` (e.g., `log2(Int64(2)^53 + 1)` rounds down to `53.0`). `nextpow(2, n)` uses exact integer bit operations and is always accurate.

</details>

### Question 4 of 5 • Unsigned Arithmetic Safety
In `Karatsuba.jl`, why does `_grade_school_mul` keep `prod[idx] + xi * y[jx] + carry` in `UInt8`, whereas `_sub_digits` converts digits to `Int` before subtracting?
- **A.** Because `UInt8` multiplication promotes automatically to `Int64`, while subtraction does not.
- **B.** Because `9 + 9×9 + 9 = 99 ≤ 255` never overflows `UInt8`, whereas `va - vb` can underflow below `0`.
- **C.** Because `UInt8` subtraction throws an `InexactError` whenever the right operand is larger.
- **D.** Because `Int` subtraction enables SIMD vectorization while `UInt8` addition prevents it.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: B.** For base-10 digits (`0x00:0x09`), `9 + 9×9 + 9 = 99` fits safely in `UInt8` (`≤ 255`). In subtraction, `va - vb - borrow` can be negative (e.g., `3 - 5 = -2`), which would silently wrap to `0xfe` (`254`) in `UInt8`.

</details>

### Question 5 of 5 • Mixed-Type Matrix Promotion
Why does `Strassen.strassen(X, Y)` allocate its output matrix with `T = promote_type(eltype(X), eltype(Y))` instead of `eltype(X)`?
- **A.** Because `zeros(eltype(X), m, p)` always returns a type-unstable `Matrix{Any}` container.
- **B.** Because `promote_type` automatically widens `Int64` matrices to `Int128` to avoid overflow.
- **C.** Because multiplying `Matrix{Int}` by `Matrix{Float64}` would otherwise fail with `InexactError`.
- **D.** Because Julia forbids indexing a `Matrix{Int}` inside an `@inbounds` loop with floats.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: C.** Assigning a non-integer `Float64` product into a `Matrix{Int}` throws `InexactError`. `promote_type(Int, Float64) == Float64` chooses the right common concrete element type at compile time.

</details>

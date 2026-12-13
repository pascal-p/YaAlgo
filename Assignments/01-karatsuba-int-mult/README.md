# Karatsuba’s integer multiplication algorithm

**[Assignments Hub](../README.md)** | **[Course Guide (C01 — Week 1)](../../C01/w01/README.md)**

Implement Karatsuba’s integer multiplication algorithm in your favorite programming language. To get the most out of this problem, your program should invoke the language’s multiplication operator only on pairs of single-digit numbers.  

For a concrete challenge, what’s the product of the following two 64-digit numbers?  
`3141592653589793238462643383279502884197169399375105820974944592`  
`2718281828459045235360287471352662497757247093699959574966967627`  

ref. Coursera/Stanford Algorithms [Divide and Conquer, Sorting and Searching, and Randomized Algorithms](https://www.coursera.org/learn/algorithms-divide-conquer)

## Examples

To compute the product of 12345 and 6789, where `B=10`, choose `m=3`. 
We use m right shifts for decomposing the input operands using the resulting base (B<sup>m</sup> = 1000), as:  

<pre>
    12345 = 12 × 1000 + 345  
    6789 = 6 × 1000 + 789
</pre>

Only three multiplications, which operate on smaller integers, are used to compute three partial results:  

<pre>
    z<sub>2</sub> = 12 × 6 = 72
    z<sub>0</sub> = 345 × 789 = 272205
    z<sub>1</sub> = (12 + 345) × (6 + 789) - z<sub>2</sub> - z<sub>0</sub> = 357 × 795 - 72 - 272205 = 283815 - 72 - 272205 = 11538$
</pre>

We get the result by just adding these three partial results, shifted accordingly (and then taking carries into account by decomposing these three inputs in base 1000 like for the input operands):

<pre>
  result = z<sub>2</sub> × B<sup>(m × 2)</sup> + z<sub>1</sub> × B<sup>m</sup> + z<sub>0</sub>, i.e.
  result = 72 × 1000<sup>2</sup> + 11_538 × 1000 + 272_205 = 83_810_205
</pre>

## Baseline Audit & Bug Fixes (`julia_orig/`)

Auditing [julia_orig/karatsuba-int-mult.jl](julia_orig/karatsuba-int-mult.jl) uncovered three correctness bugs (now covered by regression tests in [test/runtests.jl](test/runtests.jl)):

1. **Silent fixed-width integer overflow:** `power10(m)` returned `Int64` for `m ≤ 18`, so products of two `Int64` inputs exceeding `typemax(Int64)` (e.g. `10^10 × 10^10` or `typemax(Int64)^2`) silently wrapped around.
2. **Unsigned underflow (`StackOverflowError`):** Computing `x₀ - x₁` and `y₁ - y₀` directly on `Unsigned` inputs (e.g. `UInt64(1234) × UInt64(5678)`) wrapped around to huge 20-digit values, causing infinite recursion.
3. **Negative inputs & base-case bypass:** The base case `(x < 10 || y < 10)` short-circuited on any negative number (including negative recursive differences `x₀ - x₁`), bypassing Karatsuba and overflowing on large negative `Int64` values (e.g. `typemin(Int64)^2` evaluated to `0`).

### Why `widen` + unsigned-safe differences over unconditional `BigInt`

- **Rejected initial approach (`BigInt` promotion):** Converting all inputs to `BigInt` at entry would fix all three bugs, but it feels like cheating on fixed-width inputs and forces heap allocations (GMP) on every recursive step even when the result fits in a native register type (`Int16`..`Int128`, `UInt16`..`UInt128`).
- **Chosen approach (`Base.widen` + unsigned-safe `dx, dy`):**
  - Widening inputs once at entry (`W = widen(promote_type(typeof(x), typeof(y)))`) keeps the calculation type-stable and allocation-free for all `Int8`..`Int64` and `UInt8`..`UInt64` inputs, guarantees `abs(W(typemin(Int64)))` cannot overflow, and only promotes to `BigInt` for `Int128`/`UInt128`/`BigInt` (or mixed signed/unsigned negative products).
  - Computing absolute differences `dx = |x₀ - x₁|` and `dy = |y₁ - y₀|` with a sign flag avoids subtraction underflow for `Unsigned` types because `z₂ + z₀ ≥ dx * dy` always holds.
  - Extending `power10(m)` with `Int128(10)^m` for `m ≤ 38` prevents `Int64`/`UInt64` inputs from unnecessarily promoting to `BigInt`.

## Original vs. Modern Implementation

| Aspect | Original ([julia_orig/karatsuba-int-mult.jl](julia_orig/karatsuba-int-mult.jl)) | Modern ([julia/src/Karatsuba.jl](julia/src/Karatsuba.jl)) |
| :--- | :--- | :--- |
| **Representation** | Julia `Integer` arithmetic (`divrem`, `power10`, `length(string(x))`) | Little-endian base-10 `Vector{UInt8}` (`digits[1]` is $10^0$) |
| **Single-digit `*` rule** | Uses multi-digit `*` / `divrem` for shifts and splits | Strictly single-digit `UInt8 * UInt8` in `_grade_school_mul` (no multi-digit `*`) |
| **Base case** | `x < 10 \|\| y < 10` | Configurable `cutoff::Int = 16` (`cutoff = 1` exercises pure single-digit recursion) |
| **Memory & type stability** | Allocates `String` per `split`; abstract `::Integer` annotations | Zero-copy `@view` splits with concrete `SubArray` types; type-stable helpers |
| **Public API** | `karatsuba(x::Integer, y::Integer)` | Multiple dispatch: `AbstractVector{UInt8}`, `Integer` (widened), `AbstractString` |
| **Shared tests** | [test/runtests.jl](test/runtests.jl) (`--orig`: 28 tests) | [test/runtests.jl](test/runtests.jl) (`--modern`: 51 tests) |

### Running Checks & Tests

From `Assignments/`:
```bash
julia --project=. tools/check.jl 01-karatsuba-int-mult --orig --jet
julia --project=. tools/check.jl 01-karatsuba-int-mult --modern --fmt --jet
```

## Lessons Learned

- **Widening over unconditional `BigInt`:** `W = widen(promote_type(typeof(x), typeof(y)))` eliminates fixed-width overflow and the `abs(typemin(Int64))` two's-complement trap while staying register-based and type-stable for `Int8..Int64` and `UInt8..UInt64`.
- **Unsigned-safe Karatsuba differences:** Computing `dx = |x₀ - x₁|` and `dy = |y₁ - y₀|` with a sign check avoids `Unsigned` subtraction underflow because `z₂ + z₀ ≥ dx * dy` always holds.
- **Public-boundary validation + private kernel:** Validating inputs (`cutoff ≥ 1`, digits in `0x00:0x09`, valid decimal characters) once at the public entry points keeps the recursive `_karatsuba` kernel free of redundant `O(n)` scans.
- **Julia `resize!` & `@view` gotchas:** `resize!(v, n)` leaves newly grown elements uninitialized (must be zero-filled before accumulation), and using `@view x[(mx+1):nx]` instead of `m < nx ? (@view ...) : UInt8[]` keeps both branches type-stable as `SubArray`.

## Version compatibility
This exercise has been tested on Julia versions >=1.10 (verified on Julia 1.13).


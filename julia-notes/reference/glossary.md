# Idiomatic Julia Terminology Glossary

**[Index](../README.md)** | **[Style Guide](style-guide.md)**

Living reference of Julia macros, compiler concepts, memory invariants, and idiomatic contracts used across `julia-notes/` and `Assignments/`. Every entry has a stable lowercase `#slug` anchor shared identically between `glossary.md` and `glossary.html`.

---

## Macros & Indexing

<a id="inbounds"></a>
### `@inbounds`
Macro that instructs the Julia compiler to elide runtime `BoundsError` checks for array indexing inside its scope. Because removing potential exception paths unlocks [LLVM](#llvm) auto-vectorization ([SIMD](#simd)) and [LICM](#licm), it is critical in hot inner loops — but it is an unsafe contract: an out-of-bounds index triggers [Undefined Behavior](#undefined-behavior). Verify with `julia --check-bounds=yes`.

<a id="propagate-inbounds"></a>
### `Base.@propagate_inbounds`
Macro placed on a small indexing helper function so it inherits the caller's `@inbounds` context rather than unconditionally disabling bounds checks. Safe when called directly; zero-overhead when called inside an `@inbounds` loop.

<a id="views"></a>
### `@views` / `@view`
Macros that turn array slice syntax (`A[lo:hi]`, `X[1:h, 1:h]`) into zero-copy [`SubArray`](#subarray) views rather than allocating copied sub-arrays. Crucial for divide-and-conquer recursion (`Karatsuba.jl`, `Strassen.jl`).

<a id="subarray"></a>
### `SubArray`
Concrete lazy array view type returned by `view` / `@view`. Holds a reference to the parent array and index ranges/strides with zero element copying. Mixing a `SubArray` branch with a `Vector` branch in a ternary causes a type instability (`Union{SubArray, Vector}`).

<a id="undef-initialization"></a>
### `undef` Initialization
Array constructor tag (`Vector{UInt8}(undef, n)`, `Matrix{T}(undef, m, n)`) that allocates memory without zero-filling it (like C `malloc`). Saves a zeroing pass when every element will be overwritten before being read, but reading an unwritten slot yields arbitrary garbage ([Undefined Behavior](#undefined-behavior)).

<a id="resize-uninitialized"></a>
### `resize!` Uninitialized Tail Pitfall
Calling `resize!(v, n)` to grow a `Vector` beyond its current length leaves the newly exposed tail `v[(old_len + 1):n]` **uninitialized** (may contain stale or arbitrary bytes). Always explicitly zero-fill (`v[(old_len + 1):n] .= 0x00`) before accumulating into grown slots (see `Karatsuba._add_at_offset!`).

<a id="similar-and-copyto"></a>
### `similar` / `copyto!` / `sizehint!`
Core workspace primitives: `similar(v)` allocates an uninitialized array matching `v`'s type and shape (`MergeSort.merge_sort!`); `copyto!` performs fast bulk memory copies (often `memmove`/`memcpy`) without allocating; `sizehint!(v, n)` pre-reserves backing capacity to avoid repeated reallocations during `push!`.

<a id="broadcast-fusion"></a>
### Broadcast Fusion (Dot Syntax `.=`, `.+`)
Julia compiler guarantee that chained dotted operations (`A .= B .+ C .- D`) fuse at the syntax level into a single loop with zero intermediate temporary array allocations, unlike non-dotted `A = B + C - D` which allocates a new array for each operator.

---

## Compiler & Hardware Performance

<a id="simd"></a>
### `SIMD` (Single Instruction, Multiple Data)
CPU vector instructions (e.g., AVX2/AVX-512, NEON) that apply one arithmetic operation across 4–16 packed lanes in a single cycle. In Julia, [LLVM](#llvm) auto-vectorizes tight contiguous loops only when control flow is predictable — removing bounds checks with [`@inbounds`](#inbounds) is often the prerequisite.

<a id="llvm"></a>
### `LLVM` (Low-Level Virtual Machine)
The compiler backend Julia's JIT uses to lower typed Julia IR into native machine code. Inspect LLVM IR directly in the REPL via `@code_llvm` and native assembly via `@code_native`.

<a id="licm"></a>
### `LICM` (Loop-Invariant Code Motion)
An [LLVM](#llvm) optimization pass that hoists loop-invariant loads, bounds checks, or computations outside a loop. Potential exceptions (such as unchecked `BoundsError` throws) can block LICM from reordering or hoisting memory accesses.

<a id="column-major"></a>
### Column-Major Order
Memory layout used by Julia (and Fortran/MATLAB, opposite of C/Python row-major): elements along the **first** dimension (`M[i, j]` varying `i`) are contiguous in memory. Iterating with columns (`j`) in the outer loop and rows (`i`) in the inner loop maximizes CPU [Cache Line](#cache-line) utilization and [SIMD](#simd) throughput (see `Strassen._mul_naive!`).

<a id="stride"></a>
### Stride
The number of elements in memory between consecutive entries along a given array dimension. In an `m × n` column-major Julia matrix, the row stride is `1` (contiguous) and the column stride is `m`. Inspect strides in the REPL with `strides(M)`.

<a id="cache-line"></a>
### Cache Line
The fixed-size block of memory (typically **64 bytes** = 8 `Float64` or `Int64` values) transferred between RAM and CPU L1/L2 caches on every load. Stride-1 access uses every byte of each fetched cache line; large-stride access wastes most of each line and stalls on cache misses.

---

## Type System & Dispatch

<a id="type-stability"></a>
### Type Stability
Property of a function whose return type depends solely on the **types** of its arguments, not their runtime values. Type-stable functions allow Julia's compiler to unbox values into registers and eliminate dynamic dispatch. Verify with [`@code_warntype`](#code-warntype) or [`JET.jl`](#jet).

<a id="boxing"></a>
### Boxing (Heap Boxing)
Wrapping a value in a heap-allocated tagged container (conceptually like Rust's `Box<dyn Any>` or C's `void*` with a type tag) when the compiler cannot prove a concrete type at compile time (e.g., elements of `Vector{Any}`, abstract struct fields, or `Core.Box` captured variables). Adds heap allocations, pointer indirection, and runtime dispatch overhead.

<a id="type-invariance"></a>
### Type Invariance
Julia's rule that parametric types do not inherit subtyping from their type parameters: `Vector{Int} <: Vector{Real}` is `false`, even though `Int <: Real`. Use covariant [`UnionAll`](#unionall) bounds (`AbstractVector{<:Real}`) in method signatures while keeping concrete containers (`Vector{Int}`) invariant for unboxed flat memory layout.

<a id="union-splitting"></a>
### Small-Union Splitting
Compiler optimization in which Julia handles small `Union` types (typically ≤ 3–4 concrete types, such as `Union{Int, Nothing}` or a two-closure comparator union) by emitting fast inline type-tag branches instead of heap [Boxing](#boxing) and dynamic dispatch. Shown in yellow in [`@code_warntype`](#code-warntype).

<a id="function-barrier"></a>
### Function Barrier
Design pattern that isolates a dynamic or type-unstable step in an outer function and passes the resulting value into a typed inner kernel (e.g., `MergeSort.merge_sort!` passing `cmp` into `_mergesort!(..., cmp::F)`). Dynamic dispatch occurs **once** at the call boundary, and the hot inner loop runs fully specialized on concrete types.

<a id="multiple-dispatch"></a>
### Multiple Dispatch
Julia's core polymorphism mechanism: the method invoked at a call site is selected based on the runtime/inferred types of **all** positional arguments, not just a single receiver object. Enables clean multi-entry APIs like `karatsuba(::AbstractVector{UInt8}, ...)`, `karatsuba(::Integer, ...)`, and `karatsuba(::AbstractString, ...)`.

<a id="type-piracy"></a>
### Type Piracy
Defining or extending a method on a function you do not own (e.g., `Base.+`) for argument types you also do not own (e.g., `String`). Because method tables are global, type piracy silently alters behavior across unrelated packages and triggers invalidations; always wrap foreign types in your own `struct` or define your own function.

<a id="method-ambiguity"></a>
### Method Ambiguity
Dispatch conflict occurring when two methods match a call equally well and neither signature is strictly more specific than the other (e.g., `f(::Int, ::Real)` vs. `f(::Real, ::Int)` called with `f(1, 2)`), throwing a `MethodError` at runtime. Resolve by defining the specific intersection method `f(::Int, ::Int)` or keeping signatures orthogonal.

<a id="function-specialization"></a>
### Function Specialization
Julia automatically compiles specialized machine code for concrete argument types, **except** that higher-order `Function` arguments are not specialized by default unless parameterized (`cmp::F where {F}`). Parameterizing `cmp::F` in `MergeSort._mergesort!` lets the compiler inline `isless`/`by`/`rev` with zero dynamic dispatch.

<a id="unionall"></a>
### `UnionAll`
An abstract type representing the union over all values of a type parameter, written `Vector{T} where {T}` (equivalent to `Vector`) or `Matrix{<:Real}`. Useful in method signatures, but never as a struct field or container element type (which causes heap boxing).

<a id="widen"></a>
### `Base.widen`
Standard library function that promotes a numeric type or value to the next larger width (`Int8 → Int16 → Int32 → Int64 → Int128 → BigInt`, `UInt64 → UInt128 → BigInt`). Widening inputs once at entry (`W = widen(promote_type(typeof(x), typeof(y)))`) prevents multiplication overflow and the two's-complement `abs(typemin(Int64))` trap while staying type-stable and allocation-free.

<a id="promote-type"></a>
### `promote_type`
Standard library function returning the common promoted type for a set of types (e.g., `promote_type(Int, Float64) == Float64`). Used when allocating output containers for mixed-type inputs (e.g., `Matrix{Int} × Matrix{Float64}` in `Strassen.jl`) to avoid `InexactError`.

<a id="twos-complement"></a>
### Two's-Complement Wrapping & `typemin` Trap
Fixed-width integers in Julia wrap silently modulo `2^N` on overflow (unlike Python's arbitrary-precision `int`). In signed two's complement, `typemin(Int64) == -2^63` has no positive `Int64` representation, so `abs(typemin(Int64)) == typemin(Int64)` remains negative unless widened first with [`Base.widen`](#widen).

<a id="divrem"></a>
### `divrem` / `÷` / `%`
Exact integer division primitives: `divrem(x, b)` computes `(x ÷ b, x % b)` in a single CPU instruction (quotient truncated toward zero and remainder with dividend's sign). Prefer `divrem`, `÷`, `%`, `fld`, and `cld` over floating-point `/` to avoid precision loss.

<a id="nextpow"></a>
### `nextpow` / `ndigits` / `isqrt`
Exact integer math functions in `Base` that avoid lossy `Float64` conversions (53-bit significand limit) and temporary allocations: `nextpow(2, n)` finds the smallest power of two `≥ n` (`Strassen.jl`), `ndigits(x; base = 10)` counts digits without allocating a `String`, and `isqrt(n)` computes exact `⌊√n⌋`.

<a id="checked-arithmetic"></a>
### `Base.Checked` (Checked Arithmetic)
Standard library submodule providing overflow-checking operations (`checked_add`, `checked_sub`, `checked_mul`, `add_with_overflow`) that throw `OverflowError` (or return `(result, overflowed)`) instead of silently wrapping. Useful when silent wrap-around is unacceptable and widening is not desired.

---

## Contracts, Safety & Tooling

<a id="bang-convention"></a>
### `!` Convention
Julia naming convention signaling that a function mutates one or more of its arguments (typically the first). Idiomatic `!` functions (`merge_sort!`, `_add_at_offset!`) mutate the target in-place and return it (`res === target`); non-mutating counterparts (`merge_sort`) return a fresh copy without aliasing the input.

<a id="isless-vs-lt"></a>
### `isless` vs. `<` (Total Ordering & Sort Stability)
Standard sorting predicate difference: `<` follows IEEE-754 (`NaN < x` and `x < NaN` are both `false`, and `-0.0 < 0.0` is `false`), which breaks total ordering. `isless` defines a strict total order (`isless(-0.0, 0.0) == true`, `NaN` sorts to the end) and is the idiomatic default `lt = isless` for stable sorting (`MergeSort.jl`).

<a id="public-boundary-pattern"></a>
### Public-Boundary Pattern
Idiomatic architecture separating **public entry points** (which validate invariants once and throw standard exceptions like `ArgumentError` or `DimensionMismatch`) from a **private recursive/inner kernel** (which trusts validated preconditions and uses [`@inbounds`](#inbounds) with zero redundant validation overhead).

<a id="undefined-behavior"></a>
### Undefined Behavior (`UB`)
Program behavior for which the language makes no guarantees — e.g., out-of-bounds indexing inside [`@inbounds`](#inbounds) or reading uninitialized elements after `resize!(v, n)` without zero-filling. May silently corrupt memory, produce wrong answers, or crash with `SIGSEGV`.

<a id="code-warntype"></a>
### `@code_warntype`
REPL introspection macro (`@code_warntype f(args...)`) that displays Julia's type-inferred lowered IR for a specific call. Highlights abstract types, `Any`, and `Core.Box` in **red** (likely performance bugs) and small `Union` types handled by [Small-Union Splitting](#union-splitting) in **yellow**.

<a id="jet"></a>
### `JET.jl`
Static analysis package for Julia that runs abstract interpretation over code to catch undefined variables, method errors, and type instabilities without executing tests. Integrated into `Assignments/tools/check.jl` via `--jet`.

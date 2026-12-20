# Unit 03: Type Stability, `UnionAll`, `JET` & Compiler Inference

**[Index](../README.md)** | **[Glossary](../reference/glossary.md)** | **[Style Guide](../reference/style-guide.md)**

> **Grounded in:** `Assignments/01-merge-sort/julia/src/MergeSort.jl`, `Assignments/01-strassen-algo/julia/src/Strassen.jl`, `Assignments/01-karatsuba-int-mult/julia/src/Karatsuba.jl`

---

## 1. What Type Stability Means (Registers vs. Boxing)

A function satisfies [Type Stability](../reference/glossary.md#type-stability) when its return type — and the types of its local variables across branches and loop iterations — depend strictly on the **types** of its arguments, never on their runtime **values**.

When Julia's type inference proves a concrete type (`Int64`, `Float64`, `Vector{UInt8}`), [LLVM](../reference/glossary.md#llvm) emits unboxed machine code operating directly in CPU registers and contiguous memory. When inference degrades to `Any` or an abstract type, Julia falls back to heap [Boxing](../reference/glossary.md#boxing), pointer indirection, and runtime method lookup on every operation.

> **C & Rust Connection:** Concrete type inference in Julia produces the same monomorphized, unboxed codegen as Rust generics (`fn sum<T>(v: &[T])`). A type-unstable `Any` variable or `Vector{Any}` is the mechanical equivalent of Rust's `Vec<Box<dyn Any>>` or C's `void*` array with runtime tag checks.

### Concrete Patterns from `Assignments/`

1. **Type-stable output type (`Strassen.strassen`):**
   `T = promote_type(eltype(X), eltype(Y))` uses [`promote_type`](../reference/glossary.md#promote-type) on argument *types* alone. Every exit path (empty matrix, naive base case, Strassen recursion) returns a concrete `Matrix{T}`:
   ```julia
   T = promote_type(eltype(X), eltype(Y))
   (m == 0 || k == 0 || p == 0) && return zeros(T, m, p)
   ```
2. **Classic instability traps to avoid:**
   - Initializing an accumulator with the wrong literal (`s = 0` then `s += v[ix]` on a `Vector{Float64}` changes `s` from `Int` to `Float64` on iteration 1; use `s = zero(eltype(v))`).
   - Returning an untyped empty literal `[]` (`Vector{Any}`) instead of a concrete empty container like `UInt8[]` or `T[]`.
3. **Subtle value-dependent case (`Karatsuba.karatsuba(x::Integer, y::Integer)`):**
   ```julia
   neg = (x < 0) ⊻ (y < 0)
   W = widen(promote_type(typeof(x), typeof(y)))
   if W === Bool
       return x & y
   elseif W <: Unsigned && neg
       W = BigInt
   end
   ```
   For two signed `Int64` inputs, `W` is statically `Int128` (`W <: Unsigned` is constant-folded away at compile time). For mixed signed/unsigned inputs like `karatsuba(-5, UInt64(3))`, `promote_type(Int64, UInt64)` is `UInt64`, so `W` starts as `UInt128` and switches to `BigInt` only when `neg == true` — a runtime value! Inference therefore produces `Union{UInt128, BigInt}` for mixed signed/unsigned calls.

---

## 2. Concrete Types, `UnionAll` & Type Invariance

Julia's type system has three distinct layers you must keep straight:

| Kind | Example | Use in Signatures? | Use in Containers / Struct Fields? |
| :--- | :--- | :---: | :---: |
| **Concrete** | `Vector{Int64}`, `Matrix{Float64}` | Rarely (too restrictive) | **Always** (`UInt8[]`, `Matrix{T}`) |
| **Abstract** | `AbstractVector{Int64}`, `Number` | **Yes** | **Never** (forces heap boxing) |
| **[`UnionAll`](../reference/glossary.md#unionall)** | `Vector` (`Vector{T} where {T}`), `AbstractMatrix{<:Number}` | **Yes** | **Never** (forces heap boxing) |

### The Type Invariance Gotcha

Parametric types in Julia obey [Type Invariance](../reference/glossary.md#type-invariance): even though `Int <: Real`, `Vector{Int} <: Vector{Real}` is **`false`**.

```julia
Int <: Real                   # true
Vector{Int} <: Vector{Real}   # false! (invariant)
Vector{Int} <: Vector{<:Real} # true!  (UnionAll: Vector{T} where {T<:Real})
```

Why? A `Vector{Real}` must allow `push!(v, 3.14)`, which would corrupt a flat unboxed `Vector{Int}` buffer in memory. Keeping concrete containers invariant is what allows Julia to store `Vector{Int64}` as a raw contiguous C array of 8-byte integers rather than an array of boxed pointers.

### Real Examples from `Strassen.jl`
- **Public signature (flexible `UnionAll`):**
  ```julia
  function strassen(X::AbstractMatrix{<:Number}, Y::AbstractMatrix{<:Number}; cutoff::Int = 32)
  ```
- **Workspace container (strictly concrete):**
  ```julia
  ws = NTuple{3,Matrix{T}}[]   # concrete element type: NTuple{3, Matrix{Float64}}
  ```
  Writing `ws = []` or `ws = NTuple{3,Matrix}[]` would store an abstract `UnionAll` element type, boxing every tuple lookup inside `_strassen!`.

---

## 3. Small-Union Splitting, Function Barriers & `::Type{T}`

Not every `Union` destroys performance, and not every dynamic decision needs to leak into a hot loop.

### Small-Union Splitting
When a variable has a tiny `Union` of concrete types (typically ≤ 3–4 types, like `Union{Int, Nothing}` from `findfirst`), Julia applies [Small-Union Splitting](../reference/glossary.md#union-splitting): instead of boxing on the heap, the compiler emits an inline type-tag check and compiles specialized branches directly into the function body.

### Function Barriers (`MergeSort.jl`)
Look at `MergeSort._make_cmp` and `MergeSort.merge_sort!`:

```julia
@inline function _make_cmp(lt::L, by::B, rev::Bool) where {L,B}
    if by === identity
        return rev ? ((a, b) -> lt(b, a)) : lt
    end
    rev ? ((a, b) -> lt(by(b), by(a))) : ((a, b) -> lt(by(a), by(b)))
end

function merge_sort!(v::AbstractVector; lt = isless, by = identity, rev::Bool = false, cutoff::Int = 16)
    cutoff ≥ 1 || throw(ArgumentError("cutoff must be ≥ 1, got $cutoff"))
    length(v) ≤ 1 && return v
    buf = similar(v)
    cmp = _make_cmp(lt, by, rev)
    _mergesort!(v, buf, firstindex(v), lastindex(v), cutoff, cmp)
    v
end
```

Because `rev` is a runtime `Bool`, `_make_cmp` returns a 2-element `Union` of two different function types (`typeof(isless)` vs. the reversed closure). Passing `cmp` into `_mergesort!(..., cmp::F) where {F}` acts as a [Function Barrier](../reference/glossary.md#function-barrier) paired with [Function Specialization](../reference/glossary.md#function-specialization): Julia dispatches **once** at the call to `_mergesort!`, and the entire `O(n log n)` recursion and insertion-sort inner loop run 100% monomorphized with `cmp` inlined!

### Specializing on Types with `::Type{T}`
In `Strassen._build_workspace` and `Karatsuba._digits_to_int`, a type itself is passed as an argument:

```julia
function _build_workspace(::Type{T}, n::Int, cutoff::Int) where {T}
    ws = NTuple{3,Matrix{T}}[]
    ...
end

function _digits_to_int(::Type{T}, d::AbstractVector{UInt8})::T where {T<:Integer}
    acc = zero(T)
    ...
end
```

Writing `T::DataType` instead of `::Type{T} where {T}` prevents the compiler from specializing on the *value* of `T` (e.g. `Float64` vs. `Int64`), collapsing the inferred return type to an abstract `UnionAll` (`Vector{NTuple{3, Matrix}}` or `Any`). Using `::Type{T}` lifts `T` into the type domain so every return type and allocation is concrete.

---

## 4. Inspecting Inference: `@code_warntype` & `JET.jl`

Julia gives you two complementary tools to verify type stability before reaching for benchmarks:

| Tool | Scope | Primary Use | What to Watch For |
| :--- | :--- | :--- | :--- |
| [`@code_warntype`](../reference/glossary.md#code-warntype) | Single call in REPL | Inspect local variables & return type of one method | **Red** (`Any`, `Abstract*`, `Core.Box`) = fix; **Yellow** (small `Union`) = usually fine |
| [`JET.jl`](../reference/glossary.md#jet) `@report_call` (`check.jl --jet`) | Whole call graph | Static correctness: undefined vars, bad dispatches, broken branches | Any reported error is a real or latent bug |
| `JET.@report_opt` | Whole call graph | Static performance: runtime dispatch, type instabilities across callees | Flags every dynamic dispatch in hot paths |

### Reading `@code_warntype` Output
```julia
@code_warntype Strassen._build_workspace(Float64, 64, 32)
# Body::Vector{Tuple{Matrix{Float64}, Matrix{Float64}, Matrix{Float64}}}   <-- concrete (blue/default)!
```
- **Body type (final line):** Should be a concrete type (no red, no abstract `Vector`, no `Any`).
- **Red annotations:** `Any`, abstract types (`AbstractVector`), `UnionAll` (`Matrix`), or `Core.Box` (a captured variable reassigned inside a closure). Always investigate red inside hot loops.
- **Yellow annotations:** Small unions like `Union{Nothing, Int64}` or `Union{typeof(isless), var"#1#2"}` — handled cheaply by small-union splitting, especially when isolated above a function barrier.

---

## 5. Micro-Challenges (REPL Practice)

### Challenge 1 — Spotting & Fixing Accumulator Instability
Compare two functions summing a `Vector{Float64}` of `100_000` elements:

```julia
function sum_unstable(v::AbstractVector)
    s = 0
    @inbounds for ix ∈ eachindex(v)
        s += v[ix]
    end
    s
end

function sum_stable(v::AbstractVector)
    s = zero(eltype(v))
    @inbounds for ix ∈ eachindex(v)
        s += v[ix]
    end
    s
end
```

Run `v = rand(100_000)` and inspect `@code_warntype sum_unstable(v)` vs. `@code_warntype sum_stable(v)`.

<details>
<summary>Reveal Expected Outcome</summary>

`sum_unstable(v)` shows `s::Union{Float64, Int64}` (yellow) and a `Union{Float64, Int64}` return type because `s` starts as `Int64(0)` (returned if `v` is empty) and becomes `Float64` on the first iteration. `sum_stable(v)` infers `s::Float64` and `Body::Float64` cleanly with zero union-splitting branches.

</details>

### Challenge 2 — `::Type{T}` vs. `T::DataType`
Compare these two workspace builders with `@code_warntype`:

```julia
ws_bad(T::DataType, h::Int) = Matrix{T}(undef, h, h)
ws_good(::Type{T}, h::Int) where {T} = Matrix{T}(undef, h, h)
```

Run `@code_warntype ws_bad(Float64, 8)` and `@code_warntype ws_good(Float64, 8)`.

<details>
<summary>Reveal Expected Outcome</summary>

`ws_bad(Float64, 8)` infers `Body::Matrix` (a red `UnionAll` — `Matrix{T} where T`!), because `T::DataType` erases the specific type value `Float64` during inference. `ws_good(Float64, 8)` infers `Body::Matrix{Float64}` (concrete).

</details>

---

## 6. Flashcards (Active Recall)

<details>
<summary>Card 1: What is the difference between a concrete type, an abstract type, and a <code>UnionAll</code> type?</summary>

A concrete type (`Vector{Int64}`) has a fixed memory layout and can be instantiated. An abstract type (`AbstractVector{Int64}`) sits above concrete types in the hierarchy. A `UnionAll` (`Vector{T} where {T}`, or `AbstractMatrix{<:Number}`) represents the union over all values of a type parameter — great in method signatures, never in container element types or struct fields.

</details>

<details>
<summary>Card 2: Why is <code>Vector{Int} &lt;: Vector{Real}</code> false in Julia, and how do you write a signature accepting any real vector?</summary>

Parametric types in Julia are **invariant** so concrete containers can store unboxed elements contiguously in memory (allowing `push!(v, 3.14)` on a `Vector{Real}` would corrupt a `Vector{Int}`). Write `AbstractVector{<:Real}` (a `UnionAll` equivalent to `AbstractVector{T} where {T<:Real}`).

</details>

<details>
<summary>Card 3: How does <code>MergeSort.merge_sort!</code> stay fast even though <code>_make_cmp(lt, by, rev)</code> depends on runtime <code>rev::Bool</code>?</summary>

It uses a **function barrier**: `merge_sort!` computes `cmp` once (yielding a small 2-closure `Union`) and passes it to `_mergesort!(..., cmp::F) where {F}`. Dispatch happens once at the call boundary, and the entire recursive sort is monomorphized with `cmp` inlined.

</details>

<details>
<summary>Card 4: Why should a function accepting a type parameter write <code>(::Type{T}, ...) where {T}</code> instead of <code>(T::DataType, ...)</code>?</summary>

`T::DataType` treats `T` as an opaque runtime value, so the compiler cannot infer concrete return types (e.g., `Matrix{T}` degrades to `UnionAll` `Matrix`). `::Type{T} where {T}` specializes on the specific type (e.g., `Type{Float64}`), keeping inference concrete.

</details>

<details>
<summary>Card 5: In <code>@code_warntype</code>, what is the difference between red and yellow type annotations?</summary>

**Red** marks `Any`, abstract types, `UnionAll`, or `Core.Box` — indicating heap boxing and dynamic dispatch that should be fixed in hot paths. **Yellow** marks small `Union` types (≤ 3–4 concrete types) that Julia handles efficiently via small-union splitting.

</details>

<details>
<summary>Card 6: How do <code>JET.@report_call</code> and <code>JET.@report_opt</code> complement <code>@code_warntype</code>?</summary>

`@code_warntype` inspects inference for a single function call in the REPL. `JET.@report_call` (run by `tools/check.jl --jet`) statically walks the full call graph for correctness bugs (undefined vars, method errors), while `JET.@report_opt` flags runtime dispatch and type instabilities across the entire call tree.

</details>

---

## 7. Retrieval Quiz

### Question 1 of 5 • Type Stability Definition
When is a Julia function considered **type-stable**?
- **A.** When every argument in its signature is annotated with a concrete type like `Int64`.
- **B.** When its return type depends strictly on argument types, never on runtime values.
- **C.** When its body avoids all `if` branches and loops over fixed-size static tuples.
- **D.** When it allocates all intermediate results inside a single pre-sized scratch buffer.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: B.** Type stability means the inferred return type (and local variable types) is determined solely by argument *types*, not runtime *values* — allowing LLVM to emit unboxed, statically dispatched machine code.

</details>

### Question 2 of 5 • Type Invariance & `UnionAll`
Which method signature accepts both `Vector{Int}` and `Vector{Float64}` in Julia?
- **A.** `f(v::Vector{Real})` because `Int` and `Float64` are both subtypes of `Real`.
- **B.** `f(v::AbstractVector{Real})` because abstract containers are always covariant.
- **C.** `f(v::Vector{Any})` because `Any` is the supertype of every concrete number.
- **D.** `f(v::AbstractVector{<:Real})` because `<:Real` forms a covariant `UnionAll` bound.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: D.** Parametric types in Julia are invariant (`Vector{Int} <: Vector{Real}` and `Vector{Int} <: AbstractVector{Real}` are both `false`). Writing `AbstractVector{<:Real}` (short for `AbstractVector{T} where {T<:Real}`) creates a `UnionAll` that matches any `AbstractVector` whose element type is a subtype of `Real`.

</details>

### Question 3 of 5 • Function Barriers
Why does `MergeSort.merge_sort!` pass `cmp = _make_cmp(lt, by, rev)` into `_mergesort!(..., cmp::F) where {F}`?
- **A.** To act as a function barrier so dispatch happens once and the recursion stays monomorphized.
- **B.** To prevent Julia from allocating a new closure object on every recursive swap operation.
- **C.** To force `_mergesort!` to reject anonymous functions and accept only `Base.isless`.
- **D.** To convert the runtime `Bool` parameter `rev` into a compile-time `Val{true}` constant.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: A.** `_make_cmp` returns a small `Union` of comparator types depending on the runtime `Bool` `rev`. Passing `cmp` across the `_mergesort!(..., cmp::F)` function barrier pays dispatch once at entry and compiles a specialized, inlined recursive kernel.

</details>

### Question 4 of 5 • Specializing on Types
What happens if you write `function _pad_matrix(T::DataType, M::AbstractMatrix, n::Int)` instead of `function _pad_matrix(::Type{T}, M::AbstractMatrix, n::Int) where {T}`?
- **A.** Julia throws a `MethodError` whenever `Float64` is passed as the first argument.
- **B.** The matrix elements are silently promoted to `Any` and boxed inside `P`.
- **C.** The compiler loses `T`'s value at compile time, inferring an abstract `Matrix` return type.
- **D.** `zeros(T, n, n)` fails at runtime because `DataType` cannot construct typed arrays.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: C.** `T::DataType` passes `T` as a runtime value without specializing on which type it is, so `zeros(T, n, n)` infers as the `UnionAll` `Matrix` (red in `@code_warntype`). Parameterizing `::Type{T} where {T}` lets the compiler infer `Matrix{Float64}`.

</details>

### Question 5 of 5 • `@code_warntype` & `JET.jl`
While auditing a hot kernel, `@code_warntype` highlights a variable in **red** (`Any`) and another in **yellow** (`Union{Int64, Nothing}`). How should you interpret these?
- **A.** Both are equally fatal errors that prevent `JET.@report_call` from passing CI.
- **B.** The red `Any` signals boxing and dynamic dispatch to fix; the yellow small `Union` is usually fast.
- **C.** The yellow `Union` forces heap allocation on every iteration; the red `Any` is elided by LLVM.
- **D.** Both colors only indicate missing `@inbounds` annotations rather than inference issues.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: B.** In `@code_warntype`, **red** (`Any`, abstract types, `Core.Box`) indicates heap boxing and dynamic dispatch that hurts performance, whereas **yellow** flags small `Union` types (such as `Union{Int64, Nothing}`) that Julia handles efficiently via small-union splitting.

</details>

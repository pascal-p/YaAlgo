# Unit 05: Multiple Dispatch, Comparator Specialization (`cmp::F`) & `Base` Contracts

**[Index](../README.md)** | **[Glossary](../reference/glossary.md)** | **[Style Guide](../reference/style-guide.md)**

> **Grounded in:** `Assignments/01-merge-sort/julia/src/MergeSort.jl`, `Assignments/01-karatsuba-int-mult/julia/src/Karatsuba.jl`, `Assignments/01-strassen-algo/julia/src/Strassen.jl`

---

## 1. Idiomatic Multiple Dispatch vs. `if`/`elseif` Type Checks

In Julia, [Multiple Dispatch](../reference/glossary.md#multiple-dispatch) selects the target method using the types of **all** positional arguments — not just a single `self` receiver. Instead of writing one monolithic function filled with `if x isa String ... elseif x isa Integer ...` checks, define small, focused methods that each normalize their inputs and delegate to a shared private kernel.

### Real Example from `Karatsuba.jl`

`Karatsuba` exposes three symmetric public methods over one private `_karatsuba` digit-vector kernel:

```julia
# 1. Core representation: little-endian base-10 digit vectors
function karatsuba(x::AbstractVector{UInt8}, y::AbstractVector{UInt8}; cutoff::Int = 16)::Vector{UInt8}
    ...
    _karatsuba(_strip_zeros_view(x), _strip_zeros_view(y), cutoff)
end

# 2. Fixed-width & arbitrary integers (widens once, delegates to _karatsuba)
function karatsuba(x::Integer, y::Integer; cutoff::Int = 16)
    ...
end

# 3. Arbitrary-length decimal strings (parses once, delegates to _karatsuba)
function karatsuba(x::AbstractString, y::AbstractString; cutoff::Int = 16)::String
    ...
end
```

> **C++ / Rust / Python Connection:** In Python or TypeScript, polymorphic entry points require manual `isinstance` / `typeof` chains or single-dispatch receiver methods (`x.mul(y)`). In Rust, traits dispatch on `self` (plus static generics). Julia resolves the entire argument tuple `(typeof(x), typeof(y))` at compile time when types are inferred — zero vtable indirection, and third-party types can extend the API without editing existing code.

### Two Pitfalls to Avoid
- **[Type Piracy](../reference/glossary.md#type-piracy):** Never define or overwrite a method on a function you do not own (e.g., `Base.+`) for types you do not own (e.g., `String`). Because Julia's method table is global, piracy breaks unrelated packages and triggers massive recompilation invalidations.
- **[Method Ambiguity](../reference/glossary.md#method-ambiguity):** If two methods match a call equally well (`f(::Int, ::Real)` vs. `f(::Real, ::Int)` called with `f(1, 2)`), Julia throws a `MethodError` at runtime. Keep signatures orthogonal (as in `AbstractVector{UInt8}` vs. `Integer` vs. `AbstractString`), or explicitly define the intersection method.

---

## 2. The `Function` Specialization Trap (`cmp::F where {F}`)

Julia automatically compiles specialized machine code for concrete argument types — **with one deliberate exception**: to keep compile times fast, Julia does **not** automatically specialize on `Function`, `Type`, or `Vararg` arguments unless they are explicitly parameterized!

Compare these two signatures for a hot sorting kernel:

```julia
# SLOW: Julia compiles ONE generic body for `cmp::Function` -> dynamic dispatch on every comparison!
function _insertion_sort_slow!(v::AbstractVector, lo::Int, hi::Int, cmp::Function)

# FAST (`MergeSort.jl`): parameterized `cmp::F where {F}` -> `cmp` is inlined by LLVM!
function _insertion_sort!(v::AbstractVector, lo::Int, hi::Int, cmp::F) where {F}
    @inbounds for ix ∈ (lo+1):hi
        x = v[ix]
        jx = ix - 1
        while jx ≥ lo && cmp(x, v[jx])
            v[jx+1] = v[jx]
            jx -= 1
        end
        v[jx+1] = x
    end
    v
end
```

With [Function Specialization](../reference/glossary.md#function-specialization) via `cmp::F where {F}`, [LLVM](../reference/glossary.md#llvm) sees the exact concrete comparator type (e.g., `typeof(isless)` or the closure from `_make_cmp(lt, by, rev)`) and inlines the comparison into a single CPU compare instruction inside the inner `while` loop.

### Sort Stability & `isless` vs. `<`
In `MergeSort.jl`, default ordering uses [`isless` vs. `<`](../reference/glossary.md#isless-vs-lt) (`lt = isless`, not `<`):
- `<` follows IEEE-754 (`NaN < x` and `x < NaN` are both `false`; `-0.0 < 0.0` is `false`), which violates strict weak ordering and corrupts sorting on floats with `NaN`.
- `isless` defines a strict total order (`isless(-0.0, 0.0) == true`, `NaN` sorts consistently to the end).
- In `_merge!`, stability for equal keys — even when `rev = true` — is preserved by only taking from the right half when `cmp(v[jx], buf[ix])` is strictly `true`; on ties (`cmp` is `false`), the left-half element `buf[ix]` wins!

---

## 3. `Base` Contracts: `!` Mutation, Non-Aliasing & Standard Exceptions

Idiomatic Julia libraries follow strict `Base` conventions so callers can compose functions predictably.

### 1. The `!` Mutation & Non-Aliasing Contract (`MergeSort.jl`)
Under the [`!` Convention](../reference/glossary.md#bang-convention):
- **Mutating (`merge_sort!`):** Mutates `v` in-place and **returns `v`** (`res === v`), enabling chaining (`first(merge_sort!(v))`).
- **Non-mutating (`merge_sort`):** Always returns a fresh copy that **never aliases** the input (`res !== v`), even on trivial length-0 or length-1 inputs!

```julia
# Idiomatic one-liner in MergeSort.jl:
merge_sort(
    v::AbstractVector;
    lt = isless,
    by = identity,
    rev::Bool = false,
    cutoff::Int = 16,
) = merge_sort!(collect(v); lt = lt, by = by, rev = rev, cutoff = cutoff)
```

> **Subtle Bug to Watch:** If a non-mutating `merge_sort(v)` had an early `length(v) ≤ 1 && return v` before `collect(v)`, mutating the returned 1-element vector would silently mutate the caller's original `v`! Calling `collect(v)` unconditionally up front guarantees non-aliasing for every length.

### 2. Extending `Base` Methods Safely
If you ever extend a `Base` function on **your own** type (e.g., `Base.length(h::MyHeap)`), always write `import Base: length` (or qualify `Base.length(h::MyHeap) = ...`). Defining `length(h::MyHeap)` without `import Base: length` shadows `Base.length` in your module instead of extending it.

### 3. Standard Exceptions Over `@assert` / `error(...)`
Following the [Public-Boundary Pattern](../reference/glossary.md#public-boundary-pattern), validate preconditions once at public entry points and throw specific standard exceptions rather than `@assert` (which can be disabled) or generic `error("...")`:

| Exception | When to Throw | Example in `Assignments/` |
| :--- | :--- | :--- |
| `ArgumentError` | Invalid parameter value or malformed input | `cutoff ≥ 1 \|\| throw(ArgumentError(...))` (`MergeSort`, `Karatsuba`, `Strassen`) |
| `DimensionMismatch` | Incompatible array/matrix shapes | `k == k2 \|\| throw(DimensionMismatch(...))` (`Strassen.jl`) |
| `DomainError` | Numeric value outside mathematical domain | Negative input to integer square root / log |
| `BoundsError` | Out-of-range index on custom containers | Custom `getindex` / `setindex!` implementations |

---

## 4. Micro-Challenges (REPL Practice)

### Challenge 1 — Measure `cmp::Function` vs. `cmp::F where {F}`
Define two versions of a function that counts adjacent inversions in a vector of `1_000_000` floats:

```julia
function inv_unspec(v::AbstractVector, cmp::Function)
    c = 0
    @inbounds for ix ∈ 2:length(v)
        cmp(v[ix], v[ix - 1]) && (c += 1)
    end
    c
end

function inv_spec(v::AbstractVector, cmp::F) where {F}
    c = 0
    @inbounds for ix ∈ 2:length(v)
        cmp(v[ix], v[ix - 1]) && (c += 1)
    end
    c
end
```

Warm up both on `v = rand(1_000_000)`, then compare [`@code_warntype`](../reference/glossary.md#code-warntype) and `@time` for `inv_unspec(v, isless)` vs. `inv_spec(v, isless)`.

<details>
<summary>Reveal Expected Outcome</summary>

`@code_warntype inv_unspec(v, isless)` shows `cmp::Function` in **red** with a dynamic dispatch on every iteration, running **10×–30× slower** (and potentially allocating). `inv_spec(v, isless)` specializes on `F = typeof(isless)`, inlines the float comparison directly, allocates **0 bytes**, and finishes in ~1 ms.

</details>

### Challenge 2 — Verify the Non-Aliasing Contract on Edge Cases
Test what happens when mutating the output of a non-mutating sort on a 1-element vector:

```julia
bad_sort(v) = length(v) ≤ 1 ? v : sort!(collect(v))
good_sort(v) = sort!(collect(v))

v = [42]
w1 = bad_sort(v);  w1[1] = 99;  @show v   # oops! v was mutated!
v = [42]
w2 = good_sort(v); w2[1] = 99;  @show v   # v is still [42]
```

<details>
<summary>Reveal Expected Outcome</summary>

`bad_sort([42])` returns `v` itself (`w1 === v`), so `w1[1] = 99` silently corrupts `v` to `[99]`. `good_sort([42])` (like `MergeSort.merge_sort`) always returns a fresh `Vector` (`w2 !== v`), leaving `v == [42]`.

</details>

---

## 5. Flashcards (Active Recall)

<details>
<summary>Card 1: Why does Julia not automatically specialize on <code>cmp::Function</code>, and how do you force specialization?</summary>

To reduce compile latency, Julia skips specializing on `Function`, `Type`, and `Vararg` arguments by default. Parameterize the function type (`cmp::F where {F}`) so LLVM compiles a specialized version and inlines `cmp` inside hot loops.

</details>

<details>
<summary>Card 2: What is Type Piracy, and why is it dangerous in Julia?</summary>

Type piracy is defining a method on a function you do not own (e.g., `Base.+`) for types you do not own (e.g., `String`). Because method tables are global, it silently changes behavior across unrelated code and causes compiler invalidations.

</details>

<details>
<summary>Card 3: Why does <code>MergeSort.jl</code> default to <code>lt = isless</code> instead of <code>lt = &lt;</code>?</summary>

`<` follows IEEE-754 where `NaN < x` and `x < NaN` are both `false`, breaking total ordering. `isless` defines a strict total order (sorting `NaN` consistently to the end and ordering `-0.0` before `0.0`).

</details>

<details>
<summary>Card 4: How does <code>MergeSort._merge!</code> guarantee sort stability even when <code>rev = true</code>?</summary>

It compares `cmp(v[jx], buf[ix])` (strict `<` under the active comparator) and takes from the right half **only** when strictly smaller; on ties (`cmp` returns `false`), it takes from the left half `buf[ix]`, preserving original relative order.

</details>

<details>
<summary>Card 5: What are the two halves of Julia's <code>!</code> mutation contract?</summary>

1. A `!` function (`merge_sort!(v)`) mutates its target argument in-place and returns that target (`res === v`).
2. Its non-mutating counterpart (`merge_sort(v)`) returns a fresh copy that never aliases the input (`res !== v`), even for length `≤ 1`.

</details>

<details>
<summary>Card 6: Why should public functions throw <code>ArgumentError</code> / <code>DimensionMismatch</code> instead of using <code>@assert</code>?</summary>

`@assert` is meant for internal invariants (and may be disabled), whereas standard exceptions (`ArgumentError`, `DimensionMismatch`, `DomainError`, `BoundsError`) form a documented, catchable API contract for callers.

</details>

---

## 6. Retrieval Quiz

### Question 1 of 5 • `Function` Specialization
Why does `MergeSort._insertion_sort!` write `cmp::F) where {F}` instead of `cmp::Function)`?
- **A.** Because `cmp::Function` only accepts named functions and rejects anonymous closures.
- **B.** Because Julia does not specialize on `Function` by default, causing dynamic dispatch in the loop.
- **C.** Because `where {F}` guarantees that `cmp` cannot mutate any captured outer variables.
- **D.** Because `cmp::Function` triggers a `MethodError` when passed `Base.isless` directly.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: B.** Julia intentionally skips specialization on `Function` arguments to reduce compile time. Parameterizing `cmp::F where {F}` forces specialization so LLVM can inline `isless` or custom closures directly into the inner loop.

</details>

### Question 2 of 5 • Type Piracy
Which of the following is an example of **type piracy** in a Julia package `MyAlgo`?
- **A.** Defining `Base.:+(a::String, b::String) = a * b` inside `MyAlgo`.
- **B.** Defining `Base.length(h::MyHeap) = length(h.data)` for your own `struct MyHeap`.
- **C.** Defining `MyAlgo.karatsuba(x::Integer, y::Integer)` inside `MyAlgo`.
- **D.** Defining `MyAlgo.merge_sort!(v::AbstractVector)` with a keyword `lt = isless`.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: A.** `Base.:+` and `String` are both owned by `Base`, not `MyAlgo`. Extending a foreign function on foreign types is type piracy. Extending `Base.length` on your own type `MyHeap` or defining your own function on `Base` types is completely idiomatic.

</details>

### Question 3 of 5 • `isless` vs. `<`
Why is `lt = isless` preferred over `lt = <` as the default comparator in `MergeSort.merge_sort!`?
- **A.** Because `isless` is a compiler intrinsic that automatically enables SIMD sorting.
- **B.** Because `<` cannot compare `String` or `Tuple` elements in modern Julia.
- **C.** Because `isless` reverses the sort order automatically when `rev = true` is passed.
- **D.** Because `isless` defines a strict total order even for `NaN` and signed zeros (`-0.0`).

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: D.** IEEE-754 `<` returns `false` for both `NaN < x` and `x < NaN`, violating strict weak ordering. `isless` provides a strict total order (`isless(-0.0, 0.0) == true`, `NaN` ordered last), making sorting well-defined on all floats.

</details>

### Question 4 of 5 • Non-Aliasing Contract
Why does `MergeSort.merge_sort(v)` call `merge_sort!(collect(v); ...)` unconditionally instead of short-circuiting with `length(v) ≤ 1 && return v`?
- **A.** Because `collect(v)` is required to convert `Vector{Int}` into a mutable `Array`.
- **B.** Because `merge_sort!` throws an `ArgumentError` if passed a length-1 vector.
- **C.** Because returning `v` directly would alias the input, violating the non-mutating contract.
- **D.** Because short-circuiting `length(v) ≤ 1` breaks type inference for `AbstractVector`.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: C.** A non-mutating function must never return an alias to its caller's mutable input; if `merge_sort([42])` returned `v` directly, later mutating the result would unexpectedly mutate the original vector.

</details>

### Question 5 of 5 • Standard Exceptions
In `Strassen.strassen(X, Y)`, `X` has size `(4, 3)` and `Y` has size `(5, 4)`. Which exception should the public boundary throw?
- **A.** `DimensionMismatch` to signal incompatible matrix dimensions as a structured API contract.
- **B.** `BoundsError` because multiplying `X` and `Y` would index past column `3` of `X`.
- **C.** `AssertionError` via `@assert size(X, 2) == size(Y, 1)` so it can be stripped at runtime.
- **D.** `InexactError` because the inner dimensions `3` and `5` cannot be promoted evenly.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: A.** `DimensionMismatch` is Julia's standard exception for incompatible array/matrix shapes (`k == k2 || throw(DimensionMismatch(...))`), giving callers a specific, catchable error type at the public boundary.

</details>

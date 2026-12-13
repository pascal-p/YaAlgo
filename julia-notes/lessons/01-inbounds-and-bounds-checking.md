# Unit 01: `@inbounds`, Bounds Checking, SIMD & the Public-Boundary Pattern

**[Index](../README.md)** | **[Glossary](../reference/glossary.md)** | **[HTML Edition](01-inbounds-and-bounds-checking.html)**

> **Grounded in:** `Assignments/01-karatsuba-int-mult/julia/src/Karatsuba.jl`, `Assignments/01-merge-sort/julia/src/MergeSort.jl`, `Assignments/01-strassen-algo/julia/src/Strassen.jl`

---

## 1. Mental Model: What `@inbounds` Actually Does

By default, every array indexing operation in Julia (`a[ix]`, `Z[ix, jx] = val`) checks that the index lies inside `axes(a)` and throws a `BoundsError` if it does not. Wrapping a loop or expression in [`@inbounds`](../reference/glossary.md#inbounds) tells the compiler: *"I have proved these indices are valid; you may elide runtime bounds checks here."*

> **C & Rust Connection:** In C, `a[i]` is always unchecked raw pointer arithmetic. In Rust, `a[i]` is bounds-checked by default and `unsafe { a.get_unchecked(i) }` opts out. Julia's `@inbounds` plays the exact same role as Rust's `get_unchecked` — it is an **unchecked safety promise** made by the author to the compiler.

---

## 2. Why It Matters Far Beyond Saving One `if`

Modern branch predictors predict in-bounds checks with >99.99% accuracy, so you might expect `@inbounds` to save only a few percent. In tight numeric loops, it frequently yields **2×–10× speedups** instead. Why?

Because a bounds check introduces a **potential exception** (`throw(BoundsError)`), which is an observable side effect. Even when never taken, that throw path blocks [LLVM](../reference/glossary.md#llvm) from applying its strongest loop optimizations:

1. **Auto-vectorization ([SIMD](../reference/glossary.md#simd)):** LLVM cannot pack 4–8 loop iterations into a single AVX2/NEON vector instruction if iteration `i + 3` might throw while iterations `i..i+2` must commit first.
2. **Loop-Invariant Code Motion ([LICM](../reference/glossary.md#licm)) & Unrolling:** Potential exceptions constrain instruction reordering and prevent hoisting loads or vectorizing stores.

### Real Example from `Strassen.jl`

In `Strassen._mul_naive!`, combining [Column-Major Order](../reference/glossary.md#column-major) (`j, k, i` loop nesting) with `@inbounds` lets LLVM vectorize the inner `ix` loop cleanly:

```julia
function _mul_naive!(Z::AbstractMatrix, X::AbstractMatrix, Y::AbstractMatrix)
    m, k = size(X)
    p = size(Y, 2)
    fill!(Z, zero(eltype(Z)))
    @inbounds for jx in 1:p
        for kx in 1:k
            ykj = Y[kx, jx]
            for ix in 1:m
                Z[ix, jx] += X[ix, kx] * ykj
            end
        end
    end
    return Z
end
```

Without `@inbounds`, the inner `ix` loop must guard both `X[ix, kx]` and `Z[ix, jx]` on every iteration, preventing contiguous SIMD fused multiply-add (FMA) instructions.

---

## 3. The Unsafe Contract & `--check-bounds=yes`

> **Warning:** If an index inside `@inbounds` is actually out of bounds, Julia does **not** throw `BoundsError`. You trigger [Undefined Behavior](../reference/glossary.md#undefined-behavior): silent memory corruption, wrong numerical answers, or a `SIGSEGV` crash.

Julia gives you a built-in safety net for testing and CI:

```bash
julia --check-bounds=yes --project=Assignments Assignments/01-strassen-algo/test/runtests.jl
```

Passing `--check-bounds=yes` overrides `@inbounds` globally and forces **every** bounds check to execute. Always run your test suite under `--check-bounds=yes` whenever you write or refactor `@inbounds` kernels.

### When *Not* to Use `@inbounds`
- **Cold code (setup, I/O, parsing, top-level wrappers):** Bounds checks cost essentially zero outside tight loops, and keeping them on turns bugs into immediate, readable `BoundsError`s.
- **Unproven indices:** Never annotate a loop whose bounds are not locally verifiable from its loop range (`eachindex`, `axes`, or explicit length guards).

---

## 4. Idiomatic Pattern: Public-Boundary Validation + Private Kernel

Across `Karatsuba.jl`, `MergeSort.jl`, and `Strassen.jl`, we consistently pair `@inbounds` with the [Public-Boundary Pattern](../reference/glossary.md#public-boundary-pattern):

1. **Public entry point** validates all invariants **once** (`DimensionMismatch`, `ArgumentError`) and prepares any normalized [`@views`](../reference/glossary.md#views) ([`SubArray`](../reference/glossary.md#subarray)) or scratch buffers while preserving [Type Stability](../reference/glossary.md#type-stability).
2. **Private kernel** trusts those invariants and uses `@inbounds` over provably safe ranges (`1:n`, `eachindex`, `axes(out, 1)`).

### Real Example from `Karatsuba._add_digits`

Notice how `Karatsuba._add_digits` guards asymmetric operand lengths locally inside `@inbounds` so a reader can verify safety at a glance:

```julia
function _add_digits(a::AbstractVector{UInt8}, b::AbstractVector{UInt8})::Vector{UInt8}
    na, nb = length(a), length(b)
    n = max(na, nb)
    res = Vector{UInt8}(undef, n + 1)
    carry = 0x00
    @inbounds for ix in 1:n
        va = ix <= na ? a[ix] : 0x00
        vb = ix <= nb ? b[ix] : 0x00
        total = va + vb + carry
        res[ix] = total % 0x0a
        carry = total ÷ 0x0a
    end
    @inbounds res[n + 1] = carry
    _strip_zeros!(res)
end
```

### Propagating `@inbounds` Across Small Helpers

If you factor out a small custom indexing helper (e.g., `get_digit(a, ix)`), do **not** put `@inbounds` directly inside it — otherwise calling `get_digit(a, 999)` directly from user code would silently cause UB. Instead, annotate it with [`Base.@propagate_inbounds`](../reference/glossary.md#propagate-inbounds):

```julia
Base.@propagate_inbounds function get_digit(a::AbstractVector{UInt8}, ix::Int)
    return ix <= length(a) ? a[ix] : 0x00
end
```

- Called directly: bounds checking stays **on**.
- Called inside an `@inbounds` loop: the caller's `@inbounds` propagates into `get_digit` with zero overhead.

---

## 5. Micro-Challenges (REPL Practice)

### Challenge 1 — Inspect LLVM Vectorization
Define two tiny functions in the Julia REPL:
```julia
function add_checked!(out, a, b)
    for i in eachindex(out, a, b)
        out[i] = a[i] + b[i]
    end
end

function add_fast!(out, a, b)
    @inbounds for i in eachindex(out, a, b)
        out[i] = a[i] + b[i]
    end
end
```
Run `@code_llvm debuginfo=:none add_checked!(zeros(16), zeros(16), zeros(16))` vs. `add_fast!` and look for `<4 x double>` (or `<8 x double>`) vector instructions.

<details>
<summary>Reveal What to Look For</summary>

In `add_fast!`, LLVM emits `vector.body` with `fadd <4 x double>` (4 `Float64` additions per instruction on AVX2) and no `throw_boundserror` call. In `add_checked!`, even though `eachindex(out, a, b)` checks axes once up front, compare how `for i in 1:length(out)` without `@inbounds` keeps `throw_boundserror` inside the loop body and blocks vectorization.

</details>

### Challenge 2 — Catch a Planted Bug with `--check-bounds=yes`
Write a 3-line function that accidentally indexes `v[i + 1]` inside `@inbounds for i in eachindex(v)`. Run it once with default `julia` and once with `julia --check-bounds=yes`.

<details>
<summary>Reveal Expected Outcome</summary>

Under default `julia`, reading `v[end + 1]` silently reads adjacent heap memory (garbage or `0`) without error. Under `julia --check-bounds=yes`, Julia immediately throws `BoundsError: attempt to access ... at index [n+1]`, pinpointing the exact line.

</details>

---

## 6. Flashcards (Active Recall)

<details>
<summary>Card 1: Why can <code>@inbounds</code> yield a 2×–10× speedup even when branch prediction is 99.99% accurate?</summary>

A bounds check introduces a potential `throw(BoundsError)` side effect that prevents LLVM from auto-vectorizing (SIMD), unrolling, and hoisting operations (LICM). Removing the throw path unlocks vector instructions that process 4–16 elements per cycle.

</details>

<details>
<summary>Card 2: What happens if an index inside <code>@inbounds</code> is out of bounds under default Julia settings?</summary>

Undefined behavior: Julia does not throw `BoundsError`, so the program may silently read/overwrite adjacent memory, return corrupted results, or segfault (`SIGSEGV`).

</details>

<details>
<summary>Card 3: How do you force Julia to check every <code>@inbounds</code> block during testing without editing source code?</summary>

Launch Julia with the CLI flag `--check-bounds=yes` (e.g., `julia --check-bounds=yes --project=. test/runtests.jl`).

</details>

<details>
<summary>Card 4: When should you use <code>Base.@propagate_inbounds</code> instead of <code>@inbounds</code>?</summary>

On small indexing helper functions. `Base.@propagate_inbounds` keeps bounds checks enabled when the helper is called directly, while inheriting `@inbounds` when called from inside a validated `@inbounds` loop.

</details>

<details>
<summary>Card 5: How does the Public-Boundary Pattern make <code>@inbounds</code> both safe and fast?</summary>

The public function validates dimensions and preconditions once (throwing `ArgumentError` or `DimensionMismatch`), and delegates to a private kernel whose `@inbounds` loops rely on those already-verified invariants with zero redundant checks.

</details>

---

## 7. Retrieval Quiz

### Question 1 of 5 • Compiler Mechanics
Why does adding `@inbounds` to a tight numerical loop often produce a 2×–10× speedup rather than just saving a few percent?
- **A.** It disables garbage collection pauses inside the annotated loop body completely.
- **B.** It removes throw side effects that otherwise block LLVM SIMD vectorization.
- **C.** It forces Julia to compile the loop using multi-threaded CPU execution.
- **D.** It replaces heap-allocated Julia arrays with fixed-size stack-allocated C arrays.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: B.** Even a perfectly predicted branch still carries a potential `throw(BoundsError)` side effect that prevents LLVM from auto-vectorizing (SIMD) or reordering iterations. `@inbounds` does not affect GC (A), threading (C), or heap vs. stack allocation (D).

</details>

### Question 2 of 5 • Safety Contract
Under default Julia execution flags, what happens when an out-of-bounds index executes inside an `@inbounds` block?
- **A.** Julia catches the violation and throws a standard `BoundsError` exception.
- **B.** Julia clamps the index to the nearest valid array boundary automatically.
- **C.** Julia silently returns `nothing` or `missing` for the invalid element access.
- **D.** Julia exhibits undefined behavior such as memory corruption or a segfault.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: D.** `@inbounds` is an unsafe contract like Rust's `get_unchecked`: an out-of-bounds access triggers undefined behavior (silent corruption, garbage reads, or `SIGSEGV`). Julia never throws `BoundsError` (A), clamps (B), or returns `nothing` (C) once bounds checks are elided.

</details>

### Question 3 of 5 • Testing & Verification
Which command-line flag overrides `@inbounds` globally so your test suite catches hidden out-of-bounds indexing bugs?
- **A.** Run Julia with `--check-bounds=yes` so every indexing operation stays checked.
- **B.** Run Julia with `--optimize=0` so the compiler skips loop optimization passes.
- **C.** Run Julia with `--warn-overwrite=yes` so unsafe memory writes emit warnings.
- **D.** Run Julia with `--inline=no` so helper functions cannot inherit caller annotations.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: A.** `--check-bounds=yes` forces Julia to ignore `@inbounds` annotations globally and emit runtime bounds checks everywhere. `--optimize=0` (B) does not re-enable elided `@inbounds` checks, `--warn-overwrite=yes` (C) is for method overwrites, and `--inline=no` (D) only disables inlining.

</details>

### Question 4 of 5 • Helper Functions
Why is `Base.@propagate_inbounds` preferred over `@inbounds` on a small custom indexing helper function?
- **A.** It automatically validates array dimensions before every single helper function call.
- **B.** It allows the helper function to execute faster than an explicit `@inbounds`.
- **C.** It inherits caller `@inbounds` context while staying checked when called directly.
- **D.** It forces Julia to allocate the helper return value on the stack.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: C.** `Base.@propagate_inbounds` forwards the caller's `@inbounds` state: direct calls remain bounds-checked and safe, while calls inside a proven `@inbounds` loop elide checks with zero overhead.

</details>

### Question 5 of 5 • Idiomatic Architecture
How does the Public-Boundary Pattern organize validation and `@inbounds` in modules like `Karatsuba.jl` and `Strassen.jl`?
- **A.** Place `@inbounds` on the public entry point and validate inside recursive calls.
- **B.** Validate invariants once at public entry, then use `@inbounds` in private kernels.
- **C.** Skip all input validation entirely whenever `@inbounds` is used in the module.
- **D.** Re-validate every slice length inside each recursive step before entering `@inbounds`.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: B.** Validating once at the public boundary throws clear standard exceptions (`ArgumentError`, `DimensionMismatch`) on bad inputs while keeping the private recursive kernel free of redundant `O(n)` validation scans.

</details>

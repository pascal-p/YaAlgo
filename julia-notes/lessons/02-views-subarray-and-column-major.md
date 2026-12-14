# Unit 02: `@views`, `SubArray` & Column-Major Memory Layout

**[Index](../README.md)** | **[Glossary](../reference/glossary.md)** | **[Style Guide](../reference/style-guide.md)**

> **Grounded in:** `Assignments/01-karatsuba-int-mult/julia/src/Karatsuba.jl`, `Assignments/01-strassen-algo/julia/src/Strassen.jl`

---

## 1. Why Slicing Allocates in Julia (vs. C Pointers & Rust Slices)

In Julia, indexing with a range (`A[1:m]`, `X[1:h, 1:h]`) **allocates and copies** the elements into a brand-new `Array`. In a divide-and-conquer recursion like `Karatsuba` or `Strassen`, copying slices at every level turns an `O(n)` or `O(n²)` algorithm into a GC-heavy allocation storm.

Using [`@view`](../reference/glossary.md#views) (for a single slice) or `@views` (for an entire block or function) replaces the copy with a lazy [`SubArray`](../reference/glossary.md#subarray) — a lightweight stack-allocated descriptor holding a reference to the parent array plus the index ranges:

```julia
# Allocates a fresh Vector{UInt8} copy on the heap:
x_low = x[1:mx]

# Zero-copy SubArray view referencing x's existing buffer:
x_low = @view x[1:mx]
```

> **C & Rust Connection:** A 1D contiguous `SubArray` is conceptually identical to a C `(ptr, len)` pair or a Rust `&[T]` slice — zero element copying, with mutation of the view writing directly through to the parent buffer (as in `Strassen._strassen!` writing into `C11 = @view Z[r1, r1]`).

---

## 2. The `SubArray` Type Stability Pitfall

A subtle trap shows up whenever a slice might be empty. Consider this pattern from our initial `C01/w01/BLUEPRINT.md`:

```julia
# UNSTABLE: returns Union{SubArray{UInt8, ...}, Vector{UInt8}}
x_high = m < nx ? (@view x[(m + 1):nx]) : UInt8[]
```

Even though both branches hold `UInt8` elements, one returns a `SubArray` and the other returns a `Vector{UInt8}`. That breaks [Type Stability](../reference/glossary.md#type-stability) and forces Julia to union-split every downstream call.

### The Fix in `Karatsuba.jl`

Clamp the split point once (`mx = min(m, nx)`) and always take a `@view` — when `mx == nx`, `@view x[(nx + 1):nx]` is an empty `SubArray` of the **exact same concrete type**!

```julia
function _strip_zeros_view(v::AbstractVector{UInt8})
    n = length(v)
    while n > 1 && @inbounds(v[n]) == 0x00
        n -= 1
    end
    @view v[1:n]
end

mx, my = min(m, nx), min(m, ny)
x_low  = _strip_zeros_view(@view x[1:mx])
x_high = _strip_zeros_view(@view x[(mx + 1):nx])
```

Both `x_low` and `x_high` are guaranteed to have the exact same concrete `SubArray` type, even when `x_high` is empty.

---

## 3. Column-Major Memory Layout, Strides & Cache Lines

Unlike C, C++, and Python/NumPy (row-major), Julia stores multidimensional arrays in [Column-Major Order](../reference/glossary.md#column-major) (like Fortran and MATLAB): elements along the **first** index (`M[ix, jx]` varying `ix`) sit adjacently in RAM.

For an `m × n` matrix `M`:
- Moving from `M[ix, jx]` to `M[ix + 1, jx]` advances by **1 element** ([Stride](../reference/glossary.md#stride) `1` — contiguous!).
- Moving from `M[ix, jx]` to `M[ix, jx + 1]` jumps by **`m` elements** (stride `m`).

Modern CPUs fetch memory in 64-byte [Cache Lines](../reference/glossary.md#cache-line) (8 `Float64` values at a time). Walking along a column (`ix` innermost) uses all 8 values per cache line and lets [LLVM](../reference/glossary.md#llvm) emit [SIMD](../reference/glossary.md#simd) instructions; walking along a row (`jx` innermost) touches only 1 value per cache line on large matrices, causing cache thrashing.

### Real Example from `Strassen._mul_naive!`

Compare the classic textbook `ix → jx → kx` order against Julia's column-major `jx → kx → ix` order:

```julia
function _mul_naive!(Z::AbstractMatrix, X::AbstractMatrix, Y::AbstractMatrix)
    m, k = size(X)
    p = size(Y, 2)
    fill!(Z, zero(eltype(Z)))
    @inbounds for jx ∈ 1:p
        for kx ∈ 1:k
            ykj = Y[kx, jx]          # hoisted into a register for the whole column
            for ix ∈ 1:m
                Z[ix, jx] += X[ix, kx] * ykj   # both Z and X are stride-1!
            end
        end
    end
    Z
end
```

In the innermost `ix` loop, `Z[ix, jx]` and `X[ix, kx]` both advance with stride `1`, while `ykj` is loop-invariant and stays in a single register. Paired with [`@inbounds`](../reference/glossary.md#inbounds), LLVM auto-vectorizes the entire inner loop into fused multiply-add instructions.

---

## 4. Contiguous vs. Strided Views (When a Copy Wins)

Not all `@view`s are equally fast:

| Slice | Stride in RAM | Contiguous? | Best Practice |
| :--- | :--- | :---: | :--- |
| `@view v[lo:hi]` | `1` | Yes | Always prefer `@view` |
| `@view M[:, jx]` (column) | `1` | Yes | Always prefer `@view` |
| `@view M[r1, r2]` (2D block) | `(1, m)` | Per-column | Great with column-major loops (`Strassen.jl`) |
| `@view M[ix, :]` (row) | `m` | **No** | Fine for 1 pass; if read repeatedly, copying to a contiguous `Vector` can be faster |

**Rule of thumb:** Prefer `@views` by default to avoid allocations, especially on 1D slices, matrix columns, and 2D quadrants. Only materialize a copy (`collect` / `M[ix, :]`) when a strided row slice is reused many times in a tight inner loop where cache locality outweighs the one-time copy cost.

---

## 5. Micro-Challenges (REPL Practice)

### Challenge 1 — Measure `@allocated` on Slicing vs. `@views`
Compare heap allocations when summing halves recursively on a `Vector{Int}` of length `10_000`:

```julia
function sum_copy(v::AbstractVector{Int})
    length(v) ≤ 1 && return isempty(v) ? 0 : v[1]
    m = length(v) ÷ 2
    sum_copy(v[1:m]) + sum_copy(v[(m + 1):end])
end

function sum_view(v::AbstractVector{Int})
    length(v) ≤ 1 && return isempty(v) ? 0 : v[1]
    m = length(v) ÷ 2
    sum_view(@view v[1:m]) + sum_view(@view v[(m + 1):end])
end
```

Run `v = collect(1:10_000); sum_copy(v); sum_view(v)` (warm up JIT), then check `@allocated sum_copy(v)` vs. `@allocated sum_view(v)`.

<details>
<summary>Reveal Expected Outcome</summary>

`sum_copy(v)` allocates over **1 MiB** of temporary vectors (`O(n log n)` bytes), whereas `sum_view(v)` allocates **0 bytes** — every `SubArray` lives on the stack!

</details>

### Challenge 2 — Column-Major vs. Row-Major Benchmark
Create `M = rand(4096, 4096)` and time two functions that sum every element:
- `sum_col(M)`: `@inbounds for jx ∈ axes(M, 2), ix ∈ axes(M, 1); s += M[ix, jx]; end`
- `sum_row(M)`: `@inbounds for ix ∈ axes(M, 1), jx ∈ axes(M, 2); s += M[ix, jx]; end`

<details>
<summary>Reveal Expected Outcome</summary>

`sum_col(M)` is typically **5×–15× faster** than `sum_row(M)` because `ix` innermost walks contiguous 64-byte cache lines with stride `1`, whereas `jx` innermost jumps `4096 × 8 = 32 KiB` on every iteration and misses L1 cache constantly.

</details>

---

## 6. Flashcards (Active Recall)

<details>
<summary>Card 1: What is the difference between <code>A[1:m]</code> and <code>@view A[1:m]</code> in Julia?</summary>

`A[1:m]` allocates a new `Array` and copies the elements; `@view A[1:m]` returns a zero-copy `SubArray` descriptor referencing `A`'s existing memory buffer.

</details>

<details>
<summary>Card 2: Why is <code>m &lt; nx ? (@view x[(m+1):nx]) : UInt8[]</code> a performance bug, and how do you fix it?</summary>

It returns `Union{SubArray, Vector{UInt8}}` (type-unstable). Clamp `mx = min(m, nx)` and unconditionally take `@view x[(mx + 1):nx]`, which produces an empty `SubArray` of the exact same concrete type.

</details>

<details>
<summary>Card 3: In a Julia <code>m × n</code> matrix, which index should be in the innermost loop and why?</summary>

The first (row) index `ix` should be innermost (`for jx ∈ 1:n, ix ∈ 1:m`), because Julia is column-major: consecutive `M[ix, jx]` elements have stride `1`, maximizing 64-byte cache-line utilization and SIMD vectorization.

</details>

<details>
<summary>Card 4: What is the memory stride of <code>@view M[:, jx]</code> vs. <code>@view M[ix, :]</code> in an <code>m × n</code> matrix?</summary>

A column view `@view M[:, jx]` has stride `1` (contiguous), whereas a row view `@view M[ix, :]` has stride `m` (non-contiguous).

</details>

<details>
<summary>Card 5: When can copying a slice outperform a <code>@view</code>?</summary>

When a non-contiguous slice (such as a matrix row `@view M[ix, :]` with large stride `m`) is accessed repeatedly inside a tight inner loop: paying a one-time copy into a contiguous `Vector` restores cache locality and SIMD.

</details>

---

## 7. Retrieval Quiz

### Question 1 of 5 • Slicing Semantics
What does `A[1:m]` do in Julia compared to `@view A[1:m]`?
- **A.** Both return lazy zero-copy views sharing the underlying array memory buffer.
- **B.** Both allocate a brand-new array copy whenever `m` exceeds sixteen elements.
- **C.** `A[1:m]` allocates a copied array, while `@view A[1:m]` returns a `SubArray`.
- **D.** `A[1:m]` mutates `A` in-place, while `@view A[1:m]` freezes `A` as immutable.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: C.** Standard range indexing `A[1:m]` allocates and copies elements into a new `Vector`; `@view A[1:m]` creates a lazy, zero-copy `SubArray` referencing `A`.

</details>

### Question 2 of 5 • Type Stability
Why is `m < nx ? (@view x[(m + 1):nx]) : UInt8[]` type-unstable in Julia?
- **A.** The two branches return different concrete types: `SubArray` versus `Vector{UInt8}`.
- **B.** `UInt8[]` allocates an abstract `Vector{Any}` that forces runtime boxing everywhere.
- **C.** `@view` cannot index past `m` without throwing an immediate `BoundsError` exception.
- **D.** Ternary expressions in Julia always return `Any` when indexing into arrays.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: A.** Mixing a `SubArray` branch with a `Vector{UInt8}` branch produces a `Union{SubArray, Vector{UInt8}}` return type. Using `@view x[(min(m, nx) + 1):nx]` yields a single concrete `SubArray` type in both empty and non-empty cases.

</details>

### Question 3 of 5 • Column-Major Layout
In a Julia `Matrix{Float64}` of size `m × n`, which slice is contiguous (stride-1) in memory?
- **A.** A single row slice `@view M[ix, :]` across all column indices.
- **B.** The main diagonal elements `M[ix, ix]` from top-left to bottom-right.
- **C.** A transposed matrix `transpose(M)` viewed along its first row axis.
- **D.** A single column slice `@view M[:, jx]` across all row indices.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: D.** Julia is column-major, so elements in a single column (`M[1, jx], M[2, jx], ...`) are adjacent in RAM (stride 1). Row slices have stride `m` and diagonals have stride `m + 1`.

</details>

### Question 4 of 5 • Cache Locality
Why does `Strassen._mul_naive!` nest its loops as `jx → kx → ix` (with `ix` innermost)?
- **A.** Because Julia requires the row index to appear innermost in `@inbounds` loops.
- **B.** Because varying `ix` innermost walks contiguous column-major memory for cache and SIMD.
- **C.** Because putting `kx` in the middle avoids allocating a temporary accumulator array.
- **D.** Because column-major matrices store each row sequentially inside a single cache line.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: B.** With `ix` innermost, both `Z[ix, jx]` and `X[ix, kx]` advance with stride 1 while `Y[kx, jx]` stays hoisted in a register — maximizing cache-line utilization and enabling SIMD vectorization.

</details>

### Question 5 of 5 • Strided Views Trade-off
When can copying a matrix slice (`M[ix, :]`) actually outperform keeping a `@view M[ix, :]`?
- **A.** Whenever the slice is a single column that is read exactly once.
- **B.** Whenever the matrix is small enough to fit inside CPU registers completely.
- **C.** Whenever a non-contiguous row slice is read repeatedly inside an inner loop.
- **D.** Whenever `@views` is combined with `@inbounds` inside a recursive kernel function.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: C.** A row view has stride `m` (non-contiguous); if an algorithm scans that row repeatedly, copying it once into a contiguous `Vector` restores cache-line locality and SIMD throughput.

</details>

# Unit 06: Allocation-Free Workspace Patterns (Scratch Buffers & `resize!` Pitfalls)

**[Index](../README.md)** | **[Glossary](../reference/glossary.md)** | **[Style Guide](../reference/style-guide.md)**

> **Grounded in:** `Assignments/01-merge-sort/julia/src/MergeSort.jl`, `Assignments/01-strassen-algo/julia/src/Strassen.jl`, `Assignments/01-karatsuba-int-mult/julia/src/Karatsuba.jl`

---

## 1. Why Pre-Allocated Workspaces Beat Per-Call Allocations (GC & Cache)

Naive divide-and-conquer implementations (`julia_orig/mergesort.jl`, `julia_orig/strassen_algo.jl`) allocate fresh temporary arrays at every recursive node. That turns a clean `O(n log n)` or `O(n^2.81)` algorithm into a GC-heavy allocation storm: thousands of short-lived heap buffers thrash L1/L2 cache and trigger repeated garbage-collection pauses.

The idiomatic Julia fix is to **allocate once at the public boundary** and pass reusable scratch buffers down the private recursive kernel so the hot tree allocates **0 bytes**.

> **C & Rust Connection:** Pre-allocating a workspace at entry and passing it down a recursion tree is the exact Julia equivalent of a C bump/arena allocator or passing `&mut [T]` scratch slices in Rust — predictable peak memory, warm cache lines, and zero allocator/GC overhead inside the hot loop.

---

## 2. Three Workspace Patterns from `Assignments/`

### Pattern 1 — Single Flat Scratch Buffer (`MergeSort.jl`)
Allocate `buf` once at entry using [`similar`](../reference/glossary.md#similar-and-copyto) and reuse it across every merge step. Better yet, `_merge!` copies **only the left half** into `buf` via `copyto!`; the right half stays in place in `v`, cutting memory traffic in half:

```julia
# Public entry point allocates once:
buf = similar(v)
cmp = _make_cmp(lt, by, rev)
_mergesort!(v, buf, firstindex(v), lastindex(v), cutoff, cmp)

# Inside _merge!: copy ONLY the left half into buf
copyto!(buf, lo, v, lo, mid - lo + 1)
```

Paired with the already-sorted fast path (`cmp(v[mid+1], v[mid])`) and an insertion-sort base case (`cutoff = 16`), `_mergesort!` allocates **0 bytes** for the entire sort.

### Pattern 2 — Per-Level Typed Workspace (`Strassen.jl`)
Each recursion level of Strassen needs temporary matrices for intermediate sums (`S1`, `S2`) and the recursive product (`P`). Instead of allocating 10–14 temporary matrices per recursive call (`P₁ = _calc(A, F - H)`), `Strassen._build_workspace` pre-allocates a concrete `Vector{NTuple{3,Matrix{T}}}` — just **3 matrices per recursion level**:

```julia
function _build_workspace(::Type{T}, n::Int, cutoff::Int) where {T}
    ws = NTuple{3,Matrix{T}}[]
    sz = n
    while sz > cutoff
        h = sz ÷ 2
        push!(ws, (Matrix{T}(undef, h, h), Matrix{T}(undef, h, h), Matrix{T}(undef, h, h)))
        sz = h
    end
    ws
end
```

By the geometric series `3(n/2)² + 3(n/4)² + 3(n/8)² + ... < n²`, the **entire** recursion tree needs less than `n²` extra elements total! Inside `_strassen!`, zero-copy [`@view`](../reference/glossary.md#views) quadrants and in-place helpers (`_add!`, `_sub!`, `_add_to!`, `_sub_from!`, `_neg_to!`, `copyto!`) write directly into `Z` with **0 bytes allocated**.

### Pattern 3 — Exact Output-Sized `undef` Buffers (`Karatsuba.jl`)
When you know the exact output size and will overwrite every slot before reading it, [`undef` Initialization](../reference/glossary.md#undef-initialization) skips a redundant zero-fill pass:

```julia
res = Vector{UInt8}(undef, n + 1)   # every index 1:(n+1) is written unconditionally in _add_digits
```

When elements are *accumulated* with `+=` (as in `_grade_school_mul` or `_karatsuba`'s final sum), use `zeros(UInt8, ...)` or `fill!(Z, zero(eltype(Z)))` so every slot starts at a known zero.

---

## 3. The `undef` & `resize!` Uninitialized-Memory Pitfalls

### Pitfall 1 — Reading Unwritten `undef` Memory
`Vector{UInt8}(undef, n)` and `similar(v)` behave like C's `malloc`: the memory contains **whatever arbitrary bytes were previously on the heap**. Reading an unwritten element is [Undefined Behavior](../reference/glossary.md#undefined-behavior) — it may appear to be `0` in one test run and silently corrupt results in another.

### Pitfall 2 — The `resize!` Uninitialized Tail Bug (`Karatsuba.jl`)
A classic Julia trap (which we caught and fixed in `Karatsuba._add_at_offset!`) is the [`resize!` Uninitialized Tail Pitfall](../reference/glossary.md#resize-uninitialized): growing a `Vector` with `resize!(base, needed)` does **not** zero-fill the newly exposed elements `base[(old_len + 1):needed]`!

```julia
# BUG: base[(old_len+1):needed] contains uninitialized garbage!
# Subsequent `base[jx] + addend[ix] + carry` silently adds random heap bytes!
if length(base) < needed
    resize!(base, needed)
end

# FIX in Karatsuba._add_at_offset!: always zero-fill the newly exposed tail
if length(base) < needed
    old_len = length(base)
    resize!(base, needed)
    @inbounds base[(old_len+1):needed] .= 0x00
end
```

### Quick Reference: Allocation & Initialization Primitives

| Primitive | Zero-Initialized? | Use When |
| :--- | :---: | :--- |
| `Vector{T}(undef, n)` / `Matrix{T}(undef, m, n)` | **No** (garbage) | Every slot is overwritten before being read |
| `similar(A)` | **No** (garbage) | Scratch buffer matching `A`'s concrete type & shape (`MergeSort`) |
| `zeros(T, n)` / `fill!(A, zero(T))` | **Yes** | Slots will be read or accumulated (`+=`) before full overwrite |
| `resize!(v, n)` (growing) | **No** (tail is garbage!) | Growing a vector — **must** zero-fill `(old_len+1):n` if reading/accumulating |
| `sizehint!(v, n)` | N/A (capacity only) | Pre-reserving backing capacity before a `push!` loop to avoid reallocations |
| `copyto!(dst, ...)` | Overwrites target | Fast bulk `memcpy`/`memmove` without allocating a new array |

---

## 4. Broadcast Fusion (`.=`, `.+`) vs. Temporary Allocations

In Julia, non-dotted array expressions allocate a fresh temporary array for **every** operator:

```julia
# Allocates 2 temporary matrices (B + C, then (B + C) - D) and rebinds A:
A = B + C - D

# Broadcast Fusion: 0 allocations, single fused loop writing in-place into A:
A .= B .+ C .- D
```

Thanks to [Broadcast Fusion](../reference/glossary.md#broadcast-fusion), dotted expressions (`.=`, `.+`, `.-`) fuse at parse/lowering time into a single loop with zero intermediate allocations.

In hot inner kernels like `Strassen._add!` / `_sub_from!`, explicit [`@inbounds`](../reference/glossary.md#inbounds) [Column-Major Order](../reference/glossary.md#column-major) loops (`for jx ∈ axes(out, 2), ix ∈ axes(out, 1)`) give the exact same 0-allocation performance while making bounds-check elision and stride-1 traversal completely explicit.

---

## 5. Micro-Challenges (REPL Practice)

### Challenge 1 — Catch the `resize!` Uninitialized Tail Bug
Reproduce the stale-bytes trap directly in the REPL:

```julia
v = fill(0xff, 8)
resize!(v, 2)        # shrinks logical length to 2; backing buffer still holds 0xff!
resize!(v, 8)        # grows back to 8 WITHOUT zero-filling!
@show v              # slots 3:8 are 0xff (or garbage), NOT 0x00!
```

<details>
<summary>Reveal Expected Outcome</summary>

`v` prints `UInt8[0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff]` (or arbitrary stale bytes if reallocated) — proving that `resize!` **never** guarantees zeros in newly exposed elements. Always save `old_len = length(v)` and fill `v[(old_len + 1):needed] .= 0x00` before accumulating.

</details>

### Challenge 2 — Verify Zero Allocations in Hot Kernels & Broadcast Fusion
Run this in the REPL (warm up each expression once first):

```julia
A, B, C, D = (rand(256, 256) for _ ∈ 1:4)
f_temp(B, C, D) = B + C - D
f_fuse!(A, B, C, D) = (A .= B .+ C .- D)

f_temp(B, C, D); f_fuse!(A, B, C, D)
@show @allocated f_temp(B, C, D)
@show @allocated f_fuse!(A, B, C, D)
```

<details>
<summary>Reveal Expected Outcome</summary>

`f_temp(B, C, D)` allocates **~1 MiB** (`2 × 256 × 256 × 8` bytes for two temporary `Matrix{Float64}`s), whereas `f_fuse!(A, B, C, D)` allocates **0 bytes** because `.=` fuses `.+` and `.-` into a single in-place loop.

</details>

---

## 6. Flashcards (Active Recall)

<details>
<summary>Card 1: Why does <code>MergeSort._merge!</code> copy only the left half into <code>buf</code> instead of copying both halves?</summary>

The right half (`mid+1:hi`) can be read directly in place from `v` without being overwritten before it is consumed, cutting `copyto!` memory traffic in half while still preserving stability and `O(n)` auxiliary space.

</details>

<details>
<summary>Card 2: How much total workspace memory does <code>Strassen._build_workspace</code> allocate across all recursion levels?</summary>

Three `h × h` matrices `(S1, S2, P)` per level (`h = n/2, n/4, ...`). By the geometric series `3(n/2)² + 3(n/4)² + ... < n²`, total scratch memory across the entire recursion tree is less than a single `n × n` matrix!

</details>

<details>
<summary>Card 3: What is the <code>resize!</code> uninitialized tail pitfall, and how did we fix it in <code>Karatsuba._add_at_offset!</code>?</summary>

Growing a `Vector` with `resize!(base, needed)` leaves slots `(old_len + 1):needed` uninitialized (stale/garbage bytes). Save `old_len = length(base)` before resizing and zero-fill `@inbounds base[(old_len + 1):needed] .= 0x00` before accumulating into them.

</details>

<details>
<summary>Card 4: When is <code>Vector{T}(undef, n)</code> / <code>similar(v)</code> safe vs. unsafe?</summary>

Safe when every element is overwritten before being read (e.g., `copyto!` into `buf` or writing every index `1:n`). Unsafe when elements are accumulated (`+=`) or partially written, which reads uninitialized garbage memory.

</details>

<details>
<summary>Card 5: What is the difference between <code>resize!(v, n)</code> and <code>sizehint!(v, n)</code>?</summary>

`resize!(v, n)` changes the logical `length(v)` to `n` (exposing uninitialized tail slots if growing). `sizehint!(v, n)` only pre-reserves backing capacity without changing `length(v)`, avoiding repeated reallocations during `push!` loops.

</details>

<details>
<summary>Card 6: Why does <code>A .= B .+ C .- D</code> allocate 0 bytes while <code>A = B + C - D</code> allocates two matrices?</summary>

Julia's broadcast fusion lowers chained dotted operators into a single fused loop writing directly into `A`, whereas non-dotted `+` and `-` each allocate a fresh intermediate `Matrix` before rebinding `A`.

</details>

---

## 7. Retrieval Quiz

### Question 1 of 5 • `resize!` Uninitialized Memory
In `Karatsuba._add_at_offset!`, `base` has length `4` and we grow it with `resize!(base, 8)` before adding into `base[5:8]`. What is guaranteed to be in `base[5:8]` immediately after `resize!`?
- **A.** All slots `5:8` are automatically zero-filled with `0x00` by Julia's runtime.
- **B.** All slots `5:8` are filled with copies of `base[4]` to preserve continuity.
- **C.** All slots `5:8` are initialized to `nothing` until explicitly overwritten.
- **D.** Nothing is guaranteed; slots `5:8` may hold uninitialized or stale garbage bytes.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: D.** `resize!` grows the logical length without zero-filling newly exposed elements, so `base[5:8]` can contain arbitrary stale bytes. You must explicitly zero-fill `base[(old_len + 1):needed] .= 0x00` before accumulating.

</details>

### Question 2 of 5 • `Strassen` Workspace Geometry
Why does `Strassen._build_workspace` allocate only **3** scratch matrices `(S1, S2, P)` per recursion level instead of allocating fresh matrices for each of the 7 recursive products `P₁..P₇`?
- **A.** Because Julia's `NTuple` type supports a maximum of three `Matrix` elements per tuple.
- **B.** Because `P₁..P₇` execute sequentially, so reusing `(S1, S2, P)` keeps total workspace under `n²` elements.
- **C.** Because `@view` quadrants cannot alias more than three parent matrices at the same time.
- **D.** Because `Strassen._strassen!` runs all seven products in parallel threads sharing three buffers.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: B.** Because the 7 recursive calls run sequentially and each product `P` is immediately accumulated into `C11..C22`, reusing the same 3 per-level buffers `(S1, S2, P)` gives zero allocations inside `_strassen!` and bounds total scratch space to `3(n/2)² + 3(n/4)² + ... < n²`.

</details>

### Question 3 of 5 • `MergeSort` Scratch Buffer Optimization
How does `MergeSort._merge!` reduce memory copying compared to a textbook merge that copies both halves into a scratch buffer?
- **A.** It copies only the left half into `buf` with `copyto!` while reading the right half directly in place.
- **B.** It swaps elements using `resize!` and `pop!` so no scratch buffer is allocated at all.
- **C.** It wraps both halves in `@view` slices and merges them with broadcasted `.=` assignments.
- **D.** It allocates a fresh `Vector{T}(undef, mid)` only when `v[mid+1] < v[mid]` is true.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: A.** Copying only the left half (`lo:mid`) into `buf` leaves the right half (`mid+1:hi`) safely in place in `v` (it can never be overwritten before being read), halving memory copy traffic while keeping `0` allocations inside `_mergesort!`.

</details>

### Question 4 of 5 • `undef` vs. `zeros`
When is `Z = Matrix{T}(undef, m, p)` **safe** to pass to an inner kernel?
- **A.** Whenever `T` is a floating-point type like `Float64` rather than an integer type.
- **B.** Whenever the kernel accumulates into `Z` using `Z[ix, jx] += X[ix, kx] * ykj` without clearing `Z`.
- **C.** Whenever the kernel overwrites or explicitly initializes (`fill!`) every slot of `Z` before reading it.
- **D.** Whenever `m` and `p` are exact powers of two so the OS zero-pages the allocation.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: C.** `undef` memory contains arbitrary bytes for every numeric type `T`. It is safe only when the kernel overwrites every element unconditionally or explicitly zeroes `Z` (as `Strassen._mul_naive!` does via `fill!(Z, zero(eltype(Z)))`) before reading or accumulating.

</details>

### Question 5 of 5 • Broadcast Fusion vs. Temporaries
Compare `A = B + C - D` against `A .= B .+ C .- D` for pre-allocated `Matrix{Float64}` arrays of size `512 × 512`. What is the key difference?
- **A.** `A = B + C - D` mutates `A` in place, while `A .= B .+ C .- D` allocates a single fresh copy.
- **B.** Both allocate the exact same two temporary matrices because `-` cannot fuse with `+`.
- **C.** `A .= B .+ C .- D` only avoids allocations when wrapped inside an `@inbounds` block.
- **D.** `A .= B .+ C .- D` fuses into one zero-allocation in-place loop, while `A = B + C - D` allocates two temporaries.

<details>
<summary>Reveal Answer & Explanation</summary>

**Correct: D.** Julia's broadcast fusion combines `.=`, `.+`, and `.-` into a single fused loop writing directly into `A` with 0 heap allocations, whereas non-dotted `B + C - D` allocates a temporary matrix for `B + C` and another for the subtraction.

</details>

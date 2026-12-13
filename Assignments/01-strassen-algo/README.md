# Strassen Algorithm for Matrix Multiplication

**[Assignments Hub](../README.md)** | **[Course Guide (C01 — Week 2)](../../C01/w02/README.md)**

## Principle

Given two square ($n \times n$) matrices $X$ and $Y$, compute their matrix product $Z = X \times Y$.

The straightforward (naive) algorithm has a running time of $\Theta(n^3)$, while Strassen's divide-and-conquer algorithm achieves sub-cubic complexity.

```text
   X (n × n) = | A  B |     Y (n × n) = | E  F |
               | C  D |                 | G  H |

   A, B, ..., H are (n ÷ 2 × n ÷ 2) submatrices
```

Block matrix multiplication gives:
```text
   X × Y = | A × E + B × G    A × F + B × H |
           | C × E + D × G    C × F + D × H |
```
This naive 8-multiplication recursion is still $\Theta(n^3)$. Strassen reduces the 8 recursive products to **7** carefully chosen products plus a constant number of matrix additions and subtractions:

```text
   P₁ = A × (F - H)
   P₂ = (A + B) × H
   P₃ = (C + D) × E
   P₄ = D × (G - E)
   P₅ = (A + D) × (E + H)
   P₆ = (B - D) × (G + H)
   P₇ = (A - C) × (E + F)

   X × Y = | P₅ + P₄ - P₂ + P₆      P₁ + P₂       |
           |      P₃ + P₄       P₁ + P₅ - P₃ - P₇ |
```

By the Master Method ($a = 7$ recursive calls, $b = 2$ half-size subproblems, $d = 2$ for $\Theta(n^2)$ matrix additions/subtractions):
$$a = 7 > b^d = 2^2 = 4 \implies T(n) = \Theta(n^{\log_2 7}) \approx \Theta(n^{2.807})$$

## Baseline Audit & Bug Fixes (`julia_orig/`)

Auditing [julia_orig/strassen_algo.jl](julia_orig/strassen_algo.jl) uncovered four issues (now covered by regression tests in [test/runtests.jl](test/runtests.jl)):

1. **Mixed element types (`InexactError`):** Both `_calc` (base case) and `simple_dot_prod` allocated `zeros(eltype(X), ...)`, crashing when multiplying e.g. `Matrix{Int}` by `Matrix{Float64}`. Fixed via `promote_type(eltype(X), eltype(Y))`.
2. **Empty `0×0` matrices:** Calling `strassen_fn(zeros(Int, 0, 0), zeros(Int, 0, 0))` failed `@assert n > 0` in `closest_power_of_2`. Fixed with an early `n₁ == 0 && return zeros(T, 0, 0)` guard.
3. **Floating-point rounding in `closest_power_of_2(n)`:** `ceil(Integer, log(n) / log(2))` overshot exact powers of 2 such as `2^29` (returning `2^30`, quadrupling memory). Replaced with exact integer `nextpow(2, n)`.
4. **JET top-level failure & docstring math typos:** Simplified `const MInt = Matrix{T} where {T<:Real}` to `const MInt = Matrix` so `JET.report_file` succeeds, and fixed the docstring typos (`P₅ = (A + D) × (E + H)` and `d = 2`).

## Original vs. Modern Implementation

| Aspect | Original ([julia_orig/strassen_algo.jl](julia_orig/strassen_algo.jl)) | Modern ([julia/src/Strassen.jl](julia/src/Strassen.jl)) |
| :--- | :--- | :--- |
| **Input types & shapes** | Square `Matrix` only (`@assert`) | Any `AbstractMatrix{<:Number}` (`Int`, `Float64`, `Complex`, `Rational`, `@view`, `Transpose`), square or rectangular (`DimensionMismatch`) |
| **Quadrant splitting** | Allocates 8 submatrix copies per call | Zero-copy `@view` quadrants |
| **Recursion workspace** | Allocates 10+ temporary matrices & `pack_matrix` per call | Pre-allocated 3-buffer per-level workspace (`S1, S2, P`, `~n²` total); zero allocations inside `_strassen!` |
| **Base case** | Recurses down to `1×1` (`7^6 = 117,649` calls for `64×64`) | Column-major `j, k, i` `_mul_naive!` below configurable `cutoff::Int = 32` (`cutoff = 1` tests pure recursion) |
| **Shared tests** | [test/runtests.jl](test/runtests.jl) (`--orig`: 15 tests) | [test/runtests.jl](test/runtests.jl) (`--modern`: 20 tests) |
| **Performance tests** | `64×64`: **1.1 s** ([test/runtests_perf.jl](test/runtests_perf.jl)) | `64×64` + `256×256` + `512×512`: **2.0 s total** |

### Running Checks & Tests

From `Assignments/`:
```bash
julia --project=. tools/check.jl 01-strassen-algo --orig --jet
julia --project=. tools/check.jl 01-strassen-algo --modern --fmt --jet
julia --project=. tools/check.jl 01-strassen-algo --modern --challenge   # includes 64×64..512×512 perf tests
```

## Lessons Learned

- **3-buffer per-level workspace:** Accumulating each $P_1 \dots P_7$ directly into output quadrants `C11..C22` requires only 3 half-size scratch matrices per recursion level (`~n²` total memory across all levels) and eliminates heap allocations inside the recursion.
- **Column-major base case with cutoff:** In Julia (column-major), iterating `j, k, i` in `_mul_naive!` keeps inner-loop accesses contiguous; switching to it at `cutoff = 32` avoids the exponential overhead of recursing to `1×1`.
- **Exact integer ops over floats:** Always prefer `nextpow(2, n)` over `ceil(Int, log(n) / log(2))` to avoid IEEE-754 rounding overshoots on exact powers of 2.
- **Generic `AbstractMatrix{<:Number}` & standard exceptions:** Accepting any `AbstractMatrix{<:Number}`, promoting element types via `promote_type`, and throwing `DimensionMismatch` / `ArgumentError` aligns the API with Julia's `LinearAlgebra` conventions.

## Version compatibility
This exercise has been tested on Julia versions >=1.10 (verified on Julia 1.13).

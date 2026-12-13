# MergeSort

**[Assignments Hub](../README.md)** | **[Course Guide (C01 — Week 1)](../../C01/w01/README.md)**

Implement a stable $O(n \log n)$ divide-and-conquer MergeSort algorithm.

ref. Coursera/Stanford Algorithms [Divide and Conquer, Sorting and Searching, and Randomized Algorithms](https://www.coursera.org/learn/algorithms-divide-conquer)

## Baseline Audit & Bug Fixes (`julia_orig/`)

Auditing [julia_orig/mergesort.jl](julia_orig/mergesort.jl) uncovered three issues (now covered by regression tests in [test/runtests.jl](test/runtests.jl)):

1. **Violated `!` in-place mutation contract:** `merge_sort!(v)` returned a newly allocated sorted vector without mutating `v` (`res !== v` and `v` remained unsorted). Fixed by copying the sorted result back into `v` (`copyto!(v, _sort(v, 1, length(v)))`) and returning `v`.
2. **Non-`const` global type alias `VT`:** `VT = Vector{T} where {T}` caused `JET.report_file` top-level analysis to fail. Fixed by declaring `const VT = Vector`.
3. **Mixed-eltype `merge`:** `Vector{eltype(vl)}` threw `InexactError` when merging vectors of different element types; fixed via `promote_type(eltype(vl), eltype(vr))`.

## Original vs. Modern Implementation

| Aspect | Original ([julia_orig/mergesort.jl](julia_orig/mergesort.jl)) | Modern ([julia/src/MergeSort.jl](julia/src/MergeSort.jl)) |
| :--- | :--- | :--- |
| **Input types** | `Vector` only (`AbstractVector` throws) | Any `AbstractVector` (including `@view` / `SubArray` and ranges via `merge_sort`) |
| **Auxiliary allocations** | New `Vector` per leaf & merge (`O(n log n)` bytes) | Single reusable `similar(v)` scratch buffer (`O(n)` bytes) |
| **Merge strategy** | Allocates & copies both halves | Copies only left half into scratch buffer; right tail stays in place |
| **Base case & fast paths** | Recurse to length 1; always merges | Stable insertion sort for length `≤ cutoff` (default `16`); skips merge if already ordered (`O(n)` on sorted input) |
| **Public API** | `merge_sort!(v)` | `merge_sort!` and non-mutating `merge_sort` with `lt`, `by`, `rev`, `cutoff` |
| **Shared tests** | [test/runtests.jl](test/runtests.jl) (`--orig`: 30 tests) | [test/runtests.jl](test/runtests.jl) (`--modern`: 44 tests) |
| **Stress test (`1M + 1M + 10M`)** | **4.1 s** ([test/runtests_perf.jl](test/runtests_perf.jl)) | **1.5 s** (~2.7× faster) |

### Running Checks & Tests

From `Assignments/`:
```bash
julia --project=. tools/check.jl 01-merge-sort --orig --jet
julia --project=. tools/check.jl 01-merge-sort --modern --fmt --jet
julia --project=. tools/check.jl 01-merge-sort --modern --challenge   # includes 1M/10M stress tests
```

## Lessons Learned

- **Honor `!` contracts in tests:** Always assert both `res === x` and `x == expected` for mutating `!` functions; asserting only `merge_sort!(x) == expected` hides non-mutating implementations.
- **Single scratch buffer + left-half-only copy:** Pre-allocating one `similar(v)` buffer and copying only `v[lo:mid]` into it cuts merge copies in half, leaves the right tail in place, and eliminates GC pressure (~2.7× speedup on 10M elements).
- **Hybrid base case & already-sorted fast path:** Switching to stable insertion sort at `cutoff = 16` removes small-subarray recursion overhead, while checking `cmp(v[mid + 1], v[mid])` before merging makes already-sorted inputs `O(n)`.
- **Stability using `isless` only:** Testing `!cmp(right, left)` preserves stability on ties without requiring `<=` on custom types, and stays stable even when `rev = true`.
- **Specialize on comparator `cmp::F`:** Parameterizing helper functions on `cmp::F where {F}` lets Julia inline `isless`/`by`/`rev` with zero dynamic dispatch.

## Version compatibility
This exercise has been tested on Julia versions >=1.10 (verified on Julia 1.13).

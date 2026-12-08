# Course 2 — Week 4: Hash Tables, Universal Hashing, Bloom Filters & The 2-SUM Problem — Dual Re-Implementation Blueprint

**[Weekly Guide](README.md)** | **[Course Index](../../README.md)** | **[Assignments Hub](../../Assignments/README.md)**

> *Note: These are reference design sketches (Modern Julia & Rust `std`-only) separated from the weekly course guide. Full wired-up implementations and test suites live under [`Assignments/`](../../Assignments/README.md).*

---

## Dual Re-Implementation Blueprint

### 1. Modern, Idiomatic Julia Re-Implementation
- **Design Principles**:
  - Deduplicate and sort `Vector{Int64}` with `sort!(unique(raw_numbers))`.
  - For each $x$, binary search valid partner bounds using `searchsortedfirst` and `searchsortedlast`.
  - Record targets in a `Set{Int}` or `BitSet`.
- **Reference Implementation**:
```julia
module TwoSumSolver

export count_2sum_targets

function count_2sum_targets(nums::Vector{Int64}, target_low::Int = -10000, target_high::Int = 10000)::Int
    # Step 1: Deduplicate and sort
    sorted_unique = sort(unique(nums))
    n = length(sorted_unique)
    achievable = Set{Int}()

    # Step 2: Binary search candidate range for each x
    for (i, x) in enumerate(sorted_unique)
        y_min = target_low - x
        y_max = target_high - x

        # Find bounds in sorted array
        lo_idx = searchsortedfirst(sorted_unique, y_min)
        hi_idx = searchsortedlast(sorted_unique, y_max)

        if lo_idx <= hi_idx
            for j in lo_idx:hi_idx
                if j != i
                    t = x + sorted_unique[j]
                    if target_low <= t <= target_high
                        push!(achievable, t)
                    end
                end
            end
        end
    end

    return length(achievable)
end

end # module
```

---

### 2. Rust (`std`-only) Re-Implementation
- **Design Principles**:
  - Sort distinct `Vec<i64>` and use `slice::partition_point` for $O(\log n)$ bound lookups.
  - Track achievable targets in a boolean array of size 20,001 (offset by $+10000$).
  - Zero heap allocations during target accumulation.
- **Reference Rust Implementation**:
```rust
pub fn count_2sum_targets(nums: &[i64], target_lo: i64, target_hi: i64) -> usize {
    let mut sorted = nums.to_vec();
    sorted.sort_unstable();
    sorted.dedup();

    let offset = (-target_lo) as usize;
    let range_size = (target_hi - target_lo + 1) as usize;
    let mut target_found = vec![false; range_size];

    for (i, &x) in sorted.iter().enumerate() {
        let y_min = target_lo - x;
        let y_max = target_hi - x;

        // Binary search bounds
        let lo_idx = sorted.partition_point(|&v| v < y_min);
        let hi_idx = sorted.partition_point(|&v| v <= y_max);

        for j in lo_idx..hi_idx {
            if j != i {
                let t = x + sorted[j];
                let idx = (t - target_lo) as usize;
                target_found[idx] = true;
            }
        }
    }

    target_found.iter().filter(|&&found| found).count()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_small_2sum() {
        let nums = [-3, -1, 1, 2, 9, 11];
        // Targets between 0 and 10:
        // -3 + 9 = 6
        // -1 + 1 = 0
        // -1 + 2 = 1
        // -1 + 9 = 8
        // 1 + 2 = 3
        // 1 + 9 = 10
        // Total valid distinct targets in range = 6
        let count = count_2sum_targets(&nums, 0, 10);
        assert_eq!(count, 6);
    }
}
```

# Course 1 — Week 3: The QuickSort Algorithm, Partitioning & Probability Review — Dual Re-Implementation Blueprint

**[Weekly Guide](README.md)** | **[Course Index](../../README.md)** | **[Assignments Hub](../../Assignments/README.md)**

> *Note: These are reference design sketches (Modern Julia & Rust `std`-only) separated from the weekly course guide. Full wired-up implementations and test suites live under [`Assignments/`](../../Assignments/README.md).*

---

## Dual Re-Implementation Blueprint

### 1. Modern, Idiomatic Julia Re-Implementation
- **Design Principles**:
  - Use an `@enum PivotRule First Last Median3` to drive pivot selection cleanly via multiple dispatch or pattern matching.
  - In-place swaps via `a[i], a[j] = a[j], a[i]`.
  - Zero allocation recursion.
- **Reference Implementation**:
```julia
module QuickSortCounting

export PivotRule, First, Last, Median3, quicksort_count!

@enum PivotRule First Last Median3

function median3_index(a::AbstractVector{Int}, l::Int, r::Int)::Int
    m = l + (r - l) ÷ 2
    # Elements: a[l], a[m], a[r]
    vl, vm, vr = a[l], a[m], a[r]
    if (vl <= vm && vm <= vr) || (vr <= vm && vm <= vl)
        return m
    elseif (vm <= vl && vl <= vr) || (vr <= vl && vl <= vm)
        return l
    else
        return r
    end
end

function choose_pivot!(a::AbstractVector{Int}, l::Int, r::Int, rule::PivotRule)
    p_idx = if rule == First
        l
    elseif rule == Last
        r
    else # Median3
        median3_index(a, l, r)
    end
    if p_idx != l
        a[l], a[p_idx] = a[p_idx], a[l]
    end
end

function partition!(a::AbstractVector{Int}, l::Int, r::Int)::Int
    pivot = a[l]
    i = l + 1
    @inbounds for j in l+1:r
        if a[j] < pivot
            a[i], a[j] = a[j], a[i]
            i += 1
        end
    end
    # Put pivot in its final sorted position
    a[l], a[i - 1] = a[i - 1], a[l]
    return i - 1
end

function quicksort_count!(a::AbstractVector{Int}, l::Int, r::Int, rule::PivotRule)::Int64
    if l >= r
        return 0
    end

    # Comparison count rule: m - 1 comparisons added for subarray of length m
    comp_count = Int64(r - l)

    choose_pivot!(a, l, r, rule)
    pivot_pos = partition!(a, l, r)

    comp_count += quicksort_count!(a, l, pivot_pos - 1, rule)
    comp_count += quicksort_count!(a, pivot_pos + 1, r, rule)

    return comp_count
end

function quicksort_count!(a::AbstractVector{Int}, rule::PivotRule)::Int64
    return quicksort_count!(a, 1, length(a), rule)
end

end # module
```

---

### 2. Rust (`std`-only) Re-Implementation
- **Design Principles**:
  - Enum `PivotStrategy { First, Last, MedianOfThree }`.
  - Generic function over `T: Ord + Copy`.
  - Slice indexing `&mut [T]` with `0..len` indexing.
- **Reference Rust Implementation**:
```rust
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum PivotStrategy {
    First,
    Last,
    MedianOfThree,
}

pub fn quicksort_count<T: Ord + Copy>(arr: &mut [T], strategy: PivotStrategy) -> u64 {
    if arr.len() <= 1 {
        return 0;
    }
    qsort(arr, 0, arr.len() - 1, strategy)
}

fn choose_pivot<T: Ord + Copy>(arr: &mut [T], l: usize, r: usize, strategy: PivotStrategy) {
    let p_idx = match strategy {
        PivotStrategy::First => l,
        PivotStrategy::Last => r,
        PivotStrategy::MedianOfThree => {
            let m = l + (r - l) / 2;
            let (vl, vm, vr) = (arr[l], arr[m], arr[r]);
            if (vl <= vm && vm <= vr) || (vr <= vm && vm <= vl) {
                m
            } else if (vm <= vl && vl <= vr) || (vr <= vl && vl <= vm) {
                l
            } else {
                r
            }
        }
    };
    if p_idx != l {
        arr.swap(l, p_idx);
    }
}

fn partition<T: Ord + Copy>(arr: &mut [T], l: usize, r: usize) -> usize {
    let pivot = arr[l];
    let mut i = l + 1;
    for j in l + 1..=r {
        if arr[j] < pivot {
            arr.swap(i, j);
            i += 1;
        }
    }
    arr.swap(l, i - 1);
    i - 1
}

fn qsort<T: Ord + Copy>(arr: &mut [T], l: usize, r: usize, strategy: PivotStrategy) -> u64 {
    if l >= r {
        return 0;
    }
    let mut comparisons = (r - l) as u64;

    choose_pivot(arr, l, r, strategy);
    let p_pos = partition(arr, l, r);

    if p_pos > l {
        comparisons += qsort(arr, l, p_pos - 1, strategy);
    }
    if p_pos < r {
        comparisons += qsort(arr, p_pos + 1, r, strategy);
    }
    comparisons
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_small_quicksort() {
        let mut a = [3, 8, 2, 5, 1, 4, 7, 6];
        let c = quicksort_count(&mut a, PivotStrategy::First);
        assert_eq!(a, [1, 2, 3, 4, 5, 6, 7, 8]);
        assert!(c > 0);
    }
}
```

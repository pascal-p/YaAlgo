# Course 1 — Week 2: Divide-and-Conquer Basics, the Master Method & Counting Inversions — Dual Re-Implementation Blueprint

**[Weekly Guide](README.md)** | **[Course Index](../../README.md)** | **[Assignments Hub](../../Assignments/README.md)**

> *Note: These are reference design sketches (Modern Julia & Rust `std`-only) separated from the weekly course guide. Full wired-up implementations and test suites live under [`Assignments/`](../../Assignments/README.md).*

---

## Dual Re-Implementation Blueprint

### 1. Modern, Idiomatic Julia Re-Implementation
- **Design Principles**:
  - In-place merge sort using a single pre-allocated auxiliary scratch buffer `aux` to avoid allocating new sub-arrays at every recursion level.
  - Return `Int64` for the inversion count.
  - Use `@inbounds` and `@views` for memory efficiency and zero allocations during recursion.
- **Reference Implementation**:
```julia
module InversionCounting

export count_inversions

function count_inversions(arr::Vector{Int})::Int64
    a = copy(arr)
    aux = similar(a)
    return sort_and_count!(a, aux, 1, length(a))
end

function sort_and_count!(a::Vector{Int}, aux::Vector{Int}, lo::Int, hi::Int)::Int64
    if lo >= hi
        return 0
    end
    mid = lo + (hi - lo) ÷ 2
    left_inv = sort_and_count!(a, aux, lo, mid)
    right_inv = sort_and_count!(a, aux, mid + 1, hi)
    split_inv = merge_and_count!(a, aux, lo, mid, hi)
    return left_inv + right_inv + split_inv
end

function merge_and_count!(a::Vector{Int}, aux::Vector{Int}, lo::Int, mid::Int, hi::Int)::Int64
    # Copy slice to aux
    @inbounds for k in lo:hi
        aux[k] = a[k]
    end

    inv_count = Int64(0)
    i = lo
    j = mid + 1

    @inbounds for k in lo:hi
        if i > mid
            a[k] = aux[j]
            j += 1
        elseif j > hi
            a[k] = aux[i]
            i += 1
        elseif aux[i] <= aux[j]
            a[k] = aux[i]
            i += 1
        else
            a[k] = aux[j]
            # Key step: aux[j] is smaller than all remaining elements in left half aux[i..mid]
            inv_count += (mid - i + 1)
            j += 1
        end
    end
    return inv_count
end

end # module
```

---

### 2. Rust (`std`-only) Re-Implementation
- **Design Principles**:
  - Zero external dependencies. Single auxiliary vector allocation reused across the entire recursion stack.
  - Safe Rust slice operations; accumulator uses `u64`.
  - Generic over any type implementing `Ord + Copy`.
- **Reference Rust Implementation**:
```rust
pub fn count_inversions<T: Ord + Copy>(arr: &mut [T]) -> u64 {
    let mut aux = arr.to_vec();
    sort_and_count(arr, &mut aux, 0, arr.len())
}

fn sort_and_count<T: Ord + Copy>(arr: &mut [T], aux: &mut [T], lo: usize, hi: usize) -> u64 {
    if hi <= lo + 1 {
        return 0;
    }
    let mid = lo + (hi - lo) / 2;
    let mut inv = 0u64;
    inv += sort_and_count(arr, aux, lo, mid);
    inv += sort_and_count(arr, aux, mid, hi);
    inv += merge_and_count(arr, aux, lo, mid, hi);
    inv
}

fn merge_and_count<T: Ord + Copy>(arr: &mut [T], aux: &mut [T], lo: usize, mid: usize, hi: usize) -> u64 {
    aux[lo..hi].copy_from_slice(&arr[lo..hi]);

    let mut inv = 0u64;
    let mut i = lo;
    let mut j = mid;

    for k in lo..hi {
        if i >= mid {
            arr[k] = aux[j];
            j += 1;
        } else if j >= hi {
            arr[k] = aux[i];
            i += 1;
        } else if aux[i] <= aux[j] {
            arr[k] = aux[i];
            i += 1;
        } else {
            arr[k] = aux[j];
            // Remaining elements in left half [i..mid) are strictly greater than aux[j]
            inv += (mid - i) as u64;
            j += 1;
        }
    }
    inv
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_small_inversions() {
        let mut arr = [1, 3, 5, 2, 4, 6];
        // Inversions: (3,2), (5,2), (5,4) = 3
        assert_eq!(count_inversions(&mut arr), 3);
        assert_eq!(arr, [1, 2, 3, 4, 5, 6]);
    }

    #[test]
    fn test_reverse_sorted() {
        let mut arr = [6, 5, 4, 3, 2, 1];
        // 6 * 5 / 2 = 15
        assert_eq!(count_inversions(&mut arr), 15);
    }
}
```

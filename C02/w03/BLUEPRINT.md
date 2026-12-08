# Course 2 — Week 3: Heaps, Balanced Binary Search Trees & Median Maintenance — Dual Re-Implementation Blueprint

**[Weekly Guide](README.md)** | **[Course Index](../../README.md)** | **[Assignments Hub](../../Assignments/README.md)**

> *Note: These are reference design sketches (Modern Julia & Rust `std`-only) separated from the weekly course guide. Full wired-up implementations and test suites live under [`Assignments/`](../../Assignments/README.md).*

---

## Dual Re-Implementation Blueprint

### 1. Modern, Idiomatic Julia Re-Implementation
- **Design Principles**:
  - Implement dynamic median stream processor using a pair of heaps.
  - In Julia standard library, `Vector` with sorting/heap functions or simple array-based heaps provides optimal performance.
- **Reference Implementation**:
```julia
module MedianMaintenance

export compute_median_sum

mutable struct DualHeapMedian
    low::Vector{Int}   # max-heap: store negated values for min-heap implementation, or custom comparator
    high::Vector{Int}  # min-heap

    function DualHeapMedian()
        new(Int[], Int[])
    end
end

# Julia Base provides heap functions: push!(arr, val) and sort!(arr) or custom heapify
function insert_and_get_median!(dh::DualHeapMedian, x::Int)::Int
    # Add to low (max-heap) or high (min-heap)
    if isempty(dh.low) || x <= dh.low[1]
        push_max_heap!(dh.low, x)
    else
        push_min_heap!(dh.high, x)
    end

    # Rebalance
    if length(dh.low) > length(dh.high) + 1
        val = pop_max_heap!(dh.low)
        push_min_heap!(dh.high, val)
    elseif length(dh.high) > length(dh.low)
        val = pop_min_heap!(dh.high)
        push_max_heap!(dh.low, val)
    end

    return dh.low[1]
end

# Basic binary heap helper routines
function push_max_heap!(h::Vector{Int}, x::Int)
    push!(h, x)
    i = length(h)
    while i > 1
        p = i ÷ 2
        if h[p] < h[i]
            h[p], h[i] = h[i], h[p]
            i = p
        else
            break
        end
    end
end

function pop_max_heap!(h::Vector{Int})::Int
    ret = h[1]
    h[1] = h[end]
    pop!(h)
    i = 1
    n = length(h)
    while 2i <= n
        left = 2i
        right = left + 1
        largest = left
        if right <= n && h[right] > h[left]
            largest = right
        end
        if h[largest] > h[i]
            h[i], h[largest] = h[largest], h[i]
            i = largest
        else
            break
        end
    end
    return ret
end

function push_min_heap!(h::Vector{Int}, x::Int)
    push!(h, x)
    i = length(h)
    while i > 1
        p = i ÷ 2
        if h[p] > h[i]
            h[p], h[i] = h[i], h[p]
            i = p
        else
            break
        end
    end
end

function pop_min_heap!(h::Vector{Int})::Int
    ret = h[1]
    h[1] = h[end]
    pop!(h)
    i = 1
    n = length(h)
    while 2i <= n
        left = 2i
        right = left + 1
        smallest = left
        if right <= n && h[right] < h[left]
            smallest = right
        end
        if h[smallest] < h[i]
            h[i], h[smallest] = h[smallest], h[i]
            i = smallest
        else
            break
        end
    end
    return ret
end

function compute_median_sum(stream::Vector{Int})::Int
    dh = DualHeapMedian()
    sum_medians = 0
    for x in stream
        med = insert_and_get_median!(dh, x)
        sum_medians = (sum_medians + med) % 10_000
    end
    return sum_medians
end

end # module
```

---

### 2. Rust (`std`-only) Re-Implementation
- **Design Principles**:
  - `std::collections::BinaryHeap` implements a standard Max-Heap.
  - Wrapping elements in `std::cmp::Reverse` transforms `BinaryHeap` into a Min-Heap.
  - Enforce size invariant in $O(\log n)$ per streaming element.
- **Reference Rust Implementation**:
```rust
use std::cmp::Reverse;
use std::collections::BinaryHeap;

pub struct DualHeapMedian {
    low: BinaryHeap<i64>,              // Max-Heap for lower half
    high: BinaryHeap<Reverse<i64>>,    // Min-Heap for upper half
}

impl DualHeapMedian {
    pub fn new() -> Self {
        Self {
            low: BinaryHeap::new(),
            high: BinaryHeap::new(),
        }
    }

    pub fn insert_and_get_median(&mut self, x: i64) -> i64 {
        // Step 1: Insert into appropriate heap
        if self.low.is_empty() || x <= *self.low.peek().unwrap() {
            self.low.push(x);
        } else {
            self.high.push(Reverse(x));
        }

        // Step 2: Rebalance to maintain |low| == |high| or |low| == |high| + 1
        if self.low.len() > self.high.len() + 1 {
            let val = self.low.pop().unwrap();
            self.high.push(Reverse(val));
        } else if self.high.len() > self.low.len() {
            let Reverse(val) = self.high.pop().unwrap();
            self.low.push(val);
        }

        // Step 3: Median is always the root of the low max-heap
        *self.low.peek().unwrap()
    }
}

pub fn sum_medians_modulo(stream: &[i64], modulo: i64) -> i64 {
    let mut tracker = DualHeapMedian::new();
    let mut sum = 0i64;
    for &val in stream {
        let med = tracker.insert_and_get_median(val);
        sum = (sum + med) % modulo;
    }
    sum
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_small_median_sequence() {
        let stream = [5, 15, 1, 3];
        // Stream:
        // 5           -> median = 5
        // 5, 15       -> median = 5
        // 5, 15, 1    -> [1, 5, 15] -> median = 5
        // 5, 15, 1, 3 -> [1, 3, 5, 15] -> median = 3 (even length: k/2-th element = 2nd = 3)
        // Sum = 5 + 5 + 5 + 3 = 18
        assert_eq!(sum_medians_modulo(&stream, 10_000), 18);
    }
}
```

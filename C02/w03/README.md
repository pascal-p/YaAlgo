# Course 2 — Week 3: Heaps, Balanced Binary Search Trees & Median Maintenance

- **Course**: [Course 2 — Graph Search, Shortest Paths, and Data Structures](../../README.md) (Stanford University / Coursera)
- **Instructor**: Prof. Tim Roughgarden
- **Assignments Hub**: [`Assignments/README.md`](../../Assignments/README.md)
- **Programming Assignment**: [Median Maintenance (Heap)](../../Assignments/08-median-maintenance-heap/README.md) | [Median Maintenance (BST)](../../Assignments/10-median-maintenance-bst/README.md)
- **Companion Modules**: [Binary Heap (`YAH`)](../../Assignments/08-heap/README.md), [HeapSort](../../Assignments/08-heap-sort/README.md), [BST (`YAB`)](../../Assignments/09-bst/README.md)
- **Personal Status**: Completed (Course 2 Final Grade: **98.00%**)
- **Local Course Notes**: `../notes.org` *(git-ignored)*
- **Canonical Test Cases**: [`beaunus/stanford-algs`](https://github.com/beaunus/stanford-algs)

---

## 1. Weekly Curriculum & Lecture Breakdown

Week 3 explores priority queues (**Binary Heaps**) and dynamic sorted containers (**Balanced Binary Search Trees / Red-Black Trees**), culminating in the **Median Maintenance** streaming algorithm using dual heaps.

### Lecture Breakdown (9 Lectures)

| Video File | Subtitle Transcript | Topic / Lecture Title | Mathematical & Algorithmic Focus | Slides & In-Lecture Prompts |
|:---|:---|:---|:---|:---|
| `01.mp4` | `01.txt` | **Heaps: Operations & Applications** | Priority queue ADT: `Insert` and `Extract-Min` in $O(\log n)$; HeapSort in $O(n \log n)$; event-driven simulation | `Algo2_slides/Part12/` |
| `02.mp4` | `02.txt` | **Heap Implementation & Invariants** | Complete binary tree packed into flat array: parent at $\lfloor i/2 \rfloor$, children at $2i$ and $2i+1$; bubble-up and bubble-down in $O(\log n)$ | `Algo2_slides/Part12/` |
| `03.mp4` | `03.txt` | **Balanced BSTs: Basics** | Binary Search Tree property: keys in left subtree $\le$ node key $\le$ keys in right subtree; worst-case height $O(n)$ vs balanced height $O(\log n)$ | `Algo2_slides/Part13/` |
| `04.mp4` | `04.txt` | **BST: Search, Min/Max, Traversal** | Searching in $O(\text{height})$; minimum/maximum; predecessor/successor; in-order traversal visits keys in sorted order in $O(n)$ time | `Algo2_slides/Part13/` |
| `05.mp4` | `05.txt` | **BST: Insert & Delete** | Insertion via search leaf attachment; 3 cases of deletion (no children, 1 child, 2 children using in-order predecessor/successor replacement) | `Algo2_slides/Part13/` |
| `06.mp4` | `06.txt` | **Red-Black Trees: Invariants** | 4 Invariants: (1) every node red/black; (2) root is black; (3) no two red nodes adjacent; (4) every root-null path has same black-height $\implies h \le 2 \log_2(n+1)$ | `Algo2_slides/Part13/` |
| `07.mp4` | `07.txt` | **Tree Rotations** | Local primitive modifying tree pointers while strictly preserving the BST search invariant in $O(1)$ time; Left-Rotate and Right-Rotate | `Algo2_slides/Part13/` |
| `08.mp4` | `08.txt` | **Red-Black Tree: Rebalancing** | Recoloring and rotations on insert/delete to maintain the black-height invariant in $O(\log n)$ operations | `Algo2_slides/Part13/` |
| `09.mp4` | `09.txt` | **Order-Statistic Trees** | Augmenting BST nodes with `size` of subtree; computing $k$-th smallest element (`Select`) and `Rank` of a key in $O(\log n)$ time | `Algo2_slides/Part13/` |

---

## 2. Local Course Resources *(git-ignored)*

- **Slide Decks**: `../Algo2_slides/Part12/`, `../Algo2_slides/Part13/`
- **Assignments & Problem Sets**: `2020-11-20 Programming Assignment #3.png`, `2021-01-11 Programming Assignment #3.png`, `Quiz_2020-11-20 Problem Set #3.png`, `2021-01-11 Problem Set #3_p1_100p.png`, `2021-01-11 Problem Set #3_p2_100p.png`

---

## 3. Programming Assignment #3: Median Maintenance

- **Assignment Specs**: [08-median-maintenance-heap/README.md](../../Assignments/08-median-maintenance-heap/README.md) | [10-median-maintenance-bst/README.md](../../Assignments/10-median-maintenance-bst/README.md)
- **Existing Julia Implementation**:
  - Dual-Heap PA: [median_maint.jl](../../Assignments/08-median-maintenance-heap/median_maint.jl), [runtests.jl](../../Assignments/08-median-maintenance-heap/runtests.jl)
  - BST PA: [median_maint.jl](../../Assignments/10-median-maintenance-bst/median_maint.jl), [runtests.jl](../../Assignments/10-median-maintenance-bst/runtests.jl)
  - Supporting Modules: [08-heap](../../Assignments/08-heap/README.md) (`YAH`), [08-heap-sort](../../Assignments/08-heap-sort/README.md), [09-bst](../../Assignments/09-bst/README.md) (`YAB`)

### 3.1 Problem Specification
Download `Median.txt`, which contains a stream of 10,000 integers arriving one by one ($x_1, x_2, \dots, x_{10000}$).
Let $m_k$ denote the median of the first $k$ numbers $\{x_1, \dots, x_k\}$:
- If $k$ is odd, $m_k$ is the $(k+1)/2$-th smallest element.
- If $k$ is even, $m_k$ is the $k/2$-th smallest element.

Compute the sum of these 10,000 medians modulo 10,000:
$$\text{Output} = \left( \sum_{k=1}^{10000} m_k \right) \bmod 10000$$

### 3.2 The Dual-Heap Architectural Pattern
Maintaining a running median naively by re-sorting requires $O(k \log k)$ per step, leading to $O(n^2 \log n)$ total time.
The canonical **Dual-Heap Architecture** solves this in $O(\log k)$ per step ($O(n \log n)$ overall):

1. Maintain two heaps:
   - **$H_{low}$**: A **Max-Heap** storing the smaller half of the elements.
   - **$H_{high}$**: A **Min-Heap** storing the larger half of the elements.
2. **Invariants**:
   - Every element in $H_{low} \le$ every element in $H_{high}$.
   - Size balance: $|H_{low}| = |H_{high}|$ (if $k$ is even) or $|H_{low}| = |H_{high}| + 1$ (if $k$ is odd).
3. **Median Extraction**:
   - By convention, the median is always the maximum element of $H_{low}$ (`H_low.peek()`).
4. **Insertion Algorithm**:
   - If $x \le \max(H_{low})$, insert $x$ into $H_{low}$; else insert $x$ into $H_{high}$.
   - **Rebalance**:
     - If $|H_{low}| > |H_{high}| + 1$, pop the max of $H_{low}$ and push into $H_{high}$.
     - If $|H_{high}| > |H_{low}|$, pop the min of $H_{high}$ and push into $H_{low}$.

### 3.3 Target Solution / Verified Result
$$\sum_{k=1}^{10000} m_k \bmod 10000 = \mathbf{1213}$$

*(Submitted and verified with 100% autograder score on Coursera).*

---

## 4. Personal Notes & Order-Statistic BST (from `notes.org`)

As documented in `notes.org`, the problem can also be solved using an **Order-Statistic Binary Search Tree**:
- Each node maintains a `count` (the number of nodes in its subtree).
- Finding the $k$-th smallest element takes $O(\text{height}) = O(\log n)$ by inspecting the left subtree's `count`:
  - If `left.count == k - 1`, current node is the $k$-th element.
  - If `left.count >= k`, recurse into left subtree.
  - If `left.count < k - 1`, recurse into right subtree with rank $k - \text{left.count} - 1$.
- While the Order-Statistic Tree is mathematically elegant, the **Dual-Heap approach is substantially simpler and faster** in practice because binary heaps have zero pointer overhead and excellent memory locality in contiguous arrays.

---

## 5. Dual Re-Implementation Blueprint

### 5.1 Modern, Idiomatic Julia Re-Implementation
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

### 5.2 Rust (`std`-only) Re-Implementation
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

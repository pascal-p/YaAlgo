# Course 3 — Week 3: Huffman Coding & Dynamic Programming (Maximum-Weight Independent Set) — Dual Re-Implementation Blueprint

**[Weekly Guide](README.md)** | **[Course Index](../../README.md)** | **[Assignments Hub](../../Assignments/README.md)**

> *Note: These are reference design sketches (Modern Julia & Rust `std`-only) separated from the weekly course guide. Full wired-up implementations and test suites live under [`Assignments/`](../../Assignments/README.md).*

---

## Dual Re-Implementation Blueprint

### 1. Modern, Idiomatic Julia Re-Implementation
- **Design Principles**:
  - Pure Julia min-heap with tuples `(weight, min_depth, max_depth)`.
  - 1D array DP for MWIS with reverse reconstruction pass.
- **Reference Implementation**:
```julia
module HuffmanAndMWIS

export solve_huffman, solve_mwis

struct HuffmanNode
    weight::Int64
    min_depth::Int
    max_depth::Int
end

function solve_huffman(weights::Vector{Int64})::Tuple{Int, Int}
    # Initialize min-heap of leaf nodes
    pq = [HuffmanNode(w, 0, 0) for w in weights]
    sort!(pq, by = n -> n.weight)

    while length(pq) > 1
        t1 = popfirst!(pq)
        t2 = popfirst!(pq)

        merged = HuffmanNode(
            t1.weight + t2.weight,
            1 + min(t1.min_depth, t2.min_depth),
            1 + max(t1.max_depth, t2.max_depth)
        )

        # Insert back preserving sorted order (or use Base.Collections / PriorityQueue)
        idx = searchsortedfirst(pq, merged, by = n -> n.weight)
        insert!(pq, idx, merged)
    end

    root = pq[1]
    return (root.max_depth, root.min_depth)
end

function solve_mwis(weights::Vector{Int64}, query_vertices::Vector{Int})::String
    n = length(weights)
    A = zeros(Int64, n + 1)
    A[1] = 0
    A[2] = weights[1]

    for i in 2:n
        A[i + 1] = max(A[i], A[i - 1] + weights[i])
    end

    # Reconstruction pass
    in_mwis = falses(n)
    i = n
    while i >= 1
        if i == 1
            in_mwis[1] = true
            break
        end
        if A[i] >= A[i - 1] + weights[i]
            i -= 1
        else
            in_mwis[i] = true
            i -= 2
        end
    end

    # Build bit string for query vertices
    return join([in_mwis[v] ? "1" : "0" for v in query_vertices])
end

end # module
```

---

### 2. Rust (`std`-only) Re-Implementation
- **Design Principles**:
  - `std::collections::BinaryHeap<Reverse<HuffmanNode>>` for Huffman.
  - 1D `Vec<i64>` DP table for MWIS with zero heap allocations during query answering.
- **Reference Rust Implementation**:
```rust
use std::cmp::Reverse;
use std::collections::BinaryHeap;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
struct HuffmanNode {
    weight: i64,
    min_depth: usize,
    max_depth: usize,
}

impl Ord for HuffmanNode {
    fn cmp(&self, other: &Self) -> std::cmp::Ordering {
        self.weight.cmp(&other.weight)
    }
}

impl PartialOrd for HuffmanNode {
    fn partial_cmp(&self, other: &Self) -> Option<std::cmp::Ordering> {
        Some(self.cmp(other))
    }
}

pub fn huffman_code_lengths(weights: &[i64]) -> (usize, usize) {
    let mut heap: BinaryHeap<Reverse<HuffmanNode>> = weights
        .iter()
        .map(|&w| Reverse(HuffmanNode { weight: w, min_depth: 0, max_depth: 0 }))
        .collect();

    while heap.len() > 1 {
        let Reverse(t1) = heap.pop().unwrap();
        let Reverse(t2) = heap.pop().unwrap();

        let merged = HuffmanNode {
            weight: t1.weight + t2.weight,
            min_depth: 1 + t1.min_depth.min(t2.min_depth),
            max_depth: 1 + t1.max_depth.max(t2.max_depth),
        };
        heap.push(Reverse(merged));
    }

    let Reverse(root) = heap.pop().unwrap();
    (root.max_depth, root.min_depth)
}

pub fn mwis_query(weights: &[i64], queries: &[usize]) -> String {
    let n = weights.len();
    let mut dp = vec![0i64; n + 1];
    dp[1] = weights[0];

    for i in 2..=n {
        dp[i] = dp[i - 1].max(dp[i - 2] + weights[i - 1]);
    }

    let mut in_mwis = vec![false; n + 1];
    let mut i = n;
    while i >= 1 {
        if i == 1 {
            in_mwis[1] = true;
            break;
        }
        if dp[i - 1] >= dp[i - 2] + weights[i - 1] {
            i -= 1;
        } else {
            in_mwis[i] = true;
            i -= 2;
        }
    }

    queries
        .iter()
        .map(|&q| if in_mwis[q] { '1' } else { '0' })
        .collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_mwis_small() {
        let weights = [1, 4, 5, 4];
        // Path: 1 - 4 - 5 - 4
        // Possible independent sets: {1, 5} = 6, {4, 4} = 8 -> optimal is vertices 2 and 4
        let res = mwis_query(&weights, &[1, 2, 3, 4]);
        assert_eq!(res, "0101");
    }
}
```

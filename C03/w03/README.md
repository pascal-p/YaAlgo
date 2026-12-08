# Course 3 — Week 3: Huffman Coding & Dynamic Programming (Maximum-Weight Independent Set)

- **Course**: [Course 3 — Greedy Algorithms, Minimum Spanning Trees, and Dynamic Programming](../../README.md) (Stanford University / Coursera)
- **Instructor**: Prof. Tim Roughgarden
- **Assignments Hub**: [`Assignments/README.md`](../../Assignments/README.md)
- **Programming Assignments**: [Huffman Coding](../../Assignments/15-1-greedy-huffman-coding/README.md) | [Path MWIS (DP)](../../Assignments/15-2-dp-max-weight/README.md)
- **Personal Status**: Completed (Course 3 Final Grade: **99.50%**)
- **Local Course Notes**: `../notes.org` *(git-ignored)*
- **Canonical Test Cases**: [`beaunus/stanford-algs`](https://github.com/beaunus/stanford-algs)

---

## 1. Weekly Curriculum & Lecture Breakdown

Week 3 explores **Huffman Coding** (the definitive greedy algorithm for optimal variable-length prefix-free codes) and introduces the **Dynamic Programming (DP)** paradigm through the **Maximum-Weight Independent Set (MWIS)** problem on path graphs.

### Lecture Breakdown (11 Lectures)

| Video File | Subtitle Transcript | Topic / Lecture Title | Mathematical & Algorithmic Focus | Slides & In-Lecture Prompts |
|:---|:---|:---|:---|:---|
| `01.mp4` | `01.txt` | **Huffman Codes: Problem Definition** | Fixed-length vs. variable-length codes; prefix-free requirement; representing codes as binary trees | `Algo3_slides/Part09/` |
| `02.mp4` | `02.txt` | **Huffman's Greedy Algorithm** | Bottom-up tree construction: repeatedly merge two lowest-frequency trees into a composite node | `Algo3_slides/Part09/` |
| `03.mp4` | `03.txt` | **Correctness of Huffman's Algorithm** | Inductive proof: swapping lowest frequency symbols to deepest sibling leaves strictly preserves optimality | `Algo3_slides/Part09/` |
| `04.mp4` | `04.txt` | **Implementation & Running Time** | Min-heap implementation in $O(n \log n)$; Two-Queue linear-time $O(n)$ implementation for pre-sorted inputs | `Algo3_slides/Part09/` |
| `05.mp4` | `05.txt` | **Introduction to Dynamic Programming** | Core philosophy: identify subproblems, express solution via recurrence, solve bottom-up without redundant work | `Algo3_slides/Part10/` |
| `06.mp4` | `06.txt` | **Motivating Example: MWIS on Paths** | Graph $G=(V, E)$ is a line path with vertex weights $w_i \ge 0$; independent set contains no adjacent vertices | `Algo3_slides/Part10/` |
| `07.mp4` | `07.txt` | **MWIS: Optimal Substructure** | Key recurrence: last vertex $v_n$ is either in the optimal set (yielding $w_n + \text{MWIS}(G_{n-2})$) or not (yielding $\text{MWIS}(G_{n-1})$) | `Algo3_slides/Part10/` |
| `08.mp4` | `08.txt` | **MWIS: Algorithm & Reconstruction** | Linear-time $O(n)$ table filling: $A[i] = \max(A[i-1], A[i-2] + w_i)$; backward traceback pass for solution reconstruction | `Algo3_slides/Part10/` |
| `09.mp4` | `09.txt` | **Principles of Dynamic Programming** | Three hallmarks: polynomial number of subproblems, systematic evaluation order, correct optimal substructure | `Algo3_slides/Part10/` |
| `10.mp4` | `10.txt` | **The Knapsack Problem: Intro** | Items with values $v_i$ and weights $w_i$; capacity $W$; exponential subsets $2^n$ vs pseudo-polynomial DP | `Algo3_slides/Part11/` |
| `11.mp4` | `11.txt` | **Knapsack Problem: Recurrence** | 2D recurrence: $V[i, x] = \max(V[i-1, x], V[i-1, x - w_i] + v_i)$ for capacity $x \in [0, W]$ in $O(n W)$ time | `Algo3_slides/Part11/` |

---

## 2. Local Course Resources *(git-ignored)*

- **Slide Decks**: `../Algo3_slides/Part09/`, `../Algo3_slides/Part10/`, `../Algo3_slides/Part11/`
- **Assignments & Problem Sets**: `2021-01-11 Programming Assignment #3.png`, `2020-12-10 Programming Assignment #3-1.png`, `2020-12-10 Programming Assignment #3-2.png`, `Quiz_2020-12-12 Problem Set #3.1.png`, `Quiz_2020-12-12 Problem Set #3.2.png`, `2021-01-11 Problem Set #3_p1_100p.png`, `2021-01-11 Problem Set #3_p2_100p.png`

---

## 3. Programming Assignment #3: Huffman & MWIS

- **Assignment Specs**: [15-1-greedy-huffman-coding/README.md](../../Assignments/15-1-greedy-huffman-coding/README.md) | [15-2-dp-max-weight/README.md](../../Assignments/15-2-dp-max-weight/README.md)
- **Existing Julia Implementation**:
  - Huffman Coding: [huffman_coding_heap.jl](../../Assignments/15-1-greedy-huffman-coding/huffman_coding_heap.jl), [huffman_coding_sort_qs.jl](../../Assignments/15-1-greedy-huffman-coding/huffman_coding_sort_qs.jl), [src/YATRIE.jl](../../Assignments/15-1-greedy-huffman-coding/src/YATRIE.jl), [src/YARX.jl](../../Assignments/15-1-greedy-huffman-coding/src/YARX.jl)
  - Path MWIS: [mwis_dp.jl](../../Assignments/15-2-dp-max-weight/mwis_dp.jl), [runtests.jl](../../Assignments/15-2-dp-max-weight/runtests.jl)

### 3.1 Problem 1 & 2: Huffman Coding
Download `huffman.txt`, which contains 1,000 alphabet symbols with their associated weights (frequencies).
Run Huffman's greedy algorithm and report:
1. The **maximum length of a codeword** in the resulting optimal prefix-free code:
   - **Verified Answer**: **`19`**
2. The **minimum length of a codeword**:
   - **Verified Answer**: **`9`**

### 3.2 Problem 3: Maximum-Weight Independent Set (MWIS)
Download `mwis.txt`, which contains the vertex weights for a path graph of 1,000 vertices:
- Use 1D dynamic programming to compute the MWIS.
- Determine whether each of the following 8 vertices belongs to the optimal set:
  $$\text{Query Vertices: } [1, 2, 3, 4, 17, 117, 517, 997]$$
- Output an 8-bit binary string (where `1` means the vertex is in the MWIS, and `0` means it is absent).
- **Verified Answer**: **`10100111`**

*(Submitted and verified with 100% autograder score on Coursera).*

---

## 4. Personal Notes & Reconstruction Trace (from `notes.org`)

1. **Huffman Depth Tracking**:
   - Instead of explicitly generating and traversing code strings, augment each tree node with `(weight, min_depth, max_depth)`.
   - When merging subtrees $T_1$ and $T_2$:
     $$\text{weight} = w_1 + w_2$$
     $$\text{min\_depth} = 1 + \min(\text{min\_depth}_1, \text{min\_depth}_2)$$
     $$\text{max\_depth} = 1 + \max(\text{max\_depth}_1, \text{max\_depth}_2)$$
   - Leaves have $\text{min\_depth} = 0, \text{max\_depth} = 0$.
2. **MWIS Reconstruction Step**:
   - Filling table $A$ computes only the maximum weight value.
   - To reconstruct which vertices were chosen:
     ```
     i = n
     while i >= 1:
         if A[i-1] >= (if i >= 2: A[i-2] + w[i] else w[i]):
             i -= 1  // vertex i not in MWIS
         else:
             include vertex i in MWIS
             i -= 2  // skip adjacent vertex
     ```

---

## 5. Dual Re-Implementation Blueprint

### 5.1 Modern, Idiomatic Julia Re-Implementation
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

### 5.2 Rust (`std`-only) Re-Implementation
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

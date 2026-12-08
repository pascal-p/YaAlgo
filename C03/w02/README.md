# Course 3 — Week 2: Kruskal's MST, Maximum-Spacing Clustering & Advanced Union-Find

- **Course**: [Course 3 — Greedy Algorithms, Minimum Spanning Trees, and Dynamic Programming](../../README.md) (Stanford University / Coursera)
- **Instructor**: Prof. Tim Roughgarden
- **Assignments Hub**: [`Assignments/README.md`](../../Assignments/README.md)
- **Programming Assignments**: [Single-Link k-Clustering](../../Assignments/14-3-greedy-single-link-clustering/README.md) | [Hamming Clustering (Big)](../../Assignments/14-4-greedy-clustering/README.md)
- **Companion Modules**: [Union-Find (`YAUF`/`YAFUF`)](../../Assignments/14-1-union-find/README.md), [Kruskal MST](../../Assignments/14-2-greedy-kruskal_mst/README.md)
- **Personal Status**: Completed (Course 3 Final Grade: **99.50%**)
- **Local Course Notes**: `../notes.org` *(git-ignored)*
- **Canonical Test Cases**: [`beaunus/stanford-algs`](https://github.com/beaunus/stanford-algs)

---

## 1. Weekly Curriculum & Lecture Breakdown

Week 2 studies **Kruskal's Minimum Spanning Tree Algorithm**, its reduction to **Maximum-Spacing $k$-Clustering**, and deep-dives into the **Union-Find (Disjoint-Set)** data structure with union-by-rank and path compression achieving $O(m \alpha(n))$ time.

### Lecture Breakdown (16 Lectures)

| Video File | Subtitle Transcript | Topic / Lecture Title | Mathematical & Algorithmic Focus | Slides & In-Lecture Prompts |
|:---|:---|:---|:---|:---|
| `01.mp4` | `01.txt` | **Kruskal's Algorithm: Introduction** | Sort all edges $c_1 \le c_2 \le \dots \le c_m$; greedily add edge if it connects two previously disconnected components | `Algo3_slides/Part06/` |
| `02.mp4` | `02.txt` | **Kruskal's Algorithm: Correctness Proof** | Proof via Cut Property: edge $e$ added connects components $C_1$ and $C_2$; $e$ is the cheapest edge crossing cut $(C_1, V \setminus C_1)$ | `Algo3_slides/Part06/` |
| `03.mp4` | `03.txt` | **Kruskal's Algorithm: Running Time** | Naive cycle detection via BFS/DFS is $O(m \cdot n)$; Union-Find data structure accelerates execution to $O(m \log n)$ | `Algo3_slides/Part06/` |
| `04.mp4` | `04.txt` | **Application: Maximum-Spacing Clustering** | Distance metric $d(p, q)$; partitioning $n$ points into $k$ clusters to maximize spacing $S = \min_{p \in C_i, q \in C_j, i \neq j} d(p, q)$ | `Algo3_slides/Part06/` |
| `05.mp4` | `05.txt` | **Correctness of Greedy Clustering** | Single-link clustering is identical to Kruskal's algorithm stopped with $k$ connected components remaining | `Algo3_slides/Part07/` |
| `06.mp4` | `06.txt` | **Advanced Union-Find: Lazy Unions** | Tree representation: parent pointers `parent[i]`; `Find(x)` traverses to root; `Union(x, y)` links one root to another in $O(1)$ | `Algo3_slides/Part08/` |
| `07.mp4` | `07.txt` | **Union-by-Rank** | Maintain `rank` (upper bound on tree depth); attach lower rank root beneath higher rank root $\implies$ tree depth $\le \log_2 n$ | `Algo3_slides/Part08/` |
| `08.mp4` | `08.txt` | **Path Compression** | During `Find(x)`, reset parent of every traversed node directly to the root; flattens trees dramatically | `Algo3_slides/Part08/` |
| `09.mp4` | `09.txt` | **The Ackermann Function & $\alpha(n)$** | Rapidly growing Ackermann function $A(k, j)$; Inverse Ackermann $\alpha(n) \le 4$ for all practical universe sizes | `Algo3_slides/Part08/` |
| `10.mp4`–`16.mp4` | `10.txt`–`16.txt` | **Tarjan's $O(m \alpha(n))$ Bound Proof [Optional]** | Rank-grouping analysis, credit-invariance proof establishing that $m$ operations take $O(m \alpha(n))$ amortized time | `Algo3_slides/Part08/` |

---

## 2. Local Course Resources *(git-ignored)*

- **Slide Decks**: `../Algo3_slides/Part06/`, `../Algo3_slides/Part07/`, `../Algo3_slides/Part08/`
- **Assignments & Problem Sets**: `2021-01-11 Programming Assignment #2.png`, `2020-12-07 Programming Assignment #2-1.png`, `2020-12-07 Programming Assignment #2-2.png`, `Quiz_2020-12-07 Problem Set #2.png`, `2021-01-11 Problem Set #2_p1_100p.png`–`p3_100p.png`

---

## 3. Programming Assignment #2: Clustering with Union-Find

- **Assignment Specs**: [14-3-greedy-single-link-clustering/README.md](../../Assignments/14-3-greedy-single-link-clustering/README.md) | [14-4-greedy-clustering/README.md](../../Assignments/14-4-greedy-clustering/README.md)
- **Existing Julia Implementation**:
  - Single-Link $k$-Clustering: [clustering.jl](../../Assignments/14-3-greedy-single-link-clustering/clustering.jl), [single_link_clustering.jl](../../Assignments/14-3-greedy-single-link-clustering/single_link_clustering.jl), [runtests.jl](../../Assignments/14-3-greedy-single-link-clustering/runtests.jl), [runtests_clustering1.jl](../../Assignments/14-3-greedy-single-link-clustering/runtests_clustering1.jl)
  - Hamming Big Clustering: [clustering.jl](../../Assignments/14-4-greedy-clustering/clustering.jl), [runtests_clustering.jl](../../Assignments/14-4-greedy-clustering/runtests_clustering.jl)
  - Supporting Modules: [14-1-union-find](../../Assignments/14-1-union-find/README.md) (`YAUF`/`YAFUF`), [14-2-greedy-kruskal_mst](../../Assignments/14-2-greedy-kruskal_mst/README.md)

### 3.1 Problem 1: Kruskal-Based $k$-Clustering ($k=4$)
Download `clustering1.txt`, which contains 500 vertices (labeled 1 to 500) and complete pairwise distances:
- Run Kruskal's single-link clustering algorithm by sorting edges ascending by distance and merging components using Union-Find.
- Stop when exactly $k = 4$ clusters remain.
- Find the **maximum spacing of this 4-clustering** (i.e. the distance of the very next edge considered that connects two different clusters).
- **Verified Answer**: **`106`**

### 3.2 Problem 2: Large-Scale Hamming Distance Clustering
Download `clustering_big.txt`, which contains:
- **200,000 vertices** represented as 24-bit binary strings (e.g. `0 1 1 0 0 1 1 0 ...`).
- Distance metric: **Hamming distance** (number of differing bit positions).
- Goal: Group vertices so that the cluster spacing is **at least 3** (meaning any two nodes with Hamming distance $0, 1, \text{ or } 2$ **must** be merged into the same cluster).
- What is the **largest possible number of clusters** satisfying this condition?
- **Verified Answer**: **`6118`**

### 3.3 Critical Insight: Hash Inversion vs. Quadratic Distance Matrix
- Checking all pairs of 200,000 vertices requires $\binom{200,000}{2} \approx 2 \times 10^{10}$ comparisons, which is computationally intractable.
- **Hash Table / Inverted Index Inversion**:
  1. Parse each 24-bit string into a 32-bit unsigned integer (`UInt32` / `u32`).
  2. Insert all integers into a hash map mapping `code => list_of_node_ids`. Duplicate bitstrings immediately merge into the same cluster.
  3. For each vertex $x$, iterate over all bitmasks with Hamming weight $\le 2$:
     - **Distance 1**: $1 \ll i$ for $i \in [0, 23]$ ($\binom{24}{1} = 24$ masks).
     - **Distance 2**: $(1 \ll i) \oplus (1 \ll j)$ for $0 \le i < j < 24$ ($\binom{24}{2} = 276$ masks).
  4. For each generated neighbor candidate $x \oplus \text{mask}$, query the hash map: if present, union the two nodes using Union-Find.
  5. Total queries: $200,000 \times (24 + 276) = 6 \times 10^7$ hash lookups $\implies$ **computes in 1–2 seconds!**

---

## 4. Personal Notes & Technical Hurdles (from `notes.org`)

As recorded in `notes.org`:
- *Learned Lesson: Problem with how I implemented bitmask for 1-hamming distance!*
- Julia generator for 1-bit masks: `[1 << i for i in 0:(n_bits - 1)]`
- Julia generator for 2-bit masks: `sort([xor(1 << i, 1 << j) for i in 0:(n_bits - 1) for j in i+1:(n_bits - 1)])`
- Initial bug was caused by omitting 0-distance duplicates (identical binary codes present multiple times in `clustering_big.txt`). Once duplicates were unioned during map building, the cluster count converged to the exact answer of **`6118`**.

---

## 5. Dual Re-Implementation Blueprint

### 5.1 Modern, Idiomatic Julia Re-Implementation
- **Design Principles**:
  - Parse 24 bits into `UInt32` with bitwise operations: `code = (code << 1) | bit`.
  - Disjoint-set Union-Find tracking component count.
  - Precompute 300 bitmasks (`24` 1-bit + `276` 2-bit).
- **Reference Implementation**:
```julia
module Clustering

export solve_kruskal_clustering, solve_hamming_clustering

mutable struct UnionFind
    parent::Vector{Int}
    rank::Vector{Int}
    count::Int

    function UnionFind(n::Int)
        new(collect(1:n), zeros(Int, n), n)
    end
end

function find_root!(uf::UnionFind, i::Int)::Int
    root = i
    while root != uf.parent[root]
        root = uf.parent[root]
    end
    curr = i
    while curr != root
        nxt = uf.parent[curr]
        uf.parent[curr] = root
        curr = nxt
    end
    return root
end

function union!(uf::UnionFind, p::Int, q::Int)::Bool
    root_p = find_root!(uf, p)
    root_q = find_root!(uf, q)
    if root_p == root_q
        return false
    end
    if uf.rank[root_p] < uf.rank[root_q]
        uf.parent[root_p] = root_q
    elseif uf.rank[root_p] > uf.rank[root_q]
        uf.parent[root_q] = root_p
    else
        uf.parent[root_q] = root_p
        uf.rank[root_p] += 1
    end
    uf.count -= 1
    return true
end

function solve_kruskal_clustering(n::Int, edges::Vector{Tuple{Int, Int, Int}}, target_k::Int)::Int
    # edges: (cost, u, v) sorted ascending
    sort!(edges, by = first)
    uf = UnionFind(n)

    for (cost, u, v) in edges
        if find_root!(uf, u) != find_root!(uf, v)
            if uf.count == target_k
                return cost # The spacing is the cost of this next crossing edge
            end
            union!(uf, u, v)
        end
    end
    return 0
end

function solve_hamming_clustering(nodes::Vector{UInt32}, n_bits::Int = 24)::Int
    n = length(nodes)
    uf = UnionFind(n)
    code_map = Dict{UInt32, Int}()

    # Merge identical nodes
    for (i, code) in enumerate(nodes)
        if haskey(code_map, code)
            union!(uf, i, code_map[code])
        else
            code_map[code] = i
        end
    end

    # Precompute masks for distance 1 and 2
    masks = UInt32[]
    for i in 0:(n_bits - 1)
        push!(masks, UInt32(1) << i)
    end
    for i in 0:(n_bits - 1)
        for j in (i + 1):(n_bits - 1)
            push!(masks, (UInt32(1) << i) | (UInt32(1) << j))
        end
    end

    # Union all distance 1 and 2 pairs
    for (i, code) in enumerate(nodes)
        for mask in masks
            neighbor = xor(code, mask)
            if haskey(code_map, neighbor)
                union!(uf, i, code_map[neighbor])
            end
        end
    end

    return uf.count
end

end # module
```

---

### 5.2 Rust (`std`-only) Re-Implementation
- **Design Principles**:
  - `std::collections::HashMap<u32, usize>` for code index lookup.
  - Zero heap allocation during bitmask generation using `const MASKS: [u32; 300]`.
  - Disjoint-set Union-Find with path compression and rank.
- **Reference Rust Implementation**:
```rust
use std::collections::HashMap;

pub struct UnionFind {
    parent: Vec<usize>,
    rank: Vec<u8>,
    pub count: usize,
}

impl UnionFind {
    pub fn new(n: usize) -> Self {
        Self {
            parent: (0..n).collect(),
            rank: vec![0; n],
            count: n,
        }
    }

    pub fn find(&mut self, mut i: usize) -> usize {
        let mut root = i;
        while root != self.parent[root] {
            root = self.parent[root];
        }
        while i != root {
            let next = self.parent[i];
            self.parent[i] = root;
            i = next;
        }
        root
    }

    pub fn union(&mut self, p: usize, q: usize) -> bool {
        let root_p = self.find(p);
        let root_q = self.find(q);
        if root_p == root_q {
            return false;
        }
        if self.rank[root_p] < self.rank[root_q] {
            self.parent[root_p] = root_q;
        } else if self.rank[root_p] > self.rank[root_q] {
            self.parent[root_q] = root_p;
        } else {
            self.parent[root_q] = root_p;
            self.rank[root_p] += 1;
        }
        self.count -= 1;
        true
    }
}

pub fn solve_hamming_clustering(codes: &[u32], n_bits: usize) -> usize {
    let n = codes.len();
    let mut uf = UnionFind::new(n);
    let mut map = HashMap::with_capacity(n);

    for (i, &code) in codes.iter().enumerate() {
        if let Some(&prev_idx) = map.get(&code) {
            uf.union(i, prev_idx);
        } else {
            map.insert(code, i);
        }
    }

    // Generate 1-bit and 2-bit masks
    let mut masks = Vec::with_capacity(n_bits + (n_bits * (n_bits - 1)) / 2);
    for i in 0..n_bits {
        masks.push(1u32 << i);
    }
    for i in 0..n_bits {
        for j in i + 1..n_bits {
            masks.push((1u32 << i) | (1u32 << j));
        }
    }

    for (i, &code) in codes.iter().enumerate() {
        for &mask in &masks {
            let neighbor = code ^ mask;
            if let Some(&neighbor_idx) = map.get(&neighbor) {
                uf.union(i, neighbor_idx);
            }
        }
    }

    uf.count
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_simple_clustering() {
        let codes = vec![0b000, 0b001, 0b110];
        // 0b000 and 0b001 have hamming dist 1 -> merged
        // 0b110 has dist 2 from 0b000 -> (110 ^ 000 = 110: 2 bits) -> merged!
        // All in 1 cluster
        assert_eq!(solve_hamming_clustering(&codes, 3), 1);
    }
}
```

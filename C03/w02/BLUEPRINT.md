# Course 3 — Week 2: Kruskal's MST, Maximum-Spacing Clustering & Advanced Union-Find — Dual Re-Implementation Blueprint

**[Weekly Guide](README.md)** | **[Course Index](../../README.md)** | **[Assignments Hub](../../Assignments/README.md)**

> *Note: These are reference design sketches (Modern Julia & Rust `std`-only) separated from the weekly course guide. Full wired-up implementations and test suites live under [`Assignments/`](../../Assignments/README.md).*

---

## Dual Re-Implementation Blueprint

### 1. Modern, Idiomatic Julia Re-Implementation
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

### 2. Rust (`std`-only) Re-Implementation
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

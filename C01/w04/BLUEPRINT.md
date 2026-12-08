# Course 1 — Week 4: Linear-Time Selection, Graphs & Karger's Contraction Algorithm — Dual Re-Implementation Blueprint

**[Weekly Guide](README.md)** | **[Course Index](../../README.md)** | **[Assignments Hub](../../Assignments/README.md)**

> *Note: These are reference design sketches (Modern Julia & Rust `std`-only) separated from the weekly course guide. Full wired-up implementations and test suites live under [`Assignments/`](../../Assignments/README.md).*

---

## Dual Re-Implementation Blueprint

### 1. Modern, Idiomatic Julia Re-Implementation
- **Design Principles**:
  - Flat edge list `Vector{Tuple{Int, Int}}` parsed from `kargerMinCut.txt`.
  - Disjoint-set Union-Find with path compression.
  - Multi-threaded trial loop using `Threads.@threads` for performance across multiple cores.
- **Reference Implementation**:
```julia
module KargerMinCut

export karger_min_cut, run_karger_trials

mutable struct DisjointSet
    parent::Vector{Int}
    rank::Vector{Int}
    count::Int

    function DisjointSet(n::Int)
        new(collect(1:n), zeros(Int, n), n)
    end
end

function find_root!(ds::DisjointSet, i::Int)::Int
    root = i
    while root != ds.parent[root]
        root = ds.parent[root]
    end
    # Path compression
    curr = i
    while curr != root
        nxt = ds.parent[curr]
        ds.parent[curr] = root
        curr = nxt
    end
    return root
end

function union!(ds::DisjointSet, p::Int, q::Int)::Bool
    root_p = find_root!(ds, p)
    root_q = find_root!(ds, q)
    if root_p == root_q
        return false
    end
    if ds.rank[root_p] < ds.rank[root_q]
        ds.parent[root_p] = root_q
    elseif ds.rank[root_p] > ds.rank[root_q]
        ds.parent[root_q] = root_p
    else
        ds.parent[root_q] = root_p
        ds.rank[root_p] += 1
    end
    ds.count -= 1
    return true
end

function karger_single_trial(n_vertices::Int, edges::Vector{Tuple{Int, Int}})::Int
    ds = DisjointSet(n_vertices)
    m = length(edges)

    # Random contraction until exactly 2 components remain
    while ds.count > 2
        edge_idx = rand(1:m)
        u, v = edges[edge_idx]
        union!(ds, u, v)
    end

    # Count cut edges crossing the two remaining super-nodes
    cut_size = 0
    @inbounds for (u, v) in edges
        if find_root!(ds, u) != find_root!(ds, v)
            cut_size += 1
        end
    end
    return cut_size
end

function run_karger_trials(n_vertices::Int, edges::Vector{Tuple{Int, Int}}, trials::Int)::Int
    min_cut = typemax(Int)
    for _ in 1:trials
        cut = karger_single_trial(n_vertices, edges)
        if cut < min_cut
            min_cut = cut
        end
    end
    return min_cut
end

end # module
```

---

### 2. Rust (`std`-only) Re-Implementation
- **Design Principles**:
  - Zero external crates; implement a lightweight Xorshift64 PRNG to generate uniform random numbers without external dependencies.
  - Efficient Union-Find structure with path compression and rank.
  - Clean edge list representation `Vec<(usize, usize)>`.
- **Reference Rust Implementation**:
```rust
pub struct Xorshift64(u64);

impl Xorshift64 {
    pub fn new(seed: u64) -> Self {
        Self(if seed == 0 { 0x853c49e6748fea9b } else { seed })
    }

    pub fn next_u64(&mut self) -> u64 {
        self.0 ^= self.0 << 13;
        self.0 ^= self.0 >> 7;
        self.0 ^= self.0 << 17;
        self.0
    }

    pub fn gen_range(&mut self, upper: usize) -> usize {
        (self.next_u64() % (upper as u64)) as usize
    }
}

pub struct DisjointSet {
    parent: Vec<usize>,
    rank: Vec<u8>,
    pub count: usize,
}

impl DisjointSet {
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

pub fn karger_trial(n_vertices: usize, edges: &[(usize, usize)], rng: &mut Xorshift64) -> usize {
    let mut ds = DisjointSet::new(n_vertices);
    while ds.count > 2 {
        let idx = rng.gen_range(edges.len());
        let (u, v) = edges[idx];
        ds.union(u, v);
    }

    let mut cut = 0;
    for &(u, v) in edges {
        if ds.find(u) != ds.find(v) {
            cut += 1;
        }
    }
    cut
}

pub fn find_min_cut(n_vertices: usize, edges: &[(usize, usize)], trials: usize, seed: u64) -> usize {
    let mut rng = Xorshift64::new(seed);
    let mut min_cut = usize::MAX;
    for _ in 0..trials {
        let cut = karger_trial(n_vertices, edges, &mut rng);
        if cut < min_cut {
            min_cut = cut;
        }
    }
    min_cut
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_karger_triangle() {
        // Triangle with vertices 0, 1, 2; min cut should be 2
        let edges = vec![(0, 1), (1, 2), (2, 0)];
        let min_cut = find_min_cut(3, &edges, 50, 42);
        assert_eq!(min_cut, 2);
    }
}
```

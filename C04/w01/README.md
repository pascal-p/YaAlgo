# Course 4 — Week 1: All-Pairs Shortest Paths (Bellman-Ford, Floyd-Warshall, Johnson)

- **Course**: [Course 4 — Shortest Paths Revisited, NP-Complete Problems and What To Do About Them](../../README.md) (Stanford University / Coursera)
- **Instructor**: Prof. Tim Roughgarden
- **Assignments Hub**: [`Assignments/README.md`](../../Assignments/README.md)
- **Programming Assignments**: [Floyd-Warshall APSP](../../Assignments/18-2-dp-apsp-floyd-warshall/README.md) | [Johnson APSP](../../Assignments/18-3-dp-apsp-johnson/README.md)
- **Companion Modules**: [Edge-Weighted Digraph (`YA_EWD`)](../../Assignments/18-0-ewd/README.md), [Bellman-Ford (`YA_BFSP`)](../../Assignments/18-1-dp-bellman-ford/README.md)
- **Personal Status**: Completed (Course 4 Final Grade: **98.00%**)
- **Local Course Notes**: `../notes.org` *(git-ignored)*
- **Canonical Test Cases**: [`beaunus/stanford-algs`](https://github.com/beaunus/stanford-algs)

---

## 1. Weekly Curriculum & Lecture Breakdown

Week 1 revisits shortest paths in directed graphs with **negative edge lengths**, covering the single-source **Bellman-Ford algorithm** (and negative cycle detection), the all-pairs **Floyd-Warshall algorithm**, and Donald Johnson's canonical **reweighting technique (Johnson's Algorithm)**.

### Lecture Breakdown (14 Lectures)

| Video File | Subtitle Transcript | Topic / Lecture Title | Mathematical & Algorithmic Focus | Slides & In-Lecture Prompts |
|:---|:---|:---|:---|:---|
| `01.mp4` | `01.txt` | **Shortest Paths Revisited** | Negative edge weights motivation: financial arbitrage, currency exchange, network latency offsets; negative cycles definition | `Algo4_slides/Part 14/` |
| `02.mp4` | `02.txt` | **Bellman-Ford: Subproblems** | Optimal substructure with budget of at most $i$ edges: $L[i, v] = \min(L[i-1, v], \min_{(w, v) \in E} \{L[i-1, w] + c_{wv}\})$ | `Algo4_slides/Part 14/` |
| `03.mp4` | `03.txt` | **Bellman-Ford: Algorithm & Analysis** | $n$ iterations over all $m$ directed edges in $O(n \cdot m)$ time; early stopping if row $i$ equals row $i-1$ | `Algo4_slides/Part 14/` |
| `04.mp4` | `04.txt` | **Negative Cycle Detection** | Running iteration $n$: if any distance value strictly decreases ($L[n, v] < L[n-1, v]$), graph contains a negative cost cycle | `Algo4_slides/Part 14/` |
| `05.mp4` | `05.txt` | **Yen's Improvement [Optional]** | Partitioning edges into forward and backward DAG components to halve iteration count | `Algo4_slides/Part 14/` |
| `06.mp4` | `06.txt` | **All-Pairs Shortest Paths (APSP)** | Problem definition: compute shortest paths between all pairs of vertices $(u, v)$; comparing $n$ Dijkstra runs vs. DP | `Algo4_slides/Part 15/` |
| `07.mp4` | `07.txt` | **Floyd-Warshall: Subproblems** | Allowing only intermediate vertices in subset $\{1, \dots, k\}$: $A[i, j, k] = \min(A[i, j, k-1], A[i, k, k-1] + A[k, j, k-1])$ | `Algo4_slides/Part 15/` |
| `08.mp4` | `08.txt` | **Floyd-Warshall: Algorithm & Analysis** | Triple nested loop: $k$ outer, then $i$, then $j$ in $O(n^3)$ time and $O(n^2)$ space (dropping the $k$ index) | `Algo4_slides/Part 15/` |
| `09.mp4` | `09.txt` | **Floyd-Warshall: Negative Cycles** | If any diagonal entry $A[i, i] < 0$ at the end of the algorithm, a negative cost cycle exists reachable from or through vertex $i$ | `Algo4_slides/Part 15/` |
| `10.mp4` | `10.txt` | **Reweighting Technique: Intro** | Attempting to shift edge costs to make all weights non-negative; why adding constant $M$ fails (path length distortion) | `Algo4_slides/Part 15/` |
| `11.mp4` | `11.txt` | **Johnson's Reweighting Lemma** | Vertex potential function $p: V \to \mathbb{R}$; reweighted edge length $c'_{uv} = c_{uv} + p_u - p_v$; telescoping property preserves shortest paths | `Algo4_slides/Part 15/` |
| `12.mp4` | `12.txt` | **Computing Vertex Potentials** | Add artificial source vertex $s$ with 0-weight directed edges to all $v \in V$; run Bellman-Ford from $s$ to obtain $p_v = dist(s, v)$ | `Algo4_slides/Part 15/` |
| `13.mp4` | `13.txt` | **Johnson's Algorithm: Complete** | 1 Bellman-Ford pass ($O(mn)$) + $n$ Dijkstra passes on non-negative weights ($O(n \cdot m \log n)$) $\implies O(n \cdot m \log n)$ overall | `Algo4_slides/Part 15/` |
| `14.mp4` | `14.txt` | **APSP Complexity Comparison** | Dense graphs ($m = \Theta(n^2)$): Floyd-Warshall $\Theta(n^3)$ is optimal; Sparse graphs ($m = O(n)$): Johnson's $O(n^2 \log n)$ dominates | `Algo4_slides/Part 15/` |

---

## 2. Local Course Resources *(git-ignored)*

- **Slide Decks**: `../Algo4_slides/Part 14/`, `../Algo4_slides/Part 15/`
- **Assignments & Problem Sets**: `2021-01-05 Programming Assignment w01.png`, `2020-12-22 Programming Assignment #1.png`, `2020-12-22 Problem Set #1 Quiz 1.1.png`, `2020-12-22 Problem Set #1 Quiz 1.2.png`, `2021-01-05 Problem Set w01_p1_100p.png`, `2021-01-05 Problem Set w01_p2_100p.png.png`

---

## 3. Programming Assignment #1: All-Pairs Shortest Paths

- **Assignment Specs**: [18-2-dp-apsp-floyd-warshall/README.md](../../Assignments/18-2-dp-apsp-floyd-warshall/README.md) | [18-3-dp-apsp-johnson/README.md](../../Assignments/18-3-dp-apsp-johnson/README.md)
- **Existing Julia Implementation**:
  - Floyd-Warshall (`YA_FWAPSP`): [src/floyd_warshall_apsp.jl](../../Assignments/18-2-dp-apsp-floyd-warshall/src/floyd_warshall_apsp.jl), [runtests_fw_apsp.jl](../../Assignments/18-2-dp-apsp-floyd-warshall/runtests_fw_apsp.jl), [runtests_fw_apsp_challenges.jl](../../Assignments/18-2-dp-apsp-floyd-warshall/runtests_fw_apsp_challenges.jl)
  - Johnson (`YA_JAPSP`): [src/johnson_apsp.jl](../../Assignments/18-3-dp-apsp-johnson/src/johnson_apsp.jl), [runtests.jl](../../Assignments/18-3-dp-apsp-johnson/runtests.jl), [runtests_japsp_challenges.jl](../../Assignments/18-3-dp-apsp-johnson/runtests_japsp_challenges.jl)
  - Supporting Modules: [18-0-ewd](../../Assignments/18-0-ewd/README.md) (`YA_EWD`), [18-1-dp-bellman-ford](../../Assignments/18-1-dp-bellman-ford/README.md) (`YA_BFSP`)

### 3.1 Problem Specification
Download three directed graphs with negative edge weights:
- `g1.txt` (1,000 vertices, 47,978 edges)
- `g2.txt` (1,000 vertices, 47,978 edges)
- `g3.txt` (1,000 vertices, 47,978 edges)

For each graph:
1. Determine whether the graph contains a **negative-cost cycle**.
2. If it has a negative cycle, report `NULL`.
3. If it contains NO negative cycles, compute the shortest path between every pair of vertices $(u, v)$ and report the **minimum shortest path distance** across all pairs:
   $$\min_{u, v \in V} dist(u, v)$$

### 3.2 Algorithmic Pipeline (Johnson's Algorithm)
1. **Augment Graph**: Add dummy vertex $0$ with directed edge $(0 \to v, \text{cost} = 0)$ to all $v \in \{1, \dots, n\}$.
2. **Phase 1 (Bellman-Ford)**:
   - Run Bellman-Ford from source $0$.
   - Check iteration $n+1$: if any distance updates, **abort: negative cost cycle exists**.
   - Otherwise, set vertex potential $p(v) = dist(0, v)$.
3. **Phase 2 (Edge Reweighting)**:
   - For every directed edge $(u \to v)$ with original weight $c_{uv}$, calculate non-negative weight:
     $$c'_{uv} = c_{uv} + p(u) - p(v) \ge 0$$
4. **Phase 3 ($N$ Dijkstra Runs)**:
   - For each vertex $s \in \{1, \dots, n\}$, run Dijkstra's algorithm using the non-negative edge weights $c'$.
   - Convert reweighted shortest path distance $d'(s, v)$ back to true original distance:
     $$d(s, v) = d'(s, v) - p(s) + p(v)$$
5. Track the global minimum across all $(s, v)$ pairs.

### 3.3 Target Solution / Verified Results

| Graph | Negative Cycle Detected? | Global Minimum Shortest Path Distance | Verified Answer |
|:---|:---:|:---:|:---:|
| `g1.txt` | **YES** | Cycle present (arbitrarily negative) | `NULL` |
| `g2.txt` | **YES** | Cycle present (arbitrarily negative) | `NULL` |
| `g3.txt` | **NO** | Shortest path between any pair $(u, v)$ is **$-19$** | **`-19`** |

*(Verified and submitted with 100% autograder score on Coursera).*

---

## 4. Personal Notes & Implementation Insights (from `notes.org`)

1. **Space Efficiency in Bellman-Ford**:
   - The DP table $L[i, v]$ requires only 2 rows: `current_dist` and `prev_dist`. Early stopping if `current_dist == prev_dist` after any iteration saves unnecessary loops.
2. **Floyd-Warshall In-Place 2D Update**:
   - Notice that the recurrence $A[i, j] = \min(A[i, j], A[i, k] + A[k, j])$ can be executed directly in a 2D matrix without allocating a 3D array, because updates involving column $k$ or row $k$ are invariant during phase $k$.
   - While Floyd-Warshall is simple ($O(n^3) = 10^9$ operations for $n=1000$), Johnson's algorithm runs much faster on sparse graphs ($1000 \times 47978 \log 1000 \approx 4.8 \times 10^8$ operations with early Dijkstra termination).

---

## 5. Dual Re-Implementation Blueprint

### 5.1 Modern, Idiomatic Julia Re-Implementation
- **Design Principles**:
  - Johnson's algorithm: Bellman-Ford phase to detect negative cycles and compute potentials, followed by $N$ Dijkstra runs.
  - Return `nothing` if negative cycle is detected, or the minimum distance.
- **Reference Implementation**:
```julia
module JohnsonAPSP

export solve_apsp

struct Edge
    u::Int
    v::Int
    cost::Int
end

function bellman_ford_potentials(n::Int, edges::Vector{Edge})::Union{Vector{Int}, Nothing}
    dist = zeros(Int, n + 1) # potentials p(v), initialized to 0 for dummy source 0
    updated = false

    for iter in 1:n
        updated = false
        for e in edges
            if dist[e.u] + e.cost < dist[e.v]
                dist[e.v] = dist[e.u] + e.cost
                updated = true
            end
        end
        if !updated
            break
        end
    end

    # Negative cycle check on (n+1)-th iteration
    if updated
        for e in edges
            if dist[e.u] + e.cost < dist[e.v]
                return nothing # Negative cycle detected
            end
        end
    end

    return dist
end

function dijkstra_reweighted(n::Int, adj::Vector{Vector{Tuple{Int, Int}}}, s::Int)::Vector{Int}
    dist = fill(typemax(Int) ÷ 2, n)
    dist[s] = 0
    pq = [(0, s)]

    while !isempty(pq)
        sort!(pq, by = first)
        d, u = popfirst!(pq)
        d > dist[u] && continue

        for (v, weight) in adj[u]
            if dist[u] + weight < dist[v]
                dist[v] = dist[u] + weight
                push!(pq, (dist[v], v))
            end
        end
    end
    return dist
end

function solve_apsp(n::Int, edges::Vector{Edge})::Union{Int, Nothing}
    # Step 1: Compute potentials via Bellman-Ford
    potentials = bellman_ford_potentials(n, edges)
    if potentials === nothing
        return nothing # Negative cycle exists
    end

    # Step 2: Build reweighted adjacency lists
    adj = [Tuple{Int, Int}[] for _ in 1:n]
    for e in edges
        c_prime = e.cost + potentials[e.u] - potentials[e.v]
        push!(adj[e.u], (e.v, c_prime))
    end

    # Step 3: Run Dijkstra from each vertex
    global_min = typemax(Int)
    for s in 1:n
        d_prime = dijkstra_reweighted(n, adj, s)
        for v in 1:n
            if s != v && d_prime[v] < typemax(Int) ÷ 4
                true_dist = d_prime[v] - potentials[s] + potentials[v]
                if true_dist < global_min
                    global_min = true_dist
                end
            end
        end
    end

    return global_min
end

end # module
```

---

### 5.2 Rust (`std`-only) Re-Implementation
- **Design Principles**:
  - `Option<i64>` return: `None` for negative cycle, `Some(min_dist)` otherwise.
  - Reusable buffers for Dijkstra priority queue and distances.
- **Reference Rust Implementation**:
```rust
use std::cmp::Reverse;
use std::collections::BinaryHeap;

#[derive(Debug, Clone, Copy)]
pub struct DirectedEdge {
    pub u: usize,
    pub v: usize,
    pub cost: i64,
}

pub fn johnson_apsp(n: usize, edges: &[DirectedEdge]) -> Option<i64> {
    // Step 1: Bellman-Ford for potentials
    let mut p = vec![0i64; n + 1];
    let mut updated = false;

    for _ in 0..=n {
        updated = false;
        for e in edges {
            if p[e.u] + e.cost < p[e.v] {
                p[e.v] = p[e.u] + e.cost;
                updated = true;
            }
        }
        if !updated {
            break;
        }
    }

    if updated {
        // Extra check for negative cycle
        for e in edges {
            if p[e.u] + e.cost < p[e.v] {
                return None; // Negative cycle detected
            }
        }
    }

    // Step 2: Reweight edges and build adjacency lists
    let mut adj = vec![Vec::new(); n + 1];
    for e in edges {
        let c_prime = e.cost + p[e.u] - p[e.v];
        assert!(c_prime >= 0, "Reweighted edge cannot be negative");
        adj[e.u].push((e.v, c_prime as u64));
    }

    // Step 3: Run Dijkstra from each vertex
    let mut global_min = i64::MAX;
    const INF: u64 = u64::MAX / 2;
    let mut dist = vec![INF; n + 1];
    let mut heap = BinaryHeap::new();

    for s in 1..=n {
        dist.fill(INF);
        dist[s] = 0;
        heap.push(Reverse((0u64, s)));

        while let Some(Reverse((d, u))) = heap.pop() {
            if d > dist[u] {
                continue;
            }
            for &(v, weight) in &adj[u] {
                if dist[u] + weight < dist[v] {
                    dist[v] = dist[u] + weight;
                    heap.push(Reverse((dist[v], v)));
                }
            }
        }

        for v in 1..=n {
            if s != v && dist[v] < INF {
                let true_dist = (dist[v] as i64) - p[s] + p[v];
                if true_dist < global_min {
                    global_min = true_dist;
                }
            }
        }
    }

    Some(global_min)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_small_johnson() {
        let edges = vec![
            DirectedEdge { u: 1, v: 2, cost: -2 },
            DirectedEdge { u: 2, v: 3, cost: -1 },
            DirectedEdge { u: 1, v: 3, cost: 4 },
        ];
        let min_path = johnson_apsp(3, &edges);
        assert_eq!(min_path, Some(-3)); // 1 -> 2 -> 3 has cost -3
    }
}
```

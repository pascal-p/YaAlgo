# Course 4 — Week 1: All-Pairs Shortest Paths (Bellman-Ford, Floyd-Warshall, Johnson) — Dual Re-Implementation Blueprint

**[Weekly Guide](README.md)** | **[Course Index](../../README.md)** | **[Assignments Hub](../../Assignments/README.md)**

> *Note: These are reference design sketches (Modern Julia & Rust `std`-only) separated from the weekly course guide. Full wired-up implementations and test suites live under [`Assignments/`](../../Assignments/README.md).*

---

## Dual Re-Implementation Blueprint

### 1. Modern, Idiomatic Julia Re-Implementation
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

### 2. Rust (`std`-only) Re-Implementation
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

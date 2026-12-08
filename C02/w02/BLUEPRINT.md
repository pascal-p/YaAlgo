# Course 2 — Week 2: Dijkstra's Shortest-Path Algorithm & Heap Optimizations — Dual Re-Implementation Blueprint

**[Weekly Guide](README.md)** | **[Course Index](../../README.md)** | **[Assignments Hub](../../Assignments/README.md)**

> *Note: These are reference design sketches (Modern Julia & Rust `std`-only) separated from the weekly course guide. Full wired-up implementations and test suites live under [`Assignments/`](../../Assignments/README.md).*

---

## Dual Re-Implementation Blueprint

### 1. Modern, Idiomatic Julia Re-Implementation
- **Design Principles**:
  - Store adjacency lists as `Vector{Vector{Tuple{Int, Int}}}` (pair of `(neighbor, weight)`).
  - Use a min-heap or priority queue with lazy deletion.
  - Return distances vector directly.
- **Reference Implementation**:
```julia
module DijkstraShortestPath

export dijkstra

function dijkstra(n::Int, adj::Vector{Vector{Tuple{Int, Int}}}, source::Int)::Vector{Int}
    dist = fill(1_000_000, n)
    dist[source] = 0

    # Heap contains pairs: (distance, vertex)
    # Julia Base heap operations on Vector with custom order
    pq = [(0, source)]

    while !isempty(pq)
        # Pop min element
        sort!(pq, by = first) # or use Base.Collections / DataStructures.PriorityQueue
        d, u = popfirst!(pq)

        if d > dist[u]
            continue
        end

        for (v, weight) in adj[u]
            if dist[u] + weight < dist[v]
                dist[v] = dist[u] + weight
                push!(pq, (dist[v], v))
            end
        end
    end

    return dist
end

end # module
```

---

### 2. Rust (`std`-only) Re-Implementation
- **Design Principles**:
  - `std::collections::BinaryHeap` with `std::cmp::Reverse` for min-heap behavior.
  - Lazy deletion pattern for optimal performance without external heap crates.
  - Adjacency list: `Vec<Vec<(usize, u32)>>`.
- **Reference Rust Implementation**:
```rust
use std::cmp::Reverse;
use std::collections::BinaryHeap;

pub fn dijkstra(n: usize, adj: &[Vec<(usize, u32)>], source: usize) -> Vec<u32> {
    const INF: u32 = 1_000_000;
    let mut dist = vec![INF; n + 1];
    let mut heap = BinaryHeap::new();

    dist[source] = 0;
    heap.push(Reverse((0u32, source)));

    while let Some(Reverse((d, u))) = heap.pop() {
        if d > dist[u] {
            continue;
        }

        for &(v, weight) in &adj[u] {
            let next_dist = d + weight;
            if next_dist < dist[v] {
                dist[v] = next_dist;
                heap.push(Reverse((next_dist, v)));
            }
        }
    }

    dist
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_dijkstra_triangle() {
        let mut adj = vec![Vec::new(); 4];
        adj[1].push((2, 1));
        adj[2].push((3, 2));
        adj[1].push((3, 4));

        let dist = dijkstra(3, &adj, 1);
        assert_eq!(dist[1], 0);
        assert_eq!(dist[2], 1);
        assert_eq!(dist[3], 3);
    }
}
```

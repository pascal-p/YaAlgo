# Course 2 — Week 2: Dijkstra's Shortest-Path Algorithm & Heap Optimizations

- **Course**: [Course 2 — Graph Search, Shortest Paths, and Data Structures](../../README.md) (Stanford University / Coursera)
- **Instructor**: Prof. Tim Roughgarden
- **Assignments Hub**: [`Assignments/README.md`](../../Assignments/README.md)
- **Programming Assignment**: [Dijkstra's Shortest Paths](../../Assignments/07-dijkstra-sp/README.md)
- **Personal Status**: Completed (Course 2 Final Grade: **98.00%**)
- **Local Course Notes**: `../notes.org` *(git-ignored)*
- **Canonical Test Cases**: [`beaunus/stanford-algs`](https://github.com/beaunus/stanford-algs)

---

## 1. Weekly Curriculum & Lecture Breakdown

Week 2 covers **Dijkstra's Single-Source Shortest-Path Algorithm** for directed graphs with non-negative edge lengths, its proof of correctness, and heap-based asymptotic optimization.

### Lecture Breakdown (4 Lectures)

| Video File | Subtitle Transcript | Topic / Lecture Title | Mathematical & Algorithmic Focus | Slides & In-Lecture Prompts |
|:---|:---|:---|:---|:---|
| `01.mp4` | `01.txt` | **Dijkstra's Algorithm: Introduction** | Single-source shortest path problem; non-negative edge lengths assumption; path length metric | `Algo2_slides/Part11/` |
| `02.mp4` | `02.txt` | **Dijkstra's Algorithm: Example** | Step-by-step trace; frontier set $X$; greedy score $A[u] + l_{uv}$; adding vertex that minimizes greedy criterion | `Algo2_slides/Part11/` |
| `03.mp4` | `03.txt` | **Correctness of Dijkstra's Algorithm** | Inductive proof: for every $v \in X$, $A[v]$ is the true shortest-path distance from source $s$; why negative edges break the greedy property | `Algo2_slides/Part11/` |
| `04.mp4` | `04.txt` | **Implementation & Running Time** | Naive linear search takes $O(n \cdot m)$; Min-heap implementation maintains key for each unvisited vertex; running time drops to $O(m \log n)$ | `Algo2_slides/Part11/` |

---

## 2. Local Course Resources *(git-ignored)*

- **Slide Decks**: `../Algo2_slides/Part11/`
- **Assignments & Problem Sets**: `Programming Assignment #2.png`, `2021-01-11 Programming Assignment #2.png`, `Quiz_2020-11-26 Problem Set #2_60p.png`, `2021-01-11 Problem Set #2_p1_95p.png`–`p3_95p.png`, `2021-01-12 Problem Set #2_p1_100p.png`–`p3_100p.png`

---

## 3. Programming Assignment #2: Dijkstra's Algorithm

- **Assignment Spec**: [07-dijkstra-sp/README.md](../../Assignments/07-dijkstra-sp/README.md)
- **Existing Julia Implementation**:
  - Graded PA (`YA_DSP`): [dijkstra_sp.jl](../../Assignments/07-dijkstra-sp/dijkstra_sp.jl), [src/YA_DSP.jl](../../Assignments/07-dijkstra-sp/src/YA_DSP.jl), [src/dijkstra_shortest_path.jl](../../Assignments/07-dijkstra-sp/src/dijkstra_shortest_path.jl)
  - Tests: [runtests.jl](../../Assignments/07-dijkstra-sp/runtests.jl)

### 3.1 Problem Specification
Download `dijkstraData.txt`, which contains the adjacency list representation of an undirected graph with 200 vertices labeled 1 to 200.
Each line begins with a vertex ID, followed by entries of the form `<neighbor_vertex>,<edge_length>`.
Run Dijkstra's algorithm using **vertex 1** as the source. Compute the shortest-path distances to the following 10 target vertices:

$$\text{Targets: } [7, 37, 59, 82, 99, 115, 133, 165, 188, 197]$$

If any target is unreachable, report distance `1000000`. Output the 10 distances in order, separated by commas without spaces.

### 3.2 The Dijkstra Greedy Invariant
1. Maintain explored vertex set $X$ (initially $X = \{s\}$, with $A[s] = 0$, and $A[v] = \infty$ for all $v \neq s$).
2. In each iteration, choose directed edge $(u, v)$ with $u \in X$ and $v \notin X$ that minimizes:
   $$A[u] + l_{uv}$$
3. Add $v$ to $X$ and set $A[v] = A[u] + l_{uv}$.
4. Repeat until $X = V$ (or all remaining reachable vertices have been processed).

### 3.3 Target Solution / Verified Result
$$\text{Shortest Distances} = \mathbf{2599, 2610, 2947, 2052, 2367, 2399, 2029, 2442, 2505, 3068}$$

*(Submitted and verified with 100% autograder score on Coursera).*

---

## 4. Engineering Notes & Asymptotic Analysis (from `notes.org`)

1. **Why Negative Edge Weights Break Dijkstra**:
   - Dijkstra's greedy correctness relies on the assumption that path distances can only monotonically increase as additional edges are traversed.
   - If edge weights can be negative, an unexplored path through another frontier node might have a large initial cost that later decreases significantly via negative edges, invalidating the greedy invariant. (Requires Bellman-Ford or Johnson's algorithm, covered in Course 4).
2. **Lazy Deletion vs. Indexed Priority Queue**:
   - In standard library heap implementations (like Rust's `std::collections::BinaryHeap` or Julia's standard heap), updating keys in-place (`decrease-key`) is not directly supported.
   - **Lazy Deletion Pattern**: Simply push a new pair `(new_dist, v)` into the min-heap whenever a shorter path is found. When popping `(dist, u)`, if `dist > dist[u]`, the entry is stale and simply skipped.
   - This achieves $O(m \log m) = O(m \log n)$ time with zero external dependencies and trivial memory overhead.

---

## 5. Dual Re-Implementation Blueprint

### 5.1 Modern, Idiomatic Julia Re-Implementation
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

### 5.2 Rust (`std`-only) Re-Implementation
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

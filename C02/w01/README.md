# Course 2 — Week 1: Graph Search, Connectivity & Strongly Connected Components (Kosaraju-Sharir)

- **Course**: [Course 2 — Graph Search, Shortest Paths, and Data Structures](../../README.md) (Stanford University / Coursera)
- **Instructor**: Prof. Tim Roughgarden
- **Assignments Hub**: [`Assignments/README.md`](../../Assignments/README.md)
- **Programming Assignment**: [Digraph SCC (Kosaraju)](../../Assignments/06-digraph-scc/README.md)
- **Personal Status**: Completed (Course 2 Final Grade: **98.00%**)
- **Local Course Notes**: `../notes.org` *(git-ignored)*
- **Canonical Test Cases**: [`beaunus/stanford-algs`](https://github.com/beaunus/stanford-algs)

---

## 1. Weekly Curriculum & Lecture Breakdown

Week 1 introduces fundamental graph search primitives (BFS and DFS) and culminates in **Kosaraju's Two-Pass Algorithm** for computing the Strongly Connected Components (SCCs) of a directed graph in linear time.

### Lecture Breakdown (9 Lectures)

| Video File | Subtitle Transcript | Topic / Lecture Title | Mathematical & Algorithmic Focus | Slides & In-Lecture Prompts |
|:---|:---|:---|:---|:---|
| `01.mp4` | `01.txt` | **Graph Search: Overview** | Generic graph exploration algorithm; marking visited vertices; preventing redundant work in $O(n + m)$ | `Algo2_slides/Part10/` |
| `02.mp4` | `02.txt` | **Breadth-First Search (BFS): Basics** | Layer-by-layer exploration using a FIFO queue; computing shortest path hop count $dist(s, v)$ | `Algo2_slides/Part10/` |
| `03.mp4` | `03.txt` | **BFS: Applications** | Connected components of an undirected graph in $O(n + m)$; network reachability and bipartiteness | `Algo2_slides/Part10/` |
| `04.mp4` | `04.txt` | **Depth-First Search (DFS): Basics** | Aggressive exploration using LIFO stack (or recursion); traversing deep before backtracking in $O(n + m)$ | `Algo2_slides/Part10/` |
| `05.mp4` | `05.txt` | **DFS: Topological Sort** | Directed Acyclic Graphs (DAG); assigning decreasing finish times to produce a valid topological ordering | `Algo2_slides/Part10/` |
| `06.mp4` | `06.txt` | **Strongly Connected Components: Intro** | Definition: mutual reachability equivalence classes; the meta-graph of SCCs is always a DAG | `Algo2_slides/Part10/` |
| `07.mp4` | `07.txt` | **Kosaraju's Two-Pass Algorithm** | Pass 1 on reversed graph $G^{rev}$ to compute ordering by finishing times $f(v)$; Pass 2 on $G$ in decreasing order of $f(v)$ | `Algo2_slides/Part10/` |
| `08.mp4` | `08.txt` | **Analysis of Kosaraju's Algorithm** | Correctness proof: leader vertex in Pass 2 discovers exactly its SCC without leaking into other components | `Algo2_slides/Part10/` |
| `09.mp4` | `09.txt` | **Structure of the Web [Optional]** | The "Bow-Tie" structure of the World Wide Web graph; Giant Strongly Connected Component (SCC) | `Algo2_slides/Part10/` |

---

## 2. Local Course Resources *(git-ignored)*

- **Slide Decks**: `../Algo2_slides/Part10/`
- **Assignments & Quizzes**: `Programming Assignment #1 SCC - 2020-11-16.png`, `2021-01-05 Programming Assignment w01.png`, `2021-01-05 Problem Set w01_p1.png`, `2021-01-05 Problem Set w01_p2.png`, `2021-01-05 Problem Set w01_p3.png`, `Quiz_01.png`, `Quiz_02.png`

---

## 3. Programming Assignment #1: Kosaraju's SCC Algorithm

- **Assignment Spec**: [06-digraph-scc/README.md](../../Assignments/06-digraph-scc/README.md)
- **Existing Julia Implementation**:
  - Core Module (`YAG_SCC`): [di_graph_scc.jl](../../Assignments/06-digraph-scc/di_graph_scc.jl), [src/YAG_SCC.jl](../../Assignments/06-digraph-scc/src/YAG_SCC.jl), [src/di_graph.jl](../../Assignments/06-digraph-scc/src/di_graph.jl), [src/di_dfs.jl](../../Assignments/06-digraph-scc/src/di_dfs.jl), [src/di_dfo.jl](../../Assignments/06-digraph-scc/src/di_dfo.jl), [src/di_scc.jl](../../Assignments/06-digraph-scc/src/di_scc.jl)
  - Tests: [runtests.jl](../../Assignments/06-digraph-scc/runtests.jl), [runtest_challenge.jl](../../Assignments/06-digraph-scc/runtest_challenge.jl)

### 3.1 Problem Specification
Download `SCC.txt`, which contains the edges of a massive directed graph:
- **875,714 vertices** (labeled 1 to 875,714).
- **5,105,043 directed edges** (each line format: `<tail_vertex> <head_vertex>`).
Implement Kosaraju's two-pass algorithm to compute the strongly connected components of this graph, and output the **sizes of the 5 largest SCCs in decreasing order**, separated by commas (if fewer than 5 SCCs, pad with zeros).

### 3.2 The Kosaraju-Sharir Two-Pass Protocol
1. **Pass 1 (Finish Times on Reversed Graph)**:
   - Construct the transposed graph $G^{rev}$ (all edge directions inverted: $(u \to v) \mapsto (v \to u)$).
   - Run DFS loop over all vertices from $N$ down to $1$.
   - Maintain a global finish counter $t = 0$. When a vertex finishes all explorations, set $f(v) = ++t$.
2. **Pass 2 (Leader Component Discovery on Forward Graph)**:
   - Run DFS loop over the original graph $G$, processing vertices in **decreasing order of finish times** $f(v)$.
   - Each outer DFS call with vertex $s$ discovers all vertices reachable in $G$ whose leader is $s$.
   - The size of the component rooted at $s$ is the number of vertices visited in that pass.
3. Sort all component sizes in descending order and extract top 5.

### 3.3 Critical Technical Hurdle: Recursion Call Stack Overflow
- The graph has a diameter / path depth reaching hundreds of thousands of vertices.
- In standard runtime environments (Python, Java, Julia default stack, Rust debug mode), a recursive DFS will trigger a **fatal stack overflow** (`StackOverflowError`).
- **Required Solution**:
  - Implement an **explicit iterative DFS** using a heap-allocated stack `Vector{Int32}` / `Vec<u32>`.
  - Or, if recursing, explicitly expand thread stack limits (e.g., `threading.stack_size()` in Python, or a 64MB secondary thread in Rust).

### 3.4 Target Solution / Verified Result
$$\text{Top 5 SCC Sizes} = \mathbf{434821, 968, 459, 313, 211}$$

*(Submitted and verified with 100% autograder score on Coursera).*

---

## 4. Personal Notes & Problem Set Derivations (from `notes.org`)

### 4.1 In-Degree Complexity on Outgoing-Only Adjacency Lists
- *Question*: In a directed graph with only outgoing adjacency lists, how long does it take in the worst case to compute the in-degree of a given vertex $v$?
- *Analysis*:
  - You cannot jump directly to incoming edges. You must scan through all adjacency lists, inspecting every directed edge $(u, w)$ in the graph to test whether $w = v$.
  - Therefore, the worst-case time is bounded below and above by the total number of edges: **$\Theta(m)$**.

---

## 5. Dual Re-Implementation Blueprint

### 5.1 Modern, Idiomatic Julia Re-Implementation
- **Design Principles**:
  - Represent graph and reversed graph as `Vector{Vector{Int32}}` to minimize memory overhead.
  - Implement iterative DFS with an explicit `Vector{Int32}` stack to eliminate recursion stack limits.
  - Track visited state using a compact `BitVector`.
- **Reference Implementation**:
```julia
module KosarajuSCC

export compute_top5_sccs

function kosaraju_scc(n::Int, edges::Vector{Tuple{Int32, Int32}})::Vector{Int}
    # Build forward and reverse graphs
    adj = [Int32[] for _ in 1:n]
    adj_rev = [Int32[] for _ in 1:n]
    for (u, v) in edges
        push!(adj[u], v)
        push!(adj_rev[v], u)
    end

    # Pass 1: DFS on reversed graph to get finish order
    visited = falses(n)
    order = Vector{Int32}(undef, n)
    t = 0
    stack = Int32[]

    for i in n:-1:1
        visited[i] && continue
        push!(stack, Int32(i))
        visited[i] = true
        while !isempty(stack)
            u = stack[end]
            has_unvisited = false
            for v in adj_rev[u]
                if !visited[v]
                    visited[v] = true
                    push!(stack, v)
                    has_unvisited = true
                    break
                end
            end
            if !has_unvisited
                pop!(stack)
                t += 1
                order[t] = u
            end
        end
    end

    # Pass 2: DFS on forward graph in reverse finishing order
    fill!(visited, false)
    scc_sizes = Int[]

    for i in n:-1:1
        start_v = order[i]
        visited[start_v] && continue
        comp_size = 0
        push!(stack, start_v)
        visited[start_v] = true
        while !isempty(stack)
            u = pop!(stack)
            comp_size += 1
            for v in adj[u]
                if !visited[v]
                    visited[v] = true
                    push!(stack, v)
                end
            end
        end
        push!(scc_sizes, comp_size)
    end

    sort!(scc_sizes, rev=true)
    while length(scc_sizes) < 5
        push!(scc_sizes, 0)
    end
    return scc_sizes[1:5]
end

end # module
```

---

### 5.2 Rust (`std`-only) Re-Implementation
- **Design Principles**:
  - Use 32-bit integers (`u32`) for vertices to halve memory usage (875k nodes and 5.1M edges fit comfortably in $\approx 60$ MB RAM).
  - Iterative DFS with explicit `Vec<u32>` and edge-index pointer tracking to emulate the call stack without deep recursion.
  - Pure `std` implementation with `Vec<Vec<u32>>` or Compressed Sparse Row (CSR).
- **Reference Rust Implementation**:
```rust
pub fn compute_scc_sizes(n: usize, edges: &[(u32, u32)]) -> Vec<usize> {
    let mut adj = vec![Vec::new(); n + 1];
    let mut adj_rev = vec![Vec::new(); n + 1];

    for &(u, v) in edges {
        adj[u as usize].push(v);
        adj_rev[v as usize].push(u);
    }

    // Pass 1: DFS on reversed graph to get finish order
    let mut visited = vec![false; n + 1];
    let mut order = Vec::with_capacity(n);
    let mut stack = Vec::new();
    let mut edge_ptr = vec![0usize; n + 1];

    for i in (1..=n).rev() {
        if visited[i] {
            continue;
        }
        visited[i] = true;
        stack.push(i as u32);

        while let Some(&u) = stack.last() {
            let u_idx = u as usize;
            let ptr = edge_ptr[u_idx];
            if ptr < adj_rev[u_idx].len() {
                let v = adj_rev[u_idx][ptr];
                edge_ptr[u_idx] += 1;
                if !visited[v as usize] {
                    visited[v as usize] = true;
                    stack.push(v);
                }
            } else {
                stack.pop();
                order.push(u);
            }
        }
    }

    // Pass 2: DFS on forward graph in reverse order of finishing times
    visited.fill(false);
    let mut scc_sizes = Vec::new();

    for &start in order.iter().rev() {
        let s = start as usize;
        if visited[s] {
            continue;
        }
        visited[s] = true;
        let mut size = 0usize;
        stack.push(start);

        while let Some(u) = stack.pop() {
            size += 1;
            for &v in &adj[u as usize] {
                if !visited[v as usize] {
                    visited[v as usize] = true;
                    stack.push(v);
                }
            }
        }
        scc_sizes.push(size);
    }

    scc_sizes.sort_unstable_by(|a, b| b.cmp(a));
    while scc_sizes.len() < 5 {
        scc_sizes.push(0);
    }
    scc_sizes.truncate(5);
    scc_sizes
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_small_scc() {
        // Simple 3-node cycle 1->2->3->1 and disconnected node 4
        let edges = vec![(1, 2), (2, 3), (3, 1), (3, 4)];
        let top5 = compute_scc_sizes(4, &edges);
        assert_eq!(top5, vec![3, 1, 0, 0, 0]);
    }
}
```

# Course 2 — Week 1: Graph Search, Connectivity & Strongly Connected Components (Kosaraju-Sharir) — Dual Re-Implementation Blueprint

**[Weekly Guide](README.md)** | **[Course Index](../../README.md)** | **[Assignments Hub](../../Assignments/README.md)**

> *Note: These are reference design sketches (Modern Julia & Rust `std`-only) separated from the weekly course guide. Full wired-up implementations and test suites live under [`Assignments/`](../../Assignments/README.md).*

---

## Dual Re-Implementation Blueprint

### 1. Modern, Idiomatic Julia Re-Implementation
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

### 2. Rust (`std`-only) Re-Implementation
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

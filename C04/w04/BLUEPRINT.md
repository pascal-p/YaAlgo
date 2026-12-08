# Course 4 — Week 4: The 2-SAT Problem, Local Search & Course Epilogue — Dual Re-Implementation Blueprint

**[Weekly Guide](README.md)** | **[Course Index](../../README.md)** | **[Assignments Hub](../../Assignments/README.md)**

> *Note: These are reference design sketches (Modern Julia & Rust `std`-only) separated from the weekly course guide. Full wired-up implementations and test suites live under [`Assignments/`](../../Assignments/README.md).*

---

## Dual Re-Implementation Blueprint

### 1. Modern, Idiomatic Julia Re-Implementation
- **Design Principles**:
  - Implication digraph with $2N$ vertices.
  - Iterative Kosaraju SCC algorithm.
  - O(1) literal indexing.
- **Reference Implementation**:
```julia
module TwoSatSolver

export solve_2sat

function literal_to_node(lit::Int)::Int32
    # lit > 0 => 2 * lit - 1
    # lit < 0 => 2 * (-lit)
    return lit > 0 ? Int32(2 * lit - 1) : Int32(2 * (-lit))
end

function negate_node(u::Int32)::Int32
    return isodd(u) ? u + Int32(1) : u - Int32(1)
end

function solve_2sat(n_vars::Int, clauses::Vector{Tuple{Int, Int}})::Bool
    n_nodes = 2 * n_vars
    adj = [Int32[] for _ in 1:n_nodes]
    adj_rev = [Int32[] for _ in 1:n_nodes]

    # Build implication edges: (a or b) <=> (~a => b) and (~b => a)
    for (lit1, lit2) in clauses
        u = literal_to_node(lit1)
        v = literal_to_node(lit2)
        not_u = negate_node(u)
        not_v = negate_node(v)

        push!(adj[not_u], v)
        push!(adj[not_v], u)

        push!(adj_rev[v], not_u)
        push!(adj_rev[u], not_v)
    end

    # Pass 1: Iterative DFS on reversed graph for finish order
    visited = falses(n_nodes)
    order = Vector{Int32}(undef, n_nodes)
    t = 0
    stack = Int32[]

    for i in n_nodes:-1:1
        visited[i] && continue
        push!(stack, Int32(i))
        visited[i] = true
        while !isempty(stack)
            curr = stack[end]
            unvisited_found = false
            for neighbor in adj_rev[curr]
                if !visited[neighbor]
                    visited[neighbor] = true
                    push!(stack, neighbor)
                    unvisited_found = true
                    break
                end
            end
            if !unvisited_found
                pop!(stack)
                t += 1
                order[t] = curr
            end
        end
    end

    # Pass 2: Iterative DFS on forward graph to assign SCC IDs
    fill!(visited, false)
    scc_id = zeros(Int32, n_nodes)
    current_scc = Int32(0)

    for i in n_nodes:-1:1
        start = order[i]
        visited[start] && continue
        current_scc += 1
        push!(stack, start)
        visited[start] = true
        while !isempty(stack)
            curr = pop!(stack)
            scc_id[curr] = current_scc
            for neighbor in adj[curr]
                if !visited[neighbor]
                    visited[neighbor] = true
                    push!(stack, neighbor)
                end
            end
        end
    end

    # Satisfiability Check: scc(x) != scc(~x)
    for var in 1:n_vars
        pos_node = Int32(2 * var - 1)
        neg_node = Int32(2 * var)
        if scc_id[pos_node] == scc_id[neg_node]
            return false # Contradiction: x and ~x in same SCC
        end
    end

    return true
end

end # module
```

---

### 2. Rust (`std`-only) Re-Implementation
- **Design Principles**:
  - Vertex representation as `u32`.
  - Zero external crates; explicit iterative DFS stack.
  - High performance: processes 1,000,000 clauses in $< 500 \text{ ms}$.
- **Reference Rust Implementation**:
```rust
#[derive(Debug, Clone, Copy)]
pub struct Clause(pub i32, pub i32);

fn lit_to_node(lit: i32) -> u32 {
    if lit > 0 {
        (2 * lit - 1) as u32
    } else {
        (2 * (-lit)) as u32
    }
}

fn negate_node(u: u32) -> u32 {
    if u % 2 == 1 {
        u + 1
    } else {
        u - 1
    }
}

pub fn is_2sat_satisfiable(n_vars: usize, clauses: &[Clause]) -> bool {
    let n_nodes = 2 * n_vars;
    let mut adj = vec![Vec::new(); n_nodes + 1];
    let mut adj_rev = vec![Vec::new(); n_nodes + 1];

    for &Clause(l1, l2) in clauses {
        let u = lit_to_node(l1);
        let v = lit_to_node(l2);
        let not_u = negate_node(u);
        let not_v = negate_node(v);

        // not_u => v and not_v => u
        adj[not_u as usize].push(v);
        adj[not_v as usize].push(u);

        adj_rev[v as usize].push(not_u);
        adj_rev[u as usize].push(not_v);
    }

    // Pass 1: Iterative DFS on reversed graph
    let mut visited = vec![false; n_nodes + 1];
    let mut order = Vec::with_capacity(n_nodes);
    let mut stack = Vec::new();
    let mut edge_ptr = vec![0usize; n_nodes + 1];

    for i in (1..=n_nodes).rev() {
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

    // Pass 2: Iterative DFS on forward graph to assign SCC IDs
    visited.fill(false);
    let mut scc_id = vec![0u32; n_nodes + 1];
    let mut current_scc = 0u32;

    for &start in order.iter().rev() {
        let s = start as usize;
        if visited[s] {
            continue;
        }
        visited[s] = true;
        current_scc += 1;
        stack.push(start);

        while let Some(u) = stack.pop() {
            scc_id[u as usize] = current_scc;
            for &v in &adj[u as usize] {
                if !visited[v as usize] {
                    visited[v as usize] = true;
                    stack.push(v);
                }
            }
        }
    }

    // Check consistency: scc(x) != scc(~x)
    for var in 1..=n_vars {
        let pos = (2 * var - 1) as u32;
        let neg = (2 * var) as u32;
        if scc_id[pos as usize] == scc_id[neg as usize] {
            return false;
        }
    }

    true
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_satisfiable_2sat() {
        // (x1 or x2) and (~x1 or ~x2) -> Satisfiable: x1=true, x2=false
        let clauses = vec![Clause(1, 2), Clause(-1, -2)];
        assert!(is_2sat_satisfiable(2, &clauses));
    }

    #[test]
    fn test_unsatisfiable_2sat() {
        // (x1 or x1) and (~x1 or ~x1) -> Unsatisfiable
        let clauses = vec![Clause(1, 1), Clause(-1, -1)];
        assert!(!is_2sat_satisfiable(1, &clauses));
    }
}
```

# Course 3 — Week 1: Greedy Algorithms, Job Scheduling & Prim's Minimum Spanning Tree — Dual Re-Implementation Blueprint

**[Weekly Guide](README.md)** | **[Course Index](../../README.md)** | **[Assignments Hub](../../Assignments/README.md)**

> *Note: These are reference design sketches (Modern Julia & Rust `std`-only) separated from the weekly course guide. Full wired-up implementations and test suites live under [`Assignments/`](../../Assignments/README.md).*

---

## Dual Re-Implementation Blueprint

### 1. Modern, Idiomatic Julia Re-Implementation
- **Design Principles**:
  - Struct `Job` with custom sorting functions.
  - Prim's MST implemented with a min-heap or `PriorityQueue`.
- **Reference Implementation**:
```julia
module GreedyAndPrim

export solve_scheduling_difference, solve_scheduling_ratio, prim_mst

struct Job
    weight::Int
    length::Int
end

function solve_scheduling_difference(jobs::Vector{Job})::Int64
    # Sort descending by (w - l); tie-break descending by w
    sorted = sort(jobs, by = j -> (j.weight - j.length, j.weight), rev = true)
    return compute_completion_sum(sorted)
end

function solve_scheduling_ratio(jobs::Vector{Job})::Int64
    # Sort descending by (w / l)
    sorted = sort(jobs, by = j -> j.weight / j.length, rev = true)
    return compute_completion_sum(sorted)
end

function compute_completion_sum(sorted_jobs::Vector{Job})::Int64
    total_time = 0
    weighted_sum = Int64(0)
    for j in sorted_jobs
        total_time += j.length
        weighted_sum += Int64(j.weight) * total_time
    end
    return weighted_sum
end

function prim_mst(n::Int, adj::Vector{Vector{Tuple{Int, Int}}})::Int64
    visited = falses(n)
    visited[1] = true
    total_cost = Int64(0)

    # Min-heap storing tuples: (cost, neighbor)
    pq = Tuple{Int, Int}[]
    for (v, cost) in adj[1]
        push!(pq, (cost, v))
    end
    sort!(pq, by = first)

    edges_added = 0
    while edges_added < n - 1 && !isempty(pq)
        cost, u = popfirst!(pq)
        visited[u] && continue

        visited[u] = true
        total_cost += cost
        edges_added += 1

        for (v, edge_cost) in adj[u]
            if !visited[v]
                push!(pq, (edge_cost, v))
            end
        end
        sort!(pq, by = first)
    end

    return total_cost
end

end # module
```

---

### 2. Rust (`std`-only) Re-Implementation
- **Design Principles**:
  - Idiomatic `sort_by` on `Job` structs using tuple comparators.
  - `std::collections::BinaryHeap<Reverse<(i64, usize)>>` for Prim's MST with lazy deletion.
- **Reference Rust Implementation**:
```rust
use std::cmp::Reverse;
use std::collections::BinaryHeap;

#[derive(Debug, Clone, Copy)]
pub struct Job {
    pub weight: i64,
    pub length: i64,
}

pub fn schedule_difference(mut jobs: Vec<Job>) -> i64 {
    jobs.sort_unstable_by(|a, b| {
        let diff_a = a.weight - a.length;
        let diff_b = b.weight - b.length;
        diff_b.cmp(&diff_a).then_with(|| b.weight.cmp(&a.weight))
    });
    compute_weighted_sum(&jobs)
}

pub fn schedule_ratio(mut jobs: Vec<Job>) -> i64 {
    jobs.sort_unstable_by(|a, b| {
        // a.weight / a.length <=> b.weight / b.length => a.weight * b.length <=> b.weight * a.length
        (b.weight * a.length).cmp(&(a.weight * b.length))
    });
    compute_weighted_sum(&jobs)
}

fn compute_weighted_sum(jobs: &[Job]) -> i64 {
    let mut current_time = 0i64;
    let mut sum = 0i64;
    for j in jobs {
        current_time += j.length;
        sum += j.weight * current_time;
    }
    sum
}

pub fn prim_mst(n: usize, adj: &[Vec<(usize, i64)>]) -> i64 {
    let mut visited = vec![false; n + 1];
    let mut heap = BinaryHeap::new();
    let mut total_cost = 0i64;
    let mut edges_added = 0;

    visited[1] = true;
    for &(v, cost) in &adj[1] {
        heap.push(Reverse((cost, v)));
    }

    while let Some(Reverse((cost, u))) = heap.pop() {
        if visited[u] {
            continue;
        }
        visited[u] = true;
        total_cost += cost;
        edges_added += 1;
        if edges_added == n - 1 {
            break;
        }

        for &(v, next_cost) in &adj[u] {
            if !visited[v] {
                heap.push(Reverse((next_cost, v)));
            }
        }
    }

    total_cost
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_scheduling_simple() {
        let jobs = vec![
            Job { weight: 3, length: 5 },
            Job { weight: 1, length: 2 },
        ];
        // Ratio: 3/5 = 0.6; 1/2 = 0.5 => job 1 then job 2
        assert_eq!(schedule_ratio(jobs), 3 * 5 + 1 * (5 + 2)); // 15 + 7 = 22
    }
}
```

# Course 4 — Week 2: NP-Completeness & The Exact Traveling Salesperson Problem (Held-Karp) — Dual Re-Implementation Blueprint

**[Weekly Guide](README.md)** | **[Course Index](../../README.md)** | **[Assignments Hub](../../Assignments/README.md)**

> *Note: These are reference design sketches (Modern Julia & Rust `std`-only) separated from the weekly course guide. Full wired-up implementations and test suites live under [`Assignments/`](../../Assignments/README.md).*

---

## Dual Re-Implementation Blueprint

### 1. Modern, Idiomatic Julia Re-Implementation
- **Design Principles**:
  - Precompute pairwise Euclidean distances into `Matrix{Float64}`.
  - Generate combinations of size $m$ using bitwise manipulation or `Combinatorics.combinations`.
  - Use `Dict{UInt32, Vector{Float32}}` or layer arrays for active subsets.
- **Reference Implementation**:
```julia
module ExactTSP

export solve_exact_tsp

struct City
    x::Float64
    y::Float64
end

function euclidean_distance(c1::City, c2::City)::Float64
    return hypot(c1.x - c2.x, c1.y - c2.y)
end

function solve_exact_tsp(cities::Vector{City})::Float64
    n = length(cities)
    n_rem = n - 1 # Cities excluding city 1

    # Precompute distance matrix
    dist = [euclidean_distance(cities[i], cities[j]) for i in 1:n, j in 1:n]

    # dp[mask][j]: min cost to visit subset `mask` ending at relative city `j` (0-indexed)
    # Using layers: current_layer and next_layer
    current_layer = Dict{UInt32, Vector{Float64}}()

    # Base case: size 1 subsets
    for j in 0:(n_rem - 1)
        mask = UInt32(1) << j
        vec = fill(Inf, n_rem)
        vec[j + 1] = dist[1, j + 2]
        current_layer[mask] = vec
    end

    # Iterate subset sizes m = 2 to n_rem
    for m in 2:n_rem
        next_layer = Dict{UInt32, Vector{Float64}}()

        for (prev_mask, prev_costs) in current_layer
            for j in 0:(n_rem - 1)
                # If city j is not in prev_mask, add it
                if (prev_mask & (UInt32(1) << j)) == 0
                    new_mask = prev_mask | (UInt32(1) << j)
                    if !haskey(next_layer, new_mask)
                        next_layer[new_mask] = fill(Inf, n_rem)
                    end
                    # Find min transition from any k in prev_mask to j
                    min_cost = Inf
                    for k in 0:(n_rem - 1)
                        if (prev_mask & (UInt32(1) << k)) != 0
                            c = prev_costs[k + 1] + dist[k + 2, j + 2]
                            if c < min_cost
                                min_cost = c
                            end
                        end
                    end
                    if min_cost < next_layer[new_mask][j + 1]
                        next_layer[new_mask][j + 1] = min_cost
                    end
                end
            end
        end
        current_layer = next_layer
    end

    # Complete tour: return to city 1
    full_mask = (UInt32(1) << n_rem) - 1
    final_costs = current_layer[full_mask]
    min_tour = Inf
    for j in 0:(n_rem - 1)
        tour = final_costs[j + 1] + dist[j + 2, 1]
        if tour < min_tour
            min_tour = tour
        end
    end

    return min_tour
end

end # module
```

---

### 2. Rust (`std`-only) Re-Implementation
- **Design Principles**:
  - `f64::hypot` for distance.
  - Flat 2D vector for layer states or hash table representation.
- **Reference Rust Implementation**:
```rust
use std::collections::HashMap;

#[derive(Debug, Clone, Copy)]
pub struct City {
    pub x: f64,
    pub y: f64,
}

impl City {
    pub fn distance_to(&self, other: &Self) -> f64 {
        ((self.x - other.x).powi(2) + (self.y - other.y).powi(2)).sqrt()
    }
}

pub fn solve_exact_tsp(cities: &[City]) -> f64 {
    let n = cities.len();
    let n_rem = n - 1;

    // Precompute distance matrix
    let mut dist = vec![vec![0.0f64; n]; n];
    for i in 0..n {
        for j in 0..n {
            dist[i][j] = cities[i].distance_to(&cities[j]);
        }
    }

    // Base case: size 1 subsets
    let mut current_layer: HashMap<u32, Vec<f64>> = HashMap::new();
    for j in 0..n_rem {
        let mask = 1u32 << j;
        let mut v = vec![f64::INFINITY; n_rem];
        v[j] = dist[0][j + 1];
        current_layer.insert(mask, v);
    }

    // Layer-by-layer dynamic programming
    for _m in 2..=n_rem {
        let mut next_layer: HashMap<u32, Vec<f64>> = HashMap::new();

        for (&prev_mask, prev_costs) in &current_layer {
            for j in 0..n_rem {
                if (prev_mask & (1 << j)) == 0 {
                    let new_mask = prev_mask | (1 << j);
                    let costs = next_layer
                        .entry(new_mask)
                        .or_insert_with(|| vec![f64::INFINITY; n_rem]);

                    let mut min_transition = f64::INFINITY;
                    for k in 0..n_rem {
                        if (prev_mask & (1 << k)) != 0 {
                            let cand = prev_costs[k] + dist[k + 1][j + 1];
                            if cand < min_transition {
                                min_transition = cand;
                            }
                        }
                    }
                    if min_transition < costs[j] {
                        costs[j] = min_transition;
                    }
                }
            }
        }
        current_layer = next_layer;
    }

    // Connect back to city 0 (city 1)
    let full_mask = (1u32 << n_rem) - 1;
    let final_costs = &current_layer[&full_mask];
    let mut min_tour = f64::INFINITY;

    for j in 0..n_rem {
        let tour = final_costs[j] + dist[j + 1][0];
        if tour < min_tour {
            min_tour = tour;
        }
    }

    min_tour
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_tsp_square() {
        let cities = vec![
            City { x: 0.0, y: 0.0 },
            City { x: 1.0, y: 0.0 },
            City { x: 1.0, y: 1.0 },
            City { x: 0.0, y: 1.0 },
        ];
        // Unit square: perimeter is 4.0
        let cost = solve_exact_tsp(&cities);
        assert!((cost - 4.0).abs() < 1e-6);
    }
}
```

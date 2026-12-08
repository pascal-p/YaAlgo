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

euclidean_distance(c1::City, c2::City)::Float64 = hypot(c1.x - c2.x, c1.y - c2.y)

function solve_exact_tsp(cities::Vector{City})::Float64
    n = length(cities)
    n_rem = n - 1 # Cities excluding city 1

    dist = [euclidean_distance(cities[ix], cities[jx]) for ix ∈ 1:n, jx ∈ 1:n]

    # dp[mask][jx]: min cost to visit subset `mask` ending at relative city `jx` (0-indexed)
    current_layer = Dict{UInt32, Vector{Float64}}()

    # Base case: size 1 subsets
    for jx ∈ 0:(n_rem - 1)
        mask = UInt32(1) << jx
        vec = fill(Inf, n_rem)
        vec[jx + 1] = dist[1, jx + 2]
        current_layer[mask] = vec
    end

    # Iterate subset sizes m = 2 to n_rem
    for _ ∈ 2:n_rem
        next_layer = Dict{UInt32, Vector{Float64}}()

        for (prev_mask, prev_costs) ∈ current_layer
            for jx ∈ 0:(n_rem - 1)
                if (prev_mask & (UInt32(1) << jx)) == 0
                    new_mask = prev_mask | (UInt32(1) << jx)
                    !haskey(next_layer, new_mask) && (next_layer[new_mask] = fill(Inf, n_rem))
                    min_cost = Inf
                    for kx ∈ 0:(n_rem - 1)
                        if (prev_mask & (UInt32(1) << kx)) != 0
                            c = prev_costs[kx + 1] + dist[kx + 2, jx + 2]
                            c < min_cost && (min_cost = c)
                        end
                    end
                    min_cost < next_layer[new_mask][jx + 1] && (next_layer[new_mask][jx + 1] = min_cost)
                end
            end
        end
        current_layer = next_layer
    end

    # Complete tour: return to city 1
    full_mask = (UInt32(1) << n_rem) - 1
    final_costs = current_layer[full_mask]
    minimum(final_costs[jx + 1] + dist[jx + 2, 1] for jx ∈ 0:(n_rem - 1))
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

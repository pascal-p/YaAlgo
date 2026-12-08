# Course 4 — Week 3: Approximation Algorithms, Metric TSP & The Nearest Neighbor Heuristic — Dual Re-Implementation Blueprint

**[Weekly Guide](README.md)** | **[Course Index](../../README.md)** | **[Assignments Hub](../../Assignments/README.md)**

> *Note: These are reference design sketches (Modern Julia & Rust `std`-only) separated from the weekly course guide. Full wired-up implementations and test suites live under [`Assignments/`](../../Assignments/README.md).*

---

## Dual Re-Implementation Blueprint

### 1. Modern, Idiomatic Julia Re-Implementation
- **Design Principles**:
  - Store cities in contiguous arrays `xs::Vector{Float64}` and `ys::Vector{Float64}` for SIMD cache efficiency.
  - Active index list with swap-and-pop.
- **Reference Implementation**:
```julia
module NearestNeighborTSP

export solve_nn_tsp

function solve_nn_tsp(xs::Vector{Float64}, ys::Vector{Float64})::Float64
    n = length(xs)
    # Active unvisited cities: 2 to n
    unvisited = collect(2:n)
    current_city = 1
    total_tour = 0.0

    while !isempty(unvisited)
        cur_x = xs[current_city]
        cur_y = ys[current_city]

        best_idx_in_unvisited = 1
        best_city = unvisited[1]
        best_dist_sq = (cur_x - xs[best_city])^2 + (cur_y - ys[best_city])^2

        @inbounds for (idx, city) in enumerate(unvisited)
            dx = cur_x - xs[city]
            dy = cur_y - ys[city]
            dist_sq = dx^2 + dy^2

            # Tie-break by lowest city ID if dist_sq is equal
            if dist_sq < best_dist_sq || (dist_sq == best_dist_sq && city < best_city)
                best_dist_sq = dist_sq
                best_city = city
                best_idx_in_unvisited = idx
            end
        end

        total_tour += sqrt(best_dist_sq)
        current_city = best_city

        # O(1) swap-and-pop removal
        unvisited[best_idx_in_unvisited] = unvisited[end]
        pop!(unvisited)
    end

    # Return to city 1
    total_tour += hypot(xs[current_city] - xs[1], ys[current_city] - ys[1])
    return total_tour
end

end # module
```

---

### 2. Rust (`std`-only) Re-Implementation
- **Design Principles**:
  - Struct `City { id: usize, x: f64, y: f64 }`.
  - Swap-remove on active `Vec<usize>` index buffer.
- **Reference Rust Implementation**:
```rust
pub struct Point {
    pub x: f64,
    pub y: f64,
}

pub fn nearest_neighbor_tsp(points: &[Point]) -> f64 {
    let n = points.len();
    if n <= 1 {
        return 0.0;
    }

    let mut unvisited: Vec<usize> = (1..n).collect();
    let mut current = 0usize;
    let mut total_distance = 0.0f64;

    while !unvisited.is_empty() {
        let cur_pt = &points[current];
        let mut best_idx = 0;
        let mut best_city = unvisited[0];
        let mut best_dist_sq = {
            let dx = cur_pt.x - points[best_city].x;
            let dy = cur_pt.y - points[best_city].y;
            dx * dx + dy * dy
        };

        for (idx, &city) in unvisited.iter().enumerate().skip(1) {
            let dx = cur_pt.x - points[city].x;
            let dy = cur_pt.y - points[city].y;
            let dist_sq = dx * dx + dy * dy;

            if dist_sq < best_dist_sq || (dist_sq == best_dist_sq && city < best_city) {
                best_dist_sq = dist_sq;
                best_city = city;
                best_idx = idx;
            }
        }

        total_distance += best_dist_sq.sqrt();
        current = best_city;
        unvisited.swap_remove(best_idx);
    }

    // Return to start
    let dx = points[current].x - points[0].x;
    let dy = points[current].y - points[0].y;
    total_distance += (dx * dx + dy * dy).sqrt();

    total_distance
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_nn_triangle() {
        let pts = vec![
            Point { x: 0.0, y: 0.0 },
            Point { x: 1.0, y: 0.0 },
            Point { x: 1.0, y: 1.0 },
        ];
        // 0 -> 1 (dist 1) -> 2 (dist 1) -> 0 (dist sqrt(2)) = 2 + 1.414 = 3.414
        let d = nearest_neighbor_tsp(&pts);
        assert!((d - (2.0 + 2.0f64.sqrt())).abs() < 1e-6);
    }
}
```

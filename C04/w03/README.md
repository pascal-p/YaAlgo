# Course 4 — Week 3: Approximation Algorithms, Metric TSP & The Nearest Neighbor Heuristic

- **Course**: [Course 4 — Shortest Paths Revisited, NP-Complete Problems and What To Do About Them](../../README.md) (Stanford University / Coursera)
- **Instructor**: Prof. Tim Roughgarden
- **Assignments Hub**: [`Assignments/README.md`](../../Assignments/README.md)
- **Programming Assignment**: [Nearest Neighbor TSP Heuristic](../../Assignments/20-1-tsp-heuristic/README.md)
- **Personal Status**: Completed (Course 4 Final Grade: **98.00%**)
- **Local Course Notes**: `../notes.org` *(git-ignored)*
- **Canonical Test Cases**: [`beaunus/stanford-algs`](https://github.com/beaunus/stanford-algs)

---

## 1. Weekly Curriculum & Lecture Breakdown

Week 3 explores **Approximation Algorithms**—designing polynomial-time algorithms that compute provably near-optimal solutions to NP-hard problems—with case studies on the Knapsack problem (FPTAS), Metric TSP (MST doubling & Christofides 1.5-approximation), and large-scale greedy heuristics (**Nearest Neighbor TSP**).

### Lecture Breakdown (6 Lectures)

| Video File | Subtitle Transcript | Topic / Lecture Title | Mathematical & Algorithmic Focus | Slides & In-Lecture Prompts |
|:---|:---|:---|:---|:---|
| `01.mp4` | `01.txt` | **Approximation Algorithms: Introduction** | Approximation ratio $\alpha \ge 1$: $\text{Cost}(A) \le \alpha \cdot \text{OPT}$; PTAS and FPTAS definitions | `Algo4_slides/Part 18/` |
| `02.mp4` | `02.txt` | **Greedy Knapsack Heuristic** | Sorting by ratio $v_i / w_i$ and picking best of greedy prefix or max single item yields a 2-approximation ($\ge 0.5 \cdot \text{OPT}$) | `Algo4_slides/Part 18/` |
| `03.mp4` | `03.txt` | **Knapsack FPTAS** | Scaling and rounding values $\tilde{v}_i = \lfloor v_i / m \rfloor$; running DP on rounded values achieves $(1 - \epsilon) \cdot \text{OPT}$ in $O(n^3 / \epsilon)$ time | `Algo4_slides/Part 18/` |
| `04.mp4` | `04.txt` | **Metric TSP: Problem Definition** | General TSP is inapproximable (unless P = NP); Metric TSP satisfies Triangle Inequality: $c_{xz} \le c_{xy} + c_{yz}$ | `Algo4_slides/Part 18/` |
| `05.mp4` | `05.txt` | **2-Approximation for Metric TSP** | Compute MST; double edges to form Eulerian graph; traverse Eulerian tour and take shortcuts around visited vertices $\implies \text{Cost} \le 2 \cdot \text{OPT}$ | `Algo4_slides/Part 18/` |
| `06.mp4` | `06.txt` | **Christofides 3/2-Approximation** | Nicos Christofides 1976 algorithm: MST + Min-Weight Perfect Matching on odd-degree vertices + shortcuts $\implies \text{Cost} \le 1.5 \cdot \text{OPT}$ | `Algo4_slides/Part 18/` |

---

## 2. Local Course Resources *(git-ignored)*

- **Slide Decks**: `../Algo4_slides/Part 18/`
- **Assignments & Problem Sets**: `2021-01-05 Programming Assignment w03.png`, `2020-12-30 Programming Assignment #3.png`, `2021-01-05 Problem Set w03_p1_100p.png`–`p4.png`, `2021-01-05 Problem Set #3 Q4_Q5_Wrong.png`

---

## 3. Programming Assignment #3: Nearest Neighbor TSP Heuristic

- **Assignment Spec**: [20-1-tsp-heuristic/README.md](../../Assignments/20-1-tsp-heuristic/README.md)
- **Existing Julia Implementation**:
  - Graded PA: [nn_tsp.jl](../../Assignments/20-1-tsp-heuristic/nn_tsp.jl), [nn_tsp_alt.jl](../../Assignments/20-1-tsp-heuristic/nn_tsp_alt.jl)
  - Tests: [runtests.jl](../../Assignments/20-1-tsp-heuristic/runtests.jl), [runtest_challenge.jl](../../Assignments/20-1-tsp-heuristic/runtest_challenge.jl), [runtests_alt.jl](../../Assignments/20-1-tsp-heuristic/runtests_alt.jl), [runtest_alt_challenge.jl](../../Assignments/20-1-tsp-heuristic/runtest_alt_challenge.jl)

### 3.1 Problem Specification
Download `nn.txt`, which contains the coordinates of **33,708 cities**:
- Line 1: `33708`
- Lines 2–33709: `[city_index] [x_coord] [y_coord]` (indices 1 to 33708).

Implement the **Nearest Neighbor TSP Heuristic**:
1. Start at **city 1**.
2. From the current city, select the unvisited city with the minimum Euclidean distance.
3. **Mandatory Tie-Breaking Rule**: If multiple unvisited cities share the exact same minimal distance, select the one with the **lowest city index**.
4. Repeat until all 33,708 cities have been visited.
5. Finally, return from the 33,708-th visited city back to city 1 to close the tour.
6. Report the **floor** (rounded down to the nearest integer) of the total tour distance.

### 3.2 Engineering Optimization: Squared Euclidean Distance
With $N = 33,708$ cities, the heuristic performs:
$$\sum_{k=1}^{N-1} (N - k) = \frac{N(N - 1)}{2} \approx 5.68 \times 10^8 \text{ distance comparisons}$$

Calculating `sqrt` on every candidate comparison creates substantial CPU overhead.
- **Optimization**: Since $f(d) = d^2$ is strictly monotonic for $d \ge 0$:
  $$d(A, B) < d(A, C) \iff (x_A - x_B)^2 + (y_A - y_B)^2 < (x_A - x_C)^2 + (y_A - y_C)^2$$
- Compare only **squared distances** in the inner loop.
- Compute `sqrt(min_dist_sq)` exactly **once per step** when the closest city has been finalized.

### 3.3 Target Solution / Verified Result
$$\text{Total Tour Cost} \approx 1204826.54 \implies \mathbf{1204826}$$

*(Verified and submitted with 100% autograder score on Coursera).*

---

## 4. Personal Notes & Floating-Point Precision (from `notes.org`)

1. **Floating-Point Stability**:
   - As emphasized in `notes.org`, **use standard 64-bit IEEE 754 floats (`Float64` / `f64`)**, not 32-bit `Float32`, because coordinate differences and squared distances across 33,000 cities will accumulate significant round-off error if single precision is used.
2. **Dense Array of Active Cities**:
   - Rather than scanning a boolean array of length 33,708 on every iteration (which wastes cycles on already visited cities), an index array `unvisited = [2, 3, ..., N]` can be maintained with $O(1)$ swap-and-pop removal upon visiting a city.

---

## 5. Dual Re-Implementation Blueprint

### 5.1 Modern, Idiomatic Julia Re-Implementation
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

### 5.2 Rust (`std`-only) Re-Implementation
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

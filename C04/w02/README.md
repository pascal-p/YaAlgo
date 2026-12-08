# Course 4 — Week 2: NP-Completeness & The Exact Traveling Salesperson Problem (Held-Karp)

- **Course**: [Course 4 — Shortest Paths Revisited, NP-Complete Problems and What To Do About Them](../../README.md) (Stanford University / Coursera)
- **Instructor**: Prof. Tim Roughgarden
- **Assignments Hub**: [`Assignments/README.md`](../../Assignments/README.md)
- **Programming Assignment**: [Exact TSP (Held-Karp DP)](../../Assignments/19-1-tsp/README.md)
- **Personal Status**: Completed (Course 4 Final Grade: **98.00%**)
- **Local Course Notes**: `../notes.org` *(git-ignored)*
- **Canonical Test Cases**: [`beaunus/stanford-algs`](https://github.com/beaunus/stanford-algs)

---

## 1. Weekly Curriculum & Lecture Breakdown

Week 2 introduces computational intractability (**P vs. NP**, polynomial-time reductions, and NP-completeness) and presents the **Held-Karp Dynamic Programming Algorithm** to solve the **Traveling Salesperson Problem (TSP)** exactly in $O(n^2 2^n)$ time, dramatically outperforming $O(n!)$ brute force.

### Lecture Breakdown (11 Lectures)

| Video File | Subtitle Transcript | Topic / Lecture Title | Mathematical & Algorithmic Focus | Slides & In-Lecture Prompts |
|:---|:---|:---|:---|:---|
| `01.mp4` | `01.txt` | **Introduction to NP-Completeness** | The limits of tractability; what to do when no polynomial-time algorithm exists | `Algo4_slides/Part 16/` |
| `02.mp4` | `02.txt` | **Reductions & Hardness** | Problem $\Pi_1 \le_P \Pi_2$: transforming inputs in polynomial time; proving hardness by reduction from known hard problems | `Algo4_slides/Part 16/` |
| `03.mp4` | `03.txt` | **The P vs. NP Question** | Definition of $\mathbf{P}$ (efficiently solvable) vs. $\mathbf{NP}$ (efficiently verifiable); the Millenium Prize problem | `Algo4_slides/Part 16/` |
| `04.mp4` | `04.txt` | **Polynomial-Time Reductions** | Algorithmic implications of reductions; transitivity of $\le_P$; completeness definition | `Algo4_slides/Part 16/` |
| `05.mp4` | `05.txt` | **Cook-Levin Theorem** | Circuit-SAT is NP-complete; universal reduction from any nondeterministic Turing machine polynomial verifier | `Algo4_slides/Part 16/` |
| `06.mp4` | `06.txt` | **Coping with NP-Completeness** | 4 Pragmatic compromises: (1) focus on tractable special cases; (2) exact exponential algorithms faster than brute force; (3) heuristics; (4) approximation algorithms | `Algo4_slides/Part 17/` |
| `07.mp4` | `07.txt` | **The Traveling Salesman Problem** | Input: complete graph with edge costs $c_{ij}$; Output: tour visiting every vertex once and returning to origin, minimizing total cost | `Algo4_slides/Part 17/` |
| `08.mp4` | `08.txt` | **TSP: Subproblem Definition** | Subproblem $A[S, j]$: shortest path starting at vertex 1, visiting every vertex in subset $S \subseteq \{1, \dots, n\}$ exactly once, and ending at vertex $j \in S$ | `Algo4_slides/Part 17/` |
| `09.mp4` | `09.txt` | **The Held-Karp Recurrence** | Recurrence: $A[S, j] = \min_{k \in S, k \neq j} \{A[S \setminus \{j\}, k] + c_{kj}\}$; base case $A[\{1\}, 1] = 0$, all others $\infty$ | `Algo4_slides/Part 17/` |
| `10.mp4` | `10.txt` | **Held-Karp: Algorithm Trace** | Outer loop iterates over subset sizes $s = 2, 3, \dots, n$; inner loops over subsets $S \ni 1$ of size $s$ and destination vertices $j \in S$ | `Algo4_slides/Part 17/` |
| `11.mp4` | `11.txt` | **Running Time & Final Return** | Final tour closure: $\min_{j=2}^n \{A[V, j] + c_{j1}\}$; total operations $O(n^2 2^n)$ vs $O(n!)$ (for $n=25$, $25! \approx 1.55 \times 10^{25}$ vs $n^2 2^n \approx 2 \times 10^{10}$) | `Algo4_slides/Part 17/` |

---

## 2. Local Course Resources *(git-ignored)*

- **Slide Decks**: `../Algo4_slides/Part 16/`, `../Algo4_slides/Part 17/`
- **Assignments & Problem Sets**: `2021-01-05 Programming Assignment w02.png`, `2020-12-25 Programming Assignment #2.png`, `2021-01-04 Problem Set #2.png`, `2021-01-05 Problem Set w02_p1_100p.png`, `2021-01-05 Problem Set w02_p12_100p.png`

---

## 3. Programming Assignment #2: Exact TSP via Dynamic Programming

- **Assignment Spec**: [19-1-tsp/README.md](../../Assignments/19-1-tsp/README.md)
- **Existing Julia Implementation**:
  - Graded PA: [dp_tsp.jl](../../Assignments/19-1-tsp/dp_tsp.jl), [src/common.jl](../../Assignments/19-1-tsp/src/common.jl)
  - Tests: [runtests.jl](../../Assignments/19-1-tsp/runtests.jl), [runtest_challenge.jl](../../Assignments/19-1-tsp/runtest_challenge.jl)

### 3.1 Problem Specification
Download `tsp.txt`, which contains the 2D Cartesian coordinates of 25 cities:
- Line 1: `25` (number of cities).
- Lines 2–26: `[x_coord] [y_coord]` (floating point coordinates).
The distance between city $i$ and city $j$ is the standard Euclidean metric:
$$d(i, j) = \sqrt{(x_i - x_j)^2 + (y_i - y_j)^2}$$

Implement the Held-Karp dynamic programming algorithm to compute the minimum tour cost that visits all 25 cities and returns to city 1. Report the **floor** (rounded down to the nearest integer) of the minimum tour length.

### 3.2 Mathematical Formulation & Bitmask Encoding
1. Fix city 1 as the starting point. Let remaining cities be indexed $0 \dots 23$ (representing cities $2 \dots 25$).
2. Any subset $S$ of remaining cities is represented as a 24-bit integer mask:
   $$\text{bit } k \text{ is set in mask } \iff \text{city } (k + 2) \in S$$
3. Let $DP[\text{mask}, j]$ denote the minimum cost to start at city 1, visit all cities in mask, and end at city $j \in \text{mask}$.
4. **Base Case**:
   - For single-city subsets (mask with exactly 1 bit set at position $j$):
     $$DP[\text{mask}, j] = d(1, j + 2)$$
5. **Recurrence Step** (for subset sizes $m = 2 \dots 24$):
   - For each mask with $m$ bits set, and each $j \in \text{mask}$:
     $$DP[\text{mask}, j] = \min_{k \in \text{mask}, k \neq j} \{DP[\text{mask} \setminus \{j\}, k] + d(k + 2, j + 2)\}$$
6. **Tour Closure**:
   - For the full mask ($2^{24} - 1$):
     $$\text{Tour Cost} = \min_{j=0}^{23} \{DP[\text{full\_mask}, j] + d(j + 2, 1)\}$$

### 3.3 Target Solution / Verified Result
$$\text{Exact Minimum Tour Cost} \approx 26442.73 \implies \mathbf{26442}$$

*(Verified and submitted with 100% autograder score on Coursera).*

---

## 4. Engineering Notes & Memory Optimization (from `notes.org`)

1. **Precomputing Euclidean Distance Matrix**:
   - Computing `sqrt` millions of times inside the DP inner loop is a massive bottleneck.
   - Precompute a static $25 \times 25$ distance matrix `dist[i][j]` upfront.
2. **Layer-by-Layer Subset Generation**:
   - Rather than allocating a sparse array of size $2^{24} \times 24$ ($\approx 1.6 \text{ GB}$), group combinations of size $m$ using Gosper's hack or lexicographical combination generation.
   - Maintaining only layer $m-1$ and layer $m$ keeps maximum memory at $\binom{24}{12} \times 24 \times 4 \text{ bytes} \approx \mathbf{259 \text{ MB}}$.

---

## 5. Dual Re-Implementation Blueprint

### 5.1 Modern, Idiomatic Julia Re-Implementation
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

### 5.2 Rust (`std`-only) Re-Implementation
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

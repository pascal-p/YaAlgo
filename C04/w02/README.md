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
| `02.mp4` | `02.txt` | **Reductions & Hardness** | Problem $`\Pi_1 \le_P \Pi_2`$: transforming inputs in polynomial time; proving hardness by reduction from known hard problems | `Algo4_slides/Part 16/` |
| `03.mp4` | `03.txt` | **The P vs. NP Question** | Definition of $\mathbf{P}$ (efficiently solvable) vs. $\mathbf{NP}$ (efficiently verifiable); the Millenium Prize problem | `Algo4_slides/Part 16/` |
| `04.mp4` | `04.txt` | **Polynomial-Time Reductions** | Algorithmic implications of reductions; transitivity of $\le_P$; completeness definition | `Algo4_slides/Part 16/` |
| `05.mp4` | `05.txt` | **Cook-Levin Theorem** | Circuit-SAT is NP-complete; universal reduction from any nondeterministic Turing machine polynomial verifier | `Algo4_slides/Part 16/` |
| `06.mp4` | `06.txt` | **Coping with NP-Completeness** | 4 Pragmatic compromises: (1) focus on tractable special cases; (2) exact exponential algorithms faster than brute force; (3) heuristics; (4) approximation algorithms | `Algo4_slides/Part 17/` |
| `07.mp4` | `07.txt` | **The Traveling Salesman Problem** | Input: complete graph with edge costs $c_{ij}$; Output: tour visiting every vertex once and returning to origin, minimizing total cost | `Algo4_slides/Part 17/` |
| `08.mp4` | `08.txt` | **TSP: Subproblem Definition** | Subproblem $A[S, j]$: shortest path starting at vertex 1, visiting every vertex in subset $`S \subseteq \{1, \dots, n\}`$ exactly once, and ending at vertex $j \in S$ | `Algo4_slides/Part 17/` |
| `09.mp4` | `09.txt` | **The Held-Karp Recurrence** | Recurrence: $`A[S, j] = \min_{k \in S, k \neq j} \{A[S \setminus \{j\}, k] + c_{kj}\}`$; base case $`A[\{1\}, 1] = 0`$, all others $\infty$ | `Algo4_slides/Part 17/` |
| `10.mp4` | `10.txt` | **Held-Karp: Algorithm Trace** | Outer loop iterates over subset sizes $s = 2, 3, \dots, n$; inner loops over subsets $S \ni 1$ of size $s$ and destination vertices $j \in S$ | `Algo4_slides/Part 17/` |
| `11.mp4` | `11.txt` | **Running Time & Final Return** | Final tour closure: $`\min_{j=2}^n \{A[V, j] + c_{j1}\}`$; total operations $O(n^2 2^n)$ vs $O(n!)$ (for $n=25$, $25! \approx 1.55 \times 10^{25}$ vs $n^2 2^n \approx 2 \times 10^{10}$) | `Algo4_slides/Part 17/` |

---

## 2. Local Course Resources *(git-ignored)*

- **Slide Decks**: `../Algo4_slides/Part 16/`, `../Algo4_slides/Part 17/`
- **Assignments & Problem Sets**: `2021-01-05 Programming Assignment w02.png`, `2020-12-25 Programming Assignment #2.png`, `2021-01-04 Problem Set #2.png`, `2021-01-05 Problem Set w02_p1_100p.png`, `2021-01-05 Problem Set w02_p12_100p.png`

---

## 3. Programming Assignment #2: Exact TSP via Dynamic Programming

- **Assignment Spec**: [19-1-tsp/README.md](../../Assignments/19-1-tsp/README.md)
- **Existing Julia Implementation**:
  - Graded PA: [dp_tsp.jl](../../Assignments/19-1-tsp/julia_orig/dp_tsp.jl), [src/common.jl](../../Assignments/19-1-tsp/julia_orig/src/common.jl)
  - Tests: [runtests.jl](../../Assignments/19-1-tsp/julia_orig/runtests.jl), [runtest_challenge.jl](../../Assignments/19-1-tsp/julia_orig/runtest_challenge.jl)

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
   - For the full mask ($`2^{24} - 1`$):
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
   - Rather than allocating a sparse array of size $2^{24} \times 24$ ($`\approx 1.6 \text{ GB}`$), group combinations of size $m$ using Gosper's hack or lexicographical combination generation.
   - Maintaining only layer $m-1$ and layer $m$ keeps maximum memory at $\binom{24}{12} \times 24 \times 4 \text{ bytes} \approx \mathbf{259 \text{ MB}}$.

---

## 5. Re-Implementation Blueprint

- See **[BLUEPRINT.md](BLUEPRINT.md)** for the Modern Julia and Rust (`std`-only) reference design sketches for this week.

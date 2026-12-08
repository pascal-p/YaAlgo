# Course 3 — Week 1: Greedy Algorithms, Job Scheduling & Prim's Minimum Spanning Tree

- **Course**: [Course 3 — Greedy Algorithms, Minimum Spanning Trees, and Dynamic Programming](../../README.md) (Stanford University / Coursera)
- **Instructor**: Prof. Tim Roughgarden
- **Assignments Hub**: [`Assignments/README.md`](../../Assignments/README.md)
- **Programming Assignments**: [Greedy Job Scheduling](../../Assignments/13-1-greedy-alg_scheduling/README.md) | [Prim's MST](../../Assignments/13-2-greedy-prim_mst/README.md)
- **Companion Module**: [Undirected Graph (`YAUG`)](../../Assignments/13-0-ungraph/README.md)
- **Personal Status**: Completed (Course 3 Final Grade: **99.50%**)
- **Local Course Notes**: `../notes.org` *(git-ignored)*
- **Canonical Test Cases**: [`beaunus/stanford-algs`](https://github.com/beaunus/stanford-algs)

---

## 1. Weekly Curriculum & Lecture Breakdown

Week 1 introduces the **Greedy Algorithm design paradigm**, proves optimality for weighted completion time job scheduling using exchange arguments, introduces the fundamental **Cut Property**, and implements **Prim's Minimum Spanning Tree (MST)** algorithm.

### Lecture Breakdown (16 Lectures)

| Video File | Subtitle Transcript | Topic / Lecture Title | Mathematical & Algorithmic Focus | Slides & In-Lecture Prompts |
|:---|:---|:---|:---|:---|
| `01.mp4` | `01.txt` | **Introduction to Greedy Algorithms** | Paradigm comparison: Divide & Conquer vs. Greedy vs. Dynamic Programming; local choices leading to global optima | `Algo3_slides/Part03/` |
| `02.mp4` | `02.txt` | **Application: Optimal Caching** | The offline page replacement problem; Belady's Farthest-in-the-Future algorithm optimality | `Algo3_slides/Part03/` |
| `03.mp4` | `03.txt` | **Problem Definition: Job Scheduling** | Minimizing sum of weighted completion times $`\sum_{j=1}^n w_j C_j`$; intuition for ordering jobs | `Algo3_slides/Part04/` |
| `04.mp4` | `04.txt` | **Developing a Greedy Criterion** | Weight preference (larger $w_j$) vs. Length preference (shorter $l_j$); comparing difference $(w - l)$ vs. ratio $(w / l)$ | `Algo3_slides/Part04/` |
| `05.mp4` | `05.txt` | **Proof of Correctness I** | Eliminating the difference score $(w - l)$ via counterexample: $`(w_1=3, l_1=5) \implies -2`$ vs $`(w_2=1, l_2=2) \implies -1`$ | `Algo3_slides/Part04/` |
| `06.mp4` | `06.txt` | **Proof of Correctness II** | Proof of ratio rule $(w/l)$ via adjacent exchange argument: swapping misordered adjacent jobs strictly improves objective | `Algo3_slides/Part04/` |
| `07.mp4` | `07.txt` | **MST Problem Definition** | Input: connected undirected graph $G=(V, E)$ with real edge costs; Output: spanning tree $T \subseteq E$ minimizing total cost $`\sum_{e \in T} c_e`$ | `Algo3_slides/Part05/` |
| `08.mp4` | `08.txt` | **Prim's Algorithm: Overview** | Grow tree from arbitrary seed vertex $s$; iteratively add cheapest edge crossing cut between visited $X$ and unvisited $V \setminus X$ | `Algo3_slides/Part05/` |
| `09.mp4` | `09.txt` | **Kruskal's Algorithm: Overview** | Alternative greedy strategy: sort all edges by cost ascending; insert edge into forest if it does not create a cycle | `Algo3_slides/Part05/` |
| `10.mp4` | `10.txt` | **The Cut Property: Statement** | A cut is a partition of $V$ into non-empty sets $(A, B)$; Cut Property: the cheapest edge crossing any cut $(A, B)$ must belong to the MST | `Algo3_slides/Part05/` |
| `11.mp4` | `11.txt` | **The Cut Property: Proof** | Exchange proof: assume tree $`T^*`$ omits min-cost crossing edge $`e^*`$; adding $`e^*`$ creates a cycle containing another crossing edge $e'$; replacing $e'$ with $`e^*`$ strictly decreases cost | `Algo3_slides/Part05/` |
| `12.mp4` | `12.txt` | **Correctness of Prim's Algorithm** | Every edge added by Prim crosses cut $(X, V \setminus X)$ and has minimum cost $\implies$ correct by Cut Property | `Algo3_slides/Part05/` |
| `13.mp4` | `13.txt` | **Prim's Algorithm: Heap Implementation** | Maintain unvisited vertices $v \in V \setminus X$ in min-heap keyed by $`\min_{u \in X} c_{uv}`$; $O(m \log n)$ overall running time | `Algo3_slides/Part05/` |
| `14.mp4` | `14.txt` | **Running Time Analysis** | $(n-1)$ `Extract-Min` operations ($O(n \log n)$) + $m$ edge relaxations (`Decrease-Key` in $O(m \log n)$) | `Algo3_slides/Part05/` |
| `15.mp4` | `15.txt` | **Edge Cost Invariants & Negative Weights** | Unlike Dijkstra, **negative edge weights are completely valid for MST**; adding constant $C$ to all edges preserves MST | `Algo3_slides/Part05/` |
| `16.mp4` | `16.txt` | **Summary of Greedy Algorithms** | Key takeaway: Greedy algorithms are fast and intuitive, but proofs of correctness (exchange argument or cut property) are mandatory | `Algo3_slides/Part05/` |

---

## 2. Local Course Resources *(git-ignored)*

- **Slide Decks**: `../Algo3_slides/Part03/`, `../Algo3_slides/Part04/`, `../Algo3_slides/Part05/`, `../Algorithm_Scheduling_to_Minimize_Maximum_Lateness.pdf`
- **Assignments & Problem Sets**: `2021-01-05 Programming Assignment #1 p1.png`, `2021-01-05 Programming Assignment #1_p2.png`, `Quiz_2020-12-12 Problem Set #1.1.png`, `Quiz_2020-12-12 Problem Set #1.2.png`, `2021-01-05 Problem Set w01_p1.png`, `2021-01-05 Problem Set w01_p2.png`

---

## 3. Programming Assignment #1: Job Scheduling & Prim's MST

- **Assignment Specs**: [13-1-greedy-alg_scheduling/README.md](../../Assignments/13-1-greedy-alg_scheduling/README.md) | [13-2-greedy-prim_mst/README.md](../../Assignments/13-2-greedy-prim_mst/README.md)
- **Existing Julia Implementation**:
  - Job Scheduling: [job-scheduler.jl](../../Assignments/13-1-greedy-alg_scheduling/julia_orig/job-scheduler.jl), [runtests.jl](../../Assignments/13-1-greedy-alg_scheduling/julia_orig/runtests.jl), [runtests-challenge-job-scheduling.jl](../../Assignments/13-1-greedy-alg_scheduling/julia_orig/runtests-challenge-job-scheduling.jl)
  - Prim's MST: [ug_prim.jl](../../Assignments/13-2-greedy-prim_mst/julia_orig/ug_prim.jl), [ug_prim_pq.jl](../../Assignments/13-2-greedy-prim_mst/julia_orig/ug_prim_pq.jl), [runtests_prim_heap.jl](../../Assignments/13-2-greedy-prim_mst/julia_orig/runtests_prim_heap.jl), [runtests_prim_pq.jl](../../Assignments/13-2-greedy-prim_mst/julia_orig/runtests_prim_pq.jl), [runtests_prim_vanilla.jl](../../Assignments/13-2-greedy-prim_mst/julia_orig/runtests_prim_vanilla.jl)
  - Supporting Module: [13-0-ungraph](../../Assignments/13-0-ungraph/README.md) (`YAUG`)

### 3.1 Problem 1 & 2: Greedy Job Scheduling
Download `jobs.txt`, which contains 10,000 jobs. Each line has `[weight] [length]`.
Compute the sum of weighted completion times $`\sum_{j=1}^{10000} w_j C_j`$:
1. **Rule 1 (Difference $`w_j - l_j`$)**:
   - Order jobs in decreasing order of $`(w_j - l_j)`$.
   - **Tie-breaker**: If $`(w_i - l_i) = (w_j - l_j)`$, schedule the job with larger weight $w$ first.
   - **Verified Answer**: **`69119377652`**
2. **Rule 2 (Ratio $`w_j / l_j`$)**:
   - Order jobs in decreasing order of ratio $`(w_j / l_j)`$.
   - **Verified Answer**: **`67311454237`**

*(Note: Difference score produces a suboptimal total completion time compared to the optimal ratio score).*

### 3.2 Problem 3: Prim's Minimum Spanning Tree
Download `edges.txt`, which contains an undirected graph with:
- **500 vertices** (labeled 1 to 500).
- **2,184 edges** (each line: `[node1] [node2] [cost]`; costs can be negative!).
Compute the total overall cost of the Minimum Spanning Tree:

$$\text{Total MST Cost} = \sum_{e \in T} c_e$$

- **Verified Answer**: **`-3612829`**

*(Submitted and verified with 100% autograder score on Coursera).*

---

## 4. Personal Notes & Technical Hurdles (from `notes.org`)

1. **64-Bit Completion Time Accumulator**:
   - $`\sum w_j C_j \approx 6.9 \times 10^{10} > 2^{31}-1`$. The running completion time $C_j$ and the cumulative sum must be stored in 64-bit integers (`Int64` in Julia, `i64` in Rust).
2. **Negative Edge Weights in MST**:
   - Unlike Dijkstra's shortest path algorithm, Prim's algorithm **handles negative edge weights correctly without modification**, because adding or subtracting a constant $M$ to all edges changes the cost of every spanning tree by exactly $(n-1) M$, preserving the identity of the minimum-cost tree.
3. **Heap Debugging & `input_random_18_100.txt`**:
   - As documented in `notes.org`, test runs on random graphs exposed subtle heap key-update issues when using custom priority queues. Using lazy deletion with `(cost, node)` pairs avoided all key-invalidation bugs.

---

## 5. Re-Implementation Blueprint

- See **[BLUEPRINT.md](BLUEPRINT.md)** for the Modern Julia and Rust (`std`-only) reference design sketches for this week.

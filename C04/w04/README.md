# Course 4 — Week 4: The 2-SAT Problem, Local Search & Course Epilogue

- **Course**: [Course 4 — Shortest Paths Revisited, NP-Complete Problems and What To Do About Them](../../README.md) (Stanford University / Coursera)
- **Instructor**: Prof. Tim Roughgarden
- **Assignments Hub**: [`Assignments/README.md`](../../Assignments/README.md)
- **Programming Assignments**: [2-SAT (Kosaraju SCC)](../../Assignments/21-1-2-sat/README.md) | [2-SAT (Papadimitriou Local Search)](../../Assignments/21-2-2-sat/README.md)
- **Personal Status**: Completed (Course 4 Final Grade: **98.00%**; Specialization Completed Jan 2021)
- **Local Course Notes**: `../notes.org` *(git-ignored)*
- **Canonical Test Cases**: [`beaunus/stanford-algs`](https://github.com/beaunus/stanford-algs)

---

## 1. Weekly Curriculum & Lecture Breakdown

Week 4 investigates **Local Search** algorithms (Maximum Cut), solves the **2-SAT Problem** via both Papadimitriou's randomized random walk algorithm and the linear-time **Implication Graph Strongly Connected Components (SCC)** reduction, and synthesizes the entire 16-week Algorithms Specialization.

### Lecture Breakdown (11 Lectures)

| Video File | Subtitle Transcript | Topic / Lecture Title | Mathematical & Algorithmic Focus | Slides & In-Lecture Prompts |
|:---|:---|:---|:---|:---|
| `01.mp4` | `01.txt` | **Local Search: Introduction** | Neighbor topologies in state space; greedy steepest-ascent / local hill-climbing; Maximum Cut problem | `Algo4_slides/Part 19/` |
| `02.mp4` | `02.txt` | **Maximum Cut: Local Search** | Flipping a vertex that improves cut value; termination in finite steps; guaranteed 0.5-approximation to global maximum cut | `Algo4_slides/Part 19/` |
| `03.mp4` | `03.txt` | **The 2-SAT Problem: Formulation** | Boolean Satisfiability with clauses of size 2 $(\alpha \lor \beta)$; contrasting NP-complete 3-SAT with polynomial-time 2-SAT | `Algo4_slides/Part 19/` |
| `04.mp4` | `04.txt` | **Papadimitriou's Algorithm** | Christos Papadimitriou 1991 randomized algorithm: pick an unsatisfied clause, flip a randomly chosen variable, repeat for $2n^2$ steps | `Algo4_slides/Part 19/` |
| `05.mp4` | `05.txt` | **Random Walk Analysis** | Reduction to 1D asymmetric random walk on a line (Gambler's Ruin); step towards truth assignment with probability $\ge 0.5$ | `Algo4_slides/Part 19/` |
| `06.mp4` | `06.txt` | **Papadimitriou: Correctness Proof** | Expected steps to reach absorbing boundary at distance $n$ is $n^2$; Markov's inequality ensures success probability $\ge 1 - 1/n$ | `Algo4_slides/Part 19/` |
| `07.mp4` | `07.txt` | **Implication Graph & SCC Approach** | Aspvall-Plass-Tarjan 1979 algorithm: clause $(\alpha \lor \beta) \equiv (\neg \alpha \implies \beta) \land (\neg \beta \implies \alpha)$; linear-time $O(n + m)$ SCC test | `Algo4_slides/Part 19/` |
| `08.mp4` | `08.txt` | **Reductions & Problem Equivalence** | How reductions reveal hidden equivalence between seemingly unrelated problem domains | `Algo4_slides/Part 20/` |
| `09.mp4` | `09.txt` | **Stable Matching (Gale-Shapley)** | Deferred acceptance algorithm; matching $n$ doctors to $n$ hospitals; existence of stable matchings | `Algo4_slides/Part 20/` |
| `10.mp4` | `10.txt` | **Landscape of Complexity** | P, NP, co-NP, PSPACE, EXPTIME; polynomial hierarchy; the big picture of theoretical computer science | `Algo4_slides/Part 20/` |
| `11.mp4` | `11.txt` | **Specialization Epilogue** | Four core algorithms design paradigms: Divide & Conquer, Graph Search, Greedy, Dynamic Programming | `Algo4_slides/Part 20/` |

---

## 2. Local Course Resources *(git-ignored)*

- **Slide Decks**: `../Algo4_slides/Part 19/`, `../Algo4_slides/Part 20/`
- **Assignments, Problem Sets & Certificate**: `2021-01-05 Programming Assignment w04.png`, `2021-01-03 Programming Assignment #4.png`, `2021-01-05 Problem Set #4.png`, `2021-01-05 Problem Set w04_p1.png`, `2021-01-05 Problem Set w04_p2.png`, `../../admin/2021-01-05 Certificate for C04 - Shortest Paths Revisited, NP-Complete Problems and What To Do About Them.pdf`

---

## 3. Programming Assignment #4: The 2-SAT Problem

- **Assignment Specs**: [21-1-2-sat/README.md](../../Assignments/21-1-2-sat/README.md) | [21-2-2-sat/README.md](../../Assignments/21-2-2-sat/README.md)
- **Existing Julia Implementation**:
  - SCC Approach: [scc_2sat.jl](../../Assignments/21-1-2-sat/julia_orig/scc_2sat.jl), [runtests.jl](../../Assignments/21-1-2-sat/julia_orig/runtests.jl), [runtests_challenges.jl](../../Assignments/21-1-2-sat/julia_orig/runtests_challenges.jl)
  - Local Search Approach: [ls_2sat.jl](../../Assignments/21-2-2-sat/julia_orig/ls_2sat.jl), [runtests.jl](../../Assignments/21-2-2-sat/julia_orig/runtests.jl), [runtests_challenges.jl](../../Assignments/21-2-2-sat/julia_orig/runtests_challenges.jl)

### 3.1 Problem Specification
Download 6 benchmark instances of 2-SAT:
- `2sat1.txt`, `2sat2.txt`, `2sat3.txt`, `2sat4.txt`, `2sat5.txt`, `2sat6.txt`
- Format:
  - Line 1: number of variables and clauses $N$.
  - Remaining lines: two non-zero integers $x$ and $y$ representing clause $(x \lor y)$. Positive integer $k$ represents literal $x_k$; negative integer $-k$ represents negated literal $\neg x_k$.

Determine whether each formula is **satisfiable** (output `1`) or **unsatisfiable** (output `0`).
Output a 6-character string of 1s and 0s.

### 3.2 The Implication Graph SCC Algorithm (Aspvall, Plass & Tarjan 1979)
While Papadimitriou's randomized algorithm is conceptually brilliant, on instances with up to 1,000,000 clauses, running $2n^2$ iterations is slow.
The **Implication Graph SCC reduction** runs in **strictly linear time $O(n + m)$**:

1. **Graph Construction**:
   - For each variable $x_i$, allocate two vertices: positive literal $x_i$ and negated literal $\neg x_i$. (Total vertices $2N$).
   - A 2-SAT clause $(\alpha \lor \beta)$ is logically equivalent to two conditional implications:
     $$(\neg \alpha \implies \beta) \quad \text{and} \quad (\neg \beta \implies \alpha)$$
   - Add directed edges $(\neg \alpha \to \beta)$ and $(\neg \beta \to \alpha)$ to the digraph.
2. **Kosaraju-Sharir Two-Pass DFS**:
   - Run Kosaraju's algorithm on the $2N$-vertex digraph to compute the component ID `scc_id[v]` for every literal.
3. **Satisfiability Criterion**:
   - **Theorem**: A 2-SAT formula is satisfiable if and only if **no variable $x_i$ lies in the same strongly connected component as its negation $\neg x_i$**:
     $$\text{Satisfiable} \iff \forall i \in \{1, \dots, N\}, \quad \text{scc\_id}(x_i) \neq \text{scc\_id}(\neg x_i)$$
   - *Proof*: If $`x_i \rightsquigarrow \neg x_i`$ and $`\neg x_i \rightsquigarrow x_i`$, then $`x_i \iff \neg x_i`$, a logical contradiction. Conversely, if no such cycle exists, a valid truth assignment can be read directly from the reverse topological ordering of SCCs.

### 3.3 Target Solution / Verified Results

| Instance File | Clauses | Satisfiable? | Verified Answer |
|:---|:---:|:---:|:---:|
| `2sat1.txt` | 100,000 | **YES** | `1` |
| `2sat2.txt` | 200,000 | **NO** | `0` |
| `2sat3.txt` | 400,000 | **YES** | `1` |
| `2sat4.txt` | 600,000 | **YES** | `1` |
| `2sat5.txt` | 800,000 | **NO** | `0` |
| `2sat6.txt` | 1,000,000 | **NO** | `0` |

$$\text{Final 6-Character Binary String} = \mathbf{101100}$$

*(Submitted and verified with 100% autograder score on Coursera).*

---

## 4. Personal Notes & Technical Hurdles (from `notes.org`)

As recorded in `notes.org`:
- *I have been working on implementing the SCC approach to solving programming assignment #4, the 2-sat problem.*
- Literal indexing conversion:
  - Map variable $k \in [1, N]$:
    - Positive literal $x_k \implies 2k - 1$
    - Negated literal $\neg x_k \implies 2k$
  - Negation operator on index $idx$:
    - $\text{neg}(idx) = idx \text{ is odd ? } idx + 1 : idx - 1$.
- Because instances have up to $1,000,000$ variables ($2,000,000$ vertices), recursive DFS runs into the exact same stack-overflow issue encountered in Course 2 Week 1. The iterative DFS implementation with an explicit `Vector{Int32}` / `Vec<u32>` stack solves all 6 instances in **under 3 seconds combined**!

---

## 5. Re-Implementation Blueprint

- See **[BLUEPRINT.md](BLUEPRINT.md)** for the Modern Julia and Rust (`std`-only) reference design sketches for this week.

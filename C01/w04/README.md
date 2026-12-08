# Course 1 — Week 4: Linear-Time Selection, Graphs & Karger's Contraction Algorithm

- **Course**: [Course 1 — Divide and Conquer, Sorting and Searching, and Randomized Algorithms](../../README.md) (Stanford University / Coursera)
- **Instructor**: Prof. Tim Roughgarden
- **Assignments Hub**: [`Assignments/README.md`](../../Assignments/README.md)
- **Programming Assignment**: [Karger's Graph Min-Cut](../../Assignments/05-graph-mincut/README.md) | Companion: [RSelect & DSelect](../../Assignments/04-selection/README.md)
- **Personal Status**: Completed (Course 1 Final Grade: **97.00%**)
- **Local Course Notes**: `../notes.org` *(git-ignored)*
- **Canonical Test Cases**: [`beaunus/stanford-algs`](https://github.com/beaunus/stanford-algs)

---

## 1. Weekly Curriculum & Lecture Breakdown

Week 4 covers two topics: **Linear-Time Selection** (both randomized RSelect and the deterministic median-of-medians DSelect algorithm) and **Karger's Randomized Contraction Algorithm** for computing the Minimum Cut of an undirected graph.

### Part 1: Linear-Time Selection & Lower Bounds (6 Lectures)

| Video File | Subtitle Transcript | Topic / Lecture Title | Mathematical & Algorithmic Focus | Slides & In-Lecture Prompts |
|:---|:---|:---|:---|:---|
| `01.mp4` | `01.txt` | **Randomized Selection - Algorithm** | Computing $i$-th order statistic (e.g. median) in $O(n)$ expected time; partitioning and recursing on only one side | `Algo1_slides/Part08/slides_algo-select-ralgorithm_typed.pdf` |
| `02.mp4` | `02.txt` | **Randomized Selection - Analysis** | Geometric progression of subproblem sizes; 50-50 coin-flip progress phases $\implies \mathbb{E}[T(n)] \le c n \sum (3/4)^j \le 4 c n = O(n)$ | `Algo1_slides/Part08/slides_algo-select-ranalysis_typed.pdf` |
| `03.mp4` | `03.txt` | **Deterministic Selection - Algorithm** | The BFPRT "Median-of-Medians" 1973 algorithm: group into $\lceil n/5 \rceil$ 5-element blocks, find medians, recurse on medians | `Algo1_slides/Part08/slides_algo-select-dalgorithm_typed.pdf`, `03_01.png` |
| `04.mp4` | `04.txt` | **Deterministic Selection - Analysis I** | Visual grid of 5-element columns; guarantee that pivot $p$ is larger than at least $\approx 30\%$ and smaller than at least $\approx 30\%$ of elements | `Algo1_slides/Part08/slides_algo-select-danalysis_typed.pdf`, `04_01.png` |
| `05.mp4` | `05.txt` | **Deterministic Selection - Analysis II** | Solving recurrence $T(n) \le T(n/5) + T(7n/10) + O(n)$; since $1/5 + 7/10 = 9/10 < 1$, total work forms decreasing geometric sum $\implies O(n)$ | `Algo1_slides/Part08/slides_algo-select-danalysis_typed.pdf` |
| `06.mp4` | `06.txt` | **$\Omega(n \log n)$ Lower Bound for Sorting** | Information-theoretic lower bound: decision tree with $n!$ leaves must have height $h \ge \log_2(n!) = \Omega(n \log n)$ comparisons | `Algo1_slides/Part08/slides_algo-select-sortinglb_typed.pdf` |

### Part 2: Graphs, Cuts & Karger's Contraction Algorithm (5 Lectures)

| Video File | Subtitle Transcript | Topic / Lecture Title | Mathematical & Algorithmic Focus | Slides & In-Lecture Prompts |
|:---|:---|:---|:---|:---|
| `07.mp4` | `07.txt` | **Graphs and Minimum Cuts** | Cut $(A, B)$ of graph $G=(V, E)$; min-cut problem: minimize crossing edges; network reliability and clustering applications | `Algo1_slides/Part09/slides_01_algo-karger-overview_typed.pdf` |
| `08.mp4` | `08.txt` | **Graph Representations** | Adjacency matrix ($O(n^2)$ space) vs. Adjacency list ($O(n + m)$ space) vs. Edge list; vertex degree sums to $2m$ | `Algo1_slides/Part09/slides_02_algo-karger-representations_typed.pdf`, `08_01.png`–`08_04.png` |
| `09.mp4` | `09.txt` | **Random Contraction Algorithm** | David Karger's 1993 algorithm: repeatedly pick a uniform random edge, contract endpoints into super-node, eliminate self-loops until 2 vertices remain | `Algo1_slides/Part09/slides_03_algo-karger-algorithm_typed.pdf` |
| `10.mp4` | `10.txt` | **Analysis of Contraction Algorithm** | Degree of every vertex $\ge k \implies m \ge kn/2$; $\Pr[\text{contract min-cut edge}] \le 2/n$; telescoping product shows success probability $\ge \frac{2}{n(n-1)} = \frac{1}{\binom{n}{2}}$ | `Algo1_slides/Part09/slides_04_algo-karger-analysis_typed.pdf`, `10_01.png` |
| `11.mp4` | `11.txt` | **Counting Minimum Cuts** | An $n$-vertex graph has at most $\binom{n}{2}$ distinct minimum cuts (achieved by simple cycle $C_n$) | `Algo1_slides/Part09/slides_05_algo-karger-counting_typed.pdf` |

---

## 2. Local Course Resources *(git-ignored)*

- **Slide Decks**: `../Algo1_slides/Part08/`, `../Algo1_slides/Part09/`
- **Assignments & Problem Sets**: `2021-01-11 Programming Assignment #4.png`, `2020-11-27 Programming Assignment #4.png`, `2021-01-11 Problem Set #4_p1_96p.png`, `2021-01-11 Problem Set #4_p2_96p.png`, `2021-01-11 Problem Set #4_p3_96p.png`, `2021-01-12 Problem Set #2_p1_100p.png`

---

## 3. Programming Assignment #4: Karger's Minimum Cut Algorithm

- **Assignment Spec**: [05-graph-mincut/README.md](../../Assignments/05-graph-mincut/README.md)
- **Existing Julia Implementation**:
  - Graded PA: [src/karger_mincut.jl](../../Assignments/05-graph-mincut/julia_orig/src/karger_mincut.jl) | Runner/Tests: [runtests.jl](../../Assignments/05-graph-mincut/julia_orig/runtests.jl), [runtest-files.jl](../../Assignments/05-graph-mincut/julia_orig/runtest-files.jl), [runtest-challenge.jl](../../Assignments/05-graph-mincut/julia_orig/runtest-challenge.jl)
  - Companion Module: [04-selection/README.md](../../Assignments/04-selection/README.md) ([src/rselect.jl](../../Assignments/04-selection/julia_orig/src/rselect.jl), [src/dselect.jl](../../Assignments/04-selection/julia_orig/src/dselect.jl), [runtests-rselect.jl](../../Assignments/04-selection/julia_orig/runtests-rselect.jl), [runtests-dselect.jl](../../Assignments/04-selection/julia_orig/runtests-dselect.jl))

### 3.1 Problem Specification
Download `kargerMinCut.txt`, which contains the adjacency list representation of a simple undirected graph with 200 vertices labeled 1 to 200.
Each line begins with a vertex label, followed by the labels of all adjacent vertices separated by tabs.
Implement Karger's randomized contraction algorithm, run it across multiple independent trials, and report the **minimum cut** found across all trials.

### 3.2 Mathematical Formulation & Success Amplification
1. Let $(A, B)$ be a minimum cut with crossing edge count $k$.
2. In a single contraction step with $n$ vertices remaining, since the minimum cut is $k$, the degree of every super-vertex is at least $k$, so the total number of remaining edges $m \ge \frac{nk}{2}$.
3. The probability that a uniformly chosen random edge belongs to the crossing cut is:
   $$\Pr[\text{pick crossing edge}] = \frac{k}{m} \le \frac{k}{nk/2} = \frac{2}{n}$$
4. The probability that the min-cut survives all $n-2$ successive contractions is:
   $$\prod_{i=0}^{n-3} \left(1 - \frac{2}{n-i}\right) = \frac{n-2}{n} \cdot \frac{n-3}{n-1} \cdot \frac{n-4}{n-2} \cdots \frac{2}{4} \cdot \frac{1}{3} = \frac{2}{n(n-1)} = \frac{1}{\binom{n}{2}}$$
5. **Amplification by Repetition**:
   - Running $T$ independent trials gives probability of failing in all trials $\le (1 - p)^T \le e^{-pT}$.
   - Setting $T = N^2 \ln N$: for $N=200$, $\binom{200}{2} = 19,900$. Running between 500 and 2,000 trials is practically sufficient to discover the true minimum cut with high confidence.

### 3.3 Target Solution / Verified Result
$$\text{Global Minimum Cut} = \mathbf{17}$$

*(Verified and submitted with 100% autograder score on Coursera).*

---

## 4. Personal Notes & Problem Set Derivations (from `notes.org`)

### 4.1 Independent Trial Sizing Formula
- If a randomized algorithm succeeds with probability $p$, how many trials $T$ are needed to succeed with probability at least $1 - \epsilon$?
  $$1 - (1 - p)^T \ge 1 - \epsilon \iff (1 - p)^T \le \epsilon \iff T \ln(1 - p) \le \ln \epsilon \iff T \ge \frac{\ln \epsilon}{\ln(1 - p)}$$
  *(Since both $\ln \epsilon < 0$ and $\ln(1-p) < 0$, dividing reverses the inequality).*

### 4.2 Karger Contraction Implementation Approaches
1. **Adjacency List Rewriting**: Naively rebuild the graph after each edge contraction (merging vertex lists and filtering out self-loops).
2. **Disjoint-Set Union-Find (UF)**:
   - Extract the complete list of unique undirected edges $E$.
   - Maintain a Disjoint-Set Union structure initialized with $V$ sets.
   - Uniformly shuffle or randomly sample edges: if endpoints $u$ and $v$ belong to different sets, union them until only 2 disjoint components remain.
   - Count how many original edges connect vertices across the two components.
   - **Advantage**: Fast $O(m \alpha(n))$ per trial without memory reallocation.

---

## 5. Re-Implementation Blueprint

- See **[BLUEPRINT.md](BLUEPRINT.md)** for the Modern Julia and Rust (`std`-only) reference design sketches for this week.

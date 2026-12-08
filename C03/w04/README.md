# Course 3 — Week 4: Advanced Dynamic Programming (Knapsack, Sequence Alignment & Optimal BST)

- **Course**: [Course 3 — Greedy Algorithms, Minimum Spanning Trees, and Dynamic Programming](../../README.md) (Stanford University / Coursera)
- **Instructor**: Prof. Tim Roughgarden
- **Assignments Hub**: [`Assignments/README.md`](../../Assignments/README.md)
- **Programming Assignment**: [0/1 Knapsack (Small & Big)](../../Assignments/16-1-dp-knapsack/README.md)
- **Companion Modules**: [Sequence Alignment](../../Assignments/16-2-dp-seq-align/README.md), [Optimal BST](../../Assignments/17-dp-opt-bst/README.md)
- **Personal Status**: Completed (Course 3 Final Grade: **99.50%**)
- **Local Course Notes**: `../notes.org` *(git-ignored)*
- **Canonical Test Cases**: [`beaunus/stanford-algs`](https://github.com/beaunus/stanford-algs)

---

## 1. Weekly Curriculum & Lecture Breakdown

Week 4 investigates three classical Dynamic Programming algorithms: the **0/1 Knapsack Problem** (with large-scale space optimization), the **Needleman-Wunsch Sequence Alignment** algorithm (bioinformatics), and **Optimal Binary Search Trees (OBST)**.

### Lecture Breakdown (10 Lectures)

| Video File | Subtitle Transcript | Topic / Lecture Title | Mathematical & Algorithmic Focus | Slides & In-Lecture Prompts |
|:---|:---|:---|:---|:---|
| `01.mp4` | `01.txt` | **The Knapsack Algorithm** | 2D Dynamic Programming table $V[i, c]$; item $`(v_i, w_i)`$; recurrence $`V[i, c] = \max(V[i-1, c], V[i-1, c - w_i] + v_i)`$ | `Algo3_slides/Part11/` |
| `02.mp4` | `02.txt` | **Knapsack: Example & Running Time** | Table construction trace; running time $O(n W)$ is pseudo-polynomial (polynomial in numeric value of $W$, exponential in bit-length $\log W$) | `Algo3_slides/Part11/` |
| `03.mp4` | `03.txt` | **Sequence Alignment: Problem Definition** | String similarity metric; aligning strings $X$ (length $m$) and $Y$ (length $n$); gap penalty $\alpha_{gap}$, character mismatch penalty $\alpha_{xy}$ | `Algo3_slides/Part12/` |
| `04.mp4` | `04.txt` | **Sequence Alignment: Algorithm** | Needleman-Wunsch 2D DP: $`A[i, j] = \min(A[i-1, j-1] + \alpha_{x_i y_j}, A[i-1, j] + \alpha_{gap}, A[i, j-1] + \alpha_{gap})`$; $O(mn)$ time | `Algo3_slides/Part12/` |
| `05.mp4` | `05.txt` | **Optimal BST: Motivation & Definition** | Static search tree with search frequencies $`p_1, \dots, p_n`$; minimizing weighted search cost $`\sum p_i (1 + \text{depth}(k_i))`$ | `Algo3_slides/Part13/` |
| `06.mp4` | `06.txt` | **Optimal BST: Subproblems & Recurrence** | Choosing root key $r \in [i, j]$; left subtree $[i, r-1]$, right subtree $[r+1, j]$; recurrence $`C[i, j] = \sum_{k=i}^j p_k + \min_{r=i}^j (C[i, r-1] + C[r+1, j])`$ | `Algo3_slides/Part13/` |
| `07.mp4` | `07.txt` | **Optimal BST: Algorithm & Analysis** | Evaluating subproblems by increasing interval length $s = j - i$; total subproblems $O(n^2)$, work per subproblem $O(n) \implies O(n^3)$ | `Algo3_slides/Part13/` |
| `08.mp4` | `08.txt` | **Optimal BST: Knuth's Optimization [Note]** | Donald Knuth's speedup: root index is monotonic $r(i, j-1) \le r(i, j) \le r(i+1, j)$, reducing time to $O(n^2)$ | `Algo3_slides/Part13/` |
| `09.mp4` | `09.txt` | **Recap & Taxonomy of Dynamic Programming** | Patterns of subproblems: prefix/suffix ($O(n)$ subproblems), intervals ($O(n^2)$ subproblems), subsets ($O(2^n)$ subproblems) | `Algo3_slides/Part13/` |
| `10.mp4` | `10.txt` | **Course Review & Wrap-up** | Synthesis of Greedy Algorithms, Minimum Spanning Trees, and Dynamic Programming | `Algo3_slides/Part13/` |

---

## 2. Local Course Resources *(git-ignored)*

- **Slide Decks**: `../Algo3_slides/Part11/`, `../Algo3_slides/Part12/`, `../Algo3_slides/Part13/`
- **Assignments, Problem Sets & Final Exam**: `2021-01-11 Programming Assignment #4.png`, `2020-12-11 Programming Assignment #4.1.png`, `2020-12-11 Programming Assignment #4.2.png`, `2021-01-12 Problem Set #4_p1_100p.png`, `2021-01-12 Problem Set #4_p2_100p.png`, `../2021-01-12 Final Exam_p1_100p.png`–`p4_100p.png`

---

## 3. Programming Assignment #4: The Knapsack Problem

- **Assignment Spec**: [16-1-dp-knapsack/README.md](../../Assignments/16-1-dp-knapsack/README.md)
- **Existing Julia Implementation**:
  - Graded PA: [knapsack_dp.jl](../../Assignments/16-1-dp-knapsack/julia_orig/knapsack_dp.jl) | Tests: [runtests.jl](../../Assignments/16-1-dp-knapsack/julia_orig/runtests.jl), [runtest_challenges.jl](../../Assignments/16-1-dp-knapsack/julia_orig/runtest_challenges.jl), [runtests_perf.jl](../../Assignments/16-1-dp-knapsack/julia_orig/runtests_perf.jl)
  - Companion Modules: [16-2-dp-seq-align](../../Assignments/16-2-dp-seq-align/README.md) ([nw_dp.jl](../../Assignments/16-2-dp-seq-align/julia_orig/nw_dp.jl)), [17-dp-opt-bst](../../Assignments/17-dp-opt-bst/README.md) ([opt_bst_dp.jl](../../Assignments/17-dp-opt-bst/julia_orig/opt_bst_dp.jl))

### 3.1 Problem 1: Small Knapsack
Download `knapsack_description.txt` / `knapsack1.txt`:
- Capacity: $W = 10,000$
- Number of items: $N = 100$
- Each line: `[value] [weight]`
- **Verified Answer**: **`2493893`**

### 3.2 Problem 2: Big Knapsack (The 32 GB Memory Challenge)
Download `knapsack_big.txt`:
- Capacity: $W = 2,000,000$
- Number of items: $N = 2,000$
- **Verified Answer**: **`4243395`**

### 3.3 Critical Architectural Challenge: Memory Optimization ($O(W)$ Space)
A standard 2D dynamic programming table of size $N \times W$ contains:
$$2,000 \times 2,000,000 = 4,000,000,000 \text{ entries}$$

At 8 bytes per 64-bit integer, a 2D table requires **32 Gigabytes of RAM**, triggering an Out-Of-Memory (OOM) crash on most standard machines.

#### The 1D Backward-Rolling Buffer Pattern
Since the computation for item $i$ depends exclusively on values from item $i-1$, we compress the state into a **single 1D array of size $W + 1$**:
1. Allocate `dp` of size $W + 1$ initialized to 0 (memory: $2,000,001 \times 8 \text{ bytes} \approx \mathbf{16 \text{ MB}}$!).
2. For each item with value $v$ and weight $w$:
   - Iterate capacity $c$ **backwards** from $W$ down to $w$:
     $$\text{dp}[c] = \max(\text{dp}[c], \text{dp}[c - w] + v)$$
   - *Why backwards?* Iterating backwards ensures that $\text{dp}[c - w]$ represents the solution from item $i-1$ (before item $i$ was considered), preventing the same item from being incorporated multiple times!
3. The answer is simply `dp[W]`.
4. Runtime: $2000 \times 2,000,000 = 4 \times 10^9$ inner loop operations $\implies$ **computes in 1–2 seconds!**

---

## 4. Personal Notes & Final Exam Derivations (from `notes.org`)

1. **Optimal BST Recurrence with Interval Offsets**:
   - As documented in `notes.org`, calculating the prefix sums of search probabilities $`P[i, j] = \sum_{k=i}^j p_k`$ in $O(1)$ time via a 1D cumulative sum array $S[k]$ accelerates the inner loop:
     $$P[i, j] = S[j] - S[i - 1]$$
2. **Final Exam Q9 Review**:
   - String alignment problem variations: longest common subsequence (LCS) is a special case of sequence alignment where matches have weight 0, and mismatches/gaps have positive penalty.

---

## 5. Re-Implementation Blueprint

- See **[BLUEPRINT.md](BLUEPRINT.md)** for the Modern Julia and Rust (`std`-only) reference design sketches for this week.

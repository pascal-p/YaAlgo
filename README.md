# Stanford University — Algorithms Specialization (Courses 1–4)

- **Platform**: Coursera — Stanford University ([Algorithms Specialization](https://www.coursera.org/specializations/algorithms))
- **Instructor**: Prof. Tim Roughgarden ([*Algorithms Illuminated*, Parts 1–4](http://www.algorithmsilluminated.org/))
- **Completion Timeline**: October 2020 – January 2021 (Final Grades: C01 **97.00%**, C02 **98.00%**, C03 **99.50%**, C04 **98.00%**)
- **Programming Assignments Hub**: **[`Assignments/README.md`](Assignments/README.md)** — consolidated specifications, 38 Julia project folders (16/16 graded PAs at 100% + 22 companion data structures & optional algorithms), completion tracker, and algorithmic topic index.
- **Julia Mastery Notes**: **[`julia-notes/README.md`](julia-notes/README.md)** — dual Markdown & offline interactive HTML learning units, flashcards, retrieval quizzes, and living idiomatic Julia glossary.
- **Canonical Test Suite**: [`beaunus/stanford-algs`](https://github.com/beaunus/stanford-algs)
- **Next Engineering Goal**: Clean-room re-implementation of all 16 programming assignments and shared foundation modules in both **modern, idiomatic Julia** and **Rust (`std`-only)**.

> *Note: Course media (`.mp4`), lecture transcripts (`.txt`), slide decks (`.pdf`), quizzes/certificates (`.png`, `.pdf` in `admin/` and `resources/`), large challenge inputs, and personal `.org` notes are kept locally via `.gitignore` and referenced below as plain filenames (`` `...` ``) rather than links.*

---

## 1. Repository Architecture

```text
Stanford_Algos/
├── README.md                        # Master Specialization Index & Dual Re-Implementation Blueprint (this file)
├── .gitignore                       # Excludes private media, admin/, resources/, notes.org & oversized test inputs
├── C01/                             # Course 1: Divide and Conquer, Sorting and Searching, and Randomized Algorithms
│   ├── Algo1_slides/                # Local slide decks (Part01–Part09, git-ignored)
│   ├── notes.org                    # Personal course notes & exam reviews (git-ignored)
│   └── w01/ .. w04/                 # Weekly guides (README.md, BLUEPRINT.md) + local lectures/quizzes (git-ignored)
├── C02/                             # Course 2: Graph Search, Shortest Paths, and Data Structures
│   ├── Algo2_slides/                # Local slide decks (Part10–Part16, git-ignored)
│   ├── notes.org                    # Personal course notes (git-ignored)
│   └── w01/ .. w04/                 # Weekly guides (README.md, BLUEPRINT.md) + local lectures/quizzes (git-ignored)
├── C03/                             # Course 3: Greedy Algorithms, Minimum Spanning Trees, and Dynamic Programming
│   ├── Algo3_slides/                # Local slide decks (Part01–Part13, git-ignored)
│   ├── notes.org                    # Personal course notes & test logs (git-ignored)
│   └── w01/ .. w04/                 # Weekly guides (README.md, BLUEPRINT.md) + local lectures/quizzes (git-ignored)
├── C04/                             # Course 4: Shortest Paths Revisited, NP-Complete Problems and What To Do About Them
│   ├── Algo4_slides/                # Local slide decks (Part 14–Part 20, git-ignored)
│   ├── notes.org                    # Personal course notes & test logs (git-ignored)
│   └── w01/ .. w04/                 # Weekly guides (README.md, BLUEPRINT.md) + local lectures/quizzes (git-ignored)
├── Assignments/                     # All Julia implementations (38 projects: 01-* .. 21-*) + Project.toml
│   ├── README.md                    # Master Assignments Index, Summaries, Julia Inventory & Topic Index
│   └── 01-karatsuba-int-mult/ .. 21-2-2-sat/  # Per-project README.md, .jl source, runtests*.jl & testfiles/
├── julia-notes/                     # Modern Julia mastery units (.md + offline .html), glossary & check_notes.jl
├── admin/                           # Local certificates & Coursera progress captures (git-ignored)
└── resources/                       # Local compiled problem sets & final exam PDFs (git-ignored)
```

---

## 2. Specialization Curriculum Mapping

> For full assignment summaries, Julia source file links, supporting data structure modules, completion status, and topic lookup, see **[`Assignments/README.md`](Assignments/README.md)**.

### 2.1 Course 1 (`C01/`): Divide and Conquer, Sorting and Searching, and Randomized Algorithms

| Week | Weekly Guide | Lecture Modules & Slide Decks | Programming Assignment(s) | Companion Modules |
| :---: | :--- | :--- | :--- | :--- |
| **w01** | **[C01 — Week 1](C01/w01/README.md)** | • Introduction & MergeSort (`Algo1_slides/Part01/`)<br>• Asymptotic Analysis (`Algo1_slides/Part02/`) | **[Karatsuba Integer Multiplication](Assignments/01-karatsuba-int-mult/README.md)** | [MergeSort](Assignments/01-merge-sort/README.md) |
| **w02** | **[C01 — Week 2](C01/w02/README.md)** | • Divide & Conquer Algorithms (`Algo1_slides/Part03/`)<br>• Master Method (`Algo1_slides/Part04/`) | **[Counting Inversions](Assignments/02-counting-inversions/README.md)** | [Strassen Matrix Mul](Assignments/01-strassen-algo/README.md) |
| **w03** | **[C01 — Week 3](C01/w03/README.md)** | • QuickSort & Partitioning (`Algo1_slides/Part05/`, `Part06/`)<br>• Probability Review (`Algo1_slides/Part07/`) | **[QuickSort Comparisons](Assignments/03-quick-sort/README.md)** | — |
| **w04** | **[C01 — Week 4](C01/w04/README.md)** | • Linear-Time Selection (`Algo1_slides/Part08/`)<br>• Karger's Min-Cut (`Algo1_slides/Part09/`) | **[Karger's Min-Cut](Assignments/05-graph-mincut/README.md)** | [RSelect & DSelect](Assignments/04-selection/README.md) |

---

### 2.2 Course 2 (`C02/`): Graph Search, Shortest Paths, and Data Structures

| Week | Weekly Guide | Lecture Modules & Slide Decks | Programming Assignment(s) | Companion Modules |
| :---: | :--- | :--- | :--- | :--- |
| **w01** | **[C02 — Week 1](C02/w01/README.md)** | • BFS, DFS, Topological Sort & Kosaraju SCC (`Algo2_slides/Part10/`) | **[Digraph SCC (Kosaraju)](Assignments/06-digraph-scc/README.md)** | — |
| **w02** | **[C02 — Week 2](C02/w02/README.md)** | • Dijkstra's Shortest-Path Algorithm (`Algo2_slides/Part11/`) | **[Dijkstra Shortest Paths](Assignments/07-dijkstra-sp/README.md)** | — |
| **w03** | **[C02 — Week 3](C02/w03/README.md)** | • Binary Heaps (`Algo2_slides/Part12/`)<br>• Balanced BSTs & Red-Black Trees (`Algo2_slides/Part13/`) | **[Median Maintenance (Heap)](Assignments/08-median-maintenance-heap/README.md)**<br>**[Median Maintenance (BST)](Assignments/10-median-maintenance-bst/README.md)** | [Binary Heap (`YAH`)](Assignments/08-heap/README.md), [HeapSort](Assignments/08-heap-sort/README.md), [BST (`YAB`)](Assignments/09-bst/README.md) |
| **w04** | **[C02 — Week 4](C02/w04/README.md)** | • Hash Tables (`Algo2_slides/Part14/`)<br>• Universal Hashing (`Part15/`) & Bloom Filters (`Part16/`) | **[The 2-SUM Problem](Assignments/12-2-sum/README.md)** | [Hash Table (`YAHT`)](Assignments/11-htable/README.md), [Queue (`YAQ`)](Assignments/11-queue/README.md), [Linked List (`YASLL`)](Assignments/11-sllist/README.md) |

---

### 2.3 Course 3 (`C03/`): Greedy Algorithms, Minimum Spanning Trees, and Dynamic Programming

| Week | Weekly Guide | Lecture Modules & Slide Decks | Programming Assignment(s) | Companion Modules |
| :---: | :--- | :--- | :--- | :--- |
| **w01** | **[C03 — Week 1](C03/w01/README.md)** | • Greedy Intro (`Algo3_slides/Part03/`) & Scheduling (`Part04/`)<br>• Prim's MST & Cut Property (`Part05/`) | **[Greedy Job Scheduling](Assignments/13-1-greedy-alg_scheduling/README.md)**<br>**[Prim's MST](Assignments/13-2-greedy-prim_mst/README.md)** | [Undirected Graph (`YAUG`)](Assignments/13-0-ungraph/README.md) |
| **w02** | **[C03 — Week 2](C03/w02/README.md)** | • Kruskal's MST & Clustering (`Algo3_slides/Part06/`, `Part07/`)<br>• Advanced Union-Find (`Part08/`) | **[Single-Link k-Clustering](Assignments/14-3-greedy-single-link-clustering/README.md)**<br>**[Hamming Clustering (Big)](Assignments/14-4-greedy-clustering/README.md)** | [Union-Find (`YAUF`/`YAFUF`)](Assignments/14-1-union-find/README.md), [Kruskal MST](Assignments/14-2-greedy-kruskal_mst/README.md) |
| **w03** | **[C03 — Week 3](C03/w03/README.md)** | • Huffman Codes (`Algo3_slides/Part09/`)<br>• Dynamic Programming & Path MWIS (`Part10/`) | **[Huffman Coding](Assignments/15-1-greedy-huffman-coding/README.md)**<br>**[Max-Weight Independent Set](Assignments/15-2-dp-max-weight/README.md)** | — |
| **w04** | **[C03 — Week 4](C03/w04/README.md)** | • Knapsack (`Algo3_slides/Part11/`)<br>• Sequence Alignment (`Part12/`) & Optimal BST (`Part13/`) | **[0/1 Knapsack (Small & Big)](Assignments/16-1-dp-knapsack/README.md)** | [Sequence Alignment](Assignments/16-2-dp-seq-align/README.md), [Optimal BST](Assignments/17-dp-opt-bst/README.md) |

---

### 2.4 Course 4 (`C04/`): Shortest Paths Revisited, NP-Complete Problems and What To Do About Them

| Week | Weekly Guide | Lecture Modules & Slide Decks | Programming Assignment(s) | Companion Modules |
| :---: | :--- | :--- | :--- | :--- |
| **w01** | **[C04 — Week 1](C04/w01/README.md)** | • Bellman-Ford (`Algo4_slides/Part 14/`)<br>• Floyd-Warshall & Johnson APSP (`Part 15/`) | **[Floyd-Warshall APSP](Assignments/18-2-dp-apsp-floyd-warshall/README.md)**<br>**[Johnson APSP](Assignments/18-3-dp-apsp-johnson/README.md)** | [Edge-Weighted Digraph (`YA_EWD`)](Assignments/18-0-ewd/README.md), [Bellman-Ford (`YA_BFSP`)](Assignments/18-1-dp-bellman-ford/README.md) |
| **w02** | **[C04 — Week 2](C04/w02/README.md)** | • NP-Completeness (`Algo4_slides/Part 16/`)<br>• Exact TSP Held-Karp DP (`Part 17/`) | **[Exact TSP (Held-Karp)](Assignments/19-1-tsp/README.md)** | — |
| **w03** | **[C04 — Week 3](C04/w03/README.md)** | • Approximation Algorithms & Metric TSP (`Algo4_slides/Part 18/`) | **[Nearest Neighbor TSP Heuristic](Assignments/20-1-tsp-heuristic/README.md)** | — |
| **w04** | **[C04 — Week 4](C04/w04/README.md)** | • Local Search & 2-SAT (`Algo4_slides/Part 19/`)<br>• Complexity Landscape & Wrap-up (`Part 20/`) | **[2-SAT (Kosaraju SCC)](Assignments/21-1-2-sat/README.md)**<br>**[2-SAT (Papadimitriou Local Search)](Assignments/21-2-2-sat/README.md)** | — |

---

## 3. Master Dual Re-Implementation Blueprint (Modern Julia & Rust `std`)

Unlike Princeton's `algs4.jar` dependency model, your original Stanford solutions in `Assignments/` already built a clean set of custom Julia foundation libraries (`YA*` modules: `YAH`, `YAB`, `YAHT`, `YAQ`, `YASLL`, `YAUG`, `YAUF`/`YAFUF`, `YA_EWD`, `YAG_SCC`). Re-implementing the specialization in **modern, idiomatic Julia (1.10+)** and **clean-room Rust (`std`-only)** centers on consolidating these shared primitives and upgrading key algorithmic bottlenecks.

### 3.1 Existing Foundation Modules $\rightarrow$ Modern Julia & Rust (`std`) Mapping

| Existing Julia Module (`Assignments/`) | Role & Consumers | Modern Idiomatic Julia Upgrade | Clean-Room Rust (`std`-only) Design |
| :--- | :--- | :--- | :--- |
| **[`08-heap`](Assignments/08-heap/README.md)** (`YAH`) | Binary Heap / Priority Queue (`C02/w02`, `w03`, `C03/w01`, `w03`) | Parameterized `BinaryHeap{T, O<:Ordering}` with `@inbounds` sift-up/sift-down; avoid `sort!` inside loops. | `std::collections::BinaryHeap<Reverse<T>>` with lazy deletion (zero custom heap code needed). |
| **[`09-bst`](Assignments/09-bst/README.md)** (`YAB`) | Binary Search Tree & Order Statistics (`C02/w03`) | Type-stable mutable node or flat arena `Vector{BSTNode{K}}` with subtree `size` field. | `std::collections::BTreeSet<K>` or index-arena `Vec<Node<K>>` for explicit `select(k)` / `rank(x)`. |
| **[`11-htable`](Assignments/11-htable/README.md)**, **[`11-queue`](Assignments/11-queue/README.md)**, **[`11-sllist`](Assignments/11-sllist/README.md)** (`YAHT`, `YAQ`, `YASLL`) | Hash Table, Queue, Linked List (`C02/w04`) | Use `Base.Dict{K,V}` / `Base.Set{K}` or typed open-addressing struct; `Vector` / circular buffer for queue. | `std::collections::{HashMap, HashSet, VecDeque}` (and `Vec` for stacks). |
| **[`13-0-ungraph`](Assignments/13-0-ungraph/README.md)** (`YAUG`) | Undirected Graph, BFS, Connected Components (`C01/w04`, `C03/w01`, `w02`) | Compact adjacency list `Vector{Vector{Tuple{Int32, Int64}}}` or flat edge list `Vector{Edge}`. | `Vec<Vec<(usize, i64)>>` or flat `Vec<(usize, usize, i64)>` edge slice. |
| **[`14-1-union-find`](Assignments/14-1-union-find/README.md)** (`YAUF`, `YAFUF`) | Disjoint-Set with Union-by-Rank & Path Compression (`C01/w04`, `C03/w02`) | Struct `UnionFind` with `parent::Vector{Int}`, `rank::Vector{UInt8}`, iterative path halving. | `stanford_foundation::UnionFind` (`parent: Vec<usize>`, `rank: Vec<u8>`, `count: usize`). |
| **[`18-0-ewd`](Assignments/18-0-ewd/README.md)** (`YA_EWD`) | Edge-Weighted Digraph (`C02/w01`, `w02`, `C04/w01`, `w04`) | Compressed Sparse Row (CSR) or `Vector{Vector{Tuple{Int32, Int64}}}` with `Int32` vertex IDs. | Flat `DirectedEdge { u: u32, v: u32, cost: i64 }` + `Vec<Vec<(u32, i64)>>` adjacency list. |
| **[`06-digraph-scc`](Assignments/06-digraph-scc/README.md)** (`YAG_SCC`) | Kosaraju Two-Pass SCC (`C02/w01`, `C04/w04`) | **Iterative DFS** with explicit `Vector{Int32}` stack + `BitVector` visited mask (immune to stack overflow on 875k–2M vertices). | Shared `kosaraju_scc(n, edges)` using explicit `stack: Vec<u32>` + `edge_ptr: Vec<usize>`. |

---

### 3.2 Recommended Re-Implementation Workspaces

#### Modern Julia Package (`StanfordAlgorithms.jl`)
- Single typed package with `Project.toml`, `src/Foundation/` (`UnionFind.jl`, `Digraph.jl`, `KosarajuSCC.jl`, `DualHeap.jl`), `src/C01/`..`src/C04/`, and `test/runtests.jl` using `Test.@testset`.
- Key Julia idioms: concrete struct field types, `@views` for recursive slices (Karatsuba, MergeSort, Inversions, QuickSort), `!` naming for in-place mutations, `@inbounds` on hot loops, `BitVector` for visited/visited-city masks, and `Int64` accumulators to prevent 32-bit overflow.

#### Clean-Room Rust Workspace (`stanford_algos_rs`)
- Cargo workspace with `crates/stanford_foundation/` (`union_find.rs`, `prng.rs` [Xorshift64], `kosaraju.rs`, `dual_heap.rs`) + `crates/c01_divide_conquer/`, `crates/c02_graphs_ds/`, `crates/c03_greedy_dp/`, `crates/c04_np_complete/`.
- Zero external crates: uses `std::collections::{BinaryHeap, HashMap, VecDeque}`, `std::cmp::Reverse`, `slice::partition_point` (2-SUM), reverse 1D `Vec<u64>` rolling DP (Big Knapsack: 16 MB vs. 32 GB), and layer-by-layer bitmask DP (Exact TSP).

---

### 3.3 Key Algorithmic Upgrades Across the 16 Assignments

1. **C01 — `w01`–`w04`**: Zero-allocation `@views`/scratch-buffer MergeSort for Inversions (`2407905288`); parametric pivot dispatch for QuickSort (`162085`, `164123`, `138382`); Union-Find + Xorshift64 for Karger Min-Cut (`17`).
2. **C02 — `w01`–`w04`**: Explicit-stack iterative Kosaraju SCC (`434821,968,459,313,211`); lazy-deletion `BinaryHeap` Dijkstra; Dual-Heap streaming Median (`1213`); sorted-array binary-search window for 2-SUM (`427` in `< 200 ms`).
3. **C03 — `w01`–`w04`**: Exact integer cross-multiplication `(b.w * a.l).cmp(&(a.w * b.l))` for ratio scheduling (`67311454237`); lazy-deletion Prim MST (`-3612829`); 300-mask XOR hash inversion for 24-bit Hamming clustering (`6118`); 1D reverse-rolling buffer for Big Knapsack (`4243395` in 16 MB RAM).
4. **C04 — `w01`–`w04`**: Johnson's APSP (`NULL`, `NULL`, `-19`) with early-stopping Bellman-Ford; layer-by-layer bitmask Held-Karp TSP (`26442`); squared-Euclidean `swap_remove` Nearest Neighbor TSP (`1204826`); iterative Kosaraju SCC implication graph for 2-SAT (`101100` in `< 500 ms`).

---
<p><sub><em>2026, Corto Inc</em></sub></p>

# Stanford Algorithms Specialization
## Comprehensive Course Mapping, Curriculum Index & Dual (Modern Julia & Rust `std`) Re-Implementation Blueprint

- **Institution**: Stanford University (Coursera)
- **Instructor**: Prof. Tim Roughgarden (Columbia University / Stanford University)
- **Textbook Companion**: [*Algorithms Illuminated* (Parts 1–4)](http://www.algorithmsilluminated.org/)
- **Canonical Test Cases Repository**: [`beaunus/stanford-algs`](https://github.com/beaunus/stanford-algs)
- **Completion Date**: January 2021 (Specialization Certificate Earned with Honors: 97.00% – 99.50%)

---

## 1. Specialization Overview & Certificates

The **Stanford Algorithms Specialization** is a 4-course sequence covering the essential design paradigms and theoretical foundations of computer science:
1. **Course 1**: Divide and Conquer, Sorting and Searching, and Randomized Algorithms
2. **Course 2**: Graph Search, Shortest Paths, and Data Structures
3. **Course 3**: Greedy Algorithms, Minimum Spanning Trees, and Dynamic Programming
4. **Course 4**: Shortest Paths Revisited, NP-Complete Problems and What To Do About Them

### Official Certificates & Completion Credentials
- **Specialization Completion Certificates**:
  - [Algorithms Specialization Certificate (PNG)](2021-01-11%20Completion%20Certificate%20for%20Algorithms%20Specialization.png)
  - [Algorithms Specialization Certificate (PDF)](2021-01-11%20Completion%20Certificate%20Algo%20Specialization_1.pdf)
  - [Algorithms Specialization Certificate (Alt PNG 1)](2021-01-11%20Completion%20Certificate%20Algo%20Specialization_2.png)
  - [Algorithms Specialization Certificate (Alt PNG 2)](2021-01-12%20Completion%20Certificate%20for%20Algorithms%20Specialization_3.png)
- **Course Certificates**:
  - **Course 1**: [Certificate PDF](2021-01-11%20Certificate%20for%20C01%20Divide%20and%20Conquer,%20Sorting%20and%20Searching,%20and%20Randomized%20Algorithms.pdf) | [Certificate PNG](2021-01-11%20Completion%20Certificate%20for%20C01%20Divide%20and%20Conquer,%20Sorting%20and%20Searching,%20and%20Randomized%20Algorithms.png) (Final Grade: **97.00%**)
  - **Course 2**: [Certificate PDF](2021-01-11%20Certificate%20for%20C02%20Graph%20Search,%20Shortest%20Paths,%20and%20Data%20Structures.pdf) | [Certificate PNG](2021-01-11%20Completion%20Certificate%20for%20C02%20Graph%20Search,%20Shortest%20Paths,%20and%20Data%20Structures.png) (Final Grade: **98.00%**)
  - **Course 3**: [Certificate PDF](2021-01-11%20Certificate%20for%20C03%20Greedy%20Algorithms,%20Minimum%20Spanning%20Trees,%20and%20Dynamic%20Programming.pdf) | [Certificate PNG](2021-01-11%20Completion%20Certificate%20for%20C03%20Greedy%20Algorithms,%20Minimum%20Spanning%20Trees,%20and%20Dynamic%20Programming.png) (Final Grade: **99.50%**)
  - **Course 4**: [Certificate PDF](2021-01-05%20Certificate%20for%20C04%20-%20Shortest%20Paths%20Revisited,%20NP-Complete%20Problems%20and%20What%20To%20Do%20About%20Them.pdf) | [Certificate PNG](2021-01-05%20Completion%20Certificate%20for%20C04%20-%20Shortest%20Paths%20Revisited,%20NP-Complete%20Problems%20and%20What%20To%20Do%20About%20Them.png) (Final Grade: **98.00%**)

### Master Problem Set & Final Exam Compilations
- **Problem Sets 1 & 2**: [Part 1](pb_set_1_2_p1.pdf), [Part 2](pb_set_1_2_p2.pdf), [Part 3](pb_set_1_2_p3.pdf), [Part 4](pb_set_1_2_p4.pdf), [Part 5](pb_set_1_2_p5.pdf), [Part 6](pb_set_1_2_p6.pdf).
- **Problem Sets 3 & 4**: [Part 1](pb_set_3_4_p1.pdf), [Part 2](pb_set_3_4_p2.pdf), [Part 3](pb_set_3_4_p3.pdf), [Part 4](pb_set_3_4_p4.pdf), [Part 5](pb_set_3_4_p5.pdf), [Part 6](pb_set_3_4_p6.pdf).
- **Final Exams**: [Courses 1 & 2 Final Exam](final_exam_1_2.pdf) | [Courses 3 & 4 Final Exam](final_exam_3_4.pdf).

---

## 2. Complete Specialization Curriculum & Programming Assignment Matrix

| Course & Week | Topic / Module Title | Detailed Mapping | Core Algorithms / Data Structures | Assignment Test Data & Input | Verified Submission Result | Autograder Score |
|:---|:---|:---:|:---|:---|:---:|:---:|
| **C01 — w01** | Introduction, Asymptotic Analysis & MergeSort | [README](C01%20-%20Divide%20and%20Conquer,%20Sorting%20and%20Searching,%20and%20Randomized%20Algorithms/w01/README.md) | Karatsuba Multiplication, MergeSort, Big-$O/\Omega/\Theta$ | Two 64-digit integers ($x, y$) | 128-digit integer product | **100%** |
| **C01 — w02** | Divide-and-Conquer Basics & Master Method | [README](C01%20-%20Divide%20and%20Conquer,%20Sorting%20and%20Searching,%20and%20Randomized%20Algorithms/w02/README.md) | Counting Inversions, Strassen Matrix Mul, Master Method | `IntegerArray.txt` (100k ints) | `2407905288` inversions | **100%** |
| **C01 — w03** | The QuickSort Algorithm & Probability Review | [README](C01%20-%20Divide%20and%20Conquer,%20Sorting%20and%20Searching,%20and%20Randomized%20Algorithms/w03/README.md) | QuickSort, In-Place Partitioning, Pivot Rules, Expectation | `QuickSort.txt` (10k ints) | `162085`, `164123`, `138382` | **100%** |
| **C01 — w04** | Linear-Time Selection & Karger's Min-Cut | [README](C01%20-%20Divide%20and%20Conquer,%20Sorting%20and%20Searching,%20and%20Randomized%20Algorithms/w04/README.md) | RSelect, DSelect, Contraction Algorithm, Min-Cut Bound | `kargerMinCut.txt` (200 nodes) | `17` minimum cut edges | **100%** |
| **C02 — w01** | Graph Search & Strongly Connected Components | [README](C02%20-%20Graph%20Search,%20Shortest%20Paths,%20and%20Data%20Structures/w01/README.md) | BFS, DFS, Topological Sort, Kosaraju 2-Pass SCC | `SCC.txt` (875k nodes, 5.1M edges) | `434821,968,459,313,211` | **100%** |
| **C02 — w02** | Dijkstra's Shortest-Path Algorithm | [README](C02%20-%20Graph%20Search,%20Shortest%20Paths,%20and%20Data%20Structures/w02/README.md) | Single-Source Shortest Path, Min-Heap optimization | `dijkstraData.txt` (200 nodes) | 10 target distances | **100%** |
| **C02 — w03** | Heaps & Balanced Binary Search Trees | [README](C02%20-%20Graph%20Search,%20Shortest%20Paths,%20and%20Data%20Structures/w03/README.md) | Binary Heaps, Red-Black Trees, Rotations, Dual-Heap Median | `Median.txt` (10k streaming ints) | `1213` (sum mod 10000) | **100%** |
| **C02 — w04** | Hash Tables, Bloom Filters & The 2-SUM Problem | [README](C02%20-%20Graph%20Search,%20Shortest%20Paths,%20and%20Data%20Structures/w04/README.md) | Universal Hashing, Chaining, Bloom Filters, 2-SUM | `algo1...2sum.txt` (1M ints) | `427` target values | **100%** |
| **C03 — w01** | Greedy Algorithms & Prim's Minimum Spanning Tree | [README](C03%20-%20Greedy%20Algorithms,%20Minimum%20Spanning%20Trees,%20and%20Dynamic%20Programming/w01/README.md) | Greedy Scheduling, Cut Property, Prim's MST | `jobs.txt` (10k jobs), `edges.txt` | `69119377652`, `67311454237`, `-3612829` | **100%** |
| **C03 — w02** | Kruskal's MST, Clustering & Advanced Union-Find | [README](C03%20-%20Greedy%20Algorithms,%20Minimum%20Spanning%20Trees,%20and%20Dynamic%20Programming/w02/README.md) | Kruskal's MST, Max-Spacing Clustering, Union-by-Rank | `clustering1.txt`, `clustering_big.txt` | `106` (4-spacing), `6118` clusters | **100%** |
| **C03 — w03** | Huffman Coding & Dynamic Programming (MWIS) | [README](C03%20-%20Greedy%20Algorithms,%20Minimum%20Spanning%20Trees,%20and%20Dynamic%20Programming/w03/README.md) | Huffman Codes, Path MWIS, Dynamic Programming | `huffman.txt`, `mwis.txt` | Max `19`, Min `9`; `10100111` | **100%** |
| **C03 — w04** | Advanced DP: Knapsack, Alignment & Optimal BST | [README](C03%20-%20Greedy%20Algorithms,%20Minimum%20Spanning%20Trees,%20and%20Dynamic%20Programming/w04/README.md) | 0/1 Knapsack, Sequence Alignment, Optimal BST | `knapsack1.txt`, `knapsack_big.txt` | `2493893`, `4243395` | **100%** |
| **C04 — w01** | All-Pairs Shortest Paths (Bellman-Ford, Johnson) | [README](C04%20-%20Shortest%20Paths%20Revisited,%20NP-Complete%20Problems/w01/README.md) | Bellman-Ford, Floyd-Warshall, Johnson's Algorithm | `g1.txt`, `g2.txt`, `g3.txt` | `NULL`, `NULL`, `-19` | **100%** |
| **C04 — w02** | NP-Completeness & Exact TSP (Held-Karp) | [README](C04%20-%20Shortest%20Paths%20Revisited,%20NP-Complete%20Problems/w02/README.md) | P vs NP, Cook-Levin, Reductions, Held-Karp $O(n^2 2^n)$ | `tsp.txt` (25 cities) | `26442` minimum tour cost | **100%** |
| **C04 — w03** | Approximation Algorithms & Nearest Neighbor TSP | [README](C04%20-%20Shortest%20Paths%20Revisited,%20NP-Complete%20Problems/w03/README.md) | Metric TSP, Christofides, Nearest Neighbor Heuristic | `nn.txt` (33,708 cities) | `1204826` tour distance | **100%** |
| **C04 — w04** | 2-SAT, Local Search & Complexity Landscape | [README](C04%20-%20Shortest%20Paths%20Revisited,%20NP-Complete%20Problems/w04/README.md) | Papadimitriou Local Search, Implication Graph SCC | `2sat1.txt` .. `2sat6.txt` (up to 1M) | `101100` satisfiability string | **100%** |

---

## 3. Master Modern & Idiomatic Julia Re-Implementation Blueprint

### 3.1 Recommended Julia Package Architecture
```
StanfordAlgorithms.jl/
├── Project.toml
├── src/
│   ├── StanfordAlgorithms.jl        # Main module re-exporting submodules
│   ├── common/
│   │   ├── UnionFind.jl             # Disjoint-Set with rank & path compression
│   │   ├── Graph.jl                 # Compact Vector{Vector{Int32}} adjacency list
│   │   └── Geometry.jl              # Point2D, hypot, Euclidean distance
│   ├── c01_divide_conquer/
│   │   ├── Karatsuba.jl             # Base-10 digit-sliced arbitrary precision
│   │   ├── Inversions.jl            # In-place merge-and-count with @views
│   │   ├── QuickSort.jl             # Multiple-dispatch pivot strategies
│   │   └── KargerMinCut.jl          # Multi-threaded randomized edge contraction
│   ├── c02_graphs_data_structures/
│   │   ├── KosarajuSCC.jl           # Iterative 2-pass DFS (stack-overflow immune)
│   │   ├── Dijkstra.jl              # Lazy-deletion min-heap shortest paths
│   │   ├── MedianMaintenance.jl     # Dual-heap streaming median tracker
│   │   └── TwoSum.jl                # Sorted 2-pointer range filter (< 200 ms)
│   ├── c03_greedy_dp/
│   │   ├── JobScheduling.jl         # Multiple-criteria sorting
│   │   ├── PrimMST.jl               # Priority-queue Prim algorithm
│   │   ├── Clustering.jl            # Kruskal 4-clustering & 24-bit bitmask hashing
│   │   ├── Huffman.jl               # Optimal prefix-free tree builder
│   │   ├── MWIS.jl                  # 1D path DP with backward traceback
│   │   └── Knapsack.jl              # 1D reverse-rolling buffer (16 MB RAM)
│   └── c04_shortest_paths_np/
│       ├── JohnsonAPSP.jl           # Bellman-Ford reweighting + Dijkstra runs
│       ├── ExactTSP.jl              # Held-Karp bitmask DP by subset size
│       ├── NearestNeighborTSP.jl    # Fast squared Euclidean distance scan
│       └── TwoSat.jl                # Implication graph reduction to Kosaraju SCC
└── test/
    ├── runtests.jl                  # Master test suite running against canonical fixtures
    ├── test_c01.jl
    ├── test_c02.jl
    ├── test_c03.jl
    └── test_c04.jl
```

### 3.2 Core Julia Idioms & Performance Mandates
1. **Type Stability**: Always declare concrete field types in structs (e.g. `weight::Int64`, `x::Float64`). Avoid untyped containers (`Vector{Any}`).
2. **Zero-Allocation Views (`@views`)**: When passing sub-arrays in recursive algorithms (MergeSort, Karatsuba, QuickSort), use `@views arr[lo:hi]` to slice without heap allocation.
3. **In-Place Mutation (`!`)**: Follow standard Julia conventions (`sort_and_count!`, `union!`, `partition!`) to modify memory in-place.
4. **Memory Optimization**:
   - Knapsack: Update a single 1D vector `dp = zeros(Int64, W + 1)` backwards (`W:-1:w`).
   - 24-Bit Clustering: Precompute 300 bitmasks (`24` 1-bit, `276` 2-bit) and perform bitwise XOR lookups in `Dict{UInt32, Int}`.
   - Large Graphs (SCC, 2-SAT): Use `Int32` vertex indices and an explicit `Vector{Int32}` DFS stack.

---

## 4. Master Clean-Room Rust (`std`-only) Re-Implementation Blueprint

### 4.1 Recommended Cargo Workspace Layout
```
stanford_algos_rs/
├── Cargo.toml                       # Workspace definition [workspace]
├── crates/
│   ├── stanford_foundation/         # Zero-dependency algorithmic building blocks
│   │   ├── Cargo.toml
│   │   └── src/
│   │       ├── lib.rs
│   │       ├── union_find.rs        # DisjointSet with path compression & rank
│   │       ├── prng.rs              # Lightweight Xorshift64 / PCG32 PRNG
│   │       ├── graph.rs             # Directed/undirected adjacency lists & CSR
│   │       └── dual_heap.rs         # Pair-heap median maintenance
│   ├── c01_divide_conquer/          # Karatsuba, Inversions, QuickSort, Karger
│   ├── c02_graphs_ds/               # Kosaraju SCC, Dijkstra, Dual-Heap, 2-SUM
│   ├── c03_greedy_dp/               # Scheduling, Prim, Kruskal, Huffman, MWIS, Knapsack
│   └── c04_np_complete/             # Johnson APSP, Held-Karp TSP, NN TSP, 2-SAT SCC
└── tests/                           # Integration test suite reading canonical files
```

### 4.2 Shared Pure-`std` Foundation Components

| Component | Modules Requiring It | Pure Rust `std` Implementation Strategy |
|:---|:---|:---|
| **`DisjointSet`** | `C01/w04` (Karger), `C03/w02` (Clustering) | Flat `parent: Vec<usize>` and `rank: Vec<u8>` with path compression in `find` and union-by-rank in `union`. |
| **`Xorshift64`** | `C01/w04` (Karger), `C04/w04` (Local Search) | 15-line seedable PRNG implementing triple-shift XOR: `x ^= x << 13; x ^= x >> 7; x ^= x << 17;`. Zero external crates! |
| **Iterative DFS** | `C02/w01` (875k SCC), `C04/w04` (1M 2-SAT) | Two-pass Kosaraju using `stack: Vec<u32>` and edge pointer array `edge_ptr: Vec<usize>` to prevent call stack overflow. |
| **Min-Heap** | `C02/w02` (Dijkstra), `C02/w03` (Median), `C03/w01` (Prim), `C03/w03` (Huffman) | `std::collections::BinaryHeap<Reverse<T>>` with the lazy-deletion pattern (skip stale popped distances). |
| **1D Knapsack DP** | `C03/w04` (Small & Big Knapsack) | Single `Vec<u64>` of size $W + 1$ updated in reverse order (`(w..=capacity).rev()`), consuming 16 MB instead of 32 GB. |
| **Bitmask Subset DP** | `C04/w02` (Held-Karp TSP) | Bitwise integer operations `(mask & (1 << j))` with combinations generated layer-by-layer to minimize cache misses. |

---

## 5. Architectural Comparison: Princeton vs. Stanford

| Dimension | Princeton Algorithms (*Sedgewick & Wayne*) | Stanford Algorithms (*Roughgarden*) |
|:---|:---|:---|
| **Language Baseline** | Java + `algs4.jar` (OOP, heavy class hierarchies, visualizers) | Any language (originally solved in Julia; target: Modern Julia + Rust `std`) |
| **Graph Primitives** | Explicit `Digraph`, `EdgeWeightedGraph`, `FlowNetwork` classes | Flat adjacency lists `Vec<Vec<u32>>`, edge lists `(u, v, cost)` |
| **Search Strategies** | Recursive DFS (WordNet), BFS queue (WordNet, Seam Carving) | Iterative DFS with explicit stack (875k SCC, 1M 2-SAT), Dijkstra |
| **Data Structures** | `KdTree`, `RedBlackBST`, `MinPQ`, `WeightedQuickUnionUF` | Dual Heaps (Median), Disjoint-Set Union, Hash Inverted Indexes, Bloom Filters |
| **Complexity Spectrum** | Practical data structure engineering ($O(n \log n)$, amortized bounds) | Mathematical theory, recurrence proofs, NP-completeness, DP, approximations |
| **Optimization Focus** | Memory footprint per Java object (bytes/object packing) | Cache locality, $O(W)$ space knapsack, bitmask DP, branchless tie-breaking |

Both specializations together form the ultimate, exhaustive mastery curriculum for algorithms engineering.

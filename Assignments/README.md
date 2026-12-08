# Stanford Algorithms — Programming Assignments & Julia Implementations (Courses 1–4)

- **Author**: Pascal P
- **Original Julia Completion**: Oct–Dec 2020, Jan 2021 (rev. May 2023)
- **Progress**: Julia (2020–21) **16 / 16** (100%) | Modern Julia **0 / 16** | Rust (`std`-only) **0 / 16**
- **Parent Specialization Index & Blueprint**: [`../README.md`](../README.md)

## Synopsis

This directory consolidates all **38 Julia projects** built during the Coursera Stanford Algorithms Specialization (Prof. Tim Roughgarden):
- [C01 — Divide and Conquer, Sorting and Searching, and Randomized Algorithms](https://www.coursera.org/learn/algorithms-divide-conquer) (`01-*` – `05-*`)
- [C02 — Graph Search, Shortest Paths, and Data Structures](https://www.coursera.org/learn/algorithms-graphs-data-structures) (`06-*` – `12-*`)
- [C03 — Greedy Algorithms, Minimum Spanning Trees, and Dynamic Programming](https://www.coursera.org/learn/algorithms-greedy) (`13-*` – `17-*`)
- [C04 — Shortest Paths Revisited, NP-Complete Problems and What To Do About Them](https://www.coursera.org/learn/algorithms-npcomplete) (`18-*` – `21-*`)

In addition to all **16 graded Programming Assignments**, this directory includes **22 companion data structures and optional algorithms** implemented from scratch in Julia (`YAH`, `YAB`, `YAHT`, `YAQ`, `YASLL`, `YAUG`, `YAUF`/`YAFUF`, `YA_EWD`, etc.).

---

## 1. Graded Programming Assignments & Completion Status

| Course | Week | Programming Assignment(s) | Course Guide | Julia (2020–21) | Modern Julia | Rust (`std`) |
| :--- | :---: | :--- | :---: | :---: | :---: | :---: |
| **C01** | `w01` | [Karatsuba Integer Multiplication](01-karatsuba-int-mult/README.md) | [C01/w01](../C01/w01/README.md) | Done (100%) | `[ ]` Todo | `[ ]` Todo |
| **C01** | `w02` | [Counting Inversions](02-counting-inversions/README.md) | [C01/w02](../C01/w02/README.md) | Done (100%) | `[ ]` Todo | `[ ]` Todo |
| **C01** | `w03` | [QuickSort Comparison Counting](03-quick-sort/README.md) | [C01/w03](../C01/w03/README.md) | Done (100%) | `[ ]` Todo | `[ ]` Todo |
| **C01** | `w04` | [Karger's Graph Min-Cut](05-graph-mincut/README.md) | [C01/w04](../C01/w04/README.md) | Done (100%) | `[ ]` Todo | `[ ]` Todo |
| **C02** | `w01` | [Digraph Strongly Connected Components (SCC)](06-digraph-scc/README.md) | [C02/w01](../C02/w01/README.md) | Done (100%) | `[ ]` Todo | `[ ]` Todo |
| **C02** | `w02` | [Dijkstra's Shortest Paths](07-dijkstra-sp/README.md) | [C02/w02](../C02/w02/README.md) | Done (100%) | `[ ]` Todo | `[ ]` Todo |
| **C02** | `w03` | [Median Maintenance (Heap)](08-median-maintenance-heap/README.md) \| [Median Maintenance (BST)](10-median-maintenance-bst/README.md) | [C02/w03](../C02/w03/README.md) | Done (100%) | `[ ]` Todo | `[ ]` Todo |
| **C02** | `w04` | [The 2-SUM Problem](12-2-sum/README.md) | [C02/w04](../C02/w04/README.md) | Done (100%) | `[ ]` Todo | `[ ]` Todo |
| **C03** | `w01` | [Greedy Job Scheduling](13-1-greedy-alg_scheduling/README.md) \| [Prim's MST](13-2-greedy-prim_mst/README.md) | [C03/w01](../C03/w01/README.md) | Done (100%) | `[ ]` Todo | `[ ]` Todo |
| **C03** | `w02` | [Single-Link k-Clustering](14-3-greedy-single-link-clustering/README.md) \| [Hamming Clustering (Big)](14-4-greedy-clustering/README.md) | [C03/w02](../C03/w02/README.md) | Done (100%) | `[ ]` Todo | `[ ]` Todo |
| **C03** | `w03` | [Huffman Coding](15-1-greedy-huffman-coding/README.md) \| [Path MWIS (DP)](15-2-dp-max-weight/README.md) | [C03/w03](../C03/w03/README.md) | Done (100%) | `[ ]` Todo | `[ ]` Todo |
| **C03** | `w04` | [0/1 Knapsack (Small & Big)](16-1-dp-knapsack/README.md) | [C03/w04](../C03/w04/README.md) | Done (100%) | `[ ]` Todo | `[ ]` Todo |
| **C04** | `w01` | [Floyd-Warshall APSP](18-2-dp-apsp-floyd-warshall/README.md) \| [Johnson APSP](18-3-dp-apsp-johnson/README.md) | [C04/w01](../C04/w01/README.md) | Done (100%) | `[ ]` Todo | `[ ]` Todo |
| **C04** | `w02` | [Exact TSP (Held-Karp DP)](19-1-tsp/README.md) | [C04/w02](../C04/w02/README.md) | Done (100%) | `[ ]` Todo | `[ ]` Todo |
| **C04** | `w03` | [Nearest Neighbor TSP Heuristic](20-1-tsp-heuristic/README.md) | [C04/w03](../C04/w03/README.md) | Done (100%) | `[ ]` Todo | `[ ]` Todo |
| **C04** | `w04` | [2-SAT (Kosaraju SCC)](21-1-2-sat/README.md) \| [2-SAT (Papadimitriou)](21-2-2-sat/README.md) | [C04/w04](../C04/w04/README.md) | Done (100%) | `[ ]` Todo | `[ ]` Todo |

---

## 2. High-Level Summaries, Topics & Julia Implementations (Graded PAs)

| Week | Assignment | What It Is About | Core Algorithms & Topics | Implemented Julia Solutions |
| :---: | :--- | :--- | :--- | :--- |
| `C01/w01` | **[Karatsuba Multiplication](01-karatsuba-int-mult/README.md)** | Multiply two 64-digit integers using recursive 3-product divide-and-conquer ($`O(n^{\log_2 3})`$). | Divide & Conquer, Arbitrary-Precision Arithmetic | • [karatsuba-int-mult.jl](01-karatsuba-int-mult/julia_orig/karatsuba-int-mult.jl)<br>• [runtests.jl](01-karatsuba-int-mult/julia_orig/runtests.jl) |
| `C01/w02` | **[Counting Inversions](02-counting-inversions/README.md)** | Count inversions in a 100,000-integer array (`2407905288`) via MergeSort split-inversion counting. | Divide & Conquer, MergeSort, 64-bit Accumulators | • [counting_inversions.jl](02-counting-inversions/julia_orig/counting_inversions.jl)<br>• [runtests.jl](02-counting-inversions/julia_orig/runtests.jl) |
| `C01/w03` | **[QuickSort Comparisons](03-quick-sort/README.md)** | Count QuickSort comparisons on 10,000 integers under First, Last, and Median-of-3 pivots (`162085`, `164123`, `138382`). | In-Place Partitioning, Pivot Rules, 3-Way QuickSort | • [quicksort.jl](03-quick-sort/julia_orig/quicksort.jl), [cmp_counting.jl](03-quick-sort/julia_orig/cmp_counting.jl)<br>• [quicksort_fast_3way.jl](03-quick-sort/julia_orig/quicksort_fast_3way.jl) |
| `C01/w04` | **[Karger's Min-Cut](05-graph-mincut/README.md)** | Estimate the minimum cut (`17`) of a 200-vertex undirected graph via repeated randomized edge contractions. | Randomized Algorithms, Graph Contraction | • [src/karger_mincut.jl](05-graph-mincut/julia_orig/src/karger_mincut.jl)<br>• [runtest-challenge.jl](05-graph-mincut/julia_orig/runtest-challenge.jl) |
| `C02/w01` | **[Digraph SCC](06-digraph-scc/README.md)** | Compute the top 5 strongly connected component sizes (`434821,968,459,313,211`) on an 875k-vertex digraph. | Directed Graphs, DFS, Kosaraju-Sharir Two-Pass | • [di_graph_scc.jl](06-digraph-scc/julia_orig/di_graph_scc.jl), [src/di_scc.jl](06-digraph-scc/julia_orig/src/di_scc.jl)<br>• [src/YAG_SCC.jl](06-digraph-scc/julia_orig/src/YAG_SCC.jl) |
| `C02/w02` | **[Dijkstra's Shortest Paths](07-dijkstra-sp/README.md)** | Compute single-source shortest paths from vertex 1 on a 200-vertex weighted graph. | Greedy Shortest Paths, Binary Heap (`YAH`) | • [dijkstra_sp.jl](07-dijkstra-sp/julia_orig/dijkstra_sp.jl), [src/dijkstra_shortest_path.jl](07-dijkstra-sp/julia_orig/src/dijkstra_shortest_path.jl)<br>• [src/YA_DSP.jl](07-dijkstra-sp/julia_orig/src/YA_DSP.jl) |
| `C02/w03` | **[Median Maintenance](08-median-maintenance-heap/README.md)** | Maintain the running median over a 10,000-integer stream (`1213` mod 10000) via dual heaps and BST. | Dual Heaps (`YAH`), Order-Statistic BST (`YAB`) | • [08-median-maintenance-heap/median_maint.jl](08-median-maintenance-heap/julia_orig/median_maint.jl)<br>• [10-median-maintenance-bst/median_maint.jl](10-median-maintenance-bst/julia_orig/median_maint.jl) |
| `C02/w04` | **[The 2-SUM Problem](12-2-sum/README.md)** | Count distinct targets $t \in [-10000, 10000]$ (`427`) achievable as $x + y = t$ across 1,000,000 integers. | Hash Tables (`YAHT`), Sorted Binary-Search Window | • [2-sum.jl](12-2-sum/julia_orig/2-sum.jl), [2-sum-htable.jl](12-2-sum/julia_orig/2-sum-htable.jl)<br>• [runtests.jl](12-2-sum/julia_orig/runtests.jl) |
| `C03/w01` | **[Job Scheduling](13-1-greedy-alg_scheduling/README.md) & [Prim's MST](13-2-greedy-prim_mst/README.md)** | Minimize weighted completion times (`69119377652` diff / `67311454237` ratio) and compute Prim's MST (`-3612829`). | Greedy Exchange Proofs, Cut Property, Heap Prim | • [13-1-greedy-alg_scheduling/job-scheduler.jl](13-1-greedy-alg_scheduling/julia_orig/job-scheduler.jl)<br>• [13-2-greedy-prim_mst/ug_prim.jl](13-2-greedy-prim_mst/julia_orig/ug_prim.jl), [ug_prim_pq.jl](13-2-greedy-prim_mst/julia_orig/ug_prim_pq.jl) |
| `C03/w02` | **[k-Clustering](14-3-greedy-single-link-clustering/README.md) & [Hamming Big](14-4-greedy-clustering/README.md)** | Compute max-spacing 4-clustering (`106`) on 500 nodes and spacing $\ge 3$ clustering (`6118`) on 200k 24-bit nodes. | Kruskal Clustering, Union-Find (`YAUF`/`YAFUF`), Bitmask XOR Hashing | • [14-3-greedy-single-link-clustering/clustering.jl](14-3-greedy-single-link-clustering/julia_orig/clustering.jl)<br>• [14-4-greedy-clustering/clustering.jl](14-4-greedy-clustering/julia_orig/clustering.jl) |
| `C03/w03` | **[Huffman](15-1-greedy-huffman-coding/README.md) & [Path MWIS](15-2-dp-max-weight/README.md)** | Build optimal prefix-free Huffman tree (max `19`, min `9`) and solve path MWIS (`10100111`). | Greedy Trees, Min-Heap / Two-Queue, 1D DP + Traceback | • [15-1-greedy-huffman-coding/huffman_coding_heap.jl](15-1-greedy-huffman-coding/julia_orig/huffman_coding_heap.jl), [huffman_coding_sort_qs.jl](15-1-greedy-huffman-coding/julia_orig/huffman_coding_sort_qs.jl)<br>• [15-2-dp-max-weight/mwis_dp.jl](15-2-dp-max-weight/julia_orig/mwis_dp.jl) |
| `C03/w04` | **[0/1 Knapsack](16-1-dp-knapsack/README.md)** | Solve small ($W=10^4$, `2493893`) and big ($W=2\times 10^6, N=2000$, `4243395`) 0/1 knapsack instances. | Dynamic Programming, 1D Space-Optimized DP | • [knapsack_dp.jl](16-1-dp-knapsack/julia_orig/knapsack_dp.jl)<br>• [runtest_challenges.jl](16-1-dp-knapsack/julia_orig/runtest_challenges.jl) |
| `C04/w01` | **[All-Pairs Shortest Paths](18-3-dp-apsp-johnson/README.md)** | Detect negative cycles (`g1`: `NULL`, `g2`: `NULL`) and compute shortest shortest-path (`g3`: `-19`). | Bellman-Ford, Floyd-Warshall, Johnson Reweighting | • [18-2-dp-apsp-floyd-warshall/src/floyd_warshall_apsp.jl](18-2-dp-apsp-floyd-warshall/julia_orig/src/floyd_warshall_apsp.jl)<br>• [18-3-dp-apsp-johnson/src/johnson_apsp.jl](18-3-dp-apsp-johnson/julia_orig/src/johnson_apsp.jl) |
| `C04/w02` | **[Exact TSP](19-1-tsp/README.md)** | Compute exact minimum Euclidean TSP tour on 25 cities (`26442`) via Held-Karp $O(n^2 2^n)$ DP. | Bitmask Subset DP, Held-Karp Algorithm | • [dp_tsp.jl](19-1-tsp/julia_orig/dp_tsp.jl)<br>• [runtest_challenge.jl](19-1-tsp/julia_orig/runtest_challenge.jl) |
| `C04/w03` | **[Nearest Neighbor TSP](20-1-tsp-heuristic/README.md)** | Run greedy Nearest Neighbor heuristic on 33,708 Euclidean cities (`1204826`) with tie-breaking by lowest ID. | Approximation / Heuristics, Squared Euclidean Distance | • [nn_tsp.jl](20-1-tsp-heuristic/julia_orig/nn_tsp.jl), [nn_tsp_alt.jl](20-1-tsp-heuristic/julia_orig/nn_tsp_alt.jl)<br>• [runtest_challenge.jl](20-1-tsp-heuristic/julia_orig/runtest_challenge.jl) |
| `C04/w04` | **[2-SAT](21-1-2-sat/README.md)** | Decide satisfiability of 6 instances up to 1M clauses (`101100`) via implication graph SCC & Papadimitriou local search. | 2-SAT Implication Graph, Kosaraju SCC, Local Search | • [21-1-2-sat/scc_2sat.jl](21-1-2-sat/julia_orig/scc_2sat.jl)<br>• [21-2-2-sat/ls_2sat.jl](21-2-2-sat/julia_orig/ls_2sat.jl) |

---

## 3. Supporting Data Structures & Optional Algorithms (16 Additional Modules)

Beyond the graded assignments, these foundational libraries and optional lecture algorithms were implemented from scratch in Julia:

| Course / Week | Module Directory | Purpose & Julia Implementation | Used By |
| :---: | :--- | :--- | :--- |
| `C01/w01` | **[01-merge-sort](01-merge-sort/README.md)** | Classic recursive MergeSort ([mergesort.jl](01-merge-sort/julia_orig/mergesort.jl)) | `02-counting-inversions` |
| `C01/w02` | **[01-strassen-algo](01-strassen-algo/README.md)** | Strassen's $O(n^{2.81})$ subcubic matrix multiplication ([strassen_algo.jl](01-strassen-algo/julia_orig/strassen_algo.jl)) | Optional lecture algorithm |
| `C01/w04` | **[04-selection](04-selection/README.md)** | Linear-time `RSelect` & deterministic BFPRT `DSelect` ([src/rselect.jl](04-selection/julia_orig/src/rselect.jl), [src/dselect.jl](04-selection/julia_orig/src/dselect.jl)) | Optional lecture algorithm |
| `C02/w03` | **[08-heap](08-heap/README.md)** | Custom Binary Heap `YAH` ([src/YAH.jl](08-heap/julia_orig/src/YAH.jl), [src/heap.jl](08-heap/julia_orig/src/heap.jl), [min_heap.jl](08-heap/julia_orig/min_heap.jl)) | `07-dijkstra-sp`, `08-median-maintenance-heap`, `13-2-greedy-prim_mst`, `15-1-greedy-huffman-coding` |
| `C02/w03` | **[08-heap-sort](08-heap-sort/README.md)** | In-place HeapSort ([heapsort.jl](08-heap-sort/julia_orig/heapsort.jl)) | Optional lecture algorithm |
| `C02/w03` | **[09-bst](09-bst/README.md)** | Binary Search Tree `YAB` ([lib/YAB.jl](09-bst/julia_orig/lib/YAB.jl), [lib/bst.jl](09-bst/julia_orig/lib/bst.jl), [lib/tnode.jl](09-bst/julia_orig/lib/tnode.jl)) | `10-median-maintenance-bst` |
| `C02/w04` | **[11-htable](11-htable/README.md)** | Custom Hash Table `YAHT` ([src/YAHT.jl](11-htable/julia_orig/src/YAHT.jl), [src/htable.jl](11-htable/julia_orig/src/htable.jl)) | `12-2-sum` |
| `C02/w04` | **[11-queue](11-queue/README.md)** | FIFO Queue `YAQ` ([src/YAQ.jl](11-queue/julia_orig/src/YAQ.jl), [src/queue.jl](11-queue/julia_orig/src/queue.jl)) | `13-0-ungraph` (BFS) |
| `C02/w04` | **[11-sllist](11-sllist/README.md)** | Singly Linked List `YASLL` ([src/YASLL.jl](11-sllist/julia_orig/src/YASLL.jl), [src/sllist.jl](11-sllist/julia_orig/src/sllist.jl)) | `11-htable`, `11-queue` |
| `C03/w01` | **[13-0-ungraph](13-0-ungraph/README.md)** | Undirected Graph `YAUG`, BFS & Connected Components ([src/YAUG.jl](13-0-ungraph/julia_orig/src/YAUG.jl), [src/un_graph.jl](13-0-ungraph/julia_orig/src/un_graph.jl)) | `13-2-greedy-prim_mst`, `14-2-greedy-kruskal_mst` |
| `C03/w02` | **[14-1-union-find](14-1-union-find/README.md)** | Disjoint-Set `YAUF` & `YAFUF` ([src/union-find.jl](14-1-union-find/julia_orig/src/union-find.jl), [src/faster-union-find.jl](14-1-union-find/julia_orig/src/faster-union-find.jl)) | `14-2-greedy-kruskal_mst`, `14-3-*`, `14-4-*` |
| `C03/w02` | **[14-2-greedy-kruskal_mst](14-2-greedy-kruskal_mst/README.md)** | Kruskal's MST (vanilla & Union-Find variants) ([ug_kruskal-uf.jl](14-2-greedy-kruskal_mst/julia_orig/ug_kruskal-uf.jl)) | `14-3-greedy-single-link-clustering` |
| `C03/w04` | **[16-2-dp-seq-align](16-2-dp-seq-align/README.md)** | Needleman-Wunsch Sequence Alignment DP ([nw_dp.jl](16-2-dp-seq-align/julia_orig/nw_dp.jl)) | Optional lecture algorithm |
| `C03/w04` | **[17-dp-opt-bst](17-dp-opt-bst/README.md)** | Optimal Binary Search Tree $O(n^3)$ DP ([opt_bst_dp.jl](17-dp-opt-bst/julia_orig/opt_bst_dp.jl)) | Optional lecture algorithm |
| `C04/w01` | **[18-0-ewd](18-0-ewd/README.md)** | Edge-Weighted Digraph `YA_EWD` ([src/YA_EWD.jl](18-0-ewd/julia_orig/src/YA_EWD.jl), [src/edge_weighted_di_graph.jl](18-0-ewd/julia_orig/src/edge_weighted_di_graph.jl)) | `18-1-dp-bellman-ford`, `18-2-*`, `18-3-*` |
| `C04/w01` | **[18-1-dp-bellman-ford](18-1-dp-bellman-ford/README.md)** | Single-Source Bellman-Ford + Negative Cycle Detection ([src/bellman_ford_sp.jl](18-1-dp-bellman-ford/julia_orig/src/bellman_ford_sp.jl)) | `18-3-dp-apsp-johnson` |

---

## 4. Algorithmic Topic Index

Quick reverse-lookup from algorithmic concepts and data structures to the corresponding Julia project(s):

| Topic / Technique | Project(s) |
| :--- | :--- |
| **2-SAT (Implication Graph SCC & Local Search)** | [21-1-2-sat](21-1-2-sat/README.md), [21-2-2-sat](21-2-2-sat/README.md) |
| **All-Pairs Shortest Paths (Floyd-Warshall, Johnson)** | [18-2-dp-apsp-floyd-warshall](18-2-dp-apsp-floyd-warshall/README.md), [18-3-dp-apsp-johnson](18-3-dp-apsp-johnson/README.md) |
| **Approximation & Heuristics (Nearest Neighbor TSP)** | [20-1-tsp-heuristic](20-1-tsp-heuristic/README.md) |
| **Balanced / Binary Search Trees & Optimal BST** | [09-bst](09-bst/README.md), [10-median-maintenance-bst](10-median-maintenance-bst/README.md), [17-dp-opt-bst](17-dp-opt-bst/README.md) |
| **Bellman-Ford & Negative-Weight Shortest Paths** | [18-0-ewd](18-0-ewd/README.md), [18-1-dp-bellman-ford](18-1-dp-bellman-ford/README.md) |
| **Binary Heaps, HeapSort & Dual-Heap Median** | [08-heap](08-heap/README.md), [08-heap-sort](08-heap-sort/README.md), [08-median-maintenance-heap](08-median-maintenance-heap/README.md) |
| **Bitmask Subset Dynamic Programming (Held-Karp TSP)** | [19-1-tsp](19-1-tsp/README.md) |
| **Clustering (Single-Link & 24-bit Hamming XOR)** | [14-3-greedy-single-link-clustering](14-3-greedy-single-link-clustering/README.md), [14-4-greedy-clustering](14-4-greedy-clustering/README.md) |
| **Dijkstra's Shortest-Path Algorithm** | [07-dijkstra-sp](07-dijkstra-sp/README.md) |
| **Divide & Conquer (Karatsuba, Inversions, Strassen, MergeSort)** | [01-karatsuba-int-mult](01-karatsuba-int-mult/README.md), [01-merge-sort](01-merge-sort/README.md), [01-strassen-algo](01-strassen-algo/README.md), [02-counting-inversions](02-counting-inversions/README.md) |
| **Dynamic Programming (MWIS, Knapsack, Sequence Alignment)** | [15-2-dp-max-weight](15-2-dp-max-weight/README.md), [16-1-dp-knapsack](16-1-dp-knapsack/README.md), [16-2-dp-seq-align](16-2-dp-seq-align/README.md) |
| **Graph Search (BFS, DFS, Kosaraju SCC)** | [06-digraph-scc](06-digraph-scc/README.md), [13-0-ungraph](13-0-ungraph/README.md) |
| **Greedy Algorithms (Scheduling, Huffman Coding)** | [13-1-greedy-alg_scheduling](13-1-greedy-alg_scheduling/README.md), [15-1-greedy-huffman-coding](15-1-greedy-huffman-coding/README.md) |
| **Hash Tables, Queues, Linked Lists & 2-SUM** | [11-htable](11-htable/README.md), [11-queue](11-queue/README.md), [11-sllist](11-sllist/README.md), [12-2-sum](12-2-sum/README.md) |
| **Minimum Spanning Trees (Prim & Kruskal)** | [13-2-greedy-prim_mst](13-2-greedy-prim_mst/README.md), [14-2-greedy-kruskal_mst](14-2-greedy-kruskal_mst/README.md) |
| **QuickSort, Linear-Time Selection & Karger Min-Cut** | [03-quick-sort](03-quick-sort/README.md), [04-selection](04-selection/README.md), [05-graph-mincut](05-graph-mincut/README.md) |
| **Union-Find (Union-by-Rank & Path Compression)** | [14-1-union-find](14-1-union-find/README.md) |

---

## References

- [Coursera — Algorithms Specialization, Stanford University](https://www.coursera.org/specializations/algorithms)
- [Algorithms Illuminated (Tim Roughgarden)](http://www.algorithmsilluminated.org/)
- [Test Cases Repository (`beaunus/stanford-algs`)](https://github.com/beaunus/stanford-algs)

---
<p><sub><em>Nov–Dec 2020, Jan 2021, rev. 2026 — Corto Inc</em></sub></p>

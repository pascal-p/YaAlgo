# Kruskal's Minimum Spanning Tree Algorithm

**[Assignments Hub](../README.md)** | **[Course Guide (C03 — Week 2)](../../C03/w02/README.md)** | **Module**: Companion Algorithm

---

## Overview

Julia implementations of **Kruskal's Minimum Spanning Tree (MST)** algorithm in two variants:
1. **Vanilla (`ug_kruskal-vanilla.jl`)**: Cycle detection via graph search ($O(mn)$).
2. **Union-Find (`ug_kruskal-uf.jl`)**: Cycle detection via [Union-Find (`YAUF`/`YAFUF`)](../14-1-union-find/README.md) ($O(m \log n)$).

Directly precedes [Single-Link k-Clustering](../14-3-greedy-single-link-clustering/README.md).

## Files

- [ug_kruskal-uf.jl](julia_orig/ug_kruskal-uf.jl) — Kruskal's MST using Union-Find
- [ug_kruskal-vanilla.jl](julia_orig/ug_kruskal-vanilla.jl) — Kruskal's MST using direct cycle search
- [utils/common.jl](julia_orig/utils/common.jl) — Shared graph/file parsing helpers
- [runtests_ug_kruskal_uf.jl](julia_orig/runtests_ug_kruskal_uf.jl), [runtests_ug_kruskal_vanilla.jl](julia_orig/runtests_ug_kruskal_vanilla.jl) — Test suites

## Running Tests

```bash
julia runtests_ug_kruskal_uf.jl
julia runtests_ug_kruskal_vanilla.jl
```

# Undirected Graph (`YAUG`)

**[Assignments Hub](../README.md)** | **[Course Guide (C03 — Week 1)](../../C03/w01/README.md)** | **Module**: Supporting Data Structure

---

## Overview

Custom Undirected Graph (`YAUG`) library in Julia supporting adjacency-list representation, Breadth-First Search (`un_bfs.jl`), and Connected Components (`un_cc.jl`). Serves as the graph foundation for [Prim's MST](../13-2-greedy-prim_mst/README.md) and [Kruskal's MST](../14-2-greedy-kruskal_mst/README.md).

## Files

- [src/YAUG.jl](julia_orig/src/YAUG.jl) — Module entry point (`YAUG`)
- [src/un_graph.jl](julia_orig/src/un_graph.jl) — Undirected graph representation
- [src/un_bfs.jl](julia_orig/src/un_bfs.jl) — Breadth-First Search
- [src/un_cc.jl](julia_orig/src/un_cc.jl) — Connected Components
- [runtests.jl](julia_orig/runtests.jl), [runtests_uncc.jl](julia_orig/runtests_uncc.jl) — Unit test suites

## Running Tests

```bash
julia runtests.jl
julia runtests_uncc.jl
```

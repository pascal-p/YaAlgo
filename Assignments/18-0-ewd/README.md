# Edge-Weighted Directed Graph (`YA_EWD`)

**[Assignments Hub](../README.md)** | **[Course Guide (C04 — Week 1)](../../C04/w01/README.md)** | **Module**: Supporting Data Structure

---

## Overview

Custom Edge-Weighted Directed Graph (`YA_EWD`) library in Julia supporting negative edge weights, directed edge iteration, and extended graph utilities (e.g., adding an artificial source vertex for Johnson's reweighting). Serves as the shared graph representation for:
- [Bellman-Ford Shortest Paths](../18-1-dp-bellman-ford/README.md)
- [Floyd-Warshall APSP](../18-2-dp-apsp-floyd-warshall/README.md)
- [Johnson APSP](../18-3-dp-apsp-johnson/README.md)

## Files

- [src/YA_EWD.jl](julia_orig/src/YA_EWD.jl) — Module entry point (`YA_EWD`)
- [src/abstract_edge_weighted_di_graph.jl](julia_orig/src/abstract_edge_weighted_di_graph.jl) — Abstract graph interface
- [src/edge_weighted_di_graph.jl](julia_orig/src/edge_weighted_di_graph.jl) — Standard edge-weighted digraph
- [src/ext_edge_weighted_di_graph.jl](julia_orig/src/ext_edge_weighted_di_graph.jl) — Extended edge-weighted digraph
- [runtests.jl](julia_orig/runtests.jl) — Unit test suite

## Running Tests

```bash
julia runtests.jl
```

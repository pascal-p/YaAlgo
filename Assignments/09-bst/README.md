# Binary Search Tree (`YAB`)

**[Assignments Hub](../README.md)** | **[Course Guide (C02 — Week 3)](../../C02/w03/README.md)** | **Module**: Supporting Data Structure

---

## Overview

Custom Binary Search Tree (`YAB`) implementation in Julia supporting ordered symbol-table operations and subtree-size augmentation (`size`, `rank`, `select`), built as the foundational data structure for [Median Maintenance (BST)](../10-median-maintenance-bst/README.md).

## Files

- [lib/YAB.jl](julia_orig/lib/YAB.jl) — Module entry point (`YAB`)
- [lib/tnode.jl](julia_orig/lib/tnode.jl) — Tree node representation
- [lib/bst.jl](julia_orig/lib/bst.jl) — Core BST operations (insert, search, min/max, traversal, delete, order statistics)
- [runtests.jl](julia_orig/runtests.jl) — Unit test suite

## Running Tests

```bash
julia runtests.jl
```

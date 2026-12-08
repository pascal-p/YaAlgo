# Hash Table (`YAHT`)

**[Assignments Hub](../README.md)** | **[Course Guide (C02 — Week 4)](../../C02/w04/README.md)** | **Module**: Supporting Data Structure

---

## Overview

Custom separate-chaining Hash Table (`YAHT`) implementation in Julia built on top of [Singly Linked List (`YASLL`)](../11-sllist/README.md), supporting `insert!`, `lookup`, and `delete!` in $O(1)$ expected time. Used as the hash-based backend in [The 2-SUM Problem](../12-2-sum/README.md).

## Files

- [src/YAHT.jl](julia_orig/src/YAHT.jl) — Module entry point (`YAHT`)
- [src/htable.jl](julia_orig/src/htable.jl) — Hash table implementation
- [runtests.jl](julia_orig/runtests.jl) — Unit test suite

## Running Tests

```bash
julia runtests.jl
```

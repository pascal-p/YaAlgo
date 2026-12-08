# Singly Linked List (`YASLL`)

**[Assignments Hub](../README.md)** | **[Course Guide (C02 — Week 4)](../../C02/w04/README.md)** | **Module**: Supporting Data Structure

---

## Overview

Custom Singly Linked List (`YASLL`) implementation in Julia providing $O(1)$ head/tail insertion and traversal primitives. Used as the underlying container for [Hash Table (`YAHT`)](../11-htable/README.md) and [FIFO Queue (`YAQ`)](../11-queue/README.md).

## Files

- [src/YASLL.jl](julia_orig/src/YASLL.jl) — Module entry point (`YASLL`)
- [src/sllist.jl](julia_orig/src/sllist.jl) — Singly linked list implementation
- [runtests.jl](julia_orig/runtests.jl) — Unit test suite

## Running Tests

```bash
julia runtests.jl
```

# FIFO Queue (`YAQ`)

**[Assignments Hub](../README.md)** | **[Course Guide (C02 — Week 4)](../../C02/w04/README.md)** | **Module**: Supporting Data Structure

---

## Overview

Custom FIFO Queue (`YAQ`) implementation in Julia built on [Singly Linked List (`YASLL`)](../11-sllist/README.md), supporting $O(1)$ `enqueue!` and `dequeue!`. Used for breadth-first graph search in [Undirected Graph (`YAUG`)](../13-0-ungraph/README.md).

## Files

- [src/YAQ.jl](julia_orig/src/YAQ.jl) — Module entry point (`YAQ`)
- [src/queue.jl](julia_orig/src/queue.jl) — Queue implementation
- [runtests.jl](julia_orig/runtests.jl) — Unit test suite

## Running Tests

```bash
julia runtests.jl
```

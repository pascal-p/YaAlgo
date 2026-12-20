# Julia Mastery Notes (`julia-notes/`)

> Deepening modern Julia (1.10–1.13) fluency through the `Stanford_Algos` re-implementations — paired Markdown & offline interactive HTML units with flashcards, strict retrieval quizzes, and a living terminology glossary.

- **[Learning Mission](MISSION.md)** — Core goals, target capabilities, and methodology.
- **[Learner Profile & Conventions](PROFILE.md)** — Background, progress snapshot, and quiz/glossary rules.
- **[Living Glossary](reference/glossary.md)** — Idiomatic Julia macros, compiler terms, and contracts (`36` entries).
- **[Personal Julia Style Guide](reference/style-guide.md)** — Living coding style preferences (`∈`, `ix/jx/kx`, Unicode math, one-liners, implicit returns).

---

## Units & Curriculum Roadmap

| Unit | Status | Topic | Grounded In | Lesson |
| :---: | :---: | :--- | :--- | :--- |
| **01** | **Live** | `@inbounds`, Bounds Checking, SIMD & the Public-Boundary Pattern | `Karatsuba.jl`, `MergeSort.jl`, `Strassen.jl` | [01-inbounds-and-bounds-checking.md](lessons/01-inbounds-and-bounds-checking.md) |
| **02** | **Live** | `@views`, `SubArray` & Column-Major Memory Layout | `Karatsuba.jl`, `Strassen.jl` | [02-views-subarray-and-column-major.md](lessons/02-views-subarray-and-column-major.md) |
| **03** | **Live** | Type Stability, `UnionAll`, `JET` & Compiler Inference | `MergeSort.jl`, `Strassen.jl`, `Karatsuba.jl` | [03-type-stability-unionall-and-jet.md](lessons/03-type-stability-unionall-and-jet.md) |
| **04** | **Live** | Exact Integer Math, `Base.widen`, `promote_type` & Overflow Safety | `Karatsuba.jl`, `Strassen.jl`, `MergeSort.jl` | [04-exact-math-widen-and-overflow.md](lessons/04-exact-math-widen-and-overflow.md) |
| **05** | **Live** | Multiple Dispatch, Comparator Specialization (`cmp::F`) & `Base` Contracts | `MergeSort.jl`, `Karatsuba.jl`, `Strassen.jl` | [05-multiple-dispatch-specialization-and-base-contracts.md](lessons/05-multiple-dispatch-specialization-and-base-contracts.md) |
| **06** | **Live** | Allocation-Free Workspace Patterns (Scratch Buffers & `resize!` Pitfalls) | `MergeSort.jl`, `Strassen.jl`, `Karatsuba.jl` | [06-allocation-free-workspaces-and-resize-pitfalls.md](lessons/06-allocation-free-workspaces-and-resize-pitfalls.md) |

---

## Validation

Run from `Stanford_Algos/`:
```bash
julia julia-notes/tools/check_notes.jl
```
Verifies `.md` ↔ `.html` file pairing, relative links, glossary `#anchor` resolution, and HTML quiz metadata.



---
<p><sub><em>2026, Corto Inc</em></sub></p>


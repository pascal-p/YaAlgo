# Learner Profile & Authoring Conventions

## Learner Background
- **Day-to-day:** Python, TypeScript (high fluency in dynamic typing, GC, reference semantics).
- **Systems & Functional Foundations:**
  - **C & Rust:** Deep intuition for pointers, memory layout, stack vs. heap, cache lines, undefined behavior, and zero-cost abstractions. Prefer C/Rust mechanical comparisons over simplified metaphors.
  - **Lisp & Julia (prior 1.0–1.6 era):** Comfortable with multiple dispatch, macros, recursion, and functional pipelines. Goal is to update to modern Julia (1.10–1.13) and deepen compiler/performance intuition.
- **Primary Vehicle:** Clean-room modernization of `Stanford_Algos/Assignments/` (16 graded PAs + companion algorithms & data structures).

## Current Modernization Snapshot (Updated 2026-12-20)
- **Completed Assignments (Audit + Modern Julia + Shared Tests + `JET` clean):**
  - `01-karatsuba-int-mult` — `Base.widen`, unsigned-safe differences, public-boundary validation + private `_karatsuba` kernel, `Vector{UInt8}` + `@view` splits, `resize!` zero-fill fix.
  - `01-merge-sort` — `!` in-place mutation contract, single scratch buffer with left-half-only copy, insertion-sort cutoff, stability via `isless` only (`rev = true`), comparator specialization `cmp::F`.
  - `01-strassen-algo` — 3-buffer per-level workspace, zero-copy `@view` quadrants, column-major `j, k, i` base case, `nextpow(2, n)`, `AbstractMatrix{<:Number}` + `DimensionMismatch`.
- **Units Authored:**
  - `01-inbounds-and-bounds-checking` — `@inbounds`, Bounds Checking, SIMD & the Public-Boundary Pattern.
  - `02-views-subarray-and-column-major` — `@views`, `SubArray` & Column-Major Memory Layout.
  - `03-type-stability-unionall-and-jet` — Type Stability, `UnionAll`, `JET` & Compiler Inference.
  - `04-exact-math-widen-and-overflow` — Exact Integer Math, `Base.widen`, `promote_type` & Overflow Safety.
  - `05-multiple-dispatch-specialization-and-base-contracts` — Multiple Dispatch, Comparator Specialization (`cmp::F`) & `Base` Contracts.
  - `06-allocation-free-workspaces-and-resize-pitfalls` — Allocation-Free Workspace Patterns (Scratch Buffers & `resize!` Pitfalls).

## Authoring & Quiz Conventions
- **Content Parity:** `.md` and `.html` files must stay 100% in sync on content, differing only in presentation richness (interactive flashcards/quizzes and visual styling in `.html`; collapsible `<details>` blocks in `.md`).
- **Strict Retrieval Quizzes:** Equal or closely matched option length, varied correct-answer positions, zero formatting clues, immediate per-option explanations via `window.EXPLANATIONS` and `assets/synthesis.js`.
- **Glossary Linking Rule:** On every lesson page, link the **first prose occurrence** of any glossary term (outside headings and `<code>`/`<pre>` blocks) to `../reference/glossary.html#<slug>` in HTML and `../reference/glossary.md#<slug>` in Markdown.
- **Validation:** Run `julia julia-notes/tools/check_notes.jl` after every addition or edit to verify `.md`/`.html` pairing, relative links, glossary anchors, and quiz metadata.

# Learning Mission: Modern Julia Mastery (`Stanford_Algos`)

## Core Purpose & Motivation
Update and deepen fluency in **modern, idiomatic Julia (1.10–1.13)** by systematically auditing, refactoring, and re-implementing the Stanford Algorithms Specialization (`Assignments/`). Rather than reviewing beginner syntax, this workspace targets the mechanical mental models that turn working Julia scripts into fast, allocation-free, type-stable, and cleanly dispatched code.

## Target Capabilities
1. **Type Stability & Compiler Inference**: Writing functions whose return types depend strictly on argument types, eliminating dynamic dispatch and `UnionAll` / container instabilities, and verifying hot paths with `JET` and `@code_warntype`.
2. **Zero-Allocation & Cache-Friendly Memory Patterns**: Mastering `@views` (`SubArray`), column-major loop ordering, reusable scratch buffers, `resize!` initialization invariants, and safe `@inbounds` / SIMD vectorization.
3. **Idiomatic Multiple Dispatch & `Base` Contracts**: Designing small, composable methods over abstract types (`AbstractVector`, `AbstractMatrix`, `Integer`), specializing higher-order functions (`cmp::F`), respecting `!` mutation contracts, and throwing standard exceptions (`ArgumentError`, `DimensionMismatch`, `BoundsError`).
4. **Exact Numeric & Algorithmic Safety**: Preventing fixed-width integer overflow and unsigned underflow with `Base.widen`, `promote_type`, and exact integer operations (`divrem`, `ndigits`, `nextpow`, `isqrt`, bitwise ops) instead of lossy floats.

## Learning Grounding & Methodology
- **Grounded in real code:** Every unit pulls concrete before/after examples directly from our `julia_orig/` vs. `julia/src/` re-implementations under `Assignments/`.
- **Dual-format, content-synced units:** Every unit lives as both `.md` (Emacs/terminal/GitHub) and offline interactive `.html` (Tufte typography, Julia syntax highlighting, flashcards, and Focus Mode retrieval quizzes via `assets/synthesis.js`).
- **Active recall & living glossary:** Reinforce durable mastery through repeated flashcard drills, strict retrieval quizzes, micro-challenges, and a living terminology glossary (`reference/glossary.{md,html}`) hyperlinked from every unit.

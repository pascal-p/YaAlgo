# Personal Julia Style Guide

**[Index](../README.md)** | **[Glossary](glossary.md)**

Living reference of personal Julia coding style preferences for `Assignments/*/julia/src/` and `julia-notes/`. Keep this guide concise and grow it over time as new idioms solidify.

---

## 1. Loops & Indexing
- **Membership & iteration operator:** Prefer `∈` over `in` or `=`:
  ```julia
  # Preferred
  for ix ∈ 1:n
  for ix ∈ eachindex(v)

  # Avoid
  for i = 1:n
  for i in 1:n
  ```
- **Loop index names:** Prefer `ix`, `jx`, `kx` for integer/array loop indices (clearer to search and visually distinct from `i`/`1`/`im`).
- **Generic array iteration:** Prefer `eachindex(v)` or `axes(M, 1)` over `1:length(v)` when accepting arbitrary `AbstractArray`s.

---

## 2. Unicode & Mathematical Notation
- **Comparison & numeric operators:** Prefer Unicode operators where they improve readability:
  - `≤` (rather than `<=`), `≥` (rather than `>=`), `≠` (rather than `!=`)
  - `∈`, `∉`, `÷`, `⊻` (XOR), `≈` (approximate equality)
- **Mathematical subscripts:** Use subscripts (`x₁, x₀`, `P₁..P₇`) when matching formulas from lectures or papers (`Karatsuba`, `Strassen`), without overdoing it.
- **Comments:** Mathematical symbols (`∀`, `∃`, `≡`, `⟹`, `⟺`) are encouraged in comments when they make invariants more precise and terser.

---

## 3. Functions & Control Flow
- **One-liner functions:** Prefer short-form assignment syntax for single-expression functions:
  ```julia
  # Preferred
  foo(x) = x^2 + 1

  # Avoid
  function foo(x)
      x^2 + 1
  end
  ```
- **Implicit final return:** Omit `return` on the final expression of a function (Julia returns the last evaluated expression by default). Use explicit `return` **only** for early exits:
  ```julia
  function _strip_zeros!(v::Vector{UInt8})::Vector{UInt8}
      while length(v) > 1 && @inbounds(v[end]) == 0x00
          pop!(v)
      end
      v
  end
  ```
- **Short-circuit guards:** Prefer concise guard clauses over nested `if` blocks:
  ```julia
  cutoff ≥ 1 || throw(ArgumentError("cutoff must be ≥ 1, got $cutoff"))
  length(v) ≤ 1 && return v
  ```

---

## 4. Formatter Notes (`JuliaFormatter.jl`)
- `JuliaFormatter` preserves `∈`, `≤`/`≥`/`≠`, one-liner function definitions, and implicit final returns.
- Note that `JuliaFormatter` rewrites `for i in ...` to `for i = ...` by default — using `∈` avoids that churn altogether.

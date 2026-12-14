# Stanford Algorithms Specialization (`Stanford_Algos`)

## Interaction Mode (Coach by Default)
- Operate in **Coach** mode: collaborate, review, ask clarifying questions, and guide with targeted hints or proposed snippets/diffs.
- Apply file edits, creations, or deletions **only when the user explicitly asks** to implement or apply them.

## Repository Map
- `README.md` — specialization index and course-to-assignment mapping.
- `C0[1-4]/w0[1-4]/README.md` — weekly lecture notes and assignment specs.
- `C0[1-4]/w0[1-4]/BLUEPRINT.md` — reference design sketches for modern Julia (and future Rust) re-implementations; treat as a starting point to discuss, not a rigid spec.
- `Assignments/Project.toml` — shared Julia project environment (`julia --project=.` from `Assignments/`).
- `Assignments/tools/check.jl` — unified syntax, `JuliaFormatter`, `JET`, and test runner (`--help` for all flags).
- `julia-notes/` — modern Julia mastery workspace (`README.md`/`index.html`, `lessons/*.{md,html}`, `reference/glossary.{md,html}`, `reference/style-guide.md`, `tools/check_notes.jl`); keep `.md`/`.html` pairs content-synced, add newly encountered Julia terms to the glossary, and follow `reference/style-guide.md` when authoring `julia/src/`.

## Per-Assignment Layout (`Assignments/<NN-name>/`)
- `julia_orig/` — original 2020–2021 Julia solution. Treat as mostly read-only and preserve its original style; modify **only** to fix correctness bugs.
- `julia/src/` — modern, idiomatic Julia re-implementation.
- `test/runtests.jl` — single shared test suite parameterized by target (`--orig` / `--modern`) via `tools/check.jl`.
- `README.md` — problem statement, summary comparing original vs. modern implementations, and lessons learned.
- Pluto notebooks are out of scope.

## Check Runner (`Assignments/tools/check.jl`)
Run from `Assignments/`:
- `julia --project=. tools/check.jl <project> --orig --jet`
- `julia --project=. tools/check.jl <project> --modern --fmt --jet`
- Use `#! format: off` / `#! format: on` around hand-aligned test tables.

## Per-Assignment Modernization Sequence
1. **Baseline Audit & Red Tests (`julia_orig/`)**
   - Run `tools/check.jl <project> --orig --jet` and review `julia_orig/` for correctness, overflow, boundary, and edge-case bugs.
   - Migrate/consolidate tests into `test/runtests.jl` and add failing (**red**) tests demonstrating each bug before fixing.
   - Fix bugs in `julia_orig/` while preserving its original style.
   - **Done when:** `tools/check.jl <project> --orig` passes all tests, including the new regression tests.
2. **Modern Idiomatic Julia (`julia/src/`)**
   - Review the corresponding `C0*/w0*/BLUEPRINT.md` together and agree on the public API, data representation, and algorithmic trade-offs.
   - Implement under `julia/src/` and ensure the shared `test/runtests.jl` exercises both implementations cleanly.
   - **Done when:** `tools/check.jl <project> --modern --fmt --jet` exits `0` and `--orig` still passes.
3. **Documentation (`README.md`)**
   - Update `Assignments/<project>/README.md` with a concise comparison of the original and modern approaches and key lessons learned.
   - **Done when:** `README.md` reflects both implementations and any bugs fixed.

## Idiomatic Julia Conventions (`julia/src/`)
- **Dispatch & signatures:** Prefer small methods specialized on abstract/concrete types (`AbstractVector`, `Integer`, etc.) over `if`/`elseif` type checks or over-constrained `{T}`; avoid type piracy.
- **Type stability & allocations:** Keep return types concrete and predictable (verify hot paths with `JET` / `@code_warntype`); use `@views`, broadcasting, and `eachindex` to avoid unnecessary copies; return concrete empty collections (`UInt8[]`, not `[]`).
- **Exact math & safety:** Prefer exact integer ops (`divrem`, `ndigits`, `isqrt`, bitwise ops) over floats; guard against fixed-width integer overflow.
- **`Base` contracts:** Explicitly `import Base: ...` to extend `Base` methods; `!` functions mutate and return the target; non-mutating functions avoid aliasing inputs.
- **Errors & docs:** Throw specific standard exceptions (`ArgumentError`, `DomainError`, `BoundsError`); place `"""..."""` docstrings directly above `function` definitions with a 4-space indented signature.

# lean4-axiom-audit-repro

Standalone Lean 4 reproducers showing how a **provably false toy theorem** (`JokeRiemannHypothesis`, shaped like Mathlib's `RiemannHypothesis` statement, accompanied by an axiom-free disproof `joke_rh_is_false : ¬ JokeRiemannHypothesis`) can compile at exit `0` and be reported by `#print axioms` as axiom-free on Lean **`v4.37.1`** and **`v4.39.0-nightly-2026-12-29`**.

> **Important scope note:** These are **not** kernel soundness bugs against the standalone export checker. On the circular and `debug.skipKernelTC` fixtures, `leanchecker --from-export` and `leanchecker-paranoid --from-export` both reject the exported proofs with exit code `1`. These reproducers test Lean's **compilation, module import, and `#print axioms` reporting surface**.

## Tested versions

| Label | Commit | Published (UTC) | macOS arm64 archive SHA-256 |
|---|---|---|---|
| `v4.37.1` (latest stable checked) | `6be762c4573d467cf3159beda61a8e74cc269a36` | `2026-12-17T13:52:55Z` | `0df6123af7fc756bd9f5688afebf700f1bf6412d997e581b27e341afb45c8a75` |
| `nightly-2026-12-29` (`v4.39.0`) | `860662e59ae70f0909ab9dfe0bac780c7d330e52` | `2026-12-29T11:34:06Z` | `9eece0f72e02235b464d6ffd57d5f45e0fa8ca43779307175e935d57008d2f7a` |

## Results

| Fixture (upstream issue) | `v4.37.1` | `nightly-2026-12-29` | `leanchecker` / `-paranoid --from-export` |
|---|---|---|---|
| `cases/s9_choice` ([lean4#15226](https://github.com/leanprover/lean4/issues/15226)) | `S9` and `joke_rh_uses_S9` report no axioms (`S9.mk` reports `[Classical.choice]`) | Fixed ([lean4#17141](https://github.com/leanprover/lean4/pull/17141)): all report `[Classical.choice]` | n/a |
| `cases/s0_choice_control` | All report `[Classical.choice]` | All report `[Classical.choice]` | n/a |
| `cases/dup_noncyclic` ([lean4#15652](https://github.com/leanprover/lean4/issues/15652)) | `GoodFirst` prints `sorry` body / no axioms; `BadFirst` prints `rfl` / `[sorryAx]` | Fixed ([lean4#15556](https://github.com/leanprover/lean4/pull/15556)): `GoodFirst` = `[sorryAx]`, `BadFirst` = none | n/a |
| `cases/joke_rh_cycle` ([lean4#17530](https://github.com/leanprover/lean4/issues/17530), `sorry`) | `Main` exits `0`, circular bodies, reports `[sorryAx]` (stale `Ab` cache) | `Main` exits `0`, `joke_riemann_hypothesis` reports **no axioms**, `joke_contradiction` = `[propext]` | Rejected (`exit 1`): `unknown constant 'rh_step_A'` |
| `cases/joke_rh_cycle_axiom` ([lean4#17530](https://github.com/leanprover/lean4/issues/17530), `oracle_A`/`oracle_B`, 0 warnings) | `Main` exits `0`, circular bodies, reports `[oracle_A]` only (`oracle_B` dropped) | `Main` exits `0`, zero warnings across all 6 files, `joke_riemann_hypothesis` reports **no axioms**, `joke_contradiction` = `[propext]` | Rejected (`exit 1`): `unknown constant 'rh_step_A'` |
| `cases/heartbeat_timeout` ([lean4#17623](https://github.com/leanprover/lean4/issues/17623)) | `exit 1`, `theorem joke_rh_timeout : sorry := sorry`, `#print axioms` reports **no axioms** | Same | n/a |
| `cases/trust0_skip` ([lean4#17456](https://github.com/leanprover/lean4/issues/17456), `debug.skipKernelTC`) | `lean --trust=0` exits `0`, `joke_rh_forged` reports **no axioms** | Same | Rejected (`exit 1`): `declaration type mismatch` |
| `cases/innocent_evil_rh` ([lean4#17089](https://github.com/leanprover/lean4/issues/17089), [lean4#17093](https://github.com/leanprover/lean4/issues/17093)) | `Victim` exits `0`, reports no axioms; control without `Innocent` reports `[mk2._boxed]` | Both `Victim` and `ControlNoInnocent` exit `0` and report no axioms (`CollectAxioms.lean:182` drops `unresolved`) | `Victim.exp` alone exits `0` (contains 1 un-expanded axiom entry; full multi-module `lake check` was not run) |

## Why `joke_rh_cycle_axiom` works after `#17141`

In `src/Lean/Environment.lean` (`resolveImportedEntry` / `subsumesInfo`), merging duplicate imported theorems assumes proof irrelevance without checking acyclicity of the combined environment:

- `Aa`: `rh_step_A := oracle_A`
- `Ab`: `rh_step_B := oracle_B`
- `Ac` (imports `Aa`): `rh_step_B := rh_step_A` (replaces `Ab`)
- `Ad` (imports `Ab`): `rh_step_A := rh_step_B` (replaces `Aa`)

In `Main` (importing `Ab`, `Ac`, `Ad`), both `oracle_A` and `oracle_B` disappear from the kept theorem bodies, leaving `rh_step_A := rh_step_B` and `rh_step_B := rh_step_A`. Even a cycle-safe Tarjan SCC walk finds zero axioms in that component.


## Real Mathlib `RiemannHypothesis` run (`mathlib-rh/`)

See [`mathlib-rh/README.md`](mathlib-rh/README.md) and [`mathlib-rh/results.json`](mathlib-rh/results.json) for the same [`lean4#17530`](https://github.com/leanprover/lean4/issues/17530) and [`lean4#17089`](https://github.com/leanprover/lean4/issues/17089) reproducers targeting the **unmodified** `Mathlib.NumberTheory.LSeries.RiemannZeta.RiemannHypothesis` on Lean `v4.38.0-rc2` (`f0762daa8872`) + Mathlib `v4.38.0-rc2` (`3b556f815b81`).

On `mathlib-rh/cases/cycle_axiom`:
- All 5 files compile at exit `0` with **zero warnings**.
- `#print axioms riemannHypothesis` prints **`[propext, Classical.choice, Quot.sound]`** (only the three standard Lean axioms).
- `leanchecker --from-export` and `leanchecker-paranoid --from-export` both **reject** it (`exit 1`: `while replaying declaration 'rh_part_A': (kernel) unknown constant 'rh_part_B'`).

## Run locally

```bash
LEAN_BIN=/path/to/lean ./run_repro.sh
```

No Mathlib or Lake dependency is required. Captured raw outputs are in `results.json` and `joke_rh_audit.html`.

## Related upstream Lean 4 references

- [#15226](https://github.com/leanprover/lean4/issues/15226) · [#15556](https://github.com/leanprover/lean4/pull/15556) · [#15652](https://github.com/leanprover/lean4/issues/15652) · [#17141](https://github.com/leanprover/lean4/pull/17141)
- [#17089](https://github.com/leanprover/lean4/issues/17089) · [#17093](https://github.com/leanprover/lean4/issues/17093) · [#17456](https://github.com/leanprover/lean4/issues/17456) · [#17530](https://github.com/leanprover/lean4/issues/17530) · [#17623](https://github.com/leanprover/lean4/issues/17623)

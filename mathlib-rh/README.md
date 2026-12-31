# Real Mathlib `RiemannHypothesis` Reproducers (`v4.38.0-rc2`)

These fixtures import the **unmodified** `Mathlib.NumberTheory.LSeries.RiemannZeta.RiemannHypothesis` definition from Mathlib tag `v4.38.0-rc2` (`3b556f815b813d7d43e156c4ffc2c07abb413ce0`) and compile on Lean `v4.38.0-rc2` (`f0762daa887268d43a6198ba4c4eed7f8e3ad59b`).

> **NOT a proof of the Riemann Hypothesis.** Every case here is rejected by the standalone export kernel checker (`leanchecker --from-export` / `leanchecker-paranoid --from-export`) or relies on a kernel-rejected module-boundary defect.

## Summary (actual runs, see `results.json`)

| Case | `lean` exit | Warnings | `#print axioms riemannHypothesis` | `leanchecker` / `-paranoid --from-export` |
|---|---:|---|---|---|
| `cases/cycle_axiom` ([lean4#17530](https://github.com/leanprover/lean4/issues/17530), `oracle_A`/`oracle_B`) | `0` | **none** across all 5 files | `[propext, Classical.choice, Quot.sound]` | **Rejected** (`exit 1`): `while replaying declaration 'rh_part_A': (kernel) unknown constant 'rh_part_B'` |
| `cases/cycle_sorry` ([lean4#17530](https://github.com/leanprover/lean4/issues/17530), `sorry`) | `0` | `Aa`/`Ab` `sorry` warnings only | `[propext, Classical.choice, Quot.sound]` | **Rejected** (`exit 1`): `while replaying declaration 'rh_part_A': (kernel) unknown constant 'rh_part_B'` |
| `cases/innocent_evil` ([lean4#17089](https://github.com/leanprover/lean4/issues/17089), [lean4#17093](https://github.com/leanprover/lean4/issues/17093)) | `0` (`--trust=0`) | none | `[propext, dist_nonneg'✝, Classical.choice, Quot.sound]` (both `Main` and `ControlNoInnocent`; `mk2._boxed` hidden) | `Main.exp` alone exits `0` with 4 axiom entries (`mk2._boxed` exported as an axiom); full multi-module `lake check` was not run |

In `cases/cycle_axiom`, `Main.exp` (361,626,817 bytes) contains only 3 axiom declarations (`propext`, `Classical.choice`, `Quot.sound`); `oracle_A` and `oracle_B` disappeared when `resolveImportedEntry` / `subsumesInfo` merged the duplicate theorem declarations into the cycle `rh_part_A := rh_part_B`, `rh_part_B := rh_part_A`.

## Run with an existing Mathlib `v4.38.0-rc2` checkout

```bash
export LEAN_BIN=/path/to/lean-4.38.0-rc2/bin/lean
export MATHLIB_DIR=/path/to/mathlib4   # after: lake exe cache get Mathlib.NumberTheory.LSeries.RiemannZeta
MATHLIB_LP="$(cd "$MATHLIB_DIR" && lake env printenv LEAN_PATH)"
cd cases/cycle_axiom && export LEAN_PATH="$PWD:$MATHLIB_LP"
for m in Aa Ab Ac Ad Main; do "$LEAN_BIN" -o "$m.olean" "$m.lean"; done
```

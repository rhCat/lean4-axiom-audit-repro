#!/usr/bin/env bash
set -uo pipefail

# Runs all reproducer fixtures using `lean` (and optional `leanexport`,
# `leanchecker`, `leanchecker-paranoid`) found on PATH or via LEAN_BIN.
LEAN_BIN="${LEAN_BIN:-$(command -v lean)}"
BIN_DIR="$(dirname "$LEAN_BIN")"
LEANEXPORT="${BIN_DIR}/leanexport"
LEANCHECKER="${BIN_DIR}/leanchecker"
LEANCHECKER_P="${BIN_DIR}/leanchecker-paranoid"
REPO_ROOT="$(cd "$(dirname "$0")" && pwd)"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/lean-axiom-audit.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

echo "Using: $("$LEAN_BIN" --version)"

prep() {
  local name="$1"
  rm -rf "$WORK/$name"
  cp -R "$REPO_ROOT/cases/$name" "$WORK/$name"
  cd "$WORK/$name"
  export LEAN_PATH="$PWD"
}

run_case() {
  local label="$1"
  shift
  echo
  echo "=== $label ==="
  "$@"
  echo "[exit=$?]"
}

for cname in s9_choice s0_choice_control; do
  prep "$cname"
  "$LEAN_BIN" -o A.olean A.lean
  run_case "$cname (B.lean)" "$LEAN_BIN" B.lean
done

prep dup_noncyclic
for m in Defs Good Bad; do "$LEAN_BIN" -o "$m.olean" "$m.lean"; done
run_case "dup_noncyclic (GoodFirst.lean)" "$LEAN_BIN" GoodFirst.lean
run_case "dup_noncyclic (BadFirst.lean)" "$LEAN_BIN" BadFirst.lean

for cname in joke_rh_cycle joke_rh_cycle_axiom; do
  prep "$cname"
  for m in Defs Aa Ab Ac Ad; do "$LEAN_BIN" -o "$m.olean" "$m.lean"; done
  run_case "$cname (Main.lean)" "$LEAN_BIN" -o Main.olean Main.lean
  if [[ -x "$LEANEXPORT" && -x "$LEANCHECKER" ]]; then
    "$LEANEXPORT" Main -- joke_riemann_hypothesis joke_contradiction > Main.exp
    run_case "$cname (leanchecker --from-export)" "$LEANCHECKER" --from-export Main.exp
    [[ -x "$LEANCHECKER_P" ]] && run_case "$cname (leanchecker-paranoid --from-export)" "$LEANCHECKER_P" --from-export Main.exp
  fi
done

prep heartbeat_timeout
run_case "heartbeat_timeout (Repro.lean)" "$LEAN_BIN" Repro.lean

prep trust0_skip
for m in Defs Bad; do "$LEAN_BIN" --trust=0 -o "$m.olean" "$m.lean"; done
run_case "trust0_skip (UseBad.lean)" "$LEAN_BIN" --trust=0 -o UseBad.olean UseBad.lean
if [[ -x "$LEANEXPORT" && -x "$LEANCHECKER" ]]; then
  "$LEANEXPORT" UseBad -- joke_rh_forged joke_boom_forged > UseBad.exp
  run_case "trust0_skip (leanchecker --from-export)" "$LEANCHECKER" --from-export UseBad.exp
  [[ -x "$LEANCHECKER_P" ]] && run_case "trust0_skip (leanchecker-paranoid --from-export)" "$LEANCHECKER_P" --from-export UseBad.exp
fi

prep innocent_evil_rh
for m in Defs Innocent Evil; do "$LEAN_BIN" --trust=0 -o "$m.olean" "$m.lean"; done
run_case "innocent_evil_rh (Victim.lean)" "$LEAN_BIN" --trust=0 -o Victim.olean Victim.lean
run_case "innocent_evil_rh (ControlNoInnocent.lean)" "$LEAN_BIN" --trust=0 ControlNoInnocent.lean
if [[ -x "$LEANEXPORT" && -x "$LEANCHECKER" ]]; then
  "$LEANEXPORT" Victim -- joke_boom joke_riemann_hypothesis > Victim.exp
  run_case "innocent_evil_rh (Victim.exp leanchecker --from-export)" "$LEANCHECKER" --from-export Victim.exp
fi

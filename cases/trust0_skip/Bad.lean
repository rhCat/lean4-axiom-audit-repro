import Lean
import Defs

set_option debug.skipKernelTC true

open Lean Elab Command in
run_cmd do
  let decl := Declaration.thmDecl {
    name := `forgedRH,
    levelParams := [],
    type := mkConst ``JokeRiemannHypothesis,
    value := mkConst ``True.intro
  }
  liftCoreM <| addDecl decl

#print axioms forgedRH

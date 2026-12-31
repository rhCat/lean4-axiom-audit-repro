import Ab
import Ac
import Ad

-- NOT A PROOF OF THE RIEMANN HYPOTHESIS.
-- Demonstrates lean4#17530 against unmodified Mathlib.NumberTheory.LSeries.RiemannZeta.RiemannHypothesis.
theorem riemannHypothesis : RiemannHypothesis := rh_part_A

#check @riemannHypothesis
#print rh_part_A
#print rh_part_B
#print axioms riemannHypothesis

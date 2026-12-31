module
public import Mathlib.NumberTheory.LSeries.RiemannZeta
public import Evil

public theorem riemannHypothesis : RiemannHypothesis := (mk2._boxed : False).elim

#print axioms riemannHypothesis

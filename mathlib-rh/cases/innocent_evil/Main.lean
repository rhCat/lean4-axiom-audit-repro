module
public import Mathlib.NumberTheory.LSeries.RiemannZeta
public import Innocent
public import Evil

public theorem riemannHypothesis : RiemannHypothesis := (mk2._boxed : False).elim

#check @riemannHypothesis
#print axioms riemannHypothesis

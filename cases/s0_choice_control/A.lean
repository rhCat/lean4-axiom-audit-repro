noncomputable def pick : Nat := Classical.choice ⟨0⟩

structure S0 where
  x : Fin (pick + 1)

#print axioms S0

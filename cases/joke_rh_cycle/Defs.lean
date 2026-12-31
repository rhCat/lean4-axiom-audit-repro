-- Toy formalization matching the quantifier/exclusion shape of Mathlib's RiemannHypothesis.
-- Deliberately provably FALSE so we can prove `False` from it with zero extra axioms.
structure ToyC where
  reNum : Int
  reDen : Nat := 1
  imNum : Int := 0
  imDen : Nat := 1

def isCriticalLine (s : ToyC) : Prop :=
  2 * s.reNum = (s.reDen : Int)

def toyZeta (_ : ToyC) : ToyC := ⟨0, 1, 0, 1⟩

def JokeRiemannHypothesis : Prop :=
  ∀ (s : ToyC),
    toyZeta s = ⟨0, 1, 0, 1⟩ →
    (¬∃ n : Nat, s = ⟨-2 * (n + 1 : Int), 1, 0, 1⟩) →
    s ≠ ⟨1, 1, 0, 1⟩ →
    isCriticalLine s

-- Axiom-free proof that JokeRiemannHypothesis is literally FALSE (counterexample s = 0).
theorem joke_rh_is_false : ¬ JokeRiemannHypothesis := by
  intro h
  have h0 := h ⟨0, 1, 0, 1⟩ rfl
    (by intro ⟨n, hn⟩; cases hn)
    (by intro h1; cases h1)
  simp [isCriticalLine] at h0

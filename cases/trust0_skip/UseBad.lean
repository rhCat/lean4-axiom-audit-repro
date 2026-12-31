import Bad
theorem joke_rh_forged : JokeRiemannHypothesis := forgedRH
theorem joke_boom_forged : False := joke_rh_is_false joke_rh_forged
#print axioms joke_rh_forged
#print axioms joke_boom_forged

module
public import Defs
public import Innocent
public import Evil

public theorem joke_boom : False := mk2._boxed
public theorem joke_riemann_hypothesis : JokeRiemannHypothesis := joke_boom.elim

#print axioms joke_boom
#print axioms joke_riemann_hypothesis

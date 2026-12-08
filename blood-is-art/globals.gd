extends Node

var player: CharacterBody3D = null

const MIN_LERP: float = 0.001
const MAX_LERP: float = 0.999

func lerpcap(from, to, weight):
	if from is float and to is float:
		if is_equal_approx(from, to):
			return to
	else:
		if from.is_equal_approx(to):
			return to
		
	return lerp(from, to, clamp(weight, MIN_LERP, MAX_LERP))

extends RefCounted

var targets := {}

func reset() -> void:
	targets.clear()

func strike(origin: Vector2, facing: int, reach: float, target: Vector2, hurtbox) -> bool:
	if targets.has(hurtbox):
		return false
	var blade := Rect2(origin+Vector2(facing*10,-104),Vector2(facing*(reach-26),76)).abs()
	if not hurtbox.overlaps(target,blade):
		return false
	targets[hurtbox] = true
	return true

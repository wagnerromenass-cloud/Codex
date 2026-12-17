extends RefCounted

# Faixa central de contato, relativa ao apoio dos pés.
var bounds := Rect2(-16,-106,32,80)

func overlaps(feet: Vector2, attack: Rect2) -> bool:
	return Rect2(feet+bounds.position,bounds.size).intersects(attack,true)

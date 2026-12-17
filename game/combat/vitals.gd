extends RefCounted

signal damaged(amount: int)
signal died

var maximum := 100
var hp := 100
var stamina := 100.0
var rest := 0.0

func reset() -> void:
	hp = maximum
	stamina = 100
	rest = 0

func spend(cost: float) -> bool:
	if hp <= 0 or stamina < cost:
		return false
	stamina -= cost
	rest = 0.55
	return true

func recover(dt: float, allowed: bool) -> void:
	rest = maxf(0, rest-dt)
	if hp > 0 and allowed and rest == 0:
		stamina = minf(100, stamina+32*dt)

func damage(amount: int) -> void:
	if hp <= 0 or amount <= 0:
		return
	hp = maxi(0, hp-amount)
	damaged.emit(amount)
	if hp == 0:
		died.emit()

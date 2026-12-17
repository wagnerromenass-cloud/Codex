extends RefCounted

signal damaged(amount: int)
signal died

var maximum := 100
var hp := 100
var stamina := 100.0
var rest := 0.0

# Postura: separada da vida. Sobe com golpes e defesas precisas; desce sozinha após uma pausa sem apanhar.
const POISE_DELAY := 1.5
const POISE_DECAY := 24.0
var poise_max := 100.0
var poise := 0.0
var unhurt := 0.0

func reset() -> void:
	hp = maximum
	stamina = 100
	rest = 0
	poise = 0
	unhurt = 0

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

# Retorna verdadeiro quando a postura enche.
func strain(amount: float) -> bool:
	if hp <= 0 or amount <= 0:
		return false
	poise = minf(poise_max,poise+amount)
	unhurt = 0
	return poise >= poise_max

func settle(dt: float) -> void:
	unhurt += dt
	if unhurt >= POISE_DELAY:
		poise = maxf(0,poise-POISE_DECAY*dt)

func damage(amount: int) -> void:
	if hp <= 0 or amount <= 0:
		return
	hp = maxi(0, hp-amount)
	damaged.emit(amount)
	if hp == 0:
		died.emit()

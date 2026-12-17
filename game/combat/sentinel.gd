extends Node2D

const START := Vector2(790,560)
# Reação ao golpe: parte do empurrão é imediata, o resto desliza. A Sentinela resiste.
const SHOVE_NOW := 0.45
const SHOVE_GLIDE := 13.0
const BOSS_RESIST := 0.5
const WHITE_FLASH := 0.06
const FLASH_TIME := 0.14
# Postura máxima por tipo (soldado, arqueiro, Sentinela) e duração do cambaleio (s).
const POISE := [100.0,70.0,240.0]
const STAGGER_TIME := 1.6
const STAGGER_GLOW := Color(1.75,1.4,0.55)
const TITLES := ["Soldado Corrompido","Arqueiro das Ruínas","Sentinela das Ruínas"]
enum {SOLDIER, ARCHER, BOSS}
var stats := preload("res://combat/vitals.gd").new()
var pose := preload("res://combat/pose.gd").new()
var blade := preload("res://combat/hitbox.gd").new()
var body := preload("res://combat/hurtbox.gd").new()
var footsteps := 0.0
var phase := "idle"
var age := 0.0
var facing := -1
var flash := 0.0
var kind := SOLDIER
var lane := Vector2(50,1500)
var patrol := false
var heavy := false
var warning := 0.65
var reach := 112
var arrow := Vector2.ZERO
var flight := Vector2.ZERO
var drift := 0.0

func _ready() -> void:
	add_child(pose)
	reset()

func reset() -> void:
	deploy(SOLDIER,START,Vector2(50,1500))
	patrol = false

func deploy(role: int, at: Vector2, limits: Vector2) -> void:
	kind = role
	position = at
	lane = limits
	patrol = true
	stats.maximum = [100,76,380][role]
	stats.poise_max = POISE[role]
	stats.reset()
	facing = -1
	flash = 0
	drift = 0
	heavy = false
	flight = Vector2.ZERO
	change("idle")
	show()
	display(8)

func change(next: String) -> void:
	age = 0
	phase = next
	blade.reset()

func hit(amount: int, direction: int, shove := 10.0, strain := 0.0) -> int:
	var executed := phase == "executed"
	if kind == BOSS and phase in ["idle","windup"] and direction == -facing and amount < 40:
		amount = ceili(amount*0.22)
	stats.damage(amount)
	flash = FLASH_TIME
	if kind == BOSS:
		shove *= BOSS_RESIST
	position.x = clampf(position.x+direction*shove*SHOVE_NOW,lane.x,lane.y)
	drift = direction*shove*(1-SHOVE_NOW)
	if stats.hp == 0:
		change("dead")
		flight = Vector2.ZERO
	elif executed:
		stats.poise = 0
		change("hurt")
	elif phase == "stagger":
		pass
	elif stats.strain(strain):
		stagger()
	elif (kind != BOSS and (amount >= 40 or phase == "idle")) or amount >= 58:
		change("hurt")
	return amount

func stagger() -> void:
	change("stagger")
	flight = Vector2.ZERO
	stats.poise = stats.poise_max

# Postura extra sem dano (defesa precisa). Retorna verdadeiro se cambaleou.
func unbalance(amount: float) -> bool:
	if phase in ["stagger","executed","dead"] or not stats.strain(amount):
		return false
	stagger()
	return true

func exposed() -> bool:
	return visible and phase == "stagger" and stats.hp > 0

func advance(dt: float, hero: CharacterBody2D, duel) -> void:
	if not visible:
		return
	age += dt
	flash = maxf(0,flash-dt)
	if phase not in ["stagger","executed"]:
		stats.settle(dt)
	if drift != 0:
		var glide := drift*(1-exp(-SHOVE_GLIDE*dt))
		drift -= glide
		position.x = clampf(position.x+glide,lane.x,lane.y)
		if absf(drift) < 0.5:
			drift = 0
	var aim := hero.position-position
	var distance := absf(aim.x)
	if distance > 930 and phase == "idle" and flight == Vector2.ZERO:
		return
	if flight != Vector2.ZERO:
		arrow += flight*dt
		if duel.body.overlaps(hero.position,Rect2(arrow-Vector2(6,4),Vector2(12,8))):
			duel.receive(int(signf(flight.x)),18)
			flight = Vector2.ZERO
		elif arrow.distance_to(position)>990 or arrow.y>position.y:
			flight = Vector2.ZERO
	var frame := 8
	match phase:
		"idle":
			var stride := 0.0
			if (patrol and hero.position.x<500 and lane.x<1200) or distance > (660 if kind==ARCHER else 390):
				if patrol:
					if position.x <= lane.x or position.x >= lane.y:
						facing = 1 if position.x <= lane.x else -1
					stride = facing*38
			else:
				if distance > 1:
					facing = int(signf(aim.x))
				if kind == ARCHER:
					if distance < 185 and position.x-facing*15 > lane.x and position.x-facing*15 < lane.y:
						stride = -facing*98
					elif distance >= 5:
						warning = 0.87
						change("windup")
				elif aim.y < -75:
					# O jogador está no alto. Recuar para observar a borda sem colar na coluna.
					var side := signf(-aim.x)
					if side==0 or hero.position.x+side*145<lane.x or hero.position.x+side*145>lane.y:
						side = 1.0 if hero.position.x<(lane.x+lane.y)*0.5 else -1.0
					var lookout := clampf(hero.position.x+side*145,lane.x,lane.y)
					stride = clampf((lookout-position.x)*6,-116,116)
				elif distance <= (122 if kind==BOSS else 88) and absf(aim.y)<75:
					heavy = kind==BOSS and not heavy
					warning = (1.08 if heavy else 0.54) if kind==BOSS else 0.65
					reach = (202 if heavy else 144) if kind==BOSS else 112
					change("windup")
				elif distance > 72:
					stride = facing*(84 if kind==BOSS else 104)
			if absf(stride)>0.5:
				var prev_x := position.x
				position.x = clampf(position.x+stride*dt,lane.x,lane.y)
				footsteps += absf(position.x-prev_x)
				frame = 8 + int(footsteps/33.0)%2
		"windup":
			frame = 10 if age>warning*0.22 else 9
			if age >= warning:
				change("strike")
				duel.audio.play("swing")
				if kind == ARCHER:
					arrow = position+Vector2(30*facing,-82)
					flight = Vector2(facing,clampf((aim.y+15)/maxf(distance,40),-0.65,0.65)).normalized()*485
				elif heavy:
					duel.land(position+Vector2(facing*reach*0.7,0))
		"strike":
			frame = 11
			if kind != ARCHER and blade.strike(position,facing,reach,hero.position,duel.body):
				duel.receive(facing,40 if heavy else 26)
			if age >= 0.15:
				change("rest")
		"rest":
			if age<0.16 and kind==SOLDIER:
				frame = 12
			if age >= (1.37 if heavy or kind==ARCHER else 0.85):
				change("idle")
		"hurt":
			frame = 13 if age < 0.13 else 12
			if age >= 0.32:
				change("rest")
		"stagger":
			frame = 13
			if age >= STAGGER_TIME:
				stats.poise = 0
				change("idle")
		"executed":
			frame = 13
			if age >= 2.0:
				stats.poise = 0
				change("idle")
		"dead":
			frame = 14 if age < 0.32 else 15
	display(frame)
	pose.modulate = Color.WHITE
	if phase in ["stagger","executed"]:
		var pulse := 0.5+0.5*sin(age*14) if duel.fx else 1.0
		pose.modulate = Color.WHITE.lerp(STAGGER_GLOW,0.55+0.45*pulse)
	if flash > 0 and duel.fx:
		pose.modulate = Color(2.6,2.6,2.6) if flash > FLASH_TIME-WHITE_FLASH else Color(1.55,0.61,0.48)
	queue_redraw()

func display(frame: int) -> void:
	if kind == SOLDIER:
		pose.show_pose(frame,facing)
	elif kind == ARCHER:
		pose.show_watch([0,1,2+mini(2,int(age*4)),5,0,6,6,7][frame-8],facing)
	else:
		if phase == "rest":
			frame = 13 if heavy else 12
		elif phase == "windup":
			frame = 11 if heavy else 10
		elif phase == "strike":
			frame = 13 if heavy else 12
		elif phase in ["hurt","stagger","executed"]:
			frame = 14
		pose.show_watch(frame,facing)

func _draw() -> void:
	if phase == "dead":
		return
	if flight != Vector2.ZERO:
		var tip := arrow-position
		draw_line(tip,tip-flight*0.16,Color("ff9e4d"),4,true)
		draw_line(tip,tip-flight*0.075,Color.WHITE,3,true)
	if heavy and phase == "strike":
		var alpha := clampf(1-age/0.16,0,1)
		for i in 6:
			var base := Vector2(facing*(60+i*26),-2)
			draw_line(base,base+Vector2(facing*14,-(64-i*6)*alpha),Color(1,0.62,0.34,alpha),7,true)
	if phase == "stagger":
		var ring := 0.5+0.5*sin(age*9)
		draw_arc(Vector2(0,-70),46+ring*8,0,TAU,32,Color(1,0.82,0.36,0.35+0.4*ring),4,true)
	# A identificação e a vida ficam na interface, acima da área jogável.
	if phase=="windup" and kind!=ARCHER:
		draw_rect(Rect2(minf(0,facing*reach),-6,reach,4),Color("f59b46"))

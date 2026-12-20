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
# Soldado: tempos de preparação (s) e dano por padrão. O primeiro ataque de cada encontro é sempre o simples.
const SOLDIER_WARNING := {"single":0.65,"combo2":0.6,"combo3":0.6,"delayed":1.15,"feint":0.5,"unblockable":0.9}
const COMBO_WARNING := 0.38
const SOLDIER_DAMAGE := {"single":26,"combo":20,"delayed":30,"unblockable":34}
const SOLDIER_WEIGHTS := {"single":3.0,"combo2":3.0,"combo3":1.6,"delayed":2.0,"feint":1.4,"unblockable":1.4}
# Reação ao herói: pressiona sem fôlego, hesita (ou tenta furar) contra a guarda.
const PRESSURE_STAMINA := 30.0
const PRESSURE_REST := 0.5
const PRESSURE_SPEED := 1.3
const HESITATE_CHANCE := 0.45
const HESITATE_TIME := 0.55
const RETREAT_SPEED := 150.0
const FEINT_RETREAT := 0.45
const UNBLOCKABLE_GLOW := Color(1.9,0.45,0.4)
# Arqueiro: distância preferida, empurrão de perto, flecha dupla e mira prevendo o movimento.
const ARCHER_KEEP := 270.0
const ARCHER_BACKSTEP := 140.0
const ARCHER_SHOVE_RANGE := 100.0
const ARCHER_SHOVE_WARNING := 0.32
const ARCHER_SHOVE_DAMAGE := 10
const ARCHER_RETREAT := 0.5
const ARCHER_WARNING := 0.87
const DOUBLE_WARNING := 0.42
const ARCHER_WEIGHTS := {"single":3.0,"double":2.0}
const ARROW_SPEED := 485.0
const ARROW_DAMAGE := 18
const LEAD := 0.85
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
var arrow_b := Vector2.ZERO
var flight_b := Vector2.ZERO
var tactics := preload("res://combat/tactics.gd").new()
var pattern := "single"
var combo_left := 0
var unblockable := false
var opened := false
var damage := 26
var retreat_time := 0.0
var pressured := false
var boss := preload("res://combat/boss.gd").new()
var tint := Color.WHITE

func _ready() -> void:
	add_child(pose)
	reset()

func reset() -> void:
	deploy(SOLDIER,START,Vector2(50,1500))
	patrol = false

func deploy(role: int, at: Vector2, limits: Vector2) -> void:
	phase = "idle"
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
	flight_b = Vector2.ZERO
	opened = false
	pattern = "single"
	combo_left = 0
	unblockable = false
	tint = Color.WHITE
	boss.reset()
	tactics.reset()
	change("idle")
	show()
	display(8)

func change(next: String) -> void:
	if next not in ["windup","strike"]:
		combo_left = 0
		unblockable = false
	# Interrompido no ar (fase nova, morte): volta ao chão.
	if phase == "leap" and next != "leap":
		position.y = boss.ground
	age = 0
	phase = next
	blade.reset()

# Some da arena sem morte visível (reinício ou fim do chefe).
func dismiss() -> void:
	stats.hp = 0
	change("dead")
	flight = Vector2.ZERO
	flight_b = Vector2.ZERO
	hide()

func hit(amount: int, direction: int, shove := 10.0, strain := 0.0) -> int:
	if kind == BOSS and phase == "roar":
		flash = FLASH_TIME
		return 0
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
		flight_b = Vector2.ZERO
	elif kind == BOSS and boss.escalate(self):
		pass
	elif phase == "leap":
		pass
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
	stats.poise = stats.poise_max

# Postura extra sem dano (defesa precisa). Retorna verdadeiro se cambaleou.
func unbalance(amount: float) -> bool:
	if phase in ["stagger","executed","dead","leap","intro","roar"] or not stats.strain(amount):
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
	if distance > 930 and phase == "idle" and flight == Vector2.ZERO and flight_b == Vector2.ZERO:
		return
	pressured = duel.stats.stamina < PRESSURE_STAMINA or duel.exhausted
	if kind == BOSS:
		boss.wave_step(self,dt,hero,duel)
		if boss.roar_pending:
			boss.roar_pending = false
			duel.audio.roar(boss.stage)
			duel.message("A Sentinela se enfurece" if boss.stage==2 else "A Sentinela desperta seu último eco")
			duel.notice_time = 1.6
			if duel.fx:
				duel.shake = maxf(duel.shake,boss.ROAR_SHAKE)
	if flight != Vector2.ZERO:
		arrow += flight*dt
		if duel.body.overlaps(hero.position,Rect2(arrow-Vector2(6,4),Vector2(12,8))):
			duel.receive(int(signf(flight.x)),ARROW_DAMAGE)
			flight = Vector2.ZERO
		elif arrow.distance_to(position)>990 or arrow.y>position.y:
			flight = Vector2.ZERO
	if flight_b != Vector2.ZERO:
		arrow_b += flight_b*dt
		if duel.body.overlaps(hero.position,Rect2(arrow_b-Vector2(6,4),Vector2(12,8))):
			duel.receive(int(signf(flight_b.x)),ARROW_DAMAGE)
			flight_b = Vector2.ZERO
		elif arrow_b.distance_to(position)>990 or arrow_b.y>position.y:
			flight_b = Vector2.ZERO
	var frame := 8
	match phase:
		"idle":
			var stride := 0.0
			# Entrada do chefe assim que o herói entra no seu campo, mesmo durante a patrulha.
			if kind == BOSS and not boss.introduced and distance < boss.INTRO_RANGE and absf(aim.y) < 200:
				boss.introduced = true
				facing = int(signf(aim.x)) if distance > 1 else facing
				change("intro")
				duel.audio.roar(1)
			elif (patrol and hero.position.x<500 and lane.x<1200) or distance > (660 if kind==ARCHER else (695 if kind==SOLDIER else 390)):
				if patrol:
					if position.x <= lane.x or position.x >= lane.y:
						facing = 1 if position.x <= lane.x else -1
					stride = facing*38
			else:
				if distance > 1:
					facing = int(signf(aim.x))
				if kind == ARCHER:
					var room := position.x-facing*15 > lane.x and position.x-facing*15 < lane.y
					if distance < ARCHER_SHOVE_RANGE and absf(aim.y) < 75:
						plan_archer_shove()
					elif distance < ARCHER_KEEP and room and opened:
						stride = -facing*ARCHER_BACKSTEP
					elif distance < 185 and room:
						stride = -facing*98
					elif distance >= 5:
						plan_archer()
				elif aim.y < -75:
					# O jogador está no alto. Recuar para observar a borda sem colar na coluna.
					var side := signf(-aim.x)
					if side==0 or hero.position.x+side*145<lane.x or hero.position.x+side*145>lane.y:
						side = 1.0 if hero.position.x<(lane.x+lane.y)*0.5 else -1.0
					var lookout := clampf(hero.position.x+side*145,lane.x,lane.y)
					stride = clampf((lookout-position.x)*6,-116,116)
				elif distance <= (122 if kind==BOSS else 88) and absf(aim.y)<75:
					if kind == SOLDIER:
						plan_soldier(duel)
					else:
						boss.plan(self,duel)
				elif kind == BOSS and boss.stage == 3 and distance < 520 and distance > 200 and absf(aim.y) < 75 and boss.summoned:
					# Fase 3: salta sobre o herói que mantém distância.
					boss.begin(self,"leap")
				elif distance > 72:
					stride = facing*(84*boss.SPEED[boss.stage-1] if kind==BOSS else (306 if distance>215 else 162)*(PRESSURE_SPEED if pressured else 1.0))
			if absf(stride)>0.5:
				var prev_x := position.x
				position.x = clampf(position.x+stride*dt,lane.x,lane.y)
				footsteps += absf(position.x-prev_x)
				frame = 8 + int(footsteps/33.0)%2
		"windup":
			frame = 10 if age>warning*0.22 else 9
			if pattern == "delayed" and age < warning*0.8:
				frame = 9
			if pattern == "feint" and age >= warning:
				retreat_time = FEINT_RETREAT
				change("retreat")
			elif kind == BOSS and pattern == "leap" and age >= warning:
				duel.audio.play("swing")
				boss.take_off(self,hero)
			elif age >= warning:
				change("strike")
				duel.audio.play("swing")
				if kind == ARCHER and pattern != "shove":
					shoot(hero)
				elif heavy:
					duel.land(position+Vector2(facing*reach*0.7,0))
					if kind == BOSS and pattern == "wave":
						boss.launch_wave(self)
		"strike":
			frame = 11
			var melee := kind != ARCHER or pattern == "shove"
			if melee and blade.strike(position,facing,reach,hero.position,duel.body):
				duel.receive(facing,damage,unblockable)
			if age >= 0.15:
				if combo_left > 0:
					combo_left -= 1
					warning = DOUBLE_WARNING if kind == ARCHER else COMBO_WARNING
					damage = SOLDIER_DAMAGE.combo
					if kind == BOSS:
						boss.follow(self)
					change("windup")
				elif kind == ARCHER and pattern == "shove":
					retreat_time = ARCHER_RETREAT
					change("retreat")
				else:
					change("rest")
		"rest":
			if age<0.16 and kind==SOLDIER:
				frame = 12
			var pause := 1.37 if heavy or kind==ARCHER else 0.85
			if kind == BOSS:
				pause = boss.rest_time(self)
			elif pressured:
				pause *= PRESSURE_REST
			if age >= pause:
				change("idle")
		"retreat", "hesitate":
			# Recuo (finta, empurrão do arqueiro) ou hesitação diante da guarda.
			var speed := RETREAT_SPEED*(1.5 if kind==ARCHER else 1.0)
			if phase == "hesitate":
				speed *= 0.35
			var prev_x := position.x
			position.x = clampf(position.x-facing*speed*dt,lane.x,lane.y)
			footsteps += absf(position.x-prev_x)
			frame = 8 + int(footsteps/33.0)%2
			if age >= retreat_time:
				change("idle")
		"hurt":
			frame = 13 if age < 0.13 else 12
			if age >= 0.32:
				change("rest")
		"leap":
			frame = 11
			if boss.leap_step(self,hero,duel):
				change("rest")
		"intro", "roar":
			frame = 10 if int(age*6)%2 == 0 else 11
			if age >= (boss.INTRO_TIME if phase == "intro" else boss.ROAR_TIME):
				if boss.summon_pending:
					boss.summon_pending = false
					boss.summoned = true
					duel.summon(self)
				change("idle")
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
	pose.modulate = tint
	if phase in ["intro","roar"]:
		var burn := 0.5+0.5*sin(age*18) if duel.fx else 1.0
		pose.modulate = Color.WHITE.lerp(boss.ROAR_GLOW,0.5+0.5*burn)
	if phase == "windup" and unblockable:
		var glow := 0.5+0.5*sin(age*22) if duel.fx else 1.0
		pose.modulate = Color.WHITE.lerp(UNBLOCKABLE_GLOW,0.6+0.4*glow)
	if phase in ["stagger","executed"]:
		var pulse := 0.5+0.5*sin(age*14) if duel.fx else 1.0
		pose.modulate = Color.WHITE.lerp(STAGGER_GLOW,0.55+0.45*pulse)
	if flash > 0 and duel.fx:
		pose.modulate = Color(2.6,2.6,2.6) if flash > FLASH_TIME-WHITE_FLASH else Color(1.55,0.61,0.48)
	queue_redraw()

# Escolha do próximo ataque do Soldado conforme o estado do herói.
func plan_soldier(duel) -> void:
	reach = 112
	var choice := "single"
	if not opened:
		opened = true
		tactics.remember(choice)
	else:
		if duel.action == "guard" and tactics.chance(HESITATE_CHANCE):
			retreat_time = HESITATE_TIME
			change("hesitate")
			return
		var weights := SOLDIER_WEIGHTS.duplicate()
		if pressured:
			weights.combo2 *= 2.0
			weights.combo3 *= 2.5
			weights.feint = 0.0
		if duel.action == "guard":
			weights.unblockable *= 3.0
			weights.delayed *= 1.5
		choice = tactics.choose(weights)
	begin_pattern(choice)
	if unblockable:
		duel.audio.warn()

func begin_pattern(choice: String) -> void:
	pattern = choice
	warning = SOLDIER_WARNING[choice]
	combo_left = {"combo2":1,"combo3":2}.get(choice,0)
	damage = SOLDIER_DAMAGE.get(choice,SOLDIER_DAMAGE.combo if combo_left>0 else SOLDIER_DAMAGE.single)
	change("windup")
	unblockable = choice == "unblockable"

func plan_archer() -> void:
	reach = 112
	var choice := "single"
	if not opened:
		opened = true
		tactics.remember(choice)
	else:
		choice = tactics.choose(ARCHER_WEIGHTS)
	pattern = choice
	warning = ARCHER_WARNING
	change("windup")
	combo_left = 1 if choice == "double" else 0

func plan_archer_shove() -> void:
	pattern = "shove"
	warning = ARCHER_SHOVE_WARNING
	reach = 95
	damage = ARCHER_SHOVE_DAMAGE
	opened = true
	change("windup")

# Mira prevendo onde o herói estará quando a flecha chegar. Duas flechas podem voar juntas.
func shoot(hero: CharacterBody2D) -> void:
	var travel := absf(hero.position.x-position.x)/ARROW_SPEED
	var target := hero.position+hero.velocity*travel*LEAD
	if absf(target.x-position.x) < 40 or signf(target.x-position.x) != facing:
		target = hero.position
	var aim := target-position
	var distance := absf(aim.x)
	var heading := Vector2(facing,clampf((aim.y+15)/maxf(distance,40),-0.65,0.65)).normalized()*ARROW_SPEED
	var start := position+Vector2(30*facing,-82)
	if flight == Vector2.ZERO:
		arrow = start
		flight = heading
	else:
		arrow_b = start
		flight_b = heading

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
	for shot in [[arrow,flight],[arrow_b,flight_b]]:
		if shot[1] != Vector2.ZERO:
			var tip: Vector2 = shot[0]-position
			draw_line(tip,tip-shot[1]*0.16,Color("ff9e4d"),4,true)
			draw_line(tip,tip-shot[1]*0.075,Color.WHITE,3,true)
	if kind == BOSS:
		boss.draw(self)
	if heavy and phase == "strike":
		var alpha := clampf(1-age/0.16,0,1)
		for i in 6:
			var base := Vector2(facing*(60+i*26),-2)
			draw_line(base,base+Vector2(facing*14,-(64-i*6)*alpha),Color(1,0.62,0.34,alpha),7,true)
	if phase == "stagger":
		var ring := 0.5+0.5*sin(age*9)
		draw_arc(Vector2(0,-70),46+ring*8,0,TAU,32,Color(1,0.82,0.36,0.35+0.4*ring),4,true)
	# A identificação e a vida ficam na interface, acima da área jogável.
	if phase=="windup" and (kind!=ARCHER or pattern=="shove"):
		draw_rect(Rect2(minf(0,facing*reach),-6,reach,4),Color("ff3b30") if unblockable else Color("f59b46"))
		if unblockable:
			draw_rect(Rect2(minf(0,facing*reach),-12,reach,3),Color(1,0.25,0.2,0.5+0.5*sin(age*22)))

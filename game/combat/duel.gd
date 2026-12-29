extends Node2D

const CHARGE := 0.38
const COST := {"light":13,"follow":15,"heavy":32,"dodge":24,"finish":19,"counter":10}
const DAMAGE := {"light":21,"follow":29,"heavy":46,"finish":38,"counter":58}
const STARTUP := {"light":0.065,"follow":0.08,"heavy":0.14,"finish":0.13,"counter":0.055,"execute":0.30}
const DURATION := {"light":0.39,"follow":0.47,"heavy":0.69,"hurt":0.28,"dodge":0.36,"finish":0.56,"counter":0.43,"heal":0.5,"execute":0.85}

# Peso dos golpes. Todos os números de sensação ficam aqui para ajuste fino.
# Pausa de impacto (s de jogo) por golpe; "hurt", "block" e "parry" valem para golpes recebidos.
const HITSTOP := {"light":0.05,"follow":0.06,"finish":0.09,"heavy":0.12,"counter":0.16,
	"hurt":0.08,"block":0.045,"parry":0.10,"execute":0.18}
const HITSTOP_KILL := 0.20
# Tremor da câmera em pixels; decai exponencialmente (SHAKE_DECAY por segundo).
const SHAKE := {"light":4.0,"follow":6.0,"finish":10.0,"heavy":16.0,"counter":20.0,
	"hurt":11.0,"block":5.0,"parry":9.0,"execute":26.0}
const SHAKE_KILL := 24.0
const SHAKE_DECAY := 11.0
# Empurrão do inimigo (px). Parte é imediata, o resto desliza; a Sentinela resiste.
const SHOVE := {"light":14.0,"follow":20.0,"finish":42.0,"heavy":72.0,"counter":88.0,"execute":60.0}
# Vibração do celular (ms).
const BUZZ := {"light":20,"follow":24,"finish":34,"heavy":45,"counter":60,"hurt":50,"block":18,"parry":40,"execute":80}
const BUZZ_KILL := 70
# Faíscas: escala do desenho por golpe. Sangue: gotas por golpe.
const SPARK_SIZE := {"light":1.0,"follow":1.1,"finish":1.35,"heavy":1.8,"counter":1.9,
	"hurt":1.0,"block":0.8,"parry":1.4,"execute":2.2}
const SPARK_TIME := 0.16
const BLOOD := {"light":4,"follow":5,"finish":8,"heavy":11,"counter":12,"hurt":4,"execute":14}
const BLOOD_KILL := 16
const BLOOD_POOL := 40
const BLOOD_GRAVITY := 1500.0
const BLOOD_LIFE := 0.75
const BLOOD_COLOR := Color(0.47,0.04,0.05)
# Golpe final: câmera lenta (escala e duração em segundos reais) e zoom.
const SLOWMO_SCALE := 0.3
const SLOWMO_TIME := 0.35
const KILL_ZOOM := 1.14
# Recuo do herói no golpe pesado (velocidade inicial em px/s, decai rápido).
const RECOIL := 260.0
const RECOIL_DECAY := 14.0

# Postura causada por golpe. Defesa precisa também desequilibra.
const POSTURE := {"light":10.0,"follow":12.0,"finish":20.0,"heavy":38.0,"counter":45.0}
const PARRY_POSTURE := 30.0
# Execução: alcance, momento do golpe, duração, dano (fração da vida máxima) e efeitos.
const EXECUTE_RANGE := 150.0
const EXECUTE_HIT := 0.30
const EXECUTE_RATIO := [0.35,0.35,0.18]
const EXECUTE_SLOWMO := 0.30
# Esquiva perfeita: janela no início da esquiva, câmera lenta curta e bônus no próximo ataque.
const PERFECT_DODGE := 0.12
const DODGE_SLOWMO := 0.25
const FOCUS_TIME := 0.8
const FOCUS_BONUS := 1.5
# Morte do chefe: câmera lenta longa, tremor, clarão e título de vitória.
const BOSS_SLOWMO_SCALE := 0.22
const BOSS_SLOWMO_TIME := 1.1
const BOSS_SHAKE := 30.0
const VICTORY_TIME := 4.0
const VICTORY_FLASH := 0.45
# Soldado convocado pela Sentinela: tom mais frio para parecer um eco.
const MINION_TINT := Color(0.72,0.82,1.15)
const MINION_LINGER := 1.2
var stats := preload("res://combat/vitals.gd").new()
var foe := preload("res://combat/sentinel.gd").new()
var minion := preload("res://combat/sentinel.gd").new()
var victim = null
var victory_time := 0.0
var white_time := 0.0
var pose := preload("res://combat/pose.gd").new()
var guard_walk := preload("res://combat/guard_walk.gd").new()
var action := "free"
var age := 0.0
var direction := 1
var blade := preload("res://combat/hitbox.gd").new()
var body := preload("res://combat/hurtbox.gd").new()
var audio := preload("res://combat/audio.gd").new()
var flasks := 3
var riposte := 0.0
var danger := false
var ward := false
var freeze := 0.0
var fx := true
var vibrate := false
var dust := Vector2.ZERO
var dust_time := 0.0
var chain := false
var notice := ""
var notice_time := 0.0
var exhausted := false
var spark := Vector2.ZERO
var spark_time := 0.0
var spark_size := 1.0
var shake := 0.0
var kick := 0.0
var slowmo := 0.0
var slowmo_left := 0.0
var slowmo_zoom := false
var slowmo_scale := 0.3
var focus := 0.0
var boost := false
var struck := false
var blood_at := PackedVector2Array()
var blood_speed := PackedVector2Array()
var blood_life := PackedFloat32Array()
var blood_floor := PackedFloat32Array()
var blood_next := 0
@onready var hero = $"../Player"

func _ready() -> void:
	hero.z_index = 1
	z_index = 2
	foe.z_index = -2
	add_child(foe)
	minion.z_index = -2
	add_child(minion)
	minion.dismiss()
	add_child(audio)
	hero.add_child(guard_walk)
	guard_walk.reset()
	hero.add_child(pose)
	pose.hide()
	blood_at.resize(BLOOD_POOL)
	blood_speed.resize(BLOOD_POOL)
	blood_life.resize(BLOOD_POOL)
	blood_floor.resize(BLOOD_POOL)

func begin(next: String) -> void:
	if next in ["charge","counter","execute"]:
		boost = focus > 0
		focus = 0
	elif not DAMAGE.has(next):
		boost = false
	action = next
	age = 0
	struck = false
	blade.reset()
	chain = false

func reset() -> void:
	guard_walk.reset()
	begin("free")
	flasks = 3
	riposte = 0
	focus = 0
	boost = false
	freeze = 0
	dust_time = 0
	stats.reset()
	foe.reset()
	minion.dismiss()
	victim = null
	victory_time = 0
	white_time = 0
	audio.stage(1)
	notice_time = 0
	spark_time = 0
	shake = 0
	kick = 0
	blood_life.fill(0)
	calm()
	exhausted = false
	pose.hide()
	hero.get_node("Visual/Frames").show()

func cancel_input() -> void:
	chain = false
	if action in ["charge","guard"]:
		begin("free")

func message(value: String) -> void:
	notice = value
	notice_time = 0.48

func commit(next: String) -> void:
	if stats.spend(COST[next]):
		begin(next)
		if DAMAGE.has(next):
			audio.play("swing")
	else:
		begin("free")
		message("Sem fôlego")

func consume_ward() -> bool:
	if not ward:
		return false
	ward = false
	message("Escudo de jade")
	notice_time = 1.2
	audio.play("relic")
	return true

func reach() -> int:
	return 99 if action in ["heavy","follow","finish"] else 114

func receive(incoming: int, amount := 26, unblockable := false) -> void:
	if action == "dead":
		return
	if action == "execute":
		return
	if action == "dodge" and age < 0.24:
		if age <= PERFECT_DODGE and focus <= 0:
			focus = FOCUS_TIME
			message("Esquiva perfeita")
			if fx:
				slow(DODGE_SLOWMO,false)
		else:
			message("Esquiva")
		return
	var blocking := action == "guard" and direction == -incoming and not unblockable
	if not blocking and consume_ward():
		return
	if blocking and age <= 0.135 and stats.spend(9):
		impact(hero.position,"parry")
		message("Defesa precisa • Ataque!")
		riposte = 0.65
		if foe.phase == "strike" and not foe.unbalance(PARRY_POSTURE):
			foe.change("hurt")
		if foe.phase == "stagger":
			audio.play("relic")
	elif blocking and stats.spend(22):
		impact(hero.position,"block")
		message("Bloqueio")
		stats.damage(3)
	else:
		if blocking:
			stats.stamina = 0
			stats.rest = 0.95
		riposte = 0
		impact(hero.position,"hurt")
		bleed(hero.position,BLOOD.hurt,incoming,hero.position.y)
		stats.damage(amount)
		audio.play("hurt")
		var guarded := action == "guard" and unblockable
		message("Imbloqueável  −%d" % amount if guarded else ("Guarda rompida" if blocking else "−%d" % amount))
		begin("hurt")
	if stats.hp == 0:
		begin("dead")

func step(dt: float, axis: float, running: bool) -> bool:
	age += dt
	audio.mix_combat(dt,danger or (foe.visible and foe.stats.hp>0 and hero.position.distance_to(foe.position)<530))
	audio.tension(dt,stats.hp)
	riposte = maxf(0,riposte-dt)
	focus = maxf(0,focus-dt)
	dust_time = maxf(0,dust_time-dt)
	spark_time = maxf(0,spark_time-dt)
	kick *= exp(-RECOIL_DECAY*dt)
	if absf(kick) < 5:
		kick = 0
	flow(dt)
	queue_redraw()
	notice_time = maxf(0,notice_time-dt)
	victory_time = maxf(0,victory_time-dt)
	if action == "dead":
		if age > 1.35:
			get_parent().restart_duel()
		return false
	# Executar tem prioridade sobre continuar a sequência, inclusive logo após o golpe que desequilibra.
	var opening: bool = action in ["free","guard"] or (DAMAGE.has(action) and age > STARTUP[action]+0.1)
	if opening and Input.is_action_just_pressed("attack") and can_execute():
		execute()
	if action in ["light","follow"] and age >= 0.10 and age <= 0.38 and Input.is_action_just_pressed("attack"):
		chain = true
	if DAMAGE.has(action) and age > STARTUP[action]+0.15 and Input.is_action_just_pressed("dodge") and hero.is_on_floor() and stats.stamina >= COST.dodge:
		commit("dodge")
	elif chain and age >= (0.28 if action == "light" else 0.33):
		commit("follow" if action == "light" else "finish")
	elif DURATION.has(action) and age >= DURATION[action]:
		begin("free")
	if action == "guard" and not Input.is_action_pressed("guard"):
		begin("free")
	if action in ["free","guard"]:
		direction = int(signf(axis)) if axis else hero.facing
		if Input.is_action_just_pressed("dodge") and hero.is_on_floor():
			commit("dodge")
		elif riposte > 0 and Input.is_action_just_pressed("attack"):
			riposte = 0
			commit("counter")
		elif Input.is_action_just_pressed("heal") and hero.is_on_floor() and flasks > 0 and stats.hp < 100:
			flasks -= 1
			stats.hp = mini(100,stats.hp+42)
			begin("heal")
			audio.play("relic")
			message("Cura")
		elif Input.is_action_pressed("guard"):
			if action != "guard":
				begin("guard")
		elif Input.is_action_just_pressed("attack"):
			begin("charge")
	if action == "charge":
		if age >= CHARGE:
			commit("heavy")
		elif not Input.is_action_pressed("attack"):
			commit("light")
	if action == "execute" and not struck and age >= EXECUTE_HIT and victim:
		struck = true
		var amount := ceili(victim.stats.maximum*EXECUTE_RATIO[victim.kind]*(FOCUS_BONUS if boost else 1.0))
		boost = false
		var dealt := blow(victim,amount,"execute")
		audio.cue("toll")
		if fx and victim.stats.hp > 0:
			slow(EXECUTE_SLOWMO,true)
		if victim.stats.hp > 0:
			message("Execução  −%d" % dealt)
	if DAMAGE.has(action):
		var active: float = age - STARTUP[action]
		if active >= 0 and active < 0.14:
			for target in [foe,minion]:
				if target.visible and target.stats.hp > 0 and blade.strike(hero.position,direction,reach(),target.position,target.body):
					var amount: int = DAMAGE[action]
					if boost:
						amount = ceili(amount*FOCUS_BONUS)
						boost = false
					blow(target,amount,action,POSTURE[action])
					if action=="heavy":
						kick = -direction*RECOIL
	foe.advance(dt,hero,self)
	if minion.visible:
		if foe.stats.hp == 0 and minion.stats.hp > 0:
			minion.hit(minion.stats.hp,direction)
		minion.advance(dt,hero,self)
		if minion.phase == "dead" and minion.age > MINION_LINGER:
			minion.dismiss()
	if stats.stamina >= 25:
		exhausted = false
	var sprint := running and axis != 0 and action=="free" and not exhausted
	if sprint and not stats.spend(8*dt):
		exhausted = true
		sprint = false
	stats.recover(dt,hero.is_on_floor() and action=="free" and not sprint)
	return sprint

# Aplica um golpe do herói a um inimigo, com todo o peso e a mensagem.
func blow(target, amount: int, kind: String, strain := 0.0) -> int:
	var dealt: int = target.hit(amount,direction,SHOVE[kind],strain)
	if target.phase == "stagger" and target.age == 0:
		audio.play("relic")
	var fatal: bool = target.stats.hp==0
	impact(target.position,kind,fatal)
	bleed(target.position,BLOOD_KILL if fatal else BLOOD[kind],direction,target.position.y)
	if fatal and target == foe and foe.kind == foe.BOSS:
		triumph()
	elif fatal:
		message("Vitória" if target == foe else "Eco desfeito")
	elif kind != "execute":
		message("−%d" % dealt)
	return dealt

func triumph() -> void:
	victory_time = VICTORY_TIME
	audio.stage(1)
	if fx:
		white_time = VICTORY_FLASH
		shake = maxf(shake,BOSS_SHAKE)
		slowmo = 0
		slowmo_left = 0
		slow(BOSS_SLOWMO_TIME,true,BOSS_SLOWMO_SCALE)

# A Sentinela chama um Soldado Corrompido atrás de si, uma vez.
func summon(caller) -> void:
	var x: float = clampf(caller.position.x-caller.facing*caller.boss.SUMMON_OFFSET,caller.lane.x,caller.lane.y)
	minion.deploy(foe.SOLDIER,Vector2(x,caller.position.y),caller.lane)
	minion.patrol = false
	minion.tint = MINION_TINT
	minion.facing = caller.facing
	audio.cue("toll")
	message("Um eco atende ao chamado")

func exposed_target():
	for target in [foe,minion]:
		if not target.exposed():
			continue
		var gap: Vector2 = target.position-hero.position
		if absf(gap.x) <= EXECUTE_RANGE and absf(gap.y) < 75:
			return target
	return null

func can_execute() -> bool:
	return hero.is_on_floor() and exposed_target() != null

# Execução: herói invulnerável, câmera lenta e golpe pesado com dano fixo pela vida máxima.
func execute() -> void:
	victim = exposed_target()
	direction = 1 if victim.position.x >= hero.position.x else -1
	hero.facing = direction
	begin("execute")
	victim.change("executed")
	audio.play("swing")
	message("Execução")

# Antecipação, arco de contato e retorno à guarda. O golpe final vem por cima.
const SEQUENCES := {
	"execute":[8,9,10,11,4],
	"light":[0,1,2,3,12], "follow":[4,5,6,7,13], "finish":[8,9,10,11,4],
	"heavy":[9,9,10,11,4], "counter":[14,1,2,3,12]}

func present(dx := 0.0, dt := 0.0) -> void:
	var frame := -1
	if SEQUENCES.has(action):
		var t: float = age-STARTUP[action]
		var k := 0 if age<STARTUP[action]*0.53 else 1
		if t>=0:
			k = 2 if t<0.096 else (3 if t<0.22 else 4)
		frame = SEQUENCES[action][k]
	else:
		match action:
			"charge": frame = 0 if age<0.13 else (8 if age<0.25 else 9)
			"guard": frame = 14 if age<0.12 or riposte>0 else 13
			"dodge": frame = [14,15,12,13][mini(3,floori(age/0.09))]
			"heal": frame = 12
			"hurt": frame = 15 if age<0.17 else 14
			"dead": frame = 15
	var grounded_guard: bool = action == "guard" and hero.is_on_floor()
	if guard_walk.visible and not grounded_guard:
		guard_walk.reset()
	if grounded_guard:
		pose.hide()
		guard_walk.advance(dx,dt,direction,frame == 14)
	elif action=="dead" and age>=0.17:
		pose.show_pose(7,direction)
	elif frame>=0:
		pose.show_action(frame,direction,action=="dodge")
	else:
		pose.hide()
	hero.get_node("Visual/Frames").visible = frame < 0
	pose.modulate = Color(1.45,0.7,0.65) if action=="hurt" and fx else Color.WHITE

func impact(at: Vector2, kind := "light", fatal := false) -> void:
	audio.play("hit")
	if vibrate and OS.has_feature("android"):
		Input.vibrate_handheld(BUZZ_KILL if fatal else BUZZ.get(kind,28))
	freeze = HITSTOP_KILL if fatal else HITSTOP.get(kind,0.05)
	spark = at-Vector2(0,68)
	spark_time = SPARK_TIME
	spark_size = SPARK_SIZE.get(kind,1.0)
	if fx:
		shake = maxf(shake,SHAKE_KILL if fatal else SHAKE.get(kind,4.0))
		if fatal:
			slow(SLOWMO_TIME,true)

func slow(duration: float, zoom: bool, scale := SLOWMO_SCALE) -> void:
	slowmo = maxf(slowmo,duration)
	slowmo_zoom = slowmo_zoom or zoom
	slowmo_scale = scale

# Respingos curtos que caem até o chão. Pool fixo, sem criar nós.
func bleed(at: Vector2, count: int, direction: int, ground: float) -> void:
	if not fx:
		return
	for i in count:
		var k := blood_next
		blood_next = (blood_next+1)%BLOOD_POOL
		blood_at[k] = at-Vector2(0,62+randf()*24)
		blood_speed[k] = Vector2(direction*randf_range(90,330),randf_range(-430,-120))
		blood_life[k] = BLOOD_LIFE*randf_range(0.8,1.2)
		blood_floor[k] = ground

func flow(dt: float) -> void:
	for k in BLOOD_POOL:
		if blood_life[k] <= 0:
			continue
		blood_life[k] -= dt
		var at := blood_at[k]
		if at.y < blood_floor[k]:
			var speed := blood_speed[k]
			speed.y += BLOOD_GRAVITY*dt
			at += speed*dt
			if at.y >= blood_floor[k]:
				at.y = blood_floor[k]
			blood_speed[k] = speed
			blood_at[k] = at

# Câmera lenta do golpe final, medida em tempo real e só depois da pausa de impacto.
func _process(delta: float) -> void:
	var real := delta/maxf(Engine.time_scale,0.01)
	white_time = maxf(0,white_time-real)
	shake *= exp(-SHAKE_DECAY*real)
	if shake < 0.3:
		shake = 0
	if slowmo > 0 and freeze <= 0 and slowmo_left <= 0:
		slowmo_left = slowmo
		slowmo = 0
		Engine.time_scale = slowmo_scale
	elif slowmo > 0 and freeze <= 0:
		slowmo_left = maxf(slowmo_left,slowmo)
		slowmo = 0
	elif slowmo_left > 0:
		slowmo_left -= real
		if slowmo_left <= 0:
			calm()

func calm() -> void:
	slowmo = 0
	slowmo_left = 0
	slowmo_zoom = false
	Engine.time_scale = 1.0

func zooming() -> bool:
	return slowmo_zoom and (slowmo > 0 or slowmo_left > 0)

func _exit_tree() -> void:
	calm()

func land(at: Vector2) -> void:
	audio.step(true)
	dust = at
	dust_time = 0.30

func _draw() -> void:
	if not fx:
		return
	if dust_time > 0:
		var t := dust_time/0.30
		for i in 8:
			draw_circle(dust+Vector2((i-3.5)*15*(1-t),-sin(t*PI)*(4+i%3*6)),3+6*(1-t),Color(0.9,0.81,0.67,t*0.33))

	if spark_time > 0:
		var fade := spark_time/SPARK_TIME
		var size := spark_size
		if size > 1.3:
			draw_circle(spark,(18+34*(1-fade))*size*0.6,Color(1,0.93,0.75,fade*0.35))
		for i in 9:
			var ray := Vector2.from_angle(i*TAU/9.0+0.3)
			var start := spark+ray*(1-fade)*40*size
			draw_rect(Rect2(start+Vector2(0,45*(1-fade)),Vector2(4,4)*size),Color(0.83,0.65,0.46,fade))
			draw_line(start,start+ray*(9+i%3*8)*size,Color(1,0.77,0.34,fade),3*fade*size,true)
	for k in BLOOD_POOL:
		var life := blood_life[k]
		if life <= 0:
			continue
		var alpha := clampf(life/0.25,0,1)
		var at := blood_at[k]
		if at.y >= blood_floor[k]:
			draw_rect(Rect2(at-Vector2(4,1),Vector2(8,2)),Color(BLOOD_COLOR,alpha*0.8))
		else:
			draw_line(at,at-blood_speed[k]*0.018,Color(BLOOD_COLOR,alpha),3.5,true)
	if DAMAGE.has(action) or action == "execute":
		var t: float = (age-STARTUP[action])/0.16
		if t >= 0 and t < 1:
			var center: Vector2 = hero.position-Vector2(0,68)
			var base := 0.0 if direction==1 else PI
			var sweep := -direction if action=="follow" else direction
			var end := base + sweep*(-0.65 + t*1.5)
			for ring in 4:
				draw_arc(center,105-ring*5,base-sweep*0.8,end,22,Color(1,0.87,0.65,(1-t)/(ring+1)),3,true)

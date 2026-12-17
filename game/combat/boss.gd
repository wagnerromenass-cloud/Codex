extends RefCounted

# Sentinela das Ruínas em três fases. Mantém o estado do chefe e conduz o
# corpo (sentinel.gd) recebido como parâmetro: escolha de ataques, rugidos,
# onda de choque no chão, salto esmagador e convocação do Soldado.

const STAGE_TWO := 0.6
const STAGE_THREE := 0.25
# Por fase: escala das preparações (fase 2 ≈15% mais rápida), do descanso e da caminhada.
const HASTE := [1.0,0.87,0.8]
const REST := [0.85,0.75,0.65]
const SPEED := [1.0,1.15,1.25]
const INTRO_RANGE := 620.0
const INTRO_TIME := 1.9
const ROAR_TIME := 1.4
const ROAR_SHAKE := 22.0
const ROAR_GLOW := Color(1.9,0.85,0.5)
# Golpes: preparação (s), alcance (px) e dano.
const LIGHT := {"warning":0.54,"reach":144,"damage":26}
const HEAVY := {"warning":1.08,"reach":202,"damage":40}
const DELAYED := {"warning":1.6,"reach":202,"damage":42}
const UNBLOCKABLE := {"warning":1.2,"reach":190,"damage":44}
const COMBO_WARNING := 0.42
const COMBO_DAMAGE := 22
# Fase 1 alterna o golpe pesado com golpes rápidos ou sequências de dois.
const WEIGHTS := [
	{"combo2":3.0,"light":1.0},
	{"wave":2.5,"combo3":2.5,"combo2":1.5,"unblockable":1.5},
	{"wave":2.0,"combo3":2.0,"leap":2.5,"delayed":2.0,"unblockable":1.5}]
# Onda de choque do golpe pesado: corre pelo chão; pular ou esquivar evita.
const WAVE_SPEED := 560.0
const WAVE_RANGE := 640.0
const WAVE_DAMAGE := 22
const WAVE_HEIGHT := 46.0
const WAVE_WIDTH := 30.0
# Salto esmagador: a sombra marca o pouso.
const LEAP_WARNING := 0.62
const LEAP_TIME := 0.95
const LEAP_HEIGHT := 260.0
const LEAP_RADIUS := 120.0
const LEAP_DAMAGE := 38
const LEAP_REST := 1.5
const LEAP_SHAKE := 18.0
# Fase 3 chama um Soldado Corrompido uma única vez.
const SUMMON_OFFSET := 170.0

var stage := 1
var introduced := false
var summoned := false
var summon_pending := false
var roar_pending := false
var wave_x := 0.0
var wave_dir := 0
var wave_left := 0.0
var wave_hit := false
var ground := 0.0
var leap_from := 0.0
var leap_to := 0.0

func reset() -> void:
	stage = 1
	introduced = false
	summoned = false
	summon_pending = false
	roar_pending = false
	wave_left = 0

func haste() -> float:
	return HASTE[stage-1]

# Chamado após o dano. Muda de fase quando a vida cruza os limites.
func escalate(s) -> bool:
	var ratio: float = float(s.stats.hp)/s.stats.maximum
	var next := 3 if ratio < STAGE_THREE else (2 if ratio < STAGE_TWO else 1)
	if next <= stage:
		return false
	stage = next
	if stage == 3 and not summoned:
		summon_pending = true
	s.stats.poise = 0
	s.change("roar")
	roar_pending = true
	wave_left = 0
	return true

func plan(s, duel) -> void:
	var choice := "heavy"
	if not s.opened:
		s.opened = true
		s.tactics.remember(choice)
	elif stage == 1:
		choice = s.tactics.choose(WEIGHTS[0]) if s.heavy else "heavy"
	else:
		choice = s.tactics.choose(WEIGHTS[stage-1])
	begin(s,choice)
	if s.unblockable:
		duel.audio.warn()

func begin(s, choice: String) -> void:
	var h := haste()
	var data: Dictionary = LIGHT
	match choice:
		"heavy", "wave": data = HEAVY
		"delayed": data = DELAYED
		"unblockable": data = UNBLOCKABLE
	s.pattern = choice
	s.heavy = choice in ["heavy","wave","delayed","unblockable","leap"]
	s.warning = (LEAP_WARNING if choice == "leap" else data.warning)*h
	s.reach = data.reach
	s.damage = LEAP_DAMAGE if choice == "leap" else data.damage
	s.change("windup")
	s.unblockable = choice == "unblockable"
	s.combo_left = {"combo2":1,"combo3":2}.get(choice,0)

func follow(s) -> void:
	s.warning = COMBO_WARNING*haste()
	s.damage = COMBO_DAMAGE

func rest_time(s) -> float:
	if s.pattern == "leap":
		return LEAP_REST
	return (1.37 if s.heavy else 0.85)*REST[stage-1]

func launch_wave(s) -> void:
	ground = s.position.y
	wave_dir = s.facing
	wave_x = s.position.x+s.facing*s.reach*0.7
	wave_left = WAVE_RANGE
	wave_hit = false

func wave_step(s, dt: float, hero: CharacterBody2D, duel) -> void:
	if wave_left <= 0:
		return
	var travel := WAVE_SPEED*dt
	wave_x += wave_dir*travel
	wave_left -= travel
	if wave_x < s.lane.x-60 or wave_x > s.lane.y+60:
		wave_left = 0
	var grounded := hero.position.y > ground-WAVE_HEIGHT*0.6
	if not wave_hit and grounded and absf(hero.position.x-wave_x) < WAVE_WIDTH:
		wave_hit = true
		duel.receive(wave_dir,WAVE_DAMAGE)

func take_off(s, hero: CharacterBody2D) -> void:
	ground = s.position.y
	leap_from = s.position.x
	leap_to = clampf(hero.position.x,s.lane.x,s.lane.y)
	s.change("leap")

# Retorna verdadeiro no pouso.
func leap_step(s, hero: CharacterBody2D, duel) -> bool:
	var t := clampf(s.age/LEAP_TIME,0,1)
	s.position.x = lerpf(leap_from,leap_to,t)
	s.position.y = ground-sin(PI*t)*LEAP_HEIGHT
	if t < 1:
		return false
	s.position = Vector2(leap_to,ground)
	var gap: float = hero.position.x-leap_to
	if absf(gap) < LEAP_RADIUS and hero.position.y > ground-60:
		duel.receive(int(signf(gap)) if gap != 0 else s.facing,LEAP_DAMAGE)
	duel.land(s.position)
	duel.audio.cue("thunder")
	if duel.fx:
		duel.shake = maxf(duel.shake,LEAP_SHAKE)
	return true

func draw(s) -> void:
	if wave_left > 0:
		var base := Vector2(wave_x-s.position.x,ground-s.position.y)
		var fade := clampf(wave_left/WAVE_RANGE+0.3,0,1)
		for i in 4:
			var at := base-Vector2(wave_dir*i*12,0)
			var height := WAVE_HEIGHT*(1-i*0.2)
			s.draw_line(at,at+Vector2(wave_dir*8,-height),Color(1,0.55,0.25,fade*(1-i*0.2)),7-i,true)
		s.draw_line(base-Vector2(wave_dir*70,-2),base+Vector2(0,-2),Color(1,0.6,0.3,fade*0.5),3,true)
	if s.phase == "leap":
		var t := clampf(s.age/LEAP_TIME,0,1)
		var spot := Vector2(leap_to-s.position.x,ground-s.position.y)
		s.draw_set_transform(spot,0,Vector2(1,0.22))
		s.draw_circle(Vector2.ZERO,LEAP_RADIUS*(0.45+0.55*t),Color(0,0,0,0.25+0.35*t))
		s.draw_arc(Vector2.ZERO,LEAP_RADIUS,0,TAU,40,Color(1,0.3,0.2,0.4+0.5*t),5,true)
		s.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)

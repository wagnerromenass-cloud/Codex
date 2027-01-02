extends Node2D

const Route := preload("res://lab/route.gd")
const Journal := preload("res://lab/journal.gd")
const RELICS := preload("res://art/relics.png")
var midpoint_x: float
var exit_x: float
var trials
var climb
var giant := preload("res://lab/bell_eater.gd").new()
var route: Route
var journal: Journal
var peril := preload("res://lab/peril.gd").new()
var echo := preload("res://lab/bell_echo.gd").new()
var king := preload("res://lab/stone_king.gd").new()
var wave := 0
var prompt := ""
var task := ""
var trap_delay := 0.0
var elapsed := 0.0
var entrance := 0.0
@onready var world = get_parent()
@onready var hero: CharacterBody2D = world.get_node("Player")
@onready var duel = world.get_node("Duel")
@onready var foe = duel.foe

func start(path: String) -> void:
	z_index = -2
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(king)
	add_child(echo)
	add_child(giant)
	giant.z_index = 1
	add_child(peril)
	peril.z_index = 5
	journal = Journal.new(path)
	if world.practice:
		if world.practice.section==world.practice.CLIMB:
			climb = preload("res://lab/blade_climb.gd").new()
			add_child(climb)
		world.practice.start_round(self)
	else:
		enter(journal.section,journal.midpoint)

func enter(index: int, middle := false, returning := false) -> void:
	journal.section = index
	journal.midpoint = middle
	route = Route.new(index)
	midpoint_x = route.map_x(2650)
	exit_x = route.map_x(4980)
	if world.practice:
		# A pista de treino não tem aventuras secundárias ou coletas.
		route.ledges.clear()
		if climb:
			route.floors = [Rect2(exit_x-1390,560,1530,620)]
		world.rebuild(route.floors,route.ledges,[exit_x-1260,exit_x+51] if climb else [exit_x-1130,exit_x+51])
		if climb:
			world.solid(Rect2(exit_x-1450,-600,60,1500),false,world.terrain)
	else:
		world.rebuild(route.floors,route.ledges,[230,route.map_x(4750)]+interior_lights())
	trials = preload("res://lab/trials.gd").new()
	world.terrain.add_child(trials)
	trials.setup(self)
	trials.visible = not world.practice
	var art := preload("res://lab/landmarks.gd").new()
	world.terrain.add_child(art)
	art.setup(index,route)
	world.get_node("Arcades").set_area(route.zone,index)
	duel.audio.weather(route.zone)
	entrance = 4.0
	prompt = ""
	revive()
	if returning:
		place(route.map_x(4760))

# Uma chama precisa de espaço livre acima da taça e deve ficar longe dos espinhos.
func interior_lights() -> Array:
	var flames := []
	for local_x in [1120,1810,2850,3440]:
		var x: float = route.map_x(local_x)
		var clear := true
		for ledge in route.ledges:
			if absf(ledge.get_center().x-x)<ledge.size.x*0.5+58 and world_height(x)-ledge.position.y<191:
				clear = false
		for spike in route.traps:
			if absf(spike.x-x)<134:
				clear = false
		if clear:
			flames.append(x)
	return flames

func world_height(x: float) -> float:
	for tile in route.floors:
		if tile.position.x<=x and tile.end.x>x:
			return tile.position.y
	return 560

func place(x: float) -> void:
	peril.restart(journal.section,x)
	hero.respawn(Vector2(x,world.surface(x)-3))
	world.get_node("Camera").snap()
	trap_delay = 0
	duel.direction = 1
	duel.present()

func revive() -> void:
	duel.reset()
	trials.reset()
	king.reset()
	giant.clear()
	echo.hide()
	place(midpoint_x if journal.midpoint else 420.0)
	next_enemy()

func next_enemy() -> void:
	wave = 0
	while wave<3 and (route.foes[wave]<0 or journal.has("enemy%d"%wave)):
		wave += 1
	if wave == 3:
		foe.stats.hp = 0
		foe.change("dead")
		foe.hide()
		return
	var x: float = route.map_x(Route.CENTERS[wave])
	var limits: Vector2 = Route.LANES[wave]+Vector2.ONE*route.offsets[wave]
	if route.foes[wave]==0:
		limits = Vector2(route.floors[wave].position.x+45,route.floors[wave].end.x-45)
	foe.deploy(route.foes[wave],Vector2(x,world.surface(x)),limits)

func near(at: Vector2) -> bool:
	return absf(at.x-hero.position.x)<98 and absf(at.y-hero.position.y)<55

func king_stage() -> bool:
	return journal.section==0 and (not world.practice or world.practice.section==world.practice.KING)

func objective() -> String:
	if climb and not journal.has("bells"):
		return "A espada vira ponte"
	if journal.finished:
		return "Capítulo concluído  •  Portão aberto"
	if world.practice and journal.has("bells"):
		return "Treino concluído"
	if giant.active:
		if king_stage():
			return "Rei de Pedra  •  %d/4" % giant.left
		if giant.left==1:
			return "Devorador dos Sinos  •  1 elo"
		return "Devorador dos Sinos  •  %d elos"%giant.left
	if wave==3 and journal.has("seal") and giant.required():
		return "Leve o sino ao portão  →"
	if trials.seconds>0:
		return "Brasas  %d/3   •   %.1f s  →"%[trials.collected,trials.seconds]
	if trials.in_span>=0:
		return "Asa de jade no alto" if not journal.has("wing%d"%trials.in_span) else "Travessia  •  Asa obtida"
	if not journal.has("seal") and (wave==3 or (hero.position.x >= route.seal.x-640 and absf(foe.position.x-hero.position.x)>345)):
		return "Ative o selo no alto "+bearing(route.seal.x)
	if wave<3:
		if foe.visible and absf(foe.position.x-hero.position.x)<540:
			return foe.TITLES[foe.kind]+bearing(foe.position.x)
		return "Abra caminho para os refugiados"
	return "Atravesse o portal  →"

func bearing(x: float) -> String:
	var dx := x-hero.position.x
	return "" if absf(dx)<85 else ("  →" if dx>0 else "  ←")

func tick(dt: float) -> void:
	if climb:
		peril.tremor = maxf(0,peril.tremor-dt)
		climb.tick(dt)
		world.practice.record(self,dt)
		return
	giant.step(dt)
	echo.advance(dt)
	if world.practice:
		world.practice.record(self,dt)
	if giant.active:
		peril.tremor = maxf(0,peril.tremor-dt)
	else:
		peril.tick(dt)
	king.advance(dt)
	elapsed += dt
	entrance = maxf(0,entrance-dt)
	trap_delay = maxf(0,trap_delay-dt)
	queue_redraw()
	if duel.action=="dead":
		return
	if hero.position.y>875:
		var protected_fall: bool = duel.consume_ward()
		if not protected_fall:
			duel.stats.damage(20)
		if duel.stats.hp==0:
			duel.begin("dead")
		else:
			duel.begin("free")
			var back := midpoint_x if journal.midpoint else 420.0
			if trials.in_span>=0:
				back = trials.bank
			place(back)
			duel.message("Escudo de jade" if protected_fall else "Queda  −20")
		return
	if world.practice:
		if hero.position.x<exit_x-1300:
			world.practice.start_round(self)
		return
	trials.advance(dt)
	if duel.action=="dead":
		return
	if wave<3 and foe.phase=="dead":
		if not journal.has("enemy%d"%wave):
			journal.mark("enemy%d"%wave,25 if foe.kind==2 else 3)
			if foe.kind==2:
				duel.audio.cue("victory")
				duel.message("Sentinela vencida  +25")
		if foe.age>0.65:
			next_enemy()
	for spikes in route.traps:
		if spikes_up(spikes) and trap_delay<=0 and absf(hero.position.x-spikes.x)<48 and absf(hero.position.y-spikes.y)<28:
			duel.receive(0,15)
			trap_delay = 1.1
	for i in route.fragments.size():
		var key := "shard%d"%i
		if not journal.has(key) and (hero.position-Vector2(0,44)).distance_to(route.fragments[i])<60:
			reward(key,1,"Fragmento  +1")
	if trials.in_span<0 and hero.position.x>=midpoint_x and not journal.midpoint and wave>=2 and hero.is_on_floor() and hero.position.y>=world.surface(hero.position.x)-5 and duel.action!="dead":
		journal.midpoint = true
		journal.save()
		duel.stats.reset()
		duel.flasks = maxi(3,duel.flasks)
		duel.message("Marco salvo")
	update_prompt()
	if prompt and Input.is_action_just_pressed("interact") and duel.action=="free":
		interact()

func spikes_up(spike: Vector2) -> bool:
	return route.zone<3 or fposmod(elapsed+spike.x*0.01,3.2)>1.45

func update_prompt() -> void:
	prompt = ""
	task = ""
	if near(route.seal) and not journal.has("seal"):
		task = "seal"
		prompt = "Ativar selo"
	elif near(route.chest) and not journal.has("chest"):
		task = "chest"
		prompt = "Abrir baú"
	elif near(route.secret) and not journal.has("secret"):
		task = "secret"
		prompt = "Revelar passagem"
	elif near(Vector2(exit_x,world.surface(exit_x))) and wave==3 and journal.has("seal") and not giant.required():
		if journal.section < Route.PATHS.size()-1:
			task = "next"
			prompt = "Avançar"
		elif not journal.finished:
			task = "finish"
			prompt = "Abrir o Portão"
	elif hero.position.x < 128 and journal.section>0:
		task = "back"
		prompt = "Voltar"

func reward(key: String, amount: int, text: String) -> void:
	journal.mark(key,amount)
	duel.audio.play("relic")
	duel.message(text)
	duel.notice_time = 1.15

func interact() -> void:
	match task:
		"seal":
			reward(task,2,Route.VOICES[journal.section])
			duel.notice_time = 4
			duel.audio.cue("toll")
			if not king_stage():
				echo.ring()
		"chest":
			duel.flasks = mini(4,duel.flasks+1)
			reward(task,6,"Baú  +6  •  Cura")
		"secret":
			reward(task,10,"Passagem secreta  +10")
			# Levar o jogador à próxima arena útil, sem obrigar a refazer o trecho.
			var destination := 4690.0
			if not journal.has("seal"):
				destination = 420.0 if route.seal.x<route.floors[0].end.x else (1840.0 if route.seal.x<route.floors[1].end.x else 3570.0)
			elif wave<3:
				destination = [500.0,1850.0,3570.0][wave]
			place(route.map_x(destination))
		"next","back":
			enter(journal.section+(1 if task=="next" else -1),false,task=="back")
			journal.save()
		"finish":
			journal.finished = true
			reward(task,30,"O Despertar das Ruínas  •  Fim")
			duel.audio.cue("victory")
			duel.notice_time = 4
	update_prompt()

# Recortes medidos pelo alfa, com origem no contato com a pedra.
const FIGURES := [
	Rect2(63,125,310,221), Rect2(472,70,311,276), Rect2(895,6,295,391),
	Rect2(105,435,214,328), Rect2(436,492,391,238), Rect2(852,517,379,215),
	Rect2(19,816,395,388), Rect2(444,811,380,394), Rect2(878,809,332,396)]

func icon(index: int, at: Vector2, size: Vector2, tint := Color.WHITE) -> void:
	var src: Rect2 = FIGURES[index]
	var width := size.x*src.size.x/408.0
	var height := size.y*src.size.y/408.0
	var bottom := at.y+2 if index!=3 else at.y
	draw_texture_rect_region(RELICS,Rect2(at.x-width/2,bottom-height,width,height),src,tint)

func _draw() -> void:
	if not route or world.practice:
		return
	var glow := 0.5+0.5*sin(elapsed*2.5) if duel.fx else 0.5
	var gate := Color.WHITE
	if king_stage() and giant.active:
		gate.a = 0.17+0.83*smoothstep(105,285,absf(exit_x-giant.target.x))
	icon(7 if wave==3 and journal.has("seal") and not giant.required() else 6,Vector2(exit_x,world.surface(exit_x)),Vector2(268,274),gate)
	if journal.section>0:
		icon(7,Vector2(60,world.surface(60)),Vector2(159,184),Color(0.75,0.84,1,0.85))
	icon(2,Vector2(midpoint_x,world.surface(midpoint_x)),Vector2(102,145),Color.WHITE if journal.midpoint else Color(0.7,0.7,0.78))
	icon(5,route.seal,Vector2(122,118))
	if not journal.has("seal"):
		icon(3,route.seal-Vector2(0,67+glow*6),Vector2(57,64))
	else:
		icon(7,route.seal-Vector2(0,60),Vector2(76,81))
	icon(1 if journal.has("chest") else 0,route.chest,Vector2(115,110))
	icon(7 if journal.has("secret") else 8,route.secret,Vector2(136,156))
	for spike in route.traps:
		if spikes_up(spike):
			icon(4,spike,Vector2(114,73))
		else:
			icon(4,spike,Vector2(114,18))
			if fposmod(elapsed+spike.x*0.01,3.2)>0.9:
				draw_line(spike-Vector2(48,7),spike+Vector2(48,-7),Color("ffae4a"),3)
	for i in route.fragments.size():
		if not journal.has("shard%d"%i):
			icon(3,route.fragments[i]+Vector2(0,20-glow*8),Vector2(34,43))

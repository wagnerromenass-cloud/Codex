extends Node2D

# Só um perigo de cenário em curso. A marca trava no início e nunca persegue o salto.
enum { RAVEN, LIGHTNING, FIRE, SURGE, ROCK }
const BIRD := preload("res://art/raven.png")
const CUES := ["Corvo • desvie ou defenda","Raio • saia da marca","Cerco • saia da marca","Onda • salte","Pedra • saia da marca"]
const COLOR := [Color("ffbf73"),Color("9deaff"),Color("ff8544"),Color("55edee"),Color("ff995d")]
const WINDUP := [1.36,1.24,1.52,1.46,1.72]
const SCENES := [
	[[560,ROCK],[1810,ROCK],[3500,ROCK]],
	[[600,LIGHTNING],[1760,LIGHTNING],[3370,RAVEN]],
	[[560,RAVEN],[1510,LIGHTNING],[2530,LIGHTNING],[3480,LIGHTNING]],
	[[620,FIRE],[1840,FIRE],[3410,FIRE]],
	[[650,FIRE],[1660,RAVEN],[2440,FIRE],[3390,FIRE]],
	[[740,SURGE],[1980,SURGE],[3640,SURGE]],
	[[520,SURGE],[1770,SURGE],[3560,SURGE]],
	[],[[1200,RAVEN],[3290,RAVEN]],
	[[1040,FIRE],[2140,RAVEN]]]
var section := 0
var schedule: Array
var cursor := 0
var delay := 0.0
var kind := -1
var age := 0.0
var goal := Vector2.ZERO
var origin := Vector2.ZERO
var travel := -1
var struck := false
var clock := 0.0
var tremor := 0.0
var boss_rage := false
@onready var chapter = get_parent()
@onready var hero: CharacterBody2D = chapter.hero
@onready var duel = chapter.duel

func restart(index: int, x: float) -> void:
	section = index
	schedule = []
	for event in SCENES[index]:
		schedule.append([chapter.route.map_x(event[0]),event[1]])
	cursor = 0
	while cursor<schedule.size() and schedule[cursor][0]<x:
		cursor += 1
	boss_rage = false
	delay = 0.75
	tremor = 0
	cancel()

func cancel() -> void:
	kind = -1
	age = 0
	duel.danger = false
	queue_redraw()

func warn(mode: int, at: Vector2, side: int) -> void:
	kind = mode
	age = 0.0
	goal = at
	travel = side
	origin = goal-Vector2(travel*402,242)
	struck = false
	duel.danger = true
	duel.audio.cue(["shriek","toll","toll","thunder","thunder"][kind])

func hint() -> String:
	return CUES[kind] if kind>=0 and age<WINDUP[kind] else ""

func tick(dt: float) -> void:
	clock += dt
	delay = maxf(0,delay-dt)
	tremor = maxf(0,tremor-dt)
	if duel.action=="dead" or chapter.journal.finished or (boss_rage and chapter.foe.stats.hp<=0):
		if kind>=0:
			cancel()
		return
	if kind<0:
		var enemy = chapter.foe
		if section==9 and enemy.kind==2 and enemy.stats.hp>0 and enemy.stats.hp<enemy.stats.maximum*enemy.boss.STAGE_TWO:
			if not boss_rage:
				boss_rage = true
				# O rugido da fase 2 já anuncia; aqui só começa o intervalo das ondas.
				delay = 2.2
			if delay<=0 and enemy.phase=="rest" and absf(hero.position.x-enemy.position.x)<490:
				warn(SURGE,Vector2(hero.position.x,enemy.position.y),1 if enemy.position.x<hero.position.x else -1)
		elif cursor<schedule.size() and delay<=0:
			var dx: float = hero.position.x-schedule[cursor][0]
			if dx>660:
				cursor += 1
			elif dx>=0 and hero.is_on_floor() and duel.action!="hurt" and chapter.prompt=="":
				var mode: int = schedule[cursor][1]
				cursor += 1
				var target := hero.position
				if mode==SURGE:
					target.y = chapter.world.surface(target.x)
				warn(mode,target,-1)
		return
	age += dt
	var t: float = age-WINDUP[kind]
	if t>=0.0 and t<dt:
		if kind!=RAVEN:
			tremor = 0.24
			duel.audio.cue("thunder")
		else:
			duel.audio.play("swing")
	if not struck and t>=(-0.44 if kind==SURGE else -0.055) and t<0.55:
		resolve(t)
	if t>=0.72:
		cancel()
		delay = 2.7 if boss_rage else 1.6
	queue_redraw()

func resolve(t: float) -> void:
	var delta := hero.position-goal
	var hit := absf(delta.x)<83 and delta.y>=-112 and delta.y<72 and t>=0 and t<0.085
	if kind==RAVEN:
		hit = absf(delta.x-760*t*travel)<46 and absf(delta.y)<61 and t<0.2
	elif kind==SURGE:
		hit = absf(delta.x-790*t*travel)<46 and absf(delta.y)<41
	if not hit or duel.action in ["hurt","dead"]:
		return
	struck = true
	if duel.action=="dodge" and duel.age<0.24:
		duel.stats.stamina = minf(100,duel.stats.stamina+24)
		duel.message("No limite  •  Fôlego recuperado")
		duel.notice_time = 1.1
		duel.audio.play("relic")
		return
	duel.receive(travel if kind==RAVEN else 0,14 if kind==RAVEN else 18)

func _draw() -> void:
	if kind<0:
		return
	var t: float = age-WINDUP[kind]
	var color: Color = COLOR[kind]
	if t<0:
		var progress := age/float(WINDUP[kind])
		var reach := 84.0
		draw_line(goal-Vector2(reach,2),goal+Vector2(reach,-2),Color(color,0.35),7)
		draw_line(goal-Vector2(reach*progress,2),goal+Vector2(reach*progress,-2),color,4)
		for side in [-1,1]:
			var v := goal+Vector2(side*reach,-6)
			draw_line(v,v+Vector2(side*9,-18),color,3,true)
		if kind in [LIGHTNING,FIRE,ROCK]:
			draw_rect(Rect2(goal-Vector2(reach,520),Vector2(reach*2,520)),Color(color,0.05+progress*0.08))
		if kind==SURGE:
			draw_line(goal-Vector2(330*travel,14),goal-Vector2(0,14),Color(color,0.56),3)
	match kind:
		RAVEN: raven(t)
		LIGHTNING: bolt(t,color)
		FIRE: meteor(t,color)
		SURGE: wave(t,color)
	if t>=0 and kind in [LIGHTNING,FIRE] and duel.fx:
		for i in 28:
			var p := Vector2.from_angle(-PI*(i+1)/29.0)*(125+i%7*70)
			var pt := goal+p*t+Vector2.DOWN*590*t*t
			if pt.y<goal.y:
				draw_line(pt,pt-p*0.02,Color(color,1-t/0.72),3,true)

func raven(t: float) -> void:
	var p := origin
	var frame: int = [0,1,2,3,4,5][int(age*12)%6]
	if t < -0.48:
		p += Vector2(travel*35*sin(age*3),sin(age*6)*19)*minf(1,(-t-0.48)*5)
	elif t<0.0:
		var u := -t/0.48
		p = goal-Vector2(travel*402*u,52+190*u*u)
		frame = 6 if t< -0.13 else 7
	else:
		p = goal+Vector2(travel*760*t,-52-950*pow(maxf(0,t-0.17),2))
		frame = 7 if t<0.2 else 8
	var pivot: int = [280,286,284,230,249,208,226,251,206][frame]
	draw_set_transform(p,0,Vector2(travel,1)*0.53)
	var src := Rect2(frame%3*418,floori(frame/3.0)*418,418,418)
	draw_texture_rect_region(BIRD,Rect2(-219,-pivot,418,418),src,Color(1,1,1,clampf((0.72-t)*4,0,1)))
	draw_set_transform(Vector2.ZERO)

func bolt(t: float, color: Color) -> void:
	if t>0.29:
		return
	var last := goal
	for i in range(1,18):
		var next := goal+Vector2(sin(i*15.7+i*i)*25,-i*37)
		var alpha := 0.26 if t<0 else 1-t/0.29
		if duel.fx:
			draw_line(last,next,Color(color,alpha*0.35),16,true)
		draw_line(last,next,Color(color,alpha),3 if t<0 else 6,true)
		last = next

func meteor(t: float, color: Color) -> void:
	if t>0.16:
		return
	var p := goal+Vector2(230,520)*minf(t,0.0)
	for i in 15:
		var q := p-Vector2(6,14)*i+Vector2(sin(i+age*12)*6,0)
		draw_circle(q,23-i,Color(color,0.58-i*0.035))
		if duel.fx:
			var spark := q+Vector2(sin(i*12+age*9)*32,cos(i)*24)
			draw_line(spark,spark-Vector2(4,7),Color("ffdb7c"),2,true)
	if duel.fx:
		for r in [68,54,38]:
			draw_circle(p,r,Color(color,0.15))
	draw_circle(p,14,Color("fff2bd"))

func wave(t: float, color: Color) -> void:
	if t< -0.61:
		return
	var front := goal+Vector2(travel*790*t,0)
	var opacity := clampf((t+0.61)*7,0,1)*clampf(2-t*3,0,1)
	var last := front
	for i in 26:
		var base := front-Vector2(travel*4*i,0)
		var strength := 1-i/26.0
		var point := base-Vector2(travel*strength*18,(36+sin(i*0.62+age*24)*7)*strength)
		draw_line(base,point,Color(color,0.69*strength*opacity),5,true)
		draw_line(last,point,Color("d7ffff",strength*opacity),2,true)
		if duel.fx:
			draw_circle(point,15,Color(color,0.08*opacity))
			if i%2==0:
				draw_circle(point-Vector2(6,15+sin(age*17+i)*12),2,Color(color,opacity))
		last = point

extends Node2D

# O Devorador segue o som. O ponto de impacto trava antes da descida.
const ART := preload("res://art/toll.png")
const CHAINS := {0:2,2:3,6:4}
const WARN := 1.16
const DOWN := 0.32
const REST := 2.65
var active := false
var age := 0.0
var left := 0
var target := Vector2.ZERO
var contact := false
var side := 1
var link := preload("res://combat/hurtbox.gd").new()
@onready var c = get_parent()

func required() -> bool:
	return CHAINS.has(c.journal.section) and not c.journal.has("bells") and not c.journal.finished

func clear() -> void:
	active = false
	visible = false
	contact = false
	age = 0.0
	left = CHAINS.get(c.journal.section,0)
	link.bounds = Rect2(-65,-114,130,111)

func warning() -> String:
	if age<WARN+DOWN or age>=WARN+DOWN+REST:
		return "Saia da sombra!"
	return "Golpeie o elo dourado"

func step(dt: float) -> void:
	var hero: CharacterBody2D = c.hero
	var duel = c.duel
	if not required() or duel.action=="dead":
		return
	if not active:
		if c.wave!=3 or not c.journal.has("seal") or hero.position.x<c.exit_x-820:
			return
		active = true
		show()
		c.peril.cancel()
		c.peril.schedule = []
		duel.message("Ele ouviu o sino.")
		duel.notice_time = 1.4
		begin()
	if hero.position.x<c.exit_x-1330:
		clear()
		return
	age += dt
	if age<WARN*0.38:
		target.x = hero.position.x
	var t := age-WARN-DOWN
	if t>=0 and not contact:
		contact = true
		c.peril.tremor = 0.36
		duel.audio.cue("thunder")
		if absf(hero.position.x-target.x)<137:
			duel.receive(0,42,true)
	if t>=0 and t<REST and duel.DAMAGE.has(duel.action):
		var window: float = duel.age-duel.STARTUP[duel.action]
		if window>=0 and window<0.14 and duel.blade.strike(hero.position,duel.direction,duel.reach(),target,link):
			duel.impact(target)
			left -= 1
			duel.audio.play("hit")
			if left==0:
				c.reward("bells",20,"O sino caiu. A estrada está livre.")
				duel.notice_time = 3
				duel.audio.roar(2)
				clear()
				return
	if t>=REST+0.46:
		begin()
	queue_redraw()

func begin() -> void:
	age = 0
	contact = false
	target = Vector2(c.hero.position.x,c.world.surface(c.exit_x))
	side = 1 if target.x<c.exit_x-360 else -1
	c.duel.audio.roar(1)

func _draw() -> void:
	if not active:
		return
	var t := age-WARN-DOWN
	var head := Rect2(628,0,626,581) if t<0 else Rect2(0,0,622,581)
	var jaw := target+Vector2(side*100,-640+18*cos(age*3))
	draw_set_transform(jaw,0,Vector2(side,1))
	draw_texture_rect_region(ART,Rect2(0,0,823,762),head,Color("a4abc8"))
	draw_set_transform(Vector2.ZERO)
	var height := 660*pow(clampf(-t/DOWN,0,1),1.7) if t<0 else 660*clampf((t-REST)/0.46,0,1)
	if t<0:
		draw_rect(Rect2(target.x-137,target.y-265,274,265),Color(1,0.15,0.04,0.16))
		draw_line(target-Vector2(137,3),target+Vector2(137,-3),Color("ff795a"),6)
		for d in [-1,1]:
			draw_line(target+Vector2(d*137,-3),target+Vector2(d*137,-65),Color("ffac63"),3)
	var floor_y := target.y-height
	if t<0 or t>REST:
		draw_texture_rect_region(ART,Rect2(target.x-173,floor_y-876,346,876),Rect2(106,598,404,656))
	else:
		draw_texture_rect_region(ART,Rect2(target.x-283,floor_y-699,566,699),Rect2(550,598,704,656))
		var point := target-Vector2(0,72)
		draw_circle(point,51,Color(1,0.64,0.11,0.26))
		draw_arc(point,38,0,TAU,48,Color("ffda82"),4,true)
		cast_link(point)
		if c.duel.fx and t<0.5:
			for i in 25:
				var at := target+Vector2((i-12)*72*t,-(250+i%5*68)*t+800*t*t)
				if at.y<target.y:
					draw_circle(at,6,Color(0.8,0.68,0.57,1-t*2))

func cast_link(point: Vector2) -> void:
	for d in [-1,1]:
		draw_set_transform(point+Vector2(d*8,-d*8),0.7,Vector2(1,1.6))
		draw_arc(Vector2.ZERO,11,0,TAU,25,Color("ffdf87"),5,true)
	draw_set_transform(Vector2.ZERO)

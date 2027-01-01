extends Node2D

# O Devorador segue o som. O ponto de impacto trava antes da descida.
var fight := preload("res://lab/king_duel.gd").new()
var art := preload("res://lab/bell_visual.gd").new()
const CHAINS := {0:2,2:3,6:4}
const WARN := 1.16
const LOCK := WARN*0.38
const DOWN := 0.32
const REST := 2.65
var active := false
var age := 0.0
var left := 0
var target := Vector2.ZERO
var contact := false
var link := preload("res://combat/hurtbox.gd").new()
@onready var c = get_parent()

func _ready() -> void:
	fight.boss = self
	add_child(fight)
	add_child(art)

func exposed() -> bool:
	if c.king_stage():
		return fight.exposed()
	var t := age-WARN-DOWN
	return active and t>=0 and t<REST

func required() -> bool:
	return CHAINS.has(c.journal.section) and not c.journal.has("bells") and not c.journal.finished

func clear(won := false) -> void:
	active = false
	if won:
		art.withdraw()
	else:
		art.reset()
	contact = false
	age = 0.0
	fight.reset()
	left = fight.MARKS.size() if c.king_stage() else CHAINS.get(c.journal.section,0)
	link.bounds = Rect2(-65,-114,130,111)

func warning() -> String:
	if c.king_stage():
		return fight.hint()
	if age >= WARN+DOWN+REST:
		return "Afaste-se da garra"
	if age<LOCK:
		return "A sombra segue você"
	if not exposed():
		return "Saia da sombra!"
	return "Golpeie o elo dourado"

func step(dt: float) -> void:
	resolve(dt)
	art.advance(dt)

func resolve(dt: float) -> void:
	var hero: CharacterBody2D = c.hero
	var duel = c.duel
	if not required() or duel.action=="dead":
		return
	if not active:
		if c.wave!=3 or not c.journal.has("seal") or hero.position.x<c.exit_x-820:
			return
		active = true
		c.peril.cancel()
		c.peril.schedule = []
		if not c.world.practice:
			duel.message("O Rei de Pedra despertou." if c.king_stage() else "Ele ouviu o sino.")
			duel.notice_time = 1.4
		begin()
	if hero.position.x<c.exit_x-1330:
		clear()
		return
	age += dt
	if c.king_stage():
		fight.tick(dt)
		return
	if age<LOCK:
		target.x = hero.position.x
	var t := age-WARN-DOWN
	if t>=0 and not contact:
		contact = true
		c.peril.tremor = 0.36
		duel.audio.cue("thunder")
		if absf(hero.position.x-target.x)<137:
			duel.receive(0,42,true)
	if exposed() and duel.DAMAGE.has(duel.action):
		var window: float = duel.age-duel.STARTUP[duel.action]
		if window>=0 and window<0.14 and duel.blade.strike(hero.position,duel.direction,duel.reach(),target,link):
			duel.impact(target)
			left -= 1
			art.snap_link()
			if left==0:
				c.reward("bells",20,"O sino caiu. A estrada está livre.")
				duel.notice_time = 3
				duel.audio.roar(2)
				clear(true)
				return
	if t>=REST+0.46:
		begin()

func begin() -> void:
	age = 0
	contact = false
	target = Vector2(c.hero.position.x,c.world.surface(c.exit_x))
	if c.king_stage():
		fight.begin()
	c.duel.audio.roar(1)

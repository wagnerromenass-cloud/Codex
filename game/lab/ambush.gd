extends Node2D

# A gárgula surge junto à estátua. O grito dá tempo de virar a guarda.
const Stone := preload("res://lab/crossing_stone.gd")
var body := preload("res://combat/hurtbox.gd").new()
var home := Vector2.ZERO
var lurking := false
var launched := false
var elapsed := 0.0
var from := Vector2.ZERO
var target := Vector2.ZERO
var facing := 1
var struck := false

func reset(at: Vector2, active: bool) -> void:
	home = at
	position = at
	lurking = active
	hide()
	launched = false
	elapsed = 0
	struck = false
	body.bounds = Rect2(-34,-26,68,52)
	queue_redraw()

func advance(dt: float, chapter) -> void:
	if not lurking and not visible:
		return
	var player: Vector2 = chapter.hero.position-Vector2(0,60)
	var combat = chapter.duel
	if not launched:
		var offset: Vector2 = player-chapter.route.chest
		if absf(offset.x)>190 or absf(offset.y)>135:
			return
		lurking = false
		show()
		launched = true
		target = player
		from = home
		facing = 1 if target.x>home.x else -1
		combat.audio.cue("shriek")
		combat.message("Gárgula!  •  Bloqueie ou golpeie")
		combat.notice_time = 1.1
	elapsed += dt
	queue_redraw()
	var t := elapsed-1.0
	if t<0:
		position = home-Vector2(0,24*sin(elapsed*PI))
	elif t<0.67:
		position = from.lerp(target,t/0.67)-Vector2(0,50*sin(PI*t/0.67))
	else:
		position = target+Vector2(facing*475*(t-0.67),-220*pow(t-0.67,2))
	if combat.DAMAGE.has(combat.action):
		var active: float = combat.age-combat.STARTUP[combat.action]
		if active>=0 and active<0.14 and combat.blade.strike(chapter.hero.position,combat.direction,combat.reach(),position,body):
			combat.impact(position+Vector2(0,68))
			chapter.reward("gargoyle",8,"Gárgula vencida  +8")
			hide()
			return
	if t>=0.4 and not struck and absf(position.x-player.x)<43 and absf(position.y-player.y)<59:
		struck = true
		combat.receive(facing,22)
	if t>1.68:
		# A criatura caça o jogador de volta até ser atingida ou perder a pista.
		if absf(player.x-home.x)<925:
			elapsed = 0
			struck = false
			facing = -facing
			target = player
			from = player-Vector2(facing*335,205)
			home = from
			combat.audio.cue("shriek")
		else:
			hide()

func _draw() -> void:
	if not launched:
		draw_texture_rect_region(Stone.ATLAS,Rect2(-51,-53,102,75),Stone.TILES[6],Color("716881"))
		draw_circle(Vector2(-43,-14),2.5,Color("ff973b"))
		return
	draw_set_transform(Vector2.ZERO,0,Vector2(-facing,1))
	var wing := int(elapsed*10)%2
	var tint := Color(1.45,1.1,1) if elapsed<0.75 else Color.WHITE
	draw_texture_rect_region(Stone.ATLAS,Rect2(-58 if wing==0 else -82,-104 if wing==0 else -81,156,148 if wing==0 else 122),Stone.TILES[7+wing],tint)
	draw_set_transform(Vector2.ZERO)

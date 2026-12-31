extends Node2D

# Um presságio curto depois de tocar o sino. Sem colisores, sem recompensa.
const SHAPE := preload("res://art/bell_omen.png")
const DURATION := 3.8
var source := Vector2.ZERO
var sight := Vector2.ZERO
var chapter
var time := 0.0
var tint := Color.WHITE
var depth := 0.0

func _ready() -> void:
	chapter = get_parent()
	z_index = -3
	hide()

func ring() -> void:
	if not chapter.giant.required() or chapter.world.practice or not chapter.duel.fx:
		return
	time = 0
	source = chapter.route.seal
	sight = get_viewport().get_camera_2d().get_screen_center_position()
	tint = Color("dec5a1") if chapter.journal.section==0 else Color("b6bcda") if chapter.journal.section==2 else Color("88bcd1")
	depth = 0.81 if chapter.journal.section==0 else 1.0 if chapter.journal.section==2 else 0.92
	show()
	queue_redraw()

func advance(dt: float) -> void:
	if not visible:
		return
	time += dt
	if time>=DURATION or chapter.giant.active or not chapter.duel.fx or chapter.duel.action=="dead":
		hide()
		return
	queue_redraw()

func _draw() -> void:
	var camera := get_viewport().get_camera_2d()
	var half := get_viewport_rect().size * 0.5 / camera.zoom
	var center := camera.get_screen_center_position()
	var alpha := smoothstep(0,0.68,time)*(1.0-smoothstep(2.75,DURATION,time))
	var pass_at := center - (center-sight)*0.22 + Vector2(half.x*0.20-time*69,-half.y*0.274+10*sin(time*2))
	draw_set_transform(pass_at,0,Vector2.ONE*depth)
	var shade := Color(tint,0.76*alpha)
	draw_texture_rect(SHAPE,Rect2(-222,-145,840,280),false,shade)
	draw_set_transform(Vector2.ZERO)
	for i in 3:
		var wave := (time-i*0.38)/1.3
		if wave>=0 and wave<1:
			draw_arc(source,19+wave*186,0.0,TAU,52,Color(1,0.78,0.43,0.86*(1.0-wave)),2,true)

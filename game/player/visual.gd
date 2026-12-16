extends Node2D

# PLACEHOLDER articulado. Os quadros definitivos terão origem nos pés.
var phase := 0.0
var stride := 0.0
var lift := 0.0
var trail := 0.0
var clip := &"idle"

func present(state: StringName, direction: int, speed: Vector2, dt: float) -> void:
	scale.x = direction
	clip = state
	if $Frames.sprite_frames and $Frames.sprite_frames.has_animation(state) and $Frames.sprite_frames.get_frame_count(state):
		$Frames.visible = true
		$Frames.play(state)
	else:
		$Frames.visible = false
	trail = absf(speed.x) / 415
	phase += dt * (6 + trail * 10)
	stride = sin(phase) * trail * 21
	lift = absf(stride) * 0.17
	if state in [&"jump", &"fall"]:
		stride = 16 if state == &"jump" else -12
		lift = 5
	queue_redraw()

func _draw() -> void:
	if $Frames.visible:
		return
	var ink := Color("101421")
	var steel := Color("485262")
	var trim := Color("e7b374")
	var hip := Vector2(0,-46-lift)
	var neck := hip + Vector2(6*trail,-40)
	for side in [-1,1]:
		var foot := Vector2(side*(9+stride),-5-maxf(0,side*cos(phase))*trail*13)
		var knee := hip.lerp(foot,0.5) + Vector2(6,0)
		draw_polyline(PackedVector2Array([hip,knee,foot,foot+Vector2(6,0)]),ink,12,true)
		draw_line(knee,foot,steel,6,true)
	var hem := neck + Vector2(-35-38*trail,67-31*trail+4*sin(phase))
	draw_colored_polygon(PackedVector2Array([neck+Vector2(-8,-4),hem+Vector2(-5,-15),hem,hem+Vector2(9,-9),hem+Vector2(12,4),hip+Vector2(6,2),neck+Vector2(8,0)]),Color("942032"))
	draw_line(neck,hem+Vector2(4,-6),Color("db4340"),4,true)
	draw_line(hip,neck,ink,29,true)
	draw_line(hip+Vector2(4,-5),neck,steel,18,true)
	draw_line(hip-Vector2(13,0),hip+Vector2(14,0),trim,4)
	var head := neck+Vector2(3,-13)
	draw_circle(head,13,ink)
	draw_circle(head+Vector2(5,2),8,Color("c28463"))
	draw_line(head+Vector2(-9,0),head+Vector2(11,-6),ink,8,true)
	draw_line(neck-Vector2(15,0),neck+Vector2(11,0),Color("d33635"),8,true)
	var hand := hip+Vector2(13-stride,0)
	draw_line(neck+Vector2(-6,7),hand,ink,12,true)
	draw_circle(neck+Vector2(-6,9),10,steel)
	draw_arc(neck+Vector2(-6,9),10,PI,TAU,12,trim,2,true)
	draw_line(hand,hand+Vector2(39,29),Color("bfcbd1"),4,true)
	draw_line(hand+Vector2(-6,8),hand+Vector2(6,-8),trim,4,true)

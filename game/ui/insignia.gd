extends RefCounted

const GOLD := Color("ffdfa7")
const BRONZE := Color("b89262")
const SHADE := Color("0b1019b9")

static func ring(pad: Node2D, at: Vector2, r: float, down: bool) -> void:
	pad.draw_circle(at,r,Color("773b25cb") if down else SHADE)
	pad.draw_arc(at,r,0,TAU,64,GOLD if down else BRONZE,1.6,true)
	for i in 4:
		var a := i*PI/2
		pad.draw_arc(at,r-5,a+0.12,a+1.45,16,Color("e5c99777"),1.2,true)
		var edge := at+Vector2.from_angle(a)*(r-3)
		pad.draw_circle(edge,2.3,GOLD,true,-1,true)

static func glyph(pad: Node2D, at: Vector2, action: String) -> void:
	pad.draw_set_transform(at)
	var ink := GOLD
	match action:
		"attack":
			pad.draw_set_transform(at,0.73)
			pad.draw_colored_polygon(PackedVector2Array([Vector2(-4,8),Vector2(-4,-18),Vector2(0,-29),Vector2(4,-18),Vector2(4,8)]),ink)
			pad.draw_line(Vector2(0,-19),Vector2(0,7),BRONZE,1.4,true)
			pad.draw_polyline(PackedVector2Array([Vector2(-13,11),Vector2(0,7),Vector2(13,11)]),ink,3,true)
			pad.draw_line(Vector2(0,7),Vector2(0,21),ink,3,true)
			pad.draw_circle(Vector2(0,22),3,ink)
		"guard":
			pad.draw_polyline(PackedVector2Array([Vector2(0,-19),Vector2(17,-13),Vector2(14,4),Vector2(9,13),Vector2(0,20),Vector2(-9,13),Vector2(-14,4),Vector2(-17,-13),Vector2(0,-19)]),ink,2.7,true)
			pad.draw_colored_polygon(PackedVector2Array([Vector2(0,-13),Vector2(11,-9),Vector2(8,5),Vector2(0,13)]),ink)
		"dodge":
			for i in 3:
				var x := -18+i*12
				pad.draw_polyline(PackedVector2Array([Vector2(x,-14),Vector2(x+12,0),Vector2(x,14)]),Color(ink,0.35+i*0.32),4,true)
		"heal":
			pad.draw_arc(Vector2(0,5),14,-1.16,4.30,36,ink,2.5,true)
			for side in [-1,1]:
				pad.draw_line(Vector2(side*6,-8),Vector2(side*6,-16),ink,2.5,true)
			pad.draw_line(Vector2(-8,-16),Vector2(8,-16),ink,4,true)
			pad.draw_circle(Vector2(0,5),10,Color("cb4940"))
			pad.draw_line(Vector2(-6,5),Vector2(6,5),ink,2.5,true)
			pad.draw_line(Vector2(0,-1),Vector2(0,11),ink,2.5,true)
		"interact":
			pad.draw_polyline(PackedVector2Array([Vector2(0,-21),Vector2(14,0),Vector2(0,21),Vector2(-14,0),Vector2(0,-21)]),ink,3,true)
			pad.draw_circle(Vector2.ZERO,5,ink)
	pad.draw_set_transform(Vector2.ZERO)

static func plaque(pad: Node2D, at: Vector2, width: float, height: float) -> void:
	var points := PackedVector2Array()
	for p in [Vector2(-width/2,0),Vector2(-width/2+14,-height/2),Vector2(width/2-14,-height/2),
			Vector2(width/2,0),Vector2(width/2-14,height/2),Vector2(-width/2+14,height/2)]:
		points.append(at+p)
	pad.draw_colored_polygon(points,Color("090f19cc"))
	pad.draw_line(points[1],points[2],Color("d8ae747d"),1,true)
	pad.draw_line(points[4],points[5],Color("d8ae747d"),1,true)

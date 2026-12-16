extends Node2D

# PLACEHOLDER. Geometria estática em cache, com perspectiva lateral.
func _process(_dt: float) -> void:
	position.x = get_viewport().get_camera_2d().get_screen_center_position().x * 0.65

func _draw() -> void:
	draw_rect(Rect2(-3200,-1000,10000,2000),Color("35445c"))
	for i in 120:
		var shade := Color("35445c").lerp(Color("f1c69e"),i/119.0)
		draw_rect(Rect2(-3200,-120+6*i,10000,7),shade)
	var moon := Vector2(190,160)
	for i in range(10,0,-1):
		draw_circle(moon,52+i*9,Color(1,0.87,0.69,0.034))
	draw_circle(moon,53,Color("ffe2b6"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	for i in 160:
		var pos := Vector2(rng.randf_range(-1800,4200),rng.randf_range(-200,255))
		draw_circle(pos,rng.randf_range(0.6,1.8),Color(1,0.93,0.8,0.5))
	for j in 3:
		for i in range(-12,28):
			var x := i*180.0
			var y := rng.randf_range(235,410)+j*60
			draw_colored_polygon(PackedVector2Array([Vector2(x-320,920),Vector2(x,y),Vector2(x+310,920)]),[Color("83808a"),Color("555e72"),Color("343f55")][j])
	# Torres e muralhas ao fundo. PLACEHOLDER sem textura importada.
	for i in range(-10,25):
		var tx := i * 168.0 + rng.randf_range(-40,40)
		var top := rng.randf_range(245,480)
		var tone := Color("525569")
		draw_rect(Rect2(tx,top,64,470),tone)
		draw_rect(Rect2(tx+42,top,22,470),Color("44495e"))
		for merlon in 5:
			draw_rect(Rect2(tx+merlon*14,top-11,8,12),tone)
		for row in 3:
			draw_rect(Rect2(tx+12,top+18+row*51,7,23),Color("30394c"))
			draw_rect(Rect2(tx+28,top+18+row*51,7,23),Color("30394c"))
		draw_rect(Rect2(tx-5,top,74,6),Color("434659"))
		draw_rect(Rect2(tx+64,top+130,145,330),Color("474f65"))
	for i in 90:
		draw_rect(Rect2(-3200,275+i*4,10000,4),Color(0.87,0.72,0.61,i*0.0048))
	for i in range(-6,16):
		var x := i*310.0
		var y := 295.0 if i%3 else 228.0
		var stone := Color("293245")
		draw_rect(Rect2(x-23,y,46,750),stone)
		draw_rect(Rect2(x+14,y,9,750),Color("484658"))
		for j in range(1,13):
			draw_rect(Rect2(x-23,y+j*32,46,2),Color("1b2334"))
		for dy in [-6,12,160]:
			draw_rect(Rect2(x-31,y+dy,62,10),stone)
		for v in 7:
			var pin := Vector2(x+rng.randf_range(-32,32),y-7)
			for j in rng.randi_range(4,22):
				pin += Vector2(rng.randf_range(-3,3),4)
				draw_circle(pin,rng.randf_range(1,5),Color("1f3438"))
		if i%3 == 1:
			draw_arc(Vector2(x+155,y),155,PI,TAU,40,stone,37,true)
			draw_arc(Vector2(x+155,y),176,PI,TAU,40,stone,6,true)
			for j in 25:
				var ray := Vector2.from_angle(PI+j*PI/24)
				draw_line(Vector2(x+155,y)+ray*137,Vector2(x+155,y)+ray*175,Color("191e2d"),2,true)
			draw_colored_polygon(PackedVector2Array([Vector2(x+22,y),Vector2(x+55,y),Vector2(x+55,y+98),Vector2(x+37,y+80),Vector2(x+22,y+113)]),Color("782f3a"))

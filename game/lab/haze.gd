extends Node2D

var clock := 0.0
var size := Vector2.ZERO
var depth := 0.0

func _process(dt: float) -> void:
	if not visible:
		return
	clock += dt
	size = get_viewport_rect().size
	var center := get_viewport().get_camera_2d().get_screen_center_position()
	position = center-size*0.5
	depth = center.x*0.14
	queue_redraw()

func _draw() -> void:
	if size.x<=0 or size.y<=0:
		return
	weather()
	var light := Color(1.0,0.92,0.72,0.045)
	var fade := Color(0.88,0.91,1.0,0.0)
	for i in 5:
		var x := fposmod(109+i*345-depth+sin(clock*0.3)*28,size.x+480)
		draw_polygon(PackedVector2Array([Vector2(x,0),Vector2(x+54,0),Vector2(x-176,size.y),Vector2(x-397,size.y)]),
			PackedColorArray([light,light,fade,fade]))
	for i in 64:
		var x := fposmod(i*93+clock*(5+i%5)-depth,size.x)
		var y := fposmod(77*i+cos(clock+i)*11,size.y)
		draw_circle(Vector2(x,y),1+i%2,Color(1.0,0.89,0.63,0.36))
	if not get_parent().arcades.visible:
		return
	# Bando distante em deslocamento lateral, discreto sobre as arcadas.
	var lead := fposmod(clock*61.0-depth,size.x+380)-100
	for bird in 7:
		var beat := sin(clock*8.5+bird*2.4)
		var p := Vector2(lead-bird*28,176+sin(clock*0.92+bird)*11+bird*7)
		var wing := Vector2(8,beat*5-1)
		var tint := Color(0.08,0.1,0.14,0.66)
		for side in [-1,1]:
			var joint := p+Vector2(side*wing.x*0.52,wing.y*0.8-1)
			draw_line(p,joint,tint,2.3,true)
			draw_line(joint,p+Vector2(side*wing.x,wing.y),tint,1.25,true)

var climate := 0

func weather() -> void:
	match climate:
		1:
			for i in 215:
				var p := Vector2(fposmod(i*41-depth-clock*320,size.x+100)-30,
					fposmod(i*117+clock*(820+i%7*52),size.y+56)-32)
				draw_line(p,p+Vector2(-9,28),Color(0.74,0.86,1,0.22),1.4,true)
		0,4:
			for i in 36:
				var p := Vector2(fposmod(i*81+depth*0.25+clock*44,size.x),
					fposmod(i*94+clock*32+sin(clock+i)*18,size.y))
				var col := Color("eda25b") if climate==0 else Color("73f9d5")
				draw_circle(p,5,Color(col,0.16))
				draw_line(p,p+Vector2(4,sin(clock*3+i)*4),col,2,true)
		2,5:
			for i in 72:
				var p := Vector2(fposmod(i*81-depth-clock*32+cos(i+clock*2)*16,size.x),
					fposmod(i*121-clock*(40+i%40),size.y))
				draw_circle(p,4,Color(1,0.22,0.06,0.22))
				draw_line(p,p+Vector2(1,-3-i%5),Color("ffb05b"),1.8,true)
		3:
			for i in 22:
				var p := Vector2(fposmod(i*151-depth,size.x),fposmod(i*69+clock*670,size.y))
				draw_line(p,p+Vector2(0,14),Color(0.42,0.85,1,0.34),1.7,true)

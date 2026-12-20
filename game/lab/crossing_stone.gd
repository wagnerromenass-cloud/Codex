extends AnimatableBody2D

const ATLAS := preload("res://art/trials.png")
const STONE := preload("res://art/ruins.png")
const TILES := [Rect2(8,126,403,151),Rect2(425,125,405,118),Rect2(898,57,294,241),
	Rect2(45,618,339,130),Rect2(451,500,358,248),Rect2(860,340,373,409),
	Rect2(42,950,324,244),Rect2(415,776,404,417),Rect2(820,837,434,339)]
const BREAK_AFTER := 0.78
const RETURN_AFTER := 2.38
var home: Vector2
var kind: String
var width: float
var phase := 0.0
var timer := -1.0
var petal := 0
var bitten := false
var shape := CollisionShape2D.new()

func setup(row: Array) -> void:
	home = row[0]
	position = home
	kind = row[1]
	width = row[2]
	collision_layer = 4
	collision_mask = 0
	sync_to_physics = false
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(width,20)
	shape.position.y = 10
	shape.one_way_collision = true
	add_child(shape)
	z_index = -1

func advance(dt: float, hero: CharacterBody2D, combat, clock: float) -> void:
	if absf(hero.position.x-home.x)>1250 and timer<0:
		return
	phase = fposmod(clock+home.x*0.007,3.4)
	match kind:
		"H","V":
			var swing := sin(TAU*phase/3.4)
			position = home+(Vector2(45,0) if kind=="H" else Vector2(0,52))*swing
		"C":
			if timer<0:
				if hero.is_on_floor() and absf(hero.position.y-home.y)<3 and absf(hero.position.x-home.x)<width/2+15:
					timer = 0
					combat.audio.step(true)
			else:
				timer += dt
				if timer>=RETURN_AFTER:
					timer = -1
					shape.disabled = false
				elif timer>=BREAK_AFTER:
					shape.disabled = true
				queue_redraw()
		"T":
			var stage := 2 if phase>=2.55 else (1 if phase>=1.67 else 0)
			if stage!=petal:
				petal = stage
				bitten = false
				queue_redraw()
			var distance := hero.position-home
			if petal==2 and not bitten and absf(distance.x)<50 and distance.y>=-119 and distance.y<=12:
				bitten = true
				combat.receive(0,22)

func _draw() -> void:
	if kind=="C" and timer>=BREAK_AFTER:
		var t := timer-BREAK_AFTER
		if t<0.46:
			for i in 5:
				var src: Rect2 = TILES[1]
				src.position.x += i*81
				src.size.x = 81
				var at := Vector2(-width/2+i*width/5,980*t*t+i*50*t)
				draw_texture_rect_region(ATLAS,Rect2(at,Vector2(width/5,55)),src,Color(1,1,1,1-t/0.46))
		elif timer>RETURN_AFTER-0.48:
			draw_texture_rect_region(ATLAS,Rect2(-width/2,-5,width,55),TILES[1],Color(1,1,1,0.32))
		return
	if kind in ["P","T"] and width>=180:
		draw_texture_rect_region(STONE,Rect2(-36,24,72,1000-home.y),Rect2(523,357,115,299),Color("766675"))
		draw_texture_rect_region(STONE,Rect2(-65,16,130,44),Rect2(489,654,192,84))
	if kind=="C":
		var jitter := sin(timer*64)*3 if timer>=0 else 0.0
		draw_texture_rect_region(ATLAS,Rect2(-width/2+jitter,-6,width,53),TILES[1],Color("ff995c") if timer>=0 else Color.WHITE)
	elif kind in ["H","V"]:
		for side in [-1,1]:
			for j in 4:
				draw_line(Vector2(side*(width/2+6+j*6),13),Vector2(side*(width/2+10+j*6),13),Color("83ebde"),2)
		draw_texture_rect_region(ATLAS,Rect2(-width/2,-7,width,67),TILES[0])
	else:
		draw_texture_rect_region(STONE,Rect2(-width/2,-4,width,34),Rect2(250,861,350,61))
		if width<180:
			draw_texture_rect_region(STONE,Rect2(-width*0.39,22,width*0.78,29),Rect2(489,654,192,84))
	if kind=="T":
		var h: float = [36,80,137][petal]
		if petal>0:
			draw_circle(Vector2(0,-46),67,Color(1,0.26,0.03,0.18))
		draw_texture_rect_region(ATLAS,Rect2(-62,3-h,124,h),TILES[3+petal])

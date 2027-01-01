extends Node2D

const Pose := preload("res://lab/bell_pose.gd")
const LIMBS := preload("res://art/bell_limbs.png")
const FACES := preload("res://art/bell_heads.png")
const TRAIL := preload("res://art/bell_trail.png")
const ARCH := preload("res://art/ruins.png")
const SHOULDER := Rect2(53,4,520,451)
const UPPER := Rect2(642,82,591,302)
const FORE := Rect2(15,480,594,273)
const CHEST := Rect2(635,418,612,384)
const RAISED := Rect2(65,790,467,460)
const FLAT := Rect2(598,841,635,394)
const BELL := Rect2(66,478,370,451)
const SEGMENT := Rect2(865,665,635,92)
const RING := Rect2(547,480,250,458)
const SERPENT := Rect2(10,16,1520,401)
const TAIL := [
	Vector2(0,241), Vector2(371,224), Vector2(665,220),
	Vector2(980,312), Vector2(1212,261), Vector2(1520,235)]
const FADE := 0.82
var pose := Pose.new()
var distant := Node2D.new()
var cues := Node2D.new()
var clock := 0.0
var departure := 0.0
var boss
var fade := 0.0
var broken := Vector2.ZERO
var stone := Color.WHITE
var sky := Color.WHITE
var detailed := true
var bridge := Node2D.new()
var light := GradientTexture2D.new()
var hero_color := Color.WHITE
var lit := false

func _ready() -> void:
	boss = get_parent()
	add_child(bridge)
	bridge.z_index = -3
	bridge.draw.connect(draw_bridge)
	light.width = 128
	light.height = 128
	light.fill = GradientTexture2D.FILL_RADIAL
	light.fill_from = Vector2(0.5,0.5)
	light.fill_to = Vector2(1,0.5)
	light.gradient = Gradient.new()
	light.gradient.colors = PackedColorArray([Color("c6dbf372"),Color("b4d6ff00")])
	add_child(distant)
	distant.z_index = -4
	distant.draw.connect(draw_horizon)
	add_child(cues)
	cues.z_index = 1
	cues.draw.connect(draw_cues)
	reset()

func reset() -> void:
	if lit:
		boss.c.hero.modulate = hero_color
		lit = false
	pose.first = true
	pose.strike_age = 10.0
	departure = 0
	clock = 0
	fade = 0
	hide()

func withdraw() -> void:
	departure = 0.001

func snap_link() -> void:
	broken = boss.fight.mark() if boss.c.king_stage() else boss.target+Pose.LINK_OFFSET
	pose.strike_age = 0

func advance(dt: float) -> void:
	if not boss.active and departure<=0:
		return
	if departure>0:
		departure += dt
		if departure>=FADE:
			reset()
			return
	clock += dt
	fade = smoothstep(0,0.31,clock)*(1.0-smoothstep(0.22,FADE,departure))
	detailed = boss.c.duel.fx
	var zone: int = boss.c.journal.section
	stone = Color("c0b8ae") if zone==0 else Color("98acc7") if zone==2 else Color("7897b0")
	sky = Color("d2bfa3") if zone==0 else Color("a9bbdb") if zone==2 else Color("8194af")
	if not lit:
		hero_color = boss.c.hero.modulate
		lit = true
		bridge.queue_redraw()
	boss.c.hero.modulate = hero_color.lerp(hero_color*Color(1.36,1.26,1.18),fade)
	distant.visible = not boss.c.king_stage()
	bridge.visible = distant.visible
	pose.solve(boss,dt,clock,departure/FADE)
	show()
	bridge.modulate.a = fade
	distant.modulate.a = fade
	self_modulate.a = fade
	queue_redraw()
	cues.queue_redraw()
	distant.queue_redraw()

func draw_horizon() -> void:
	var start := pose.chest + Vector2(-15,-52)
	var far := Color(sky,0.68 if detailed else 0.56)
	var angle := -0.085+pose.ripple*0.43
	if not detailed:
		distant.draw_set_transform(start,angle)
		distant.draw_texture_rect_region(TRAIL,Rect2(-22,-130,691,219),SERPENT,far)
	else:
		# Pequenos giros acumulados, em torno do centro de cada seção do dorso.
		var pivot := start
		var section_start := 0.0
		var camera := get_viewport().get_camera_2d()
		var parallax := clampf((camera.get_screen_center_position().x-start.x)/810.0,-1,1)
		for i in TAIL.size()-1:
			var axis: Vector2 = TAIL[i+1]-TAIL[i]
			var width := axis.x
			var overlap := 0.0 if i==0 else 8.0
			var src := Rect2(SERPENT.position.x+section_start-overlap,SERPENT.position.y,width+overlap,SERPENT.size.y)
			var hinge := angle+0.052*sin(clock*2.1-i*0.87)+parallax*i*0.009
			var local := Vector2(-22, -130) if i==0 else Vector2(-overlap*0.455,-TAIL[i].y*0.546)
			if i==0:
				pivot = start+Vector2(-22,TAIL[i].y*0.546-130).rotated(hinge)
				local.x = 0
				local.y = -TAIL[i].y*0.546
			distant.draw_set_transform(pivot,hinge)
			distant.draw_texture_rect_region(TRAIL,Rect2(local,Vector2((width+overlap)*0.455,219)),src,far)
			pivot += (axis*Vector2(0.455,0.546)).rotated(hinge)
			section_start += width
	distant.draw_set_transform(Vector2.ZERO)

func draw_bridge() -> void:
	# As pedras do aqueduto são fixas, mesmo quando a garra distante se reposiciona.
	var end: float = boss.c.exit_x
	var y: float = boss.c.world.surface(end)-76
	var tint := Color(stone*0.77,0.86)
	for i in 7:
		var x: float = end - 1600 + i*278
		bridge.draw_texture_rect_region(ARCH,Rect2(x+65,y,92,240),Rect2(523,357,115,299),tint)
		bridge.draw_texture_rect_region(ARCH,Rect2(x,y-2,278,24),Rect2(85,861,580,56),tint)

func piece(tex: Texture2D, region: Rect2, at: Vector2, size: Vector2, pivot := Vector2(0.5,0.5), angle := 0.0, ink := Color.WHITE) -> void:
	draw_set_transform(at,angle)
	draw_texture_rect_region(tex,Rect2(-pivot*size,size),region,ink)
	draw_set_transform(Vector2.ZERO)

func segment(a: Vector2, b: Vector2, upper: bool, width: float, ink: Color) -> void:
	var axis := b-a
	var pad := width*0.40
	var length := axis.length()+pad+(pad if upper else width*0.18)
	piece(LIMBS,UPPER if upper else FORE,a,Vector2(length,width),Vector2(pad/length,0.5),axis.angle(),ink)

func wire(a: Vector2,b: Vector2,width: float,ink: Color) -> void:
	piece(TRAIL,SEGMENT,a,Vector2(a.distance_to(b)+2,width),Vector2(0,0.5),(b-a).angle(),ink)

func chime(top: Vector2,angle: float,size: float) -> void:
	var end := top+Vector2(0,size*1.28).rotated(angle)
	var ink := Color("c6a579")
	wire(top,end,size*0.17,ink)
	piece(TRAIL,BELL,end,Vector2(size,size*1.22),Vector2(0.5,0.09),angle*1.1,ink)

func _draw() -> void:
	if boss.c.king_stage():
		return
	var p := pose
	var back := Color(stone,0.93)
	var far := p.far_palm
	segment(p.far_shoulder,p.far_elbow,true,83,back)
	segment(p.far_elbow,far-Vector2(0,78),false,65,back)
	piece(LIMBS,FLAT,far,Vector2(169,98),Vector2(0.5,0.96),0,back)
	piece(LIMBS,CHEST,p.chest,Vector2(361,222),Vector2(0.51,0.48),-0.08,stone)
	var face := Rect2(85,[0,502,1001][p.mouth],877,[500,498,515][p.mouth])
	var size := Vector2(515,face.size.y*0.586)
	piece(FACES,face,p.chin,size,Vector2(0.806,403/face.size.y),p.tilt,Color("efedf5"))
	if detailed:
		chime(p.chin+Vector2(-213,-135).rotated(p.tilt),p.swing-0.1,22)
		chime(p.chin+Vector2(-136,-178).rotated(p.tilt),p.swing*0.8+0.06,29)
		wire(p.chin+Vector2(-234,-173).rotated(p.tilt),p.chin+Vector2(-213,-135).rotated(p.tilt),8,Color("a29a81"))
	var arm := Color("ebebee")
	segment(p.shoulder,p.elbow,true,146,arm)
	piece(LIMBS,SHOULDER,p.shoulder,Vector2(235,211),Vector2(0.50,0.61),p.lift*-0.18,Color("dddde3"))
	segment(p.elbow,p.wrist,false,103,arm)
	chime(p.shoulder+Vector2(-51,28),p.swing,31)
	if detailed:
		chime(p.shoulder+Vector2(-18,42),p.swing*0.65,23)
		chime(p.elbow+Vector2(20,19),p.swing*1.4,27)
	var raised: bool = not boss.exposed() and (departure<=0 or departure>0.15)
	if raised:
		piece(LIMBS,RAISED,p.wrist,Vector2(160,148),Vector2(0.5,0.15),p.lift*0.23)
	else:
		draw_set_transform(p.palm,0,Vector2(1,0.126))
		draw_circle(Vector2.ZERO,142,Color("090d17be"))
		draw_set_transform(Vector2.ZERO)
		piece(LIMBS,FLAT,p.palm,Vector2(269,158),Vector2(0.50,0.96))
	var hook := p.wrist+Vector2(-18,0)
	var ring := p.link+Vector2(23,-29)
	if raised or departure>0:
		ring = hook+Vector2(-24,82).rotated(p.swing)
	var mid := hook.lerp(ring,0.5)+Vector2(-5,6+p.swing*7)
	wire(hook,mid,15,Color("d2b282"))
	wire(mid,ring,15,Color("d2b282"))
	if raised and departure<=0:
		piece(TRAIL,RING,ring,Vector2(28,54),Vector2(0.5,0.1),p.swing,Color("967851"))

func draw_cues() -> void:
	var point: Vector2 = boss.target
	if detailed and boss.active:
		var feet: Vector2 = boss.c.hero.position
		cues.draw_texture_rect(light,Rect2(feet-Vector2(96,146),Vector2(192,173)),false,Color(1,1,1,0.58))
	var time: float = boss.age - boss.WARN - boss.DOWN
	var king: bool = boss.c.king_stage()
	var radius := 137.0
	if king and boss.active:
		boss.fight.effects(cues)
		time = boss.fight.time()
		radius = boss.fight.RADIUS
		if boss.fight.stage==2 and time< -1.25:
			time += 1.25
	if boss.active and time<0:
		var fill := clampf(boss.age/(boss.WARN+boss.DOWN),0,1)
		if king:
			fill = clampf(1.0+time/1.25,0,1)
		var locked: bool = boss.age>=boss.LOCK
		var edge_ink := Color("ffbf7c") if locked else Color("fff1cf")
		cues.draw_rect(Rect2(point-Vector2(radius,201),Vector2(2*radius,201)),Color(0.98,0.13,0.06,0.10+fill*0.11))
		for d in [-1,1]:
			var edge := point+Vector2(d*radius,0)
			cues.draw_line(edge,edge-Vector2(0,64),edge_ink,3)
			if locked:
				var cap := edge-Vector2(0,64)
				cues.draw_line(cap,cap-Vector2(d*15,0),edge_ink,3)
			cues.draw_line(edge,point,Color("d34827"),8)
			cues.draw_line(edge,edge.lerp(point,fill),Color("ffdda0"),4)
	if boss.exposed():
		var link: Vector2 = boss.fight.mark() if king else pose.link
		cues.draw_circle(link,49,Color("150f17b6"))
		var remaining: float = boss.fight.remaining() if king else clampf(1.0-time/boss.REST,0,1)
		cues.draw_arc(link,48,0,TAU,40,Color("604832"),3,true)
		cues.draw_arc(link,48,-PI/2,remaining*TAU-PI/2,40,Color("ffda79"),4,true)
		cues.draw_set_transform(link,0.67)
		cues.draw_texture_rect_region(TRAIL,Rect2(-24,-46,48,92),RING,Color(1.23,1.15,1))
		cues.draw_set_transform(Vector2.ZERO)
		if not king and detailed and time<0.45:
			for i in 18:
				var at := pose.palm+Vector2((i-9)*59*time,-(162+i%5*56)*time+790*time*time)
				if at.y<point.y:
					cues.draw_circle(at,3+i%4,Color(0.8,0.73,0.64,1-time*2))
	var age := pose.strike_age
	if age<0.39:
		for side in [-1,1]:
			var gold := Color(1,0.82,0.41,1.0-age/0.39)
			var tip := broken+Vector2(side*(36+age*135),-age*165+age*age*785)
			cues.draw_arc(tip,17,side*age*9,side*age*9+PI,10,gold,7,true)

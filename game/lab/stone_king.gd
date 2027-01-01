extends Node2D

const ATLAS := preload("res://art/king.png")
const BODY := Rect2(23,0,845,1254)
const ARM := Rect2(879,75,366,319)
const CUFF := Rect2(869,414,375,312)
const HAND := Rect2(853,743,365,426)
var c
var arm := Node2D.new()
var crown := Vector2.ZERO
var hand := Vector2.ZERO
var shoulder := Vector2.ZERO
var elbow := Vector2.ZERO
var width := 0.0
var fist := 0.0
var ink := Color.WHITE
var fall := 0.0
var strike := preload("res://lab/king_strike.gd").new()
var flying := false
var release := Vector2.ZERO
var progress := 0.0

func _ready() -> void:
	c = get_parent()
	z_index = -3
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	arm.z_index = 4
	add_child(arm)
	add_child(strike)
	arm.draw.connect(draw_arm)
	hide()

func reset() -> void:
	strike.hide()
	fall = 0
	flying = false
	hide()

func advance(dt: float) -> void:
	if not c.king_stage():
		return
	var boss = c.giant
	var hazard = c.peril
	if c.journal.has("bells"):
		if not visible:
			return
		fall += dt
		if fall>=1.7:
			strike.hide()
			hide()
			return
	show()
	var cam := get_viewport().get_camera_2d()
	var screen := get_viewport_rect().size/cam.zoom
	var center := cam.get_screen_center_position()
	var top := center.y-screen.y*0.5
	progress = smoothstep(300,c.exit_x-440,c.hero.position.x)
	modulate.a = 1.0-smoothstep(0.55,1.65,fall)
	if boss.active or fall>0:
		strike.pose(c,dt,fall)
		arm.hide()
		queue_redraw()
		if strike.modulate.a>=1.0:
			return
	else:
		strike.hide()
		arm.show()
	var hurt := maxf(0.0,1.0-boss.art.pose.strike_age*3)
	var breath := sin(c.elapsed*1.73)
	width = 274+progress*202
	var x := center.x+screen.x*(0.22-0.065*progress)+sin(c.elapsed*0.81)*14
	crown = Vector2(x+hurt*34,top+112-progress*58+breath*7)
	shoulder = crown+Vector2(-0.327,0.551)*width
	ink = Color("9ab4d3").lerp(Color("fff0de"),progress)
	var rest := shoulder+Vector2(-0.25,0.50+breath*0.03)*width
	hand = rest
	fist = width*0.25
	if hazard.kind==hazard.ROCK:
		var t: float = hazard.age
		var wind := smoothstep(0,0.50,t)-smoothstep(0.50,0.78,t)
		var swing := smoothstep(0.50,0.78,t)-smoothstep(0.86,1.62,t)
		hand += width*(Vector2(-0.13,-0.78)*wind+Vector2(-0.36,-0.41)*swing)
		if t<0.78 or not flying:
			release = hand
		flying = t>=0.78
	else:
		flying = false
	var axis := hand-shoulder
	elbow = shoulder.lerp(hand,0.52)-axis.orthogonal().normalized()*width*0.195
	queue_redraw()
	arm.queue_redraw()

func _draw() -> void:
	if strike.visible:
		# Muralha no plano do Rei. O fim da arena jogável continua no portão.
		var edge: Vector2 = c.route.floors.back().end
		var floor_y: float = c.route.floors.back().position.y-23
		for i in 3:
			var x := edge.x-1020+540*i
			draw_texture_rect_region(c.world.STONE,Rect2(x,floor_y,542,82),Rect2(42,861,1100,136),Color("687796",strike.modulate.a))
			draw_texture_rect_region(c.world.STONE,Rect2(x,floor_y+80,542,198),Rect2(42,893,1100,98),Color("303a52",strike.modulate.a))
		if strike.modulate.a>=1.0:
			return
	draw_set_transform(crown,0,Vector2(-1,1))
	draw_texture_rect_region(ATLAS,Rect2(-width*0.52,0,width,width*1.484),BODY,Color(ink,1.0-strike.modulate.a if strike.visible else 0.82+0.18*progress))
	draw_set_transform(Vector2.ZERO)

func bone(a: Vector2,b: Vector2,region: Rect2,thick: float) -> void:
	var axis := b-a
	arm.draw_set_transform(a,axis.angle())
	arm.draw_texture_rect_region(ATLAS,Rect2(-thick*0.39,-thick/2,axis.length()+thick*0.75,thick),region,ink)

func draw_arm() -> void:
	bone(shoulder,elbow,ARM,width*0.26)
	arm.draw_set_transform(elbow)
	arm.draw_texture_rect_region(ATLAS,Rect2(-0.117*width,-0.105*width,width*0.234,width*0.21),ARM,ink)
	bone(elbow,hand,CUFF,width*0.24)
	arm.draw_set_transform(hand)
	arm.draw_texture_rect_region(ATLAS,Rect2(-fist/2,-fist*0.63,fist,fist*1.16),HAND,ink)
	arm.draw_set_transform(Vector2.ZERO)
	var hazard = c.peril
	if hazard.kind!=hazard.ROCK:
		return
	var k := clampf((hazard.age-0.78)/0.94,0,1)
	var hit: Vector2 = hazard.goal-Vector2(0,53)
	if k<1:
		var pos := release.lerp(hit,k)-Vector2(0,492*k*(1-k))
		var size := lerpf(fist*0.54,110,k)
		arm.draw_set_transform(pos,k*4.1)
		arm.draw_texture_rect_region(ATLAS,Rect2(-size/2,-size/2,size,size),ARM,Color("8f8583"))
		arm.draw_set_transform(Vector2.ZERO)
	elif c.duel.fx:
		var age: float = hazard.age-1.72
		for i in 14:
			var at: Vector2 = hazard.goal+Vector2((i-7)*51*age,age*(655*age-260-i%5*42))
			if at.y<hazard.goal.y:
				arm.draw_circle(at,3+i%6,Color("b39c83"))

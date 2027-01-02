extends Node2D

# Ensaio independente. Origem na ponta cravada. Pivôs em pixels de meia resolução.
const KING := preload("res://art/king_bridge.png")
const GRIP := preload("res://art/climb.png")
const SIZE := 1.82
const TIP := Vector2(14,488)
const EDGE := Vector2(364,282)
const HOLDS := [Vector2(389,255),Vector2(454,277),Vector2(511,256),Vector2(552,222)]
const HAND := [Vector2(335,22),Vector2(1068,24),Vector2(287,650),Vector2(902,648)]
const IMPACT := 1.65
const RISE := 6.9
const END := 15.0
var c
var king := Node2D.new()
var chest := Polygon2D.new()
var pieces: Array[MeshInstance2D] = []
var blade := StaticBody2D.new()
var rider := Sprite2D.new()
var markers := Node2D.new()
var age := 0.0
var angle := 0.0
var lean := 0.0
var grip := -1
var source := -1
var reach := 0.0
var origin := Vector2.ZERO
var contact := Vector2.ZERO
var swing := 0.0
var victory := 0.0
var fatigue := false

func _ready() -> void:
	c = get_parent()
	z_index = -1
	var grid := PlaneMesh.new()
	grid.orientation = PlaneMesh.FACE_Z
	grid.size = Vector2(900,760)
	grid.center_offset = Vector3(384,185,0)
	grid.subdivide_width = 95
	grid.subdivide_depth = 63
	# A região que ficava atrás da espada recebe a couraça do Rei da travessia.
	chest.texture = preload("res://art/king.png")
	chest.polygon = PackedVector2Array([Vector2(502,178),Vector2(556,136),Vector2(640,128),
		Vector2(667,194),Vector2(622,282),Vector2(538,332),Vector2(490,298),Vector2(478,242)])
	chest.uv = PackedVector2Array([Vector2(270,398),Vector2(412,367),Vector2(516,387),
		Vector2(527,444),Vector2(447,551),Vector2(324,636),Vector2(262,587),Vector2(248,494)])
	chest.color = Color("b2a8a2")
	king.add_child(chest)
	for part in [1,0,2]:
		var piece := MeshInstance2D.new()
		piece.texture = KING
		piece.mesh = grid
		piece.material = ShaderMaterial.new()
		piece.material.shader = preload("res://lab/blade_climb.gdshader")
		piece.material.set_shader_parameter("part",part)
		king.add_child(piece)
		pieces.append(piece)
	king.scale = Vector2.ONE*SIZE
	king.position = -TIP*SIZE
	add_child(king)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	var edge := (EDGE-TIP)*SIZE
	rect.size = Vector2(edge.length()+12,16)
	shape.shape = rect
	shape.one_way_collision = true
	shape.one_way_collision_margin = 5
	blade.rotation = edge.angle()
	blade.position = edge*0.5+Vector2.DOWN.rotated(blade.rotation)*8
	blade.collision_layer = 0
	blade.add_child(shape)
	add_child(blade)
	rider.texture = GRIP
	rider.region_enabled = true
	rider.region_filter_clip_enabled = true
	rider.centered = false
	rider.scale = Vector2.ONE*0.235
	rider.z_index = 6
	add_child(rider)
	markers.z_index = 5
	markers.draw.connect(draw_marks)
	add_child(markers)

func _draw() -> void:
	# Muralha distante sob o pé de trás, sem prolongar a arena jogável.
	draw_texture_rect_region(c.world.STONE,Rect2(1040,-13,452,75),Rect2(42,861,930,136),Color("827a79"))
	draw_texture_rect_region(c.world.STONE,Rect2(1040,61,452,198),Rect2(42,893,940,98),Color("323446"))

func reset() -> void:
	position = Vector2(c.exit_x-1000,c.world.surface(c.exit_x))
	c.hero.floor_constant_speed = true
	c.hero.floor_snap_length = 14
	c.hero.climb = self
	release_grip()
	blade.collision_layer = 0
	age = 0
	victory = 0
	fatigue = false
	king.modulate = Color.WHITE
	animate()

func point(p: Vector2) -> Vector2:
	# Os apoios pertencem à peça rígida da espada e do braço próximo.
	var q := Vector2(612,148)+(p-Vector2(612,148)).rotated(angle)
	q = Vector2(599,317)+(q-Vector2(599,317)).rotated(lean)
	return (q-TIP)*SIZE

func animate() -> void:
	var lift := 1.0-smoothstep(1.13,IMPACT,age)+smoothstep(RISE,RISE+1.55,age)
	var shake := sin(age*3.8)*smoothstep(8.5,9.5,age)*0.052
	angle = 0.42*lift+shake
	lean = 0.092*lift+sin(age*1.9)*0.012*lift
	if victory>0:
		angle -= smoothstep(0.1,1.7,victory)*0.42
		lean -= smoothstep(0.1,1.7,victory)*0.19
		king.modulate.a = 1-smoothstep(1,2.1,victory)
	chest.rotation = lean
	chest.position = Vector2(599,317)-Vector2(599,317).rotated(lean)
	for piece in pieces:
		piece.material.set_shader_parameter("shoulder",angle)
		piece.material.set_shader_parameter("spine",lean)
		piece.material.set_shader_parameter("flutter",sin(age*2.8)*8)
	markers.queue_redraw()

func tick(dt: float) -> void:
	if victory>0:
		victory += dt
		animate()
		return
	if c.duel.action=="dead":
		release_grip()
		return
	age += dt
	if age>=IMPACT and age-dt<IMPACT:
		c.peril.tremor = 0.32
		c.duel.audio.cue("thunder")
		var distance: float = c.hero.position.x-position.x
		if absf(distance)<102 and c.hero.position.y>position.y-104:
			c.duel.receive(0,32,true)
	blade.collision_layer = 4 if age>=IMPACT+0.16 and age<RISE else 0
	if age>=RISE and age-dt<RISE:
		c.duel.audio.roar(1)
	if age>=END or (age>9 and grip<0 and c.hero.is_on_floor()):
		release_grip()
		age = 0
		fatigue = false
	animate()

func near_handle() -> bool:
	var feet: Vector2 = c.hero.position-position
	return blade.collision_layer!=0 and feet.distance_to(point(EDGE))<94

func release_grip() -> void:
	grip = -1
	source = -1
	swing = 0
	reach = 0
	rider.hide()
	c.hero.get_node("Visual").show()

func move_to_hold(index: int) -> void:
	source = grip
	grip = index
	reach = 0
	origin = c.hero.position-position-Vector2(0,120)
	c.duel.audio.step()

func show_rider(frame: int) -> void:
	var cell := Vector2(frame%2,frame>>1)*627
	rider.region_rect = Rect2(cell,Vector2(627,627))
	rider.offset = cell-HAND[frame]
	rider.rotation = -0.83+1.2*maxf(0,swing-0.09) if frame==3 else 0.0
	rider.position = contact
	rider.show()

# Chamado antes da locomoção normal. Apenas um sistema escreve no corpo por passo.
func control(dt: float) -> bool:
	var hero = c.hero
	var duel = c.duel
	if grip<0:
		if victory>0 or not near_handle() or not Input.is_action_just_pressed("guard"):
			return false
		if duel.action not in ["free","guard"] or duel.stats.stamina<10:
			return false
		duel.begin("free")
		duel.present()
		hero.get_node("Visual").hide()
		hero.grace = 0
		hero.clear_input()
		move_to_hold(0)
	if Input.is_action_just_pressed("dodge") or Input.is_action_just_pressed("jump") or not duel.stats.spend(4*dt):
		var launch := Input.is_action_just_pressed("jump")
		fatigue = duel.stats.stamina<1
		release_grip()
		hero.velocity = Vector2(Input.get_axis("move_left","move_right")*210,-570 if launch else 0)
		hero.clear_input()
		return true
	reach += dt
	var axis := Input.get_axis("move_left","move_right")
	if reach>0.49 and swing<=0:
		var next := clampi(grip+int(signf(axis)),0,HOLDS.size()-1)
		if grip==3 and age>RISE+1.3 and Input.is_action_just_pressed("attack") and duel.stats.spend(13):
			swing = 0.28
			duel.audio.play("swing")
		elif next!=grip and (next<2 or age>RISE+0.85) and duel.stats.spend(8):
			move_to_hold(next)
	var from := origin if source<0 else point(HOLDS[source])
	var weight := smoothstep(0,0.38,reach)
	contact = from.lerp(point(HOLDS[grip]),weight)
	contact.y += sin(weight*PI)*14
	hero.position = position+contact+Vector2(0,120)
	hero.velocity = Vector2.ZERO
	if swing>0:
		swing -= dt
		show_rider(3)
		if swing<=0:
			duel.impact(position+point(Vector2(569,184))+Vector2(0,68))
			c.journal.mark("bells")
			victory = 0.001
			release_grip()
	else:
		show_rider(1 if source>=0 and weight<0.95 else (2 if grip%2 else 0))
	return true

func hint() -> String:
	if victory>0: return ""
	if fatigue: return "Recupere o fôlego no chão"
	if grip>=0:
		if c.duel.stats.stamina<13 and swing<=0: return "Pouco fôlego • solte e recupere"
		if grip==1 and age<RISE+0.85: return "Aguente • a mão vai subir"
		if grip<3: return "Direita  →  Suba pelo braço"
		if age<RISE+1.3 or reach<0.39: return "Segure firme • o Rei vai erguer a espada"
		return "Ataque o fecho do ombro!"
	if age<IMPACT+0.16: return "Saia da marca • espere a estocada"
	if age>=RISE: return "Volte à ponta e tente de novo"
	if near_handle(): return "Defesa / K  •  Agarre a argola"
	if c.hero.position.x>position.x+100 and c.hero.position.y>position.y-35:
		return "← Volte à ponta da espada"
	return "Corra pela lâmina  →"

func draw_marks() -> void:
	if victory>0: return
	var gold := Color("ffda82")
	if age<IMPACT:
		markers.draw_rect(Rect2(-102,-105,204,105),Color(1,0.3,0.1,0.18))
		markers.draw_line(Vector2(-102,-3),Vector2(102,-3),Color("ff7052"),6)
		markers.draw_line(Vector2(-102,-3),Vector2(-102+204*age/IMPACT,-3),gold,4)
		return
	if grip<0 and age<RISE:
		for i in 4:
			var p := point(TIP.lerp(EDGE,0.16+i*0.2))
			markers.draw_line(p,p+Vector2(21,-12),Color(gold,0.55+0.42*sin(age*6-i)),4,true)
	for i in HOLDS.size():
		var p := point(HOLDS[i])
		var lit := i==grip+1
		markers.draw_arc(p,13,0,TAU,24,Color("40200e"),9,true)
		markers.draw_arc(p,13,0,TAU,24,gold if lit else Color("b08b56"),5,true)
		if lit: markers.draw_arc(p,21+3*sin(age*6),0,TAU,30,gold,2,true)
	if grip==3 and reach>0.39 and age>RISE+1.3:
		var target := point(Vector2(569,184))
		markers.draw_circle(target,23,Color("452418b0"))
		markers.draw_arc(target,23,0,TAU,32,gold,4,true)
		markers.draw_line(target-Vector2(6,-11),target+Vector2(6,-11),gold,6)

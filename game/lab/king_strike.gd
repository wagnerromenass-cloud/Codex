extends MeshInstance2D

const SWORD := preload("res://art/king_sword.png")
const TIP := Vector2(0.023,0.989)
var anchor := Vector2.ZERO
const SPAN := 625.0

func _ready() -> void:
	texture = SWORD
	var grid := PlaneMesh.new()
	grid.orientation = PlaneMesh.FACE_Z
	grid.size = Vector2.ONE
	grid.center_offset = Vector3(0.5,0.5,0)
	grid.subdivide_width = 45
	grid.subdivide_depth = 45
	mesh = grid
	material = ShaderMaterial.new()
	material.shader = preload("res://lab/king_strike.gdshader")
	hide()

func pose(c, dt: float, fall: float) -> void:
	var boss = c.giant
	var t: float = boss.age-boss.WARN-boss.DOWN
	var clock: float = c.elapsed
	if not visible:
		anchor = boss.target
		show()
	if boss.active:
		# Trava a base antes da descida. O alvo não é recalculado pela câmera.
		if boss.age<boss.WARN:
			anchor = anchor.lerp(boss.target,minf(1.0,dt*12))
		else:
			anchor = boss.target
		var up: float = boss.art.pose.lift
		var wind := smoothstep(0.0,0.97,boss.age)
		var strength := up*(0.58+0.42*wind) if t<0 else up*0.58
		var recoil := sin(PI*clampf(t/0.27,0,1))*0.038
		var breath := sin(clock*2.4)*0.009
		var hurt := maxf(0.0,1.0-boss.art.pose.strike_age*3.7)
		var angle := strength*0.32
		var lean := strength*0.21-recoil+breath+hurt*0.056
		# Rotação durante o apoio em torno da ponta cravada.
		var pivot := Vector2(0.68,0.54)
		var shift := (TIP-pivot).rotated(lean-strength*0.21)-(TIP-pivot)
		scale = Vector2.ONE*SPAN
		position = anchor-TIP*SPAN
		material.set_shader_parameter("support",shift)
		material.set_shader_parameter("reach",angle)
		material.set_shader_parameter("lean",lean)
	var sink := smoothstep(0.04,1.65,fall)
	material.set_shader_parameter("breeze",sin(clock*2.1)*0.015)
	material.set_shader_parameter("defeat",sink)
	if fall>0:
		position = anchor-TIP*SPAN+Vector2.DOWN*420*sink
	modulate = Color("eee6da",smoothstep(0,0.36,boss.age) if boss.active and not boss.contact and boss.art.clock<0.5 else 1.0)

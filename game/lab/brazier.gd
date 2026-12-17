extends Node2D

const BOWL := preload("res://art/brazier.png")
const FLAME := preload("res://lab/embers.gdshader")

func _ready() -> void:
	var bowl := Sprite2D.new()
	bowl.texture = BOWL
	bowl.scale = Vector2.ONE * (84.0 / BOWL.get_width())
	bowl.position.y = -35
	add_child(bowl)
	var fire := ColorRect.new()
	fire.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fire.size = Vector2(114,109)
	fire.position = Vector2(-57,-162)
	var shader_material := ShaderMaterial.new()
	shader_material.shader = FLAME
	fire.material = shader_material
	add_child(fire)
	var sparks := CPUParticles2D.new()
	sparks.position.y = -65
	sparks.amount = 12
	sparks.lifetime = 1.3
	sparks.direction = Vector2.UP
	sparks.spread = 30
	sparks.initial_velocity_min = 32
	sparks.initial_velocity_max = 74
	sparks.gravity = Vector2(22,-16)
	sparks.scale_amount_min = 1
	sparks.scale_amount_max = 2
	sparks.color = Color("ffcc68")
	add_child(sparks)
	var radius := GradientTexture2D.new()
	radius.fill = GradientTexture2D.FILL_RADIAL
	radius.fill_from = Vector2(0.5,0.5)
	radius.fill_to = Vector2(1,0.5)
	radius.gradient = Gradient.new()
	radius.gradient.colors = PackedColorArray([Color.WHITE,Color.TRANSPARENT])
	var light := PointLight2D.new()
	light.texture = radius
	light.texture_scale = 4.0
	light.position.y = -60
	light.color = Color("ff923d")
	light.energy = 0.78
	add_child(light)
	var bounds := VisibleOnScreenNotifier2D.new()
	bounds.rect = Rect2(-160,-240,320,340)
	bounds.screen_exited.connect(func(): sparks.emitting = false; light.enabled = false)
	bounds.screen_entered.connect(func(): sparks.emitting = true; light.enabled = true)
	sparks.emitting = false
	light.enabled = false
	add_child(bounds)

func set_fx(enabled: bool) -> void:
	for child in get_children():
		if child is CPUParticles2D or child is PointLight2D or child is ColorRect:
			child.visible = enabled

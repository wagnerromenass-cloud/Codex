extends Node2D

const VALLEY := preload("res://art/valley.png")
const RUINS := preload("res://art/ruins.png")
var climate := 0
var sky := Sprite2D.new()
var arcades := Node2D.new()

func _ready() -> void:
	sky.texture = VALLEY
	sky.centered = false
	add_child(sky)
	add_child(arcades)
	for x in [-860,1030,2160,3430,4570]:
		var arches := Sprite2D.new()
		arches.texture = RUINS
		arches.region_enabled = true
		arches.region_rect = Rect2(0,0,1536,752)
		arches.centered = false
		arches.position = Vector2(x, -15 if x == 1030 else 35)
		arches.scale = Vector2.ONE * (0.85 if x == 1030 else 0.78)
		arches.flip_h = x == 2160 or x == 4570
		arches.modulate = Color(0.78,0.83,0.94)
		var wind := ShaderMaterial.new()
		wind.shader = preload("res://lab/wind.gdshader")
		arches.material = wind
		arcades.add_child(arches)
	get_viewport().size_changed.connect(fit)
	fit()

func fit() -> void:
	var size := get_viewport_rect().size
	sky.scale = Vector2.ONE * maxf(size.x/sky.texture.get_width(),size.y/sky.texture.get_height())*1.08

func _process(_dt: float) -> void:
	var camera := get_viewport().get_camera_2d()
	var center := camera.get_screen_center_position()
	var view := get_viewport_rect().size / camera.zoom
	if climate==0:
		sky.scale = Vector2.ONE*maxf(view.x/sky.texture.get_width(),view.y/sky.texture.get_height())*1.08
	var excess := sky.scale*sky.texture.get_size()-view
	var progress := clampf((center.x-view.x*0.5)/maxf(1,camera.limit_right-view.x),0,1)
	var pan := (0.72+progress*0.28) if climate==0 else progress
	sky.position = center - view*0.5 - excess*Vector2(pan,clampf(center.y/760,0,1))
	arcades.position.x = (center.x-640)*0.22

func set_area(zone: int, index: int) -> void:
	sky.texture = preload("res://art/king_valley.png") if index==0 else VALLEY
	climate = zone
	if zone in [1,2,4]:
		var view := AtlasTexture.new()
		view.atlas = preload("res://art/kingdoms.png")
		view.region = Rect2(0,[0,0,513,0,1026][zone],1024,507)
		view.filter_clip = true
		sky.texture = view
	elif zone in [3,5]:
		var crop := AtlasTexture.new()
		crop.atlas = preload("res://art/horizons.png")
		crop.region = Rect2(0,0 if zone==3 else 446,1774,440)
		sky.texture = crop
	sky.modulate = Color(["fff4ea","d2defa","ffe8dc","c6d5f2","f8ecff","ffc29f"][zone])
	arcades.visible = zone!=3
	for i in arcades.get_child_count():
		var piece := arcades.get_child(i) as Sprite2D
		piece.visible = (zone==0 and i in [1,3]) or (zone in [1,2,4,5] and (i+index)%4==0)
		piece.flip_h = (i+index)%2==0
		piece.modulate = Color(0.73,0.8,0.88) if zone!=5 else Color("b49484")

	fit()
	if not has_node("Haze"):
		var layer := preload("res://lab/haze.gd").new()
		layer.name = "Haze"
		add_child(layer)
	$Haze.climate = zone
	set_fx($"../Duel".fx)

func set_fx(enabled: bool) -> void:
	if has_node("Haze"):
		$Haze.visible = enabled
		for piece in arcades.get_children():
			piece.material.set_shader_parameter("motion",float(enabled))
		sky.material = null
		if enabled:
			var mist := ShaderMaterial.new()
			mist.shader = preload("res://lab/mist.gdshader")
			mist.set_shader_parameter("cascade",not arcades.visible)
			sky.material = mist

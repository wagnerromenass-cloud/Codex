extends Sprite2D

# Cada recorte conserva o ponto de apoio original, sem deslocar a física.
const CROPS := [
	Rect2(0,0,300,303),Rect2(310,48,376,252),Rect2(650,0,268,303),Rect2(942,62,321,239),
	Rect2(0,306,300,306),Rect2(307,367,309,245),Rect2(641,325,280,287),Rect2(954,414,309,198),
	Rect2(0,632,306,296),Rect2(314,632,328,296),Rect2(643,613,270,316),Rect2(950,671,313,257),
	Rect2(0,960,304,280),Rect2(309,943,288,297),Rect2(619,1022,304,218),Rect2(935,1099,328,141)]
const PIVOTS := [
	Vector2(145,291),Vector2(440,290),Vector2(801,290),Vector2(1076,291),
	Vector2(154,606),Vector2(456,604),Vector2(790,600),Vector2(1115,598),
	Vector2(137,918),Vector2(473,916),Vector2(774,916),Vector2(1087,910),
	Vector2(149,1221),Vector2(440,1219),Vector2(771,1216),Vector2(1095,1221)]

func _init() -> void:
	texture = preload("res://art/duel.png")
	region_enabled = true
	region_filter_clip_enabled = true
	centered = false
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func show_pose(index: int, direction: int) -> void:
	material = null
	texture = preload("res://art/duel.png")
	visible = index >= 0
	if visible:
		region_rect = CROPS[index]
		offset = region_rect.position-PIVOTS[index]
		scale = Vector2(direction,1) * (0.53 if index < 8 else 0.48)

# Arqueiro nas duas fileiras superiores, Sentinela nas inferiores.
const SUPPORT := [302,301,302,303,617,616,615,613,920,921,921,921,1227,1226,1228,1237]

func show_watch(index: int, direction: int) -> void:
	texture = preload("res://art/watch.png")
	var y: int = [0,315,628,940][floori(index/4.0)]
	if index==11:
		y = 618
	if index==7:
		y = 500
	var x := floori(index%4*313.5)+1
	region_rect = Rect2(x,y,311,SUPPORT[index]-y+4)
	offset = Vector2(-155,y-SUPPORT[index])
	scale = Vector2(direction,1)*(0.49 if index<8 else 0.78)
	visible = true

const BELT := [161,163,144,158,145,146,153,153,157,162,145,149,155,153,155,143]
const FLOOR_Y := [293,293,291,292,607,606,607,607,917,917,916,915,1235,1235,1235,1234]

var edge := ShaderMaterial.new()

func show_action(index: int, direction: int, evade: bool) -> void:
	if not edge.shader:
		edge.shader = preload("res://combat/blade.gdshader")
	material = edge if index in [2,3] else null
	if material:
		edge.set_shader_parameter("pose",index)
	texture = preload("res://art/stride.png") if evade else preload("res://art/sabre.png")
	visible = true
	var x := floori(index%4*313.5)
	var y := floori(index/4.0)*314
	var width := 312
	if not evade and index==2:
		width = 363
	elif not evade and index==3:
		x += 15
		width = 295
	region_rect = Rect2(x,y,width,311)
	if evade:
		offset = -preload("res://player/visual.gd").FOOT[index]
	else:
		offset = Vector2(-BELT[index],y-FLOOR_Y[index])
	scale = Vector2(direction,1)*(0.46 if evade else 0.51)

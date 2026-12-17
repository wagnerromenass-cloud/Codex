extends Node2D

const ATLAS := preload("res://art/hero.png")
# Pivôs no atlas original em pixels. O deslocamento da capa não move a cápsula.
const PIVOTS := [
	Vector2(190,300), Vector2(504,299), Vector2(817,300), Vector2(1129,300),
	Vector2(186,609), Vector2(500,608), Vector2(816,609), Vector2(1124,608),
	Vector2(177,907), Vector2(495,910), Vector2(805,907), Vector2(1127,911),
	Vector2(161,1205), Vector2(479,1220), Vector2(780,1218), Vector2(1090,1220)]
const RUNNER := preload("res://art/stride.png")
const FOOT := [
	Vector2(174,299),Vector2(174,297),Vector2(170,298),Vector2(170,309),
	Vector2(174,298),Vector2(170,297),Vector2(168,297),Vector2(170,309),
	Vector2(165,300),Vector2(165,286),Vector2(165,281),Vector2(166,302),
	Vector2(145,290),Vector2(154,285),Vector2(147,283),Vector2(152,280)]
const CLIPS := {&"idle":[0,1,2,1,0,3], &"walk":[4,5,6,7], &"run":[0,1,2,3,4,5,6,7],
	&"jump":[8,9,10], &"fall":[10,11], &"land":[12,13]}
const RATES := {&"idle":2.5, &"walk":6, &"run":12, &"jump":7, &"fall":6, &"land":13}
var gait := 0.0
@onready var sprite: AnimatedSprite2D = $Frames
var impact := 0.0
var air_time := 0.0

func _ready() -> void:
	set_fx(true)
	var clips := SpriteFrames.new()
	clips.remove_animation("default")
	for key in CLIPS:
		clips.add_animation(key)
		clips.set_animation_speed(key, RATES[key])
		clips.set_animation_loop(key, key in [&"idle",&"walk",&"run"])
		for index in CLIPS[key]:
			var cell := AtlasTexture.new()
			cell.atlas = ATLAS if key in [&"idle",&"walk"] else RUNNER
			var column := int(index) % 4
			var row := floori(index / 4.0)
			var origin := Vector2(column*314,row*313 if cell.atlas==ATLAS else row*314)
			var frame_size := Vector2(314 if column < 3 else 312,312)
			cell.region = Rect2(origin,frame_size)
			cell.filter_clip = true
			clips.add_frame(key,cell)
	sprite.sprite_frames = clips
	sprite.centered = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.scale = Vector2.ONE * 0.46
	sprite.frame_changed.connect(align_frame)
	sprite.animation_changed.connect(align_frame)
	sprite.show()
	sprite.play(&"idle")
	align_frame()

func align_frame() -> void:
	var cell := sprite.sprite_frames.get_frame_texture(sprite.animation,sprite.frame) as AtlasTexture
	var index: int = CLIPS[sprite.animation][sprite.frame]
	if cell.atlas == ATLAS:
		sprite.offset = cell.region.position - PIVOTS[index]
	else:
		sprite.offset = -FOOT[index]

func present(state: StringName, direction: int, speed: Vector2, dt: float) -> void:
	scale.x = direction
	impact = maxf(0,impact-dt)
	if state in [&"jump",&"fall"]:
		air_time += dt
		impact = 0
	else:
		if state == &"land" and air_time > 0.18:
			impact = 0.15
		air_time = 0
	var clip := state
	if impact > 0:
		clip = &"land"
	elif state == &"land":
		clip = &"idle"
	var moving := clip in [&"walk",&"run"]
	sprite.speed_scale = 0.0 if moving else 1.0
	if sprite.animation != clip:
		sprite.play(clip)
		align_frame()
	if moving:
		# A fase é distância percorrida em ciclos de passada, mesmo ao trocar de ritmo.
		var last := floori(gait*2)
		gait = fposmod(gait+absf(speed.x)*dt/(201.0 if clip==&"run" else 151.0),1.0)
		sprite.frame = floori(gait*CLIPS[clip].size())
		if last!=floori(gait*2) and sprite.visible:
			get_parent().duel.audio.step()
	elif clip==&"idle":
		gait = 0.0
	visible = get_parent().position.y < 860
	if visible:
		queue_redraw()

func _draw() -> void:
	draw_scabbard()
	if get_parent().is_on_floor():
		draw_set_transform(Vector2.ZERO,0,Vector2(1,0.14))
		draw_circle(Vector2.ZERO,38,Color(0.03,0.02,0.04,0.58))

# Bainha articulada no cinto. A lâmina já faz parte das poses de combate.
func draw_scabbard() -> void:
	if not sprite.visible:
		return
	var anchors := [Vector2(0,-67),Vector2(-1,-66),Vector2(-2,-66),Vector2(0,-67),
		Vector2(-4,-64),Vector2(-4,-66),Vector2(-6,-65),Vector2(-4,-66),
		Vector2(-4,-62),Vector2(-2,-59),Vector2(-6,-60),Vector2(-5,-63),
		Vector2(-5,-65),Vector2(-6,-65),Vector2(-5,-40),Vector2(-6,-57)]
	var index: int = CLIPS[sprite.animation][sprite.frame]
	if sprite.animation not in [&"idle",&"walk"]:
		index = 14+sprite.frame if sprite.animation==&"land" else 8+index%4
	var root: Vector2 = anchors[index]
	var axis := Vector2(-1,0.62 if index < 8 else 0.31).normalized()
	draw_line(root-axis*15,root+axis*65,Color("190e12"),7,true)
	draw_line(root,root+axis*64,Color("674538"),4,true)
	draw_line(root,root+axis*63,Color("bd9361"),1,true)
	draw_line(root+axis*58,root+axis*65,Color("c89156"),4,true)
	draw_line(root-axis*12,root,Color("99573b"),3,true)
	draw_circle(root-axis*15,3,Color("e9d496"))
	draw_line(root-axis.orthogonal()*11,root+axis.orthogonal()*11,Color("d7ac72"),3,true)

func set_fx(enabled: bool) -> void:
	sprite.material = null
	if enabled:
		var fabric := ShaderMaterial.new()
		fabric.shader = preload("res://player/cloth.gdshader")
		sprite.material = fabric

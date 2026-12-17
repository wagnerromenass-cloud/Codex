extends Node

const CLIPS := {
	"swing":preload("res://art/swing.wav"), "hit":preload("res://art/clang.wav"),
	"hurt":preload("res://art/hurt.wav"), "relic":preload("res://art/relic.wav")}
var effects := AudioStreamPlayer.new()
var boots := AudioStreamPlayer.new()
var strings := AudioStreamPlayer.new()
var drums := AudioStreamPlayer.new()
var intensity := 0.0
var music := true

func _ready() -> void:
	for channel in [effects,boots,strings,drums,heart,dramatic,rain]:
		add_child(channel)
	if DisplayServer.get_name()=="headless":
		return
	heart.stream = preload("res://art/pulse.wav")
	heart.volume_db = -7
	rain.stream = preload("res://art/rain.wav")
	rain.finished.connect(rain.play)
	boots.stream = preload("res://art/step.wav")
	strings.stream = preload("res://art/ruins_theme.wav")
	drums.stream = preload("res://art/pursuit.wav")
	strings.volume_db = -11
	drums.volume_db = -80
	strings.play()
	drums.play()
	var wind := AudioStreamPlayer.new()
	wind.stream = preload("res://art/wind.wav")
	wind.volume_db = -5
	add_child(wind)
	wind.finished.connect(wind.play)
	wind.play()

# Tensão do chefe por fase: tambores mais altos e rápidos, cordas mais graves.
const STAGE_DRUM_GAIN := [1.0,1.35,1.7]
const STAGE_DRUM_PITCH := [1.0,1.08,1.17]
const STAGE_STRING_PITCH := [1.0,0.94,0.87]
const STAGE_HEARTBEAT := 0.72
const ROAR_PITCH := [0.62,0.55,0.48]
var boss_stage := 1

func stage(value: int) -> void:
	boss_stage = clampi(value,1,3)
	drums.pitch_scale = STAGE_DRUM_PITCH[boss_stage-1]
	strings.pitch_scale = STAGE_STRING_PITCH[boss_stage-1]

# Rugido da Sentinela: o grito existente, grave, com trovão por baixo na troca de fase.
func roar(value: int) -> void:
	stage(value)
	if DisplayServer.get_name()=="headless":
		return
	dramatic.volume_db = -4
	dramatic.pitch_scale = ROAR_PITCH[boss_stage-1]
	dramatic.stream = CUES.shriek
	dramatic.play()

func mix_combat(dt: float, threat: bool) -> void:
	intensity = move_toward(intensity,float(threat),dt*(1.2 if threat else 0.45))
	drums.volume_db = linear_to_db(0.0001+minf(1.0,0.47*intensity*STAGE_DRUM_GAIN[boss_stage-1])) if music else -80
	strings.volume_db = -11-3*intensity if music else -80

func step(landing := false) -> void:
	if boots.stream:
		boots.volume_db = -4 if landing else -10
		boots.pitch_scale = randf_range(0.65,0.79) if landing else randf_range(0.91,1.08)
		boots.play()

func play(key: String) -> void:
	if DisplayServer.get_name()=="headless":
		return
	effects.stream = CLIPS[key]
	effects.pitch_scale = randf_range(0.91,1.06)
	effects.play()

const CUES := {"shriek":preload("res://art/shriek.wav"),"thunder":preload("res://art/thunder.wav"),
	"toll":preload("res://art/toll.wav"),"victory":preload("res://art/victory.wav")}
var dramatic := AudioStreamPlayer.new()
var heart := AudioStreamPlayer.new()
var rain := AudioStreamPlayer.new()
var heartbeat := 0.0

func cue(key: String) -> void:
	if DisplayServer.get_name()=="headless":
		return
	dramatic.volume_db = -7 if key!="shriek" else -10
	dramatic.pitch_scale = 1.0
	dramatic.stream = CUES[key]
	dramatic.play()

# Aviso de golpe imbloqueável: o grito existente, mais agudo e mais baixo.
const WARN_PITCH := 1.35
const WARN_VOLUME := -9.0

func warn() -> void:
	if DisplayServer.get_name()=="headless":
		return
	dramatic.volume_db = WARN_VOLUME
	dramatic.pitch_scale = WARN_PITCH
	dramatic.stream = CUES.shriek
	dramatic.play()

func weather(zone: int) -> void:
	if not rain.stream:
		return
	if zone in [1,3]:
		rain.volume_db = -6 if zone==1 else -13
		rain.pitch_scale = 1.0 if zone==1 else 0.64
		rain.play()
	else:
		rain.stop()

func tension(dt: float, hp: int) -> void:
	heartbeat -= dt
	if heartbeat<=0 and hp>0 and (hp<=32 or boss_stage==3) and heart.stream:
		heartbeat = 0.59+hp*0.008 if hp<=32 else STAGE_HEARTBEAT
		heart.play()

func _exit_tree() -> void:
	for channel in get_children():
		if channel is AudioStreamPlayer:
			channel.stop()

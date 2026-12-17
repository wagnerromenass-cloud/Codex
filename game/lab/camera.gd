extends Camera2D

@export_range(0.8, 1.5) var magnification := 1.0
@export var lead := 112.0
@onready var player: CharacterBody2D = $"../Player"

func _ready() -> void:
	get_viewport().size_changed.connect(fit)
	fit()
	snap()

func fit() -> void:
	var screen := get_viewport_rect().size
	var bounds := Vector2(limit_right - limit_left, limit_bottom - limit_top)
	zoom = Vector2.ONE * maxf(magnification, maxf(screen.x / bounds.x, screen.y / bounds.y))

func snap() -> void:
	position = player.position - Vector2(0, 188)
	reset_smoothing()

func _physics_process(dt: float) -> void:
	var chapter = get_parent().chapter
	if chapter:
		var close: bool = chapter.foe.visible and chapter.foe.stats.hp>0 and chapter.foe.position.distance_to(player.position)<315
		var target := 1.0
		if chapter.duel.fx and chapter.journal.section==9 and chapter.wave==2:
			target = 1.09 if close else 1.0
		zoom = zoom.lerp(Vector2.ONE*magnification*target,1-exp(-dt*2.2))
	position.x = player.position.x + clampf(player.velocity.x / 415.0, -1, 1) * lead
	position.y = lerpf(position.y, minf(player.position.y, 620) - 188, 1 - exp(-5 * dt))
	var duel = $"../Duel"
	offset = Vector2.ZERO
	if chapter and duel.fx and chapter.peril.tremor>0:
		offset.y = sin(122*chapter.peril.tremor)*chapter.peril.tremor*19
	if duel.fx and duel.spark_time > 0:
		offset = Vector2.from_angle(duel.spark_time*127)*duel.spark_time*28

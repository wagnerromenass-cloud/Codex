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
	position.x = player.position.x + clampf(player.velocity.x / 415.0, -1, 1) * lead
	position.y = lerpf(position.y, minf(player.position.y, 620) - 188, 1 - exp(-5 * dt))

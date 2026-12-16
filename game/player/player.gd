extends CharacterBody2D

const WALK := 225.0
const RUN := 415.0
const COYOTE := 0.10
const BUFFER := 0.14
var grace := 0.0
var queued := 0.0
var facing := 1
var state := &"idle"

func clear_input() -> void:
	queued = 0.0

func respawn(at: Vector2) -> void:
	position = at
	velocity = Vector2.ZERO
	grace = 0
	clear_input()
	facing = 1
	reset_physics_interpolation()

func _physics_process(dt: float) -> void:
	var axis := Input.get_axis("move_left", "move_right")
	var running := Input.is_action_pressed("run")
	var target := axis * (RUN if running else WALK)
	var accel := 2300.0 if is_on_floor() else 1360.0
	velocity.x = move_toward(velocity.x, target, accel * dt)
	if axis:
		facing = int(signf(axis))
	grace = COYOTE if is_on_floor() else maxf(0, grace - dt)
	queued = BUFFER if Input.is_action_just_pressed("jump") else maxf(0, queued - dt)
	velocity.y = minf(velocity.y + get_gravity().y * dt, 1050)
	if queued > 0 and grace > 0:
		velocity.y = -730
		grace = 0
		queued = 0
	var airborne := not is_on_floor()
	move_and_slide()
	if not is_on_floor():
		state = &"jump" if velocity.y < 0 else &"fall"
	elif airborne:
		state = &"land"
	elif absf(velocity.x) < 1:
		state = &"idle"
	else:
		state = &"run" if absf(velocity.x) > WALK else &"walk"
	$Visual.present(state, facing, velocity, dt)

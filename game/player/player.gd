extends CharacterBody2D

const WALK := 225.0
const RUN := 415.0
const COYOTE := 0.10
const BUFFER := 0.14
var climb
var grace := 0.0
var queued := 0.0
var facing := 1
@onready var duel = $"../Duel"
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

func advance_attack() -> float:
	if not duel.DAMAGE.has(duel.action) or not is_on_floor() or not duel.foe.visible:
		return 0.0
	var gap: Vector2 = duel.foe.position-position
	if absf(gap.y)>48 or gap.x*duel.direction<64 or gap.x*duel.direction>150:
		return 0.0
	var progress: float = duel.age/duel.STARTUP[duel.action]
	return duel.direction*160.0*sin(PI*progress) if progress<1 else 0.0

func _physics_process(dt: float) -> void:
	if duel.freeze > 0:
		duel.freeze -= dt
		if not (Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("dodge")):
			return
	if climb and climb.control(dt):
		return
	var axis := Input.get_axis("move_left", "move_right")
	var running: bool = duel.step(dt,axis,Input.is_action_pressed("run"))
	if duel.action != "free":
		facing = duel.direction
		axis = axis*0.32 if duel.action=="guard" else 0.0
		queued = 0
	var target := axis * (RUN if running else WALK)
	var accel := 2300.0 if is_on_floor() else 1360.0
	velocity.x = move_toward(velocity.x, target, accel * dt)
	if duel.DAMAGE.has(duel.action):
		velocity.x = advance_attack()+duel.kick
	if duel.action == "dodge":
		velocity.x = duel.direction * (575 if duel.age < 0.24 else 140)
	elif duel.action in ["dead","hurt","execute"]:
		velocity.x = 0
	if axis:
		facing = int(signf(axis))
	grace = COYOTE if is_on_floor() else maxf(0, grace - dt)
	queued = BUFFER if Input.is_action_just_pressed("jump") else maxf(0, queued - dt)
	velocity.y = minf(velocity.y + get_gravity().y * dt, 1050)
	if duel.action != "free":
		queued = 0
	if queued > 0 and grace > 0:
		velocity.y = -730
		grace = 0
		queued = 0
	if climb and climb.near_handle() and position.x>=climb.position.x+610 and velocity.x>0 and is_on_floor():
		velocity.x = 0
	var airborne := not is_on_floor()
	move_and_slide()
	if not is_on_floor():
		state = &"jump" if velocity.y < 0 else &"fall"
	elif airborne:
		state = &"land"
		if $Visual.air_time > 0.18:
			duel.land(position)
	elif absf(velocity.x) < 1:
		state = &"idle"
	else:
		state = &"run" if absf(velocity.x) > WALK else &"walk"
	$Visual.present(state, facing, velocity, dt)
	var dx := get_position_delta().x - get_platform_velocity().x * dt
	duel.present(dx,dt)

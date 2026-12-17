extends SceneTree

var failures := 0
var checks := 0
var world
var hero
var hud

func _initialize() -> void:
	call_deferred("run_checks")

func check(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failures += 1
		printerr("FAIL ", label)

func steps(count: int) -> void:
	for i in count:
		await physics_frame

func touch(id: int, point: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = id
	e.position = point
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func place(point: Vector2) -> void:
	hud.clear_touches()
	hero.respawn(point)
	await steps(14)

func run_checks() -> void:
	root.size = Vector2i(1280,720)
	world = load("res://lab/course.tscn").instantiate()
	root.add_child(world)
	hero = world.get_node("Player")
	hud = world.get_node("HUD")
	var camera = world.get_node("Camera")
	var frames = hero.get_node("Visual/Frames")
	for clip in ["idle","walk","run","jump","fall","land"]:
		check(frames.sprite_frames.has_animation(clip),clip)
	check(world.get_node("Arcades").sky.texture.get_width() == 1774,"sky")
	await steps(20)
	for pair in [["move_left",KEY_A],["move_right",KEY_D],["move_left",KEY_LEFT],
			["move_right",KEY_RIGHT],["run",KEY_SHIFT],["jump",KEY_SPACE],["pause",KEY_ESCAPE]]:
		var e := InputEventKey.new()
		e.keycode = pair[1]
		check(InputMap.event_is_action(e,pair[0]),pair[0]+OS.get_keycode_string(pair[1]))
	check(hero.is_on_floor() and absf(hero.position.y-560)<1,"ground")
	Input.action_press("move_right")
	await steps(4)
	check(hero.velocity.x>0 and hero.velocity.x<225,"acceleration")
	await steps(12)
	check(hero.velocity.x==225,"walk")
	check(frames.animation == &"walk","walk visual")
	Input.action_press("run")
	await steps(16)
	check(hero.velocity.x==415,"run")
	check(frames.animation == &"run","run visual")
	Input.action_release("move_right")
	Input.action_release("run")
	await steps(15)
	check(hero.velocity.x==0,"brake")
	Input.action_press("jump")
	await steps(3)
	Input.action_release("jump")
	check(hero.velocity.y<0 and not hero.is_on_floor(),"jump")
	check(frames.animation == &"jump","jump visual")
	Input.action_press("move_left")
	await steps(26)
	check(hero.velocity.y>0 and hero.velocity.x<0 and hero.facing==-1,"gravity/air")
	check(frames.animation == &"fall","fall visual")
	Input.action_release("move_left")
	await steps(19)
	Input.action_press("jump")
	await steps(6)
	Input.action_release("jump")
	check(hero.velocity.y<0,"buffer")
	await place(Vector2(2240,555))
	Input.action_press("move_right")
	Input.action_press("run")
	for i in 30:
		await physics_frame
		if not hero.is_on_floor():
			break
	check(not hero.is_on_floor(),"leave edge")
	await steps(2)
	Input.action_press("jump")
	await steps(2)
	check(hero.velocity.y<0,"coyote")
	await place(Vector2(960,555))
	Input.action_press("jump")
	await steps(44)
	check(hero.is_on_floor() and absf(hero.position.y-445)<1,"one way platform")
	check(frames.animation == &"land","landing visual")
	await place(Vector2(1550,555))
	Input.action_press("move_right")
	await steps(20)
	check(hero.position.x<1590 and hero.velocity.x==0,"step collision")
	await place(Vector2(2350,790))
	await steps(25)
	check(hero.is_on_floor() and absf(hero.position.x-340)<1,"respawn")
	await place(Vector2(2600,555))
	await place(Vector2(3980,820))
	await steps(25)
	check(hero.is_on_floor() and hero.position.x==2600,"checkpoint")
	touch(3,hud.stick+Vector2(66,0),true)
	touch(7,hud.leap,true)
	await steps(4)
	check(hero.velocity.x>0 and hero.velocity.y<0 and Input.is_action_pressed("run"),"multitouch")
	touch(7,hud.leap,false)
	check(not Input.is_action_pressed("jump") and Input.is_action_pressed("run"),"independent release")
	await steps(20)
	check(camera.position.x>hero.position.x,"lookahead")
	hud.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(paused and not Input.is_action_pressed("run") and hud.stick_id==-1,"focus")
	hud.toggle_pause()
	hud.toggle_limit()
	check(Engine.max_fps==30 and Engine.physics_ticks_per_second==60,"fps")
	hud.toggle_limit()
	hud.toggle_meter()
	await steps(28)
	check(hud.meter.visible and hud.meter.text.contains("FPS"),"meter")
	for dims in [Vector2i(1280,720),Vector2i(1600,720),Vector2i(960,720)]:
		root.size = dims
		await steps(3)
		var bounds := root.get_visible_rect()
		check(bounds.has_point(hud.leap+Vector2(84,84)) and hud.stick.x>=117 and hud.leap.x-hud.stick.x>210,"layout "+str(dims))
		print("viewport ",bounds.size)
	await place(Vector2(5090,550))
	Input.action_press("move_right")
	await steps(60)
	check(hero.position.x<5110 and hero.velocity.x==0,"right wall")
	check(camera.get_screen_center_position().x+root.get_visible_rect().size.x/2<=5121,"camera bounds")
	print("CHECKS ",checks," FAILURES ",failures)
	quit(1 if failures else 0)

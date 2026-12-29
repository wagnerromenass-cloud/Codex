extends SceneTree

# Rodar com --max-fps, sem --fixed-fps. O relógio real faz parte do teste.
var failures := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		printerr("FAIL ", label)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	if "--baseline" in OS.get_cmdline_user_args():
		Engine.max_physics_steps_per_frame = 8
	var world = load("res://lab/course.tscn").instantiate()
	root.add_child(world)
	var hero = world.get_node("Player")
	var duel = world.get_node("Duel")
	var hud = world.get_node("HUD")
	hud.toggle_meter()
	duel.foe.dismiss()
	for i in 45:
		await physics_frame
	duel.foe.reset()
	duel.foe.position = Vector2(990,560)
	var stamp := Time.get_ticks_usec()
	var frames := Engine.get_process_frames()
	var origin: Vector2 = hero.position
	Input.action_press("move_right")
	var apex := 0.0
	var flight := 0
	for i in 120:
		if i == 30:
			print("walk=",hero.velocity.x," enemy_dx=",990-duel.foe.position.x)
			check(hero.velocity.x == 225 and absf(990-duel.foe.position.x-153)<0.1, "walk/soldier")
			duel.foe.dismiss()
			Input.action_press("run")
		if i == 50:
			Input.action_press("jump")
		if i == 51:
			Input.action_release("jump")
		await physics_frame
		apex = maxf(apex,origin.y-hero.position.y)
		if not hero.is_on_floor():
			flight += 1
	var wall := (Time.get_ticks_usec()-stamp)*0.000001
	var dx: float = hero.position.x-origin.x
	var gait: float = hero.get_node("Visual").gait
	print("cap=",Engine.max_fps," steps_max=",Engine.max_physics_steps_per_frame,
		" wall=",wall," fps=",(Engine.get_process_frames()-frames)/wall," sim=",2/wall,
		" dx=",dx," run=",hero.velocity.x," height=",apex," airborne=",flight," gait=",gait)
	check(absf(dx-719.56)<0.1 and hero.velocity.x == 415, "run")
	check(absf(apex-158.41)<0.1 and flight == 38, "jump with landing on ledge")
	check(absf(gait-0.09837)<0.001, "gait")
	var expected := maxf(2.0, 120.0/(Engine.max_physics_steps_per_frame*Engine.max_fps))
	check(absf(wall-expected)<0.045+1.0/Engine.max_fps, "wall clock")
	check(hud.meter.text.contains("simulação"), "diagnostics")
	hud.clear_touches()
	duel.freeze = duel.HITSTOP_KILL
	duel.slow(duel.BOSS_SLOWMO_TIME,true,duel.BOSS_SLOWMO_SCALE)
	stamp = Time.get_ticks_usec()
	while Engine.time_scale == 1.0:
		await process_frame
	print("freeze+start=",(Time.get_ticks_usec()-stamp)*0.000001)
	stamp = Time.get_ticks_usec()
	while Engine.time_scale < 1:
		await process_frame
	print("boss=",(Time.get_ticks_usec()-stamp)*0.000001," restored=",Engine.time_scale," HUD=",hud.meter.text)
	check(Engine.time_scale == 1.0 and not duel.zooming(), "boss end")
	for action in ["pause","reset","exit"]:
		duel.slow(duel.SLOWMO_TIME,true)
		await process_frame
		await process_frame
		check(is_equal_approx(Engine.time_scale,duel.SLOWMO_SCALE), "slow before "+action)
		match action:
			"pause":
				hud.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
				check(paused, "paused")
				hud.toggle_pause()
			"reset":
				duel.reset()
			"exit":
				world.free()
		check(Engine.time_scale == 1.0, "restore on "+action)
	print("PACE FAILURES ",failures)
	quit(int(failures>0))

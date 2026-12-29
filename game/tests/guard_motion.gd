extends SceneTree

var errors := 0
var checks := 0
var hero: CharacterBody2D
var duel
var rig
var previous := {}
var peak := 0.0
var contacts := 0
var landings := [0,0]

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		errors += 1
		if errors <= 10:
			printerr("FAIL ",label)

func steps(count: int) -> void:
	for i in count:
		await physics_frame

# Medir a sola pelo transform da bota desenhada, sem consultar a fase.
func contacts_on_floor() -> void:
	var current := {}
	for i in 2:
		var sole: Vector2 = rig.boots[i].to_global(rig.SOLE[i]-rig.ANKLE[i])
		check(sole.y <= 560.001, "penetration")
		if absf(sole.y-560.0)>0.001:
			continue
		var side: int = (1 if i else -1)*duel.direction
		current[side] = sole
		if previous.has(side):
			contacts += 1
			peak = maxf(peak,sole.distance_to(previous[side]))
		else:
			landings[i] += 1
	check(not current.is_empty(),"both feet off floor")
	previous = current

func run() -> void:
	var world = load("res://lab/course.tscn").instantiate()
	root.add_child(world)
	hero = world.get_node("Player")
	duel = world.get_node("Duel")
	rig = duel.guard_walk
	duel.foe.dismiss()
	await steps(20)
	for trial in 3:
		hero.respawn(Vector2(340,560))
		await steps(8)
		Input.action_press("guard")
		await steps(16)
		previous.clear()
		check(rig.visible and rig.upper.visible and not duel.pose.visible,"guard")
		var start := hero.position
		for i in 20:
			await physics_frame
			contacts_on_floor()
			check(previous.size()==2 and hero.position == start,"idle")
		for direction in [1,-1]:
			var key := "move_right" if direction==1 else "move_left"
			Input.action_press(key)
			for i in 95:
				await physics_frame
				contacts_on_floor()
				if i>5:
					check(hero.velocity.x==72.0*direction and duel.direction==direction,"speed")
			Input.action_release(key)
		for i in 18:
			await physics_frame
			contacts_on_floor()
		check(previous.size()==2 and rig.lift==0 and hero.velocity.x==0,"stop")
		Input.action_release("guard")
		Input.action_press("move_right")
		await steps(12)
		check(not rig.visible and hero.get_node("Visual/Frames").visible and hero.state==&"walk","walk")
		check(hero.velocity.x==225 and Engine.time_scale==1.0,"normal speed")
		Input.action_release("move_right")
		await steps(10)
	check(peak<0.002 and contacts>550 and landings.min()>10,"support drift")
	hero.respawn(Vector2(30,560))
	Input.action_press("guard")
	Input.action_press("move_left")
	await steps(50)
	var stopped: float = rig.travel
	await steps(20)
	check(rig.travel == stopped and rig.lift==0 and hero.is_on_wall(),"wall")
	Input.action_release("move_left")
	Input.action_release("guard")
	await steps(3)
	hero.respawn(Vector2(340,370))
	Input.action_press("guard")
	await steps(4)
	check(not rig.visible and duel.pose.visible,"air")
	await steps(40)
	check(rig.visible and hero.is_on_floor(),"land")
	world.get_node("HUD").toggle_pause()
	check(paused and rig.visible,"pause")
	world.get_node("HUD").toggle_pause()
	await steps(4)
	check(not rig.visible and Engine.time_scale==1.0,"resume")
	print("GUARD ",checks," FAILURES ",errors," contacts=",contacts," peak_px=",peak," landings=",landings)
	quit(int(errors>0))

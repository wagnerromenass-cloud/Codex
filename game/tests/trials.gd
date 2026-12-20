extends SceneTree
var count := 0
var failures := 0
var world
var c
var hero
var duel

func _initialize() -> void:
	call_deferred("run")

func wait_frames(n: int) -> void:
	for i in n:
		await physics_frame

func check(ok: bool, label: String) -> void:
	count += 1
	if not ok:
		failures += 1
		printerr("FAIL ",label," at ",hero.position)

func load_section(index: int) -> void:
	c.enter(index)
	c.peril.schedule = []
	c.foe.hide()
	await wait_frames(4)

func find_stone(kind: String):
	for stone in c.trials.stones:
		if stone.kind==kind:
			return stone
	return null

func mechanics() -> void:
	for kind in ["H","V"]:
		await load_section(7)
		var lift = find_stone(kind)
		hero.respawn(lift.position-Vector2(0,6))
		await wait_frames(12)
		var start: Vector2 = lift.position
		var offset: Vector2 = hero.position-start
		var moved := false
		var carried := true
		for i in 116:
			await wait_frames(1)
			moved = moved or start.distance_to(lift.position)>30
			carried = carried and hero.is_on_floor() and hero.position.distance_to(lift.position+offset)<5
		check(moved and carried,"ride "+kind+" "+str(lift.position))
	await load_section(0)
	var stone = find_stone("C")
	hero.respawn(stone.position-Vector2(0,3))
	await wait_frames(15)
	check(stone.timer>0 and hero.is_on_floor(),"activated crumble")
	await wait_frames(45)
	check(stone.shape.disabled and hero.position.y>stone.home.y,"crumble drop")
	await wait_frames(100)
	check(not stone.shape.disabled,"crumble restores")
	await load_section(0)
	stone = find_stone("T")
	c.trials.clock = 1.76-stone.home.x*0.007+34
	hero.respawn(stone.position-Vector2(0,3))
	await wait_frames(12)
	check(stone.petal==1 and duel.stats.hp==100,"bud warning")
	await wait_frames(52)
	check(stone.petal==2 and duel.stats.hp==78,"single bite")
	await wait_frames(24)
	check(duel.stats.hp==78,"no repeat bite")
	for side in [-1,1]:
		await load_section(0)
		var edge: float = c.route.floors[0].end.x if side==-1 else c.route.floors[1].position.x
		hero.respawn(Vector2(edge-side*50,755))
		await wait_frames(48)
		check(duel.stats.hp==80 and is_equal_approx(hero.position.x,edge+50*side),"bank %d"%side)
	await load_section(0)
	check(not c.trials.beast.visible,"hidden until approach")
	hero.respawn(c.route.chest)
	await wait_frames(50)
	check(c.trials.beast.launched and duel.stats.hp==100,"ambush warning")
	await wait_frames(72)
	check(duel.stats.hp==78,"gargoyle attacks once")
	await wait_frames(51)
	check(c.trials.beast.visible and not c.trials.beast.struck and c.trials.beast.elapsed<0.5,"second dive")
	await load_section(0)
	hero.respawn(c.route.chest)
	await wait_frames(85)
	Input.action_press("attack")
	await wait_frames(2)
	Input.action_release("attack")
	await wait_frames(24)
	check(c.journal.has("gargoyle") and duel.stats.hp==100,"sword intercepts")
	await load_section(0)
	for point in c.route.crests:
		hero.respawn(point+Vector2(0,53))
		await wait_frames(6)
	check(duel.ward and c.trials.count==3,"three wings")
	duel.receive(1,30)
	check(not duel.ward and duel.stats.hp==100,"absorbs one hit")
	duel.receive(1,30)
	check(duel.stats.hp==70,"second hit")
	c.revive()
	check(duel.ward and c.trials.count==3,"reapply on revive")

func jump_to(x: float) -> void:
	var sign_x := signf(x-hero.position.x)
	var key := "move_right" if sign_x>0 else "move_left"
	Input.action_press("run")
	if absf(x-hero.position.x)>24:
		Input.action_press(key)
	Input.action_press("jump")
	await wait_frames(2)
	Input.action_release("jump")
	for j in 83:
		if (x-hero.position.x)*sign_x<45:
			Input.action_release(key)
		if hero.is_on_floor():
			break
		await wait_frames(1)
	Input.action_release(key)
	Input.action_release("run")
	await wait_frames(12)
	# Ao sair pela borda de um desvio, esperar a queda até a pedra inferior.
	for j in 40:
		if hero.is_on_floor():
			break
		await wait_frames(1)

func cross(index: int, lane: int, direction: int) -> void:
	var left: float = c.route.floors[lane].end.x-36
	var right: float = c.route.floors[lane+1].position.x+36
	var points: Array = c.route.spans[lane].duplicate()
	if direction<0:
		points.reverse()
	hero.respawn(Vector2(left if direction>0 else right,c.route.floors[lane if direction>0 else lane+1].position.y-4))
	await wait_frames(6)
	var passed := true
	for point in points:
		duel.stats.stamina = 100
		await jump_to(point.x)
		if not hero.is_on_floor() or absf(hero.position.x-point.x)>112:
			printerr("target ",point)
			passed = false
			break
	if passed:
		var bank := right if direction>0 else left
		await jump_to(bank)
		passed = hero.is_on_floor() and absf(hero.position.x-bank)<50
	check(passed,"cross %d/%d dir %d"%[index,lane,direction])

func bonus() -> void:
	await load_section(0)
	var t = c.trials
	t.in_span = 1
	t.race(0.01,t.embers[0])
	check(t.collected==1 and t.seconds>0,"timer start")
	t.race(t.limit+0.1,t.embers[1])
	check(t.collected==0 and not c.journal.has("embers"),"timer retry")
	duel.flasks = 1
	for point in t.embers:
		t.race(0.3,point)
	check(c.journal.has("embers") and duel.flasks==2,"timer reward")
	var old: int = c.journal.shards
	t.race(0.1,t.embers[0])
	check(c.journal.shards==old and duel.flasks==2,"no repeat timer reward")
	await load_section(0)
	check(not c.trials.beast.visible and duel.ward,"revisit")
	hero.respawn(Vector2(1400,760))
	await wait_frames(49)
	check(duel.stats.hp==100 and not duel.ward,"ward protects fall")

func climb(index: int, side: int) -> void:
	var steps: Array = c.route.detours[side]
	# Partir do primeiro patamar e testar a volta ou o salto até a asa.
	hero.respawn(steps[0]-Vector2(0,3))
	await wait_frames(7)
	for point in steps.slice(1):
		await jump_to(point.x)
		check(hero.is_on_floor() and absf(hero.position.y-point.y)<5,"detour %d/%d "%[index,side]+str(point))
	check(c.journal.has("wing%d"%side),"wing %d/%d"%[index,side])

func run() -> void:
	world = load("res://lab/chapter.tscn").instantiate()
	world.save_path = ""
	world.visible = false
	root.add_child(world)
	c = world.chapter
	hero = c.hero
	duel = c.duel
	await mechanics()
	await bonus()
	for index in 10:
		await load_section(index)
		for side in 2:
			await climb(index,side)
		for direction in [1,-1]:
			await load_section(index)
			# Isolar a geometria. O ciclo e o dano do espinheiro são testados acima.
			for stone in c.trials.stones:
				if stone.kind=="T":
					stone.kind = "P"
			for lane in 2:
				await cross(index,lane,direction)
	print("TRIALS ",count," FAILURES ",failures)
	quit(int(failures>0))

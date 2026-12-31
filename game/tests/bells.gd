extends SceneTree

var count := 0
var failures := 0
var wins := 0
var contacts := 0
var worst := 0.0
var drift := 0.0
var world
var hud
var path := "user://sinos-qa-%d.json" % Time.get_ticks_usec()
var memory_limit := 0
var max_nodes := 0
var limit := 0
var rounds := 0
var started := 0
var initial_nodes := 0
var last_time := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, label: String) -> void:
	count += 1
	if not condition:
		if failures<15:
			printerr("FAIL ",label," round=",rounds)
		failures += 1

func steps(n: int) -> void:
	for i in n:
		await physics_frame

func touch(pad, id: int, point: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = id
	event.position = point
	event.pressed = pressed
	pad._input(event)

func enter(index: int):
	hud.toggle_pause()
	hud.menu.get_child(8).pressed.emit()
	check(paused and hud.selector.visible,"menu treino")
	var i: int = hud.Practice.ENCOUNTERS.find(index)
	hud.selector.get_child(3+i).pressed.emit()
	var arena = root.get_node_or_null("TreinoDosSinos")
	check(not paused and arena!=null and not world.visible,"entrada")
	return arena

func trial(index: int, danger: bool, right: bool) -> void:
	var at: Vector2 = world.chapter.hero.position
	var stage: int = world.chapter.journal.section
	var age: float = world.chapter.elapsed
	var stamp := FileAccess.get_file_as_string(path)
	var room = enter(index)
	if room==null:
		return
	var pad = room.get_node("HUD")
	var c = room.chapter
	var boss = c.giant
	var player = c.hero
	var art = boss.art
	var dir := -1.0 if right else 1.0
	if right:
		c.place(c.exit_x-36)
	await steps(6)
	check(boss.active and boss.required() and boss.left==boss.CHAINS[index],"quantidade de elos")
	check(c.journal.path=="" and room.save_path=="","isolamento")
	check(root.get_camera_2d()==room.get_node("Camera"),"camera do treino")
	check(world.chapter.hero.position==at and world.chapter.elapsed==age,"campanha congelada")
	check(art.visible and art.pose.mouth==0,"escuta")
	pad.toggle_pause()
	var before: float = boss.age
	await steps(4)
	check(paused and boss.age==before,"pausa real")
	pad.toggle_pause()
	if danger:
		await steps(95)
		check(c.duel.stats.hp==58 and boss.exposed(),"um impacto")
		await steps(29)
		check(c.peril.tremor==0 and c.duel.stats.hp==58,"tremor termina")
		pad.toggle_pause()
		pad.restart()
		await steps(5)
		check(c.duel.stats.hp==100 and boss.left==boss.CHAINS[index],"reinício")
		if right:
			c.place(c.exit_x-36)
	if rounds%2==1:
		pad.toggle_fx()
	var expected: int = boss.CHAINS[index]
	var support := Vector2.ZERO
	var anchor := Vector2.ZERO
	var attacks := 0
	var movement := 0
	var last := 0.0
	var far := Vector2.ZERO
	for i in 950:
		if c.journal.has("bells"):
			break
		if boss.age<last:
			anchor = Vector2.ZERO
			support = Vector2.ZERO
			movement = 0
			dir = -dir
		last = boss.age
		if boss.age>0.49 and anchor==Vector2.ZERO:
			anchor = boss.target
			far = art.pose.far_palm
		if anchor!=Vector2.ZERO:
			check(boss.target==anchor,"mira travada")
		if boss.age>0.58 and movement==0:
			movement = 1
			touch(pad,1,pad.stick-Vector2(dir*43,0),true)
		if movement==1 and absf(player.position.x-boss.target.x)>155:
			touch(pad,1,pad.stick,false)
			movement = 2
		if boss.exposed():
			var p = art.pose
			if support==Vector2.ZERO:
				contacts+=1
				support = p.palm
				far = p.far_palm
			drift = maxf(drift,p.palm.distance_to(support))
			check(p.palm==support and p.far_palm==far and absf(p.palm.y-boss.target.y)<0.01,"apoio")
			check(p.link==boss.target-Vector2(0,72),"centro do elo")
			worst = maxf(worst,absf(p.shoulder.distance_to(p.elbow)-p.UPPER))
			worst = maxf(worst,absf(p.wrist.distance_to(p.elbow)-p.FORE))
			if movement==2 and boss.age>1.66:
				touch(pad,1,pad.stick+Vector2(dir*43,0),true)
				movement = 3
			if movement==3 and absf(player.position.x-boss.target.x)<103:
				touch(pad,1,pad.stick,false)
				movement = 4
			if movement==4 and c.duel.action=="free" and boss.age>2.15:
				touch(pad,2,pad.actions.attack,true)
				await steps(2)
				touch(pad,2,pad.actions.attack,false)
				attacks+=1
		await physics_frame
	check(c.journal.has("bells") and not boss.active and attacks>=expected,"vitória %d %d %s"%[attacks,expected,str(player.position)])
	check(room.practice.completed and room.practice.best.has(index),"tempo de conclusão")
	check(room.practice.loss==0,"dano acumulado")
	var finish: float = room.practice.duration
	check(c.journal.shards==20 and not boss.exposed(),"recompensa única")
	check(c.duel.stats.hp==100,"esquiva a pé")
	check(art.visible and art.departure>0,"retirada visual")
	if c.journal.has("bells"):
		wins += 1
	await steps(55)
	check(not art.visible and not boss.active,"encerra retirada")
	check(room.practice.duration==finish,"relógio parado na vitória")
	check(c.hero.modulate==Color.WHITE,"iluminação restaurada")
	check(world.chapter.elapsed==age and world.chapter.journal.section==stage,"mundo preservado")
	pad.toggle_pause()
	pad.menu.get_child(8).pressed.emit()
	check(world.visible and not paused and world.chapter.hero.position==at,"retorno")
	check(root.get_camera_2d()==world.get_node("Camera"),"camera da campanha")
	check(FileAccess.get_file_as_string(path)==stamp,"diário intacto")
	await steps(5)
	check(not root.has_node("TreinoDosSinos"),"limpeza")
	check(hud.session_best.has(index) and hud.session_best[index]<=finish,"melhor tempo da sessão")
	check(Engine.time_scale==1.0,"escala")
	check(get_node_count()<=initial_nodes+5,"nós órfãos")

func run():
	var args = OS.get_cmdline_user_args()
	if args.size()>0:
		limit = int(args[0])
	world = load("res://lab/chapter.tscn").instantiate()
	world.save_path = path
	root.add_child(world)
	hud = world.get_node("HUD")
	hud.touch_mode = true
	world.chapter.journal.mark("teste",11)
	await steps(12)
	started = Time.get_ticks_msec()
	last_time = started
	initial_nodes = get_node_count()
	var initial_frames := Engine.get_process_frames()
	var initial_ticks := Engine.get_physics_frames()
	while true:
		for idx in [0,2,6]:
			await trial(idx,rounds%3==0,rounds%2==1)
			rounds+=1
			if failures>0:
				break
		var now := Time.get_ticks_msec()
		var elapsed := (now-started)/1000.0
		if now-last_time>=60000 or limit>0 and rounds==3:
			var memory := int(Performance.get_monitor(Performance.MEMORY_STATIC))
			memory_limit = maxi(memory_limit,memory)
			max_nodes = maxi(max_nodes,get_node_count())
			print("SOAK seconds=%.2f rounds=%d wins=%d nodes=%d bytes=%d processed=%d fps_limit=%d errors=%d sim=%.4f" % [elapsed,rounds,wins,get_node_count(),memory,Engine.get_process_frames()-initial_frames,Engine.max_fps,failures,(Engine.get_physics_frames()-initial_ticks)/60.0/elapsed])
			last_time = now
		if failures>0 or (limit==0 and rounds>=6) or (limit>0 and elapsed>=limit):
			break
		if limit>0:
			Engine.max_fps = 30 if int(elapsed/180)%2==0 else 60
	if limit>0:
		print("SOAK_END nodes_peak=%d bytes_peak=%d rounds=%d"%[max_nodes,memory_limit,rounds])
	check(worst<0.02,"comprimento do braço")
	check(drift<0.01,"desvio")
	world.queue_free()
	world = null
	hud = null
	for i in 48:
		await process_frame
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix):
			DirAccess.remove_absolute(path+suffix)
	print("BELLS %d FAILURES %d wins=%d contacts=%d drift=%.5f arm_error=%.5f elapsed_ms=%d" % [count,failures,wins,contacts,drift,worst,Time.get_ticks_msec()-started])
	quit(int(failures>0))

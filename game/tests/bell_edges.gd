extends SceneTree

# Testes de foco, retorno, geometria e entradas fora do caminho ideal.
var tests := 0
var failures := 0
var w
var hud
var worst := 0.0
var back_error := 0.0
var peak_step := 0.0

func check(ok: bool, title: String) -> void:
	tests += 1
	if not ok:
		if failures<14:
			printerr("FAIL ",title)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func frames(n: int) -> void:
	for i in n:
		await physics_frame

func menu_open(section: int):
	hud.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await process_frame
	check(paused and hud.menu.visible,"Voltar abre pausa")
	hud.show_selector()
	await process_frame
	check(hud.selector.visible and not hud.menu.visible,"seleção")
	hud.start_practice(section)
	await frames(6)
	return root.get_node("TreinoDosSinos")

func diary_checks() -> void:
	var data = w.chapter.journal
	hud.toggle_pause()
	hud.menu.get_child(9).pressed.emit()
	var book = hud.diary
	check(book.visible and paused and book.page==0,"diário aberto")
	book.turn(1)
	check(book.page==0 and book.next.disabled and book.previous.disabled,"sem páginas futuras")
	check(not book.clue().contains("Mara"),"pista bloqueada")
	hud.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(paused and not book.visible and hud.menu.visible,"diário volta à pausa")
	for index in 10:
		data.section = index
		data.mark("seal")
		if index in [0,2,6]:
			data.mark("bells")
	data.mark("wing0")
	data.mark("chest")
	var snapshot: Dictionary = data.found.duplicate()
	hud.open_diary()
	check(book.status().contains("1/3") and book.status().contains("aberto"),"estado por trecho")
	for index in range(9,-1,-1):
		check(book.page==index and book.clue()==w.chapter.route.VOICES[index],"pista correta")
		check(book.status().contains("libertado")==(index in [0,2,6]),"sinos por trecho")
		book.turn(-1)
	book.dismiss()
	hud.toggle_pause()
	check(data.section==9 and data.found==snapshot and not paused,"diário sem mutações")
	data.found.clear()
	data.section = 0

func exercise() -> void:
	var main = w.chapter
	main.enter(2)
	main.journal.mark("seal")
	main.duel.stats.hp = 57
	main.duel.flasks = 1
	main.place(main.route.map_x(500))
	await frames(4)
	hud.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(paused,"foco")
	hud.show_selector()
	hud.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(paused and hud.menu.visible and not hud.selector.visible,"Voltar fecha seletor")
	hud.toggle_pause()
	hud.toggle_meter()
	var saved: Dictionary = main.journal.found.duplicate()
	var training = await menu_open(6)
	var s = training.get_node("HUD")
	var c = training.chapter
	var b = c.giant
	check(s.meter.visible and c.journal.path.is_empty(),"diagnóstico")
	check(c.route.ledges.is_empty() and not c.trials.visible,"pista")
	var x: float = main.hero.position.x
	s.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	var froze: float = b.age
	await frames(12)
	check(froze==b.age and paused,"suspensão")
	s.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await frames(114)
	check(c.duel.stats.hp==58 and training.practice.loss==42,"dano")
	check(not main.giant.active and main.hero.position.x==x,"campanha pausada")
	s.toggle_pause()
	s.toggle_fx()
	s.toggle_music()
	s.toggle_vibration()
	s.restart()
	await frames(6)
	check(b.active and training.practice.loss==0,"reinício sem dano")
	# Ao errar todas as esquivas, retomar no mesmo treino com os elos intactos.
	var died := false
	for i in 920:
		if c.duel.action=="dead":
			died = true
		if died and c.duel.stats.hp==100 and b.active:
			break
		await physics_frame
	check(died and b.left==4 and c.duel.stats.hp==100 and c.journal.section==6,"derrota e repetição")
	s.toggle_pause()
	s.leave_practice()
	check(not paused and main.duel.stats.hp==57 and main.duel.flasks==1,"vida e curas")
	check(main.journal.found==saved and main.journal.section==2,"marcas")
	check(hud.meter.visible and not main.duel.fx and main.duel.vibrate and not main.duel.audio.music,"preferências")
	await frames(6)
	check(root.get_camera_2d()==w.get_node("Camera"),"câmera restaurada")
	hud.toggle_meter()
	hud.toggle_fx()
	hud.toggle_music()
	hud.toggle_vibration()

func layout_checks() -> void:
	var main = w.chapter
	var b = main.giant
	for index in [0,2,6]:
		for offset in [818,538,200,0,-113]:
			main.journal.section = index
			for tag in ["seal","enemy0","enemy1","enemy2"]:
				main.journal.mark(tag)
			main.enter(index,true)
			main.place(main.exit_x-offset)
			await frames(116)
			var p = b.art.pose
			check(b.exposed(),"janela de ataque")
			var pt: Vector2 = w.get_canvas_transform()*p.link
			var area := root.get_visible_rect()
			check(area.grow(-55).has_point(pt),"elo visível "+str(pt))
			for key in ["attack","heal","guard","dodge"]:
				check(pt.distance_to(hud.actions[key])>104,"sobreposição "+key+" "+str(pt))
			check(pt.distance_to(hud.leap)>119,"salto")
			check(main.peril.tremor==0,"tremor")
			var support: Vector2 = p.palm
			await frames(20)
			check(support==p.palm and is_equal_approx(support.y,b.target.y),"apoio no piso")
			main.place(main.exit_x-1370)
			await frames(2)
			check(not b.active and not b.art.visible,"retirada por distância")
			check(main.hero.modulate==Color.WHITE,"cor original")
			check(not main.journal.has("bells"),"sem recompensa por fuga")

func reach_checks() -> void:
	var c = w.chapter
	var g = c.giant
	g.clear()
	g.active = true
	g.target.y = c.world.surface(c.exit_x)
	var p = g.art.pose
	var old := Vector2.ZERO
	for offset in [0,1160,-105,790,640,0,350]:
		for frame in 276:
			g.age = frame/60.0
			g.target.x = c.exit_x-offset
			p.solve(g,1.0/60,frame/60.0,0)
			worst = maxf(worst,absf(p.wrist.distance_to(p.elbow)-p.FORE))
			back_error = maxf(back_error,absf((p.far_palm-Vector2(0,78)).distance_to(p.far_elbow)-139))
			if old!=Vector2.ZERO:
				peak_step = maxf(peak_step,p.wrist.distance_to(old))
			old = p.wrist
	check(worst<0.1,"alcance frontal %.2f"%worst)
	check(back_error<0.1,"alcance distante %.2f"%back_error)
	check(peak_step<50,"pulo do punho %.2f"%peak_step)
	g.clear()

func run():
	w = load("res://lab/chapter.tscn").instantiate()
	w.save_path = ""
	root.add_child(w)
	hud = w.get_node("HUD")
	hud.touch_mode = true
	await frames(3)
	diary_checks()
	await exercise()
	await layout_checks()
	reach_checks()
	w.queue_free()
	w = null
	hud = null
	for i in 48:
		await process_frame
	print("EDGES %d FAILURES %d reach=%.4f far=%.4f step=%.2f" % [tests,failures,worst,back_error,peak_step])
	quit(int(failures>0))

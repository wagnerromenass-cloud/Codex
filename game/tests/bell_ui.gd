extends SceneTree

# Exercita a passagem por _input e pela GUI, em coordenadas do viewport.
var failures := 0
var checks := 0
var campaign
var hud

func _initialize():
	call_deferred("run")

func test(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		if failures<10:
			printerr("FAIL ",label)
		failures += 1

func frames(total: int) -> void:
	for i in total:
		await process_frame

func click_button(button: Button) -> void:
	var rect := button.get_global_rect()
	test(button.is_visible_in_tree() and root.get_visible_rect().encloses(rect),"botão dentro da tela "+button.text)
	for state in [true,false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = rect.get_center()
		event.global_position = event.position
		event.pressed = state
		root.push_input(event,true)
		await frames(2)

func pause_touch(ui) -> void:
	for state in [true,false]:
		var event := InputEventScreenTouch.new()
		event.index = 0
		event.pressed = state
		event.position = ui.pause_button.get_global_rect().get_center()
		root.push_input(event,true)
		await frames(2)
	test(paused and ui.menu.visible,"pausa pelo toque")

func visit(idx: int) -> void:
	await pause_touch(hud)
	await click_button(hud.menu.get_child(9))
	test(hud.diary.visible and hud.diary.page==0,"diário")
	await click_button(hud.diary.close)
	await click_button(hud.menu.get_child(8))
	test(hud.selector.visible,"seletor")
	await click_button(hud.selector.get_child(3+idx))
	var arena = root.get_node_or_null("TreinoDosSinos")
	test(arena!=null,"botão de início")
	if not arena:
		return
	var ui = arena.get_node("HUD")
	var c = arena.chapter
	if idx==4:
		test(c.climb!=null and not c.giant.active,"treino de escalada")
	else:
		test(c.giant.active and c.journal.section==[0,2,6,0][idx],"arena correta")
	test(c.king_stage()==(idx==3),"separação dos chefes")
	test(not Input.is_action_pressed("attack"),"entrada sem golpe residual")
	await pause_touch(ui)
	await click_button(ui.menu.get_child(1))
	await click_button(ui.menu.get_child(2))
	await click_button(ui.menu.get_child(3))
	test(not paused and c.giant.age<0.4,"reiniciar pelo menu")
	await frames(6)
	await pause_touch(ui)
	await click_button(ui.menu.get_child(8))
	test(not paused and not root.has_node("TreinoDosSinos"),"voltar à campanha")
	test(root.get_camera_2d()==campaign.get_node("Camera"),"câmera")
	test(hud.menu.get_child(1).text.contains(str(Engine.max_fps)),"limite de FPS")

func run():
	campaign = load("res://lab/chapter.tscn").instantiate()
	campaign.save_path = ""
	root.add_child(campaign)
	hud = campaign.get_node("HUD")
	hud.touch_mode = true
	await frames(6)
	for i in 5:
		await visit(i)
		if failures>0:
			break
	paused = false
	campaign.queue_free()
	await frames(48)
	print("UI %d FAILURES %d" % [checks,failures])
	quit(int(failures>0))

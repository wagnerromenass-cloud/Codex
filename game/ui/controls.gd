extends CanvasLayer

var stick := Vector2.ZERO
var leap := Vector2.ZERO
var knob := 0.0
var stick_id := -1
var jump_id := -1
var meter := Label.new()
var menu := VBoxContainer.new()
var pause_button := Button.new()
var pad := Node2D.new()
var elapsed := 0.0
var touch_mode := DisplayServer.is_touchscreen_available() or OS.has_feature("android")

func _ready() -> void:
	add_child(pad)
	pad.draw.connect(draw_pad)
	add_child(pause_button)
	pause_button.text = "Ⅱ"
	pause_button.add_theme_font_size_override("font_size",28)
	pause_button.size = Vector2(76,70)
	pause_button.pressed.connect(toggle_pause)
	add_child(meter)
	meter.hide()
	add_child(menu)
	menu.add_theme_constant_override("separation",10)
	for caption in ["Continuar","Limite • 60 FPS","Diagnóstico","Reiniciar percurso"]:
		var button := Button.new()
		button.text = caption
		button.custom_minimum_size = Vector2(320,65)
		button.add_theme_font_size_override("font_size",22)
		menu.add_child(button)
	menu.get_child(0).pressed.connect(toggle_pause)
	menu.get_child(1).pressed.connect(toggle_limit)
	menu.get_child(2).pressed.connect(toggle_meter)
	menu.get_child(3).pressed.connect(restart)
	menu.hide()
	for button in menu.get_children()+[pause_button]:
		button.focus_mode = Control.FOCUS_NONE
	get_viewport().size_changed.connect(layout)
	layout()

func layout() -> void:
	clear_touches()
	var rect := get_viewport().get_visible_rect()
	if OS.has_feature("android"):
		var safe := DisplayServer.get_display_safe_area()
		if safe.has_area():
			rect = rect.intersection(get_viewport().get_screen_transform().affine_inverse() * Rect2(safe))
	stick = Vector2(rect.position.x+148,rect.end.y-135)
	leap = rect.end - Vector2(132,135)
	pause_button.position = Vector2(rect.end.x-106,rect.position.y+26)
	menu.position = rect.get_center()-Vector2(160,145)
	meter.position = rect.position+Vector2(36,96)
	pad.queue_redraw()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause()
	elif event.is_action_pressed("diagnostics"):
		toggle_meter()
	elif not get_tree().paused and event is InputEventScreenTouch:
		if not event.pressed or event.canceled:
			if event.index == stick_id:
				stick_id = -1
				move_stick(0)
			if event.index == jump_id:
				jump_id = -1
				Input.action_release("jump")
		elif pause_button.get_global_rect().has_point(event.position):
			get_viewport().set_input_as_handled()
			toggle_pause()
		elif stick_id < 0 and event.position.distance_to(stick) <= 117:
			stick_id = event.index
			move_stick(event.position.x-stick.x)
		elif jump_id < 0 and event.position.distance_to(leap) <= 84:
			jump_id = event.index
			Input.action_press("jump")
		pad.queue_redraw()
	elif event is InputEventScreenDrag and event.index == stick_id:
		move_stick(event.position.x-stick.x)

func move_stick(dx: float) -> void:
	knob = clampf(dx,-68,68)
	for action in ["move_left","move_right","run"]:
		Input.action_release(action)
	if absf(knob) > 13:
		Input.action_press("move_left" if knob < 0 else "move_right")
		if absf(knob) >= 55:
			Input.action_press("run")
	pad.queue_redraw()

func clear_touches() -> void:
	stick_id = -1
	jump_id = -1
	move_stick(0)
	Input.action_release("jump")

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_WINDOW_FOCUS_OUT] and is_node_ready():
		if not get_tree().paused:
			toggle_pause()

func toggle_pause() -> void:
	clear_touches()
	$"../Player".clear_input()
	get_tree().paused = not get_tree().paused
	menu.visible = get_tree().paused
	pause_button.visible = not menu.visible
	pad.queue_redraw()

func restart() -> void:
	get_parent().checkpoint = Vector2(340,550)
	$"../Player".respawn(get_parent().checkpoint)
	$"../Camera".snap()
	toggle_pause()

func toggle_limit() -> void:
	Engine.max_fps = 30 if Engine.max_fps == 60 else 60
	menu.get_child(1).text = "Limite • %d FPS" % Engine.max_fps

func toggle_meter() -> void:
	meter.visible = not meter.visible

func _process(dt: float) -> void:
	elapsed += dt
	if not meter.visible or elapsed < 0.35:
		return
	elapsed = 0
	var memory := Performance.get_monitor(Performance.MEMORY_STATIC)
	var mem := "%.1f MiB" % (memory/1048576) if memory > 0 else "n/d"
	meter.text = "%d FPS   •   quadro %.1f ms   •   memória estática %s\n%d nós   •   %s   •   %d chamadas de desenho" % [
		Engine.get_frames_per_second(),dt*1000,mem,get_tree().get_node_count(),
		RenderingServer.get_current_rendering_method(),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)]

func draw_pad() -> void:
	var gold := Color("f8d7a5")
	var font := ThemeDB.fallback_font
	var origin := Vector2(stick.x-112,pause_button.position.y+24)
	pad.draw_string(font,origin,"ECOS DOS COLOSSOS",0,-1,24,gold)
	pad.draw_string(font,origin+Vector2(0,25),"02    /    PERCURSO TÉCNICO    •    PLACEHOLDER",0,-1,14,Color.WHITE)
	if menu.visible:
		pad.draw_rect(get_viewport().get_visible_rect(),Color(0.02,0.04,0.08,0.82))
	elif touch_mode:
		for p in [stick,leap]:
			var radius := 99 if p == stick else 76
			pad.draw_circle(p,radius,Color(0.06,0.07,0.1,0.56))
			pad.draw_arc(p,radius,0,TAU,64,gold,2,true)
		pad.draw_circle(stick+Vector2(knob,0),34,Color(1,0.86,0.67,0.6))
		pad.draw_string(font,stick+Vector2(-112,-115),"Arraste até a borda para correr",0,-1,15,gold)
		for y in [-8,12]:
			pad.draw_polyline(PackedVector2Array([leap+Vector2(-27,y+10),leap+Vector2(0,y-15),leap+Vector2(27,y+10)]),gold,6,true)
	else:
		pad.draw_string(font,stick+Vector2(-112,90),"A  /  D    Mover       Shift    Correr       Espaço    Saltar       Esc    Pausa",0,-1,18,gold)

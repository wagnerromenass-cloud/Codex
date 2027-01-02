extends CanvasLayer

const ICON := preload("res://ui/insignia.gd")
const TITLE := preload("res://ui/DejaVuSerif.ttf")

const Practice := preload("res://lab/bell_practice.gd")
const Rest := preload("res://ui/bell_menu.gd")
var session_best := {}
var diary
var selector := VBoxContainer.new()
var actions := {}
var fingers := {}
@onready var duel = $"../Duel"
var stick := Vector2.ZERO
var leap := Vector2.ZERO
var knob := 0.0
var stick_id := -1
var jump_id := -1
var meter := Label.new()
var menu := VBoxContainer.new()
var pause_button := Button.new()
var pad := Node2D.new()
var hint_left := 5.0
var sample_start := 0
var previous_frame := 0
var frames_seen := 0
var peak_usec := 0
var simulated := 0.0
var touch_mode := DisplayServer.is_touchscreen_available() or OS.has_feature("android")

func _ready() -> void:
	add_child(pad)
	pad.draw.connect(draw_pad)
	add_child(pause_button)
	pause_button.text = "Ⅱ"
	pause_button.flat = true
	pause_button.add_theme_color_override("font_color",ICON.GOLD)
	pause_button.add_theme_font_size_override("font_size",28)
	pause_button.size = Vector2(76,70)
	pause_button.pressed.connect(toggle_pause)
	add_child(meter)
	meter.hide()
	add_child(menu)
	add_child(selector)
	selector.hide()
	menu.add_theme_constant_override("separation",7)
	for caption in ["Continuar","Limite • 60 FPS","Diagnóstico","Retomar do marco","Efeitos • ligados","Vibração • desligada","Repetir capítulo","Música • ligada"]:
		var button := Button.new()
		button.text = caption
		button.custom_minimum_size = Vector2(342,57)
		button.add_theme_font_size_override("font_size",22)
		menu.add_child(button)
	menu.get_child(0).pressed.connect(toggle_pause)
	menu.get_child(1).pressed.connect(toggle_limit)
	menu.get_child(2).pressed.connect(toggle_meter)
	menu.get_child(2).text = "Diagnóstico • oculto"
	menu.get_child(3).pressed.connect(restart)
	menu.get_child(4).pressed.connect(toggle_fx)
	menu.get_child(5).pressed.connect(toggle_vibration)
	menu.get_child(6).pressed.connect(replay)
	menu.get_child(7).pressed.connect(toggle_music)
	menu.get_child(6).visible = false
	if get_parent().campaign:
		setup_practice()
	Rest.style(menu,false)
	Rest.style(selector,true)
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
	menu.position = rect.get_center()-Vector2(198,menu.get_combined_minimum_size().y*0.5-17)
	selector.position = rect.get_center()-Vector2(224,264)
	if diary:
		diary.position = rect.get_center()-diary.size*0.5
	meter.position = rect.position+Vector2(36,192)
	actions = {"attack":leap+Vector2(-165,0),"guard":leap+Vector2(-120,-145),"dodge":leap+Vector2(-300,-42),"heal":stick+Vector2(168,-92),"interact":leap+Vector2(20,-155)}
	pad.queue_redraw()

func setup_practice() -> void:
	var drill := Button.new()
	drill.custom_minimum_size = Vector2(342,57)
	drill.add_theme_font_size_override("font_size",22)
	drill.add_theme_color_override("font_color",ICON.GOLD)
	menu.add_child(drill)
	if get_parent().practice:
		drill.text = "Voltar à campanha"
		menu.get_child(3).text = "Repetir treino"
		drill.pressed.connect(leave_practice)
		return
	diary = preload("res://ui/travel_diary.gd").new()
	add_child(diary)
	var book := Button.new()
	menu.add_child(book)
	book.text = "Diário da travessia"
	book.add_theme_font_size_override("font_size",21)
	book.pressed.connect(open_diary)
	drill.text = "Treino de chefes"
	drill.pressed.connect(show_selector)
	selector.add_theme_constant_override("separation",13)
	var heading := Label.new()
	heading.text = "TREINO DE CHEFES"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_override("font",TITLE)
	heading.add_theme_font_size_override("font_size",26)
	heading.add_theme_color_override("font_color",ICON.GOLD)
	selector.add_child(heading)
	var subtitle := Label.new()
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.text = "Ataque o alvo dourado. O treino não salva."
	subtitle.add_theme_font_size_override("font_size",17)
	selector.add_child(subtitle)
	var crest := TextureRect.new()
	crest.texture = preload("res://art/bell_omen.png")
	crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crest.custom_minimum_size = Vector2(448,47)
	crest.mouse_filter = Control.MOUSE_FILTER_IGNORE
	selector.add_child(crest)
	var routes = preload("res://lab/route.gd")
	for index in Practice.ENCOUNTERS+[-1]:
		var button := Button.new()
		button.custom_minimum_size = Vector2(448,55)
		button.add_theme_font_size_override("font_size",21)
		button.focus_mode = Control.FOCUS_NONE
		if index<0:
			button.text = "Voltar"
			button.pressed.connect(close_selector)
		elif index==Practice.CLIMB:
			button.text = "A espada vira ponte"
			button.pressed.connect(start_practice.bind(index))
		elif index==Practice.KING:
			button.text = "Rei de Pedra  •  4 pontos fracos"
			button.pressed.connect(start_practice.bind(index))
		else:
			var links: int = preload("res://lab/bell_eater.gd").CHAINS[index]
			button.text = "%s  •  %d elos" % [routes.PATHS[index][1],links]
			button.pressed.connect(start_practice.bind(index))
		selector.add_child(button)

func open_diary() -> void:
	menu.hide()
	diary.open(get_parent().chapter.journal)
	pad.queue_redraw()

func show_selector() -> void:
	menu.hide()
	selector.show()
	pad.queue_redraw()

func close_selector() -> void:
	selector.hide()
	menu.show()
	pad.queue_redraw()

func start_practice(index: int) -> void:
	if selector.is_visible_in_tree() and get_tree().paused:
		Practice.new().launch(get_parent(),index)

func leave_practice() -> void:
	if get_tree().paused and get_parent().practice:
		get_parent().practice.finish(get_parent())

func _input(event: InputEvent) -> void:
	if diary and diary.visible and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D]:
			diary.turn(-1 if event.keycode in [KEY_LEFT,KEY_A] else 1)
			return
	if event.is_action_pressed("pause"):
		toggle_pause()
	elif event.is_action_pressed("diagnostics"):
		toggle_meter()
	elif not get_tree().paused and event is InputEventMouseButton and event.device != InputEvent.DEVICE_ID_EMULATION and not touch_mode:
		if event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
			if pause_button.get_global_rect().has_point(event.position) and event.pressed:
				return
			var key := "attack" if event.button_index == MOUSE_BUTTON_LEFT else "guard"
			if event.pressed:
				Input.action_press(key)
			else:
				Input.action_release(key)
	elif not get_tree().paused and event is InputEventScreenTouch:
		if not event.pressed or event.canceled:
			if fingers.has(event.index):
				var key: String = fingers[event.index]
				fingers.erase(event.index)
				Input.action_release(key)
				if event.canceled and key=="attack":
					duel.cancel_input()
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
		else:
			for key in actions:
				if key=="interact" and not can_use():
					continue
				if event.position.distance_to(actions[key]) <= 66 and not fingers.values().has(key):
					fingers[event.index] = key
					Input.action_press(key)
					break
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
	fingers.clear()
	for key in ["attack","guard","dodge","interact","heal"]:
		Input.action_release(key)
	if duel:
		duel.cancel_input()
	stick_id = -1
	jump_id = -1
	move_stick(0)
	Input.action_release("jump")

func _notification(what: int) -> void:
	if what==NOTIFICATION_WM_GO_BACK_REQUEST and is_node_ready() and process_mode!=Node.PROCESS_MODE_DISABLED:
		toggle_pause()
		return
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_WINDOW_FOCUS_OUT] and is_node_ready() and process_mode!=Node.PROCESS_MODE_DISABLED:
		if not get_tree().paused:
			toggle_pause()

func toggle_pause() -> void:
	if diary and diary.visible:
		diary.dismiss()
		return
	if selector.visible and selector.is_inside_tree():
		close_selector()
		return
	clear_touches()
	$"../Player".clear_input()
	duel.calm()
	get_tree().paused = not get_tree().paused
	menu.visible = get_tree().paused
	reset_meter()
	var chapter = get_parent().chapter
	menu.get_child(6).visible = chapter != null and chapter.journal.finished
	menu.get_child(6).text = "Repetir capítulo"
	menu.reset_size()
	menu.position.y = selector.position.y+264.0-menu.get_combined_minimum_size().y*0.5-17
	pause_button.visible = not menu.visible
	pad.queue_redraw()

func can_use() -> bool:
	return get_parent().chapter != null and not get_parent().chapter.prompt.is_empty()

func toggle_fx() -> void:
	duel.fx = not duel.fx
	menu.get_child(4).text = "Efeitos • "+("ligados" if duel.fx else "reduzidos")
	get_parent().get_node("Arcades").set_fx(duel.fx)
	get_parent().get_node("Player/Visual").set_fx(duel.fx)
	for child in get_parent().terrain.get_children():
		if child.has_method("set_fx"):
			child.set_fx(duel.fx)

func toggle_music() -> void:
	duel.audio.music = not duel.audio.music
	menu.get_child(7).text = "Música • "+("ligada" if duel.audio.music else "desligada")

func toggle_vibration() -> void:
	duel.vibrate = not duel.vibrate
	menu.get_child(5).text = "Vibração • "+("ligada" if duel.vibrate else "desligada")

func replay() -> void:
	var button := menu.get_child(6) as Button
	if button.text == "Repetir capítulo":
		button.text = "Confirmar apagar progresso"
		return
	var chapter = get_parent().chapter
	chapter.journal.found.clear()
	chapter.journal.shards = 0
	chapter.journal.finished = false
	chapter.enter(0)
	chapter.journal.save()
	toggle_pause()

func restart() -> void:
	get_parent().restart_duel()
	toggle_pause()

func toggle_limit() -> void:
	Engine.max_fps = 30 if Engine.max_fps == 60 else 60
	menu.get_child(1).text = "Limite • %d FPS" % Engine.max_fps

func toggle_meter() -> void:
	set_meter(not meter.visible)

func set_meter(enabled: bool) -> void:
	meter.visible = enabled
	menu.get_child(2).text = "Diagnóstico • "+("ativo" if enabled else "oculto")
	reset_meter()

func reset_meter() -> void:
	sample_start = 0
	meter.text = "%d FPS  •  escala %.2fx" % [Engine.get_frames_per_second(), Engine.time_scale]

func _physics_process(dt: float) -> void:
	if meter.visible and sample_start != 0 and not get_tree().paused:
		simulated += dt

func _process(dt: float) -> void:
	if not get_tree().paused:
		hint_left = maxf(0,hint_left-dt)
		pad.queue_redraw()
	if not meter.visible or get_tree().paused:
		return
	var now := Time.get_ticks_usec()
	if sample_start == 0:
		begin_sample(now)
		return
	frames_seen += 1
	peak_usec = maxi(peak_usec, now - previous_frame)
	previous_frame = now
	var seconds := (now - sample_start) * 0.000001
	if seconds < 0.5:
		return
	var memory := Performance.get_monitor(Performance.MEMORY_STATIC)
	var mem := "%.1f MiB" % (memory/1048576) if memory > 0 else "n/d"
	meter.text = "%.1f FPS  •  escala %.2fx  •  simulação %.2fx\n" % [
		frames_seen / seconds, Engine.time_scale, simulated / seconds]
	meter.text += "Quadro %.1f ms  •  pico %.1f ms  •  processamento %.1f ms  •  física %.1f ms\n" % [
		seconds * 1000 / frames_seen, peak_usec * 0.001,
		Performance.get_monitor(Performance.TIME_PROCESS) * 1000,
		Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000]
	meter.text += "%s  •  %d nós  •  %s  •  %d chamadas de desenho" % [
		mem, get_tree().get_node_count(), RenderingServer.get_current_rendering_method(),
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)]
	begin_sample(now)

func begin_sample(now: int) -> void:
	sample_start = now
	previous_frame = now
	frames_seen = 0
	peak_usec = 0
	simulated = 0.0

func draw_pad() -> void:
	var gold := Color("f8d7a5")
	var font := ThemeDB.fallback_font
	var origin := Vector2(stick.x-112,pause_button.position.y+24)
	var chapter = get_parent().chapter
	var title := "ECOS DOS COLOSSOS"
	if chapter:
		title = chapter.route.NAMES[chapter.route.zone].to_upper()
		if get_parent().practice:
			title = "TREINO   /   %02d" % (chapter.journal.section+1)
	var panel := origin-Vector2(15,32)
	var edge := Color("0b1019ca")
	var clear := Color(0.06,0.08,0.12,0.05)
	pad.draw_polygon(PackedVector2Array([panel,panel+Vector2(380,0),panel+Vector2(380,119),panel+Vector2(0,119)]),PackedColorArray([edge,clear,clear,edge]))
	pad.draw_string_outline(TITLE,origin,title,0,-1,21,5,Color("0a0f18"))
	pad.draw_string(TITLE,origin,title,0,-1,21,gold)
	ICON.ring(pad,pause_button.position+pause_button.size/2,27,false)
	if chapter:
		draw_quest(chapter,origin)
	draw_combat(origin)
	draw_boss()
	if get_tree().paused:
		if diary and diary.visible:
			pad.draw_rect(pad.get_viewport_rect(),Color("060c17d1"))
		else:
			Rest.backdrop(pad,selector if selector.visible else menu,get_parent().practice!=null,selector.visible)
	elif touch_mode:
		for p in [stick,leap]:
			if p==stick:
				pad.draw_circle(p,91,Color("10152066"))
				pad.draw_arc(p,91,0,TAU,64,Color("d9bb89ac"),1.5,true)
			else:
				ICON.ring(pad,p,67,Input.is_action_pressed("jump"))
		pad.draw_circle(stick+Vector2(knob,0),34,Color(1,0.86,0.67,0.6))
		if hint_left>0 and not knob and (not chapter or chapter.journal.section==0):
			pad.draw_string_outline(font,stick+Vector2(-112,-115),"Arraste até a borda para correr",0,-1,15,4,Color("191820"))
			pad.draw_string(font,stick+Vector2(-112,-115),"Arraste até a borda para correr",0,-1,15,gold)
		for y in [-8,12]:
			pad.draw_polyline(PackedVector2Array([leap+Vector2(-27,y+10),leap+Vector2(0,y-15),leap+Vector2(27,y+10)]),gold,6,true)
	else:
		pad.draw_string(font,stick+Vector2(-112,90),"A/D   Mover     Shift   Correr     Espaço   Saltar     J   Ataque / segure forte     K   Defesa     Ctrl   Esquiva     F   Usar     H   Cura     Esc   Pausa",0,-1,16,gold)

func draw_combat(origin: Vector2) -> void:
	var font := ThemeDB.fallback_font
	var gold := Color("ffe0a8")
	for row in 2:
		var at := origin+Vector2(0,14+row*20)
		var value: float = duel.stats.hp if row==0 else duel.stats.stamina
		pad.draw_rect(Rect2(at,Vector2(266,16)),Color("161820e5"))
		pad.draw_rect(Rect2(at+Vector2(2,2),Vector2(2.62*value,12)),Color("a6293b") if row==0 else Color("236e68"))
		pad.draw_line(at+Vector2(2,2),at+Vector2(2+2.62*value,2),Color("ffebce96"),1)
		var caption := ("VIDA   " if row==0 else "FÔLEGO   ")+str(int(value))
		pad.draw_string(font,at+Vector2(6,12),caption,0,-1,12,Color.WHITE)
	if touch_mode and not get_tree().paused:
		for key in actions:
			if key=="interact" and not can_use():
				continue
			var center: Vector2 = actions[key]
			var label: String = {"attack":"ATAQUE","guard":"DEFESA","dodge":"ESQUIVA","heal":"CURA  %d"%duel.flasks,"interact":"USAR"}[key]
			if duel.hero.climb:
				if key=="guard": label = "AGARRAR"
				if key=="dodge" and duel.hero.climb.grip>=0: label = "SOLTAR"
			ICON.ring(pad,center,52,Input.is_action_pressed(key))
			ICON.glyph(pad,center-Vector2(0,9),key)
			if key=="attack" and duel.action=="charge":
				pad.draw_arc(center,55,-PI/2,-PI/2+TAU*minf(duel.age/duel.CHARGE,1),44,gold,5,true)
			pad.draw_string(font,center+Vector2(-57,29),label,HORIZONTAL_ALIGNMENT_CENTER,114,13,gold)
	if get_parent().practice and get_parent().practice.completed and duel.action!="dead":
		return
	var status: String = duel.notice if duel.notice_time>0 else ""
	if duel.action=="charge":
		status = "Carregando…"
	if duel.can_execute() and duel.action != "execute":
		status = ("Atacar" if touch_mode else "Ataque")+"  •  Executar"
	if duel.action=="dead":
		status = "Derrota   •   Reiniciando"
	if duel.foe.stats.hp==0 and not get_parent().chapter:
		status = "Vigia derrotado   •   Pausa para repetir"
	if status and (duel.action=="dead" or not get_parent().chapter or get_parent().chapter.entrance<=0):
		var start := Vector2(get_viewport().get_visible_rect().size.x/2-225,144)
		pad.draw_string_outline(font,start,status,HORIZONTAL_ALIGNMENT_CENTER,450,22,5,Color("10121b"))
		pad.draw_string(font,start,status,HORIZONTAL_ALIGNMENT_CENTER,450,22,gold)

func draw_quest(chapter, origin: Vector2) -> void:
	var font := ThemeDB.fallback_font
	var gold := Color("ffda9b")
	var mid := Vector2(get_viewport().get_visible_rect().size.x*0.5,origin.y)
	var totals := "Cura  %d    •    Fragmentos  %d    •    Selo  %d/1" % [
		duel.flasks,chapter.journal.shards,int(chapter.journal.has("seal"))]
	if get_parent().practice:
		totals = chapter.route.title
	pad.draw_string_outline(font,origin+Vector2(0,71),totals,0,-1,14,4,Color("09101b"))
	pad.draw_string(font,origin+Vector2(0,71),totals,0,-1,14,gold)
	var wings := "Asas de jade  %d/3"%chapter.trials.count
	if duel.ward:
		wings += "   •   Escudo ativo"
	if get_parent().practice:
		wings = "Cura  %d   •   Dano recebido  %d" % [duel.flasks,get_parent().practice.loss]
	pad.draw_string_outline(font,origin+Vector2(0,92),wings,0,-1,15,4,Color("09101b"))
	pad.draw_string(font,origin+Vector2(0,92),wings,0,-1,15,Color("89f6e3"))
	var label: String = chapter.objective()
	if chapter.journal.failed:
		label = "Falha ao salvar • progresso em memória"
	elif chapter.prompt:
		label = ("Usar" if touch_mode else "[F]")+"  •  "+chapter.prompt
	ICON.plaque(pad,mid-Vector2(0,7),414,40)
	pad.draw_string(TITLE,mid-Vector2(230,0),label,HORIZONTAL_ALIGNMENT_CENTER,460,19,gold)
	if get_parent().practice and get_parent().practice.completed and not get_tree().paused:
		Rest.result(pad,mid,get_parent().practice)
	var warning: String = chapter.giant.warning() if chapter.giant.active else chapter.peril.hint()
	if chapter.climb:
		warning = chapter.climb.hint()
	elif not warning:
		warning = chapter.trials.hint
	if warning:
		ICON.plaque(pad,mid+Vector2(0,48),356,35)
		draw_caption(warning,mid+Vector2(0,54),Color("ffca89"))
	var enemy = duel.foe
	var in_range: bool = enemy.visible and enemy.stats.hp>0 and enemy.position.distance_to(duel.hero.position)<670
	if in_range and label.begins_with(enemy.TITLES[enemy.kind]):
		var anchor := mid+Vector2(-190,13)
		# O chefe apresentado usa a barra grande do rodapé.
		var small: bool = not (enemy.kind==2 and enemy.boss.introduced)
		if small:
			pad.draw_rect(Rect2(anchor,Vector2(380,10)),Color("15131de3"))
			pad.draw_rect(Rect2(anchor+Vector2(2,2),Vector2(376.0*enemy.stats.hp/enemy.stats.maximum,6)),Color("d45943"))
		if enemy.phase=="windup":
			pad.draw_rect(Rect2(anchor+Vector2(0,10),Vector2(380*enemy.age/enemy.warning,5)),Color("ff5a45") if enemy.unblockable else Color("ffd07c"))
		# Postura: barra fina abaixo da vida; acende inteira quando o inimigo cambaleia.
		var poise: float = enemy.stats.poise/enemy.stats.poise_max
		if poise > 0 and small:
			pad.draw_rect(Rect2(anchor+Vector2(0,16),Vector2(380,4)),Color("15131dc0"))
			var tone := Color("fff0b8") if enemy.phase=="stagger" else Color("d9a54a")
			pad.draw_rect(Rect2(anchor+Vector2(190*(1-poise),16),Vector2(380*poise,4)),tone)
		var hint := ""
		if enemy.phase=="stagger":
			hint = "Executar"
		elif enemy.phase=="windup":
			hint = ["Golpe iminente","Flecha a caminho","Impacto pesado" if enemy.heavy else "Golpe rápido"][enemy.kind]
			if enemy.unblockable:
				hint = "Imbloqueável • Esquive"
			elif enemy.pattern == "shove":
				hint = "Empurrão"
			elif enemy.kind==2 and enemy.pattern == "wave":
				hint = "Impacto pesado • Onda no chão"
			elif enemy.kind==2 and enemy.pattern == "leap":
				hint = "Salto • Saia da sombra"
			elif enemy.kind==2 and enemy.pattern == "delayed":
				hint = "Golpe contido"
		elif enemy.phase=="leap":
			hint = "Salto • Saia da sombra"
		elif enemy.phase in ["roar","intro"]:
			hint = "Fúria" if enemy.phase=="roar" else ""
		elif enemy.kind==2:
			hint = "Guarda" if enemy.phase=="idle" else "Abertura"
		if hint and not warning:
			draw_caption(hint,mid+Vector2(0,52),gold)
	if chapter.entrance>0 and not warning and not chapter.prompt:
		var fade := minf(1,chapter.entrance*2)
		var line := mid+Vector2(-285,83)
		pad.draw_string_outline(TITLE,line,chapter.route.title,HORIZONTAL_ALIGNMENT_CENTER,570,30,7,Color(0.05,0.06,0.10,fade))
		pad.draw_string(TITLE,line,chapter.route.title,HORIZONTAL_ALIGNMENT_CENTER,570,30,Color(gold,fade))
		draw_caption(chapter.route.WHISPERS[chapter.journal.section],mid+Vector2(0,113),Color(1,1,1,fade))
	elif chapter.journal.finished:
		draw_caption("Três batidas do outro lado. Mara está viva.",mid+Vector2(0,45),gold)

# Chefe: nome grande na entrada, barra grande no rodapé com fases, vitória com clarão.
const BOSS_NAME := "SENTINELA DAS RUÍNAS"
const BOSS_BAR := 620.0
const BOSS_BAR_LIFT := 96.0
func draw_boss() -> void:
	var screen := get_viewport().get_visible_rect().size
	var gold := Color("ffda9b")
	var shade := Color("0a0d16")
	var enemy = duel.foe
	if duel.white_time > 0 and duel.fx:
		pad.draw_rect(Rect2(Vector2.ZERO,screen),Color(1,1,1,duel.white_time/duel.VICTORY_FLASH*0.75))
	if duel.victory_time > 0 and enemy.kind==2:
		var fade := minf(1,duel.victory_time)*minf(1,(duel.VICTORY_TIME-duel.victory_time)*8)
		var at := Vector2(0,screen.y*0.36)
		pad.draw_string_outline(TITLE,at,"SENTINELA VENCIDA",HORIZONTAL_ALIGNMENT_CENTER,screen.x,54,9,Color(shade,fade))
		pad.draw_string(TITLE,at,"SENTINELA VENCIDA",HORIZONTAL_ALIGNMENT_CENTER,screen.x,54,Color(gold,fade))
		draw_caption("O eco do colosso se cala.",Vector2(screen.x*0.5,at.y+44),Color(1,1,1,fade))
	if enemy.kind!=2 or not enemy.visible or enemy.stats.hp<=0 or not enemy.boss.introduced:
		return
	if enemy.phase=="intro":
		var show := minf(1,enemy.age*2.5)*minf(1,(enemy.boss.INTRO_TIME-enemy.age)*2.5+0.6)
		var at := Vector2(0,screen.y*0.36)
		pad.draw_string_outline(TITLE,at,BOSS_NAME,HORIZONTAL_ALIGNMENT_CENTER,screen.x,50,9,Color(shade,show))
		pad.draw_string(TITLE,at,BOSS_NAME,HORIZONTAL_ALIGNMENT_CENTER,screen.x,50,Color(gold,show))
	if enemy.position.distance_to(duel.hero.position) > 1100:
		return
	var width := minf(BOSS_BAR,screen.x*0.48)
	var anchor := Vector2(screen.x*0.5-width*0.5,screen.y-BOSS_BAR_LIFT)
	var name: String = BOSS_NAME+("   •   "+["I","II","III"][enemy.boss.stage-1])
	pad.draw_string_outline(TITLE,anchor-Vector2(0,8),name,HORIZONTAL_ALIGNMENT_CENTER,width,17,5,shade)
	pad.draw_string(TITLE,anchor-Vector2(0,8),name,HORIZONTAL_ALIGNMENT_CENTER,width,17,gold)
	pad.draw_rect(Rect2(anchor,Vector2(width,14)),Color("0f0d16e8"))
	var life: float = float(enemy.stats.hp)/enemy.stats.maximum
	pad.draw_rect(Rect2(anchor+Vector2(2,2),Vector2((width-4)*life,10)),Color("b8322c") if enemy.phase!="roar" else Color("ff7a3d"))
	for mark in [enemy.boss.STAGE_TWO,enemy.boss.STAGE_THREE]:
		var x: float = anchor.x+2+(width-4)*mark
		pad.draw_line(Vector2(x,anchor.y-2),Vector2(x,anchor.y+16),Color(gold,0.8),2)
	var poise: float = enemy.stats.poise/enemy.stats.poise_max
	if poise > 0:
		var tone := Color("fff0b8") if enemy.phase=="stagger" else Color("d9a54a")
		pad.draw_rect(Rect2(anchor+Vector2(width*0.5*(1-poise),17),Vector2(width*poise,4)),tone)

func draw_caption(text: String, at: Vector2, color: Color) -> void:
	var font := ThemeDB.fallback_font
	var origin := at-Vector2(275,0)
	pad.draw_string_outline(font,origin,text,HORIZONTAL_ALIGNMENT_CENTER,550,18,5,Color(0.06,0.08,0.12,color.a))
	pad.draw_string(font,origin,text,HORIZONTAL_ALIGNMENT_CENTER,550,18,color)

extends RefCounted

# O mundo da campanha fica congelado, com seus nós e diário intactos.
const KING := 10
const CLIMB := 11
const ENCOUNTERS := [0,2,6,KING,CLIMB]
var source
var section := 0
var duration := 0.0
var best := {}
var loss := 0
var previous_hp := 100
var completed := false

func record(chapter, dt: float) -> void:
	if completed:
		return
	duration += dt
	var hp: int = chapter.duel.stats.hp
	loss += maxi(0,previous_hp-hp)
	previous_hp = hp
	if chapter.journal.has("bells"):
		completed = true
		best[section] = minf(best.get(section,INF),duration)

func launch(world, index: int) -> void:
	if index not in ENCOUNTERS or not world.campaign or world.practice:
		return
	section = index
	source = world
	best = world.get_node("HUD").session_best
	var hud = source.get_node("HUD")
	hud.close_selector()
	hud.toggle_pause()
	source.hide()
	hud.hide()
	source.process_mode = Node.PROCESS_MODE_DISABLED
	hud.process_mode = Node.PROCESS_MODE_DISABLED
	source.get_node("Camera").enabled = false
	var room = load("res://lab/chapter.tscn").instantiate()
	room.name = "TreinoDosSinos"
	room.save_path = ""
	room.practice = self
	source.add_sibling(room)
	room.get_node("Camera").make_current()
	sync_settings(hud,room.get_node("HUD"))

func start_round(chapter) -> void:
	assert(chapter.journal.path.is_empty())
	completed = false
	duration = 0.0
	loss = 0
	previous_hp = 100
	chapter.journal.found.clear()
	chapter.journal.shards = 0
	chapter.journal.section = 0 if section in [KING,CLIMB] else section
	for mark in ["seal","enemy0","enemy1","enemy2"]:
		chapter.journal.mark(mark)
	chapter.enter(chapter.journal.section,true)
	chapter.entrance = 0
	if section==CLIMB:
		chapter.climb.reset()
		chapter.place(chapter.exit_x-1170)
	else:
		chapter.place(chapter.exit_x-538)
	chapter.world.get_node("HUD").hint_left = 0

func finish(room) -> void:
	var pad = room.get_node("HUD")
	var hud = source.get_node("HUD")
	pad.toggle_pause()
	room.get_node("Camera").enabled = false
	room.process_mode = Node.PROCESS_MODE_DISABLED
	pad.process_mode = Node.PROCESS_MODE_DISABLED
	room.hide()
	pad.hide()
	source.process_mode = Node.PROCESS_MODE_INHERIT
	hud.process_mode = Node.PROCESS_MODE_ALWAYS
	source.show()
	hud.show()
	source.get_node("Camera").enabled = true
	source.get_node("Camera").make_current()
	sync_settings(pad,hud)
	hud.clear_touches()
	room.queue_free()
	source = null

func sync_settings(old, next) -> void:
	next.touch_mode = old.touch_mode
	if next.duel.fx!=old.duel.fx:
		next.toggle_fx()
	if next.duel.audio.music!=old.duel.audio.music:
		next.toggle_music()
	if next.duel.vibrate!=old.duel.vibrate:
		next.toggle_vibration()
	next.set_meter(old.meter.visible)
	next.menu.get_child(1).text = "Limite • %d FPS" % Engine.max_fps

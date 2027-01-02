extends SceneTree

func _initialize():
	call_deferred("run")

func touch(ui, index, at, down):
	var e=InputEventScreenTouch.new()
	e.index=index
	e.position=at
	e.pressed=down
	ui._input(e)

func run():
	var campaign=load("res://lab/chapter.tscn").instantiate()
	campaign.save_path=""
	root.add_child(campaign)
	await process_frame
	var hud=campaign.get_node("HUD")
	hud.touch_mode=true
	var saved=campaign.chapter.journal.found.duplicate()
	hud.toggle_pause()
	hud.show_selector()
	hud.start_practice(11)
	var w=root.get_node("TreinoDosSinos")
	var ui=w.get_node("HUD")
	var c=w.chapter
	var a=c.climb
	var h=c.hero
	var start_y=0.0
	var ascent=0.0
	var safe=true
	for n in 720:
		await physics_frame
		if n%120==0: print("S ",snapped(a.age,0.01)," ",h.position-a.position," ",a.grip," ",h.is_on_floor()," ",c.duel.action," ",c.duel.stats.stamina)
		if n==115:
			touch(ui,0,ui.stick+Vector2(63,0),true)
		if n==276:
			touch(ui,1,ui.actions.guard,true)
		if n==280: touch(ui,1,ui.actions.guard,false)
		if n==538:
			touch(ui,0,ui.stick,false)
		if n==550: touch(ui,1,ui.actions.attack,true)
		if n==554: touch(ui,1,ui.actions.attack,false)
		if a.grip>=0:
			if a.reach>=0.39 and a.contact.distance_to(a.point(a.HOLDS[a.grip]))>0.01: safe=false
			if n==399: start_y=h.position.y
			if n==462: ascent=start_y-h.position.y
	var passed=w.practice.completed and safe and ascent>40 and c.duel.stats.hp==100
	print("PONTE ",passed," subida ",ascent," hp ",c.duel.stats.hp)
	w.get_node("HUD").toggle_pause()
	w.get_node("HUD").leave_practice()
	await process_frame
	passed=passed and saved==campaign.chapter.journal.found and campaign.visible
	campaign.queue_free()
	for i in 50: await process_frame
	quit(0 if passed else 1)

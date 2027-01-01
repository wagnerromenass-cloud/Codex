# godot --path game --headless --fixed-fps 30 --script ../ci/rei.gd
extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var failed := false
	var w=load("res://lab/chapter.tscn").instantiate()
	w.save_path=""
	root.add_child(w)
	var c=w.chapter
	w.get_node("HUD").touch_mode=true
	w.get_node("HUD").hint_left=0
	c.entrance=0
	for at in [570,1820,3510,4440]:
		for id in ["enemy0","enemy1","enemy2"]: c.journal.mark(id)
		c.next_enemy()
		if at==4440: c.journal.mark("seal")
		c.place(c.route.map_x(at))
		c.peril.cursor=[570,1820,3510,4440].find(at)
		var before = c.duel.stats.hp
		for n in (175 if at==4440 else 86):
			if at==4440:
				if n==19: Input.action_press("move_left")
				if n==42: Input.action_release("move_left")
				if n==52: Input.action_press("move_right")
				if n==63: Input.action_release("move_right")
				if n in [70,95]: Input.action_press("attack")
				if n in [72,97]: Input.action_release("attack")
			elif at!=570:
				var direction = "move_right"
				if n==37: Input.action_press(direction)
				if n==67: Input.action_release(direction)
			await process_frame
			# O marco de descanso pode curar o herói ao entrar na arena.
			if n==0: before = c.duel.stats.hp
			if at==4440:
				var strike = c.king.strike
				if n in [30,60] and (not strike.is_visible_in_tree() or c.king.arm.visible):
					failed = true
				if n==60 and (not c.giant.exposed() or strike.anchor.distance_to(c.giant.target)>0.1):
					failed = true
				if n==174 and strike.visible:
					failed = true
			if n==39 and at!=4440 and c.peril.kind!=c.peril.ROCK:
				failed = true
		if before-c.duel.stats.hp != (18 if at==570 else 0):
			failed = true
		if c.journal.has("bells") != (at==4440):
			failed = true
		print("REI ",at," hp ",c.duel.stats.hp," vitória ",c.journal.has("bells"))
	w.queue_free()
	for n in 52: await process_frame
	quit(1 if failed else 0)

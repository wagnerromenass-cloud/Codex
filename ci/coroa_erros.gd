extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var w = load("res://lab/chapter.tscn").instantiate()
	w.save_path = ""
	root.add_child(w)
	var c = w.chapter
	for key in ["enemy0","enemy1","enemy2","seal"]:
		c.journal.mark(key)
	c.next_enemy()
	c.place(c.exit_x-540)
	var b = c.giant
	var errors := 0
	# Duas investidas sem contra-ataque. A janela perdida não avança a luta.
	for i in 348:
		await physics_frame
	if b.left!=4 or b.fight.stage!=0 or c.duel.stats.hp!=16: errors+=1
	# Cada padrão individual é montado no início da sua preparação.
	for index in [1,2,3]:
		c.duel.reset()
		b.left = 4-index
		b.begin()
		c.hero.respawn(b.target+Vector2(190 if index==1 else 0,-2))
		for i in [0,113,175,74][index]:
			await physics_frame
		var hp: int = c.duel.stats.hp
		print("PADRAO ",index," HP ",hp)
		if hp!=[0,74,16,68][index]: errors+=1
	c.revive()
	await physics_frame
	if c.king.strike.visible or b.fight.stairs!=null or b.left!=4 or c.journal.has("bells"): errors+=1
	print("PUNICAO FAILURES ",errors)
	w.queue_free()
	for i in 50: await process_frame
	quit(int(errors>0))

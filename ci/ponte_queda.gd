extends SceneTree
var errors := 0

func _initialize():
	call_deferred("run")

func check(ok: bool, label: String):
	if not ok:
		errors+=1
		printerr("FAIL ",label)

func steps(n):
	for i in n: await physics_frame

func run():
	var w=load("res://lab/chapter.tscn").instantiate()
	w.save_path=""
	w.practice=preload("res://lab/bell_practice.gd").new()
	w.practice.section=w.practice.CLIMB
	root.add_child(w)
	var c=w.chapter
	var h=c.hero
	var a=c.climb
	c.place(a.position.x)
	await steps(114)
	check(c.duel.stats.hp==68,"estocada aplica dano uma vez")
	for mode in ["dodge","jump","exhaust","miss","restart"]:
		w.practice.start_round(c)
		a.age=2.1
		h.respawn(a.position+Vector2(607,-375))
		await steps(12)
		check(a.near_handle(),"acesso à pega")
		if mode=="miss":
			a.age=a.RISE-0.1
			await steps(64)
			check(h.is_on_floor() and h.position.y>559 and a.grip<0,"queda sem captura")
			continue
		Input.action_press("guard")
		await steps(4)
		Input.action_release("guard")
		await steps(27)
		check(a.grip==0 and a.rider.visible,"captura "+mode)
		if mode=="restart":
			w.practice.start_round(c)
		elif mode=="exhaust":
			c.duel.stats.stamina=0.01
		else:
			Input.action_press(mode)
		await steps(4)
		if mode=="jump":
			check(h.velocity.y<0,"impulso do salto")
		if mode in ["dodge","jump"]: Input.action_release(mode)
		check(a.grip<0 and h.get_node("Visual").visible and not a.rider.visible,"liberação "+mode)
		await steps(105)
		check(h.is_on_floor() and not c.journal.has("bells"),"pouso "+mode)
	w.queue_free()
	await steps(64)
	print("QUEDA FAILURES ",errors)
	quit(int(errors>0))

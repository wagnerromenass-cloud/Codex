extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var w=load("res://lab/chapter.tscn").instantiate()
	w.save_path=""
	root.add_child(w)
	var c=w.chapter
	w.get_node("HUD").touch_mode=true
	w.get_node("HUD").hint_left=0
	c.entrance=0
	for id in ["enemy0","enemy1","enemy2","seal"]: c.journal.mark(id)
	c.next_enemy()
	c.place(c.exit_x-540)
	var b=c.giant
	var prev=-1
	var attempts=0
	var passed=true
	for frame in 1600:
		await physics_frame
		if c.journal.has("bells"): break
		if not b.active: continue
		var s=b.fight.stage
		var t=b.age
		var x=c.hero.position.x-b.target.x
		var y=c.hero.position.y-b.target.y
		if t==0 or prev<0:
			attempts+=1
			if attempts>5: break
		if prev!=s: print("ST ",s," ",snapped(t,0.01)," ",round(x)," ",round(y)," ",c.duel.action," hp ",c.duel.stats.hp," left ",b.left)
		prev=s
		var right=false
		var left=false
		var jump=false
		var attack=false
		match s:
			0:
				right=t>0.24 and x<149
				attack=(t>1.71 and t<1.78) or (t>2.45 and t<2.52)
				if b.left<3: passed=false
				if t>1.55 and (not c.king.strike.visible or c.king.arm.visible or c.king.strike.anchor.distance_to(b.target)>0.1): passed=false
			1:
				jump=t>1.15 and t<1.24
				left=t>2.14 and x>109
				attack=t>2.60 and t<2.67
			2:
				left=t<1.30 and x> -135
				jump=(t>1.33 and t<1.42) or (t>2.11 and t<2.19) or (t>2.90 and t<2.98)
				right=(t>2.12 and t<2.88 and x<5) or (t>2.91 and t<3.65 and x<146)
				attack=t>3.82 and t<3.89
			3:
				left=t>0.38 and t<1.14 and x>52
				right=(t>1.28 and t<2.45 and x<216) or (t>2.87 and t<3.25 and x<272)
				jump=(t>1.26 and t<1.34) or (t>2.85 and t<2.94)
				attack=t>3.12 and t<3.19
		for pair in [["move_left",left],["move_right",right],["jump",jump],["attack",attack]]:
			if pair[1] and not Input.is_action_pressed(pair[0]): Input.action_press(pair[0])
			elif not pair[1] and Input.is_action_pressed(pair[0]): Input.action_release(pair[0])
	for i in 115: await physics_frame
	print("KING ",c.journal.has("bells")," hp ",c.duel.stats.hp," attempts ",attempts)
	passed=passed and c.journal.has("bells") and c.duel.stats.hp==100 and not c.king.strike.visible
	w.queue_free()
	for n in 50: await process_frame
	quit(0 if passed else 1)

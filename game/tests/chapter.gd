extends SceneTree

const Journal := preload("res://lab/journal.gd")
var world
var hero
var hud
var duel
var foe
var chapter
var checks := 0
var failures := 0
var path := "user://qa-%s.json"%Time.get_ticks_usec()

func _initialize() -> void:
	call_deferred("run")

func steps(count: int) -> void:
	for i in count:
		await physics_frame

func check(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failures += 1
		printerr("FAIL ",label)

func tap(key: String) -> void:
	Input.action_press(key)
	await steps(2)
	Input.action_release(key)
	await steps(2)

func use_at(at: Vector2, label: String) -> void:
	hero.respawn(at-Vector2(0,2))
	await steps(5)
	check(chapter.task==label,"interact "+label+" at "+str(at))
	await tap("interact")

func encounter(role: int, dx: float) -> void:
	chapter.enter(0)
	# Isolar os valores do adversário. Os ataques ambientais têm casos próprios.
	chapter.peril.schedule = []
	await steps(6)
	var at: Vector2 = hero.position+Vector2(dx+300,0)
	hero.position.x += 300
	foe.deploy(role,at,Vector2(460,1250))

func combat() -> void:
	await encounter(0,74)
	foe.change("rest")
	await tap("attack")
	await steps(10)
	await tap("attack")
	await steps(15)
	await tap("attack")
	await steps(20)
	check(duel.action=="finish" and foe.stats.hp==12,"chain 21+29+38")
	await encounter(0,74)
	await steps(36)
	Input.action_press("guard")
	await steps(8)
	check(duel.riposte>0 and duel.stats.hp==100,"parry")
	await tap("attack")
	Input.action_release("guard")
	await steps(7)
	check(foe.stats.hp==42 and duel.action=="counter","riposte")
	await encounter(1,302)
	await steps(26)
	check(foe.phase=="windup" and foe.flight==Vector2.ZERO,"telegraph")
	await steps(34)
	check(foe.flight.x<0,"arrow")
	await steps(39)
	check(duel.stats.hp==82 and foe.flight==Vector2.ZERO,"arrow impact")
	await steps(21)
	await tap("heal")
	check(duel.flasks==2 and duel.stats.hp==100,"heal")
	await encounter(2,82)
	foe.boss.introduced = true
	check(foe.hit(21,1)==5,"shield")
	await steps(6)
	check(foe.heavy and foe.phase=="windup","heavy")
	await until(func(): return foe.phase=="rest")
	check(duel.stats.hp==60 and foe.hit(21,1)==21,"boss exposed")
	await until(func(): return foe.phase=="windup")
	check(not foe.heavy and foe.pattern in ["light","combo2"],"second pattern")
	await until(func(): return duel.stats.hp<60)
	check(duel.stats.hp==34,"second hit")

func until(condition: Callable, limit := 600) -> bool:
	for i in limit:
		if condition.call():
			return true
		await steps(1)
	return condition.call()

func jump(dx: float) -> void:
	var key := "move_right" if dx>=0 else "move_left"
	var target: float = hero.position.x+dx
	Input.action_press("run")
	if absf(dx)>5:
		Input.action_press(key)
	Input.action_press("jump")
	await steps(2)
	Input.action_release("jump")
	for i in 58:
		if (target-hero.position.x)*signf(dx)<34:
			Input.action_release(key)
		if hero.is_on_floor():
			break
		await steps(1)
	Input.action_release(key)
	Input.action_release("run")
	await steps(13)

func route_checks(index: int) -> void:
	var route = chapter.route
	var clear := true
	for x in chapter.interior_lights():
		for spike in route.traps:
			clear = clear and absf(x-spike.x)>=134
		for ledge in route.ledges:
			if absf(ledge.get_center().x-x)<ledge.size.x/2+58:
				clear = clear and world.surface(x)-ledge.position.y>=191
	check(clear,"brazier spacing %d"%index)
	# Isolar a física das plataformas dos encontros e medir saltos com o controlador real.
	foe.hide()
	chapter.place(route.ascent[0].x)
	await steps(8)
	for point in route.ascent:
		await jump(point.x-hero.position.x)
		check(hero.is_on_floor() and absf(hero.position.y-point.y)<2,"step %d "%index+str(hero.position)+" vs "+str(point))
	check(chapter.near(route.seal),"climb "+str(index)+" "+str(hero.position)+" vs "+str(route.seal))
	for i in 2:
		var edge: float = route.floors[i].end.x
		var end: float = route.floors[i+1].position.x
		check(end-edge>900 and route.spans[i].size()>=4,"span %d/%d"%[index,i])
		for side in [1,-1]:
			var bank: float = edge-34 if side==1 else end+34
			chapter.place(bank)
			await steps(8)
			await jump(208*side)
			check(hero.is_on_floor() and absf(hero.position.x-bank-208*side)<78,"entry %d/%d/%d "%[index,i,side]+str(hero.position))
	foe.show()

func presentation_checks() -> void:
	var clips: SpriteFrames = hero.get_node("Visual/Frames").sprite_frames
	for key in ["run","jump","fall","land"]:
		var count: int = {"run":8,"jump":3,"fall":2,"land":2}[key]
		check(clips.get_frame_count(key)==count,"frames "+key)
	for key in duel.SEQUENCES:
		duel.begin(key)
		duel.present()
		var preparation: Rect2 = duel.pose.region_rect
		duel.age = duel.STARTUP[key]+0.01
		duel.present()
		check(duel.pose.region_rect!=preparation and duel.pose.visible,"active "+key)
		duel.age += 0.14
		var contact: Rect2 = duel.pose.region_rect
		duel.present()
		check(duel.pose.region_rect!=contact,"recovery "+key)
	duel.reset()
	var source: Image = chapter.RELICS.get_image()
	if source.is_compressed():
		source.decompress()
	for i in [0,1,2,4,5,6,7,8]:
		var rect: Rect2 = chapter.FIGURES[i]
		var contact := false
		for x in range(int(rect.position.x),int(rect.end.x)):
			for y in range(int(rect.end.y)-6,int(rect.end.y)):
				if source.get_pixel(x,y).a>0.4:
					contact = true
		check(contact,"grounded object %d"%i)
	check(preload("res://art/ruins_theme.wav").loop_mode==AudioStreamWAV.LOOP_FORWARD,"theme loop")
	check(preload("res://art/pursuit.wav").loop_mode==AudioStreamWAV.LOOP_FORWARD,"pulse loop")
	hud.toggle_music()
	duel.audio.mix_combat(1.0,true)
	check(duel.audio.drums.volume_db<=-79 and duel.audio.strings.volume_db<=-79,"music off")
	hud.toggle_music()
	duel.audio.mix_combat(1.0,true)
	check(duel.audio.drums.volume_db>-10,"combat music")
	duel.audio.mix_combat(3.0,false)
	check(duel.audio.drums.volume_db<-70,"calm")

func danger_checks() -> void:
	var threat = chapter.peril
	for mode in 4:
		chapter.enter(7)
		chapter.place(434)
		await steps(6)
		foe.hide()
		var at: Vector2 = hero.position
		threat.warn(mode,at,-1)
		await steps(44)
		check(duel.stats.hp==100 and threat.hint()!="","warning %d"%mode)
		await steps(68)
		check(duel.stats.hp==(86 if mode==0 else 82),"impact once %d"%mode)
		threat.warn(mode,at,-1)
		var before: int = duel.stats.hp
		hero.position.x += 215
		threat.resolve(0.0)
		check(duel.stats.hp==before and not threat.struck,"avoid %d"%mode)
		chapter.revive()
		check(not duel.danger and threat.kind<0,"reset %d"%mode)
	chapter.enter(7)
	await steps(5)
	foe.hide()
	threat.warn(threat.LIGHTNING,hero.position,-1)
	Input.action_press("move_right")
	await steps(55)
	Input.action_release("move_right")
	await steps(35)
	check(duel.stats.hp==100 and hero.position.x>520,"leave mark")
	threat.warn(threat.FIRE,hero.position,-1)
	await steps(86)
	await tap("dodge")
	await steps(6)
	check(duel.stats.hp==100 and duel.stats.stamina==100 and threat.struck,"perfect evade")
	chapter.revive()
	await steps(5)
	foe.hide()
	threat.warn(threat.SURGE,hero.position,-1)
	await steps(63)
	await tap("jump")
	await steps(30)
	check(duel.stats.hp==100 and not threat.struck,"jump wave")
	chapter.enter(9)
	foe.deploy(2,Vector2(700,hero.position.y),Vector2(420,1040))
	foe.stats.hp = 185
	await steps(4)
	check(threat.boss_rage,"second phase")
	threat.warn(threat.SURGE,hero.position,-1)
	foe.stats.hp = 0
	foe.change("dead")
	await steps(3)
	check(not duel.danger and threat.kind<0,"boss death cancels pending wave")
	chapter.enter(0)

func run() -> void:
	root.size = Vector2i(1280,720)
	world = load("res://lab/chapter.tscn").instantiate()
	world.save_path = path
	root.add_child(world)
	chapter = world.chapter
	hero = world.get_node("Player")
	duel = world.get_node("Duel")
	foe = duel.foe
	hud = world.get_node("HUD")
	presentation_checks()
	await encounter(0,18)
	hero.position.y -= 130
	hero.velocity.y = -210
	await steps(14)
	check(foe.position.x-hero.position.x>35 and foe.phase=="idle","lookout below platform")
	await combat()
	await danger_checks()
	chapter.journal.found.clear()
	chapter.enter(0)
	hud.touch_mode = true
	hud.toggle_fx()
	check(not duel.fx and not world.get_node("Arcades/Haze").visible,"comfort")
	hud.toggle_fx()
	for i in 10:
		check(chapter.journal.section==i,"section %d"%i)
		await route_checks(i)
		var route = chapter.route
		chapter.revive()
		await steps(5)
		if i==1:
			hero.respawn(route.traps[0])
			await steps(5)
			check(duel.stats.hp==85,"spikes")
			await steps(28)
		await use_at(route.seal,"seal")
		await use_at(route.chest,"chest")
		check(duel.flasks==4 and chapter.journal.has("chest"),"chest")
		await use_at(route.secret,"secret")
		check(chapter.journal.has("secret") and absf(hero.position.x-foe.position.x)<550 and hero.is_on_floor(),"secret")
		for j in 3:
			if route.foes[j]<0:
				continue
			check(chapter.wave==j and foe.kind==route.foes[j],"wave")
			foe.hit(500,1)
			# Espera a troca de adversário; pausas de impacto de flechas em voo podem atrasá-la.
			for wait in 70:
				await steps(1)
				if chapter.wave!=j:
					break
		check(chapter.wave==3 and not foe.visible,"clear")
		chapter.place(chapter.midpoint_x+2)
		await steps(6)
		check(chapter.journal.midpoint,"checkpoint")
		duel.stats.hp = 1
		duel.receive(1)
		await steps(91)
		check(duel.stats.hp==100 and hero.position.x==chapter.midpoint_x and chapter.wave==3,"revive")
		if chapter.giant.required():
			chapter.place(chapter.exit_x-540 if i==0 else chapter.exit_x)
			await steps(50)
			check(chapter.task=="" and chapter.giant.active and duel.stats.hp==100,"locked with warning")
			await steps(54)
			check(duel.stats.hp==58,"crush once")
			var hits: int = chapter.giant.left
			for strike in hits:
				if chapter.king_stage():
					if strike>0:
						hero.respawn(chapter.giant.target+Vector2(570,-2))
					if strike==3:
						await until(func(): return chapter.giant.fight.stage==3 and chapter.giant.age>0.5,160)
						hero.respawn(chapter.giant.target+Vector2(305,-2))
					check(await until(func(): return chapter.giant.exposed() and duel.action=="free",440),"janela do Rei")
					hero.respawn(chapter.giant.fight.mark()-Vector2(77,-52))
				else:
					await until(func(): return chapter.giant.contact and duel.action=="free",300)
					hero.respawn(chapter.giant.target-Vector2(89,2))
				await steps(4)
				await tap("attack")
				await steps(16)
				check(chapter.journal.has("bells") or chapter.giant.left==hits-strike-1,"one link per attack")
				await until(func(): return duel.action=="free",80)
			check(chapter.journal.has("bells"),"gate unlocked")
		await use_at(Vector2(chapter.exit_x,world.surface(chapter.exit_x)),"next" if i<9 else "finish")
	var saved := Journal.new(path)
	check(not chapter.journal.failed and saved.finished and saved.section==9 and saved.has("enemy2") and saved.shards>0,"save")
	var before := saved.shards
	saved.mark("enemy2",25)
	check(before==saved.shards,"unique rewards")
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix):
			DirAccess.remove_absolute(path+suffix)
	print("CHAPTER ",checks," FAILURES ",failures)
	quit(int(failures>0))

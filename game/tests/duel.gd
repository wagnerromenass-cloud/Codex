extends SceneTree

var world
var duel
var hero
var foe
var hud
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run_checks")

func check(result: bool, label: String) -> void:
	checks += 1
	if not result:
		failures += 1
		printerr("FAIL ",label)

func steps(count: int) -> void:
	for i in count:
		await physics_frame

func tap() -> void:
	Input.action_press("attack")
	await steps(2)
	Input.action_release("attack")
	await steps(2)

func setup_fight() -> void:
	world.restart_duel()
	await steps(12)
	foe.position.x = hero.position.x+77

func touch(id: int, key: String, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = id
	event.position = hud.actions[key]
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func weight_checks() -> void:
	await setup_fight()
	duel.impact(foe.position,"light")
	check(is_equal_approx(duel.freeze,0.05) and duel.shake==duel.SHAKE.light,"light weight")
	duel.impact(foe.position,"heavy")
	check(is_equal_approx(duel.freeze,0.12) and duel.shake==duel.SHAKE.heavy,"heavy weight")
	duel.impact(foe.position,"counter",true)
	check(is_equal_approx(duel.freeze,duel.HITSTOP_KILL) and duel.slowmo>0,"fatal weight")
	duel.calm()
	var x0: float = foe.position.x
	foe.hit(1,1,duel.SHOVE.heavy)
	check(is_equal_approx(foe.position.x-x0,duel.SHOVE.heavy*foe.SHOVE_NOW) and foe.drift>0,"shove")
	foe.deploy(2,Vector2(x0,foe.position.y),Vector2(50,1500))
	foe.hit(1,1,duel.SHOVE.heavy)
	check(is_equal_approx(foe.position.x-x0,duel.SHOVE.heavy*foe.SHOVE_NOW*foe.BOSS_RESIST),"boss resists")
	duel.fx = false
	duel.shake = 0
	duel.impact(foe.position,"heavy",true)
	duel.bleed(foe.position,10,1,foe.position.y)
	var drops := 0
	for life in duel.blood_life:
		drops += int(life>0)
	await steps(3)
	check(duel.shake==0 and duel.slowmo==0 and Engine.time_scale==1.0 and drops==0,"reduced effects")
	duel.fx = true
	world.restart_duel()
	await steps(4)

func posture_checks() -> void:
	var vitals = preload("res://combat/vitals.gd").new()
	vitals.poise = 50
	vitals.settle(1.0)
	check(vitals.poise==50,"posture holds")
	vitals.settle(1.0)
	check(is_equal_approx(vitals.poise,50-vitals.POISE_DECAY),"posture decays")
	await setup_fight()
	foe.change("rest")
	await tap()
	await steps(10)
	check(foe.stats.poise==duel.POSTURE.light and foe.phase!="stagger","posture rises")
	await setup_fight()
	foe.change("rest")
	foe.stats.poise = 95
	await tap()
	await steps(10)
	check(foe.phase=="stagger" and foe.stats.hp==79 and duel.can_execute(),"stagger")
	await steps(8)
	await tap()
	check(duel.action=="execute" and foe.phase=="executed","execute starts")
	duel.receive(1)
	check(duel.stats.hp==100,"execute invulnerable")
	await steps(30)
	check(foe.stats.hp==79-35 and foe.stats.poise==0 and foe.phase!="stagger","execute damage")
	await steps(60)
	check(Engine.time_scale==1.0 and duel.action=="free","execute ends")
	await setup_fight()
	foe.change("rest")
	duel.focus = duel.FOCUS_TIME
	await tap()
	await steps(10)
	check(foe.stats.hp==100-ceili(21*duel.FOCUS_BONUS) and duel.focus==0 and not duel.boost,"focus bonus")
	await setup_fight()
	foe.deploy(2,Vector2(hero.position.x+90,foe.position.y),Vector2(50,1500))
	check(not foe.unbalance(duel.PARRY_POSTURE) and foe.stats.poise==duel.PARRY_POSTURE,"parry posture")
	foe.stagger()
	await tap()
	await steps(30)
	check(foe.stats.hp==380-ceili(380*0.18),"boss execute")
	foe.stagger()
	foe.age = foe.STAGGER_TIME-0.01
	await steps(3)
	check(foe.phase!="stagger" and foe.stats.poise==0,"stagger ends")
	world.restart_duel()
	await steps(4)

func until(condition: Callable, limit := 600) -> bool:
	for i in limit:
		if condition.call():
			return true
		await steps(1)
	return condition.call()

func tactics_checks() -> void:
	var picker = preload("res://combat/tactics.gd").new()
	picker.reset(7)
	var triple := false
	var seen := {}
	for i in 300:
		var pick: String = picker.choose({"a":100.0,"b":1.0})
		var h: Array = picker.history
		triple = triple or (h.size()>=3 and h[-1]==h[-2] and h[-2]==h[-3])
	picker.reset(11)
	for i in 400:
		seen[picker.choose(foe.SOLDIER_WEIGHTS)] = true
	check(not triple and seen.size()==foe.SOLDIER_WEIGHTS.size(),"controlled random")
	await setup_fight()
	await steps(8)
	check(foe.pattern=="single" and not foe.unblockable,"first attack plain")
	# Sequência de três golpes.
	await setup_fight()
	foe.opened = true
	foe.begin_pattern("combo3")
	await until(func(): return foe.phase=="rest")
	check(duel.stats.hp==100-3*foe.SOLDIER_DAMAGE.combo,"combo three")
	# Golpe imbloqueável atravessa a guarda.
	await setup_fight()
	Input.action_press("guard")
	await steps(3)
	foe.opened = true
	foe.begin_pattern("unblockable")
	check(foe.unblockable and foe.warning>foe.SOLDIER_WARNING.single,"unblockable warning")
	await until(func(): return foe.phase=="rest")
	check(duel.stats.hp==100-foe.SOLDIER_DAMAGE.unblockable,"unblockable")
	Input.action_release("guard")
	# Finta: prepara, não golpeia e recua.
	await setup_fight()
	var x0: float = foe.position.x
	foe.opened = true
	foe.begin_pattern("feint")
	await until(func(): return foe.phase=="retreat")
	await steps(10)
	check(duel.stats.hp==100 and foe.position.x>x0,"feint")
	# Ataque atrasado tem preparação mais longa.
	await setup_fight()
	foe.opened = true
	foe.begin_pattern("delayed")
	await steps(50)
	check(foe.phase=="windup" and duel.stats.hp==100,"delayed")
	# Reações ao herói: hesita contra a guarda; pressiona sem fôlego.
	await setup_fight()
	foe.opened = true
	foe.tactics.reset(5)
	duel.begin("guard")
	var hesitated := 0
	var piercing := 0
	for i in 60:
		foe.plan_soldier(duel)
		hesitated += int(foe.phase=="hesitate")
		piercing += int(foe.unblockable)
	duel.begin("free")
	foe.pressured = true
	var feints := 0
	for i in 60:
		foe.plan_soldier(duel)
		feints += int(foe.pattern=="feint")
	check(hesitated>5 and piercing>3 and feints==0,"hero state")
	# Arqueiro: empurrão de perto e recuo.
	await setup_fight()
	foe.deploy(1,Vector2(hero.position.x+70,foe.position.y),Vector2(50,1500))
	foe.patrol = false
	x0 = foe.position.x
	await until(func(): return foe.phase=="retreat")
	await steps(12)
	check(duel.stats.hp==100-foe.ARCHER_SHOVE_DAMAGE and foe.position.x>x0+20,"archer shove")
	# Arqueiro: duas flechas seguidas.
	await setup_fight()
	foe.deploy(1,Vector2(hero.position.x+420,foe.position.y),Vector2(50,1500))
	foe.patrol = false
	foe.opened = true
	await until(func(): return foe.phase=="windup")
	foe.combo_left = 1
	await until(func(): return foe.phase=="rest")
	await until(func(): return foe.flight==Vector2.ZERO and foe.flight_b==Vector2.ZERO)
	check(duel.stats.hp==100-2*foe.ARROW_DAMAGE,"double arrow")
	# Mira prevendo o salto.
	foe.flight = Vector2.ZERO
	foe.flight_b = Vector2.ZERO
	foe.facing = -1
	foe.position.x = hero.position.x+420
	hero.velocity = Vector2.ZERO
	foe.shoot(hero)
	var still: float = foe.flight.y
	foe.flight = Vector2.ZERO
	hero.velocity = Vector2(0,-500)
	foe.shoot(hero)
	check(foe.flight.y<still,"archer lead")
	world.restart_duel()
	await steps(4)

func boss_fight(dx: float) -> void:
	await setup_fight()
	foe.deploy(2,Vector2(hero.position.x+dx,foe.position.y),Vector2(50,1500))
	foe.patrol = false

func boss_checks() -> void:
	var boss = foe.boss
	# Entrada: nome, câmera e invulnerabilidade curta.
	await boss_fight(350)
	await until(func(): return foe.phase=="intro")
	check(boss.introduced and foe.phase=="intro" and duel.audio.boss_stage==1,"boss intro")
	await until(func(): return foe.phase!="intro")
	check(foe.phase=="idle","intro ends")
	# Fase 1 alterna o pesado com golpes rápidos ou sequências de dois.
	foe.opened = true
	foe.heavy = true
	boss.plan(foe,duel)
	var quick: bool = not foe.heavy and foe.pattern in ["light","combo2"]
	boss.plan(foe,duel)
	check(quick and foe.pattern=="heavy","stage one rhythm")
	# Fase 2 abaixo de 60%: rugido invulnerável, mais rápida, onda e imbloqueável no repertório.
	await boss_fight(400)
	boss.introduced = true
	foe.stats.hp = 240
	foe.change("rest")
	foe.hit(20,1)
	var roaring: bool = boss.stage==2 and foe.phase=="roar" and foe.hit(30,1)==0
	await steps(2)
	check(roaring and duel.audio.boss_stage==2,"stage two roar")
	boss.begin(foe,"heavy")
	check(is_equal_approx(foe.warning,boss.HEAVY.warning*boss.HASTE[1]),"stage two haste")
	check(boss.WEIGHTS[1].has("wave") and boss.WEIGHTS[1].has("unblockable") and boss.WEIGHTS[2].has("leap") and boss.WEIGHTS[2].has("delayed"),"stage repertoire")
	# Onda de choque: atinge quem fica no chão; o salto evita.
	foe.change("rest")
	boss.launch_wave(foe)
	await until(func(): return boss.wave_left<=0 or duel.stats.hp<100,200)
	check(duel.stats.hp==100-boss.WAVE_DAMAGE,"shockwave")
	await boss_fight(400)
	boss.introduced = true
	foe.facing = -1
	foe.change("rest")
	boss.launch_wave(foe)
	Input.action_press("jump")
	await steps(2)
	Input.action_release("jump")
	await until(func(): return boss.wave_left<=0,200)
	check(duel.stats.hp==100,"jump shockwave")
	# Fase 3: salto esmagador com sombra; sair da marca evita.
	await boss_fight(300)
	boss.introduced = true
	boss.stage = 3
	boss.summoned = true
	boss.begin(foe,"leap")
	await until(func(): return foe.phase=="leap")
	check(is_equal_approx(boss.leap_to,hero.position.x),"leap shadow")
	await until(func(): return foe.phase=="rest")
	check(duel.stats.hp==100-boss.LEAP_DAMAGE and foe.position.x==boss.leap_to,"leap crush")
	await boss_fight(300)
	boss.introduced = true
	boss.stage = 3
	boss.summoned = true
	boss.begin(foe,"leap")
	await until(func(): return foe.phase=="leap")
	hero.position.x -= 200
	await until(func(): return foe.phase=="rest")
	check(duel.stats.hp==100,"leap avoided")
	boss.begin(foe,"leap")
	await until(func(): return foe.phase=="leap")
	await steps(8)
	var floor_y: float = boss.ground
	foe.change("rest")
	check(foe.position.y==floor_y,"leap interrupted lands")
	# Abaixo de 25%: chama um Soldado uma única vez; o herói pode feri-lo.
	await boss_fight(600)
	boss.introduced = true
	boss.stage = 2
	foe.stats.hp = 100
	foe.change("rest")
	foe.hit(10,1)
	check(boss.stage==3 and boss.summon_pending,"stage three")
	await until(func(): return foe.phase!="roar")
	var minion = duel.minion
	check(minion.visible and minion.kind==foe.SOLDIER and minion.stats.hp==100 and boss.summoned and not boss.summon_pending,"summon")
	minion.position.x = hero.position.x+77
	minion.change("rest")
	foe.position.x = hero.position.x+900
	await tap()
	await steps(10)
	check(minion.stats.hp==79,"hit summoned")
	# Morte do chefe: câmera lenta longa, clarão, título; o Soldado cai junto.
	await until(func(): return duel.action=="free")
	await steps(2)
	foe.position.x = hero.position.x+80
	foe.stats.hp = 5
	foe.change("rest")
	Input.action_press("attack")
	await steps(2)
	Input.action_release("attack")
	await until(func(): return foe.phase=="dead",30)
	check(foe.phase=="dead" and duel.victory_time>0 and duel.white_time>0,"boss death")
	await steps(16)
	check(Engine.time_scale==duel.BOSS_SLOWMO_SCALE and minion.stats.hp==0,"boss death slow motion")
	await steps(120)
	check(Engine.time_scale==1.0 and not minion.visible and duel.audio.boss_stage==1,"boss death ends")
	world.restart_duel()
	await steps(4)

func run_checks() -> void:
	root.size = Vector2i(1280,720)
	world = load("res://lab/course.tscn").instantiate()
	root.add_child(world)
	hero = world.get_node("Player")
	duel = world.get_node("Duel")
	foe = duel.foe
	hud = world.get_node("HUD")
	await setup_fight()
	await steps(8)
	check(foe.phase=="windup" and duel.stats.hp==100,"warning")
	await steps(48)
	check(duel.stats.hp==74 and foe.phase=="rest","one strike")
	await setup_fight()
	await tap()
	await steps(10)
	check(foe.stats.hp==79 and duel.stats.stamina==87,"light once")
	await tap()
	await steps(14)
	check(foe.stats.hp==50 and duel.stats.stamina==72,"follow")
	await setup_fight()
	Input.action_press("attack")
	await steps(36)
	check(foe.stats.hp==54 and duel.stats.stamina==68,"charged")
	await steps(37)
	check(foe.stats.hp==54,"no auto repeat")
	Input.action_release("attack")
	await setup_fight()
	touch(2,"guard",true)
	await steps(45)
	check(duel.stats.hp==97 and duel.stats.stamina==78,"guard touch")
	duel.receive(1)
	check(duel.stats.hp==71 and duel.action=="hurt","rear hit")
	touch(2,"guard",false)
	await setup_fight()
	duel.stats.stamina=7
	Input.action_press("guard")
	await steps(45)
	check(duel.stats.hp==74 and duel.stats.stamina==0,"guard break")
	Input.action_release("guard")
	await setup_fight()
	duel.stats.stamina=5
	await tap()
	check(duel.action=="free" and foe.stats.hp==100,"insufficient")
	await steps(8)
	check(duel.stats.stamina>5,"regen")
	await setup_fight()
	touch(3,"dodge",true)
	await steps(3)
	touch(3,"dodge",false)
	duel.receive(-1)
	check(duel.stats.hp==100 and hero.position.x>340 and duel.stats.stamina==76,"dodge")
	check(duel.focus>0 and duel.slowmo>0 and not duel.zooming(),"perfect dodge")
	await steps(30)
	duel.receive(-1)
	check(duel.stats.hp==74,"end invulnerability")
	await setup_fight()
	touch(4,"attack",true)
	await steps(4)
	check(duel.action=="charge","touch charge")
	hud.toggle_pause()
	check(duel.action=="free" and not Input.is_action_pressed("attack"),"cancel pause")
	hud.toggle_pause()
	await steps(3)
	check(foe.stats.hp==100,"no ghost attack")
	await setup_fight()
	foe.stats.hp=15
	await tap()
	await steps(20)
	check(foe.phase=="dead" and foe.stats.hp==0,"kill")
	check(Engine.time_scale==duel.SLOWMO_SCALE and duel.zooming(),"kill slow motion")
	var drops := 0
	for life in duel.blood_life:
		drops += int(life>0)
	check(drops>=duel.BLOOD.light and duel.blood_life.size()==duel.BLOOD_POOL,"blood pool")
	await steps(90)
	check(duel.stats.hp==100 and foe.phase=="dead","no posthumous hit")
	check(Engine.time_scale==1.0 and not duel.zooming(),"slow motion ends")
	await weight_checks()
	await posture_checks()
	await tactics_checks()
	await boss_checks()
	await setup_fight()
	duel.stats.hp=1
	await steps(45)
	check(duel.action=="dead" and duel.stats.hp==0,"death")
	await steps(88)
	check(duel.stats.hp==100 and foe.stats.hp==100 and hero.position.x==340,"retry")
	foe.position.x = 790
	await tap()
	await steps(12)
	check(foe.stats.hp==100,"out of range")
	await setup_fight()
	touch(4,"attack",true)
	await steps(2)
	touch(4,"attack",false)
	await steps(10)
	check(foe.stats.hp==79,"touch attack")
	await setup_fight()
	hero.facing=-1
	await tap()
	await steps(12)
	check(foe.stats.hp==100,"behind player")
	await setup_fight()
	duel.stats.stamina=9
	Input.action_press("dodge")
	await steps(3)
	Input.action_release("dodge")
	check(duel.action=="free","dodge denied")
	print("COMBAT ",checks," FAILURES ",failures)
	quit(int(failures>0))

extends Node2D

# A ponta da espada é a origem da arena. Cada rodada termina com uma única abertura.
const MARKS := [Vector2(220,-65), Vector2(35,-83), Vector2(211,-451), Vector2(346,-579)]
const HINTS := ["Ataque o tornozelo","Ataque a lâmina","Suba e golpeie a mão","Salte e ataque a cabeça"]
const WIND := [1.48,2.12,2.72,2.86]
const OPEN := [2.0,1.65,3.35,2.55]
const STEPS := [Vector2(-138,-112),Vector2(14,-224),Vector2(166,-336)]
const RADIUS := 128.0
var boss
var stage := 0
var spent := false
var wave_hit := false
var bolt_x := 0.0
var stairs: Node2D
var damaged_at := -10.0

func reset() -> void:
	if is_instance_valid(stairs):
		stairs.queue_free()
		stairs = null
	stage = 0
	spent = false

func begin() -> void:
	stage = MARKS.size()-boss.left
	spent = false
	wave_hit = false
	damaged_at = -10
	boss.target = Vector2(boss.c.exit_x-540,boss.c.world.surface(boss.c.exit_x))
	boss.link.bounds = Rect2(-45,-43,90,86)
	bolt_x = boss.c.hero.position.x
	if stage>=2 and not stairs:
		stairs = Node2D.new()
		add_child(stairs)
		stairs.draw.connect(paint_steps)
		for step in STEPS:
			var rect := Rect2(boss.target+step-Vector2(71,0),Vector2(142,20))
			boss.c.world.solid(rect,true,stairs)

func paint_steps() -> void:
	for step in STEPS:
		var p: Vector2 = boss.target+step
		stairs.draw_texture_rect_region(boss.c.world.STONE,Rect2(p-Vector2(71,3),Vector2(142,29)),Rect2(128,861,284,61))
		stairs.draw_line(p-Vector2(70,1),p+Vector2(70,-1),Color("ffda85"),3)
		for side in [-1,1]:
			stairs.draw_line(p+Vector2(side*55,23),p+Vector2(side*44,32),Color("cf9952"),4)

func mark() -> Vector2:
	return boss.target+MARKS[stage]

func time() -> float:
	return boss.age-WIND[stage]

func exposed() -> bool:
	return boss.active and not spent and time()>=0 and time()<OPEN[stage]

func remaining() -> float:
	return clampf(1-time()/OPEN[stage],0,1)

func wave() -> bool:
	return stage in [1,3]

func front() -> float:
	return boss.target.x+460-(time()+1.04)*595

func hint() -> String:
	if exposed():
		return HINTS[stage]
	if time()>=0:
		return "Prepare-se para o próximo golpe"
	if stage==3 and boss.age<1.20:
		return "Raio • saia da faixa azul"
	if wave() and time()< -0.34:
		return "Salte a onda de pedra"
	if stage==2:
		return "Golpe duplo • suba nas pedras"
	return "Saia da marca da espada"

func lift() -> float:
	var t := time()
	var up := 0.5+0.5*smoothstep(0,WIND[stage]-0.45,boss.age)
	if stage==2:
		var first := t+1.25
		if first<0:
			return (0.5+0.35*smoothstep(0,0.91,boss.age))*(1-smoothstep(-0.38,0,first))
		up = smoothstep(0.14,0.79,first)
	return up*(1-smoothstep(-0.39,0,t))+0.5*smoothstep(OPEN[stage],OPEN[stage]+0.5,t)

func damage(amount: int) -> void:
	if boss.age-damaged_at>0.45:
		damaged_at = boss.age
		boss.c.duel.receive(0,amount,true)

func slam() -> void:
	var c = boss.c
	c.peril.tremor = 0.36
	c.duel.audio.cue("thunder")
	var offset: Vector2 = c.hero.position-boss.target
	if absf(offset.x)<RADIUS and offset.y>=-200:
		damage(42)

func tick(dt: float) -> void:
	var c = boss.c
	var duel = c.duel
	var hero = c.hero
	var t := time()
	if stage==3:
		if boss.age<0.35:
			bolt_x = hero.position.x
		if boss.age>=1.04 and boss.age-dt<1.04:
			duel.audio.cue("thunder")
			if absf(hero.position.x-bolt_x)<68:
				damage(32)
	if wave() and t>=-1.04 and t<0.94 and not wave_hit:
		if absf(hero.position.x-front())<43 and hero.position.y>boss.target.y-53:
			wave_hit = true
			damage(26)
	if stage==2 and t>=-1.25 and t-dt< -1.25:
		slam()
	if t>=0 and not boss.contact:
		boss.contact = true
		slam()
	if exposed() and duel.DAMAGE.has(duel.action):
		var window: float = duel.age-duel.STARTUP[duel.action]
		if window>=0 and window<0.14 and duel.blade.strike(hero.position,duel.direction,duel.reach(),mark(),boss.link):
			spent = true
			boss.age = maxf(boss.age,WIND[stage]+OPEN[stage]-0.52)
			duel.impact(mark())
			boss.art.snap_link()
			boss.left -= 1
			if boss.left==0:
				c.reward("bells",20,"Rei de Pedra derrotado!")
				duel.notice_time = 3
				duel.audio.roar(2)
				boss.clear(true)
				return
	if t>=OPEN[stage]+0.5:
		boss.begin()

func effects(layer: Node2D) -> void:
	var t := time()
	if stage==3 and boss.age<1.28:
		var base := Vector2(bolt_x,boss.target.y)
		var flash: bool = boss.age>=1.04
		layer.draw_rect(Rect2(base-Vector2(68,810),Vector2(136,810)),Color(0.3,0.75,1,0.5 if flash else 0.16))
		for side in [-1,1]:
			var edge := base+Vector2(side*68,0)
			layer.draw_line(edge,edge-Vector2(0,800),Color("81d9ff"),3)
		if flash:
			for i in 22:
				var p := base+Vector2(30*sin(i*4.0),-36*i)
				layer.draw_line(p,base+Vector2(30*sin((i+1)*4.0),-36*(i+1)),Color.WHITE,7)
	if wave() and t>=-1.04 and t<0.94:
		for i in 9:
			var a := Vector2(front()+i*13,boss.target.y)
			var height := (54-i*5)*(0.91+0.09*cos(i+boss.age*18))
			layer.draw_colored_polygon(PackedVector2Array([a-Vector2(14,0),a-Vector2(14,height),a+Vector2(12,0)]),Color("ff984c"))
			layer.draw_line(a-Vector2(14,height),a+Vector2(10,0),Color("ffeab4"),3)
	var since := t+1.25 if stage==2 and t< -0.65 else t
	if since>=0 and since<0.4 and boss.c.duel.fx:
		for i in 24:
			var p: Vector2 = boss.target+Vector2((i-12)*52*since,-(200+i%5*58)*since+790*since*since)
			if p.y<boss.target.y:
				layer.draw_circle(p,3+i%5,Color(1,0.72,0.36,1-since/0.4))

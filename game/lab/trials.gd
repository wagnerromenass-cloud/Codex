extends Node2D

const Stone := preload("res://lab/crossing_stone.gd")
var stones := []
var beast := preload("res://lab/ambush.gd").new()
var count := 0
var chapter
var clock := 0.0
var hint := ""
var bank := 0.0
var in_span := -1
var embers := PackedVector2Array()
var collected := 0
var seconds := 0.0
var limit := 0.0

func setup(owner_chapter) -> void:
	chapter = owner_chapter
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for row in chapter.route.stones:
		var stone := Stone.new()
		stone.setup(row)
		stones.append(stone)
		add_child(stone)
	# Algumas travessias oferecem uma corrida opcional pela linha baixa.
	var side: int = [1,0,-1,0,1,-1,0,1,0,1][chapter.journal.section]
	if side>=0:
		var path: Array = chapter.route.spans[side]
		embers.append(path.front()-Vector2(0,58))
		embers.append(path[floori(path.size()/2.0)]-Vector2(0,95))
		embers.append(path.back()-Vector2(0,58))
		limit = 1.24*(path.size()-1)+1.3
	add_child(beast)
	beast.z_index = 2

func reset() -> void:
	count = 0
	collected = 0
	seconds = 0
	for i in 3:
		if chapter.journal.has("wing%d"%i):
			count += 1
	chapter.duel.ward = count==3
	var asleep: bool = chapter.journal.section in [0,2,3,5,6,8,9] and not chapter.journal.has("gargoyle")
	beast.reset(chapter.route.secret-Vector2(0,111),asleep)
	hint = ""
	in_span = -1

func advance(dt: float) -> void:
	clock += dt
	var hero: CharacterBody2D = chapter.hero
	var route = chapter.route
	var duel = chapter.duel
	hint = ""
	var crossing := -1
	for i in 2:
		var left: float = route.floors[i].end.x
		var right: float = route.floors[i+1].position.x
		if hero.position.x>left and hero.position.x<right:
			crossing = i
			if in_span!=i:
				bank = left-50 if hero.position.x<(left+right)/2 else right+50
	in_span = crossing
	for stone in stones:
		stone.advance(dt,hero,duel,clock)
		if absf(hero.position.x-stone.home.x)>182 or absf(hero.position.y-stone.home.y)>148:
			continue
		match stone.kind:
			"T":
				if stone.petal>0:
					hint = "Espinheiro  •  Aguarde fechar"
			"C":
				if stone.timer<stone.BREAK_AFTER:
					hint = "Pedra frágil  •  Salte de novo"
			"V","H":
				if chapter.journal.section<2:
					hint = "Use o movimento da pedra"
	if duel.action=="dead":
		return
	beast.advance(dt,chapter)
	if duel.action=="dead":
		return
	race(dt,hero.position-Vector2(0,56))
	for i in 3:
		var at: Vector2 = route.crests[i]
		var key := "wing%d"%i
		if chapter.journal.has(key) or (hero.position-Vector2(0,56)).distance_to(at)>55:
			continue
		count += 1
		duel.stats.hp = mini(100,duel.stats.hp+12)
		duel.ward = count==3
		chapter.reward(key,12 if count==3 else 3,"Escudo de jade  •  1 proteção" if count==3 else "Asa de jade  %d/3  •  +12 vida"%count)
		duel.notice_time = 1.8
	queue_redraw()

func race(dt: float, center: Vector2) -> void:
	if embers.is_empty() or chapter.journal.has("embers"):
		return
	if collected>0:
		seconds -= dt
		if seconds<=0 or in_span<0:
			collected = 0
			seconds = 0
			return
	if center.distance_to(embers[collected])>=83:
		return
	if collected==0:
		seconds = limit
	collected += 1
	chapter.duel.stats.stamina = 100
	if collected==3:
		seconds = 0
		chapter.duel.flasks = mini(4,chapter.duel.flasks+1)
		chapter.reward("embers",15,"Corrida concluída  •  +15 e cura")
		chapter.duel.notice_time = 1.7
	else:
		chapter.duel.audio.play("relic")

func _draw() -> void:
	if not chapter:
		return
	if not chapter.journal.has("embers"):
		for i in range(collected,embers.size()):
			var p := embers[i]+Vector2(0,sin(clock*4+i)*6)
			var light := 1.0 if i==collected else 0.42
			draw_circle(p,30,Color(1,0.48,0.03,0.18*light))
			draw_arc(p,25,clock*2,clock*2+TAU*0.8,33,Color(1,0.76,0.36,light),2,true)
			draw_texture_rect_region(chapter.RELICS,Rect2(p-Vector2(10,18),Vector2(20,36)),chapter.FIGURES[3],Color(1,1,1,light))
	for i in 3:
		if chapter.journal.has("wing%d"%i):
			continue
		var at: Vector2 = chapter.route.crests[i]
		if absf(chapter.hero.position.x-at.x)>1300:
			continue
		var pulse := sin(clock*3+i)
		at.y += pulse*5
		for r in 4:
			draw_circle(at,16+r*10,Color(0.11,1,0.79,0.08+pulse*0.02))
		draw_texture_rect_region(Stone.ATLAS,Rect2(at-Vector2(36,29),Vector2(72,58)),Stone.TILES[2])

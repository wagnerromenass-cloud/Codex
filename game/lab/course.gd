extends Node2D

# PLACEHOLDER — percurso provisório. As coordenadas são o topo das superfícies.
const GROUND := [
	Rect2(0,560,1590,400), Rect2(1590,534,340,420), Rect2(1930,560,340,400),
	Rect2(2460,560,750,400), Rect2(3210,466,170,500), Rect2(3380,560,510,400),
	Rect2(4070,560,1050,400)]
const LEDGES := [Rect2(850,445,245,24), Rect2(1180,345,230,24),
	Rect2(1500,248,285,24), Rect2(2690,445,250,24), Rect2(3550,365,230,24)]
@export var campaign := false
@export var save_path := "user://capitulo-1.json"
var chapter
var practice
var floor_tiles := GROUND
var platforms := LEDGES
var terrain := Node2D.new()
var checkpoint := Vector2(340,550)

func _ready() -> void:
	solid(Rect2(-60,-600,60,1500), false,self)
	if not campaign:
		solid(Rect2(5120,-600,60,1500), false,self)
	add_child(terrain)
	if campaign:
		chapter = preload("res://lab/chapter.gd").new()
		add_child(chapter)
		chapter.start(save_path)
	else:
		rebuild(GROUND,LEDGES,[210,2214,2516,3834,4126])

func rebuild(ground: Array, ledges: Array, flames: Array) -> void:
	for child in terrain.get_children():
		terrain.remove_child(child)
		child.queue_free()
	if campaign:
		var edge: float = ground.back().end.x
		$Camera.limit_right = int(edge)
		solid(Rect2(edge,-600,60,1500),false,terrain)
	floor_tiles = ground
	platforms = ledges
	var masonry := preload("res://lab/masonry.gd").new()
	masonry.z_index = -3
	terrain.add_child(masonry)
	for x in flames:
		var brazier := preload("res://lab/brazier.gd").new()
		brazier.position = Vector2(x,surface(x))
		brazier.z_index = -1
		terrain.add_child(brazier)
		brazier.set_fx($Duel.fx)
	for rect in ground:
		solid(rect, false,terrain)
	for rect in ledges:
		solid(rect, true,terrain)
	queue_redraw()

func surface(x: float) -> float:
	for rect in floor_tiles:
		if rect.position.x <= x and rect.end.x > x:
			return rect.position.y
	return 560

func solid(rect: Rect2, ledge: bool, holder: Node) -> void:
	var body := StaticBody2D.new()
	body.position = rect.get_center()
	body.collision_layer = 4 if ledge else 1
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = rect.size
	shape.one_way_collision = ledge
	body.add_child(shape)
	holder.add_child(body)

func _physics_process(_dt: float) -> void:
	if campaign:
		chapter.tick(_dt)
		return
	if $Player.is_on_floor() and $Player.position.y > 530:
		var x: float = $Player.position.x
		if x > 2550 and x < 3100:
			checkpoint = Vector2(2600,550)
		elif x < 2150:
			checkpoint = Vector2(340,550)
	if $Player.position.y > 890:
		$Player.respawn(checkpoint)
		$Camera.snap()

const STONE := preload("res://art/ruins.png")

func _draw() -> void:
	for rect in floor_tiles + platforms:
		var ledge: bool = rect.size.y < 30
		var count := ceili(rect.size.x/780)
		var width: float = rect.size.x/count
		for i in count:
			var x: float = rect.position.x+i*width
			var h := 26 if ledge else 74
			var source := Rect2(40+int(x)%445 if ledge else 42,861,minf(1440,width*2),56 if ledge else 136)
			draw_texture_rect_region(STONE,Rect2(x,rect.position.y-3,width,h),source)
			if not ledge:
				draw_rect(Rect2(x,rect.position.y+69,width,540),Color("070b13"))
				for row in 8:
					var shade := maxf(0.14,0.58-row*0.15)
					draw_texture_rect_region(STONE,Rect2(x,rect.position.y+66+row*53,width,54),
						Rect2(43+(row%2)*30,895,1410,98),Color(shade,shade,shade*1.2))
		if ledge:
			draw_line(rect.position,rect.position+Vector2(rect.size.x,0),Color("ebc698c0"),1.5)

func restart_duel() -> void:
	if practice:
		practice.start_round(chapter)
		return
	if campaign:
		chapter.revive()
		return
	checkpoint = Vector2(340,550)
	$Duel.reset()
	$Player.respawn(checkpoint)
	$Camera.snap()

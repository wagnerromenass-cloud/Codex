extends Node2D

# PLACEHOLDER — percurso provisório. As coordenadas são o topo das superfícies.
const GROUND := [
	Rect2(0,560,1590,400), Rect2(1590,534,340,420), Rect2(1930,560,340,400),
	Rect2(2460,560,750,400), Rect2(3210,466,170,500), Rect2(3380,560,510,400),
	Rect2(4070,560,1050,400)]
const LEDGES := [Rect2(850,445,245,24), Rect2(1180,345,230,24),
	Rect2(1500,248,285,24), Rect2(2690,445,250,24), Rect2(3550,365,230,24)]
var checkpoint := Vector2(340,550)

func _ready() -> void:
	for rect in GROUND:
		solid(rect, false)
	for rect in LEDGES:
		solid(rect, true)
	solid(Rect2(-60,-600,60,1500), false)
	solid(Rect2(5120,-600,60,1500), false)

func solid(rect: Rect2, ledge: bool) -> void:
	var body := StaticBody2D.new()
	body.position = rect.get_center()
	body.collision_layer = 4 if ledge else 1
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = rect.size
	shape.one_way_collision = ledge
	body.add_child(shape)
	add_child(body)

func _physics_process(_dt: float) -> void:
	if $Player.is_on_floor() and $Player.position.y > 530:
		var x: float = $Player.position.x
		if x > 2550 and x < 3100:
			checkpoint = Vector2(2600,550)
		elif x < 2150:
			checkpoint = Vector2(340,550)
	if $Player.position.y > 890:
		$Player.respawn(checkpoint)
		$Camera.snap()

func _draw() -> void:
	for rect in GROUND + LEDGES:
		draw_rect(rect, Color("151d29"))
		draw_rect(Rect2(rect.position,Vector2(rect.size.x,10)), Color("59616a"))
		draw_line(rect.position,rect.position + Vector2(rect.size.x,0),Color("efc68d"),3)
		for x in range(rect.position.x + 24, rect.end.x, 75):
			draw_line(Vector2(x,rect.position.y+10),Vector2(x-8,rect.position.y+24),Color("303744"),2)
		if rect.size.y > 30:
			for row in 6:
				var y: float = rect.position.y+28+row*44
				draw_rect(Rect2(rect.position.x,y,rect.size.x,2),Color("0d131f"))
				for x in range(int(rect.position.x)+20+(row%2)*53,int(rect.end.x)-10,108):
					draw_line(Vector2(x,y),Vector2(x-5,y+44),Color("0d131f"),3)
		for x in range(int(rect.position.x)+10,int(rect.end.x)-10,19):
			var tuft := Vector2(x,rect.position.y-2)
			draw_line(tuft,tuft+Vector2(5,-4-abs(sin(x))*9),Color("535539"),2,true)
			draw_line(tuft,tuft+Vector2(-4,-6),Color("86805a"),2,true)
	for x in [2200,2530,3820,4140,4930]:
		draw_line(Vector2(x,560),Vector2(x,460),Color("d9ae77"),3)
		draw_colored_polygon(PackedVector2Array([Vector2(x,460),Vector2(x+42,473),Vector2(x,491)]),Color("b93939"))

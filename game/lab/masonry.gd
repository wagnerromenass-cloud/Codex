extends Node2D

# Suportes ao fundo, separados da superfície colidível.
const STONE := preload("res://art/ruins.png")
const SHAFT := Rect2(523,357,115,299)
const BASE := Rect2(489,654,192,84)

func _draw() -> void:
	var world := get_parent().get_parent()
	var floors: Array = world.floor_tiles
	for i in range(1,floors.size()):
		var left: Rect2 = floors[i-1]
		var right: Rect2 = floors[i]
		if right.position.x <= left.end.x:
			continue
		var start := minf(left.position.y,right.position.y)-18
		var l := left.end.x-2
		var r := right.position.x+2
		var shade := Color("060912fa")
		draw_polygon(PackedVector2Array([Vector2(l,start),Vector2(r,start),
			Vector2(r,start+200),Vector2(l,start+200)]),PackedColorArray([Color.TRANSPARENT,Color.TRANSPARENT,shade,shade]))
		draw_rect(Rect2(l,start+200,r-l,500),shade)
		for j in 7:
			var w := 11.0+4*(j%3)
			var tint := Color("2e3445") if j>2 else Color("5d5e6a")
			draw_texture_rect_region(STONE,Rect2(l-10,left.position.y+12+j*50,w,51),Rect2(83+j*72,894,89,99),tint)
			draw_texture_rect_region(STONE,Rect2(r-w+10,right.position.y+12+j*50,w,51),Rect2(760+j*53,893,90,99),tint)
	for shelf in world.platforms:
		var x: float = shelf.get_center().x
		var y: float = shelf.position.y+15
		var width: float = shelf.size.x
		var foot := 1000.0
		for tile in floors:
			if tile.position.x<=x and tile.end.x>x:
				foot = tile.position.y+3.0
		var column := minf(width*0.36,74.0)
		var tint := Color("76798a")
		if foot-y>40:
			draw_texture_rect_region(STONE,Rect2(x-column/2,y,column,foot-y),SHAFT,tint)
			draw_texture_rect_region(STONE,Rect2(x-column*0.79,foot-32,column*1.58,32),BASE,tint)
		draw_texture_rect_region(STONE,Rect2(x-width*0.41,y-3,width*0.82,28),BASE,Color("aba298"))

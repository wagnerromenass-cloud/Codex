extends Node2D

# Planos do caminho em coordenadas do mundo. Os elementos narrativos ficam atrás da ação.
const ART := preload("res://art/remnants.png")
const FOOT := [416,416,416,386,400,381,407,376,381]
const VIEWS := [
	[[0,85,480],[1,1165,330],[3,1590,264],[6,2950,246],[2,3490,295],[0,4690,380]],
	[[4,350,236],[6,1200,296],[3,1800,295],[7,2780,220],[6,3440,440],[4,4580,250]],
	[[6,368,384],[7,1120,304],[4,1980,191],[1,2810,302],[3,3500,218],[2,4650,330]],
	[[4,340,215],[3,1110,386],[6,1810,415],[7,2780,280],[4,3550,288],[0,4670,394]],
	[[7,432,371],[4,1100,255],[3,1780,316],[6,2810,325],[2,3470,304],[4,4630,225]],
	[[7,490,347],[6,1190,352],[2,1850,282],[6,2740,294],[7,3490,340],[2,4570,263]],
	[[2,425,294],[6,1120,343],[7,1830,277],[2,2820,271],[6,3510,315],[7,4470,416]],
	[[0,180,540],[2,1170,292],[6,1860,424],[0,2750,417],[1,3590,358],[2,4700,366]],
	[[2,308,383],[1,1150,275],[0,1820,385],[7,2790,276],[6,3580,436],[0,4580,400]],
	[[3,347,264],[4,1210,215],[7,1940,388],[4,2750,224],[2,3330,350],[2,4650,350]]]
var details := Node2D.new()
var section := 0
var zone := 0
var terrain

func setup(index: int, route) -> void:
	section = index
	zone = route.zone
	terrain = route
	z_index = -4
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(details)
	details.z_index = 7
	details.draw.connect(draw_foreground)
	queue_redraw()

func paint(layer: Node2D, item: int, pos: Vector2, width: float, tint: Color) -> void:
	var bottom: int = FOOT[item]
	var src := Rect2(item%3*418+3,floori(item/3.0)*418+3,412,bottom-3)
	var height := width*src.size.y/src.size.x
	layer.draw_texture_rect_region(ART,Rect2(pos.x-width/2,pos.y-height,width,height),src,tint)

func _draw() -> void:
	for prop in VIEWS[section]:
		var x: float = terrain.map_x(prop[1])
		var base := 560.0
		for tile in terrain.floors:
			if tile.position.x<=x and x<tile.end.x:
				base = tile.position.y
		var tint := Color(["b7bfc9","788aa7","c28773","5a7b96","819abc","ad795d"][zone])
		paint(self,prop[0],Vector2(x,base+8),prop[2],tint)
	for tile in terrain.floors:
		for i in range(0,int(tile.size.x)-80,149):
			var x: float = tile.position.x+70+i
			var width := 85.0+fposmod(i*83+section*47,124)
			paint(self,5 if (i+section)%4==0 else 8,Vector2(x,tile.position.y+8),width,Color("868694"))

func draw_foreground() -> void:
	# Silhuetas próximas da câmera. Não ultrapassar a linha de contato dos pés.
	for tile in terrain.floors:
		for i in range(0,int(tile.size.x)-225,308):
			var item := 5 if (section+floori(i/308.0))%3==0 else 8
			var x: float = tile.position.x+i+134
			paint(details,item,Vector2(x,tile.position.y+96),198,Color("48516a"))
	for tile in terrain.ledges:
		if tile.size.x>160:
			paint(details,8,Vector2(tile.position.x+38,tile.position.y+28),59,Color("aa9987"))

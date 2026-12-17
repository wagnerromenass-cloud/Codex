extends RefCounted

# Cada linha descreve uma seção, com duas travessias e três arenas de piso plano.
# Área, percurso, alturas, larguras dos vãos, oponentes, arena do selo, espinhos.
const NAMES := ["Refúgio inicial","Ponte destruída","Pátio antigo","Passagem sombria","Santuário","Portão do Colosso"]
const PATHS := [
	[0,"O Despertar das Ruínas",[560,560,560],[0,115],[-1,0,0],0,[]],
	[1,"Aqueduto partido",[560,510,560],[170,220],[0,1,0],1,[1690]],
	[1,"Arcos suspensos",[490,560,475],[245,165],[1,0,1],2,[1220,2800]],
	[2,"Praça dos estandartes",[560,460,540],[110,155],[0,0,1],1,[1750,3340]],
	[2,"Tribuna caída",[535,560,560],[210,90],[1,0,0],0,[1130,2810,4600]],
	[3,"Poço das vozes",[500,560,520],[220,230],[0,1,1],2,[1700,3360]],
	[3,"Galeria submersa",[560,490,420],[165,170],[1,0,0],1,[1160,2780,4560]],
	[4,"Vigília",[540,540,480],[135,185],[0,0,1],0,[1690,3390]],
	[4,"Altar do crepúsculo",[480,560,550],[270,250],[1,1,0],2,[1170,2820]],
	[5,"A última guarda",[550,510,510],[150,0],[0,1,2],1,[1700]]]
const LANES := [Vector2(600,1080),Vector2(1890,2570),Vector2(3530,4460)]
const CENTERS := [755,2220,3940]
# (deslocamento horizontal, altura acima da arena). Uma rota de selo por trecho.
const ASCENTS := [
	[Vector2(-258,94),Vector2(-36,190),Vector2(191,296)],
	[Vector2(-215,100),Vector2(0,205),Vector2(-198,321),Vector2(20,414)],
	[Vector2(268,112),Vector2(33,190),Vector2(-213,274)],
	[Vector2(-238,107),Vector2(-15,208),Vector2(206,323),Vector2(-20,423)],
	[Vector2(251,86),Vector2(26,172),Vector2(245,273)],
	[Vector2(-259,102),Vector2(-56,218),Vector2(-275,317),Vector2(-49,431)],
	[Vector2(235,113),Vector2(20,216),Vector2(-212,328)],
	[Vector2(-230,80),Vector2(-5,165),Vector2(229,253)],
	[Vector2(275,114),Vector2(54,215),Vector2(-176,311),Vector2(45,421)],
	[Vector2(-244,116),Vector2(-30,232),Vector2(196,342)]]
var ascent := PackedVector2Array()
var zone: int
var title: String
var floors := []
var ledges := []
var traps := []
var foes: Array
var seal: Vector2
var chest: Vector2
var secret: Vector2
var fragments := []

func _init(index: int) -> void:
	var data: Array = PATHS[index]
	zone = data[0]
	title = data[1]
	foes = data[4]
	var heights: Array = data[2]
	var left := 0.0
	var loot_lane: int = (data[5]+1)%3
	if zone == 5:
		loot_lane = 0
	for i in 3:
		var y: float = heights[i]
		var right: int = [1330,3000,5120][i]
		floors.append(Rect2(left,y,right-left,620))
		if i<2:
			var gap: int = data[3][i]
			left = right + gap
			if gap > 0:
				# Ponte alta opcional e pedra intermediária para vãos ascendentes.
				ledges.append(Rect2(right-165,y-98,175,22))
				ledges.append(Rect2(right+gap-50,heights[i+1]-70,169,22))
				if gap >= 180:
					ledges.append(Rect2(right+gap*0.5-43,y-20,86,22))
		if i != data[5] and i != loot_lane:
			continue
		var x: float = CENTERS[i]+(52 if i==0 else 0)
		var sign_x := 1 if (i+index)%2 == 0 else -1
		if i==data[5]:
			for point in ASCENTS[index]:
				var top := Vector2(x+point.x,y-point.y)
				ascent.append(top)
				var width := 228 if ascent.size()==ASCENTS[index].size() else 182+(index%3)*12
				ledges.append(Rect2(top.x-width/2.0,top.y,width,22))
			seal = ascent[-1]
		else:
			# A trilha secundária tem uma varanda larga e um salto de retorno.
			var height := 96+index%3*8
			ledges.append(Rect2(x-sign_x*218-87,y-height,174,22))
			ledges.append(Rect2(x-135,y-height*2,270,22))
			chest = Vector2(x+225*sign_x,y-height*3)
			ledges.append(Rect2(chest.x-94,chest.y,188,22))
			secret = Vector2(x-106*sign_x,y-height*3-85)
			ledges.append(Rect2(secret.x-115,secret.y,230,22))
			fragments.append(Vector2(x,y-height*2-40))
	for x in data[6]:
		var h: float = heights[0 if x<1330 else (1 if x<3000 else 2)]
		traps.append(Vector2(x,h))
	fragments.append(Vector2(565,heights[0]-44))
	fragments.append(Vector2(4680,heights[2]-44))

const WHISPERS := [
	"Do alto da torre vem o bater de asas.",
	"A ponte estala a cada trovão.",
	"Uma corda de arco range entre as pedras.",
	"Fogo sobre as muralhas. O cerco começou.",
	"O vento carrega cinzas da muralha.",
	"A água esconde as fissuras no chão.",
	"Um brilho no chão anuncia os espinhos.",
	"A estátua esconde uma passagem.",
	"Além do altar, o céu está em chamas.",
	"Algo pesado se move diante do portão."]

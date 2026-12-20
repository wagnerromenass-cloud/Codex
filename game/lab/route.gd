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
# Cada vão tem um traçado de pedras, a elevação em relação à linha entre margens
# e a pedra que dá acesso ao desvio superior. P = pilar, V = elevador, H = balsa,
# C = pedra frágil, T = espinheiro. A ordem também permite atravessar de volta.
const CROSSINGS := [
	[["PPTP", [24,72,35,0],1], ["PCVPP",[0,44,46,55,15],2]],
	[["PVPTP",[32,48,62,8,-12],1], ["PHPCVP",[10,26,36,15,0,10],3]],
	[["PCPHTP",[48,105,62,38,8,35],2], ["PVPCCPP",[5,16,45,96,74,21,0],1]],
	[["PTPCP",[18,-30,36,95,40],2], ["PCCTPHP",[10,74,106,47,14,-8,12],3]],
	[["PHPTPCP",[24,26,0,-45,26,74,60],1], ["PTPVPTP",[5,62,33,41,80,43,0],3]],
	[["PVPCTP",[-36,-57,-45,28,66,18],2], ["PTPPHCP",[-18,35,90,45,-8,-28,4],3]],
	[["PCTPVP",[0,64,85,35,2,-16],1], ["PVPTPHP",[6,16,34,75,32,0,-16],4]],
	[["PHPVP",[12,21,15,44,64],1], ["PVPPVP",[50,58,65,12,0,10],2]],
	[["PCCPTPVP",[25,86,110,61,24,-11,12,25],2], ["PTPHPTCP",[14,55,24,9,25,60,94,31],4]],
	[["PVPTCCPP",[10,14,32,86,124,80,29,-6],3], ["PCPHPTPVP",[15,-39,-18,-4,24,80,47,32,10],2]]]
var spans := []
var detours := []
var stones := []
var crests := []
var offsets := [0.0]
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
	for gap_id in 2:
		var count: int = CROSSINGS[index][gap_id][0].length()
		var width := 348+(count-1)*(227+index%4*8)
		offsets.append(offsets.back()+width-data[3][gap_id])
	var left := 0.0
	var loot_lane: int = (data[5]+1)%3
	if zone == 5:
		loot_lane = 0
	for i in 3:
		var y: float = heights[i]
		var right: float = [1330,3000,5120][i]+offsets[i]
		floors.append(Rect2(left,y,right-left,620))
		if i<2:
			left = right+data[3][i]+offsets[i+1]-offsets[i]
			build_span(index,i,Vector2(right,y),Vector2(left,heights[i+1]))
		if i != data[5] and i != loot_lane:
			continue
		var x: float = offsets[i]+CENTERS[i]+(52 if i==0 else 0)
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
		traps.append(Vector2(map_x(x),h))
	fragments.append(Vector2(565,heights[0]-44))
	fragments.append(Vector2(map_x(4680),heights[2]-44))

	crests.append(chest-Vector2(0,175))

# Conservar as coordenadas locais das três arenas e as chaves do diário.
func map_x(x: float) -> float:
	return x+offsets[0 if x<1330 else (1 if x<3000 else 2)]

func build_span(index: int, side: int, start: Vector2, finish: Vector2) -> void:
	var plan: Array = CROSSINGS[index][side]
	var types: String = plan[0]
	var line := []
	for j in types.length():
		var x := lerpf(start.x+174,finish.x-174,float(j)/(types.length()-1))
		var y := lerpf(start.y,finish.y,float(j+1)/(types.length()+1))
		var point := Vector2(x,y-plan[1][j])
		line.append(point)
		stones.append([point,types[j],148 if types[j]!="T" else 174])
	spans.append(line)
	# As pedras da segunda trilha conduzem a uma insígnia acima do caminho baixo.
	var fork: int = plan[2]
	var direction := -1 if (index+side)%2 else 1
	var root: Vector2 = line[fork]
	if fork+direction*2<0 or fork+direction*2>=line.size():
		direction *= -1
	# O percurso alto alterna entre escadas, voltas sobre o próprio eixo e saltos de precisão.
	var style := (index*2+side)%4
	var top := root+Vector2(0,-123)
	var middle := top+Vector2([195,172,210,155][style]*direction,-[100,88,58,103][style])
	var end := middle+Vector2([207,-171,197,-198][style]*direction,-[54,106,102,88][style])
	stones.append([top,"P",150])
	stones.append([middle,"H" if style==1 else "C",150])
	stones.append([end,"P",144])
	detours.append([top,middle,end])
	crests.append(end-Vector2(0,56))

const WHISPERS := [
	"Prometi à minha irmã trazer os feridos antes da cheia.",
	"Três badaladas. Ainda há gente na outra margem.",
	"A ponte treme. Alguma coisa segue o som.",
	"Reconheço a carroça de Mara. Onde estão os feridos?",
	"Há sangue na trilha. Pegadas pequenas seguem ao lado.",
	"Embaixo da praça, alguém bate num cano.",
	"Três pancadas. O mesmo sinal da ponte.",
	"Encontrei os feridos. Mara voltou para buscar os últimos.",
	"O sino do portão chama a criatura para o abrigo.",
	"Se eu abrir o portão, eles podem fugir pelo canal."]
const VOICES := [
	"Mara deixou o sino comigo.",
	"Esta corda foi cortada por dentro.",
	"O monstro traz sinos cravados na carne.",
	"A carroça está cheia de grilhões.",
	"Gravaram o selo da guarda no ferro.",
	"A água já cobre os degraus.",
	"Ele se debate quando o sino toca.",
	"Mara escreveu: «Não toquem o sino.»",
	"A ordem de tocar veio da guarda.",
	"Vou abrir o portão à mão."]

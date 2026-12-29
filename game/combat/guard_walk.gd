extends Node2D

# Recortes rígidos da guarda. Coordenadas de desenho em 2x, a partir da célula 13.
const SHEET := preload("res://art/sabre.png")
const ORIGIN := Vector2(313,942)
const UNIT := 0.255
const STEP := 17.0
const STANCE := 22.0
const HIP := [Vector2(302,340), Vector2(338,338)]
const KNEE := [Vector2(263,434), Vector2(399,412)]
const ANKLE := [Vector2(201,534), Vector2(391,531)]
const SOLE := [Vector2(211,582), Vector2(415,574)]

var thighs: Array[Polygon2D]
var shins: Array[Polygon2D]
var boots: Array[Polygon2D]
var lining: Polygon2D
var upper: Polygon2D
var brace: Polygon2D
var travel := STEP * 0.5
var floor_y := 0.0
var weight := 0.0
var lift := 0.0

func piece(pivot: Vector2, outline: PackedVector2Array) -> Polygon2D:
	var part := Polygon2D.new()
	var uv := PackedVector2Array()
	for i in outline.size():
		uv.append(ORIGIN + outline[i] * 0.5)
		outline[i] -= pivot
	part.texture = SHEET
	part.polygon = outline
	part.uv = uv
	add_child(part)
	return part

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	# Forro atrás das coxas, visível apenas quando o joelho se afasta da capa.
	lining = piece(Vector2(249,340), [Vector2(123,322),Vector2(224,303),
		Vector2(222,398),Vector2(203,431),Vector2(166,469),Vector2(116,426)])
	# Perna do fundo, depois a da frente no desenho. As juntas têm sobreposição.
	thighs.resize(2)
	shins.resize(2)
	boots.resize(2)
	thighs[1] = piece(HIP[1], [Vector2(309,319),Vector2(367,328),Vector2(450,405),
		Vector2(418,443),Vector2(376,435),Vector2(320,393)])
	shins[1] = piece(KNEE[1], [Vector2(369,411),Vector2(405,382),Vector2(444,394),
		Vector2(416,534),Vector2(359,549),Vector2(347,451)])
	boots[1] = piece(ANKLE[1], [Vector2(352,526),Vector2(417,519),Vector2(480,549),
		Vector2(480,586),Vector2(352,586)])
	thighs[0] = piece(HIP[0], [Vector2(249,339),Vector2(349,326),Vector2(297,444),
		Vector2(259,471),Vector2(224,443)])
	shins[0] = piece(KNEE[0], [Vector2(209,436),Vector2(260,410),Vector2(302,416),
		Vector2(283,454),Vector2(228,546),Vector2(167,532)])
	boots[0] = piece(ANKLE[0], [Vector2(160,530),Vector2(224,524),Vector2(266,562),
		Vector2(266,594),Vector2(155,594)])
	upper = piece(Vector2(295,340), [Vector2(10,0),Vector2(498,0),Vector2(498,325),
		Vector2(407,366),Vector2(379,377),Vector2(359,342),Vector2(358,389),
		Vector2(348,399),Vector2(332,389),Vector2(288,384),Vector2(293,339),
		Vector2(261,381),Vector2(224,375),Vector2(243,409),Vector2(203,437),
		Vector2(182,503),Vector2(10,520)])
	brace = piece(Vector2(926,370), [Vector2(630,10),Vector2(1240,10),
		Vector2(1240,344),Vector2(1028,373),Vector2(998,409),Vector2(961,373),
		Vector2(963,425),Vector2(946,444),Vector2(934,417),Vector2(880,400),
		Vector2(882,375),Vector2(855,405),Vector2(802,386),Vector2(840,433),
		Vector2(779,501),Vector2(635,505)])

func reset() -> void:
	hide()
	travel = STEP * 0.5
	lift = 0.0
	weight = 0.0

# Fase assinada no eixo do chão. Ao virar, os dois apoios trocam de papel.
# Durante o apoio o deslocamento local cancela exatamente o avanço do corpo.
func foot(side: int) -> Vector2:
	var phase := fposmod(travel + (STEP if side > 0 else 0.0), STEP * 2.0)
	var swing := clampf(phase / STEP - 1.0, 0.0, 1.0)
	var x := STANCE * side + STEP * 0.5 - phase + 2.0 * STEP * smoothstep(0,1,swing)
	return Vector2(x,-lift * sin(PI * swing))

func advance(dx: float, dt: float, facing: int, raised: bool) -> void:
	# A margem da cápsula pode variar ao sair do repouso no mesmo piso.
	var hero := get_parent() as CharacterBody2D
	var y := hero.global_position.y
	if not visible or absf(y-floor_y)>0.1 or not is_zero_approx(hero.get_platform_velocity().y):
		floor_y = y
	position.y = floor_y - y
	show()
	scale = Vector2(facing,1) * UNIT
	travel = fposmod(travel + dx, STEP * 2.0)
	lift = move_toward(lift, 5.5 if absf(dx)>0.001 else 0.0, 62.0 * dt)
	var rear := foot(-facing) * Vector2(facing,1) / UNIT
	var front := foot(facing) * Vector2(facing,1) / UNIT
	var load_side := facing * (front.y - rear.y) * UNIT / 5.5
	weight = move_toward(weight,load_side,dt * 10.0)
	var belt := Vector2(facing*weight*9.0,-233.0-absf(weight)*6.0)
	var targets := [rear + ANKLE[0]-SOLE[0],front + ANKLE[1]-SOLE[1]]
	# Abaixar o quadril quando necessário, sem esticar os membros.
	for i in 2:
		var reach: float = HIP[i].distance_to(KNEE[i])+KNEE[i].distance_to(ANKLE[i])-1.0
		var gap: Vector2 = targets[i] - (HIP[i]-Vector2(295,340))
		belt.y = maxf(belt.y,gap.y-sqrt(maxf(0,reach*reach-pow(gap.x-belt.x,2))))
	upper.visible = not raised
	brace.visible = raised
	lining.position = belt + (Vector2(-14,0) if raised else Vector2.ZERO)
	upper.position = belt
	brace.position = belt
	for i in 2:
		place_leg(i,belt + HIP[i]-Vector2(295,340),targets[i])

func place_leg(i: int, hip: Vector2, ankle: Vector2) -> void:
	var thigh: Vector2 = KNEE[i] - HIP[i]
	var shin: Vector2 = ANKLE[i] - KNEE[i]
	var axis := ankle - hip
	var a := thigh.length()
	var b := shin.length()
	var d := axis.length()
	var bend := acos(clampf((a*a+d*d-b*b)/(2*a*d),-1,1))
	var knee := hip + Vector2.from_angle(axis.angle()-bend)*a
	thighs[i].position = hip
	thighs[i].rotation = thigh.angle_to(knee-hip)
	shins[i].position = knee
	shins[i].rotation = shin.angle_to(ankle-knee)
	boots[i].position = ankle
	# Rotação só durante o voo. Ao tocar o solo a sola volta à horizontal.
	var height: float = maxf(0.0, ANKLE[i].y - SOLE[i].y - ankle.y)
	boots[i].rotation = height * (0.006 if i == 0 else -0.003)

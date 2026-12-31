extends RefCounted

# Os pontos estão em coordenadas do mundo. O apoio nunca depende da câmera.
const UPPER := 155.0
const FORE := 163.0
const LINK_OFFSET := Vector2(0, -72)
const WRIST_HEIGHT := 124.0
var chest := Vector2.ZERO
var chin := Vector2.ZERO
var shoulder := Vector2.ZERO
var elbow := Vector2.ZERO
var wrist := Vector2.ZERO
var palm := Vector2.ZERO
var far_palm := Vector2.ZERO
var far_elbow := Vector2.ZERO
var far_shoulder := Vector2.ZERO
var link := Vector2.ZERO
var tilt := 0.0
var mouth := 0
var swing := 0.0
var lift := 0.0
var ripple := 0.0
var crush := 0.0
var strike_age := 10.0
var origin_x := 0.0
var foot_x := 0.0
var first := true
var lift_back := 0.0

# Resolver dois segmentos com o cotovelo para fora. As placas escondem as juntas.
static func bend(a: Vector2, b: Vector2, upper: float, fore: float, pole: float) -> Vector2:
	var axis := b - a
	var gap := maxf(0.001, axis.length())
	var along := (upper*upper - fore*fore + gap*gap) / (2.0*gap)
	var height := sqrt(maxf(0,upper*upper - along*along))
	return a + (axis*along + axis.orthogonal()*height*pole) / gap

func solve(boss, dt: float, clock: float, leaving: float) -> void:
	var marker: Vector2 = boss.target
	var time: float = boss.age - boss.WARN - boss.DOWN
	var tick: float = boss.age
	if leaving>0:
		time = 0.56
		tick = boss.WARN+boss.DOWN+time
	var power := 1.0 if boss.c.duel.fx else 0.35
	var gallery: bool = boss.c.journal.section == 6
	var breath := sin(clock*2.1) * 6.0
	strike_age += dt
	var hurt := maxf(0.0,1.0-strike_age/0.39)
	crush = sin(PI*clampf(time/0.32,0,1))*power
	var tracking := smoothstep(0.0,0.95,tick)
	var rise := smoothstep(boss.REST,boss.REST+0.46,time)
	lift = 1.0-smoothstep(-boss.DOWN,0.0,time) + rise
	var release := smoothstep(0.13,1.0,leaving)
	var near_edge: float = smoothstep(boss.c.exit_x-410,boss.c.exit_x+50,marker.x)
	# No extremo direito o ombro vem para dentro, sem espelhar a criatura.
	var desired := marker.x + 18.0 - near_edge*63.0
	if first:
		origin_x = desired
		foot_x = desired-205.0
		first = false
	origin_x = move_toward(origin_x,desired,dt*minf(1150.0,absf(desired-origin_x)*8.0))
	lift_back = 0.0
	if tick < boss.WARN and leaving<=0:
		# A pata distante troca de apoio entre golpes, junto com o peito.
		var stride := origin_x-205.0
		lift_back = smoothstep(2.0,49.0,absf(stride-foot_x))*26.0
		foot_x = clampf(move_toward(foot_x,stride,dt*415.0),stride-32.0,stride+26.0)
	var recoil := hurt*15.0*power
	var startled := sin(clock*14.0)*hurt*power if gallery else 0.0
	var base := marker.y
	chest = Vector2(origin_x+recoil+release*40,base-263+breath+crush*17+lift*9-release*86)
	shoulder = chest+Vector2(12,-15-24*lift+crush*8)
	chin = chest+Vector2(-33,-42+breath*0.5-recoil)
	tilt = -0.07 + 0.038*sin(clock*1.95) - 0.115*tracking*lift + 0.15*hurt + 0.014*startled + 0.16*release
	mouth = 2 if hurt>0.52 or leaving>0 or (tick>0.85 and time<0.29) else (1 if tick>0.34 and time<1.14 else 0)
	ripple = sin(clock*1.22)*0.057 + hurt*0.04
	swing = (sin(clock*2.5)*0.11+sin(time*12)*exp(-maxf(time,0)*2.2)*0.46+hurt*0.46)*power
	link = marker+LINK_OFFSET
	var planted := marker+Vector2(113-near_edge*85,0)
	var cocked := shoulder+Vector2(148+tracking*14,-39-30*tracking)
	var down := planted-Vector2(0,WRIST_HEIGHT)
	wrist = down.lerp(cocked,maxf(lift,release))
	palm = wrist+Vector2(0,WRIST_HEIGHT)
	far_shoulder = chest+Vector2(-83,16)
	far_palm = Vector2(foot_x,base-76-lift_back)
	var far_wrist := far_palm-Vector2(0,78)
	far_elbow = bend(far_shoulder,far_wrist,128,139,-1)
	elbow = bend(shoulder,wrist,UPPER,FORE,1)

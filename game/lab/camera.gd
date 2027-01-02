extends Camera2D

@export_range(0.8, 1.5) var magnification := 1.0
@export var lead := 112.0
var arena_margin := 0.0
var quake := 0.0
var framing := Vector2.ONE
@onready var player: CharacterBody2D = $"../Player"

func _ready() -> void:
	get_viewport().size_changed.connect(fit)
	fit()
	snap()

func fit() -> void:
	var screen := get_viewport_rect().size
	var bounds := Vector2(limit_right - limit_left, limit_bottom - limit_top)
	zoom = Vector2.ONE * maxf(magnification, maxf(screen.x / bounds.x, screen.y / bounds.y))
	framing = zoom

func snap() -> void:
	arena_margin = 0
	position = player.position - Vector2(0, 188)
	reset_smoothing()

func _physics_process(dt: float) -> void:
	var chapter = get_parent().chapter
	if chapter:
		var close: bool = chapter.foe.visible and chapter.foe.stats.hp>0 and chapter.foe.position.distance_to(player.position)<315
		var target := 1.0
		if chapter.king_stage() and chapter.king.strike.visible:
			target = 0.83
		if chapter.climb:
			target = lerpf(0.77,1.08,smoothstep(0,470,560-player.position.y))
		if chapter.duel.fx and chapter.journal.section==9 and chapter.wave==2:
			target = 1.09 if close else 1.0
		zoom = zoom.lerp(Vector2.ONE*magnification*target,1-exp(-dt*2.2))
	# Aproximação breve no golpe final.
	var duel = $"../Duel"
	var base: Vector2 = Vector2.ONE*magnification if chapter else framing
	if duel.fx and duel.zooming():
		zoom = zoom.lerp(base*duel.KILL_ZOOM,1-exp(-dt*9))
	elif not chapter and zoom != framing:
		zoom = zoom.lerp(framing,1-exp(-dt*4))
		if zoom.distance_to(framing) < 0.002:
			zoom = framing
	position.x = player.position.x + clampf(player.velocity.x / 415.0, -1, 1) * lead
	if chapter:
		# Reserva visual sobre o abismo. O limite físico continua na borda original.
		var edge: float = chapter.route.floors.back().end.x
		var half_width := get_viewport_rect().size.x*0.5 / zoom.x
		var dragon = chapter.giant
		var aiming: bool = dragon.active or (dragon.required() and chapter.wave==3 and chapter.journal.has("seal"))
		var extra := half_width+120.0 if aiming else 0.0
		arena_margin = move_toward(arena_margin,extra,dt*(1450 if aiming else 640))
		limit_right = ceili(edge+arena_margin)
		if dragon.active:
			var separation: float = dragon.target.x-player.position.x
			position.x = player.position.x+clampf(separation*0.55,-132,132)+48.0
			if chapter.king_stage():
				position.x = lerpf(player.position.x,dragon.target.x+145,0.72)
	# Entrada do chefe: a câmera se volta para a Sentinela enquanto o nome aparece.
	if chapter and chapter.foe.visible and chapter.foe.phase == "intro":
		position.x = lerpf(player.position.x,chapter.foe.position.x,minf(1,chapter.foe.age*2)*0.8)
	var focus_y := minf(player.position.y,620)-188
	if chapter and chapter.king_stage() and chapter.king.strike.visible:
		focus_y = chapter.king.strike.anchor.y-321
	if chapter and chapter.climb:
		limit_right = ceili(chapter.exit_x+1250)
		var foot: Vector2 = chapter.climb.position
		var wide_x := clampf(foot.x+415,player.position.x-240,player.position.x+540)
		position.x = lerpf(player.position.x+140,wide_x,1-smoothstep(0,440,foot.y-player.position.y))
		focus_y = minf(foot.y-393,player.position.y-137)
	position.y = lerpf(position.y,focus_y,1-exp(-dt*5))
	offset = Vector2.ZERO
	if chapter and duel.fx and chapter.peril.tremor>0:
		offset.y = sin(122*chapter.peril.tremor)*chapter.peril.tremor*19
	# Tremor de combate separado das faíscas: amplitude definida pelo golpe, decaimento rápido.
	if duel.fx and duel.shake > 0:
		quake += dt
		offset += Vector2(sin(quake*97),cos(quake*131))*duel.shake

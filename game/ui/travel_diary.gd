extends Control

# Leitura do diário v1. Cada tela representa o que o jogador já descobriu.
const Route := preload("res://lab/route.gd")
const Rest := preload("res://ui/bell_menu.gd")
const Boss := preload("res://lab/bell_eater.gd")
const TITLE := preload("res://ui/DejaVuSerif.ttf")
const GOLD := Color("f5ce8b")
const PAPER := Color("faf2e0")
const MUTED := Color("afc1d3")
const VISTA := preload("res://art/kingdoms.png")
const VALLEY := preload("res://art/valley.png")
const CAVES := preload("res://art/horizons.png")
var page := 0
var last := 0
var logbook
var previous := Button.new()
var next := Button.new()
var close := Button.new()

func _ready() -> void:
	size = Vector2(814,552)
	for i in 3:
		var button: Button = [previous,close,next][i]
		add_child(button)
		button.position = Vector2(31+i*254,468)
		button.size = Vector2(244,58)
		button.text = ["Anterior","Fechar diário","Próximo"][i]
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_size_override("font_size",19)
		button.add_theme_stylebox_override("normal",Rest.skin("19293b","b98b54"))
		button.add_theme_stylebox_override("disabled",Rest.skin("101a27","3a4856"))
		button.add_theme_stylebox_override("hover",Rest.skin("293e52","fbdda1"))
		button.add_theme_stylebox_override("pressed",Rest.skin("614127","fbdda1"))
		button.add_theme_color_override("font_color",GOLD)
	previous.pressed.connect(turn.bind(-1))
	next.pressed.connect(turn.bind(1))
	close.pressed.connect(dismiss)
	hide()

func open(journal) -> void:
	logbook = journal
	page = journal.section
	last = page
	for i in Route.PATHS.size():
		if has_at(i,"seal"):
			last = maxi(last,i)
	show()
	turn(0)

func has_at(index: int, key: String) -> bool:
	return logbook.found.has("%d/%s"%[index,key])

func turn(amount: int) -> void:
	page = clampi(page+amount,0,last)
	previous.disabled = page==0
	next.disabled = page==last
	queue_redraw()

func dismiss() -> void:
	hide()
	logbook = null
	get_parent().menu.show()
	get_parent().pad.queue_redraw()

func clue() -> String:
	return Route.VOICES[page] if has_at(page,"seal") else "Ative o selo deste trecho para revelar a pista."

func status() -> String:
	var wings := 0
	for i in 3:
		wings += int(has_at(page,"wing%d"%i))
	var text := "Asas de jade   %d/3     •     Baú   %s" % [wings,"aberto" if has_at(page,"chest") else "fechado"]
	if Boss.CHAINS.has(page):
		text += "     •     " + ("Sino libertado" if has_at(page,"bells") else "Sino preso")
	return text

func write_line(text: String, y: float, px: int, ink: Color, serif := false) -> void:
	var font := TITLE if serif else ThemeDB.fallback_font
	var pos := Vector2(18,y)
	draw_string_outline(font,pos,text,HORIZONTAL_ALIGNMENT_CENTER,778,px,5,Color("070d17e0"))
	draw_string(font,pos,text,HORIZONTAL_ALIGNMENT_CENTER,778,px,ink)

func _draw() -> void:
	if not visible or not logbook:
		return
	var zone: int = Route.PATHS[page][0]
	var top := Rect2(1,1,size.x-2,181)
	draw_rect(Rect2(Vector2.ZERO,size),Color("0b1421fc"))
	var tint := Color("95acc3")
	if zone==0:
		draw_texture_rect_region(VALLEY,top,Rect2(0,VALLEY.get_height()*0.17,VALLEY.get_width(),VALLEY.get_height()*0.38),tint)
	elif zone in [3,5]:
		draw_texture_rect_region(CAVES,top,Rect2(0,0 if zone==3 else 446,1774,440),tint)
	else:
		draw_texture_rect_region(VISTA,top,Rect2(0,[0,0,513,0,1026][zone]+70,1024,228),tint)
	draw_rect(top,Color("0a162471"))
	draw_rect(Rect2(Vector2.ZERO,size),Color("c09a5b"),false,2)
	write_line("DIÁRIO DA TRAVESSIA     /     %02d DE 10"%(page+1),46,17,GOLD)
	write_line(Route.PATHS[page][1],106,33,PAPER,true)
	write_line(Route.NAMES[zone].to_upper(),146,16,GOLD)
	write_line(Route.WHISPERS[page],229,21,PAPER)
	write_line("PISTA DO SELO",280,15,GOLD)
	write_line(clue(),317,21,PAPER if has_at(page,"seal") else MUTED)
	draw_line(Vector2(62,346),Vector2(752,346),Color("584934"),1)
	write_line(status(),385,18,MUTED)
	for i in Route.PATHS.size():
		var pos := Vector2(236+i*38,427)
		draw_circle(pos,5,GOLD if i<=last else Color("586673"))
		if i==page:
			draw_arc(pos,10,0,TAU,24,GOLD,2,true)

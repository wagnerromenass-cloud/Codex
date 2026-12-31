extends RefCounted

const ICON := preload("res://ui/insignia.gd")
const TITLE := preload("res://ui/DejaVuSerif.ttf")

static func skin(bg: String, edge: String) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(bg)
	box.border_color = Color(edge)
	box.set_border_width_all(1)
	box.set_corner_radius_all(4)
	box.content_margin_left = 10
	box.content_margin_right = 10
	return box

static func style(panel: VBoxContainer, selection: bool) -> void:
	var ordinary := skin("182331f9","47505d")
	var gold := skin("422f20","bb8c56")
	var hover := skin("354353","dfb37e")
	var active := skin("795631","ffdda0")
	for child in panel.get_children():
		if not child is Button:
			continue
		var accent: bool = not selection and child.get_index() in [0,8]
		child.add_theme_stylebox_override("normal",gold if accent else ordinary)
		child.add_theme_stylebox_override("hover",hover)
		child.add_theme_stylebox_override("pressed",active)
		child.add_theme_color_override("font_color",ICON.GOLD if accent else Color("e2e5ec"))
		child.add_theme_color_override("font_hover_color",Color("fff1d0"))
		if not selection:
			child.custom_minimum_size = Vector2(396,50)

static func backdrop(canvas: Node2D, box: VBoxContainer, in_training: bool, selection: bool) -> void:
	var rect := canvas.get_viewport_rect()
	canvas.draw_rect(rect,Color("060c17bb"))
	var bounds := box.get_rect().grow_individual(26,29 if selection else 66,26,22)
	var center := bounds.get_center()
	var top := bounds.position.y
	canvas.draw_rect(bounds,Color("09101bf7"))
	canvas.draw_rect(bounds,Color("926f49"),false,1.3)
	for direction in [-1,1]:
		var x: float = center.x+direction*bounds.size.x*0.5
		for y in [top,bounds.end.y]:
			var p := Vector2(x,y)
			canvas.draw_line(p,p-Vector2(direction*38,0),ICON.GOLD,2)
			canvas.draw_line(p,p+Vector2(0,25 if y==top else -25),ICON.GOLD,2)
			canvas.draw_circle(p,3,ICON.GOLD)
	if not selection:
		var title := "TREINO   •   PAUSA" if in_training else "JOGO EM PAUSA"
		canvas.draw_string(TITLE,Vector2(center.x-191,top+43),title,HORIZONTAL_ALIGNMENT_CENTER,382,23,ICON.GOLD)

static func result(canvas: Node2D, center: Vector2, info) -> void:
	var at := center + Vector2(0,87)
	var font := ThemeDB.fallback_font
	var caption := "SEM DANO" if info.loss==0 else "DANO RECEBIDO   %d" % info.loss
	ICON.plaque(canvas,at,486,102)
	canvas.draw_string(TITLE,at+Vector2(-225,-20),caption,HORIZONTAL_ALIGNMENT_CENTER,450,20,ICON.GOLD)
	var values := ("Tempo   %.2f s      •      Melhor   %.2f s" % [info.duration,info.best[info.section]]).replace(".",",")
	canvas.draw_string(font,at+Vector2(-225,9),values,HORIZONTAL_ALIGNMENT_CENTER,450,18,Color.WHITE)
	canvas.draw_string(font,at+Vector2(-225,34),"Abra a pausa para repetir ou voltar",HORIZONTAL_ALIGNMENT_CENTER,450,16,Color("c8d1db"))

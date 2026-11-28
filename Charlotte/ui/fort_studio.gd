class_name FortStudio
extends CanvasLayer
## Building the blanket fort in the salon (Julien, 2026-11-28), with Papa's tips along the side. Five tabs, in any order:
##   Structure     where it stands: in front of the sofa (two kitchen chairs and a rope) or under the dining table;
##   Couvertures   nine blankets (`FortArt.BLANKETS`); pick one, click a part (the roof, either side, the floor) and it is
##                 thrown on, unrolling from the top; the same one again takes it off (it slides down);
##   Pinces        clothespins on the rope or the sofa's back; a front blanket without one slips off when she says it's done;
##   Dedans        what she brings in (`FortArt.INSIDE`) and the colour of the lights;
##   Pancarte      her sign, in her own words (or a ready one), and its card.
## `fort` is the one being changed (a copy is edited). `closed` gives the finished fort, or {} if she gave up.

signal closed(result: Dictionary)

const BLUE := Color("#1D4F91")
const YELLOW := Color("#FFD23F")
const CREAM := Color("#F6EFE4")
const STAGE_POS := Vector2(24, 76)
const STAGE_SIZE := Vector2(640, 560)
const STAGE_Y := {"divan": 548.0, "table": 474.0}
const TABS := [["structure", "Structure"], ["couvertures", "Couvertures"], ["pinces", "Pinces"], ["dedans", "Dedans"], ["pancarte", "Pancarte"]]
const PRESETS := ["CABANE DE CHACHOUE", "CLUB SECRET", "DÉFENSE D'ENTRER", "SAUF LES AMIS !", "BIENVENUE !", "CHUT ! ON DORT"]
const TIPS := {
	"structure": "Une cabane ! On la monte où, Chachoue ? Devant le divan, je te prête deux chaises pis une corde. Ou ben en dessous de la table !",
	"couvertures": "Choisis une couverture, pis clique où tu veux la mettre : le toit, un côté ou le plancher. Re-clique avec la même pour l'enlever.",
	"pinces": "Les pinces à linge, c'est important ! Mets-en au moins une sur chaque couverture d'en avant, sinon a va glisser.",
	"dedans": "Qu'est-ce qu'on apporte dedans ? Moi je dis : des coussins pis une lampe de poche, c'est obligé !",
	"pancarte": "Écris ce que tu veux sur ta pancarte : le nom de ta cabane, ou ben un mot de passe secret !",
}

var fort: Dictionary = {}

var _root: Control
var _panel: Panel
var _stage: _Stage
var _side: VBoxContainer
var _tabs: HBoxContainer
var _tip: Label
var _tab := "structure"
var _blanket := "plaid"
var _drop := {}
var _slip := {}
var _mouse := Vector2(-1, -1)
var _time := 0.0
var _busy := false
var _sign_edit: LineEdit


func _init() -> void:
	layer = 60


func _ready() -> void:
	add_to_group("modal")
	fort = FortArt.blank() if fort.is_empty() else fort.duplicate(true)
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	var dim := ColorRect.new()
	dim.color = Color(0.08, 0.05, 0.12, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(dim)
	_panel = Panel.new()
	_panel.position = Vector2(20, 12)
	_panel.size = Vector2(1240, 696)
	_panel.add_theme_stylebox_override("panel", _box(CREAM, BLUE, 6, 26))
	_root.add_child(_panel)
	var title := _label("Ma cabane de couvertures", 30, BLUE)
	title.position = Vector2(0, 14)
	title.size = Vector2(1240, 44)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_panel.add_child(title)
	var frame := Panel.new()
	frame.position = STAGE_POS - Vector2(6, 6)
	frame.size = STAGE_SIZE + Vector2(12, 12)
	frame.add_theme_stylebox_override("panel", _box(Color("#E9DFCB"), Color("#C8A27A"), 5, 12))
	_panel.add_child(frame)
	_stage = _Stage.new()
	_stage.studio = self
	_stage.position = STAGE_POS
	_stage.size = STAGE_SIZE
	_stage.clip_contents = true
	_stage.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.add_child(_stage)
	_tabs = HBoxContainer.new()
	_tabs.position = Vector2(688, 70)
	_tabs.add_theme_constant_override("separation", 6)
	_panel.add_child(_tabs)
	_side = VBoxContainer.new()
	_side.position = Vector2(690, 128)
	_side.custom_minimum_size = Vector2(526, 0)
	_side.add_theme_constant_override("separation", 10)
	_panel.add_child(_side)
	# Papa's word, at the foot of the side.
	var tip_box := Panel.new()
	tip_box.position = Vector2(688, 520)
	tip_box.size = Vector2(530, 96)
	tip_box.add_theme_stylebox_override("panel", _box(Color.WHITE, Color("#C8A27A"), 2, 14))
	_panel.add_child(tip_box)
	var papa := _label("Papa :", 16, Color("#C0398A"))
	papa.position = Vector2(12, 6)
	tip_box.add_child(papa)
	_tip = _label("", 17, BLUE)
	_tip.position = Vector2(12, 26)
	_tip.size = Vector2(506, 66)
	_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip_box.add_child(_tip)
	var bar := HBoxContainer.new()
	bar.position = Vector2(688, 630)
	bar.add_theme_constant_override("separation", 10)
	_panel.add_child(bar)
	bar.add_child(_button("Tout recommencer", 17, _restart, Vector2(170, 48)))
	bar.add_child(_button("Annuler", 17, func() -> void: _leave({}), Vector2(120, 48)))
	var done := _button("C'est fini !", 20, _finish, Vector2(220, 48))
	done.add_theme_stylebox_override("normal", _box(YELLOW, BLUE, 3, 14))
	bar.add_child(done)
	_set_tab("structure" if FortArt.blankets(fort) == 0 else "couvertures")


func _process(delta: float) -> void:
	_time += delta
	for part: String in _drop.keys():
		_drop[part] = minf(1.0, float(_drop[part]) + delta * 2.4)
		if float(_drop[part]) >= 1.0:
			_drop.erase(part)
	for part: String in _slip.keys():
		_slip[part] = float(_slip[part]) + delta * 1.5
		if float(_slip[part]) >= 1.0:
			_slip.erase(part)
			_take_off(part)
	_stage.queue_redraw()


# ── Tabs ───────────────────────────────────────────────────────

func _set_tab(id: String) -> void:
	_tab = id
	for c in _tabs.get_children():
		c.queue_free()
	for t: Array in TABS:
		var tid := str(t[0])
		_tabs.add_child(_toggle(str(t[1]), tid == _tab, func() -> void: _set_tab(tid), Vector2(100, 44), 16))
	_say(str(TIPS[id]))
	_build_side()


func _build_side() -> void:
	for c in _side.get_children():
		c.queue_free()
	_sign_edit = null
	match _tab:
		"structure":
			for id: String in FortArt.FRAMES:
				var f: Dictionary = FortArt.FRAMES[id]
				var b := _toggle(str(f.name) + "\n" + str(f.note), str(fort.frame) == id, func() -> void:
					fort.frame = id
					_build_side(), Vector2(520, 84), 19)
				_side.add_child(b)
			_side.add_child(_text("Tu peux changer d'idée : les couvertures suivent."))
		"couvertures":
			var grid := GridContainer.new()
			grid.columns = 3
			grid.add_theme_constant_override("h_separation", 10)
			grid.add_theme_constant_override("v_separation", 8)
			for id: String in FortArt.ORDER:
				var sw := _Swatch.new()
				sw.blanket = id
				sw.chosen = id == _blanket
				sw.custom_minimum_size = Vector2(166, 62)
				sw.tooltip_text = str(FortArt.BLANKETS[id].name)
				sw.pressed.connect(func() -> void:
					Sfx.play("click")
					_blanket = id
					_say("%s ! Astheure, clique sur la cabane où tu la veux." % str(FortArt.BLANKETS[id].name))
					_build_side())
				grid.add_child(sw)
			_side.add_child(grid)
			_side.add_child(_text("Choisie : %s" % str(FortArt.BLANKETS[_blanket].name), 19))
		"pinces":
			var n := (fort.pins as Array).size()
			_side.add_child(_text("Clique sur la corde (ou le haut du divan) pour mettre une pince. Clique sur une pince pour l'enlever.", 18))
			_side.add_child(_text("Pinces à linge : %d" % n, 20))
			for part in ["gauche", "droite"]:
				if FortArt.has(fort, part):
					var ok := _pins_on(part) > 0
					_side.add_child(_text(("✔ " if ok else "✘ ") + "La couverture de %s %s" % [part, "tient !" if ok else "a besoin d'une pince."], 17))
			_side.add_child(_button("Enlever toutes les pinces", 17, func() -> void:
				fort.pins = []
				Sfx.play("pop")
				_build_side(), Vector2(260, 44)))
		"dedans":
			var grid := GridContainer.new()
			grid.columns = 2
			grid.add_theme_constant_override("h_separation", 10)
			grid.add_theme_constant_override("v_separation", 8)
			for item: Array in FortArt.INSIDE:
				var id := str(item[0])
				var words := str(item[1])
				if id == "toutou" and GameState.flags.get("noel_capybara", false):
					words = "Mon capybara"
				grid.add_child(_toggle(words, FortArt.brought(fort, id), func() -> void:
					var inside: Array = fort.inside
					if id in inside:
						inside.erase(id)
					else:
						inside.append(id)
						Sfx.play("pop")
					_build_side(), Vector2(258, 46), 17))
			_side.add_child(grid)
			if FortArt.brought(fort, "lumieres"):
				_side.add_child(_text("Les lumières :", 18))
				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 8)
				for l: Array in FortArt.LIGHTS:
					var lid := str(l[0])
					row.add_child(_toggle(str(l[1]), str(fort.lights) == lid, func() -> void:
						fort.lights = lid
						_build_side(), Vector2(168, 42), 15))
				_side.add_child(row)
		"pancarte":
			_sign_edit = LineEdit.new()
			_sign_edit.text = str(fort.sign)
			_sign_edit.max_length = FortArt.SIGN_MAX
			_sign_edit.placeholder_text = "Écris ta pancarte ici…"
			_sign_edit.custom_minimum_size = Vector2(520, 50)
			_sign_edit.add_theme_font_size_override("font_size", 22)
			_sign_edit.add_theme_color_override("font_color", BLUE)
			_sign_edit.text_changed.connect(func(t: String) -> void: fort.sign = t.to_upper())
			_side.add_child(_sign_edit)
			var flow := HFlowContainer.new()
			flow.custom_minimum_size = Vector2(520, 0)
			flow.add_theme_constant_override("h_separation", 6)
			flow.add_theme_constant_override("v_separation", 6)
			for p: String in PRESETS:
				flow.add_child(_button(p, 15, func() -> void:
					Sfx.play("click")
					fort.sign = p
					_sign_edit.text = p, Vector2(0, 40)))
			flow.add_child(_button("Pas de pancarte", 15, func() -> void:
				fort.sign = ""
				_sign_edit.text = "", Vector2(0, 40)))
			_side.add_child(flow)
			var colors := HBoxContainer.new()
			colors.add_theme_constant_override("separation", 8)
			colors.add_child(_label("Le carton :", 18, BLUE))
			for i in FortArt.SIGN_COLORS.size():
				var b := Button.new()
				b.custom_minimum_size = Vector2(48, 40)
				var on := int(fort.sign_color) == i
				b.add_theme_stylebox_override("normal", _box(Color(FortArt.SIGN_COLORS[i]), BLUE if on else Color("#C8A27A"), 4 if on else 2, 10))
				b.add_theme_stylebox_override("hover", _box(Color(FortArt.SIGN_COLORS[i]).lightened(0.2), BLUE, 3, 10))
				b.pressed.connect(func() -> void:
					fort.sign_color = i
					_build_side())
				colors.add_child(b)
			_side.add_child(colors)


func _say(words: String) -> void:
	_tip.text = words


# ── The stage ──────────────────────────────────────────────────

func _origin() -> Vector2:
	return Vector2(STAGE_SIZE.x / 2.0, float(STAGE_Y.get(str(fort.frame), 535.0)))


func _zoom() -> float:
	return float(FortArt.frame(fort).zoom)


## A point of the stage in fort units.
func _to_fort(p: Vector2) -> Vector2:
	return (p - _origin()) / _zoom()


func paint_stage(ci: Control) -> void:
	var o := _origin()
	var k := _zoom()
	var f := FortArt.frame(fort)
	var fx := float(f.x)
	var floor_y := float(f.floor)
	var w2s := func(p: Vector2) -> Vector2: return o + (p - Vector2(fx, floor_y)) * k
	# The salon: its striped paper, the baseboard, the floorboards.
	ci.draw_rect(Rect2(Vector2.ZERO, STAGE_SIZE), Color("#E9DCC2"))
	var base: Vector2 = w2s.call(Vector2(fx, 606.0))
	var x := fmod(o.x - fx * k, 34.0 * k) - 34.0 * k
	while x < STAGE_SIZE.x:
		ci.draw_rect(Rect2(x, 0, 14.0 * k, base.y), Color("#C9B48A", 0.4))
		x += 34.0 * k
	ci.draw_rect(Rect2(0, base.y - 12.0 * k, STAGE_SIZE.x, 12.0 * k), Color("#6E4424"))
	ci.draw_rect(Rect2(0, base.y, STAGE_SIZE.x, STAGE_SIZE.y - base.y), Color("#B98352"))
	var y := base.y + 8.0 * k
	var row := 0
	while y < STAGE_SIZE.y:
		ci.draw_line(Vector2(0, y), Vector2(STAGE_SIZE.x, y), Color("#8F5E34", 0.5), 1.2)
		var bx := fmod(row * 97.0, 160.0)
		while bx < STAGE_SIZE.x:
			ci.draw_line(Vector2(bx, y), Vector2(bx, y + 14.0 * k), Color("#8F5E34", 0.4), 1.0)
			bx += 160.0
		y += 14.0 * k
		row += 1
	if str(fort.frame) == "divan":
		_put(ci, _art("rug"), w2s.call(Vector2(900.0, 694.0)), 0.9 * k)
		_put(ci, _art("sofa"), w2s.call(Vector2(960.0, 606.0)), 0.85 * k)
		_put(ci, _art("side_table"), w2s.call(Vector2(1390.0, 610.0)), 0.8 * k)
	else:
		_put(ci, _art("table_bare"), w2s.call(Vector2(1780.0, 606.0)), 0.85 * k)
	var hover := ""
	if _tab == "couvertures" and _mouse.x >= 0.0 and not _busy:
		hover = FortArt.part_at(fort, _to_fort(_mouse))
	FortArt.paint(ci, fort, o, k, _time, {"drop": _drop, "slip": _slip, "hover": hover})
	if _tab == "pinces":
		# Where pins go: dotted along the rope and the sofa's back, a ghost pin under the mouse.
		for part in ["gauche", "droite", "toit"]:
			if not FortArt.has(fort, part):
				continue
			for i in 21:
				ci.draw_circle(o + FortArt.pin_point(fort, part, i / 20.0) * k, 2.2, Color(YELLOW, 0.9))
		if _mouse.x >= 0.0:
			var near := FortArt.nearest_pin_line(fort, _to_fort(_mouse))
			if float(near[2]) < 26.0 and FortArt.has(fort, str(near[0])):
				var p := o + FortArt.pin_point(fort, str(near[0]), float(near[1])) * k
				ci.draw_circle(p, 13.0, Color(1, 1, 1, 0.5))
				ci.draw_rect(Rect2(p + Vector2(-4, -12), Vector2(8, 25)), Color(FortArt.PIN_COLORS[(fort.pins as Array).size() % FortArt.PIN_COLORS.size()], 0.7))
	if _tab == "couvertures" and hover != "":
		var part_name := str(FortArt.PART_NAMES[hover])
		var font := ThemeDB.fallback_font
		var at := _mouse + Vector2(16, -14)
		ci.draw_string_outline(font, at, part_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 6, Color.WHITE)
		ci.draw_string(font, at, part_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, BLUE)


## The flat's furniture, made once (a texture made inside `_draw` would be gone before the frame is drawn).
static var _furniture := {}


static func _art(id: String) -> Texture2D:
	if not _furniture.has(id):
		match id:
			"rug":
				_furniture[id] = InteriorArt.rug()
			"sofa":
				_furniture[id] = InteriorArt.sofa()
			"side_table":
				_furniture[id] = InteriorArt.side_table()
			_:
				_furniture[id] = InteriorArt.dining_table(true)
	return _furniture[id]


func _put(ci: Control, tex: Texture2D, bottom_left: Vector2, s: float) -> void:
	ci.draw_texture_rect(tex, Rect2(bottom_left - Vector2(0, tex.get_height() * s), tex.get_size() * s), false)


func stage_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_mouse = event.position
		return
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or _busy:
		return
	var p := _to_fort(event.position)
	match _tab:
		"couvertures", "structure", "dedans", "pancarte":
			var part := FortArt.part_at(fort, p)
			if part == "":
				return
			if _tab != "couvertures":
				_set_tab("couvertures")
			_drape(part)
		"pinces":
			_pin(p)


func _drape(part: String) -> void:
	if str(fort[part]) == _blanket:
		# The same one again: she takes it off; it slides down.
		Sfx.play("swoosh")
		_slip[part] = 0.0
		return
	Sfx.play("swoosh")
	fort[part] = _blanket
	_drop[part] = 0.0
	if part in ["gauche", "droite"] and _pins_on(part) == 0:
		_say("Belle couverture ! Oublie pas de la tenir avec une pince à linge.")
	elif part == "toit":
		_say("Le toit ! Je le coince avec les coussins du divan, y bougera pas.")
	elif part == "tapis":
		_say("Un plancher tout doux pour s'asseoir. Bonne idée !")


func _take_off(part: String) -> void:
	fort[part] = ""
	var pins: Array = fort.pins
	for i in range(pins.size() - 1, -1, -1):
		if str(pins[i][0]) == part:
			pins.remove_at(i)
	if _tab == "pinces":
		_build_side()


func _pin(p: Vector2) -> void:
	var pins: Array = fort.pins
	# On a pin: take it off.
	for i in pins.size():
		if FortArt.pin_point(fort, str(pins[i][0]), float(pins[i][1])).distance_to(p) < 12.0:
			pins.remove_at(i)
			Sfx.play("click")
			_build_side()
			return
	var near := FortArt.nearest_pin_line(fort, p)
	if float(near[2]) > 26.0:
		return
	if not FortArt.has(fort, str(near[0])):
		_say("Y a pas de couverture là ! Mets-en une avant de la pincer.")
		return
	pins.append([str(near[0]), float(near[1])])
	Sfx.play("knot")
	_build_side()


func _pins_on(part: String) -> int:
	var n := 0
	for pin: Array in fort.pins:
		if str(pin[0]) == part:
			n += 1
	return n


# ── Done ───────────────────────────────────────────────────────

func _restart() -> void:
	var keep := str(fort.frame)
	fort = FortArt.blank()
	fort.frame = keep
	_drop.clear()
	_slip.clear()
	Sfx.play("swoosh")
	_say("On recommence ! Les couvertures sont toutes revenues dans le panier.")
	_build_side()


func _finish() -> void:
	if _busy:
		return
	if not (FortArt.has(fort, "toit") or FortArt.has(fort, "gauche") or FortArt.has(fort, "droite")):
		_say("Une cabane sans couverture, c'est juste deux chaises, ma puce ! Va dans « Couvertures ».")
		return
	# A front blanket without a pin slides off.
	var loose: Array = []
	for part in ["gauche", "droite"]:
		if FortArt.has(fort, part) and _pins_on(part) == 0:
			loose.append(part)
	if not loose.is_empty():
		for part: String in loose:
			_slip[part] = 0.0
		Sfx.play("swoosh")
		_say("Oups ! Ça a glissé… Remets la couverture pis tiens-la avec une pince à linge !")
		_busy = true
		var wait := create_tween()
		wait.tween_interval(0.8)
		wait.tween_callback(func() -> void:
			_busy = false
			_set_tab("couvertures"))
		return
	if _sign_edit:
		fort.sign = _sign_edit.text.strip_edges().to_upper()
	Sfx.play("chime")
	_leave(fort)


func _leave(result: Dictionary) -> void:
	closed.emit(result.duplicate(true) if not result.is_empty() else {})
	queue_free()


# ── Little builders ─────────────────────────────────────────────

func _text(text: String, size := 18) -> Label:
	var l := _label(text, size, Color(BLUE, 0.85))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(520, 0)
	return l


func _toggle(text: String, on: bool, press: Callable, size: Vector2, font := 17) -> Button:
	var b := _button(text, font, func() -> void:
		Sfx.play("click")
		press.call(), size)
	if on:
		b.add_theme_stylebox_override("normal", _box(YELLOW, BLUE, 3, 14))
		b.add_theme_stylebox_override("focus", _box(YELLOW, BLUE, 3, 14))
	return b


func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


func _button(text: String, size: int, on_press: Callable, min_size := Vector2(120, 46)) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", BLUE)
	b.add_theme_stylebox_override("normal", _box(Color.WHITE, BLUE, 2, 14))
	b.add_theme_stylebox_override("hover", _box(Color("#FFF4C2"), BLUE, 2, 14))
	b.add_theme_stylebox_override("pressed", _box(YELLOW, BLUE, 2, 14))
	b.pressed.connect(on_press)
	return b


func _box(bg: Color, border: Color, width: int, radius: int) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.border_color = border
	b.set_border_width_all(width)
	b.set_corner_radius_all(radius)
	b.content_margin_left = 8
	b.content_margin_right = 8
	return b


class _Stage:
	extends Control
	var studio: FortStudio

	func _ready() -> void:
		texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

	func _draw() -> void:
		studio.paint_stage(self)

	func _gui_input(event: InputEvent) -> void:
		studio.stage_input(event)

	func _notification(what: int) -> void:
		if what == NOTIFICATION_MOUSE_EXIT:
			studio._mouse = Vector2(-1, -1)


## A blanket to pick: a swatch of its pattern, folded edge, outlined in yellow when chosen.
class _Swatch:
	extends Button
	var blanket := ""
	var chosen := false

	func _ready() -> void:
		texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		flat = true
		mouse_entered.connect(queue_redraw)
		mouse_exited.connect(queue_redraw)

	func _draw() -> void:
		var r := Rect2(Vector2(4, 4), size - Vector2(8, 8))
		if chosen:
			draw_rect(r.grow(3), Color("#FFD23F"))
		elif is_hovered():
			draw_rect(r.grow(2), Color("#1D4F91", 0.5))
		draw_texture_rect(FortArt.tile(blanket), r, true)
		# A fold across it, like a blanket out of the basket.
		draw_rect(Rect2(r.position + Vector2(0, r.size.y * 0.62), Vector2(r.size.x, 3)), Color(0, 0, 0, 0.18))
		draw_rect(Rect2(r.position + Vector2(0, r.size.y * 0.62 + 3), Vector2(r.size.x, 2)), Color(1, 1, 1, 0.25))
		draw_rect(r, Color("#1D4F91"), false, 1.5)

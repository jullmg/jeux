class_name ChalkStudio
extends CanvasLayer
## Drawing in chalk on the sidewalk in front of her house (`ChalkArt`). The three slabs seen from above, her fence along the
## top and the curb along the bottom; the box of chalk under them (`ChalkArt.COLORS`). Tools down the right:
##   Craie          the tip of a stick (three sizes): the chalk catches the bumps of the concrete and leaves the pores grey;
##   Craie couchée  the stick laid flat: a wide streak across the way she drags it;
##   Arc-en-ciel    the same wide streak in six colours side by side;
##   Doigt          her finger smudges the chalk along, softening it;
##   Eau            the sponge: the chalk washes off and the concrete stays dark and wet a moment;
##   Gabarits       a hopscotch (playable on the street afterwards), a sun, a heart, a star, a flower, a little person,
##                  drawn in chalk where she clicks;
##   Écrire         her words in fat chalk letters.
## "Oups !" goes back; "Tout laver" throws the bucket of water. `closed` gives {image, marelles} or {} if she gave up.

signal closed(result: Dictionary)

const BLUE := Color("#1D4F91")
const YELLOW := Color("#FFD23F")
const CREAM := Color("#F6EFE4")
const STAGE_POS := Vector2(24, 70)
const STAGE_SIZE := Vector2(744, 430)
## The canvas inside the stage (the slabs).
const CANVAS_AT := Vector2(12, 56)
const SIZES := [4.0, 8.0, 14.0]
const UNDO := 12
## A hopscotch box, in canvas px (about 40 cm: a slab is 240).
const HOP_BOX := 62.0
const TOOLS := [["craie", "Craie"], ["couchee", "Craie couchée"], ["arcenciel", "Arc-en-ciel"], ["doigt", "Doigt"], ["eau", "Eau"],
	["gabarits", "Gabarits"], ["ecrire", "Écrire"]]
const TEMPLATES := [["marelle", "Marelle"], ["soleil", "Soleil"], ["coeur", "Cœur"], ["etoile", "Étoile"], ["fleur", "Fleur"],
	["bonhomme", "Bonhomme"]]
const TIPS := {
	"craie": "Frotte la craie sur le béton ! Plus tu repasses, plus c'est coloré.",
	"couchee": "La craie couchée, c'est pour colorier des grands bouts vite vite.",
	"arcenciel": "Six craies collées ensemble : un arc-en-ciel d'un seul coup !",
	"doigt": "Avec mon doigt, j'estompe la craie. C'est tout doux… pis mes doigts sont tout poudrés !",
	"eau": "Un peu d'eau pis la craie s'en va. Le trottoir reste mouillé un p'tit bout.",
	"gabarits": "Choisis un dessin, pis clique sur le trottoir pour le tracer. Avec la marelle, je vais pouvoir jouer après !",
	"ecrire": "Écris un mot, pis clique sur le trottoir où tu le veux.",
}

var _layer: Image
var _tex: ImageTexture
var _grain := PackedFloat32Array()
var _stage: _Stage
var _side: VBoxContainer
var _tip: Label
var _box_row: _ChalkBox
var _tool := "craie"
var _color := 0
var _size := 1
var _template := "marelle"
var _words := "CHACHOUE"
var _marelles: Array = []
var _undo: Array = []
var _last := Vector2(-1, -1)
var _dir := Vector2.RIGHT
var _pressing := false
var _dirty := false
var _busy := false
var _mouse := Vector2(-1, -1)
var _carry: Array = []
var _wet: Array = []
var _time := 0.0
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	layer = 60


func _ready() -> void:
	add_to_group("modal")
	_rng.seed = 23
	_grain = ChalkArt.grain()
	var kept := ChalkArt.drawing()
	_layer = kept.duplicate() if kept else Image.create(ChalkArt.CANVAS.x, ChalkArt.CANVAS.y, false, Image.FORMAT_RGBA8)
	_layer.convert(Image.FORMAT_RGBA8)
	_tex = ImageTexture.create_from_image(_layer)
	_marelles = ChalkArt.marelles().duplicate(true)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var dim := ColorRect.new()
	dim.color = Color(0.08, 0.05, 0.12, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)
	var panel := Panel.new()
	panel.position = Vector2(20, 12)
	panel.size = Vector2(1240, 696)
	panel.add_theme_stylebox_override("panel", _box(CREAM, BLUE, 6, 26))
	root.add_child(panel)
	var title := _label("Les craies sur le trottoir", 30, BLUE)
	title.position = Vector2(0, 14)
	title.size = Vector2(1240, 44)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(title)
	var frame := Panel.new()
	frame.position = STAGE_POS - Vector2(6, 6)
	frame.size = STAGE_SIZE + Vector2(12, 12)
	frame.add_theme_stylebox_override("panel", _box(Color("#E9DFCB"), Color("#C8A27A"), 5, 12))
	panel.add_child(frame)
	_stage = _Stage.new()
	_stage.studio = self
	_stage.position = STAGE_POS
	_stage.size = STAGE_SIZE
	_stage.clip_contents = true
	_stage.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_child(_stage)
	_box_row = _ChalkBox.new()
	_box_row.studio = self
	_box_row.position = Vector2(STAGE_POS.x, 516)
	_box_row.size = Vector2(STAGE_SIZE.x, 104)
	panel.add_child(_box_row)
	var tools := GridContainer.new()
	tools.columns = 2
	tools.position = Vector2(796, 66)
	tools.add_theme_constant_override("h_separation", 8)
	tools.add_theme_constant_override("v_separation", 8)
	tools.name = "Tools"
	panel.add_child(tools)
	_side = VBoxContainer.new()
	_side.position = Vector2(796, 290)
	_side.custom_minimum_size = Vector2(420, 0)
	_side.add_theme_constant_override("separation", 8)
	panel.add_child(_side)
	_tip = _label("", 17, Color(BLUE, 0.9))
	_tip.position = Vector2(796, 470)
	_tip.size = Vector2(420, 90)
	_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(_tip)
	var bar := HBoxContainer.new()
	bar.position = Vector2(796, 630)
	bar.add_theme_constant_override("separation", 8)
	panel.add_child(bar)
	bar.add_child(_button("Oups !", 17, _take_back, Vector2(96, 48)))
	bar.add_child(_button("Tout laver", 17, _wash_all, Vector2(112, 48)))
	bar.add_child(_button("Annuler", 17, func() -> void: _leave({}), Vector2(96, 48)))
	var done := _button("C'est fini !", 19, _finish, Vector2(108, 48))
	done.add_theme_stylebox_override("normal", _box(YELLOW, BLUE, 3, 14))
	bar.add_child(done)
	_set_tool("craie")


func _process(delta: float) -> void:
	_time += delta
	if _dirty:
		_dirty = false
		_tex.update(_layer)
	for w: Array in _wet:
		w[2] = float(w[2]) - delta / 3.0
	_wet = _wet.filter(func(w: Array) -> bool: return float(w[2]) > 0.0)
	_stage.queue_redraw()


func _set_tool(id: String) -> void:
	_tool = id
	var tools := _stage.get_parent().get_node("Tools")
	for c in tools.get_children():
		c.queue_free()
	for t: Array in TOOLS:
		var tid := str(t[0])
		tools.add_child(_toggle(str(t[1]), tid == _tool, func() -> void: _set_tool(tid), Vector2(206, 46), 17))
	_tip.text = str(TIPS[id])
	_build_side()


func _build_side() -> void:
	for c in _side.get_children():
		c.queue_free()
	match _tool:
		"craie", "doigt", "eau":
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			for i in SIZES.size():
				row.add_child(_toggle(["Fin", "Moyen", "Gros"][i], i == _size, func() -> void:
					_size = i
					_build_side(), Vector2(130, 44), 17))
			_side.add_child(row)
		"gabarits":
			var grid := GridContainer.new()
			grid.columns = 3
			grid.add_theme_constant_override("h_separation", 8)
			grid.add_theme_constant_override("v_separation", 8)
			for t: Array in TEMPLATES:
				var tid := str(t[0])
				grid.add_child(_toggle(str(t[1]), tid == _template, func() -> void:
					_template = tid
					_build_side(), Vector2(134, 44), 17))
			_side.add_child(grid)
		"ecrire":
			var edit := LineEdit.new()
			edit.text = _words
			edit.max_length = 16
			edit.custom_minimum_size = Vector2(420, 50)
			edit.add_theme_font_size_override("font_size", 22)
			edit.add_theme_color_override("font_color", BLUE)
			edit.text_changed.connect(func(t: String) -> void: _words = t)
			_side.add_child(edit)


# ── The stage ──────────────────────────────────────────────────

func paint_stage(ci: Control) -> void:
	var w := STAGE_SIZE.x
	# Along the top: her little iron fence over the garden bed, the leaves of the season.
	ci.draw_rect(Rect2(0, 0, w, CANVAS_AT.y), Color("#5E4A36"))
	_garden(ci, w)
	for x in range(0, int(w), 16):
		ci.draw_rect(Rect2(x, 4, 3, CANVAS_AT.y - 8.0), Color("#1E1E22"))
	ci.draw_rect(Rect2(0, 4, w, 4), Color("#1E1E22"))
	ci.draw_rect(Rect2(0, CANVAS_AT.y - 10.0, w, 4), Color("#1E1E22"))
	ci.draw_rect(Rect2(0, CANVAS_AT.y - 4.0, w, 4), Color(0, 0, 0, 0.25))
	# The slabs and her chalk on them.
	var at := CANVAS_AT
	ci.draw_texture(ChalkArt.concrete(), at)
	for wet: Array in _wet:
		ci.draw_circle(at + (wet[0] as Vector2), float(wet[1]), Color(0.25, 0.23, 0.2, 0.35 * float(wet[2])))
	ci.draw_texture(_tex, at)
	# The curb and a bit of the street.
	var below := at.y + ChalkArt.CANVAS.y
	ci.draw_rect(Rect2(0, below, w, 10), Color("#E2DDD4"))
	ci.draw_rect(Rect2(0, below + 10.0, w, 14), Color("#BDB6AB"))
	ci.draw_rect(Rect2(0, below + 24.0, w, STAGE_SIZE.y - below - 24.0), Color("#5A5956"))
	# Where the tool is.
	if _mouse.x >= 0.0 and not _busy:
		var p := _mouse
		match _tool:
			"craie", "doigt", "eau":
				ci.draw_arc(p, SIZES[_size] * (2.0 if _tool == "eau" else 1.0) + 1.0, 0.0, TAU, 24, Color(BLUE, 0.7), 1.5)
			"couchee", "arcenciel":
				var n := _dir.orthogonal() * 16.0
				ci.draw_line(p - n, p + n, Color(BLUE, 0.7), 2.0)
			"gabarits":
				ci.draw_arc(p, 40.0, 0.0, TAU, 32, Color(BLUE, 0.5), 1.5)
				if _template == "marelle":
					ci.draw_rect(Rect2(p - Vector2(20, HOP_BOX), Vector2(HOP_BOX * 7.4, HOP_BOX * 2.0)), Color(BLUE, 0.4), false, 1.5)
			"ecrire":
				ci.draw_string(ThemeDB.fallback_font, p + Vector2(0, 18), _words, HORIZONTAL_ALIGNMENT_LEFT, -1, 50, Color(Color(ChalkArt.COLORS[_color]), 0.35))


## The garden bed behind her fence: real leaves, lit from the upper left (snow in winter), the same draws every season.
func _garden(ci: Control, w: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	var colors: Array = {"spring": ["#5FA048", "#7CC25A", "#4E8A3E"], "summer": ["#3E7A34", "#5FA048", "#4E8A3E"],
		"autumn": ["#C8642C", "#E0A030", "#8E9A3A", "#B5442E"], "winter": []}.get(Season.current, ["#5FA048", "#4E8A3E"])
	for i in 260:
		var p := Vector2(rng.randf_range(-6.0, w + 6.0), rng.randf_range(10.0, CANVAS_AT.y - 6.0))
		var a := rng.randf_range(-PI, PI)
		var c := rng.randi_range(0, 3)
		var flower := rng.randf() < 0.06
		if colors.is_empty():
			continue
		var col := Color(str(colors[c % colors.size()]))
		if p.y < 26.0:
			col = col.lightened(0.12)
		var d := Vector2(cos(a), sin(a))
		var n := d.orthogonal()
		var leaf := PackedVector2Array([p - d * 7.0, p - d * 2.0 + n * 3.6, p + d * 7.0, p - d * 2.0 - n * 3.6])
		ci.draw_colored_polygon(leaf, col)
		ci.draw_line(p - d * 6.0, p + d * 5.0, col.darkened(0.25), 0.8)
		if flower and Season.current in ["spring", "summer"]:
			for k in 5:
				ci.draw_circle(p + Vector2(cos(TAU * k / 5.0), sin(TAU * k / 5.0)) * 3.2, 2.4, Color("#FF8FC8"))
			ci.draw_circle(p, 1.6, Color("#FFE066"))
	if colors.is_empty():
		ci.draw_rect(Rect2(0, 12, w, CANVAS_AT.y - 20.0), Color("#F4F6FA"))


func stage_input(event: InputEvent) -> void:
	if _busy:
		return
	if event is InputEventMouseMotion:
		var p: Vector2 = event.position
		if _mouse.x >= 0.0 and p.distance_to(_mouse) > 2.0:
			_dir = _dir.lerp((p - _mouse).normalized(), 0.35).normalized()
		_mouse = p
		if _pressing:
			_stroke_to(p - CANVAS_AT)
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var c: Vector2 = event.position - CANVAS_AT
		if event.pressed:
			if c.x < 0.0 or c.y < 0.0 or c.x >= ChalkArt.CANVAS.x or c.y >= ChalkArt.CANVAS.y:
				return
			_snap()
			match _tool:
				"gabarits":
					_draw_template(c)
					return
				"ecrire":
					_write(c)
					return
			_pressing = true
			_last = c
			if _tool == "doigt":
				_pick_up(c)
			_dab(c)
		else:
			_pressing = false
			_last = Vector2(-1, -1)


func _stroke_to(c: Vector2) -> void:
	if _last.x < 0.0:
		_last = c
	var step := maxf(1.5, _radius() * 0.35)
	var d := _last.distance_to(c)
	var n := int(d / step)
	for i in range(1, n + 1):
		_dab(_last.lerp(c, float(i) / n))
	if n > 0:
		_last = c


func _radius() -> float:
	return SIZES[_size] * (2.0 if _tool == "eau" else 1.0)


func _dab(c: Vector2) -> void:
	match _tool:
		"craie":
			_chalk(c, SIZES[_size], Color(ChalkArt.COLORS[_color]), 0.5)
		"couchee", "arcenciel":
			var n := _dir.orthogonal()
			for k in 9:
				var off := (k - 4) * 3.6
				var col := Color(ChalkArt.COLORS[_color]) if _tool == "couchee" else Color(ChalkArt.RAINBOW[clampi(int((k / 9.0) * 6.0), 0, 5)])
				_chalk(c + n * off, 3.2, col, 0.32)
		"doigt":
			_smudge(c)
		"eau":
			_wash(c, _radius())
	_dirty = true


## Chalk on the concrete: how much stays depends on the bump under it (`ChalkArt.grain`); it builds up stroke after stroke.
func _chalk(c: Vector2, r: float, col: Color, strength: float) -> void:
	var w := ChalkArt.CANVAS.x
	var h := ChalkArt.CANVAS.y
	var x0 := maxi(0, int(c.x - r - 1.0))
	var x1 := mini(w - 1, int(c.x + r + 1.0))
	var y0 := maxi(0, int(c.y - r - 1.0))
	var y1 := mini(h - 1, int(c.y + r + 1.0))
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var d := Vector2(x + 0.5, y + 0.5).distance_to(c)
			if d > r:
				continue
			var edge := clampf((r - d) / maxf(1.0, r * 0.45), 0.0, 1.0)
			var g := _grain[y * w + x]
			var a := strength * edge * clampf(g * 1.5 - 0.25, 0.0, 1.0) * (0.7 + 0.3 * _rng.randf())
			if a <= 0.01:
				continue
			var old := _layer.get_pixel(x, y)
			var out_a := minf(0.95, old.a + a * (1.0 - old.a * 0.7))
			var mix := a / maxf(out_a, 0.01)
			var rgb := Color(old.r, old.g, old.b).lerp(col, clampf(mix, 0.0, 1.0)) if old.a > 0.01 else col
			_layer.set_pixel(x, y, Color(rgb.r, rgb.g, rgb.b, out_a))


## The finger: what is under it is picked up and carried along (`_carry`, a patch round the finger).
func _pick_up(c: Vector2) -> void:
	_carry.clear()
	var r := int(SIZES[_size] + 2.0)
	for dy in range(-r, r + 1):
		for dx in range(-r, r + 1):
			_carry.append(_pixel(Vector2i(int(c.x) + dx, int(c.y) + dy)))


func _smudge(c: Vector2) -> void:
	var r := int(SIZES[_size] + 2.0)
	var i := 0
	for dy in range(-r, r + 1):
		for dx in range(-r, r + 1):
			var p := Vector2i(int(c.x) + dx, int(c.y) + dy)
			var d := Vector2(dx, dy).length()
			if d <= r and p.x >= 0 and p.y >= 0 and p.x < ChalkArt.CANVAS.x and p.y < ChalkArt.CANVAS.y and i < _carry.size():
				var k := 0.45 * (1.0 - d / (r + 1.0))
				var here := _layer.get_pixel(p.x, p.y)
				var held: Color = _carry[i]
				var out := here.lerp(held, k) if held.a > 0.01 or here.a > 0.01 else here
				out.a *= 0.985
				_layer.set_pixel(p.x, p.y, out)
				_carry[i] = held.lerp(here, 0.2)
			i += 1


func _pixel(p: Vector2i) -> Color:
	if p.x < 0 or p.y < 0 or p.x >= ChalkArt.CANVAS.x or p.y >= ChalkArt.CANVAS.y:
		return Color(0, 0, 0, 0)
	return _layer.get_pixel(p.x, p.y)


func _wash(c: Vector2, r: float) -> void:
	var x0 := maxi(0, int(c.x - r))
	var x1 := mini(ChalkArt.CANVAS.x - 1, int(c.x + r))
	var y0 := maxi(0, int(c.y - r))
	var y1 := mini(ChalkArt.CANVAS.y - 1, int(c.y + r))
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var d := Vector2(x + 0.5, y + 0.5).distance_to(c)
			if d > r:
				continue
			var px := _layer.get_pixel(x, y)
			if px.a <= 0.0:
				continue
			px.a *= lerpf(0.25, 1.0, clampf(d / r, 0.0, 1.0) * clampf(d / r, 0.0, 1.0))
			_layer.set_pixel(x, y, px)
	if _wet.is_empty() or (_wet[_wet.size() - 1][0] as Vector2).distance_to(c) > r * 0.5:
		_wet.append([c, r * 1.1, 1.0])
		if _wet.size() % 6 == 0:
			Sfx.play("drip")


# ── Templates ──────────────────────────────────────────────────

func _line(a: Vector2, b: Vector2, col: Color) -> void:
	var n := maxi(1, int(a.distance_to(b) / 1.6))
	for i in n + 1:
		_chalk(a.lerp(b, float(i) / n), 3.4, col, 0.55)


func _poly(pts: Array, col: Color, closed := true) -> void:
	for i in pts.size() - (0 if closed else 1):
		_line(pts[i], pts[(i + 1) % pts.size()], col)


func _circle_pts(c: Vector2, r: float, n := 40) -> Array:
	var pts: Array = []
	for i in n:
		pts.append(c + Vector2(cos(TAU * i / n), sin(TAU * i / n)) * r)
	return pts


func _draw_template(c: Vector2) -> void:
	var col := Color(ChalkArt.COLORS[_color])
	Sfx.play("swoosh")
	match _template:
		"marelle":
			_hopscotch(c, col)
		"soleil":
			_poly(_circle_pts(c, 32.0), col)
			for i in 12:
				var a := TAU * i / 12.0
				_line(c + Vector2(cos(a), sin(a)) * 42.0, c + Vector2(cos(a), sin(a)) * (58.0 if i % 2 == 0 else 52.0), col)
			_chalk(c + Vector2(-11, -6), 3.0, col, 0.7)
			_chalk(c + Vector2(11, -6), 3.0, col, 0.7)
			_poly([c + Vector2(-13, 8), c + Vector2(-6, 15), c + Vector2(6, 15), c + Vector2(13, 8)], col, false)
		"coeur":
			var pts: Array = []
			for i in 48:
				var t := TAU * i / 48.0
				pts.append(c + Vector2(16.0 * pow(sin(t), 3.0), -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))) * 3.2)
			_poly(pts, col)
		"etoile":
			var pts: Array = []
			for i in 10:
				var a := -PI / 2.0 + TAU * i / 10.0
				pts.append(c + Vector2(cos(a), sin(a)) * (52.0 if i % 2 == 0 else 22.0))
			_poly(pts, col)
		"fleur":
			_poly(_circle_pts(c, 12.0, 20), col)
			for i in 6:
				var a := TAU * i / 6.0
				_poly(_circle_pts(c + Vector2(cos(a), sin(a)) * 27.0, 14.0, 22), col)
			_line(c + Vector2(0, 42), c + Vector2(4, 100), Color(ChalkArt.COLORS[8]))
		"bonhomme":
			_poly(_circle_pts(c + Vector2(0, -40), 16.0, 24), col)
			_line(c + Vector2(0, -24), c + Vector2(0, 20), col)
			_line(c + Vector2(-28, -10), c + Vector2(28, -10), col)
			_line(c + Vector2(0, 20), c + Vector2(-18, 52), col)
			_line(c + Vector2(0, 20), c + Vector2(18, 52), col)
			_chalk(c + Vector2(-6, -44), 2.2, col, 0.8)
			_chalk(c + Vector2(6, -44), 2.2, col, 0.8)
			_poly([c + Vector2(-7, -34), c + Vector2(0, -31), c + Vector2(7, -34)], col, false)
	_dirty = true


## The hopscotch laid along the sidewalk: 1, 2, 3, then 4-5 side by side, 6, 7-8, and the sky at the end, its numbers in chalk.
func _hopscotch(c: Vector2, col: Color) -> void:
	var s := HOP_BOX
	var x := clampf(c.x - 20.0, 4.0, ChalkArt.CANVAS.x - s * 7.5 - 4.0)
	var y := clampf(c.y, s + 4.0, ChalkArt.CANVAS.y - s - 4.0)
	# [column, row (-1 far, 0 middle, 1 near), number]
	var boxes := [[0, 0, 1], [1, 0, 2], [2, 0, 3], [3, -1, 4], [3, 1, 5], [4, 0, 6], [5, -1, 7], [5, 1, 8]]
	for b: Array in boxes:
		var bx := x + float(b[0]) * s
		var top := y - s * 0.5 if int(b[1]) == 0 else (y - s if int(b[1]) < 0 else y)
		_poly([Vector2(bx, top), Vector2(bx + s, top), Vector2(bx + s, top + s), Vector2(bx, top + s)], col)
		_digit(int(b[2]), Vector2(bx + s * 0.5, top + s * 0.5), s * 0.3, col)
	# The sky: a half circle closing it.
	var sky_x := x + 6.0 * s
	var arc: Array = []
	for i in 21:
		var a := -PI / 2.0 + PI * i / 20.0
		arc.append(Vector2(sky_x, y) + Vector2(cos(a) * s * 1.4, sin(a) * s))
	_poly(arc, col, false)
	_line(Vector2(sky_x, y - s), Vector2(sky_x, y + s), col)
	_marelles.append([x, y - s, s * 7.4, s * 2.0])
	Sfx.play("chime")
	_tip.text = "Une marelle ! Quand j'aurai fini, je pourrai jouer dessus."


## A number in chalk strokes (seven segments, rounded by the chalk).
func _digit(n: int, c: Vector2, h: float, col: Color) -> void:
	var w := h * 0.6
	var segs := {"a": [Vector2(-w, -h), Vector2(w, -h)], "b": [Vector2(w, -h), Vector2(w, 0)], "c": [Vector2(w, 0), Vector2(w, h)],
		"d": [Vector2(-w, h), Vector2(w, h)], "e": [Vector2(-w, 0), Vector2(-w, h)], "f": [Vector2(-w, -h), Vector2(-w, 0)], "g": [Vector2(-w, 0), Vector2(w, 0)]}
	var on := {1: "bc", 2: "abged", 3: "abgcd", 4: "fgbc", 5: "afgcd", 6: "afgedc", 7: "abc", 8: "abcdefg"}
	for s in str(on.get(n, "")):
		var seg: Array = segs[s]
		var a: Vector2 = seg[0]
		var b: Vector2 = seg[1]
		var k := maxi(1, int(a.distance_to(b) / 1.5))
		for i in k + 1:
			_chalk(c + a.lerp(b, float(i) / k), 2.2, col, 0.6)


## Her words in fat chalk letters: the font drawn once by a little SubViewport, then laid on the concrete as chalk.
func _write(c: Vector2) -> void:
	var words := _words.strip_edges()
	if words == "":
		return
	_busy = true
	var size := 54
	var font := ThemeDB.fallback_font
	var text_size := font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size)
	var vp := SubViewport.new()
	vp.size = Vector2i(int(text_size.x) + 16, size + 24)
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(vp)
	var label := Label.new()
	label.text = words
	label.position = Vector2(8, 4)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color.WHITE)
	vp.add_child(label)
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	vp.queue_free()
	img.convert(Image.FORMAT_RGBA8)
	var col := Color(ChalkArt.COLORS[_color])
	var origin := c - Vector2(img.get_width(), img.get_height()) * Vector2(0.0, 0.5)
	for y in img.get_height():
		for x in img.get_width():
			var a := img.get_pixel(x, y).a
			if a < 0.35:
				continue
			var p := Vector2i(int(origin.x) + x, int(origin.y) + y)
			if p.x < 0 or p.y < 0 or p.x >= ChalkArt.CANVAS.x or p.y >= ChalkArt.CANVAS.y:
				continue
			var g := _grain[p.y * ChalkArt.CANVAS.x + p.x]
			var k := clampf(g * 1.7 + 0.15, 0.0, 1.0) * (0.8 + 0.2 * _rng.randf())
			if k <= 0.05:
				continue
			var old := _layer.get_pixel(p.x, p.y)
			var out := old.lerp(Color(col.r, col.g, col.b, 0.95), k) if old.a > 0.01 else Color(col.r, col.g, col.b, 0.95 * k)
			_layer.set_pixel(p.x, p.y, out)
	Sfx.play("swoosh")
	_dirty = true
	_busy = false


# ── Back, wash, done ────────────────────────────────────────────

func _snap() -> void:
	_undo.append([_layer.duplicate(), _marelles.duplicate(true)])
	if _undo.size() > UNDO:
		_undo.pop_front()


func _take_back() -> void:
	if _undo.is_empty() or _busy:
		return
	var last: Array = _undo.pop_back()
	_layer = last[0]
	_marelles = last[1]
	_tex.set_image(_layer)
	Sfx.play("click")


func _wash_all() -> void:
	if _busy:
		return
	_snap()
	_layer = Image.create(ChalkArt.CANVAS.x, ChalkArt.CANVAS.y, false, Image.FORMAT_RGBA8)
	_tex.set_image(_layer)
	_marelles.clear()
	for i in 14:
		_wet.append([Vector2(_rng.randf_range(40, 680), _rng.randf_range(30, 290)), _rng.randf_range(60, 110), 1.0])
	Sfx.play("bloop")
	_tip.text = "Splash ! Un seau d'eau, pis le trottoir est tout propre."


func _finish() -> void:
	if _busy:
		return
	_leave({"image": _layer, "marelles": _marelles})


func _leave(result: Dictionary) -> void:
	closed.emit(result)
	queue_free()


# ── Little builders ─────────────────────────────────────────────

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
	var studio: ChalkStudio

	func _draw() -> void:
		studio.paint_stage(self)

	func _gui_input(event: InputEvent) -> void:
		studio.stage_input(event)

	func _notification(what: int) -> void:
		if what == NOTIFICATION_MOUSE_EXIT:
			studio._mouse = Vector2(-1, -1)
			studio._pressing = false


## The box of sidewalk chalk: fat round sticks of every colour, the chosen one lifted out; a click picks one.
class _ChalkBox:
	extends Control
	var studio: ChalkStudio

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _draw() -> void:
		var n := ChalkArt.COLORS.size()
		draw_rect(Rect2(Vector2(0, 30), Vector2(size.x, size.y - 30)), Color("#E9C46A"))
		draw_rect(Rect2(Vector2(0, 30), Vector2(size.x, 8)), Color("#F4D58D"))
		draw_rect(Rect2(Vector2(0, 30), Vector2(size.x, size.y - 30)), Color("#B88A2E"), false, 2.0)
		var step := size.x / n
		for i in n:
			var c := Color(ChalkArt.COLORS[i])
			var lift := 22.0 if i == studio._color else 0.0
			var x := step * (i + 0.5)
			var r := Rect2(x - 16.0, 14.0 - lift, 32.0, 70.0)
			draw_rect(Rect2(r.position + Vector2(3, 3), r.size), Color(0, 0, 0, 0.18))
			draw_rect(r, c)
			draw_rect(Rect2(r.position, Vector2(9, r.size.y)), c.lightened(0.25))
			draw_rect(Rect2(r.position + Vector2(r.size.x - 7, 0), Vector2(7, r.size.y)), c.darkened(0.12))
			# The worn, rounded tip with its dust.
			draw_circle(Vector2(x, r.position.y), 16.0, c)
			draw_circle(Vector2(x - 5, r.position.y - 4), 5.0, c.lightened(0.3))
			if i == studio._color:
				draw_arc(Vector2(x, r.position.y + 30), 30.0, 0.0, TAU, 24, Color("#1D4F91"), 2.5)
		# The box's front.
		draw_rect(Rect2(Vector2(0, 62), Vector2(size.x, size.y - 62)), Color("#E9C46A"))
		draw_rect(Rect2(Vector2(0, 62), Vector2(size.x, 4)), Color("#F7DE9C"))
		draw_string(ThemeDB.fallback_font, Vector2(size.x / 2.0 - 120.0, 94), "CRAIES DE TROTTOIR", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#B5442E"))

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			var i := int(event.position.x / (size.x / ChalkArt.COLORS.size()))
			studio._color = clampi(i, 0, ChalkArt.COLORS.size() - 1)
			Sfx.play("click")
			queue_redraw()

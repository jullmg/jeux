class_name FortInside
extends CanvasLayer
## Inside her blanket fort (`FortArt`): we sit at the back and look out through the door, the two front blankets glowing with
## the salon's light behind them, the roof over our heads, her floor blanket and what she brought in. She sits on the floor in
## the middle. What there is to do comes from what she brought (`FortArt.INSIDE`):
##   the books (the `BookReader`), the flashlight (everything goes dark but its round of light, which follows the mouse; then
##   shadow puppets on the blankets, `Sleepover.ShadowShow`, a click for the next animal), the fairy lights and the lantern
##   (on and off, a click on the garland changes its colours), a snack, a hug for her plush, Maman or Papa invited in (they
##   crawl through the door and sit down with her; a click for a word), a nap, and out.
## Layer 58: under the book reader and the cards, over the flat.

signal closed

const VIEW := Vector2(1280, 720)
## The front wall seen from inside (the two blankets either side of the door).
const L := 290.0
const R := 990.0
const T := 150.0
const B := 560.0
const SEAT := Vector2(640, 648)
## Where the things she brought lie round her.
const LANTERN_AT := Vector2(1222, 640)
const SNACK_AT := Vector2(1100, 648)
const PLUSH_AT := Vector2(452, 596)
const MOI := ["J'adore ma cabane !", "C'est ma cachette secrète.", "Personne peut me trouver ici !", "On est ben, là, han ?",
	"Chut… j'écoute les bruits de la maison."]
const GUEST_LINES := {
	"maman": ["C'est donc ben cute, icitte !", "On se croirait en camping !", "Je resterais ici toute la journée, moi.", "Chut… c'est notre cachette secrète."],
	"papa": ["Une vraie cabane de pro !", "Fais attention à ma tête, chu grand, moi !", "Quand j'étais petit, je faisais des cabanes de même avec ton oncle.",
		"On se raconte une histoire de peur ? Hi hi !"],
}
const COME_IN := {"maman": "Toc toc ! Y a-tu de la place pour moi ?", "papa": "Toc toc ! C'est-tu ici, le club secret ?"}
const SHADOW_WORDS := {"rabbit": "Regarde ! Un lapin qui mange une carotte !", "bird": "Un hibou qui vole… hou hou !", "dog": "Pis un loup ! Wouuuh !"}

var fort: Dictionary
## Who can be invited in (the parents at home): "maman", "papa".
var parents: Array = []
var look: CharacterLook
## Maman or Papa, asked from their card, crawls in after her ("maman", "papa" or "").
var invite := ""

var _view: _View
var _world: Node2D
var _over: _Over
var _talk: Node2D
var _dark: ColorRect
var _dark_mat: ShaderMaterial
var _bar: HFlowContainer
var _charlotte: Character
var _guest: Character
var _guest_id := ""
var _guest_line := 0
var _moi_line := 0
var _lights := false
var _lantern := false
var _lamp := false
var _nap := false
var _shadow: Sleepover.ShadowShow
var _shadow_i := 0
var _light_set := 0
var _mouse := Vector2(640, 330)
var _time := 0.0
var _darkness := 0.0
var _busy := false
var _spots := {}


func _init() -> void:
	layer = 58


func _ready() -> void:
	add_to_group("modal")
	_lights = FortArt.brought(fort, "lumieres")
	_lantern = FortArt.brought(fort, "lanterne")
	_light_set = maxi(0, FortArt.LIGHTS.map(func(l: Array) -> String: return str(l[0])).find(str(fort.get("lights", "multi"))))
	_view = _View.new()
	_view.inside = self
	_view.size = VIEW
	_view.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_view)
	_world = Node2D.new()
	add_child(_world)
	_charlotte = Character.new()
	_charlotte.look = look if look else CharacterLook.charlotte()
	_charlotte.scale = Vector2.ONE * 0.95
	_charlotte.position = SEAT
	_charlotte.facing = 1
	_world.add_child(_charlotte)
	_sit(_charlotte)
	_dark = ColorRect.new()
	_dark.size = VIEW
	_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dark_mat = ShaderMaterial.new()
	_dark_mat.shader = load("res://shaders/flashlight.gdshader")
	_dark.material = _dark_mat
	add_child(_dark)
	_over = _Over.new()
	_over.inside = self
	_over.size = VIEW
	_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_over)
	_talk = Node2D.new()
	add_child(_talk)
	var strip := ColorRect.new()
	strip.color = Color(0.1, 0.06, 0.1, 0.55)
	strip.position = Vector2(0, 664)
	strip.size = Vector2(VIEW.x, 56)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(strip)
	_bar = HFlowContainer.new()
	_bar.position = Vector2(14, 670)
	_bar.size = Vector2(VIEW.x - 28, 44)
	_bar.add_theme_constant_override("h_separation", 8)
	_bar.alignment = FlowContainer.ALIGNMENT_CENTER
	add_child(_bar)
	_build_bar()
	var fade := ColorRect.new()
	fade.color = Color.BLACK
	fade.size = VIEW
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fade)
	var tw := create_tween()
	tw.tween_property(fade, "modulate:a", 0.0, 0.5)
	tw.tween_callback(fade.queue_free)
	tw.tween_callback(func() -> void: _say(_charlotte, "Me voilà dans ma cabane !", 2.4))
	if invite != "":
		tw.tween_interval(1.2)
		tw.tween_callback(func() -> void: _invite(invite))


func _process(delta: float) -> void:
	_time += delta
	var goal := 0.0
	if not _lights:
		goal = 0.38 if (FortArt.has(fort, "gauche") and FortArt.has(fort, "droite")) else 0.22
		if _lantern:
			goal -= 0.2
	if _lamp:
		goal = 0.9
	if _nap:
		goal = 0.86
	_darkness = move_toward(_darkness, goal, delta * 1.6)
	_dark_mat.set_shader_parameter("amount", _darkness)
	_dark_mat.set_shader_parameter("spot", _mouse)
	_dark_mat.set_shader_parameter("radius", 150.0 if _lamp else 0.0)
	if _shadow:
		_shadow.position = _shadow.position.lerp(_beam_on_wall(), minf(1.0, delta * 10.0))
	_over.queue_redraw()


# ── The bar of things to do ─────────────────────────────────────

func _build_bar() -> void:
	for c in _bar.get_children():
		c.queue_free()
	if FortArt.brought(fort, "livres"):
		_bar.add_child(_button("Lire", _read))
	if FortArt.brought(fort, "lampe"):
		_bar.add_child(_button(("Éteindre la lampe" if _lamp else "Lampe de poche"), _toggle_lamp))
		if _lamp:
			_bar.add_child(_button("Ombres chinoises", _next_shadow))
	if FortArt.brought(fort, "lumieres"):
		_bar.add_child(_button("Lumières : " + ("ON" if _lights else "OFF"), func() -> void:
			_lights = not _lights
			Sfx.play("click")
			_build_bar()))
	if FortArt.brought(fort, "lanterne"):
		_bar.add_child(_button("Lanterne : " + ("ON" if _lantern else "OFF"), func() -> void:
			_lantern = not _lantern
			Sfx.play("click")
			_build_bar()))
	if FortArt.brought(fort, "collation"):
		_bar.add_child(_button("Collation", _snack))
	if FortArt.brought(fort, "toutou"):
		_bar.add_child(_button("Câlin au toutou", _hug_plush))
	if _guest_id == "":
		for who: String in parents:
			_bar.add_child(_button("Inviter " + ("Maman" if who == "maman" else "Papa"), func() -> void: _invite(who)))
	_bar.add_child(_button("Faire dodo", _take_a_nap))
	var out := _button("Sortir", _leave)
	out.add_theme_stylebox_override("normal", _box(Color("#FFD23F"), Color("#1D4F91"), 2, 12))
	_bar.add_child(out)


func _button(text: String, press: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 40)
	b.add_theme_font_size_override("font_size", 17)
	b.add_theme_color_override("font_color", Color("#1D4F91"))
	b.add_theme_stylebox_override("normal", _box(Color.WHITE, Color("#1D4F91"), 2, 12))
	b.add_theme_stylebox_override("hover", _box(Color("#FFF4C2"), Color("#1D4F91"), 2, 12))
	b.add_theme_stylebox_override("pressed", _box(Color("#FFD23F"), Color("#1D4F91"), 2, 12))
	b.pressed.connect(func() -> void:
		if not _busy:
			press.call())
	return b


func _box(bg: Color, border: Color, width: int, radius: int) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.border_color = border
	b.set_border_width_all(width)
	b.set_corner_radius_all(radius)
	b.content_margin_left = 12
	b.content_margin_right = 12
	return b


# ── What she does ──────────────────────────────────────────────

func _read() -> void:
	_busy = true
	Sfx.play("page")
	var books := BookReader.new()
	books.closed.connect(func() -> void:
		_busy = false
		_say(_charlotte, "C'est encore plus beau à lire dans une cabane !", 3.0))
	get_parent().add_child(books)


func _toggle_lamp() -> void:
	_lamp = not _lamp
	Sfx.play("click")
	if _lamp:
		_say(_charlotte, "Clic ! Ma lampe de poche…", 2.0)
	else:
		_stop_shadow()
	_build_bar()


func _beam_on_wall() -> Vector2:
	return Vector2(clampf(_mouse.x, L + 110.0, R - 110.0), clampf(_mouse.y, T + 70.0, B - 110.0))


func _next_shadow() -> void:
	var kinds := ["rabbit", "bird", "dog"]
	var kind: String = kinds[_shadow_i % kinds.size()]
	_shadow_i += 1
	if _shadow == null:
		_shadow = Sleepover.ShadowShow.new()
		_shadow.position = _beam_on_wall()
		add_child(_shadow)
		move_child(_shadow, _over.get_index() + 1)
	_shadow.kind = kind
	_charlotte.express("laugh", 1.6)
	_say(_charlotte, str(SHADOW_WORDS[kind]), 2.4)
	if _guest:
		var guest_says := {"rabbit": "Ha ha ! Y est ben cute !", "bird": "Hou hou ! Tu m'as fait peur !", "dog": "Aouuuh ! Bravo, Chachoue !"}
		var tw := create_tween()
		tw.tween_interval(2.0)
		tw.tween_callback(func() -> void:
			if _guest:
				_guest.express("laugh", 1.6)
				_say(_guest, str(guest_says[kind]), 2.2))


func _stop_shadow() -> void:
	if _shadow:
		_shadow.queue_free()
		_shadow = null


func _snack() -> void:
	Sfx.play("miam")
	_charlotte.express("yum", 2.6)
	_say(_charlotte, ["Des craquelins ! Crountch, crountch !", "Une collation de cabane, c'est meilleur !", "Miam ! Des raisins secs !"][_moi_line % 3], 2.6)
	_moi_line += 1
	if _guest:
		var tw := create_tween()
		tw.tween_interval(2.4)
		tw.tween_callback(func() -> void:
			if _guest:
				_guest.express("yum", 2.0)
				_say(_guest, "J'peux-tu en avoir un ? Merci !", 2.2))


func _hug_plush() -> void:
	Sfx.play("purr")
	_charlotte.express("happy", 2.6)
	var capy: bool = GameState.flags.get("noel_capybara", false)
	_say(_charlotte, "Je t'aime, mon capybara !" if capy else "Je t'aime, mon toutou !", 2.4)
	for i in 4:
		_heart(_spots.get("toutou", Rect2(760, 590, 80, 80)).get_center() + Vector2((i - 1.5) * 14.0, -40.0), i * 0.3)


func _heart(at: Vector2, delay: float) -> void:
	var heart := Label.new()
	heart.text = "♥"
	heart.add_theme_font_size_override("font_size", 30)
	heart.add_theme_color_override("font_color", Color("#FF5E8A"))
	heart.add_theme_color_override("font_outline_color", Color.WHITE)
	heart.add_theme_constant_override("outline_size", 5)
	heart.position = at
	heart.modulate.a = 0.0
	_talk.add_child(heart)
	var tw := create_tween()
	tw.tween_interval(delay)
	tw.tween_property(heart, "modulate:a", 1.0, 0.2)
	tw.parallel().tween_property(heart, "position:y", at.y - 70.0, 1.6)
	tw.tween_property(heart, "modulate:a", 0.0, 0.4)
	tw.tween_callback(heart.queue_free)


## Maman or Papa crawls in through the door and sits down beside her.
func _invite(who: String) -> void:
	_busy = true
	_guest_id = who
	_build_bar()
	_say(_charlotte, "Viens dans ma cabane, %s !" % ("Maman" if who == "maman" else "Papa"), 2.2)
	var g := Character.new()
	g.look = CharacterLook.mom() if who == "maman" else CharacterLook.dad()
	g.scale = Vector2.ONE * 0.36
	g.position = Vector2(640, B + 10.0)
	g.facing = 1
	g.modulate = Color(1, 1, 1, 0)
	_world.add_child(g)
	_world.move_child(g, 0)
	_guest = g
	var spot := Vector2(938, SEAT.y + 4.0)
	var tw := create_tween()
	tw.tween_interval(1.6)
	tw.tween_callback(func() -> void:
		g.is_walking = true)
	tw.tween_property(g, "modulate:a", 1.0, 0.3)
	tw.parallel().tween_property(g, "position", spot, 1.8).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(g, "scale", Vector2.ONE * 1.06, 1.8).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func() -> void:
		g.is_walking = false
		g.facing = -1
		_sit(g)
		_charlotte.facing = 1
		_charlotte.express("grin", 2.0)
		_say(g, str(COME_IN[who]), 2.4))
	tw.tween_interval(2.8)
	tw.tween_callback(func() -> void:
		_busy = false
		_guest_says())


func _guest_says() -> void:
	if not _guest:
		return
	var lines: Array = GUEST_LINES[_guest_id]
	_say(_guest, str(lines[_guest_line % lines.size()]), 2.8)
	_guest_line += 1


func _take_a_nap() -> void:
	_busy = true
	_nap = true
	_stop_shadow()
	_say(_charlotte, "Je fais un p'tit dodo…", 2.0)
	_charlotte.expression = "sleep"
	if _guest:
		_guest.expression = "sleep"
	var tw := create_tween()
	for i in 3:
		tw.tween_interval(0.9)
		tw.tween_callback(func() -> void: _zzz(i))
	tw.tween_interval(2.2)
	tw.tween_callback(func() -> void:
		_nap = false
		_charlotte.expression = ""
		_charlotte.express("yawn", 2.0)
		if _guest:
			_guest.expression = "")
	tw.tween_interval(1.4)
	tw.tween_callback(func() -> void:
		_busy = false
		_say(_charlotte, "Ahhh… une belle sieste dans ma cabane !", 2.6))


func _zzz(i: int) -> void:
	var z := Label.new()
	z.text = "Z" if i < 2 else "z"
	z.add_theme_font_size_override("font_size", 34 - i * 6)
	z.add_theme_color_override("font_color", Color("#BFD8FF"))
	z.position = SEAT + Vector2(30.0 + i * 18.0, -250.0 - i * 20.0)
	_talk.add_child(z)
	var tw := create_tween()
	tw.tween_property(z, "position:y", z.position.y - 60.0, 2.4)
	tw.parallel().tween_property(z, "modulate:a", 0.0, 2.4)
	tw.tween_callback(z.queue_free)


func _leave() -> void:
	_busy = true
	Sfx.play("swoosh")
	var fade := ColorRect.new()
	fade.color = Color.BLACK
	fade.size = VIEW
	fade.modulate.a = 0.0
	add_child(fade)
	var tw := create_tween()
	tw.tween_property(fade, "modulate:a", 1.0, 0.4)
	tw.tween_callback(func() -> void:
		closed.emit()
		queue_free())


func view_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_mouse = event.position
		return
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or _busy:
		return
	var p: Vector2 = event.position
	_mouse = p
	if _shadow:
		_next_shadow()
		return
	if _guest and absf(p.x - _guest.position.x) < 110.0 and p.y > _guest.position.y - 330.0 and p.y < _guest.position.y + 20.0:
		_guest_says()
		return
	if absf(p.x - SEAT.x) < 90.0 and p.y > SEAT.y - 300.0 and p.y < SEAT.y + 20.0:
		_charlotte.express("happy", 1.6)
		_say(_charlotte, MOI[_moi_line % MOI.size()], 2.4)
		_moi_line += 1
		return
	for id: String in _spots:
		if (_spots[id] as Rect2).has_point(p):
			match id:
				"livres":
					_read()
				"lampe":
					_toggle_lamp()
				"lanterne":
					_lantern = not _lantern
					Sfx.play("click")
					_build_bar()
				"toutou":
					_hug_plush()
				"collation":
					_snack()
				"lumieres":
					_lights = true
					_light_set = (_light_set + 1) % FortArt.LIGHTS.size()
					Sfx.play("chime")
					_build_bar()
			return


# ── Little helpers ─────────────────────────────────────────────

func _sit(who: Character) -> void:
	who.sitting = true
	who.sit_on_ground = true
	who.seat_h = 0.0


func _say(who: Character, text: String, seconds: float) -> void:
	var height := 300.0 * who.scale.y / 0.95
	Bubble.say(_talk, who.position + Vector2(0, -height), text, seconds)
	who.express("talk", minf(seconds, 4.0) * 0.85)


# ── Drawing ────────────────────────────────────────────────────

## The door: the inner edge of the blanket on the right of the view (the fort's left one), mirrored on the other side.
func _door_x(t: float) -> float:
	return 640.0 + 14.0 + 136.0 * smoothstep(0.0, 0.5, t) - 26.0 * smoothstep(0.5, 1.0, t)


func paint_view(ci: Control) -> void:
	var f := FortArt.frame(fort)
	var table := str(fort.get("frame", "divan")) == "table"
	# Out the door: the salon, bright, a little soft.
	ci.draw_rect(Rect2(L - 40.0, T - 40.0, R - L + 80.0, B - T + 40.0), Color("#F1E6CE"))
	var x := L - 40.0
	while x < R + 40.0:
		ci.draw_rect(Rect2(x, T - 40.0, 16.0, 300.0), Color("#D9C59C", 0.45))
		x += 40.0
	ci.draw_rect(Rect2(L - 40.0, T + 260.0, R - L + 80.0, 14.0), Color("#7E5030"))
	ci.draw_rect(Rect2(L - 40.0, T + 274.0, R - L + 80.0, B - T - 234.0), Color("#C89262"))
	ci.draw_rect(Rect2(L + 60.0, T + 330.0, R - L - 120.0, 60.0), Color("#C8445A", 0.85))
	ci.draw_rect(Rect2(L + 80.0, T + 345.0, R - L - 160.0, 30.0), Color("#E9D8B4", 0.5))
	# The floor of the fort.
	var floor_at := func(s: float, t: float) -> Vector2:
		var top := Vector2(lerpf(L, R, s), B)
		var bottom := Vector2(lerpf(-40.0, VIEW.x + 40.0, s), VIEW.y + 20.0)
		return top.lerp(bottom, t)
	var floor_shade := func(s: float, t: float) -> float:
		return 0.62 + 0.3 * (1.0 - absf(s - 0.5) * 2.0) * (1.0 - t * 0.6)
	if FortArt.has(fort, "tapis"):
		FortArt._cloth(ci, str(fort.tapis), Vector2.ZERO, 1.0, floor_at, floor_shade, 10, 4, Vector2(1100, 300), false, 1.0)
	else:
		ci.draw_colored_polygon(PackedVector2Array([Vector2(L, B), Vector2(R, B), Vector2(VIEW.x + 40, VIEW.y + 20), Vector2(-40, VIEW.y + 20)]), Color("#8A5A34"))
		for i in 12:
			var s := i / 11.0
			ci.draw_line(floor_at.call(s, 0.0), floor_at.call(s, 1.0), Color("#5E3A20", 0.5), 2.0)
	# The daylight from the door lying on the floor of the fort.
	ci.draw_colored_polygon(PackedVector2Array([Vector2(640 - 116, B), Vector2(640 + 116, B), Vector2(640 + 280, VIEW.y), Vector2(640 - 280, VIEW.y)]), Color(1.0, 0.92, 0.72, 0.16))
	# The two front blankets, seen from behind: the fort's left one on our right.
	for side in [1.0, -1.0]:
		var part := "gauche" if side > 0.0 else "droite"
		if not FortArt.has(fort, part):
			continue
		var at := func(s: float, t: float) -> Vector2:
			var outer := lerpf(R + 30.0, R + 50.0, t) - 640.0
			var inner := _door_x(t) - 640.0
			return Vector2(640.0 + side * lerpf(outer, inner, s), lerpf(T - 40.0, B + 6.0, t) + pow(t, 4.0) * 4.0 * sin(s * 9.0))
		var shade := func(s: float, t: float) -> float:
			var near_tie := clampf(1.0 - absf(t - 0.5) * 2.2, 0.0, 1.0)
			var fold := 0.5 + 0.5 * sin(s * 17.0 + t * 2.0)
			# Lit from behind by the salon: bright in the middle of the cloth, darker at the folds.
			return 0.95 + 0.15 * sin(PI * s) - (0.08 + 0.25 * s * near_tie) * fold
		FortArt._cloth(ci, str(fort[part]), Vector2.ZERO, 1.0, at, shade, 10, 9, Vector2(360, 440), side > 0.0, 1.0)
		var tie := Vector2(640.0 + side * (_door_x(0.5) - 640.0 + 6.0), T + (B - T) * 0.5)
		ci.draw_circle(tie, 9.0, Color("#FFD23F"))
		ci.draw_circle(tie, 4.0, Color("#E0A800"))
	# The roof over our heads (under the table it is the table's wood, with the blanket over it unseen).
	var roof_at := func(s: float, t: float) -> Vector2:
		var top := Vector2(lerpf(-60.0, VIEW.x + 60.0, s), -40.0)
		var bottom := Vector2(lerpf(L - 2.0, R + 2.0, s), T - 38.0 + 30.0 * sin(PI * s) * 0.4)
		return top.lerp(bottom, t)
	var roof_shade := func(s: float, t: float) -> float:
		return 0.5 + 0.35 * t + 0.12 * sin(PI * s) - 0.08 * (0.5 + 0.5 * sin(s * 14.0))
	if table:
		ci.draw_colored_polygon(PackedVector2Array([Vector2(-60, -40), Vector2(VIEW.x + 60, -40), Vector2(R + 2, T - 38), Vector2(L - 2, T - 38)]), Color("#4A2E1C"))
		for i in 7:
			var s := i / 6.0
			ci.draw_line(roof_at.call(s, 0.0), roof_at.call(s, 1.0), Color("#2E1C10", 0.6), 2.0)
		ci.draw_rect(Rect2(L - 2.0, T - 46.0, R - L + 4.0, 10.0), Color("#5A3A26"))
	elif FortArt.has(fort, "toit"):
		FortArt._cloth(ci, str(fort.toit), Vector2.ZERO, 1.0, roof_at, roof_shade, 12, 5, Vector2(1300, 360), false, 1.0)
	else:
		ci.draw_colored_polygon(PackedVector2Array([Vector2(-60, -40), Vector2(VIEW.x + 60, -40), Vector2(R + 2, T - 38), Vector2(L - 2, T - 38)]), Color("#EEE6D6"))
	# The sides: the roof's blanket hanging down (or the chair and the open salon).
	for side in [-1.0, 1.0]:
		var edge := L if side < 0.0 else R
		var far := -60.0 if side < 0.0 else VIEW.x + 60.0
		var side_at := func(s: float, t: float) -> Vector2:
			var near := Vector2(far, lerpf(-40.0, VIEW.y + 30.0, t))
			var deep := Vector2(edge - side * 2.0, lerpf(T - 40.0, B, t))
			return near.lerp(deep, s)
		var side_shade := func(s: float, t: float) -> float:
			return 0.42 + 0.4 * s - 0.06 * (0.5 + 0.5 * sin(t * 15.0 + side))
		var cloth := str(fort.get("toit", ""))
		if cloth == "":
			cloth = str(fort.get("droite" if side < 0.0 else "gauche", ""))
		if cloth != "":
			FortArt._cloth(ci, cloth, Vector2.ZERO, 1.0, side_at, side_shade, 5, 8, Vector2(700, 760), side > 0.0, 1.0)
		else:
			ci.draw_colored_polygon(PackedVector2Array([side_at.call(0.0, 0.0), side_at.call(1.0, 0.0), side_at.call(1.0, 1.0), side_at.call(0.0, 1.0)]), Color("#B9A27E"))
		if table:
			# A table leg in the corner.
			ci.draw_rect(Rect2(edge - side * 2.0 - 9.0, T - 40.0, 18.0, B - T + 40.0), Color("#3E2618"))
		else:
			# The chair's back legs in the corner.
			ci.draw_rect(Rect2(edge - side * 4.0 - 7.0, T + 20.0, 14.0, B - T - 20.0), Color("#5A3A22"))
	_vignette(ci)
	_things(ci)
	if _lights:
		_garland(ci, false)


func _vignette(ci: Control) -> void:
	# Darker toward the sides and the top, close to us, where the salon's light doesn't reach.
	for i in 12:
		var w := 150.0 - i * 12.0
		var a := 0.035
		ci.draw_rect(Rect2(0, 0, w, VIEW.y), Color(0.1, 0.04, 0.1, a))
		ci.draw_rect(Rect2(VIEW.x - w, 0, w, VIEW.y), Color(0.1, 0.04, 0.1, a))
		ci.draw_rect(Rect2(0, 0, VIEW.x, w * 0.6), Color(0.1, 0.04, 0.1, a))


## What she brought, on the floor round her; each a place to click (`_spots`).
func _things(ci: Control) -> void:
	_spots.clear()
	if FortArt.brought(fort, "coussins"):
		for c: Array in [[Vector2(410, 640), Color("#F2A7C9"), 1.0], [Vector2(880, 648), Color("#7CCBC4"), 1.0], [SEAT + Vector2(0, 6), Color("#FFD23F"), 1.25]]:
			var at: Vector2 = c[0]
			var col: Color = c[1]
			var k := float(c[2])
			FortArt._ellipse(ci, at + Vector2(6, 12) * k, Vector2(96, 26) * k, Color(0, 0, 0, 0.22))
			FortArt._ellipse(ci, at, Vector2(92, 30) * k, col.darkened(0.2))
			FortArt._ellipse(ci, at + Vector2(-4, -6) * k, Vector2(84, 24) * k, col)
			FortArt._ellipse(ci, at + Vector2(-22, -12) * k, Vector2(36, 8) * k, col.lightened(0.25))
			ci.draw_circle(at + Vector2(0, -4) * k, 4.0 * k, col.darkened(0.3))
	if FortArt.brought(fort, "livres"):
		var at := Vector2(330, 670)
		for i in 4:
			var c: Color = [Color("#4FA3E0"), Color("#E04F5F"), Color("#7CCB5A"), Color("#FFD23F")][i]
			var r := Rect2(at + Vector2(i * 4.0 - 50.0, -i * 15.0 - 15.0), Vector2(96.0 - i * 6.0, 15.0))
			ci.draw_rect(r, c)
			ci.draw_rect(Rect2(r.position + Vector2(4, 3), Vector2(r.size.x - 8, 3)), Color(1, 1, 1, 0.8))
			ci.draw_rect(r, c.darkened(0.35), false, 1.5)
		_spots["livres"] = Rect2(at + Vector2(-56, -80), Vector2(110, 84))
	if FortArt.brought(fort, "lampe"):
		var at := Vector2(500, 702)
		ci.draw_set_transform(at, -0.25, Vector2.ONE)
		ci.draw_rect(Rect2(-34, -9, 52, 18), Color("#1D4F91"))
		ci.draw_rect(Rect2(-34, -9, 52, 5), Color("#4F7FC1"))
		ci.draw_colored_polygon(PackedVector2Array([Vector2(18, -9), Vector2(34, -15), Vector2(34, 15), Vector2(18, 9)]), Color("#2B3E66"))
		ci.draw_rect(Rect2(33, -15, 4, 30), Color("#FFF2B0") if _lamp else Color("#C9D3DF"))
		ci.draw_circle(Vector2(-8, -9), 4.0, Color("#E04F5F"))
		ci.draw_set_transform(Vector2.ZERO)
		_spots["lampe"] = Rect2(at + Vector2(-46, -30), Vector2(96, 50))
	if FortArt.brought(fort, "lanterne"):
		var at := LANTERN_AT
		ci.draw_rect(Rect2(at + Vector2(-22, -66), Vector2(44, 10)), Color("#2E4A2E"))
		ci.draw_rect(Rect2(at + Vector2(-18, -56), Vector2(36, 50)), Color("#FFE7A8") if _lantern else Color("#C9C2A8"))
		for xx in [-18.0, 14.0]:
			ci.draw_rect(Rect2(at + Vector2(xx, -56), Vector2(4, 50)), Color("#2E4A2E"))
		ci.draw_rect(Rect2(at + Vector2(-24, -8), Vector2(48, 10)), Color("#2E4A2E"))
		ci.draw_arc(at + Vector2(0, -66), 14.0, PI, TAU, 12, Color("#2E4A2E"), 3.0)
		_spots["lanterne"] = Rect2(at + Vector2(-30, -86), Vector2(60, 90))
	if FortArt.brought(fort, "toutou"):
		var at := PLUSH_AT
		if GameState.flags.get("noel_capybara", false):
			CuteArt.capybara(ci, at, 42.0)
		else:
			FortArt._teddy(ci, at, 30.0)
		_spots["toutou"] = Rect2(at + Vector2(-50, -50), Vector2(100, 110))
	if FortArt.brought(fort, "collation"):
		var at := SNACK_AT
		FortArt._ellipse(ci, at + Vector2(4, 8), Vector2(62, 14), Color(0, 0, 0, 0.2))
		ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-58, -24), at + Vector2(58, -24), at + Vector2(40, 8), at + Vector2(-40, 8)]), Color("#4FA3E0"))
		FortArt._ellipse(ci, at + Vector2(0, -24), Vector2(58, 12), Color("#2D6FA8"))
		for i in 9:
			ci.draw_circle(at + Vector2(-40.0 + i * 10.0, -28.0 - (i % 3) * 3.0), 7.0, Color("#E6B65A") if i % 2 else Color("#D9A040"))
		# A juice box beside it.
		ci.draw_rect(Rect2(at + Vector2(66, -50), Vector2(30, 46)), Color("#FF8A3D"))
		ci.draw_rect(Rect2(at + Vector2(66, -36), Vector2(30, 14)), Color("#FFF2D8"))
		ci.draw_line(at + Vector2(88, -50), at + Vector2(96, -70), Color("#E04F5F"), 3.0)
		_spots["collation"] = Rect2(at + Vector2(-64, -74), Vector2(164, 86))
	if _lights:
		_spots["lumieres"] = Rect2(L - 20.0, T - 70.0, R - L + 40.0, 70.0)


## The string of fairy lights along the top of the front and down the corners. `glow` draws only their light (over the dark).
func _garland(ci: Control, glow: bool) -> void:
	var colors: Array = FortArt.LIGHT_COLORS[str(FortArt.LIGHTS[_light_set][0])]
	var path: Array[Vector2] = []
	for i in 13:
		path.append(Vector2(-60.0, -40.0).lerp(Vector2(L, T - 40.0), i / 12.0) + Vector2(0, absf(sin(i * PI / 3.0)) * 16.0))
	for i in 31:
		path.append(Vector2(lerpf(L, R, i / 30.0), T - 40.0 + absf(sin(i * PI / 7.5)) * 22.0))
	for i in 13:
		path.append(Vector2(R, T - 40.0).lerp(Vector2(VIEW.x + 60.0, -40.0), i / 12.0) + Vector2(0, absf(sin(i * PI / 3.0)) * 16.0))
	if not glow:
		ci.draw_polyline(PackedVector2Array(path), Color("#2E4A2E"), 2.0, true)
	for i in range(1, path.size(), 2):
		var c := Color(str(colors[i % colors.size()]))
		var shine := 0.65 + 0.35 * sin(_time * 2.2 + i * 1.3)
		var p := path[i] + Vector2(0, 7)
		if glow:
			FortArt.soft(ci, p, Vector2(34, 34), Color(c, (0.35 + 0.4 * _darkness) * shine))
			ci.draw_circle(p, 4.0, c.lerp(Color.WHITE, 0.4 * _darkness))
		else:
			ci.draw_rect(Rect2(path[i] + Vector2(-2.5, -1), Vector2(5, 5)), Color("#2E4A2E"))
			FortArt._ellipse(ci, p, Vector2(4.2, 6.5), c.lerp(Color.WHITE, 0.2 * shine))


## Over the dark: the lights still shine.
func paint_over(ci: Control) -> void:
	if _lights:
		_garland(ci, true)
	if _lantern and FortArt.brought(fort, "lanterne"):
		var at := LANTERN_AT + Vector2(0, -30)
		FortArt.soft(ci, at, Vector2(220, 200), Color(1.0, 0.78, 0.42, 0.25 + 0.4 * _darkness))
		ci.draw_rect(Rect2(at + Vector2(-14, -22), Vector2(28, 42)), Color(1.0, 0.92, 0.6, 0.85 * clampf(_darkness * 1.5, 0.0, 1.0)))


class _View:
	extends Control
	var inside: FortInside

	func _ready() -> void:
		texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

	func _process(_delta: float) -> void:
		queue_redraw()

	func _draw() -> void:
		inside.paint_view(self)

	func _gui_input(event: InputEvent) -> void:
		inside.view_input(event)


class _Over:
	extends Control
	var inside: FortInside

	func _draw() -> void:
		inside.paint_over(self)

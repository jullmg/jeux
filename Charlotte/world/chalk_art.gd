class_name ChalkArt
extends RefCounted
## Sidewalk chalk in front of her house (Julien, 2026-11-28: "des craies sur le trottoir"). She draws on three slabs of the
## 6e Avenue sidewalk, left of her steps (`ChalkStudio`); the drawing stays there (`Sidewalk`, laid on the slabs in the
## street's perspective) until she washes it off, and the snow hides it in winter. The bucket of chalk (`Bucket`) stands
## against her fence. A hopscotch drawn with the template can be played (`main.gd _hopscotch`).
## The drawing is one transparent image (`CANVAS`), kept in the slot as `craies.png` (only for a game that saves; a test
## run keeps it for the session), and the hopscotches in `flags.craies_marelles` ([x, y, w, h] in canvas px).

## The three slabs seen from above: three slabs wide, two rows deep.
const CANVAS := Vector2i(720, 320)
## How far left of her door the slabs start, in slabs of the street (`Street`: 96 px, each joint slanting 14 px back).
const SLAB := 96.0
const SLABS := 3
const SLANT := 14.0
const TOP := 590.0
const CURB := 662.0
## The chalk colours: soft sidewalk pastels, and white.
const COLORS := ["#FFFFFF", "#FFE066", "#FFB347", "#FF8A80", "#FF8FC8", "#C59BFF", "#8FB8FF", "#7FDBFF", "#8EE6A8", "#C8F07A",
	"#F5E6C8", "#B0A8A0"]
const RAINBOW := ["#FF8A80", "#FFB347", "#FFE066", "#8EE6A8", "#7FDBFF", "#C59BFF"]

static var _session: Image
static var _concrete: ImageTexture
static var _grain := PackedFloat32Array()


## Where the slabs start on the street (world x of their top left corner), from her door.
static func zone_x(door_x: float) -> float:
	return floorf((door_x - 330.0) / SLAB) * SLAB


## A canvas point on the street.
static func to_world(zone: float, p: Vector2) -> Vector2:
	var v := p.y / CANVAS.y
	return Vector2(zone + p.x / CANVAS.x * SLAB * SLABS - v * SLANT, lerpf(TOP, CURB, v))


## A street point on the canvas.
static func to_canvas(zone: float, w: Vector2) -> Vector2:
	var v := (w.y - TOP) / (CURB - TOP)
	return Vector2((w.x - zone + v * SLANT) / (SLAB * SLABS) * CANVAS.x, v * CANVAS.y)


static func path() -> String:
	return GameState.slot_dir() + "craies.png"


## Her drawing, or null when the sidewalk is clean.
static func drawing() -> Image:
	if not GameState.enabled():
		return _session
	if not FileAccess.file_exists(path()):
		return null
	var img := Image.load_from_file(path())
	if img:
		img.convert(Image.FORMAT_RGBA8)
	return img


static func marelles() -> Array:
	return GameState.flags.get("craies_marelles", [])


static func keep(img: Image, hops: Array) -> void:
	GameState.flags["craies_marelles"] = hops
	if not GameState.enabled():
		_session = img
		return
	DirAccess.make_dir_recursive_absolute(GameState.slot_dir())
	img.save_png(path())


static func wash() -> void:
	GameState.flags.erase("craies_marelles")
	_session = null
	if GameState.enabled() and FileAccess.file_exists(path()):
		DirAccess.remove_absolute(path())


## The concrete's grain (0..1 per canvas pixel): the bumps catch the chalk, the pores stay grey. Made once.
static func grain() -> PackedFloat32Array:
	if not _grain.is_empty():
		return _grain
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var noise := FastNoiseLite.new()
	noise.seed = 77
	noise.frequency = 0.22
	var coarse := FastNoiseLite.new()
	coarse.seed = 13
	coarse.frequency = 0.035
	_grain.resize(CANVAS.x * CANVAS.y)
	for y in CANVAS.y:
		for x in CANVAS.x:
			var g := 0.55 + 0.35 * noise.get_noise_2d(x, y) + 0.15 * coarse.get_noise_2d(x, y)
			if rng.randf() < 0.05:
				g -= 0.45
			_grain[y * CANVAS.x + x] = clampf(g, 0.0, 1.0)
	return _grain


## The slabs themselves (for the studio): grey concrete, its pores and pebbles, the joints, a crack.
static func concrete() -> ImageTexture:
	if _concrete:
		return _concrete
	var g := grain()
	var img := Image.create(CANVAS.x, CANVAS.y, false, Image.FORMAT_RGBA8)
	var base := Color("#CFCAC0")
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for y in CANVAS.y:
		for x in CANVAS.x:
			var v := g[y * CANVAS.x + x]
			var c := base.darkened(0.16 * (1.0 - v)).lightened(0.05 * v)
			# One slab a little paler, as in the street.
			if int(x / 240.0) % 2 == 1:
				c = c.darkened(0.03)
			img.set_pixel(x, y, c)
	for i in 900:
		var p := Vector2i(rng.randi_range(0, CANVAS.x - 2), rng.randi_range(0, CANVAS.y - 2))
		var c := Color("#9E978C") if rng.randf() < 0.6 else Color("#E6E1D8")
		img.set_pixel(p.x, p.y, c)
		if rng.randf() < 0.3:
			img.set_pixel(p.x + 1, p.y, c)
	# The joints between the slabs, and the long joint down the middle.
	for x in [240, 480]:
		for y in CANVAS.y:
			for dx in range(-2, 3):
				img.set_pixel(x + dx, y, Color("#9A9388") if absi(dx) < 2 else Color("#B3Aca1"))
	for x in CANVAS.x:
		for dy in range(-1, 2):
			img.set_pixel(x, 160 + dy, Color("#A9A296") if dy == 0 else Color("#BDB6AB"))
	# A crack wandering across the second slab.
	var p := Vector2(300, 30)
	for i in 120:
		p += Vector2(rng.randf_range(0.3, 1.4), rng.randf_range(0.4, 1.6))
		if p.x >= CANVAS.x or p.y >= CANVAS.y:
			break
		img.set_pixel(int(p.x), int(p.y), Color("#8C857A"))
	_concrete = ImageTexture.create_from_image(img)
	return _concrete


# ── On the street ──────────────────────────────────────────────

## Her drawing laid on the slabs (under the people), only when there is one and no snow.
class Sidewalk:
	extends Node2D
	var zone := 0.0
	var tex: ImageTexture

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		# Squashed four times by the perspective, the chalk would fade: its strokes are made a little thicker here.
		var mat := ShaderMaterial.new()
		mat.shader = Shader.new()
		mat.shader.code = "shader_type canvas_item;\nvoid fragment() {\n\tCOLOR.a = min(1.0, COLOR.a * 1.7);\n}\n"
		material = mat

	func refresh() -> void:
		var img := ChalkArt.drawing()
		if img:
			img = img.duplicate()
			img.generate_mipmaps()
		tex = ImageTexture.create_from_image(img) if img else null
		visible = tex != null and not Season.is_winter()
		queue_redraw()

	func _draw() -> void:
		if tex == null:
			return
		var pts := PackedVector2Array([ChalkArt.to_world(zone, Vector2.ZERO), ChalkArt.to_world(zone, Vector2(ChalkArt.CANVAS.x, 0)),
			ChalkArt.to_world(zone, Vector2(ChalkArt.CANVAS)), ChalkArt.to_world(zone, Vector2(0, ChalkArt.CANVAS.y))])
		var uvs := PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
		draw_colored_polygon(pts, Color(1, 1, 1, 0.95), uvs, tex)


## Her bucket of sidewalk chalk against the fence: a little pail with fat sticks of every colour standing in it.
class Bucket:
	extends Node2D

	func _draw() -> void:
		draw_set_transform(Vector2(4, 1), 0.0, Vector2(1.0, 0.3))
		draw_circle(Vector2.ZERO, 16.0, Color(0, 0, 0, 0.2))
		draw_set_transform(Vector2.ZERO)
		var sticks := ["#FF8FC8", "#FFE066", "#7FDBFF", "#8EE6A8", "#FFB347", "#C59BFF"]
		for i in sticks.size():
			var x := -9.0 + i * 3.6
			var top := -30.0 - (i % 3) * 4.0
			draw_rect(Rect2(x - 2.2, top, 4.4, 14.0), Color(sticks[i]))
			draw_circle(Vector2(x, top), 2.2, Color(sticks[i]).lightened(0.3))
		var pail := PackedVector2Array([Vector2(-13, -20), Vector2(13, -20), Vector2(10, 0), Vector2(-10, 0)])
		draw_colored_polygon(pail, Color("#4FA3E0"))
		draw_colored_polygon(PackedVector2Array([Vector2(-13, -20), Vector2(-5, -20), Vector2(-4, 0), Vector2(-10, 0)]), Color("#7CC0F0"))
		draw_rect(Rect2(-14, -22, 28, 3), Color("#2D6FA8"))
		draw_arc(Vector2(0, -20), 12.0, PI, TAU, 14, Color("#2D6FA8"), 1.5)
		# Chalk dust on the sidewalk round it.
		for d: Vector2 in [Vector2(16, -1), Vector2(-17, 0), Vector2(20, 1)]:
			draw_circle(d, 1.6, Color(1, 1, 1, 0.5))

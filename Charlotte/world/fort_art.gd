class_name FortArt
extends RefCounted
## Charlotte's blanket fort in the salon (Julien, 2026-11-28: "une cabane de couvertures dans le salon"), drawn the same way in
## the building studio (`FortStudio`) and in the flat (`Fort`, put up by `house.gd`). A fort is a Dictionary, kept in
## `GameState.flags.cabane`:
##   frame   "divan" (a rope between two kitchen chairs in front of the sofa, the roof running back to the sofa's back) or
##           "table" (under the dining table, the blanket over its top);
##   toit, gauche, droite, tapis   the blanket on each part (`BLANKETS` id, "" for none): the roof, the two front panels tied
##           back on either side of the door, the floor blanket that pokes out of the door;
##   pins    [[part, s], …] the clothespins (s 0..1 along that part's top edge); a front panel without one slips off;
##   inside  what she brought in (`INSIDE` ids), lights (`LIGHTS` id), sign (the words on her sign, "" for none), sign_color.
## Everything is in fort units: x from the fort's middle, y up from its floor (negative), drawn at `o + p * k`.
## The cloth is a grid of little quads (`_cloth`) carrying the blanket's pattern (`tile`, a repeating texture made once per
## blanket) with its folds in the vertex colours, so the CanvasItem drawing it needs `texture_repeat` on.

const TILE := 96

const BLANKETS := {
	"plaid": {"name": "Le plaid rouge", "base": "#C8445A", "ink": "#F1DDB8", "pattern": "plaid"},
	"etoiles": {"name": "La couverture d'étoiles", "base": "#2F4A8A", "ink": "#FFD23F", "pattern": "stars"},
	"fleurs": {"name": "Le drap à fleurs", "base": "#F9DCE6", "ink": "#E8608E", "pattern": "flowers"},
	"rayures": {"name": "Le drap rayé", "base": "#EAF5FC", "ink": "#4FA3E0", "pattern": "stripes"},
	"courtepointe": {"name": "La courtepointe de grand-maman", "base": "#F4E3C4", "ink": "#8A5A3A", "pattern": "patchwork"},
	"pois": {"name": "La doudou à pois", "base": "#FFE08A", "ink": "#FF8A3D", "pattern": "dots"},
	"turquoise": {"name": "Ma couette turquoise", "base": "#72D2C9", "ink": "#FFFFFF", "pattern": "hearts"},
	"nuages": {"name": "Le drap de nuages", "base": "#9DC8F0", "ink": "#FFFFFF", "pattern": "clouds"},
	"laine": {"name": "La couverture de laine", "base": "#B9A58C", "ink": "#8E7A62", "pattern": "knit"},
}
const ORDER := ["plaid", "etoiles", "fleurs", "rayures", "courtepointe", "pois", "turquoise", "nuages", "laine"]
const PARTS := ["toit", "gauche", "droite", "tapis"]
const PART_NAMES := {"toit": "le toit", "gauche": "le côté gauche", "droite": "le côté droit", "tapis": "le plancher"}
## What she can bring in (shown through the door, and inside, `FortInside`).
const INSIDE := [["coussins", "Des coussins"], ["lumieres", "Des lumières"], ["lampe", "La lampe de poche"], ["livres", "Des livres"],
	["toutou", "Mon toutou"], ["lanterne", "Une lanterne"], ["collation", "Une collation"]]
const LIGHTS := [["multi", "Toutes les couleurs"], ["chaud", "Blanc chaud"], ["rose", "Rose pis bleu"]]
const LIGHT_COLORS := {
	"multi": ["#FF5E6C", "#FFD23F", "#5ED17A", "#4FA3E0", "#C084FC"],
	"chaud": ["#FFE7A8", "#FFD98A", "#FFF1C9"],
	"rose": ["#FF8FBE", "#8FD3FF", "#FFB8D8", "#B4E2FF"],
}
const SIGN_COLORS := ["#FFF7E0", "#FFD23F", "#9FE0D8", "#F7B6D2", "#C8E6A0"]
const SIGN_INKS := ["#E04F5F", "#1D4F91", "#2FA36B", "#C0398A", "#FF8A3D"]
const PIN_COLORS := ["#E04F5F", "#4FA3E0", "#7CCB5A", "#FFD23F", "#C084FC"]
const SIGN_MAX := 22

## Where each frame stands in the flat (world x of its middle, its floor y) and its shape: the front line (the rope between the
## chairs, or the table's front edge) at `front_y`, `front_w` either side, the panels flaring to `foot_w` at the floor, the roof's
## back edge (the sofa's back, the table's far edge), the door's half width, how far down the ties are (0..1), and the studio's zoom.
const FRAMES := {
	"divan": {"name": "Le divan pis deux chaises", "note": "une corde entre les chaises", "x": 1215.0, "floor": 690.0, "front_y": -186.0, "front_w": 246.0,
		"foot_w": 262.0, "back_y": -268.0, "back_w": 226.0, "door": 62.0, "tie": 0.5, "zoom": 1.06},
	"table": {"name": "Sous la table", "note": "la table de la salle à manger", "x": 1984.0, "floor": 612.0, "front_y": -118.0, "front_w": 184.0,
		"foot_w": 196.0, "back_y": -134.0, "back_w": 178.0, "door": 48.0, "tie": 0.46, "zoom": 1.5},
}

static var _tiles := {}


## A new, empty fort on the sofa.
static func blank() -> Dictionary:
	return {"frame": "divan", "toit": "", "gauche": "", "droite": "", "tapis": "", "pins": [], "inside": [], "lights": "multi", "sign": "",
		"sign_color": 0}


## The fort standing in the salon, or an empty Dictionary.
static func saved() -> Dictionary:
	var f: Variant = GameState.flags.get("cabane", {})
	return f if f is Dictionary else {}


static func frame(fort: Dictionary) -> Dictionary:
	return FRAMES.get(str(fort.get("frame", "divan")), FRAMES.divan)


static func has(fort: Dictionary, part: String) -> bool:
	return str(fort.get(part, "")) != ""


static func brought(fort: Dictionary, what: String) -> bool:
	return what in fort.get("inside", [])


## How many blankets make it up.
static func blankets(fort: Dictionary) -> int:
	var n := 0
	for p: String in PARTS:
		if has(fort, p):
			n += 1
	return n


# ── The pattern of each blanket ─────────────────────────────────

## A repeating square of the blanket's pattern, made once (2×2 samples a pixel so the edges are smooth).
static func tile(id: String) -> ImageTexture:
	if _tiles.has(id):
		return _tiles[id]
	var b: Dictionary = BLANKETS.get(id, BLANKETS.plaid)
	var base := Color(str(b.base))
	var ink := Color(str(b.ink))
	var kind := str(b.pattern)
	var img := Image.create(TILE, TILE, false, Image.FORMAT_RGBA8)
	for y in TILE:
		for x in TILE:
			var c := Color(0, 0, 0, 0)
			for sy in 2:
				for sx in 2:
					c += _pattern(kind, x + 0.25 + sx * 0.5, y + 0.25 + sy * 0.5, base, ink)
			img.set_pixel(x, y, c / 4.0)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_tiles[id] = tex
	return tex


static func _wrap(d: Vector2) -> Vector2:
	return d - (d / float(TILE)).round() * float(TILE)


static func _pattern(kind: String, u: float, v: float, base: Color, ink: Color) -> Color:
	var p := Vector2(u, v)
	match kind:
		"plaid":
			var c := base
			if absf(fmod(u + 12.0, 48.0) - 24.0) < 7.0:
				c = c.lerp(ink, 0.36)
			if absf(fmod(v + 12.0, 48.0) - 24.0) < 7.0:
				c = c.lerp(ink, 0.36)
			if absf(fmod(u, 48.0) - 24.0) < 1.0 or absf(fmod(v, 48.0) - 24.0) < 1.0:
				c = c.lerp(base.darkened(0.55), 0.6)
			if absf(fmod(u + 3.0, 48.0) - 13.0) < 0.8 or absf(fmod(v + 3.0, 48.0) - 13.0) < 0.8:
				c = c.lerp(Color("#FFE9A8"), 0.5)
			return c
		"stars":
			for s: Array in [[Vector2(26, 26), 12.0, 0.3], [Vector2(72, 66), 9.0, 1.1]]:
				var d := _wrap(p - (s[0] as Vector2))
				var a := atan2(d.y, d.x) + float(s[2])
				var rs := float(s[1]) * (0.42 + 0.58 * pow(0.5 + 0.5 * cos(5.0 * a), 3.0))
				if d.length() < rs:
					return ink
			for s: Vector2 in [Vector2(70, 18), Vector2(16, 76), Vector2(48, 50), Vector2(88, 40)]:
				if _wrap(p - s).length() < 1.8:
					return ink.lerp(Color.WHITE, 0.5)
			return base
		"flowers":
			for s: Array in [[Vector2(26, 28), 13.0], [Vector2(72, 72), 10.0]]:
				var d := _wrap(p - (s[0] as Vector2))
				var r := d.length()
				var a := atan2(d.y, d.x)
				if r < float(s[1]) * 0.3:
					return Color("#FFD23F")
				if r < float(s[1]) * (0.55 + 0.45 * absf(cos(2.5 * a))):
					return ink
			for s: Vector2 in [Vector2(46, 44), Vector2(8, 60)]:
				var d := _wrap(p - s).rotated(0.7)
				if d.x * d.x / 40.0 + d.y * d.y / 8.0 < 1.0:
					return Color("#7CB86A")
			return base
		"stripes":
			var m := fmod(u, 32.0)
			if m < 11.0:
				return ink
			if absf(m - 21.0) < 1.2:
				return base.lerp(ink, 0.55)
			return base
		"patchwork":
			var cols := [Color("#E58B6A"), Color("#7FB8A4"), Color("#F2C66D"), Color("#8E9FD6")]
			var i := (int(u / 48.0) + 2 * int(v / 48.0)) % 4
			var c: Color = cols[i]
			var q := Vector2(fmod(u, 48.0), fmod(v, 48.0))
			if i % 2 == 0:
				if Vector2(fmod(q.x, 12.0) - 6.0, fmod(q.y, 12.0) - 6.0).length() < 2.2:
					c = c.lightened(0.4)
			elif fmod(q.x + q.y, 10.0) < 3.0:
				c = c.darkened(0.12)
			if q.x < 2.0 or q.y < 2.0:
				c = c.darkened(0.3)
			if (absf(q.x - 5.0) < 0.8 and fmod(q.y, 6.0) < 3.0) or (absf(q.y - 5.0) < 0.8 and fmod(q.x, 6.0) < 3.0):
				c = Color("#FFF7E6")
			return c
		"dots":
			var d1 := Vector2(fmod(u, 48.0) - 12.0, fmod(v, 48.0) - 12.0)
			var d2 := Vector2(fmod(u, 48.0) - 36.0, fmod(v, 48.0) - 36.0)
			if d1.length() < 7.0 or d2.length() < 7.0:
				return ink
			return base
		"hearts":
			for s: Vector2 in [Vector2(24, 26), Vector2(72, 74)]:
				var d := _wrap(p - s) / 9.0
				var x := d.x
				var y := -d.y + 0.15
				if pow(x * x + y * y - 1.0, 3.0) - x * x * y * y * y < 0.0:
					return ink
			for s: Vector2 in [Vector2(70, 22), Vector2(22, 72)]:
				if _wrap(p - s).length() < 2.0:
					return base.lightened(0.45)
			return base
		"clouds":
			for cl: Array in [[Vector2(28, 30), 1.0], [Vector2(74, 74), 0.75]]:
				var c0: Vector2 = cl[0]
				var k := float(cl[1])
				for blob: Vector3 in [Vector3(-11, 3, 8), Vector3(0, -4, 10), Vector3(11, 3, 8), Vector3(0, 5, 9)]:
					if _wrap(p - c0 - Vector2(blob.x, blob.y) * k).length() < blob.z * k:
						return ink if _wrap(p - c0).y < 4.0 * k else ink.darkened(0.08)
			return base
		"knit":
			var cx := fmod(u, 12.0) - 6.0
			var row := fmod(v + absf(cx) * 0.9, 9.0)
			var c := base
			if row < 3.4:
				c = ink
			if absf(cx) < 0.6:
				c = c.darkened(0.15)
			return c
	return base


# ── The whole fort ──────────────────────────────────────────────

## The fort at `o`, `k` px per fort unit. `time` makes the lights twinkle. `fx`: "drop" {part: 0..1} a blanket being thrown on
## (it unrolls from the top), "slip" {part: 0..1} one sliding off, "hover" a part to outline (the studio).
static func paint(ci: CanvasItem, fort: Dictionary, o: Vector2, k: float, time := 0.0, fx := {}) -> void:
	paint_body(ci, fort, o, k, fx)
	paint_top(ci, fort, o, k, time)


## Everything but the lights and the sign (`paint_top`), which twinkle and so are drawn by a node of their own in the flat.
static func paint_body(ci: CanvasItem, fort: Dictionary, o: Vector2, k: float, fx := {}) -> void:
	var f := frame(fort)
	var fy := float(f.front_y)
	var fw := float(f.foot_w)
	# Its shadow on the floor.
	_ellipse(ci, o + Vector2(10, 4) * k, Vector2(fw + 30.0, 16.0) * k, Color(0.2, 0.1, 0.05, 0.22))
	# Inside, seen through the door (and wherever a side is open).
	_inside(ci, fort, o, k)
	if str(fort.get("frame", "divan")) == "divan":
		for side in [-1.0, 1.0]:
			_chair(ci, o + Vector2(side * (float(f.front_w) + 4.0), 0) * k, k, fy)
	# The rope between the chairs (the table has its edge).
	if str(fort.get("frame", "divan")) == "divan":
		var rope := PackedVector2Array()
		for i in 25:
			var x := lerpf(-float(f.front_w) - 4.0, float(f.front_w) + 4.0, i / 24.0)
			rope.append(o + Vector2(x, _rope_y(f, x) - 2.0) * k)
		ci.draw_polyline(rope, Color("#E9DCC0"), 3.0 * k, true)
		ci.draw_polyline(rope, Color("#B9A27A"), 1.0 * k, true)
	for part in ["gauche", "droite"]:
		if has(fort, part):
			_panel(ci, fort, part, o, k, float(fx.get("drop", {}).get(part, 1.0)), float(fx.get("slip", {}).get(part, 0.0)))
	if has(fort, "toit"):
		_roof(ci, fort, o, k, float(fx.get("drop", {}).get("toit", 1.0)), float(fx.get("slip", {}).get("toit", 0.0)))
	if has(fort, "tapis"):
		_floor_lip(ci, fort, o, k, float(fx.get("drop", {}).get("tapis", 1.0)))
	var pins: Array = fort.get("pins", [])
	for i in pins.size():
		var pin: Array = pins[i]
		if not has(fort, str(pin[0])):
			continue
		var slip := float(fx.get("slip", {}).get(str(pin[0]), 0.0))
		_clothespin(ci, o + (pin_point(fort, str(pin[0]), float(pin[1])) + Vector2(0, slip * -fy * 0.9)) * k, k, Color(PIN_COLORS[i % PIN_COLORS.size()]))
	var hover := str(fx.get("hover", ""))
	if hover != "":
		var outline := part_outline(fort, hover)
		var pts := PackedVector2Array()
		for p in outline:
			pts.append(o + p * k)
		pts.append(pts[0])
		ci.draw_polyline(pts, Color("#FFD23F"), 4.0 * k, true)
		ci.draw_polyline(pts, Color("#1D4F91"), 1.5 * k, true)


## The fairy lights along the front and the sign hung under them.
static func paint_top(ci: CanvasItem, fort: Dictionary, o: Vector2, k: float, time := 0.0) -> void:
	var f := frame(fort)
	if brought(fort, "lumieres"):
		var colors: Array = LIGHT_COLORS.get(str(fort.get("lights", "multi")), LIGHT_COLORS.multi)
		var w := float(f.front_w)
		var loops := 4 if w > 200.0 else 3
		var wire := PackedVector2Array()
		var bulbs: Array[Vector2] = []
		var n := 64
		for i in n + 1:
			var x := lerpf(-w, w, float(i) / n)
			var droop := absf(sin(PI * loops * float(i) / n)) * 16.0
			var p := Vector2(x, _rope_y(f, x) + 4.0 + droop)
			wire.append(o + p * k)
			if i % 4 == 2:
				bulbs.append(p)
		ci.draw_polyline(wire, Color("#2E4A2E"), 1.4 * k, true)
		for i in bulbs.size():
			var c := Color(str(colors[i % colors.size()]))
			var shine := 0.6 + 0.4 * sin(time * 2.3 + i * 1.7)
			var at := o + bulbs[i] * k
			soft(ci, at + Vector2(0, 5) * k, Vector2(16, 16) * k, Color(c, 0.5 * shine))
			ci.draw_rect(Rect2(at + Vector2(-1.6, -1) * k, Vector2(3.2, 3) * k), Color("#2E4A2E"))
			ci.draw_colored_polygon(_oval_pts(at + Vector2(0, 5) * k, Vector2(2.6, 4.2) * k), c.lerp(Color.WHITE, 0.25 * shine))
	var words := str(fort.get("sign", ""))
	if words != "":
		_sign(ci, fort, o, k, words)


## The line along which the front hangs: the rope sags a little in the middle; the table's edge stays straight.
static func _rope_y(f: Dictionary, x: float) -> float:
	var sag := 9.0 if float(f.front_y) < -150.0 else 0.0
	var t := clampf(x / float(f.front_w), -1.0, 1.0)
	return float(f.front_y) + sag * (1.0 - t * t)


## Where a pin on `part` sits (s 0..1 along its top edge), in fort units.
static func pin_point(fort: Dictionary, part: String, s: float) -> Vector2:
	var f := frame(fort)
	match part:
		"gauche":
			var x := lerpf(-float(f.front_w) + 10.0, -14.0, s)
			return Vector2(x, _rope_y(f, x))
		"droite":
			var x := lerpf(14.0, float(f.front_w) - 10.0, s)
			return Vector2(x, _rope_y(f, x))
		"toit":
			return Vector2(lerpf(-float(f.back_w) + 12.0, float(f.back_w) - 12.0, s), float(f.back_y) + 2.0)
	return Vector2.ZERO


## The pin line nearest `p` (fort units), as [part, s, distance].
static func nearest_pin_line(fort: Dictionary, p: Vector2) -> Array:
	var best := ["", 0.0, INF]
	for part in ["gauche", "droite", "toit"]:
		for i in 41:
			var s := i / 40.0
			var d := pin_point(fort, part, s).distance_to(p)
			if d < float(best[2]):
				best = [part, s, d]
	return best


# ── Hit tests (the studio) ──────────────────────────────────────

## The part under `p` (fort units), even if it has no blanket yet; "" for none.
static func part_at(fort: Dictionary, p: Vector2) -> String:
	for part in ["tapis", "gauche", "droite", "toit"]:
		if Geometry2D.is_point_in_polygon(p, part_outline(fort, part)):
			return part
	return ""


## The outline of a part (fort units).
static func part_outline(fort: Dictionary, part: String) -> PackedVector2Array:
	var f := frame(fort)
	var pts := PackedVector2Array()
	match part:
		"toit":
			for i in 13:
				var s := i / 12.0
				pts.append(_roof_point(f, s, 0.0))
			for i in 13:
				pts.append(_roof_point(f, 1.0 - i / 12.0, 1.12))
		"gauche", "droite":
			var side := -1.0 if part == "gauche" else 1.0
			for i in 13:
				pts.append(_panel_point(f, side, 0.0, i / 12.0, 0.0))
			for i in 13:
				pts.append(_panel_point(f, side, 1.0, 1.0 - i / 12.0, 0.0))
		"tapis":
			var d := float(f.door)
			pts = PackedVector2Array([Vector2(-d + 6.0, -float(f.front_y) * -0.22), Vector2(d - 6.0, -float(f.front_y) * -0.22), Vector2(d + 30.0, 16.0), Vector2(-d - 30.0, 16.0)])
	return pts


# ── The parts ──────────────────────────────────────────────────

## A front panel's point: s 0 its outer edge, 1 its inner edge (by the door), t 0 the rope, 1 the floor. `slip` slides it down.
static func _panel_point(f: Dictionary, side: float, s: float, t: float, slip: float) -> Vector2:
	var tie := float(f.tie)
	var door := float(f.door)
	var outer := lerpf(float(f.front_w), float(f.foot_w), t)
	var inner := 6.0 + (door + 14.0 - 6.0) * smoothstep(0.0, tie, t) - 20.0 * smoothstep(tie, 1.0, t)
	var x := lerpf(outer, inner, s)
	var top := _rope_y(f, side * x)
	var top_slipped := lerpf(top, 0.0, slip * 0.92)
	var y := lerpf(top_slipped, 0.0, t)
	# The hem waves a little where it touches the floor.
	y += pow(t, 4.0) * 3.0 * sin(s * 11.0 + side)
	return Vector2(side * x, y)


static func _panel(ci: CanvasItem, fort: Dictionary, part: String, o: Vector2, k: float, drop: float, slip: float) -> void:
	var f := frame(fort)
	var side := -1.0 if part == "gauche" else 1.0
	var tie := float(f.tie)
	var height := -float(f.front_y)
	var width := float(f.front_w)
	var at := func(s: float, t: float) -> Vector2:
		return _panel_point(f, side, s, t * drop, slip)
	var shade := func(s: float, t: float) -> float:
		var tt := t * drop
		# Folds gathered toward the tie, flatter at the outer edge; light from the left.
		var near_tie := clampf(1.0 - absf(tt - tie) * 2.2, 0.0, 1.0)
		var amp := 0.06 + 0.22 * s * (0.35 + 0.65 * near_tie)
		var fold := 0.5 + 0.5 * sin(s * 17.0 + tt * 2.0 + side)
		var light := 1.04 - 0.1 * (side * 0.5 + 0.5) - 0.06 * tt
		return light - amp * fold
	_cloth(ci, str(fort[part]), o, k, at, shade, 10, 9, Vector2(width, height), side < 0.0, 1.0 - slip * 0.5)
	# The tie: a ribbon bow at the gather.
	if drop >= 1.0 and slip <= 0.0:
		var p := o + _panel_point(f, side, 1.0, tie, 0.0) * k + Vector2(-side * 4.0, 0) * k
		var ribbon := Color("#FFD23F") if str(fort[part]) != "pois" else Color("#E04F5F")
		ci.draw_line(p + Vector2(side * 10.0, -2) * k, p + Vector2(-side * 6.0, 2) * k, ribbon.darkened(0.25), 3.2 * k)
		for e in [-1.0, 1.0]:
			ci.draw_colored_polygon(PackedVector2Array([p, p + Vector2(e * 11.0, -7) * k, p + Vector2(e * 11.0, 7) * k]), ribbon)
			ci.draw_line(p, p + Vector2(e * 5.0, 14) * k, ribbon.darkened(0.15), 2.2 * k)
		ci.draw_circle(p, 3.2 * k, ribbon.darkened(0.2))


static func _roof_point(f: Dictionary, s: float, t: float) -> Vector2:
	var bw := float(f.back_w)
	var fw := float(f.front_w)
	var by := float(f.back_y)
	var fy := float(f.front_y)
	var tc := clampf(t, 0.0, 1.0)
	var half := lerpf(bw, fw + 6.0, tc)
	var x := (s * 2.0 - 1.0) * half
	var y := lerpf(by, _rope_y(f, x), tc)
	# It sags in the middle under its own weight.
	y += (10.0 if fy < -150.0 else 3.0) * sin(PI * s) * sin(PI * tc)
	if t > 1.0:
		# The bit that hangs over the front edge, scalloped by its own weight.
		var over := (t - 1.0) / 0.12
		y += over * (16.0 + 3.0 * sin(s * 30.0))
		x *= 1.0 + over * 0.015
	return Vector2(x, y)


static func _roof(ci: CanvasItem, fort: Dictionary, o: Vector2, k: float, drop: float, slip: float) -> void:
	var f := frame(fort)
	var depth := absf(float(f.back_y) - float(f.front_y)) + 30.0
	var at := func(s: float, t: float) -> Vector2:
		var tt := t * 1.12
		var p := _roof_point(f, s, tt)
		# Thrown on from the back: it unrolls toward the front.
		if drop < 1.0:
			p = _roof_point(f, s, tt * drop)
		return p + Vector2(0, slip * 60.0)
	var shade := func(s: float, t: float) -> float:
		var tt := t * 1.12
		var lit := 1.08 - 0.12 * tt - 0.1 * s
		if tt > 1.0:
			lit -= 0.16
		return lit - 0.07 * (0.5 + 0.5 * sin(s * 13.0 + 1.0))
	_cloth(ci, str(fort.toit), o, k, at, shade, 14, 6, Vector2(float(f.back_w) * 2.0, depth), false, 1.0 - slip)


## The floor blanket poking out of the door.
static func _floor_lip(ci: CanvasItem, fort: Dictionary, o: Vector2, k: float, drop: float) -> void:
	var f := frame(fort)
	var d := float(f.door)
	var back := float(f.front_y) * 0.22
	var at := func(s: float, t: float) -> Vector2:
		var tt := t * drop
		var half := lerpf(d - 6.0, d + 30.0, tt)
		return Vector2((s * 2.0 - 1.0) * half + sin(s * 6.0) * 2.0 * tt, lerpf(back, 14.0, tt) + sin(s * 9.0) * 1.5 * tt)
	var shade := func(s: float, t: float) -> float:
		return 0.78 + 0.22 * t - 0.06 * s
	_cloth(ci, str(fort.tapis), o, k, at, shade, 8, 3, Vector2(d * 2.0 + 40.0, 40.0), false, 1.0)


## A blanket over a grid of quads: `at(s, t)` gives each point (fort units), `shade(s, t)` its brightness (the folds, the
## light), `size` how big it is in fort units (so the pattern keeps its size whatever the part).
static func _cloth(ci: CanvasItem, id: String, o: Vector2, k: float, at: Callable, shade: Callable, cols: int, rows: int, size: Vector2, flip: bool, alpha: float) -> void:
	var tex := tile(id)
	var scale := 0.7
	for j in rows:
		var t0 := float(j) / rows
		var t1 := float(j + 1) / rows
		for i in cols:
			var s0 := float(i) / cols
			var s1 := float(i + 1) / cols
			var pts := PackedVector2Array()
			var cs := PackedColorArray()
			var uvs := PackedVector2Array()
			for st: Vector2 in [Vector2(s0, t0), Vector2(s1, t0), Vector2(s1, t1), Vector2(s0, t1)]:
				pts.append(o + (at.call(st.x, st.y) as Vector2) * k)
				var b := float(shade.call(st.x, st.y))
				cs.append(Color(b, b, b, alpha))
				var su := (1.0 - st.x) if flip else st.x
				uvs.append(Vector2(su * size.x, st.y * size.y) / (TILE * scale))
			ci.draw_polygon(pts, cs, uvs, tex)


# ── What is around and inside ───────────────────────────────────

## A kitchen chair seen from the front: the rope is tied to the top of its back.
static func _chair(ci: CanvasItem, foot: Vector2, k: float, top: float) -> void:
	var wood := Color("#7A4E2C")
	var dark := Color("#4E2F18")
	var seat := top + 92.0
	for x in [-20.0, 20.0]:
		ci.draw_rect(Rect2(foot + Vector2(x - 3.0, top - 10.0) * k, Vector2(6.0, -top + 10.0) * k), wood)
		ci.draw_rect(Rect2(foot + Vector2(x + 1.0, top - 10.0) * k, Vector2(2.0, -top + 10.0) * k), dark)
		ci.draw_circle(foot + Vector2(x, top - 11.0) * k, 4.0 * k, wood)
	for y in [top - 4.0, top + 16.0, top + 36.0]:
		ci.draw_rect(Rect2(foot + Vector2(-20.0, y) * k, Vector2(40.0, 7.0) * k), wood)
		ci.draw_rect(Rect2(foot + Vector2(-20.0, y + 5.0) * k, Vector2(40.0, 2.0) * k), dark)
	ci.draw_colored_polygon(PackedVector2Array([foot + Vector2(-28, seat) * k, foot + Vector2(28, seat) * k, foot + Vector2(24, seat + 9.0) * k, foot + Vector2(-24, seat + 9.0) * k]), wood.lightened(0.1))
	for x in [-23.0, 19.0]:
		ci.draw_rect(Rect2(foot + Vector2(x, seat + 9.0) * k, Vector2(4.0, -seat - 9.0) * k), dark)


## The dark inside, the floor blanket and what she brought, seen through the door and the open sides.
static func _inside(ci: CanvasItem, fort: Dictionary, o: Vector2, k: float) -> void:
	var f := frame(fort)
	var fy := float(f.front_y)
	var fw := float(f.front_w)
	var lit := brought(fort, "lumieres") or brought(fort, "lanterne")
	var dark := Color("#3A2632") if not lit else Color("#5A3A34")
	var pts := PackedVector2Array()
	for i in 13:
		var x := lerpf(-fw, fw, i / 12.0)
		pts.append(o + Vector2(x, _rope_y(f, x)) * k)
	pts.append(o + Vector2(float(f.foot_w), 0) * k)
	pts.append(o + Vector2(-float(f.foot_w), 0) * k)
	if has(fort, "toit") or str(fort.get("frame", "")) == "table":
		ci.draw_colored_polygon(pts, Color(dark, 0.95))
	else:
		# No roof: the sofa shows through, only darker low down where the panels throw their shade.
		ci.draw_colored_polygon(PackedVector2Array([pts[pts.size() - 1], pts[pts.size() - 2], o + Vector2(float(f.foot_w), fy * 0.4) * k, o + Vector2(-float(f.foot_w), fy * 0.4) * k]), Color(dark, 0.55))
	if lit:
		soft(ci, o + Vector2(0, fy * 0.4) * k, Vector2(float(f.door) * 2.2, -fy * 0.75) * k, Color(1.0, 0.72, 0.38, 0.55))
	var d := float(f.door)
	var floor_y := fy * 0.2
	# The floor: her floor blanket, or the bare floorboards.
	var ground := PackedVector2Array([o + Vector2(-d - 10.0, floor_y) * k, o + Vector2(d + 10.0, floor_y) * k, o + Vector2(d + 20.0, 0) * k, o + Vector2(-d - 20.0, 0) * k])
	if has(fort, "tapis"):
		var b: Dictionary = BLANKETS[str(fort.tapis)]
		ci.draw_colored_polygon(ground, Color(str(b.base)).darkened(0.35))
	else:
		ci.draw_colored_polygon(ground, Color("#6B4426"))
	var u := minf(1.0, -fy / 186.0)
	if brought(fort, "coussins"):
		for c: Array in [[Vector2(-d * 0.45, floor_y * 0.5), Color("#F2A7C9")], [Vector2(d * 0.4, floor_y * 0.45), Color("#7CCBC4")]]:
			_ellipse(ci, o + (c[0] as Vector2) * k, Vector2(22.0, 10.0) * k * u, (c[1] as Color).darkened(0.25))
			_ellipse(ci, o + ((c[0] as Vector2) + Vector2(0, -2)) * k, Vector2(19.0, 8.0) * k * u, (c[1] as Color).darkened(0.1))
	if brought(fort, "toutou"):
		var plush := o + Vector2(-d * 0.1, floor_y * 0.9) * k
		if GameState.flags.get("noel_capybara", false):
			CuteArt.capybara(ci, plush, 12.0 * k * u)
		else:
			_teddy(ci, plush, 11.0 * k * u)
	if brought(fort, "livres"):
		for i in 3:
			var c: Color = [Color("#4FA3E0"), Color("#E04F5F"), Color("#7CCB5A")][i]
			ci.draw_rect(Rect2(o + Vector2(-d + 4.0 + i * 1.5, -6.0 - i * 5.0) * k, Vector2(22.0 - i * 2.0, 5.0) * k * Vector2(u, 1.0)), c)
	if brought(fort, "lanterne"):
		var lp := o + Vector2(d - 12.0, -4.0) * k
		soft(ci, lp + Vector2(0, -10) * k, Vector2(30, 30) * k * u, Color(1.0, 0.8, 0.45, 0.6))
		ci.draw_rect(Rect2(lp + Vector2(-5, -16) * k * u, Vector2(10, 14) * k * u), Color("#FFE7A8"))
		ci.draw_rect(Rect2(lp + Vector2(-6, -18) * k * u, Vector2(12, 3) * k * u), Color("#2E4A2E"))
		ci.draw_rect(Rect2(lp + Vector2(-6, -3) * k * u, Vector2(12, 3) * k * u), Color("#2E4A2E"))
	if brought(fort, "collation"):
		var bp := o + Vector2(d * 0.05, -3.0) * k
		ci.draw_colored_polygon(PackedVector2Array([bp + Vector2(-11, -6) * k * u, bp + Vector2(11, -6) * k * u, bp + Vector2(7, 2) * k * u, bp + Vector2(-7, 2) * k * u]), Color("#FFFFFF"))
		for i in 4:
			ci.draw_circle(bp + Vector2(-6.0 + i * 4.0, -8.0) * k * u, 2.4 * k * u, Color("#E6B65A"))
	if brought(fort, "lumieres"):
		var colors: Array = LIGHT_COLORS.get(str(fort.get("lights", "multi")), LIGHT_COLORS.multi)
		for i in 5:
			var p := o + Vector2(lerpf(-d * 0.8, d * 0.8, i / 4.0), fy * 0.62 + absf(sin(i * 1.3)) * 6.0) * k
			var c := Color(str(colors[i % colors.size()]))
			soft(ci, p, Vector2(8, 8) * k, Color(c, 0.6))
			ci.draw_circle(p, 2.2 * k, c)


static func _teddy(ci: CanvasItem, c: Vector2, r: float) -> void:
	var fur := Color("#B07A4A")
	for e in [-1.0, 1.0]:
		ci.draw_circle(c + Vector2(e * r * 0.75, -r * 0.75), r * 0.38, fur)
	ci.draw_circle(c + Vector2(0, r * 1.1), r * 0.95, fur)
	ci.draw_circle(c, r, fur)
	ci.draw_circle(c + Vector2(0, r * 0.3), r * 0.4, Color("#E3C29A"))
	for e in [-1.0, 1.0]:
		ci.draw_circle(c + Vector2(e * r * 0.35, -r * 0.15), r * 0.11, Color("#2B1A10"))


## A wooden clothespin over an edge, its spring and its colour.
static func _clothespin(ci: CanvasItem, at: Vector2, k: float, c: Color) -> void:
	var body := PackedVector2Array([at + Vector2(-4.5, -12) * k, at + Vector2(4.5, -12) * k, at + Vector2(3.5, 13) * k, at + Vector2(-3.5, 13) * k])
	ci.draw_colored_polygon(PackedVector2Array([body[0] + Vector2(1.5, 1.5) * k, body[1] + Vector2(1.5, 1.5) * k, body[2] + Vector2(1.5, 1.5) * k, body[3] + Vector2(1.5, 1.5) * k]), Color(0, 0, 0, 0.2))
	ci.draw_colored_polygon(body, c)
	ci.draw_line(at + Vector2(0, -12) * k, at + Vector2(0, 13) * k, c.darkened(0.4), 1.2 * k)
	ci.draw_line(at + Vector2(-3.5, -11) * k, at + Vector2(-3.0, 12) * k, c.lightened(0.35), 1.2 * k)
	ci.draw_rect(Rect2(at + Vector2(-5.5, -1.5) * k, Vector2(11, 3.4) * k), Color("#B8BEC6"))
	ci.draw_rect(Rect2(at + Vector2(-5.5, -1.5) * k, Vector2(11, 1.2) * k), Color("#E8ECF0"))


## Her sign hung from the rope by two strings, its words in coloured felt pen.
static func _sign(ci: CanvasItem, fort: Dictionary, o: Vector2, k: float, words: String) -> void:
	var f := frame(fort)
	var font := ThemeDB.fallback_font
	var size := int(round(15.0 * k)) if -float(f.front_y) > 150.0 else int(round(11.0 * k))
	var text_w := font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var w := maxf(text_w + 20.0 * k, 70.0 * k)
	var h := size * 1.9
	var top := o + Vector2(0, _rope_y(f, 0.0) + 16.0) * k
	var color_i := int(fort.get("sign_color", 0)) % SIGN_COLORS.size()
	var card := Color(SIGN_COLORS[color_i])
	var rect := Rect2(top + Vector2(-w / 2.0, 0), Vector2(w, h))
	for e in [-1.0, 1.0]:
		ci.draw_line(o + Vector2(e * 26.0, _rope_y(f, e * 26.0)) * k, top + Vector2(e * (w / 2.0 - 8.0 * k), 3.0 * k), Color("#8A6A4A"), 1.2 * k, true)
	ci.draw_set_transform(rect.get_center(), -0.035, Vector2.ONE)
	var r := Rect2(-rect.size / 2.0, rect.size)
	ci.draw_rect(Rect2(r.position + Vector2(2, 2) * k, r.size), Color(0, 0, 0, 0.2))
	ci.draw_rect(r, card)
	ci.draw_rect(r, card.darkened(0.3), false, 1.4 * k)
	var x := -text_w / 2.0
	var ink0 := int(fort.get("sign_color", 0))
	for i in words.length():
		var ch := words[i]
		var ink := Color(SIGN_INKS[(i + ink0) % SIGN_INKS.size()])
		var lift := sin(i * 2.1) * 1.4 * k
		ci.draw_string(font, Vector2(x, size * 0.36 + lift), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size, ink)
		x += font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	# The two holes the strings go through.
	for e in [-1.0, 1.0]:
		ci.draw_circle(Vector2(e * (w / 2.0 - 8.0 * k), -h / 2.0 + 4.0 * k), 1.8 * k, card.darkened(0.45))
	ci.draw_set_transform(Vector2.ZERO)


# ── The basket of blankets ──────────────────────────────────────

## The wicker basket by the sofa: folded blankets in it (or only a cushion when they are all up on the fort). `c` its bottom middle.
static func basket(ci: CanvasItem, c: Vector2, k: float, full: bool) -> void:
	_ellipse(ci, c + Vector2(6, 2) * k, Vector2(54, 7) * k, Color(0.2, 0.1, 0.05, 0.22))
	if full:
		var stack := ["etoiles", "plaid", "fleurs", "pois"]
		for i in stack.size():
			var y := -46.0 - i * 13.0
			var r := Rect2(c + Vector2(-38.0 + (i % 2) * 4.0, y) * k, Vector2(72.0, 15.0) * k)
			ci.draw_rect(Rect2(r.position + Vector2(0, 2) * k, r.size), Color(0, 0, 0, 0.18))
			ci.draw_texture_rect(tile(stack[i]), r, true, Color(1, 1, 1))
			ci.draw_line(r.position + Vector2(0, r.size.y), r.end, Color(0, 0, 0, 0.18), 2.0 * k)
	else:
		_ellipse(ci, c + Vector2(-4, -48) * k, Vector2(28, 12) * k, Color("#F2A7C9"))
	# The basket: a tapered tub of woven wicker with a rolled rim and two handles.
	var body := PackedVector2Array([c + Vector2(-46, -50) * k, c + Vector2(46, -50) * k, c + Vector2(38, 0) * k, c + Vector2(-38, 0) * k])
	ci.draw_colored_polygon(body, Color("#C99A5B"))
	for row in 6:
		var y := -46.0 + row * 8.0
		var half := lerpf(46.0, 38.0, (y + 50.0) / 50.0)
		for i in 9:
			var x := -half + (i + (row % 2) * 0.5) * half * 2.0 / 9.0
			_ellipse(ci, c + Vector2(x + 4.0, y + 3.0) * k, Vector2(4.6, 2.6) * k, Color("#B5844A") if (i + row) % 2 else Color("#DDB173"))
	ci.draw_polyline(body + PackedVector2Array([body[0]]), Color("#7E5528"), 1.6 * k, true)
	ci.draw_rect(Rect2(c + Vector2(-49, -55) * k, Vector2(98, 8) * k), Color("#A8763E"))
	ci.draw_rect(Rect2(c + Vector2(-49, -55) * k, Vector2(98, 2.5) * k), Color("#D7AE72"))
	for e in [-1.0, 1.0]:
		ci.draw_arc(c + Vector2(e * 44.0, -38) * k, 7.0 * k, -PI / 2.0, PI / 2.0 if e > 0 else -PI * 1.5, 10, Color("#8A5E2E"), 3.0 * k)


## A soft round of light (`HalloweenNight.glow_texture`), `r` its radii.
static func soft(ci: CanvasItem, c: Vector2, r: Vector2, col: Color) -> void:
	ci.draw_texture_rect(HalloweenNight.glow_texture(), Rect2(c - r, r * 2.0), false, col)


static func _ellipse(ci: CanvasItem, c: Vector2, r: Vector2, col: Color) -> void:
	ci.draw_colored_polygon(_oval_pts(c, r), col)


static func _oval_pts(c: Vector2, r: Vector2) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 28:
		var a := TAU * i / 28.0
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	return pts


# ── In the flat ─────────────────────────────────────────────────

## The fort standing in the salon: its body drawn once, the lights and sign by a child that twinkles while it is in view.
class Fort:
	extends Node2D
	var fort: Dictionary
	var _top: _Top

	func _ready() -> void:
		texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_top = _Top.new()
		_top.fort = fort
		add_child(_top)

	func _draw() -> void:
		FortArt.paint_body(self, fort, Vector2.ZERO, 1.0)


class _Top:
	extends Node2D
	var fort: Dictionary
	var _t := 0.0
	var _since := 0.0

	func _process(delta: float) -> void:
		_t += delta
		_since += delta
		if _since > 0.1 and FortArt.brought(fort, "lumieres") and OnScreen.near(self, 200.0):
			_since = 0.0
			queue_redraw()

	func _draw() -> void:
		FortArt.paint_top(self, fort, Vector2.ZERO, 1.0, _t)


class Basket:
	extends Node2D
	var full := true

	func _ready() -> void:
		texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

	func _draw() -> void:
		FortArt.basket(self, Vector2.ZERO, 1.0, full)

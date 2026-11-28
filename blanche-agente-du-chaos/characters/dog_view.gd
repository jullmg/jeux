class_name DogView
extends Node3D
## Blanche à l'écran. `pose` dit ce qu'elle fait ; le reste (queue, oreilles, paupières, tête penchée) vit tout seul.

const MODEL := "res://art/models/blanche.glb"
## La taille du modèle : doit être la même que TAILLE dans tools/blender/dog.py.
const SIZE := 1.12
const FEET := ["pawL", "pawR", "hpawL", "hpawR"]
const HIND_FEET := ["hpawL", "hpawR"]
## Longueur d'une foulée : des petites pattes qui trottinent.
const STRIDE := 0.30
## Rotation des paupières : tout à fait fermées (88° + LID_REST de dog.py), et mi-closes quand elle a l'air piteuse.
const LID_CLOSED := 128.0
const LID_SAD := 48.0
## Dressée contre un meuble : les poignets, à cette distance devant elle, juste au-dessus du dessus du meuble.
const PAW_REACH := 0.235
const PAW_ABOVE := 0.035
## Le chiot s'étire de tout son long pour atteindre le comptoir (allongement de chaque os).
const STRETCH := {"spine": 0.35, "chest": 0.35, "neck": 0.5}
## Où le morceau se tient dans la gueule, dans le repère du modèle au repos.
const MOUTH := Vector3(0, 0.352, 0.352) * SIZE
## La durée d'un bâillement.
const YAWN_TIME := 1.5
## Sous le lit : la reptation à plat ventre et la pose couchée (épaule, coude, patte, cuisse, genou, jarret, cou, tête ;
## « lie » a aussi la patte arrière), et les oreilles couchées.
const LOW_CRAWL := [-76.0, -10.0, 84.0, -62.0, 100.0, -96.0, 64.0, -40.0]
const LIE := [-78.0, -8.0, 86.0, -64.0, 104.0, -100.0, 40.0, 70.0, -44.0]
const LOW_EARS := -22.0

## "stand", "walk", "sit", "reach", "sulk", "crouch", "happy", "surprised", "crawl" (sous une table), "lie" (couchée à
## plat, sous un meuble bas comme le lit de Charlotte)
var pose := "sit"
## Sous un meuble bas (le lit) : elle rampe à plat ventre, les oreilles couchées.
var low_ceiling := false
var reach_progress := 0.0
## La hauteur du meuble contre lequel elle se dresse.
var surface_y := 0.92
var chewing := false
var carrying := false
var speed := 0.0
var look_up := 0.0
## Les yeux piteux : après un « AU COIN ! ».
var sad := false
## De quel côté elle penche la tête quand elle a l'air piteuse.
var tilt := 1.0

var rig: Rig
var model: Node3D
var mouth_anchor: Node3D
var _time := 0.0
var _phase := 0.0
var _blink := 2.0
var _ground := 0.0
var _stretch := 0.0
## La tête penchée de curiosité, par moments : temps avant la prochaine fois, temps restant et côté.
var _curious_wait := 2.0
var _curious_left := 0.0
var _curious_side := 1.0
## Assise, elle bâille de temps en temps ; debout, elle renifle l'air.
var _yawn_wait := 9.0
var _yawn_left := 0.0
var _sniff_wait := 4.0
var _sniff_left := 0.0
var _held: Node3D
var _hat: Node3D
## Surfaces du poil : [maillage, surface, matière normale, matière avec silhouette].
var _fur: Array[Array] = []
var _xray := false


func _ready() -> void:
	model = (load(MODEL) as PackedScene).instantiate()
	add_child(model)
	rig = Rig.new(model)
	_dress()
	var attach := BoneAttachment3D.new()
	attach.bone_name = "jaw"
	rig.skeleton.add_child(attach)
	mouth_anchor = Node3D.new()
	attach.add_child(mouth_anchor)


## Une tuque de père Noël, pour la dernière mission.
func set_festive(on: bool) -> void:
	if on and _hat == null:
		_hat = _santa_hat()
	if _hat:
		_hat.visible = on


func _santa_hat() -> Node3D:
	var attach := BoneAttachment3D.new()
	attach.bone_name = "head"
	rig.skeleton.add_child(attach)
	var hat := Node3D.new()
	attach.add_child(hat)
	var red := StandardMaterial3D.new()
	red.albedo_color = Color("c4222c")
	red.roughness = 0.95
	var white := StandardMaterial3D.new()
	white.albedo_color = Color("f6f3ec")
	white.roughness = 1.0
	var cone := CylinderMesh.new()
	cone.top_radius = 0.008
	cone.bottom_radius = 0.07
	cone.height = 0.13
	var band := TorusMesh.new()
	band.inner_radius = 0.052
	band.outer_radius = 0.088
	var pompom := SphereMesh.new()
	pompom.radius = 0.028
	pompom.height = 0.056
	for part: Array in [[cone, red, Vector3(0, 0.07, 0)], [band, white, Vector3(0, 0.008, 0)], [pompom, white, Vector3(0, 0.145, 0)]]:
		var m := MeshInstance3D.new()
		m.mesh = part[0]
		m.material_override = part[1]
		m.position = part[2]
		m.layers = 1 | Ambiance.RIM_LAYER
		hat.add_child(m)
	var rest := rig.skeleton.get_bone_global_rest(rig.bones["head"])
	var worn := Transform3D(Basis.from_euler(Vector3(-0.28, 0, -0.3)), Vector3(-0.012, 0.535, 0.165) * SIZE)
	hat.transform = rest.affine_inverse() * worn
	return attach


## Matières : poil peint aux sommets, liseré de lumière pour lire la silhouette noire, et silhouette à travers les meubles.
func _dress() -> void:
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for s in mesh.mesh.get_surface_count():
			var base := mesh.mesh.surface_get_material(s) as BaseMaterial3D
			if base == null:
				continue
			var m: BaseMaterial3D = base.duplicate()
			var name := base.resource_name
			mesh.layers = 1 | Ambiance.RIM_LAYER
			if name.begins_with("poil"):
				m.rim_enabled = true
				m.rim = 0.55
				m.rim_tint = 0.4
				if name == "poil":
					m.vertex_color_use_as_albedo = true
					m.albedo_color = Color.WHITE
				var through: BaseMaterial3D = m.duplicate()
				through.stencil_mode = BaseMaterial3D.STENCIL_MODE_XRAY
				through.stencil_color = Color(1.0, 0.72, 0.82, 0.7)
				_fur.append([mesh, s, m, through])
			mesh.set_surface_override_material(s, m)
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON


## La silhouette à travers les meubles, pour ne jamais perdre Blanche de vue.
func set_see_through(on: bool) -> void:
	if on == _xray:
		return
	_xray = on
	for f in _fur:
		f[0].set_surface_override_material(f[1], f[3] if on else f[2])


func hold(item: Node3D) -> void:
	drop_held()
	_held = item
	if item:
		mouth_anchor.add_child(item)
		var attach := mouth_anchor.get_parent() as BoneAttachment3D
		var rest := rig.skeleton.get_bone_global_rest(rig.bones[attach.bone_name])
		var world := Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.6), MOUTH)
		item.transform = rest.affine_inverse() * world


func drop_held() -> void:
	if is_instance_valid(_held):
		_held.queue_free()
	_held = null


func head_position() -> Vector3:
	return rig.skeleton.global_transform * rig.position_of("head")


func _process(delta: float) -> void:
	_time += delta
	rig.begin()
	var quick := {}
	var wag_speed := 7.0
	var wag := 18.0
	var lids := 0.0
	var brows := 0.0
	var ears := 0.0
	var jaw := 0.0
	var bounce := 0.0
	var breathe := sin(_time * 3.6)
	match pose:
		"sit":
			rig.add("hips", Vector3(-36, 0, 0))
			for s: String in ["L", "R"]:
				rig.add("thigh" + s, Vector3(-24, 0, 0))
				rig.add("knee" + s, Vector3(100, 0, 0))
				rig.add("hock" + s, Vector3(-106, 0, 0))
				rig.add("hpaw" + s, Vector3(66, 0, 0))
				rig.add("shoulder" + s, Vector3(34, 0, 0))
				rig.add("paw" + s, Vector3(2, 0, 0))
			rig.add("neck", Vector3(20, 0, 0))
			rig.add("head", Vector3(14 - look_up * 22, sin(_time * 0.55) * 12, sin(_time * 0.31) * 5))
			rig.add("tail1", Vector3(40, 0, 0))
			wag = 26.0
			wag_speed = 6.0
		"stand":
			rig.add("neck", Vector3(-look_up * 20, 0, 0))
			rig.add("head", Vector3(-look_up * 14 + 3, sin(_time * 0.8) * 8, 0))
		"walk", "sulk", "crawl":
			var sulk := pose == "sulk"
			var crawl := pose == "crawl"
			_phase += delta * speed / STRIDE * TAU
			var amp := clampf(speed / 1.2, 0.45, 1.0)
			if crawl and low_ceiling:
				# À plat ventre, de tout petits pas.
				amp *= 0.4
			for s: String in ["L", "R"]:
				var f := _phase + (0.0 if s == "L" else PI)
				quick["shoulder" + s] = Vector3(sin(f) * 32 * amp, 0, 0)
				quick["elbow" + s] = Vector3(maxf(0.0, -cos(f)) * -6 * amp, 0, 0)
				quick["paw" + s] = Vector3(maxf(0.0, -cos(f)) * 48 * amp, 0, 0)
				var b := f + PI
				quick["thigh" + s] = Vector3(sin(b) * 28 * amp, 0, 0)
				quick["knee" + s] = Vector3(maxf(0.0, -cos(b)) * 24 * amp, 0, 0)
				quick["hock" + s] = Vector3(maxf(0.0, -cos(b)) * -30 * amp, 0, 0)
			# Le petit derrière qui se dandine.
			quick["spine"] = Vector3(0, sin(_phase) * 5, 0)
			quick["hips"] = Vector3(0, 0, sin(_phase) * 4 * amp)
			quick["head"] = Vector3(sin(_phase * 2) * 4, 0, 0)
			ears = 10.0 + sin(_phase * 2) * 16 * amp
			if crawl and low_ceiling:
				# Sous le lit : à plat ventre, les pattes de côté, la tête tendue au ras du plancher.
				for s: String in ["L", "R"]:
					rig.add("shoulder" + s, Vector3(LOW_CRAWL[0], 0, 0))
					rig.add("elbow" + s, Vector3(LOW_CRAWL[1], 0, 0))
					rig.add("paw" + s, Vector3(LOW_CRAWL[2], 0, 0))
					rig.add("thigh" + s, Vector3(LOW_CRAWL[3], 0, 0))
					rig.add("knee" + s, Vector3(LOW_CRAWL[4], 0, 0))
					rig.add("hock" + s, Vector3(LOW_CRAWL[5], 0, 0))
				rig.add("neck", Vector3(LOW_CRAWL[6], 0, 0))
				rig.add("head", Vector3(LOW_CRAWL[7], 0, 0))
				rig.add("tail1", Vector3(-4, 0, 0))
				ears = LOW_EARS
				wag = 8.0
				wag_speed = 9.0
			elif crawl:
				# Sous la table : le ventre au ras du plancher, la tête basse, on avance en se faufilant.
				for s: String in ["L", "R"]:
					rig.add("shoulder" + s, Vector3(-40, 0, 0))
					rig.add("elbow" + s, Vector3(-26, 0, 0))
					rig.add("paw" + s, Vector3(56, 0, 0))
					rig.add("thigh" + s, Vector3(-32, 0, 0))
					rig.add("knee" + s, Vector3(64, 0, 0))
					rig.add("hock" + s, Vector3(-60, 0, 0))
				rig.add("neck", Vector3(18, 0, 0))
				rig.add("head", Vector3(-4, 0, 0))
				rig.add("tail1", Vector3(-8, 0, 0))
				ears = 2.0
				wag = 12.0
				wag_speed = 9.0
			elif sulk:
				rig.add("neck", Vector3(32, 0, 0))
				rig.add("head", Vector3(16, 0, 0))
				rig.add("tail1", Vector3(-62, 0, 0))
				rig.add("tail2", Vector3(-24, 0, 0))
				lids = LID_SAD
				brows = 22.0
				ears = -4.0
				wag = 4.0
			else:
				bounce = absf(sin(_phase)) * 0.022 * amp
				rig.add("neck", Vector3(6, 0, 0))
				rig.add("tail1", Vector3(14, 0, 0))
				wag = 22.0
				wag_speed = 11.0
				jaw = 5.0
		"reach":
			# Les pattes avant accrochées au bord, les pattes arrière qui gigotent.
			var p := reach_progress
			var kick := sin(_time * 15.0)
			rig.add("hips", Vector3(-64 - p * 6, 0, 0))
			for s: String in ["L", "R"]:
				var side := 1.0 if s == "L" else -1.0
				rig.add("thigh" + s, Vector3(54 + kick * side * 18, 0, 0))
				rig.add("knee" + s, Vector3(14 + maxf(0.0, -kick * side) * 34, 0, 0))
				rig.add("hock" + s, Vector3(-8, 0, 0))
				rig.add("shoulder" + s, Vector3(-46, 0, 0))
				rig.add("elbow" + s, Vector3(-14, 0, 0))
				rig.add("paw" + s, Vector3(60, 0, 0))
			rig.add("neck", Vector3(26 + p * 18, 0, 0))
			rig.add("head", Vector3(30 - p * 10, 0, 0))
			rig.add("tail1", Vector3(6, 0, 0))
			quick["head"] = Vector3(0, sin(_time * 17) * 3.0 * p, 0)
			jaw = 6.0 + p * 20.0
			wag = 30.0
			wag_speed = 8.0 + p * 12.0
			ears = 14.0
		"sniff":
			# La table basse : debout, le nez tendu vers le morceau, sans se dresser.
			var p := reach_progress
			for s: String in ["L", "R"]:
				rig.add("shoulder" + s, Vector3(-14, 0, 0))
				rig.add("paw" + s, Vector3(12, 0, 0))
				rig.add("thigh" + s, Vector3(10, 0, 0))
			rig.add("neck", Vector3(-6 - p * 10, 0, 0))
			rig.add("head", Vector3(14 + p * 6, 0, 0))
			rig.add("tail1", Vector3(10, 0, 0))
			quick["head"] = Vector3(0, sin(_time * 17) * 3.0 * p, 0)
			jaw = 6.0 + p * 20.0
			wag = 30.0
			wag_speed = 8.0 + p * 12.0
			ears = 12.0
		"crouch":
			for s: String in ["L", "R"]:
				rig.add("shoulder" + s, Vector3(-52, 0, 0))
				rig.add("elbow" + s, Vector3(-30, 0, 0))
				rig.add("paw" + s, Vector3(70, 0, 0))
				rig.add("thigh" + s, Vector3(-40, 0, 0))
				rig.add("knee" + s, Vector3(78, 0, 0))
				rig.add("hock" + s, Vector3(-72, 0, 0))
				rig.add("hpaw" + s, Vector3(36, 0, 0))
			rig.add("neck", Vector3(14, 0, 0))
			rig.add("head", Vector3(4, 0, 0))
			rig.add("tail1", Vector3(-10, 0, 0))
			wag = 10.0
			brows = 6.0
		"lie":
			# Couchée à plat, le menton sur les pattes de devant, les oreilles couchées (sous le lit).
			for s: String in ["L", "R"]:
				rig.add("shoulder" + s, Vector3(LIE[0], 0, 0))
				rig.add("elbow" + s, Vector3(LIE[1], 0, 0))
				rig.add("paw" + s, Vector3(LIE[2], 0, 0))
				rig.add("thigh" + s, Vector3(LIE[3], 0, 0))
				rig.add("knee" + s, Vector3(LIE[4], 0, 0))
				rig.add("hock" + s, Vector3(LIE[5], 0, 0))
				rig.add("hpaw" + s, Vector3(LIE[6], 0, 0))
			rig.add("neck", Vector3(LIE[7], 0, 0))
			rig.add("head", Vector3(LIE[8], sin(_time * 0.5) * 6, 0))
			rig.add("tail1", Vector3(-14, 0, 0))
			ears = LOW_EARS
			wag = 6.0
			brows = 8.0
		"happy":
			var hop := absf(sin(_time * 9.0))
			position.y = hop * 0.11
			rig.add("neck", Vector3(-12, 0, 0))
			rig.add("head", Vector3(-8, 0, sin(_time * 9.0) * 14))
			rig.add("tail1", Vector3(24, 0, 0))
			for s: String in ["L", "R"]:
				rig.add("shoulder" + s, Vector3(-22 * hop, 0, 0))
				rig.add("paw" + s, Vector3(38 * hop, 0, 0))
			jaw = 24.0
			wag = 42.0
			wag_speed = 20.0
			ears = 28.0 * hop
		"surprised":
			rig.add("neck", Vector3(-8, 0, 0))
			rig.add("head", Vector3(-6, 0, 0))
			rig.add("tail1", Vector3(-40, 0, 0))
			jaw = 14.0
			brows = 26.0
			ears = 24.0
			wag = 0.0
	if sad and pose != "sulk":
		lids = LID_SAD
		brows = 24.0
		ears = -4.0
		wag *= 0.2
		rig.add("neck", Vector3(10, 0, 0))
		rig.add("head", Vector3(8, 0, 16 * tilt))
	elif pose == "sit" or pose == "stand":
		_curious(delta)
		if _curious_left > 0.0:
			rig.add("head", Vector3(0, 0, 19 * _curious_side))
			ears += 9.0
		# Elle halète un peu, la langue sortie.
		if sin(_time * 0.45) > 0.55:
			jaw = 7.0 + absf(sin(_time * 12.0)) * 5.0
		_idle_habits(delta)
		if _yawn_left > 0.0:
			# Un grand bâillement : la gueule grande ouverte, les yeux plissés, la tête qui monte.
			var y := sin(clampf(1.0 - _yawn_left / YAWN_TIME, 0.0, 1.0) * PI)
			jaw = 38.0 * y
			lids = LID_CLOSED * 0.7 * y
			ears -= 10.0 * y
			rig.add("head", Vector3(-16 * y, 0, 0))
			rig.add("neck", Vector3(-8 * y, 0, 0))
		elif _sniff_left > 0.0:
			# Elle lève le nez et renifle : de petits coups rapides.
			rig.add("head", Vector3(-12, sin(_time * 3.0) * 10, 0))
			quick["head"] = quick.get("head", Vector3.ZERO) + Vector3(absf(sin(_time * 22.0)) * -2.5, 0, 0)
			jaw = 2.0
	if pose != "happy":
		position.y = 0.0
	if carrying and pose != "reach":
		jaw = 16.0
	if chewing:
		jaw = 8.0 + absf(sin(_time * 13.0)) * 20.0
		quick["head"] = quick.get("head", Vector3.ZERO) + Vector3(sin(_time * 13.0) * 3, 0, 0)
	rig.add("chest", Vector3(breathe * 0.9, 0, 0))
	quick["jaw"] = Vector3(jaw, 0, 0)
	quick["tail1"] = Vector3(0, sin(_time * wag_speed) * wag, 0)
	quick["tail2"] = Vector3(0, sin(_time * wag_speed - 0.9) * wag * 0.9, 0)
	quick["tail3"] = Vector3(0, sin(_time * wag_speed - 1.8) * wag * 0.8, 0)
	_blink -= delta
	if _blink < 0.0:
		_blink = randf_range(1.8, 5.0)
	var lid := LID_CLOSED if _blink < 0.12 else lids
	for s: String in ["L", "R"]:
		var side := 1.0 if s == "L" else -1.0
		quick["lid" + s] = Vector3(lid, 0, 0)
		rig.add("brow" + s, Vector3(0, 0, -brows * side))
		rig.add("ear" + s, Vector3(0, 0, (ears + sin(_time * 1.3 + side) * 2.0) * side))
	rig.apply(delta, 13.0, quick)
	_stretch_body(delta)
	_plant_feet(delta, bounce)


## Ses petites habitudes au repos : bâiller quand elle est assise, renifler l'air quand elle est debout.
func _idle_habits(delta: float) -> void:
	_yawn_left -= delta
	_sniff_left -= delta
	if pose == "sit":
		_yawn_wait -= delta
		if _yawn_wait <= 0.0:
			_yawn_wait = randf_range(9.0, 16.0)
			_yawn_left = YAWN_TIME
	elif pose == "stand":
		_sniff_wait -= delta
		if _sniff_wait <= 0.0:
			_sniff_wait = randf_range(4.0, 8.0)
			_sniff_left = 1.2


## Par moments, elle penche la tête d'un côté, l'air de se demander ce qui se passe.
func _curious(delta: float) -> void:
	if _curious_left > 0.0:
		_curious_left -= delta
		return
	_curious_wait -= delta
	if _curious_wait <= 0.0:
		_curious_wait = randf_range(2.5, 5.5)
		_curious_left = randf_range(1.0, 1.8)
		_curious_side = -_curious_side


func _stretch_body(delta: float) -> void:
	_stretch = lerpf(_stretch, 1.0 if pose == "reach" or pose == "sniff" else 0.0, 1.0 - exp(-delta * 20.0))
	for bone: String in STRETCH:
		var i: int = rig.bones[bone]
		rig.skeleton.set_bone_pose_position(i, rig.skeleton.get_bone_rest(i).origin * (1.0 + STRETCH[bone] * _stretch))


## Pose les pattes au sol ; dressée, elle accroche ses pattes avant au bord du meuble.
func _plant_feet(delta: float, bounce: float) -> void:
	var up := pose == "reach"
	var low := INF
	for f: String in (HIND_FEET if up else FEET):
		low = minf(low, rig.position_of(f).y - rig.rest_position_of(f).y)
	var height := -low
	var forward := 0.0
	if up:
		var wrists := (rig.position_of("pawL") + rig.position_of("pawR")) * 0.5
		height = maxf(height, surface_y + PAW_ABOVE - wrists.y)
		forward = PAW_REACH - wrists.z
	_ground = lerpf(_ground, height, 1.0 - exp(-delta * (22.0 if up or _ground > 0.1 else 30.0)))
	model.position.y = _ground + bounce
	model.position.z = lerpf(model.position.z, forward, 1.0 - exp(-delta * 18.0))

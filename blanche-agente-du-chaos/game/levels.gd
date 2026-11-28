class_name Levels
extends RefCounted
## Les niveaux : un fichier de données par niveau dans res://levels/. Chaque niveau dit sa pièce (`"piece"`, la cuisine
## par défaut) et qui surveille (`"watcher"`, Maman par défaut).
##
## Une mission peut se jouer en plusieurs actes, d'une pièce à l'autre (`"actes"` : la fête de Maman, partout dans la
## maison). Chaque acte reprend les clés de la mission et remplace celles qu'il donne ; le pointage continue d'un acte
## à l'autre (`Sim` passe à l'acte suivant quand le temps de l'acte est écoulé).

const COUNT := 17
const REQUIRED := [
	"id", "meal", "novelty", "intro", "duration", "hint_min", "window_mult", "look", "stations", "move_chance",
	"feint_chance", "surprise_chance", "round_chance", "noise", "noisy_spots", "helpers", "spots", "foods", "weights",
	"spawn", "max_items", "treasure_at", "treasure_points", "stars",
]
const WATCHERS := ["maman", "papa", "charlotte"]
## Tout le monde, dans l'ordre où les modèles sont préparés au démarrage (la famille, puis la visite qui revient souvent).
const PEOPLE := ["maman", "papa", "charlotte", "tante", "oncle", "alyzee"]
## Les invités de la fête de Maman (inventés) : leurs modèles ne sont préparés qu'au chargement de la mission.
const GUESTS := ["grand_maman", "grand_papa", "ginette", "rejean", "sylvie", "marc", "josee", "felix", "rosalie"]
## Ce qu'une personne debout qui ne bouge pas (`"figurants"`) peut faire.
const FIGURANT_POSES := ["chat", "jaser", "wave", "cheer", "laugh", "idle"]
const ROLES := ["complice", "temoin", "decor"]


## Une personne qu'on sait montrer (la famille, la visite, les invités de la fête).
static func known(who: String) -> bool:
	return PEOPLE.has(who) or GUESTS.has(who)


static func path_of(id: int) -> String:
	return "res://levels/niveau_%d.json" % id


static func load_level(id: int) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path_of(id)))
	assert(parsed is Dictionary, "niveau illisible : " + path_of(id))
	return parsed


## La pièce où se joue un niveau (celle du premier acte, pour une mission en plusieurs actes).
static func piece_of(level: Dictionary) -> String:
	if level.has("actes"):
		return str(level.actes[0].get("piece", level.get("piece", "cuisine")))
	return str(level.get("piece", "cuisine"))


## L'onglet de l'écran des missions où se range un niveau (sa pièce, sauf s'il en dit un autre).
static func tab_of(level: Dictionary) -> String:
	return str(level.get("onglet", piece_of(level)))


## Les actes d'une mission, chacun complet (les clés de la mission, remplacées par celles de l'acte) ; une mission en
## une seule pièce n'en a qu'un : elle-même.
static func acts(level: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not level.has("actes"):
		out.append(level)
		return out
	for i in level.actes.size():
		var act: Dictionary = level.duplicate(true)
		act.erase("actes")
		act.merge(level.actes[i].duplicate(true), true)
		act.acte = i
		act.actes_total = level.actes.size()
		out.append(act)
	return out


## Tous ceux qu'on voit dans une mission (pour préparer leurs modèles au chargement).
static func cast_of(level: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for act in acts(level):
		var who: Array = [act.get("watcher", "maman")] + act.get("helpers", [])
		for key: String in ["seated", "walkers", "figurants"]:
			for p: Dictionary in act.get(key, []):
				who.append(p.who)
		for w: String in who:
			if not out.has(w):
				out.append(w)
	return out


## Les problèmes d'un niveau (vide s'il est correct). `map` est le plan de sa pièce.
static func validate(level: Dictionary, map: RoomMap) -> PackedStringArray:
	var out := PackedStringArray()
	if level.has("actes"):
		# Chaque acte se vérifie dans sa propre pièce.
		if level.actes.size() < 2:
			out.append("une mission en actes en a au moins deux")
		for act in acts(level):
			var m := map if map.id == piece_of(act) else RoomMap.new(piece_of(act))
			for problem in validate(act, m):
				out.append("acte %d : %s" % [act.acte + 1, problem])
		return out
	for key: String in REQUIRED:
		if not level.has(key):
			out.append("clé manquante : " + key)
	if not out.is_empty():
		return out
	if map.id != piece_of(level):
		out.append("plan de la mauvaise pièce : " + map.id)
	if not WATCHERS.has(level.get("watcher", "maman")):
		out.append("personne qui surveille inconnue : " + str(level.watcher))
	for s: String in level.stations:
		if not map.stations.has(s):
			out.append("poste inconnu : " + s)
	for s: String in level.spots:
		if not map.spots.has(s):
			out.append("endroit inconnu : " + s)
	for s: String in level.noisy_spots:
		if not level.spots.has(s):
			out.append("endroit bruyant absent du niveau : " + s)
	for k: String in Sim.SIZE_KEYS:
		if not level.foods.has(k):
			out.append("nourriture manquante : " + k)
	for p: Dictionary in level.get("seated", []):
		if not map.seats.has(p.get("seat", "")):
			out.append("place inconnue : " + str(p.get("seat")))
		if not ROLES.has(p.get("role", "")):
			out.append("rôle inconnu : " + str(p.get("role")))
		if not known(p.get("who", "")):
			out.append("personne inconnue : " + str(p.get("who")))
	# Une place n'est prise qu'une fois, en comptant celle où Maman s'assoit à table.
	var taken := {}
	for id: String in level.stations:
		if map.stations.has(id) and map.stations[id].seated:
			for seat: String in map.seats:
				if (map.seats[seat].pos as Vector2).distance_to(map.stations[id].pos) < 0.05:
					taken[seat] = "maman"
	for p: Dictionary in level.get("seated", []):
		if taken.has(p.get("seat", "")):
			out.append("place prise deux fois : " + str(p.get("seat")))
		taken[p.get("seat", "")] = p.get("who", "")
	if level.has("plat") and not (PersonView.DISHES.has(level.plat) or level.plat == "cafe"):
		out.append("plat inconnu : " + str(level.plat))
	for w: Dictionary in level.get("walkers", []):
		if not known(w.get("who", "")):
			out.append("personne inconnue : " + str(w.get("who")))
		var points: Array = w.get("points", [])
		var distinct := {}
		for name_: String in points:
			distinct[name_] = true
		if distinct.size() < 2 or not points.has(w.get("start", "")):
			out.append("la visite qui circule a besoin de deux endroits et d'un départ parmi eux")
		for name_: String in points:
			if not map.data.get("waypoints", {}).has(name_):
				out.append("point de passage inconnu : " + name_)
	for f: Dictionary in level.get("figurants", []):
		if not known(f.get("who", "")):
			out.append("personne inconnue : " + str(f.get("who")))
		if not map.has_point(str(f.get("at", ""))):
			out.append("point de passage inconnu : " + str(f.get("at")))
		if not FIGURANT_POSES.has(f.get("pose", "chat")):
			out.append("pose de figurant inconnue : " + str(f.get("pose")))
	# Personne n'est deux fois dans la même pièce.
	var seen := {level.get("watcher", "maman"): true}
	for key: String in ["seated", "walkers", "figurants"]:
		for p: Dictionary in level.get(key, []):
			if seen.has(p.get("who", "")):
				out.append("deux fois dans la pièce : " + str(p.get("who")))
			seen[p.get("who", "")] = true
	for h: String in level.helpers:
		if seen.has(h):
			out.append("deux fois dans la pièce : " + h)
	for m: Dictionary in level.get("moments", []):
		if not Sim.ACTIVITY_WINDOWS.has(str(m.get("activity", ""))):
			out.append("moment inconnu : " + str(m.get("activity")))
		if not (float(m.get("at", -1.0)) > 0.0 and float(m.get("at", 2.0)) < 1.0):
			out.append("un moment se place entre 0 et 1 de l'acte")
	if level.has("repliques") and not Texts.WATCH_SETS.has(str(level.repliques)):
		out.append("répliques inconnues : " + str(level.repliques))
	if level.has("surprise") and not Sim.ACTIVITY_WINDOWS.has(str(level.surprise.get("activity", ""))):
		out.append("surprise inconnue : " + str(level.surprise))
	if level.has("dark") and not (level.dark.has("near") and level.dark.has("far") and level.dark.near < level.dark.far):
		out.append("le noir demande near < far")
	for key: String in ["slip_wait", "spawn", "look"]:
		if level.has(key) and (level[key].size() != 2 or level[key][0] > level[key][1]):
			out.append("intervalle mal formé : " + key)
	var outside: Array = level.stations.filter(func(s: String) -> bool: return map.stations.has(s) and map.stations[s].outside)
	if not outside.is_empty() and map.mom_door == Vector2.INF:
		out.append("sortie sans porte dans le plan")
	if outside.size() == level.stations.size():
		out.append("aucun poste dans la pièce")
	if outside.has(level.stations[0]):
		out.append("le premier poste doit être dans la pièce")
	if float(level.round_chance) > 0.0 and map.ring.is_empty():
		out.append("tour demandé sans tour dans le plan")
	if level.stars.size() != 3 or not (level.stars[0] < level.stars[1] and level.stars[1] < level.stars[2]):
		out.append("étoiles : trois seuils croissants")
	if level.weights.size() != 3:
		out.append("poids : miette, petit, gros")
	if level.hint_min < Sim.DESCEND_TIME + 0.15:
		out.append("indice trop court pour redescendre")
	return out

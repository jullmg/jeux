"""Maman, Papa et Charlotte : personnages stylisés sur un même squelette. Ils regardent vers +z.

Blender --background --python tools/blender/people.py
"""
import math
import pathlib
import random
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
import common as C  # noqa: E402
import heads  # noqa: E402
import bpy  # noqa: E402
from mathutils import Matrix, Vector, noise  # noqa: E402
from mathutils.kdtree import KDTree  # noqa: E402


def _soft(parts, armature, color, voxel, smoothing, fold_heights, k, streaks=0.0):
    """Fond des pièces en une surface lisse, reprend leurs poids, puis y creuse des plis et peint le tissu."""
    source = [Vector(v) for v in parts.verts]
    weights = parts.groups
    tree = KDTree(len(source))
    for i, v in enumerate(source):
        tree.insert(v, i)
    tree.balance()
    ob = parts.build()
    ob.vertex_groups.clear()
    C.remesh(ob, voxel, smoothing, 0.35)

    def weights_at(p):
        total = {}
        for _co, i, d in tree.find_n(p, 8):
            w = 1.0 / (d + 0.006) ** 3
            for bone, share in weights[i].items():
                total[bone] = total.get(bone, 0.0) + share * w
        best = sorted(total.items(), key=lambda kv: -kv[1])[:3]
        s = sum(v for _, v in best)
        return {bone: v / s for bone, v in best}

    def fold(p):
        """Les plis : plus marqués près des coudes, de la taille et des genoux."""
        near = sum(math.exp(-((p.y - h) / (0.075 * k)) ** 2) for h in fold_heights)
        return noise.noise(Vector((p.x * 22.0, p.y * 55.0, p.z * 22.0))) * 0.0032 * k * min(1.0, near)

    if color is not None:
        folds = {}
        normals = [v.normal.copy() for v in ob.data.vertices]
        for i, v in enumerate(ob.data.vertices):
            p = Vector((v.co.x, v.co.z, -v.co.y))
            folds[i] = fold(p)
            v.co += normals[i] * folds[i]
        base = C.vec(color)
        index = iter(range(len(ob.data.vertices)))

        def color_at(p):
            i = next(index)
            grain = noise.noise(p * 260.0)
            cloud = noise.noise(p * 13.0)
            line = noise.noise(Vector((p.x * 210.0, p.y * 16.0, p.z * 210.0)))
            shade = 1.0 + 0.10 * grain + 0.07 * cloud + 0.16 * streaks * line * (0.5 if streaks >= 1.0 else 1.0) \
                + folds[i] * 22.0
            # un peu d'éclat dans les tissus très foncés, pour qu'on lise les plis
            return base * shade + Vector((1, 1, 1)) * 0.0025 * max(0.0, grain + cloud)

        C.paint(ob, color_at)
    C.weigh(ob, weights_at)
    C.skin(ob, armature)


def build(who, spec):
    # `-- tante oncle` : ne refaire que ceux-là.
    only = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    if only and who not in only:
        return
    C.reset()
    C._materials.clear()
    C._painted.clear()
    rng = random.Random(sum(map(ord, who)))
    k = spec["height"] / 1.66          # tout est dessiné pour 1,66 m puis mis à l'échelle
    child = spec.get("child", False)
    head_k = 1.2 if child else 1.0
    wide = spec.get("shoulders", 1.0)

    def P(x, y, z):
        return (x * k, y * k, z * k)

    # hauteurs
    hip_y, knee_y, ankle_y = 0.88, 0.47, 0.085
    chest_y, neck_y, head_y = 1.17, 1.40, 1.515
    sh_x = 0.185 * wide
    bones = [
        ("root", None, P(0, 0, 0), P(0, 0.1, 0)),
        ("hips", "root", P(0, hip_y, 0), P(0, 1.0, 0)),
        ("spine", "hips", P(0, 1.0, 0), P(0, chest_y, 0)),
        ("chest", "spine", P(0, chest_y, 0), P(0, neck_y - 0.03, 0)),
        ("neck", "chest", P(0, neck_y - 0.03, 0), P(0, head_y - 0.03, 0)),
        ("head", "neck", P(0, head_y - 0.03, 0), P(0, head_y + 0.15, 0)),
    ]
    for side, s in (("L", 1), ("R", -1)):
        bones += [
            ("arm" + side, "chest", P(sh_x * s, 1.33, 0), P((sh_x + 0.055) * s, 1.07, 0)),
            ("forearm" + side, "arm" + side, P((sh_x + 0.055) * s, 1.07, 0), P((sh_x + 0.085) * s, 0.83, 0.02)),
            ("hand" + side, "forearm" + side, P((sh_x + 0.085) * s, 0.83, 0.02), P((sh_x + 0.095) * s, 0.74, 0.03)),
            ("thigh" + side, "hips", P(0.09 * s, hip_y, 0), P(0.095 * s, knee_y, 0.005)),
            ("shin" + side, "thigh" + side, P(0.095 * s, knee_y, 0.005), P(0.095 * s, ankle_y, -0.01)),
            ("foot" + side, "shin" + side, P(0.095 * s, ankle_y, -0.01), P(0.095 * s, 0.03, 0.13)),
        ]
    armature = C.make_armature("Squelette", bones)

    M = C.material
    skin = M("peau", spec["skin"], 0.62)
    top = M("haut", spec["top"], 0.9)
    top2 = M("haut2", spec.get("top2", spec["top"]), 0.95)
    trim = M("bordure", spec.get("trim", spec["top"]), 0.9)
    pants = M("pantalon", spec["pants"], 0.85)
    shoes = M("chaussures", spec["shoes"], 0.7)

    body = C.Obj("Corps")
    # les parties fondues en une seule surface lisse : le haut (torse et bras), le bas (bassin et jambes), les mains
    shirt = C.Obj("Haut")
    trousers = C.Obj("Bas")
    hands = C.Obj("Mains")
    shirt_m = C.material("tissu_haut", "#ffffff", 0.92, vertex_colors=True)
    trousers_m = C.material("tissu_bas", "#ffffff", 0.9, vertex_colors=True)

    def blend(a, b, y, mid, half):
        """Poids qui passe de l'os a (en haut) à l'os b (en bas) autour de la hauteur mid."""
        t = max(0.0, min(1.0, (y / k - (mid - half)) / (2 * half)))
        return {a: t, b: 1.0 - t}

    def torso_w(v):
        y = v.y / k
        if y > 1.2:
            return {"chest": 1.0}
        if y > 1.08:
            return blend("chest", "spine", v.y, 1.14, 0.07)
        if y > 0.93:
            return blend("spine", "hips", v.y, 1.0, 0.07)
        return {"hips": 1.0}

    # bassin et torse
    hip_r = spec.get("hip_r", 0.15)
    trousers.tube([P(0, 0.84, 0), P(0, 0.93, 0), P(0, 1.0, 0)], [hip_r * 0.82 * k, hip_r * 0.94 * k, hip_r * 0.80 * k], trousers_m,
                  seg=28, squash=(1.0, 0.72), weights=torso_w)
    chest_r = spec.get("chest_r", 0.165)
    path, radii = C.curve([P(0, 0.94, 0), P(0, 1.03, 0.0), P(0, 1.12, 0.005), P(0, 1.22, 0.01), P(0, 1.30, 0.0), P(0, 1.36, 0)],
                          [r * k for r in (hip_r * 1.05, hip_r * 0.97, chest_r * 0.95, chest_r, chest_r * 0.97, 0.11)], 3)
    shirt.tube(path, radii, shirt_m, seg=32, squash=(spec.get("torso_x", 1.08) * wide, 0.70), weights=torso_w)
    body.torus(P(0, 0.945, 0), hip_r * 0.97 * k, 0.013 * k, top2, sides=8, squash=0.70, weights={"hips": 1.0})
    for side, s in (("L", 1), ("R", -1)):
        a, f, h = "arm" + side, "forearm" + side, "hand" + side
        shoulder = P(sh_x * 0.84 * s, 1.282, 0)
        elbow = P((sh_x + 0.055) * s, 1.07, 0)
        wrist = P((sh_x + 0.083) * s, 0.845, 0.018)

        def arm_w(v, a=a, f=f):
            if v.y / k > 1.27 and abs(v.x / k) < sh_x + 0.01:
                return {a: 0.55, "chest": 0.45}
            return blend(a, f, v.y, 1.07, 0.045)

        r = spec.get("arm_r", 0.054)
        path, radii = C.curve([shoulder, P((sh_x + 0.025) * s, 1.22, 0), elbow, P((sh_x + 0.07) * s, 0.96, 0.008), wrist],
                              [v * k for v in (r * 0.96, r * 0.96, r * 0.84, r * 0.76, r * 0.62)], 5)
        shirt.tube(path, radii, shirt_m, seg=18, weights=arm_w)
        body.torus(wrist, r * 0.62 * k, 0.012 * k, trim, axis=(0.12 * s, -1, 0.08), sides=8, weights={f: 1.0})
        # main : paume, pouce et doigts
        hw = {h: 1.0}
        palm = Vector(P((sh_x + 0.09) * s, 0.795, 0.025))
        hands.ball(palm, (0.022 * k, 0.045 * k, 0.034 * k), skin, weights=hw)
        for i in range(4):
            z = 0.001 + i * 0.0172
            base = Vector(P((sh_x + 0.092) * s, 0.775, z))
            long = 0.050 if i in (1, 2) else 0.042
            # des doigts un peu repliés vers la paume
            hands.tube([base, base + Vector((0.004 * s * k, -long * 0.62 * k, 0.005 * k)),
                        base + Vector((-0.010 * s * k, -long * k, 0.008 * k))], [0.0090 * k, 0.0082 * k, 0.0066 * k], skin,
                       seg=8, weights=hw, cap_rings=3)
        hands.tube([P((sh_x + 0.082) * s, 0.81, 0.045), P((sh_x + 0.07) * s, 0.765, 0.068)], [0.012 * k, 0.009 * k], skin,
                   seg=8, weights=hw, cap_rings=3)
        # jambe
        t, sh, ft = "thigh" + side, "shin" + side, "foot" + side

        def leg_w(v, t=t, sh=sh):
            if v.y / k > 0.84:
                return {t: 0.6, "hips": 0.4}
            return blend(t, sh, v.y, knee_y, 0.05)

        lr = spec.get("leg_r", 0.082)
        path, radii = C.curve([P(0.082 * s, 0.9, 0), P(0.092 * s, 0.68, 0.004), P(0.095 * s, knee_y, 0.005),
                               P(0.095 * s, 0.28, -0.004), P(0.095 * s, 0.105, -0.01)],
                              [v * k for v in (lr, lr * 0.86, lr * 0.66, lr * 0.62, lr * 0.5)], 5)
        trousers.tube(path, radii, trousers_m, seg=18, weights=leg_w)
        fw = {ft: 1.0}
        body.tube([P(0.095 * s, 0.05, -0.03), P(0.095 * s, 0.042, 0.115)], [0.055 * k, 0.048 * k], shoes, seg=16,
                  squash=(1.0, 0.75), weights=fw)
        body.cyl(P(0.095 * s, 0.06, -0.012), 0.046 * k, 0.07 * k, trim if child else shoes, seg=14, weights=fw)

    # cou et tête
    body.tube([P(0, 1.34, 0), P(0, 1.46, 0.004)], spec.get("neck_r", 0.047) * k, skin, seg=16,
              weights=lambda v: blend("neck", "chest", v.y, 1.37, 0.04))
    body.torus(P(0, 1.362, 0.002), (spec.get("neck_r", 0.047) + 0.016) * k, 0.017 * k, trim, sides=10, squash=0.9,
               weights={"chest": 1.0})
    hc = Vector(P(0, head_y + 0.035 * head_k, 0.006))
    hr = k * head_k

    # vêtements propres à chacun
    for decoration in spec.get("extras", []):
        decoration(body, P, k, torso_w, M)

    C.skin(body.build(), armature)
    waist = 1.0 * k
    _soft(shirt, armature, spec["top"], 0.0042, 10, [waist, 1.07 * k], k, streaks=1.0)
    _soft(trousers, armature, spec["pants"], 0.0042, 6, [knee_y * k, 0.86 * k], k, streaks=spec.get("denim", 0.0))
    _soft(hands, armature, None, 0.0022, 3, [], k)
    heads.build(who, armature, spec, hc, hr, rng)

    C.for_game(True)
    C.export(spec["file"])
    C.for_game(False)
    for o in bpy.data.objects:
        if o.name.startswith("Bouche") and o.name != "BoucheSourire":
            o.hide_render = True
    h = spec["height"]
    C.render(spec["file"], (0.9, h * 0.85, 2.7), (0.0, h * 0.52, 0), 36, (800, 1100))
    C.render(spec["file"] + "_tete", (0.16, h * 0.93, 0.85), (0.0, h * 0.91, 0), 26, (800, 800))


def emblem(body, P, k, torso_w, M):
    """Le motif du chandail de Maman : une grande forme arrondie en trois lignes."""
    for i, color in enumerate(("#c9ac4e", "#dcdcd6", "#c9ac4e")):
        m = M("motif%d" % i, color, 0.8)
        r = 0.062 - i * 0.014
        pts = [P(-r * 0.9, 1.2 + r * 0.75, 0.124), P(r * 0.35, 1.2 + r * 0.75, 0.128), P(r, 1.2, 0.128),
               P(r * 0.35, 1.2 - r * 0.75, 0.124), P(-r * 0.9, 1.2 - r * 0.75, 0.12)]
        path, radii = C.curve(pts, [0.0048 * k] * 5, 5)
        body.tube(path, radii, m, seg=8, weights=torso_w, cap_rings=2)


def open_hoodie(body, P, k, torso_w, M):
    """Le kangourou ouvert de Papa : t-shirt kaki visible au milieu, capuche dans le dos."""
    tee = M("tshirt", "#7b7a62", 0.9)
    sherpa = M("mouton", "#8a5a30", 1.0)
    pts = [P(0, 0.98, 0.112), P(0, 1.1, 0.122), P(0, 1.22, 0.13), P(0, 1.31, 0.11), P(0, 1.355, 0.065)]
    path, radii = C.curve(pts, [v * k for v in (0.035, 0.042, 0.05, 0.045, 0.03)], 4)
    body.tube(path, radii, tee, seg=14, squash=(1.35, 0.35), weights=torso_w)
    for s in (1, -1):
        pts = [P(0.04 * s, 0.97, 0.122), P(0.052 * s, 1.1, 0.132), P(0.062 * s, 1.22, 0.138), P(0.062 * s, 1.31, 0.12),
               P(0.058 * s, 1.37, 0.06)]
        path, radii = C.curve(pts, [v * k for v in (0.012, 0.014, 0.019, 0.022, 0.02)], 4)
        body.tube(path, radii, sherpa, seg=10, weights=torso_w)
    body.tube([P(-0.08, 1.34, -0.07), P(0, 1.30, -0.125), P(0.08, 1.34, -0.07)], [0.04 * k, 0.065 * k, 0.04 * k], sherpa,
              seg=14, weights={"chest": 1.0})


def fleece(body, P, k, torso_w, M):
    """La polaire crème de Charlotte : col et patte verts à boutons-pression."""
    sage = M("sauge", "#7ea58c", 0.95)
    snap = M("pression", "#eeeae0", 0.35, 0.4)
    pts = [P(0, 1.34, 0.085), P(0, 1.24, 0.131), P(0, 1.14, 0.123)]
    path, radii = C.curve(pts, [0.022 * k] * 3, 4)
    body.tube(path, radii, sage, seg=10, squash=(1.0, 0.45), weights=torso_w)
    for y, z in ((1.31, 0.112), (1.24, 0.144), (1.17, 0.14)):
        body.ball(P(0, y, z), 0.008 * k, snap, weights={"chest": 1.0}, seg=10, rings=8)
    for s in (1, -1):
        body.tube([P(0.012 * s, 1.355, 0.07), P(0.075 * s, 1.33, 0.088)], [0.022 * k, 0.012 * k], sage, seg=10,
                  squash=(1.0, 0.45), weights={"chest": 1.0})


build("maman", dict(
    file="maman", height=1.66, skin="#e8b49a", hair="#c7b193", hair2="#8c7055", hair_root="#463023", brow="#5a3d2a",
    eyes="#7a5426", lips="#c46e6c", top="#1d1c20", top2="#151418", trim="#26242a", pants="#2a2930", shoes="#c98a8f",
    hip_r=0.158, chest_r=0.155, shoulders=0.98, extras=[emblem]))

build("papa", dict(
    file="papa", height=1.82, skin="#dfaa8d", hair="#7d5b3c", hair2="#5e422c", hair_root="#422e1f", denim=1.0, brow="#4a321f",
    eyes="#6a93b3", eye_rim="#233a4c", lash="#6b4734", lips="#bd7a6c", mouth_line="#7d463d", stubble="#9a7260",
    top="#8a5a30", top2="#74491f", trim="#74491f", pants="#3f5675", shoes="#5b5a60", neck_r=0.057,
    hip_r=0.15, chest_r=0.17, shoulders=1.12, torso_x=0.97, arm_r=0.058, extras=[open_hoodie]))

build("charlotte", dict(
    file="charlotte", height=1.28, child=True, skin="#efbea2", hair="#b88e5e", hair2="#8c6440", hair_root="#5c3e28",
    brow="#7a5234", eyes="#5e3b20", lips="#cf756c", top="#eee5d2", top2="#d9cfba", trim="#7ea58c", pants="#8d6f86",
    shoes="#d98ab0", neck_r=0.042, hip_r=0.14, chest_r=0.15, shoulders=0.92, arm_r=0.056, leg_r=0.074,
    extras=[fleece]))


def _on_torso(y, a, hip_r, chest_r, lift=0.006):
    """Un point sur le devant du torse (y : hauteur, a : angle depuis l'avant), d'après les rayons du haut."""
    heights = (0.94, 1.03, 1.12, 1.22, 1.30, 1.36)
    radii = (hip_r * 1.05, hip_r * 0.97, chest_r * 0.95, chest_r, chest_r * 0.97, 0.11)
    for i in range(len(heights) - 1):
        if heights[i] <= y <= heights[i + 1]:
            t = (y - heights[i]) / (heights[i + 1] - heights[i])
            r = radii[i] + (radii[i + 1] - radii[i]) * t + lift
            break
    else:
        r = radii[-1] + lift
    return math.sin(a) * r * 0.99, math.cos(a) * r * 0.70 + 0.008


def pyjama(body, P, k, torso_w, M):
    """Le pyjama rose de Charlotte : des pois blancs en quinconce, posés à plat sur le tissu, et sa patte à boutons."""
    dot = M("pois", "#fff6f8", 0.8)
    button = M("bouton_pyjama", "#ffffff", 0.4)
    for row, y in enumerate((1.0, 1.06, 1.12, 1.18, 1.24, 1.3)):
        for col in range(-3, 4):
            a = (col + (0.5 if row % 2 else 0.0)) * 0.36
            if abs(a) > 1.15:
                continue
            x, z = _on_torso(y, a, 0.14, 0.15)
            body.ball(P(x, y, z), (0.0072 * k, 0.0072 * k, 0.0016 * k), dot, seg=10, rings=4, weights=torso_w,
                      matrix=Matrix.Rotation(a, 3, "Y"))
    for y in (1.27, 1.19, 1.11, 1.03):
        x, z = _on_torso(y, 0.0, 0.14, 0.15, 0.009)
        body.ball(P(x, y, z), 0.0062 * k, button, weights=torso_w, seg=8, rings=6)


def bear_hoodie(body, P, k, torso_w, M):
    """Le coton ouaté d'Alyzée, plein de petits oursons : leur tête ronde, leurs oreilles et leur museau ; la poche
    kangourou, les cordons et le capuchon dans le dos."""
    brown = M("ourson", "#8a5a3a", 0.85)
    snout = M("museau_ourson", "#e8c9a6", 0.85)
    pocket = M("poche_ouate", "#a993cc", 0.95)
    cord = M("cordon", "#f4f0ea", 0.8)
    for x, y in ((-0.075, 1.27), (0.0, 1.235), (0.07, 1.28), (-0.045, 1.155), (0.05, 1.17), (-0.085, 1.07), (0.085, 1.075)):
        z = 0.128 if y > 1.12 else 0.122
        body.ball(P(x, y, z), (0.017 * k, 0.016 * k, 0.004 * k), brown, seg=12, rings=6, weights=torso_w)
        for s in (-1, 1):
            body.ball(P(x + 0.012 * s, y + 0.013, z - 0.001), (0.0065 * k, 0.0065 * k, 0.003 * k), brown, seg=8,
                      rings=5, weights=torso_w)
        body.ball(P(x, y - 0.004, z + 0.003), (0.0075 * k, 0.006 * k, 0.002 * k), snout, seg=8, rings=5, weights=torso_w)
    # la poche kangourou : un rabat bombé collé au ventre
    x, z = _on_torso(1.04, 0.0, 0.138, 0.148, 0.004)
    body.ball(P(0, 1.045, z), (0.075 * k, 0.042 * k, 0.008 * k), pocket, seg=20, rings=8, weights=torso_w)
    for s in (1, -1):
        body.tube([P(0.025 * s, 1.345, 0.09), P(0.03 * s, 1.27, 0.128), P(0.028 * s, 1.21, 0.131)], [0.004 * k] * 3, cord,
                  seg=6, weights=torso_w)
        body.ball(P(0.028 * s, 1.205, 0.131), 0.006 * k, cord, seg=8, rings=5, weights=torso_w)
    body.tube([P(-0.085, 1.34, -0.06), P(0, 1.3, -0.13), P(0.085, 1.34, -0.06)], [0.045 * k, 0.07 * k, 0.045 * k],
              M("capuchon", "#b9a6d8", 0.95), seg=14, weights={"chest": 1.0})


def cardigan(body, P, k, torso_w, M):
    """Le cardigan rouge de ma tante, ouvert sur un chemisier crème, et ses boutons."""
    blouse = M("chemisier", "#efe6d6", 0.9)
    button = M("bouton", "#e8d9b8", 0.4, 0.3)
    pts = [P(0, 0.98, 0.112), P(0, 1.1, 0.122), P(0, 1.22, 0.128), P(0, 1.32, 0.1)]
    path, radii = C.curve(pts, [v * k for v in (0.026, 0.032, 0.04, 0.03)], 4)
    body.tube(path, radii, blouse, seg=12, squash=(1.35, 0.35), weights=torso_w)
    for y, z in ((1.24, 0.138), (1.15, 0.136), (1.06, 0.128)):
        body.ball(P(0.046, y, z), 0.007 * k, button, weights=torso_w, seg=8, rings=6)


def plaid(body, P, k, torso_w, M):
    """Le chandail vert de mon oncle : un col de chemise à carreaux qui dépasse."""
    collar = M("col_carreaux", "#b9483c", 0.85)
    for s in (1, -1):
        body.tube([P(0.01 * s, 1.36, 0.075), P(0.06 * s, 1.335, 0.09)], [0.02 * k, 0.012 * k], collar, seg=8,
                  squash=(1.0, 0.45), weights={"chest": 1.0})


build("charlotte_pyjama", dict(
    file="charlotte_pyjama", look="charlotte", height=1.28, child=True, skin="#efbea2", hair="#b88e5e", hair2="#8c6440",
    hair_root="#5c3e28", brow="#7a5234", eyes="#5e3b20", lips="#cf756c", top="#f2a9c4", top2="#e391b0", trim="#fbe1ea",
    pants="#f2a9c4", shoes="#f8e6ec", neck_r=0.042, hip_r=0.14, chest_r=0.15, shoulders=0.92, arm_r=0.056, leg_r=0.074,
    extras=[pyjama]))

build("alyzee", dict(
    file="alyzee", height=1.28, child=True, skin="#f8e2d8", hair="#1d1b20", hair2="#2c2932", hair_root="#0f0e12",
    brow="#262028", eyes="#3a2a22", lips="#d48c90", top="#b9a6d8", top2="#a993cc", trim="#a993cc", pants="#4f4170",
    shoes="#f4f0ea", neck_r=0.041, hip_r=0.138, chest_r=0.148, shoulders=0.9, arm_r=0.057, leg_r=0.072,
    extras=[bear_hoodie]))

build("tante", dict(
    file="tante", height=1.62, skin="#eec0a6", hair="#b9afa2", hair2="#968a7c", hair_root="#7c7064", brow="#7a6a5c",
    eyes="#5b6f4a", lips="#c26a72", top="#b23b47", top2="#962f3a", trim="#962f3a", pants="#3a3a42", shoes="#5a4034",
    hip_r=0.165, chest_r=0.16, shoulders=0.98, extras=[cardigan]))

build("oncle", dict(
    file="oncle", height=1.78, skin="#e2ae90", hair="#9d978e", hair2="#7d776e", hair_root="#6a645c", brow="#6e665c",
    eyes="#5b4a3a", lips="#b8786a", mouth_line="#7d463d", stubble="#b9b3aa", top="#4f6e54", top2="#435d47",
    trim="#435d47", pants="#b5a483", shoes="#3e3328", neck_r=0.055, hip_r=0.16, chest_r=0.175, shoulders=1.08,
    torso_x=1.02, arm_r=0.057, extras=[plaid]))


# ---------------------------------------------------------------- les invités de la fête de Maman (inventés)

def pearls(body, P, k, torso_w, M):
    """Le collier de perles de grand-maman, sur un col de chemisier."""
    pearl = M("perle", "#f4efe4", 0.25, 0.1)
    for i in range(17):
        a = -1.25 + 2.5 * i / 16
        y = 1.335 - 0.035 * math.cos(a * 1.1)
        x, z = math.sin(a) * 0.072, 0.06 + math.cos(a) * 0.045
        body.ball(P(x, y, z), 0.0075 * k, pearl, weights={"chest": 1.0}, seg=8, rings=6)


def tie(body, P, k, torso_w, M):
    """Grand-papa sur son trente-six : un col de chemise blanc et une cravate bourgogne."""
    white = M("col_blanc", "#f1eee6", 0.8)
    knot = M("cravate", "#7a2232", 0.7)
    for s in (1, -1):
        body.tube([P(0.01 * s, 1.36, 0.075), P(0.058 * s, 1.335, 0.092)], [0.02 * k, 0.012 * k], white, seg=8,
                  squash=(1.0, 0.45), weights={"chest": 1.0})
    body.ball(P(0, 1.33, 0.1), (0.014 * k, 0.012 * k, 0.008 * k), knot, weights={"chest": 1.0}, seg=10, rings=6)
    pts = [P(0, 1.32, 0.104), P(0, 1.25, 0.13), P(0, 1.16, 0.135), P(0, 1.09, 0.13)]
    path, radii = C.curve(pts, [v * k for v in (0.011, 0.016, 0.02, 0.006)], 4)
    body.tube(path, radii, knot, seg=10, squash=(1.0, 0.3), weights=torso_w)


def polo(body, P, k, torso_w, M):
    """Le polo de Réjean : un col rabattu et deux boutons."""
    collar = M("col_polo", "#2c5a99", 0.85)
    button = M("bouton_polo", "#f0f0ea", 0.4)
    for s in (1, -1):
        body.tube([P(0.012 * s, 1.36, 0.078), P(0.065 * s, 1.33, 0.092)], [0.022 * k, 0.012 * k], collar, seg=8,
                  squash=(1.0, 0.45), weights={"chest": 1.0})
    for y, z in ((1.3, 0.118), (1.255, 0.132)):
        body.ball(P(0, y, z), 0.006 * k, button, weights={"chest": 1.0}, seg=8, rings=6)


def scarf(body, P, k, torso_w, M):
    """Le foulard léger de Sylvie, noué sur le côté."""
    silk = M("foulard", "#f3c4d2", 0.6)
    body.torus(P(0, 1.355, 0.004), 0.066 * k, 0.017 * k, silk, sides=10, squash=0.9, weights={"chest": 1.0})
    body.tube([P(0.05, 1.34, 0.07), P(0.065, 1.27, 0.105), P(0.06, 1.2, 0.115)], [0.016 * k, 0.014 * k, 0.008 * k], silk,
              seg=8, squash=(1.0, 0.4), weights=torso_w)


def party_hat(color, head_k=1.2):
    """Un chapeau de fête pointu, un peu de travers, et son pompon (les cousins)."""
    def hat(body, P, k, torso_w, M):
        paper = M("chapeau_fete", color, 0.7)
        pom = M("pompon", "#fff3c4", 0.95)
        top = 1.515 + 0.035 * head_k + 0.118 * head_k
        base = Vector(P(0.012, top - 0.012, 0.0))
        tip = Vector(P(0.03, top + 0.13 * head_k, -0.012))
        body.tube([base, base.lerp(tip, 0.5), tip], [0.05 * k * head_k, 0.027 * k * head_k, 0.003 * k], paper, seg=16,
                  weights={"head": 1.0})
        body.ball(tip, 0.016 * k * head_k, pom, weights={"head": 1.0}, seg=10, rings=6)
    return hat


build("grand_maman", dict(
    file="grand_maman", height=1.56, skin="#f0c9b4", hair="#f1eeea", hair2="#d9d4ce", hair_root="#b9b2aa",
    brow="#a59d95", eyes="#5d6b7a", lips="#c4777c", top="#9a7fbf", top2="#8569ad", trim="#8569ad", pants="#57525e",
    shoes="#6a5240", hip_r=0.168, chest_r=0.16, shoulders=0.95, extras=[cardigan, pearls]))

build("grand_papa", dict(
    file="grand_papa", height=1.72, skin="#e8b89c", hair="#e2ded8", hair2="#c4bfb8", hair_root="#a39d95", brow="#d0cbc4",
    eyes="#4f6478", lips="#b98073", mouth_line="#80504a", top="#5f7896", top2="#526a86", trim="#526a86",
    pants="#4e473b", shoes="#2f2a24", neck_r=0.054, hip_r=0.16, chest_r=0.168, shoulders=1.04, torso_x=1.0, extras=[tie]))

build("ginette", dict(
    file="ginette", height=1.6, skin="#f2c6a8", hair="#c0623a", hair2="#a24d2b", hair_root="#7a3920", brow="#8a4a2e",
    eyes="#5a7a3e", lips="#d0596a", top="#e47a3c", top2="#cc6630", trim="#cc6630", pants="#303b58", shoes="#8a3a3a",
    hip_r=0.17, chest_r=0.162, shoulders=0.97, extras=[pearls]))

build("rejean", dict(
    file="rejean", height=1.76, skin="#e4b293", hair="#8f8880", hair2="#6f6860", hair_root="#4f4a44", brow="#5e5850",
    eyes="#6a5a44", lips="#b87a6a", mouth_line="#7d463d", stubble="#6f6860", top="#3f72b8", top2="#3563a3",
    trim="#3563a3", pants="#8e8068", shoes="#3a3128", neck_r=0.056, hip_r=0.17, chest_r=0.178, shoulders=1.06,
    torso_x=1.04, extras=[polo]))

build("sylvie", dict(
    file="sylvie", height=1.68, skin="#f6d4c0", hair="#ead09a", hair2="#d2b278", hair_root="#9b7a4a", brow="#a3814f",
    eyes="#4b7aa0", lips="#d1707a", top="#2aa39a", top2="#22897f", trim="#22897f", pants="#22262f", shoes="#c9a07a",
    hip_r=0.155, chest_r=0.152, shoulders=0.96, extras=[scarf]))

build("marc", dict(
    file="marc", height=1.83, skin="#d9a382", hair="#2c221c", hair2="#3a2c24", hair_root="#17110d", brow="#2a1f19",
    eyes="#4c3424", lips="#b37462", mouth_line="#6e3e34", stubble="#3a2b22", denim=1.0, top="#c33f3c", top2="#a93331",
    trim="#a93331", pants="#3b4c70", shoes="#e8e4da", neck_r=0.058, hip_r=0.155, chest_r=0.175, shoulders=1.12,
    torso_x=0.98, arm_r=0.06))

build("josee", dict(
    file="josee", height=1.64, skin="#9a6446", hair="#2e1c16", hair2="#3e271e", hair_root="#1a0f0b", brow="#22140f",
    eyes="#3a2216", lips="#9b4a4a", mouth_line="#6a2e2c", top="#e8b93a", top2="#d4a52c", trim="#d4a52c", pants="#3a3236",
    shoes="#2a2426", hip_r=0.16, chest_r=0.155, shoulders=0.97, extras=[cardigan]))

build("felix", dict(
    file="felix", height=1.38, child=True, skin="#f0c2a2", hair="#8e5c2c", hair2="#714620", hair_root="#4c2f16",
    brow="#6e4826", eyes="#4f6a35", lips="#cf7a6c", denim=1.0, top="#3f9455", top2="#357d48", trim="#f2f0e8",
    pants="#3b4a6b", shoes="#3a6fc4", neck_r=0.043, hip_r=0.14, chest_r=0.15, shoulders=0.94, arm_r=0.056, leg_r=0.075,
    extras=[party_hat("#3a8ee0")]))

build("rosalie", dict(
    file="rosalie", height=1.16, child=True, skin="#f6d2bc", hair="#dcae62", hair2="#c4934a", hair_root="#8f6630",
    brow="#a8803e", eyes="#4a6f98", lips="#d98490", top="#ffb0c8", top2="#f496b4", trim="#f496b4", pants="#7061ad",
    shoes="#f6eeee", neck_r=0.04, hip_r=0.134, chest_r=0.142, shoulders=0.88, arm_r=0.054, leg_r=0.07,
    extras=[party_hat("#f2c230")]))

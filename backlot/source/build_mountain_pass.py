"""Backlot set 9: MOUNTAIN PASS.  python3 -I build_mountain_pass.py  ->  mountain_pass/mountain_pass.blend
A narrow rock path high in the mountains runs north (+Y) along a ledge: a sheer cliff on its east side, a rock
shelf with GIANT FOOTPRINTS pressed into it on the west, then the drop to a hazy valley far below.  At y = 14
the path meets a deep gorge (26 m across, mist far below) crossed by a rope-and-plank bridge; a waterfall pours
off the far cliff into the gorge; beyond, the path climbs past a ruined stone watchtower on a crag.  Wind-bent
pines (wind from the west), snowy peaks all round (distant mountain backdrop with haze).
Origin: the path at y = 0 (z = 0); the near bridge head is at y ~ 13."""
import sys, os, math, time, random
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, '..', 'materials')]
import bpy
from mathutils import Vector
import mats, mats3, geo, look, kit, kit2, kit3, setbase

T0 = time.time()
M = geo.M
PI = math.pi
CODE, TITLE = 'MP', 'Mountain Pass'
sc, master, C = setbase.start(CODE, TITLE)
SET, NIGHT = C['set'], C['NIGHT']
mats.set_global(wet=0.0, moss=0.4)
rng = random.Random(9)

GY0, GY1 = 14.0, 40.0          # gorge south / north edges
GZ = -90.0                      # gorge floor
BX = 0.4                        # bridge axis x
VALLEY = -140.0
FOOT = [(-6.4, -10.8, 1.45, False), (-4.1, -4.4, 1.62, True), (-6.6, 2.0, 1.5, False), (-4.4, 8.4, 1.66, True)]


def V(x, y, z=0.0):
    return Vector((x * M, y * M, z * M))


def sstep(e0, e1, x):
    t = max(0.0, min(1.0, (x - e0) / (e1 - e0)))
    return t * t * (3 - 2 * t)


def px(y):
    return BX + 0.6 * math.sin(y / 12.0) * (1 - sstep(8.0, 13.0, y))


def zp(y):
    return 0.025 * min(y, 14.0)


def xw(y):
    """west rim of the shelf (the drop starts here); narrows toward the bridge head."""
    return -10.5 + 1.2 * math.sin(y / 7.0) + 6.5 * sstep(7.0, 13.5, y)


def h_near(x, y):
    p = px(y)
    if x > p + 1.6:
        d = x - (p + 1.6)
        H = 5.0 + 21.0 * (1 - sstep(3.0, 10.0, y))
        z = zp(y) + H * sstep(0.0, 5.0, d) ** 0.8 + 0.35 * max(0.0, d - 5.0) + 30.0 * sstep(10.0, 34.0, d)
        z += 2.2 * kit3.fbm(x, y, 0.0, 0.18, 4) * sstep(0.0, 2.0, d)
        return z
    w = xw(y)
    if x >= w:
        z = zp(y) + 0.12 * kit3.fbm(x, y, 3.0, 0.6, 3)
        if x < p - 1.4:
            z += 0.18 * kit3.fbm(x, y, 7.0, 0.3, 3) * sstep(0.0, 1.5, (p - 1.4) - x)
            for cx, cy, hd, left in FOOT:
                z += kit3.footprint_depth(x, y, cx, cy, hd, 3.0, 1.25, 0.36, left)
        return z
    d = w - x
    rim = 0.5 * math.exp(-((d - 0.4) / 0.5) ** 2)
    return zp(y) + rim - (VALLEY * -1 + zp(y)) * (1 - math.exp(-d / 7.0)) ** 1.3 + 2.0 * kit3.fbm(x, y, 1.0, 0.15, 4) * sstep(0, 3, d)


def channel(y):
    return 11.0 + 3.0 * (y - GY1) / 20.0


def h_far(x, y):
    zb = zp(14.0) + 0.1
    if x <= 5.0:
        w = -15.0 + 2.0 * math.sin(y / 9.0)
        z = zb + 4.6 * math.exp(-((x + 8.0) ** 2 + (y - 52.0) ** 2) / 34.0) + 0.15 * kit3.fbm(x, y, 2.0, 0.5, 3)
        z += 0.04 * max(0.0, y - 60.0) * 1.0 + 18.0 * sstep(95.0, 135.0, y)
        if x < w:
            d = w - x
            z -= (zb - VALLEY) * (1 - math.exp(-d / 8.0)) ** 1.3
            z += 1.5 * kit3.fbm(x, y, 1.0, 0.15, 4) * sstep(0, 3, d)
        return z
    d = x - 5.0
    z = zb + 28.0 * sstep(0.0, 4.0, d) + 0.8 * max(0.0, d - 4.0) + 25.0 * sstep(15.0, 45.0, d) + 0.05 * max(0.0, y - 60.0)
    z += 2.4 * kit3.fbm(x, y, 5.0, 0.16, 4) * sstep(0.0, 2.0, d)
    # stream notch feeding the waterfall
    xc = channel(y)
    zc = 24.0 + 1.1 * (y - GY1)
    z = min(z, zc + 0.6 * (x - xc) ** 2) if abs(x - xc) < 6.0 else z
    return z


# ==============================================================================================
# Near terrain: shelf + path (displaced rock, footprints), east cliff, west drop
# ==============================================================================================
YN0, YN1 = -32.0, GY0
shelf = geo.Builder('%s Shelf' % CODE, 41)
ys = kit3.dense_axis(YN0, YN1, 0.5, ((-13.0, 11.5),), 0.1)
nv = len(ys) - 1


def shelf_fn(s, t):
    y = ys[min(int(round(t * nv)), nv)]
    x0, x1 = xw(y) - 0.9, px(y) + 2.0
    x = x0 + (x1 - x0) * s
    return (x, y, h_near(x, y))


NU_S = 130
Vv, F = [], []
for j, y in enumerate(ys):
    x0, x1 = xw(y) - 0.9, px(y) + 2.0
    for i in range(NU_S + 1):
        x = x0 + (x1 - x0) * i / NU_S
        Vv.append((x, y, h_near(x, y)))
for j in range(nv):
    for i in range(NU_S):
        a = j * (NU_S + 1) + i
        F.append((a, a + 1, a + NU_S + 2, a + NU_S + 1))
shelf.mesh(Vv, F, 'Rock Path', [[(Vv[k][0], Vv[k][1]) for k in f] for f in F], True)
shelf.finish(SET, dicing=1.5)

# snow lying in the bottoms of the giant footprints (white feet on grey rock: readable at phone size)
fsn = geo.Builder('%s Footprint Snow' % CODE, 52)
for cx, cy, hd, left in FOOT:
    xs_f = [cx - 2.0 + 0.06 * i for i in range(68)]
    ys_f = [cy - 2.0 + 0.06 * j for j in range(68)]
    dep = {(i, j): kit3.footprint_depth(x, y, cx, cy, hd, 3.0, 1.25, 0.36, left) for j, y in enumerate(ys_f) for i, x in enumerate(xs_f)}
    Vf, Ff, idx = [], [], {}
    for j in range(67):
        for i in range(67):
            q = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]
            if all(dep[k] < -0.2 for k in q):
                f = []
                for (a_, b_) in q:
                    if (a_, b_) not in idx:
                        x, y = xs_f[a_], ys_f[b_]
                        idx[(a_, b_)] = len(Vf)
                        Vf.append((x, y, h_near(x, y) + 0.1 + 0.025 * kit3.fbm(x, y, 9.0, 3.0, 2)))
                    f.append(idx[(a_, b_)])
                Ff.append(tuple(f))
    fsn.mesh(Vf, Ff, 'Snow Cap', None, True)
fsn.finish(SET)

cliff = geo.Builder('%s Cliffs Near' % CODE, 42)
ysc = kit3.dense_axis(YN0, YN1, 0.8)
xs_e = [0.0] + [x for x in (0.4, 0.9, 1.5, 2.2, 3.0, 4.0, 5.2, 6.6, 8.2, 10.0, 12.5, 15.5, 19.0, 23.0, 28.0, 34.0, 42.0, 52.0, 65.0)]
Vv, F = [], []
for y in ysc:
    for dx in xs_e:
        x = px(y) + 2.0 + dx
        Vv.append((x, y, h_near(x, y)))
nu = len(xs_e) - 1
for j in range(len(ysc) - 1):
    for i in range(nu):
        a = j * (nu + 1) + i
        F.append((a, a + 1, a + nu + 2, a + nu + 1))
cliff.mesh(Vv, F, 'Cliff Rock Snow', None, True)
xs_w = [0.0, 0.3, 0.7, 1.2, 2.0, 3.0, 4.5, 6.5, 9.0, 12.5, 17.0, 23.0, 31.0, 42.0, 60.0]
Vv, F = [], []
for y in ysc:
    for dx in xs_w:
        x = xw(y) - 0.9 - dx
        Vv.append((x, y, h_near(x, y)))
nu = len(xs_w) - 1
for j in range(len(ysc) - 1):
    for i in range(nu):
        a = j * (nu + 1) + i
        F.append((a + nu + 1, a + nu + 2, a + 1, a))
cliff.mesh(Vv, F, 'Cliff Rock Snow', None, True)
cliff.finish(SET)
print('near terrain %.1fs' % (time.time() - T0))

# ==============================================================================================
# Far terrain (beyond the gorge): path + crag, far cliff with the stream notch, west drop
# ==============================================================================================
YF0, YF1 = GY1, 150.0
far = geo.Builder('%s Far Path' % CODE, 43)
ysf = kit3.dense_axis(YF0, YF1, 0.35, ((YF0, 70.0),), 0.25)
xs_p = kit3.dense_axis(-17.0, 5.3, 0.3)
kit3.grid_xy(far, xs_p, ysf, h_far, 'Rock Path', smooth=True)
far.finish(SET, dicing=2.0)
farc = geo.Builder('%s Cliffs Far' % CODE, 44)
xs_fe = [5.3, 5.6, 6.0, 6.6, 7.4, 8.4, 9.6, 10.4, 11.0, 11.6, 12.4, 13.6, 15.0, 17.0, 20.0, 24.0, 29.0, 36.0, 46.0, 60.0, 80.0]
ysf2 = kit3.dense_axis(YF0, YF1, 0.8, ((YF0, 52.0),), 0.4)
kit3.grid_xy(farc, xs_fe, ysf2, h_far, 'Cliff Rock Snow', smooth=True)
xs_fw = [-80.0, -60.0, -45.0, -35.0, -28.0, -23.0, -20.0, -18.5, -17.0]
kit3.grid_xy(farc, xs_fw, ysf2, h_far, 'Cliff Rock Snow', smooth=True)
farc.finish(SET)

# gorge walls (noise-pushed), mist below
gor = geo.Builder('%s Gorge' % CODE, 45)


def gwall(y_edge, sign, hfn, x0, x1, nu):
    def fn(s, t):
        x = x0 + (x1 - x0) * s
        top = hfn(x, y_edge)
        z = top + (GZ - top) * t
        e = min(1.0, t * 6.0)
        push = (kit3.fbm(x, y_edge, z, 0.12, 4) * 2.5 + 1.2 * t) * e
        return (x, y_edge + sign * push, z)
    gor.grid(nu, 36, fn, 'Cliff Rock', (x1 - x0, 100), smooth=True)


gwall(GY0, -1, lambda x, y: h_near(min(x, 60.0), y - 0.001), -70.0, 40.0, 140)
gwall(GY1, 1, lambda x, y: h_far(x, y + 0.001), -70.0, 40.0, 140)


def endwall(s, t):
    y = GY0 + (GY1 - GY0) * s
    top = 40.0 + 10 * math.sin(s * 3)
    z = top + (GZ - top) * t
    return (40.0 - kit3.fbm(40.0, y, z, 0.12, 4) * 2.5, y, z)


gor.grid(30, 30, endwall, 'Cliff Rock', (26, 130), smooth=True)
gor.finish(SET)
KM = kit.Kit('%s Mist' % CODE, 46)
kit3.mist_puffs(KM.b, -10.0, (GY0 + GY1) / 2, -48.0, 26, (45.0, 8.0, 6.0), (7.0, 13.0), 0.4, 3)
kit3.mist_puffs(KM.b, 11.0, GY1 - 4.0, -40.0, 8, (4.0, 3.0, 5.0), (3.0, 6.0), 0.7, 4)
KM.finish(SET, NIGHT, NIGHT)
print('far terrain + gorge %.1fs' % (time.time() - T0))

# ==============================================================================================
# Distant mountains (snowy peaks, haze) + valley floor
# ==============================================================================================
bk = geo.Builder('%s Peaks' % CODE, 47)
PEAKS = [(-380.0, 950.0, 820.0, 260.0), (220.0, 1250.0, 980.0, 300.0), (760.0, 820.0, 700.0, 240.0), (-900.0, 600.0, 640.0, 260.0),
         (1150.0, 300.0, 600.0, 260.0), (-1250.0, 1400.0, 900.0, 320.0), (500.0, 1900.0, 1050.0, 380.0), (-60.0, 520.0, 380.0, 170.0),
         (1300.0, 1300.0, 820.0, 300.0), (-700.0, -600.0, 620.0, 280.0), (900.0, -500.0, 560.0, 260.0)]


def backdrop(x, y):
    h = VALLEY
    d = math.hypot(x + 60.0, y - 60.0)
    env = sstep(200.0, 700.0, d)
    rid = 1.0 - abs(kit3.fbm(x, y, 0.0, 1 / 380.0, 5))
    h += env * (180.0 + 260.0 * rid)
    h += 320.0 * sstep(70.0, 420.0, x) * sstep(-200.0, 0.0, y)
    for cx, cy, ph, pr in PEAKS:
        dd = math.hypot(x - cx, y - cy)
        h = max(h, VALLEY + ph * max(0.0, 1 - dd / (pr * 2.2)) ** 1.25 + 40 * kit3.fbm(x, y, 5.0, 1 / 90.0, 4))
    return h


xs_b = [(-2600.0 + 5200.0 * i / 110) for i in range(111)]
ys_b = [(-1600.0 + 4400.0 * j / 100) for j in range(101)]
kit3.grid_xy(bk, xs_b, ys_b, backdrop, 'Mountain Far', uv_scale=0.1, smooth=True)
bk.finish(SET)
print('peaks %.1fs' % (time.time() - T0))

# ==============================================================================================
# Bridge, waterfall + stream, watchtower ruin, footprint dressing, rocks, snow
# ==============================================================================================
KB = kit.Kit('%s Bridge' % CODE, 48)
B0 = (BX, GY0 - 1.2, h_near(BX, GY0 - 1.2) + 0.08)
B1 = (BX, GY1 + 1.1, h_far(BX, GY1 + 1.1) + 0.08)
deck = kit3.rope_bridge(KB, B0, B1, 1.7, 2.1, 1.05, 'Planks Grey', 'Rope', 'Timber Dark', seed=5, missing=(31, 52), lantern=True)
KB.finish(SET, NIGHT, NIGHT)

KW = kit.Kit('%s Waterfall' % CODE, 49)
lip = Vector((channel(GY1 + 0.3), GY1 + 0.3, 24.0 + 1.1 * 0.3 + 0.15))
kit3.waterfall(KW.b, lip, 3.4, 105.0, (-0.05, -1.0), 4.0, 'Water Falling Gorge', 3, 2)
kit3.waterfall(KW.b, lip + Vector((2.2, 0.4, -2.5)), 1.4, 100.0, (0.1, -1.0), 3.0, 'Water Falling Gorge', 2, 5)
# stream above the lip: water ribbon in the notch, foam at the lip
pts = [Vector((channel(y), y, 24.0 + 1.1 * (y - GY1) + 0.35)) for y in [GY1 + 0.3 + k * 1.5 for k in range(16)]]
for a, c in zip(pts, pts[1:]):
    d = (c - a).normalized()
    sd = Vector((-d.y, d.x, 0)) * 1.4
    KW.b.quad(tuple(a - sd), tuple(a + sd), tuple(c + sd), tuple(c - sd), 'Water River Y')
for k in range(12):
    p = pts[0] + Vector((rng.uniform(-1.3, 1.3), rng.uniform(-0.3, 0.6), rng.uniform(-0.2, 0.1)))
    KW.b.sphere(tuple(p), rng.uniform(0.25, 0.5), 'Foam', 8, 5, (1.2, 1.2, 0.5))
kit3.mist_puffs(KW.b, lip.x, lip.y - 3.0, lip.z - 18.0, 6, (2.5, 2.0, 10.0), (1.5, 3.5), 0.8, 9)
KW.finish(SET, NIGHT, NIGHT)

KT = kit.Kit('%s Watchtower' % CODE, 50)
TW = (-8.0, 52.0)
kit3.watchtower_ruin(KT, TW[0], TW[1], h_far(*TW) - 0.15, 3.2, 10.5, 6)
kit2.wall_torch(KT, TW[0] + 1.25, TW[1] - 3.2 - 0.05, h_far(*TW) + 2.3)
KT.finish(SET, NIGHT, NIGHT)

KR = kit.Kit('%s Rocks' % CODE, 51)
for i in range(24):
    y = rng.uniform(-28.0, 12.0)
    side = rng.random()
    if side < 0.45:
        x = px(y) + 1.6 + rng.uniform(0.2, 1.2)
    elif side < 0.8:
        x = xw(y) + rng.uniform(0.3, 1.5)
    else:
        x = rng.uniform(xw(y) + 1.0, px(y) - 2.0)
        if any(math.hypot(x - fx, y - fy) < 2.6 for fx, fy, _, _ in FOOT) or abs(y - 4.0) < 3.0:
            continue
    kit3.rock_lump(KR, x, y, h_near(x, y), rng.uniform(0.3, 0.9), 'Cliff Rock', 0.7, 100 + i)
for i in range(18):
    y = rng.uniform(42.0, 80.0)
    x = rng.uniform(-14.0, 5.0)
    if abs(x - BX) < 2.0 or math.hypot(x - TW[0], y - TW[1]) < 5.0:
        continue
    kit3.rock_lump(KR, x, y, h_far(x, y), rng.uniform(0.3, 1.0), 'Cliff Rock', 0.7, 200 + i)
# snow drifts in the lee of the cliff foot and on the shelf rim
for i in range(30):
    y = rng.uniform(-28.0, 12.0)
    x = px(y) + 1.5 + rng.uniform(-0.2, 0.5) if i % 2 else xw(y) + rng.uniform(0.0, 0.8)
    KR.b.sphere((x, y, h_near(x, y) - 0.05), rng.uniform(0.4, 1.0), 'Snow Cap', 10, 6, (1.6, 1.0, 0.28))
for i in range(16):
    y = rng.uniform(42.0, 90.0)
    x = rng.uniform(-14.0, 5.0)
    KR.b.sphere((x, y, h_far(x, y) - 0.05), rng.uniform(0.5, 1.3), 'Snow Cap', 10, 6, (1.6, 1.1, 0.25))
# cairn by the bridge head + a rope rail along the drop where the shelf narrows
for k in range(6):
    s_ = 0.42 - k * 0.055
    KR.b.sphere((-1.8 + rng.uniform(-0.03, 0.03), 11.6, h_near(-1.8, 11.6) + 0.15 + k * 0.17), s_, 'Cliff Rock', 10, 6, (1.2, 1.0, 0.45))
rail = []
for y in (6.0, 8.0, 10.0, 12.0):
    x = xw(y) + 0.5
    z = h_near(x, y)
    KR.b.cyl((x, y, z - 0.3), (x, y, z + 1.1), 0.07, 'Timber Dark', 8)
    rail.append(Vector((x, y, z + 0.95)))
for a, c in zip(rail, rail[1:]):
    for q, r in zip(kit3.catenary(a, c, 0.15, 6), kit3.catenary(a, c, 0.15, 6)[1:]):
        KR.b.cyl(q, r, 0.025, 'Rope', 6)
KR.finish(SET, NIGHT, NIGHT)
print('props %.1fs' % (time.time() - T0))

# ==============================================================================================
# Wind-bent pines (instanced prototypes); wind from the west -> trees lean east (+X)
# ==============================================================================================
protos = []
for k, (h, bend, sn) in enumerate(((9.0, (1.8, 0.3), 0.35), (12.0, (2.6, -0.4), 0.3), (7.0, (1.4, 0.5), 0.4), (14.0, (2.2, 0.0), 0.25))):
    p = kit2.build_proto('%s Pine %d' % (CODE, k + 1), lambda K, h=h, bend=bend, sn=sn, k=k: kit3.pine(K, 0, 0, 0, h, 300 + k, bend,
                         'Leaf Pine', 3200, sn), SET, NIGHT, NIGHT, 300 + k)
    protos.append(p)
pine_col = geo.coll('%s Pines' % CODE, SET)
spots = []
for y in (-26.0, -20.5, -15.5, -2.5, 5.5):
    spots.append((xw(y) + 0.4, y, h_near(xw(y) + 0.4, y)))
for x, y in ((5.6, -22.0), (6.4, -9.0), (5.0, 7.6), (6.8, 10.8), (8.2, 12.8)):
    spots.append((x, y, h_near(x, y)))
for x, y in ((-12.5, 44.0), (-14.0, 48.5), (-3.5, 47.0), (-12.0, 58.5), (-2.0, 62.0), (3.6, 58.0), (-9.0, 66.0), (2.0, 75.0),
             (-13.0, 72.0), (4.0, 46.0)):
    spots.append((x, y, h_far(x, y)))
for i, (x, y, z) in enumerate(spots):
    pr = protos[i % len(protos)] if i else protos[0]
    kit2.place(pr, pine_col, '%s Pine i%03d' % (CODE, i), (x, y, z - 0.2), rng.uniform(-0.3, 0.3), rng.uniform(0.8, 1.15), first=(i < len(protos)))
# small pines down in the valley and on the lower slopes (far, hazy)
for i in range(90):
    a = rng.uniform(0.6 * PI, 1.45 * PI)
    d = rng.uniform(70.0, 420.0)
    x, y = 20.0 + d * math.cos(a), 40.0 + d * math.sin(a)
    if x > -25:
        continue
    kit2.place(protos[i % len(protos)], pine_col, '%s Pine v%03d' % (CODE, i), (x, y, backdrop(x, y) - 0.5), rng.uniform(0, 6.28),
               rng.uniform(1.4, 2.4))
print('pines %.1fs' % (time.time() - T0))

# ==============================================================================================
# Marks
# ==============================================================================================
MK = C['marks']


def gz_(x, y):
    return h_near(x, y) if y < GY0 else h_far(x, y)


def mark(name, x, y, facing, z=None):
    look.mark(MK, '%s_%s' % (CODE, name), V(x, y, gz_(x, y) + 0.02 if z is None else z), facing)


HERO = (0.5, 4.0)
RIVAL = (1.6, 6.8)
mark('MARK_HERO', *HERO, look.face_towards(HERO, RIVAL) - 70)
mark('MARK_RIVAL', *RIVAL, look.face_towards(RIVAL, HERO) + 45)
mark('MARK_SIBLING', -0.7, 3.0, look.face_towards((-0.7, 3.0), RIVAL) - 25)
mark('MARK_RULER', TW[0] + 1.2, TW[1] - 4.6, look.face_towards((TW[0] + 1.2, TW[1] - 4.6), (BX, 30.0)))
crowd_c = (0.6, 5.0)
for i, p in enumerate(((-2.4, 1.2), (-3.2, 4.4), (-1.4, -1.0), (1.4, -0.4), (-2.6, 7.6), (-1.0, 9.2), (0.0, -3.2), (-5.4, 0.6))):
    mark('MARK_CROWD_%d' % (i + 1), *p, look.face_towards(p, crowd_c))
mark('MARK_GIANT', -6.8, 12.4, 0.0)
mark('MARK_GUARD_1', BX - 1.3, GY0 - 2.2, 180.0)
mark('MARK_GUARD_2', BX + 1.1, GY0 - 2.4, 180.0)
mid = deck[len(deck) // 2]
mark('MARK_BRIDGE', mid.x, mid.y, 180.0, mid.z + 0.04)
mark('MARK_FOOTPRINT', FOOT[2][0], FOOT[2][1], 0.0, gz_(FOOT[2][0], FOOT[2][1]) + 0.02)

# ==============================================================================================
# Cameras
# ==============================================================================================
CM = C['cams']
cams = {}


def cam(name, pos, tgt, lens, note):
    cams[name] = look.camera(CM, '%s_%s' % (CODE, name), V(*pos), V(*tgt), lens, note, clip_end=12000.0)


z0 = gz_(*HERO)
cam('WIDE_ESTABLISH', (-6.6, -17.5, 3.3), (-2.0, 30.0, 5.5), 18, 'from down the path: giant footprints on the shelf, cliff, the rope bridge over the gorge, waterfall, watchtower ruin, snowy peaks')
cam('LOW_HERO', (HERO[0] + 0.9, HERO[1] - 2.8, z0 + 0.35), (HERO[0] - 0.1, HERO[1] + 0.3, z0 + 1.55), 20, 'knee height up at MARK_HERO on the path; sky, bridge and peaks behind')
cam('CROWD_MED', (-6.6, -4.6, 2.6), (0.4, 4.6, 1.2), 28, 'crowd on the shelf and path, footprints in front, cliff and bridge behind')
cam('TWO_SHOT', (1.0, -1.6, z0 + 1.25), (1.05, 5.4, z0 + 1.2), 35, 'hero (left) and rival (right) on the narrow path, the gorge and bridge between them')
cam('CLOSE_A', (HERO[0] + 1.2, HERO[1] - 1.2, z0 + 1.08), (HERO[0], HERO[1], z0 + 1.06), 50, 'hero face (head ~1.0 m), peaks behind')
zr = gz_(*RIVAL)
cam('CLOSE_B', (RIVAL[0] - 1.2, RIVAL[1] - 1.4, zr + 1.66), (RIVAL[0], RIVAL[1], zr + 1.68), 50, 'rival face (Rich kid head ~1.6 m)')
fx, fy = FOOT[1][0], FOOT[1][1]
cam('INSERT_FOOTPRINTS', (-1.4, -12.6, 4.4), (-5.4, -3.6, -0.3), 24, 'the giant footprints pressed into the rock shelf (MARK_FOOTPRINT stands in one)')
cam('BRIDGE_WIDE', (-28.0, 25.5, 3.0), (0.4, 27.0, -5.0), 18, 'side-on from the air in the gorge (west of the bridge): the rope bridge spanning the frame, both gorge walls dropping into the mist, the waterfall behind')
cam('INSERT_BRIDGE', (BX + 0.1, GY0 - 2.2, gz_(BX, GY0 - 2.2) + 1.6), (BX, GY1 + 2.0, 0.6), 24, 'along the rope bridge over the misty gorge to the far side')
cam('INSERT_WATERFALL', (BX - 0.6, 24.0, mid.z + 1.6), (lip.x, GY1, lip.z - 14.0), 28, 'from the bridge: the waterfall pouring into the gorge')
cam('TOWER', (2.2, 43.6, gz_(2.2, 43.6) + 2.0), (TW[0], TW[1], gz_(*TW) + 4.5), 26, 'the ruined watchtower on its crag (MARK_RULER at its door)')
cam('WIDE_REVERSE', (2.4, 47.0, gz_(2.4, 47.0) + 3.4), (-0.5, -6.0, 1.0), 20, 'from the far side back over the bridge and gorge to the path and the cliff')

# ==============================================================================================
# Lights
# ==============================================================================================
worlds = {}
sun_day = look.sun_obj(C['DAY'], 'DAY', -35.0, '%s Sun DAY' % CODE, 4.4, 48.0)
worlds['DAY'] = look.world_sky(sc, 'DAY', '%s Sky DAY' % CODE, look.sun_direction(sun_day))
sun_g = look.sun_obj(C['GOLDEN'], 'GOLDEN', -75.0, '%s Sun GOLDEN' % CODE, 4.6, 12.0)
worlds['GOLDEN'] = look.world_sky(sc, 'GOLDEN', '%s Sky GOLDEN' % CODE, look.sun_direction(sun_g))
moon = look.sun_obj(C['NIGHT'], 'NIGHT', -50.0, '%s Moon' % CODE, 0.9)
worlds['NIGHT'] = look.world_sky(sc, 'NIGHT', '%s Sky NIGHT' % CODE, look.sun_direction(moon))
look.area(C['NIGHT'], '%s moon fill' % CODE, V(-20, -30, 30), (math.radians(50), 0, math.radians(-30)), 30, 120, '#7f9cff')
for o in C['NIGHT'].objects:
    if o.type == 'LIGHT' and o.data.type == 'AREA':
        o.visible_camera = False
        o.visible_glossy = False

kit3.hero_key(C['NIGHT'], CODE, Vector((HERO[0], HERO[1], 0.0)), cams['LOW_HERO'].location / M, 30)   # warm key so faces read at night
scenes = setbase.finish(sc, master, C, TITLE, CODE, cams['WIDE_ESTABLISH'], worlds,
                        os.path.join(setbase.OUT, 'mountain_pass', 'mountain_pass.blend'))
print('saved %.1fs' % (time.time() - T0))

"""Backlot set 10: SNOWY VILLAGE.  python3 -I build_snowy_village.py  ->  snowy_village/snowy_village.blend
A snow-covered village street (9 m wide, x = -4.5 .. 4.5) running north (+Y) from y = -28 to a little square
(y 16 .. 34) at the foot of snowy mountains.  Timber-framed houses on both sides (generator) with heavy snow on
the roofs, snow rolls on the ridges and icicles on every eave; snow banks along the house fronts; boot-print
trails and a sled track pressed into the street snow; lamp posts and wall lanterns (lit at night), lit
windows.  In the square: the frozen well, a frozen pond with a snowman, a sled and a bench, and the little
stone chapel with its bell tower (north).  Snowy pines everywhere, mountains behind."""
import sys, os, math, time, random
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, '..', 'materials')]
import bpy
from mathutils import Vector, Matrix
import mats, mats3, geo, look, kit, kit2, kit3, setbase

T0 = time.time()
M = geo.M
PI = math.pi
CODE, TITLE = 'SV', 'Snowy Village'
sc, master, C = setbase.start(CODE, TITLE)
SET, NIGHT = C['set'], C['NIGHT']
mats.set_global(wet=0.1, moss=0.25)
rng = random.Random(10)

SX = 4.5                         # house fronts at x = +-4.5
YS0, YS1 = -28.0, 16.0           # street
WELL = (-4.6, 22.5)
POND = (9.0, 25.0, 5.2)
CHAPEL = (-1.0, 36.0)
HERO = Vector((0.4, 6.0, 0.0))
RIVAL = Vector((1.9, 8.4, 0.0))


def V(x, y, z=0.0):
    return Vector((x * M, y * M, z * M))


def sstep(e0, e1, x):
    t = max(0.0, min(1.0, (x - e0) / (e1 - e0)))
    return t * t * (3 - 2 * t)


# ==============================================================================================
# Footprint trails + sled track (carved into the street snow)
# ==============================================================================================
TRAIL_A = [(-1.6, -27.0), (-1.0, -18.0), (-1.9, -9.0), (-0.6, 0.0), (-1.4, 9.0), (-2.6, 16.0), (-3.6, 20.6)]
TRAIL_B = [(1.2, -27.0), (2.0, -17.0), (1.0, -7.0), (2.2, 2.0), (1.4, 10.0), (2.4, 16.5), (5.0, 21.5)]
TRAIL_C = [(-0.2, -6.0), (0.9, -3.0), (0.1, 1.0), (0.6, 5.2)]         # a third, smaller pair of feet up to the hero mark
prints = kit3.trail_prints(TRAIL_A, 0.6, 0.12, True) + kit3.trail_prints(TRAIL_B, 0.5, 0.1, False)
small = [(x, y, h, l) for x, y, h, l in kit3.trail_prints(TRAIL_C, 0.42, 0.08, True)]
PF = kit3.PrintField([(x, y, h, 0.25, 0.105, 0.07) for x, y, h, l in prints] + [(x, y, h, 0.19, 0.08, 0.06) for x, y, h, l in small],
                     kit3.boot_print_depth)


def sled_track(x, y):
    xc = 0.3 + 1.2 * math.sin(y / 9.0)
    if not (-27.0 < y < 14.0):
        return 0.0
    z = 0.0
    for off in (-0.22, 0.22):
        d = abs(x - (xc + off))
        z -= 0.035 * math.exp(-(d / 0.045) ** 2)
    return z


def ground(x, y):
    """Snow surface height (metres): drifts, banks along the house fronts and around the square, prints."""
    z = 0.06 * kit3.fbm(x, y, 0.0, 0.25, 3)
    ax = abs(x)
    if YS0 - 2 < y < YS1 + 1:
        z += 0.42 * sstep(SX - 1.1, SX - 0.1, ax) - 0.05 * (1 - sstep(1.5, 3.0, ax))
    else:
        z += 0.15 * sstep(6.0, 20.0, math.hypot(x - 2.0, y - 26.0))
    d = math.hypot(x - POND[0], y - POND[1]) - POND[2]
    z += 0.35 * math.exp(-((d - 0.6) / 0.6) ** 2) - 0.4 * sstep(0.3, -0.3, d)
    return z + PF(x, y) + sled_track(x, y)


gb = geo.Builder('%s Snow Ground' % CODE, 61)
xs = kit3.dense_axis(-30.0, 30.0, 0.5, ((-3.4, 3.2),), 0.085)
ys = kit3.dense_axis(-32.0, 46.0, 0.5, ((-23.0, 17.5),), 0.085)
kit3.grid_xy(gb, xs, ys, ground, 'Snow Cap', smooth=True)     # prints + drifts are in the mesh: bump-only snow keeps memory down
gb.finish(SET)
far = geo.Builder('%s Snow Fields' % CODE, 62)


def field(s, t):
    r = 30.0 + 600.0 * t ** 1.6
    a = 2 * PI * s
    x, y = r * math.cos(a) + 0.0, r * math.sin(a) + 7.0
    h = 0.0 + max(0.0, r - 40.0) * 0.02 * (1 + 0.5 * math.sin(a * 3)) + 3.0 * kit3.fbm(x, y, 0.0, 0.02, 3) * sstep(35, 80, r)
    return (x * 1.0, y, h - 0.1)


far.grid(72, 24, field, 'Snow Cap', (3000, 600), smooth=True)
far.finish(SET)
print('ground %.1fs (%d prints)' % (time.time() - T0, len(prints) + len(small)))

# ==============================================================================================
# Houses (generator) with snow caps + icicles
# ==============================================================================================
PLASTERS = ['Plaster Cream', 'Plaster Ochre', 'Plaster Rose', 'Plaster White', 'Plaster Sage', 'Plaster Blue']
ROOFS = ['Roof Shingle', 'Roof Slate', 'Roof Clay Old', 'Roof Shingle']
PAINTS = ['Paint Green', 'Paint Red', 'Paint Blue', 'Paint Yellow']


def house_params(W, i, **over):
    r = random.Random(2000 + i)
    floors = r.choice([[3.1, 2.7], [3.2, 2.8, 2.5], [3.0, 2.7], [3.2, 2.7, 2.5]])
    nwin = 2 if W < 4.6 else 3
    xs_ = [(-W / 2 + (k + 0.5) * W / nwin) for k in range(nwin)]
    p = dict(W=W, D=r.uniform(7.0, 8.5), floors=floors, jetty=r.choice([0.3, 0.4]),
             ground=r.choice(['stone', 'stone', 'timber', 'shop']), stone=r.choice(['Rubble', 'Ashlar']),
             plaster=PLASTERS[i % len(PLASTERS)], timber=r.choice(['Timber Dark', 'Timber Dark', 'Timber Oak']),
             style=r.choice(['panels', 'braced', 'studs']), roof=r.choice(['gable', 'gable', 'eaves']),
             roof_mat=ROOFS[i % len(ROOFS)], pitch=r.uniform(50, 56), win=[[]] + [xs_ for _ in floors[1:]], door_x=-W / 2 + 0.9,
             door_paint=PAINTS[(i + 1) % 4], shutters=PAINTS[i % 4], gwin=[xs_[-1]] if W > 4.2 else [], shop_x=W * 0.15,
             shop_w=min(2.0, W - 2.3), goods=r.choice(['bread', 'pots', 'cloth']), win_w=0.78, sides=None, lit=0.75,
             flowers=False, overhang=0.5)
    if p['ground'] == 'shop':
        p['gwin'] = []
    p['dormer'] = p['roof'] == 'eaves'
    p['chimney_x'] = r.uniform(-W * 0.25, W * 0.25)
    p.update(over)
    return p


# rows: origin (front line), rotation, slots (width or ('gap', w))
rows = [
    ('W', (-SX, YS0), PI / 2, [5.2, 4.6, 5.6, ('gap', 1.4), 4.8, 5.0, 5.4, ('gap', 1.0), 4.4, 4.6]),
    ('E', (SX, YS1), -PI / 2, [4.8, 5.4, ('gap', 1.2), 4.6, 5.2, 5.0, ('gap', 1.4), 5.6, 4.4, 4.8]),
    ('SQW', (-12.5, 17.5), PI / 2, [5.0, 5.4]),            # west side of the square, facing east
    ('SQN', (6.5, 41.0), 0.0, [5.4, 4.8]),                 # behind the pond, facing south
]
extras = {
    ('W', 1): dict(sign='loaf', ground='shop', goods='bread'),
    ('W', 4): dict(sign='mug', lantern_x=0.6, ground='stone', roof='eaves', dormer=True, floors=[3.3, 2.8, 2.6]),
    ('E', 0): dict(sign='key', lantern_x=-0.8),
    ('E', 4): dict(sign='potion'),
    ('E', 7): dict(sign='horseshoe', ground='shop', goods='pots'),
    ('W', 7): dict(lantern_x=-0.5),
    ('SQW', 0): dict(lantern_x=0.7, sides='left'),
}
idx = 0
FRONTS = []
for code, (ox, oy), rz, slots in rows:
    pos = 0.0
    d = Vector((math.cos(rz), math.sin(rz), 0))
    k = 0
    for sl in slots:
        if isinstance(sl, tuple):
            pos += sl[1]
            continue
        W = sl
        loc = Vector((ox, oy, 0)) + d * (pos + W / 2)
        P = house_params(W, idx, **extras.get((code, k), {}))
        K = kit.Kit('%s House %s%d' % (CODE, code, k + 1), 300 + idx)
        kit.townhouse(K, P)
        kit3.snow_caps(K, 0.3, True, seed=idx)
        kit3.snow_on_top(K, ('Limestone', 'Brick', 'Timber Dark', 'Timber Oak', 'Rubble', 'Ashlar', 'Planks Grey', 'Iron Black'), 0.06, 0.9,
                         min_area=0.05)
        K.finish(SET, NIGHT, NIGHT, loc=tuple(loc), rz=rz)
        FRONTS.append((loc, rz, W))
        pos += W
        idx += 1
        k += 1
# a few simpler background houses behind the rows (roofs + snow seen over the front rows)
for i, (x, y, rz) in enumerate(((-16.5, -18.0, PI / 2), (-17.0, -4.0, PI / 2), (-16.0, 8.0, PI / 2), (16.5, -14.0, -PI / 2),
                                (17.0, 0.0, -PI / 2), (19.0, 34.0, PI), (-16.0, 34.0, PI / 2 + 0.3))):
    r = random.Random(700 + i)
    P = house_params(r.uniform(5.0, 7.0), 60 + i, ground='timber', sign=None, lantern_x=None, lit=0.5)
    K = kit.Kit('%s Back House %d' % (CODE, i + 1), 700 + i)
    kit.townhouse(K, P)
    kit3.snow_caps(K, 0.3, True, seed=700 + i)
    K.finish(SET, NIGHT, NIGHT, loc=(x, y, 0), rz=rz)
print('houses %.1fs' % (time.time() - T0))

# ==============================================================================================
# Square: chapel + bell tower, frozen well, frozen pond, snowman, sled, bench, lamp posts
# ==============================================================================================
KC = kit.Kit('%s Chapel' % CODE, 80)
kit3.chapel(KC, 7.6, 13.0, 6.2, -5.4, 4.0, 15.5)
kit3.snow_caps(KC, 0.32, True, seed=80)
kit3.snow_on_top(KC, ('Limestone', 'Ashlar'), 0.08, 0.9)
KC.finish(SET, NIGHT, NIGHT, loc=(CHAPEL[0], CHAPEL[1], 0.0))

KP = kit.Kit('%s Square' % CODE, 81)
b = KP.b
kit.well(KP, *WELL)
b.cyl((WELL[0], WELL[1], 0.78), (WELL[0], WELL[1], 0.86), 0.72, 'Ice', 24)
for k in range(8):
    a = 2 * PI * k / 8 + 0.3
    b.lathe([(0.03, 0.0), (0.02, -0.12), (0.005, -0.3 - 0.1 * (k % 3))], 'Icicle', 6, (WELL[0] + 0.97 * math.cos(a), WELL[1] + 0.97 * math.sin(a), 0.92),
            cap_top=True)
b.cyl((WELL[0] + 0.1, WELL[1], 1.5), (WELL[0] + 0.1, WELL[1], 2.08), 0.008, 'Rope', 4)
b.lathe([(0.14, 0.0), (0.17, 0.3), (0.0, 0.3)], 'Planks', 12, (WELL[0] + 0.1, WELL[1], 1.2), cap_top=False)
kit3.snow_caps(KP, 0.22, True, seed=81)
kit3.snow_on_top(KP, ('Rubble', 'Timber Oak', 'Timber Dark'), 0.1, 0.85)
# frozen pond: ice disc, reeds poking through the snow at the edge
px_, py_, pr = POND
Vv = [(px_, py_, -0.2)]
F = []
n = 48
for i in range(n):
    a = 2 * PI * i / n
    rr = pr * (1 + 0.06 * math.sin(3 * a) + 0.04 * math.sin(5 * a + 1))
    Vv.append((px_ + rr * math.cos(a), py_ + rr * math.sin(a), -0.2))
for i in range(n):
    F.append((0, 1 + i, 1 + (i + 1) % n))
b.mesh(Vv, F, 'Ice', [[(Vv[k][0], Vv[k][1]) for k in f] for f in F], False)
for k in range(9):
    a = rng.uniform(0, 2 * PI)
    kit.reeds(KP, px_ + (pr + 0.2) * math.cos(a), py_ + (pr + 0.2) * math.sin(a), 0.1, 10, 0.3, 0.8)
kit3.snowman(KP, px_ - 5.2, py_ - 3.6, ground(px_ - 5.2, py_ - 3.6) - 0.05, -0.6, 1.0)
kit3.sled(KP, px_ - 3.0, py_ - 6.2, ground(px_ - 3.0, py_ - 6.2) - 0.02, 0.9)
kit3.bench(KP, px_ + 1.0, py_ - pr - 2.2, ground(px_ + 1.0, py_ - pr - 2.2) - 0.05, 0.1)
kit3.snow_on_top(KP, ('Planks',), 0.1, 0.85)
for i, (x, y) in enumerate(((-3.6, -21.0), (3.6, -11.0), (-3.6, -1.0), (3.6, 9.0), (-2.0, 18.0), (4.0, 31.5), (-7.5, 29.0))):
    kit.lamp_post(KP, x, y, 3.2)
KP.finish(SET, NIGHT, NIGHT)
# snow on the lamp post tops (a separate kit so the slabs only hit the lamps)
print('square %.1fs' % (time.time() - T0))

# ==============================================================================================
# Snowy pines (instanced), mountains behind
# ==============================================================================================
protos = []
for k, (h, sn) in enumerate(((8.0, 1.0), (11.0, 1.0), (6.0, 1.0), (14.0, 0.9))):
    p = kit2.build_proto('%s Pine %d' % (CODE, k + 1), lambda K, h=h, sn=sn, k=k: kit3.pine(K, 0, 0, 0, h, 500 + k, (0.2, 0.1),
                         'Leaf Pine', 3000, sn), SET, NIGHT, NIGHT, 500 + k)
    protos.append(p)
pine_col = geo.coll('%s Pines' % CODE, SET)
spots = [(-9.5, 25.0), (-10.5, 31.0), (16.5, 22.0), (15.0, 28.5), (6.0, 40.5), (-9.0, 42.0), (3.5, 45.5), (17.5, 16.5), (-14.0, 21.5),
         (13.5, 34.5), (-8.0, -30.5), (8.5, -31.0), (24.0, 26.0), (-22.0, 30.0), (22.0, 44.0), (-20.0, 46.0), (0.5, 50.0)]
for i, (x, y) in enumerate(spots):
    kit2.place(protos[i % 4], pine_col, '%s Pine i%03d' % (CODE, i), (x, y, ground(x, y) - 0.1), rng.uniform(0, 6.28), rng.uniform(0.8, 1.2),
               first=(i < 4))
for i in range(160):
    a = rng.uniform(0, 2 * PI)
    d = rng.uniform(40.0, 260.0)
    x, y = d * math.cos(a), 7.0 + d * math.sin(a)
    if y < -40 and abs(x) < 60:
        continue
    kit2.place(protos[i % 4], pine_col, '%s Pine f%03d' % (CODE, i), (x, y, field(a / (2 * PI) % 1.0, ((d - 30) / 600) ** (1 / 1.6))[2] - 0.2),
               rng.uniform(0, 6.28), rng.uniform(1.0, 2.0))
bk = geo.Builder('%s Mountains' % CODE, 63)
PEAKS = [(-260.0, 700.0, 520.0, 220.0), (180.0, 900.0, 700.0, 280.0), (560.0, 640.0, 480.0, 220.0), (-700.0, 520.0, 420.0, 240.0),
         (900.0, 900.0, 620.0, 300.0), (-60.0, 1300.0, 820.0, 340.0), (-1100.0, 1000.0, 600.0, 320.0)]


def mtn(x, y):
    h = 0.0
    for cx, cy, ph, prr in PEAKS:
        dd = math.hypot(x - cx, y - cy)
        h = max(h, ph * max(0.0, 1 - dd / (prr * 2.2)) ** 1.25 + 30 * kit3.fbm(x, y, 5.0, 1 / 80.0, 4))
    rid = 1.0 - abs(kit3.fbm(x, y, 0.0, 1 / 300.0, 5))
    h = max(h, (120.0 + 200.0 * rid) * sstep(350.0, 700.0, y))
    return h - 5.0


kit3.grid_xy(bk, [(-2400.0 + 4800.0 * i / 100) for i in range(101)], [(300.0 + 2200.0 * j / 60) for j in range(61)], mtn,
             'Mountain Far Village', 0.1, True)
bk.finish(SET)
print('pines/mountains %.1fs' % (time.time() - T0))

# ==============================================================================================
# Marks
# ==============================================================================================
MK = C['marks']


def mark(name, x, y, facing, z=None):
    look.mark(MK, '%s_%s' % (CODE, name), V(x, y, (ground(x, y) - 0.03) if z is None else z), facing)


mark('MARK_HERO', HERO.x, HERO.y, look.face_towards(HERO, RIVAL) - 65)
mark('MARK_RIVAL', RIVAL.x, RIVAL.y, look.face_towards(RIVAL, HERO) + 50)
mark('MARK_SIBLING', -0.9, 5.2, look.face_towards((-0.9, 5.2), RIVAL) - 25)
mark('MARK_RULER', CHAPEL[0], CHAPEL[1] - 0.55, 0.0, 0.54)
crowd_c = (1.0, 7.0)
for i, p in enumerate(((-2.6, 9.2), (-2.9, 5.6), (-2.2, 2.4), (3.0, 5.2), (3.2, 2.0), (2.8, 11.6), (-1.2, 12.4), (0.6, 2.2))):
    mark('MARK_CROWD_%d' % (i + 1), p[0], p[1], look.face_towards(p, crowd_c))
mark('MARK_GIANT', 2.0, 30.0, 180.0)
mark('MARK_GUARD_1', -2.6, CHAPEL[1] - 3.2, 0.0)
mark('MARK_GUARD_2', 2.6, CHAPEL[1] - 3.2, 0.0)
mark('MARK_POND', POND[0] - 1.5, POND[1] - 1.0, look.face_towards((POND[0] - 1.5, POND[1] - 1.0), (0, 10)), -0.2)

# ==============================================================================================
# Cameras
# ==============================================================================================
CM = C['cams']
cams = {}


def cam(name, pos, tgt, lens, note):
    cams[name] = look.camera(CM, '%s_%s' % (CODE, name), V(*pos), V(*tgt), lens, note, clip_end=12000.0)


cam('WIDE_ESTABLISH', (0.6, -22.0, 4.6), (0.0, 24.0, 9.0), 18, 'from the south end up the snowy street: snow-heavy roofs, icicles, footprints, lamp posts, the chapel bell tower and the mountains')
cam('LOW_HERO', (HERO.x + 0.9, HERO.y - 2.8, 0.38), (HERO.x - 0.1, HERO.y + 0.3, 1.55), 20, 'knee height up at MARK_HERO in the street; icicled eaves, chapel tower behind')
cam('CROWD_MED', (3.5, -3.4, 2.2), (-0.2, 7.8, 1.3), 28, 'villagers in the street round hero + rival, houses and the square behind')
cam('TWO_SHOT', (1.1, 1.0, 1.25), (1.15, 7.2, 1.2), 35, 'hero (left) and rival (right) in the snowy street, chapel between them')
cam('CLOSE_A', (HERO.x + 1.25, HERO.y - 1.15, 1.1), (HERO.x, HERO.y, 1.08), 50, 'hero face (head ~1.0 m), snow and warm windows behind')
cam('CLOSE_B', (RIVAL.x - 1.2, RIVAL.y - 1.4, 1.68), (RIVAL.x, RIVAL.y, 1.7), 50, 'rival face (Rich kid head ~1.6 m)')
cam('INSERT_POND', (POND[0] - 9.0, POND[1] - 8.5, 2.2), (POND[0] - 0.5, POND[1] + 0.5, 0.0), 28, 'the frozen pond: snowman, sled, bench, reeds; pines and houses behind')
cam('INSERT_WELL', (WELL[0] + 3.4, WELL[1] - 3.6, 1.6), (WELL[0], WELL[1], 1.2), 30, 'the frozen well (ice inside, icicles on the roof and rim); chapel behind')
cam('INSERT_ICICLES', (-2.0, -12.5, 1.5), (-SX - 0.3, -8.5, 6.2), 30, 'looking up at snow-heavy eaves with icicles, a lantern and a shop sign')
cam('INSERT_FOOTPRINTS', (-0.2, -16.5, 1.1), (-0.6, -9.0, 0.0), 30, 'low over the boot prints and the sled track in the street snow')
cam('WIDE_REVERSE', (-0.6, CHAPEL[1] - 2.2, 3.4), (0.4, -24.0, 4.0), 20, 'from the chapel steps back over the square and down the street')

# ==============================================================================================
# Lights
# ==============================================================================================
worlds = {}
sun_day = look.sun_obj(C['DAY'], 'DAY', 34.0, '%s Sun DAY' % CODE, 3.4, 34.0)
worlds['DAY'] = look.world_sky(sc, 'DAY', '%s Sky DAY' % CODE, look.sun_direction(sun_day))
sun_g = look.sun_obj(C['GOLDEN'], 'GOLDEN', -15.0, '%s Sun GOLDEN' % CODE, 4.0, 16.0)   # low sun straight down the street: peach snow
look.area(C['GOLDEN'], '%s lilac sky fill' % CODE, V(0, 4, 30), (0, 0, 0), 80, 2600, '#a898e8', 'RECTANGLE', 50)   # cool lilac shadows on the snow
worlds['GOLDEN'] = look.world_sky(sc, 'GOLDEN', '%s Sky GOLDEN' % CODE, look.sun_direction(sun_g))
moon = look.sun_obj(C['NIGHT'], 'NIGHT', -35.0, '%s Moon' % CODE, 1.0)
worlds['NIGHT'] = look.world_sky(sc, 'NIGHT', '%s Sky NIGHT' % CODE, look.sun_direction(moon))
look.area(C['NIGHT'], '%s moon fill' % CODE, V(-10, -40, 28), (math.radians(55), 0, math.radians(-15)), 30, 450, '#6f8cff')
look.area(C['NIGHT'], '%s night sky fill' % CODE, V(0, 6, 30), (0, 0, 0), 80, 1600, '#5a78e0', 'RECTANGLE', 50)   # cool light in the shadows: snow stays blue, not brown
for o in C['GOLDEN'].objects:
    if o.type == 'LIGHT' and o.data.type == 'AREA':
        o.visible_camera = False
        o.visible_glossy = False
for o in C['NIGHT'].objects:
    if o.type == 'LIGHT' and o.data.type == 'POINT':
        o.data.energy *= 0.15          # lantern pools on white snow: much weaker than on cobbles, or the snow turns orange
    if o.type == 'LIGHT' and o.data.type == 'AREA':
        o.visible_camera = False
        o.visible_glossy = False

kit3.hero_key(C['NIGHT'], CODE, HERO, cams['LOW_HERO'].location / M, 60, spot=True)   # warm key so faces read at night
scenes = setbase.finish(sc, master, C, TITLE, CODE, cams['WIDE_ESTABLISH'], worlds,
                        os.path.join(setbase.OUT, 'snowy_village', 'snowy_village.blend'),
                        exposure={'DAY': -0.75, 'GOLDEN': -0.2, 'NIGHT': 0.2})
print('saved %.1fs' % (time.time() - T0))

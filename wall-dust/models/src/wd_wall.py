# Wall Dust: WD_KingsWall. A long wall of hauled stone blocks (66 x 4.4 x about 17.5 BU) that can crumble.
# Front (the yard side, where the kid punches it) is -Y. The middle 18-36 BU is made of separate block objects that fall into two
# rubble heaps either side of a clear road; the two wings stay standing with stepped broken ends.
# Also WD_HaulStones: three loose blocks for people to carry.
from wd_lib import *
from wd_boar import crack_layer

LEN = 66.0; DEP = 4.4; CH = 2.1; NC = 8
IMPACT = (0.0, -DEP / 2, 3.2)
ROAD = 6.5                      # half width of the clear road


def breach_hw(k):
    return 9.0 + 1.25 * k


def mound_h(x, y):
    """height of the rubble heaps: one each side of the road, highest on the wall line."""
    ax = abs(x)
    if ax < ROAD - 0.5:
        return 0.0
    rise = min(1.0, (ax - (ROAD - 0.5)) / 3.0)
    return 5.6 * rise * math.exp(-((ax - 13.5) / 7.0) ** 2) * math.exp(-(y / 6.0) ** 2)


def cloud(mb, rng, centre, size, n, r0, r1, col=(1, 1, 1), floor=0.0, seed=0, squash=0.85):
    """a heap of chunky puffs inside an ellipsoid (bigger ones low and in the middle)."""
    cx, cy, cz = centre; sx, sy, sz = size
    for k in range(n):
        for _ in range(30):
            p = np.array((rng.uniform(-1, 1), rng.uniform(-1, 1), rng.uniform(-1, 1)))
            if p @ p <= 1:
                break
        t = 1 - np.linalg.norm(p)
        r = r0 + (r1 - r0) * (0.35 + 0.65 * t) * rng.uniform(0.7, 1.0)
        c = (cx + p[0] * sx, cy + p[1] * sy, max(cz + p[2] * sz, floor + r * 0.55))
        g = rng.uniform(0.86, 1.0)
        v, f = blob(c, (r, r, r * squash), sub=2, amp=0.14, freq=1.2, seed=seed * 97 + k)
        mb.add(v, f, 0, col=(col[0] * g, col[1] * g, col[2] * g), shade=(c[2] - r, c[2] + r, 0.8))


def build(root):
    C = coll('WD_KingsWall', root)
    stone = stone_mat('WallStone', '#D2C8B5', rough=0.93, bump=0.4, scale=0.45, mottle=0.13, ao=True)
    crack_layer(stone, 'crack', IMPACT, 17.0, line_hex='#1C1611', estr=0.0, scale=0.15, width=0.013, shard=0.1)
    rub = stone_mat('WallRubble', '#BDB29F', rough=0.95, bump=0.4, scale=0.6, mottle=0.18, ao=True)
    roadm = stone_mat('WallRoadDust', '#CDBFA6', rough=1.0, bump=0.25, scale=0.8, mottle=0.12, ao=False)
    rng = random.Random(11)
    TINTS = [(1.0, 1.0, 1.0), (0.93, 0.92, 0.9), (1.05, 1.02, 0.97), (0.86, 0.87, 0.9), (1.0, 0.95, 0.86), (0.9, 0.93, 0.9), (0.97, 0.9, 0.84)]

    # ---- lay the courses (running bond). Each block: (x centre, width, course, depth, y shift, seed)
    blocks = []
    for k in range(NC + 1):
        x = -LEN / 2 - (rng.uniform(1.2, 3.2) if k % 2 else 0.0)
        while x < LEN / 2 - 0.3:
            w = rng.uniform(3.5, 5.3)
            x1 = min(x + w, LEN / 2)
            if LEN / 2 - x1 < 1.8:
                x1 = LEN / 2
            x0 = max(x, -LEN / 2)
            if x1 - x0 > 0.8:
                if k < NC or rng.random() < 0.5:           # the top course is unfinished: every other block is missing
                    blocks.append(((x0 + x1) / 2, x1 - x0, k, DEP + rng.uniform(-0.35, 0.3), rng.uniform(-0.12, 0.12), len(blocks)))
            x = x1

    def block_mesh(mb, w, d, h, c, seed, tint):
        v, f = crag((w + 0.07, d, h + 0.06), c, sub=3, amp=0.028, freq=1.3, seed=seed, cuts=4, depth=(0.9, 0.985), rnd=0.045)
        g = rng.uniform(0.86, 1.06)
        mb.add(v, f, 0, col=rockcol((tint[0] * g, tint[1] * g, tint[2] * g), seed, scale=0.35, amp=0.1), flat=False, fjit=0.05)

    wing = MB(); loose = []
    for (xc, w, k, d, ys, sd) in blocks:
        h = CH if k < NC else rng.uniform(1.3, 1.9)
        zc = k * CH + h / 2
        tint = rng.choice(TINTS)
        if abs(xc) < breach_hw(k) + rng.uniform(-0.9, 0.9):
            loose.append((xc, w, k, d, ys, sd, h, zc, tint))
        else:
            block_mesh(wing, w, d, h, (xc, ys, zc), sd, tint)
    # a rough footing course so the wall sits in the ground
    for s in (-1, 1):
        v, f = crag((LEN / 2 - 8.6, DEP + 1.0, 0.7), (s * (LEN / 4 + 4.3), 0, 0.25), sub=3, amp=0.03, seed=90 + s, cuts=3, depth=(0.92, 0.99), rnd=0.03)
        wing.add(v, f, 0, col=rockcol((0.8, 0.79, 0.77), 5, scale=0.3, amp=0.1))
    rootobj = wing.obj('WD_KingsWall', [stone], C, sharp=40)
    prop(rootobj, 'crack', 0.0, 'cracks spreading from the punch: 0 = none, 1 = across the middle of the wall')
    prop(rootobj, 'crumble', 0.0, 'state of the wall, set with wd.set_crumble(): 0 intact, 0.3 cracked, 0.62 collapsing, 1 rubble')

    # ---- the loose blocks (separate objects, origin at their own centre). Where each one lands is stored on it.
    loose.sort(key=lambda b: (-b[2], abs(b[0])))
    info_blocks = []
    hl = {1: [], -1: []}
    for i, (xc, w, k, d, ys, sd, h, zc, tint) in enumerate(loose):
        mb = MB(); block_mesh(mb, w, d, h, (0, 0, 0), sd, tint)
        o = mb.obj(f'WD_KingsWall_Block_{i:03d}', [stone], C, parent=rootobj, sharp=40)
        o.location = (xc, ys, zc)
        a = o.data.attributes['rest']                                    # rest positions in WALL space, so the cracks run across blocks
        co = np.zeros(len(o.data.vertices) * 3); o.data.vertices.foreach_get('co', co)
        a.data.foreach_set('vector', (co.reshape(-1, 3) + np.array((xc, ys, zc))).ravel())
        follow(o, rootobj, 'crack')
        side = 1 if xc > 0 else (-1 if xc < 0 else rng.choice((-1, 1)))
        # landing spot on that side's heap: lower / central blocks stay near the wall line, higher ones fly further out (mostly to +Y)
        for _ in range(200):
            ax = rng.uniform(ROAD + 1.4, 21.0)
            yy = rng.gauss(1.2 + 0.25 * k, 3.6 + 0.35 * k)
            if abs(yy) < 12.5 and mound_h(ax, yy) > 0.6 - 0.07 * _ and all((ax - px) ** 2 + (yy - py) ** 2 > 2.2 ** 2 for px, py in hl[side][-18:]):
                break
        hl[side].append((ax, yy))
        tilt = [rng.uniform(-0.6, 0.6), rng.uniform(-0.5, 0.5), rng.uniform(-1.4, 1.4)]
        if rng.random() < 0.3:
            tilt[rng.choice((0, 1))] += rng.choice((-1, 1)) * math.pi / 2
        reach = max(w, d, h) / 2
        z1 = max(mound_h(ax, yy) * rng.uniform(0.72, 0.98), 0.0) + min(w, d, h) * 0.34 + (0.25 if abs(tilt[0]) + abs(tilt[1]) > 0.7 else 0.0)
        o['p0'] = [round(xc, 3), round(ys, 3), round(zc, 3)]
        o['p1'] = [round(side * ax, 3), round(yy, 3), round(z1, 3)]
        o['r1'] = [round(t, 3) for t in tilt]
        o['delay'] = round(min(1.0, max(0.0, (math.hypot(xc - IMPACT[0], zc - IMPACT[2]) / 22.0) + rng.uniform(-0.12, 0.12))), 3)
        o['seed'] = i
        info_blocks.append(o.name)

    # ---- rubble under and round the landed blocks: gravel mounds, broken chunks, a dusty road through the middle (hidden until it falls)
    rb = MB()
    for s in (-1, 1):
        for k in range(150):
            ax = rng.uniform(ROAD - 0.4, 24.0); yy = rng.gauss(0.6, 5.2)
            if abs(yy) > 14:
                continue
            mh = mound_h(ax, yy)
            big = rng.random() < 0.25
            sz = rng.uniform(1.0, 2.3) if big else rng.uniform(0.35, 1.0)
            if mh < 0.25 and rng.random() < 0.55:
                continue
            c = (s * ax, yy, mh * rng.uniform(0.75, 1.0) + sz * 0.22)
            v, f = crag((sz * rng.uniform(0.8, 1.5), sz * rng.uniform(0.8, 1.3), sz * rng.uniform(0.55, 0.95)), c, sub=2 if not big else 3, amp=0.05, seed=300 + k + (1000 if s > 0 else 0),
                        cuts=5, depth=(0.72, 0.95), rnd=0.08, rot=EU(rng.uniform(-35, 35), rng.uniform(-35, 35), rng.uniform(0, 180)), floor=0.0)
            g = rng.uniform(0.78, 1.05); tint = rng.choice(TINTS)
            rb.add(v, f, 0, col=rockcol((tint[0] * g, tint[1] * g, tint[2] * g), k, scale=0.5, amp=0.1), fjit=0.06)
        # the gravel body of each heap: a grid sheet shaped by mound_h (rough)
        nx, ny = 26, 30
        V = []; F = []
        for i in range(nx + 1):
            for j in range(ny + 1):
                ax = ROAD - 1.0 + (26.0 - ROAD) * i / nx; yy = -14 + 28 * j / ny
                edge = min(i, nx - i, j, ny - j) == 0
                z = 0.0 if edge else mound_h(ax, yy) * 0.9 + 0.22 * noise.noise(Vector((ax * 0.9, yy * 0.9, s * 3.0))) + 0.05
                V.append((s * ax, yy, max(z, -0.02) if not edge else -0.05))
        for i in range(nx):
            for j in range(ny):
                a = i * (ny + 1) + j
                q = [a, a + ny + 1, a + ny + 2, a + 1]
                F.append(q if s > 0 else q[::-1])
        rb.add(np.array(V), F, 1, col=rockcol((0.92, 0.9, 0.86), 7 + s, scale=0.6, amp=0.14))
    # road: a pale dusty strip, a touch above the ground, with pebbles along its edges
    nx, ny = 8, 20
    V = []; F = []
    for i in range(nx + 1):
        for j in range(ny + 1):
            x = -ROAD - 0.6 + (2 * ROAD + 1.2) * i / nx; y = -15 + 32 * j / ny
            x += 0.5 * noise.noise(Vector((x * 0.3, y * 0.3, 2.0))) * (1 if i in (0, nx) else 0)
            V.append((x, y, 0.05 if 0 < i < nx and 0 < j < ny else -0.03))
    for i in range(nx):
        for j in range(ny):
            a = i * (ny + 1) + j
            F.append([a, a + ny + 1, a + ny + 2, a + 1])
    rb.add(np.array(V), F, 2, col=rockcol((1, 1, 1), 3, scale=0.4, amp=0.1))
    for k in range(46):
        s = rng.choice((-1, 1)); x = s * (ROAD - rng.uniform(-0.2, 1.3)); y = rng.uniform(-13, 15); sz = rng.uniform(0.2, 0.55)
        v, f = crag((sz, sz, sz * 0.7), (x, y, sz * 0.25), sub=1, amp=0.05, seed=700 + k, cuts=4, depth=(0.7, 0.95), rot=EU(0, 0, rng.uniform(0, 180)), floor=0.0)
        rb.add(v, f, 0, col=(rng.uniform(0.8, 1.0),) * 3)
    rubble = rb.obj('WD_KingsWall_Rubble', [stone, rub, roadm], C, parent=rootobj, sharp=40)
    follow(rubble, rootobj, 'crack')
    rubble.hide_render = rubble.hide_viewport = True

    # ---- dust clouds (chunky soft puffs; opacity from each object's `density`)
    dm = dust_mat('WallDust', '#E6E0D4', power=1.9, base_alpha=0.85, emit=0.12)
    drng = random.Random(4)

    def dust_obj(name, fill, density=1.0):
        mb = MB(); fill(mb)
        o = mb.obj(name, [dm], C, parent=rootobj, sharp=60)
        prop(o, 'density', density, 'how thick the dust is: 0 = gone, 1 = full')
        o.hide_render = o.hide_viewport = True
        o.visible_shadow = False
        return o

    def burst(mb):                                          # the first puff at the punch
        cloud(mb, drng, (0, -3.2, 3.6), (6.5, 2.6, 3.4), 34, 0.9, 2.3, floor=0.0, seed=1)
        for k in range(12):                                 # jets along the cracks
            a = drng.uniform(0.15, math.pi - 0.15); r = drng.uniform(5, 13)
            cloud(mb, drng, (math.cos(a) * r, -3.0, 3.2 + math.sin(a) * r * 0.8), (1.6, 1.2, 1.4), 4, 0.6, 1.3, seed=20 + k)

    def big(mb):                                            # the wall going down in a cloud of dust
        cloud(mb, drng, (0, 2.5, 4.5), (22, 7.0, 5.0), 120, 2.0, 4.6, floor=0.0, seed=2)
        cloud(mb, drng, (0, 3.0, 12.5), (13, 4.5, 5.0), 36, 1.6, 3.6, seed=3)
        cloud(mb, drng, (-15, -5.5, 2.0), (8, 3.5, 2.2), 16, 1.2, 2.6, floor=0.0, seed=4)
        cloud(mb, drng, (15, -5.5, 2.0), (8, 3.5, 2.2), 16, 1.2, 2.6, floor=0.0, seed=5)
        cloud(mb, drng, (0, 10, 2.0), (17, 5, 2.4), 26, 1.3, 3.0, floor=0.0, seed=6)

    def low(mb):                                            # what is left hanging over the rubble as the road clears
        for s in (-1, 1):
            cloud(mb, drng, (s * 15, 1, 2.2), (9, 8, 2.2), 34, 1.1, 2.8, floor=0.0, seed=6 + s)
            cloud(mb, drng, (s * 19, 2, 8.5), (6, 5, 3.2), 14, 1.4, 3.2, seed=9 + s)

    dust_obj('WD_KingsWall_Dust_Burst', burst)
    dust_obj('WD_KingsWall_Dust_Big', big)
    dust_obj('WD_KingsWall_Dust_Low', low, 0.55)

    # ---- sockets / marks
    empty('WD_KingsWall_Socket_Impact', C, IMPACT, 'SPHERE', 0.6, parent=rootobj)
    empty('WD_KingsWall_Socket_Tablet', C, (8.6, -6.4, 1.15), 'SPHERE', 0.6, parent=rootobj)
    empty('WD_KingsWall_Mark_Kid', C, (0, -5.2, 0), 'ARROWS', 1.0, parent=rootobj)
    empty('WD_KingsWall_Mark_BoarAsleep', C, (-17.5, -13.0, 0), 'ARROWS', 2.0, parent=rootobj)

    # ---- loose stones for people to haul
    C2 = coll('WD_HaulStones', root)
    hs = stone_mat('HaulStone', '#B7AB97', rough=0.93, bump=0.4, scale=1.2, mottle=0.16, ao=True)
    dims = {}
    for k, (nm, sz, x) in enumerate((('A', (1.5, 1.05, 1.0), -2.4), ('B', (2.1, 1.4, 1.3), 0.0), ('C', (1.15, 1.1, 1.1), 2.4))):
        mb = MB()
        v, f = crag(sz, (0, 0, sz[2] / 2), sub=3, amp=0.03, seed=40 + k, cuts=4, depth=(0.88, 0.98), rnd=0.05, floor=0.0)
        mb.add(v, f, 0, col=rockcol(TINTS[k], k, scale=1.2, amp=0.1), fjit=0.05)
        o = mb.obj('WD_HaulStone_' + nm, [hs], C2, sharp=40); o.location = (x, 0, 0)
        dims[nm] = list(sz)
    return {'wall': {'length': LEN, 'depth': DEP, 'height': NC * CH, 'top_blocks_to': NC * CH + 1.9, 'blocks': len(info_blocks), 'impact': list(IMPACT),
                     'road_half_width': ROAD, 'states': {'INTACT': 0.0, 'CRACKED': 0.3, 'COLLAPSING': 0.62, 'RUBBLE': 1.0}, 'haul_stones': dims}}

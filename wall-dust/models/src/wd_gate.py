# Wall Dust: WD_IronGate. A massive iron double gate in a stone gatehouse arch (the war boar's pen). Front is -Y.
# Opening 21 wide x 27.5 tall at the crown (the boar is 18.8 wide across the tusks and 23.4 tall). `open` 0..1 on WD_IronGate.
from wd_lib import *

HW = 10.5            # half width of the opening
SPRING = 17.0        # where the round arch starts
PIER = 6.5; TOP = 34.0; Y0 = -4.5; Y1 = 4.5
DOOR_Y = -1.2; DOOR_T = 0.9
OPEN_ANGLE = math.radians(92)


def arch_z(x, r=HW):
    return SPRING + math.sqrt(max(r * r - x * x, 0.0))


def build(root):
    C = coll('WD_IronGate', root)
    stone = stone_mat('GateStone', '#BFB6A6', rough=0.93, bump=0.4, scale=0.4, mottle=0.14, ao=True)
    dstone = stone_mat('GateStoneDark', '#8F887C', rough=0.95, bump=0.35, scale=0.5, mottle=0.14, ao=True)
    iron = metal('GateIron', '#4B5468', rough=0.46, metallic=0.8)
    iron2 = metal('GateIronBand', '#333A4A', rough=0.4, metallic=0.85)
    steel = metal('GateRivet', '#A9B3C4', rough=0.32, metallic=0.9)
    brass = metal('GateBrass', '#E0A93A', rough=0.32)
    black = mat('GateDark', '#050506', 1.0, spec=0.0, vcol=False)
    rng = random.Random(21)
    TINTS = [(1.0, 1.0, 1.0), (0.92, 0.92, 0.9), (1.05, 1.02, 0.97), (0.86, 0.87, 0.9), (1.0, 0.95, 0.87)]
    mb = MB()
    D = Y1 - Y0

    def blk(size, c, seed, tint=None, m=0, cuts=4, rot=None):
        t = tint or rng.choice(TINTS); g = rng.uniform(0.9, 1.05)
        v, f = crag(size, c, sub=3, amp=0.025, seed=seed, cuts=cuts, depth=(0.9, 0.985), rnd=0.04, rot=rot)
        mb.add(v, f, m, col=rockcol((t[0] * g, t[1] * g, t[2] * g), seed, scale=0.3, amp=0.1), fjit=0.05)

    # piers: courses of big blocks (two per course, alternating joint)
    ch = 2.6; n = int(round(SPRING / ch + 0.49)); k = 0
    for s in (-1, 1):
        for i in range(n):
            z0 = i * SPRING / n; h = SPRING / n
            j = 0.35 * PIER if i % 2 else 0.65 * PIER
            for (xa, xb) in ((0, j), (j, PIER)):
                k += 1
                blk((xb - xa + 0.06, D + rng.uniform(-0.2, 0.3), h + 0.05), (s * (HW + (xa + xb) / 2), 0, z0 + h / 2), 100 + k)
        blk((PIER + 1.2, D + 1.2, 1.2), (s * (HW + PIER / 2), 0, 0.45), 300 + s, (0.82, 0.8, 0.78))        # plinth
        blk((PIER + 0.9, D + 0.9, 1.3), (s * (HW + PIER / 2), 0, SPRING - 0.2), 310 + s, (0.9, 0.88, 0.86))  # impost
    # arch ring: wedge blocks (voussoirs) round the half circle, a big keystone on top
    nv = 13
    for i in range(nv):
        a = math.pi * (i + 0.5) / nv
        key = i == nv // 2
        rr = HW + (1.5 if key else 1.25); ln = 3.0 if key else 2.5
        c = (math.cos(a) * rr, -0.1 if not key else -0.4, SPRING + math.sin(a) * rr)
        blk((math.pi * rr / nv + 0.08 + (0.5 if key else 0), D + (0.5 if not key else 1.1), ln), c, 200 + i, (0.98, 0.96, 0.92) if not key else (0.84, 0.82, 0.8),
            rot=EU(0, 90 - math.degrees(a), 0))
    # the wall over the arch: a recessed backing sheet in narrow columns + big blocks wherever they clear the ring
    RO = HW + 2.4
    ncol = 68; W = 2 * (HW + PIER)
    for i in range(ncol):
        x0 = -W / 2 + W * i / ncol; x1 = x0 + W / ncol; xm = (x0 + x1) / 2
        zb = SPRING if abs(xm) > HW + 1.0 else arch_z(xm, HW + 1.0)
        v, f = box((x1 - x0 + 0.01, D - 0.5, TOP - zb), (xm, 0, (TOP + zb) / 2)); mb.add(v, f, 1, col=(0.8, 0.8, 0.8))
    ch = 2.45; nr = int(round((TOP - SPRING) / ch))
    for r in range(nr):
        z0 = SPRING + r * (TOP - SPRING) / nr; h = (TOP - SPRING) / nr
        x = -W / 2 - (1.9 if r % 2 else 0)
        while x < W / 2 - 0.2:
            w = rng.uniform(3.2, 4.6); x1 = min(x + w, W / 2)
            if W / 2 - x1 < 1.6:
                x1 = W / 2
            xa = max(x, -W / 2)
            near = min(abs(xa), abs(x1)) if xa * x1 > 0 else 0.0
            if math.hypot(near, z0 - SPRING) > RO - 0.5 and x1 - xa > 0.6:
                blk((x1 - xa + 0.06, D + rng.uniform(-0.1, 0.3), h + 0.05), ((xa + x1) / 2, 0, z0 + h / 2), 400 + r * 40 + int(x + 40))
            x = x1
    # battlements
    nm = 7
    for i in range(nm):
        x = -W / 2 + W * (i + 0.5) / nm
        if i % 2 == 0:
            blk((W / nm + 0.1, D + 0.6, 3.0), (x, 0, TOP + 1.5), 600 + i)
    blk((W + 1.0, D + 1.0, 0.9), (0, 0, TOP + 0.1), 650, (0.86, 0.84, 0.82))
    # threshold
    v, f = box((2 * HW + 0.4, D + 0.6, 0.3), (0, 0, 0.1)); mb.add(v, f, 1, col=(0.75, 0.74, 0.72))
    gate = mb.obj('WD_IronGate', [stone, dstone], C, sharp=40)
    prop(gate, 'open', 0.0, 'the two iron doors: 0 = shut, 1 = swung wide open (outwards, toward -Y)')

    # ---- the dark inside: a black passage behind the doors, and the pen (a plain stone shed) behind the gatehouse
    db = MB()
    for i in range(42):
        x0 = -HW + 2 * HW * i / 42; x1 = x0 + 2 * HW / 42; xm = (x0 + x1) / 2
        v, f = box((x1 - x0 + 0.01, 0.2, arch_z(xm) - 0.05), (xm, Y1 + 0.3, arch_z(xm) / 2)); db.add(v, f, 0)
    dk = db.obj('WD_IronGate_Dark', [black], C, parent=gate, sharp=30)
    pb = MB(); PD = 30.0; PW = 2 * HW + 5.0; PH = 29.0
    mbk = mb; mb = pb
    for s in (-1, 1):
        for i in range(5):
            for j in range(6):
                blk((2.4, PD / 5 + 0.06, PH / 6 + 0.05), (s * (PW / 2 + 1.0), Y1 + PD * (i + 0.5) / 5, PH * (j + 0.5) / 6), 800 + i * 7 + j + (50 if s > 0 else 0))
    for i in range(6):
        for j in range(6):
            blk((PW / 6 + 0.5, 2.4, PH / 6 + 0.05), (-PW / 2 - 0.25 + (PW + 0.5) * (i + 0.5) / 6, Y1 + PD + 1.0, PH * (j + 0.5) / 6), 900 + i * 7 + j)
    for i in range(6):
        for j in range(5):
            blk(((PW + 4.6) / 6 + 0.06, PD / 5 + 0.5, 1.6), (-(PW + 4.6) / 2 + (PW + 4.6) * (i + 0.5) / 6, Y1 + (PD + 2.2) * (j + 0.5) / 5, PH + 0.7), 1000 + i * 7 + j, (0.86, 0.85, 0.84))
    mb = mbk
    v, f = box((PW - 0.1, PD, PH - 0.2), (0, Y1 + PD / 2 + 0.2, PH / 2)); pb.add(v, [q[::-1] for q in f], 2)      # black lining, faces inwards
    pen = pb.obj('WD_IronGate_Pen', [stone, dstone, black], C, parent=gate, sharp=40)

    # ---- the doors: iron planks under the arch, three bands with big rivets, strap hinges, a barred window, a ring handle
    def door(s):
        m2 = MB()                                  # built in door space: hinge axis at x = 0, the leaf runs toward +x * (-s)
        dirx = -s
        ncol = 7; cw = (HW - 0.12) / ncol
        for i in range(ncol):
            xa = i * cw + 0.06; xb = xa + cw; xm = (xa + xb) / 2
            wx = s * HW + dirx * xm                 # world x of this plank (for the arch height)
            zt = arch_z(wx, HW - 0.25) - 0.05
            win = 1 <= i <= 5
            segs_ = [(0.35, 12.6), (16.6, zt)] if win else [(0.35, zt)]
            for (za, zb) in segs_:
                if zb - za < 0.3:
                    continue
                v, f = tbox((cw - 0.05, DOOR_T, zb - za), (dirx * xm, 0, (za + zb) / 2), 0.12, 2); m2.add(v, f, 0, col=(1.0 - 0.06 * (i % 2),) * 3)
            if win:                                # bars
                for q in (-0.25, 0.25):
                    v, f, _ = tube([(dirx * (xm + q * cw * 1.0), 0, 12.4), (dirx * (xm + q * cw * 1.0), 0, 16.8)], 0.2, segs=6, cap0=False, cap1=False); m2.add(v, f, 1)
        for (za, zb) in ((12.2, 12.9), (16.3, 17.0)):                                    # window frame
            v, f = tbox((5 * cw + 0.5, DOOR_T + 0.3, zb - za), (dirx * (3.5 * cw + 0.06), 0, (za + zb) / 2), 0.1, 2); m2.add(v, f, 1)
        for z in (2.4, 9.4, 19.6):                                                        # bands + rivets
            wx_end = HW - 0.3
            ztop = arch_z(s * HW + dirx * wx_end, HW - 0.25)
            ln = wx_end if z + 0.6 < ztop else max(HW - math.sqrt(max((HW - 0.25) ** 2 - (z + 0.8 - SPRING) ** 2, 0)) + 0.0, 0)
            ln = wx_end if z < SPRING else (HW - 0.4) - (HW - math.sqrt(max((HW - 0.25) ** 2 - (z + 0.8 - SPRING) ** 2, 0.0)))
            v, f = tbox((ln, DOOR_T + 0.36, 1.3), (dirx * (ln / 2 + 0.1), 0, z), 0.14, 2); m2.add(v, f, 1)
            for k in range(int(ln / 1.45)):
                v, f = ico(1); m2.add(v * 0.3 + np.array((dirx * (0.9 + k * 1.45), -DOOR_T / 2 - 0.2, z)), f, 2)
            # strap hinge: a barrel on the hinge side
            v, f, _ = tube([(dirx * 0.05, -0.1, z - 1.0), (dirx * 0.05, -0.1, z + 1.0)], 0.62, segs=8, cap0=True, cap1=True, tip=0.1); m2.add(v, f, 1)
            v, f, _ = tube([(dirx * 0.05, -0.1, z - 1.25), (dirx * 0.05, -0.1, z - 0.95)], 0.72, segs=8, cap0=True, cap1=True, tip=0.1); m2.add(v, f, 3)
            v, f, _ = tube([(dirx * 0.05, -0.1, z + 0.95), (dirx * 0.05, -0.1, z + 1.25)], 0.72, segs=8, cap0=True, cap1=True, tip=0.1); m2.add(v, f, 3)
        # ring handle near the meeting edge
        hx = dirx * (HW - 1.6)
        v, f = tbox((1.5, 0.3, 1.5), (hx, -DOOR_T / 2 - 0.15, 7.0), 0.1, 2); m2.add(v, f, 1)
        pts = [(hx + math.cos(a) * 0.85, -DOOR_T / 2 - 0.5, 6.4 + math.sin(a) * 0.85) for a in np.linspace(0, 2 * math.pi, 15)]
        v, f, _ = tube(pts, 0.17, segs=6, cap0=False, cap1=False); m2.add(v, f, 3)
        o = m2.obj('WD_IronGate_Door_' + ('L' if s < 0 else 'R'), [iron, iron2, steel, brass], C, parent=gate, sharp=40)
        o.location = (s * HW, DOOR_Y, 0)
        follow(o, gate, 'open', path='rotation_euler', index=2, gain=s * OPEN_ANGLE)
        return o
    door(-1); door(1)

    # ---- lock bar (hidden): a heavy iron bar across both doors with a big padlock. Show it only while the gate is shut.
    lb = MB()
    yb = DOOR_Y - DOOR_T / 2 - 0.75
    v, f = tbox((2 * HW - 1.0, 0.9, 1.5), (0, yb, 6.0), 0.18, 2); lb.add(v, f, 0)
    for x in (-7.2, -2.6, 2.6, 7.2):
        v, f = tbox((1.2, 1.5, 2.3), (x, yb + 0.15, 6.0), 0.15, 2); lb.add(v, f, 1)
        for zz in (5.2, 6.8):
            v, f = ico(1); lb.add(v * 0.22 + np.array((x, yb - 0.62, zz)), f, 2)
    v, f = tbox((2.2, 1.0, 2.4), (0, yb - 0.75, 4.5), 0.25, 2); lb.add(v, f, 3)                        # padlock body
    pts = [(math.cos(a) * 0.75, yb - 0.75, 5.6 + math.sin(a) * 0.9) for a in np.linspace(0, math.pi, 9)]
    v, f, _ = tube(pts, 0.2, segs=6, cap0=False, cap1=False); lb.add(v, f, 2)
    v, f = tbox((0.4, 0.2, 0.8), (0, yb - 1.27, 4.4), 0.05, 1); lb.add(v, f, 1)                         # keyhole
    lock = lb.obj('WD_IronGate_LockBar', [iron2, iron, steel, brass], C, parent=gate, sharp=40)
    lock.hide_render = lock.hide_viewport = True
    empty('WD_IronGate_Mark_BoarOut', C, (0, -24, 0), 'ARROWS', 2.0, parent=gate)
    return {'gate': {'opening_width': 2 * HW, 'opening_height_crown': SPRING + HW, 'spring': SPRING, 'width': 2 * (HW + PIER), 'height': TOP + 3.0,
                     'depth': D, 'pen_depth': 30.0, 'door_y': DOOR_Y, 'open_angle_deg': 92}}

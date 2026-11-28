# Wall Dust: WD_StoneFists (blocky grey stone fist + forearm shells for the Cast v2 Hero kid, `stone` 0..1) and WD_PunchDust.
# Built in the Cast v2 arm frame: origin = the shoulder pivot (the cast's arm empty), the arm hangs down -Z, front is -Y.
from wd_lib import *

KID = dict(w=0.80, d=0.80, top=0.16, bottom=-1.464, hand=-1.064)            # Cast v2 Hero kid arm (BU, shoulder pivot frame)
ELBOW = -0.46
FIST = dict(w=1.2, d=1.22, top=-0.98, bottom=-1.62)


def fist_shell(seed):
    mb = MB()
    A = KID
    # forearm sleeve: two rough rings, a touch wider than the arm
    for i, (z0, z1, k) in enumerate(((-0.78, ELBOW, 0.96 / 0.8), (FIST['top'] - 0.02, -0.74, 1.04 / 0.8))):
        v, f = crag((A['w'] * k, A['d'] * k, z1 - z0), (0, 0, (z0 + z1) / 2), seed=seed * 5 + i, sub=3, amp=0.03, cuts=4, depth=(0.88, 0.97), rnd=0.05)
        mb.add(v, f, 0, col=rockcol((0.95 - 0.06 * i,) * 3, seed + i, scale=1.6, amp=0.12), flat=True, fjit=0.1)
    # the fist: one big chiselled block
    zc = (FIST['top'] + FIST['bottom']) / 2; h = FIST['top'] - FIST['bottom']
    v, f = crag((FIST['w'], FIST['d'], h), (0, 0, zc), seed=seed * 5 + 3, sub=4, amp=0.03, cuts=5, depth=(0.86, 0.97), rnd=0.07)
    mb.add(v, f, 0, col=rockcol((0.88,) * 3, seed + 3, scale=1.6, amp=0.12), flat=True, fjit=0.1)
    # four knuckle blocks along the bottom front edge (they lead when the arm swings forward) and three finger grooves
    for k in range(4):
        x = (k - 1.5) * FIST['w'] * 0.235
        v, f = crag((FIST['w'] * 0.215, 0.3, 0.3), (x, -FIST['d'] / 2 + 0.06, FIST['bottom'] + 0.08), seed=seed * 9 + k, sub=2, amp=0.03, cuts=3, depth=(0.82, 0.96), rnd=0.1)
        mb.add(v, f, 0, col=(1.02,) * 3, flat=True, fjit=0.08)
    for k in range(3):
        x = (k - 1) * FIST['w'] * 0.235
        v, f = box((0.04, 0.06, h * 0.62), (x, -FIST['d'] / 2 - 0.005, zc + 0.06)); mb.add(v, f, 0, col=(0.3,) * 3, flat=True)
    # thumb block across the front
    v, f = crag((FIST['w'] * 0.7, 0.2, 0.26), (0.06, -FIST['d'] / 2 - 0.05, FIST['top'] - 0.2), seed=seed * 9 + 7, sub=2, amp=0.03, cuts=3, depth=(0.85, 0.97), rnd=0.1)
    mb.add(v, f, 0, col=(0.97,) * 3, flat=True, fjit=0.08)
    return mb


def build(root):
    C = coll('WD_StoneFists', root)
    m = creep_mat('FistStone', 'clear', stone_hex='#9A9EA6', edge_strength=0.0)       # no glow: plain rocky grey
    info = {}
    for sd, s in (('L', -1), ('R', 1)):
        mb = fist_shell(3 if sd == 'L' else 8)
        o = mb.obj(f'WD_StoneFist_{sd}', [m], C, sharp=40)
        add_creep(o, FIST['bottom'], ELBOW)
        prop(o, 'stone', 1.0, 'skin to stone: 0 = no stone (the shell is invisible), 0.5 = the fist, 1 = fist and forearm')
        o.location = (s * 1.2, 0, 3.04)                                               # where the Hero kid's shoulder pivots are
        info[o.name] = [round(float(x), 2) for x in o.dimensions]

    # ---- punch dust burst: a ring of soft puffs and flying stone chips. Origin at its centre, the punch goes along +Y.
    C2 = coll('WD_PunchDust', root)
    dm = dust_mat('PunchDust', '#E8E4DC', power=1.4, base_alpha=0.9)
    chip = stone_mat('PunchChip', '#A39C90', rough=0.9, bump=0.3, scale=2.0, mottle=0.14, ao=False)
    r0 = empty('WD_PunchDust', C2, kind='SPHERE', size=0.5)
    prop(r0, 'density', 1.0, 'how thick the dust is: 0 = gone, 1 = full')
    for nm, R_, n, pr, nch, hid in (('A', 1.5, 9, 0.55, 8, False), ('B', 2.3, 12, 0.8, 14, True), ('C', 4.2, 16, 1.5, 22, True)):
        rng = random.Random(ord(nm))
        mb = MB()
        v, f = blob((0, -0.1 * R_, 0), (R_ * 0.42, R_ * 0.3, R_ * 0.42), sub=2, amp=0.2, seed=ord(nm)); mb.add(v, f, 0)
        for k in range(n):
            a = 2 * math.pi * (k + rng.uniform(-0.3, 0.3)) / n
            rr = R_ * rng.uniform(0.62, 1.0); r = pr * rng.uniform(0.7, 1.15) * (1.2 - 0.45 * rr / R_)
            c = (math.cos(a) * rr, -rng.uniform(0.0, 0.5) * R_, math.sin(a) * rr)
            g = rng.uniform(0.88, 1.0)
            v, f = blob(c, (r, r, r), sub=2, amp=0.16, seed=k + ord(nm)); mb.add(v, f, 0, col=(g, g, g))
        o = mb.obj(f'WD_PunchDust_Shape_{nm}', [dm], C2, parent=r0, sharp=60); o.visible_shadow = False
        follow(o, r0, 'density')
        cb = MB()
        for k in range(nch):
            a = rng.uniform(0, 2 * math.pi); rr = R_ * rng.uniform(0.5, 1.35); sz = rng.uniform(0.12, 0.3) * (0.7 + 0.25 * R_)
            c = (math.cos(a) * rr, -rng.uniform(0.1, 0.9) * R_, math.sin(a) * rr)
            v, f = crag((sz, sz * rng.uniform(0.5, 1), sz * rng.uniform(0.6, 1.2)), c, sub=1, amp=0.04, seed=k, cuts=4, depth=(0.7, 0.95), rot=EU(rng.uniform(0, 180), rng.uniform(0, 180), 0))
            cb.add(v, f, 0, col=(rng.uniform(0.8, 1.05),) * 3, flat=True, fjit=0.1)
        oc = cb.obj(f'WD_PunchDust_Chips_{nm}', [chip], C2, parent=r0, sharp=40)
        for x in (o, oc):
            x.hide_render = x.hide_viewport = hid
        info['PunchDust_' + nm] = round(R_ * 2.0, 1)
    return {'fists': info, 'hero_arm': KID}

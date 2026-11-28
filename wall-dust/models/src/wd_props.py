# Wall Dust: WD_StoneTablet (the king's own number: a carved 1 under his crown crest, + a glint) and WD_KingsScale / WD_KingsScale_Broken.
from wd_lib import *


def prism(outline, y0, y1):
    """extrude a closed XZ outline (counter-clockwise seen from -Y) from y0 (front) to y1 (back). Manifold."""
    n = len(outline)
    V = [(x, y0, z) for x, z in outline] + [(x, y1, z) for x, z in outline]
    F = [list(range(n))[::-1], [n + i for i in range(n)]]
    for i in range(n):
        j = (i + 1) % n
        F.append([i, j, n + j, n + i])
    return np.array(V, float), F


def carve(target, cutters):
    """boolean-cut the cutter objects out of target (EXACT), apply, remove the cutters. Returns True if it worked."""
    n0 = len(target.data.polygons)
    for c in cutters:
        md = target.modifiers.new('cut', 'BOOLEAN'); md.operation = 'DIFFERENCE'; md.object = c; md.solver = 'EXACT'
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(target.evaluated_get(dg))
    ok = len(me.polygons) > n0 + 8
    if ok:
        old = target.data
        target.modifiers.clear()
        me.name = old.name
        target.data = me
        bpy.data.meshes.remove(old)
    else:
        target.modifiers.clear(); bpy.data.meshes.remove(me)
    for c in cutters:
        d = c.data; bpy.data.objects.remove(c); bpy.data.meshes.remove(d)
    return ok


CROWN = [(-0.30, 0.0), (0.30, 0.0), (0.30, 0.07), (0.36, 0.30), (0.20, 0.17), (0.0, 0.36), (-0.20, 0.17), (-0.36, 0.30), (-0.30, 0.07)]


def build_tablet(root):
    """a rectangular building stone pulled out of the wall (1.6 wide x 0.6 deep x 1.0 tall), its face carved with the king's crown
    crest and a big 1. Square corners with a few chips knocked off, pale dust lying on its top."""
    C = coll('WD_StoneTablet', root)
    stone = stone_mat('TabletStone', '#D6CDBC', rough=0.93, bump=0.22, scale=1.6, mottle=0.1, ao=True)
    cut = stone_mat('TabletCarved', '#2E2A26', rough=0.95, bump=0.2, scale=3.0, mottle=0.1, ao=False)
    gold = metal('TabletGold', '#E9BF35', rough=0.35)
    W, H_, T = 1.6, 1.0, 0.6
    out = [(-W / 2, 0), (W / 2, 0), (W / 2, H_), (-W / 2, H_)]
    mb = MB()
    v, f = prism(out, -T / 2, T / 2); mb.add(v, f, 0, flat=True)
    tab = mb.obj('WD_StoneTablet', [stone, cut, gold], C, sharp=30)

    def cutter(v, f, name, m=cut):
        me = bpy.data.meshes.new(name); me.from_pydata(np.asarray(v).tolist(), [], f); me.update()
        bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces)); bm.to_mesh(me); bm.free()
        me.materials.append(m)
        o = bpy.data.objects.new(name, me); C.objects.link(o)
        return o
    cs = []
    DEEP = 0.07; F0 = -T / 2
    # chips knocked off corners and edges (plain stone inside, not dark)
    for k, (c, sz, rot) in enumerate((((-W / 2, F0, H_), 0.3, (35, 20, 40)), ((W / 2, T / 2, H_), 0.36, (30, 40, 15)), ((W / 2, F0, 0.0), 0.26, (40, 25, 30)),
                                      ((-0.25, T / 2, H_), 0.2, (45, 10, 5)), ((-W / 2, 0.05, 0.42), 0.16, (10, 45, 20)), ((0.55, F0, H_), 0.13, (45, 5, 10)),
                                      ((-W / 2, T / 2, 0.0), 0.3, (25, 35, 45)))):
        v, f = box((sz, sz, sz), (0, 0, 0)); v = v @ np.array(EU(*rot).to_3x3()).T + np.array(c)
        cs.append(cutter(v, f, 'c_chip%d' % k, stone))
    # the crown crest at the top of the face, the big 1 under it
    v, f = prism([(x * 0.62, 0.725 + z * 0.56) for x, z in CROWN], F0 - 0.05, F0 + DEEP); cs.append(cutter(v, f, 'c_crown'))
    v, f = text_mesh('1', 1.1, 0.3)
    v[:, 0] *= 1.25
    v[:, 1] = np.where(v[:, 1] < -0.15, F0 - 0.05, F0 + DEEP)
    v[:, 2] -= (v[:, 2].max() + v[:, 2].min()) / 2
    v[:, 0] -= (v[:, 0].max() + v[:, 0].min()) / 2
    v[:, 2] += 0.365
    cs.append(cutter(v, f, 'c_one'))
    ok = carve(tab, cs)
    print('TABLET carve ok', ok, len(tab.data.polygons))
    me = tab.data
    for p in me.polygons:
        p.use_smooth = False
    # colour: blotchy stone, pale dust lying on everything that faces up, a darker damp band at the foot
    ca = me.color_attributes.get('Col') or me.color_attributes.new('Col', 'BYTE_COLOR', 'CORNER')
    fn = rockcol((0.86, 0.85, 0.83), 4, scale=2.2, amp=0.14)
    cols = []
    for p in me.polygons:
        up = max(p.normal.z, 0.0)
        for li in p.loop_indices:
            co = me.vertices[me.loops[li].vertex_index].co
            c = np.array(fn(co))
            dust = min(1.0, up * 1.3 + 0.35 * max(0.0, (co.z - 0.8) / 0.2) * (0.5 + 0.5 * noise.noise(co * 6.0)))
            c = c * (1 - dust) + np.array((1.0, 0.98, 0.93)) * dust
            cols += [c[0], c[1], c[2], 1.0]
    ca.data.foreach_set('color', cols)
    add_rest(tab)
    # crumbs of mortar and grit on top (they sit on the top face), three little gold dots on the crown points
    sb = MB(); rng = random.Random(9)
    for k in range(14):
        x = rng.uniform(-0.62, 0.62); y = rng.uniform(-0.2, 0.22); sz = rng.uniform(0.035, 0.08)
        v, f = crag((sz * 1.4, sz * 1.2, sz), (x, y, H_ + sz * 0.42), sub=1, amp=0.05, seed=k, cuts=3, depth=(0.7, 0.95), rot=EU(0, 0, rng.uniform(0, 180)))
        sb.add(v, f, 1, col=(rng.uniform(0.9, 1.0),) * 3, flat=True)
    for (x, z) in ((-0.36, 0.30), (0.0, 0.36), (0.36, 0.30)):
        v, f = ico(1); sb.add(v * 0.03 + np.array((x * 0.62, F0, 0.725 + z * 0.56 + 0.04)), f, 0)
    st = sb.obj('WD_StoneTablet_Studs', [gold, stone], C, parent=tab, sharp=40)
    # the glint: a four-point star (two crossed blades, each a flat diamond) + a tiny core; hidden by default
    gm = mat('TabletGlint', '#FFFFFF', 0.3, emit='#FFF3C4', estr=5.0, vcol=False)
    gb = MB()
    for (lx, lz) in ((0.26, 0.04), (0.04, 0.3), (0.11, 0.11)):
        V = [(-lx, 0, 0), (0, -0.03, 0), (lx, 0, 0), (0, 0.03, 0), (0, 0, lz), (0, 0, -lz)]
        F = [[0, 1, 4], [1, 2, 4], [2, 3, 4], [3, 0, 4], [1, 0, 5], [2, 1, 5], [3, 2, 5], [0, 3, 5]]
        v = np.array(V, float)
        if lx == lz:
            v = v @ np.array(Matrix.Rotation(R(45), 3, 'Y')).T * 0.75
        gb.add(v, F, 0, flat=True)
    gl = gb.obj('WD_StoneTablet_Glint', [gm], C, parent=tab, sharp=30)
    gl.location = (0.62, F0 - 0.12, 0.9); gl.hide_render = gl.hide_viewport = True; gl.visible_shadow = False
    return {'tablet': {'size': [W, T, H_], 'carved': bool(ok), 'glint_at': [0.62, round(F0 - 0.12, 3), 0.9]}}


# ====================================================================================================== the king's scale
DIAL_C = (0.0, 1.55, 11.3); DIAL_R = 3.0
MARKS = ['0', '1', '2', '3', '10', '100', '500', '999']
A0, A1 = 132.0, -132.0          # needle angle from straight up, degrees: + = to the left (seen from the front)


def dial_pt(deg, r, y=0.0):
    a = R(deg)
    return (DIAL_C[0] - math.sin(a) * r, DIAL_C[1] + y, DIAL_C[2] + math.cos(a) * r)


def build_scale(root, broken):
    name = 'WD_KingsScale_Broken' if broken else 'WD_KingsScale'
    P = name + '_'
    C = coll(name, root)
    stone = stone_mat('ScaleStone', '#BDB5A6', rough=0.93, bump=0.4, scale=0.7, mottle=0.14, ao=True)
    brass = metal('ScaleBrass', '#E3B341', rough=0.3)
    dbrass = metal('ScaleBrassDark', '#9C7424', rough=0.4)
    face = mat('ScaleFace', '#F3E9CF', 0.55, vcol=True)
    ink = mat('ScaleInk', '#1D1A1A', 0.6, vcol=False)
    red = mat('ScaleNeedle', '#C8371F', 0.45, vcol=False)
    dark = mat('ScaleDark', '#0C0B0C', 0.9, vcol=False)
    steel = metal('ScaleSteel', '#AEB6C4', rough=0.3, metallic=0.9)
    MATS = [stone, brass, dbrass, face, ink, red, dark, steel]
    STONE, BRASS, DBRASS, FACE, INK, RED, DARK, STEEL = range(8)
    rng = random.Random(31)
    mb = MB()

    def blk(size, c, seed, tint=(1, 1, 1), cuts=4):
        v, f = crag(size, c, sub=3, amp=0.025, seed=seed, cuts=cuts, depth=(0.9, 0.985), rnd=0.04)
        mb.add(v, f, STONE, col=rockcol(tint, seed, scale=0.5, amp=0.1), fjit=0.05)

    def bx(size, c, m, col=(1, 1, 1), bevel=0.1, rot=None, to=None):
        v, f = tbox(size, c, bevel, 2, rot=rot); (to or mb).add(v, f, m, col=col)

    # stone base: two steps
    blk((8.0, 7.0, 0.7), (0, 0, 0.35), 1, (0.86, 0.85, 0.83))
    blk((6.8, 5.8, 0.6), (0, -0.1, 0.95), 2)
    # the brass weighing plate (you step on it), with two worn foot marks
    bx((5.2, 4.0, 0.34), (0, -0.7, 1.42), BRASS, bevel=0.1)
    bx((5.6, 4.4, 0.16), (0, -0.7, 1.28), DBRASS, bevel=0.06)
    for s in (-1, 1):
        bx((0.62, 1.25, 0.03), (s * 0.62, -0.8, 1.6), DBRASS, bevel=0.01)
        for cx in (-1, 1):
            v, f = ico(1); mb.add(v * 0.16 + np.array((cx * 2.3, -0.7 + s * 1.7, 1.6)), f, STEEL)
    # stone pillar with brass bands
    for i in range(4):
        blk((2.5 - 0.08 * i, 1.9, 1.75), (0, 1.9, 1.25 + 0.875 + i * 1.72), 10 + i, (1.0 - 0.04 * (i % 2),) * 3)
    for z in (1.5, 4.9, 8.0):
        bx((2.8, 2.2, 0.36), (0, 1.9, z), BRASS, bevel=0.08)
    # brass dial case (a drum facing -Y), cream face, ticks, numbers
    v, f = lathe([(DIAL_R + 0.55, 0.0), (DIAL_R + 0.55, 1.0), (DIAL_R + 0.25, 1.25), (DIAL_R + 0.02, 1.25), (DIAL_R + 0.02, 1.05)], segs=40, cap_bottom=True, cap_top=False)
    M = Matrix.Translation(DIAL_C) @ EU(90, 0, 0) @ Matrix.Translation((0, 0, -0.35))
    mb.add(xf(v, M), f, BRASS)
    v, f = lathe([(0.0, 0.0), (DIAL_R + 0.03, 0.0)], segs=40, cap_bottom=False, cap_top=False)
    fy = DIAL_C[1] - 0.68                                    # y of the dial face
    if not broken:
        v, f = lathe([(DIAL_R + 0.03, 0.0), (DIAL_R + 0.03, 0.05)], segs=40, cap_bottom=True, cap_top=True)
        mb.add(xf(v, Matrix.Translation((DIAL_C[0], fy + 0.05, DIAL_C[2])) @ EU(90, 0, 0)), f, FACE, flat=True)
    else:
        # cracked face: pie shards with dark gaps between them, one shard missing (dark inside shows), two tipped out of true
        cuts = [-170, -118, -70, -28, 14, 52, 96, 140, 190]
        for i in range(len(cuts) - 1):
            a0, a1 = cuts[i] + 1.6, cuts[i + 1] - 1.6
            if i == 5:
                continue                                       # the missing shard
            cx, cz = 0.5, -0.35                                # the cracks meet off-centre
            pts = [(cx, cz)] + [(-math.sin(R(a)) * (DIAL_R + 0.03), math.cos(R(a)) * (DIAL_R + 0.03)) for a in np.linspace(a0, a1, 8)]
            pts = [(DIAL_C[0] + x, DIAL_C[2] + z) for x, z in pts]
            # counter-clockwise seen from -Y
            v, f = prism(pts[::-1], fy - (0.1 if i in (2, 6) else 0.0), fy + 0.05)
            g = 1.0 - 0.07 * (i % 3)
            mb.add(v, f, FACE, col=(g, g, g * 0.98), flat=True)
        v, f = lathe([(DIAL_R + 0.03, 0.0), (DIAL_R + 0.03, 0.02)], segs=40, cap_bottom=True, cap_top=True)
        mb.add(xf(v, Matrix.Translation((DIAL_C[0], fy + 0.14, DIAL_C[2])) @ EU(90, 0, 0)), f, DARK, flat=True)
    n = len(MARKS)
    for i, t in enumerate(MARKS):
        a = A0 + (A1 - A0) * i / (n - 1)
        if broken and 52 - 4 < a < 96 + 4 or (broken and a < -200):
            continue
        p = dial_pt(a, DIAL_R - 0.42)
        bx((0.14, 0.05, 0.5), (p[0], fy - 0.02 - (0.13 if broken else 0), p[2]), INK, bevel=0.01, rot=EU(0, -a, 0))
        sz = 0.62 if len(t) < 3 else 0.5
        v, f = text_mesh(t, sz, 0.04)
        q = dial_pt(a, DIAL_R - 1.22)
        mb.add(v + np.array((q[0], fy - 0.0 - (0.13 if broken else 0), q[2] - 0.0)), f, INK, flat=True)
    for i in range((n - 1) * 4 + 1):
        if i % 4 == 0:
            continue
        a = A0 + (A1 - A0) * i / ((n - 1) * 4)
        if broken and 52 - 2 < a < 96 + 2:
            continue
        p = dial_pt(a, DIAL_R - 0.3)
        bx((0.07, 0.05, 0.26), (p[0], fy - 0.02 - (0.13 if broken else 0), p[2]), INK, bevel=0.01, rot=EU(0, -a, 0))
    # crown on top of the case
    cz = DIAL_C[2] + DIAL_R + 0.5
    bx((2.6, 1.0, 0.5), (0, DIAL_C[1], cz + 0.2), BRASS, bevel=0.1)
    for k, x in enumerate((-1.05, 0, 1.05)):
        h = 1.3 if x == 0 else 1.0
        v, f = tbox((0.7, 0.8, h), (x, DIAL_C[1], cz + 0.4 + h / 2), 0.08, 2, taper=(0.15, 0.6)); mb.add(v, f, BRASS)
        v, f = ico(1); mb.add(v * 0.2 + np.array((x, DIAL_C[1], cz + 0.45 + h)), f, RED if x == 0 else STEEL)
    body = mb.obj(name, MATS, C, sharp=40)

    # needle: its own object, origin at the hub; `reading` 0..1 on the root swings it from the 0 mark to the 999 mark
    nb = MB()
    L_ = DIAL_R - 0.55

    def needle(to, length, tip=True):
        V = [(-0.2, 0, 0), (0.2, 0, 0), (0.07, 0, length), (-0.07, 0, length)] if tip else [(-0.2, 0, 0), (0.2, 0, 0), (0.16, 0, length * 0.8), (0.0, 0, length), (-0.13, 0, length * 0.86)]
        v, f = prism([(x, z) for x, _, z in V], -0.05, 0.05); to.add(v, f, 0, flat=True)
    hub_y = fy - 0.24 - (0.16 if broken else 0)
    if not broken:
        needle(nb, L_)
        v, f = prism([(-0.14, -0.9), (0.14, -0.9), (0.2, 0), (-0.2, 0)], -0.05, 0.05); nb.add(v, f, 0, flat=True)       # short tail
    else:
        needle(nb, L_ * 0.42, tip=False)                         # snapped stub
    v, f = lathe([(0.0, 0.0), (0.42, 0.0), (0.42, 0.14), (0.25, 0.26), (0.0, 0.26)], segs=14, cap_bottom=False, cap_top=False)
    nb.add(xf(v, EU(90, 0, 0)), f, 1)
    nd = nb.obj(P + 'Needle', [red, brass], C, parent=body, sharp=40)
    nd.location = (DIAL_C[0], hub_y, DIAL_C[2])
    prop(body, 'reading', 0.0 if not broken else 1.0, 'the needle: 0 = on the 0 mark, 1 = on the 999 mark')
    # rotation about Y: + turns +Z toward +X (to the right seen from the front) -> angle a (to the left) = -ry
    follow(nd, body, 'reading', path='rotation_euler', index=1, gain=-R(A1 - A0), offset=-R(A0) + (R(-22) if broken else 0.0))
    if broken:
        # the snapped-off half of the needle lying on the plate, a spring boinging out of the missing shard, two loose cogs
        xb = MB()
        V, F = prism([(-0.13, 0), (0.16, 0.2), (0.07, 1.5), (-0.07, 1.5)], -0.05, 0.05)
        Mx = Matrix.Translation((1.2, -1.9, 1.64)) @ EU(-90, 0, 35)
        xb.add(xf(V, Mx), F, 0, flat=True)
        sp0 = np.array(dial_pt(74, 1.7, -0.75))
        pts = []
        for i in range(90):
            t = i / 89; a = t * 2 * math.pi * 5.5
            rad = 0.34 * (1 - 0.3 * t)
            axis = np.array((0.42, -1.0, 0.5)); axis /= np.linalg.norm(axis)
            u = np.cross(axis, (0, 0, 1)); u /= np.linalg.norm(u); w = np.cross(axis, u)
            pts.append(sp0 + axis * t * 2.6 + (u * math.cos(a) + w * math.sin(a)) * rad + np.array((0, 0, 0.35 * math.sin(t * math.pi))))
        v, f, _ = tube(pts, 0.06, segs=5, cap0=True, cap1=True); xb.add(v, f, 1)
        v, f = ico(1); xb.add(v * 0.16 + pts[-1], f, 2)
        for (c, r_, rz) in (((-1.9, -1.6, 1.66), 0.42, 0), ((2.9, 0.4, 1.32), 0.3, 20)):
            v, f = lathe([(r_ * 0.3, 0), (r_, 0), (r_, 0.1), (r_ * 0.3, 0.1)], segs=10, cap_bottom=True, cap_top=True); xb.add(v + np.array(c), f, 2, flat=True)
            for k in range(8):
                a = 2 * math.pi * k / 8
                v, f = box((r_ * 0.3, r_ * 0.3, 0.1), (c[0] + math.cos(a) * r_ * 1.08, c[1] + math.sin(a) * r_ * 1.08, c[2] + 0.05)); xb.add(v, f, 2, flat=True)
        ex = xb.obj(P + 'Bits', [red, steel, brass], C, parent=body, sharp=40)
    return {name: {'dial_centre': list(DIAL_C), 'dial_radius': DIAL_R, 'marks': MARKS, 'height': round(cz + 1.9, 2), 'plate_top': 1.59, 'plate_centre': [0, -0.7, 1.59]}}


def build(root):
    info = {}
    info.update(build_tablet(root))
    info.update(build_scale(root, False))
    info.update(build_scale(root, True))
    return info

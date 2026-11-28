# Wall Dust: WD_WarBoar. A blocky war boar "as tall as a house" (19 BU at the shoulder), iron armour with rivets,
# two long iron spear tusks, smoke puffs at the nostrils. Faces -Y. L = +X (its own left). Rigid chunks, one bone each.
# Kid-safe: no fangs (the tusks are iron spears strapped to its cheeks), small amber eyes, never red; it ends up asleep.
from wd_lib import *

Y = Vector((0, 1, 0))
FA = {'L': (5.2, -6.6, 1.9), 'R': (-5.2, -6.6, 1.9)}       # rest ankles, front
RA = {'L': (4.9, 10.6, 1.9), 'R': (-4.9, 10.6, 1.9)}       # rest ankles, rear
HEAD_M = Matrix.Translation((0, -15.6, 12.2)) @ EU(10, 0, 0)
SNOUT_TIP = tuple(HEAD_M @ Vector((0, -13.0, -1.2)))
NOSTRIL = [tuple(HEAD_M @ Vector((s * 1.35, -13.05, -1.1))) for s in (1, -1)]
CRACK_R = 46.0


def bones_def():
    B = [('WD_Root', (0, 0, 0), (0, 0, 3), None, False),
         ('WD_Body', (0, 2, 12), (0, 2, 16), 'WD_Root', False),
         ('WD_Hips', (0, 3, 12.2), (0, 13.5, 11.6), 'WD_Body', False),
         ('WD_Chest', (0, 3, 12.2), (0, -8.0, 13.0), 'WD_Body', False),
         ('WD_Neck', (0, -8.0, 13.2), (0, -12.4, 12.8), 'WD_Chest', False),
         ('WD_Head', (0, -12.4, 12.8), (0, -20, 11), 'WD_Neck', False),
         ('WD_Tail', (0, 15.0, 14.6), (0, 17.6, 15.6), 'WD_Hips', False)]
    for sd, s in (('L', 1), ('R', -1)):
        B += [(f'WD_FrontUpper{sd}', (s * 5.0, -6.2, 11.6), (s * 5.2, -7.0, 6.2), 'WD_Chest', False),
              (f'WD_FrontLower{sd}', (s * 5.2, -7.0, 6.2), (s * 5.2, -6.6, 1.9), f'WD_FrontUpper{sd}', True),
              (f'WD_FrontHoof{sd}', (s * 5.2, -6.6, 1.9), (s * 5.2, -8.4, 0.4), f'WD_FrontLower{sd}', True),
              (f'WD_RearUpper{sd}', (s * 4.6, 9.8, 11.4), (s * 4.9, 11.7, 6.4), 'WD_Hips', False),
              (f'WD_RearLower{sd}', (s * 4.9, 11.7, 6.4), (s * 4.9, 10.6, 1.9), f'WD_RearUpper{sd}', True),
              (f'WD_RearHoof{sd}', (s * 4.9, 10.6, 1.9), (s * 4.9, 8.8, 0.4), f'WD_RearLower{sd}', True)]
    return B


def crack_layer(m, attr, origin, radius, line_hex='#BFE8FF', estr=0.9, scale=0.17, width=0.013, shard=0.12, bump=0.6, edge=0.06):
    """add spreading cracks to a material made by mat() / metal() / stone_mat(): thin voronoi-edge lines (big cells + finer
    branches) that spread out from `origin` (rest space) as the OBJECT property `attr` goes 0 -> 1. No Python."""
    nt = m.node_tree; b = nt.nodes['Principled BSDF']
    N = nt.nodes.new; L = nt.links.new
    src = b.inputs['Base Color'].links[0].from_socket
    rs = N('ShaderNodeAttribute'); rs.attribute_type = 'GEOMETRY'; rs.attribute_name = 'rest'
    at = N('ShaderNodeAttribute'); at.attribute_type = 'OBJECT'; at.attribute_name = attr; at.name = at.label = 'WD_' + attr.upper()
    sub = N('ShaderNodeVectorMath'); sub.operation = 'SUBTRACT'; sub.inputs[1].default_value = origin; L(rs.outputs['Vector'], sub.inputs[0])
    ln = N('ShaderNodeVectorMath'); ln.operation = 'LENGTH'; L(sub.outputs['Vector'], ln.inputs[0])
    nz = N('ShaderNodeTexNoise'); nz.inputs['Scale'].default_value = scale * 0.6; nz.inputs['Detail'].default_value = 2.0; L(rs.outputs['Vector'], nz.inputs['Vector'])
    dn = N('ShaderNodeMath'); dn.operation = 'MULTIPLY_ADD'; dn.inputs[1].default_value = 1.0 / radius; dn.inputs[2].default_value = -0.12
    L(ln.outputs['Value'], dn.inputs[0])
    d2 = N('ShaderNodeMath'); d2.operation = 'MULTIPLY_ADD'; d2.inputs[1].default_value = 0.24; L(nz.outputs['Fac'], d2.inputs[0]); L(dn.outputs[0], d2.inputs[2])
    th = N('ShaderNodeMath'); th.operation = 'MULTIPLY_ADD'; th.inputs[1].default_value = 1.22; th.inputs[2].default_value = -0.04; L(at.outputs['Fac'], th.inputs[0])
    df = N('ShaderNodeMath'); df.operation = 'SUBTRACT'; L(th.outputs[0], df.inputs[0]); L(d2.outputs[0], df.inputs[1])
    mask = N('ShaderNodeMapRange'); mask.inputs['From Min'].default_value = 0.0; mask.inputs['From Max'].default_value = 0.03; L(df.outputs[0], mask.inputs['Value'])
    deep = N('ShaderNodeMapRange'); deep.inputs['From Min'].default_value = 0.12; deep.inputs['From Max'].default_value = 0.18; L(df.outputs[0], deep.inputs['Value'])
    # a little warp so the lines are not ruler-straight
    wz = N('ShaderNodeTexNoise'); wz.inputs['Scale'].default_value = scale * 2.2; wz.inputs['Detail'].default_value = 1.0; L(rs.outputs['Vector'], wz.inputs['Vector'])
    wm = N('ShaderNodeVectorMath'); wm.operation = 'SCALE'; wm.inputs['Scale'].default_value = 0.9; L(wz.outputs['Color'], wm.inputs[0])
    wa = N('ShaderNodeVectorMath'); wa.operation = 'ADD'; L(rs.outputs['Vector'], wa.inputs[0]); L(wm.outputs['Vector'], wa.inputs[1])
    lines = []
    for k, (sc, w) in enumerate(((scale, width), (scale * 2.4, width * 1.6))):
        vo = N('ShaderNodeTexVoronoi'); vo.feature = 'DISTANCE_TO_EDGE'; vo.inputs['Scale'].default_value = sc; L(wa.outputs['Vector'], vo.inputs['Vector'])
        lt = N('ShaderNodeMath'); lt.operation = 'LESS_THAN'; lt.inputs[1].default_value = w; L(vo.outputs['Distance'], lt.inputs[0])
        lines.append(lt)
    fine = N('ShaderNodeMath'); fine.operation = 'MULTIPLY'; L(lines[1].outputs[0], fine.inputs[0]); L(deep.outputs['Result'], fine.inputs[1])
    mxl = N('ShaderNodeMath'); mxl.operation = 'MAXIMUM'; L(lines[0].outputs[0], mxl.inputs[0]); L(fine.outputs[0], mxl.inputs[1])
    line = N('ShaderNodeMath'); line.operation = 'MULTIPLY'; L(mxl.outputs[0], line.inputs[0]); L(mask.outputs['Result'], line.inputs[1])
    # broken shards get a slightly different tone once the crack front has passed
    cell = N('ShaderNodeTexVoronoi'); cell.feature = 'F1'; cell.inputs['Scale'].default_value = scale; L(wa.outputs['Vector'], cell.inputs['Vector'])
    cv = N('ShaderNodeSeparateColor'); L(cell.outputs['Color'], cv.inputs[0])
    sh = N('ShaderNodeMapRange'); sh.inputs['To Min'].default_value = 1.0 - shard; sh.inputs['To Max'].default_value = 1.0 + shard; L(cv.outputs[0], sh.inputs['Value'])
    shm = N('ShaderNodeMix'); shm.data_type = 'RGBA'; shm.blend_type = 'MULTIPLY'; L(mask.outputs['Result'], shm.inputs['Factor']); L(src, shm.inputs['A']); L(sh.outputs['Result'], shm.inputs['B'])
    mx = N('ShaderNodeMix'); mx.data_type = 'RGBA'; mx.inputs['B'].default_value = (*lin(line_hex), 1)
    L(line.outputs[0], mx.inputs['Factor']); L(shm.outputs['Result'], mx.inputs['A']); L(mx.outputs['Result'], b.inputs['Base Color'])
    if estr:
        b.inputs['Emission Color'].default_value = (*lin(line_hex), 1)
        es = N('ShaderNodeMath'); es.operation = 'MULTIPLY'; es.inputs[1].default_value = estr; L(line.outputs[0], es.inputs[0]); L(es.outputs[0], b.inputs['Emission Strength'])
    rg = N('ShaderNodeMix'); rg.data_type = 'FLOAT'; rg.inputs['A'].default_value = b.inputs['Roughness'].default_value; rg.inputs['B'].default_value = 0.9
    L(line.outputs[0], rg.inputs['Factor']); L(rg.outputs['Result'], b.inputs['Roughness'])
    return m


def ground_it(a, floor=0.0):
    """drop / lift the whole body so its lowest point sits on the ground."""
    z = group_min_z(a, [b.name for b in a.data.bones])
    pose_move(a, 'WD_Body', (0, 0, floor - z))


def puff(mb, c, r, seed, mat=0, col=(1, 1, 1), w=None):
    v, f = blob(c, r, sub=2, amp=0.16, freq=1.3, seed=seed)
    mb.add(v, f, mat, col=col, w=w)


def build(root):
    C = coll('WD_WarBoar', root)
    hide = stone_mat('BoarHide', '#5A3A2C', rough=0.82, bump=0.24, scale=0.5, mottle=0.14, ao=True)
    pale = stone_mat('BoarSnout', '#D9967E', rough=0.7, bump=0.14, scale=0.7, mottle=0.08, ao=True)
    belly = stone_mat('BoarBelly', '#8E6A52', rough=0.82, bump=0.2, scale=0.6, mottle=0.1, ao=True)
    iron = metal('BoarIron', '#56617A', rough=0.44, metallic=0.8)
    crack_layer(iron, 'armor_crack', SNOUT_TIP, CRACK_R)
    rim = metal('BoarIronRim', '#E0A93A', rough=0.32)
    crack_layer(rim, 'armor_crack', SNOUT_TIP, CRACK_R, estr=0.8, shard=0.06)
    steel = metal('BoarSteel', '#B4BECF', rough=0.3, metallic=0.9)
    hoof = mat('BoarHoof', '#2E2620', 0.55)
    bristle = stone_mat('BoarBristle', '#2B1D18', rough=0.9, bump=0.2, scale=2.0, mottle=0.1, ao=False)
    leather = stone_mat('BoarLeather', '#6A3F22', rough=0.7, bump=0.3, scale=2.0, mottle=0.12, ao=False)
    eye = mat('BoarEye', '#FFB21E', 0.3, emit='#FFA816', estr=1.6, vcol=False)
    dark = mat('BoarDark', '#1A1512', 0.6, vcol=False)
    white = mat('BoarGlint', '#FFFFFF', 0.3, emit='#FFFFFF', estr=1.0, vcol=False)
    MATS = [hide, pale, iron, rim, steel, hoof, bristle, leather, eye, dark, white, belly]
    HIDE, PALE, IRON, RIM, STEEL, HOOF, BRISTLE, LEATHER, EYE, DARK, WHITE, BELLY = range(12)
    arm = make_arm('WD_WarBoar_Rig', bones_def(), C)
    mb = MB()
    sd = [0]

    def part(v, f, bone, m=HIDE, col=(1, 1, 1), flat=False, fj=0.0, shade=None, to=None):
        sd[0] += 1
        c = rockcol(col, sd[0], scale=0.12, amp=0.12) if m in (HIDE, PALE, BELLY, BRISTLE) else col
        (to or mb).add(v, f, m, col=c, flat=flat, fjit=fj, w=bone, shade=shade)

    def bx(size, c, bone, m=HIDE, col=(1, 1, 1), bevel=None, taper=(1.0, 1.0), rot=None, M=None, segs=3, shade=None, to=None):
        bevel = min(size) * 0.16 if bevel is None else bevel
        v, f = tbox(size, c, bevel, segs, taper, rot)
        if M is not None:
            v = xf(v, M)
        part(v, f, bone, m, col, shade=shade, to=to)

    def rivets(pts, bone, r=0.3, M=None, m=STEEL):
        for p in pts:
            v, f = ico(1)
            v = v * np.array((r, r, r)) + np.array(p, float)
            if M is not None:
                v = xf(v, M)
            mb.add(v, f, m, w=bone)

    def plate(size, c, bone, rot=None, M=None, rimw=0.55, riv=None, taper=(1.0, 1.0), col=(1, 1, 1)):
        """iron plate with a gold rim on its two long edges"""
        bx(size, c, bone, IRON, bevel=min(size) * 0.3, rot=rot, M=M, taper=taper, col=col)

    # ---- trunk: big chest and shoulder hump, back sloping down to a smaller rump
    bx((13.4, 13.4, 12.2), (0, -2.4, 12.6), 'WD_Chest', taper=(0.84, 1.0), shade=(6.5, 13, 0.72))
    bx((10.2, 9.6, 3.2), (0, -3.0, 19.2), 'WD_Chest', taper=(0.7, 0.7), col=(0.9, 0.86, 0.84))            # shoulder hump (top 20.8)
    bx((10.6, 11.0, 2.0), (0, -2.6, 6.5), 'WD_Chest', BELLY)
    bx((12.0, 13.2, 10.4), (0, 8.6, 11.9), 'WD_Hips', taper=(0.84, 0.94), shade=(6.7, 13, 0.72))
    bx((9.8, 11.4, 2.0), (0, 8.4, 6.9), 'WD_Hips', BELLY)
    bx((10.6, 6.6, 10.6), (0, -9.6, 12.6), 'WD_Neck', rot=EU(8, 0, 0))
    # bristle mane: a ridge of chunky dark spikes from the brow to the middle of the back
    for k, (y, z, h, bone) in enumerate(((-12.2, 18.6, 2.6, 'WD_Neck'), (-9.6, 19.9, 3.0, 'WD_Neck'), (-6.6, 21.3, 3.4, 'WD_Chest'), (-3.6, 21.6, 3.6, 'WD_Chest'),
                                         (-0.6, 21.3, 3.2, 'WD_Chest'), (2.4, 19.6, 2.8, 'WD_Chest'), (5.6, 17.9, 2.4, 'WD_Hips'), (8.6, 17.6, 2.0, 'WD_Hips'))):
        bx((1.9, 2.5, h), (0, y, z), bone, BRISTLE, bevel=0.35, taper=(0.45, 0.4), rot=EU(-24, 0, 0))
    # ---- back armour: three overlapping iron plates with gold rims and rivets
    for (y, zz, w, ln, bone, tilt) in ((-3.0, 19.9, 12.6, 8.8, 'WD_Chest', 0), (4.2, 18.6, 12.4, 6.4, 'WD_Chest', -9), (10.4, 17.35, 11.4, 7.0, 'WD_Hips', -3)):
        for s in (-1, 1):
            # each plate is two halves, leaving a slot for the mane
            bx((w / 2 - 1.4, ln, 0.8), (s * (w / 4 + 0.7), y, zz - 0.5), bone, IRON, bevel=0.25, rot=EU(tilt, s * 14, 0))
            bx((0.8, ln + 0.3, 1.0), (s * (w / 2 + 0.05), y, zz - 1.25), bone, RIM, bevel=0.2, rot=EU(tilt, s * 14, 0))
            rivets([(s * (w / 2 - 1.1), y + k * ln / 3.2, zz - 0.5 - 0.0) for k in (-1, 0, 1)], bone, 0.34)
            rivets([(s * 2.3, y + k * ln / 3.2, zz + 0.25) for k in (-1, 1)], bone, 0.3)
    for s in (-1, 1):
        # shoulder plates (pauldrons)
        bx((1.3, 9.2, 8.0), (s * 7.0, -3.6, 14.6), 'WD_Chest', IRON, bevel=0.3, rot=EU(0, -s * 8, 0), taper=(1.0, 0.82))
        bx((1.5, 9.5, 0.9), (s * 7.6, -3.6, 10.8), 'WD_Chest', RIM, bevel=0.2)
        bx((1.5, 0.9, 7.6), (s * 7.15, -8.1, 14.5), 'WD_Chest', RIM, bevel=0.2, rot=EU(0, -s * 8, 0))
        rivets([(s * 7.72 - s * 0.14 * j * 2, -3.2 + k * 2.6, 15.0 + j * 2.2) for k in (-1, 0, 1) for j in (-1, 0, 1)], 'WD_Chest', 0.36)
        # hip plates
        bx((1.1, 9.4, 6.2), (s * 6.3, 9.0, 13.2), 'WD_Hips', IRON, bevel=0.28, rot=EU(0, -s * 7, 0), taper=(1.0, 0.86))
        bx((1.3, 9.7, 0.8), (s * 6.75, 9.0, 10.2), 'WD_Hips', RIM, bevel=0.2)
        rivets([(s * 6.95 - s * 0.12 * j * 2, 9.0 + k * 3.0, 13.4 + j * 1.8) for k in (-1, 0, 1) for j in (-1, 1)], 'WD_Hips', 0.34)
        # girth strap
        bx((0.6, 1.6, 11.6), (s * 6.62, 3.6, 12.4), 'WD_Chest', LEATHER, bevel=0.15, rot=EU(0, -s * 5, 0))
        bx((1.0, 1.8, 1.8), (s * 6.9, 3.6, 12.0), 'WD_Chest', STEEL, bevel=0.25)
    bx((12.6, 1.6, 0.6), (0, 3.6, 6.3), 'WD_Chest', LEATHER, bevel=0.15)
    # rump plate
    bx((7.0, 0.8, 4.6), (0, 15.2, 13.2), 'WD_Hips', IRON, bevel=0.25, rot=EU(-6, 0, 0))
    rivets([(s * 2.7, 15.75, 13.2 + k * 1.5) for s in (-1, 1) for k in (-1, 1)], 'WD_Hips')
    # collar (gorget) with studs
    bx((11.8, 2.6, 1.0), (0, -10.6, 18.3), 'WD_Neck', IRON, bevel=0.25, rot=EU(8, 0, 0))
    for s in (-1, 1):
        bx((1.0, 2.6, 11.2), (s * 5.55, -9.6, 12.8), 'WD_Neck', IRON, bevel=0.25, rot=EU(8, 0, 0))
        rivets([(s * 6.1, -9.6 - 0.14 * k * 2.5, 12.8 + k * 2.5) for k in (-1.5, -0.5, 0.5, 1.5)], 'WD_Neck', 0.4)
    bx((8.0, 2.4, 0.9), (0, -8.9, 7.2), 'WD_Neck', LEATHER, bevel=0.2, rot=EU(8, 0, 0))

    # ---- head (built level, then pitched 10 degrees nose-down)
    Hm = HEAD_M
    H = 'WD_Head'
    bx((10.6, 8.8, 9.6), (0, 0, 0), H, M=Hm, bevel=1.3)
    bx((7.0, 8.6, 5.6), (0, -8.2, -1.2), H, M=Hm, bevel=0.9, taper=(0.9, 1.0), col=(0.92, 0.9, 0.9))        # long snout
    bx((7.2, 8.6, 1.9), (0, -7.4, -4.3), H, M=Hm, bevel=0.5, col=(0.7, 0.7, 0.7))                           # lower jaw
    bx((7.7, 0.9, 6.1), (0, -12.25, -1.25), H, IRON, M=Hm, bevel=0.3)                                        # iron snout plate
    bx((7.9, 4.6, 0.8), (0, -9.9, 1.75), H, IRON, M=Hm, bevel=0.25)                                          # iron on top of the snout
    for s in (-1, 1):
        bx((0.8, 4.6, 5.0), (s * 3.65, -9.9, -0.9), H, IRON, M=Hm, bevel=0.25)                               # ... and down its sides
        rivets([(s * 4.1, -9.9 + k * 1.4, -0.9 + j * 1.6) for k in (-1, 1) for j in (-1, 1)], H, 0.28, M=Hm)
    rivets([(s * 3.3, -12.75, -1.25 + k * 2.4) for s in (-1, 1) for k in (-1, 1)], H, 0.32, M=Hm)
    rivets([(s * 2.6, -9.9 + k * 1.4, 2.2) for s in (-1, 1) for k in (-1, 1)], H, 0.28, M=Hm)
    bx((5.2, 0.6, 3.5), (0, -12.75, -1.25), H, PALE, M=Hm, bevel=0.28)                                       # pink snout disc
    for s in (-1, 1):
        bx((1.0, 0.3, 1.5), (s * 1.35, -13.0, -1.1), H, DARK, M=Hm, bevel=0.12)                              # nostrils
        bx((0.3, 3.6, 0.3), (s * 3.56, -8.6, -3.42), H, DARK, M=Hm, bevel=0.05)                              # closed mouth line (sides)
        bx((2.6, 0.5, 1.6), (s * 3.25, -4.25, 2.0), H, DARK, M=Hm, bevel=0.1)                                # deep socket
        bx((4.6, 1.9, 1.5), (s * 3.1, -4.85, 3.45), H, HIDE, M=Hm, bevel=0.3, rot=EU(0, s * 20, 0), col=(0.6, 0.58, 0.58))   # heavy angled brow
        bx((4.4, 1.3, 0.6), (s * 3.15, -5.15, 4.35), H, IRON, M=Hm, bevel=0.15, rot=EU(0, s * 20, 0))        # iron brow plate
        bx((1.5, 5.0, 3.2), (s * 4.6, -4.6, -3.0), H, HIDE, M=Hm, bevel=0.4, col=(0.82, 0.8, 0.8))            # jowls
        bx((2.0, 1.1, 3.4), (s * 4.5, 2.6, 5.9), H, M=Hm, bevel=0.3, rot=EU(-16, s * 22, 0), taper=(0.5, 0.8))  # pointed ear
        bx((1.1, 0.5, 2.0), (s * 4.45, 2.1, 5.7), H, PALE, M=Hm, bevel=0.15, rot=EU(-16, s * 22, 0), taper=(0.5, 0.8), col=(0.8, 0.7, 0.7))
        # iron spear tusks: a bracket strapped to the cheek, a long tapering shaft, a flat spear blade
        bx((2.2, 3.4, 2.8), (s * 5.3, -5.4, -3.0), H, IRON, M=Hm, bevel=0.3)
        bx((2.5, 0.8, 3.1), (s * 5.3, -6.6, -3.0), H, RIM, M=Hm, bevel=0.2)
        rivets([(s * 6.45, -5.0 + k * 1.0, -3.0 + j * 0.8) for k in (-1, 1) for j in (-1, 1)], H, 0.24, M=Hm)
        p0 = Hm @ Vector((s * 5.5, -4.2, -3.0)); p1 = Hm @ Vector((s * 7.3, -19.5, 0.6))
        d = (p1 - p0).normalized()
        pts = [np.array(p0.lerp(p1, t)) for t in np.linspace(0, 1, 6)]
        v, f, _ = tube(pts, np.linspace(0.92, 0.66, 6), segs=6, cap0=True, cap1=False); mb.add(v, f, STEEL, col=(0.6, 0.63, 0.7), w=H)
        for t in (0.45, 0.97):                                                                               # gold binding rings
            c = np.array(p0.lerp(p1, t))
            v, f, _ = tube([c - np.array(d) * 0.35, c + np.array(d) * 0.35], 1.0 - 0.2 * t, segs=6, cap0=True, cap1=True, tip=0.15); mb.add(v, f, RIM, w=H)
        # spear head: a broad four-sided leaf blade with a clear point
        e = np.array(p1); dd = np.array(d)
        bl = [e + dd * t for t in (0.2, 0.5, 1.9, 6.4)]
        v, f, _ = tube(bl, [0.5, 0.75, 1.9, 0.04], segs=4, cap0=True, cap1=True, tip=0.3)
        side = d.cross(Vector((0, 0, 1))).normalized(); up = np.array(side.cross(d).normalized())
        cc = bl[2]; rel = v - cc
        v = cc + rel - np.outer(rel @ up, up) * 0.6
        mb.add(v, f, STEEL, w=H, flat=True, fjit=0.12)
    bx((6.6, 0.4, 0.3), (0, -12.52, -3.42), H, DARK, M=Hm, bevel=0.05)                                       # mouth line (front, under the plate)
    bx((5.0, 0.9, 4.0), (0, -4.5, 2.6), H, IRON, M=Hm, bevel=0.25, taper=(1.25, 1.0))                        # forehead plate
    bx((7.4, 6.2, 0.8), (0, -0.9, 5.0), H, IRON, M=Hm, bevel=0.25)
    bx((1.5, 0.6, 1.5), (0, -5.05, 3.2), H, RIM, M=Hm, bevel=0.25, rot=EU(0, 45, 0))
    rivets([(s * 2.9, -1.0 + k * 2.0, 5.45) for s in (-1, 1) for k in (-1, 1)], H, 0.3, M=Hm)
    bx((1.9, 2.4, 2.4), (0, 2.4, 5.6), H, BRISTLE, M=Hm, bevel=0.35, taper=(0.45, 0.4), rot=EU(-24, 0, 0))   # forelock bristle
    # ---- legs: short and thick, iron greaves on the front, cloven hooves
    for sdn, s in (('L', 1), ('R', -1)):
        bx((4.8, 5.6, 7.4), (s * 5.1, -6.5, 9.2), f'WD_FrontUpper{sdn}', taper=(1.12, 1.15))
        bx((4.0, 4.2, 5.4), (s * 5.2, -6.8, 4.2), f'WD_FrontLower{sdn}', col=(0.9, 0.86, 0.84))
        bx((4.4, 0.8, 4.2), (s * 5.2, -9.0, 4.3), f'WD_FrontLower{sdn}', IRON, bevel=0.2)                    # greave
        bx((4.6, 1.0, 0.8), (s * 5.2, -9.05, 6.3), f'WD_FrontLower{sdn}', RIM, bevel=0.2)
        rivets([(s * 5.2 + k * 1.4, -9.45, 4.3 + j * 1.2) for k in (-1, 1) for j in (-1, 1)], f'WD_FrontLower{sdn}', 0.26)
        bx((5.4, 7.8, 7.4), (s * 4.6, 10.4, 9.6), f'WD_RearUpper{sdn}', taper=(1.08, 1.1))
        bx((3.8, 4.0, 5.4), (s * 4.9, 11.2, 4.2), f'WD_RearLower{sdn}', col=(0.9, 0.86, 0.84))
        for (which, c0) in (('Front', (s * 5.2, -7.1, 1.0)), ('Rear', (s * 4.9, 10.3, 1.0))):
            for t in (-1, 1):                                                                               # cloven: two toes
                bx((2.15, 5.0, 2.0), (c0[0] + t * 1.2, c0[1], c0[2]), f'WD_{which}Hoof{sdn}', HOOF, taper=(0.82, 0.8), bevel=0.3)
    # ---- tail: short, with a curl and a tuft
    pts = spline([(0, 14.9, 14.6), (0, 16.6, 15.6), (0, 18.0, 15.0), (0.5, 18.0, 13.6), (1.0, 16.9, 13.6), (1.2, 17.2, 14.8), (1.3, 18.6, 15.4)], 16)
    v, f, _ = tube(pts, np.linspace(0.62, 0.34, 16), segs=6, cap0=False, cap1=True); part(v, f, 'WD_Tail')
    v, f = blob((1.35, 19.3, 15.8), (0.7, 1.0, 0.8), sub=2, amp=0.12, seed=3); part(v, f, 'WD_Tail', BRISTLE)
    body = mb.obj('WD_WarBoar_Body', MATS, C, arm=arm, sharp=38)
    prop(arm, 'armor_crack', 0.0, 'cracks spreading across the iron armour from the snout: 0 = whole, 1 = cracked all over')
    follow(body, arm, 'armor_crack')

    # ---- eyes (bone-parented to the head, switchable)
    def head_obj(name, fill, mats, hidden=False):
        m2 = MB(); fill(m2)
        o = m2.obj(name, mats, C, sharp=38)
        bone_parent(o, arm, H, Matrix.Identity(4))
        o.hide_render = o.hide_viewport = hidden
        return o

    def eyes_open(m2):
        for s in (-1, 1):
            bx((1.5, 0.3, 0.95), (s * 3.2, -4.52, 1.95), None, 0, M=Hm, bevel=0.08, rot=EU(0, s * 14, 0), to=m2)      # small amber eye
            bx((0.55, 0.2, 0.7), (s * 3.05, -4.68, 1.9), None, 1, M=Hm, bevel=0.05, to=m2)                          # round dark pupil
            bx((0.2, 0.14, 0.2), (s * 3.05 + 0.26, -4.8, 2.15), None, 2, M=Hm, bevel=0.03, to=m2)                    # glint

    def eyes_closed(m2):
        for s in (-1, 1):
            bx((2.5, 0.42, 1.5), (s * 3.25, -4.34, 2.0), None, 0, M=Hm, bevel=0.1, to=m2)                            # lid fills the socket
            for k in (-1, 0, 1):                                                                                    # a sleepy curved line
                bx((0.78, 0.2, 0.26), (s * 3.25 + k * 0.7, -4.6, 1.72 + abs(k) * 0.22), None, 1, M=Hm, bevel=0.04, rot=EU(0, -k * 24, 0), to=m2)

    def eyes_dizzy(m2):
        for s in (-1, 1):
            bx((1.9, 0.3, 1.4), (s * 3.25, -4.5, 2.0), None, 2, M=Hm, bevel=0.1, to=m2)                              # wide white eye
            bx((0.4, 0.2, 0.4), (s * 3.25, -4.68, 2.0), None, 1, M=Hm, bevel=0.05, to=m2)                           # tiny pupil

    eo = head_obj('WD_WarBoar_Eyes_Open', eyes_open, [eye, dark, white])
    ec = head_obj('WD_WarBoar_Eyes_Closed', eyes_closed, [hide, dark], hidden=True)
    ez = head_obj('WD_WarBoar_Eyes_Shocked', eyes_dizzy, [eye, dark, mat('BoarEyeWhite', '#F4F1EA', 0.4, vcol=False)], hidden=True)

    # ---- smoke at the nostrils (two rising strings of chunky puffs) and the snore
    smoke_m = dust_mat('BoarSmoke', '#A9A8B2', power=0.75, base_alpha=1.0, fade=True, emit=0.08)
    snore_m = dust_mat('BoarSnore', '#E4EEF8', power=0.8, base_alpha=1.0, fade=True, emit=0.2)

    def puffs(name, mat_, paths, hidden):
        """separate soft puffs: each path = [(centre, radius, fade)]"""
        m2 = MB(); spans = []
        k = 0
        for path in paths:
            for (c, r, fd) in path:
                v, f = blob(c, (r, r, r * 0.88), sub=3, amp=0.13, freq=1.1, seed=k * 13 + len(name)); k += 1
                g = 0.9 + 0.1 * fd
                m2.add(v, f, 0, col=(g, g, g), shade=(c[2] - r, c[2] + r, 0.82))
                spans.append((len(v), fd))
        o = m2.obj(name, [mat_], C, sharp=80)
        vals = []
        for n, fd in spans:
            vals += [fd] * n
        a_ = o.data.attributes.new('fade', 'FLOAT', 'POINT'); a_.data.foreach_set('value', vals)
        prop(o, 'density', 1.0, 'how thick the puffs are: 0 = gone, 1 = full')
        bone_parent(o, arm, H, Matrix.Identity(4))
        o.hide_render = o.hide_viewport = hidden
        o.visible_shadow = False
        return o

    def smoke_paths(n, push, seed):
        rng = random.Random(seed); out = []
        for i, n0 in enumerate(NOSTRIL):
            s = 1 if i == 0 else -1
            p = np.array(n0) + (s * 0.25, -1.1, 0.0); r = 0.8; path = []
            for k in range(n):
                path.append((tuple(p), r, 1.0 - 0.6 * k / max(n - 1, 1)))
                # out of the nose, then up and back over the snout; every puff bigger and well clear of the last one
                step = r * 2.25
                dirn = np.array((s * (0.45 + 0.12 * k) + rng.uniform(-0.15, 0.15), -push + 0.55 * k * (1 + 0.3 * push), 0.35 + 0.42 * k))
                p = p + dirn / np.linalg.norm(dirn) * step
                r *= 1.3
            out.append(path)
        return out

    sm = puffs('WD_WarBoar_Smoke', smoke_m, smoke_paths(5, 0.9, 1), False)
    sm2 = puffs('WD_WarBoar_Smoke_B', smoke_m, smoke_paths(6, 1.5, 2), True)
    st = np.array(SNOUT_TIP)
    sn = puffs('WD_WarBoar_Snore', snore_m, [[(tuple(np.array(NOSTRIL[0]) + (0.2, -1.5, 0.2)), 1.25, 1.0)],
                                              [(tuple(st + (-0.6, -3.6, 2.6)), 0.95, 0.75), (tuple(st + (0.5, -4.6, 5.0)), 0.7, 0.55), (tuple(st + (1.5, -5.2, 6.9)), 0.48, 0.38)]], True)
    # snore "Z Z Z": plain meshes facing -Y, parented to the rig (not to a bone), placed over the sleeping head by the helper
    zm = mat('BoarSnoreZ', '#FFFFFF', 0.6, emit='#FFFFFF', estr=0.6, vcol=False)
    zo = mat('BoarSnoreZEdge', '#22252E', 0.6, vcol=False)
    zb = MB()
    for k, (sz, x, z) in enumerate(((1.6, 0.0, 0.0), (2.2, 1.9, 2.0), (3.0, 4.4, 4.6))):
        v, f = text_mesh('Z', sz, 0.3); zb.add(v + np.array((x, 0, z)), f, 0, flat=True)
        v, f = text_mesh('Z', sz, 0.2); v = v * np.array((1.14, 1, 1.1)) + np.array((x, 0.22, z)); zb.add(v, f, 1, flat=True)
    zobj = zb.obj('WD_WarBoar_SnoreZ', [zm, zo], C, parent=arm, sharp=30)
    zobj.location = (0, -30, 12); zobj.hide_render = zobj.hide_viewport = True

    # ---- loose armour chips for the moment the armour cracks (hidden; parented to the rig)
    cb = MB(); rng = random.Random(5)
    for k in range(16):
        a = rng.uniform(0, 2 * math.pi); r = rng.uniform(2.5, 8.0)
        c = np.array(SNOUT_TIP) + (math.cos(a) * r, -rng.uniform(0.5, 4.5), math.sin(a) * r * 0.8 + 1.0)
        v, f = crag((rng.uniform(0.5, 1.4), 0.22, rng.uniform(0.5, 1.2)), c, sub=1, amp=0.0, cuts=3, depth=(0.6, 0.9), seed=k, rot=EU(rng.uniform(-70, 70), rng.uniform(0, 180), rng.uniform(0, 180)))
        cb.add(v, f, 0, flat=True, fjit=0.2)
    chips = cb.obj('WD_WarBoar_ArmorChips', [metal('BoarChip', '#7C89A6', rough=0.4, metallic=0.8)], C, parent=arm, sharp=30)
    chips.hide_render = chips.hide_viewport = True

    # ---- sockets (follow the poses)
    def socket(name, bone, loc, size=1.0, kind='SPHERE'):
        e = empty('WD_WarBoar_Socket_' + name, C, kind=kind, size=size)
        bone_parent(e, arm, bone, Matrix.Translation(loc))
        return e
    socket('Snout', H, SNOUT_TIP)
    socket('Eyes', H, tuple(HEAD_M @ Vector((0, -4.6, 2.0))), kind='PLAIN_AXES')
    socket('Back', 'WD_Chest', (0, 3.0, 19.4), kind='ARROWS', size=2.0)
    socket('TuskTipL', H, tuple(HEAD_M @ Vector((7.95, -25.2, 1.9))), size=0.5)
    socket('TuskTipR', H, tuple(HEAD_M @ Vector((-7.95, -25.2, 1.9))), size=0.5)

    import wd_boar_poses
    info = wd_boar_poses.build(arm, body)
    info['shoulder_height'] = 19.0
    info['snout_tip_rest'] = [round(x, 2) for x in SNOUT_TIP]
    return {'boar': info}

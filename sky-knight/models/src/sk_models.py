# MY SWORD WAS TOO BIG FOR THE CHEST (skyknight) - model kit, built at run time in every render process (nothing paid, all procedural).
# Scale: 1 m = 3.3 BU, Cast v2 Hero kid (Remy) = 4.16 BU.
#   chest(state)        giant ornate gold + royal-blue chest on a stone dais: 'closed' (glowing seam), 'open' (beam of light), 'shake'
#   slingshot() bow() stone_fist() handle() blade(kind)   the weapons (kid-sized); blade 'normal' or 'giant' (past the clouds)
#   giant(key, kind)    carved stone knight ~73 BU (as tall as the bell tower), pivot rig + 2-bone IK; giant_pose(...) presets:
#                       guard / awake / stomp / press / kneel; eyes dark or lit (warm gold), dust
#   orb(state)          sky-blue + gold orb over a carved pedestal: 'calm' / 'burst' (a thousand sparks)
#   armor(person) wings(person)   light armor plates + two huge feathered wings of light on a Cast v2 person
#   fx: puff (dust), sparks, rays (sun shafts), cloud deck with a split, bushes
import bpy, bmesh, math, random
from mathutils import Vector, Matrix, Euler, Quaternion

V = Vector
D2R = math.pi / 180
ALL = []          # every object made here (for cleanup)


def srgb(r, g, b):
    def c(v):
        v = v / 255.0
        return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4
    return (c(r), c(g), c(b))


def link(o):
    bpy.context.scene.collection.objects.link(o); ALL.append(o); return o


def empty(name, loc=(0, 0, 0), parent=None, rot=(0, 0, 0), scale=1.0):
    e = bpy.data.objects.new(name, None); link(e); e.empty_display_size = 0.5
    if parent is not None: e.parent = parent
    e.location = loc; e.rotation_euler = tuple(a * D2R for a in rot); e.scale = (scale,) * 3
    return e


def mesh_obj(name, bm, m, parent=None, smooth=False, mats=None):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = smooth
    o = link(bpy.data.objects.new(name, me))
    for mm in (mats or [m]):
        if mm is not None: me.materials.append(mm)
    if parent is not None: o.parent = parent
    return o


def blk(name, size, loc, m, parent=None, rot=(0, 0, 0), bevel=0.0, seg=1, taper=(1.0, 1.0), shear=0.0, smooth=False, jit=0.0, seed=0):
    """a bevelled block (local to parent): size (x, y, z), taper = (x, y) scale of the TOP face, shear = top shifted in -Y (fraction of height)"""
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    rr = random.Random(seed)
    for v in bm.verts:
        x, y, z = v.co
        if z > 0:
            x *= taper[0]; y *= taper[1]; y -= shear
        v.co = V((x * size[0], y * size[1], z * size[2]))
        if jit: v.co += V((rr.uniform(-jit, jit), rr.uniform(-jit, jit), rr.uniform(-jit, jit)))
    o = mesh_obj(name, bm, m, parent, smooth)
    o.location = loc; o.rotation_euler = tuple(a * D2R for a in rot)
    if bevel:
        md = o.modifiers.new('bv', 'BEVEL'); md.width = bevel; md.segments = seg; md.limit_method = 'ANGLE'
        if seg > 1: md.harden_normals = False
        for p in o.data.polygons: p.use_smooth = seg > 1
    return o


def cyl(name, r, h, loc, m, parent=None, rot=(0, 0, 0), seg=24, r2=None, bevel=0.0, smooth=True):
    """cylinder along local Z, centred on loc; r2 = top radius"""
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=r, radius2=r if r2 is None else r2, depth=h)
    o = mesh_obj(name, bm, m, parent, smooth)
    o.location = loc; o.rotation_euler = tuple(a * D2R for a in rot)
    if bevel:
        md = o.modifiers.new('bv', 'BEVEL'); md.width = bevel; md.segments = 2; md.limit_method = 'ANGLE'
    return o


def sph(name, r, loc, m, parent=None, scale=(1, 1, 1), seg=24, rings=12, smooth=True, ico=0):
    bm = bmesh.new()
    if ico: bmesh.ops.create_icosphere(bm, subdivisions=ico, radius=r)
    else: bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=rings, radius=r)
    o = mesh_obj(name, bm, m, parent, smooth); o.location = loc; o.scale = scale; return o


def cone(name, r1, r2, h, loc, m, parent=None, seg=16, rot=(0, 0, 0)):
    """along +Z from loc, base radius r1, tip radius r2"""
    bm = bmesh.new(); bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=r1, radius2=r2, depth=h)
    bmesh.ops.translate(bm, verts=bm.verts, vec=(0, 0, h / 2))
    o = mesh_obj(name, bm, m, parent, True); o.location = loc; o.rotation_euler = tuple(a * D2R for a in rot); return o


def torus(name, R, r, loc, m, parent=None, rot=(0, 0, 0), seg=48, rseg=12, arc=360.0):
    bm = bmesh.new(); vs = []
    n = seg if arc >= 360 else seg + 1
    for i in range(n):
        a = math.radians(arc) * i / seg
        ring = []
        for j in range(rseg):
            b = 2 * math.pi * j / rseg
            p = V((math.cos(a) * (R + r * math.cos(b)), math.sin(a) * (R + r * math.cos(b)), r * math.sin(b)))
            ring.append(bm.verts.new(p))
        vs.append(ring)
    for i in range(seg if arc >= 360 else seg):
        a0 = vs[i]; a1 = vs[(i + 1) % n]
        for j in range(rseg):
            bm.faces.new((a0[j], a0[(j + 1) % rseg], a1[(j + 1) % rseg], a1[j]))
    o = mesh_obj(name, bm, m, parent, True); o.location = loc; o.rotation_euler = tuple(x * D2R for x in rot); return o


def gem_mesh(name, r, loc, m, parent=None, rot=(0, 0, 0), facets=8, crown=0.35, table=0.55, pav=0.85, scale=(1, 1, 1)):
    """a cut gem: table on top (+Z), crown, girdle, pointed pavilion"""
    bm = bmesh.new()
    top = [bm.verts.new((r * table * math.cos(2 * math.pi * (i + 0.5) / facets), r * table * math.sin(2 * math.pi * (i + 0.5) / facets), r * crown)) for i in range(facets)]
    gir = [bm.verts.new((r * math.cos(2 * math.pi * i / facets), r * math.sin(2 * math.pi * i / facets), 0)) for i in range(facets)]
    tip = bm.verts.new((0, 0, -r * pav))
    bm.faces.new(top)
    for i in range(facets):
        j = (i + 1) % facets
        bm.faces.new((gir[i], gir[j], top[i]))
        bm.faces.new((top[i], gir[j], top[j]))
        bm.faces.new((gir[j], gir[i], tip))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = mesh_obj(name, bm, m, parent, False); o.location = loc; o.rotation_euler = tuple(a * D2R for a in rot); o.scale = scale; return o


def tube(name, pts, radii, m, parent=None, res=8, bev=6, caps=True):
    cu = bpy.data.curves.new(name, 'CURVE'); cu.dimensions = '3D'; cu.resolution_u = res; cu.bevel_depth = 1.0; cu.bevel_resolution = bev
    try: cu.use_fill_caps = caps
    except Exception: pass
    sp = cu.splines.new('BEZIER'); sp.bezier_points.add(len(pts) - 1)
    for bq, p, r in zip(sp.bezier_points, pts, radii):
        bq.co = p; bq.handle_left_type = 'AUTO'; bq.handle_right_type = 'AUTO'; bq.radius = r
    o = link(bpy.data.objects.new(name, cu)); cu.materials.append(m)
    if parent is not None: o.parent = parent
    return o


def ribbon(name, pts, widths, m, parent=None, normal=None):
    """flat ribbon strip along a polyline (width across `normal` x tangent)"""
    bm = bmesh.new(); L = []; R = []; n = len(pts)
    for i, p in enumerate(pts):
        p = V(p); t = (V(pts[min(i + 1, n - 1)]) - V(pts[max(i - 1, 0)])).normalized()
        nn = V(normal) if normal is not None else V((0, 0, 1))
        s = t.cross(nn)
        if s.length < 1e-4: s = t.cross(V((1, 0, 0)))
        s.normalize(); w = widths[i] / 2
        L.append(bm.verts.new(p + s * w)); R.append(bm.verts.new(p - s * w))
    uv = []
    for i in range(n - 1):
        bm.faces.new((L[i], R[i], R[i + 1], L[i + 1]))
    bm.loops.layers.uv.new('UVMap'); ul = bm.loops.layers.uv['UVMap']
    for fi, f in enumerate(bm.faces):
        for lp in f.loops:
            idx = L.index(lp.vert) if lp.vert in L else R.index(lp.vert)
            lp[ul].uv = (idx / (n - 1), 1.0 if lp.vert in L else 0.0)
    return mesh_obj(name, bm, m, parent, True)


# ====================================================================== materials
MATS = {}


def _new(name):
    m = bpy.data.materials.new(name); m.use_nodes = True; return m, m.node_tree, m.node_tree.nodes['Principled BSDF']


def pmat(name, rgb, rough=0.5, metal=0.0, emit=None, estr=0.0, coat=0.0, alpha=1.0):
    if name in MATS: return MATS[name]
    m, nt, b = _new(name)
    b.inputs['Base Color'].default_value = (*rgb, 1); b.inputs['Roughness'].default_value = rough; b.inputs['Metallic'].default_value = metal
    if emit is not None:
        b.inputs['Emission Color'].default_value = (*emit, 1); b.inputs['Emission Strength'].default_value = estr
    b.inputs['Coat Weight'].default_value = coat
    if alpha < 1: b.inputs['Alpha'].default_value = alpha
    MATS[name] = m; return m


def emit_mat(name, rgb, strength, alpha=None):
    """pure emission (optionally see-through)"""
    if name in MATS: return MATS[name]
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; nt.nodes.clear()
    em = nt.nodes.new('ShaderNodeEmission'); em.inputs[0].default_value = (*rgb, 1); em.inputs[1].default_value = strength
    out = nt.nodes.new('ShaderNodeOutputMaterial')
    if alpha is None: nt.links.new(em.outputs[0], out.inputs[0])
    else:
        tr = nt.nodes.new('ShaderNodeBsdfTransparent'); mx = nt.nodes.new('ShaderNodeMixShader'); mx.inputs[0].default_value = alpha
        nt.links.new(tr.outputs[0], mx.inputs[1]); nt.links.new(em.outputs[0], mx.inputs[2]); nt.links.new(mx.outputs[0], out.inputs[0])
    MATS[name] = m; return m


def glow_shell(name, rgb, strength, power=2.0, alpha=1.0, zfade=None):
    """soft glow volume look on a closed mesh: bright where the surface faces the camera, fading to clear at the silhouette
    (zfade = (z0, z1) in object space: fades out towards z1)"""
    if name in MATS: return MATS[name]
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; nt.nodes.clear(); N = nt.nodes; L = nt.links
    out = N.new('ShaderNodeOutputMaterial')
    lw = N.new('ShaderNodeLayerWeight'); lw.inputs['Blend'].default_value = 0.5
    inv = N.new('ShaderNodeMath'); inv.operation = 'SUBTRACT'; inv.inputs[0].default_value = 1.0; L.new(lw.outputs['Facing'], inv.inputs[1])
    pw = N.new('ShaderNodeMath'); pw.operation = 'POWER'; pw.inputs[1].default_value = power; L.new(inv.outputs[0], pw.inputs[0])
    fac = pw.outputs[0]
    if zfade:
        tc = N.new('ShaderNodeTexCoord'); sx = N.new('ShaderNodeSeparateXYZ'); L.new(tc.outputs['Object'], sx.inputs[0])
        mr = N.new('ShaderNodeMapRange'); mr.inputs['From Min'].default_value = zfade[0]; mr.inputs['From Max'].default_value = zfade[1]
        mr.inputs['To Min'].default_value = 1.0; mr.inputs['To Max'].default_value = 0.0; L.new(sx.outputs['Z'], mr.inputs['Value'])
        mu = N.new('ShaderNodeMath'); mu.operation = 'MULTIPLY'; L.new(fac, mu.inputs[0]); L.new(mr.outputs[0], mu.inputs[1]); fac = mu.outputs[0]
    am = N.new('ShaderNodeMath'); am.operation = 'MULTIPLY'; am.inputs[1].default_value = alpha; L.new(fac, am.inputs[0])
    em = N.new('ShaderNodeEmission'); em.inputs[0].default_value = (*rgb, 1); em.inputs[1].default_value = strength
    tr = N.new('ShaderNodeBsdfTransparent'); mx = N.new('ShaderNodeMixShader')
    L.new(am.outputs[0], mx.inputs[0]); L.new(tr.outputs[0], mx.inputs[1]); L.new(em.outputs[0], mx.inputs[2]); L.new(mx.outputs[0], out.inputs[0])
    MATS[name] = m; return m


def add_glow(name, rgb, strength, power=2.0):
    """additive soft glow on a closed mesh: transparent + emission that fades to nothing at the silhouette (adds light only)"""
    if name in MATS: return MATS[name]
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; nt.nodes.clear(); N = nt.nodes; L = nt.links
    out = N.new('ShaderNodeOutputMaterial'); lw = N.new('ShaderNodeLayerWeight'); lw.inputs['Blend'].default_value = 0.5
    inv = N.new('ShaderNodeMath'); inv.operation = 'SUBTRACT'; inv.inputs[0].default_value = 1.0; L.new(lw.outputs['Facing'], inv.inputs[1])
    pw = N.new('ShaderNodeMath'); pw.operation = 'POWER'; pw.inputs[1].default_value = power; L.new(inv.outputs[0], pw.inputs[0])
    ms = N.new('ShaderNodeMath'); ms.operation = 'MULTIPLY'; ms.inputs[1].default_value = strength; L.new(pw.outputs[0], ms.inputs[0])
    em = N.new('ShaderNodeEmission'); em.inputs[0].default_value = (*rgb, 1); L.new(ms.outputs[0], em.inputs[1])
    tr = N.new('ShaderNodeBsdfTransparent'); ad = N.new('ShaderNodeAddShader')
    L.new(tr.outputs[0], ad.inputs[0]); L.new(em.outputs[0], ad.inputs[1]); L.new(ad.outputs[0], out.inputs[0])
    MATS[name] = m; return m


def gold():
    if 'sk_gold' in MATS: return MATS['sk_gold']
    m, nt, b = _new('sk_gold'); N = nt.nodes; L = nt.links
    b.inputs['Base Color'].default_value = (*srgb(255, 196, 72), 1); b.inputs['Metallic'].default_value = 1.0
    tc = N.new('ShaderNodeTexCoord'); n = N.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = 3.0; L.new(tc.outputs['Object'], n.inputs['Vector'])
    r = N.new('ShaderNodeMapRange'); r.inputs['To Min'].default_value = 0.16; r.inputs['To Max'].default_value = 0.34; L.new(n.outputs['Fac'], r.inputs['Value'])
    L.new(r.outputs[0], b.inputs['Roughness'])
    b.inputs['Emission Color'].default_value = (*srgb(255, 170, 40), 1); b.inputs['Emission Strength'].default_value = 0.12
    MATS['sk_gold'] = m; return m


def gem(color):
    nm = 'sk_gem_' + color
    if nm in MATS: return MATS[nm]
    rgb = {'red': srgb(235, 20, 50), 'blue': srgb(30, 110, 255), 'green': srgb(20, 210, 90), 'purple': srgb(170, 50, 255),
           'cyan': srgb(60, 220, 255), 'amber': srgb(255, 160, 20)}[color]
    m, nt, b = _new(nm)
    b.inputs['Base Color'].default_value = (*rgb, 1); b.inputs['Roughness'].default_value = 0.06; b.inputs['Coat Weight'].default_value = 1.0
    b.inputs['Specular IOR Level'].default_value = 1.0
    b.inputs['Emission Color'].default_value = (*rgb, 1); b.inputs['Emission Strength'].default_value = 1.4
    MATS[nm] = m; return m


def stone(name='sk_stone', c1=(150, 152, 148), c2=(108, 110, 108), moss=0.55, scale=1.0, crack=1.0, paint=None):
    """carved stone: soft colour noise, chisel cracks (voronoi edges), moss on the top faces, per-block tint (object random)"""
    if name in MATS: return MATS[name]
    m, nt, b = _new(name); N = nt.nodes; L = nt.links
    tc = N.new('ShaderNodeTexCoord'); oi = N.new('ShaderNodeObjectInfo'); geo = N.new('ShaderNodeNewGeometry')
    n = N.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = 2.2 * scale; n.inputs['Detail'].default_value = 6.0; n.inputs['Roughness'].default_value = 0.6
    L.new(tc.outputs['Object'], n.inputs['Vector'])
    ramp = N.new('ShaderNodeValToRGB'); ramp.color_ramp.elements[0].position = 0.3; ramp.color_ramp.elements[1].position = 0.72
    ramp.color_ramp.elements[0].color = (*srgb(*c2), 1); ramp.color_ramp.elements[1].color = (*srgb(*c1), 1)
    L.new(n.outputs['Fac'], ramp.inputs['Fac'])
    col = ramp.outputs['Color']
    if paint:   # painted stone (tabard / shield): paint colour, worn through where the noise is high
        pm = N.new('ShaderNodeMix'); pm.data_type = 'RGBA'; pm.blend_type = 'MIX'
        pr = N.new('ShaderNodeMapRange'); pr.inputs['From Min'].default_value = 0.62; pr.inputs['From Max'].default_value = 0.7
        pr.inputs['To Min'].default_value = 1.0; pr.inputs['To Max'].default_value = 0.0; L.new(n.outputs['Fac'], pr.inputs['Value'])
        L.new(pr.outputs[0], pm.inputs['Factor']); L.new(col, pm.inputs[6]); pm.inputs[7].default_value = (*srgb(*paint), 1); col = pm.outputs[2]
    # per-block tint
    hv = N.new('ShaderNodeHueSaturation'); L.new(col, hv.inputs['Color'])
    vr = N.new('ShaderNodeMapRange'); vr.inputs['To Min'].default_value = 0.9; vr.inputs['To Max'].default_value = 1.1; L.new(oi.outputs['Random'], vr.inputs['Value'])
    L.new(vr.outputs[0], hv.inputs['Value']); col = hv.outputs[0]
    # cracks
    vo = N.new('ShaderNodeTexVoronoi'); vo.feature = 'DISTANCE_TO_EDGE'; vo.inputs['Scale'].default_value = 1.3 * scale
    L.new(tc.outputs['Object'], vo.inputs['Vector'])
    cr = N.new('ShaderNodeMapRange'); cr.inputs['From Min'].default_value = 0.0; cr.inputs['From Max'].default_value = 0.035
    cr.inputs['To Min'].default_value = 0.55 if crack else 1.0; cr.inputs['To Max'].default_value = 1.0; L.new(vo.outputs['Distance'], cr.inputs['Value'])
    cm = N.new('ShaderNodeMix'); cm.data_type = 'RGBA'; cm.blend_type = 'MULTIPLY'; cm.inputs['Factor'].default_value = 1.0
    L.new(col, cm.inputs[6]); cmc = N.new('ShaderNodeCombineColor'); L.new(cr.outputs[0], cmc.inputs[0]); L.new(cr.outputs[0], cmc.inputs[1]); L.new(cr.outputs[0], cmc.inputs[2])
    L.new(cmc.outputs[0], cm.inputs[7]); col = cm.outputs[2]
    if moss > 0:
        sz = N.new('ShaderNodeSeparateXYZ'); L.new(geo.outputs['Normal'], sz.inputs[0])
        up = N.new('ShaderNodeMapRange'); up.inputs['From Min'].default_value = 0.35; up.inputs['From Max'].default_value = 0.8; L.new(sz.outputs['Z'], up.inputs['Value'])
        mn = N.new('ShaderNodeTexNoise'); mn.inputs['Scale'].default_value = 3.5 * scale; mn.inputs['Detail'].default_value = 4; L.new(tc.outputs['Object'], mn.inputs['Vector'])
        mr = N.new('ShaderNodeMapRange'); mr.inputs['From Min'].default_value = 0.5 - 0.12 * moss; mr.inputs['From Max'].default_value = 0.56 - 0.12 * moss; L.new(mn.outputs['Fac'], mr.inputs['Value'])
        mu = N.new('ShaderNodeMath'); mu.operation = 'MULTIPLY'; L.new(up.outputs[0], mu.inputs[0]); L.new(mr.outputs[0], mu.inputs[1])
        # a little moss in the cracks on every face too
        cu = N.new('ShaderNodeMapRange'); cu.inputs['From Min'].default_value = 0.0; cu.inputs['From Max'].default_value = 0.02
        cu.inputs['To Min'].default_value = 0.6 * moss; cu.inputs['To Max'].default_value = 0.0; L.new(vo.outputs['Distance'], cu.inputs['Value'])
        mx_ = N.new('ShaderNodeMath'); mx_.operation = 'MAXIMUM'; L.new(mu.outputs[0], mx_.inputs[0]); L.new(cu.outputs[0], mx_.inputs[1])
        mramp = N.new('ShaderNodeValToRGB'); mramp.color_ramp.elements[0].color = (*srgb(70, 120, 40), 1); mramp.color_ramp.elements[1].color = (*srgb(128, 176, 62), 1)
        L.new(mn.outputs['Fac'], mramp.inputs['Fac'])
        mm = N.new('ShaderNodeMix'); mm.data_type = 'RGBA'; L.new(mx_.outputs[0], mm.inputs['Factor']); L.new(col, mm.inputs[6]); L.new(mramp.outputs['Color'], mm.inputs[7]); col = mm.outputs[2]
    L.new(col, b.inputs['Base Color'])
    b.inputs['Roughness'].default_value = 0.88
    bp = N.new('ShaderNodeBump'); bp.inputs['Strength'].default_value = 0.35; bp.inputs['Distance'].default_value = 0.02
    ad = N.new('ShaderNodeMath'); ad.operation = 'ADD'; L.new(n.outputs['Fac'], ad.inputs[0]); L.new(cr.outputs[0], ad.inputs[1])
    L.new(ad.outputs[0], bp.inputs['Height']); L.new(bp.outputs['Normal'], b.inputs['Normal'])
    MATS[name] = m; return m


def wood(name, c1, c2, scale=6.0, rough=0.75):
    if name in MATS: return MATS[name]
    m, nt, b = _new(name); N = nt.nodes; L = nt.links
    tc = N.new('ShaderNodeTexCoord'); w = N.new('ShaderNodeTexWave'); w.wave_type = 'BANDS'; w.bands_direction = 'Z'
    w.inputs['Scale'].default_value = scale; w.inputs['Distortion'].default_value = 6.0; w.inputs['Detail'].default_value = 3
    L.new(tc.outputs['Object'], w.inputs['Vector'])
    r = N.new('ShaderNodeValToRGB'); r.color_ramp.elements[0].color = (*srgb(*c2), 1); r.color_ramp.elements[1].color = (*srgb(*c1), 1)
    L.new(w.outputs['Fac'], r.inputs['Fac']); L.new(r.outputs['Color'], b.inputs['Base Color'])
    b.inputs['Roughness'].default_value = rough
    bp = N.new('ShaderNodeBump'); bp.inputs['Strength'].default_value = 0.2; L.new(w.outputs['Fac'], bp.inputs['Height']); L.new(bp.outputs['Normal'], b.inputs['Normal'])
    MATS[name] = m; return m


def leather(name, rgb, rough=0.6):
    if name in MATS: return MATS[name]
    m, nt, b = _new(name); N = nt.nodes; L = nt.links
    tc = N.new('ShaderNodeTexCoord'); n = N.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = 40; L.new(tc.outputs['Object'], n.inputs['Vector'])
    r = N.new('ShaderNodeValToRGB'); c = srgb(*rgb)
    r.color_ramp.elements[0].color = (*[v * 0.7 for v in c], 1); r.color_ramp.elements[1].color = (*c, 1)
    L.new(n.outputs['Fac'], r.inputs['Fac']); L.new(r.outputs['Color'], b.inputs['Base Color']); b.inputs['Roughness'].default_value = rough
    bp = N.new('ShaderNodeBump'); bp.inputs['Strength'].default_value = 0.25; L.new(n.outputs['Fac'], bp.inputs['Height']); L.new(bp.outputs['Normal'], b.inputs['Normal'])
    MATS[name] = m; return m


def place(o, loc=(0, 0, 0), rot=(0, 0, 0), scale=None):
    o.location = loc; o.rotation_euler = tuple(a * D2R for a in rot)
    if scale is not None: o.scale = (scale,) * 3 if isinstance(scale, (int, float)) else scale
    return o


def hide_tree(root, hidden=True):
    for o in [root] + list(root.children_recursive): o.hide_render = hidden; o.hide_viewport = hidden


# ====================================================================== 1. THE GOLDEN CHEST (ornate, mostly gold)
TEX = '/tmp/claude-0/tv/skyknight/build/models/tex/'


def gold_relief(name, img, bump=1.0, dist=0.05):
    """chased gold: bright polished raised scrollwork (white in the height map) on a darker, matte, punched ground"""
    if name in MATS: return MATS[name]
    m, nt, b = _new(name); N = nt.nodes; L = nt.links
    uv = N.new('ShaderNodeUVMap')
    t = N.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(TEX + img); t.image.colorspace_settings.name = 'Non-Color'
    t.interpolation = 'Cubic'; t.extension = 'REPEAT'; L.new(uv.outputs[0], t.inputs['Vector'])
    h = N.new('ShaderNodeMapRange'); h.inputs['From Min'].default_value = 0.12; h.inputs['From Max'].default_value = 0.62; L.new(t.outputs['Color'], h.inputs['Value'])
    col = N.new('ShaderNodeMix'); col.data_type = 'RGBA'; L.new(h.outputs[0], col.inputs['Factor'])
    col.inputs[6].default_value = (*srgb(204, 134, 38), 1); col.inputs[7].default_value = (*srgb(255, 208, 92), 1)
    L.new(col.outputs[2], b.inputs['Base Color'])
    rg = N.new('ShaderNodeMapRange'); rg.inputs['To Min'].default_value = 0.34; rg.inputs['To Max'].default_value = 0.13; L.new(h.outputs[0], rg.inputs['Value'])
    L.new(rg.outputs[0], b.inputs['Roughness'])
    b.inputs['Metallic'].default_value = 1.0
    # punched (matted) ground: fine noise only where the relief is low
    tc = N.new('ShaderNodeTexCoord'); nz = N.new('ShaderNodeTexNoise'); nz.inputs['Scale'].default_value = 60.0; L.new(tc.outputs['Object'], nz.inputs['Vector'])
    gm = N.new('ShaderNodeMath'); gm.operation = 'MULTIPLY'; L.new(nz.outputs['Fac'], gm.inputs[0])
    inv = N.new('ShaderNodeMath'); inv.operation = 'SUBTRACT'; inv.inputs[0].default_value = 1.0; L.new(h.outputs[0], inv.inputs[1]); L.new(inv.outputs[0], gm.inputs[1])
    gm2 = N.new('ShaderNodeMath'); gm2.operation = 'MULTIPLY'; gm2.inputs[1].default_value = 0.08; L.new(gm.outputs[0], gm2.inputs[0])
    ht = N.new('ShaderNodeMath'); ht.operation = 'ADD'; L.new(t.outputs['Color'], ht.inputs[0]); L.new(gm2.outputs[0], ht.inputs[1])
    bp = N.new('ShaderNodeBump'); bp.inputs['Strength'].default_value = bump; bp.inputs['Distance'].default_value = dist
    L.new(ht.outputs[0], bp.inputs['Height']); L.new(bp.outputs['Normal'], b.inputs['Normal'])
    em = N.new('ShaderNodeMath'); em.operation = 'MULTIPLY'; em.inputs[1].default_value = 0.14; L.new(h.outputs[0], em.inputs[0])
    b.inputs['Emission Color'].default_value = (*srgb(255, 170, 40), 1); L.new(em.outputs[0], b.inputs['Emission Strength'])
    MATS[name] = m; return m


def antique():
    return pmat('sk_gold_antique', srgb(168, 112, 34), 0.38, metal=1.0)


def velvet(name='sk_velvet', rgb=(128, 14, 30)):
    if name in MATS: return MATS[name]
    m, nt, b = _new(name)
    b.inputs['Base Color'].default_value = (*srgb(*rgb), 1); b.inputs['Roughness'].default_value = 0.85
    b.inputs['Sheen Weight'].default_value = 1.0; b.inputs['Sheen Tint'].default_value = (*srgb(255, 120, 140), 1)
    MATS[name] = m; return m


def _box_uv(bm, size, su, sv, strip=False):
    ul = bm.loops.layers.uv.new('UVMap')
    for f in bm.faces:
        n = f.normal
        for lp in f.loops:
            x, y, z = lp.vert.co
            if abs(n.z) > 0.7: u, v = x / su, y / sv
            elif abs(n.x) > abs(n.y): u, v = y / su, z / sv
            else: u, v = x / su, z / sv
            if strip and abs(n.z) <= 0.7: v = (z + size[2] / 2) / size[2]
            lp[ul].uv = (u, v)


def rbox(name, size, loc, m, parent=None, bevel=0.0, seg=3, su=2.0, sv=2.0, strip=False, taper=(1.0, 1.0)):
    """a bevelled block with box-projected UVs (for the relief materials)"""
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        x, y, z = v.co
        if z > 0: x *= taper[0]; y *= taper[1]
        v.co = V((x * size[0], y * size[1], z * size[2]))
    bm.normal_update(); _box_uv(bm, size, su, sv, strip)
    o = mesh_obj(name, bm, m, parent, False); o.location = loc
    if bevel:
        md = o.modifiers.new('bv', 'BEVEL'); md.width = bevel; md.segments = seg; md.limit_method = 'ANGLE'
        for p in o.data.polygons: p.use_smooth = True
    return o


def rpanel(name, w, h, loc, rz, m, parent, portrait=False):
    """flat relief panel (faces -Y before the turn rz), UV 0..1 over the panel"""
    bm = bmesh.new(); ul = bm.loops.layers.uv.new('UVMap')
    vs = [bm.verts.new((x * w / 2, 0, z * h / 2)) for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    f = bm.faces.new(vs)
    for lp in f.loops:
        x, _, z = lp.vert.co; u, v = x / w + 0.5, z / h + 0.5
        lp[ul].uv = (v, 1 - u) if portrait else (u, v)
    bm.normal_update()
    if f.normal.y > 0: f.normal_flip()
    o = mesh_obj(name, bm, m, parent, False); o.location = loc; o.rotation_euler = (0, 0, math.radians(rz))
    return o


def frame(name, w, h, loc, rz, m, parent, t=0.16, d=0.14):
    """a raised rounded moulding round a panel"""
    out = []
    c, s_ = math.cos(math.radians(rz)), math.sin(math.radians(rz))
    for (dx, dz, sx, sz) in ((0, h / 2, w + t, t), (0, -h / 2, w + t, t), (-w / 2, 0, t, h + t), (w / 2, 0, t, h + t)):
        lx, ly = dx * c, dx * s_
        o = blk(name, (sx, d, sz), (loc[0] + lx, loc[1] + ly, loc[2] + dz), m, parent, rot=(0, 0, rz), bevel=min(t, d) * 0.45, seg=3)
        out.append(o)
    return out


def bezel_gem(name, color, r, loc, rot, parent, ring=None):
    """a faceted gem in a gold bezel (a raised ring) with four claw prongs; rot points the table (+Z) outward"""
    e = empty(name, loc, parent, rot=rot)
    gem_mesh(name + '_g', r, (0, 0, 0.18 * r), gem(color), e, pav=0.7)
    torus(name + '_bz', r * 1.02, r * 0.16, (0, 0, 0.05 * r), gold(), e, seg=24, rseg=8)
    cyl(name + '_cup', r * 1.1, r * 0.5, (0, 0, -0.25 * r), antique(), e, seg=16)
    for k in range(4):
        a = math.pi / 4 + k * math.pi / 2
        sph(name + '_pr', r * 0.13, (math.cos(a) * r * 0.98, math.sin(a) * r * 0.98, r * 0.3), gold(), e, seg=8, rings=6)
    return e


def chest(state='closed', name='chest'):
    """centre of Town Square. Root at ground centre, the front faces -Y. Stone dais 1.8 BU; chest 9.6 x 6.4, ~9.7 BU tall on lion-paw feet.
    Polished gold with chased scrollwork panels, raised mouldings, corner posts, a sunburst round the lock plate (keyhole, amethyst
    centrepiece), rows of gems in bezels, rivets, ring handles, a domed lid with raised bands, a crest, a glowing seam. returns dict"""
    G = gold(); GR = gold_relief('sk_gold_relief', 'filigree.png', bump=1.1, dist=0.06); GS = gold_relief('sk_gold_strip', 'filigree_strip.png', bump=0.9, dist=0.05)
    AG = antique(); VEL = velvet(); ENA = pmat('sk_enamel_blue', srgb(18, 46, 150), 0.25, coat=1.0)
    dark = pmat('sk_keyhole', srgb(16, 10, 6), 0.9)
    stn = stone('sk_dais', (196, 188, 172), (150, 142, 128), moss=0.15, scale=1.4, crack=0.6)
    root = empty(name)
    R = {'root': root, 'state': state}
    cyl(name + '_dais0', 10.5, 0.9, (0, 0, 0.45), stn, root, seg=8, bevel=0.12, smooth=False)
    cyl(name + '_dais1', 8.4, 0.9, (0, 0, 1.35), stn, root, seg=8, bevel=0.12, smooth=False)
    torus(name + '_inlay', 8.0, 0.09, (0, 0, 1.8), G, root, rot=(0, 0, 22.5), seg=8, rseg=6)
    body = empty(name + '_body', (0, 0, 1.8), root)
    R['body'] = body
    W, D, H = 9.6, 6.4, 5.6
    Z0 = 0.95                      # bottom of the case (the paws below)
    RIV = []                       # rivet points (location, outward normal)
    # ---- case: antique core, rim walls round the open top, velvet floor, inner glow
    rbox(name + '_core', (W - 0.5, D - 0.5, H - 0.7 - Z0), (0, 0, (Z0 + H - 0.7) / 2), AG, body)
    for sx, sy, w_, d_ in ((0, -1, W - 0.5, 0.4), (0, 1, W - 0.5, 0.4), (-1, 0, 0.4, D - 0.5), (1, 0, 0.4, D - 0.5)):
        rbox(name + '_wall', (w_, d_, 0.75), (sx * (W - 0.9) / 2, sy * (D - 0.9) / 2, H - 0.375), G, body, bevel=0.04, seg=2)
    blk(name + '_inner', (W - 1.2, D - 1.2, 0.08), (0, 0, H - 0.66), VEL, body)
    glow = blk(name + '_innerglow', (W - 1.4, D - 1.4, 0.06), (0, 0, H - 0.6), emit_mat('sk_innerglow', srgb(255, 236, 170), 40.0), body)
    glow.visible_shadow = False; R['glow'] = glow
    # ---- plinth (stepped mouldings) and the top band (running scroll)
    rbox(name + '_plinth0', (W + 0.5, D + 0.5, 0.34), (0, 0, Z0 + 0.17), G, body, bevel=0.12, seg=3)
    rbox(name + '_plinth1', (W + 0.28, D + 0.28, 0.42), (0, 0, Z0 + 0.55), GS, body, bevel=0.06, seg=2, su=2.4, strip=True)
    rbox(name + '_plinth2', (W + 0.36, D + 0.36, 0.16), (0, 0, Z0 + 0.82), G, body, bevel=0.07, seg=3)
    rbox(name + '_band', (W + 0.26, D + 0.26, 0.5), (0, 0, H - 0.44), GS, body, bevel=0.06, seg=2, su=2.4, strip=True)
    rbox(name + '_bandlip', (W + 0.4, D + 0.4, 0.16), (0, 0, H - 0.1), G, body, bevel=0.07, seg=3)
    rbox(name + '_bandlip2', (W + 0.34, D + 0.34, 0.14), (0, 0, H - 0.76), G, body, bevel=0.06, seg=3)
    PZ0, PZ1 = Z0 + 0.95, H - 0.87             # panel field
    PH = PZ1 - PZ0; PZ = (PZ0 + PZ1) / 2
    # ---- corner posts with capitals, bases and a gem each
    for sx in (-1, 1):
        for sy in (-1, 1):
            px, py = sx * (W / 2 - 0.42), sy * (D / 2 - 0.42)
            rbox(name + '_post', (0.95, 0.95, H - Z0 - 0.2), (px, py, (Z0 + H) / 2 - 0.1), G, body, bevel=0.14, seg=3)
            rbox(name + '_cap', (1.22, 1.22, 0.36), (px, py, H - 0.95), G, body, bevel=0.1, seg=3, taper=(1.1, 1.1))
            rbox(name + '_base', (1.22, 1.22, 0.3), (px, py, Z0 + 1.0), G, body, bevel=0.1, seg=3)
            for (nx, ny) in ((sx, 0), (0, sy)):
                gx, gy = px + nx * 0.5, py + ny * 0.5
                o = empty(name + '_pg', (gx + nx * 0.02, gy + ny * 0.02, PZ + 0.25), body)
                o.rotation_euler = V((0, 0, 1)).rotation_difference(V((nx, ny, 0))).to_euler()
                bezel_gem(name + '_pgem', ('red', 'blue', 'green')[(sx + sy + 2 + abs(nx)) % 3], 0.24, (0, 0, 0), (0, 0, 0), o)
                for k in range(5):
                    z = PZ0 + 0.15 + k * PH / 4.6
                    if abs(z - (PZ + 0.25)) < 0.45: continue
                    RIV.append((V((gx + nx * 0.01, gy + ny * 0.01, z)), V((nx, ny, 0))))
            # lion-paw foot (faces out along the corner diagonal)
            pe = empty(name + '_paw', (px, py, 0), body); pe.rotation_euler = (0, 0, math.atan2(sy, sx) - math.pi / 2 + math.pi / 2)
            cyl(name + '_ankle', 0.5, 0.55, (0, 0, Z0 - 0.25), G, pe, seg=24, r2=0.66, bevel=0.05)
            sph(name + '_pad', 0.56, (0.12, 0, 0.38), G, pe, scale=(1.15, 1.0, 0.72), seg=24, rings=12)
            for k in range(4):
                a = math.radians(-48 + k * 32)
                tx, ty = 0.12 + math.cos(a) * 0.62, math.sin(a) * 0.62
                sph(name + '_toe', 0.2, (tx, ty, 0.2), G, pe, scale=(1.35, 0.95, 0.9), seg=16, rings=8).rotation_euler = (0, 0, a)
                c_ = cone(name + '_claw', 0.075, 0.0, 0.26, (tx + math.cos(a) * 0.22, ty + math.sin(a) * 0.22, 0.1), AG, pe, seg=8)
                c_.rotation_euler = (0, math.radians(110), a)
            tube(name + '_curl', [(0.4, 0, 0.75), (0.75, 0, 1.05), (0.62, 0, 1.4), (0.42, 0, 1.25)], [0.12, 0.1, 0.08, 0.06], G, pe)
    # ---- straps (front and back) with rivets and gems
    SX = 2.2
    for x in (-SX, SX):
        rbox(name + '_strap', (0.62, D + 0.12, PH + 0.1), (x, 0, PZ), G, body, bevel=0.1, seg=3)
        for sy in (-1, 1):
            for k in range(6):
                z = PZ0 + 0.22 + k * (PH - 0.44) / 5
                if k in (2, 3): continue
                RIV.append((V((x, sy * (D / 2 + 0.06), z)), V((0, sy, 0))))
            o = empty(name + '_sg', (x, sy * (D / 2 + 0.08), PZ), body); o.rotation_euler = V((0, 0, 1)).rotation_difference(V((0, sy, 0))).to_euler()
            bezel_gem(name + '_sgem', 'green' if x < 0 else 'blue', 0.26, (0, 0, 0), (0, 0, 0), o)
    # ---- relief panels with raised mouldings
    FR = -D / 2 + 0.24 - 0.01      # front face plane (y) of the panels
    for sy, rz in ((-1, 0), (1, 180)):
        y = sy * (D / 2 - 0.24 + 0.01)
        cw = 2 * SX - 0.62 - 0.1; sw = (W / 2 - 0.9) - (SX + 0.31) - 0.05
        for x, w_, port in ((0, cw, False), (-(SX + 0.31 + sw / 2 + 0.02), sw, True), ((SX + 0.31 + sw / 2 + 0.02), sw, True)):
            rpanel(name + '_panel', w_, PH, (x, y, PZ), rz, GR, body, portrait=port)
            frame(name + '_frame', w_ - 0.08, PH - 0.08, (x, y + sy * 0.03, PZ), rz, G, body, t=0.17, d=0.16)
    for sx, rz in ((-1, -90), (1, 90)):
        x = sx * (W / 2 - 0.24 + 0.01); w_ = D - 1.9
        rpanel(name + '_spanel', w_, PH, (x, 0, PZ), rz, GR, body)
        frame(name + '_sframe', w_ - 0.08, PH - 0.08, (x + sx * 0.03, 0, PZ), rz, G, body, t=0.17, d=0.16)
        # ring handle: rosette boss with an enamel ring and a sapphire, a heavy gold ring hanging below
        be = empty(name + '_boss', (sx * (W / 2 - 0.12), 0, PZ + 0.85), body); be.rotation_euler = (0, math.radians(90 * sx), 0)
        cyl(name + '_bossd', 0.62, 0.2, (0, 0, 0.1), G, be, seg=24, bevel=0.06)
        torus(name + '_bossr', 0.5, 0.07, (0, 0, 0.22), ENA, be, seg=32, rseg=8)
        for k in range(8):
            a = 2 * math.pi * k / 8
            sph(name + '_bpet', 0.13, (math.cos(a) * 0.36, math.sin(a) * 0.36, 0.24), G, be, scale=(1, 1, 0.6), seg=10, rings=6)
        bezel_gem(name + '_bgem', 'blue', 0.22, (0, 0, 0.3), (0, 0, 0), be)
        ring = torus(name + '_ring', 0.78, 0.13, (sx * (W / 2 + 0.16), 0, PZ + 0.1), G, body, rot=(90, 0, 90), seg=40, rseg=12)
    # ---- the front: sunburst medallion round the ornate lock plate (keyhole), amethyst centrepiece
    fy = -D / 2 - 0.02
    me = empty(name + '_sun', (0, fy - 0.12, PZ + 0.1), body)    # local +Z points out of the front (-Y)
    me.rotation_euler = V((0, 0, 1)).rotation_difference(V((0, -1, 0))).to_euler()
    cyl(name + '_sund', 1.45, 0.22, (0, 0, 0.0), GR, me, seg=48, bevel=0.06)
    torus(name + '_sunr', 1.5, 0.11, (0, 0, 0.1), G, me, seg=64, rseg=10)
    torus(name + '_sunr2', 1.12, 0.06, (0, 0, 0.14), G, me, seg=64, rseg=8)
    for k in range(24):
        a = 2 * math.pi * k / 24; L_ = 0.85 if k % 2 == 0 else 0.55
        bm = bmesh.new()
        r0, r1, hw = 1.45, 1.45 + L_, 0.2 if k % 2 == 0 else 0.15
        b0 = [bm.verts.new(p_) for p_ in ((r0 - 0.1, -hw, 0.0), (r1, 0, 0.0), (r0 - 0.1, hw, 0.0))]
        t0 = [bm.verts.new(p_) for p_ in ((r0 - 0.1, -hw * 0.6, 0.15), (r1 - 0.04, 0, 0.04), (r0 - 0.1, hw * 0.6, 0.15))]
        bm.faces.new(b0); bm.faces.new(t0)
        for i in range(3): bm.faces.new((b0[i], b0[(i + 1) % 3], t0[(i + 1) % 3], t0[i]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        o = mesh_obj(name + '_ray', bm, G, me, False); o.rotation_euler = (0, 0, a)
    for k in range(12):                       # ring of small gems round the medallion
        a = 2 * math.pi * (k + 0.5) / 12
        bezel_gem(name + '_mg', ('red', 'blue', 'green')[k % 3], 0.13, (math.cos(a) * 1.3, math.sin(a) * 1.3, 0.16), (0, 0, 0), me)
    # lock plate: scalloped shield with a keyhole, the amethyst above it
    lk = empty(name + '_lock', (0, 0, 0.16), me)
    bm = bmesh.new(); prof = []
    for i in range(41):
        t = i / 40; ang = math.pi * 2 * t
        x = math.sin(ang); yv = math.cos(ang)
        r_ = 1.0 + 0.08 * math.cos(6 * ang)
        prof.append((x * 0.78 * r_, (yv * 0.95 - (0.35 if yv < 0 else 0) * (-yv)) * r_))
    vs0 = [bm.verts.new((x, y, 0)) for x, y in prof[:-1]]; vs1 = [bm.verts.new((x * 0.92, y * 0.92, 0.18)) for x, y in prof[:-1]]
    n_ = len(vs0)
    for i in range(n_): bm.faces.new((vs0[i], vs0[(i + 1) % n_], vs1[(i + 1) % n_], vs1[i]))
    bm.faces.new(vs1); bm.faces.new(list(reversed(vs0)))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    lp_ = mesh_obj(name + '_lockplate', bm, G, lk, True)
    md = lp_.modifiers.new('bv', 'BEVEL'); md.width = 0.05; md.segments = 2; md.limit_method = 'ANGLE'
    torus(name + '_lockrim', 1.0, 0.05, (0, -0.15, 0.2), AG, lk, seg=48, rseg=6).scale = (0.7, 1.0, 1.0)
    cyl(name + '_kh0', 0.16, 0.08, (0, -0.42, 0.2), dark, lk, seg=20)
    blk(name + '_kh1', (0.16, 0.42, 0.08), (0, -0.66, 0.2), dark, lk, taper=(1.0, 1.0))
    torus(name + '_khr', 0.2, 0.04, (0, -0.42, 0.24), G, lk, seg=24, rseg=6)
    bezel_gem(name + '_amethyst', 'purple', 0.42, (0, 0.32, 0.22), (0, 0, 0), lk)
    for k in range(6):
        a = math.radians(30 + k * 24)
        sph(name + '_lriv', 0.06, (math.cos(a) * 0.62, math.sin(a) * 0.55 - 0.05, 0.2), G, lk, seg=8, rings=6)
    # ---- gem rows in bezels (top band front + back, plinth front) and enamel lozenges
    for sy in (-1, 1):
        for i, x in enumerate((-3.5, -2.9, -1.4, -0.75, 0.75, 1.4, 2.9, 3.5)):
            o = empty(name + '_bg', (x, sy * (D / 2 + 0.14), H - 0.44), body); o.rotation_euler = V((0, 0, 1)).rotation_difference(V((0, sy, 0))).to_euler()
            bezel_gem(name + '_rowgem', ('red', 'blue', 'green')[i % 3], 0.16, (0, 0, 0), (0, 0, 0), o)
        for i, x in enumerate([-3.6 + k * 0.9 for k in range(9)]):
            o = empty(name + '_pl', (x, sy * (D / 2 + 0.15), Z0 + 0.55), body); o.rotation_euler = V((0, 0, 1)).rotation_difference(V((0, sy, 0))).to_euler()
            if i % 2 == 0: bezel_gem(name + '_plgem', ('red', 'green', 'blue')[(i // 2) % 3], 0.12, (0, 0, 0), (0, 0, 0), o)
            else: blk(name + '_loz', (0.22, 0.22, 0.06), (0, 0, 0.02), ENA, o, rot=(0, 0, 45), bevel=0.02)
    for sx in (-1, 1):
        for i, y in enumerate((-1.9, -1.3, 1.3, 1.9)):
            o = empty(name + '_bgs', (sx * (W / 2 + 0.14), y, H - 0.44), body); o.rotation_euler = V((0, 0, 1)).rotation_difference(V((sx, 0, 0))).to_euler()
            bezel_gem(name + '_sidegem', ('blue', 'red')[i % 2], 0.16, (0, 0, 0), (0, 0, 0), o)
    # rivet rows along the band lips
    for sy in (-1, 1):
        for k in range(25):
            x = -W / 2 + 0.3 + k * (W - 0.6) / 24
            RIV.append((V((x, sy * (D / 2 + 0.2), H - 0.1)), V((0, sy, 0))))
            RIV.append((V((x, sy * (D / 2 + 0.17), H - 0.76)), V((0, sy, 0))))
    # ---- glowing seam under the lid
    seam_m = emit_mat('sk_seam', srgb(255, 214, 120), 18.0)
    seam = blk(name + '_seam', (W - 0.5, D - 0.5, 0.36), (0, 0, H - 0.02), seam_m, body)
    seam.visible_shadow = False
    R['seam'] = seam
    # ---- lid: domed barrel with chased relief, raised bands with rivets + gems, a crest, end caps
    hinge = empty(name + '_hinge', (0, D / 2 - 0.2, H + 0.05), body)
    R['lid'] = hinge
    lid = empty(name + '_lidg', (0, -(D / 2 - 0.2), 0), hinge)
    r = D / 2; hz = 0.82
    bm = bmesh.new(); segs = 28; ul = bm.loops.layers.uv.new('UVMap')
    ring0 = []; ring1 = []
    for i in range(segs + 1):
        a = math.pi * i / segs
        y, z = -math.cos(a) * r, math.sin(a) * r * hz
        ring0.append(bm.verts.new((-(W - 0.3) / 2, y, z))); ring1.append(bm.verts.new(((W - 0.3) / 2, y, z)))
    for i in range(segs):
        f = bm.faces.new((ring0[i], ring0[i + 1], ring1[i + 1], ring1[i]))
        for lp in f.loops:
            j = (ring0 + ring1).index(lp.vert) % (segs + 1)
            lp[ul].uv = (lp.vert.co.x / 2.9 + 0.5, j / segs * 2.6)
    for ring in (ring0, ring1):
        f = bm.faces.new(list(reversed(ring)) if ring is ring0 else ring)
        for lp in f.loops: lp[ul].uv = (lp.vert.co.y / (2 * r) + 0.5, lp.vert.co.z / (r * hz) * 0.9 + 0.05)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    lo = mesh_obj(name + '_lidshell', bm, GR, lid, True)
    sd = lo.modifiers.new('bv', 'BEVEL'); sd.width = 0.06; sd.segments = 2; sd.limit_method = 'ANGLE'
    blk(name + '_lidvelvet', (W - 0.6, D - 0.6, 0.04), (0, 0, 0.03), VEL, lid)
    def lidband(x, w, grow, m, gems=True):
        bm = bmesh.new(); r0 = []; r1 = []
        for i in range(segs + 1):
            a_ = math.pi * i / segs
            y, z = -math.cos(a_) * (r + grow), math.sin(a_) * (r + grow) * hz + grow * 0.18
            r0.append(bm.verts.new((x - w / 2, y, z))); r1.append(bm.verts.new((x + w / 2, y, z)))
        for i in range(segs): bm.faces.new((r0[i], r0[i + 1], r1[i + 1], r1[i]))
        bm.faces.new(list(reversed(r0))); bm.faces.new(r1)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=0.22)
        o = mesh_obj(name + '_lidband', bm, m, lid, True)
        md = o.modifiers.new('bv', 'BEVEL'); md.width = 0.07; md.segments = 3; md.limit_method = 'ANGLE'
        for i in range(2, segs - 1, 2):                 # rivets along both edges of the band
            a_ = math.pi * i / segs
            y, z = -math.cos(a_) * (r + grow + 0.04), math.sin(a_) * (r + grow + 0.04) * hz + grow * 0.18
            n_ = V((0, -math.cos(a_), math.sin(a_) * hz)).normalized()
            for dx in (-w / 2 + 0.12, w / 2 - 0.12): RIV.append((lid, V((x + dx, y, z)), n_))
        if gems:
            for i, a_ in enumerate((0.3, 0.5, 0.7)):
                a_ = math.pi * a_
                y, z = -math.cos(a_) * (r + grow + 0.06), math.sin(a_) * (r + grow + 0.06) * hz + grow * 0.18
                o2 = empty(name + '_lbg', (x, y, z), lid); o2.rotation_euler = V((0, 0, 1)).rotation_difference(V((0, -math.cos(a_), math.sin(a_) * hz)).normalized()).to_euler()
                bezel_gem(name + '_lidgem', ('red', 'blue', 'green')[(i + int(x)) % 3], 0.2, (0, 0, 0), (0, 0, 0), o2)
        return o
    for x in (-(W / 2) + 0.38, W / 2 - 0.38): lidband(x, 0.85, 0.12, G, gems=False)
    for x in (-SX, SX): lidband(x, 0.66, 0.1, G)
    rbox(name + '_lidrim', (W + 0.3, D + 0.3, 0.42), (0, 0, 0.16), GS, lid, bevel=0.06, seg=2, su=2.4, strip=True)
    rbox(name + '_lidrim2', (W + 0.4, D + 0.4, 0.14), (0, 0, -0.02), G, lid, bevel=0.06, seg=3)
    for k in range(25):
        x = -W / 2 + 0.3 + k * (W - 0.6) / 24
        RIV.append((lid, V((x, -(D / 2 + 0.2), -0.02)), V((0, -1, 0))))
    # crest on the ridge: a gold crown with a sapphire, flanked by scrolls
    cr = empty(name + '_crest', (0, 0, r * hz + 0.05), lid)
    rbox(name + '_crestb', (2.2, 0.8, 0.34), (0, 0, 0.12), G, cr, bevel=0.1, seg=3)
    for k in range(5):
        x = -0.85 + k * 0.425; hgt = 0.75 if k == 2 else (0.55 if k in (1, 3) else 0.42)
        cone(name + '_cpt', 0.16, 0.05, hgt, (x, 0, 0.25), G, cr, seg=8)
        sph(name + '_cball', 0.1, (x, 0, 0.27 + hgt), G, cr, seg=12, rings=8)
    o3 = empty(name + '_cg', (0, -0.42, 0.3), cr); o3.rotation_euler = (math.radians(90), 0, 0)
    bezel_gem(name + '_crestgem', 'blue', 0.3, (0, 0, 0), (0, 0, 0), o3)
    for sx in (-1, 1):
        tube(name + '_cscroll', [(sx * 1.1, 0, 0.15), (sx * 1.6, 0, 0.3), (sx * 1.55, 0, 0.6), (sx * 1.3, 0, 0.5)], [0.1, 0.09, 0.07, 0.05], G, cr)
    # hasp: hangs from the lid front over the top band, a ruby in it
    hp = blk(name + '_hasp', (0.9, 0.22, 1.1), (0, -(r + 0.24), -0.3), G, lid, bevel=0.12, seg=3, taper=(0.7, 1.0))
    o4 = empty(name + '_hg', (0, -(r + 0.37), -0.38), lid); o4.rotation_euler = (math.radians(90), 0, 0)
    bezel_gem(name + '_haspgem', 'red', 0.22, (0, 0, 0), (0, 0, 0), o4)
    # lid front cartouche with an emerald
    a_ = math.pi * 0.32
    y, z = -math.cos(a_) * (r + 0.02), math.sin(a_) * (r + 0.02) * hz
    o5 = empty(name + '_cart', (0, y, z), lid); o5.rotation_euler = V((0, 0, 1)).rotation_difference(V((0, -math.cos(a_), math.sin(a_) * hz)).normalized()).to_euler()
    cyl(name + '_cartd', 0.6, 0.14, (0, 0, 0.02), G, o5, seg=32, bevel=0.04).scale = (1.35, 1.0, 1.0)
    for k in range(10):
        a2 = 2 * math.pi * k / 10
        sph(name + '_cpet', 0.15, (math.cos(a2) * 0.6 * 1.35, math.sin(a2) * 0.6, 0.08), G, o5, scale=(1, 1, 0.55), seg=10, rings=6)
    bezel_gem(name + '_cartgem', 'green', 0.3, (0, 0, 0.1), (0, 0, 0), o5)
    # ---- rivets (one mesh per parent)
    groups = {}
    for it in RIV:
        if len(it) == 3: par, p_, n_ = it
        else: par = body; p_, n_ = it
        groups.setdefault(par, []).append((p_, n_))
    for par, pts in groups.items():
        bm = bmesh.new()
        for p_, n_ in pts:
            M_ = Matrix.Translation(p_) @ V((0, 0, 1)).rotation_difference(V(n_)).to_matrix().to_4x4() @ Matrix.Diagonal((1, 1, 0.6, 1))
            bmesh.ops.create_uvsphere(bm, u_segments=10, v_segments=6, radius=0.075, matrix=M_)
        mesh_obj(name + '_rivets', bm, G, par, True)
    R['W'], R['D'], R['H'] = W, D, H
    chest_state(R, state)
    return R


def chest_state(R, state):
    R['state'] = state
    body, lid = R['body'], R['lid']
    for k in ('beam', 'dust'):
        for o in R.get(k, []):
            try: bpy.data.objects.remove(o, do_unlink=True)
            except Exception: pass
        R[k] = []
    body.rotation_euler = (0, 0, 0); body.location = (0, 0, 1.8)
    if state == 'closed':
        lid.rotation_euler = (math.radians(-2.2), 0, 0); R['glow'].hide_render = True
    elif state == 'open':
        lid.rotation_euler = (math.radians(-112), 0, 0); R['glow'].hide_render = False
        R['beam'] = beam(R['root'], (0, 0, 1.8 + R['H'] - 0.3), r0=R['W'] * 0.36, r1=R['W'] * 0.62, h=150.0)
    elif state == 'shake':
        lid.rotation_euler = (math.radians(-11), math.radians(3), math.radians(-2)); R['glow'].hide_render = False
        body.rotation_euler = (math.radians(-2.5), math.radians(5.5), math.radians(-3)); body.location = (0.25, 0, 2.15)
        R['dust'] = puffs(R['root'], [(sx * 5.2, sy * 3.6, 1.9) for sx in (-1, 1) for sy in (-1, 1)], r=1.3, n=6, seed=4) + \
            chips(R['root'], (0, 0, 2.2), 26, 6.5, seed=3)


def beam(parent, base, r0=3.5, r1=6.0, h=150.0, rgb=None, strength=7.0):
    """a column of light pouring up (soft edges, fades with height) + motes"""
    rgb = rgb or srgb(255, 232, 160)
    out = []
    for i, (rr0, rr1, st, nm, al) in enumerate(((r0, r1, strength * 0.3, 'a', 0.45), (r0 * 0.5, r1 * 0.4, strength * 0.7, 'b', 0.6))):
        o = cyl('beam_' + nm, rr0, h, (base[0], base[1], base[2] + h / 2), glow_shell('sk_beam_' + nm, rgb, st, power=1.8, alpha=al, zfade=(-h / 2, h * 0.1)), parent, seg=40, r2=rr1)
        o.visible_shadow = False; out.append(o)
    rr = random.Random(5)
    bm = bmesh.new()
    for k in range(140):
        z = rr.uniform(0.5, 40) ** 1.0; a = rr.uniform(0, 6.283); rad = rr.uniform(0, r0 + (r1 - r0) * z / h) * 0.9
        c = V((base[0] + math.cos(a) * rad, base[1] + math.sin(a) * rad, base[2] + z)); s = rr.uniform(0.06, 0.18)
        bmesh.ops.create_icosphere(bm, subdivisions=1, radius=s, matrix=Matrix.Translation(c))
    o = mesh_obj('beam_motes', bm, emit_mat('sk_motes', srgb(255, 244, 200), 30.0), parent); o.visible_shadow = False; out.append(o)
    return out


# ====================================================================== effects
def puff_mat(rgb=(214, 196, 164), alpha=0.6, name=None):
    name = name or 'sk_puff_%d_%d_%d_%d' % (*rgb, int(alpha * 100))
    if name in MATS: return MATS[name]
    m, nt, b = _new(name)
    b.inputs['Base Color'].default_value = (*srgb(*rgb), 1); b.inputs['Roughness'].default_value = 1.0; b.inputs['Alpha'].default_value = alpha
    MATS[name] = m; return m


def puffs(parent, centres, r=1.2, n=7, seed=1, spread=1.4, flat=0.55, m=None, rgb=(214, 196, 164), alpha=0.6):
    """dust: clusters of soft spheres (one mesh)"""
    rr = random.Random(seed); m = m or puff_mat(rgb, alpha)
    bm = bmesh.new()
    for c in centres:
        for i in range(n):
            s = r * rr.uniform(0.45, 1.0)
            p = V((c[0] + rr.uniform(-spread, spread), c[1] + rr.uniform(-spread, spread), c[2] + rr.uniform(0.0, spread * flat)))
            bmesh.ops.create_icosphere(bm, subdivisions=2, radius=s, matrix=Matrix.Translation(p) @ Matrix.Diagonal((1, 1, 0.8, 1)))
    o = mesh_obj('puffs', bm, m, parent, True); o.visible_shadow = False
    return [o]


def chips(parent, centre, n, spread, seed=1, size=(0.12, 0.35), m=None, zmax=None):
    rr = random.Random(seed); m = m or stone('sk_chip', (160, 156, 150), (112, 110, 104), moss=0.0, scale=4)
    bm = bmesh.new()
    for i in range(n):
        s = rr.uniform(*size)
        p = V((centre[0] + rr.uniform(-spread, spread), centre[1] + rr.uniform(-spread, spread), centre[2] + rr.uniform(0, zmax if zmax else spread * 0.7)))
        M = Matrix.Translation(p) @ Euler((rr.uniform(0, 3), rr.uniform(0, 3), rr.uniform(0, 3))).to_matrix().to_4x4() @ Matrix.Diagonal((s, s * rr.uniform(0.6, 1.2), s * rr.uniform(0.5, 1.0), 1))
        bmesh.ops.create_cube(bm, size=1.0, matrix=M)
    o = mesh_obj('chips', bm, m, parent, False)
    return [o]


def sparks(parent, centre, n=1000, r=(2.0, 30.0), seed=7, cols=None, streak=1.0, size=0.12, shell=False, up=0.0, strength=25.0):
    """a burst: n small emissive streaks flying out radially (one mesh per colour)"""
    rr = random.Random(seed)
    cols = cols or [('gold', srgb(255, 200, 70)), ('sky', srgb(110, 210, 255)), ('white', srgb(255, 250, 235))]
    out = []
    for ci, (cn, rgb) in enumerate(cols):
        bm = bmesh.new()
        for k in range(n // len(cols)):
            d = V((rr.gauss(0, 1), rr.gauss(0, 1), rr.gauss(0, 1) + up)).normalized()
            dist = rr.uniform(*r) if not shell else r[1] * rr.uniform(0.85, 1.0)
            dist = r[0] + (r[1] - r[0]) * (rr.random() ** 0.7) if not shell else dist
            p = V(centre) + d * dist
            L = size * (2 + streak * (dist / r[1]) * 10) * rr.uniform(0.6, 1.2); s = size * rr.uniform(0.6, 1.3)
            q = V((0, 0, 1)).rotation_difference(d)
            M = Matrix.Translation(p) @ q.to_matrix().to_4x4() @ Matrix.Diagonal((s, s, L, 1))
            bmesh.ops.create_icosphere(bm, subdivisions=1, radius=1.0, matrix=M)
        o = mesh_obj('sparks_' + cn, bm, emit_mat('sk_spark_' + cn, rgb, strength), parent, True); o.visible_shadow = False; out.append(o)
    return out


def rays(parent, top, bottom_pts, w=6.0, rgb=None, strength=2.5, alpha=0.5, name='rays'):
    """sun shafts: soft camera-facing-ish crossed cards from `top` fanning to bottom points; fade along their length"""
    rgb = rgb or srgb(255, 240, 200)
    m = name + '_m'
    if m not in MATS:
        mm = bpy.data.materials.new(m); mm.use_nodes = True; nt = mm.node_tree; nt.nodes.clear(); N = nt.nodes; L = nt.links
        out = N.new('ShaderNodeOutputMaterial'); uv = N.new('ShaderNodeUVMap'); sx = N.new('ShaderNodeSeparateXYZ'); L.new(uv.outputs[0], sx.inputs[0])
        # across: 1 - |2v-1|^2 ; along: fades from top (u=0) to bottom (u=1)
        a1 = N.new('ShaderNodeMath'); a1.operation = 'MULTIPLY_ADD'; a1.inputs[1].default_value = 2.0; a1.inputs[2].default_value = -1.0; L.new(sx.outputs['Y'], a1.inputs[0])
        a2 = N.new('ShaderNodeMath'); a2.operation = 'ABSOLUTE'; L.new(a1.outputs[0], a2.inputs[0])
        a3 = N.new('ShaderNodeMath'); a3.operation = 'POWER'; a3.inputs[1].default_value = 1.5; L.new(a2.outputs[0], a3.inputs[0])
        a4 = N.new('ShaderNodeMath'); a4.operation = 'SUBTRACT'; a4.inputs[0].default_value = 1.0; L.new(a3.outputs[0], a4.inputs[1])
        b1 = N.new('ShaderNodeMath'); b1.operation = 'SUBTRACT'; b1.inputs[0].default_value = 1.0; L.new(sx.outputs['X'], b1.inputs[1])
        b2 = N.new('ShaderNodeMath'); b2.operation = 'POWER'; b2.inputs[1].default_value = 1.3; L.new(b1.outputs[0], b2.inputs[0])
        f = N.new('ShaderNodeMath'); f.operation = 'MULTIPLY'; L.new(a4.outputs[0], f.inputs[0]); L.new(b2.outputs[0], f.inputs[1])
        f2 = N.new('ShaderNodeMath'); f2.operation = 'MULTIPLY'; f2.inputs[1].default_value = alpha; L.new(f.outputs[0], f2.inputs[0])
        em = N.new('ShaderNodeEmission'); em.inputs[0].default_value = (*rgb, 1); em.inputs[1].default_value = strength
        tr = N.new('ShaderNodeBsdfTransparent'); mx = N.new('ShaderNodeMixShader')
        L.new(f2.outputs[0], mx.inputs[0]); L.new(tr.outputs[0], mx.inputs[1]); L.new(em.outputs[0], mx.inputs[2]); L.new(mx.outputs[0], out.inputs[0])
        MATS[m] = mm
    outs = []
    for i, bp in enumerate(bottom_pts):
        t0 = V(top); t1 = V(bp); d = (t1 - t0); ww = w if not isinstance(w, (list, tuple)) else w[i]
        for k in range(2):     # two crossed cards
            side = d.cross(V((0, 0, 1)) if k == 0 else V((1, 0, 0))).normalized()
            if side.length < 1e-3: side = V((1, 0, 0))
            w0, w1 = ww * 0.35, ww
            o = ribbon('%s_%d_%d' % (name, i, k), [t0, t0.lerp(t1, 0.5), t1], [w0, (w0 + w1) / 2, w1], MATS[m], parent,
                       normal=side.cross(d).normalized())
            o.visible_shadow = False; outs.append(o)
    return outs


def cloud_mat(gx=0.0, gap=40.0, name='sk_cloud'):
    """sunlit cloud: white body, cool soft shade, warm gold glow toward the split (world x = gx)"""
    if name in MATS: return MATS[name]
    m, nt, b = _new(name); N = nt.nodes; L = nt.links
    b.inputs['Base Color'].default_value = (*srgb(250, 251, 255), 1); b.inputs['Roughness'].default_value = 1.0
    b.inputs['Subsurface Weight'].default_value = 0.0
    geo = N.new('ShaderNodeNewGeometry'); sx = N.new('ShaderNodeSeparateXYZ'); L.new(geo.outputs['Position'], sx.inputs[0])
    d = N.new('ShaderNodeMath'); d.operation = 'SUBTRACT'; d.inputs[1].default_value = gx; L.new(sx.outputs['X'], d.inputs[0])
    ab = N.new('ShaderNodeMath'); ab.operation = 'ABSOLUTE'; L.new(d.outputs[0], ab.inputs[0])
    mr = N.new('ShaderNodeMapRange'); mr.inputs['From Min'].default_value = gap * 0.8; mr.inputs['From Max'].default_value = gap * 3.5
    mr.inputs['To Min'].default_value = 1.6; mr.inputs['To Max'].default_value = 0.35; L.new(ab.outputs[0], mr.inputs['Value'])
    cr = N.new('ShaderNodeMapRange'); cr.inputs['From Min'].default_value = gap * 0.8; cr.inputs['From Max'].default_value = gap * 3.0
    L.new(ab.outputs[0], cr.inputs['Value'])
    mx = N.new('ShaderNodeMix'); mx.data_type = 'RGBA'; L.new(cr.outputs[0], mx.inputs['Factor'])
    mx.inputs[6].default_value = (*srgb(255, 214, 140), 1); mx.inputs[7].default_value = (*srgb(226, 236, 255), 1)
    L.new(mx.outputs[2], b.inputs['Emission Color']); L.new(mr.outputs[0], b.inputs['Emission Strength'])
    MATS[name] = m; return m


def cloud_deck(parent, z, centre, radius=420.0, gap=(0.0, 0.0, 40.0), n=70, seed=11, m=None, thick=18.0, skip_r=0.0):
    """a ragged deck of cloud clumps at height z, with a gap (a split) along a line through `gap` (x, y, half-width), direction Y"""
    rr = random.Random(seed); m = m or cloud_mat(gap[0], gap[2])
    bm = bmesh.new()
    for k in range(n):
        a = rr.uniform(0, 6.283); d = radius * math.sqrt(rr.random())
        x, y = centre[0] + math.cos(a) * d, centre[1] + math.sin(a) * d
        if abs(x - gap[0]) < gap[2] * rr.uniform(0.8, 1.25): continue
        if math.hypot(x - centre[0], y - centre[1]) < skip_r: continue
        for j in range(rr.randint(4, 8)):
            s = rr.uniform(10, 26) * (thick / 18.0)
            p = V((x + rr.uniform(-28, 28), y + rr.uniform(-28, 28), z + rr.uniform(-thick * 0.4, thick * 0.4)))
            if abs(p.x - gap[0]) < gap[2] * 0.8: p.x = gap[0] + math.copysign(gap[2] * 0.8 + s * 0.5, p.x - gap[0])
            bmesh.ops.create_icosphere(bm, subdivisions=2, radius=s, matrix=Matrix.Translation(p) @ Matrix.Diagonal((1.3, 1.3, 0.55, 1)))
    o = mesh_obj('clouddeck', bm, m, parent, True)
    return o


def bush(parent, loc, r=2.2, seed=1, n=9, m=None, flowers=True):
    rr = random.Random(seed)
    m = m or pmat('sk_bush', srgb(58, 140, 52), 0.8)
    bm = bmesh.new()
    for i in range(n):
        s = r * rr.uniform(0.45, 0.75)
        p = V((rr.uniform(-r * 0.6, r * 0.6), rr.uniform(-r * 0.6, r * 0.6), s * 0.7 + rr.uniform(0, r * 0.35)))
        bmesh.ops.create_icosphere(bm, subdivisions=2, radius=s, matrix=Matrix.Translation(p))
    # leafy displacement
    for v in bm.verts: v.co += v.normal * rr.uniform(-0.08, 0.12) * r
    o = mesh_obj('bush', bm, m, parent, True); o.location = loc
    if flowers:
        fb = bmesh.new()
        for i in range(int(n * 2)):
            a = rr.uniform(0, 6.283); e = rr.uniform(0.2, 1.1)
            p = V((math.cos(a) * r * 0.75 * math.cos(e), math.sin(a) * r * 0.75 * math.cos(e), r * 0.55 + math.sin(e) * r * 0.65))
            bmesh.ops.create_icosphere(fb, subdivisions=1, radius=r * 0.07, matrix=Matrix.Translation(p))
        fo = mesh_obj('bushflowers', fb, pmat('sk_flower', srgb(255, 240, 120), 0.5), o, True)
    return o


# ====================================================================== 2. THE WEAPONS (local +Z = along the handle from the grip; grip at the origin)
def slingshot(name='slingshot'):
    root = empty(name)
    wd = wood('sk_sling_wood', (156, 132, 104), (112, 92, 72), scale=9)    # plain, greyish wood: reads COMMON
    lt = leather('sk_sling_leather', (124, 92, 66))
    tube(name + '_grip', [(0, 0, -0.35), (0, 0, 0.0), (0, 0, 0.32)], [0.085, 0.09, 0.1], wd, root)
    for s in (-1, 1):
        tube(name + '_prong', [(0, 0, 0.3), (s * 0.18, 0, 0.55), (s * 0.3, 0, 0.82)], [0.09, 0.075, 0.07], wd, root)
    tube(name + '_wrap', [(0, 0, -0.18), (0, 0, 0.1)], [0.105, 0.105], lt, root)
    band = pmat('sk_sling_band', srgb(150, 120, 96), 0.6)
    tube(name + '_bandL', [(-0.3, 0, 0.78), (-0.15, 0.25, 0.7), (-0.06, 0.42, 0.66)], [0.022, 0.022, 0.022], band, root)
    tube(name + '_bandR', [(0.3, 0, 0.78), (0.15, 0.25, 0.7), (0.06, 0.42, 0.66)], [0.022, 0.022, 0.022], band, root)
    blk(name + '_pouch', (0.2, 0.1, 0.12), (0, 0.44, 0.66), lt, root, bevel=0.03, seg=2)
    return root


def bow(name='windbow'):
    """teal-green recurve (height ~3.3 BU), gold-white tips, a white string, three wind ribbons swirling round it; held at the grip (origin), limbs along +-Z, it shoots toward -Y"""
    root = empty(name)
    teal = pmat('sk_bow_teal', srgb(24, 190, 160), 0.3, coat=0.8, emit=srgb(30, 200, 170), estr=0.25)
    tip_m = pmat('sk_bow_tip', srgb(236, 255, 250), 0.3, emit=srgb(150, 255, 235), estr=1.2)
    pts = []; rad = []
    for i in range(13):
        t = i / 12 * 2 - 1        # -1 .. 1
        z = t * 1.65
        y = -0.32 * (1 - t * t) + 0.16 * (abs(t) ** 6) * 1.0   # bowed toward the target, recurved tips
        pts.append((0, y, z)); rad.append(0.075 * (1 - 0.55 * abs(t)) + 0.02)
    tube(name + '_limb', pts, rad, teal, root, res=6)
    tube(name + '_grip', [(0, -0.32, -0.25), (0, -0.33, 0.25)], [0.11, 0.11], leather('sk_bow_grip', (90, 60, 40)), root)
    for s in (-1, 1):
        sph(name + '_tip', 0.07, (0, 0.16, s * 1.65), tip_m, root, scale=(1, 1, 1.6))
        gem_mesh(name + '_tipgem', 0.09, (0, -0.02, s * 1.45), gem('cyan'), root, rot=(90, 0, 0))
    gem_mesh(name + '_gem', 0.13, (0, -0.45, 0.0), gem('cyan'), root, rot=(90, 0, 0))
    tube(name + '_string', [(0, 0.15, -1.62), (0, 0.15, 1.62)], [0.012, 0.012], pmat('sk_string', srgb(245, 245, 240), 0.4), root, bev=2)
    # wind ribbons: three spirals round the bow
    wm = glow_shell('sk_wind', srgb(170, 255, 240), 2.2, power=0.6, alpha=0.75)
    for k in range(3):
        pp = []; ww = []
        for i in range(40):
            t = i / 39; a = 2 * math.pi * (1.6 * t) + k * 2.09
            rr_ = 0.45 + 0.25 * math.sin(math.pi * t)
            pp.append((math.cos(a) * rr_, -0.15 + math.sin(a) * rr_, -1.7 + 3.4 * t)); ww.append(0.16 * math.sin(math.pi * t) + 0.02)
        rb = ribbon(name + '_wind%d' % k, pp, ww, wm, root, normal=(0, 0, 1)); rb.visible_shadow = False
    return root


def stone_fist(name='stonefist'):
    """chunky rock gauntlet with purple crystal veins. Origin = the wearer's hand centre; +Z = up the forearm; knuckles toward -Y"""
    root = empty(name)
    rk = stone('sk_fist_stone', (150, 140, 136), (100, 94, 96), moss=0.0, scale=2.4, crack=0.5)
    vein = emit_mat('sk_vein', srgb(176, 60, 255), 4.0)
    crys = pmat('sk_crystal', srgb(170, 60, 255), 0.1, emit=srgb(170, 60, 255), estr=2.5, coat=1.0)
    blk(name + '_fist', (1.25, 1.15, 1.2), (0, -0.1, -0.15), rk, root, bevel=0.14, seg=1, jit=0.04, seed=1)
    for i, x in enumerate((-0.45, -0.15, 0.15, 0.45)):
        blk(name + '_knuck', (0.3, 0.34, 0.34), (x, -0.72, 0.05 - abs(x) * 0.1), rk, root, bevel=0.06, jit=0.02, seed=i + 2)
    blk(name + '_thumb', (0.36, 0.5, 0.36), (0.62, -0.45, -0.25), rk, root, rot=(0, 0, -20), bevel=0.06, seed=9)
    blk(name + '_cuff', (1.4, 1.35, 0.5), (0, 0, 0.62), rk, root, bevel=0.1, jit=0.04, seed=11)
    blk(name + '_brace', (1.15, 1.1, 1.3), (0, 0.02, 1.45), rk, root, taper=(0.86, 0.86), bevel=0.1, jit=0.04, seed=12)
    rr = random.Random(3)
    for k in range(16):    # veins: thin glowing slivers on the surfaces
        side = rr.choice(((0, -1), (1, 0), (-1, 0), (0, 1)))
        z = rr.uniform(-0.6, 2.0)
        hw = 0.63 if z < 0.4 else (0.71 if z < 0.9 else 0.58)
        x = side[0] * hw + (0 if side[0] else rr.uniform(-0.45, 0.45)); y = side[1] * hw + (0 if side[1] else rr.uniform(-0.45, 0.45)) - (0.1 if z < 0.4 else 0)
        L_ = rr.uniform(0.3, 0.7)
        o = blk(name + '_vein', (0.04 if side[0] else L_, 0.04 if side[1] else L_, 0.035), (x, y, z), vein, root, rot=(0, 0, 0))
        o.rotation_euler = (rr.uniform(-0.4, 0.4) if side[0] else 0, rr.uniform(-0.6, 0.6) if side[1] else 0, 0); o.visible_shadow = False
    for k, (p, rt) in enumerate((((0.35, -0.55, 0.5), (-30, 20, 0)), ((-0.5, -0.3, 0.75), (-20, -35, 0)), ((0.0, 0.55, 1.0), (35, 0, 0)), ((0.62, 0.1, 1.6), (0, 40, 0)), ((-0.6, 0.2, 1.3), (0, -40, 10)))):
        gem_mesh(name + '_crys%d' % k, 0.16, p, crys, root, rot=rt, scale=(0.8, 0.8, 2.4), pav=0.3)
    return root


def handle(name='handle', glow=0.6):
    """the MYTHIC handle: a plain, worn hilt with no blade; faint warm glow in the grip. origin = grip centre, +Z toward where the blade would be"""
    root = empty(name)
    lt = leather('sk_hilt_wrap', (96, 70, 52), rough=0.8)
    iron = pmat('sk_hilt_iron', srgb(128, 118, 104), 0.55, metal=0.7)
    tube(name + '_grip', [(0, 0, -0.34), (0, 0, 0.34)], [0.09, 0.09], lt, root, bev=4)
    for i in range(6):   # worn wrap ridges
        torus(name + '_wrap%d' % i, 0.09, 0.022, (0, 0, -0.28 + i * 0.112), lt, root, rot=(8 if i % 2 else -8, 0, 0), seg=16, rseg=6)
    for i in range(5):   # faint warm light between the wraps
        o = torus(name + '_glow%d' % i, 0.086, 0.012, (0, 0, -0.22 + i * 0.112), emit_mat('sk_hilt_glow', srgb(255, 190, 90), 2.0 * glow + 0.01), root, seg=16, rseg=4)
        o.visible_shadow = False
    blk(name + '_guard', (0.82, 0.16, 0.13), (0, 0, 0.42), iron, root, bevel=0.035, seg=2)
    for s in (-1, 1): sph(name + '_gend', 0.075, (s * 0.42, 0, 0.42), iron, root)
    blk(name + '_slot', (0.16, 0.07, 0.02), (0, 0, 0.49), pmat('sk_slot', srgb(30, 26, 22), 0.9), root)
    sph(name + '_pommel', 0.11, (0, 0, -0.42), iron, root, scale=(1, 1, 0.85))
    return root


def blade(kind='normal', name=None, length=None, parent=None):
    """the blade of light out of the handle (origin = the guard top; +Z along the blade). 'normal' ~3.6 BU, 'giant' ~2600 BU (past the clouds)"""
    name = name or 'blade_' + kind
    root = empty(name, parent=parent)
    if kind == 'normal': Lb, w, t = (length or 3.6), 0.26, 0.07
    else: Lb, w, t = (length or 2600.0), 0.62, 0.16
    core_m = emit_mat('sk_blade_core', srgb(255, 252, 238), 9.0)
    # flattened diamond-section blade, long taper to the point
    bm = bmesh.new()
    prof = [(w, 0), (0, t), (-w, 0), (0, -t)]
    tipL = Lb * (0.12 if kind == 'normal' else 0.06)
    rings = []
    for z, sc in ((0.0, 1.0), (Lb - tipL, 0.92 if kind == 'normal' else 0.55), (Lb, 0.0)):
        rings.append([bm.verts.new((px * sc, py * max(sc, 0.25), z)) for px, py in prof])
    for a, b_ in zip(rings, rings[1:]):
        for i in range(4): bm.faces.new((a[i], a[(i + 1) % 4], b_[(i + 1) % 4], b_[i]))
    bm.faces.new(list(reversed(rings[0])))
    core = mesh_obj(name + '_core', bm, core_m, root, False); core.visible_shadow = False
    # soft glow shells (white-gold)
    for k, (sc, st, pw, al) in enumerate(((2.4, 3.0, 2.0, 0.6), (5.5, 1.5, 3.0, 0.4))):
        bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=24, v_segments=16, radius=1.0)
        for v in bm.verts:
            v.co = V((v.co.x * w * sc, v.co.y * w * sc * 0.6, (v.co.z * 0.5 + 0.5) * (Lb + w * sc * 0.6) - w * sc * 0.3))
        o = mesh_obj(name + '_glow%d' % k, bm, glow_shell('sk_blade_glow%d' % k, srgb(255, 226, 150), st, power=pw, alpha=al), root, True)
        o.visible_shadow = False
    if kind == 'giant':     # a third very wide halo near the base for the "too big to fit" scale
        bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=24, v_segments=16, radius=1.0)
        for v in bm.verts: v.co = V((v.co.x * 5.5, v.co.y * 4.0, (v.co.z * 0.5 + 0.5) * 900.0 - 3))
        o = mesh_obj(name + '_halo', bm, glow_shell('sk_blade_halo', srgb(255, 200, 100), 0.9, power=2.4, alpha=0.55, zfade=(0.0, 1.0)), root, True)
        o.visible_shadow = False
    L = bpy.data.lights.new(name + '_light', 'POINT'); L.energy = 600 if kind == 'normal' else 9000; L.color = (1.0, 0.9, 0.7); L.shadow_soft_size = 1.0
    lo = link(bpy.data.objects.new(name + '_light', L)); lo.parent = root; lo.location = (0, 0, min(Lb * 0.4, 6))
    return root


def hold(tool, person, side='R', direction=(0, 0, 1), slide=0.0, spin=0.0):
    """put a tool's grip (origin) in a Cast v2 person's hand, its +Z along direction (world)"""
    bpy.context.view_layer.update()
    grip = person.hand(side)
    z = V(direction).normalized(); x = z.cross(V((0, 0, 1)))
    if x.length < 1e-3: x = V((1, 0, 0))
    x.normalize(); y = z.cross(x)
    M = Matrix((x, y, z)).transposed().to_4x4() @ Matrix.Rotation(math.radians(spin), 4, 'Z')
    tool.parent = None
    tool.matrix_world = Matrix.Translation(grip - z * slide) @ M @ Matrix.Diagonal((*tool.scale, 1))
    bpy.context.view_layer.update(); return tool


# ====================================================================== 3. THE STONE GIANTS
S_GIANT = 7.0          # giant units -> BU (crest top ~10.4 units = ~73 BU)


class Giant:
    """carved stone knight on a pivot rig (empties); +X = its left, it faces -Y. Rest: standing, arms down, straight chains along -Z."""
    def __init__(self, key, kind='A', scale=S_GIANT):
        self.key = key; self.kind = kind; self.parts = []
        st = stone('sk_gstone', (162, 164, 158), (112, 116, 112), moss=0.6, scale=1.0)
        st2 = stone('sk_gstone_dk', (128, 130, 128), (88, 92, 90), moss=0.45, scale=1.0)
        tab = stone('sk_gtabard', (150, 150, 146), (110, 112, 110), moss=0.25, scale=1.0, paint=(36, 78, 168))
        self.eye_m = emit_mat('sk_eye_%s' % key, srgb(255, 190, 80), 0.0)
        self.rune_m = pmat('sk_rune_%s' % key, srgb(212, 170, 80), 0.4, metal=0.6, emit=srgb(255, 184, 60), estr=0.0)
        dark = pmat('sk_slit', srgb(14, 12, 12), 0.9)
        self.mats = (st, st2, tab)
        b = lambda *a, **k: self._b(*a, **k)
        R = self.root = empty(key)
        R.scale = (scale,) * 3
        self.S = scale
        P = self.piv = {}
        def pv(n, loc, par): P[n] = empty('%s_%s' % (key, n), loc, par); return P[n]
        hips = pv('hips', (0, 0, 4.73), R)
        b('pelvis', (2.5, 1.45, 0.78), (0, 0, 0.1), hips, st2, bevel=0.07)
        b('belt', (2.62, 1.56, 0.3), (0, 0, 0.32), hips, st, bevel=0.05)
        b('buckle', (0.62, 0.14, 0.5), (0, -0.82, 0.3), hips, self.rune_m, bevel=0.05)
        for s in (-1, 1):
            b('tasset', (0.95, 0.2, 1.05), (s * 0.68, -0.74, -0.5), hips, st, rot=(6, s * -6, 0), bevel=0.06, taper=(0.9, 1.0))
            b('tassetS', (0.22, 1.1, 1.0), (s * 1.3, 0.0, -0.45), hips, st, rot=(0, s * 8, 0), bevel=0.06)
        b('tabard', (0.82, 0.14, 2.3), (0, -0.82, -0.95), hips, tab, rot=(4, 0, 0), bevel=0.04, taper=(1.12, 1.0))
        cyl_p = cyl('%s_tabsun' % key, 0.24, 0.06, (0, -0.9, -0.55), self.rune_m, hips, rot=(90, 0, 0), seg=12); self.parts.append(cyl_p)
        waist = pv('waist', (0, 0, 0.45), hips)
        b('abdomen', (2.15, 1.35, 1.05), (0, 0, 0.5), waist, st2, bevel=0.07)
        for i in range(2):
            b('abband', (2.25, 1.42, 0.16), (0, 0, 0.25 + i * 0.45), waist, st, bevel=0.03)
        chest = pv('chest', (0, 0, 1.0), waist)
        b('breast', (3.0, 1.75, 1.95), (0, 0, 1.0), chest, st, bevel=0.1, taper=(1.08, 1.04))
        for s in (-1, 1):
            b('pec', (1.42, 0.3, 1.6), (s * 0.7, -0.92, 1.05), chest, st, rot=(0, 0, s * 14), bevel=0.06, taper=(1.0, 1.0))
        b('ridge', (0.22, 0.28, 1.7), (0, -1.02, 1.05), chest, st, bevel=0.05)
        b('back', (2.7, 0.32, 1.8), (0, 0.95, 1.0), chest, st2, bevel=0.06)
        sun = cyl('%s_sun' % key, 0.44, 0.1, (0, -1.13, 1.35), self.rune_m, chest, rot=(90, 0, 0), seg=16, bevel=0.03); self.parts.append(sun)
        for k in range(8):
            a = k * 45
            w_ = b('ray', (0.1, 0.08, 0.36), (math.sin(math.radians(a)) * 0.66, -1.12, 1.35 + math.cos(math.radians(a)) * 0.66), chest, self.rune_m, rot=(0, -a, 0))
        b('gorget', (1.6, 1.5, 0.5), (0, 0.05, 2.12), chest, st2, bevel=0.08)
        neck = pv('neck', (0, 0.05, 2.25), chest)
        head = pv('head', (0, 0, 0.2), neck)
        b('helm', (1.36, 1.48, 1.45), (0, 0, 0.75), head, st, bevel=0.2, seg=2)
        b('faceplate', (1.18, 0.22, 1.02), (0, -0.72, 0.68), head, st, bevel=0.05, taper=(1.0, 1.0))
        b('brow', (1.34, 0.4, 0.2), (0, -0.78, 1.0), head, st2, bevel=0.05, rot=(-8, 0, 0))
        b('slit', (0.98, 0.08, 0.14), (0, -0.85, 0.86), head, dark)
        b('nose', (0.11, 0.08, 0.46), (0, -0.85, 0.56), head, dark)
        for s in (-1, 1):
            e = b('eye', (0.36, 0.05, 0.13), (s * 0.24, -0.885, 0.86), head, self.eye_m); e.visible_shadow = False
            for j in range(3):
                b('vent', (0.05, 0.08, 0.16), (s * (0.22 + j * 0.12), -0.85, 0.42), head, dark)
            b('cheek', (0.2, 1.1, 0.95), (s * 0.7, -0.08, 0.55), head, st2, bevel=0.05)
        if kind == 'A':
            b('crest', (0.2, 1.7, 0.6), (0, 0.1, 1.58), head, st2, bevel=0.06, taper=(0.7, 0.85))
            b('crestgold', (0.08, 1.5, 0.08), (0, 0.1, 1.9), head, self.rune_m)
        else:
            for s in (-1, 1):
                b('horn', (0.26, 0.3, 0.95), (s * 0.78, 0.05, 1.3), head, st2, rot=(0, s * 30, 0), bevel=0.06, taper=(0.4, 0.5))
            b('crown', (0.9, 0.9, 0.2), (0, 0.0, 1.52), head, st2, bevel=0.06)
        for s, side in ((1, 'L'), (-1, 'R')):
            sh = pv('shoulder' + side, (s * 1.78, 0, 1.75), chest)
            for k in range(3):        # pauldrons sit on the chest (they do not swing with the arm)
                b('paul', (1.6 - 0.16 * k, 1.8 - 0.1 * k, 0.44), (s * (1.98 + 0.12 * k), 0, 2.05 - 0.36 * k), chest, st if k % 2 == 0 else st2,
                  rot=(0, s * (16 + 9 * k), 0), bevel=0.06)
            b('paulrim', (0.12, 1.84, 0.12), (s * 2.62, 0, 1.6), chest, self.rune_m, rot=(0, s * 30, 0), bevel=0.0)
            b('uarm', (0.84, 0.84, 1.8), (0, 0, -0.98), sh, st2, bevel=0.06)
            el = pv('elbow' + side, (0, 0, -1.95), sh)
            b('elbowcop', (0.92, 0.95, 0.46), (0, 0.05, 0.0), el, st, bevel=0.08)
            b('farm', (0.86, 0.86, 1.7), (0, 0, -0.9), el, st2, bevel=0.06, taper=(1.1, 1.1))
            b('cuff', (1.0, 1.0, 0.36), (0, 0, -0.18), el, st, bevel=0.05)
            wr = pv('wrist' + side, (0, 0, -1.75), el)
            g = empty('%s_fist%s' % (key, side), (0, 0, 0), wr); P['fist' + side] = g
            b('fist', (0.84, 0.76, 0.84), (0, -0.04, -0.42), g, st, bevel=0.08)
            b('knuck', (0.9, 0.3, 0.26), (0, -0.4, -0.66), g, st2, bevel=0.05)
            b('thumb', (0.24, 0.32, 0.4), (-s * 0.42 * 0 + s * 0.0, -0.45, -0.25), g, st2, bevel=0.04)
            o = empty('%s_open%s' % (key, side), (0, 0, 0), wr); P['open' + side] = o
            b('palm', (0.98, 0.36, 0.92), (0, 0, -0.48), o, st, bevel=0.06)
            for k in range(4):
                b('finger', (0.2, 0.3, 0.66), ((k - 1.5) * 0.24, 0, -1.2), o, st2, bevel=0.04)
            b('othumb', (0.24, 0.3, 0.55), (-s * 0.6, -0.05, -0.55), o, st2, rot=(0, s * 35, 0), bevel=0.04)
            hp = pv('hip' + side, (s * 0.72, 0, -0.28), hips)
            b('thigh', (1.0, 1.02, 1.95), (0, 0, -1.0), hp, st2, bevel=0.07, taper=(1.06, 1.06))
            kn = pv('knee' + side, (0, 0, -2.05), hp)
            b('kneecop', (1.04, 1.0, 0.64), (0, -0.14, 0.0), kn, st, bevel=0.1, seg=2)
            b('greave', (0.9, 0.94, 1.8), (0, 0, -1.0), kn, st, bevel=0.07, taper=(1.08, 1.06))
            an = pv('ankle' + side, (0, 0, -1.95), kn)
            b('foot', (1.02, 1.6, 0.5), (0, -0.32, -0.25), an, st2, bevel=0.08)
            b('toe', (0.92, 0.55, 0.38), (0, -1.08, -0.3), an, st, bevel=0.08, rot=(-8, 0, 0))
        self.open_hand('L', False); self.open_hand('R', False)
        # weapon(s)
        self.sword = self._sword()
        self.shield = self._shield() if kind == 'B' else None
        # moss clumps / ivy on the shoulders and helmet
        self._ivy()
        self.eyes(False)

    def _b(self, n, size, loc, par, m, rot=(0, 0, 0), bevel=0.06, seg=1, taper=(1.0, 1.0)):
        o = blk('%s_%s' % (self.key, n), size, loc, m, par, rot=rot, bevel=bevel, seg=seg, taper=taper, jit=0.012, seed=len(self.parts))
        self.parts.append(o); return o

    def _sword(self):
        k = self.key; st, st2, _ = self.mats
        sw = empty(k + '_sword', (0, 0, 0), None)       # origin = grip centre, +Z = toward the pommel, blade along -Z
        sw.scale = (self.S,) * 3
        blk(k + '_swpommel', (0.42, 0.42, 0.42), (0, 0, 0.72), st, sw, bevel=0.1, seg=2)
        blk(k + '_swgrip', (0.28, 0.28, 1.05), (0, 0, 0.1), st2, sw, bevel=0.04)
        blk(k + '_swguard', (2.0, 0.42, 0.34), (0, 0, -0.55), st, sw, bevel=0.08)
        for s in (-1, 1): blk(k + '_swguardend', (0.3, 0.46, 0.5), (s * 1.0, 0, -0.62), st2, sw, bevel=0.06)
        bm = bmesh.new()
        w, t, L0, L1 = 0.42, 0.13, -0.72, -5.5
        prof = [(w, 0), (w * 0.55, t), (-w * 0.55, t), (-w, 0), (-w * 0.55, -t), (w * 0.55, -t)]
        rings = [[bm.verts.new((px, py, L0)) for px, py in prof], [bm.verts.new((px * 0.98, py, L1 + 0.85)) for px, py in prof]]
        tipv = bm.verts.new((0, 0, L1))
        for i in range(6): bm.faces.new((rings[0][i], rings[0][(i + 1) % 6], rings[1][(i + 1) % 6], rings[1][i]))
        for i in range(6): bm.faces.new((rings[1][i], rings[1][(i + 1) % 6], tipv))
        bm.faces.new(list(reversed(rings[0])))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bl = mesh_obj(k + '_swblade', bm, st, sw, False)
        md = bl.modifiers.new('bv', 'BEVEL'); md.width = 0.03; md.segments = 1
        for s in (-1, 1):
            r_ = blk(k + '_swrune', (0.1, 0.03, 3.4), (0, s * 0.125, -2.6), self.rune_m, sw)
            r_.visible_shadow = False
        return sw

    def _shield(self):
        k = self.key; st, st2, tab = self.mats
        sh = empty(k + '_shield', (0, 0, 0), None); sh.scale = (self.S,) * 3   # origin = the arm strap; face toward -Y
        cyl(k + '_shface', 1.3, 0.24, (0, -0.25, 0), tab, sh, rot=(90, 0, 0), seg=32, bevel=0.04)
        torus(k + '_shrim', 1.3, 0.12, (0, -0.25, 0), st, sh, rot=(90, 0, 0), seg=32, rseg=8)
        cyl(k + '_shboss', 0.38, 0.3, (0, -0.42, 0), self.rune_m, sh, rot=(90, 0, 0), seg=20, r2=0.25)
        for a in range(0, 360, 45):
            blk(k + '_shray', (0.1, 0.06, 0.55), (math.sin(math.radians(a)) * 0.75, -0.39, math.cos(math.radians(a)) * 0.75), self.rune_m, sh, rot=(0, -a, 0))
        return sh

    def _ivy(self):
        lm = pmat('sk_ivy', srgb(70, 140, 50), 0.8)
        rr = random.Random(hash(self.key) & 0xff)
        for par, spots in ((self.piv['head'], [(0.3, 0.3, 1.45), (-0.45, 0.4, 1.4)]), (self.piv['shoulderL'], [(0.3, 0.2, 0.5)]),
                           (self.piv['shoulderR'], [(-0.3, -0.1, 0.5)]), (self.piv['chest'], [(1.2, 0.6, 2.0), (-1.0, 0.5, 2.0)])):
            for p in spots:
                bm = bmesh.new()
                for i in range(6):
                    q = V(p) + V((rr.uniform(-0.25, 0.25), rr.uniform(-0.25, 0.25), rr.uniform(-0.05, 0.12)))
                    bmesh.ops.create_icosphere(bm, subdivisions=1, radius=rr.uniform(0.09, 0.17), matrix=Matrix.Translation(q))
                o = mesh_obj(self.key + '_ivy', bm, lm, par, True); self.parts.append(o)

    # ------------------------------------------------------------------ state
    def eyes(self, on=True, strength=45.0):
        self.eye_m.node_tree.nodes['Emission'].inputs[1].default_value = strength if on else 0.0
        b = self.rune_m.node_tree.nodes['Principled BSDF']; b.inputs['Emission Strength'].default_value = (3.5 if on else 0.0)
        self.awake = on

    def open_hand(self, side, open_=True):
        for o in [self.piv['open' + side]] + list(self.piv['open' + side].children_recursive): o.hide_render = not open_; o.hide_viewport = not open_
        for o in [self.piv['fist' + side]] + list(self.piv['fist' + side].children_recursive): o.hide_render = open_; o.hide_viewport = open_

    def hide(self, h=True):
        for r in (self.root, self.sword, self.shield):
            if r is None: continue
            for o in [r] + list(r.children_recursive):
                if h: o.hide_render = True
                elif not o.get('off'): o.hide_render = False
        if not h:
            for s in 'LR': self.open_hand(s, getattr(self, 'open_' + s, False))

    def reset(self):
        for n, p in self.piv.items():
            p.rotation_mode = 'XYZ'; p.rotation_euler = (0, 0, 0); p.scale = (1, 1, 1)
        self.piv['hips'].location = (0, 0, 4.73)

    def world(self, n, local=(0, 0, 0)):
        bpy.context.view_layer.update(); return self.piv[n].matrix_world @ V(local)

    def to_world(self, p):
        bpy.context.view_layer.update(); return self.root.matrix_world @ V(p)

    def ik(self, top, mid, end_len, target, pole):
        """2-bone chain: pivots `top` -> `mid` (rest along local -Z), end effector at end_len below `mid`; target / pole in world"""
        bpy.context.view_layer.update()
        A = self.piv[top]; B = self.piv[mid]
        for p in (A, B): p.rotation_mode = 'QUATERNION'; p.rotation_quaternion = Quaternion()
        bpy.context.view_layer.update()
        S0 = A.matrix_world.translation.copy(); E0 = B.matrix_world.translation.copy()
        L1 = (E0 - S0).length; L2 = (B.matrix_world @ V((0, 0, -end_len)) - E0).length
        T = V(target); d = (T - S0); dist = min(d.length, (L1 + L2) * 0.999); dist = max(dist, abs(L1 - L2) * 1.001)
        u = d.normalized()
        a = (L1 * L1 - L2 * L2 + dist * dist) / (2 * dist); h = math.sqrt(max(L1 * L1 - a * a, 0))
        pv = V(pole) - S0; v = (pv - u * pv.dot(u))
        v = v.normalized() if v.length > 1e-6 else u.orthogonal().normalized()
        E = S0 + u * a + v * h
        self._aim(A, E - S0)
        bpy.context.view_layer.update()
        self._aim(B, (S0 + u * dist) - E)
        bpy.context.view_layer.update()

    def _aim(self, piv, wdir):
        par = piv.parent
        Rp = (par.matrix_world.to_3x3().normalized() if par else Matrix.Identity(3))
        loc = (Rp.inverted() @ V(wdir)).normalized()
        piv.rotation_mode = 'QUATERNION'; piv.rotation_quaternion = V((0, 0, -1)).rotation_difference(loc)

    def turn(self, n, x=0.0, y=0.0, z=0.0):
        p = self.piv[n]; p.rotation_mode = 'XYZ'; p.rotation_euler = (math.radians(x), math.radians(y), math.radians(z))

    def ground_snap(self, gz=0.0):
        """move the root so the lowest point of the visible body touches gz (world)"""
        bpy.context.view_layer.update()
        lo = min((o.matrix_world @ V(c)).z for o in self.parts if o.type == 'MESH' and not o.hide_render for c in o.bound_box)
        self.root.location.z += gz - lo
        bpy.context.view_layer.update()

    def put(self, x, y, z=0.0, rot=0.0):
        self.root.location = (x, y, z); self.root.rotation_euler = (0, 0, math.radians(rot)); bpy.context.view_layer.update(); return self

    def grip_sword(self, side, at_world, up_world=(0, 0, 1), slide=0.0, spin=0.0):
        """place the sword so its grip (origin) is at at_world, pommel along up_world"""
        z = V(up_world).normalized(); x = z.cross(V((0, 0, 1))) if abs(z.z) < 0.99 else V((1, 0, 0))
        x = (x if x.length > 1e-3 else V((1, 0, 0))).normalized(); y = z.cross(x)
        M = Matrix((x, y, z)).transposed().to_4x4() @ Matrix.Rotation(math.radians(spin), 4, 'Z')
        self.sword.matrix_world = Matrix.Translation(V(at_world) - z * slide) @ M @ Matrix.Diagonal((self.S, self.S, self.S, 1))
        bpy.context.view_layer.update()


def giant_pose(g, pose='guard', x=0.0, y=0.0, z=0.0, rot=0.0, eyes=None, look=(0, 0), extra=None):
    """presets. Root at (x, y) on ground z, facing rot (0 = -Y). look = (head yaw, head pitch-down) degrees.
    order: body + legs -> ground snap -> arms, weapons (so the weapons stay in the hands)"""
    g.reset(); g.put(x, y, z, rot); S = g.S
    W = lambda p: g.to_world(p)       # giant-local units -> world
    R3 = lambda v: g.root.matrix_world.to_3x3().normalized() @ V(v)
    ex = extra or {}
    g.open_L = g.open_R = False
    g.open_hand('L', False); g.open_hand('R', False)
    # ---------------- body + legs
    if pose in ('guard', 'awake'):
        g.turn('hipL', 0, -3, 0); g.turn('hipR', 0, 3, 0)
        g.turn('head', look[1], 0, look[0])
    elif pose == 'stomp':
        g.turn('waist', 8, 0, 0)
        g.ik('hipL', 'kneeL', 1.95, W((0.9, -2.4, 2.4)), W((1.0, -8, 4)))
        g.ik('hipR', 'kneeR', 1.95, W((-0.8, 1.0, 0.5)), W((-0.8, -8, 3)))
        g.turn('ankleL', -10, 0, 0); g.turn('ankleR', 20, 0, 0)
        g.turn('head', 4 + look[1], 0, look[0])
    elif pose == 'press':
        # down on one knee, leaning far forward, the right hand flat on the ground ahead
        g.piv['hips'].location = (0, 0.9, 2.75)
        g.turn('waist', 46, 0, 0); g.turn('chest', 18, 0, 0)
        g.ik('hipL', 'kneeL', 1.95, W((1.0, -1.1, 0.5)), W((1.0, -9, 3)))
        g.ik('hipR', 'kneeR', 1.95, W((-0.85, 2.6, 1.4)), W((-0.9, -9, 0)))
        bpy.context.view_layer.update()
        _foot_flat(g, 'L'); _toe_down(g, 'R')
        g.turn('neck', -30, 0, 0); g.turn('head', -26 + look[1], 0, look[0])
    elif pose == 'kneel':
        g.piv['hips'].location = (0, 0.4, 3.09)
        g.turn('waist', 8, 0, 0); g.turn('chest', 4, 0, 0)
        g.ik('hipL', 'kneeL', 1.95, W((0.95, -1.75, 0.5)), W((1.0, -9, 3)))       # forward leg: shin upright, foot planted ahead
        g.ik('hipR', 'kneeR', 1.95, W((-0.85, 2.27, 1.4)), W((-0.9, -9, 0)))      # kneeling leg: knee on the ground, shin back, toes tucked
        bpy.context.view_layer.update()
        _foot_flat(g, 'L'); _toe_down(g, 'R')
        g.turn('neck', 14, 0, 0); g.turn('head', ex.get('bow', 36), 0, look[0])
    bpy.context.view_layer.update()
    g.ground_snap(z)
    # ---------------- arms + weapons
    if pose in ('guard', 'awake'):
        if g.kind == 'A':
            grip = W((0, -1.45, 5.55))
            g.grip_sword('R', grip, up_world=R3((0, 0.05, 1)))
            g.ik('shoulderR', 'elbowR', 0.42, grip, W((-2.8, 1.2, 6.2)))
            g.ik('shoulderL', 'elbowL', 0.42, grip + R3((0, 0, 0.62 * S / S)) * S, W((2.8, 1.2, 6.2)))
        else:
            grip = W((-1.2, -1.35, 5.5))
            g.grip_sword('R', grip, up_world=R3((0, 0.05, 1)))
            g.ik('shoulderR', 'elbowR', 0.42, grip, W((-2.8, 1.5, 6.0)))
            g.ik('shoulderL', 'elbowL', 0.5, W((2.05, -0.3, 4.4)), W((2.8, 2.0, 6.0)))
            _shield_on_arm(g, 'L')
    elif pose == 'stomp':
        sw = W((-2.2, -0.8, 7.3))
        g.ik('shoulderR', 'elbowR', 0.42, sw, W((-3.0, 1.5, 5)))
        g.grip_sword('R', sw, up_world=R3((0.2, 0.75, -0.62)))     # sword raised, blade back over the shoulder
        g.ik('shoulderL', 'elbowL', 0.5, W((2.4, -1.7, 4.8)), W((3, 2, 6)))
        if g.kind == 'B': _shield_on_arm(g, 'L')
    elif pose == 'press':
        side = ex.get('side', 'R'); o = 'L' if side == 'R' else 'R'
        tgt = V(ex['hand_at']) if ex.get('hand_at') else W((-1.2 if side == 'R' else 1.2, -3.0, 0.0))
        tgt = V((tgt.x, tgt.y, z))
        fwd = R3((0, -1, 0))
        g.piv['shoulder' + side].scale = (1.3,) * 3      # the pinning arm reaches a little further (reads as weight, not a stretch)
        g.ik('shoulder' + side, 'elbow' + side, 0.0, tgt - fwd * (0.5 * S) + V((0, 0, 0.22 * S)), tgt + R3((-4 if side == 'R' else 4, 3, 7)) * S)
        _flat_hand(g, side)
        g.open_hand(side, True); setattr(g, 'open_' + side, True)
        g.ik('shoulder' + o, 'elbow' + o, 0.5, W((1.0 if o == 'L' else -1.0, -1.95, 2.75)), W((4 if o == 'L' else -4, 1, 5)))
        if g.kind == 'B': _shield_on_arm(g, o)
        g.sword.matrix_world = Matrix.Translation(W((-2.8 if side == 'L' else 2.8, -1.5, 0.0)) + V((0, 0, 0.3 * S))) @ (g.root.matrix_world.to_3x3().normalized() @ Euler((math.radians(90), 0, math.radians(75))).to_matrix()).to_4x4() @ Matrix.Diagonal((S, S, S, 1))
    elif pose == 'kneel':
        # the knightly kneel: right hand on the sword planted beside the kneeling knee, left forearm resting on the raised knee
        grip = W((-2.05, -0.9, 3.9))
        g.grip_sword('R', grip, up_world=R3((0.08, 0.06, 1)))
        g.ik('shoulderR', 'elbowR', 0.42, grip, W((-3.2, 1.2, 4.6)))
        g.ik('shoulderL', 'elbowL', 0.42, W((0.75, -2.35, 2.55)), W((3.0, 0.8, 3.6)))
        if g.kind == 'B': _shield_lean(g, W((2.5, 0.2, 0.0)))
    bpy.context.view_layer.update()
    return g


def _flat_hand(g, side):
    """turn the wrist so the open palm lies flat (fingers forward, palm down)"""
    bpy.context.view_layer.update()
    wr = g.piv['wrist' + side]; par = wr.parent
    Rw = par.matrix_world.to_3x3().normalized()
    fwd = g.root.matrix_world.to_3x3().normalized() @ V((0, -1, 0))
    # want: local -Z (fingers) -> fwd (horizontal), local -Y (palm front) -> down
    z_ = -fwd; y_ = V((0, 0, 1)); x_ = y_.cross(z_)
    Mw = Matrix((x_, y_, z_)).transposed()
    wr.rotation_mode = 'QUATERNION'; wr.rotation_quaternion = (Rw.inverted() @ Mw).to_quaternion()


def _foot_flat(g, side):
    bpy.context.view_layer.update()
    an = g.piv['ankle' + side]; Rw = an.parent.matrix_world.to_3x3().normalized()
    Mw = g.root.matrix_world.to_3x3().normalized()
    an.rotation_mode = 'QUATERNION'; an.rotation_quaternion = (Rw.inverted() @ Mw).to_quaternion()


def _toe_down(g, side, pitch=70.0):
    """kneeling leg: heel up, toes tucked on the ground (foot pitched toe-down)"""
    bpy.context.view_layer.update()
    an = g.piv['ankle' + side]; Rw = an.parent.matrix_world.to_3x3().normalized()
    Mw = g.root.matrix_world.to_3x3().normalized() @ Euler((math.radians(pitch), 0, 0)).to_matrix()
    an.rotation_mode = 'QUATERNION'; an.rotation_quaternion = (Rw.inverted() @ Mw).to_quaternion()


def _shield_on_arm(g, side):
    bpy.context.view_layer.update()
    el = g.piv['elbow' + side]; S = g.S
    s = 1 if side == 'L' else -1
    M = el.matrix_world.normalized() @ Matrix.Translation((s * 0.55, -0.1, -0.85)) @ Euler((0, 0, math.radians(s * 90))).to_matrix().to_4x4()
    g.shield.matrix_world = M @ Matrix.Diagonal((S, S, S, 1))


def _shield_lean(g, at):
    S = g.S; R_ = g.root.matrix_world.to_3x3().normalized()
    M = Matrix.Translation(V(at) + V((0, 0, 1.25 * S))) @ (R_ @ Euler((math.radians(12), 0, math.radians(70))).to_matrix()).to_4x4()
    g.shield.matrix_world = M @ Matrix.Diagonal((S, S, S, 1))


def giant_dust(g, where='falling', seed=1):
    """awake: dust + pebbles falling off the shoulders; kneel: a dust burst at the knee. returns objects"""
    S = g.S; out = []
    if where == 'falling':
        for side in 'LR':
            p = g.world('shoulder' + side, (0, 0, 0.5))
            m = puff_mat((200, 196, 186), 0.42)
            out += puffs(None, [p + V((0, 0, -k * 6)) for k in range(6)], r=1.6, n=5, seed=seed + (side == 'L'), spread=1.8, flat=0.3, m=m)
            out += chips(None, p + V((0, 0, -22)), 30, 4.0, seed=seed + 5, size=(0.15, 0.45), zmax=24)
    elif where == 'knee':
        p = g.world('kneeR', (0, 0, -0.3)); p.z = g.root.location.z
        out += puffs(None, [p + V((dx, dy, 0)) for dx, dy in ((0, 0), (6, 2), (-6, 2), (4, -5), (-4, -5), (10, -1), (-10, -1), (0, -8))], r=3.8, n=7, seed=seed, spread=3.6, flat=0.55, rgb=(226, 214, 190), alpha=0.5)
        out += chips(None, p + V((0, 0, 1)), 46, 11.0, seed=seed + 9, size=(0.25, 0.8), zmax=9)
    return out


# ====================================================================== 4. THE ORB + PEDESTAL
def orb(state='calm', name='orb'):
    """carved pedestal (3.4 BU) + the floating orb (r 1.05) at 5.2 BU. Root at the ground centre."""
    root = empty(name); R = {'root': root}
    stn = stone('sk_ped', (204, 200, 190), (150, 146, 138), moss=0.3, scale=1.6, crack=0.6)
    G = gold()
    blk(name + '_base0', (3.6, 3.6, 0.5), (0, 0, 0.25), stn, root, bevel=0.08)
    blk(name + '_base1', (2.8, 2.8, 0.45), (0, 0, 0.72), stn, root, bevel=0.08)
    cyl(name + '_shaft', 0.85, 2.0, (0, 0, 1.95), stn, root, seg=8, bevel=0.05, smooth=False, r2=0.7)
    for z in (1.2, 2.6): cyl(name + '_band', 0.95, 0.18, (0, 0, z), G, root, seg=8, smooth=False)
    cyl(name + '_bowl', 0.9, 0.55, (0, 0, 3.15), stn, root, seg=8, bevel=0.06, smooth=False, r2=1.35)
    for k in range(4):
        a = math.radians(45 + 90 * k)
        tube(name + '_prong', [(math.cos(a) * 1.15, math.sin(a) * 1.15, 3.35), (math.cos(a) * 1.35, math.sin(a) * 1.35, 3.9), (math.cos(a) * 0.95, math.sin(a) * 0.95, 4.35)],
             [0.09, 0.08, 0.05], G, root)
    for k in range(4):
        gem_mesh(name + '_pgem', 0.22, (math.cos(math.radians(90 * k)) * 0.9, math.sin(math.radians(90 * k)) * 0.9, 1.95), gem('cyan'), root, rot=(90, 0, 90 * k + 90))
    oc = empty(name + '_orbc', (0, 0, 5.2), root); R['centre'] = oc
    core = sph(name + '_core', 0.62, (0, 0, 0), emit_mat('sk_orb_core', srgb(150, 225, 255), 14.0), oc); core.visible_shadow = False
    shell = sph(name + '_glass', 1.05, (0, 0, 0), None, oc, seg=48, rings=24)
    gm, nt, b = _new('sk_orb_glass')
    b.inputs['Base Color'].default_value = (*srgb(120, 210, 255), 1); b.inputs['Roughness'].default_value = 0.02; b.inputs['Coat Weight'].default_value = 1.0
    b.inputs['Emission Color'].default_value = (*srgb(90, 190, 255), 1); b.inputs['Emission Strength'].default_value = 2.2
    b.inputs['Alpha'].default_value = 0.55
    shell.data.materials.append(gm); shell.visible_shadow = False
    glow = sph(name + '_halo', 1.9, (0, 0, 0), glow_shell('sk_orb_halo', srgb(140, 215, 255), 3.0, power=3.0, alpha=0.9), oc); glow.visible_shadow = False
    rings = []
    for i, (rx, ry) in enumerate(((70, 10), (-35, 60), (20, -65))):
        rings.append(torus(name + '_ring%d' % i, 1.38 + 0.12 * i, 0.045, (0, 0, 0), G, oc, rot=(rx, ry, 0), seg=64, rseg=8))
    for i in range(3):
        a = 2.1 * i
        sph(name + '_bead', 0.11, (math.cos(a) * 1.5, math.sin(a) * 1.5, 0.3 * i - 0.3), emit_mat('sk_orb_bead', srgb(255, 214, 110), 12.0), oc)
    L = bpy.data.lights.new(name + '_light', 'POINT'); L.energy = 1500; L.color = (0.6, 0.85, 1.0); L.shadow_soft_size = 1.0
    lo = link(bpy.data.objects.new(name + '_light', L)); lo.parent = oc
    R.update(core=core, shell=shell, glow=glow, rings=rings, light=lo, burst=[])
    orb_state(R, state)
    return R


def orb_state(R, state):
    for o in R['burst']:
        try: bpy.data.objects.remove(o, do_unlink=True)
        except Exception: pass
    R['burst'] = []
    whole = state == 'calm'
    if state == 'gone': R['light'].data.energy = 0
    for o in [R['core'], R['shell'], R['glow']] + R['rings']: o.hide_render = not whole
    for o in R['centre'].children:
        if 'bead' in o.name: o.hide_render = not whole
    if state == 'burst':
        oc = R['centre']
        flash = sph('orb_flash', 0.9, (0, 0, 0), emit_mat('sk_flash', srgb(255, 250, 235), 30.0), oc); flash.visible_shadow = False
        fl2 = sph('orb_flash2', 3.2, (0, 0, 0), glow_shell('sk_flash_halo', srgb(150, 215, 255), 3.0, power=2.4, alpha=0.7), oc); fl2.visible_shadow = False
        R['burst'] = [flash, fl2] + sparks(oc, (0, 0, 0), n=1050, r=(1.5, 26.0), seed=8, size=0.075, streak=1.6, strength=5.0)
        ring = torus('orb_shock', 7.0, 0.22, (0, 0, 0), glow_shell('sk_shock', srgb(170, 225, 255), 2.5, power=1.4, alpha=0.55), oc, rot=(80, 0, 0), seg=64, rseg=10)
        ring.visible_shadow = False; R['burst'].append(ring)
        R['light'].data.energy = 9000
    else:
        R['light'].data.energy = 1500


# ====================================================================== 5. ARMOR + WINGS OF LIGHT (on a Cast v2 person)
def light_mat(name='sk_lightplate', strength=2.6):
    if name in MATS: return MATS[name]
    m, nt, b = _new(name); N = nt.nodes; L = nt.links
    b.inputs['Base Color'].default_value = (*srgb(255, 236, 180), 1); b.inputs['Roughness'].default_value = 0.25; b.inputs['Metallic'].default_value = 0.6
    b.inputs['Coat Weight'].default_value = 1.0
    lw = N.new('ShaderNodeLayerWeight'); lw.inputs['Blend'].default_value = 0.35
    mr = N.new('ShaderNodeMapRange'); mr.inputs['To Min'].default_value = strength * 0.55; mr.inputs['To Max'].default_value = strength * 2.2
    L.new(lw.outputs['Facing'], mr.inputs['Value']); L.new(mr.outputs[0], b.inputs['Emission Strength'])
    b.inputs['Emission Color'].default_value = (*srgb(255, 214, 130), 1)
    MATS[name] = m; return m


def _lbox(o):
    """local bounds of a mesh object (min, max)"""
    vs = [V(c) for c in o.bound_box]
    return V([min(v[i] for v in vs) for i in range(3)]), V([max(v[i] for v in vs) for i in range(3)])


def armor(person, name='armor'):
    """simple plate shapes of light over the Cast v2 body blocks (torso, arms, legs); parented to the parts"""
    O = bpy.data.objects; n = person.n; m = light_mat(); out = []
    G = emit_mat('sk_armor_edge', srgb(255, 250, 225), 8.0)
    t = O[n + 'T']; lo, hi = _lbox(t); c = (lo + hi) / 2; sz = hi - lo
    out.append(blk(name + '_chest', (sz.x * 1.1, sz.y * 1.12, sz.z * 0.62), (c.x, c.y, hi.z - sz.z * 0.31), m, t, bevel=min(sz) * 0.08, seg=2))
    out.append(blk(name + '_ridge', (sz.x * 0.12, sz.y * 0.2, sz.z * 0.55), (c.x, lo.y - sz.y * 0.06, hi.z - sz.z * 0.32), G, t, bevel=min(sz) * 0.03))
    out.append(blk(name + '_belt', (sz.x * 1.12, sz.y * 1.14, sz.z * 0.16), (c.x, c.y, lo.z + sz.z * 0.18), G, t, bevel=min(sz) * 0.03))
    gem_mesh(name + '_gem', sz.x * 0.11, (c.x, lo.y - sz.y * 0.1, hi.z - sz.z * 0.28), gem('cyan'), t, rot=(90, 0, 0))
    for s in ('AL', 'AR'):
        a = O[n + s]; lo, hi = _lbox(a); c = (lo + hi) / 2; sz = hi - lo
        out.append(blk(name + '_paul' + s, (sz.x * 1.5, sz.y * 1.35, sz.z * 0.3), (c.x + (0.1 if s == 'AL' else -0.1) * sz.x, c.y, hi.z - sz.z * 0.08), m, a, bevel=min(sz) * 0.2, seg=2))
        out.append(blk(name + '_brace' + s, (sz.x * 1.16, sz.y * 1.16, sz.z * 0.34), (c.x, c.y, lo.z + sz.z * 0.28), m, a, bevel=min(sz) * 0.1, seg=2))
    for s in ('LL', 'LR'):
        a = O.get(n + s)
        if a is None: continue
        lo, hi = _lbox(a); c = (lo + hi) / 2; sz = hi - lo
        out.append(blk(name + '_greave' + s, (sz.x * 1.14, sz.y * 1.18, sz.z * 0.5), (c.x, c.y, lo.z + sz.z * 0.3), m, a, bevel=min(sz) * 0.1, seg=2))
        out.append(blk(name + '_knee' + s, (sz.x * 0.8, sz.y * 0.4, sz.z * 0.16), (c.x, lo.y - sz.y * 0.1, lo.z + sz.z * 0.58), G, a, bevel=min(sz) * 0.05))
    for o in out: o.visible_shadow = False
    return out


def feather_mat(name='sk_feather', glow=1.0):
    """soft warm-white feather: barbs (fine diagonal lines), a cream rachis down the middle, ragged soft edges (alpha),
    light coming through when backlit (translucent), and a gentle gold-white glow only on the rims and tips. UV: u along (0 base -> 1 tip), v across"""
    if name in MATS: return MATS[name]
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; nt.nodes.clear(); N = nt.nodes; L = nt.links
    def mth(op, a_, b_=None, v=None):
        n_ = N.new('ShaderNodeMath'); n_.operation = op
        for i, x in enumerate((a_, b_)):
            if x is None: continue
            if isinstance(x, (int, float)): n_.inputs[i].default_value = x
            else: L.new(x, n_.inputs[i])
        return n_.outputs[0]
    def mr(x, a0, a1, b0=0.0, b1=1.0, smooth=True):
        n_ = N.new('ShaderNodeMapRange'); n_.interpolation_type = 'SMOOTHSTEP' if smooth else 'LINEAR'
        n_.inputs['From Min'].default_value = a0; n_.inputs['From Max'].default_value = a1; n_.inputs['To Min'].default_value = b0; n_.inputs['To Max'].default_value = b1
        L.new(x, n_.inputs['Value']); return n_.outputs[0]
    out = N.new('ShaderNodeOutputMaterial')
    uvn = N.new('ShaderNodeUVMap'); sx = N.new('ShaderNodeSeparateXYZ'); L.new(uvn.outputs[0], sx.inputs[0])
    u, v = sx.outputs['X'], sx.outputs['Y']
    c = mth('SUBTRACT', v, 0.5); ac = mth('ABSOLUTE', c); edge = mth('MULTIPLY', ac, 2.0)             # 0 at the rachis, 1 at the edge
    # noise for ragged barbs + soft variation
    cmb = N.new('ShaderNodeCombineXYZ'); L.new(mth('MULTIPLY', u, 3.0), cmb.inputs[0]); L.new(mth('MULTIPLY', v, 14.0), cmb.inputs[1])
    nz = N.new('ShaderNodeTexNoise'); nz.inputs['Scale'].default_value = 4.0; nz.inputs['Detail'].default_value = 5.0; L.new(cmb.outputs[0], nz.inputs['Vector'])
    # barbs: lines angled away from the rachis
    bc = mth('ADD', mth('MULTIPLY', u, 46.0), mth('MULTIPLY', edge, 9.0))
    bw = mth('SINE', mth('MULTIPLY', bc, 6.2832)); barb = mth('MULTIPLY_ADD', bw, 0.5, 0.5)
    # gaps between barb clumps near the edges (split vanes)
    split = mr(mth('ADD', nz.outputs['Fac'], mth('MULTIPLY', edge, 0.45)), 0.86, 0.98, 0.0, 1.0)
    # rachis
    rach = mth('MULTIPLY', mr(ac, 0.0, 0.035, 1.0, 0.0), mr(u, 0.9, 0.99, 1.0, 0.0))
    # colour: warm white vane, faint grey in the barb grooves, cream rachis, a touch warmer toward the base
    base = N.new('ShaderNodeMix'); base.data_type = 'RGBA'; L.new(barb, base.inputs['Factor'])
    base.inputs[6].default_value = (*srgb(226, 229, 236), 1); base.inputs[7].default_value = (*srgb(250, 252, 255), 1)
    col2 = N.new('ShaderNodeMix'); col2.data_type = 'RGBA'; L.new(rach, col2.inputs['Factor']); L.new(base.outputs[2], col2.inputs[6])
    col2.inputs[7].default_value = (*srgb(244, 240, 230), 1)
    fa = N.new('ShaderNodeAttribute'); fa.attribute_type = 'GEOMETRY'; fa.attribute_name = 'fd'
    fs = N.new('ShaderNodeSeparateColor'); L.new(fa.outputs['Color'], fs.inputs[0])
    tint = N.new('ShaderNodeMix'); tint.data_type = 'RGBA'; tint.blend_type = 'MULTIPLY'; tint.inputs['Factor'].default_value = 1.0
    L.new(col2.outputs[2], tint.inputs[6]); tcol = N.new('ShaderNodeCombineColor'); L.new(fs.outputs[0], tcol.inputs[0]); L.new(fs.outputs[0], tcol.inputs[1])
    L.new(mth('MULTIPLY', fs.outputs[0], 0.985), tcol.inputs[2]); L.new(tcol.outputs[0], tint.inputs[7])
    bsdf = N.new('ShaderNodeBsdfPrincipled'); L.new(tint.outputs[2], bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = 0.62; bsdf.inputs['Sheen Weight'].default_value = 0.6; bsdf.inputs['Sheen Roughness'].default_value = 0.4
    bp = N.new('ShaderNodeBump'); bp.inputs['Strength'].default_value = 0.22; bp.inputs['Distance'].default_value = 0.02
    L.new(mth('ADD', mth('MULTIPLY', barb, 0.6), mth('MULTIPLY', rach, 1.5)), bp.inputs['Height']); L.new(bp.outputs['Normal'], bsdf.inputs['Normal'])
    tl = N.new('ShaderNodeBsdfTranslucent'); tl.inputs['Color'].default_value = (*srgb(246, 249, 255), 1)
    mxs = N.new('ShaderNodeMixShader'); mxs.inputs[0].default_value = 0.28; L.new(bsdf.outputs[0], mxs.inputs[1]); L.new(tl.outputs[0], mxs.inputs[2])
    # rim + tip glow (gold-white), low
    rim = mth('MAXIMUM', mr(edge, 0.7, 0.97), mr(u, 0.82, 0.99))
    lw = N.new('ShaderNodeLayerWeight'); lw.inputs['Blend'].default_value = 0.4
    fr = mth('MULTIPLY_ADD', lw.outputs['Fresnel'], 0.8, 0.45)
    es = mth('MULTIPLY', mth('MULTIPLY', mth('MULTIPLY', rim, fr), fs.outputs[1]), 2.0 * glow)
    es = mth('ADD', es, 0.06 * glow)
    em = N.new('ShaderNodeEmission'); em.inputs['Color'].default_value = (*srgb(255, 244, 218), 1); L.new(es, em.inputs['Strength'])
    add = N.new('ShaderNodeAddShader'); L.new(mxs.outputs[0], add.inputs[0]); L.new(em.outputs[0], add.inputs[1])
    # alpha: soft ragged edges, rounded tip, slightly see-through right at the edge
    al_e = mr(mth('ADD', edge, mth('MULTIPLY', mth('SUBTRACT', nz.outputs['Fac'], 0.5), 0.22)), 0.8, 0.99, 1.0, 0.0)
    al_t = mr(u, 0.955, 1.0, 1.0, 0.0)
    al = mth('MULTIPLY', mth('MULTIPLY', al_e, al_t), mth('SUBTRACT', 1.0, mth('MULTIPLY', split, 0.85)))
    tr = N.new('ShaderNodeBsdfTransparent'); mx = N.new('ShaderNodeMixShader')
    L.new(al, mx.inputs[0]); L.new(tr.outputs[0], mx.inputs[1]); L.new(add.outputs[0], mx.inputs[2]); L.new(mx.outputs[0], out.inputs['Surface'])
    MATS[name] = m; return m


WING_SHAPES = {   # leading edge in wing-plane units of the span: shoulder, elbow, wrist, hand tip; lift = how far the leading edge rises
    'up':   ((0.04, 0.00), (0.30, 0.15), (0.56, 0.30), (0.66, 0.35)),
    'half': ((0.04, 0.00), (0.31, 0.10), (0.58, 0.19), (0.68, 0.23)),
    'open': ((0.04, 0.00), (0.32, 0.05), (0.60, 0.09), (0.70, 0.11)),
}


def wings(person, name='wings', span=19.0, spread='up', glow=1.0, halo=True):
    """two real feathered wings of light (each ~span BU from the shoulder blade to the tip) from the upper back.
    A solid leading edge (shoulder -> elbow -> wrist -> hand), ~10 primaries fanning from the hand (longest near the tip, separated
    'finger' tips), 12 secondaries along the trailing edge, tertials + scapulars by the body, three rows of coverts over the
    leading edge (both faces). Each feather is a tapered, slightly curved, cupped vane with a raised rachis."""
    O = bpy.data.objects; t = O[person.n + 'T']; lo, hi = _lbox(t)
    bpy.context.view_layer.update()
    anchor = t.matrix_world @ V(((lo.x + hi.x) / 2, hi.y + 0.05, hi.z - (hi.z - lo.z) * 0.22))
    root = empty(name)          # world space, turned with the person: +X / -X out to the sides, +Z up, +Y = behind him
    root.matrix_world = Matrix.Translation(anchor) @ person.root.matrix_world.to_3x3().normalized().to_4x4()
    FM = feather_mat(glow=glow)
    LEm = pmat('sk_wing_edge', srgb(248, 250, 255), 0.55, emit=srgb(255, 244, 218), estr=0.3 * glow)
    Lw = span
    S_, E_, W_, H_ = [V((a_, b_)) for a_, b_ in WING_SHAPES[spread]]
    rr = random.Random(17)
    out = []

    def lerp(p, q, t_): return p + (q - p) * t_

    for sgn in (-1, 1):
        def F3(a2, b2, dep=0.0):
            """wing plane (a out, b up; units of span) -> wing-root space: swept back and gently cambered; dep = along +Y (dorsal / behind)"""
            y = Lw * (0.05 + 0.10 * a2 + 0.05 * a2 * a2) + Lw * 0.035 * math.sin(math.pi * min(1.0, max(0.0, a2))) + dep
            return V((sgn * a2 * Lw, y, b2 * Lw))
        bm = bmesh.new(); ul = bm.loops.layers.uv.new('UVMap'); fdl = bm.loops.layers.float_color.new('fd')

        def feather(base2, ang, length, width, dep, kind='flight', curv=0.05, asym=0.5, emarg=False, n=10, twin=False):
            """build one feather in the wing plane: base2 (2D), ang (deg, 0 = straight out, 90 = up), length / width in span units"""
            for side in ((1, -1) if twin else (1,)):
                jit = 2.5 if kind != 'covert' else 6.0
                ang_ = math.radians(ang + rr.uniform(-jit, jit)); L_ = length * (rr.uniform(0.95, 1.05) if kind != 'covert' else rr.uniform(0.84, 1.14))
                base2 = base2 + (V((rr.uniform(-0.006, 0.006), rr.uniform(-0.006, 0.006))) if kind == 'covert' else V((0, 0)))
                d2 = V((math.cos(ang_), math.sin(ang_))); p2 = V((-d2.y, d2.x))     # p2 = toward the leading side
                rows = []
                tint_ = rr.uniform(0.9, 1.0); gl_ = {'flight': 1.0, 'square': 0.8}.get(kind, 0.25) * rr.uniform(0.7, 1.0)
                cupk = 0.10 if kind != 'covert' else 0.04
                for i in range(n + 1):
                    t_ = i / n
                    c2 = base2 + d2 * L_ * t_ - p2 * curv * L_ * t_ * t_
                    if kind == 'flight':
                        w_ = width * (0.45 + 0.55 * min(1.0, t_ / 0.12) ** 0.7)
                        if t_ > 0.72: w_ *= math.sqrt(max(0.0, 1 - ((t_ - 0.72) / 0.28) ** 2)) * 0.85 + 0.15 * (1 - t_) / 0.28
                        if emarg and t_ > 0.55: w_ *= 0.72
                    elif kind == 'square':
                        w_ = width * (0.5 + 0.5 * min(1.0, t_ / 0.12) ** 0.7)
                        if t_ > 0.86: w_ *= math.sqrt(max(0.0, 1 - ((t_ - 0.86) / 0.14) ** 2)) * 0.9 + 0.1
                    else:      # covert: parallel-sided vane, rounded point
                        w_ = width * (0.55 + 0.45 * min(1.0, t_ / 0.2) ** 0.7)
                        if t_ > 0.55: w_ *= math.sqrt(max(0.0, 1 - ((t_ - 0.55) / 0.45) ** 2)) * 0.9 + 0.1 * (1 - t_)
                    wl, wr = w_ * asym, w_ * (1 - asym)          # leading vane narrower for the primaries
                    row = []
                    for x in (-1.0, -0.5, 0.0, 0.5, 1.0):
                        off = (x * wr if x < 0 else x * wl)
                        q2 = c2 + p2 * off
                        cup = (1 - x * x) * w_ * cupk * Lw + (0.003 * Lw * width / 0.07 if x == 0 else 0.0)
                        row.append(bm.verts.new(F3(q2.x, q2.y, side * (dep + cup))))
                    rows.append(row)
                for i in range(n):
                    for j in range(4):
                        f = bm.faces.new((rows[i][j], rows[i][j + 1], rows[i + 1][j + 1], rows[i + 1][j]))
                        for lp in f.loops:
                            ii = i if lp.vert in rows[i] else i + 1
                            jj = rows[ii].index(lp.vert)
                            lp[ul].uv = (ii / n, jj / 4); lp[fdl] = (tint_, gl_, 0.0, 1.0)

        dl = 0.0025 * Lw
        # primaries: 10 from the hand (wrist -> hand tip), the outer ones longest and pointing out-up; separated finger tips
        P_LEN = (0.29, 0.31, 0.33, 0.36, 0.39, 0.42, 0.45, 0.47, 0.47, 0.43)
        lift = math.degrees(math.atan2((H_ - W_).y, (H_ - W_).x))
        for i in range(10):
            t_ = i / 9
            base2 = lerp(W_, H_, t_)
            ang = -68 + (lift + 6 + 68) * (t_ ** 0.9)
            feather(base2, ang, P_LEN[i], 0.068 - 0.012 * t_, dl * (i - 5) * 0.4, 'flight', curv=0.07, asym=0.36, emarg=i >= 6, n=12)
        # secondaries: 12 along the forearm (wrist -> elbow), pointing down, squarer
        for j in range(12):
            t_ = j / 11
            base2 = lerp(W_, E_, t_ * 0.98) + V((0, -0.006))
            feather(base2, -76 - 18 * t_, 0.30 - 0.03 * t_, 0.078, -dl * 2 + dl * 0.3 * (j % 2), 'square', curv=0.03, asym=0.45, n=10)
        # tertials + scapulars by the body
        for k in range(5):        # tertials: broad near the body but angled out, so the kid's back shows between the wings
            t_ = k / 4
            feather(lerp(E_, S_, 0.1 + 0.62 * t_), -96 + 22 * t_, 0.26 - 0.08 * t_, 0.08, -dl * 3, 'square', curv=0.02, n=9)
        for k in range(7):
            t_ = k / 6
            feather(lerp(S_, E_, 0.15 + 0.45 * t_) + V((0, -0.02)), -70 - 20 * t_, 0.12 - 0.02 * t_, 0.05, dl * 2, 'covert', n=7, twin=True)
        # coverts: greater (over the secondaries), primary coverts (over the primaries), median, lesser (on the leading edge), marginal
        for j in range(13):
            t_ = j / 12
            feather(lerp(W_, E_, t_ * 0.98) + V((0, -0.03)), -78 - 16 * t_, 0.15, 0.05, dl * 4, 'covert', n=8, twin=True)
        for i in range(9):
            t_ = i / 8
            feather(lerp(W_, H_, t_) + V((-0.005, -0.006)), -60 + (lift + 70) * t_, 0.16 - 0.02 * t_, 0.046, dl * 4, 'covert', n=8, twin=True)
        for j in range(24):
            t_ = j / 23
            feather(lerp(H_, S_, t_ * 0.96) + V((0, -0.018)), -72 - 18 * t_ + (lift * (1 - t_) * 0.5), 0.11, 0.034, dl * 6, 'covert', n=7, twin=True)
        for row_ in range(3):
            for j in range(30):
                t_ = (j + 0.33 * row_) / 29
                p_ = lerp(H_, S_, min(1.0, t_)) if t_ < 1 else S_
                feather(p_ + V((0, 0.012 - 0.009 * row_)), -80 - 10 * t_ + lift * 0.4 * (1 - t_), 0.075 - 0.012 * row_, 0.024, dl * (8 + 2 * row_), 'covert', n=6, twin=True)
        bm.normal_update()
        o = mesh_obj(name + ('_L' if sgn > 0 else '_R'), bm, FM, root, True); o.visible_shadow = True; out.append(o)
        # solid leading edge (a rounded arm of light under the small feathers)
        pts = [F3(p_.x, p_.y + 0.004) for p_ in (S_, lerp(S_, E_, 0.5), E_, lerp(E_, W_, 0.5), W_, H_)]
        tube(name + '_edge', pts, [0.017 * Lw, 0.016 * Lw, 0.014 * Lw, 0.012 * Lw, 0.01 * Lw, 0.004 * Lw], LEm, root, res=6, bev=6)
        if halo:      # soft bloom halo behind each wing
            c3 = F3(0.52, 0.12, 0.06 * Lw)
            bmh = bmesh.new(); bmesh.ops.create_uvsphere(bmh, u_segments=32, v_segments=16, radius=1.0)
            ho = mesh_obj(name + '_halo', bmh, add_glow('sk_wing_halo', srgb(255, 246, 228), 0.32 * glow, power=4.0), root, True)
            ho.location = F3(0.5, 0.1, 0.12 * Lw); ho.scale = (0.56 * Lw, 0.26 * Lw, 0.36 * Lw); ho.visible_shadow = False
    L = bpy.data.lights.new(name + '_light', 'POINT'); L.energy = 700 * glow; L.color = (1.0, 0.98, 0.95); L.shadow_soft_size = 3.0
    lo_ = link(bpy.data.objects.new(name + '_light', L)); lo_.parent = root; lo_.location = (0, -3.0, 2.0)
    return root


def swirl(parent, centre, radius=3.0, height=6.0, n=260, seed=3, turns=2.2):
    """sparks swirling round a person (becoming armor)"""
    rr = random.Random(seed); bm = bmesh.new()
    for k in range(n):
        t = rr.random(); a = 2 * math.pi * (turns * t + rr.uniform(-0.05, 0.05))
        r_ = radius * (0.7 + 0.4 * rr.random()) * (1 - 0.3 * t)
        p = V(centre) + V((math.cos(a) * r_, math.sin(a) * r_, height * t))
        d = V((-math.sin(a), math.cos(a), 0.25)).normalized(); s = rr.uniform(0.03, 0.07); L_ = s * rr.uniform(3, 7)
        M = Matrix.Translation(p) @ V((0, 0, 1)).rotation_difference(d).to_matrix().to_4x4() @ Matrix.Diagonal((s, s, L_, 1))
        bmesh.ops.create_icosphere(bm, subdivisions=1, radius=1.0, matrix=M)
    o = mesh_obj('swirl', bm, emit_mat('sk_swirl', srgb(255, 226, 140), 20.0), parent, True); o.visible_shadow = False
    return o

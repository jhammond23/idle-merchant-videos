# skyknight scenes: Town Square (the chest) and the Crown Isle (the highest Sky Isle: plaza, two giants, the orb), cast dressing, bloom
import bpy, math, os, sys, random
from mathutils import Vector, Matrix, Euler
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, '/tmp/claude-0/tv/skyknight/build/models/src')
import sk_lib as F
import sk_models as M
V = Vector
P = {}
KIT = {}

# Crown Isle: a copy of the Sky Isles' big island (A) lifted high above the others, south of the hero island
CI = V((-30.0, -330.0, 0.0))        # where island A's centre goes (x, y)
CI_LIFT = 118.0                     # z added to island A
CI_SCALE = 1.25
PLAZA_R = 50.0


def setup(setname, samples=8, v3=(), res=(1080, 1920)):
    global P
    os.environ['FPRES'] = '%dx%d' % res
    F.RW, F.RH = res
    P = F.init(setname, 'DAY', samples=samples, v3=v3)
    F.SC.render.resolution_x, F.SC.render.resolution_y = res
    F.preset('DAY')
    for p in P.values(): p.hide()
    dress()
    return P


def dress():
    """Cast v2 kids for this film (dressing only)"""
    O = bpy.data.objects
    if 'girl' in P:     # Tara: no sword on her back (she carries the wind bow)
        for nm in ('gsword',):
            o = O.get(nm)
            if o: o.hide_render = True; o['keep_hidden'] = 1
    if 'bacon' in P:    # Pip: the smallest of the four
        P['bacon'].root.scale = (0.78,) * 3; P['bacon'].s = 0.78
    if 'big' in P:      # Gus: epic purple shirt (the lead keeps the only orange)
        P['big'].tint(shirt=(112, 58, 168))


# ---------------------------------------------------------------- weapons in hands
def give(k, what, **kw):
    p = P[k]
    if what == 'handle':
        h = M.handle(k + '_handle', glow=kw.get('glow', 0.6)); M.hold(h, p, kw.get('side', 'R'), direction=kw.get('dir', (0, 0, 1)), slide=kw.get('slide', 0.0)); return h
    if what == 'bow':
        b = M.bow(k + '_bow'); b.scale = (kw.get('scale', 1.0),) * 3
        M.hold(b, p, kw.get('side', 'L'), direction=kw.get('dir', (0, 0, 1)), spin=kw.get('spin', 0)); return b
    if what == 'fist':
        f = M.stone_fist(k + '_fist'); f.scale = (kw.get('scale', 1.0),) * 3
        side = kw.get('side', 'R'); arm = getattr(p, 'arm' + side)
        bpy.context.view_layer.update()
        up = (arm.matrix_world.translation - p.hand(side)).normalized()
        M.hold(f, p, side, direction=kw.get('dir', up), spin=kw.get('spin', 0), slide=kw.get('slide', -0.1))
        hd = bpy.data.objects[p.n + 'Hd' + side]; hd.hide_render = True
        return f
    if what == 'sling':
        s = M.slingshot(k + '_sling'); s.scale = (kw.get('scale', 1.0),) * 3
        M.hold(s, p, kw.get('side', 'R'), direction=kw.get('dir', (0, 0, 1)), spin=kw.get('spin', 0)); return s


# ---------------------------------------------------------------- Crown Isle (sky_isles set)
def crown_isle():
    """copy island A's meshes (linked data) high above the others; returns the plaza centre"""
    src = bpy.data.objects['SI Island A']
    root = bpy.data.objects.new('CI Crown Isle', None); F.SC.collection.objects.link(root)
    for c in src.children:
        if c.type != 'MESH': continue
        n = c.copy(); F.SC.collection.objects.link(n); n.parent = root; n.matrix_world = c.matrix_world.copy()
    A = V((6.0 * 3.3, 42.0 * 3.3, 0.0))
    root.matrix_world = Matrix.Translation(V((CI.x, CI.y, CI_LIFT))) @ Matrix.Diagonal((CI_SCALE, CI_SCALE, CI_SCALE, 1)) @ Matrix.Translation(-A)
    bpy.context.view_layer.update()
    # top height at the centre (ray down)
    dg = bpy.context.evaluated_depsgraph_get()
    zc = -1e9
    for i in range(-5, 6):
        for j in range(-5, 6):
            x, y = CI.x + i * PLAZA_R / 5, CI.y + j * PLAZA_R / 5
            if math.hypot(x - CI.x, y - CI.y) > PLAZA_R + 1: continue
            hit, loc, *_ = F.SC.ray_cast(dg, V((x, y, CI_LIFT + 200)), V((0, 0, -1)))
            if hit: zc = max(zc, loc.z)
    if zc < -1e8: zc = CI_LIFT + 8
    KIT['isle'] = root
    pc = V((CI.x, CI.y, zc + 0.35))
    plaza(pc)
    KIT['pc'] = pc
    return pc


def ground_z(x, y, z0=None):
    dg = bpy.context.evaluated_depsgraph_get()
    hit, loc, *_ = F.SC.ray_cast(dg, V((x, y, (z0 or KIT['pc'].z) + 60)), V((0, 0, -1)))
    return loc.z if hit else KIT['pc'].z


def plaza(pc, r=PLAZA_R):
    """a round flagstone plaza with a carved rim, broken pillars, steps at the south; a skirt hides the hill under it"""
    import bmesh
    root = M.empty('CI Plaza', tuple(pc))
    flag = bpy.data.materials.get('BL Flagstones') or M.stone('sk_flag', (190, 184, 170), (140, 134, 122), moss=0.2)
    stn = M.stone('sk_plaza', (206, 200, 186), (156, 150, 138), moss=0.35, scale=0.5, crack=0.7)
    bm = bmesh.new()
    bmesh.ops.create_circle(bm, cap_ends=True, segments=96, radius=r)
    uv = bm.loops.layers.uv.new('UVMap')
    for f in bm.faces:
        for lp in f.loops: lp[uv].uv = (lp.vert.co.x / 9.0, lp.vert.co.y / 9.0)
    o = M.mesh_obj('CI plaza top', bm, flag, root, False)
    M.cyl('CI plaza skirt', r, 12.0, (0, 0, -6.05), stn, root, seg=96, smooth=True)
    # rim: a ring of low carved blocks with gaps, gold inlay ring
    rr = random.Random(4)
    for k in range(48):
        a = 2 * math.pi * k / 48
        if -0.36 < math.atan2(math.sin(a + math.pi / 2), math.cos(a + math.pi / 2)) < 0.36: continue   # opening at the south (steps)
        M.blk('CI rim', (6.0, 1.6, 1.1 + rr.uniform(-0.1, 0.25)), (math.cos(a) * (r - 0.6), math.sin(a) * (r - 0.6), 0.5), stn, root, rot=(0, 0, math.degrees(a) + 90), bevel=0.15, jit=0.05, seed=k)
    M.torus('CI inlay', r * 0.42, 0.12, (0, 0, 0.02), M.gold(), root, seg=96, rseg=6).scale = (1, 1, 0.3)
    M.torus('CI inlay2', r * 0.78, 0.12, (0, 0, 0.02), M.gold(), root, seg=128, rseg=6).scale = (1, 1, 0.3)
    # broken pillars round the edge (behind the giants: north half)
    for k, a in enumerate((30, 55, 80, 100, 125, 150, 210, 330)):
        aa = math.radians(a); h = rr.uniform(8, 22) if k % 3 else rr.uniform(26, 34)
        x, y = math.cos(aa) * (r + 6), math.sin(aa) * (r + 6)
        if KIT.get('no_north_pillars') and 70 <= a <= 110: continue
        M.cyl('CI pillar base', 2.6, 1.6, (x, y, 0.4), stn, root, seg=8, smooth=False, bevel=0.1)
        M.cyl('CI pillar', 1.9, h, (x, y, 1.2 + h / 2), stn, root, seg=12, smooth=False, bevel=0.08)
        if h > 25: M.blk('CI pillar cap', (5.0, 5.0, 1.6), (x, y, 1.2 + h + 0.8), stn, root, bevel=0.15, rot=(0, 0, a))
    # south steps down to the grass
    for i in range(4):
        M.blk('CI step', (16.0, 2.4, 0.5), (0, -r - 0.6 - 2.2 * i, -0.3 - 0.55 * i), stn, root, bevel=0.1)
    # grass + flower bushes round the rim
    for k in range(14):
        a = rr.uniform(0, 2 * math.pi); d = r + rr.uniform(3, 14)
        x, y = pc.x + math.cos(a) * d, pc.y + math.sin(a) * d
        if abs(math.cos(a)) < 0.3 and math.sin(a) < 0: continue
        z = ground_z(x, y, pc.z)
        M.bush(None, (x, y, z), r=rr.uniform(1.8, 3.2), seed=k)
    KIT['plaza'] = root
    return root


def giants(pc, poses=('guard', 'guard'), eyes=False, spread=22.0, back=14.0, rot=(0.0, 0.0), extra=({}, {})):
    ga = KIT.get('gA') or M.Giant('gA', 'A'); gb = KIT.get('gB') or M.Giant('gB', 'B')
    KIT['gA'], KIT['gB'] = ga, gb
    M.giant_pose(ga, poses[0], pc.x - spread, pc.y + back, pc.z, rot=rot[0], extra=extra[0]); ga.eyes(eyes)
    M.giant_pose(gb, poses[1], pc.x + spread, pc.y + back, pc.z, rot=rot[1], extra=extra[1]); gb.eyes(eyes)
    return ga, gb


def orb(pc, state='calm', dy=10.0):
    if 'orb' in KIT:
        M.orb_state(KIT['orb'], state)
    else:
        KIT['orb'] = M.orb(state)
    KIT['orb']['root'].location = (pc.x, pc.y + dy, pc.z)
    return KIT['orb']


# ---------------------------------------------------------------- Town Square chest
TS_CHEST = V((4.0, 14.0, 0.0))


def town_chest(state='closed'):
    c = M.chest(state); c['root'].location = TS_CHEST
    KIT['chest'] = c
    return c


# ---------------------------------------------------------------- light, bloom, render
def sun(az=None, el=None, energy=None):
    s = bpy.data.objects.get('SI Sun DAY') or bpy.data.objects.get('TS Sun DAY')
    if s is None: return None
    if az is not None:
        a, e = math.radians(az), math.radians(el)
        d = V((math.sin(a) * math.cos(e), math.cos(a) * math.cos(e), -math.sin(e)))      # direction the light travels
        s.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler()
    if energy is not None: s.data.energy = energy
    return s


def bloom(threshold=1.6, strength=0.22, size=0.4):
    s = F.SC
    ng = bpy.data.node_groups.new('SKComp', 'CompositorNodeTree'); s.compositing_node_group = ng
    ng.interface.new_socket('Image', in_out='OUTPUT', socket_type='NodeSocketColor')
    N = ng.nodes; L = ng.links
    rl = N.new('CompositorNodeRLayers'); out = N.new('NodeGroupOutput')
    g = N.new('CompositorNodeGlare')
    try: g.inputs['Type'].default_value = 'Bloom'
    except Exception as e: print('glare type', e)
    for k, v in (('Threshold', threshold), ('Strength', strength), ('Size', size)):
        if k in g.inputs: g.inputs[k].default_value = v
    L.new(rl.outputs['Image'], g.inputs['Image']); L.new(g.outputs['Image'], out.inputs[0])
    return g


def render(path, samples=None):
    F.sync()
    for o in bpy.data.objects:
        if o.get('keep_hidden'): o.hide_render = True
    return F.render(path, samples=samples)

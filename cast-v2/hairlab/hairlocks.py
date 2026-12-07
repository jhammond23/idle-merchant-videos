"""Designed hair locks (Claude, 12-06, v3). Instead of random spikes: ~25 hand-placed locks per hairstyle, each a wide curved
ribbon (crescent cross-section, widest ~30 %, sharp tip) that hugs the head and flicks out at the end, with painted strand
lines (UV stripes + bump), a root->tip gradient, a shine ring and anisotropic highlights along the lock.
Head-local frame: refl head = rounded cylinder R 0.6, half-height 0.6, bevel 0.22; front of the face is -Y.
A lock is (root_az_deg, root_z, tip_az_deg, tip_z, width, opts) with opts: vol (lift mid-lock), flick (tip out), len (overshoot),
th (thickness), up (for spikes: tip offset vector)."""
import bpy, bmesh, math, random
from mathutils import Vector
from hairgen import sdf, grad, push_out, hairline, azim


def surf(a_deg, z, margin):
    a = math.radians(a_deg)
    p = Vector((math.sin(a) * 0.6, -math.cos(a) * 0.6, z))
    return push_out(p * 0.5, margin)   # start inside, push to the shell


CROWN = Vector((0.0, 0.12, 0.62))


def shell_point(d, margin):
    lo, hi = 0.0, 2.0
    for _ in range(30):
        mid = (lo + hi) / 2
        if sdf(d * mid) < margin: lo = mid
        else: hi = mid
    return d * hi


def slerp(a, b, t):
    om = math.acos(max(-1.0, min(1.0, a.dot(b))))
    if om < 1e-4: return a.copy()
    return (a * math.sin((1 - t) * om) + b * math.sin(t * om)) / math.sin(om)


def tip_z(a):  # where a lock ends, by direction (0 = front)
    a = abs(((a + 180) % 360) - 180)
    for lim, z in ((38, 0.25), (72, 0.17), (118, -0.03), (150, -0.17), (181, -0.27)):
        if a < lim: return z
    return -0.28


def hero_style(rnd, sweep=12):
    locks = []
    for k in range(16):                                    # under layer, all the way round
        a = -180 + 22.5 * k
        sw = sweep if abs(a) < 80 else 0
        locks.append(dict(a0=a, r0=0.12, a1=a + sw, z1=tip_z(a) + rnd.uniform(-0.05, 0.04), w=0.46, vol=0.04, m0=0.06,
                          flick=rnd.uniform(0.05, 0.12) if abs(a) > 60 else 0.02))
    for k in range(12):                                    # over layer, offset, more lift, a bit shorter
        a = -165 + 30 * k
        sw = sweep if abs(a) < 80 else 0
        locks.append(dict(a0=a, r0=0.05, a1=a + sw, z1=tip_z(a) + 0.07 + rnd.uniform(-0.05, 0.05), w=0.42, vol=0.05, m0=0.17,
                          flick=rnd.uniform(0.03, 0.09) if abs(a) > 60 else 0.02))
    for k in range(9):                                     # messy top: short chunks lifting off the crown
        a = rnd.uniform(-180, 180)
        locks.append(dict(a0=a, r0=rnd.uniform(0.0, 0.08), a1=a + rnd.uniform(-25, 25), z1=rnd.uniform(0.44, 0.54), w=rnd.uniform(0.3, 0.38),
                          vol=0.06, m0=0.16, flick=rnd.uniform(0.05, 0.1)))
    for a, z in ((-18, 0.17), (6, 0.15), (30, 0.19)):     # fringe accents swept to one side
        locks.append(dict(a0=a - 8, r0=0.18, a1=a + sweep, z1=z, w=0.38, vol=0.08, flick=0.01))
    spikes = [(170, (0.05, 0.24, 0.2), 0.22), (-150, (-0.14, 0.2, 0.16), 0.19)]
    return locks, spikes


def _mat(name, srgb, root_rgb, tip_rgb, stripes=26.0):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; N = nt.nodes; L = nt.links.new
    b = N['Principled BSDF']
    uv = N.new('ShaderNodeUVMap'); sep = N.new('ShaderNodeSeparateXYZ'); L(uv.outputs[0], sep.inputs[0])
    # strand lines: bands across U (around the lock), wobbling along V
    wn = N.new('ShaderNodeTexNoise'); wn.inputs['Scale'].default_value = 3.0; L(uv.outputs[0], wn.inputs['Vector'])
    wob = N.new('ShaderNodeMath'); wob.operation = 'MULTIPLY_ADD'; wob.inputs[1].default_value = 0.35; L(wn.outputs['Fac'], wob.inputs[0]); L(sep.outputs[0], wob.inputs[2])
    st = N.new('ShaderNodeMath'); st.operation = 'MULTIPLY'; st.inputs[1].default_value = stripes * math.pi; L(wob.outputs[0], st.inputs[0])
    sn = N.new('ShaderNodeMath'); sn.operation = 'SINE'; L(st.outputs[0], sn.inputs[0])
    sv = N.new('ShaderNodeMapRange'); sv.inputs['From Min'].default_value = -1; sv.inputs['From Max'].default_value = 1
    sv.inputs['To Min'].default_value = 0.72; sv.inputs['To Max'].default_value = 1.0; L(sn.outputs[0], sv.inputs['Value'])
    # root -> tip gradient + shine ring (lighter band about a third of the way down)
    ramp = N.new('ShaderNodeValToRGB'); cr = ramp.color_ramp
    cr.elements[0].position = 0.0; cr.elements[0].color = (*srgb(*root_rgb), 1)
    cr.elements[1].position = 1.0; cr.elements[1].color = (*srgb(*tip_rgb), 1)
    e = cr.elements.new(0.34); e.color = (*[min(1, c * 1.55) for c in srgb(*[int((r + t) / 2) for r, t in zip(root_rgb, tip_rgb)])], 1)
    e2 = cr.elements.new(0.24); e2.color = (*srgb(*[int(r * 0.6 + t * 0.4) for r, t in zip(root_rgb, tip_rgb)]), 1)
    e3 = cr.elements.new(0.45); e3.color = (*srgb(*[int(r * 0.45 + t * 0.55) for r, t in zip(root_rgb, tip_rgb)]), 1)
    L(sep.outputs[1], ramp.inputs['Fac'])
    av = N.new('ShaderNodeAttribute'); av.attribute_name = 'lockv'
    vr = N.new('ShaderNodeMapRange'); vr.inputs['To Min'].default_value = 0.85; vr.inputs['To Max'].default_value = 1.1; L(av.outputs['Fac'], vr.inputs['Value'])
    mul = N.new('ShaderNodeMath'); mul.operation = 'MULTIPLY'; L(sv.outputs['Result'], mul.inputs[0]); L(vr.outputs['Result'], mul.inputs[1])
    cc = N.new('ShaderNodeCombineColor'); [L(mul.outputs[0], cc.inputs[i]) for i in range(3)]
    mx = N.new('ShaderNodeMix'); mx.data_type = 'RGBA'; mx.blend_type = 'MULTIPLY'; mx.inputs['Factor'].default_value = 1.0
    L(ramp.outputs['Color'], mx.inputs['A']); L(cc.outputs['Color'], mx.inputs['B']); L(mx.outputs['Result'], b.inputs['Base Color'])
    bp = N.new('ShaderNodeBump'); bp.inputs['Strength'].default_value = 0.35; bp.inputs['Distance'].default_value = 0.02
    L(sv.outputs['Result'], bp.inputs['Height']); L(bp.outputs['Normal'], b.inputs['Normal'])
    b.inputs['Roughness'].default_value = 0.38
    tg = N.new('ShaderNodeTangent'); tg.direction_type = 'UV_MAP'
    try:
        L(tg.outputs[0], b.inputs['Tangent']); b.inputs['Anisotropic'].default_value = 0.8
        b.inputs['Anisotropic Rotation'].default_value = 0.25
        b.inputs['Specular IOR Level'].default_value = 0.7; b.inputs['Coat Weight'].default_value = 0.2
    except Exception as ex: print('hair mat', ex)
    return m


def make_hair(name, parent, hz, srgb, style=None, root_rgb=(28, 18, 12), tip_rgb=(104, 68, 40), seed=3, hs=1.0):
    rnd = random.Random(seed)
    bm = bmesh.new(); lay_v = bm.verts.layers.float.new('lockv'); uvl = bm.loops.layers.uv.new('UVMap')

    # scalp cap (mid colour, so gaps read as shadowed hair)
    cap = bmesh.ops.create_uvsphere(bm, u_segments=40, v_segments=24, radius=1.0)['verts']
    kill = []
    for v in cap:
        v.co = push_out(Vector((v.co.x * 0.635, v.co.y * 0.635, v.co.z * 0.68 + 0.03)), 0.025); v[lay_v] = 0.3
        if v.co.z < hairline(azim(v.co)) - 0.03: kill.append(v)
    bmesh.ops.delete(bm, geom=kill, context='VERTS')
    for f in bm.faces:
        for lp in f.loops: lp[uvl].uv = (0.5, 0.42)

    NS, NR = 14, 9   # samples along, verts across

    def lock(P, wid, th, val):
        rings = []
        for i, q in enumerate(P):
            t = i / (len(P) - 1)
            T = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized()
            Nn = grad(q); S = T.cross(Nn).normalized()
            if S.length < 0.5: S = T.orthogonal().normalized()
            Bv = S.cross(T).normalized()
            if i == len(P) - 1:
                tv = bm.verts.new(q + T * 0.03); tv[lay_v] = val; rings.append([tv]); break
            w = wid * (1 - t) ** 1.15 * (0.75 + 0.9 * math.sin(math.pi * min(1, t * 1.4)) ** 0.6) * 0.5
            hgt = th * (1 - 0.7 * t)
            ring = []
            for j in range(NR):
                u = j / (NR - 1) * 2 - 1                         # -1..1 across
                arch = (1 - u * u) * hgt                          # crescent: thick in the middle, thin at the edges
                ring.append(bm.verts.new(q + S * (u * w) + Bv * (arch - 0.25 * hgt)))
                ring[-1][lay_v] = val
            rings.append(ring)
        # top surface + bottom surface (closed ribbon)
        for i in range(len(rings) - 1):
            r0, r1 = rings[i], rings[i + 1]; v0 = i / (len(rings) - 1); v1 = (i + 1) / (len(rings) - 1)
            for j in range(NR - 1):
                if len(r1) == 1:
                    f = bm.faces.new((r0[j], r0[j + 1], r1[0]))
                    uvs = ((j / (NR - 1), v0), ((j + 1) / (NR - 1), v0), (0.5, v1))
                else:
                    f = bm.faces.new((r0[j], r0[j + 1], r1[j + 1], r1[j]))
                    uvs = ((j / (NR - 1), v0), ((j + 1) / (NR - 1), v0), ((j + 1) / (NR - 1), v1), (j / (NR - 1), v1))
                for lp, uv in zip(f.loops, uvs): lp[uvl].uv = uv
        # flat underside so the lock has volume from every angle
        for i in range(len(rings) - 1):
            r0, r1 = rings[i], rings[i + 1]
            if len(r1) == 1:
                f = bm.faces.new((r0[-1], r0[0], r1[0]))
            else:
                f = bm.faces.new((r0[-1], r0[0], r1[0], r1[-1]))
            for lp in f.loops: lp[uvl].uv = (0.5, i / (len(rings) - 1))

    def path(L):
        a0 = math.radians(L['a0'])
        P0 = push_out(CROWN + Vector((math.sin(a0) * L['r0'], -math.cos(a0) * L['r0'], 0)), L.get('m0', 0.03))
        P1 = surf(L['a1'], L['z1'], 0.08)
        pts = []; d0 = P0.normalized(); d1 = P1.normalized()
        for k in range(NS):
            t = k / (NS - 1)
            m = 0.035 + 0.05 * t + L.get('m0', 0.03) * (1 - t) ** 1.2 + L['vol'] * math.sin(math.pi * min(1, t * 1.1))
            q = shell_point(slerp(d0, d1, t).normalized(), m)
            if t > 0.75: q = q + grad(q) * L['flick'] * ((t - 0.75) / 0.25) ** 1.5
            pts.append(q)
        return pts

    locks, spikes = (style or hero_style)(rnd)
    for L in locks:
        L['a0'] += rnd.uniform(-4, 4); L['a1'] += rnd.uniform(-4, 4); L['z1'] += rnd.uniform(-0.02, 0.02)
        lock(path(L), L['w'] * rnd.uniform(0.92, 1.08), 0.085, rnd.random())
    for a0, off, wid in spikes:
        P0 = push_out(CROWN + Vector((math.sin(math.radians(a0)) * 0.06, -math.cos(math.radians(a0)) * 0.06, 0)), 0.12)
        lock([P0 + Vector(off) * (k / (NS - 1)) + grad(P0) * 0.05 * math.sin(math.pi * k / (NS - 1)) for k in range(NS)], wid, 0.07, rnd.random())

    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for f in me.polygons: f.use_smooth = True
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    o.parent = parent; o.location = (0, 0, hz); o.scale = (hs,) * 3
    sub = o.modifiers.new('sub', 'SUBSURF'); sub.levels = 1; sub.render_levels = 2
    o.data.materials.append(_mat(name + '_m', srgb, root_rgb, tip_rgb))
    return o

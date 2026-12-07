"""Cast v2 hairstyles with designed locks (Claude, 12-06). One spec per character; the generator is the hero's designed-lock
method (hairlocks.py) generalised: crown whorl or slicked-back flow, per-direction lengths, side sweep, messy top chunks,
spikes, hanging bundles (twin tails, ponytail, long hair down the back) that stay outside the head AND the torso, and a bun.
Head-local frame (before hs scaling): refl head = rounded cylinder R 0.6, half-height 0.6; front is -Y; torso top at z = -0.6."""
import bpy, bmesh, math, random
from mathutils import Vector
from hairgen import sdf, grad, push_out, hairline, azim
from hairlocks import shell_point, slerp, surf, _mat

CROWN = Vector((0.0, 0.12, 0.62))


def lerp_tipz(tz, a):
    """tz = (front, front-side, side, back-side, back) by |azimuth| 0, 55, 95, 135, 180"""
    a = abs(((a + 180) % 360) - 180)
    keys = (0, 55, 95, 135, 180)
    for i in range(4):
        if a <= keys[i + 1]:
            f = (a - keys[i]) / (keys[i + 1] - keys[i]); return tz[i] + (tz[i + 1] - tz[i]) * f
    return tz[-1]


def box_sdf(p, c, h):
    q = Vector((abs(p.x - c.x) - h.x, abs(p.y - c.y) - h.y, abs(p.z - c.z) - h.z))
    out = Vector((max(q.x, 0), max(q.y, 0), max(q.z, 0))).length
    return out + min(max(q.x, q.y, q.z), 0)


SPECS = {
    'hero': dict(tz=(0.25, 0.17, -0.03, -0.17, -0.27), sweep=12, root=(28, 18, 12), tip=(104, 68, 40),
                 accents=[(-18, 0.17), (6, 0.15), (30, 0.19)], chunks=9, spikes=[(170, (0.05, 0.24, 0.2), 0.22), (-150, (-0.14, 0.2, 0.16), 0.19)]),
    'big': dict(tz=(0.34, 0.24, 0.08, -0.06, -0.12), sweep=0, root=(12, 9, 8), tip=(58, 42, 32), w=1.1, vol=1.3, flick=1.4,
                accents=[(-25, 0.3), (0, 0.32), (25, 0.3)], chunks=14, spikes=[(160, (0.08, 0.2, 0.22), 0.22), (-170, (-0.1, 0.18, 0.24), 0.2),
                                                                             (30, (0.12, -0.08, 0.22), 0.2), (-60, (-0.16, -0.02, 0.2), 0.19)]),
    'rich': dict(tz=(0.44, 0.34, 0.30, 0.26, 0.22), sweep=38, root=(176, 134, 64), tip=(252, 226, 150), w=0.95, vol=0.8, short_sides=True,
                 accents=[(-30, 0.46), (-5, 0.5), (20, 0.48)], accent_flick=0.1, chunks=6, spikes=[]),
    'sis': dict(tz=(0.28, 0.2, 0.06, -0.08, -0.14), sweep=0, root=(22, 14, 10), tip=(70, 46, 32), chunks=4,
                accents=[(-20, 0.27), (0, 0.28), (20, 0.27)], spikes=[],
                bundles=[dict(tie=(-100, 0.28), n=9, drop=(-0.3, 0.05, -1.0), spread=0.05, wid=0.56, curl=0.08, bow=0.15),
                         dict(tie=(100, 0.28), n=9, drop=(0.3, 0.05, -1.0), spread=0.05, wid=0.56, curl=0.08, bow=0.15)],
                ties=[(-100, 0.28), (100, 0.28)], tie_rgb=(240, 90, 160)),
    'bacon': dict(tz=(0.18, 0.12, 0.02, -0.12, -0.2), sweep=45, root=(76, 44, 22), tip=(158, 102, 58), w=1.08, vol=1.1, wave=0.035,
                  accents=[(-30, 0.15), (-10, 0.14), (10, 0.12), (35, 0.08), (55, 0.1)], chunks=6, spikes=[]),
    'girl': dict(tz=(0.24, 0.12, -0.18, -0.3, -0.34), sweep=-15, root=(120, 30, 16), tip=(226, 92, 48), vol=0.7,
                 accents=[(-25, 0.22), (0, 0.24)], chunks=3, spikes=[],
                 bundles=[dict(tie=(180, 0.12), n=8, drop=(0.0, 0.32, -1.55), spread=0.13, wid=0.34, curl=0.1)],
                 ties=[(180, 0.12)], tie_rgb=(70, 50, 40)),
    'knight': dict(tz=(0.4, 0.32, 0.18, 0.04, -0.06), sweep=-10, root=(14, 11, 9), tip=(52, 40, 32), vol=0.6, flick=0.5, w=0.9,
                   accents=[(-20, 0.38), (10, 0.4)], chunks=3, spikes=[]),
    'queen': dict(slick=True, to_bun=True, tz=(0.3, 0.2, 0.05, -0.05, -0.05), root=(38, 22, 14), tip=(104, 62, 36), vol=0.3, flick=0.0,
                  chunks=0, spikes=[], bun=dict(c=(0.0, 0.62, -0.02), r=0.27)),
    'wizard': dict(tz=(0.3, 0.05, -0.25, -0.35, -0.4), sweep=0, root=(196, 196, 204), tip=(252, 252, 254), vol=0.4, flick=0.2,
                   no_fringe=True, nf_deg=112, chunks=0, spikes=[],
                   bundles=[dict(tie=(a, -0.1), n=2, drop=(0.0, 0.18, -1.15), spread=0.1, wid=0.42, curl=0.0, bow=0.08) for a in (120, 145, 170, -170, -145, -120)]
                           + [dict(tie=(a, 0.0), n=2, drop=(0.04 if a > 0 else -0.04, 0.04, -1.05), spread=0.06, wid=0.42, curl=0.0, bow=0.05) for a in (125, -125)]),
    'villain': dict(tz=(0.08, -0.25, -0.3, -0.36, -0.4), sweep=0, part=True, root=(8, 6, 12), tip=(52, 40, 70), vol=0.6, flick=0.4,
                    accents=[(-14, -0.05), (14, -0.05)], chunks=0, spikes=[], bun=dict(c=(0.0, 0.3, 0.66), r=0.17),
                    bundles=[dict(tie=(a, -0.15), n=2, drop=(0.0, 0.15, -0.9), spread=0.08, wid=0.34, curl=0.06) for a in (130, 160, -160, -130)]),
    'slender': dict(tz=(0.26, 0.2, 0.15, 0.05, -0.02), sweep=-40, root=(16, 110, 106), tip=(84, 226, 210), w=0.92, vol=0.8, flick=1.2,
                    accents=[(-35, 0.18), (-55, 0.12), (-15, 0.22)], chunks=7, spikes=[(170, (0.04, 0.16, 0.16), 0.18)]),
}


def make_hair(name, parent, hz, srgb, spec, torso=None, seed=3, hs=1.0):
    """torso = (half_w, half_d, height) in this head's local units, for hanging bundles"""
    rnd = random.Random(seed)
    bm = bmesh.new(); lay_v = bm.verts.layers.float.new('lockv'); uvl = bm.loops.layers.uv.new('UVMap')
    W, V, F = spec.get('w', 1.0), spec.get('vol', 1.0), spec.get('flick', 1.0)
    tz = spec['tz']; sweep = spec.get('sweep', 0)
    tc = Vector((0, 0, -0.6 - (torso[2] / 2 if torso else 1.0))); th_ = Vector((torso[0], torso[1], torso[2] / 2)) if torso else Vector((1, 0.5, 1))

    def body_push(q, m):
        for _ in range(6):
            d = min(sdf(q), box_sdf(q, tc, th_))
            if d >= m: break
            e = 1e-3
            g = Vector([(min(sdf(q + dv), box_sdf(q + dv, tc, th_)) - min(sdf(q - dv), box_sdf(q - dv, tc, th_)))
                        for dv in (Vector((e, 0, 0)), Vector((0, e, 0)), Vector((0, 0, e)))]).normalized()
            q = q + g * (m - d)
        return q

    # scalp cap
    cap = bmesh.ops.create_uvsphere(bm, u_segments=40, v_segments=24, radius=1.0)['verts']; kill = []
    lo = min(tz) - 0.05
    for v in cap:
        v.co = push_out(Vector((v.co.x * 0.635, v.co.y * 0.635, v.co.z * 0.68 + 0.03)), 0.025); v[lay_v] = 0.3
        hl = max(hairline(azim(v.co)) - 0.03, lo) if not spec.get('short_sides') else max(hairline(azim(v.co)) - 0.03, 0.0)
        if spec.get('no_fringe') and abs(azim(v.co)) < math.radians(spec.get('nf_deg', 52)): hl = max(hl, 0.7)
        if abs(azim(v.co)) < 1.2: hl = max(hl, hairline(azim(v.co)) + 0.05 * (1 - abs(azim(v.co)) / 1.2))
        if spec.get('slick') and abs(azim(v.co)) < 1.05: hl = max(hl, hairline(azim(v.co)) + 0.1)
        if v.co.z < hl: kill.append(v)
    bmesh.ops.delete(bm, geom=kill, context='VERTS')
    for f in bm.faces:
        for lp in f.loops: lp[uvl].uv = (0.5, 0.42)

    NS, NR = 14, 9

    def lock(P, wid, th, val, roll=0.0):
        rings = []
        for i, q in enumerate(P):
            t = i / (len(P) - 1)
            T = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized()
            Nn = grad(q) if sdf(q) < 0.5 else (q - Vector((0, 0, q.z))).normalized()
            S = T.cross(Nn)
            S = S.normalized() if S.length > 1e-3 else T.orthogonal().normalized()
            Bv = S.cross(T).normalized()
            if roll:
                S, Bv = (S * math.cos(roll) + Bv * math.sin(roll)), (Bv * math.cos(roll) - S * math.sin(roll))
            if i == len(P) - 1:
                tv = bm.verts.new(q + T * 0.03); tv[lay_v] = val; rings.append([tv]); break
            w = wid * (1 - t) ** 1.15 * (0.75 + 0.9 * math.sin(math.pi * min(1, t * 1.4)) ** 0.6) * 0.5
            hgt = th * (1 - 0.7 * t); ring = []
            for j in range(NR):
                u = j / (NR - 1) * 2 - 1
                ring.append(bm.verts.new(q + S * (u * w) + Bv * ((1 - u * u) * hgt - 0.25 * hgt))); ring[-1][lay_v] = val
            rings.append(ring)
        n = len(rings)
        for i in range(n - 1):
            r0, r1 = rings[i], rings[i + 1]; v0, v1 = i / (n - 1), (i + 1) / (n - 1)
            for j in range(NR - 1):
                if len(r1) == 1:
                    f = bm.faces.new((r0[j], r0[j + 1], r1[0])); uvs = ((j / (NR - 1), v0), ((j + 1) / (NR - 1), v0), (0.5, v1))
                else:
                    f = bm.faces.new((r0[j], r0[j + 1], r1[j + 1], r1[j]))
                    uvs = ((j / (NR - 1), v0), ((j + 1) / (NR - 1), v0), ((j + 1) / (NR - 1), v1), (j / (NR - 1), v1))
                for lp, uv in zip(f.loops, uvs): lp[uvl].uv = uv
            f = bm.faces.new((r0[-1], r0[0], r1[0]) if len(r1) == 1 else (r0[-1], r0[0], r1[0], r1[-1]))
            for lp in f.loops: lp[uvl].uv = (0.5, v0)

    def shell_path(P0, P1, vol, flick, m0, wave=0.0):
        pts = []; d0 = P0.normalized(); d1 = P1.normalized()
        for k in range(NS):
            t = k / (NS - 1)
            m = 0.035 + 0.05 * t + m0 * (1 - t) ** 1.2 + vol * math.sin(math.pi * min(1, t * 1.1))
            q = shell_point(slerp(d0, d1, t).normalized(), m)
            if wave: q = q + grad(q) * wave * math.sin(t * math.pi * 3)
            if t > 0.75: q = q + grad(q) * flick * ((t - 0.75) / 0.25) ** 1.5
            pts.append(q)
        return pts

    def crown_lock(a0, r0, a1, z1, w, vol, flick, m0):
        a0r = math.radians(a0)
        P0 = push_out(CROWN + Vector((math.sin(a0r) * r0, -math.cos(a0r) * r0, 0)), m0)
        lock(shell_path(P0, surf(a1, z1, 0.08), vol * V, flick * F, m0, spec.get('wave', 0.0)), w * W * rnd.uniform(0.92, 1.08), 0.085, rnd.random())

    skip = spec.get('fringe_skip')
    if spec.get('slick'):
        # slicked back: roots along the front hairline, flowing over the top to the back (or into a bun)
        for k in range(15):
            a = -105 + 15 * k
            P0 = surf(a, hairline(math.radians(a)) + (0.13 if abs(a) < 60 else 0.05), 0.03)
            if spec.get('to_bun'):
                b = spec['bun']['c']; P1 = Vector(b) + (P0 - Vector(b)).normalized() * spec['bun']['r'] * 0.8
                P1 = push_out(P1, 0.06)
            else:
                P1 = surf(180 - a * 0.35, lerp_tipz(tz, 180), 0.07)
            lock(shell_path(P0, P1, 0.03 * V, 0.03 * F, 0.04), 0.42 * W, 0.075, rnd.random())
        for k in range(10):                         # second layer for the sides and back
            a = 90 + 18 * k
            lock(shell_path(surf(a, 0.42, 0.03), surf(a + rnd.uniform(-8, 8), lerp_tipz(tz, a), 0.06), 0.03 * V, 0.04 * F, 0.04),
                 0.44 * W, 0.075, rnd.random())
    else:
        for k in range(16):
            a = -180 + 22.5 * k
            if spec.get('no_fringe') and abs(a) < spec.get('nf_deg', 60): continue
            if skip and skip[0] <= a <= skip[1]: continue
            sw = sweep if abs(a) < 80 else 0
            if spec.get('part') and abs(a) < 60: sw = 25 if a > 0 else -25
            z1 = lerp_tipz(tz, a) + rnd.uniform(-0.05, 0.04)
            crown_lock(a, 0.12, a + sw, z1, 0.46, 0.04, rnd.uniform(0.05, 0.12) if abs(a) > 60 else 0.02, 0.06)
        for k in range(12):
            a = -165 + 30 * k
            if spec.get('no_fringe') and abs(a) < spec.get('nf_deg', 60): continue
            sw = sweep if abs(a) < 80 else 0
            if spec.get('part') and abs(a) < 60: sw = 25 if a > 0 else -25
            crown_lock(a, 0.05, a + sw, lerp_tipz(tz, a) + 0.07 + rnd.uniform(-0.05, 0.05), 0.42, 0.05,
                       rnd.uniform(0.03, 0.09) if abs(a) > 60 else 0.02, 0.17)
        for a, z in spec.get('accents', []):
            crown_lock(a - 8, 0.18, a + sweep, z, 0.38, 0.08, spec.get('accent_flick', 0.01), 0.06)
        for k in range(spec.get('chunks', 0)):
            a = rnd.uniform(-180, 180)
            crown_lock(a, rnd.uniform(0.0, 0.08), a + rnd.uniform(-25, 25), rnd.uniform(0.44, 0.54), rnd.uniform(0.3, 0.38), 0.06,
                       rnd.uniform(0.05, 0.1), 0.16)
    for a0, off, wid in spec.get('spikes', []):
        P0 = push_out(CROWN + Vector((math.sin(math.radians(a0)) * 0.06, -math.cos(math.radians(a0)) * 0.06, 0)), 0.12)
        lock([P0 + Vector(off) * (k / (NS - 1)) + grad(P0) * 0.05 * math.sin(math.pi * k / (NS - 1)) for k in range(NS)], wid * W, 0.07, rnd.random())

    # hanging bundles: from a tie point on the head shell, bowing out then falling, kept outside head + torso
    for B in spec.get('bundles', []):
        a, z = B['tie']; T0 = surf(a, z, 0.09); drop = Vector(B['drop'])
        out = (T0 - Vector((0, 0, T0.z))).normalized()
        for k in range(B['n']):
            j = Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), 0)) * B['spread']
            P0 = T0 + j * 0.4; P2 = T0 + drop + j * 1.6 + Vector((0, 0, rnd.uniform(-0.12, 0.12)))
            C = T0 + out * B.get('bow', 0.22) + Vector((0, 0, -0.15)) + j
            pts = []
            for s in range(NS):
                t = s / (NS - 1)
                q = P0 * (1 - t) ** 2 + C * 2 * t * (1 - t) + P2 * t * t
                q = q + out * B.get('curl', 0.0) * math.sin(t * math.pi * 1.5) * t
                pts.append(body_push(q, 0.05))
            lock(pts, B['wid'] * rnd.uniform(0.9, 1.1), 0.11, rnd.random(), roll=math.pi * k / B['n'] + rnd.uniform(-0.2, 0.2))

    # bun: a few locks wrapped around a centre
    bun = spec.get('bun')
    if bun:
        c = Vector(bun['c']); r = bun['r']
        for k in range(7):
            ang0 = k * 2 * math.pi / 7; pts = []
            tilt = Vector((rnd.uniform(-0.3, 0.3), rnd.uniform(-0.3, 0.3), 1)).normalized()
            e1 = tilt.orthogonal().normalized(); e2 = tilt.cross(e1)
            for s in range(NS):
                t = s / (NS - 1); ang = ang0 + t * math.pi * 1.3
                pts.append(c + (e1 * math.cos(ang) + e2 * math.sin(ang)) * r * (0.75 + 0.25 * math.sin(t * math.pi)))
            lock(pts, r * 1.5, 0.08, rnd.random())

    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for f in me.polygons: f.use_smooth = True
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    o.parent = parent; o.location = (0, 0, hz); o.scale = (hs,) * 3
    sub = o.modifiers.new('sub', 'SUBSURF'); sub.levels = 1; sub.render_levels = 2
    o.data.materials.append(_mat(name + '_m', srgb, spec['root'], spec['tip']))
    for tie in spec.get('ties', []):
        p = surf(tie[0], tie[1], 0.1)
        bpy.ops.mesh.primitive_torus_add(major_radius=0.09, minor_radius=0.04, location=(0, 0, 0))
        t_ = bpy.context.active_object; t_.parent = o; t_.location = p
        t_.rotation_euler = (0, math.radians(90), math.atan2(p.y, p.x))
        m_ = bpy.data.materials.new(name + '_tie'); m_.use_nodes = True
        m_.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (*srgb(*spec.get('tie_rgb', (200, 60, 120))), 1)
        t_.data.materials.append(m_)
    return o

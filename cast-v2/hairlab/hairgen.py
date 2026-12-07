"""Clump hair + layered clothing for Cast v2 (Claude, 12-06). Studio-catalog look, built in Blender (no catalog assets).
Hair = a scalp cap + ~100 tapered, pointed strand clumps that follow a flow field from the crown, stay outside the head
(signed distance push) and flick out at the tips; bangs stop above the eyes. Per-vertex root->tip gradient + per-strand shade.
Head-local frame: refl head = rounded cylinder R 0.6, half-height 0.6, bevel 0.22; front of the face is -Y."""
import bpy, bmesh, math, random
from mathutils import Vector

R, H, RB = 0.6, 0.6, 0.22


def sdf(p):
    dxy = math.hypot(p.x, p.y) - (R - RB); dz = abs(p.z) - (H - RB)
    out = math.hypot(max(dxy, 0), max(dz, 0))
    return out + min(max(dxy, dz), 0) - RB


def grad(p, e=1e-3):
    return Vector(((sdf(p + Vector((e, 0, 0))) - sdf(p - Vector((e, 0, 0)))),
                   (sdf(p + Vector((0, e, 0))) - sdf(p - Vector((0, e, 0)))),
                   (sdf(p + Vector((0, 0, e))) - sdf(p - Vector((0, 0, e)))))).normalized()


def push_out(p, margin):
    for _ in range(4):
        d = sdf(p)
        if d >= margin: break
        p = p + grad(p) * (margin - d)
    return p


def azim(p):  # 0 = front (-Y), +-pi = back
    return math.atan2(p.x, -p.y)


def hairline(a, front=0.33, side=0.04, back=-0.26):
    c = (1 - math.cos(a)) / 2              # 0 front, 0.5 side, 1 back
    if c < 0.5: return front + (side - front) * (c / 0.5)
    return side + (back - side) * ((c - 0.5) / 0.5)


def _hair_mat(name, root_rgb, tip_rgb, srgb):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; b = nt.nodes['Principled BSDF']
    at = nt.nodes.new('ShaderNodeAttribute'); at.attribute_name = 'hairt'
    av = nt.nodes.new('ShaderNodeAttribute'); av.attribute_name = 'hairv'
    ramp = nt.nodes.new('ShaderNodeValToRGB')
    ramp.color_ramp.elements[0].color = (*srgb(*root_rgb), 1); ramp.color_ramp.elements[0].position = 0.0
    ramp.color_ramp.elements[1].color = (*srgb(*tip_rgb), 1); ramp.color_ramp.elements[1].position = 1.0
    nt.links.new(at.outputs['Fac'], ramp.inputs['Fac'])
    mix = nt.nodes.new('ShaderNodeMix'); mix.data_type = 'RGBA'; mix.blend_type = 'MULTIPLY'
    nt.links.new(ramp.outputs['Color'], mix.inputs['A'])
    hsv = nt.nodes.new('ShaderNodeMapRange'); hsv.inputs['To Min'].default_value = 0.78; hsv.inputs['To Max'].default_value = 1.12
    nt.links.new(av.outputs['Fac'], hsv.inputs['Value'])
    cmb = nt.nodes.new('ShaderNodeCombineColor'); [nt.links.new(hsv.outputs['Result'], cmb.inputs[i]) for i in range(3)]
    nt.links.new(cmb.outputs['Color'], mix.inputs['B']); mix.inputs['Factor'].default_value = 1.0
    nt.links.new(mix.outputs['Result'], b.inputs['Base Color'])
    b.inputs['Roughness'].default_value = 0.34
    ax = nt.nodes.new('ShaderNodeAttribute'); ax.attribute_name = 'tanx'
    ay = nt.nodes.new('ShaderNodeAttribute'); ay.attribute_name = 'tany'
    az = nt.nodes.new('ShaderNodeAttribute'); az.attribute_name = 'tanz'
    cv = nt.nodes.new('ShaderNodeCombineXYZ')
    for a_, i_ in ((ax, 0), (ay, 1), (az, 2)): nt.links.new(a_.outputs['Fac'], cv.inputs[i_])
    vt = nt.nodes.new('ShaderNodeVectorTransform'); vt.vector_type = 'VECTOR'; vt.convert_from = 'OBJECT'; vt.convert_to = 'WORLD'
    nt.links.new(cv.outputs[0], vt.inputs[0])
    try:
        nt.links.new(vt.outputs[0], b.inputs['Tangent']); b.inputs['Anisotropic'].default_value = 0.85
    except Exception as e: print('aniso', e)
    try:
        b.inputs['Coat Weight'].default_value = 0.35; b.inputs['Coat Roughness'].default_value = 0.25
        b.inputs['Specular IOR Level'].default_value = 0.85
    except Exception: pass
    return m


def make_hair(name, parent, hz, srgb, root_rgb=(38, 24, 16), tip_rgb=(112, 72, 42), seed=7, n=110, bang_side=0.35,
              length=1.0, messy=1.0, flyaways=7, hs=1.0, wisps=4):
    """returns the hair object (cap + strands), parented to `parent`, centred on the head at local z = hz"""
    rnd = random.Random(seed)
    bm = bmesh.new(); lay_t = bm.verts.layers.float.new('hairt'); lay_v = bm.verts.layers.float.new('hairv')
    lay_x = bm.verts.layers.float.new('tanx'); lay_y = bm.verts.layers.float.new('tany'); lay_z = bm.verts.layers.float.new('tanz')

    # ---- scalp cap: ellipsoid shell trimmed at the hairline ----
    cap = bmesh.ops.create_uvsphere(bm, u_segments=40, v_segments=24, radius=1.0)['verts']
    kill = []
    for v in cap:
        v.co = Vector((v.co.x * 0.635, v.co.y * 0.635, v.co.z * 0.68 + 0.03))
        v.co = push_out(v.co, 0.025)
        v[lay_t] = 0.38; v[lay_v] = 0.55
        if v.co.z < hairline(azim(v.co)) - 0.03: kill.append(v)
    bmesh.ops.delete(bm, geom=kill, context='VERTS')

    crown = Vector((0.0, 0.14, 0.66))
    # roots: fibonacci points on the upper shell, inside the hairline
    roots = []; tries = 0; ga = math.pi * (3 - math.sqrt(5))
    N = n * 3
    for i in range(N):
        z = 1 - (i + 0.5) / N * 1.4                   # top ~ down to below equator
        r = math.sqrt(max(0.0, 1 - min(1, z * z)))
        th = i * ga
        p = Vector((math.cos(th) * r * 0.6, math.sin(th) * r * 0.6, z * 0.62))
        if p.z < hairline(azim(p)) + 0.04: continue
        roots.append(p)
    rnd.shuffle(roots); roots = roots[:n]
    for k in range(int(n * 0.3)):                      # extra crown/top coverage
        a_ = rnd.uniform(-math.pi, math.pi); rr = rnd.uniform(0.0, 0.42)
        roots.append(push_out(Vector((math.sin(a_) * rr, -math.cos(a_) * rr + 0.05, 0.55)), 0.01))
    nb = 16                                             # a dense fringe along the front hairline
    for k in range(nb):
        x = -0.44 + 0.88 * k / (nb - 1) + rnd.uniform(-0.03, 0.03)
        roots.append(push_out(Vector((x, -math.sqrt(max(0.01, 0.36 - x * x)) * 0.8, 0.5 + rnd.uniform(0, 0.08))), 0.01))

    def strand(root, layer, L, w0, t0, kind):
        nrm = grad(root)
        a = azim(root)
        if kind == 'bang':
            flow = Vector((bang_side + rnd.uniform(-0.25, 0.25), -0.55, -1.0))
        elif kind == 'wisp':
            flow = Vector((rnd.uniform(-0.15, 0.15), -0.35, -1.0))
        elif kind == 'fly':
            flow = nrm * 1.2 + Vector((rnd.uniform(-0.5, 0.5), rnd.uniform(-0.3, 0.5), 0.6))
        else:
            away = root - crown; away.z = 0
            if away.length < 1e-3: away = Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), 0))
            fall = 0.9 + 0.8 * max(0.0, 0.66 - root.z)
            flow = away.normalized() * 0.55 + Vector((0, 0, -fall))
        d = (flow - nrm * flow.dot(nrm) * 0.97).normalized()
        steps = 10; ds = L / steps; pts = [root - nrm * 0.03]; p = root.copy(); margin0 = 0.05 + 0.055 * layer + (0.07 if root.z > 0.45 else 0.0)
        for k in range(1, steps + 1):
            t = k / steps
            if kind != 'fly':
                d = (d + Vector((0, 0, -0.08 * messy)) + Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-0.4, 0.4))) * 0.06 * messy).normalized()
                if t > 0.7 and layer == 2:            # outer-layer tips flick outward a little
                    d = (d + grad(p) * (0.15 + 0.25 * rnd.random()) * messy).normalized()
            p = p + d * ds
            if kind != 'fly': p = push_out(p, margin0 + 0.02 * t)
            if kind == 'bang' and p.z < 0.2 and abs(p.x) < 0.46:   # keep the eyes clear
                break
            if kind == 'wisp' and p.z < (0.02 if abs(p.x) < 0.1 else 0.2) and abs(p.x) < 0.46:
                break
            if kind not in ('fly', 'wisp') and abs(a) < 1.0 and p.z < 0.12 and p.y < -0.3 and abs(p.x) < 0.5:
                break
            pts.append(p.copy())
        if len(pts) < 3: return
        v = rnd.random()
        rings = []
        for i, q in enumerate(pts):
            t = i / (len(pts) - 1)
            T = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
            S = T.cross(grad(q)).normalized()
            if S.length < 0.5: S = T.orthogonal().normalized()
            B = S.cross(T).normalized()
            if i == len(pts) - 1:
                tip = bm.verts.new(q + T * ds * 0.8); tip[lay_t] = 1.0; tip[lay_v] = v
                tip[lay_x], tip[lay_y], tip[lay_z] = T; rings.append([tip]); break
            w = w0 * (1 - t) ** 1.25 * (1 + 0.45 * math.sin(math.pi * t)) * 0.5
            th_ = t0 * (1 - t * 0.8) * 0.5
            ring = []
            for j in range(6):
                ang = 2 * math.pi * j / 6
                vv = bm.verts.new(q + S * (math.cos(ang) * w) + B * (math.sin(ang) * th_ + th_ * 0.6))
                vv[lay_t] = t; vv[lay_v] = v; vv[lay_x], vv[lay_y], vv[lay_z] = T; ring.append(vv)
            rings.append(ring)
        for i in range(len(rings) - 1):
            r0, r1 = rings[i], rings[i + 1]
            for j in range(6):
                if len(r1) == 1:
                    bm.faces.new((r0[j], r0[(j + 1) % 6], r1[0]))
                else:
                    bm.faces.new((r0[j], r0[(j + 1) % 6], r1[(j + 1) % 6], r1[j]))

    for idx, root in enumerate(roots):
        layer = 0 if idx < n * 0.45 else (1 if idx < n * 0.8 else 2)
        front = root.y < -0.18 and root.z > 0.30
        kind = 'bang' if front else 'main'
        side = abs(math.sin(azim(root)))
        base_len = (0.46 if kind == 'bang' else 0.34 + 0.14 * side + 0.22 * max(0.0, -math.cos(azim(root))))
        L = base_len * length * rnd.uniform(0.85, 1.2) * (1.1 if layer == 2 else 1.0)
        strand(root, layer, L, rnd.uniform(0.17, 0.27) * (1.15 if kind == 'bang' else 1.0), rnd.uniform(0.07, 0.105), kind)
    for k in range(wisps):
        x = rnd.choice((-1, 1)) * rnd.uniform(0.0, 0.1) if k % 2 == 0 else rnd.choice((-1, 1)) * rnd.uniform(0.38, 0.46)
        r0 = push_out(Vector((x, -0.42, 0.52)), 0.01)
        strand(r0, 2, rnd.uniform(0.5, 0.62) * length, rnd.uniform(0.09, 0.12), 0.04, 'wisp')
    for k in range(flyaways):
        root = Vector((rnd.uniform(-0.18, 0.18), rnd.uniform(-0.1, 0.3), 0.6))
        root = push_out(root, 0.06)
        strand(root, 2, rnd.uniform(0.14, 0.22) * length, rnd.uniform(0.08, 0.11), 0.035, 'fly')

    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for f in me.polygons: f.use_smooth = True
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    o.parent = parent; o.location = (0, 0, hz); o.scale = (hs,) * 3
    sub = o.modifiers.new('sub', 'SUBSURF'); sub.levels = 1; sub.render_levels = 2
    o.data.materials.append(_hair_mat(name + '_m', root_rgb, tip_rgb, srgb))
    return o


# ------------------------------------------------------------------ clothing layers
def shell(name, size, loc, m, parent, open_top=False, open_bottom=True, flare=1.0, thick=0.05, bevel=0.05, rot=(0, 0, 0)):
    """a hollow cloth tube/box: open at the bottom (and top), bottom edge flared, real thickness"""
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        v.co = Vector((v.co.x * size[0], v.co.y * size[1], v.co.z * size[2]))
    kill = []
    for f in bm.faces:
        nz = f.normal.z
        if open_bottom and nz < -0.9: kill.append(f)
        if open_top and nz > 0.9: kill.append(f)
    bmesh.ops.delete(bm, geom=kill, context='FACES_ONLY')
    for v in bm.verts:
        if v.co.z < 0: v.co.x *= flare; v.co.y *= flare
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    o.location = loc; o.rotation_euler = rot; o.parent = parent
    if bevel:
        b = o.modifiers.new('bv', 'BEVEL'); b.width = bevel; b.segments = 3; b.limit_method = 'ANGLE'
    s = o.modifiers.new('so', 'SOLIDIFY'); s.thickness = thick; s.offset = 1.0
    o.modifiers.new('ws', 'WEIGHTED_NORMAL') if False else None
    for p in o.data.polygons: p.use_smooth = True
    o.data.materials.append(m)
    return o


def stitch(name, pts, m, parent, r=0.011):
    cu = bpy.data.curves.new(name, 'CURVE'); cu.dimensions = '3D'; cu.bevel_depth = r; cu.bevel_resolution = 1
    sp = cu.splines.new('POLY'); sp.points.add(len(pts) - 1)
    for i, p in enumerate(pts): sp.points[i].co = (*p, 1)
    o = bpy.data.objects.new(name, cu); bpy.context.scene.collection.objects.link(o); o.parent = parent
    o.data.materials.append(m); return o


def dashed(name, a, b, m, parent, dash=0.07, gap=0.045, r=0.012):
    a = Vector(a); b = Vector(b); L = (b - a).length; d = (b - a).normalized(); t = 0.0; k = 0
    while t < L:
        e = min(L, t + dash)
        stitch('%s%d' % (name, k), [a + d * t, a + d * e], m, parent, r); t = e + gap; k += 1


# ------------------------------------------------------------------ one-time cloth drape
def cloth_tube(name, size, loc, parent, cuts=14, flare=1.0, open_top=False, bulge=0.0, zc_bulge=0.0):
    """subdivided open-bottom box shell for draping (no thickness yet)"""
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    kill = [f for f in bm.faces if f.normal.z < -0.9 or (open_top and f.normal.z > 0.9)]
    bmesh.ops.delete(bm, geom=kill, context='FACES_ONLY')
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=cuts, use_grid_fill=True)
    for v in bm.verts:
        x, y, z = v.co.x * size[0], v.co.y * size[1], v.co.z * size[2]
        f = 1.0 + (flare - 1.0) * max(0.0, -v.co.z * 2)              # flare toward the bottom edge
        f *= 1.0 + bulge * math.exp(-((v.co.z - zc_bulge) / 0.18) ** 2)
        v.co = Vector((x * f, y * f, z))
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    o.location = loc; o.parent = parent
    return o


def drape(o, colliders, pin, frames=40, mass=0.25, bend=0.3, stiff=12.0, comp=3.0, gather=None, gather_frames=16):
    """pin(local_co)->weight. gather(local_co)->(sx, sy, dz) target for pinned verts, reached by an animated shape key over
    gather_frames: the cloth keeps its wider rest shape, so it buckles into real folds (gathered waist, bunched sleeves).
    Runs the cloth sim once, keeps the draped shape and removes the sim."""
    vg = o.vertex_groups.new(name='pin')
    me = o.data
    for v in me.vertices:
        w = pin(v.co)
        if w > 0: vg.add([v.index], w, 'REPLACE')
    if gather:
        o.shape_key_add(name='Basis'); sk = o.shape_key_add(name='gather')
        for i, v in enumerate(me.vertices):
            sx, sy, dz = gather(v.co)
            sk.data[i].co = Vector((v.co.x * sx, v.co.y * sy, v.co.z + dz))
        sk.value = 0.0; sk.keyframe_insert('value', frame=1)
        sk.value = 1.0; sk.keyframe_insert('value', frame=gather_frames)
    cols = []
    for c in colliders:
        m = c.modifiers.new('col', 'COLLISION'); c.collision.thickness_outer = 0.03; c.collision.cloth_friction = 6; cols.append((c, m))
    cl = o.modifiers.new('cloth', 'CLOTH'); s = cl.settings
    s.quality = 8; s.mass = mass; s.tension_stiffness = stiff; s.compression_stiffness = comp; s.shear_stiffness = stiff * 0.3
    s.bending_stiffness = bend; s.air_damping = 2.0; s.vertex_group_mass = 'pin'; s.pin_stiffness = 1.0
    cl.collision_settings.distance_min = 0.02; cl.collision_settings.use_self_collision = False
    cl.point_cache.frame_start = 1; cl.point_cache.frame_end = frames
    sc = bpy.context.scene; sc.frame_start = 1; sc.frame_end = max(sc.frame_end, frames)
    for f in range(1, frames + 1): sc.frame_set(f)
    dg = bpy.context.evaluated_depsgraph_get()
    newme = bpy.data.meshes.new_from_object(o.evaluated_get(dg))
    o.modifiers.remove(cl)
    if o.data.shape_keys:
        o.shape_key_clear()
    old = o.data; o.data = newme; bpy.data.meshes.remove(old)
    for c, m in cols: c.modifiers.remove(m)
    sc.frame_set(1)
    return o


def finish_cloth(o, m, thick=0.045, sub=1):
    for p in o.data.polygons: p.use_smooth = True
    so = o.modifiers.new('so', 'SOLIDIFY'); so.thickness = thick; so.offset = 1.0
    if sub:
        ss = o.modifiers.new('sub', 'SUBSURF'); ss.levels = sub; ss.render_levels = sub
    o.data.materials.clear(); o.data.materials.append(m)
    return o

"""Style test frame for the new 'Power Surge' build style (Claude, 12-06): our hero (new hair + layered clothes) floating in a dark
void, body cracked with glowing gold lines, a bright core in the chest, an emissive magic circle behind, cool rim light, sparks.
OUT=... RES=WxH SAMP=n python3 -I vfx_test.py"""
import os, sys, math, random
sys.path.insert(0, '/tmp/claude-0/cast2/hairlab')
_s = open('/tmp/claude-0/cast2/hairlab/hero_lab.py').read().split("bg = mat('bg'")[0]
_s = _s.replace("loc=loc, s=0.8, rot=rot, out=(6, 4))\n    root = P['root']; tw, td, th, lh, aw", "loc=loc, s=0.8, rot=rot, out=(62, 58), arms=(-8, -8))\n    root = P['root']; tw, td, th, lh, aw")
os.environ.setdefault('HAIR', 'locks')
exec(compile(_s, 'hero_lab_base', 'exec'))
import bpy
from mathutils import Vector

OUT = os.environ.get('OUT', '/tmp/claude-0/cast2/hairlab/out/vfx_test.png')
RES = tuple(map(int, os.environ.get('RES', '720x1280').split('x')))
SAMP = int(os.environ.get('SAMP', '24'))


def crack_mat(name, base_rgb=(26, 22, 20), glow=(1.0, 0.62, 0.12), strength=9.0, scale=3.2):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; N = nt.nodes; L = nt.links.new
    b = N['Principled BSDF']; b.inputs['Base Color'].default_value = (*srgb(*base_rgb), 1); b.inputs['Roughness'].default_value = 0.45
    tc = N.new('ShaderNodeTexCoord')
    nz = N.new('ShaderNodeTexNoise'); nz.inputs['Scale'].default_value = 3.0; nz.inputs['Detail'].default_value = 6
    mx = N.new('ShaderNodeMix'); mx.data_type = 'VECTOR'; mx.inputs['Factor'].default_value = 0.55
    L(tc.outputs['Object'], mx.inputs['A']); L(nz.outputs['Color'], mx.inputs['B'])
    vo = N.new('ShaderNodeTexVoronoi'); vo.feature = 'DISTANCE_TO_EDGE'; vo.inputs['Scale'].default_value = scale
    L(mx.outputs['Result'], vo.inputs['Vector'])
    ramp = N.new('ShaderNodeValToRGB'); cr = ramp.color_ramp
    cr.elements[0].position = 0.0; cr.elements[0].color = (1, 1, 1, 1); cr.elements[1].position = 0.03; cr.elements[1].color = (0, 0, 0, 1)
    e_ = cr.elements.new(0.012); e_.color = (0.5, 0.5, 0.5, 1)
    L(vo.outputs['Distance'], ramp.inputs['Fac'])
    b.inputs['Emission Color'].default_value = (*glow, 1)
    em = N.new('ShaderNodeMath'); em.operation = 'MULTIPLY'; em.inputs[1].default_value = strength
    L(ramp.outputs['Color'], em.inputs[0]); L(em.outputs[0], b.inputs['Emission Strength'])
    return m


P = new_hero((0, 0, 1.2), 18)
CR = crack_mat('cracks', strength=14.0, scale=2.4); CRD = crack_mat('cracks_cloth', base_rgb=(40, 30, 24), strength=11.0, scale=2.0)
for o in [P['root']] + list(P['root'].children_recursive):
    if o.type not in ('MESH', 'CURVE') or 'hair' in o.name: continue
    if o.name == 'heroNH':          # keep the face readable: cracks only, skin darkened
        continue
    o.data.materials.clear(); o.data.materials.append(CRD if o.type == 'CURVE' or 'tunic' in o.name or 'sleeve' in o.name or 'vest' in o.name else CR)
# chest core: small bright sphere + light
root = P['root']
core = bpy.data.objects.new('core', None)
bpy.ops.mesh.primitive_uv_sphere_add(radius=0.22, location=(0, -0.75, 3.35)); c = bpy.context.active_object; c.parent = root
cm = mat('corem', srgb(255, 230, 160), 0.2, emit=(1.0, 0.85, 0.5), estr=60); c.data.materials.append(cm)
bpy.ops.object.light_add(type='POINT', location=(0, -1.0, 3.0)); pl = bpy.context.active_object; pl.parent = root
pl.data.energy = 260; pl.data.color = (1.0, 0.72, 0.35); pl.data.shadow_soft_size = 0.4
# world: deep navy void
w = bpy.data.worlds.new('void'); bpy.context.scene.world = w; w.use_nodes = True
bgn = w.node_tree.nodes['Background']; bgn.inputs['Color'].default_value = (*srgb(30, 52, 104), 1); bgn.inputs['Strength'].default_value = 1.0
# cool rim lights from behind
for x, e in ((-5, 2600), (5, 2200)):
    bpy.ops.object.light_add(type='AREA', location=(x, 7, 6)); a = bpy.context.active_object; a.data.energy = e; a.data.size = 4
    a.data.color = (0.45, 0.7, 1.0); look(a, Vector((0, 0, 3.5)))
# magic circle behind: three thin emissive rings + spokes
ringm = mat('ringm', srgb(40, 110, 255), 0.3, emit=(0.12, 0.38, 1.0), estr=5)
for R, r in ((4.2, 0.05), (3.6, 0.03), (2.6, 0.04)):
    bpy.ops.mesh.primitive_torus_add(major_radius=R, minor_radius=r, major_segments=128, location=(0, 4.5, 3.6), rotation=(math.radians(90), 0, 0))
    bpy.context.active_object.data.materials.append(ringm)
for k in range(12):
    a = k * math.pi / 6
    bpy.ops.mesh.primitive_cube_add(size=1, location=(math.cos(a) * 3.9, 4.5, 3.6 + math.sin(a) * 3.9))
    o = bpy.context.active_object; o.scale = (0.5, 0.02, 0.05); o.rotation_euler = (0, -a, 0); o.data.materials.append(ringm)
# sparks
rnd = random.Random(4); spm = mat('spark', srgb(255, 200, 120), 0.3, emit=(1.0, 0.7, 0.3), estr=30)
for k in range(60):
    bpy.ops.mesh.primitive_ico_sphere_add(radius=rnd.uniform(0.015, 0.04), location=(rnd.uniform(-3, 3), rnd.uniform(-2.5, 2), rnd.uniform(0.5, 6.5)))
    bpy.context.active_object.data.materials.append(spm)
cam = camera(lens=45); cam.location = (1.4, -11.5, 2.6); look(cam, Vector((0, 0, 3.3)))
setup_render(RES[0], RES[1], SAMP)
sc = bpy.context.scene; vs_ = sc.view_settings; vs_.view_transform = 'AgX'
try: vs_.look = 'AgX - Punchy'
except Exception: pass
vs_.exposure = float(os.environ.get('EXP', '0.0'))
sc.render.filepath = OUT
bpy.ops.render.render(write_still=True)
print('wrote', OUT)

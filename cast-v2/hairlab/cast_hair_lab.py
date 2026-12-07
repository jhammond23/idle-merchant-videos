"""All 13 Cast v2 characters with the new designed-lock hair (Claude, 12-06).
MODE=sheet -> full cast lineup   MODE=heads -> one head close-up per haired character into OUTDIR
python3 -I cast_hair_lab.py"""
import os, sys, math
sys.path.insert(0, '/tmp/claude-0/cast2'); sys.path.insert(0, '/tmp/claude-0/cast2/src'); sys.path.insert(0, '/tmp/claude-0/cast2/hairlab')
_SRC = open('/tmp/claude-0/cast2/cast_v2.py').read()
_SRC = _SRC.split("if os.environ.get('SAVE'):")[0]
base, rest = _SRC.split('# ---------------- FRONT ROW')
base = base.replace("RES = tuple(map(int, os.environ.get('RES', '2400x1350').split('x')))", "RES = (1, 1)")
# keep beards, drop the old library hair
patch = '''
_person0 = person
_HAIRARGS = {}
def person(name, shirt, pants, skin, face, hair=None, beard=None, **kw):
    _HAIRARGS[name] = kw
    return _person0(name, shirt, pants, skin, face, None, beard, **kw)
'''
rest = '# ---------------- FRONT ROW' + rest
rest = rest.replace("'hero_crop', loc=", "None, loc=")
exec(compile(base + patch + rest.split('# ---------------- set ----------------')[0], 'cast_v2_hairlab', 'exec'))
import bpy
from mathutils import Vector
import hairstyles as HS

MODE = os.environ.get('MODE', 'sheet')
RES2 = tuple(map(int, os.environ.get('RES2', '2400x1350').split('x')))
SAMP2 = int(os.environ.get('SAMP2', '20'))
P = {'hero': hero, 'big': big, 'rich': rich, 'sis': sis, 'bacon': bacon, 'girl': girl, 'knight': kn, 'queen': queen,
     'wizard': wiz, 'villain': vil, 'slender': slim}
HS_EXTRA = {'bacon': 1.06}
for nm, Pd in P.items():
    kw = _HAIRARGS[nm]; hs = kw.get('hs', 1.0) * HS_EXTRA.get(nm, 1.0)
    tw, td, th = kw.get('tw', 2.0), kw.get('td', 1.0), kw.get('th', 2.0)
    HS.make_hair(nm + '_hair', Pd['root'], Pd['hz'], srgb, HS.SPECS[nm], torso=(tw / 2 / hs, td / 2 / hs, th / hs), seed=7, hs=hs)

# set (same as the cast sheet)
exec(compile(_SRC.split('# ---------------- set ----------------')[1].split('setup_render(RES[0], RES[1], SAMP)')[0], 'set', 'exec'))
setup_render(RES2[0], RES2[1], SAMP2)
vs_ = bpy.context.scene.view_settings; vs_.view_transform = 'Standard'
try: vs_.look = 'Medium High Contrast'
except Exception: pass
vs_.exposure = float(os.environ.get('EXP', '-2.7'))
sc = bpy.context.scene
if MODE == 'sheet':
    sc.render.filepath = os.environ.get('OUT', '/tmp/claude-0/cast2/hairlab/out/cast_hair.png'); bpy.ops.render.render(write_still=True)
else:
    od = os.environ.get('OUTDIR', '/tmp/claude-0/cast2/hairlab/out/heads/'); os.makedirs(od, exist_ok=True)
    only = os.environ.get('ONLY', '').split(',') if os.environ.get('ONLY') else list(P)
    allroots = [o for o in bpy.data.objects if o.parent is None and o.type == 'EMPTY' and o.children]
    for nm in only:
        Pd = P[nm]; root = Pd['root']; s = root.scale.x
        for r_ in allroots:
            for o_ in [r_] + list(r_.children_recursive): o_.hide_render = (r_ is not root)
        hw = root.matrix_world @ Vector((0, 0, Pd['hz']))
        yaw = root.rotation_euler.z
        d = Vector((math.sin(yaw) * 0.35, -math.cos(yaw), 0)).normalized()
        cam.data.lens = 85
        cam.location = hw + d * (6.2 * s) + Vector((0, 0, 0.5 * s)); look(cam, hw + Vector((0, 0, -0.1 * s)))
        sc.render.filepath = od + nm + '.png'; bpy.ops.render.render(write_still=True); print('wrote', nm)

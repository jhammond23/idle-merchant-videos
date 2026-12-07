"""Hero kid: current Cast v2 look vs the new clump hair + layered clothes (Claude, 12-06).
MODE=line  -> lineup (current | new front | new back)      MODE=close -> 3/4 portrait of the new hero (head + torso)
OUT=... RES=WxH SAMP=n python3 -I hero_lab.py"""
import os, sys, math
sys.path.insert(0, '/tmp/claude-0/cast2'); sys.path.insert(0, '/tmp/claude-0/cast2/src'); sys.path.insert(0, '/tmp/claude-0/cast2/hairlab')
_src = open('/tmp/claude-0/cast2/cast_v2.py').read().split('# ---------------- FRONT ROW')[0]
_src = _src.replace("RES = tuple(map(int, os.environ.get('RES', '2400x1350').split('x')))", "RES = (1, 1)")
exec(compile(_src, 'cast_v2_base', 'exec'))
import bpy
from mathutils import Vector
import hairgen as HG
import hairlocks as HL

MODE = os.environ.get('MODE', 'line')
OUT = os.environ.get('OUT', '/tmp/claude-0/cast2/hairlab/out/lab.png')
RES = tuple(map(int, os.environ.get('RES', '1500x900').split('x')))
SAMP = int(os.environ.get('SAMP', '20'))

SKIN = (238, 196, 156)
import cast_textures as CT
from cast_textures import G, _fresh, _shade
exec(open('/tmp/claude-0/cast2/_w_tiles.txt').read())   # TEX, _img, tile()
TUNIC = tile('tunic', 'A_linen.png', tint=srgb(255, 132, 76), scale=0.9, hem=True, kind='cotton', bump=0.4)
VEST = tile('vest', 'A_worn_leather.png', tint=srgb(150, 104, 74), scale=0.8, hem=False, kind='leather', rough=0.55, bump=0.55)
PANTS = tile('pants2', 'A_cotton_twill.png', tint=srgb(84, 92, 124), scale=1.0, hem=True, kind='cotton', top=False)
BOOT = tile('boot', 'A_worn_leather.png', tint=srgb(96, 66, 46), scale=1.2, hem=False, kind='leather', rough=0.5, bump=0.5)
BELT = tile('belt2', 'A_worn_leather.png', tint=srgb(130, 86, 52), scale=1.4, hem=False, kind='leather', rough=0.5)
THREAD = mat('thread', srgb(214, 168, 70), 0.6)
BRASS = mat('brass', srgb(222, 170, 70), 0.3, metal=0.9)
DARK = mat('darkslit', srgb(70, 26, 18), 0.8)
LACE = mat('lace', srgb(232, 214, 180), 0.7)
SKINM = mat('heroskin', srgb(*SKIN), 0.5)


def new_hero(loc, rot):
    P = person('heroN', (206, 76, 48), (52, 58, 82), SKIN, 'face_bright', None, loc=loc, s=0.8, rot=rot, out=(6, 4))
    root = P['root']; tw, td, th, lh, aw = 2.0, 1.0, 2.0, 2.0, 1.0
    arms, legs = [], []
    for side in 'LR':
        for o in P['arm' + side].children:
            if o.name.startswith('heroNA'): o.data.materials.clear(); o.data.materials.append(SKINM); arms.append(o)
        for o in P['leg' + side].children:
            if o.name.startswith('heroNL'): o.data.materials.clear(); o.data.materials.append(PANTS); legs.append(o)
    bpy.context.view_layer.update()
    if os.environ.get('HAIR', 'locks') == 'locks':
        HL.make_hair('heroN_hair', root, P['hz'], srgb)
    elif os.environ.get('HAIR') == 'v1':
        import hairgen_v1 as H1; H1.make_hair('heroN_hair', root, P['hz'], srgb, seed=11, n=150, bang_side=0.4, flyaways=5)
    else:
        HG.make_hair('heroN_hair', root, P['hz'], srgb, seed=11, n=230, bang_side=0.4, flyaways=6, wisps=4)
    # TUNIC: one-time cloth drape (pinned at the shoulders, gathered by the belt, hanging free below)
    zt, zb = lh + th + 0.08, lh - 0.57; zc = (zt + zb) / 2; hh = zt - zb
    tun = HG.cloth_tube('tunic', (tw + 0.28, td + 0.3, hh), (0, 0, zc), root, cuts=18, flare=1.14, bulge=0.06, zc_bulge=-0.12)
    zbelt = lh + 0.16 - zc
    HG.drape(tun, [P['torso']] + legs + arms,
             pin=lambda c: 1.0 if c.z > zt - zc - 0.5 else (1.0 if abs(c.z - zbelt) < 0.07 else 0.0),
             gather=lambda c: (0.86, 0.8, 0.0) if abs(c.z - zbelt) < 0.07 else (1, 1, 0), frames=48)
    HG.finish_cloth(tun, TUNIC, thick=0.045)
    for sg in (-1, 1):
        piv = P['arm' + ('L' if sg < 0 else 'R')]
        sl = HG.cloth_tube('sleeve%d' % sg, (aw + 0.34, td + 0.34, 0.95), (0, 0, -0.2), piv, cuts=10, flare=1.12)
        HG.drape(sl, [o for o in arms if o.parent == piv], pin=lambda c: 1.0 if c.z > 0.22 else 0.0,
                 gather=lambda c: (0.9, 0.86, 0.0) if c.z > 0.22 else (1, 1, 0), frames=40)
        HG.finish_cloth(sl, TUNIC, thick=0.045)
    # V-neck slit + laces on the tunic front
    yf = -(td + 0.3) / 2 - 0.06; zt2 = lh + th + 0.02
    box('slitL', (0.05, 0.02, 0.42), (-0.09, yf, zt2 - 0.2), DARK, rot=(0, math.radians(-14), 0), parent=root)
    box('slitR', (0.05, 0.02, 0.42), (0.09, yf, zt2 - 0.2), DARK, rot=(0, math.radians(14), 0), parent=root)
    for k, z in enumerate((zt2 - 0.12, zt2 - 0.26)):
        HG.stitch('lace%d' % k, [(-0.12, yf - 0.012, z), (0.12, yf - 0.012, z - 0.06)], LACE, root, r=0.014)
    HG.stitch('bowA', [(0.0, yf - 0.02, zt2 - 0.32), (-0.07, yf - 0.02, zt2 - 0.5)], LACE, root, r=0.013)
    HG.stitch('bowB', [(0.0, yf - 0.02, zt2 - 0.32), (0.06, yf - 0.02, zt2 - 0.52)], LACE, root, r=0.013)
    # open leather vest (stiff, so no sim): front panels, sides, back with seams; turned collar; topstitch; pockets; brass buttons
    vz0, vz1 = lh + 0.3, lh + th + 0.08; vh = vz1 - vz0; vzc = (vz0 + vz1) / 2
    yv = -(td + 0.3) / 2 - 0.09; xs = (tw + 0.28) / 2 + 0.08; yb = (td + 0.3) / 2 + 0.08
    for sg in (-1, 1):
        x = sg * 0.68
        box('vestF%d' % sg, (0.72, 0.08, vh), (x, yv, vzc), VEST, rot=(math.radians(-2), 0, math.radians(sg * 3)), parent=root, bevel=0.035)
        box('vestS%d' % sg, (0.08, 2 * yb + 0.04, vh), (sg * xs, 0, vzc), VEST, parent=root, bevel=0.035)
        box('collar%d' % sg, (0.42, 0.06, 0.46), (sg * 0.44, yv - 0.06, vz1 - 0.2), VEST,
            rot=(math.radians(-8), math.radians(sg * 32), 0), parent=root, bevel=0.035)
        ex = x - sg * 0.30
        HG.dashed('vsti%d' % sg, (ex, yv - 0.045, vz0 + 0.08), (ex, yv - 0.045, vz1 - 0.42), THREAD, root)
        HG.dashed('vsto%d' % sg, (x + sg * 0.30, yv - 0.045, vz0 + 0.08), (x + sg * 0.30, yv - 0.045, vz1 - 0.06), THREAD, root)
        HG.dashed('vstb%d' % sg, (ex, yv - 0.045, vz0 + 0.07), (x + sg * 0.30, yv - 0.045, vz0 + 0.07), THREAD, root)
        box('pocket%d' % sg, (0.42, 0.04, 0.2), (x + sg * 0.04, yv - 0.06, vz1 - 0.62), VEST, parent=root, bevel=0.02)
        HG.dashed('pst%d' % sg, (x + sg * 0.04 - 0.19, yv - 0.085, vz1 - 0.70), (x + sg * 0.04 + 0.19, yv - 0.085, vz1 - 0.70), THREAD, root)
        cone('pbtn%d' % sg, 0.055, 0.05, 0.035, (x + sg * 0.04, yv - 0.095, vz1 - 0.64), BRASS, root).rotation_euler = (math.radians(90), 0, 0)
        for k in range(3):
            cone('btn%d%d' % (sg, k), 0.05, 0.045, 0.035, (ex + sg * 0.09, yv - 0.07, vz0 + 0.25 + k * 0.33), BRASS, root).rotation_euler = (math.radians(90), 0, 0)
        HG.dashed('bks%d' % sg, (sg * 0.55, yb + 0.05, vz0 + 0.08), (sg * 0.55, yb + 0.05, vz1 - 0.5), THREAD, root)
    box('vestB', (2 * xs + 0.08, 0.08, vh), (0, yb, vzc), VEST, parent=root, bevel=0.035)
    HG.dashed('yoke', (-xs + 0.08, yb + 0.05, vz1 - 0.45), (xs - 0.08, yb + 0.05, vz1 - 0.45), THREAD, root)
    HG.dashed('bkhem', (-xs + 0.08, yb + 0.05, vz0 + 0.07), (xs - 0.08, yb + 0.05, vz0 + 0.07), THREAD, root)
    box('collarB', (1.2, 0.1, 0.24), (0, yb - 0.02, vz1 + 0.04), VEST, rot=(math.radians(-12), 0, 0), parent=root, bevel=0.035)
    # belt + buckle, boots with cuffs
    yB = (td + 0.44) / 2
    box('belt', (tw + 0.36, td + 0.44, 0.24), (0, 0, lh + 0.16), BELT, parent=root, bevel=0.03)
    HG.stitch('bk', [(-0.14, -yB - 0.02, lh + 0.06), (-0.14, -yB - 0.02, lh + 0.27), (0.14, -yB - 0.02, lh + 0.27),
                     (0.14, -yB - 0.02, lh + 0.06), (-0.14, -yB - 0.02, lh + 0.06)], BRASS, root, r=0.03)
    for side in 'LR':
        lp = P['leg' + side]
        box('boot' + side, (1.08, td + 0.1, 0.72), (0, -0.02, -lh + 0.36), BOOT, parent=lp, bevel=0.05)
        box('cuff' + side, (1.14, td + 0.16, 0.16), (0, -0.02, -lh + 0.78), BOOT, parent=lp, bevel=0.04)
        box('sole' + side, (1.1, td + 0.14, 0.08), (0, -0.03, -lh + 0.04), mat('sole', srgb(34, 24, 18), 0.6), parent=lp, bevel=0.02)
    return P


def old_hero(loc, rot):
    P = person('heroO', (206, 76, 48), (52, 58, 82), SKIN, 'face_bright', 'hero_crop', loc=loc, s=0.8, rot=rot, out=(6, 4))
    box('obelt', (2.06, 1.06, 0.25), (0, 0, 2.15), leather, parent=P['root'], bevel=0.03)
    box('ostrap', (0.28, 1.08, 2.6), (0, 0, 3.0), leather, rot=(0, math.radians(40), 0), parent=P['root'])
    return P


bg = mat('bg', srgb(250, 236, 200), 0.9)
if MODE == 'line':
    old_hero((-4.6, 0, 0), 8)
    new_hero((0, 0, 0), 14)
    new_hero((4.6, 0, 0), 200)
    cam = camera(lens=50); cam.location = (0, -21, 3.6); look(cam, (0, 0, 2.45))
elif MODE == 'headback':
    new_hero((0, 0, 0), 200)
    cam = camera(lens=120); cam.location = (0, -14, 5.2); look(cam, (0, 0, 3.62))
elif MODE == 'head':
    new_hero((0, 0, 0), 22)
    cam = camera(lens=120); cam.location = (0, -14, 4.3); look(cam, (0, 0, 3.62))
else:
    new_hero((0, 0, 0), 28)
    cam = camera(lens=70); cam.location = (0, -13.5, 3.6); look(cam, (0, 0, 3.0))
ground(200, noise_mat('floor', srgb(226, 206, 176), srgb(206, 186, 156), scale=1.2, rough=0.9, bump=0.1))
bpy.ops.mesh.primitive_plane_add(size=1, location=(0, 14, 10)); wall = bpy.context.active_object
wall.scale = (80, 30, 1); wall.rotation_euler = (math.radians(90), 0, 0); wall.data.materials.append(bg)
sky(sun_el=38, sun_rot=150, strength=0.35)
sun(el=38, rot=150, energy=4.5)
setup_render(RES[0], RES[1], SAMP)
vs_ = bpy.context.scene.view_settings; vs_.view_transform = 'Standard'
try: vs_.look = 'Medium High Contrast'
except Exception: pass
vs_.exposure = float(os.environ.get('EXP', '-2.7'))
bpy.context.scene.render.filepath = OUT
bpy.ops.render.render(write_still=True)
print('wrote', OUT)

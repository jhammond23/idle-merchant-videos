# quick model previews on a neutral daylight stage: python3 -I test_models.py <what> [WxH] [samples]
import sys, os, math, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, '/tmp/claude-0/tv/skyknight/build/src')
import bpy
from mathutils import Vector as V
import sk_models as M

args = ['x'] + sys.argv[1:]
what = args[1] if len(args) > 1 else 'giant'
W, H = [int(v) for v in (args[2] if len(args) > 2 else '432x768').split('x')]
SAMP = int(args[3]) if len(args) > 3 else 8
need_cast = what in ('remy', 'cast')
if need_cast:
    import sk_lib as F
    P = F.init(None, samples=SAMP)
else:
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
sc = bpy.context.scene
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True
bg = w.node_tree.nodes['Background']; bg.inputs[0].default_value = (0.35, 0.55, 0.95, 1); bg.inputs[1].default_value = 1.0
bpy.ops.mesh.primitive_plane_add(size=4000); g = bpy.context.active_object
g.data.materials.append(M.pmat('ground', M.srgb(120, 170, 90), 0.9))
sun = bpy.data.lights.new('sun', 'SUN'); sun.energy = 4.0; sun.angle = math.radians(2)
so = bpy.data.objects.new('sun', sun); sc.collection.objects.link(so); so.rotation_euler = (math.radians(40), 0, math.radians(-30))
cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); sc.collection.objects.link(cam); sc.camera = cam
cam.data.sensor_fit = 'VERTICAL'; cam.data.sensor_height = 36; cam.data.clip_end = 20000
def look(loc, at, lens=35):
    cam.location = loc; cam.rotation_euler = (V(at) - V(loc)).to_track_quat('-Z', 'Y').to_euler(); cam.data.lens = lens
r = sc.render; r.engine = 'CYCLES'; sc.cycles.device = 'CPU'; sc.cycles.samples = SAMP; sc.cycles.use_denoising = True
r.resolution_x, r.resolution_y = W, H; r.threads_mode = 'FIXED'; r.threads = 2
sc.view_settings.view_transform = 'Standard'
try: sc.view_settings.look = 'Medium High Contrast'
except Exception: pass
sc.view_settings.exposure = -0.4
t0 = time.time()
if what == 'giant':
    ga = M.Giant('gA', 'A'); M.giant_pose(ga, 'guard', -18, 0, eyes=False)
    gb = M.Giant('gB', 'B'); M.giant_pose(gb, 'kneel', 18, 0, rot=0); gb.eyes(True)
    look((0, -150, 40), (0, 0, 34), 30)
elif what == 'giant2':
    ga = M.Giant('gA', 'A'); M.giant_pose(ga, 'stomp', -20, 0); ga.eyes(True)
    gb = M.Giant('gB', 'B'); M.giant_pose(gb, 'press', 22, 0); gb.eyes(True)
    look((-60, -130, 40), (0, 0, 28), 30)
elif what == 'giantk':
    ga = M.Giant('gA', 'A'); M.giant_pose(ga, 'kneel', -16, 0, rot=-30); ga.eyes(True)
    gb = M.Giant('gB', 'B'); M.giant_pose(gb, 'kneel', 16, 0, rot=30); gb.eyes(True)
    look((0, -110, 14), (0, 0, 26), 26)
elif what.startswith('one_'):
    pose = what.split('_')[1]
    ga = M.Giant('gA', 'A'); M.giant_pose(ga, pose, -14, 0); ga.eyes(True)
    gb = M.Giant('gB', 'B'); M.giant_pose(gb, pose, 14, 0, rot=90); gb.eyes(True)
    look((-60, -110, 30), (0, 0, 24), 30)
elif what.startswith('solo_'):
    _, pose, kind = what.split('_')
    ga = M.Giant('gA', kind); M.giant_pose(ga, pose, 0, 0, extra={'side': 'R'}); ga.eyes(pose != 'guard')
    look((float(os.environ.get('CX', -55)), -95, 14), (0, 0, 24), 30)
elif what == 'chestc':
    c1 = M.chest('closed', 'c1')
    look((float(os.environ.get('CX', -9)), -19, 6.5), (0, 0, 5.8), 35)
elif what == 'chest':
    c1 = M.chest('closed', 'c1'); c1['root'].location = (-24, 0, 0)
    c2 = M.chest('open', 'c2'); c2['root'].location = (0, 0, 0)
    c3 = M.chest('shake', 'c3'); c3['root'].location = (24, 0, 0)
    look((0, -70, 22), (0, 0, 8), 30); r.resolution_x, r.resolution_y = H, W
elif what == 'weapons':
    items = [M.slingshot(), M.bow(), M.stone_fist(), M.handle()]
    b = M.blade('normal'); h2 = M.handle('h2')
    for i, o in enumerate(items + [h2]):
        o.location = (-4 + i * 2.0, 0, 3); o.rotation_euler = (0, 0, 0)
    b.parent = h2; b.location = (0, 0, 0.49)
    look((0, -14, 4), (0, 0, 3.6), 35); r.resolution_x, r.resolution_y = H, W
elif what == 'orb':
    o1 = M.orb('calm', 'o1'); o1['root'].location = (-5, 0, 0)
    o2 = M.orb('burst', 'o2'); o2['root'].location = (25, 0, 0)
    look((8, -45, 6), (8, 0, 5), 35); r.resolution_x, r.resolution_y = H, W
elif what == 'remy':
    p = P['hero']; p.put(0, 0, 3, rot=0).face('determined'); p.pose(aL=(10, 20), aR=(170, 8))
    M.armor(p); M.wings(p, spread='up'); M.swirl(None, (0, 0, 3), 3.0, 6.0)
    hd = M.handle('hh'); M.hold(hd, p, 'R', direction=(0, 0, 1)); bl = M.blade('normal', parent=hd); bl.location = (0, 0, 0.49)
    F.sync()
    cx = os.environ.get('WCAM', 'front')
    if cx == 'front': look((0, -48, 10), (0, 0, 9), 35)
    elif cx == 'close': look((-7, 16, 13), (-6, 3, 9.5), 35)
    else: look((-16, 26, 12), (0, 2, 10), 35)
bpy.context.view_layer.update()
print('BUILD', round(time.time() - t0, 1), 'objs', len(bpy.data.objects), flush=True)
out = '/tmp/claude-0/tv/skyknight/build/work/pv/t_%s%s.png' % (what, os.environ.get('WCAM', '') + os.environ.get('CX', ''))
r.filepath = out; t0 = time.time(); bpy.ops.render.render(write_still=True)
print('RENDER', round(time.time() - t0, 1), out, flush=True)

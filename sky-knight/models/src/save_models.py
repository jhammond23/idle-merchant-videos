# save a lean models-only .blend (no set, no cast) for inspection: chest (closed), the weapons, both giants on guard, the orb
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy, sk_models as M
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
c = M.chest('closed'); c['root'].location = (-40, 0, 0)
for i, o in enumerate([M.slingshot(), M.bow(), M.stone_fist(), M.handle()]): o.location = (-24 + i * 2.2, -6, 3)
h = M.handle('handle_blade'); h.location = (-14, -6, 3); b = M.blade('normal', parent=h); b.location = (0, 0, 0.49)
ga = M.Giant('gA', 'A'); M.giant_pose(ga, 'guard', -22, 30); gb = M.Giant('gB', 'B'); M.giant_pose(gb, 'guard', 22, 30)
o = M.orb('calm'); o['root'].location = (0, 26, 0)
bpy.ops.wm.save_as_mainfile(filepath='/tmp/claude-0/tv/skyknight/build/models/skyknight-models.blend', compress=True)
print('SAVED')

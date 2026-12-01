"""Switch the Nov 28 places to the CC0 photo-scans and re-save them (same method as apply_cc0.py, which is left
untouched for the six older sets).
python3 -I apply_cc0_new.py [pack_root] [--sets=dungeon_hall,arena,...]   (default: every new set that exists)

Imports mats3 (which adds the new materials and their picks to mats.CC0_PICKS in memory), then per set:
mats.reset_scans -> mats.auto_image_sets (curated picks only) -> link the scan images relative to the .blend
(nothing of the pack is copied; the small art images stay packed) -> save.  The 1K render proxies in
textures_1k/ already cover every folder these sets use."""
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, '..', 'materials')]
import bpy
import mats, mats3
try:
    bpy.context.preferences.filepaths.save_version = 0
except Exception:
    pass

PACK = '/mnt/user-data/uploads/3d-models/cc0-textures'
NEW_SETS = ['dungeon_hall', 'arena', 'mountain_pass', 'snowy_village', 'sky_isles', 'market_street']
args = [a for a in sys.argv[1:] if not a.startswith('--')]
opts = dict((a[2:].split('=', 1) + [''])[:2] for a in sys.argv[1:] if a.startswith('--'))
root = os.path.abspath(args[0] if args else PACK)
sets = opts['sets'].split(',') if opts.get('sets') else [s for s in NEW_SETS
                                                         if os.path.exists(os.path.join(HERE, '..', s, s + '.blend'))]
KEEP_PROCEDURAL = {}     # per set: materials that stay procedural even though they have a pick


def link_relative():
    for img in bpy.data.images:
        if img.source != 'FILE' or img.packed_file:
            continue
        fp = os.path.abspath(bpy.path.abspath(img.filepath))
        if fp.startswith(root + os.sep):
            img.filepath = bpy.path.relpath(fp)
        else:
            try:
                img.pack()
            except Exception:
                pass


for name in sets:
    path = os.path.abspath(os.path.join(HERE, '..', name, name + '.blend'))
    bpy.ops.wm.open_mainfile(filepath=path)
    mats.reset_scans(root)
    done = mats.auto_image_sets(root, log=print)
    for m in KEEP_PROCEDURAL.get(name, ()):
        if m in done:
            mats.use_procedural(m)
            done.pop(m)
    lifted = mats.lift_art_materials()
    link_relative()
    coll = [c for c in bpy.data.collections if c.name.startswith('Backlot |')][0]
    coll['cc0_scans'] = ', '.join(sorted(done))
    coll['cc0_pack'] = root
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=path, compress=True)
    print('SAVED', name, 'scans:', sorted(done), flush=True)
    open(os.path.join(os.path.dirname(path), '.cc0_applied'), 'w').write('%s\n' % sorted(done))

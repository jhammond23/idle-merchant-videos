# Wall Dust kit: small helpers for the video builder (Blender 5.x). Copy next to your scene script and `import wd_helpers as wd`.
import bpy, json, os, math, random
from mathutils import Vector, Matrix, Euler

HERE = os.path.dirname(os.path.abspath(__file__))
_POSES = {}


def append(blend, name):
    """append one top-level collection (WD_WarBoar, WD_KingsWall, WD_StoneFists, WD_PunchDust, WD_IronGate, WD_StoneTablet,
    WD_KingsScale, WD_KingsScale_Broken) and link it into the scene. Appending twice gives a second copy with .001 names."""
    with bpy.data.libraries.load(blend, link=False) as (src, dst):
        dst.collections = [name]
    c = dst.collections[0]
    bpy.context.scene.collection.children.link(c)
    return c


def find(coll, base):
    """object in the collection by its base name (ignores a .001 suffix)."""
    for o in list(coll.all_objects):
        if o and o.name.split('.')[0] == base:
            return o
    raise KeyError(base)


def has(coll, base):
    return any(o and o.name.split('.')[0] == base for o in list(coll.all_objects))


def roots(coll):
    return [o for o in list(coll.all_objects) if o is not None and o.parent is None]


def place(coll, loc=(0, 0, 0), rz=0.0):
    """move a whole kit collection: every parentless object is moved by loc and turned rz degrees about Z (about the kit origin)."""
    M = Matrix.Translation(Vector(loc)) @ Matrix.Rotation(math.radians(rz), 4, 'Z')
    for o in roots(coll):
        o.matrix_world = M @ o.matrix_world
    bpy.context.view_layer.update()


def _show(o, on, frame=None):
    o.hide_render = o.hide_viewport = not on
    if frame is not None:
        o.keyframe_insert('hide_render', frame=frame); o.keyframe_insert('hide_viewport', frame=frame)


def show(o, on=True, frame=None, children=True):
    """show / hide an object and (by default) everything parented under it."""
    _show(o, on, frame)
    if children:
        for ch in o.children_recursive:
            _show(ch, on, frame)


def set_prop(root, name, value, frame=None):
    """set a 0..1 custom property on a kit root (`armor_crack`, `crack`, `stone`, `open`, `reading`, `density`); children follow."""
    root[name] = float(value)
    root.update_tag()
    if frame is not None:
        root.keyframe_insert(f'["{name}"]', frame=frame)
    bpy.context.view_layer.update()


def more_transparent_bounces(n=24):
    """dust and smoke are stacked see-through shells: Cycles needs more than its default 8 transparent bounces."""
    for sc in bpy.data.scenes:
        if sc.cycles.transparent_max_bounces < n:
            sc.cycles.transparent_max_bounces = n


def _poses(poses_json=None):
    p = poses_json or os.path.join(HERE, '..', 'poses.json')
    if p not in _POSES:
        _POSES[p] = json.load(open(p))
    return _POSES[p]


def apply_pose(arm, pose, frame=None, poses_json=None):
    """set a stored pose on the boar rig. pose: an Action name ('WD_BOAR_CHARGE') or short name ('CHARGE') read from poses.json,
    or a dict. With frame, also keys every bone (use CONSTANT interpolation for a still-frame film)."""
    if isinstance(pose, str):
        if not pose.startswith('WD_BOAR_'):
            pose = 'WD_BOAR_' + pose
        pose = _poses(poses_json)['boar']['poses'][pose]
    for bn, v in pose.items():
        pb = arm.pose.bones[bn]
        pb.rotation_mode = 'QUATERNION'
        pb.location = v['loc']; pb.rotation_quaternion = v['quat']; pb.scale = v['scale']
        if frame is not None:
            pb.keyframe_insert('location', frame=frame); pb.keyframe_insert('rotation_quaternion', frame=frame); pb.keyframe_insert('scale', frame=frame)
    bpy.context.view_layer.update()


# ---------------------------------------------------------------- the war boar
BOAR_POSES = ('STAND', 'HEAD_DOWN', 'CHARGE', 'ON_BACK', 'GETTING_UP', 'FLUNG', 'ASLEEP_IN_RUBBLE')


def boar_eyes(coll, kind='Open', frame=None):
    """'Open' (small amber eyes), 'Closed' (asleep) or 'Shocked' (wide white eyes with tiny pupils: the punch, the fling)."""
    for k in ('Open', 'Closed', 'Shocked'):
        _show(find(coll, 'WD_WarBoar_Eyes_' + k), k == kind, frame)


def boar_smoke(coll, on=True, frame=None, variant='A'):
    """nostril smoke on / off. variant 'A' (puffing) or 'B' (snorting hard, longer streams)."""
    _show(find(coll, 'WD_WarBoar_Smoke'), on and variant == 'A', frame)
    _show(find(coll, 'WD_WarBoar_Smoke_B'), on and variant == 'B', frame)


def boar_snore(coll, on=True, frame=None, zzz=True, face=None):
    """snore puffs at the nose (they follow the head) and the 'Z Z Z' over the sleeping head.
    face: a camera object; the Z Z Z is turned about Z to face it (so it is never seen from behind = never mirrored)."""
    _show(find(coll, 'WD_WarBoar_Snore'), on, frame)
    z = find(coll, 'WD_WarBoar_SnoreZ')
    _show(z, on and zzz, frame)
    if on and zzz:
        bpy.context.view_layer.update()
        rig = find(coll, 'WD_WarBoar_Rig')
        sn = find(coll, 'WD_WarBoar_Socket_Snout').matrix_world.translation
        p = Vector((sn.x, sn.y, sn.z)) + Vector((0, 0, 9.0))
        rz = 0.0
        if face is not None:
            d = face.matrix_world.translation - p
            rz = math.atan2(d.x, -d.y)
        z.matrix_world = Matrix.Translation(p) @ Matrix.Rotation(rz, 4, 'Z')
        bpy.context.view_layer.update()


def boar_pose(coll, name, frame=None, poses_json=None, dress=True):
    """one call per shot: sets the pose and (dress=True) the matching eyes, smoke and snore.
    STAND / HEAD_DOWN / CHARGE: open eyes + smoke. ON_BACK / FLUNG: shocked eyes. GETTING_UP: open eyes.
    ASLEEP_IN_RUBBLE: closed eyes + snore puffs + Z Z Z."""
    name = name.replace('WD_BOAR_', '')
    rig = find(coll, 'WD_WarBoar_Rig')
    apply_pose(rig, name, frame, poses_json)
    if dress:
        look = _poses(poses_json)['boar']['sockets']['WD_BOAR_' + name]['look']
        boar_eyes(coll, look['eyes'], frame)
        boar_smoke(coll, look.get('smoke', False), frame)
        boar_snore(coll, look.get('snore', False), frame)
    return rig


def boar_crack(coll, value, frame=None, chips=False):
    """armour cracks 'like ice': 0 = whole, about 0.3 = the snout plate and face, 1 = cracked all over. chips: show the loose chips
    flying off the snout (the hit frame only)."""
    set_prop(find(coll, 'WD_WarBoar_Rig'), 'armor_crack', value, frame)
    _show(find(coll, 'WD_WarBoar_ArmorChips'), chips, frame)


# ---------------------------------------------------------------- stone fists, punch dust
def attach_arm(shell_root, arm_empty, hide_cast=False):
    """put a fist shell on a Cast v2 arm pivot empty (heroarmL ...): origin on the shoulder pivot, turned with the arm,
    world scale kept at 1. The shell is bigger than the hand, so the cast's own arm can stay visible (it shows above the elbow)."""
    bpy.context.view_layer.update()
    loc, rot, _ = arm_empty.matrix_world.decompose()
    M = Matrix.Translation(loc) @ rot.to_matrix().to_4x4()
    shell_root.parent = arm_empty
    shell_root.matrix_parent_inverse = arm_empty.matrix_world.inverted()
    shell_root.matrix_world = M
    if hide_cast:
        for ch in arm_empty.children:
            b = ch.name.split('.')[0]
            if ch.type == 'MESH' and (b[-2:] in ('AL', 'AR') or b[-3:] in ('HdL', 'HdR')):
                ch.hide_render = ch.hide_viewport = True
    bpy.context.view_layer.update()


def cast_arm(cast_coll, side):
    """the arm pivot empty of a Cast v2 character collection: side 'L' (the -X arm) or 'R'."""
    for o in list(cast_coll.all_objects):
        if o.type == 'EMPTY' and o.name.split('.')[0].endswith('arm' + side):
            return o
    raise KeyError('arm' + side)


def fists_on(fists_coll, hero_coll, stone=1.0, frame=None):
    """both stone fists on the Hero kid (they follow his arm empties). stone: 0 = skin, 0.5 = the fists are stone,
    1 = fists and forearms. Call again with another value / frame to key the change."""
    out = []
    for sd in ('L', 'R'):
        f = find(fists_coll, 'WD_StoneFist_' + sd)
        if f.parent is None:
            attach_arm(f, cast_arm(hero_coll, sd))
        set_prop(f, 'stone', stone, frame)
        _show(f, stone > 0.001, frame)
        out.append(f)
    return out


def fist_point(fist, front=0.0):
    """world position of the knuckles of a fist shell (for placing WD_PunchDust on a hit)."""
    bpy.context.view_layer.update()
    return fist.matrix_world @ Vector((0, -0.3 - front, -1.62))


def punch_dust(dust_coll, at, shape='A', toward=None, density=1.0, frame=None):
    """show one punch burst ('A' small: the snout, 'B' medium, 'C' big: the wall) at a world point. toward: a world point the
    punch flies to; the burst's flat ring is turned to face back along it (about Z only)."""
    more_transparent_bounces()
    r = find(dust_coll, 'WD_PunchDust')
    rz = 0.0
    if toward is not None:
        d = Vector(toward) - Vector(at)
        rz = math.atan2(-d.x, d.y)
    r.matrix_world = Matrix.Translation(Vector(at)) @ Matrix.Rotation(rz, 4, 'Z')
    set_prop(r, 'density', density, frame)
    for o in r.children:
        b = o.name.split('.')[0]
        _show(o, shape is not None and b.endswith('_' + shape), frame)
    return r


# ---------------------------------------------------------------- the king's wall
WALL_STATES = {'INTACT': 0.0, 'CRACKED': 0.3, 'COLLAPSING': 0.62, 'RUBBLE': 1.0}


def _c01(x):
    return max(0.0, min(1.0, x))


def set_crumble(coll, t, frame=None):
    """the wall's state on one 0..1 dial (a still per value; key it with `frame` for a sequence):
      0.00 intact · 0.05-0.30 cracks spread from the punch and the middle blocks shake loose (0.3 = CRACKED)
      0.35-0.95 the middle falls: blocks tumble out to two heaps, dust burst then the big cloud (0.62 = COLLAPSING)
      1.00 RUBBLE: two heaps, a clear road 13 BU wide through the middle, a little dust still hanging.
    The two wings always stay standing."""
    more_transparent_bounces()
    t = _c01(float(t))
    root = find(coll, 'WD_KingsWall')
    root['crumble'] = t
    set_prop(root, 'crack', _c01(t / 0.3), frame)
    u = _c01((t - 0.35) / 0.6)
    shake = _c01((t - 0.08) / 0.22)
    for o in root.children:
        b = o.name.split('.')[0]
        if '_Block_' not in b:
            continue
        p0 = Vector(o['p0']); p1 = Vector(o['p1']); r1 = o['r1']; dl = o['delay']
        rng = random.Random(int(o['seed']) * 7919 + 17)
        ui = _c01((u * 1.55 - dl * 0.55))
        jit = Vector((rng.uniform(-1, 1), rng.uniform(-1, 1) - 0.5, rng.uniform(-0.3, 0.3))) * 0.16 * shake * (1.2 - dl)
        jr = [rng.uniform(-1, 1) * 0.035 * shake * (1.2 - dl) for _ in range(3)]
        if ui <= 0:
            o.location = p0 + jit; o.rotation_euler = jr
        else:
            e = ui * ui * (3 - 2 * ui)
            p = p0.lerp(p1, e)
            p.z = p0.z + (p1.z - p0.z) * (ui ** 1.7) + 1.6 * math.sin(math.pi * ui) * (1 - ui)
            o.location = p + jit * (1 - e)
            o.rotation_euler = [jr[k] * (1 - e) + r1[k] * e for k in range(3)]
        if frame is not None:
            o.keyframe_insert('location', frame=frame); o.keyframe_insert('rotation_euler', frame=frame)
    _show(find(coll, 'WD_KingsWall_Rubble'), t >= 0.7, frame)
    for name, on, dens in (('Burst', 0.28 <= t < 0.5, 1.0),
                           ('Big', 0.42 <= t < 0.97, 0.85 * _c01(min((t - 0.38) / 0.12, (1.02 - t) / 0.3))),
                           ('Low', t >= 0.8, 0.55)):
        d = find(coll, 'WD_KingsWall_Dust_' + name)
        _show(d, on, frame)
        if on:
            set_prop(d, 'density', dens, frame)
    bpy.context.view_layer.update()
    return root


def wall_state(coll, name, frame=None):
    """'INTACT', 'CRACKED', 'COLLAPSING' or 'RUBBLE'."""
    return set_crumble(coll, WALL_STATES[name], frame)


def wall_dust(coll, which=None, density=1.0, frame=None):
    """override the dust after set_crumble: which = None (no dust), 'Burst', 'Big' or 'Low'."""
    for name in ('Burst', 'Big', 'Low'):
        d = find(coll, 'WD_KingsWall_Dust_' + name)
        _show(d, name == which, frame)
        if name == which:
            set_prop(d, 'density', density, frame)


# ---------------------------------------------------------------- iron gate, tablet, scale
def gate_open(coll, value, frame=None, lock=None):
    """the two iron doors: 0 = shut, 1 = wide open (they swing out toward the yard and lie along the passage walls).
    lock: True shows the lock bar + padlock (only makes sense at 0), False hides it, None leaves it."""
    g = find(coll, 'WD_IronGate')
    set_prop(g, 'open', value, frame)
    if lock is not None:
        _show(find(coll, 'WD_IronGate_LockBar'), bool(lock) and value < 0.02, frame)
    return g


def gate_pen(coll, on=True):
    """show / hide the plain stone pen behind the gatehouse (hide it when the gate stands against a building or a wall)."""
    _show(find(coll, 'WD_IronGate_Pen'), on)


def tablet_glint(coll, on=True, frame=None, at=None):
    """the little star glint ('something glittered'). at: a local position on the tablet (default: its top right corner)."""
    g = find(coll, 'WD_StoneTablet_Glint')
    if at is not None:
        g.location = at
    _show(g, on, frame)
    return g


def tablet_in_rubble(tablet_coll, wall_coll, lean=22.0, turn=-12.0, sink=0.3):
    """set the carved stone part-buried in the rubble at the wall's tablet socket, leaning back, its carved face to the yard (-Y)."""
    bpy.context.view_layer.update()
    s = find(wall_coll, 'WD_KingsWall_Socket_Tablet').matrix_world
    wr = find(wall_coll, 'WD_KingsWall').matrix_world.to_quaternion().to_matrix().to_4x4()
    t = find(tablet_coll, 'WD_StoneTablet')
    t.matrix_world = Matrix.Translation(s.translation - Vector((0, 0, sink))) @ wr @ Matrix.Rotation(math.radians(turn), 4, 'Z') @ Matrix.Rotation(math.radians(lean), 4, 'X')
    bpy.context.view_layer.update()
    return t


def scale_reading(coll, value, frame=None):
    """the needle of WD_KingsScale: 0 = the 0 mark ... 1 = the 999 mark. Marks sit at 0, 1/7, 2/7 ...: 0 1 2 3 10 100 500 999
    (so 'a two' = 2/7 = 0.286, 'nine hundred' is about 0.97)."""
    for base in ('WD_KingsScale', 'WD_KingsScale_Broken'):
        if has(coll, base):
            set_prop(find(coll, base), 'reading', value, frame)

# Wall Dust: the war boar's poses (one-frame Actions on muted NLA tracks + poses.json). Built for still frames.
from wd_lib import *
from wd_boar import FA, RA

Y = Vector((0, 1, 0))


def aim(a, bn, d):
    pb = a.pose.bones[bn]
    bpy.context.view_layer.update()
    M = pb.matrix.copy(); q = M.to_quaternion()
    dq = (q @ Y).rotation_difference(Vector(d).normalized())
    pb.matrix = Matrix.LocRotScale(M.translation, dq @ q, None)
    bpy.context.view_layer.update()


def head_of(a, bn):
    bpy.context.view_layer.update()
    return a.pose.bones[bn].matrix.translation.copy()


def blen(a, bn):
    return a.data.bones[bn].length


def rest_rot(a, bn, pitch=0.0, yaw=0.0, roll=0.0):
    """give the bone its rest orientation in armature space (whatever its parents do), plus a pitch about X (+ = nose / toe down),
    a yaw about Z and a roll about Y."""
    pb = a.pose.bones[bn]
    bpy.context.view_layer.update()
    M = pb.matrix.copy()
    q = (Matrix.Rotation(R(yaw), 3, 'Z') @ Matrix.Rotation(R(roll), 3, 'Y') @ Matrix.Rotation(R(pitch), 3, 'X')).to_quaternion() @ a.data.bones[bn].matrix_local.to_quaternion()
    pb.matrix = Matrix.LocRotScale(M.translation, q, None)
    bpy.context.view_layer.update()


def leg(a, which, sd, ankle, hint=None, hoof=0.0):
    """two-bone IK: plant the ankle (armature space). which 'Front' / 'Rear'. hoof: toe pitch in degrees (+ = toe down)."""
    U, L, H = f'WD_{which}Upper{sd}', f'WD_{which}Lower{sd}', f'WD_{which}Hoof{sd}'
    S = head_of(a, U)
    hint = hint or ((0, -1, 0.2) if which == 'Front' else (0, 1, 0.2))
    K, A = two_bone(S, Vector(ankle), blen(a, U), blen(a, L), hint)
    aim(a, U, K - S); aim(a, L, A - K)
    rest_rot(a, H, hoof)


def legs(a, fl=None, fr=None, rl=None, rr=None, hoofs=(0, 0, 0, 0)):
    for (which, sd, t, base, hf) in (('Front', 'L', fl, FA['L'], hoofs[0]), ('Front', 'R', fr, FA['R'], hoofs[1]),
                                     ('Rear', 'L', rl, RA['L'], hoofs[2]), ('Rear', 'R', rr, RA['R'], hoofs[3])):
        t = (0, 0, 0) if t is None else t
        leg(a, which, sd, Vector(base) + Vector(t), hoof=hf)


def body(a, move=(0, 0, 0), pitch=0.0, pivot=(0, 2, 12), roll=0.0, yaw=0.0):
    pose_move(a, 'WD_Body', move)
    p = Vector(pivot) + Vector(move)
    if pitch:
        pose_rot_about(a, 'WD_Body', 'X', pitch, p)
    if roll:
        pose_rot_about(a, 'WD_Body', 'Y', roll, p)
    if yaw:
        pose_rot_about(a, 'WD_Body', 'Z', yaw, p)


def head(a, neck=0.0, pitch=0.0, yaw=0.0, roll=0.0, neck_yaw=0.0, floor=0.35):
    """neck: extra pitch of the neck (+ = down). pitch: head pitch in armature space relative to its rest (+ = nose down)."""
    pose_rot(a, 'WD_Neck', 'X', neck)
    if neck_yaw:
        pose_rot(a, 'WD_Neck', 'Z', neck_yaw)
    rest_rot(a, 'WD_Head', pitch, yaw, roll)
    for _ in range(60):                                   # never push the head through the ground: lift the neck until it clears
        if group_min_z(a, ('WD_Head',)) >= floor:
            break
        if _ < 14:
            pose_rot(a, 'WD_Neck', 'X', -1.5)
        else:
            pitch -= 1.5
        rest_rot(a, 'WD_Head', pitch, yaw, roll)


BODY = [None]


def group_min_z(a, bones):
    o = BODY[0]
    bpy.context.view_layer.update()
    d = bpy.context.evaluated_depsgraph_get()
    ev = o.evaluated_get(d); me = ev.to_mesh()
    idx = {o.vertex_groups[b].index for b in bones if b in o.vertex_groups}
    z = min((v.co.z for v in me.vertices if any(g.group in idx for g in v.groups)), default=9.0)
    ev.to_mesh_clear()
    return z


def ground_it(a, floor=0.0, bones=None):
    """lift / drop the whole boar so its lowest point (or the lowest point of the given bones) sits on the ground."""
    z = group_min_z(a, bones or [b.name for b in a.data.bones])
    pose_move(a, 'WD_Body', (0, 0, floor - z))


def dirs(a, d, bones):
    """aim bones along armature-space directions (after the body has been turned)."""
    for bn, v in zip(bones, d):
        aim(a, bn, v)


def stand(a):
    pass


def head_down(a):
    """aiming at the kids: head low, spear tusks levelled at them, one front hoof pawing the ground."""
    body(a, (0, -1.2, -1.0), 7)
    legs(a, fl=(0, 1.6, 0), fr=(0, -1.0, 2.2), rl=(0, 2.4, 0), rr=(0, 0.6, 0), hoofs=(0, 46, 14, 6))
    head(a, 14, 16)
    pose_rot(a, 'WD_Tail', 'X', 30)


def charge(a):
    """full gallop, head down, tusks first, all four hooves off the ground."""
    body(a, (0, 0, 1.6), 6)
    legs(a, fl=(0, -7.6, 2.4), fr=(0, -4.6, 0.8), rl=(0, 6.6, 3.2), rr=(0, 4.2, 0.6), hoofs=(-38, -22, 58, 34))
    head(a, 12, 14)
    pose_rot(a, 'WD_Tail', 'X', 70)


def on_back(a):
    """flipped onto its back, skidding: belly up, legs waving in the air, head tipped back. Funny, not hurt."""
    for sd, s in (('L', 1), ('R', -1)):          # leg shapes first (body space), then the whole body is turned over
        pose_rot(a, f'WD_FrontUpper{sd}', 'X', -38 if sd == 'L' else -8); pose_rot(a, f'WD_FrontUpper{sd}', 'Y', -s * 16)
        pose_rot(a, f'WD_FrontLower{sd}', 'X', 62 if sd == 'L' else 40)
        pose_rot(a, f'WD_RearUpper{sd}', 'X', 30 if sd == 'R' else 4); pose_rot(a, f'WD_RearUpper{sd}', 'Y', -s * 14)
        pose_rot(a, f'WD_RearLower{sd}', 'X', -58 if sd == 'R' else -34)
        pose_rot(a, f'WD_FrontHoof{sd}', 'X', 40); pose_rot(a, f'WD_RearHoof{sd}', 'X', -30)
    pose_rot(a, 'WD_Neck', 'X', -2); pose_rot(a, 'WD_Head', 'X', -4); pose_rot(a, 'WD_Head', 'Y', 8)
    pose_rot(a, 'WD_Tail', 'X', -40)
    body(a, (0, 0, 0), pitch=10, roll=172, yaw=-6)
    ground_it(a, -1.9)       # the mane spikes dig a furrow: the iron back plates lie on the ground


def getting_up(a):
    """rolling back onto its feet: haunches still down, front legs propped, head shaking itself awake."""
    body(a, (0, 1.5, -3.4), -17, pivot=(0, 9, 12), roll=9)
    legs(a, fl=(0.6, -3.4, 0), fr=(-1.4, 0.8, 0), rl=(1.2, -5.2, 0), rr=(-0.6, -3.6, 0), hoofs=(-10, 4, 30, 24))
    head(a, 6, 8, yaw=-14, roll=-13)
    pose_rot(a, 'WD_Tail', 'X', -30)
    ground_it(a)


def flung(a):
    """mid-air, thrown: tumbling, legs splayed. The rig's origin stays on the ground under it (about 12 BU of air)."""
    for sd, s in (('L', 1), ('R', -1)):
        pose_rot(a, f'WD_FrontUpper{sd}', 'X', -46 if sd == 'L' else 18); pose_rot(a, f'WD_FrontUpper{sd}', 'Y', -s * 22)
        pose_rot(a, f'WD_FrontLower{sd}', 'X', 30)
        pose_rot(a, f'WD_RearUpper{sd}', 'X', 40 if sd == 'R' else -14); pose_rot(a, f'WD_RearUpper{sd}', 'Y', -s * 20)
        pose_rot(a, f'WD_RearLower{sd}', 'X', -30)
    pose_rot(a, 'WD_Neck', 'X', -10); pose_rot(a, 'WD_Head', 'X', -12); pose_rot(a, 'WD_Head', 'Z', 12)
    pose_rot(a, 'WD_Tail', 'X', 50)
    body(a, (0, 0, 0), pitch=-34, roll=128, yaw=24)
    ground_it(a, 9.0)


def asleep(a):
    """flat on its belly in the rubble, legs sprawled out front and back, chin on the ground, fast asleep."""
    for sd, s in (('L', 1), ('R', -1)):
        pose_rot(a, f'WD_FrontUpper{sd}', 'X', 62); pose_rot(a, f'WD_FrontUpper{sd}', 'Z', -s * (22 if sd == 'L' else 8))
        pose_rot(a, f'WD_FrontLower{sd}', 'X', 16); pose_rot(a, f'WD_FrontHoof{sd}', 'X', -30)
        pose_rot(a, f'WD_RearUpper{sd}', 'X', -74); pose_rot(a, f'WD_RearUpper{sd}', 'Z', s * (14 if sd == 'R' else 26))
        pose_rot(a, f'WD_RearLower{sd}', 'X', -22); pose_rot(a, f'WD_RearHoof{sd}', 'X', 70)
    body(a, (0, 0, -5.6), 2, roll=7)
    pose_rot(a, 'WD_Neck', 'X', 14)
    rest_rot(a, 'WD_Head', 2, yaw=14, roll=-10)
    pose_rot(a, 'WD_Tail', 'X', -60)
    ground_it(a)
    # chin down on the ground
    for _ in range(40):
        if group_min_z(a, ('WD_Head',)) <= 0.25:
            break
        pose_rot(a, 'WD_Neck', 'X', 1.0)
        rest_rot(a, 'WD_Head', 2, yaw=14, roll=-10)


DEFS = [('STAND', stand), ('HEAD_DOWN', head_down), ('CHARGE', charge), ('ON_BACK', on_back), ('GETTING_UP', getting_up), ('FLUNG', flung),
        ('ASLEEP_IN_RUBBLE', asleep)]
LOOK = {'STAND': dict(eyes='Open', smoke=True), 'HEAD_DOWN': dict(eyes='Open', smoke=True), 'CHARGE': dict(eyes='Open', smoke=True),
        'ON_BACK': dict(eyes='Shocked', smoke=False), 'GETTING_UP': dict(eyes='Open', smoke=False), 'FLUNG': dict(eyes='Shocked', smoke=False),
        'ASLEEP_IN_RUBBLE': dict(eyes='Closed', smoke=False, snore=True)}


def build(arm, body_obj):
    acts, out, notes = [], {}, {}
    BODY[0] = body_obj
    for name, fn in DEFS:
        pose_reset(arm); fn(arm)
        bpy.context.view_layer.update()
        acts.append(save_action(arm, 'WD_BOAR_' + name)); out['WD_BOAR_' + name] = pose_dict(arm)
        d = bpy.context.evaluated_depsgraph_get()
        nt = {}
        for o in arm.children:
            if o.type == 'EMPTY' and 'Socket' in o.name:
                nt[o.name] = [round(x, 2) for x in o.evaluated_get(d).matrix_world.translation]
        ev = body_obj.evaluated_get(d); me = ev.to_mesh()
        co = np.zeros(len(me.vertices) * 3); me.vertices.foreach_get('co', co); co = co.reshape(-1, 3)
        nt['bounds'] = [[round(float(x), 2) for x in co.min(axis=0)], [round(float(x), 2) for x in co.max(axis=0)]]
        ev.to_mesh_clear()
        nt['look'] = LOOK[name]
        notes['WD_BOAR_' + name] = nt
        print('POSE', name, nt)
    pose_reset(arm); push_nla(arm, acts)
    return {'poses': out, 'sockets': notes}

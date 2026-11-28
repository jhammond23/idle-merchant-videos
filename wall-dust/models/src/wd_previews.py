# Wall Dust preview stills. SHOT=<name> python3 -I wd_previews.py  (writes ../_pv_<name>.png)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from wd_pv import *
wd = la
SHOT = os.environ.get('SHOT', 'boar')
OUT = os.path.join(HERE, '..', f'_pv_{SHOT}.png')
E = os.environ.get
GROUND = '#9A917F'


def cam_env(cam0, at0, lens0):
    cx, cy, cz = [float(x) for x in E('CAM', cam0).split(',')]
    ax, ay, az = [float(x) for x in E('AT', at0).split(',')]
    return camera_((cx, cy, cz), (ax, ay, az), float(E('LENS', lens0)))


KIND = E('KIND', 'day')
EXPO = float(E('EXPO')) if E('EXPO') else -1.05

if SHOT == 'boar':
    names = list(wd.BOAR_POSES)
    only = E('ONLY')
    for n in names:
        if only and n not in only.split(','):
            continue
        new_scene()
        ground(GROUND)
        c = append('WD_WarBoar')
        wd.boar_pose(c, n, poses_json=PJ)
        if n in ('ON_BACK', 'GETTING_UP', 'FLUNG', 'ASLEEP_IN_RUBBLE'):
            wd.boar_crack(c, 1.0)
        if E('CRACK'):
            wd.boar_crack(c, float(E('CRACK')), chips=True)
        person('Hero kid', (0, -42 if n != 'FLUNG' else -30, 0), rz=180)
        if E('SIDE'):
            cam = camera_((-120, -8, 9), (0, -6, 11), 50)
        elif E('FRONT'):
            cam = camera_((10, -90, 8), (0, -20, 11), 50)
        else:
            cam = cam_env('40,-72,10', '0,-10,10' if n != 'FLUNG' else '6,-4,22', 50 if n != 'FLUNG' else 32)
        tag = '_side' if E('SIDE') else ('_front' if E('FRONT') else '')
        render(cam, os.path.join(HERE, '..', f'_pv_boar_{n}{tag}.png'), kind=KIND, sun_el=45, az_off=25 if not E('SIDE') else -30, w=int(E('TW', 640)), h=int(E('TH', 480)), exposure=EXPO, auto=False)

if SHOT == 'crack':
    for cv in (0.0, 0.3, 0.6, 1.0):
        new_scene(); ground(GROUND)
        c = append('WD_WarBoar'); wd.boar_pose(c, 'HEAD_DOWN', poses_json=PJ); wd.boar_crack(c, cv, chips=(cv == 0.3))
        person('Hero kid', (0, -34, 0), rz=180)
        cam = cam_env('26,-62,9', '0,-12,9', 50)
        render(cam, os.path.join(HERE, '..', f'_pv_crack_{int(cv * 100):03d}.png'), kind=KIND, sun_el=45, az_off=25, w=640, h=480, exposure=EXPO, auto=False)

if SHOT == 'wall':
    for st in (E('ONLY') or 'INTACT,CRACKED,COLLAPSING,RUBBLE').split(','):
        new_scene(); ground(GROUND)
        c = append('WD_KingsWall')
        if st in wd.WALL_STATES:
            wd.wall_state(c, st)
        else:
            wd.set_crumble(c, float(st))
        person('Hero kid', (0, -5.2, 0), rz=0, arms={'L': (-80, 0, 0), 'R': (-80, 0, 0)} if st != 'INTACT' else None)
        person('Little sister', (-6, -9, 0), rz=10)
        if E('BACK'):
            cam = camera_((30, 60, 14), (0, 0, 7), 35)
        else:
            cam = cam_env('24,-62,9', '0,0,8', 30)
        render(cam, os.path.join(HERE, '..', f'_pv_wall_{st}{"_back" if E("BACK") else ""}.png'), kind=KIND, sun_el=45, az_off=30, w=int(E('TW', 720)), h=int(E('TH', 480)), exposure=EXPO, auto=False)

if SHOT == 'fists':
    ground(GROUND)
    for i, sv in enumerate((0.0, 0.5, 1.0)):
        k = person('Hero kid', (-5.4 + i * 5.0, 0, 0), rz=-12, arms={'L': (-75, 0, -12), 'R': (-35, 0, 10)})
        c = append('WD_StoneFists')
        fs = wd.fists_on(c, k, sv)
        if i == 2:
            d = append('WD_PunchDust')
            p = wd.fist_point(fs[0])
            wd.punch_dust(d, (8.6, 0.5, 3.0), 'A')
        label(f'stone {sv}', (-4.2 + i * 4.2, 0, 0))
    cam = cam_env('2.6,-21,3.6', '1.3,0,2.4', 50)
    render(cam, OUT, kind=KIND, sun_el=45, exposure=EXPO, auto=False, w=int(E('TW', 960)), h=int(E('TH', 540)))
    if E('MEASURE'):
        for o in list(k.all_objects):
            if o.type in ('MESH', 'EMPTY') and ('arm' in o.name or 'Hd' in o.name or o.name.split('.')[0][-2:] in ('AL', 'AR')):
                print('CAST', o.name, o.type, [round(x, 3) for x in o.matrix_world.translation], [round(x, 3) for x in o.dimensions], [[round(c, 3) for c in b] for b in (o.bound_box[0], o.bound_box[6])] if o.type == 'MESH' else '')

if SHOT == 'gate':
    for ov in [float(x) for x in (E('ONLY') or '0,0.5,1').split(',')]:
        new_scene(); ground(GROUND)
        c = append('WD_IronGate'); wd.gate_open(c, ov, lock=(ov == 0))
        if ov == 1:
            b = append('WD_WarBoar'); wd.boar_pose(b, 'STAND', poses_json=PJ); wd.place(b, (0, -6, 0))
        person('Hero kid', (-6, -30, 0), rz=180)
        cam = cam_env('24,-70,6', '0,0,15', 32)
        render(cam, os.path.join(HERE, '..', f'_pv_gate_{int(ov * 100):03d}.png'), kind=KIND, sun_el=45, az_off=25, w=int(E('TW', 600)), h=int(E('TH', 600)), exposure=EXPO, auto=False)

if SHOT == 'tablet':
    ground(GROUND)
    c = append('WD_StoneTablet'); wd.tablet_glint(c, True)
    person('Hero kid', (-2.6, 1.4, 0), rz=25)
    cam = cam_env('1.3,-4.4,1.7', '-0.25,0,0.75', 50)
    render(cam, OUT, kind=KIND, sun_el=50, az_off=35, exposure=EXPO, auto=False, w=int(E('TW', 720)), h=int(E('TH', 720)))

if SHOT == 'scale':
    ground(GROUND)
    a = append('WD_KingsScale'); wd.place(a, (-5.5, 0, 0)); wd.scale_reading(a, 2 / 7)
    b = append('WD_KingsScale_Broken'); wd.place(b, (5.5, 0, 0))
    person('Little sister', (-5.5, -0.7, 1.59), rz=180)
    person('Hero kid', (5.5, -0.7, 1.59), rz=180)
    cam = cam_env('3,-34,8', '0,0,7.2', 50)
    render(cam, OUT, kind=KIND, sun_el=45, az_off=20, exposure=EXPO, auto=False, w=int(E('TW', 900)), h=int(E('TH', 720)))

if SHOT == 'lineup':
    ground(GROUND)
    w = append('WD_KingsWall'); wd.place(w, (0, 30, 0))
    g = append('WD_IronGate'); wd.place(g, (-52, 10, 0)); wd.gate_open(g, 0.0, lock=True)
    b = append('WD_WarBoar'); wd.boar_pose(b, 'STAND', poses_json=PJ); wd.place(b, (-10, 6, 0), rz=-20)
    a = append('WD_KingsScale'); wd.place(a, (22, -2, 0), rz=10); wd.scale_reading(a, 2 / 7)
    a2 = append('WD_KingsScale_Broken'); wd.place(a2, (33, -2, 0), rz=10)
    t = append('WD_StoneTablet'); wd.place(t, (12, -22, 0))
    hs = append('WD_HaulStones'); wd.place(hs, (18, -22, 0))
    k = person('Hero kid', (6, -22, 0), rz=10, arms={'L': (-70, 0, -10), 'R': (-40, 0, 10)})
    f = append('WD_StoneFists'); wd.fists_on(f, k, 1.0)
    person('Little sister', (1.5, -22, 0), rz=-5)
    d = append('WD_PunchDust'); wd.punch_dust(d, (24, -22, 2.0), 'B')
    cam = cam_env('10,-120,26', '-6,4,10', 40)
    render(cam, OUT, kind=KIND, sun_el=45, az_off=25, exposure=EXPO, auto=False, w=int(E('TW', 1280)), h=int(E('TH', 720)))

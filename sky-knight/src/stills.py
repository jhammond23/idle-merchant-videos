# skyknight approval stills. python3 -I stills.py <id> [pv]   (pv = 360x640 quick preview into work/pv/)
# ids: s01 s01b s02 s03 s04 s05 s05b s06 s07 s08
import sys, os, math, time, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector, Matrix, Euler
import sk_scene as S
import sk_lib as F
import sk_models as M
V = Vector
B = '/tmp/claude-0/tv/skyknight/build'
SID = sys.argv[1]; MODE = sys.argv[2] if len(sys.argv) > 2 else 'final'; PV = MODE in ('pv', 'mid')
RES = {'pv': (360, 640), 'mid': (540, 960)}.get(MODE, (1080, 1920))
SAMP = int(os.environ.get('SAMP', {'pv': '6', 'mid': '12'}.get(MODE, '24')))
OUT = '%s/work/pv/%s%s.png' % (B, SID, '_mid' if MODE == 'mid' else '') if PV else '%s/work/raw_%s.png' % (B, SID)
T0 = time.time()


def cam(loc, at, lens, roll=0.0):
    c = F.camera(V(loc), V(at), lens=lens, roll=roll); c.data.clip_end = 30000; return c


def lights_on(at, key=(900, 35, 28, 20, 8), rim=(1400, 160, 30, 22, 6), keycol=(1.0, 0.88, 0.7), rimcol=(1.0, 0.92, 0.8)):
    """warm key on the subject + a back rim (bible: one strong warm key + a rim on every character)"""
    e, az, el, d, s = key; F.key(at, energy=e, az=az, el=el, dist=d, size=s, color=keycol)
    if rim:
        e, az, el, d, s = rim; F.key(at, energy=e, az=az, el=el, dist=d, size=s, color=rimcol)


def isle(v3=(), samples=None):
    S.setup('sky_isles', samples=samples or SAMP, v3=v3, res=RES)
    pc = S.crown_isle()
    return pc


def remy(pc, x, y, rot, face='determined', **pose):
    p = S.P['hero']; z = S.ground_z(x, y)
    p.put(x, y, z, rot=rot).face(face); p.pose(**pose); return p


# ====================================================================== 03: the giants on guard, the orb between them, Remy small in front
def s03():
    pc = isle()
    ga, gb = S.giants(pc, ('guard', 'guard'), eyes=False)
    S.orb(pc, 'calm')
    p = remy(pc, pc.x + 3.0, pc.y - 36, rot=180 + 32, face='determined', aL=(8, 10), aR=(8, 10), head=(14, 0, 0))   # 3/4 back to us, looking up at the giants
    h = S.give('hero', 'handle')
    S.sun(az=-35, el=40)
    cam((pc.x + 11, pc.y - 58, pc.z + 3.0), (pc.x + 2.5, pc.y + 10, pc.z + 33), 20)
    lights_on(p.headpos(), key=(500, 30, 25, 14, 6), rim=None)


# ====================================================================== 04: FRAME 0 — both giants kneel to small Remy holding the GIANT blade up past the clouds
def s04():
    S.KIT['no_north_pillars'] = True
    pc = isle()
    # poster: Remy front and centre facing us, blade straight up the middle; behind him the two giants kneel (3/4 to us), heads bowed,
    # eyes lit, dust at the knees; the orb between them; the cloud deck split above with sun shafts pouring down
    rx, ry = pc.x, pc.y - 16.0
    ga, gb = S.giants(pc, ('kneel', 'kneel'), eyes=True, spread=24.0, back=34.0, rot=(24.0, -24.0), extra=({'bow': 38}, {'bow': 38}))
    S.orb(pc, 'calm', dy=26.0)
    p = remy(pc, rx, ry, rot=0, face='det_grin', aL=(26, 30), aR=(174, 6), head=(0, 0, 0))
    h = S.give('hero', 'handle', dir=(0.0, 0.05, 1.0))
    bl = M.blade('giant', parent=h); bl.location = (0, 0, 0.49)
    for g in (ga, gb): M.giant_dust(g, 'knee', seed=3 if g is ga else 7)
    S.sun(az=float(os.environ.get('SUNAZ', 200)), el=float(os.environ.get('SUNEL', 45)))
    hp = S.P['hero'].hand('R')
    M.sparks(None, hp + V((0, 0, 2.5)), n=110, r=(0.8, 5.5), seed=11, size=0.03, streak=0.4, up=1.2, strength=6.0,
             cols=[('gold', M.srgb(255, 205, 90)), ('white', M.srgb(255, 248, 225))])
    F.point(V((rx, ry + 2.5, pc.z + 0.8)), energy=2500, color=(1.0, 0.82, 0.55), radius=1.0)
    ztop = pc.z + 330
    M.cloud_deck(None, ztop, (rx, ry + 200), radius=800, gap=(rx, 0, 55), n=150, seed=5, thick=28)
    M.rays(None, (rx, ry + 140, ztop - 10), [(rx - 60, ry + 40, pc.z), (rx + 55, ry + 30, pc.z), (rx - 20, ry + 10, pc.z), (rx + 25, ry - 5, pc.z), (rx - 95, ry + 70, pc.z), (rx + 90, ry + 80, pc.z)],
           w=[40, 44, 30, 34, 52, 52], strength=1.7, alpha=0.42)
    cam((rx + 0.8, ry - 15.0, pc.z + 1.0), (rx, ry + 10, pc.z + 1.0 + 27 * math.tan(math.radians(26))), 18)
    lights_on(p.headpos(), key=(700, 25, 20, 12, 6), rim=(2000, 170, 35, 16, 8))
    for g in (ga, gb):      # soft front fill on the backlit giants so the stone + moss read after the grade
        F.key(g.world('chest', (0, -1.0, 1.0)), energy=float(os.environ.get('GFILL', 22000)), az=0, el=22, dist=60, size=30, color=(1.0, 0.95, 0.88))


def town(v3=('pointer', 'laugher', 'whisper', 'gasper', 'cheerer', 'dropper')):
    S.setup('town_square', samples=SAMP, v3=v3, res=RES)
    # the Cast v2 orbs (none here) / lamp globes stay dark by day
    return S.TS_CHEST.copy()


CROWD = [  # key, angle round the chest (deg, 0 = south / camera side), distance
    ('pointer', 95, 13.5), ('laugher', 62, 12.5), ('whisper', -78, 13.0), ('cheerer', 130, 15.0), ('dropper', -120, 15.5),
    ('gasper', 35, 11.5), ('rich', -150, 16.0), ('noob', 155, 15.5), ('sis', -45, 11.0)]


def crowd(c, emo='happy', skip=(), turn=0.0):
    out = []
    for k, a, d in CROWD:
        if k in skip or k not in S.P: continue
        x = c.x + math.sin(math.radians(a)) * d; y = c.y - math.cos(math.radians(a)) * d
        p = S.P[k]
        rot = math.degrees(math.atan2(c.x - x, -(c.y - y))) + turn
        p.put(x, y, 0.0, rot=rot)
        if k in F.V3:
            p.pose({'happy': None, 'shock': 'shocked', 'laugh': 'laugh'}.get(emo) if emo != 'happy' else None)
            p.face({'happy': 0, 'shock': 1, 'laugh': 2}.get(emo, 0))
        else:
            F.emo(p, {'happy': 'happy', 'shock': 'shock', 'laugh': 'laugh'}[emo])
            if emo == 'shock': p.pose(aL=(60, 25), aR=(70, 25), head=(12, 0, 0))
            else: p.pose(aL=(6, 8), aR=(6, 8), head=(6, 0, 0))
        out.append(p)
    return out


# ====================================================================== 01 / 01b: the golden chest in sunny Town Square
def s01():
    c = town(); S.town_chest('closed')
    crowd(c, 'happy')
    for k, dx, dy, rot, face in (('hero', -3.0, -12.5, 175, 'awe'), ('girl', 3.5, -13.0, 190, 'happy'), ('big', 7.5, -11.0, 200, 'happy'), ('bacon', -7.0, -11.5, 160, 'happy')):
        p = S.P[k]; p.put(c.x + dx, c.y + dy, 0, rot=rot).face(face); p.pose(aL=(6, 8), aR=(6, 8), head=(12, 0, 0))
    cam((c.x - 13, c.y - 27, 5.5), (c.x + 2.5, c.y + 3, 8.5), 24)
    lights_on(V((c.x, c.y - 4, 6)), key=(2500, 25, 30, 24, 14), rim=None)


def s01b():
    c = town(); S.town_chest('open')
    crowd(c, 'shock')
    for k, dx, dy, rot, face in (('hero', -1.0, -11.5, 180, 'awe'), ('girl', 4.0, -13.0, 195, 'shocked'), ('big', 8.0, -11.0, 205, 'shocked'), ('bacon', -6.0, -12.0, 165, 'shocked')):
        p = S.P[k]; p.put(c.x + dx, c.y + dy, 0, rot=rot); F.emo(p, 'shock') if k != 'hero' else p.face(face)
        p.pose(aL=(40, 25), aR=(50, 25), head=(20, 0, 0))
    cam((c.x - 12, c.y - 25, 2.5), (c.x + 2.0, c.y + 3, 15.0), 20)
    lights_on(V((c.x, c.y - 4, 6)), key=(2500, 25, 30, 24, 14), rim=None)


def s01c():
    """the closed chest alone, close three-quarter, so the ornament reads"""
    c = town(v3=()); S.town_chest('closed')
    cx_, cy_, cz_ = [float(v) for v in os.environ.get('CCAM', '-9.5,-18.5,4.0').split(',')]
    cam((c.x + cx_, c.y + cy_, cz_), (c.x + 0.4, c.y + 0.5, 6.4), float(os.environ.get('CLENS', 30)))
    lights_on(V((c.x, c.y - 3.5, 6.0)), key=(3000, 30, 32, 18, 10), rim=(2200, 160, 35, 16, 8))


# ====================================================================== 02: the weapons (rendered on transparent film; cards + tags composed in post)
ROWS = [('sling', 'COMMON', 'common'), ('bow', 'RARE', 'gold'), ('fist', 'EPIC', 'gold'), ('handle', 'MYTHIC', 'rainbow'), ('blade', None, None)]


def s02():
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    F.SC = bpy.context.scene; sc = F.SC
    w = bpy.data.worlds.new('w2'); sc.world = w
    nt = w.node_tree; bg = nt.nodes['Background']; bg.inputs[0].default_value = (0.55, 0.7, 1.0, 1); bg.inputs[1].default_value = 1.1
    r = sc.render; r.engine = 'CYCLES'; sc.cycles.device = 'CPU'; sc.cycles.samples = SAMP; sc.cycles.use_denoising = True
    r.resolution_x, r.resolution_y = RES; F.RW, F.RH = RES; r.film_transparent = True; r.threads_mode = 'FIXED'; r.threads = 2
    r.image_settings.color_mode = 'RGBA'
    sc.view_settings.view_transform = 'Standard'; sc.view_settings.look = 'Medium High Contrast'; sc.view_settings.exposure = -0.3
    sun = bpy.data.lights.new('sun', 'SUN'); sun.energy = 3.2; sun.angle = math.radians(8)
    so = bpy.data.objects.new('sun', sun); sc.collection.objects.link(so); so.rotation_euler = (math.radians(28), math.radians(-14), 0)
    bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 1.6, 0), rotation=(math.radians(90), 0, 0)); cat = bpy.context.active_object; cat.is_shadow_catcher = True
    so.rotation_euler = (math.radians(74), 0, math.radians(-18)); sun.angle = math.radians(16)
    Hh = 20.0; row = Hh / 5; X0 = 1.3
    items = {}
    def lay(o, z, x=X0, sc=1.0, extra=(0, 0, 0)):
        o.scale = (sc,) * 3; o.rotation_euler = (math.radians(extra[0]), math.radians(90 + extra[1]), math.radians(extra[2])); o.location = (x, 0, z); return o
    items['sling'] = lay(M.slingshot(), 2 * row - 0.45, X0 - 1.2, 3.0, (0, 0, 0))
    bw = M.bow(); bw.scale = (2.0,) * 3; bw.rotation_euler = (Matrix.Rotation(math.radians(-90), 3, 'X') @ Matrix.Rotation(math.radians(90), 3, 'Y')).to_euler(); bw.location = (X0 + 0.1, 0, row - 0.3); items['bow'] = bw
    fs = M.stone_fist(); fs.scale = (1.55,) * 3; fs.rotation_euler = (math.radians(-12), math.radians(-90), 0); fs.location = (X0 + 0.4, 0, -0.15); items['fist'] = fs
    items['handle'] = lay(M.handle(), -row, X0 - 0.4, 3.3)
    h2 = lay(M.handle('h2'), -2 * row - 0.1, X0 - 3.6, 1.7)
    bl = M.blade('normal', parent=h2); bl.location = (0, 0, 0.49)
    c = bpy.data.cameras.new('cam'); c.type = 'ORTHO'; c.ortho_scale = Hh; c.sensor_fit = 'VERTICAL'
    co = bpy.data.objects.new('cam', c); sc.collection.objects.link(co); sc.camera = co; co.location = (0, -40, 0); co.rotation_euler = (math.radians(90), 0, 0)
    S.KIT['rows'] = row


def post02(raw, out):
    """tier cards + tags under / over the transparent weapons render"""
    from PIL import Image, ImageDraw, ImageFilter
    W_, H_ = Image.open(raw).size
    k = W_ / 1080.0
    bg = Image.new('RGB', (W_, H_))
    d = ImageDraw.Draw(bg)
    for y in range(H_):        # bright sky gradient
        t = y / H_; d.line([(0, y), (W_, y)], fill=(int(120 + 110 * t), int(196 + 46 * t), int(255 - 10 * t)))
    rows = [((156, 160, 168), (206, 210, 216)), ((40, 160, 150), (120, 226, 210)), ((112, 52, 176), (190, 130, 250)), ((236, 150, 30), (255, 220, 110)), ((28, 40, 110), (60, 90, 190))]
    rh = H_ / 5
    for i, (c0, c1) in enumerate(rows):
        x0, y0, x1, y1 = int(40 * k), int(i * rh + 18 * k), int(W_ - 40 * k), int((i + 1) * rh - 18 * k)
        card = Image.new('RGBA', (x1 - x0, y1 - y0)); cd = ImageDraw.Draw(card)
        for y in range(y1 - y0):
            t = y / (y1 - y0); cd.line([(0, y), (x1 - x0, y)], fill=tuple(int(c1[j] + (c0[j] - c1[j]) * t) for j in range(3)) + (235,))
        m = Image.new('L', card.size, 0); ImageDraw.Draw(m).rounded_rectangle([0, 0, card.size[0] - 1, card.size[1] - 1], radius=int(46 * k), fill=255)
        sh = Image.new('RGBA', (W_, H_), (0, 0, 0, 0)); shm = Image.new('L', (W_, H_), 0); ImageDraw.Draw(shm).rounded_rectangle([x0 + 8 * k, y0 + 12 * k, x1 + 8 * k, y1 + 12 * k], radius=int(46 * k), fill=90)
        shm = shm.filter(ImageFilter.GaussianBlur(14 * k)); bg.paste((20, 40, 90), (0, 0), shm)
        bg.paste(card.convert('RGB'), (x0, y0), m)
        ImageDraw.Draw(bg).rounded_rectangle([x0, y0, x1, y1], radius=int(46 * k), outline=(255, 255, 255), width=max(2, int(6 * k)))
    fg = Image.open(raw).convert('RGBA'); bg = bg.convert('RGBA'); bg.alpha_composite(fg)
    tagdir = B + '/work'
    for i, (key, text, style) in enumerate(ROWS):
        if not text: continue
        tp = '%s/tag_%s.png' % (tagdir, text)
        if not os.path.exists(tp): os.system('python3 /tmp/claude-0/tv/tags/tag.py %s "%s" %s 600 > /dev/null' % (style, text, tp))
        t = Image.open(tp).convert('RGBA'); tw = int((300 if style == 'common' else 330) * k); t = t.resize((tw, int(t.height * tw / t.width)), Image.LANCZOS)
        bg.alpha_composite(t, (int(40 * k), int(i * rh + rh / 2 - t.height / 2)))
    bg.convert('RGB').save(out)


# ====================================================================== 05 / 05b: the orb close up, then bursting into a thousand sparks
def s05(state='calm'):
    pc = isle()
    S.giants(pc, ('guard', 'guard'), eyes=False)
    o = S.orb(pc, state, dy=10.0); oc = o['centre'].matrix_world.translation if False else V((pc.x, pc.y + 10.0, pc.z + 5.2))
    if state == 'burst':
        p = remy(pc, pc.x + 0.2, pc.y + 6.6, rot=180 - 10, face='awe', aR=(120, 8), aL=(30, 30), head=(16, 0, 0))
        S.give('hero', 'handle', side='L', dir=(0, -0.3, -1))
    S.sun(az=-35, el=40)
    if state == 'calm':
        cam((oc.x + 5.5, oc.y - 9.5, oc.z - 1.2), (oc.x - 0.2, oc.y, oc.z + 0.6), 35); F.dof((V((oc.x + 5.5, oc.y - 9.5, oc.z - 1.2)) - oc).length, 2.2)
    else:
        cam((oc.x + 11.0, oc.y - 8.0, oc.z - 2.5), (oc.x - 0.5, oc.y - 1.5, oc.z + 0.5), 22)
    lights_on(oc, key=(400, 30, 25, 10, 4), rim=None)


def s05b(): s05('burst')


# ====================================================================== 06: armor + wings of light, rising, giants kneeling below
def s06(view='front'):
    S.KIT['no_north_pillars'] = True
    pc = isle()
    rx, ry = pc.x, pc.y - 8.0
    ga, gb = S.giants(pc, ('kneel', 'kneel'), eyes=True, spread=24.0, back=14.0, rot=(24.0, -24.0), extra=({'bow': 38}, {'bow': 38}))
    S.orb(pc, 'gone', dy=6.0)
    p = S.P['hero']; p.put(rx, ry, pc.z + 7.0, rot=0).face('det_grin'); p.pose(aL=(20, 40), aR=(172, 6), lL=-10, lR=12, head=(4, 0, 0))
    M.armor(p); M.wings(p, span=19.0, spread='up')
    h = S.give('hero', 'handle', dir=(0.05, 0.05, 1.0)); bl = M.blade('giant', parent=h); bl.location = (0, 0, 0.49)
    M.swirl(None, (rx, ry, pc.z + 6.0), radius=3.4, height=7.5, n=320)
    S.sun(az=200, el=45)
    ztop = pc.z + 330
    M.cloud_deck(None, ztop, (rx, ry + 200), radius=800, gap=(rx, 0, 55), n=150, seed=5, thick=28)
    if view == 'front':
        cam((rx + 1.2, ry - 14.0, pc.z + 3.5), (rx, ry + 6, pc.z + 13.0), 20)
        lights_on(p.headpos(), key=(900, 25, 15, 12, 6), rim=(2000, 170, 35, 16, 8))
        for g in (ga, gb):
            F.key(g.world('chest', (0, -1.0, 1.0)), energy=float(os.environ.get('GFILL', 22000)), az=0, el=22, dist=60, size=30, color=(1.0, 0.95, 0.88))
        F.key(V((rx, ry + 2.0, pc.z + 11.0)), energy=float(os.environ.get('WFILL', 9000)), az=0, el=10, dist=30, size=24, color=(1.0, 0.97, 0.92))   # soft fill on the wings' faces
    else:     # 06b: a closer three-quarter view of his back, the wings fully spread, sky behind
        cx_, cy_, cz_ = [float(v) for v in os.environ.get('BCAM', '-4,10.5,9.2').split(',')]
        ax_, ay_, az_ = [float(v) for v in os.environ.get('BAT', '0.6,0,11.6').split(',')]
        cam((rx + cx_, ry + cy_, pc.z + cz_), (rx + ax_, ry + ay_, pc.z + az_), float(os.environ.get('BLENS', 20)))
        lights_on(p.headpos(), key=(500, 30, 25, 12, 6), rim=None)


def s06b(): s06('back')


# ====================================================================== 07: the four kids with their weapons
def s07():
    c = town(v3=())
    S.town_chest('closed')
    y0 = c.y - 11.6
    # front row on the cobbles: Pip, Remy; back row up on the chest dais step: Tara, Gus
    row = [('bacon', -4.4, y0 - 1.2, 0.0, 'happy', 14), ('hero', 1.6, y0 - 1.6, 0.0, 'determined', -4), ('girl', -1.2, y0 + 1.5, 0.9, 'happy', 6), ('big', 4.6, y0 + 1.4, 0.9, 'smug', -12)]
    for k, dx, y, z, face, rot in row:
        p = S.P[k]; p.put(c.x + dx, y, z, rot=rot)
        F.emo(p, face) if k != 'hero' else p.face(face)
    S.P['bacon'].pose(aL=(12, 14), aR=(110, 10), head=(6, 0, 0)); S.give('bacon', 'sling', side='R', dir=(0.1, -0.25, 1.0), scale=1.1)
    S.P['girl'].pose(aL=(75, 18), aR=(12, 14), head=(4, 0, 0)); S.give('girl', 'bow', side='L', dir=(0.15, -0.2, 1.0), spin=90)
    S.P['hero'].pose(aL=(10, 10), aR=(78, 4), head=(6, 0, 0)); S.give('hero', 'handle', side='R', dir=(0.0, -0.4, 1.0), glow=1.2)
    S.P['big'].pose(aL=(10, 12), aR=(120, 26), head=(4, 0, 0)); S.give('big', 'fist', side='R', scale=1.05)
    cam((c.x - 0.2, y0 - 19.0, 3.9), (c.x - 0.2, y0, 4.6), 30)
    lights_on(V((c.x, y0, 3.5)), key=(2600, 20, 25, 22, 12), rim=(2400, 165, 35, 18, 10))


# ====================================================================== 08: the stone hand pins Gus flat (unhurt, grumpy); Tara tumbles into the bushes
def s08():
    pc = isle()
    gus = S.P['big']; gz = pc.z
    G = V((pc.x + 2.0, pc.y - 10.0, gz))
    hand_at = G + V((0, 4.6, 0))
    rot = -90.0; R = Matrix.Rotation(math.radians(rot), 3, 'Z')          # giant B faces west, its right hand comes down on Gus
    groot = hand_at - R @ V((1.2 * M.S_GIANT, -3.0 * M.S_GIANT, 0))
    ga = S.KIT.get('gA') or M.Giant('gA', 'A'); gb = S.KIT.get('gB') or M.Giant('gB', 'B'); S.KIT['gA'], S.KIT['gB'] = ga, gb
    M.giant_pose(ga, 'awake', pc.x - 34, pc.y + 34, gz, rot=-20); ga.eyes(True)
    M.giant_pose(gb, 'press', groot.x, groot.y, gz, rot=rot, extra={'side': 'L', 'hand_at': hand_at}); gb.eyes(True)
    # Gus flat on his belly, legs under the palm, head + arms out toward us, chin up, grumpy (unhurt)
    gus.put(G.x - 0.5, G.y + 1.2, gz + 0.62, rot=0, lean=(90, 0)).face('angry'); gus.pose(aL=(150, 60), aR=(150, 60), head=(-85, 0, 0))
    S.give('big', 'fist', side='R', scale=1.05)
    M.puffs(None, [(hand_at.x + dx, hand_at.y + dy, gz) for dx, dy in ((7, 1), (-7, 3), (0, 8), (6, 6), (-6, 7))], r=1.5, n=5, seed=4, alpha=0.4)
    M.chips(None, hand_at + V((0, 0, 0.2)), 30, 7.0, seed=6, zmax=2.5)
    # Tara upside down, boots in the air, tumbling into a soft flowering bush
    bx, by = G.x - 10.5, G.y + 4.0
    M.bush(None, (bx, by, gz), r=3.6, seed=21, n=12); M.bush(None, (bx - 4.5, by + 2.5, gz), r=3.0, seed=22); M.bush(None, (bx + 3.8, by + 3.0, gz), r=2.4, seed=23)
    t = S.P['girl']; t.put(bx + 0.4, by - 0.8, gz + 5.6, rot=200, lean=(165, 12)).face('shocked'); t.pose(aL=(150, 50), aR=(130, 60), lL=35, lR=-25)
    S.give('girl', 'bow', side='L', dir=(1, 0.3, 0.4), spin=0)
    M.chips(None, (bx, by, gz + 4.0), 26, 3.8, seed=5, m=M.pmat('sk_leafbit', M.srgb(80, 170, 60), 0.8), size=(0.1, 0.22))
    S.orb(pc, 'calm', dy=10.0)
    S.sun(az=-35, el=40)
    cam((G.x - 14.0, G.y - 20.0, gz + 4.5), (G.x + 2.0, G.y + 7.0, gz + 13.0), 19)
    lights_on(V((G.x - 0.5, G.y - 3.5, gz + 1.2)), key=(900, 10, 30, 10, 4), rim=None)


IDS = {'s01': s01, 's01b': s01b, 's01c': s01c, 's06b': s06b, 's02': s02, 's03': s03, 's04': s04, 's05': s05, 's05b': s05b, 's06': s06, 's07': s07, 's08': s08}

if __name__ == '__main__':
    IDS[SID]()
    if os.environ.get('DBGCAM'):
        x, y, z, ax, ay, az, lens = [float(v) for v in os.environ['DBGCAM'].split(',')]
        pc = S.KIT['pc']; cam((pc.x + x, pc.y + y, pc.z + z), (pc.x + ax, pc.y + ay, pc.z + az), lens); OUT = OUT.replace('.png', '_dbg.png')
    if os.environ.get('EXPO'): F.SC.view_settings.exposure = float(os.environ['EXPO'])
    print('BUILD', round(time.time() - T0, 1), 'exposure', round(F.SC.view_settings.exposure, 2), flush=True)
    if MODE != 'pv' and SID != 's02': S.bloom()
    t = time.time()
    if SID == 's02':
        bpy.context.scene.render.filepath = OUT; bpy.ops.render.render(write_still=True)
        post02(OUT, OUT.replace('.png', '_post.png'))
    else: S.render(OUT)
    print('RENDER', SID, round(time.time() - t, 1), OUT, flush=True)

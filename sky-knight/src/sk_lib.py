# MY SWORD WAS TOO BIG FOR THE CHEST (skyknight) - still library, copied from the dudegg dd_lib (<- oath ot_lib <- hammer hm_lib)
import bpy, math, os, sys, json
import numpy as np
from mathutils import Vector, Euler, Matrix
sys.path.insert(0, '/tmp/claude-0/cast2/src')
import lib
from lib import srgb, mat, box, noise_mat, glb, glow_mat

B = '/tmp/claude-0/tv/skyknight/build'
HMFACES = '/tmp/claude-0/tv/hammer/build/faces'
CAST = '/tmp/claude-0/cast2/pkg/cast-v2.blend'
CAST3 = '/tmp/claude-0/cast3/cast-v3.blend'
FACES = '/tmp/claude-0/tv/fakepower/build/faces'
MYFACES = B + '/faces'
LTFACES = '/tmp/claude-0/tv/lightning/build/faces'
sys.path.insert(0, '/tmp/claude-0/backlot/source')
import backlot_api as bl
RW, RH = [int(v) for v in os.environ.get('FPRES', '864x1536').split('x')]
SC = bpy.context.scene

# one face style per person for the whole film (Jake's 8): storybook is the lead's
STYLE = {'hero': 'storybook', 'big': 'sunny', 'bacon': 'ink', 'girl': 'anime-shine', 'rich': 'classic-block', 'noob': 'toybox', 'sis': 'sunny'}
ROOTS = {'hero': 'hero', 'big': 'big', 'bacon': 'bacon', 'girl': 'girl', 'rich': 'rich', 'noob': 'noob', 'sis': 'sis'}
# Remy = hero (Storybook), Tara = girl (Anime Shine), Gus = big (Sunny), Pip = bacon (Ink); rich / noob / sis = town extras
V3NAMES = {'pointer': 'Crowd Pointer', 'laugher': 'Crowd Belly-laugher', 'whisper': 'Crowd Whisperer',
           'gasper': 'Crowd Gasper', 'cheerer': 'Crowd Cheerer', 'dropper': 'Crowd Bread-dropper'}
# decal scale on the head (1.0 = image spans the head width) and vertical offset, per face style
FS = {'gran': (1.12, 0.0), 'storybook': (1.18, 0.0), 'anime-shine': (1.15, 0.0), 'ink': (0.98, 0.0), 'inkc': (1.25, -0.09), 'classic-block': (1.0, 0.0),
      'bold-comic-ink': (1.05, 0.0), 'toybox': (1.05, 0.0), 'grown-up': (1.12, 0.0), 'grown-dk': (1.12, 0.0), 'sunny': (1.12, 0.0), 'anime-dk': (1.15, 0.0)}
FSK = {k: float(os.environ.get('FSK_' + k.replace('-', '_'), '1.0')) for k in FS}   # per-style decal scale-up (cast-check tuning)
PEOPLE = {}
V3 = {}
# Cast v3 people who wear one of Jake's face styles instead of their own set: (style, decal scale-up, vertical offset)
SWAP = {}
SETNAME = None


def face_file(style, expr):
    for cand in (f'{MYFACES}/{style}__{expr}.png', f'{HMFACES}/{style}__{expr}.png', f'{LTFACES}/{style}__{expr}.png', f'/tmp/claude-0/faces/{style}/{expr}.png', f'/tmp/claude-0/kits/faces/sunny_line_{expr}.png' if style == 'sunny' else '', f'{FACES}/gen/{style}__{expr}.png', f'{FACES}/{style}/{expr}.png', f'{FACES}/{style}/{style}_{expr}.png',
                 f'{FACES}/toybox/toybox_{expr}.png'):
        if os.path.exists(cand):
            return cand
    raise FileNotFoundError(f'{style} {expr}')


def _img(path):
    name = os.path.basename(os.path.dirname(path)) + '_' + os.path.basename(path)
    im = bpy.data.images.get(name)
    if im is None:
        im = bpy.data.images.load(path); im.name = name
    return im


class Person:
    def __init__(self, key, rootname, style='toybox'):
        self.key = key; self.n = rootname; self.style = style
        O = bpy.data.objects
        self.root = O[rootname]
        self.armL = O[rootname + 'armL']; self.armR = O[rootname + 'armR']
        self.legL = O[rootname + 'legL']; self.legR = O[rootname + 'legR']
        self.head = O[rootname + 'H']; self.torso = O[rootname + 'T']
        self.s = self.root.scale[0]
        self.base_arm = {k: tuple(getattr(self, k).rotation_euler) for k in ('armL', 'armR')}
        self.fmat = self.head.data.materials[0]
        self.tex = [n for n in self.fmat.node_tree.nodes if n.bl_idname == 'ShaderNodeTexImage'][0]
        self.tex.interpolation = 'Cubic'
        self.mm = [n for n in self.fmat.node_tree.nodes if n.bl_idname == 'ShaderNodeMath' and n.operation == 'MULTIPLY_ADD']
        fs, vo = FS[style]; fs *= FSK.get(style, 1.0) * getattr(self, 'fsk', 1.0)
        for i, n in enumerate(self.mm):
            n.inputs[1].default_value = 1 / (1.2 * fs)
        self.mm[1].inputs[2].default_value = 0.5 + vo
        # hair and head accessories follow the head when it turns
        self.head_base = self.head.rotation_euler.copy()
        self.expr = None

    def children(self, rec=True):
        out = []
        def walk(o):
            for c in o.children:
                out.append(c); walk(c)
        walk(self.root); return out

    def attach_to_head(self, names):
        bpy.context.view_layer.update()
        for nm in names:
            o = bpy.data.objects.get(nm)
            if o is None: continue
            mw = o.matrix_world.copy(); o.parent = self.head; o.matrix_parent_inverse = self.head.matrix_world.inverted(); o.matrix_world = mw

    def put(self, x, y, z=0.0, rot=0.0, lean=(0, 0), scale=None):
        self.root.location = (x, y, z)
        self.root.rotation_euler = (math.radians(lean[0]), math.radians(lean[1]), math.radians(rot))
        if scale: self.root.scale = (scale,) * 3
        show(self.root, True)
        return self

    def pose(self, aL=(0, 0), aR=(0, 0), lL=0, lR=0, head=(0, 0, 0), twL=0, twR=0):
        """arms: (forward raise deg, outward deg); legs: forward deg; head: (pitch up+, yaw left+, roll)"""
        self.armL.rotation_euler = (math.radians(-aL[0]), math.radians(aL[1]), math.radians(twL))
        self.armR.rotation_euler = (math.radians(-aR[0]), math.radians(-aR[1]), math.radians(twR))
        self.legL.rotation_euler = (math.radians(-lL), 0, 0)
        self.legR.rotation_euler = (math.radians(-lR), 0, 0)
        self.head.rotation_euler = (math.radians(head[0]), math.radians(head[2]), math.radians(head[1]))
        return self

    def face(self, expr):
        self.tex.image = _img(face_file(self.style, expr)); self.expr = expr
        return self

    def hide(self):
        show(self.root, False)

    def hand(self, side='R'):
        """world position of the hand centre (from the arm pivot: the hand mesh itself may be hidden under an arm shell,
        and hidden objects keep a stale matrix_world)"""
        bpy.context.view_layer.update()
        if not hasattr(self, 'hand_local'):
            self.hand_local = {}
            for sd in 'LR':
                o = bpy.data.objects[self.n + 'Hd' + sd]
                self.hand_local[sd] = o.matrix_parent_inverse @ o.matrix_basis @ (sum((Vector(b) for b in o.bound_box), Vector()) / 8)
        piv = self.armL if side == 'L' else self.armR
        return piv.matrix_world @ self.hand_local[side]

    def headpos(self):
        bpy.context.view_layer.update()
        return self.head.matrix_world.translation.copy()

    def tint(self, shirt=None, pants=None):
        """own copies of the cloth materials with new colours (crowd variety)"""
        def recol(o, rgb):
            m = o.data.materials[0].copy(); o.data = o.data.copy(); o.data.materials[0] = m
            for n in m.node_tree.nodes:
                if n.bl_idname == 'ShaderNodeValToRGB':
                    c = srgb(*rgb)
                    n.color_ramp.elements[1].color = (*c, 1); n.color_ramp.elements[0].color = (*[v * 0.86 for v in c], 1)
            return m
        O = bpy.data.objects
        if shirt:
            m = recol(self.torso, shirt)
            for s in ('AL', 'AR'):
                o = O[self.n + s]; o.data = o.data.copy(); o.data.materials[0] = m
        if pants:
            m = recol(O[self.n + 'LL'], pants); o = O[self.n + 'LR']; o.data = o.data.copy(); o.data.materials[0] = m
        return self


def show(root, vis):
    """kit objects (marked 'la') under a person are only ever hidden here; the shot code shows them"""
    def walk(o):
        if not (vis and o.get('la')):
            o.hide_render = (not vis) or bool(o.get('keep_hidden')); o.hide_viewport = o.hide_render
        for c in o.children: walk(c)
    walk(root)
    for p in PEOPLE.values():
        if p.root == root: p.vis = vis


def sync():
    """last step before a render: everything under a person who is not in the shot is hidden"""
    for p in PEOPLE.values():
        if not getattr(p, 'vis', False): show(p.root, False)


def dup(src, key, style=None):
    """copy a cast member (own face material) for crowds and the line of guards"""
    m = {}
    def rec(o, par):
        n = o.copy(); SC.collection.objects.link(n)
        base = o.name
        n.name = key + base[len(src.n):] if base.startswith(src.n) else key + '_' + base
        m[o] = n
        if par is not None: n.parent = par; n.matrix_parent_inverse = o.matrix_parent_inverse.copy()
        for c in o.children: rec(c, n)
    rec(src.root, None)
    h = m[src.head]; h.data = h.data.copy(); h.data.materials[0] = h.data.materials[0].copy()
    # names of the rig parts must follow the key
    for old, new in m.items():
        for suf in ('armL', 'armR', 'legL', 'legR', 'H', 'T', 'AL', 'AR', 'LL', 'LR', 'HdL', 'HdR'):
            if old.name == src.n + suf: new.name = key + suf
    m[src.root].name = key
    p = Person(key, key, style or src.style); PEOPLE[key] = p
    return p


class V3P:
    """a Cast v3 character (armature rig with face / pose properties)"""
    def __init__(self, key, name):
        self.key = key; self.n = name; self.rig = bpy.data.objects[name + ' | rig']; self.root = self.rig
        self.names = [x.split(' ', 1)[1] for x in self.rig.get('face_names', '').split(', ') if ' ' in x]
        self.poses = json.loads(self.rig['poses'])
        self.headgeo = [o for o in self.rig.children_recursive if o.name.split('.')[0].endswith('Head_Geo')][0]
        self.expr = self.names[self.rig['face']] if self.names else None
        self.style = 'v3'; self.head = self.headgeo
        self.rig.location = (0, 0, -300)

    def put(self, x, y, z=0.0, rot=0.0, lean=(0, 0), scale=None):
        self.rig.location = (x, y, z); self.rig.rotation_euler = (math.radians(lean[0]), math.radians(lean[1]), math.radians(rot))
        if scale: self.rig.scale = (scale,) * 3
        show(self.rig, True); return self

    def pose(self, name=None, **kw):
        if name is None: name = self.rig.get('default_pose', 'idle')
        from mathutils import Quaternion
        for b, q in self.poses[name].items():
            pb = self.rig.pose.bones.get(b)
            if pb is not None: pb.rotation_mode = 'QUATERNION'; pb.rotation_quaternion = Quaternion(q)
        for b, e in kw.items():          # extra bone turns in degrees on top, e.g. Head=(10, 0, 20)
            pb = self.rig.pose.bones.get(b)
            if pb is not None:
                pb.rotation_quaternion = pb.rotation_quaternion @ Euler([math.radians(a) for a in e]).to_quaternion()
        return self

    def face(self, expr, mouth=0):
        if self.key in SWAP and isinstance(expr, str):      # Jake's face style for this person: the picture goes into slot 0
            style, k, dy = SWAP[self.key]
            if not hasattr(self, 'gu'):
                nt = self.headgeo.data.materials[0].node_tree
                self.gu = nt.nodes['Image Texture']
                for nm in ('Math', 'Math.001'):           # bigger decal (pack faces are drawn smaller than the v3 ones)
                    nd = nt.nodes[nm]; nd.inputs[1].default_value = nd.inputs[1].default_value / k
                nt.nodes['Math.001'].inputs[2].default_value = 0.5 + dy
            self.gu.image = _img(face_file(style, expr)); self.rig['face'] = 0; self.rig['mouth'] = 0; self.rig['blink'] = 0; self.expr = expr; self.rig.update_tag(); return self
        idx = expr if isinstance(expr, int) else self.names.index(expr)
        self.rig['face'] = idx; self.rig['mouth'] = mouth; self.expr = self.names[idx]
        self.rig.update_tag(); return self

    def hide(self):
        show(self.rig, False)

    def headpos(self):
        bpy.context.view_layer.update()
        o = self.headgeo
        return o.matrix_world @ (sum((Vector(b) for b in o.bound_box), Vector()) / 8)

    def bone_world(self, bone, tail=True):
        bpy.context.view_layer.update()
        pb = self.rig.pose.bones[bone]
        return self.rig.matrix_world @ (pb.tail if tail else pb.head)

    def arms(self, kind):
        m = arm_mat(kind)
        for o in self.rig.children_recursive:
            b = o.name.split('.')[0]
            if o.type == 'MESH' and ('Arm_Geo' in b or 'Hand_Geo' in b):
                o.data = o.data.copy(); o.data.materials.clear(); o.data.materials.append(m)
        return self


ARMM = {}
def arm_mat(kind):
    """the arms people traded for at the gate (colour stand-ins until the model pack's shells are on)"""
    if kind in ARMM: return ARMM[kind]
    if kind == 'stone': m = noise_mat('arm_stone', srgb(150, 152, 158), srgb(96, 98, 106), scale=6, rough=0.9, bump=0.5, voronoi=True)
    elif kind == 'wood': m = noise_mat('arm_wood', srgb(170, 112, 60), srgb(110, 68, 34), scale=9, rough=0.7, bump=0.3)
    elif kind == 'copper': m = mat('arm_copper', srgb(214, 122, 70), 0.3, metal=1.0)
    elif kind == 'moss': m = noise_mat('arm_moss', srgb(96, 168, 70), srgb(50, 110, 46), scale=8, rough=0.9, bump=0.4)
    elif kind == 'iron': m = noise_mat('arm_iron', srgb(64, 66, 74), srgb(34, 34, 40), scale=10, rough=0.4, bump=0.2); m.node_tree.nodes['Principled BSDF'].inputs['Metallic'].default_value = 0.9
    elif kind == 'lightning': m = mat('arm_lightning', srgb(120, 190, 255), 0.3, emit=srgb(70, 160, 255), estr=3.0)
    else: raise KeyError(kind)
    ARMM[kind] = m; return m


def _person_arms(self, kind):
    """recolour a Cast v2 person's arm and hand blocks (kind None = their own arms back)"""
    O = bpy.data.objects
    if not hasattr(self, 'arm_orig'):
        self.arm_orig = {}
        for s in ('AL', 'AR', 'HdL', 'HdR'):
            o = O[self.n + s]; o.data = o.data.copy(); self.arm_orig[s] = o.data.materials[0]
    for s in ('AL', 'AR', 'HdL', 'HdR'):
        O[self.n + s].data.materials[0] = self.arm_orig[s] if kind is None else arm_mat(kind)
    self.armkind = kind
    return self
Person.arms = _person_arms


def init(setname='arena', preset='DAY', samples=6, v3=()):
    lib.reset()
    global SC, SETNAME, CAM
    SC = bpy.context.scene; SETNAME = setname; CAM = None
    PEOPLE.clear(); V3.clear(); ARMM.clear()
    with bpy.data.libraries.load(CAST, link=False) as (src, dst):
        dst.collections = [n for n in src.collections if n.startswith('Cast v2 |')]
    used = set(ROOTS.values())
    for c in dst.collections:
        if not any(o.parent is None and o.name in used for o in c.objects): continue      # only the Cast v2 people this film uses
        SC.collection.children.link(c)
    bpy.context.view_layer.update()
    for key, rn in ROOTS.items():
        PEOPLE[key] = Person(key, rn, STYLE.get(key, 'toybox'))
    P = PEOPLE
    for p in P.values():
        for c in p.root.children:
            if c.type == 'EMPTY' and c.instance_collection is not None:
                mw = c.matrix_world.copy(); c.parent = p.head; c.matrix_parent_inverse = p.head.matrix_world.inverted(); c.matrix_world = mw
    if v3:
        with bpy.data.libraries.load(CAST3, link=False) as (src, dst):
            dst.collections = ['Cast v3 | ' + V3NAMES[k] for k in v3]
        for c in dst.collections: SC.collection.children.link(c)
        bpy.context.view_layer.update()
        for k in v3:
            V3[k] = P[k] = V3P(k, V3NAMES[k])
    costumes()
    for k, p in P.items():
        if k in V3: p.hide(); continue
        p.face('neutral' if p.style in ('toybox', 'ink', 'inkc', 'sunny') else 'happy'); p.hide()
    if setname:
        bl.append_set(setname, SC, preset=preset)
        n = bl.use_texture_proxies()
        # memory: no micro-displacement (bump only) on the set; measured 2.3 GB -> 1.6 GB with the fast denoiser
        for m in bpy.data.materials:
            if getattr(m, 'displacement_method', 'BUMP') != 'BUMP': m.displacement_method = 'BUMP'
        for o in bpy.data.objects:
            for md in o.modifiers:
                if md.type == 'SUBSURF': md.show_render = False
        print('backlot', setname, preset, 'proxies', n, flush=True)
    r = SC.render; c = SC.cycles
    r.engine = 'CYCLES'; c.device = 'CPU'
    c.samples = samples; c.use_adaptive_sampling = True; c.adaptive_threshold = 0.04
    c.use_denoising = True
    try:
        c.denoiser = 'OPENIMAGEDENOISE'; c.denoising_quality = 'FAST'; c.denoising_prefilter = 'NONE'
    except Exception: pass
    c.max_bounces, c.diffuse_bounces, c.glossy_bounces = 6, 2, 2
    c.transmission_bounces, c.transparent_max_bounces = 4, 8
    c.sample_clamp_indirect = 8.0; c.caustics_reflective = c.caustics_refractive = False
    c.dicing_rate = 4.0; c.offscreen_dicing_scale = 16.0
    try: c.max_subdivisions = 8
    except Exception: pass
    r.resolution_x, r.resolution_y = RW, RH
    r.use_persistent_data = os.environ.get('PERSIST', '0') == '1'
    r.threads_mode = 'FIXED'; r.threads = int(os.environ.get('THREADS', '2'))
    r.image_settings.file_format = 'PNG'; r.image_settings.color_mode = 'RGB'
    r.image_settings.compression = 30
    r.film_transparent = False
    vs = SC.view_settings; vs.view_transform = 'Standard'
    try: vs.look = 'Medium High Contrast'
    except Exception: pass
    return P


def preset(name, exposure=None):
    """DAY / GOLDEN / NIGHT of the backlot set (lights, sky, exposure)"""
    bl.use_preset(SC, SETNAME, name)
    if exposure is not None: SC.view_settings.exposure = exposure
    orb = {'DAY': 0.25, 'GOLDEN': 1.0}.get(name)
    for m in bpy.data.materials:
        if m.name.split('.')[0] in ('orbm', 'glowp') and m.node_tree:
            for nd in m.node_tree.nodes:
                if nd.type == 'BSDF_PRINCIPLED': nd.inputs['Emission Strength'].default_value = orb if orb is not None else 2.0


def costumes():
    import sk_costumes; sk_costumes.costumes()


TAGTEX = {}
def tag(p, text, z, y, w=0.6, h=0.6, kind='tag', x=0.0, parent=None):
    """a wooden number tag on a string (the low kids' number) or the prince's white sash plate; z, y in the person's root space"""
    from PIL import Image, ImageDraw, ImageFont
    key = (text, kind)
    if key not in TAGTEX:
        W_, H_ = (512, 512) if kind == 'tag' else (768, 400)
        im = Image.new('RGBA', (W_, H_), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
        if kind == 'tag':
            d.rounded_rectangle([16, 16, W_ - 16, H_ - 16], radius=70, fill=(214, 170, 110, 255), outline=(96, 60, 30, 255), width=26)
            d.ellipse([W_ / 2 - 26, 40, W_ / 2 + 26, 92], fill=(70, 44, 24, 255))
            f = ImageFont.truetype('/usr/share/fonts/truetype/google-fonts/Poppins-Bold.ttf', 380)
            d.text((W_ / 2, H_ / 2 + 44), text, font=f, fill=(40, 26, 16, 255), anchor='mm')
        else:
            d.rounded_rectangle([8, 8, W_ - 8, H_ - 8], radius=50, fill=(250, 246, 236, 255), outline=(236, 180, 40, 255), width=30)
            f = ImageFont.truetype('/usr/share/fonts/truetype/google-fonts/Poppins-Bold.ttf', 300)
            d.text((W_ / 2, H_ / 2 + 8), text, font=f, fill=(150, 20, 40, 255), anchor='mm')
        path = f"{B}/tex/tag_{kind}_{text}.png"; os.makedirs(B + '/tex', exist_ok=True); im.save(path); TAGTEX[key] = path
    o = plane_img(f'tag_{p.key}_{text}', TAGTEX[key], w, h, (x, y, z), alpha=True, rough=0.8)
    o.parent = parent or p.root
    return o



def cloth(name, rgb, bump=0.2, scale=8, speck=None, speck_amt=0.35):
    """textured cloth: weave bump + soft colour variation (+ optional speckle for flour or ermine spots)"""
    c = srgb(*rgb)
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; b = nt.nodes['Principled BSDF']
    tc = nt.nodes.new('ShaderNodeTexCoord')
    n = nt.nodes.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = scale; nt.links.new(tc.outputs['Object'], n.inputs['Vector'])
    r = nt.nodes.new('ShaderNodeValToRGB'); r.color_ramp.elements[0].color = (*[v * 0.8 for v in c], 1); r.color_ramp.elements[1].color = (*c, 1)
    r.color_ramp.elements[0].position = 0.35; r.color_ramp.elements[1].position = 0.65
    nt.links.new(n.outputs['Fac'], r.inputs['Fac']); col = r.outputs['Color']
    if speck:
        v = nt.nodes.new('ShaderNodeTexVoronoi'); v.inputs['Scale'].default_value = scale * 1.6; nt.links.new(tc.outputs['Object'], v.inputs['Vector'])
        lt = nt.nodes.new('ShaderNodeMath'); lt.operation = 'LESS_THAN'; lt.inputs[1].default_value = 0.16 * speck_amt / 0.35; nt.links.new(v.outputs['Distance'], lt.inputs[0])
        mx = nt.nodes.new('ShaderNodeMix'); mx.data_type = 'RGBA'; nt.links.new(lt.outputs[0], mx.inputs['Factor'])
        nt.links.new(col, mx.inputs['A']); mx.inputs['B'].default_value = (*srgb(*speck), 1); col = mx.outputs['Result']
    nt.links.new(col, b.inputs['Base Color'])
    w = nt.nodes.new('ShaderNodeTexWave'); w.inputs['Scale'].default_value = scale * 9; nt.links.new(tc.outputs['Object'], w.inputs['Vector'])
    bp = nt.nodes.new('ShaderNodeBump'); bp.inputs['Strength'].default_value = bump; nt.links.new(w.outputs['Fac'], bp.inputs['Height']); nt.links.new(bp.outputs['Normal'], b.inputs['Normal'])
    b.inputs['Roughness'].default_value = 0.85
    return m


def img_mat(name, path, rough=0.7, emit=0.0, alpha=False):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; b = nt.nodes['Principled BSDF']
    t = nt.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(path); t.interpolation = 'Cubic'
    nt.links.new(t.outputs['Color'], b.inputs['Base Color']); b.inputs['Roughness'].default_value = rough
    if emit:
        nt.links.new(t.outputs['Color'], b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value = emit
    if alpha:
        nt.links.new(t.outputs['Alpha'], b.inputs['Alpha'])
    return m


def plane_img(name, path, w, h, loc, rot=(90, 0, 0), rough=0.7, emit=0.0, alpha=False, parent=None):
    """upright picture plane (faces -Y by default), w x h BU, centred at loc"""
    bpy.ops.mesh.primitive_plane_add(size=1, location=loc, rotation=[math.radians(a) for a in rot])
    o = bpy.context.active_object; o.name = name; o.scale = (w, h, 1)
    o.data.materials.append(img_mat(name + '_m', path, rough, emit, alpha))
    if parent: o.parent = parent
    return o


# ---------------------------------------------------------------- camera / light / render
CAM = None


def camera(loc, at, lens=26, roll=0.0):
    global CAM
    if CAM is None or CAM.name not in bpy.data.objects:
        c = bpy.data.cameras.new('cam'); CAM = bpy.data.objects.new('cam', c); SC.collection.objects.link(CAM); SC.camera = CAM
        c.sensor_fit = 'VERTICAL'; c.sensor_height = 36.0; c.clip_start = 0.3; c.clip_end = 6000
    CAM.data.type = 'PERSP'; CAM.data.lens = lens
    CAM.location = loc
    d = Vector(at) - Vector(loc)
    CAM.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler()
    if roll:
        CAM.rotation_euler.rotate_axis('Z', math.radians(roll))
    CAM.data.dof.use_dof = False
    bpy.context.view_layer.update()
    return CAM


def dof(dist, fstop=1.2):
    CAM.data.dof.use_dof = True; CAM.data.dof.focus_distance = dist; CAM.data.dof.aperture_fstop = fstop


LIGHTS = []


def clear_lights():
    for o in LIGHTS:
        try: bpy.data.objects.remove(o, do_unlink=True)
        except Exception: pass
    LIGHTS.clear()


def key(at, energy=600, color=(1.0, 0.86, 0.66), az=35.0, el=30.0, dist=14.0, size=5.0, spot=None):
    """a soft key on a face / subject: placed `az` degrees round from the camera's side of the subject, `el` up"""
    at = Vector(at); d = (CAM.location - at); d.z = 0
    if d.length < 1e-3: d = Vector((0, -1, 0))
    d.normalize()
    a = math.radians(az); dx = d.x * math.cos(a) - d.y * math.sin(a); dy = d.x * math.sin(a) + d.y * math.cos(a)
    e = math.radians(el)
    loc = at + Vector((dx * math.cos(e), dy * math.cos(e), math.sin(e))) * dist
    L = bpy.data.lights.new('key', 'SPOT' if spot else 'AREA'); L.energy = energy; L.color = color
    if spot: L.spot_size = math.radians(spot); L.shadow_soft_size = size * 0.3; L.spot_blend = 0.5
    else: L.shape = 'DISK'; L.size = size
    o = bpy.data.objects.new('key', L); SC.collection.objects.link(o); o.location = loc
    o.rotation_euler = (at - loc).to_track_quat('-Z', 'Y').to_euler()
    LIGHTS.append(o); return o


def point(loc, energy=300, color=(1.0, 0.62, 0.28), radius=0.6):
    L = bpy.data.lights.new('pt', 'POINT'); L.energy = energy; L.color = color; L.shadow_soft_size = radius
    o = bpy.data.objects.new('pt', L); SC.collection.objects.link(o); o.location = loc
    LIGHTS.append(o); return o

def project(pt):
    """world point -> pixel (x, y from top-left) in the RW x RH still"""
    from bpy_extras.object_utils import world_to_camera_view
    bpy.context.view_layer.update()
    v = world_to_camera_view(SC, CAM, Vector(pt))
    return v.x * RW, (1 - v.y) * RH, v.z


def head_box(p, pad=1.25):
    c = p.headpos(); r = 0.62 * p.head.matrix_world.to_scale()[0] * pad
    xs, ys = [], []
    for dx in (-1, 1):
        for dy in (-1, 1):
            for dz in (-1, 1):
                x, y, z = project(c + Vector((dx * r, dy * r, dz * r))); xs.append(x); ys.append(y)
    return [max(0, min(xs)), max(0, min(ys)), min(RW, max(xs)), min(RH, max(ys))]


def render(path, border=None, samples=None, scale=100):
    SC.render.filepath = path
    SC.render.resolution_percentage = scale
    if samples: SC.cycles.samples = samples
    if border:
        x0, y0, x1, y1 = border
        SC.render.use_border = True; SC.render.use_crop_to_border = False
        SC.render.border_min_x = x0 / RW; SC.render.border_max_x = x1 / RW
        SC.render.border_min_y = 1 - y1 / RH; SC.render.border_max_y = 1 - y0 / RH
    else:
        SC.render.use_border = False
    bpy.ops.render.render(write_still=True)
    return path


def render_variant(base_path, out_path, people_boxes, feather=6):
    """re-render only the face regions and composite them over the base still"""
    from PIL import Image, ImageDraw, ImageFilter
    base = Image.open(base_path).convert('RGB')
    for bx in people_boxes:
        bx = [int(round(v)) for v in bx]
        if bx[2] - bx[0] < 2 * feather + 6 or bx[3] - bx[1] < 2 * feather + 6: continue
        tmp = out_path + '.reg.png'
        render(tmp, border=bx)
        reg = Image.open(tmp).convert('RGB')
        mask = Image.new('L', base.size, 0)
        ImageDraw.Draw(mask).rectangle([bx[0] + feather, bx[1] + feather, bx[2] - feather, bx[3] - feather], fill=255)
        mask = mask.filter(ImageFilter.GaussianBlur(feather / 2))
        base.paste(reg, (0, 0), mask)
        os.remove(tmp)
    base.save(out_path, compress_level=6)
    return out_path


def hide_all_people():
    clear_lights()
    for p in PEOPLE.values():
        p.hide(); p.pose()
        p.root.rotation_euler = (0, 0, 0)
    for o in bpy.data.objects:
        if o.get('keep_hidden'): o.hide_render = True


# ---------------------------------------------------------------- crowd emotions across the face styles
EMO = {'shock': {'sunny': 'shocked', 'toybox': 'shocked', 'ink': 'shocked', 'inkc': 'shocked', '*': 'shocked'},
       'laugh': {'sunny': 'happy', 'toybox': 'grin', 'ink': 'happy', 'inkc': 'happy', '*': 'laughing'},
       'neutral': {'sunny': 'neutral', 'toybox': 'neutral', 'ink': 'neutral', 'inkc': 'neutral', '*': 'determined'},
       'scared': {'sunny': 'scared', 'toybox': 'terrified', 'ink': 'scared', 'inkc': 'scared', '*': 'nervous'},
       'happy': {'sunny': 'happy', 'toybox': 'happy', 'ink': 'happy', 'inkc': 'happy', '*': 'big-grin'},
       'smug': {'sunny': 'smug', 'toybox': 'smug', 'ink': 'smug', 'inkc': 'smug', '*': 'smug'},
       'sad': {'sunny': 'crying', 'toybox': 'sad', 'ink': 'neutral', 'inkc': 'soft', '*': 'sad'},
       'awe': {'sunny': 'shocked', 'toybox': 'shocked', 'ink': 'shocked', 'inkc': 'stunned', '*': 'shocked'}}
V3EMO = {'shock': 1, 'laugh': 2, 'awe': 1, 'scared': 1, 'happy': 2}


def emo_name(p, e):
    if p.key in SWAP:
        st = SWAP[p.key][0]; d = EMO[e]
        if st == 'ink': return {'shock': 'shocked', 'awe': 'shocked', 'scared': 'scared', 'neutral': 'stern', 'laugh': 'happy', 'happy': 'happy', 'sad': 'neutral', 'smug': 'smug'}.get(e, 'stern')
        return d.get(st, d['*'])
    if p.key in V3 or getattr(p, 'style', '') == 'v3':
        return V3EMO.get(e, 0)
    d = EMO[e]; return d.get(p.style, d['*'])


def emo(p, e):
    return p.face(emo_name(p, e))

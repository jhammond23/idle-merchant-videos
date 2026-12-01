"""Cast v2 WARDROBE v2 (Claude, 12-01). Jake 9:44 AM: "pay a bit more attention to detail... make hats fit, don't make a pattern cover
the whole body like one sheet of fabric". All 13 Cast v2 characters x 3 outfits (basic / adventurer / royal).
Design rules (checked on every render):
  * at most ONE patterned piece per outfit (a front panel, tabard, vest, skirt/gown, sash or a flannel shirt); everything else is a
    solid textured fabric in a coordinated colour; torso, sleeves and pants are separate pieces;
  * hats, crowns, circlets and helmets are sized and placed from the head (top = hz + 0.62*hs), never floating;
  * boots, belts and trims break up the body; signature props stay (sis's flower, guard's pot helmet + spear, wizard/villain staffs,
    slender's shades). Basic = each character's original Cast v2 colours.
Render:  WHO=hero,girl,... OUT=dir RES=1500x900 SAMP=24 python3 -I cast_wardrobe2.py
Save:    SAVE=/path/cast-v2-wardrobe.blend python3 -I cast_wardrobe2.py   (one collection per 'Cast v2 | <Name> | <Outfit>')"""
import os, sys, math
sys.path.insert(0, '/tmp/claude-0/cast2'); sys.path.insert(0, '/tmp/claude-0/cast2/src')
_src = open('/tmp/claude-0/cast2/cast_v2.py').read().split('# ---------------- FRONT ROW')[0]
exec(compile(_src, 'cast_v2_base', 'exec'))
import bpy
import cast_textures as CT
from cast_textures import G, _fresh, _shade
exec(open('/tmp/claude-0/cast2/_w_tiles.txt').read())   # TEX, _img, tile(), decal(), swap()


def T(tex, tint=None, sc=0.6, trim=None, trim_tint=None, sheen=0.0, metal=0.0, rough=0.82, hem=True, kind='cotton', bump=0.35, top=True):
    return dict(tex=tex, tint=tint, sc=sc, trim=trim, trim_tint=trim_tint, sheen=sheen, metal=metal, rough=rough, hem=hem, kind=kind, bump=bump, top=top)


_MC = {}
def mk(spec, name):
    if spec is None: return None
    if isinstance(spec, bpy.types.Material): return spec
    key = repr(sorted(spec.items()))
    if key in _MC: return _MC[key]
    t = spec['tint']
    m = tile(name, (spec['tex'] + '.png') if spec['tex'] else None, tint=srgb(*t) if t else None,
             base=srgb(*t) if t else (0.5, 0.5, 0.5), scale=spec['sc'], hem=spec['hem'],
             trim_file=(spec['trim'] + '.png') if spec['trim'] else None, trim_tint=srgb(*spec['trim_tint']) if spec['trim_tint'] else None,
             sheen=spec['sheen'], metal=spec['metal'], rough=spec['rough'], bump=spec['bump'], kind=spec['kind'], top=spec.get('top', True))
    _MC[key] = m; return m


# ---- shared specs ----
LEATHER = T('A_worn_leather', (140, 92, 54), kind='leather', rough=0.55, hem=False, bump=0.5)
DLEATHER = T('A_worn_leather', (52, 38, 30), kind='leather', rough=0.5, hem=False, bump=0.5)
STUDDED = T('B_studded_leather', None, sc=1.4, hem=False, rough=0.5)
CHAIN = T('B_chainmail', None, sc=1.3, metal=0.85, rough=0.4, hem=False, bump=0.6)
ENGRAVED = T('B_engraved_steel', None, sc=1.0, metal=0.9, rough=0.3, hem=False, bump=0.25)
FUR = T('B_ermine', None, sc=1.6, rough=0.9, hem=False, bump=0.8)
def VELVET(rgb, trim=None, trim_tint=None): return T('A_felt', rgb, sc=0.9, sheen=0.6, rough=0.7, trim=trim, trim_tint=trim_tint)
def PATTERN(tex, sc=1.3, trim=None): return T(tex, None, sc=sc, hem=bool(trim), trim=trim)
GK, SF, EF, FT, RB = 'C_gold_greek_key', 'C_silver_filigree', 'C_embroidered_flower', 'C_fur_trim', 'C_rope_braid'


# ---- layers (all sizes from the body / head) ----
def head_top(P, B): return P['hz'] + 0.62 * B['hs']

def boots(P, n, m, B, h=0.75, cuff=None, sole=None):
    for sd in ('L', 'R'):
        box(n + 'boot' + sd, (B['lw'] * 1.1, B['td'] * 1.12, h), (0, -0.02, -B['lh'] + h / 2 - 0.02), m, parent=P['leg' + sd], bevel=0.06)
        box(n + 'bcuf' + sd, (B['lw'] * 1.16, B['td'] * 1.18, 0.16), (0, -0.02, -B['lh'] + h - 0.02), cuff or m, parent=P['leg' + sd], bevel=0.04)
        if sole is not None:
            box(n + 'bsol' + sd, (B['lw'] * 1.14, B['td'] * 1.2, 0.12), (0, -0.04, -B['lh'] + 0.04), sole, parent=P['leg' + sd], bevel=0.02)

def belt(P, n, L, B, m=None, z=None):
    z = B['lh'] + 0.12 if z is None else z
    box(n + 'belt', (B['tw'] * 1.05, B['td'] * 1.07, 0.26), (0, 0, z), m or L['leather'], parent=P['root'], bevel=0.03)
    box(n + 'buckle', (0.36, 0.08, 0.32), (0, -B['td'] * 0.56, z), L['gold'], parent=P['root'], bevel=0.02)

def vest(P, n, m, B):
    tw, td, th, lh = B['tw'], B['td'], B['th'], B['lh']
    for sg in (-1, 1): box(n + 'vest%d' % sg, (tw * 0.36, 0.1, th * 0.88), (sg * tw * 0.34, -td * 0.54, lh + th * 0.52), m, parent=P['root'], bevel=0.03)
    box(n + 'vestb', (tw * 1.05, 0.1, th * 0.88), (0, td * 0.54, lh + th * 0.52), m, parent=P['root'], bevel=0.03)
    for sg in (-1, 1): box(n + 'vests%d' % sg, (0.1, td * 1.08, th * 0.88), (sg * tw * 0.535, 0, lh + th * 0.52), m, parent=P['root'], bevel=0.02)

def panel(P, n, m, B, w=0.46, emblem=None, L=None):
    tw, td, th, lh = B['tw'], B['td'], B['th'], B['lh']
    box(n + 'panel', (tw * w, 0.07, th * 0.92), (0, -td * 0.53, lh + th * 0.48), m, parent=P['root'], bevel=0.02)
    if L is not None:   # gold piping down both edges of the panel
        for sg in (-1, 1): box(n + 'pipe%d' % sg, (0.07, 0.09, th * 0.92), (sg * tw * w / 2, -td * 0.54, lh + th * 0.48), L['gold'], parent=P['root'])
    if emblem: decal(n + 'emb', emblem + '.png', tw * w * 0.82, (0, -td * 0.575, lh + th * 0.6), P['root'])

def tabard(P, n, m, B, emblem=None):
    tw, td, th, lh = B['tw'], B['td'], B['th'], B['lh']
    for sg, nm in ((-1, 'f'), (1, 'b')):
        box(n + 'tab' + nm, (tw * 0.62, 0.08, th * 1.25), (0, sg * td * 0.55, lh + th * 0.42), m, parent=P['root'], bevel=0.02)
    if emblem: decal(n + 'emb', emblem + '.png', tw * 0.5, (0, -td * 0.6, lh + th * 0.62), P['root'])

def cape(P, n, m, B, collar=None, length=0.95):
    tw, td, th, lh = B['tw'], B['td'], B['th'], B['lh']
    box(n + 'cape', (tw * 1.12, 0.12, th + lh * length), (0, td * 0.64, (lh + th) - (th + lh * length) / 2 + 0.05), m, parent=P['root'], bevel=0.05)
    if collar: torus(n + 'collar', min(tw, 2.0) * 0.4, 0.2, (0, 0.05, lh + th + 0.02), collar, P['root'])

def pauldrons(P, n, m, B):
    for sg in (-1, 1): box(n + 'pd%d' % sg, (B['aw'] * 1.4, B['td'] * 1.28, 0.56), (sg * (B['tw'] / 2 + B['aw'] / 2), 0, B['lh'] + B['th'] + 0.04), m, parent=P['root'], bevel=0.2)

def sash(P, n, m, B, ang=40):
    box(n + 'sash', (0.34, B['td'] * 1.12, B['th'] * 1.3), (0, 0, B['lh'] + B['th'] * 0.5), m, rot=(0, math.radians(ang), 0), parent=P['root'])

def straps(P, n, m, B):
    for sg in (-1, 1): box(n + 'strap%d' % sg, (0.3, B['td'] * 1.08, B['th']), (sg * B['tw'] * 0.27, 0, B['lh'] + B['th'] / 2), m, parent=P['root'])

def backpack(P, n, m, B):
    box(n + 'pack', (B['tw'] * 0.8, 0.8, B['th'] * 0.8), (0, B['td'] / 2 + 0.38, B['lh'] + B['th'] * 0.5), m, parent=P['root'], bevel=0.15)

def crown(P, n, L, B, spikes=True, metal='gold'):
    r = 0.5 * B['hs']; z = head_top(P, B) + 0.04
    torus(n + 'crown', r, 0.09 * B['hs'], (0, 0, z), L[metal], P['root'])
    if spikes:
        for i in range(8):
            a = i / 8 * 2 * math.pi
            cone(n + 'cs%d' % i, 0.11 * B['hs'], 0.0, 0.36 * B['hs'], (math.cos(a) * r, math.sin(a) * r, z + 0.2 * B['hs']), L[metal], P['root'], verts=4)
        ball(n + 'gem', 0.09 * B['hs'], (0, -r - 0.03, z), L['ruby'], P['root'])

def circlet(P, n, L, B, metal='gold'):
    torus(n + 'circ', 0.635 * B['hs'], 0.055 * B['hs'], (0, 0, P['hz'] + 0.3 * B['hs']), L[metal], P['root'])
    ball(n + 'cgem', 0.08 * B['hs'], (0, -0.68 * B['hs'], P['hz'] + 0.3 * B['hs']), L['ruby'], P['root'])

def wizhat(P, n, m, B, band=None):
    z0 = head_top(P, B) - 0.08 * B['hs']
    torus(n + 'brim', 0.86 * B['hs'], 0.1 * B['hs'], (0, 0, z0), m, P['root'])
    h = cone(n + 'hat', 0.68 * B['hs'], 0.04, 2.1 * B['hs'], (0, 0.05, z0 + 1.05 * B['hs']), m, P['root'])
    h.rotation_euler = (math.radians(-8), 0, 0)
    if band: torus(n + 'band', 0.66 * B['hs'], 0.06 * B['hs'], (0, 0, z0 + 0.12 * B['hs']), band, P['root'])

def pot(P, n, L, B, metal='iron'):
    cone(n + 'pot', 0.74, 0.66, 0.5, (0, 0, P['hz'] + 0.72), L[metal], P['root'])
    torus(n + 'potrim', 0.8, 0.06, (0, 0, P['hz'] + 0.5), L[metal], P['root'])

def hood(P, n, m, B):
    box(n + 'hood', (1.2, 0.5, 0.9), (0, 0.55, P['top'] + 0.1), m, parent=P['root'], bevel=0.15)

def shades(P, n, L, B):
    box(n + 'shades', (0.95, 0.12, 0.2), (0, -0.52 * B['hs'] / 0.78, P['hz'] + 0.12), L['black'], parent=P['root'], bevel=0.04)

def cone_skirt(P, n, m, B, r1, r2, d, z):  # m built from a spec; skirts get a bottom hem only
    cone(n + 'skirt', r1, r2, d, (0, 0, z), m, P['root'])

def staff(P, n, L, B, orb='orb', side='armL'):
    box(n + 'staff', (0.2, 0.2, 7.0), (0, -0.4, -0.8), L['wood'], parent=P[side])
    ball(n + 'orb', 0.35, (0, -0.4, 2.8), L[orb], P[side])

def spear(P, n, L, B):
    box(n + 'spear', (0.16, 0.16, 7.5), (0, -0.35, -0.5), L['wood'], parent=P['armR'])
    cone(n + 'tip', 0.35, 0.0, 0.9, (0, -0.35, 3.7), L['steel'], P['armR'], verts=4)

def sword(P, n, L, B):
    box(n + 'sword', (0.25, 0.15, 3.6), (0.4, 0.7, 3.4), L['steel'], rot=(0, math.radians(-30), 0), parent=P['root'], bevel=0.03)

def flower(P, n, L, B):
    ball(n + 'flower', 0.28, (0.55, -0.3, P['hz'] + 0.55), L['flw'], P['root'])


def layers_mats():
    L = {}
    for k_, m_ in (('gold', gold), ('steel', steel), ('iron', iron), ('wood', wood)):
        CT.apply_to(m_, {'gold': 'gold', 'steel': 'steel', 'iron': 'iron', 'wood': 'wood'}[k_]); L[k_] = m_
    L['leather'] = mk(LEATHER, 'w_leather'); L['dleather'] = mk(DLEATHER, 'w_dleather'); L['black'] = black
    L['ruby'] = mat('ruby', srgb(200, 20, 40), 0.15, metal=0.2); L['flw'] = mat('flw', srgb(255, 230, 90), 0.5)
    L['orb'] = mat('orbm', srgb(120, 200, 255), 0.1, emit=(0.4, 0.8, 1.0), estr=5); L['glowp'] = glowp
    return L


# ---- bodies (from cast_v2.py) ----
BODY = {
    'hero':    dict(nice='Hero kid', skin=(238, 196, 156), face='face_bright', hair='hero_crop', s=0.8),
    'noob':    dict(nice='Newbie', skin=(245, 205, 48), face='face_classic_smile', head='classic', s=0.85, arms=(-14, 0), out=(0, 8)),
    'big':     dict(nice='Big kid', skin=(120, 84, 60), face='face_rowan_curious', hair='hero_medium_tousle', s=0.95, tw=2.6, td=1.5, th=2.3, lh=1.8, lw=1.25, aw=1.05, al=2.1, hs=1.08, out=(8, 8)),
    'rich':    dict(nice='Rich kid', skin=(240, 204, 178), face='face_finn_determined', hair='hero_swept_undercut', s=1.0, tw=1.6, td=0.9, th=2.4, lh=2.7, lw=0.8, aw=0.75, al=2.5, hs=0.92, out=(4, 4)),
    'sis':     dict(nice='Little sister', skin=(150, 104, 74), face='face_bluebell_friendly', hair='hero_twin_tails', s=0.62, arms=(-20, 0), fs=0.82),
    'bacon':   dict(nice='Bacon kid', skin=(214, 160, 122), face='face_classic_smirk', hair='hero_side_wave', head='classic', s=0.85, arms=(0, -10)),
    'girl':    dict(nice='Girl hero', skin=(246, 214, 190), face='face_clover_friendly', hair='hero_long_tie', s=0.85, out=(0, 10)),
    'knight':  dict(nice='Knight', skin=(92, 62, 44), face='face_fierce', hair='hero_slick_back', beard='face_braided_beard', s=1.05, tw=2.5, td=1.25, th=2.2, lh=2.0, lw=1.1, aw=1.15, al=2.1),
    'queen':   dict(nice='Queen', skin=(120, 80, 56), face='face_sweet', hair='hero_low_bun', s=1.0, tw=1.8, td=0.95, th=2.2, lh=2.2, aw=0.85),
    'wizard':  dict(nice='Wizard', skin=(232, 196, 170), face='face_calm', hair='hero_long_straight', beard='face_full_beard', s=1.0, tw=1.9, arms=(-25, 0)),
    'villain': dict(nice='Villain', skin=(226, 214, 206), face='face_nico_angry', hair='hero_half_knot', s=1.05, tw=1.7, td=0.9, th=2.6, lh=2.6, lw=0.85, aw=0.8, al=2.6, hs=0.95),
    'guard':   dict(nice='Goofy guard', skin=(245, 205, 48), face='face_classic_grin', head='classic', s=1.0, arms=(0, -30)),
    'slender': dict(nice='Slender teen', skin=(196, 140, 104), face='face_town_curious', hair='hero_pixie', s=1.0, tw=1.45, td=0.8, th=2.5, lh=3.1, lw=0.7, aw=0.62, al=2.7, hs=0.78, fs=0.8),
}
DEF = dict(tw=2.0, td=1.0, th=2.0, lh=2.0, lw=1.0, aw=1.0, al=2.0, hs=1.0, fs=0.86, arms=(0, 0), out=(0, 0), head='refl')

# torso, sleeves, pants, boots (None = no boots), then layer calls  f(P, n, L, B, mk)
O = {
 'hero': {
  'basic': (T('A_cotton_twill', (206, 76, 48)), None, T('A_denim', (60, 72, 110), kind='denim'), DLEATHER,
            lambda P, n, L, B: (belt(P, n, L, B), sash(P, n, L['leather'], B))),
  'adventurer': (T('A_canvas', (196, 170, 120)), T('A_suede', (140, 100, 66)), T('A_cotton_twill', (84, 74, 58)), DLEATHER,
            lambda P, n, L, B: (vest(P, n, L['leather'], B), belt(P, n, L, B), sash(P, n, L['dleather'], B))),
  'royal': (VELVET((150, 30, 36), GK), None, VELVET((36, 36, 60)), DLEATHER,
            lambda P, n, L, B: (panel(P, n, mk(PATTERN('B_damask_red'), n + 'pn'), B, emblem='D_lion_crest', L=L),
                                cape(P, n, mk(VELVET((40, 60, 150), GK), n + 'cp'), B, collar=mk(FUR, 'fur')), belt(P, n, L, B), circlet(P, n, L, B))),
 },
 'girl': {
  'basic': (T('A_wool_knit', (150, 40, 40), sc=0.9), None, T('A_cotton_twill', (70, 50, 40)), DLEATHER,
            lambda P, n, L, B: (vest(P, n, L['leather'], B), sword(P, n, L, B))),
  'adventurer': (T('A_quilted_gambeson', (200, 180, 150)), T('A_suede', (120, 86, 60)), T('A_suede', (96, 70, 50)), DLEATHER,
            lambda P, n, L, B: (belt(P, n, L, B), sash(P, n, mk(STUDDED, 'studded'), B, -40), sword(P, n, L, B))),
  'royal': (VELVET((20, 110, 70), SF), T('A_linen', (245, 242, 235)), VELVET((20, 60, 40)), T('A_worn_leather', (235, 230, 220), kind='leather', hem=False),
            lambda P, n, L, B: (panel(P, n, mk(PATTERN('B_damask_emerald'), n + 'pn'), B, emblem='D_star_moon', L=L),
                                cape(P, n, mk(T('A_linen', (245, 242, 235), trim=GK), n + 'cp'), B), belt(P, n, L, B), circlet(P, n, L, B))),
 },
 'knight': {
  'basic': (T('A_quilted_gambeson', (150, 130, 100)), None, T('A_canvas', (80, 76, 70)), DLEATHER,
            lambda P, n, L, B: belt(P, n, L, B)),
  'adventurer': (CHAIN, None, T('A_worn_leather', (70, 52, 40), kind='leather'), DLEATHER,
            lambda P, n, L, B: (pauldrons(P, n, mk(ENGRAVED, 'engr'), B), belt(P, n, L, B), sash(P, n, L['leather'], B))),
  'royal': (ENGRAVED, CHAIN, VELVET((30, 40, 80)), ENGRAVED,
            lambda P, n, L, B: (pauldrons(P, n, mk(ENGRAVED, 'engr'), B), tabard(P, n, mk(PATTERN('B_damask_blue', trim=GK), n + 'tb'), B, emblem='D_lion_crest'),
                                cape(P, n, mk(VELVET((150, 30, 36), GK), n + 'cp'), B))),
 },
 'queen': {
  'basic': (T('A_linen', (40, 120, 80)), None, None, None,
            lambda P, n, L, B: (cone_skirt(P, n, mk(T('A_linen', (34, 104, 70)), n + 'gw'), B, 1.9, 1.0, 2.4, 1.25), circlet(P, n, L, B))),
  'adventurer': (T('A_wool_knit', (90, 110, 150), sc=0.9), None, None, None,
            lambda P, n, L, B: (cone_skirt(P, n, mk(PATTERN('B_tartan_blue', 1.0, trim=RB), n + 'gw'), B, 1.9, 1.0, 2.4, 1.25), belt(P, n, L, B, z=B['lh'] + 0.15),
                                cape(P, n, mk(T('A_felt', (90, 70, 50), sc=0.9), n + 'cp'), B, length=0.9), circlet(P, n, L, B))),
  'royal': (VELVET((150, 30, 36), GK), None, None, None,
            lambda P, n, L, B: (cone_skirt(P, n, mk(T('B_damask_red', None, sc=1.2, trim=EF, sheen=0.4), n + 'gw'), B, 1.9, 1.0, 2.4, 1.25),
                                cape(P, n, mk(FUR, 'fur'), B, collar=mk(FUR, 'fur')), crown(P, n, L, B))),
 },
 'wizard': {
  'basic': (T('A_felt', (50, 70, 160), sc=0.9), None, None, None,
            lambda P, n, L, B: (cone_skirt(P, n, mk(T('A_felt', (40, 58, 140), sc=0.9), n + 'rb'), B, 1.7, 1.05, 2.2, 1.15),
                                wizhat(P, n, mk(T('A_felt', (40, 58, 140), sc=0.9, hem=False), n + 'ht'), B), staff(P, n, L, B))),
  'adventurer': (T('A_canvas', (90, 110, 80)), None, None, None,
            lambda P, n, L, B: (cone_skirt(P, n, mk(T('A_canvas', (80, 100, 72)), n + 'rb'), B, 1.7, 1.05, 2.2, 1.15), belt(P, n, L, B, z=B['lh'] + 0.15),
                                sash(P, n, mk(PATTERN('B_tartan_red', 1.0), n + 'sh'), B), wizhat(P, n, mk(T('A_felt', (70, 86, 60), sc=0.9, hem=False), n + 'ht'), B, band=L['leather']),
                                staff(P, n, L, B))),
  'royal': (VELVET((30, 40, 120), GK), None, None, None,
            lambda P, n, L, B: (cone_skirt(P, n, mk(T('B_wizard_stars', None, sc=1.0, trim=GK), n + 'rb'), B, 1.7, 1.05, 2.2, 1.15),
                                wizhat(P, n, mk(T('B_wizard_stars', None, sc=1.0, hem=False), n + 'ht'), B, band=L['gold']), staff(P, n, L, B))),
 },
 'villain': {
  'basic': (T('A_felt', (40, 26, 50), sc=0.9), None, None, None,
            lambda P, n, L, B: (cone_skirt(P, n, mk(T('A_felt', (36, 22, 46), sc=0.9), n + 'rb'), B, 1.6, 0.95, 2.6, 1.3),
                                box(n + 'vcol', (1.9, 0.2, 1.3), (0, 0.55, P['top'] + 0.5), mk(T('A_felt', (90, 20, 40), sc=0.9, hem=False), n + 'cl'), parent=P['root'], bevel=0.05),
                                staff(P, n, L, B, 'glowp', 'armR'))),
  'adventurer': (T('A_worn_leather', (50, 40, 48), kind='leather'), T('A_suede', (40, 30, 40)), None, None,
            lambda P, n, L, B: (cone_skirt(P, n, mk(T('A_canvas', (40, 36, 44)), n + 'rb'), B, 1.6, 0.95, 2.6, 1.3), belt(P, n, L, B, m=L['dleather']),
                                pauldrons(P, n, mk(STUDDED, 'studded'), B), staff(P, n, L, B, 'glowp', 'armR'))),
  'royal': (VELVET((30, 16, 40), SF), None, None, None,
            lambda P, n, L, B: (cone_skirt(P, n, mk(VELVET((70, 10, 26), SF), n + 'rb'), B, 1.6, 0.95, 2.6, 1.3),
                                panel(P, n, mk(T('B_dragon_scales', (110, 150, 110), sc=1.5, hem=False), n + 'pn'), B, emblem='D_dragon_crest', L=L),
                                box(n + 'vcol', (1.9, 0.2, 1.3), (0, 0.55, P['top'] + 0.5), mk(VELVET((120, 16, 30)), n + 'cl'), parent=P['root'], bevel=0.05),
                                crown(P, n, L, B, metal='steel'), staff(P, n, L, B, 'glowp', 'armR'))),
 },
 'guard': {
  'basic': (T('A_cotton_twill', (140, 150, 160)), None, T('A_canvas', (60, 60, 70)), DLEATHER,
            lambda P, n, L, B: (pot(P, n, L, B), spear(P, n, L, B))),
  'adventurer': (T('A_quilted_gambeson', (160, 150, 130)), None, T('A_cotton_twill', (90, 70, 50)), DLEATHER,
            lambda P, n, L, B: (tabard(P, n, mk(PATTERN('B_tartan_red', 1.0), n + 'tb'), B), belt(P, n, L, B), pot(P, n, L, B), spear(P, n, L, B))),
  'royal': (CHAIN, None, VELVET((30, 40, 80)), ENGRAVED,
            lambda P, n, L, B: (tabard(P, n, mk(PATTERN('B_damask_blue', trim=GK), n + 'tb'), B, emblem='D_shield_swords'), pot(P, n, L, B, 'steel'), spear(P, n, L, B))),
 },
 'noob': {
  'basic': (T('A_cotton_twill', (13, 105, 172)), None, T('A_cotton_twill', (75, 151, 75)), None, lambda P, n, L, B: None),
  'adventurer': (T('A_canvas', (13, 105, 172)), None, T('A_denim', (60, 90, 140), kind='denim'), DLEATHER,
            lambda P, n, L, B: (belt(P, n, L, B), backpack(P, n, L['leather'], B), sash(P, n, L['dleather'], B))),
  'royal': (VELVET((13, 80, 172), GK), None, VELVET((40, 120, 60)), DLEATHER,
            lambda P, n, L, B: (cape(P, n, mk(VELVET((150, 30, 36), GK), n + 'cp'), B, collar=mk(FUR, 'fur')), belt(P, n, L, B), crown(P, n, L, B))),
 },
 'big': {
  'basic': (T('A_cotton_twill', (178, 44, 40)), None, T('A_cotton_twill', (70, 52, 40)), DLEATHER,
            lambda P, n, L, B: straps(P, n, mk(T('A_denim', (40, 70, 130), kind='denim', hem=False), 'denimstrap'), B)),
  'adventurer': (PATTERN('B_tartan_red', 1.0), None, T('A_canvas', (120, 100, 70)), DLEATHER,
            lambda P, n, L, B: (straps(P, n, mk(T('A_denim', (40, 70, 130), kind='denim', hem=False), 'denimstrap'), B), belt(P, n, L, B))),
  'royal': (VELVET((120, 20, 30), GK), None, VELVET((30, 26, 40)), DLEATHER,
            lambda P, n, L, B: (panel(P, n, mk(PATTERN('B_damask_blue'), n + 'pn'), B, emblem='D_sun_crest', L=L),
                                cape(P, n, mk(VELVET((40, 60, 150), GK), n + 'cp'), B, collar=mk(FUR, 'fur')), belt(P, n, L, B), circlet(P, n, L, B))),
 },
 'rich': {
  'basic': (VELVET((104, 46, 150)), None, VELVET((40, 34, 60)), DLEATHER,
            lambda P, n, L, B: (belt(P, n, L, B, m=L['gold'], z=2.95), box(n + 'rcol', (1.0, 0.95, 0.18), (0, 0, 5.0), L['gold'], parent=P['root'], bevel=0.03),
                                cape(P, n, mk(VELVET((70, 24, 90)), n + 'cp'), B))),
  'adventurer': (T('A_linen', (232, 226, 212)), None, T('A_cotton_twill', (40, 44, 70)), DLEATHER,
            lambda P, n, L, B: (vest(P, n, mk(PATTERN('B_vine_flowers', 1.4), n + 'vs'), B), belt(P, n, L, B, z=2.95))),
  'royal': (VELVET((80, 30, 120), GK), None, VELVET((24, 20, 30)), DLEATHER,
            lambda P, n, L, B: (panel(P, n, mk(PATTERN('B_damask_emerald'), n + 'pn'), B, w=0.5, emblem='D_dragon_crest', L=L),
                                cape(P, n, mk(VELVET((70, 24, 90), FT), n + 'cp'), B, collar=mk(FUR, 'fur')), belt(P, n, L, B, m=L['gold'], z=2.95), crown(P, n, L, B))),
 },
 'sis': {
  'basic': (T('A_wool_knit', (232, 112, 170), sc=0.9), None, T('A_cotton_twill', (232, 112, 170)), None,
            lambda P, n, L, B: (cone_skirt(P, n, mk(T('A_cotton_twill', (220, 96, 156)), n + 'sk'), B, 1.55, 1.05, 1.3, 1.55), flower(P, n, L, B))),
  'adventurer': (T('A_linen', (250, 240, 220)), None, T('A_cotton_twill', (90, 120, 180)), DLEATHER,
            lambda P, n, L, B: (cone_skirt(P, n, mk(T('A_denim', (90, 120, 180), kind='denim'), n + 'sk'), B, 1.55, 1.05, 1.3, 1.55), flower(P, n, L, B))),
  'royal': (VELVET((232, 112, 170), GK), None, VELVET((232, 112, 170)), None,
            lambda P, n, L, B: (cone_skirt(P, n, mk(T('B_vine_flowers', None, sc=1.2, trim=GK), n + 'sk'), B, 1.55, 1.05, 1.3, 1.55), circlet(P, n, L, B), flower(P, n, L, B))),
 },
 'bacon': {
  'basic': (T('A_cotton_twill', (60, 150, 80)), None, T('A_cotton_twill', (60, 70, 110)), None,
            lambda P, n, L, B: backpack(P, n, L['leather'], B)),
  'adventurer': (T('A_quilted_gambeson', (90, 140, 90)), T('A_suede', (120, 86, 60)), T('A_canvas', (170, 150, 110)), DLEATHER,
            lambda P, n, L, B: (backpack(P, n, L['leather'], B), belt(P, n, L, B))),
  'royal': (VELVET((30, 110, 60), GK), None, VELVET((26, 30, 40)), DLEATHER,
            lambda P, n, L, B: (panel(P, n, mk(PATTERN('B_damask_emerald'), n + 'pn'), B, emblem='D_oak_leaf', L=L),
                                cape(P, n, mk(VELVET((170, 130, 40), GK), n + 'cp'), B, collar=mk(FUR, 'fur')), belt(P, n, L, B), circlet(P, n, L, B))),
 },
 'slender': {
  'basic': (T('A_cotton_twill', (24, 24, 30)), None, T('A_cotton_twill', (236, 236, 240)), None,
            lambda P, n, L, B: (hood(P, n, mk(T('A_cotton_twill', (24, 24, 30), hem=False), n + 'hd'), B), shades(P, n, L, B))),
  'adventurer': (T('A_canvas', (60, 64, 58)), None, T('A_denim', (40, 44, 60), kind='denim'), DLEATHER,
            lambda P, n, L, B: (hood(P, n, mk(T('A_canvas', (60, 64, 58), hem=False), n + 'hd'), B), belt(P, n, L, B), sash(P, n, L['leather'], B), shades(P, n, L, B))),
  'royal': (VELVET((20, 20, 30), SF), None, VELVET((230, 230, 236)), DLEATHER,
            lambda P, n, L, B: (panel(P, n, mk(T('B_dragon_scales', (120, 210, 215), sc=1.5, hem=False), n + 'pn'), B, w=0.52, emblem='D_dragon_crest', L=L),
                                cape(P, n, mk(VELVET((20, 20, 30), SF), n + 'cp'), B), shades(P, n, L, B), circlet(P, n, L, B, 'steel'))),
 },
}


def build(who, outfit, x, L, y=0.0):
    B = dict(DEF); B.update(BODY[who]); n = f'{who}_{outfit[:3]}'
    P = person(n, (200, 200, 200), (90, 90, 90), B['skin'], B['face'], B.get('hair'), B.get('beard'), head=B['head'], loc=(x, y, 0), s=B['s'],
               tw=B['tw'], td=B['td'], th=B['th'], lh=B['lh'], lw=B['lw'], aw=B['aw'], al=B['al'], hs=B['hs'], fs=B['fs'], arms=B['arms'], out=B['out'],
               rot=0)
    torso, sleeves, pants, bootm, extra = O[who][outfit]
    tm = mk(torso, n + 'S'); sm = mk(dict(sleeves or torso, top=False), n + 'A')
    pm = mk(dict(pants, top=False), n + 'P') if pants else None
    for sfx, m in (('T', tm), ('AL', sm), ('AR', sm), ('LL', pm), ('LR', pm)):
        o = bpy.data.objects.get(n + sfx)
        if o is not None and m is not None: o.data.materials.clear(); o.data.materials.append(m)
    if bootm is not None: boots(P, n, mk(bootm, n + 'B'), B, cuff=L['leather'] if bootm in (DLEATHER,) else None, sole=L['black'])
    extra(P, n, L, B)
    return P, B


def scene_base():
    reset(); lib._hcache.clear(); _MC.clear()
    exec(compile(_src.split('reset()', 1)[1], 'cast_v2_base2', 'exec'), globals())
    for k_ in list(globals()):
        pass
    return layers_mats()


CAM = {'sis': (-14.5, 2.0, 3.0), 'hero': (-17.0, 2.9, 3.6), 'noob': (-17.5, 3.0, 3.7), 'bacon': (-17.5, 3.0, 3.7), 'girl': (-17.5, 3.0, 3.7),
       'big': (-27.5, 3.4, 5.7), 'knight': (-28.0, 3.9, 6.3), 'rich': (-22.5, 4.0, 4.0), 'slender': (-23.0, 4.1, 3.8), 'queen': (-22.0, 3.6, 4.6),
       'wizard': (-23.0, 3.9, 4.6), 'villain': (-24.0, 4.2, 4.6), 'guard': (-22.0, 3.5, 4.4)}

if os.environ.get('WHO'):
    OUT = os.environ.get('OUT', '/tmp/claude-0/cast2/out/wardrobe2/'); os.makedirs(OUT, exist_ok=True)
    RESW = tuple(map(int, os.environ.get('RES', '1500x900').split('x'))); SAMPW = int(os.environ.get('SAMP', '24'))
    for who in os.environ['WHO'].split(','):
        L = scene_base()
        dist, zc, sp = CAM[who]
        for x, outfit in ((-sp, 'basic'), (0.0, 'adventurer'), (sp, 'royal')):
            build(who, outfit, x, L)
        CT.apply()
        ground(200, noise_mat('cobble', srgb(186, 170, 150), srgb(150, 136, 120), scale=1.6, rough=0.85, bump=0.25, voronoi=True))
        bpy.ops.mesh.primitive_plane_add(size=1, location=(0, 12, 9)); wall = bpy.context.active_object
        wall.scale = (70, 18, 1); wall.rotation_euler = (math.radians(90), 0, 0)
        wall.data.materials.append(noise_mat('wall', srgb(222, 200, 168), srgb(196, 170, 136), scale=0.6, rough=0.9, bump=0.15))
        sky(sun_el=34, sun_rot=150, strength=0.35); sun(el=34, rot=150, energy=4.5)
        cam = camera(lens=50); cam.location = (0, dist, zc + 1.6); look(cam, (0, 0, zc))
        setup_render(RESW[0], RESW[1], SAMPW)
        vs_ = bpy.context.scene.view_settings; vs_.view_transform = 'Standard'
        try: vs_.look = 'Medium High Contrast'
        except Exception: pass
        vs_.exposure = float(os.environ.get('EXP', '-2.7'))
        bpy.context.scene.render.filepath = OUT + who + '.png'; bpy.ops.render.render(write_still=True); print('wrote', OUT + who + '.png')

if os.environ.get('SAVE'):
    L = scene_base()
    for i, who in enumerate(BODY):
        for j, outfit in enumerate(('basic', 'adventurer', 'royal')):
            P, B = build(who, outfit, i * 6.0, L, y=j * 6.0)
            col = bpy.data.collections.new(f"Cast v2 | {BODY[who]['nice']} | {outfit.capitalize()}"); bpy.context.scene.collection.children.link(col)
            root = P['root']
            for o in [root] + list(root.children_recursive):
                for c in list(o.users_collection): c.objects.unlink(o)
                col.objects.link(o)
            root.location = (0, 0, 0)
    CT.apply()
    bpy.ops.file.pack_all()
    bpy.ops.wm.save_as_mainfile(filepath=os.environ['SAVE'], compress=True)
    print('saved', os.environ['SAVE'])

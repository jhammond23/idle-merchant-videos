"""Cast v2 texture pass (Claude, 12-01, Jake: "they're completely textureless... would benefit from some textures").
Rebuilds the clothing / leather / metal / wood / hair materials of an already-built Cast v2 scene with procedural textures:
  cotton weave + colour variation + hem/collar/cuff bands with stitches (shirts, sleeves),
  denim twill + worn knees + cuff band (pants), velvet sheen + gold trim hem (gowns, robes, capes, hats),
  leather grain + edge stitching + worn edges (belts, straps, vests, packs), brushed / hammered metal with scratches and
  edge wear (steel, iron, gold), wood grain, hair strands + highlights.
Faces, skin and hands are untouched. All procedural (no image files), Cycles-first; EEVEE ignores the Bevel node gracefully.
Use: after the cast is built, `import cast_textures; cast_textures.apply()`; or apply_to(material, kind) on single materials."""
import bpy

STRENGTH = 1.0  # global multiplier for bump strengths


def _base_rgb(m):
    """the material's current flat colour (from the Principled node or the fabric() colour ramp)"""
    nt = m.node_tree
    for n in nt.nodes:
        if n.type == 'VALTORGB':
            return tuple(n.color_ramp.elements[1].color[:3])
    b = nt.nodes.get('Principled BSDF')
    return tuple(b.inputs['Base Color'].default_value[:3]) if b else (0.5, 0.5, 0.5)


def _fresh(m):
    nt = m.node_tree
    keep = {'Principled BSDF', 'Material Output'}
    for n in list(nt.nodes):
        if n.name not in keep: nt.nodes.remove(n)
    b = nt.nodes['Principled BSDF']
    for inp in b.inputs:
        for l in list(inp.links): nt.links.remove(l)
    return nt, b


class G:
    """tiny node-graph helper"""
    def __init__(self, nt): self.nt = nt
    def n(self, t, **kw):
        node = self.nt.nodes.new(t)
        for k, v in kw.items():
            if k in node.inputs: node.inputs[k].default_value = v
            else: setattr(node, k, v)
        return node
    def l(self, a, b): self.nt.links.new(a, b)
    def math(self, op, a, b=None, c=None, clamp=False):
        m = self.n('ShaderNodeMath', operation=op, use_clamp=clamp)
        for i, x in enumerate((a, b, c)):
            if x is None: continue
            if isinstance(x, (int, float)): m.inputs[i].default_value = x
            else: self.l(x, m.inputs[i])
        return m.outputs[0]
    def mixc(self, fac, a, b, blend='MIX'):
        m = self.n('ShaderNodeMix', data_type='RGBA', blend_type=blend)
        ins = {s.name: s for s in m.inputs if s.enabled}
        for sock, x in (('Factor', fac), ('A', a), ('B', b)):
            if isinstance(x, (int, float)): ins[sock].default_value = x
            elif isinstance(x, tuple): ins[sock].default_value = (*x[:3], 1)
            else: self.l(x, ins[sock])
        return [s for s in m.outputs if s.enabled and s.name == 'Result'][0]
    def coords(self, kind='Object'):
        return self.n('ShaderNodeTexCoord').outputs[kind]
    def sep(self, v):
        s = self.n('ShaderNodeSeparateXYZ'); self.l(v, s.inputs[0]); return s.outputs
    def noise(self, v, scale, detail=4, rough=0.55):
        t = self.n('ShaderNodeTexNoise', noise_dimensions='3D'); t.inputs['Scale'].default_value = scale
        t.inputs['Detail'].default_value = detail; t.inputs['Roughness'].default_value = rough; self.l(v, t.inputs['Vector']); return t.outputs['Fac']
    def wave(self, v, scale, direction='X', wtype='BANDS', profile='SIN', distortion=0.0):
        t = self.n('ShaderNodeTexWave', wave_type=wtype, bands_direction=direction, wave_profile=profile)
        t.inputs['Scale'].default_value = scale; t.inputs['Distortion'].default_value = distortion; self.l(v, t.inputs['Vector']); return t.outputs['Fac']
    def voronoi(self, v, scale, feature='F1'):
        t = self.n('ShaderNodeTexVoronoi', feature=feature); t.inputs['Scale'].default_value = scale; self.l(v, t.inputs['Vector']); return t.outputs['Distance']
    def band(self, x, lo, hi, soft=0.004):
        """1 inside [lo, hi] of a 0..1 coordinate, else 0"""
        a = self.math('GREATER_THAN', x, lo); b = self.math('LESS_THAN', x, hi)
        return self.math('MULTIPLY', a, b)
    def bump(self, height, strength, normal=None):
        bp = self.n('ShaderNodeBump'); bp.inputs['Strength'].default_value = strength * STRENGTH
        self.l(height, bp.inputs['Height'])
        if normal is not None: self.l(normal, bp.inputs['Normal'])
        return bp.outputs['Normal']
    def edgewear(self, radius=0.05):
        """~0 on flat faces, ~1 on rounded edges (Cycles Bevel node vs true normal)"""
        bv = self.n('ShaderNodeBevel', samples=6); bv.inputs['Radius'].default_value = radius
        geo = self.n('ShaderNodeNewGeometry')
        d = self.n('ShaderNodeVectorMath', operation='DOT_PRODUCT'); self.l(bv.outputs['Normal'], d.inputs[0]); self.l(geo.outputs['Normal'], d.inputs[1])
        return self.math('MULTIPLY', self.math('SUBTRACT', 1.0, d.outputs['Value']), 12.0, clamp=True)
    def ao(self, dist=0.4):
        a = self.n('ShaderNodeAmbientOcclusion', samples=8); a.inputs['Distance'].default_value = dist; return a.outputs['AO']


def _shade(c, k): return tuple(max(0.0, min(1.0, x * k)) for x in c)


def cotton(m, rgb, sc=1.0, bands=True):
    """readable at phone size: soft fold/wrinkle shading, visible mid-scale weave, side seams, hem/cuff/collar bands with big stitches"""
    nt, b = _fresh(m); g = G(nt)
    o = g.coords('Object'); gen = g.sep(g.coords('Generated'))
    mp = g.n('ShaderNodeMapping'); mp.inputs['Scale'].default_value = (1.0, 1.0, 3.2); g.l(o, mp.inputs['Vector'])
    folds = g.noise(mp.outputs['Vector'], 2.2 * sc, 3, 0.5)                       # horizontal creases
    fr = g.n('ShaderNodeMapRange'); fr.inputs['From Min'].default_value = 0.35; fr.inputs['From Max'].default_value = 0.65; g.l(folds, fr.inputs['Value'])
    col = g.mixc(fr.outputs['Result'], _shade(rgb, 0.72), _shade(rgb, 1.12))
    w1 = g.wave(o, 26 * sc, 'X'); w2 = g.wave(o, 26 * sc, 'Z')
    weave = g.math('MULTIPLY', g.math('ADD', w1, w2), 0.5)
    col = g.mixc(g.math('MULTIPLY', weave, 0.22), col, _shade(rgb, 0.7))
    side = g.math('MAXIMUM', g.band(gen[0], -0.01, 0.035), g.band(gen[0], 0.965, 1.01))
    col = g.mixc(side, col, _shade(rgb, 0.6))
    h = g.math('ADD', g.math('MULTIPLY', weave, 0.6), g.math('MULTIPLY', fr.outputs['Result'], 1.2))
    if bands:
        hem = g.math('MAXIMUM', g.band(gen[2], -0.01, 0.11), g.band(gen[2], 0.93, 1.01))
        col = g.mixc(hem, col, _shade(rgb, 0.58))
        dash = g.math('GREATER_THAN', g.wave(o, 7 * sc, 'X', profile='SAW'), 0.45)
        stl = g.math('MAXIMUM', g.band(gen[2], 0.122, 0.142), g.band(gen[2], 0.898, 0.918))
        st = g.math('MULTIPLY', dash, stl)
        col = g.mixc(st, col, _shade(tuple(0.25 + 0.75 * x for x in rgb), 1.5))
        h = g.math('ADD', h, g.math('ADD', g.math('MULTIPLY', hem, -1.0), g.math('MULTIPLY', st, 0.6)))
    h = g.math('ADD', h, g.math('MULTIPLY', side, -0.8))
    col = g.mixc(g.math('MULTIPLY', g.math('SUBTRACT', 1.0, g.ao(0.35)), 0.6), col, _shade(rgb, 0.5))
    col = g.mixc(g.math('MULTIPLY', g.edgewear(0.06), 0.4), col, _shade(rgb, 1.3))
    g.l(col, b.inputs['Base Color'])
    g.l(g.bump(h, 0.45), b.inputs['Normal'])
    b.inputs['Roughness'].default_value = 0.88
    return m


def denim(m, rgb, sc=1.0):
    """jeans: twill, faded knees, darker cuffs and orange-gold side-seam stitching (reads instantly as denim)"""
    nt, b = _fresh(m); g = G(nt)
    o = g.coords('Object'); gen = g.sep(g.coords('Generated'))
    tw = g.wave(o, 34 * sc, 'DIAGONAL', profile='SAW')
    var = g.noise(o, 2.2 * sc, 6, 0.65)
    col = g.mixc(var, _shade(rgb, 0.78), _shade(rgb, 1.15))
    col = g.mixc(g.math('MULTIPLY', tw, 0.3), col, _shade(rgb, 1.45))
    fade = g.math('MULTIPLY', g.band(gen[2], 0.36, 0.64), g.math('SUBTRACT', 1.0, g.noise(o, 3 * sc)))
    col = g.mixc(g.math('MULTIPLY', fade, 0.6), col, _shade(rgb, 1.7))
    cuff = g.band(gen[2], -0.01, 0.1)
    col = g.mixc(cuff, col, _shade(rgb, 0.62))
    seam = g.math('MAXIMUM', g.band(gen[0], 0.03, 0.055), g.band(gen[0], 0.945, 0.97))
    dash = g.math('GREATER_THAN', g.wave(o, 8 * sc, 'Z', profile='SAW'), 0.45)
    st = g.math('MAXIMUM', g.math('MULTIPLY', seam, dash), g.math('MULTIPLY', g.band(gen[2], 0.11, 0.13), g.math('GREATER_THAN', g.wave(o, 8 * sc, 'X', profile='SAW'), 0.45)))
    col = g.mixc(st, col, (0.93, 0.62, 0.2))
    col = g.mixc(g.math('MULTIPLY', g.math('SUBTRACT', 1.0, g.ao(0.35)), 0.6), col, _shade(rgb, 0.45))
    g.l(col, b.inputs['Base Color'])
    g.l(g.bump(g.math('ADD', g.math('MULTIPLY', tw, 0.6), g.math('ADD', g.math('MULTIPLY', cuff, -1.0), g.math('MULTIPLY', st, 0.6))), 0.45), b.inputs['Normal'])
    b.inputs['Roughness'].default_value = 0.9
    return m


def velvet(m, rgb, trim=(0.95, 0.72, 0.25), sc=1.0):
    """gowns, robes, capes, hats: rich cloth with sheen, folds and a gold trim hem"""
    nt, b = _fresh(m); g = G(nt)
    o = g.coords('Object'); gen = g.sep(g.coords('Generated'))
    folds = g.wave(o, 3.0 * sc, 'X', distortion=2.5)
    var = g.noise(o, 3 * sc, 5)
    col = g.mixc(g.math('MULTIPLY', g.math('ADD', folds, var), 0.5), _shade(rgb, 0.7), _shade(rgb, 1.15))
    hem = g.band(gen[2], -0.01, 0.06)
    pat = g.math('GREATER_THAN', g.wave(o, 22 * sc, 'X', profile='TRI'), 0.5)
    trimc = g.mixc(pat, trim, _shade(trim, 0.75))
    col = g.mixc(hem, col, trimc)
    col = g.mixc(g.math('MULTIPLY', g.math('SUBTRACT', 1.0, g.ao(0.5)), 0.5), col, _shade(rgb, 0.45))
    g.l(col, b.inputs['Base Color'])
    g.l(g.bump(g.math('ADD', folds, g.math('MULTIPLY', g.wave(o, 70 * sc, 'Z'), 0.15)), 0.3), b.inputs['Normal'])
    b.inputs['Roughness'].default_value = 0.7
    try:
        b.inputs['Sheen Weight'].default_value = 0.8; b.inputs['Sheen Roughness'].default_value = 0.35
    except KeyError: pass
    g.l(hem, b.inputs['Metallic'])
    return m


def leather(m, rgb, sc=1.0):
    nt, b = _fresh(m); g = G(nt)
    o = g.coords('Object'); gen = g.sep(g.coords('Generated'))
    grain = g.voronoi(o, 28 * sc, 'SMOOTH_F1')
    var = g.noise(o, 2.5 * sc, 6, 0.7)
    col = g.mixc(var, _shade(rgb, 0.7), _shade(rgb, 1.2))
    col = g.mixc(g.math('MULTIPLY', grain, 0.25), col, _shade(rgb, 0.6))
    # stitched border on every edge band of the part
    edge = g.math('MAXIMUM', g.math('MAXIMUM', g.band(gen[0], 0.04, 0.06), g.band(gen[0], 0.94, 0.96)),
                  g.math('MAXIMUM', g.band(gen[2], 0.05, 0.075), g.band(gen[2], 0.925, 0.95)))
    dash = g.math('GREATER_THAN', g.wave(o, 16 * sc, 'Z', profile='SAW'), 0.5)
    dash2 = g.math('GREATER_THAN', g.wave(o, 16 * sc, 'X', profile='SAW'), 0.5)
    st = g.math('MULTIPLY', edge, g.math('MAXIMUM', dash, dash2))
    col = g.mixc(st, col, (0.85, 0.75, 0.55))
    col = g.mixc(g.math('MULTIPLY', g.edgewear(0.05), 0.5), col, _shade(rgb, 1.5))
    col = g.mixc(g.math('MULTIPLY', g.math('SUBTRACT', 1.0, g.ao(0.3)), 0.6), col, _shade(rgb, 0.4))
    g.l(col, b.inputs['Base Color'])
    g.l(g.bump(g.math('ADD', grain, g.math('MULTIPLY', st, 0.5)), 0.35), b.inputs['Normal'])
    rr = g.math('MULTIPLY_ADD', grain, 0.25, 0.45); g.l(rr, b.inputs['Roughness'])
    return m


def metal(m, rgb, rough=0.35, hammered=False, sc=1.0):
    nt, b = _fresh(m); g = G(nt)
    o = g.coords('Object')
    mp = g.n('ShaderNodeMapping'); mp.inputs['Scale'].default_value = (1.0, 1.0, 30.0); g.l(o, mp.inputs['Vector'])
    brushed = g.noise(mp.outputs['Vector'], 18 * sc, 3)
    scratch = g.math('GREATER_THAN', g.wave(o, 6 * sc, 'DIAGONAL', profile='SAW', distortion=8.0), 0.97)
    dents = g.voronoi(o, 6 * sc, 'SMOOTH_F1') if hammered else None
    col = g.mixc(g.math('MULTIPLY', brushed, 0.35), _shade(rgb, 0.85), _shade(rgb, 1.1))
    col = g.mixc(scratch, col, _shade(rgb, 1.35))
    col = g.mixc(g.math('MULTIPLY', g.edgewear(0.05), 0.8), col, _shade(rgb, 1.6))
    gen = g.sep(g.coords('Generated'))
    rim = g.math('MAXIMUM', g.math('MAXIMUM', g.band(gen[0], 0.04, 0.1), g.band(gen[0], 0.9, 0.96)), g.math('MAXIMUM', g.band(gen[2], 0.06, 0.14), g.band(gen[2], 0.86, 0.94)))
    riv = g.math('LESS_THAN', g.voronoi(o, 5 * sc, 'F1'), 0.12)
    rv = g.math('MULTIPLY', rim, riv)
    col = g.mixc(rv, col, _shade(rgb, 1.5))
    col = g.mixc(g.math('MULTIPLY', g.math('SUBTRACT', 1.0, g.ao(0.4)), 0.8), col, _shade(rgb, 0.3))
    g.l(col, b.inputs['Base Color'])
    r = g.math('MULTIPLY_ADD', brushed, 0.25, rough - 0.08); r = g.math('ADD', r, g.math('MULTIPLY', scratch, -0.15))
    g.l(r, b.inputs['Roughness'])
    h = g.math('ADD', g.math('ADD', g.math('MULTIPLY', brushed, 0.3), scratch), g.math('MULTIPLY', rv, 1.5))
    if dents is not None: h = g.math('ADD', h, dents)
    g.l(g.bump(h, 0.25 if hammered else 0.12), b.inputs['Normal'])
    b.inputs['Metallic'].default_value = 0.95
    return m


def wood(m, rgb, sc=1.0):
    nt, b = _fresh(m); g = G(nt)
    o = g.coords('Object')
    mp = g.n('ShaderNodeMapping'); mp.inputs['Scale'].default_value = (6.0, 6.0, 0.4); g.l(o, mp.inputs['Vector'])
    rings = g.wave(mp.outputs['Vector'], 4 * sc, 'X', wtype='RINGS', distortion=6.0)
    col = g.mixc(rings, _shade(rgb, 0.7), _shade(rgb, 1.2))
    col = g.mixc(g.math('MULTIPLY', g.edgewear(0.04), 0.4), col, _shade(rgb, 1.4))
    g.l(col, b.inputs['Base Color']); g.l(g.bump(rings, 0.15), b.inputs['Normal'])
    b.inputs['Roughness'].default_value = 0.65
    return m


def hair(m, rgb, sc=1.0):
    nt, b = _fresh(m); g = G(nt)
    o = g.coords('Object')
    mp = g.n('ShaderNodeMapping'); mp.inputs['Scale'].default_value = (14.0, 14.0, 1.2); g.l(o, mp.inputs['Vector'])
    strands = g.noise(mp.outputs['Vector'], 6 * sc, 6, 0.7)
    col = g.mixc(strands, _shade(rgb, 0.65), _shade(rgb, 1.35))
    lift = rgb if max(rgb) > 0.05 else (0.06, 0.05, 0.05)       # very dark hair still gets a visible sheen
    col = g.mixc(g.math('MULTIPLY', g.edgewear(0.03), 0.4), col, _shade(lift, 2.2))
    col = g.mixc(g.math('MULTIPLY', g.math('SUBTRACT', 1.0, g.ao(0.25)), 0.6), col, _shade(rgb, 0.4))
    g.l(col, b.inputs['Base Color']); g.l(g.bump(strands, 0.35), b.inputs['Normal'])
    b.inputs['Roughness'].default_value = 0.45
    try: b.inputs['Coat Weight'].default_value = 0.15
    except KeyError: pass
    return m


VELVET = {'gownm', 'robem', 'hatm', 'brimm', 'vrobem', 'vcolm', 'rcapem', 'skirtm', 'hoodm'}
TRIM = {'gownm': (0.95, 0.75, 0.3), 'robem': (0.9, 0.85, 0.55), 'vrobem': (0.55, 0.12, 0.2), 'rcapem': (0.95, 0.75, 0.3),
        'skirtm': (1.0, 0.95, 0.9), 'hatm': (0.9, 0.85, 0.55), 'brimm': (0.9, 0.85, 0.55), 'vcolm': (0.25, 0.05, 0.1), 'hoodm': (0.3, 0.3, 0.35)}
CAST = ['girl', 'noob', 'sis', 'hero', 'big', 'bacon', 'rich', 'knight', 'queen', 'wizard', 'villain', 'guard', 'slender']


def classify(name):
    if name in VELVET: return 'velvet'
    if name in ('leather',): return 'leather'
    if name == 'denim': return 'denim'
    if name in ('steel',): return 'steel'
    if name in ('iron',): return 'iron'
    if name in ('gold',): return 'gold'
    if name == 'wood': return 'wood'
    if name.startswith('hair_'): return 'hair'
    for c in CAST:
        if name == c + 's': return 'cotton'
        if name == c + 'p': return 'denim' if c in ('hero', 'big', 'bacon', 'girl', 'noob') else 'cotton_plain'
    return None


def apply_to(m, kind):
    rgb = _base_rgb(m)
    if kind == 'cotton': cotton(m, rgb)
    elif kind == 'cotton_plain': cotton(m, rgb, sc=1.2, bands=True)
    elif kind == 'denim': denim(m, rgb)
    elif kind == 'velvet': velvet(m, rgb, TRIM.get(m.name, (0.95, 0.75, 0.3)))
    elif kind == 'leather': leather(m, rgb)
    elif kind == 'steel': metal(m, rgb, 0.3)
    elif kind == 'iron': metal(m, rgb, 0.5, hammered=True)
    elif kind == 'gold': metal(m, rgb, 0.22, hammered=True)
    elif kind == 'wood': wood(m, rgb)
    elif kind == 'hair': hair(m, rgb)


def apply():
    done = []
    for m in list(bpy.data.materials):
        if not m.use_nodes: continue
        k = classify(m.name)
        if k: apply_to(m, k); done.append((m.name, k))
    print('cast_textures: textured', len(done), 'materials:', ', '.join(f'{a}={b}' for a, b in done))
    return done

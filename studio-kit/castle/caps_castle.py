"""DAY 1: THE LAST CASTLE captions + game HUD to the 12-04 caption rule (Claude, 12-08; from caps_minus.py).
Level 1: plain phrases (Poppins ExtraBold 100, white, black outline) on the caption line y 1300 with a small pop-in.
Level 2: a scene-coloured key word on about 1 phrase in 3 (bone, leaf green, gold, shell amber, crust, wood, stone,
         tower purple, moat teal, cabbage green; no generic red). YOUR NAME gets a slow gold shine.
Level 3: four signature moments: the NOT reveal (a ding of light around the sign's NOT), SLAMMED SHUT. (the two
         words slam together like the gate), 500 SKELETON WARRIORS (stomps in, bone-white with a cold glow),
         KNOCKING. (jolts with each knock, dust falls off it).
Game HUD (top-left panels, below the top 150 px): DAY 1 badge, SURVIVORS count-up, WALL 0/300 SHARES bar,
BREAD loaves (-2), TONIGHT: 500 SKELETONS. Frame 0 title: DAY 1 / THE LAST CASTLE.
Writes out/castle.ass.   python3 caps_castle.py"""
import json, math, random, os
from PIL import ImageFont
random.seed(9)
D = '/tmp/claude-0/tv/castle'; PK = f'{D}/v1/pkg/castle'; O = f'{D}/out'; os.makedirs(O, exist_ok=True)
SHOTS = [(int(a), float(b), float(c)) for a, b, c in (l.split() for l in open(f'{D}/times.txt') if l.strip())]
END = SHOTS[-1][2]
FONT = '/root/.fonts/Poppins-ExtraBold.ttf'
W = [(w[0], float(w[1]), float(w[2])) for w in json.load(open(f'{PK}/word-timings.json'))['words']]
def shot_at(t):
    for n, a, b in SHOTS:
        if a <= t < b: return n
    return SHOTS[-1][0]
Y = 1300
YO = {17: 1530}
_r = sum(ImageFont.truetype(FONT, 1000).getmetrics()) / 1000
_FC = {}
def font(fs):
    k = round(fs / _r)
    if k not in _FC: _FC[k] = ImageFont.truetype(FONT, k)
    return _FC[k]
def wid(s, fs=100): return font(fs).getlength(s)
def ts(x):
    x = max(0.0, x); return '%d:%02d:%05.2f' % (int(x // 3600), int(x % 3600 // 60), x % 60)
def bgr(r, g, b): return r'\c&H00%02X%02X%02X&' % (b, g, r)

BONE = bgr(236, 224, 196); LEAF = bgr(110, 200, 80); GOLD = bgr(255, 200, 51); AMBER = bgr(255, 184, 80)
CRUST = bgr(232, 168, 92); WOOD = bgr(205, 140, 84); STONE = bgr(196, 200, 212); TOWER = bgr(196, 156, 255)
TEAL = bgr(70, 200, 235); CABBAGE = bgr(150, 225, 90); WH = r'\c&H00FFFFFF&'
# phrases (word index ranges, inclusive) and per-word display text where it differs from the voice
PH = [(0, 1), (2, 3), (4, 6), (7, 7), (8, 9), (10, 12), (13, 15), (16, 18), (19, 20), (21, 22), (23, 25), (26, 28),
      (29, 31), (32, 33), (34, 34), (35, 37), (38, 40), (41, 43), (44, 50), (51, 53), (54, 56), (57, 58),
      (59, 61), (62, 63), (64, 67), (68, 70), (71, 72), (73, 74), (75, 76), (77, 79), (80, 82), (83, 85), (86, 89),
      (90, 91), (92, 93), (94, 97), (98, 99), (100, 102), (103, 106), (107, 108), (109, 112), (113, 114),
      (115, 117), (118, 120), (121, 124), (125, 126), (127, 129), (130, 131), (132, 134), (135, 136),
      (137, 140), (141, 142), (143, 144), (145, 146), (147, 148), (149, 149), (150, 153), (154, 156), (157, 158),
      (159, 161), (162, 163), (164, 167), (168, 169), (170, 171), (172, 174), (175, 177), (178, 179), (180, 182), (183, 185)]
DISP = {44: '14,380', 45: '', 46: '', 47: '', 48: '', 109: '500', 110: '', 115: '300', 116: ''}
COLOR = {11: BONE, 12: BONE, 26: LEAF, 36: GOLD, 37: GOLD, 40: AMBER, 44: GOLD, 61: GOLD, 82: GOLD, 87: CRUST, 89: CRUST,
         99: WOOD, 115: GOLD, 122: STONE, 123: STONE, 124: STONE, 135: AMBER, 136: AMBER, 140: TOWER, 153: GOLD,
         169: TEAL, 171: WOOD, 173: CABBAGE, 174: CABBAGE, 181: GOLD, 182: GOLD}
SIG = {57: 'slam', 109: 'army', 149: 'knock', 180: 'name'}

hdr = """[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 2
ScaledBorderAndShadow: yes

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Cap,Poppins ExtraBold,100,&H00FFFFFF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,0,0,1,8,3,5,40,40,0,1
Style: Glow,Poppins ExtraBold,190,&H00FFFFFF,&H00FFFFFF,&H0033C8FF,&H00000000,0,0,0,0,100,100,4,0,1,10,0,5,20,20,0,1
Style: Shape,Arial,20,&H00FFFFFF,&H00FFFFFF,&H00FFFFFF,&H00000000,0,0,0,0,100,100,0,0,1,2,0,7,0,0,0,1
Style: Title,Poppins ExtraBold,104,&H00FFFFFF,&H00FFFFFF,&H00000000,&H78000000,1,0,0,0,100,100,0,0,1,9,4,5,40,40,0,1
Style: Hud,Poppins ExtraBold,54,&H00FFFFFF,&H00FFFFFF,&H00000000,&H00000000,0,0,0,0,100,100,1,0,1,4,0,4,0,0,0,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
ev = []
def add(layer, a, b, style, txt): ev.append('Dialogue: %d,%s,%s,%s,,0,0,0,,%s' % (layer, ts(a), ts(b), style, txt))
POP = r'\fscx90\fscy90\t(0,80,\fscx100\fscy100)'
def circle(d):
    r = d / 2
    return 'm 0 %g b 0 %g %g 0 %g 0 b %g 0 %g %g %g %g b %g %g %g %g %g %g b %g %g 0 %g 0 %g' % (r, r * 0.45, r * 0.45, r, r * 1.55, d, r * 0.45, d, r, d, r * 1.55, r * 1.55, d, r, d, r * 0.45, d, d * 0.775, r)
def rrect(w, h, r):
    return ('m %d 0 l %d 0 b %d 0 %d 0 %d %d l %d %d b %d %d %d %d %d %d l %d %d b 0 %d 0 %d 0 %d l 0 %d b 0 0 0 0 %d 0'
            % (r, w - r, w, w, w, r, w, h - r, w, h, w, h, w - r, h, r, h, h, h, h - r, r, r))
def clean(s): return s.upper().replace('’', "'").replace('“', '"').replace('”', '"')
def disp(k): return DISP.get(k, clean(W[k][0]))
def plain(a, b): return ' '.join(x for x in (disp(k) for k in range(a, b + 1)) if x)
def coloured(a, b):
    out = []
    for k in range(a, b + 1):
        w = disp(k)
        if not w: continue
        out.append('{%s}%s{%s}' % (COLOR[k], w, WH) if k in COLOR else w)
    return ' '.join(out)

starts = [W[a][1] for a, b in PH]
for n, (a, b) in enumerate(PH):
    t0 = starts[n]; nxt = starts[n + 1] if n + 1 < len(PH) else END
    t1 = min(nxt, W[b][2] + 0.45) if n + 1 < len(PH) else END
    y = YO.get(shot_at((t0 + t1) / 2), Y)
    kind = SIG.get(a); txt = plain(a, b)
    if kind is None:
        fs = '' if wid(txt) <= 960 else r'\fs%d' % int(100 * 960 / wid(txt))
        add(0, t0, t1, 'Cap', r'{\pos(540,%d)%s%s}' % (y, fs, POP) + coloured(a, b))
    elif kind == 'slam':     # level 3: SLAMMED and SHUT. slide in from both sides and slam together with the gate
        slam = 17.42; fs = 128; e = nxt
        wa, wb, sp = wid('SLAMMED', fs), wid('SHUT.', fs), wid(' ', fs)
        tot = wa + sp + wb; xa = 540 - tot / 2 + wa / 2; xb = 540 + tot / 2 - wb / 2
        add(0, t0 - 0.02, slam, 'Cap', r'{\fs%d\move(%d,%d,%d,%d)}SLAMMED' % (fs, xa - 260, y, xa, y))
        add(0, t0 + 0.02, slam, 'Cap', r'{\fs%d\move(%d,%d,%d,%d)}SHUT.' % (fs, xb + 260, y, xb, y))
        for k in range(6):   # shake after the slam
            a_, b_ = slam + k * 0.035, slam + (k + 1) * 0.035; j = (6 - k) * 3 * (1 if k % 2 else -1)
            add(0, a_, b_, 'Cap', r'{\fs%d\pos(%d,%d)}SLAMMED SHUT.' % (fs, 540 + j, y + j // 2))
        add(0, slam + 0.21, e, 'Cap', r'{\fs%d\pos(540,%d)}SLAMMED SHUT.' % (fs, y))
        for k in range(10):   # dust puffs squeezed out of the seam
            ang = random.uniform(-math.pi, 0) if k % 2 else random.uniform(0, math.pi); L = random.uniform(60, 150); d = random.choice([14, 18, 24, 30])
            add(3, slam, slam + 0.45, 'Shape', r'{\an5\move(%d,%d,%d,%d)\1c&H00A8B8C8&\bord0\blur3\alpha&H40&\t(150,450,\alpha&HFF&)\p1}' % (540, y, 540 + L * math.cos(ang) * 1.8, y + L * math.sin(ang) * 0.5) + circle(d) + r'{\p0}')
    elif kind == 'army':     # level 3: 500 / SKELETON WARRIORS stomp in, bone white with a cold blue glow
        e = nxt; y5, yw = y - 150, y + 20
        fsw = 104
        while wid('SKELETON WARRIORS', fsw) > 1000: fsw -= 2
        for lay, extra in ((1, r'\3c&H00FFD8A0&\bord16\blur12\alpha&H60&'), (2, r'\3c&H00000000&\bord8')):
            add(lay, W[109][1], e, 'Cap', r'{\pos(540,%d)\fs230%s%s\fscx140\fscy140\t(0,90,\fscx100\fscy100)}500' % (y5, BONE, extra))
            add(lay, W[111][1], e, 'Cap', r'{\pos(540,%d)\fs%d%s%s\alpha&HFF&\t(0,1,\alpha&H00&)\clip(0,0,%d,1920)\fscx130\fscy130\t(0,90,\fscx100\fscy100)}SKELETON WARRIORS' % (yw, fsw, BONE, extra, 540 + 30))
            add(lay, W[112][1], e, 'Cap', r'{\pos(540,%d)\fs%d%s%s\clip(%d,0,1080,1920)\fscx130\fscy130\t(0,90,\fscx100\fscy100)}SKELETON WARRIORS' % (yw, fsw, BONE, extra, 540 + 30))
    elif kind == 'knock':    # level 3: KNOCKING. jolts on each knock of the tower door, dust falls off it
        e = nxt; fs = 150; col = TOWER
        knocks = [46.28, 46.65]
        segs = [W[149][1]] + [k for k in knocks if k > W[149][1] + 0.05] + [e]
        for i in range(len(segs) - 1):
            a_, b_ = segs[i], segs[i + 1]
            add(0, a_, b_, 'Cap', r'{\pos(540,%d)\fs%d%s\fscx125\fscy118\frz%d\t(0,110,\fscx100\fscy100\frz0)}KNOCKING.' % (y, fs, col, 3 if i % 2 == 0 else -3))
            for k in range(7):
                x = 540 + random.uniform(-330, 330); d = random.choice([8, 10, 12, 16])
                add(3, a_, a_ + 0.55, 'Shape', r'{\an5\move(%d,%d,%d,%d)\1c&H0090A0B4&\bord0\blur1\t(300,550,\alpha&HFF&)\p1}' % (x, y - 70, x + random.uniform(-15, 15), y + random.uniform(90, 160)) + circle(d) + r'{\p0}')
    elif kind == 'name':     # level 2: YOUR NAME in gold with one slow shine across it
        add(0, t0, t1, 'Cap', r'{\pos(540,%d)%s}' % (y, POP) + coloured(a, b))
        x0 = 540 - wid(txt) / 2; xa = x0 + wid('AND '); xb = xa + wid('YOUR NAME')
        add(1, W[181][1] + 0.1, t1, 'Cap', r'{\pos(540,%d)\bord0\shad0\c&H00D8F4FF&\clip(%d,0,%d,1920)\t(0,600,\clip(%d,0,%d,1920))}%s' % (y, xa - 40, xa, xb, xb + 40, txt))

# NOT reveal on the sign (shot 5): a ding of light around the painted NOT as the leaf blows off
tn = 8.30; cx, cy = 540, 1075
for k in range(12):
    ang = math.radians(random.choice([-1, 1]) * random.uniform(20, 160)); r0 = random.uniform(150, 200); L = random.uniform(70, 120)
    x1, y1 = cx + r0 * math.cos(ang) * 1.9, cy + r0 * math.sin(ang); x2, y2 = cx + (r0 + L) * math.cos(ang) * 1.9, cy + (r0 + L) * math.sin(ang)
    if not (20 < x1 < 1060): continue
    add(3, tn, tn + 0.32, 'Shape', r'{\an7\pos(0,0)\1c&H00FFFFFF&\3c&H0066E0FF&\bord3\blur2\t(140,320,\alpha&HFF&)\p1}m %d %d l %d %d l %d %d l %d %d{\p0}' % (x1, y1, x2, y2, x2 + 4, y2 + 4, x1 + 4, y1 + 4))

# ---------- game HUD (top-left) ----------
HX, HY0, HDY = 34, 172, 90
HUD_END = 50.19
def panel(t0, t1, row, txt, accent, w=None, slide=True):
    y = HY0 + row * HDY; w = w or int(wid(txt, 54) + 64); h = 74
    def mv(dx, dy):
        return (r'\move(%d,%d,%d,%d,0,180)' % (HX - w - 40 + dx, y + dy, HX + dx, y + dy)) if slide else (r'\pos(%d,%d)' % (HX + dx, y + dy))
    add(5, t0, t1, 'Shape', r'{\an7%s\1c&H00140E0A&\1a&H50&\bord3\3c&H00000000&\3a&H70&\p1}%s{\p0}' % (mv(0, 0), rrect(w, h, 16)))
    add(6, t0, t1, 'Shape', r'{\an7%s%s\bord0\p1}%s{\p0}' % (mv(12, 8), accent, rrect(9, h - 16, 4)))
    return y, w
def hudtext(t0, t1, row, txt, slide=True, extra=''):
    y = HY0 + row * HDY + 37
    mv = r'\move(%d,%d,%d,%d,0,180)' % (HX + 30 - 700, y, HX + 30, y) if slide else r'\pos(%d,%d)' % (HX + 30, y)
    add(7, t0, t1, 'Hud', r'{\an4%s%s}%s' % (mv, extra, txt))
# title on frame 0, then the DAY 1 badge
add(8, 0, 2.3, 'Title', r'{\an5\pos(540,300)\fs230%s\fscx115\fscy115\t(0,120,\fscx100\fscy100)}DAY 1' % GOLD)
add(8, 0, 2.3, 'Title', r'{\an5\pos(540,470)\fs92}THE LAST CASTLE')
panel(2.3, END, 0, 'DAY 1', GOLD, slide=False); hudtext(2.3, END, 0, '{%s}DAY 1' % GOLD, slide=False)
# survivors count up with the narration (14.34-16.0), then hold
t0 = 14.34; panel(t0, HUD_END, 1, 'SURVIVORS 14,380', GOLD)
steps = 16
for i in range(steps):
    a_ = t0 + 0.2 + i * (1.5 / steps); b_ = a_ + 1.5 / steps; v = int(14380 * ((i + 1) / steps) ** 1.6)
    hudtext(a_, b_, 1, 'SURVIVORS {%s}%s' % (GOLD, format(v, ',')), slide=False)
hudtext(t0, t0 + 0.2, 1, 'SURVIVORS {%s}0' % GOLD)
hudtext(t0 + 1.7, HUD_END, 1, 'SURVIVORS {%s}14,380' % GOLD, slide=False, extra=r'\t(0,80,\fscx112\fscy112)\t(80,200,\fscx100\fscy100)')
# wall bar from the share line; pulses on "three hundred shares"
t0 = 23.36; y, w = panel(t0, HUD_END, 2, 'WALL 0/300 SHARES', STONE)
hudtext(t0, HUD_END, 2, 'WALL {%s}0/300{%s} SHARES' % (STONE, WH))
add(8, 35.56, 36.3, 'Shape', r'{\an7\pos(%d,%d)\1a&HFF&\bord5\3c&H0033C8FF&\blur3\t(0,350,\bord9)\t(350,740,\alpha&HFF&)\p1}%s{\p0}' % (HX, HY0 + 2 * HDY, rrect(int(wid('WALL 0/300 SHARES', 54) + 64), 74, 16)))
# bread: three loaves, then Pebble eats two
t0 = 25.16; panel(t0, HUD_END, 3, 'BREAD x3', CRUST)
hudtext(t0, 28.47, 3, 'BREAD {%s}x3' % CRUST)
hudtext(28.47, HUD_END, 3, 'BREAD {%s}x1' % CRUST, slide=False, extra=r'\t(0,80,\fscx112\fscy112)\t(80,200,\fscx100\fscy100)')
add(8, 28.47, 29.3, 'Hud', r'{\an4\move(%d,%d,%d,%d)%s\fs62\t(400,830,\alpha&HFF&)}-2' % (HX + 290, HY0 + 3 * HDY + 37, HX + 290, HY0 + 3 * HDY - 16, CRUST))
# tonight
t0 = 34.8; panel(t0, HUD_END, 4, 'TONIGHT: 500 SKELETONS', BONE)
hudtext(t0, HUD_END, 4, 'TONIGHT: {%s}500 SKELETONS' % BONE)

open(f'{O}/castle.ass', 'w').write(hdr + '\n'.join(ev) + '\n')
nl = sum(1 for a, b in PH if any(k in COLOR for k in range(a, b + 1)))
print(len(PH), 'phrases,', nl, 'with a coloured key word,', len(ev), 'events')

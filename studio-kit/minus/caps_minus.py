"""Minus One Sword captions to the 12-04 caption rule (Claude, 12-08).
Level 1: plain phrases (Poppins ExtraBold 100, white, black outline) on the caption line y 1300 with a small pop-in.
Level 2: one key word in a scene colour on about 1 line in 3 (gold, tag blue, tag purple, biscuit sand, star gold, steel,
         warm, storm grey; no generic red), a few with one gentle whole-word motion (FALLEN STAR drifts, TURNED turns).
Level 3: four signature moments that act out the picture: SNAPPED breaks in half, BREAKING. shatters into falling gold,
         LUCKY HIT. lands big with a gold glow, BEFORE NUMBER ONE. rises like the sun beside the glowing sword.
Per-shot caption line moves to 1530 (or 1000) where a face or a tag sits on y 1300.
Writes out/minus2.ass for burning onto out/minus-notext.mp4.   python3 caps_minus.py"""
import json, math, random
from PIL import ImageFont
random.seed(8)
D = '/tmp/claude-0/tv/minus'; PK = f'{D}/v1/pkg/minus'; O = f'{D}/out'
END = 2966 / 30
FONT = '/root/.fonts/Poppins-ExtraBold.ttf'
W = json.load(open(f'{PK}/word-timings.json'))['words']
toks = open(f'{PK}/script.txt').read().replace('\n', ' ').split()
assert len(toks) == len(W)
SHOTS = [(int(a), float(b), float(c)) for a, b, c in (l.split() for l in open(f'{D}/times.txt') if l.strip())]
def shot_at(t):
    for n, a, b in SHOTS:
        if a <= t < b: return n
    return SHOTS[-1][0]
Y = 1300
YO = {11: 1530, 13: 1050, 18: 1110, 19: 1530, 21: 1530, 30: 280, 46: 1530, 47: 1480}
_r = sum(ImageFont.truetype(FONT, 1000).getmetrics()) / 1000
_FC = {}
def font(fs):
    k = round(fs / _r)
    if k not in _FC: _FC[k] = ImageFont.truetype(FONT, k)
    return _FC[k]
def wid(s, fs=100): return font(fs).getlength(s)
def ts(x):
    x = max(0.0, x); return '%d:%02d:%05.2f' % (int(x // 3600), int(x % 3600 // 60), x % 60)

GOLD = r'\c&H0033C8FF&'; BLUE = r'\c&H00FF9A4A&'; PURPLE = r'\c&H00FF7ABF&'; SAND = r'\c&H0087C3E6&'
STAR = r'\c&H00A8EEFF&'; STEEL = r'\c&H00E8DCCF&'; WARM = r"\c&H005AAAFF&"; STORM = r'\c&H00DCBEAA&'; WH = r'\c&H00FFFFFF&'
COLOR = {12: GOLD, 26: GOLD, 27: GOLD, 73: BLUE, 74: BLUE, 122: PURPLE, 123: PURPLE, 135: SAND, 162: STAR, 163: STAR,
         251: STEEL, 252: STEEL, 262: GOLD, 273: WARM, 312: STORM, 313: STORM, 314: STORM}
SOLO = [[84, 85], [206], [229, 230], [285, 286, 287], [262], [161, 162, 163]]   # signature words and moving key words get their own phrase
SIG = {84: 'snapped', 206: 'breaking', 229: 'lucky', 285: 'before', 262: 'turned', 161: 'star'}
solo_start = {g[0]: g for g in SOLO}; solo_any = {i for g in SOLO for i in g}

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

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
ev = []
def add(layer, a, b, style, txt): ev.append('Dialogue: %d,%s,%s,%s,,0,0,0,,%s' % (layer, ts(a), ts(b), style, txt))
POP = r'\fscx90\fscy90\t(0,80,\fscx100\fscy100)'
def circle(d):
    r = d / 2
    return 'm 0 %g b 0 %g %g 0 %g 0 b %g 0 %g %g %g %g b %g %g %g %g %g %g b %g %g 0 %g 0 %g' % (r, r * 0.45, r * 0.45, r, r * 1.55, d, r * 0.45, d, r, d, r * 1.55, r * 1.55, d, r, d, r * 0.45, d, d * 0.775, r)
def clean(s): return s.upper().replace('’', "'").replace('“', '"').replace('”', '"')

# ---------- phrases: each clause split into balanced pieces of up to 4 words ----------
import math as _m
clauses, cur, i = [], [], 0
while i < len(toks):
    if i in solo_start:
        if cur: clauses.append(cur); cur = []
        g = solo_start[i]; clauses.append(('solo', g)); i = g[-1] + 1; continue
    if cur and W[i][1] - W[cur[-1]][2] > 0.45: clauses.append(cur); cur = []
    cur.append(i)
    if toks[i][-1] in '.,!?:;"”': clauses.append(cur); cur = []
    i += 1
if cur: clauses.append(cur)
chunks = []
for c in clauses:
    if isinstance(c, tuple): chunks.append(c[1]); continue
    n = len(c); w = wid(clean(' '.join(toks[k] for k in c)))
    k = max(_m.ceil(n / 4), _m.ceil(w / 880), 1)
    base, extra = divmod(n, k); p = 0
    for j in range(k):
        L = base + (1 if j < extra else 0); chunks.append(c[p:p + L]); p += L
starts = [W[c[0]][1] for c in chunks]
starts[[n for n, c in enumerate(chunks) if c[0] == 86][0]] = 27.38   # "IN HALF." waits for the two halves to fall away

def line_text(ch):
    out = []
    for k in ch:
        w = clean(toks[k])
        out.append('{%s}%s{%s}' % (COLOR[k], w, WH) if k in COLOR else w)
    return ' '.join(out)

for n, ch in enumerate(chunks):
    t0 = starts[n]; nxt = starts[n + 1] if n + 1 < len(chunks) else END
    t1 = min(nxt, W[ch[-1]][2] + 0.45) if n + 1 < len(chunks) else END
    y = YO.get(shot_at((t0 + t1) / 2), Y)
    kind = SIG.get(ch[0])
    plain = clean(' '.join(toks[k] for k in ch))
    if kind is None:
        fs = '' if wid(plain) <= 960 else r'\fs%d' % int(100 * 960 / wid(plain))
        add(0, t0, t1, 'Cap', r'{\pos(540,%d)%s%s}' % (y, fs, POP) + line_text(ch))
    elif kind == 'star':      # level 2: FALLEN STAR, in star gold, drifting down a little like it is still falling
        add(0, t0, t1, 'Cap', r'{\pos(540,%d)%s}A {%s\alpha&HFF&}FALLEN STAR,' % (y, POP, STAR))
        f = font(100); x0 = 540 - wid('A FALLEN STAR,') / 2; xs = x0 + wid('A ') + wid('FALLEN STAR,') / 2
        add(1, t0 + 0.08, t1, 'Cap', r'{\move(%d,%d,%d,%d)%s\fad(80,0)}FALLEN STAR,' % (xs, y - 22, xs, y + 6, STAR))
    elif kind == 'turned':    # level 2: TURNED turns to face us, like every tag in the arena
        add(0, t0, t1, 'Cap', r'{\pos(540,%d)%s\fry80\t(0,280,\fry0)}%s' % (y, GOLD, plain))
    elif kind == 'snapped':   # level 3: the word breaks in half like the blue blade, then the halves fall away
        sp = 26.98; e = 27.38; fs = 150; t85 = W[85][1]
        wH = wid('HIS ', 100); wN = wid('SNAPPED', fs); x0 = 540 - (wH + wN) / 2
        add(0, t0, e, 'Cap', r'{\pos(%d,%d)%s}HIS' % (x0 + wid('HIS', 100) / 2, y, POP))
        sx = x0 + wH + wN / 2
        add(0, t85, sp, 'Cap', r'{\pos(%d,%d)\fs%d%s%s}SNAPPED' % (sx, y, fs, BLUE, POP))
        wS, wP = wid('SNAP', fs), wid('PED', fs); tot = wS + wP
        xl = sx - tot / 2 + wS / 2; xr = sx + tot / 2 - wP / 2; bx = sx - tot / 2 + wS
        add(1, sp, e, 'Cap', r'{\an5\fs%d%s\move(%d,%d,%d,%d)\org(%d,%d)\t(\frz13)\t(220,400,\alpha&HFF&)}SNAP' % (fs, BLUE, xl, y, xl - 55, y + 120, bx, y + 30))
        add(1, sp, e, 'Cap', r'{\an5\fs%d%s\move(%d,%d,%d,%d)\org(%d,%d)\t(\frz-17)\t(220,400,\alpha&HFF&)}PED' % (fs, BLUE, xr, y, xr + 60, y + 150, bx, y + 30))
        for k in range(7):
            a = sp + random.random() * 0.05; ang = random.uniform(-2.6, -0.5); L = random.uniform(50, 110)
            add(3, a, a + 0.28, 'Shape', r'{\an5\move(%d,%d,%d,%d)\1c&H00FFF2DC&\3c&H00FF9A4A&\bord2\blur1\t(120,280,\alpha&HFF&)\p1}' % (bx, y, bx + L * math.cos(ang), y + L * math.sin(ang)) + circle(random.choice([8, 10, 12])) + r'{\p0}')
    elif kind == 'breaking':  # level 3: the gold word shatters and its pieces rain down, like the star blade
        sp = 62.93; e = min(nxt, 63.62)
        add(1, t0, sp, 'Cap', r'{\pos(540,%d)%s\3c&H0033C8FF&\bord14\blur10\alpha&H90&}BREAKING.' % (y, GOLD))
        add(2, t0, sp, 'Cap', r'{\pos(540,%d)%s%s}BREAKING.' % (y, GOLD, POP))
        f = font(100); tw = f.getlength('BREAKING.')
        for idx, c in enumerate('BREAKING.'):
            x = 540 - tw / 2 + f.getlength('BREAKING.'[:idx]) + f.getlength(c) / 2
            dx = (x - 540) * 0.45 + random.uniform(-25, 25); up = random.uniform(18, 40); dn = random.uniform(190, 270)
            rz = random.choice([-1, 1]) * random.uniform(35, 150); m = sp + 0.11
            add(2, sp, m, 'Cap', r'{\an5%s\move(%d,%d,%d,%d)}%s' % (GOLD, x, y, x + dx * 0.3, y - up, c))
            add(2, m, e, 'Cap', r'{\an5%s\move(%d,%d,%d,%d)\t(\frz%d)\t(%d,%d,\alpha&HFF&)}%s' % (GOLD, x + dx * 0.3, y - up, x + dx, y + dn, rz, int((e - m) * 600), int((e - m) * 1000), c))
        for k in range(9):
            x = 540 + random.uniform(-260, 260); s = random.uniform(10, 18)
            add(3, sp, e, 'Shape', r'{\an5\move(%d,%d,%d,%d)\1c&H0033C8FF&\3c&H0000407A&\bord1\t(\frz%d)\t(%d,%d,\alpha&HFF&)\p1}m 0 0 l %d %d l %d %d' % (x, y, x + random.uniform(-90, 90), y + random.uniform(200, 290), random.choice([-1, 1]) * random.randint(90, 260), int((e - sp) * 600), int((e - sp) * 1000), s, s * 0.4, s * 0.3, s * 1.2))
    elif kind == 'lucky':     # level 3: the stick-it line lands big on the caption line, soft gold glow
        e = min(nxt, 71.5); yy = 1330
        for lay, extra in ((1, r'\3c&H0033C8FF&\blur12\bord16\fs200'), (2, r'\bord0\fs200')):
            add(lay, t0, e, 'Glow', r'{\pos(540,%d)%s\fscx70\fscy70\t(0,120,\fscx106\fscy106)\t(120,240,\fscx100\fscy100)\t(240,1200,\fscx104\fscy104)\fad(30,120)}LUCKY\NHIT.' % (yy, extra))
    elif kind == 'before':    # level 3: rises like the sun in the sky beside the glowing sword, rays, a shine sweep and sparks
        e = min(nxt, 90.45); cx, cy = 752, 800; fs = 115
        while wid('NUMBER ONE.', fs) > 590: fs -= 3
        def rays(nr, L, w):
            out = []
            for k in range(nr):
                a = 2 * math.pi * k / nr; ca, sa = math.cos(a), math.sin(a); px, py = -sa, ca
                out.append('m %d %d l %d %d l %d %d' % (L + w * px, L + w * py, L - w * px, L - w * py, L + L * ca, L + L * sa))
            return ' '.join(out)
        add(0, t0, e, 'Shape', r'{\an5\pos(%d,%d)\org(%d,%d)\clip(436,612,1080,1010)\1c&H0060D0FF&\bord0\blur12\alpha&HFF&\t(0,260,\alpha&H88&)\fscx50\fscy50\t(0,1200,\fscx100\fscy100\frz16)\fad(0,250)\p1}' % (cx, cy, cx, cy) + rays(14, 340, 22) + r'{\p0}')
        for lay, extra in ((1, r'\3c&H0033C8FF&\blur13\bord15\fs%d' % fs), (2, r'\bord0\fs%d' % fs)):
            add(lay, t0, e, 'Glow', r'{%s\move(%d,%d,%d,%d,0,320)\fscx75\fscy75\t(0,180,\fscx106\fscy106)\t(180,320,\fscx100\fscy100)\fad(60,150)}BEFORE\NNUMBER ONE.' % (extra, cx, cy + 90, cx, cy))
        add(3, t0, e, 'Glow', r'{\fs%d\bord0\c&H00C8F4FF&\move(%d,%d,%d,%d,0,320)\fscx75\fscy75\t(0,180,\fscx106\fscy106)\t(180,320,\fscx100\fscy100)\clip(440,640,480,960)\t(380,820,\clip(1030,640,1070,960))\fad(60,150)}BEFORE\NNUMBER ONE.' % (fs, cx, cy + 90, cx, cy))
        for k in range(18):
            a = t0 + 0.08 + random.random() * 0.5; x = cx + random.randint(-280, 280); d = random.choice([8, 10, 14, 18])
            x = max(450, min(1060, x))
            add(3, a, a + 0.7, 'Shape', r'{\an5\move(%d,%d,%d,%d)\1c&H00A0E8FF&\3c&H00FFFFFF&\bord1\blur1\t(350,700,\alpha&HFF&)\p1}' % (x, cy + random.randint(-40, 120), x + random.randint(-20, 20), cy - random.randint(120, 200)) + circle(d) + r'{\p0}')

# brag title on frame 0 (unchanged)
add(3, 0, 2.5, 'Title', r'{\an5\pos(540,300)\fscx84\fscy84}MY MINUS ONE SWORD\NBROKE THEM {\c&H33C8FF&}ALL.')
open(f'{O}/minus2.ass', 'w').write(hdr + '\n'.join(ev) + '\n')
nl = sum(1 for c in chunks if any(k in COLOR for k in c))
print(len(chunks), 'phrases,', nl, 'with a coloured key word,', len(ev), 'events')
for c, s in zip(chunks, starts): print('%.2f %d %s' % (s, YO.get(shot_at(s), Y), clean(' '.join(toks[k] for k in c))))

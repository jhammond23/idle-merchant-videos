"""cine_castle.py: cinematic finishing pass for DAY 1: THE LAST CASTLE (Claude, 12-08; from cine_minus.py).
Per-shot film grade (split-tone, filmic shoulder, lifted teal blacks), halation bloom, anamorphic streaks,
sun glow / light leaks, depth particles (dust motes, embers, sparks, wind), impact frames (punch-in zoom,
white flash, chromatic split), whip smears on fast cuts, oval vignette, film grain.
  python3 cine.py test t1 t2 ...   -> out/look/look.jpg contact sheet
  python3 cine.py full             -> out/snail-cine.mp4 (needs out/snail.ass + out/mix_n.wav from fin.py)
"""
import sys, os, re, subprocess, numpy as np, cv2
D = '/tmp/claude-0/tv/castle'; O = f'{D}/out'
W, H, FPS = 1080, 1920, 30
END = [float(l.split()[2]) for l in open(f'{D}/times.txt') if l.strip()][-1]

src = ''.join(open(f'{D}/studio/ShotLib_C{p}.luau').read() for p in '12')
SHOTS = sorted((float(m.group(2)), int(m.group(1)), m.group(4)) for m in re.finditer(r'L\[(\d+)\] = \{t0 = ([\d.]+), t1 = ([\d.]+), light = "(\w+)"', src))
LOOKOVR = {}
SHOTS = [(a, n, LOOKOVR.get(n, l)) for a, n, l in SHOTS]
T0 = np.array([s[0] for s in SHOTS])

LOOKS = {
 'golden':     dict(sh=(0.86, 1.00, 1.10), hi=(1.12, 1.00, 0.82), sat=1.00, con=1.15, lift=(0.020, 0.050, 0.070), bloom=0.38, hal=(1.0, 0.70, 0.42), streak=0.30, sc=(1.0, 0.75, 0.45), glow=0.36, gc=(1.0, 0.70, 0.36), parts='dust'),
 'day':        dict(sh=(0.92, 1.00, 1.08), hi=(1.03, 1.01, 0.99), sat=1.06, con=1.12, lift=(0.020, 0.040, 0.070), bloom=0.34, hal=(0.8, 0.9, 1.0), streak=0.25, sc=(0.7, 0.85, 1.0), glow=0.16, gc=(0.85, 0.92, 1.0), parts='snow'),
 'dawn':       dict(sh=(0.90, 0.95, 1.10), hi=(1.12, 0.98, 0.88), sat=1.00, con=1.12, lift=(0.030, 0.035, 0.065), bloom=0.36, hal=(1.0, 0.7, 0.6), streak=0.25, sc=(1.0, 0.75, 0.7), glow=0.32, gc=(1.0, 0.66, 0.58), parts='dust'),
 'sunset':     dict(sh=(0.84, 0.94, 1.14), hi=(1.16, 0.97, 0.76), sat=1.05, con=1.16, lift=(0.030, 0.030, 0.070), bloom=0.42, hal=(1.0, 0.6, 0.35), streak=0.35, sc=(1.0, 0.65, 0.35), glow=0.42, gc=(1.0, 0.52, 0.22), parts='ember_soft'),
 'dusk_in':    dict(sh=(0.90, 0.95, 1.10), hi=(1.14, 0.98, 0.80), sat=1.00, con=1.10, lift=(0.030, 0.030, 0.050), bloom=0.32, hal=(1.0, 0.65, 0.4), streak=0.20, sc=(1.0, 0.7, 0.4), glow=0.30, gc=(1.0, 0.6, 0.3), parts='dust', gain=1.45),
 'night_blue': dict(sh=(0.80, 0.94, 1.22), hi=(1.04, 1.00, 1.04), sat=1.00, con=1.14, lift=(0.015, 0.030, 0.065), bloom=0.55, hal=(0.5, 0.7, 1.0), streak=0.6, sc=(0.45, 0.65, 1.0), glow=0.10, gc=(0.4, 0.55, 1.0), parts='motes_cool'),
 'surge':      dict(sh=(0.78, 0.92, 1.25), hi=(1.10, 1.00, 0.96), sat=1.10, con=1.16, lift=(0.010, 0.030, 0.080), bloom=0.60, hal=(1.0, 0.55, 0.3), streak=0.75, sc=(0.4, 0.75, 1.0), glow=0.10, gc=(0.3, 0.5, 1.0), parts='ember'),
 'storm':      dict(sh=(0.92, 0.97, 1.05), hi=(1.00, 1.00, 1.02), sat=0.80, con=1.12, lift=(0.020, 0.030, 0.045), bloom=0.20, hal=(0.8, 0.85, 1.0), streak=0.10, sc=(0.6, 0.75, 1.0), glow=0.0, gc=(1, 1, 1), parts='wind'),
}
LOOKS['sunrise_gold'] = dict(LOOKS['sunset'], glow=0.18)
# the castle is already orange in camera: a cooler, lighter sunset grade so it doesn't burn out
LOOKS['sunset'] = dict(LOOKS['sunset'], sh=(0.86, 0.97, 1.12), hi=(1.05, 0.99, 0.90), sat=0.97, bloom=0.30, streak=0.22, glow=0.16)
OVR = {n: dict(parts='dust') for n in (1, 2, 3, 4, 5, 6)}
OVR.update({n: dict(parts='spark') for n in (15, 21, 31)})
IMPACTS = [(3.84, 0.3, False), (7.0, 0.5, False), (17.42, 0.9, True), (32.2, 0.4, False), (33.24, 0.5, False),
           (45.75, 0.35, False), (46.2, 0.4, False), (46.65, 0.5, False), (53.5, 0.45, False)]
WHIPS = [20.25]

def shot_at(t):
    i = int(np.searchsorted(T0, t + 1e-6) - 1); i = max(0, i)
    n = SHOTS[i][1]; look = dict(LOOKS[SHOTS[i][2]]); look.update(OVR.get(n, {})); return n, look

# ---------- precomputed fields ----------
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
r2 = ((xx - W / 2) / (W * 0.62)) ** 2 + ((yy - H * 0.47) / (H * 0.60)) ** 2
VIG = (1 - 0.34 * np.clip(r2, 0, 1.6) ** 1.25).astype(np.float32)
gy_ = yy / H
VIG *= 1 - 0.22 * np.clip((0.16 - gy_) / 0.16, 0, 1) ** 1.6 - 0.26 * np.clip((gy_ - 0.80) / 0.20, 0, 1) ** 1.6
VIG = VIG[..., None]
hue = np.arange(360, dtype=np.float32)
def bump(c, w): d = np.minimum(np.abs(hue - c), 360 - np.abs(hue - c)); return np.exp(-(d / w) ** 2)
# orange/skin up, blues/cyans/purples/greens down: the blockbuster orange-teal palette
SATLUT = (1 + 0.12 * bump(28, 22) + 0.10 * bump(190, 22) - 0.04 * bump(215, 30) - 0.20 * bump(270, 30) - 0.18 * bump(120, 30)).astype(np.float32)
rng = np.random.default_rng(11)
GRAIN = [cv2.resize(rng.normal(0, 1, (H // 2, W // 2)).astype(np.float32), (W, H), interpolation=cv2.INTER_LINEAR) for _ in range(10)]
hy, hx = np.mgrid[0:H // 4, 0:W // 4].astype(np.float32)

def glowfield(t):
    # warm light leak from the upper-left/right, drifting slowly
    cx = (0.08 + 0.10 * np.sin(t * 0.21)) * (W / 4); cy = (0.06 + 0.04 * np.cos(t * 0.17)) * (H / 4)
    g1 = np.exp(-(((hx - cx) ** 2) / (2 * (W / 4 * 0.55) ** 2) + ((hy - cy) ** 2) / (2 * (H / 4 * 0.35) ** 2)))
    cx2 = (0.95 - 0.05 * np.sin(t * 0.13)) * (W / 4); cy2 = 0.02 * (H / 4)
    g2 = np.exp(-(((hx - cx2) ** 2) / (2 * (W / 4 * 0.25) ** 2) + ((hy - cy2) ** 2) / (2 * (H / 4 * 0.22) ** 2))) * 0.45
    return cv2.resize((g1 + g2).astype(np.float32), (W, H))[..., None]

# ---------- particles (drawn at half res, additive) ----------
PH, PW = H // 2, W // 2
SPR = {}
def sprite(r):
    r = max(1, int(r))
    if r not in SPR:
        a = np.arange(-2 * r, 2 * r + 1, dtype=np.float32); g = np.exp(-(a[None] ** 2 + a[:, None] ** 2) / (2 * (r * 0.6) ** 2)); SPR[r] = g
    return SPR[r]
PT = {}
def pset(kind, n, seed):
    if kind not in PT:
        g = np.random.default_rng(seed)
        PT[kind] = dict(x=g.uniform(0, PW, n), y=g.uniform(0, PH, n), z=g.uniform(0, 1, n) ** 2, ph=g.uniform(0, 6.28, n), v=g.uniform(0.5, 1.5, n))
    return PT[kind]
PCFG = {
 'dust':       dict(n=95, col=(1.0, 0.85, 0.6), vx=6, vy=-4, sway=8, amp=0.95, big=0.16),
 'motes_cool': dict(n=80, col=(0.6, 0.8, 1.0), vx=3, vy=-3, sway=6, amp=1.0, big=0.16),
 'ember_soft': dict(n=75, col=(1.0, 0.55, 0.2), vx=4, vy=-18, sway=10, amp=1.2, big=0.12),
 'ember':      dict(n=140, col=(1.0, 0.5, 0.15), vx=6, vy=-45, sway=14, amp=1.6, big=0.12),
 'spark':      dict(n=100, col=(1.0, 0.86, 0.45), vx=0, vy=-8, sway=5, amp=1.8, big=0.10, twinkle=True),
 'magic':      dict(n=120, col=(0.45, 0.8, 1.0), vx=0, vy=-28, sway=12, amp=1.6, big=0.10, twinkle=True),
 'snow':       dict(n=110, col=(0.95, 0.97, 1.0), vx=-5, vy=26, sway=12, amp=0.9, big=0.12),
 'wind':       dict(n=60, col=(1.0, 0.95, 0.85), vx=-300, vy=40, sway=0, amp=0.5, big=0.0, streak=True),
}
def particles(kind, t, tin):
    c = PCFG[kind]; P = pset(kind, c['n'], hash(kind) % 1000)
    cv = np.zeros((PH + 120, PW + 120), np.float32)
    x = (P['x'] + c['vx'] * P['v'] * t + c['sway'] * np.sin(t * 1.3 * P['v'] + P['ph'])) % PW
    y = (P['y'] + c['vy'] * P['v'] * t) % PH
    for i in range(c['n']):
        z = P['z'][i]
        big = z > 1 - c['big']
        r = 10 + 16 * z if big else 1.2 + 3.4 * z
        a = c['amp'] * (0.35 if big else 1.0) * (0.55 + 0.45 * np.sin(t * (7 if c.get('twinkle') else 2) * P['v'][i] + P['ph'][i])) ** (3 if c.get('twinkle') else 1)
        if c.get('streak'):
            L = int(18 + 40 * z); xi, yi = int(x[i]) + 60, int(y[i]) + 60
            cv[yi:yi + 1, xi:xi + L] += a * (0.4 + 0.6 * z); continue
        s = sprite(r); h = s.shape[0]; xi = int(x[i]) + 60 - h // 2; yi = int(y[i]) + 60 - h // 2
        if 0 <= xi and xi + h <= cv.shape[1] and 0 <= yi and yi + h <= cv.shape[0]:
            cv[yi:yi + h, xi:xi + h] += s * a
    cv = cv[60:60 + PH, 60:60 + PW]
    if c.get('streak'): cv = cv2.blur(cv, (9, 1))
    fade = min(1.0, tin / 0.25)
    return cv2.resize(cv, (W, H))[..., None] * np.array(c['col'], np.float32) * fade

RAYSRC = {'sunrise_gold': 'auto', 'golden': 'glow', 'day': 'glow', 'dawn': 'glow', 'sunset': 'glow', 'dusk_in': 'glow', 'night_blue': 'auto', 'surge': 'auto', 'storm': None}
RAYAMT = {'sunrise_gold': 0.5, 'golden': 0.35, 'day': 0.25, 'dawn': 0.35, 'sunset': 0.50, 'dusk_in': 0.35, 'night_blue': 0.45, 'surge': 0.55, 'storm': 0}
_ema = {'n': None, 'c': None}
def rays(sm, n, look_name, t):
    src = RAYSRC.get(look_name)
    if not src: return None
    h, w = sm.shape[:2]
    m = np.clip(lum(sm) - 0.62, 0, 1) * 2.6
    if src == 'glow':
        cx = (0.08 + 0.10 * np.sin(t * 0.21)) * w; cy = (0.02 + 0.04 * np.cos(t * 0.17)) * h
    else:
        tot = m.sum()
        if tot < 1.0: return None
        cx = float((m.sum(0) * np.arange(w)).sum() / tot); cy = float((m.sum(1) * np.arange(h)).sum() / tot)
        if _ema['n'] == n and _ema['c'] is not None: cx = 0.85 * _ema['c'][0] + 0.15 * cx; cy = 0.85 * _ema['c'][1] + 0.15 * cy
    _ema['n'] = n; _ema['c'] = (cx, cy)
    acc = np.zeros_like(m); wsum = 0
    for k in range(14):
        sc = 1 - 0.035 * k; wt = 0.92 ** k
        M = np.float32([[sc, 0, cx * (1 - sc)], [0, sc, cy * (1 - sc)]])
        acc += cv2.warpAffine(m, M, (w, h), flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_CONSTANT) * wt; wsum += wt
    return cv2.GaussianBlur(acc / wsum, (0, 0), 1.5)

def lum(x): return x[..., 0] * 0.2126 + x[..., 1] * 0.7152 + x[..., 2] * 0.0722

def process(frame, fi):
    t = fi / FPS
    n, lk = shot_at(t); tin = t - T0[[s[1] for s in SHOTS].index(n)]
    x = frame.astype(np.float32) / 255.0
    # impact punch-in (before grade)
    zoom = 1.0; flash = 0.0; ca = 0.0
    for ti, st, fl in IMPACTS:
        dt = t - ti
        if 0 <= dt < 0.6:
            zoom += 0.075 * st * np.exp(-dt / 0.13)
            if fl: flash = max(flash, 0.85 * st * np.exp(-dt / 0.045))
            ca = max(ca, 14 * st * np.exp(-dt / 0.10))
    shake = 0.0
    for ti, st_, fl in IMPACTS:
        dt = t - ti
        if 0 <= dt < 0.5: shake = max(shake, 26 * st_ * np.exp(-dt / 0.12))
    idx = [q[1] for q in SHOTS].index(n); dur = (SHOTS[idx + 1][0] if idx + 1 < len(SHOTS) else END) - T0[idx]
    kk = min(1.0, max(0.0, tin / dur)); life = 1.0 + 0.032 * kk * kk * (3 - 2 * kk)
    driftx = 5 * np.sin(t * 0.73 + n) + 2.5 * np.sin(t * 1.91 + 2 * n); drifty = 5 * np.cos(t * 0.61 + 3 * n) + 2.5 * np.sin(t * 1.53 + n)
    zoom = zoom * life
    if True:
        zoom = max(zoom, 1 + 2.2 * (shake + 8) / W)
        cw, ch = int(W / zoom), int(H / zoom)
        jx = int(shake * np.sin(fi * 2.7) + driftx); jy = int(shake * np.cos(fi * 3.9) + drifty)
        x0 = int(np.clip((W - cw) // 2 + jx, 0, W - cw)); y0 = int(np.clip((H - ch) // 2 + jy, 0, H - ch))
        x = cv2.resize(x[y0:y0 + ch, x0:x0 + cw], (W, H), interpolation=cv2.INTER_LINEAR)
    # whip smear around fast cuts
    for tc in WHIPS:
        d = abs(t - tc)
        if d < 3.5 / FPS:
            k = int(9 + 70 * (1 - d / (3.5 / FPS))) | 1
            x = cv2.blur(x, (k, 1))
    # grade
    x *= lk.get('gain', 1.0) * 1.07
    L = lum(x)[..., None]
    w = np.clip((L - 0.1) / 0.8, 0, 1); w = w * w * (3 - 2 * w)
    x *= np.array(lk['sh'], np.float32) * (1 - w) + np.array(lk['hi'], np.float32) * w
    L = lum(x)[..., None]
    x = L + (x - L) * lk['sat']
    hsv = cv2.cvtColor(np.clip(x, 0, 1), cv2.COLOR_RGB2HSV)
    hsv[..., 1] *= SATLUT[np.clip(hsv[..., 0].astype(np.int32), 0, 359)]
    x = cv2.cvtColor(hsv, cv2.COLOR_HSV2RGB)
    x = 0.45 + (x - 0.45) * lk['con']
    x = np.where(x > 0.78, 0.78 + 0.22 * np.tanh((x - 0.78) / 0.22), x)
    lift = np.array(lk['lift'], np.float32)
    x = lift + x * (1 - lift)
    x = np.clip(x + 0.35 * (x - cv2.GaussianBlur(x, (0, 0), 1.3)), 0, 1)
    # halation bloom + anamorphic streaks (quarter res)
    sm = cv2.resize(x, (W // 4, H // 4), interpolation=cv2.INTER_AREA)
    sl = lum(sm)
    hl = np.clip(sm - 0.60, 0, 1) * 2.2
    bl = cv2.GaussianBlur(hl, (0, 0), 12) * 0.7 + cv2.GaussianBlur(hl, (0, 0), 4) * 0.5
    st = np.clip(sl - 0.70, 0, 1)[..., None] * 4.0 * np.array(lk['sc'], np.float32)
    st = cv2.blur(cv2.blur(st, (101, 1)), (61, 3))
    add = bl * np.array(lk['hal'], np.float32) * lk['bloom'] + st * lk['streak']
    lname = SHOTS[[q[1] for q in SHOTS].index(n)][2]
    ry = rays(sm, n, lname, t)
    if ry is not None: add = add + ry[..., None] * np.array(lk['gc'] if lname != 'surge' else (0.55, 0.75, 1.0), np.float32) * RAYAMT[lname]
    mL = float(sl.mean()); adapt = float(np.clip(1.45 - 1.4 * mL, 0.35, 1.0))   # bright frames get less haze, keep contrast
    add = add * (0.55 + 0.45 * adapt)
    if lk['glow'] > 0:
        add_full = cv2.resize(add, (W, H), interpolation=cv2.INTER_LINEAR) + glowfield(t) * np.array(lk['gc'], np.float32) * lk['glow'] * adapt
    else:
        add_full = cv2.resize(add, (W, H), interpolation=cv2.INTER_LINEAR)
    add_full += particles(lk['parts'], t, tin)
    x = 1 - (1 - x) * (1 - np.clip(add_full, 0, 1))
    # impact flash + chromatic split
    if ca > 0.6:
        k = int(round(ca)); r = np.roll(x[..., 0], k, axis=1); b = np.roll(x[..., 2], -k, axis=1)
        x = np.stack([r, x[..., 1], b], -1)
    if flash > 0.01: x = x + (1 - x) * flash
    # vignette + grain
    x *= VIG
    L = lum(x)
    x += (GRAIN[fi % len(GRAIN)] * (0.009 + 0.016 * L * (1 - L)))[..., None]
    return (np.clip(x, 0, 1) * 255 + 0.5).astype(np.uint8)

def join():
    with open(f'{O}/list.txt', 'w') as f:
        for k in range(1, 33):
            f.write(f"file '{D}/shots/s{k:02d}.mp4'\n")
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'concat', '-safe', '0', '-i', f'{O}/list.txt', '-c', 'copy', f'{O}/joined.mp4'], check=True)

if __name__ == '__main__':
    mode = sys.argv[1]
    if not os.path.exists(f'{O}/joined.mp4'): join()
    if mode == 'test':
        os.makedirs(f'{O}/look', exist_ok=True); tiles = []
        for ts in sys.argv[2:]:
            t = float(ts); fi = int(round(t * FPS))
            raw = subprocess.run(['ffmpeg', '-v', 'error', '-ss', '%.4f' % (fi / FPS), '-i', f'{O}/joined.mp4', '-frames:v', '1', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-'], capture_output=True).stdout
            fr = np.frombuffer(raw, np.uint8).reshape(H, W, 3)
            a = cv2.resize(fr, (270, 480)); b = cv2.resize(process(fr, fi), (270, 480))
            tiles.append(np.concatenate([a, b], 1))
        rows = [np.concatenate(tiles[i:i + 3], 1) for i in range(0, len(tiles), 3)]
        wmax = max(r.shape[1] for r in rows); rows = [np.pad(r, ((0, 0), (0, wmax - r.shape[1]), (0, 0))) for r in rows]
        cv2.imwrite(f'{O}/look/look.jpg', cv2.cvtColor(np.concatenate(rows, 0), cv2.COLOR_RGB2BGR), [cv2.IMWRITE_JPEG_QUALITY, 85])
        print('ok')
    else:
        import time; t0 = time.time()
        dec = subprocess.Popen(['ffmpeg', '-v', 'error', '-i', f'{O}/joined.mp4', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-'], stdout=subprocess.PIPE)
        out = f'{O}/castle-cine.mp4' if mode == 'full' else f'{O}/castle-notext.mp4'
        if mode == 'notext':
            enc = subprocess.Popen(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{W}x{H}', '-r', str(FPS), '-i', '-',
                                    '-c:v', 'libx264', '-preset', 'medium', '-crf', '15', '-pix_fmt', 'yuv420p', out + '.tmp.mp4'], stdin=subprocess.PIPE)
        else:
          enc = subprocess.Popen(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{W}x{H}', '-r', str(FPS), '-i', '-',
                                '-i', f'{O}/mix_n.wav', '-filter_complex', f'[0:v]ass={O}/castle.ass:fontsdir=/root/.fonts[v]', '-map', '[v]', '-map', '1:a',
                                '-c:v', 'libx264', '-preset', 'medium', '-crf', '20', '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '192k', '-t', '%.3f' % END, out + '.tmp.mp4'], stdin=subprocess.PIPE)
        fi = 0; sz = W * H * 3
        while True:
            buf = dec.stdout.read(sz)
            if len(buf) < sz: break
            lastbuf = process(np.frombuffer(buf, np.uint8).reshape(H, W, 3), fi).tobytes(); enc.stdin.write(lastbuf); fi += 1
            if fi % 300 == 0: print(fi, round(time.time() - t0), flush=True)
        last = None
        dec2 = None
        while fi < int(round(END * FPS)):
            enc.stdin.write(lastbuf); fi += 1
        enc.stdin.close(); enc.wait(); os.replace(out + '.tmp.mp4', out)
        print('done', fi, 'frames', round(time.time() - t0), 's')

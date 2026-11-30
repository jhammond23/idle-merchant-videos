# carved scrollwork height maps for the chest panels (white = raised relief, black = recessed ground). python3 filigree.py
import math, random
from PIL import Image, ImageDraw, ImageFilter
OUT = '/tmp/claude-0/tv/skyknight/build/models/tex/'


def stroke(d, pts, w0, w1, fill=255):
    n = len(pts)
    for i in range(n - 1):
        t = i / max(1, n - 2); w = w0 + (w1 - w0) * t
        d.line([pts[i], pts[i + 1]], fill=fill, width=max(1, int(w)))
        r = w / 2; x, y = pts[i]; d.ellipse([x - r, y - r, x + r, y + r], fill=fill)


def scroll(d, cx, cy, r0, turns, a0, dirn, w0, w1, steps=140):
    """an inward curling spiral (C-scroll) ending in a little knob"""
    pts = []
    for i in range(steps + 1):
        t = i / steps; a = a0 + dirn * turns * 2 * math.pi * t; r = r0 * (1 - 0.82 * t)
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    stroke(d, pts, w0, w1)
    x, y = pts[-1]; k = w1 * 1.3; d.ellipse([x - k, y - k, x + k, y + k], fill=255)
    return pts


def leaf(d, x, y, ang, L, W):
    pts = []
    for i in range(21):
        t = i / 20; s = math.sin(math.pi * t) * W
        pts.append((t * L, s))
    for i in range(20, -1, -1):
        t = i / 20; s = math.sin(math.pi * t) * W * 0.35
        pts.append((t * L, -s))
    c, s_ = math.cos(ang), math.sin(ang)
    d.polygon([(x + px * c - py * s_, y + px * s_ + py * c) for px, py in pts], fill=255)


def curve(d, p0, p1, p2, w0, w1, steps=80):
    pts = []
    for i in range(steps + 1):
        t = i / steps
        pts.append(((1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t * t * p2[0], (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t * t * p2[1]))
    stroke(d, pts, w0, w1); return pts


def panel(W=1024, H=640, seed=1, name='filigree'):
    im = Image.new('L', (W, H), 0); d = ImageDraw.Draw(im)
    half = Image.new('L', (W // 2, H), 0); h = ImageDraw.Draw(half)
    cx, cy = W // 2, H // 2           # the centre (the right edge of the half)
    # main vine: from the rosette out to the left, splitting into two big C-scrolls (up and down)
    for sgn in (-1, 1):
        p = curve(h, (cx - 60, cy + sgn * 8), (cx - 170, cy + sgn * 120), (cx - 300, cy + sgn * 70), 26, 18)
        scroll(h, cx - 330, cy + sgn * 135, 95, 1.15, math.radians(-10 if sgn > 0 else 10) if False else (math.pi * 0.05 * -sgn), sgn, 18, 9)
        curve(h, (cx - 300, cy + sgn * 70), (cx - 420, cy + sgn * 10), (cx - 455, cy + sgn * 120), 16, 11)
        scroll(h, cx - 430, cy + sgn * 190, 70, 1.25, math.pi * (0.5 if sgn < 0 else -0.5) + 0.3 * sgn, -sgn, 12, 7)
        scroll(h, cx - 190, cy + sgn * 215, 60, 1.2, math.pi * (1.0), sgn, 12, 6)
        for k, (x, y, a) in enumerate(((cx - 120, cy + sgn * 70, -sgn * 0.9 + math.pi), (cx - 230, cy + sgn * 115, -sgn * 0.5 + math.pi), (cx - 260, cy + sgn * 40, sgn * 0.3 + math.pi),
                                       (cx - 400, cy + sgn * 55, sgn * 1.2 + math.pi), (cx - 470, cy + sgn * 40, -sgn * 1.4))):
            leaf(h, x, y, a, 70 - k * 4, 18)
    # stem across the middle
    stroke(h, [(cx - 470, cy), (cx - 60, cy)], 10, 14)
    # dots (beading)
    for i in range(8):
        x = cx - 90 - i * 48; r = 7
        h.ellipse([x - r, cy - 40 - r, x + r, cy - 40 + r], fill=255); h.ellipse([x - r, cy + 40 - r, x + r, cy + 40 + r], fill=255)
    im.paste(half, (0, 0)); im.paste(half.transpose(Image.FLIP_LEFT_RIGHT), (W // 2, 0))
    d = ImageDraw.Draw(im)
    # central rosette
    for k in range(12):
        a = 2 * math.pi * k / 12; leaf(d, cx, cy, a, 62, 16)
    d.ellipse([cx - 26, cy - 26, cx + 26, cy + 26], fill=255)
    # inner border bead + line
    m = 22; d.rectangle([m, m, W - m, H - m], outline=200, width=10)
    for x in range(m + 30, W - m - 20, 34):
        for y in (m + 26, H - m - 26): d.ellipse([x - 6, y - 6, x + 6, y + 6], fill=255)
    for y in range(m + 60, H - m - 40, 34):
        for x in (m + 26, W - m - 26): d.ellipse([x - 6, y - 6, x + 6, y + 6], fill=255)
    im = im.filter(ImageFilter.GaussianBlur(3.2))
    im.save(OUT + name + '.png')
    return im


def strip(W=2048, H=256, name='filigree_strip'):
    """a running scroll band for the mouldings / lid"""
    im = Image.new('L', (W, H), 0); d = ImageDraw.Draw(im)
    period = 256
    for i in range(W // period + 1):
        x0 = i * period
        sgn = 1 if i % 2 == 0 else -1
        curve(d, (x0, H / 2), (x0 + period / 2, H / 2 - sgn * 90), (x0 + period, H / 2), 14, 14)
        scroll(d, x0 + period * 0.5, H / 2 + sgn * 38, 52, 1.1, math.pi * (0.5 if sgn > 0 else -0.5), sgn, 10, 6)
        leaf(d, x0 + period * 0.25, H / 2 - sgn * 40, -sgn * 0.6, 50, 12)
    d.rectangle([0, 10, W, 22], fill=220); d.rectangle([0, H - 22, W, H - 10], fill=220)
    im = im.filter(ImageFilter.GaussianBlur(2.5)); im.save(OUT + name + '.png'); return im


if __name__ == '__main__':
    panel(); strip()
    a = Image.open(OUT + 'filigree.png').convert('RGB').resize((512, 320)); b = Image.open(OUT + 'filigree_strip.png').convert('RGB').resize((512, 64))
    W = Image.new('RGB', (512, 384)); W.paste(a, (0, 0)); W.paste(b, (0, 320)); W.save('/tmp/claude-0/tv/skyknight/build/work/fil_peek.jpg', quality=85)
    print('ok')

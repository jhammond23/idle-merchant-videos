# grade a clean still for the Kling source / openings: house look (bright daylight, strong colour), mean luma to a target, light sharpen
# python3 grade_still.py in.png out.png [target_luma=145] [sat=1.18]
import sys, numpy as np
from PIL import Image, ImageEnhance, ImageFilter
src, dst = sys.argv[1], sys.argv[2]
tgt = float(sys.argv[3]) if len(sys.argv) > 3 else 145.0; sat = float(sys.argv[4]) if len(sys.argv) > 4 else 1.18
im = Image.open(src).convert('RGB')
if im.size != (1080, 1920): im = im.resize((1080, 1920), Image.LANCZOS)
im = ImageEnhance.Color(im).enhance(sat)
a = np.asarray(im).astype(np.float32) / 255.0
def luma(x): return float((0.299 * x[..., 0] + 0.587 * x[..., 1] + 0.114 * x[..., 2]).mean() * 255)
lo, hi = 0.4, 2.5
for _ in range(30):                       # gamma search so the mean luma hits the target (highlights kept)
    g = (lo + hi) / 2; m = luma(a ** (1 / g))
    if m < tgt: lo = g
    else: hi = g
a = a ** (1 / ((lo + hi) / 2))
out = Image.fromarray((np.clip(a, 0, 1) * 255 + 0.5).astype(np.uint8))
out = out.filter(ImageFilter.UnsharpMask(radius=1.6, percent=60, threshold=2))
out.save(dst)
b = np.asarray(out).astype(np.float32)
print('graded', dst, 'luma', round(float((0.299 * b[..., 0] + 0.587 * b[..., 1] + 0.114 * b[..., 2]).mean()), 1), 'gamma', round((lo + hi) / 2, 3))

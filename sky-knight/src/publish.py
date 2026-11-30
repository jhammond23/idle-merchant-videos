# grade the raw finals into approve/ + contact sheet. python3 publish.py
import os, sys, subprocess
from PIL import Image, ImageDraw, ImageFont
B = '/tmp/claude-0/tv/skyknight/build'
NAMES = [('s01', '01-chest.png'), ('s01b', '01b-chest-open.png'), ('s01c', '01c-chest-close.png'), ('s02', '02-weapons.png'), ('s03', '03-giants.png'), ('s04', '04-kneel.png'),
         ('s05', '05-orb.png'), ('s05b', '05b-orb-burst.png'), ('s06', '06-wings.png'), ('s06b', '06b-wing-detail.png'), ('s07', '07-cast.png'), ('s08', '08-pinned.png')]
os.makedirs(B + '/approve', exist_ok=True)
done = []
for sid, nm in NAMES:
    raw = B + '/work/raw_%s.png' % sid
    if sid == 's02': raw = B + '/work/raw_s02_post.png'
    out = B + '/approve/' + nm
    if not os.path.exists(raw):
        if os.path.exists(out): done.append((nm, out)); print('kept', nm)
        else: print('missing', sid)
        continue
    if sid == 's02': Image.open(raw).convert('RGB').save(out, optimize=True)
    else: print(nm, subprocess.run(['python3', B + '/src/grade_still.py', raw, out, '150' if sid in ('s04', 's06', 's06b') else '145', '1.45'], capture_output=True, text=True).stdout.strip())
    done.append((nm, out))
# contact sheet: 5 x 2 tiles of 216x384, labels
tw, th = 216, 384
cols = 6; rows = (len(done) + cols - 1) // cols
sheet = Image.new('RGB', (cols * tw + (cols + 1) * 8, rows * (th + 26) + 8 + 40), (24, 26, 32))
d = ImageDraw.Draw(sheet)
f = ImageFont.truetype('/usr/share/fonts/truetype/google-fonts/Poppins-Bold.ttf', 18); f2 = ImageFont.truetype('/usr/share/fonts/truetype/google-fonts/Poppins-Medium.ttf', 13)
d.text((10, 8), 'MY SWORD WAS TOO BIG FOR THE CHEST: approval stills (phase A)', font=f, fill='white')
for i, (nm, p) in enumerate(done):
    im = Image.open(p).convert('RGB').resize((tw, th), Image.LANCZOS)
    x = 8 + (i % cols) * (tw + 8); y = 40 + (i // cols) * (th + 26)
    sheet.paste(im, (x, y)); d.text((x + 2, y + th + 3), nm, font=f2, fill=(255, 230, 150))
sheet.save(B + '/approve/sheet.jpg', quality=86, optimize=True)
print('sheet', os.path.getsize(B + '/approve/sheet.jpg') // 1024, 'KB', len(done), 'stills')

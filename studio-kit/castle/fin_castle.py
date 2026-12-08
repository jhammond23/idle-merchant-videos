"""DAY 1: THE LAST CASTLE sound (Claude, 12-08; from fin_minus.py).
Voice + music by mood (ducked under the voice) + SFX on the picture's events, -14 LUFS
(Jake's intro ding goes on the final master with tv/intro/add_intro.py).  Writes out/mix_n.wav.   python3 fin_castle.py"""
import os, sys, subprocess, numpy as np
from scipy.io import wavfile
from scipy.signal import butter, sosfilt
sys.path.insert(0, '/tmp/claude-0/tv/sfx2'); import sfx3
D = '/tmp/claude-0/tv/castle'; O = f'{D}/out'; os.makedirs(O, exist_ok=True)
PK = f'{D}/v1/pkg/castle'
S = '/tmp/claude-0/tv/sfx-bank/files'; M = '/mnt/project-files/story-music'; M2 = '/tmp/claude-0/tv/music-bank/tracks'
SR = 48000
END = [float(l.split()[2]) for l in open(f'{D}/times.txt') if l.strip()][-1]

def load(p):
    t = '/tmp/_glc.wav'; subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', p, '-ac', '2', '-ar', str(SR), '-c:a', 'pcm_f32le', t], check=True)
    a = wavfile.read(t)[1].astype(np.float64); os.remove(t); return a
db = lambda x: 10 ** (x / 20)
N = int(END * SR) + SR; mus = np.zeros((N, 2)); fx = np.zeros((N, 2))
def place(buf, clip, t, g, fade_in=0.0, fade_out=0.0, until=None, start=0.0):
    s = int(t * SR); c = clip[int(start * SR):].copy()
    while until is not None and len(c) < int((until - t) * SR):
        c = np.concatenate([c, clip])
    if until is not None: c = c[:max(0, int((until - t) * SR))]
    if fade_in: k = min(len(c), int(fade_in * SR)); c[:k] *= np.linspace(0, 1, k)[:, None]
    if fade_out: k = min(len(c), int(fade_out * SR)); c[-k:] *= np.linspace(1, 0, k)[:, None]
    e = min(N, s + len(c)); buf[s:e] += c[:e - s] * g
CACHE = {}
def F(name, t, g, **kw):
    if not os.path.exists(f'{S}/{name}'): print('MISSING', name); return
    if name not in CACHE: CACHE[name] = load(f'{S}/{name}')
    place(fx, CACHE[name], t, db(g), **kw)
boom = sfx3.boom(); boom = np.stack([boom, boom], 1) if boom.ndim == 1 else boom
def rattle(seed, dur, rate=34, amp=0.7):
    """dry bone rattle: a cloud of short woody clicks"""
    g = np.random.default_rng(seed); n = int(dur * SR); y = np.zeros(n)
    for _ in range(int(rate * dur)):
        p = int(g.uniform(0, 1) * (n - 2000)); f0 = g.uniform(900, 2600); L = int(0.018 * SR); tt = np.arange(L) / SR
        y[p:p + L] += np.sin(2 * np.pi * f0 * tt) * np.exp(-tt / 0.004) * g.uniform(0.3, 1.0)
    y = sosfilt(butter(2, [500, 6000], 'bandpass', fs=SR, output='sos'), y)
    e = np.minimum(1, np.arange(n) / (0.08 * SR)) * np.minimum(1, (n - np.arange(n)) / (0.2 * SR))
    y = y * e; y = y / (np.max(np.abs(y)) + 1e-9) * amp
    return np.stack([y, np.roll(y, 41)], 1)
def splash(seed):
    g = np.random.default_rng(seed); n = int(0.9 * SR)
    x = g.normal(0, 1, n); e = np.exp(-np.arange(n) / (0.16 * SR)) * np.minimum(1, np.arange(n) / (0.004 * SR))
    lo = sosfilt(butter(2, [300, 2500], 'bandpass', fs=SR, output='sos'), x * e)
    hi = sosfilt(butter(2, [2500, 9000], 'bandpass', fs=SR, output='sos'), x * np.exp(-np.arange(n) / (0.32 * SR)))
    y = lo * 0.9 + hi * 0.5; y = y / np.max(np.abs(y)) * 0.8
    return np.stack([y, np.roll(y, 37)], 1)
def munch(seed, k=4):
    g = np.random.default_rng(seed); n = int(0.11 * SR); out = []
    for _ in range(k):
        x = g.normal(0, 1, n) * np.exp(-np.arange(n) / (0.025 * SR))
        x = sosfilt(butter(2, [400, 3500], 'bandpass', fs=SR, output='sos'), x); out.append(x / np.max(np.abs(x)) * 0.6)
    return [np.stack([o, o], 1) for o in out]

# ---------- music by mood ----------
place(mus, load(f'{M2}/storybook-whimsy.mp3'), 0.0, db(-17), 0.05, 0.4, until=10.1)
place(mus, load(f'{M2}/underdog-quest.mp3'), 9.85, db(-16), 0.25, 0.25, until=32.42)
place(mus, load(f'{M}/music-2-tension.mp3'), 32.56, db(-14), 0.02, 0.08, until=38.98)          # army; a beat of silence before it
place(mus, load(f'{M2}/storybook-whimsy.mp3'), 40.6, db(-18), 0.05, 0.3, until=42.7, start=12.0)  # Pebble's bigger shell
place(mus, load(f'{M}/music-1-mystery.mp3'), 42.6, db(-15), 0.3, 0.4, until=47.4)
place(mus, load(f'{M2}/underdog-quest.mp3'), 47.25, db(-16), 0.3, 0.6, until=END, start=20.0)
# ---------- sfx ----------
F('fs_wind-gust-trees-2.flac', 0.0, -18, until=2.4, fade_out=0.4)
F('sk_reverberant-synth-bell.mp3', 0.0, -16, start=0.5, fade_in=0.02)                            # the bell still humming
place(fx, rattle(1, 2.6, 40, 0.5), 2.3, db(-12))
F('fs_rock-crack-fracture-1.mp3', 2.35, -10); F('fs_rock-crack-falling-rock-2.mp3', 3.05, -13)
place(fx, boom, 3.84, 0.35); F('sk_deep-bass-thump.mp3', 3.84, -8)                              # "skeleton army"
F('sk_reverberant-synth-bell.mp3', 7.0, -4); F('sk_bright-bell-chime.mp3', 7.02, -9); place(fx, boom, 7.0, 0.25)   # BONG
F('fs_wind-gust-heavy-1.mp3', 7.88, -10)
F('sk_glass-ding.mp3', 8.3, -9); F('sk_record-rewind-whoosh.mp3', 8.45, -12)                    # NOT
F('sk_whoosh-for-whip-zoom.mp3', 9.82, -12)
F('kn_metalPot2.wav', 12.3, -6); F('sk_cartoon-pop.mp3', 12.33, -14)                            # bucket slips
F('sk_popping-squeak.mp3', 13.05, -12)
F('sk_stadium-crowd-applause.mp3', 14.4, -13, until=16.6, fade_out=0.5)
for k, tp in enumerate(np.arange(16.5, 17.35, 0.11)): F('kn_footstep0%d.wav' % (k % 9 + 1), float(tp), -13)
F('kn_creak3.wav', 16.95, -12)
F('kn_doorClose_4.wav', 17.42, -1); F('fs_boulder-hit-cave-stone-2.flac', 17.43, -8); place(fx, boom, 17.42, 0.6)   # gate SLAM
F('fs_crowd-laugh-outdoor-kids-1.mp3', 19.45, -14)
F('sk_whoosh-for-whip-zoom.mp3', 20.2, -10); F('kn_bookPlace1.wav', 20.73, -3); F('kn_chop.wav', 20.74, -10)        # whip + board slap
F('kn_doorOpen_1.wav', 22.15, -14); F('sk_cartoon-pop-up-appearance.mp3', 22.6, -8)              # +1
F('kn_chop.wav', 23.45, -9); F('kn_chop.wav', 23.85, -11); F('fs_magic-sparkle-wind-chimes-1.flac', 23.6, -12)
F('sk_cartoon-pop.mp3', 26.3, -8); F('kn_handleCoins.wav', 26.4, -10)                           # loaf
for k, c in enumerate(munch(3, 5)): place(fx, c, 27.7 + k * 0.27, db(-16))
F('sk_bubble-pop-ui-tap.mp3', 28.47, -11)                                                     # -2
for tp in (29.55, 29.85, 30.15): F('kn_bookPlace2.wav', tp, -5)                              # hollow knocks on the wall
F('sk_low-bubble-pop.mp3', 31.4, -10); F('kn_creak2.wav', 31.55, -8)
F('fs_boulder-hit-rock-pile-1.flac', 32.2, -6); place(fx, boom, 32.2, 0.35)                     # whump
F('sk_cinematic-braam.mp3', 32.56, -8)
for tp in (32.7, 33.24, 33.84, 34.31, 34.9): F('fs_giant-stomp-heavy-run-2.flac', tp, -14)
for tp, a in ((33.24, 0.4), (33.84, 0.28), (34.31, 0.28)): place(fx, boom, tp, a)              # 500 / SKELETON / WARRIORS
F('sk_airy-shimmer-riser.mp3', 35.3, -10, until=36.7, fade_out=0.3); F('fs_magic-sparkle-chime-bar-2.flac', 35.7, -10)
place(fx, rattle(2, 1.7, 55, 0.8), 38.98, db(-6)); F('fs_giant-stomp-forest-1.flac', 39.1, -12)  # music out, bones rattle
F('sk_popping-squeak.mp3', 41.58, -8)
F('fs_cliff-wind-pyrenees-loop-1.flac', 42.6, -16, until=47.4, fade_in=0.3, fade_out=0.4)
F('kn_metalLatch.wav', 43.62, -10)
F('sk_deep-bass-thump.mp3', 44.45, -8)                                                       # "For now."
for k, tp in enumerate((45.75, 46.2, 46.65)):
    F('kn_doorClose_%d.wav' % (k + 2), tp, -1); place(fx, boom, tp, 0.4); F('fs_rock-crack-falling-rock-2.mp3', tp + 0.05, -18)
F('fs_crowd-gasp-small-hall-1.mp3', 46.95, -12)
F('sk_super-slow-whoosh.mp3', 47.15, -12)
place(fx, splash(5), 51.62, db(-8))                                                          # moat
F('kn_creak1.wav', 52.22, -8); F('sk_air-whoosh.mp3', 52.45, -8)                               # catapult
F('sk_light-rope-whoosh.mp3', 52.98, -10)
F('kn_metalPot1.wav', 53.5, -2); F('sk_cartoon-pop.mp3', 53.52, -8); F('sk_quick-air-whoosh.mp3', 53.56, -12)   # bonk
F('kn_bookPlace3.wav', 55.6, -8); F('sk_achievement-sparkle.mp3', 55.75, -12)
# ---------- voice, duck the music under it ----------
vo = load(f'{PK}/voice-final.mp3'); v = np.zeros((N, 2)); v[:min(N, len(vo))] = vo[:N]
env = np.sqrt(np.convolve((v ** 2).mean(1), np.ones(int(0.05 * SR)) / int(0.05 * SR), 'same'))
duck = np.clip(1 - 2.2 * env / (env.max() + 1e-9), 0.45, 1.0)
k = int(0.25 * SR); duck = np.convolve(duck, np.ones(k) / k, 'same')
tt = np.arange(N) / SR
mus[(tt > 45.0) & (tt < 45.75)] *= 0.25                                                      # hold the breath before the first knock
mix = v + mus * duck[:, None] + fx
mix = mix[:int(END * SR)]
mix *= 0.95 / max(1e-6, np.max(np.abs(mix)))
wavfile.write(f'{O}/mix.wav', SR, mix.astype(np.float32))
subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', f'{O}/mix.wav', '-af', 'loudnorm=I=-14:TP=-1.5:LRA=11', '-ar', '48000', f'{O}/mix_n.wav'], check=True)
os.remove(f'{O}/mix.wav')
r = subprocess.run(['ffmpeg', '-hide_banner', '-i', f'{O}/mix_n.wav', '-af', 'ebur128', '-f', 'null', '-'], capture_output=True, text=True).stderr
print('mix done', END, [l.strip() for l in r.splitlines() if l.strip().startswith('I:')][-1:])

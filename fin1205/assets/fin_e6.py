# Finish E6 (season finale): voice+Astra SFX (notext.mp4) + intro ding/whoosh + jackpot hit -> mood music (ducked) -> loudnorm mix.wav
import sys, os, subprocess, numpy as np
sys.path.insert(0, '/tmp/claude-0/tv/sfx2'); import sfx3
from scipy.io import wavfile
D = '/tmp/claude-0/tv/refl2e6/v1/fin'; SR = 48000; S = '/tmp/claude-0/tv/sfx-bank/files'; M = '/mnt/project-files/story-music'; M2='/tmp/claude-0/tv/music-bank/tracks'
END = 104.25; JACK = 98.13
def load(p):
    t = '/tmp/_l6.wav'; subprocess.run(['ffmpeg','-v','error','-y','-i',p,'-ac','2','-ar',str(SR),'-c:a','pcm_f32le',t],check=True)
    a = wavfile.read(t)[1].astype(np.float64); os.remove(t); return a
def place(tr, clip, t, g):
    s = int(t*SR); e = min(len(tr), s+len(clip))
    if e > s: tr[s:e] += clip[:e-s]*g
base = load(f'{D}/notext.mp4'); fx = np.zeros_like(base)
ding = np.stack([sfx3.DING, sfx3.DING], 1); boom = sfx3.boom(); boom = np.stack([boom, boom], 1) if boom.ndim == 1 else boom
db = lambda x: 10**(x/20)
place(fx, ding, 0.0, 0.60); place(fx, load(f'{S}/sk_air-whoosh.mp3'), 0.03, db(-9))
place(fx, boom, JACK, 0.32); place(fx, load(f'{S}/fs_magic-sparkle-wind-chimes-1.flac'), JACK, db(-8))   # 1 IN INFINITY
mix = base+fx; mix *= min(1, 0.98/np.max(np.abs(mix)))
wavfile.write(f'{D}/vfx.wav', SR, mix.astype(np.float32)); dur = len(mix)/SR
#        file                           offset start  end    gain  fade-out fade-in  mood
segs = [(f'{M}/music-1-mystery.wav',    0.0,  0.0,  6.0,   -4.0, 0.8, 0.05),  # eerie dawn: the sky starts to form a face
        (f'{M2}/sad-rain-e5.mp3',       4.0,  5.5,  17.2,  -6.0, 1.0, 0.6),   # recap: the hit, the crown, the warm rain
        (f'{M}/music-3-reveal.wav',     0.0,  16.7, 31.6,  -3.0, 1.0, 1.2),   # the puddle shows the sky; the hand; it was him
        (f'{M}/music-2-tension.wav',    0.0,  31.2, 41.6,  -5.5, 0.4, 0.6),   # the king's reflection + the red-eyed army
        (f'{M2}/underdog-quest.mp3',    0.0,  41.4, 68.7,  -1.0, 0.8, 0.3),   # the crown becomes the sun; the rain frees the town
        (f'{M}/music-2-tension.wav',    20.0, 68.5, 74.4,  -7.0, 0.3, 0.6),   # just the king's reflection; the sky looks back
        (f'{M2}/storybook-whimsy.mp3',  0.0,  74.3, 86.8,  -4.0, 0.8, 0.3),   # it ran; wrung out; small, wet, big trouble; show-off
        (f'{M}/music-1-mystery.wav',    20.0, 86.5, JACK,  -4.0, 0.05, 0.8),  # the lake glows; the slot spin
        (f'{M2}/underdog-quest.mp3',    28.0, JACK, END,   0.0, 0.9, 0.05)]   # JACKPOT -> taller than everything
cmd = ['ffmpeg','-v','error','-y','-i',f'{D}/vfx.wav','-i','/tmp/claude-0/tv/refl2e6/v1/pkg/e6/voice-final.mp3']
fl = ['[0:a]aformat=channel_layouts=stereo[v]','[1:a]aresample=48000,aformat=channel_layouts=stereo[key]']; labs = []
for i,(f,off,st,en,g,fo,fi) in enumerate(segs):
    cmd += ['-i',f]; L = en-st
    fl.append(f'[{i+2}:a]aresample=48000,aformat=channel_layouts=stereo,atrim={off}:{off+L},asetpts=PTS-STARTPTS,afade=t=in:d={fi},afade=t=out:st={L-fo:.2f}:d={fo},volume={g}dB,adelay={int(st*1000)}|{int(st*1000)}[m{i}]'); labs.append(f'[m{i}]')
fl.append(''.join(labs)+f'amix=inputs={len(labs)}:duration=longest:normalize=0,atrim=0:{dur:.3f}[bed]')
fl.append('[bed][key]sidechaincompress=threshold=0.03:ratio=4:attack=20:release=350[bd]')
fl.append(f"[v][bd]amix=inputs=2:duration=first:normalize=0,loudnorm=I=-14:TP=-1.5:LRA=11[o]")
subprocess.run(cmd+['-filter_complex',';'.join(fl),'-map','[o]','-ar','48000',f'{D}/mix.wav'],check=True); os.remove(f'{D}/vfx.wav')
print('done', round(dur,2))

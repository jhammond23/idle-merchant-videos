# Finish E5: voice+Astra SFX (notext.mp4) + intro ding/whoosh + hits -> mood music (ducked) -> loudnorm mix.wav, hard cut at END
import sys, os, subprocess, numpy as np
sys.path.insert(0, '/tmp/claude-0/tv/sfx2'); import sfx3
from scipy.io import wavfile
D = '/tmp/claude-0/tv/refl2e5/v1/fin'; SR = 48000; S = '/tmp/claude-0/tv/sfx-bank/files'; M = '/mnt/project-files/story-music'; M2='/tmp/claude-0/tv/music-bank/tracks'
END = 101.55
def load(p):
    t = '/tmp/_l5.wav'; subprocess.run(['ffmpeg','-v','error','-y','-i',p,'-ac','2','-ar',str(SR),'-c:a','pcm_f32le',t],check=True)
    a = wavfile.read(t)[1].astype(np.float64); os.remove(t); return a
def place(tr, clip, t, g):
    s = int(t*SR); e = min(len(tr), s+len(clip))
    if e > s: tr[s:e] += clip[:e-s]*g
base = load(f'{D}/notext.mp4'); fx = np.zeros_like(base)
ding = np.stack([sfx3.DING, sfx3.DING], 1); boom = sfx3.boom(); boom = np.stack([boom, boom], 1) if boom.ndim == 1 else boom
db = lambda x: 10**(x/20)
place(fx, ding, 0.0, 0.60); place(fx, load(f'{S}/sk_air-whoosh.mp3'), 0.03, db(-9))
place(fx, boom, 41.07, 0.30)                                   # "Spit it out!"
place(fx, boom, 80.02, 0.35)                                   # "The fist came down."
mix = base+fx; mix *= min(1, 0.98/np.max(np.abs(mix)))
wavfile.write(f'{D}/vfx.wav', SR, mix.astype(np.float32)); dur = len(mix)/SR
#        file                           offset start  end    gain  fade-out   mood
segs = [(f'{M}/music-1-mystery.wav',    0.0,  0.0,  18.6,  -4.0, 1.0),   # eerie hook: every reflection turned around
        (f'{M}/music-2-tension.wav',    0.0,  18.0, 41.3,  -5.5, 0.6),   # red eyes like streetlights, the king, the swarm
        (f'{M2}/underdog-quest.mp3',    0.0,  41.0, 49.85, -0.5, 0.15),  # "Spit it out!" -> cuts dead on "Almost."
        (f'{M}/music-2-tension.wav',    25.0, 50.4, 67.6,  -6.0, 1.2),   # he shrinks, the king's reflection still standing, the 14 lose
        (f'{M2}/sad-rain-e5.mp3',       0.0,  66.9, END,   -5.0, 0.02)]  # just me and my reflection -> mist -> warm rain (hard cut)
cmd = ['ffmpeg','-v','error','-y','-i',f'{D}/vfx.wav','-i','/tmp/claude-0/tv/refl2e5/v1/pkg/e5/voice-final.mp3']
fl = ['[0:a]aformat=channel_layouts=stereo[v]','[1:a]aresample=48000,aformat=channel_layouts=stereo[key]']; labs = []
for i,(f,off,st,en,g,fo) in enumerate(segs):
    cmd += ['-i',f]; L = en-st; fi = 0.05 if st == 0 else 0.8
    fl.append(f'[{i+2}:a]aresample=48000,aformat=channel_layouts=stereo,atrim={off}:{off+L},asetpts=PTS-STARTPTS,afade=t=in:d={fi},afade=t=out:st={L-fo:.2f}:d={fo},volume={g}dB,adelay={int(st*1000)}|{int(st*1000)}[m{i}]'); labs.append(f'[m{i}]')
fl.append(''.join(labs)+f'amix=inputs={len(labs)}:duration=longest:normalize=0,atrim=0:{dur:.3f}[bed]')
fl.append('[bed][key]sidechaincompress=threshold=0.03:ratio=4:attack=20:release=350[bd]')
fl.append(f"[v][bd]amix=inputs=2:duration=first:normalize=0,loudnorm=I=-14:TP=-1.5:LRA=11,volume=enable='gte(t,{END})':volume=0[o]")
subprocess.run(cmd+['-filter_complex',';'.join(fl),'-map','[o]','-ar','48000',f'{D}/mix.wav'],check=True); os.remove(f'{D}/vfx.wav')
print('done', round(dur,2))

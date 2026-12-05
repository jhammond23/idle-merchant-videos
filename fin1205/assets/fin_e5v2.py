# Finish E5 v2 (bigger ending): voice+Astra SFX (notext.mp4) + intro ding/whoosh + hits -> mood music (ducked) -> loudnorm mix.wav, hard cut at END
import sys, os, subprocess, numpy as np
sys.path.insert(0, '/tmp/claude-0/tv/sfx2'); import sfx3
from scipy.io import wavfile
D = '/tmp/claude-0/tv/refl2e5/v2/fin'; SR = 48000; S = '/tmp/claude-0/tv/sfx-bank/files'; M = '/mnt/project-files/story-music'; M2='/tmp/claude-0/tv/music-bank/tracks'
END = 138.63; HIT0, HIT1 = 91.60, 92.80   # music swells, then dead silence on the hit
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
mix = base+fx
r = int(0.015*SR); i0, i1 = int(HIT0*SR), int(HIT1*SR)
mix[i0-r:i0] *= np.linspace(1,0,r)[:,None]; mix[i0:i1] = 0; mix[i1:i1+r] *= np.linspace(0,1,r)[:,None]
mix *= min(1, 0.98/np.max(np.abs(mix)))
wavfile.write(f'{D}/vfx.wav', SR, mix.astype(np.float32)); dur = len(mix)/SR
#        file                           offset start  end    gain  fade-out   mood
#        file                           offset start  end    gain  fade-out fade-in  mood
segs = [(f'{M}/music-1-mystery.wav',    0.0,  0.0,  18.6,  -4.0, 1.0, 0.05),  # eerie hook
        (f'{M}/music-2-tension.wav',    0.0,  18.0, 41.3,  -5.5, 0.6, 0.8),   # red eyes, the king, the swarm
        (f'{M2}/underdog-quest.mp3',    0.0,  41.0, 49.85, -0.5, 0.15, 0.8),  # "Spit it out!"
        (f'{M}/music-2-tension.wav',    25.0, 50.4, 67.6,  -6.0, 1.2, 0.8),   # he shrinks, the 14 lose
        (f'{M2}/sad-rain-e5.mp3',       0.0,  66.9, 86.2,  -5.0, 1.2, 0.8),   # just me and him, fist raised, the fear look
        (f'{M}/music-3-reveal.wav',     0.0,  84.4, HIT0,  -6.0, 0.02, 6.5),   # hand raise + lake memory: WELLS UP, then CUT on the hit
        (f'{M2}/sad-rain-e5.mp3',       0.0,  HIT1, 132.75, -5.5, 1.3, 1.8),  # piano returns: mist, crown, nobody looked back, waiting
        (f'{M}/music-3-reveal.wav',     20.0, 134.0, END,  -9.0, 0.02, 1.2)]  # warm rain -> hard cut mid-word
cmd = ['ffmpeg','-v','error','-y','-i',f'{D}/vfx.wav','-i','/tmp/claude-0/tv/refl2e5/v2/pkg/e5/voice-final.mp3']
fl = ['[0:a]aformat=channel_layouts=stereo[v]','[1:a]aresample=48000,aformat=channel_layouts=stereo[key]']; labs = []
for i,(f,off,st,en,g,fo,fi) in enumerate(segs):
    cmd += ['-i',f]; L = en-st
    fl.append(f'[{i+2}:a]aresample=48000,aformat=channel_layouts=stereo,atrim={off}:{off+L},asetpts=PTS-STARTPTS,afade=t=in:d={fi},afade=t=out:st={L-fo:.2f}:d={fo},volume={g}dB,adelay={int(st*1000)}|{int(st*1000)}[m{i}]'); labs.append(f'[m{i}]')
SW = 5   # the swell segment is NOT ducked, so it peaks right into the cut
duck = [l for k,l in enumerate(labs) if k != SW]
fl.append(''.join(duck)+f'amix=inputs={len(duck)}:duration=longest:normalize=0,atrim=0:{dur:.3f}[bed]')
fl.append('[bed][key]sidechaincompress=threshold=0.03:ratio=4:attack=20:release=350[bd]')
fl.append(f"[v][bd]{labs[SW]}amix=inputs=3:duration=first:normalize=0,loudnorm=I=-14:TP=-1.5:LRA=11,volume=enable='gte(t,{END})':volume=0[o]")
subprocess.run(cmd+['-filter_complex',';'.join(fl),'-map','[o]','-ar','48000',f'{D}/mix.wav'],check=True); os.remove(f'{D}/vfx.wav')
print('done', round(dur,2))

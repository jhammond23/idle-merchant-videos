# Finish Chains remake (season finale): voice+Astra SFX (notext.mp4) + intro ding/whoosh + jackpot hit -> mood music (ducked) -> loudnorm mix.wav
import sys, os, subprocess, numpy as np
sys.path.insert(0, '/tmp/claude-0/tv/sfx2'); import sfx3
from scipy.io import wavfile
D = '/tmp/claude-0/tv/chainsr/fin'; SR = 48000; S = '/tmp/claude-0/tv/sfx-bank/files'; M = '/mnt/project-files/story-music'; M2='/tmp/claude-0/tv/music-bank/tracks'
END = 101.87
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
place(fx, boom, 26.50, 0.34)   # the whole square jumped (on top of Astra's boom)
place(fx, boom, 31.73, 0.18)   # MAKE ME impact frame
place(fx, boom, 88.53, 0.28)   # the captain's chains hit the ground
mix = base+fx; mix *= min(1, 0.98/np.max(np.abs(mix)))
wavfile.write(f'{D}/vfx.wav', SR, mix.astype(np.float32)); dur = len(mix)/SR
#        file                           offset start  end    gain  fade-out fade-in  mood
#        file                           offset start        end          gain  fade-out fade-in
A = f'{M2}/anime-battle-chains.mp3'   # ElevenLabs music gen SVRxhaErbaBvOpxFU4ZC (900 credits, Jake OK'd 12-06): rise 0-1.5 s, big hit at 1.6 s
#        file                           offset start   end     gain  fade-out fade-in
segs = [(f'{M}/music-2-tension.wav',    0.0,  0.0,    18.6,   -6.0, 0.6, 0.05),  # the chains rule, the captain, the sister
        (f'{M}/music-3-reveal.wav',     0.0,  18.45,  19.70,  -6.0, 0.10, 0.9),  # "So I took mine off." swell -> SILENCE
        (A,                             0.0,  19.767, 52.30,  -3.0, 0.8, 0.02),  # its hit lands on the first chain (21.37)
        (f'{M2}/sad-rain-e5.mp3',       0.0,  52.20,  64.20,  -5.0, 0.8, 0.8),   # he picks his sister up; she laughs
        (f'{M}/music-2-tension.wav',    20.0, 64.00,  70.70,  -6.0, 0.5, 0.5),   # the king squeaks; nobody moves
        (f'{M}/music-1-mystery.wav',    10.0, 70.60,  77.80,  -5.0, 0.5, 0.5),   # what the king missed
        (A,                             25.0, 77.60,  87.90,  -3.0, 0.8, 0.5),   # THEY BUILT IT -> the whole town in chains
        (f'{M2}/underdog-quest.mp3',    10.0, 87.70,  END,    -2.0, 1.2, 0.6)]   # the captain takes his off
cmd = ['ffmpeg','-v','error','-y','-i',f'{D}/vfx.wav','-i','/tmp/claude-0/tv/chainsr/pkg/chains/voice-final.mp3']
fl = ['[0:a]aformat=channel_layouts=stereo[v]','[1:a]aresample=48000,aformat=channel_layouts=stereo[key]']; labs = []
for i,(f,off,st,en,g,fo,fi) in enumerate(segs):
    cmd += ['-i',f]; L = en-st
    fl.append(f'[{i+2}:a]aresample=48000,aformat=channel_layouts=stereo,atrim={off}:{off+L},asetpts=PTS-STARTPTS,afade=t=in:d={fi},afade=t=out:st={L-fo:.2f}:d={fo},volume={g}dB,adelay={int(st*1000)}|{int(st*1000)}[m{i}]'); labs.append(f'[m{i}]')
fl.append(''.join(labs)+f'amix=inputs={len(labs)}:duration=longest:normalize=0,atrim=0:{dur:.3f}[bed]')
fl.append('[bed][key]sidechaincompress=threshold=0.03:ratio=4:attack=20:release=350[bd]')
fl.append(f"[v][bd]amix=inputs=2:duration=first:normalize=0,loudnorm=I=-14:TP=-1.5:LRA=11[o]")
subprocess.run(cmd+['-filter_complex',';'.join(fl),'-map','[o]','-ar','48000',f'{D}/mix.wav'],check=True); os.remove(f'{D}/vfx.wav')
print('done', round(dur,2))

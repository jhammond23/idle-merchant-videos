# Finish One Spell (season finale): voice+Astra SFX (notext.mp4) + intro ding/whoosh + jackpot hit -> mood music (ducked) -> loudnorm mix.wav
import sys, os, subprocess, numpy as np
sys.path.insert(0, '/tmp/claude-0/tv/sfx2'); import sfx3
from scipy.io import wavfile
D = '/tmp/claude-0/tv/onespell/v1/fin'; SR = 48000; S = '/tmp/claude-0/tv/sfx-bank/files'; M = '/mnt/project-files/story-music'; M2='/tmp/claude-0/tv/music-bank/tracks'
import json
J=json.load(open('/tmp/claude-0/tv/onespell/v1/pkg/onespell/word-timings.json')); L=J['lines']
END = 104.05; JACK = [l[0] for l in L if l[2].startswith('It was not little')][0]; SPARK=[l[0] for l in L if l[2].startswith('It broke into')][0]; WAVE=[l[0] for l in L if l[2].startswith('Then, on the first day')][0]; BOOK=[l[0] for l in L if l[2].startswith('But on the last page')][0]; LETGO=[l[0] for l in L if l[2].startswith('I walked out')][0]; WARM=[l[0] for l in L if l[2].startswith('My spell was so big')][0]
print('times',JACK,SPARK,WAVE,BOOK,LETGO,WARM)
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
place(fx, boom, JACK, 0.30)   # IT WAS NOT LITTLE
place(fx, load(f'{S}/fs_magic-sparkle-wind-chimes-1.flac'), SPARK, db(-8))   # a thousand sparks
mix = base+fx; mix *= min(1, 0.98/np.max(np.abs(mix)))
wavfile.write(f'{D}/vfx.wav', SR, mix.astype(np.float32)); dur = len(mix)/SR
#        file                           offset start  end    gain  fade-out fade-in  mood
#        file                           offset start        end          gain  fade-out fade-in
segs = [(f'{M2}/storybook-whimsy.mp3',  0.0,  0.0,         BOOK+0.2,    -4.0, 0.8, 0.05),  # silly spells, Spell Saver, the gold lunchbox
        (f'{M}/music-1-mystery.wav',    0.0,  BOOK-0.3,    WAVE+0.2,    -5.0, 0.6, 0.6),   # the rule nobody reads
        (f'{M}/music-2-tension.wav',    0.0,  WAVE-0.1,    LETGO+0.3,   -5.0, 0.5, 0.4),   # the mountain, the queen, nobody, Brick
        (f'{M}/music-3-reveal.wav',     0.0,  LETGO,       JACK,        -3.0, 0.02, 2.5),  # he walks out: the build
        (f'{M2}/underdog-quest.mp3',    0.0,  JACK,        WARM+0.4,    -1.0, 1.0, 0.05),  # IT WAS NOT LITTLE -> the light -> the sparks
        (f'{M}/music-3-reveal.wav',     20.0, WARM-0.4,    END,         -5.0, 1.0, 0.8)]   # every kid gets a spark, even Brick, see you in seven years
cmd = ['ffmpeg','-v','error','-y','-i',f'{D}/vfx.wav','-i','/tmp/claude-0/tv/onespell/v1/pkg/onespell/voice-final.mp3']
fl = ['[0:a]aformat=channel_layouts=stereo[v]','[1:a]aresample=48000,aformat=channel_layouts=stereo[key]']; labs = []
for i,(f,off,st,en,g,fo,fi) in enumerate(segs):
    cmd += ['-i',f]; L = en-st
    fl.append(f'[{i+2}:a]aresample=48000,aformat=channel_layouts=stereo,atrim={off}:{off+L},asetpts=PTS-STARTPTS,afade=t=in:d={fi},afade=t=out:st={L-fo:.2f}:d={fo},volume={g}dB,adelay={int(st*1000)}|{int(st*1000)}[m{i}]'); labs.append(f'[m{i}]')
fl.append(''.join(labs)+f'amix=inputs={len(labs)}:duration=longest:normalize=0,atrim=0:{dur:.3f}[bed]')
fl.append('[bed][key]sidechaincompress=threshold=0.03:ratio=4:attack=20:release=350[bd]')
fl.append(f"[v][bd]amix=inputs=2:duration=first:normalize=0,loudnorm=I=-14:TP=-1.5:LRA=11[o]")
subprocess.run(cmd+['-filter_complex',';'.join(fl),'-map','[o]','-ar','48000',f'{D}/mix.wav'],check=True); os.remove(f'{D}/vfx.wav')
print('done', round(dur,2))

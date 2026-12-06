# S2 epilogue captions (v6 rule). Output: /tmp/claude-0/tv/refl2ep/fin/caps.ass
import sys
sys.path.insert(0,'/tmp/claude-0/tv/caps6'); from chunks import chunks
def t(x):
    x=max(0,x); h=int(x//3600); m=int(x%3600//60); s=x%60; return f"{h}:{m:02d}:{s:05.2f}"
GOLD=r"\c&H005ACDFF&"; WH=r"\c&H00FFFFFF&"; EMBER=r"\c&H004A5AFF&\3c&H00101060&"
END=25.23
hdr=open('/tmp/mock/mock5.ass').read().split('[Events]')[0]+"[Events]\nFormat: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text\n"
ev=[]; Y=1300
def add(l,a,b,s,x): ev.append(f"Dialogue: {l},{t(a)},{t(min(b,END))},{s},,0,0,0,,{x}")
POP=r"\fscx90\fscy90\t(0,80,\fscx100\fscy100)"
C=chunks('/tmp/claude-0/tv/refl2ep/pkg/epilogue/word-timings.json',maxc=22)
for c in C:
    txt=c['text']; a,b=c['t0'],c['t1']
    if 'CROOKED CROWN' in txt:
        i=txt.index('CROOKED CROWN'); txt=txt[:i]+"{"+GOLD+r"\blur1}CROOKED CROWN{"+WH+r"\blur0}"+txt[i+13:]
    if 'CRACKED' in txt:   # the last word turns ember as the mirror cracks, holds to the end
        i=txt.index('CRACKED'); txt=txt[:i]+"{"+EMBER+r"\blur1}CRACKED"+txt[i+7:]
        add(0,a,END,"Cap",r"{\pos(540,%d)%s}"%(Y,POP)+txt); continue
    add(0,a,b,"Cap",r"{\pos(540,%d)%s}"%(Y,POP)+txt)
open('/tmp/claude-0/tv/refl2ep/fin/caps.ass','w').write(hdr+"\n".join(ev)+"\n"); print(len(ev),[c['text'] for c in C])

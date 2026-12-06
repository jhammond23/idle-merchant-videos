# "I Took My Chains Off" anime remake captions (approved v6 rule). Output: /tmp/claude-0/tv/chainsr/fin/caps.ass
import sys
sys.path.insert(0,'/tmp/claude-0/tv/caps6'); from chunks import chunks
def t(x):
    x=max(0,x); h=int(x//3600); m=int(x%3600//60); s=x%60; return f"{h}:{m:02d}:{s:05.2f}"
GOLD=r"\c&H005ACDFF&"; WH=r"\c&H00FFFFFF&"; SUN=r"\c&H003C96FF&"; STEEL=r"\c&H00C8BEB4&"; PINK=r"\c&H00B482FF&"
END=101.87
hdr=open('/tmp/mock/mock5.ass').read().split('[Events]')[0]+"[Events]\nFormat: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text\n"
ev=[]; Y=1300
def add(l,a,b,s,x): ev.append(f"Dialogue: {l},{t(a)},{t(min(b,END))},{s},,0,0,0,,{x}")
POP=r"\fscx90\fscy90\t(0,80,\fscx100\fscy100)"
def fs(w): return r"\fs%d"%int(100*930/w) if w>930 else ""
C=[c for c in chunks('/tmp/claude-0/tv/chainsr/pkg/chains/word-timings.json',maxc=22) if c['t0']>=2.5]
ACC=[("IRON",STEEL,7),("CRACKED",STEEL,20),("HOLE.",STEEL,23),("JUMPED.",SUN,26),("WIND",STEEL,44),("CLOCK TOWER.",SUN,49),("STRING.",WH,53),("LAUGHED.",PINK,62),("NO CHAINS",GOLD,64),("SQUEAKED.",SUN,68),("IRON",STEEL,72),("WHOLE TOWN.",SUN,84),("THEIR OWN.",STEEL,86),("TEN CHAINS.",STEEL,91)]
used=set()
def colour(c):
    txt=c['text']
    for k,(w,col,after) in enumerate(ACC):
        if k in used or c['t0']<after or w not in txt: continue
        used.add(k); i=txt.index(w)
        return txt[:i]+"{"+col+r"\3c&H00000000&}"+w+"{"+WH+"}"+txt[i+len(w):]
    return txt
def big(a,b,word,glowc,fsz,fill,shake=False):
    sh=r"\t(0,60,\frz-4)\t(60,120,\frz3)\t(120,180,\frz-2)\t(180,240,\frz0)" if shake else ""
    for lay,ex in ((1,r"\3c%s\blur12\bord16\fs%d"%(glowc,fsz)),(2,r"\bord5\3c&H00102040&\fs%d%s"%(fsz,fill))):
        add(lay,a,b,"Glow",r"{\pos(540,%d)%s\fscx60\fscy60\t(0,120,\fscx110\fscy110)\t(120,240,\fscx100\fscy100)%s\fad(0,160)}%s"%(Y,ex,sh,word))
found=[]
for i,c in enumerate(C):
    txt=c['text']; a,b=c['t0'],c['t1']
    if txt=='"MAKE ME."':        # SIGNATURE: big with a small shake
        big(a,b+0.3,'"MAKE ME."',"&H00FFFFFF&",170,r"\c&H00FFFFFF&",shake=True); found.append(txt); continue
    if 'TWO FINGERS.' in txt:     # gold
        i=txt.index('TWO FINGERS.'); add(0,a,b,"Cap",r"{\pos(540,%d)%s}"%(Y,POP)+txt[:i]+"{"+GOLD+r"\3c&H00103050&\blur1}TWO FINGERS."); found.append(txt); continue
    if 'BEFORE THE DUST' in txt or 'CAME DOWN.' in txt and a>44:   # speed reveal: slides in with motion blur
        add(0,a,b,"Cap",r"{\move(700,%d,540,%d,0,140)\blur8\t(0,140,\blur0)\fscx130\t(0,140,\fscx100)}"%(Y,Y)+txt); found.append(txt); continue
    if txt=="THEY BUILT IT.":     # SIGNATURE: big gold
        big(a,b+0.3,"THEY BUILT IT.","&H0030B4FF&",160,r"\c&H00B4F0FF&"); found.append(txt); continue
    if i==len(C)-1:
        add(0,a,END,"Cap",r"{\pos(540,%d)%s}"%(Y,POP)+colour(c)); continue
    add(0,a,b,"Cap",r"{\pos(540,%d)%s%s}"%(Y,POP,fs(c['w']))+colour(c))
open('/tmp/claude-0/tv/chainsr/fin/caps.ass','w').write(hdr+"\n".join(ev)+"\n"); print(len(ev),'events; specials:',found)
print([c['text'] for c in C if 18<c['t0']<30 or 38<c['t0']<50 or 77<c['t0']<81])

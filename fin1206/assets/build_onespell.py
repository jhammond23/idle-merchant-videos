# "I Saved My One Spell for 7 Years" captions (approved v6 rule). Output: /tmp/claude-0/tv/onespell/v1/fin/caps.ass
import sys
sys.path.insert(0,'/tmp/claude-0/tv/caps6'); from chunks import chunks
def t(x):
    x=max(0,x); h=int(x//3600); m=int(x%3600//60); s=x%60; return f"{h}:{m:02d}:{s:05.2f}"
GOLD=r"\c&H005ACDFF&"; WH=r"\c&H00FFFFFF&"; SUN=r"\c&H003C96FF&"; PURP=r"\c&H00F050B4&"; BROWN=r"\c&H002A5A8C&"; ICE=r"\c&H00FFF0D8&"
END=104.05
hdr=open('/tmp/mock/mock5.ass').read().split('[Events]')[0]+"[Events]\nFormat: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text\n"
ev=[]; Y=1300
def add(l,a,b,s,x): ev.append(f"Dialogue: {l},{t(a)},{t(min(b,END))},{s},,0,0,0,,{x}")
POP=r"\fscx90\fscy90\t(0,80,\fscx100\fscy100)"
def fs(w): return r"\fs%d"%int(100*930/w) if w>930 else ""
C=[c for c in chunks('/tmp/claude-0/tv/onespell/v1/pkg/onespell/word-timings.json',maxc=22) if c['t0']>=2.5]
for k in range(len(C)-2):   # the A/B: show "A, A DRAGON." then "B, MY OWN CASTLE."
    if C[k]['text']=="A," and C[k+1]['text']=="A DRAGON. B," and C[k+2]['text']=="MY OWN CASTLE.":
        C[k+1]['t0']=C[k]['t0']; C[k+1]['text']="A, A DRAGON."; C[k+2]['text']="B, MY OWN CASTLE."; del C[k]; break
ACC=[("PURPLE.",PURP,8),("PUDDING",BROWN,10),("WARM COAL.",SUN,14),("GOLD.",GOLD,21),("SNOWBALL",ICE,33),("WHITE WAVE",ICE,43),("PURPLE",PURP,53),("PUDDING.",BROWN,54),("GOLD",GOLD,55),("WARM,",SUN,75),("THOUSAND SPARKS,",GOLD,79),("WARM COAL.",SUN,95)]
used=set()
def colour(c):
    txt=c['text']
    for k,(w,col,after) in enumerate(ACC):
        if k in used or c['t0']<after or w not in txt: continue
        used.add(k); i=txt.index(w)
        return txt[:i]+"{"+col+r"\3c&H00000000&}"+w+"{"+WH+"}"+txt[i+len(w):]
    return txt
def big(a,b,word,glowc,fsz,fill=""):
    for lay,ex in ((1,r"\3c%s\blur12\bord16\fs%d"%(glowc,fsz)),(2,r"\bord0\fs%d%s"%(fsz,fill))):
        add(lay,a,b,"Glow",r"{\pos(540,%d)%s\fscx70\fscy70\t(0,140,\fscx106\fscy106)\t(140,260,\fscx100\fscy100)\fad(40,180)}%s"%(Y,ex,word))
for i,c in enumerate(C):
    txt=c['text']; a,b=c['t0'],c['t1']
    if txt=="ME SPELL SAVER.":      # chalk-white, a little wobbly, like the chalkboard
        add(0,a,b,"Cap",r"{\pos(540,%d)%s}ME {\fnLuckiest Guy\c&H00F0F0F0&\3c&H00303030&\frz-3\t(0,300,\frz2)\t(300,600,\frz-1)}SPELL SAVER."%(Y,POP)); continue
    if txt=="IT WAS NOT LITTLE.":   # SIGNATURE: big gold
        big(a,b+0.2,"IT WAS NOT LITTLE.","&H0030B4FF&",140,fill=r"\c&H00B4F0FF&\bord5\3c&H00102040&"); continue
    if txt=="LIKE A DAM":
        add(0,a,b,"Cap",r"{\pos(540,%d)%s}LIKE A DAM"%(Y,POP)); continue
    if txt=="MADE OF LIGHT.":       # gold light glow
        big(a,b+0.2,"MADE OF LIGHT.","&H0040D0FF&",150,fill=r"\c&H00C8F8FF&\bord5\3c&H00102040&"); continue
    if txt=="EVEN BRICK.":          # the beat: lands, holds, small pop
        add(0,a,b+0.15,"Cap",r"{\pos(540,%d)\fscx60\fscy60\t(0,160,\fscx112\fscy112)\t(160,300,\fscx100\fscy100)}EVEN BRICK."%Y); continue
    if i==len(C)-1:   # the last line holds to the end
        add(0,a,END,"Cap",r"{\pos(540,%d)%s}"%(Y,POP)+colour(c)); continue
    add(0,a,b,"Cap",r"{\pos(540,%d)%s%s}"%(Y,POP,fs(c['w']))+colour(c))
open('/tmp/claude-0/tv/onespell/v1/fin/caps.ass','w').write(hdr+"\n".join(ev)+"\n"); print(len(ev),'events', [c['text'] for c in C[-8:]])

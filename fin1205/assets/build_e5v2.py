# E5 v2 (bigger ending) "Every Reflection in Town Turned On Me" captions, approved v6 rule. Output: /tmp/claude-0/tv/refl2e5/v2/fin/caps.ass
import math, random, sys
sys.path.insert(0,'/tmp/claude-0/tv/caps6'); from chunks import chunks, PB
random.seed(5)
def t(x):
    x=max(0,x); h=int(x//3600); m=int(x%3600//60); s=x%60; return f"{h}:{m:02d}:{s:05.2f}"
TEAL=r"\c&H00E1E65A&"; GOLD=r"\c&H005ACDFF&"; WH=r"\c&H00FFFFFF&"; SUN=r"\c&H003C96FF&"
EMBER=r"\c&H004A5AFF&\3c&H00101060&"
END=138.63   # hard cut to black mid-word
hdr=open('/tmp/mock/mock5.ass').read().split('[Events]')[0]+"[Events]\nFormat: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text\n"
ev=[]; Y=1300
def add(layer,a,b,style,txt): ev.append(f"Dialogue: {layer},{t(a)},{t(min(b,END))},{style},,0,0,0,,{txt}")
POP=r"\fscx90\fscy90\t(0,80,\fscx100\fscy100)"
def fs(w): return r"\fs%d"%int(100*930/w) if w>930 else ""
C=[c for c in chunks('/tmp/claude-0/tv/refl2e5/v2/pkg/e5/word-timings.json',maxc=22) if c['t0']>=2.5]
ACC=[("RED EYES",EMBER,6),("SEA.",TEAL,10),("MARBLES",TEAL,47),("SHIELD UP.",GOLD,61),("CROWN.",GOLD,78),("GOLD.",GOLD,90),("WARM.",SUN,93),("LAKE.",SUN,85),("MINE.",TEAL,125),("WARM.",SUN,99)]
def colour(c):
    txt=c['text']
    for k,(w,col,after) in enumerate(ACC):
        if c['t0']>=after and w in txt and not c.get('acc') and not ACC[k][2]<0:
            c['acc']=1; ACC[k]=(w,col,-1); i=txt.index(w); glow=r"\blur1" if col==EMBER else ""
            return txt[:i]+"{"+col+glow+"}"+w+"{"+WH+r"\3c&H00000000&\blur0}"+txt[i+len(w):]
    return txt
def wt(c,word):
    for w in c['words']:
        if w[0].strip('",.?!')==word: return w[1]
    raise KeyError(word)
STREET=range(17,22)   # "AND ONE BY ONE, EVERY KID'S REFLECTION GOT RED EYES, LIKE STREETLIGHTS TURNING ON."
skip=set()
for i,c in enumerate(C):
    txt=c['text']; a,b=c['t0'],c['t1']
    if i in skip: continue
    if i in STREET:                 # SIGNATURE 1: every word lights up eye-glow ember, one after another, like streetlights
        out=r"{\pos(540,%d)%s}"%(Y,POP)
        for w in c['words']:
            ti=int((w[1]-a)*1000)+90
            out+=r"{\t(%d,%d,\1c&H004A5AFF&\3c&H00101060&\blur1.5)}"%(ti,ti+140)+w[0]+" "
        add(0,a,b,"Cap",out.rstrip()); continue
    if txt=='"SPIT IT OUT!"':        # BIG WORD on the caption line, sea glow
        for lay,extra in ((1,r"\3c&H00E1E65A&\blur12\bord16\fs190"),(2,r"\bord0\fs190")):
            add(lay,a,b+0.15,"Glow",r"{\pos(540,%d)%s\fscx70\fscy70\t(0,110,\fscx106\fscy106)\t(110,220,\fscx100\fscy100)\fad(30,120)}SPIT IT OUT!"%(Y,extra))
        continue
    if txt=="FEAR.":                 # BIG WORD: icy, with a small shiver
        for lay,extra in ((1,r"\3c&H00FFE6C8&\blur12\bord14\fs180"),(2,r"\bord0\fs180\c&H00FFF4E6&")):
            add(lay,a,b+0.25,"Glow",r"{\pos(540,%d)%s\fscx80\fscy80\t(0,140,\fscx100\fscy100)\t(160,260,\frz2)\t(260,360,\frz-2)\t(360,460,\frz1)\t(460,560,\frz0)\fad(60,250)}FEAR."%(Y,extra))
        continue
    if txt in ("NOBODY LOOKED BACK.","HE DIDN'T."):   # hold into the silence, then fade slowly
        hold=min(b+0.9,C[i+1]['t0']-0.05); add(0,a,hold,"Cap",r"{\pos(540,%d)%s\fad(0,%d)}"%(Y,POP,int(min(700,(hold-b)*1000+300)))+txt); continue
    if txt=="HE BURST INTO MIST,":   # SIGNATURE 2: the line itself turns to mist and drifts up
        m0=int((wt(c,"MIST")-a)*1000)+250
        add(0,a,b+0.4,"Cap",r"{\move(540,%d,540,%d,%d,%d)%s\t(%d,%d,\blur10\alpha&HFF&)}HE BURST INTO MIST,"%(Y,Y-90,m0,m0+800,POP,m0,m0+800)); continue
    if txt=="ALMOST LIKE":           # SIGNATURE 3: the series reflection starts to form under the words, then the rain washes it away; hard cut mid-word
        n=C[i+1]; words=c['words']+n['words']; skip.add(i+1)
        out=r"{\pos(540,%d)}"%Y; ref=r"{\pos(540,%d)\org(540,%d)\frx180\blur3%s\alpha&HFF&}"%(Y+80,Y+80,EMBER)
        for w in words:
            ti=int((w[1]-a)*1000)
            out+=r"{\alpha&HFF&\blur4\t(%d,%d,\alpha&H00&)\t(%d,%d,\blur0)}"%(ti,ti+200,ti,ti+240)+w[0]+" "
            ref+=r"{\alpha&HFF&\t(%d,%d,\alpha&H60&)\t(%d,%d,\alpha&HFF&\blur9)}"%(ti+100,ti+380,ti+380,ti+700)+w[0]+" "
        add(0,a,END,"Cap",out.rstrip()); add(0,a,END,"Cap",ref.rstrip()); continue
    add(0,a,b,"Cap",r"{\pos(540,%d)%s%s}"%(Y,POP,fs(c['w']))+colour(c))
# the fear look-back (80.57-85.67) is a tight face shot: drop its captions below his chin
def _st(e):
    h,m,x=e.split(',')[1].split(':'); return int(h)*3600+int(m)*60+float(x)
ev=[e.replace(r'\pos(540,%d)'%Y,r'\pos(540,1580)') if 80.5<=_st(e)<85.6 else e for e in ev]
open('/tmp/claude-0/tv/refl2e5/v2/fin/caps.ass','w').write(hdr+"\n".join(ev)+"\n"); print(len(ev),'events')

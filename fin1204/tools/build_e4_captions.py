# E4 "My Reflection Drank the Whole Sea" captions, approved v6 rule (3 levels). Output: /tmp/claude-0/tv/refl2e4/v1/fin/caps.ass
import math, random, sys
sys.path.insert(0,'/tmp/claude-0/tv/caps6'); from chunks import chunks, PB
random.seed(4)
def t(x):
    x=max(0,x); h=int(x//3600); m=int(x%3600//60); s=x%60; return f"{h}:{m:02d}:{s:05.2f}"
TEAL=r"\c&H00E1E65A&"; GOLD=r"\c&H005ACDFF&"; WH=r"\c&H00FFFFFF&"; BUB=r"\c&H00FFF0D8&"
EMBER=r"\c&H004A5AFF&\3c&H00101060&"   # eye-glow: warm red-orange with a dark-red edge
hdr=open('/tmp/mock/mock5.ass').read().split('[Events]')[0]+"[Events]\nFormat: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text\n"
ev=[]; Y=1300
def add(layer,a,b,style,txt): ev.append(f"Dialogue: {layer},{t(a)},{t(b)},{style},,0,0,0,,{txt}")
POP=r"\fscx90\fscy90\t(0,80,\fscx100\fscy100)"
def fs(w): return r"\fs%d"%int(100*930/w) if w>930 else ""
def circle(d): r=d/2; return "m 0 %g b 0 %g %g 0 %g 0 b %g 0 %g %g %g %g b %g %g %g %g %g %g b %g %g 0 %g 0 %g"%(r,r*0.45,r*0.45,r,r*1.55,d,r*0.45,d,r,d,r*1.55,r*1.55,d,r,d,r*0.45,d,d*0.775,r)
C=chunks('/tmp/claude-0/tv/refl2e4/v1/pkg/e4/word-timings.json',maxc=22)
C=[c for c in C if c['t0']>=2.5]
# level 2: one scene-coloured key word now and then (word, colour, after time)
ACC=[("SEA.",TEAL,3),("SEA MIRROR.",TEAL,7),("BIGGER",TEAL,13),("CANNONBALL.",TEAL,16),("AIR BUBBLE.",TEAL,19),("NAME",TEAL,27),("YOUR NAME",TEAL,29),
     ("RED EYES",EMBER,38),("SHARK.",TEAL,44),("MILKSHAKE.",TEAL,59),("SEA",TEAL,61),("SAND.",GOLD,62),("DOG PILE",GOLD,75),("WE WON.",GOLD,82),
     ("SLOSHED",TEAL,85),("WINDOWS.",GOLD,95),("RED EYES",EMBER,97)]
def colour(c):
    txt=c['text']
    for w,col,after in ACC:
        if c['t0']>=after and w in txt and not c.get('acc'):
            c['acc']=1; i=txt.index(w); glow=r"\blur1" if col==EMBER else ""
            return txt[:i]+"{"+col+glow+"}"+w+"{"+WH+r"\3c&H00000000&\blur0}"+txt[i+len(w):]
    return txt
def wt(c,word):  # start time of a word inside a chunk
    for w in c['words']:
        if w[0].strip('",.?!')==word: return w[1]
    raise KeyError(word)
special={}
for c in C: special.setdefault(c['text'],c)
done=set()
MOVE=[(21.83,23.33,(660,1180))]   # fan-name tags sit on the caption line in this shot
for i,c in enumerate(C):
    txt=c['text']; a,b=c['t0'],c['t1']
    if txt=="IT IN THE WATER.":       # gentle whole-word bob on WATER
        add(0,a,b,"Cap",r"{\pos(540,%d)%s}IT IN THE {\alpha&HFF&}WATER."%(Y,fs(c['w'])))
        s=a
        while s<b:
            e=min(b,s+0.05); u=s-a
            add(1,s,e,"Cap",r"{\pos(%d,%d)\blur1}{\alpha&HFF&}IT IN THE {\alpha&H00&%s}WATER."%(540+4*math.sin(2*math.pi*0.8*u),Y-10*math.sin(2*math.pi*1.2*u),TEAL)); s=e
        continue
    if txt=="SO I GOT RID":            # the idea: words arrive one at a time (merge with the next chunk)
        n=C[i+1]; words=c['words']+n['words']; out=r"{\pos(540,%d)}"%Y
        for w in words:
            ti=int((w[1]-a)*1000); col=TEAL if w[0]=="WATER." else WH
            out+=r"{%s\alpha&HFF&\blur6\t(%d,%d,\alpha&H00&)\t(%d,%d,\blur0)}"%(col,ti,ti+60,ti,ti+150)+w[0]+" "
        add(0,a,n['t1'],"Cap",out.rstrip()); done.add(i+1); continue
    if i in done: continue
    if txt=='"DRINK," I SAID.':        # BIG WORD on the caption line, sea glow
        d0=wt(c,"DRINK"); s0=wt(c,"I")
        for lay,extra in ((1,r"\3c&H00E1E65A&\blur12\bord16\fs200"),(2,r"\bord0\fs200")):
            add(lay,d0,s0+0.25,"Glow",r"{\pos(540,%d)%s\fscx70\fscy70\t(0,120,\fscx106\fscy106)\t(120,240,\fscx100\fscy100)\t(240,900,\fscx104\fscy104)\fad(40,120)}DRINK."%(Y,extra))
        add(0,s0,b,"Cap",r"{\pos(540,1475)%s}I SAID."%POP); continue
    if txt=="POPPED.":                 # small in-world touch: breaks into a few bubbles
        add(0,a,b,"Cap",r"{\pos(540,%d)%s%s\t(260,520,\alpha&HFF&\blur3)}POPPED."%(Y,POP,BUB))
        for k in range(10):
            s=a+0.24+random.random()*0.15; x=540+random.randint(-200,200); d=random.choice([22,30,40,50])
            add(3,s,s+0.8,"Shape",r"{\an5\move(%d,%d,%d,%d)\1c&H00FFF0E0&\3c&H00FFFFFF&\bord2\1a&HC0&\3a&H30&\t(450,800,\alpha&HFF&)\p1}"%(x,Y+random.randint(-15,15),x+random.randint(-40,40),Y-random.randint(90,140))+circle(d)+r"{\p0}")
        continue
    if txt=="FREE.": special['FREE']=c; continue
    if txt=="LOOKING RIGHT AT ME.":   # ending signature: words creep in; a dim ember reflection follows under them
        YE=1555; out=r"{\pos(540,%d)}"%YE; ref=r"{\pos(540,%d)\org(540,%d)\frx180\blur3%s\alpha&HFF&}"%(YE+80,YE+80,EMBER)
        for w in c['words']:
            ti=int((w[1]-a)*1000)
            out+=r"{\alpha&HFF&\blur4\t(%d,%d,\alpha&H00&)\t(%d,%d,\blur0)}"%(ti,ti+220,ti,ti+260)+w[0]+" "
            ref+=r"{\alpha&HFF&\t(%d,%d,\alpha&H58&)}"%(ti+120,ti+520)+w[0]+" "
        add(0,a,101.6,"Cap",out.rstrip()); add(0,a,101.6,"Cap",ref.rstrip()); continue
    px,py=540,Y
    for (r0,r1,(qx,qy)) in MOVE:
        if a<r1 and b>r0: px,py=qx,qy
    add(0,a,b,"Cap",r"{\pos(%d,%d)%s%s}"%(px,py,POP,fs(c['w']))+colour(c))
# SIGNATURE: SLURRRRP rides the stream into his mouth (v2 shots: close 57.57-58.53, wide 58.53-64.2)
def slurp(start,stagger,dur,src,mid,mouth):
    for i,ch in enumerate("SLURRRRP"):
        a=start+i*stagger; m=a+dur*0.45; b=a+dur; rz=random.choice([-1,1]); j=random.randint(-18,18)
        add(4,a,m,"Sfx",r"{\an5\move(%d,%d,%d,%d)\fscx125\fscy125\frz0\t(\fscx85\fscy85\frz%d)}"%(src[0]+j,src[1]+j,mid[0]+j,mid[1],rz*40)+ch)
        add(4,m,b,"Sfx",r"{\an5\move(%d,%d,%d,%d)\fscx85\fscy85\frz%d\t(\fscx12\fscy12\frz%d)\t(%d,%d,\alpha&HFF&)}"%(mid[0]+j,mid[1],mouth[0],mouth[1],rz*40,rz*220,int((b-m)*600),int((b-m)*1000))+ch)
slurp(57.62,0.07,0.50,(120,1100),(150,850),(534,645))
slurp(58.60,0.09,0.62,(110,1120),(200,880),(564,696))
slurp(59.45,0.09,0.62,(110,1120),(200,880),(564,696))
# SIGNATURE: FREE. rises like the sun (position set per shot; FX/FY)
c=special['FREE']; a=c['t0']; b=c['t1']+0.3
FX,FY=[float(v) for v in (sys.argv[1:3] if len(sys.argv)>2 else (540,190))]
def rays(n,L,w):
    o=[]
    for i in range(n):
        an=2*math.pi*i/n; ca,sa=math.cos(an),math.sin(an); px,py=-sa,ca
        o.append("m %d %d l %d %d l %d %d"%(L+w*px,L+w*py,L-w*px,L-w*py,L+L*ca,L+L*sa))
    return " ".join(o)
CL=sys.argv[3] if len(sys.argv)>3 else "0,0,1080,238"
add(0,a,b,"Shape",r"{\an5\move(%d,%d,%d,%d)\org(%d,%d)\clip(%s)\1c&H0060D0FF&\bord0\blur12\alpha&HFF&\t(0,220,\alpha&H80&)\fscx50\fscy50\t(0,800,\fscx100\fscy100\frz18)\p1}"%(FX,FY+50,FX,FY-20,FX,FY,CL)+rays(14,250,20)+r"{\p0}")
for lay,extra in ((1,r"\3c&H0040B8FF&\blur14\bord18\fs200"),(2,r"\bord0\fs200")):
    add(lay,a,b,"Glow",r"{%s\move(%d,%d,%d,%d)\fscx75\fscy75\t(0,180,\fscx106\fscy106)\t(180,320,\fscx100\fscy100)\fad(80,150)}FREE."%(extra,FX,FY+50,FX,FY-20))
add(3,a,b,"Glow",r"{\fs200\bord0\c&H00C8F4FF&\move(%d,%d,%d,%d)\fscx75\fscy75\t(0,180,\fscx106\fscy106)\t(180,320,\fscx100\fscy100)\fad(80,150)\clip(%d,%d,%d,%d)\t(260,660,\clip(%d,%d,%d,%d))}FREE."%(FX,FY+50,FX,FY-20,FX-320,FY-150,FX-280,FY+150,FX+300,FY-150,FX+340,FY+150))
for k in range(18):
    s=a+0.07+random.random()*0.45; x=FX+random.randint(-300,300); d=random.choice([8,10,14,18])
    add(3,s,s+0.65,"Shape",r"{\an5\move(%d,%d,%d,%d)\1c&H00A0E8FF&\3c&H00FFFFFF&\bord1\blur1\t(320,650,\alpha&HFF&)\p1}"%(x,FY+random.randint(-10,40),x+random.randint(-20,20),FY-random.randint(110,180))+circle(d)+r"{\p0}")
open('/tmp/claude-0/tv/refl2e4/v1/fin/caps.ass','w').write(hdr+"\n".join(ev)+"\n"); print(len(ev),'events')

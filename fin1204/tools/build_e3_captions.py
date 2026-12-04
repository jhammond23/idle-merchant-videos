# E3 "The Headless Giant Knelt to Me" captions, approved v6 rule (3 levels). Output: /tmp/claude-0/tv/refl2e3/v1/fin/caps.ass
import math, random, sys
sys.path.insert(0,'/tmp/claude-0/tv/caps6'); from chunks import chunks, PB
random.seed(3)
def t(x):
    x=max(0,x); h=int(x//3600); m=int(x%3600//60); s=x%60; return f"{h}:{m:02d}:{s:05.2f}"
TEAL=r"\c&H00E1E65A&"; GOLD=r"\c&H005ACDFF&"; WH=r"\c&H00FFFFFF&"; LEAF=r"\c&H0050D27A&"; SUN=r"\c&H003C96FF&"; BARK=r"\c&H00507DB4&"
EMBER=r"\c&H004A5AFF&\3c&H00101060&"
hdr=open('/tmp/mock/mock5.ass').read().split('[Events]')[0]+"[Events]\nFormat: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text\n"
ev=[]; Y=1300
def add(layer,a,b,style,txt): ev.append(f"Dialogue: {layer},{t(a)},{t(b)},{style},,0,0,0,,{txt}")
POP=r"\fscx90\fscy90\t(0,80,\fscx100\fscy100)"
def fs(w): return r"\fs%d"%int(100*930/w) if w>930 else ""
C=[c for c in chunks('/tmp/claude-0/tv/refl2e3/v1/pkg/e3/word-timings.json',maxc=22) if c['t0']>=2.5]
ACC=[("HOUSE.",TEAL,5),("SUNSET.",SUN,14),("BOWLING BALL.",LEAF,27),("POND.",TEAL,32),("FROGS",LEAF,33),("FACE,",LEAF,40),
     ("LOW.",SUN,53),("FOUND HIM.",GOLD,55),("PICKED MINE.",GOLD,75),("DOMINOES.",LEAF,86),("GOING DOWN.",SUN,91),("SEA MIRROR.",TEAL,101)]
def colour(c):
    txt=c['text']
    for w,col,after in ACC:
        if c['t0']>=after and w in txt and not c.get('acc'):
            c['acc']=1; i=txt.index(w); return txt[:i]+"{"+col+"}"+w+"{"+WH+"}"+txt[i+len(w):]
    return txt
def wt(c,word):
    for w in c['words']:
        if w[0].strip('",.?!')==word: return w[1]
    raise KeyError(word)
def letters(text,cx):
    tot=PB.getlength(text); return [(ch,cx-tot/2+PB.getlength(text[:i])+PB.getlength(ch)/2) for i,ch in enumerate(text)]
def reflect_line(a,b,words,Yl):   # series ending signature: words creep in, a dim ember reflection follows under them
    out=r"{\pos(540,%d)}"%Yl; ref=r"{\pos(540,%d)\org(540,%d)\frx180\blur3%s\alpha&HFF&}"%(Yl+80,Yl+80,EMBER)
    for w in words:
        ti=int((w[1]-a)*1000)
        out+=r"{\alpha&HFF&\blur4\t(%d,%d,\alpha&H00&)\t(%d,%d,\blur0)}"%(ti,ti+220,ti,ti+260)+w[0]+" "
        ref+=r"{\alpha&HFF&\t(%d,%d,\alpha&H58&)}"%(ti+120,ti+520)+w[0]+" "
    add(0,a,b,"Cap",out.rstrip()); add(0,a,b,"Cap",ref.rstrip())
MOVE=[]; YEND=float(sys.argv[1]) if len(sys.argv)>1 else Y
for i,c in enumerate(C):
    txt=c['text']; a,b=c['t0'],c['t1']
    if txt=="DOWN LIKE PINS.":          # SIGNATURE (the roll): the letters of PINS get knocked over one after another
        tot="DOWN LIKE PINS."; L=letters(tot,540); p0=wt(c,"PINS")
        add(0,a,b,"Cap",r"{\pos(540,%d)%s}DOWN LIKE {\alpha&HFF&}PINS."%(Y,POP))
        for k,(ch,cx) in enumerate(L[10:]):
            st=int((p0-a)*1000)+180+90*k; rz=-(70+8*k)
            add(1,a,b+0.3,"Cap",r"{\an2%s\pos(%d,%d)\org(%d,%d)\t(%d,%d,\frz%d)\t(%d,%d,\alpha&HFF&)}"%(LEAF,cx,Y+36,cx+18,Y+36,st,st+260,rz,st+700,st+950)+ch)
        continue
    if txt=='THE TREE SAID "OW."':      # small touch: OW in bark brown with one quick squash
        o=int((wt(c,"OW")-a)*1000)
        add(0,a,b,"Cap",r'{\pos(540,%d)%s}THE TREE SAID {%s\t(%d,%d,\fscx125\fscy80)\t(%d,%d,\fscx100\fscy100)}"OW."'%(Y,POP,BARK,o,o+90,o+90,o+220)); continue
    if txt=='"KNEEL," I SAID.':         # BIG WORD on the caption line, warm sunset glow
        d0=wt(c,"KNEEL"); s0=wt(c,"I")
        for lay,extra in ((1,r"\3c&H003C96FF&\blur12\bord16\fs220"),(2,r"\bord0\fs220")):
            add(lay,d0,s0+0.25,"Glow",r"{\pos(540,%d)%s\fscx70\fscy70\t(0,120,\fscx106\fscy106)\t(120,240,\fscx100\fscy100)\t(240,900,\fscx104\fscy104)\fad(40,120)}KNEEL."%(Y,extra))
        add(0,s0,b,"Cap",r"{\pos(540,1470)%s}I SAID."%POP); continue
    if txt=="THE HEAD CLICKED ON,":     # small touch: CLICKED snaps down onto the line
        k0=int((wt(c,"CLICKED")-a)*1000)
        add(0,a,b,"Cap",r"{\pos(540,%d)%s}THE HEAD {\alpha&HFF&}CLICKED{\alpha&H00&} ON,"%(Y,POP))
        add(1,a,b,"Cap",r"{\move(540,%d,540,%d,%d,%d)\alpha&HFF&\t(%d,%d,\alpha&H00&)%s}{\alpha&HFF&}THE HEAD {\alpha&H00&}CLICKED{\alpha&HFF&} ON,"%(Y-70,Y,k0,k0+90,k0,k0+40,GOLD)); continue
    if txt=="TALLER THAN":              # SIGNATURE (he stands up): TALLER stretches up past the line
        s0=int((wt(c,"TALLER")-a)*1000)
        add(0,a,b,"Cap",r"{\pos(540,%d)%s}{\alpha&HFF&}TALLER{\alpha&H00&} THAN"%(Y,POP))
        add(1,a,b,"Cap",r"{\an2\move(540,%d,540,%d,%d,%d)%s\t(%d,%d,\fscy200)}TALLER{\alpha&HFF&} THAN"%(Y+50,Y+95,s0,s0+520,LEAF,s0,s0+520)); continue
    if txt=="THAN MINE.": b=109.85        # then the villain's laugh plays with no caption

    px,py=540,Y
    for (r0,r1,(qx,qy)) in MOVE:
        if a<r1 and b>r0: px,py=qx,qy
    add(0,a,b,"Cap",r"{\pos(%d,%d)%s%s}"%(px,py,POP,fs(c['w']))+colour(c))
# ending signature on the added narrator line (v6 ending): words creep in, a dim ember reflection follows
reflect_line(111.10,113.4,[("AND",111.10,0),("IT",111.32,0),("HAD",111.52,0),("TIANNA.",112.37,0)],int(YEND))
open('/tmp/claude-0/tv/refl2e3/v1/fin/caps.ass','w').write(hdr+"\n".join(ev)+"\n"); print(len(ev),'events')

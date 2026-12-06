# E6 "My Reflection Is the Whole Sky" (season finale) captions, approved v6 rule + the rarity slot-spin overlay.
# Output: /tmp/claude-0/tv/refl2e6/v1/fin/caps.ass
import random, sys
sys.path.insert(0,'/tmp/claude-0/tv/caps6'); from chunks import chunks
random.seed(6)
def t(x):
    x=max(0,x); h=int(x//3600); m=int(x%3600//60); s=x%60; return f"{h}:{m:02d}:{s:05.2f}"
TEAL=r"\c&H00E1E65A&"; GOLD=r"\c&H005ACDFF&"; WH=r"\c&H00FFFFFF&"; SUN=r"\c&H003C96FF&"; SKYC=r"\c&H00FFDCA0&"
EMBER=r"\c&H004A5AFF&\3c&H00101060&"
END=104.25
hdr=open('/tmp/mock/mock5.ass').read().split('[Events]')[0]+"[Events]\nFormat: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text\n"
ev=[]; Y=1300; RY=800   # RY: the rarity numbers sit over the lake centre, well above the caption line
def add(layer,a,b,style,txt): ev.append(f"Dialogue: {layer},{t(a)},{t(min(b,END))},{style},,0,0,0,,{txt}")
POP=r"\fscx90\fscy90\t(0,80,\fscx100\fscy100)"
def fs(w): return r"\fs%d"%int(100*930/w) if w>930 else ""
C=[c for c in chunks('/tmp/claude-0/tv/refl2e6/v1/pkg/e6/word-timings.json',maxc=22) if c['t0']>=2.5]
ACC=[("SKY.",SKYC,3),("GOLD.",GOLD,10),("WARM,",SUN,14),("EVERYWHERE.",SUN,26),("RED-EYED",EMBER,32),("SUN GOES.",SUN,51),
     ("WIND",TEAL,54),("FOURTEEN",TEAL,66),("WRUNG",TEAL,75),("GLOW.",GOLD,86),("EVERYTHING.",SUN,103)]
def colour(c):
    txt=c['text']
    for k,(w,col,after) in enumerate(ACC):
        if c['t0']>=after and w in txt and not c.get('acc') and not ACC[k][2]<0:
            c['acc']=1; ACC[k]=(w,col,-1); i=txt.index(w); glow=r"\blur1" if col==EMBER else ""
            return txt[:i]+"{"+col+glow+"}"+w+"{"+WH+r"\3c&H00000000&\blur0}"+txt[i+len(w):]
    return txt
def big(a,b,word,glowc,fsz,extra_in=r"\fscx70\fscy70\t(0,140,\fscx106\fscy106)\t(140,260,\fscx100\fscy100)",fill="",y=Y):
    for lay,ex in ((1,r"\3c%s\blur12\bord16\fs%d"%(glowc,fsz)),(2,r"\bord0\fs%d%s"%(fsz,fill))):
        add(lay,a,b,"Glow",r"{\pos(540,%d)%s%s\fad(40,180)}%s"%(y,ex,extra_in,word))
for i,c in enumerate(C):
    txt=c['text']; a,b=c['t0'],c['t1']
    if txt=="AND BURST INTO MIST.":         # the line itself turns to mist and drifts up (as in E5)
        m0=int((c['words'][-1][1]-a)*1000)+150
        add(0,a,b+0.4,"Cap",r"{\move(540,%d,540,%d,%d,%d)%s\t(%d,%d,\blur10\alpha&HFF&)}AND BURST INTO MIST."%(Y,Y-90,m0,m0+800,POP,m0,m0+800)); continue
    if txt=="THE WHOLE SKY.":            # SIGNATURE 1: sky-blue glow, rises gently
        for lay,ex in ((1,r"\3c&H00FFD090&\blur14\bord16\fs150"),(2,r"\bord0\fs150")):
            add(lay,a,b+0.2,"Glow",r"{\move(540,%d,540,%d,0,1200)%s\fscx80\fscy80\t(0,220,\fscx100\fscy100)\fad(60,200)}THE WHOLE SKY."%(Y+20,Y-20,ex))
        continue
    if txt=='"HE JUST GOT BIGGER."':     # SIGNATURE 2: the line grows while he says it
        add(0,a,b+0.15,"Cap",r'{\pos(540,%d)\fscx90\fscy90\t(0,80,\fscx100\fscy100)\t(400,1100,\fscx118\fscy118)}"HE JUST GOT {%s\3c&H00103050&\blur1}BIGGER.{%s\3c&H00000000&\blur0}"'%(Y,GOLD,WH)); continue
    if txt=="BIG AS THE SUN.":           # SIGNATURE 3: gold sun glow
        big(a,b+0.25,"BIG AS THE SUN.","&H0030B4FF&",150,fill=r"\c&H00B4F0FF&\bord3\3c&H00103050&"); continue
    if txt=="WASHED THE RED":            # RED washes from ember to white, like chalk in the rain
        add(0,a,b,"Cap",r"{\pos(540,%d)%s}WASHED THE {%s\blur1.5\t(150,650,\c&H00FFFFFF&\3c&H00000000&\blur0)}RED"%(Y,POP,EMBER)); continue
    if txt=="ONE IN INFINITY.":          # the overlay is the signature here; keep the caption plain
        add(0,a,b,"Cap",r"{\pos(540,%d)%s}ONE IN INFINITY."%(Y,POP)); continue
    if txt=="THAN EVERYTHING.":          # last line holds to the end
        add(0,a,END,"Cap",r"{\pos(540,%d)%s}"%(Y,POP)+colour(c)); continue
    add(0,a,b,"Cap",r"{\pos(540,%d)%s%s}"%(Y,POP,fs(c['w']))+colour(c))
# ---- RARITY OVERLAY (shots 33-36): 1 IN 10,000,000 -> slot spin -> zeros melt -> 1 IN ∞ (over-the-top rainbow) ----
W={w[0].strip('",.?!').upper():w for w in []}
words=[w for c in C for w in c['words']]
def wtime(word,after):
    for w in words:
        if w[1]>=after and w[0].strip('",.?!').upper()==word: return w[1]
    raise KeyError(word)
t_one=wtime("ONE",92.0); t_num=wtime("NUMBERS",93.0); t_zero=wtime("EVERY",95.9); t_inf=wtime("ONE",98.0)
RB=r"\3c&H00FF60C0&"   # magenta-violet outer glow for the rarity text
def rare(a,b,txt,extra=""):
    add(3,a,b,"Glow",r"{\pos(540,%d)\fs175\bord18\blur12%s%s}%s"%(RY,RB,extra,txt))
    add(4,a,b,"Glow",r"{\pos(540,%d)\fs175\bord3\3c&H00401040&%s}%s"%(RY,extra,txt))
rare(t_one,t_num,"1 IN 10,000,000",r"\fad(120,0)\fscx80\fscy80\t(0,160,\fscx100\fscy100)")
# slot spin: the digits change faster and faster
tt=t_num; step=0.11
while tt<t_zero-0.02:
    n=random.randint(10_000_000,99_999_999); s="1 IN {:,}".format(n)
    e=min(tt+step,t_zero); rare(tt,e,s,r"\frx%d"%random.choice([0,8,-8])); tt=e; step=max(0.045,step*0.93)
# zeros melt: the number squeezes together and blurs into one shape
add(3,t_zero,t_inf,"Glow",r"{\pos(540,%d)\fs175\bord18\blur12%s\t(0,%d,\fsp-16\fscx84\blur18)}1 IN 10,000,000"%(RY,RB,int((t_inf-t_zero)*1000)))
add(4,t_zero,t_inf,"Glow",r"{\pos(540,%d)\fs175\bord3\3c&H00401040&\t(0,%d,\fsp-16\fscx84\blur1.5)}1 IN 10,000,000"%(RY,int((t_inf-t_zero)*1000)))
# 1 IN ∞: white flash pop, rainbow colour cycle, big glow, holds until the next shot
cyc=["&H004040FF&","&H0000A5FF&","&H0000FFFF&","&H0040FF40&","&H00FF9040&","&H00FF40A0&"]
col=""; k=0; t0=0
while t0<2000:
    col+=r"\t(%d,%d,\1c%s)"%(t0,t0+160,cyc[k%6]); t0+=160; k+=1
endinf=wtime("MY",99.9)
add(3,t_inf,endinf,"Glow",r"{\pos(540,%d)\fs280\bord26\blur20\3c&H00FFFFFF&\fscx40\fscy40\t(0,180,\fscx118\fscy118)\t(180,320,\fscx100\fscy100)\fad(0,250)}1 IN ∞"%RY)
add(4,t_inf,endinf,"Glow",r"{\pos(540,%d)\fs280\bord4\3c&H00402020&\fscx40\fscy40\t(0,180,\fscx118\fscy118)\t(180,320,\fscx100\fscy100)%s\fad(0,250)}1 IN ∞"%(RY,col))
open('/tmp/claude-0/tv/refl2e6/v1/fin/caps.ass','w').write(hdr+"\n".join(ev)+"\n"); print(len(ev),'events', round(t_one,2),round(t_num,2),round(t_zero,2),round(t_inf,2),round(endinf,2))

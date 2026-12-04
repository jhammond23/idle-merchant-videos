import math, random
from PIL import ImageFont
random.seed(12)
O=52.0
def t(x):
    x=max(0,x-O); m=int(x//60); s=x%60
    return f"0:{m:02d}:{s:05.2f}"
TEAL=r"\c&H00E1E65A&"; WH=r"\c&H00FFFFFF&"; BUB=r"\c&H00FFF0D8&"
hdr=open('/tmp/mock/mock5.ass').read().split('[Events]')[0]+"[Events]\nFormat: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text\n"
ev=[]; Y=1300
_r=sum(ImageFont.truetype('/root/.fonts/Poppins-ExtraBold.ttf',1000).getmetrics())/1000
PB=ImageFont.truetype('/root/.fonts/Poppins-ExtraBold.ttf',round(100/_r))
def add(layer,a,b,style,txt): ev.append(f"Dialogue: {layer},{t(a)},{t(b)},{style},,0,0,0,,{txt}")
POP=r"\fscx90\fscy90\t(0,80,\fscx100\fscy100)"
def cap(a,b,txt,y=Y,pop=True): add(0,a,b,"Cap",r"{\pos(540,%d)%s}"%(y,POP if pop else "")+txt)
C=lambda col,w: "{"+col+"}"+w+"{"+WH+"}"
def letters_at(text,font,cx):
    total=font.getlength(text); return [(ch,cx-total/2+font.getlength(text[:i])+font.getlength(ch)/2) for i,ch in enumerate(text)]
def circle(d): r=d/2; return "m 0 %g b 0 %g %g 0 %g 0 b %g 0 %g %g %g %g b %g %g %g %g %g %g b %g %g 0 %g 0 %g"%(r,r*0.45,r*0.45,r,r*1.55,d,r*0.45,d,r,d,r*1.55,r*1.55,d,r,d,r*0.45,d,d*0.775,r)

# --- Scene 1 (underwater loss): plain lines; only the key word WATER moves, gently, like it's underwater
cap(52.21,52.89,"I COULDN'T BEAT IT")
line="IN THE WATER."
add(0,52.89,53.62,"Cap",r"{\pos(540,%d)}IN THE {\alpha&HFF&}WATER."%Y)
s=52.89
while s<53.62:
    e=min(53.62,s+0.05); u=s-52.89
    dy=-10*math.sin(2*math.pi*1.2*u); dx=4*math.sin(2*math.pi*0.8*u)
    add(1,s,e,"Cap",r"{\pos(%d,%d)\blur1}{\alpha&HFF&}IN THE {\alpha&H00&%s}WATER."%(540+dx,Y+dy,TEAL)); s=e
# --- The idea: words arrive one at a time as he says them (pacing, not decoration)
words=["SO","I","GOT","RID","OF","THE","WATER."]; tw=[53.68,53.83,53.89,54.05,54.26,54.35,54.42]
out=r"{\pos(540,%d)}"%Y
for w,x in zip(words,tw):
    ti=int((x-53.68)*1000); col=TEAL if w=="WATER." else WH
    out+=r"{%s\alpha&HFF&\blur6\t(%d,%d,\alpha&H00&)\t(%d,%d,\blur0)}"%(col,ti,ti+60,ti,ti+150)+w+" "
add(0,53.68,54.98,"Cap",out.rstrip())
# --- BIG WORD: DRINK. lands right on the caption line, sea glow, no extra decoration
for lay,extra in ((1,r"\3c&H00E1E65A&\blur12\bord16\fs230"),(2,r"\bord0\fs230")):
    add(lay,55.02,55.86,"Glow",r"{\pos(540,%d)%s\fscx70\fscy70\t(0,120,\fscx106\fscy106)\t(120,240,\fscx100\fscy100)\t(240,840,\fscx104\fscy104)\fad(40,0)}DRINK."%(Y,extra))
cap(55.62,56.25,"I SAID.",y=1475)
cap(56.35,56.91,"MY REFLECTION")
cap(56.91,57.82,"OPENED HIS MOUTH.")
cap(57.89,58.70,"AND HE DRANK.")
# --- SIGNATURE (scene 2): SLURRRRP letters ride the stream up into his mouth, curving, never crossing the captions
def slurp(start,stagger,dur,src,mid,mouth):
    for i,ch in enumerate("SLURRRRP"):
        a=start+i*stagger; m=a+dur*0.45; b=a+dur; rz=random.choice([-1,1])
        j=random.randint(-18,18)
        add(4,a,m,"Sfx",r"{\an5\move(%d,%d,%d,%d)\fscx125\fscy125\frz0\t(\fscx85\fscy85\frz%d)}"%(src[0]+j,src[1]+j,mid[0]+j,mid[1],rz*40)+ch)
        add(4,m,b,"Sfx",r"{\an5\move(%d,%d,%d,%d)\fscx85\fscy85\frz%d\t(\fscx12\fscy12\frz%d)\t(%d,%d,\alpha&HFF&)}"%(mid[0]+j,mid[1],mouth[0],mouth[1],rz*40,rz*220,int((b-m)*600),int((b-m)*1000))+ch)
slurp(58.45,0.07,0.50,(120,1100),(150,850),(534,645))   # close shot
slurp(59.45,0.09,0.62,(110,1120),(200,880),(564,696))   # wide shot
slurp(60.30,0.09,0.62,(110,1120),(200,880),(564,696))
cap(58.77,59.42,"LIKE A KID WITH")
cap(59.42,60.98,r"{\fs88}THE WORLD'S BIGGEST "+C(TEAL,"MILKSHAKE."))
cap(61.11,61.86,"THE WHOLE "+C(TEAL,"SEA"))
cap(61.86,62.58,"WENT DOWN.")
cap(62.67,64.08,"FISH FLOPPED ON THE SAND.")
cap(64.19,65.06,"AND EVERY BUBBLE")
# --- small in-world touch: POPPED. breaks into a few bubbles
add(0,65.06,65.62,"Cap",r"{\pos(540,%d)%s%s\t(260,520,\alpha&HFF&\blur3)}POPPED."%(Y,POP,BUB))
for k in range(10):
    a=65.30+random.random()*0.15; x=540+random.randint(-200,200); d=random.choice([22,30,40,50])
    add(3,a,a+0.8,"Shape",r"{\an5\move(%d,%d,%d,%d)\1c&H00FFF0E0&\3c&H00FFFFFF&\bord2\1a&HC0&\3a&H30&\t(450,800,\alpha&HFF&)\p1}"%(x,Y+random.randint(-15,15),x+random.randint(-40,40),Y-random.randint(90,140))+circle(d)+r"{\p0}")
cap(65.70,66.95,"FOURTEEN REFLECTIONS.")
# --- SIGNATURE (scene 3): FREE. rises like the sun in the open space above the crowd (only clear spot in this shot)
FY=190
def rays(n,L,w):
    out=[]
    for i in range(n):
        a=2*math.pi*i/n; ca,sa=math.cos(a),math.sin(a); px,py=-sa,ca
        out.append("m %d %d l %d %d l %d %d"%(L+w*px,L+w*py,L-w*px,L-w*py,L+L*ca,L+L*sa))
    return " ".join(out)
add(0,67.08,67.90,"Shape",r"{\an5\pos(540,%d)\org(540,%d)\clip(0,0,1080,238)\1c&H0060D0FF&\bord0\blur12\alpha&HFF&\t(0,220,\alpha&H80&)\fscx50\fscy50\t(0,800,\fscx100\fscy100\frz18)\p1}"%(FY,FY)+rays(14,360,24)+r"{\p0}")
for lay,extra in ((1,r"\3c&H0040B8FF&\blur14\bord18\fs230"),(2,r"\bord0\fs230")):
    add(lay,67.08,67.90,"Glow",r"{%s\move(540,%d,540,%d,0,300)\fscx75\fscy75\t(0,180,\fscx106\fscy106)\t(180,320,\fscx100\fscy100)\fad(80,0)}FREE."%(extra,FY+60,FY))
add(3,67.08,67.90,"Glow",r"{\fs230\bord0\c&H00C8F4FF&\move(540,%d,540,%d,0,300)\fscx75\fscy75\t(0,180,\fscx106\fscy106)\t(180,320,\fscx100\fscy100)\clip(220,40,260,340)\t(260,660,\clip(840,40,880,340))}FREE."%(FY+60,FY))
for k in range(18):
    a=67.15+random.random()*0.45; x=540+random.randint(-300,300); d=random.choice([8,10,14,18])
    add(3,a,a+0.65,"Shape",r"{\an5\move(%d,%d,%d,%d)\1c&H00A0E8FF&\3c&H00FFFFFF&\bord1\blur1\t(320,650,\alpha&HFF&)\p1}"%(x,FY+random.randint(-10,40),x+random.randint(-20,20),FY-random.randint(110,180))+circle(d)+r"{\p0}")
open('/tmp/mock/mock6.ass','w').write(hdr+"\n".join(ev)+"\n"); print(len(ev),'events')

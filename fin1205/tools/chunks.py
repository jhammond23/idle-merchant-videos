# Split voiced lines into caption chunks timed to words (shared by every episode)
import json, re, math, itertools
from PIL import ImageFont
_r=sum(ImageFont.truetype('/root/.fonts/Poppins-ExtraBold.ttf',1000).getmetrics())/1000
PB=ImageFont.truetype('/root/.fonts/Poppins-ExtraBold.ttf',round(100/_r))
FN={'THE','A','AN','OF','TO','IN','AT','ON','HIS','MY','HER','ITS','AND','WITH','LIKE','IS','WAS','HAD','FOR','BUT','THAN','INTO','RIGHT','EVERY'}
def _best_split(ws,maxc):
    n=len(ws); L=lambda a,b: len(' '.join(w[0] for w in ws[a:b]))
    best=None
    for k in range(1,n+1):
        for cuts in itertools.combinations(range(1,n),k-1):
            b=(0,)+cuts+(n,); parts=[(b[i],b[i+1]) for i in range(k)]
            m=max(L(a,c) for a,c in parts)
            pen=sum(3 for a,c in parts[:-1] if re.sub(r'\W','',ws[c-1][0].upper()) in FN)+sum(6 for a,c in parts if c-a==1 and L(a,c)<9)+sum(4 for a,c in parts if c-a==2 and L(a,c)<8)+9*(k-1)
            score=(m>maxc)*100+m+pen
            if best is None or score<best[0]: best=(score,parts)
    return [ws[a:c] for a,c in best[1]]
def chunks(wt_path, maxc=20):
    d=json.load(open(wt_path)); W=d['words']; k=0; out=[]
    for (ls,le,text) in d['lines']:
        toks=text.split(); ws=[]
        for t in toks:   # a hyphenated token ("red-eyed") covers several aligned words
            n=max(1,len([p for p in re.split(r'[-\u2014]',t) if re.search('[A-Za-z0-9]',p)]))
            ws.append((t,W[k][1],W[k+n-1][2])); k+=n
        phrases=[]; cur=[]
        for w in ws:
            cur.append(w)
            if re.search(r'[.,?!]"?$',w[0]): phrases.append(cur); cur=[]
        if cur: phrases.append(cur)
        merged=[]
        for p in phrases:   # glue tiny phrases ("IT.", "SO TODAY,") onto a neighbour when it fits
            t=' '.join(w[0] for w in p)
            if merged and len(t)<=7 and len(' '.join(w[0] for w in merged[-1]+p))<=maxc+2: merged[-1]=merged[-1]+p
            else: merged.append(p)
        for p in merged:
            for part in (_best_split(p,maxc) if len(' '.join(w[0] for w in p))>maxc else [p]):
                out.append(dict(t0=part[0][1],t1e=part[-1][2],text=' '.join(w[0] for w in part).upper(),words=[(w[0].upper(),w[1],w[2]) for w in part]))
    for i,c in enumerate(out):
        nxt=out[i+1]['t0'] if i+1<len(out) else c['t1e']+0.6
        c['t1']=min(nxt, c['t1e']+0.45); c['w']=PB.getlength(c['text'])
    return out
if __name__=='__main__':
    import sys
    for i,c in enumerate(chunks(sys.argv[1])): print(i, round(c['t0'],2), round(c['t1'],2), c['text'], int(c['w']))

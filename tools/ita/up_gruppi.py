# Raggruppa le righe OCR di Uprising in paragrafi
import json,re
def utile(r):
    return r['cf']>=25 and sum(c.isalpha() for c in r['t'])>=2
def paragrafi(rr):
    rr=[dict(r,i=i) for i,r in enumerate(rr) if utile(r)]
    rr.sort(key=lambda r:(r['b'][1],r['b'][0]))
    gruppi=[]
    for r in rr:
        x0,y0,x1,y1=r['b']; cap=r['cap']
        meglio=None
        for g in gruppi:
            u=g[-1]; ux0,uy0,ux1,uy1=u['b']
            if u['p']!=r['p']: continue
            gap=y0-uy1
            if gap<-cap*0.5 or gap>cap*0.85: continue
            if abs(u['cap']-cap)>max(4,cap*0.3): continue
            ov=min(x1,ux1)-max(x0,ux0)
            cx=(x0+x1)/2; ucx=(ux0+ux1)/2
            if ov<=0 and abs(cx-ucx)>cap*3: continue
            meglio=g; break
        if meglio: meglio.append(r)
        else: gruppi.append([r])
    return gruppi
def testo(g):
    t=' '.join(r['t'] for r in g)
    return re.sub(r'\s+',' ',t).strip()
if __name__=='__main__':
    R=json.load(open('righe_up.json'))
    import sys
    for f in sorted(R):
        if len(sys.argv)>1 and not any(a in f for a in sys.argv[1:]): continue
        print('#',f)
        for g in paragrafi(R[f]['r']):
            print('   [%s] %s'%(','.join(str(r['i']) for r in g),testo(g)))

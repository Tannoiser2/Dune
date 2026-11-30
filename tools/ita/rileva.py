# Trova le righe di testo delle carte per componenti connesse (niente icone), poi le legge con tesseract.
import sys,os,json,glob
import numpy as np, cv2
from PIL import Image
import pytesseract
from concurrent.futures import ProcessPoolExecutor
B='/home/claude/materiale/orig_en/'
def maschere(rgb):
    g=cv2.cvtColor(rgb,cv2.COLOR_RGB2GRAY).astype(np.int16)
    hsv=cv2.cvtColor(rgb,cv2.COLOR_RGB2HSV)
    k=max(15,(rgb.shape[1]//22)|1)
    bg=cv2.medianBlur(g.astype(np.uint8),k).astype(np.int16)
    d=g-bg
    sat=hsv[...,1].astype(np.int16)
    chiaro=((d>32)&(g>140)&(sat<80)).astype(np.uint8)
    scuro=((d<-32)&(g<135)&(sat<120)).astype(np.uint8)
    return chiaro,scuro
def righe(m,W,pol):
    n,lab,st,_=cv2.connectedComponentsWithStats(m,8)
    s=W/373.0
    ok=np.zeros(n,np.uint8)
    for i in range(1,n):
        x,y,w,h,a=st[i]
        if h<3*s or h>24*s or w>30*s or a<4: continue
        ok[i]=1
    tieni=ok[lab]
    kw=max(3,int(round(6.5*s)))
    dil=cv2.dilate(tieni,np.ones((1,kw),np.uint8))
    n2,lab2,st2,_=cv2.connectedComponentsWithStats(dil,8)
    par=[]
    for i in range(1,n2):
        x,y,w,h,a=st2[i]
        sub=(lab2[y:y+h,x:x+w]==i)&(tieni[y:y+h,x:x+w]>0)
        ids=np.unique(lab[y:y+h,x:x+w][sub])
        if h>26*s or h<4*s: continue
        xs=np.where(sub.any(0))[0]; ys=np.where(sub.any(1))[0]
        par.append([int(x+xs[0]),int(y+ys[0]),int(x+xs[-1]+1),int(y+ys[-1]+1),[int(j) for j in ids]])
    par.sort()
    fuso=True
    while fuso:
        fuso=False
        for i in range(len(par)):
            for j in range(len(par)):
                if i==j: continue
                p,q=par[i],par[j]
                hp=p[3]-p[1]; hq=q[3]-q[1]; hh=max(hp,hq)
                ov=min(p[3],q[3])-max(p[1],q[1])
                gap=q[0]-p[2]
                pic=min(len(p[4]),len(q[4]))<=2
                gr,pi=(p,q) if len(p[4])>=len(q[4]) else (q,p)
                tl=0.3*(gr[3]-gr[1]); dentro=(not pic) or (pi[1]>=gr[1]-tl and pi[3]<=gr[3]+tl)
                if ov>0.45*min(hp,hq) and -2<=gap<(0.7 if pic else 0.85)*hh and hh<1.8*min(hp,hq)+3 and dentro:
                    par[i]=[min(p[0],q[0]),min(p[1],q[1]),max(p[2],q[2]),max(p[3],q[3]),p[4]+q[4]]
                    del par[j]; fuso=True; break
            if fuso: break
    out=[]
    for p in par:
        w=p[2]-p[0]; h=p[3]-p[1]
        if len(p[4])<4 or w<2.2*h: continue
        hs=sorted(st[j][3] for j in p[4])
        out.append({'b':p[:4],'p':pol,'ids':p[4],'cap':int(hs[int(len(hs)*0.8)])})
    return out,lab
def fai(f):
    im=Image.open(B+f).convert('RGB'); rgb=np.array(im); H,W=rgb.shape[:2]
    ch,sc=maschere(rgb)
    R=[]
    for m,pol in ((ch,'c'),(sc,'s')):
        rr,lab=righe(m,W,pol)
        for r in rr:
            x0,y0,x1,y1=r['b']; p=4
            crop=im.crop((max(0,x0-p),max(0,y0-p),min(W,x1+p),min(H,y1+p)))
            crop=crop.resize((crop.width*4,crop.height*4),Image.LANCZOS).convert('L')
            if pol=='c': crop=Image.eval(crop,lambda v:255-v)
            try:
                d=pytesseract.image_to_data(crop,config='--psm 7',output_type=pytesseract.Output.DICT)
                ws=[(t,float(c)) for t,c in zip(d['text'],d['conf']) if t.strip()]
                t=' '.join(w[0] for w in ws); cf=sum(w[1] for w in ws)/max(1,len(ws))
            except Exception as e: t='';cf=0
            r['t']=t; r['cf']=int(cf); del r['ids']
            R.append(r)
    R.sort(key=lambda r:(r['b'][1]//6,r['b'][0]))
    return f,[W,H],R
if __name__=='__main__':
    fs=[]
    for d in sys.argv[1:] or ('ix','imm','bl'):
        fs+=sorted(os.path.relpath(p,B) for p in glob.glob(B+d+'/*.webp'))
    fs=[f for f in fs if 'tabellone' not in f and 'plancia' not in f]
    with ProcessPoolExecutor(2) as ex: R=list(ex.map(fai,fs))
    json.dump({f:{'size':s,'r':t} for f,s,t in R},open('righe.json','w'))
    for f,s,t in R:
        print('#',f,s)
        for i,r in enumerate(t):
            if r['cf']<25 or sum(c.isalpha() for c in r['t'])<2: continue
            print('  %d %s %s|%s'%(i,r['p'],','.join(map(str,r['b'])),r['t']))

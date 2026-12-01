# ricerca più sensibile delle congiunzioni —OR— / —AND— : gruppi di componenti piccoli, poi OCR del ritaglio
import re,json,glob,os
import numpy as np,cv2,pytesseract
from PIL import Image,ImageOps
from concurrent.futures import ProcessPoolExecutor
B='/home/claude/materiale/orig_en/'
def gruppi(m,s):
    n,lab,st,_=cv2.connectedComponentsWithStats(m.astype(np.uint8),8)
    cc=[st[i] for i in range(1,n) if 1<=st[i][3]<=24*s and st[i][2]<=48*s and st[i][4]>=3]
    cc=sorted(cc,key=lambda c:c[0])
    out=[]
    usati=[False]*len(cc)
    for i,c in enumerate(cc):
        if usati[i]: continue
        g=[c]; usati[i]=True
        cambia=True
        while cambia:
            cambia=False
            x0=min(q[0] for q in g);y0=min(q[1] for q in g);x1=max(q[0]+q[2] for q in g);y1=max(q[1]+q[3] for q in g)
            for j,q in enumerate(cc):
                if usati[j]: continue
                cy=q[1]+q[3]/2
                if y0-3<=cy<=y1+3 and -2<=q[0]-x1<=4*s:
                    g.append(q); usati[j]=True; cambia=True
        x0=min(q[0] for q in g);y0=min(q[1] for q in g);x1=max(q[0]+q[2] for q in g);y1=max(q[1]+q[3] for q in g)
        if 2<=len(g)<=7 and 5*s<=y1-y0<=24*s and 2.0<=(x1-x0)/(y1-y0)<=8:
            out.append([int(x0),int(y0),int(x1),int(y1)])
    return out
def fai(f):
    im=Image.open(B+f).convert('RGB'); rgb=np.array(im); H,W=rgb.shape[:2]; s=max(W/373.0,H/520.0)
    g=cv2.cvtColor(rgb,cv2.COLOR_RGB2GRAY).astype(np.int16); b=cv2.medianBlur(g.astype(np.uint8),max(15,(W//22)|1)).astype(np.int16)
    trovati=[]
    for pol,m in (('c',g-b>18),('s',g-b<-18)):
        for bx in gruppi(m,s):
            x0,y0,x1,y1=bx; p=3
            cr=im.crop((max(0,x0-p),max(0,y0-p),min(W,x1+p),min(H,y1+p))).convert('L')
            cr=cr.resize((cr.width*6,cr.height*6),Image.LANCZOS)
            if pol=='c': cr=ImageOps.invert(cr)
            cr=ImageOps.expand(cr,20,fill=255)
            t=pytesseract.image_to_string(cr,config='--psm 7 -c tessedit_char_whitelist=ORAND-').strip()
            t2=re.sub(r'[^A-Z]','',t)
            if t2 in ('OR','AND','ANO','QR','0R','OOR','ORR','DR'):
                trovati.append([bx,'E' if t2.startswith('AN') else 'O',pol,t])
    return f,trovati
if __name__=='__main__':
    fs=[]
    for d in ('ix','imm','bl'):
        fs+=sorted(os.path.relpath(p,B) for p in glob.glob(B+d+'/*.webp'))
    fs=[f for f in fs if 'tabellone' not in f and 'plancia' not in f]
    vecchio=json.load(open('congiunz2.json')) if os.path.exists('congiunz2.json') else {}
    nuovi=[f for f in fs if f not in vecchio]
    with ProcessPoolExecutor(4) as ex: R=dict(ex.map(fai,nuovi))
    vecchio.update(R); R=vecchio
    json.dump(R,open('congiunz2.json','w'))
    n=0
    for f,r in R.items():
        for x in r: n+=1; print(f,x)
    print(n)

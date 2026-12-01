# Cancella il testo inglese (inpaint) e riscrive l'italiano. Uso: rendi.py [filtro]  -> scrive in out/ e, con --installa, negli assets
import sys,os,json,re
import numpy as np, cv2
from PIL import Image,ImageDraw,ImageFont
from comune import *
from rileva import maschere
TIPI=json.load(open('/home/claude/strumenti/ita/tipi.json'))
CONG=json.load(open('/home/claude/strumenti/ita/congiunz2.json'))
B='/home/claude/materiale/orig_en/'; OUT='/home/claude/strumenti/ita/out/'
FV='/usr/share/fonts/truetype/google-fonts/ofl/montserrat/Montserrat[wght].ttf'
SS=4
_fc={}
def font(px,peso=560):
    k=(int(px*SS),peso)
    if k not in _fc:
        f=ImageFont.truetype(FV,k[0]); f.set_variation_by_axes([peso]); _fc[k]=f
    return _fc[k]
def larg(t,px,peso): return font(px,peso).getlength(t)/SS
def leggi_manuale():
    M={}; cur=None
    for l in open('manuale.txt',encoding='utf8'):
        l=l.rstrip('\n')
        if not l.strip(): continue
        if l.startswith('#'): cur=l[1:].strip().split()[0]+'.webp'; M[cur]=[]; continue
        M[cur].append(l.strip())
    return M
def piccole(m,W):
    n,lab,st,_=cv2.connectedComponentsWithStats(m,8); s=W/373.0
    ok=np.zeros(n,np.uint8)
    for i in range(1,n):
        x,y,w,h,a=st[i]
        if h<=26*s and w<=34*s: ok[i]=1
    return ok[lab]
def cancella(rgb,M,box,pol,marg=2,est=True):
    H,W=rgb.shape[:2]; x0,y0,x1,y1=box
    x0=max(0,x0-marg);y0=max(0,y0-marg);x1=min(W,x1+marg);y1=min(H,y1+marg)
    m=np.zeros((H,W),np.uint8); m[y0:y1,x0:x1]=M[pol][y0:y1,x0:x1]
    px=rgb[m>0]
    col=None
    if len(px)>5:
        g=px.astype(int).sum(1); sel=px[g>=np.percentile(g,60)] if pol in 'ct' else px[g<=np.percentile(g,40)]
        col=tuple(int(v) for v in np.median(sel,0))
    pp={'c':'C','s':'S'}.get(pol)
    if pp: m[y0:y1,x0:x1]|=M[pp][y0:y1,x0:x1]
    if est:
        cap=max(6,(box[3]-box[1])); e=int(cap*0.6); ev=int(cap*0.3)
        X0=max(0,x0-e);Y0=max(0,y0-1);X1=min(W,x1+e);Y1=min(H,y1+ev)
        sub=M[pol][Y0:Y1,X0:X1].copy()
        n,lab,st,_=cv2.connectedComponentsWithStats(sub,8)
        for i in range(1,n):
            x,y,w,h,a=st[i]
            if w<=cap*0.42 and h<=cap*0.6: m[Y0:Y1,X0:X1][lab==i]=1
    md=cv2.dilate(m,np.ones((5,5),np.uint8))
    return md,col
def scrivi(img,righe_t,cx,cy,px,peso,col,passo,allinea='c',x_sin=0,x_des=0):
    # righe_t: lista di stringhe; disegna con sovracampionamento
    W,H=img.size
    lay=Image.new('RGBA',(W*SS,H*SS),(0,0,0,0)); d=ImageDraw.Draw(lay)
    f=font(px,peso)
    asc=px*0.72
    tot=passo*(len(righe_t)-1)+asc
    y=cy-tot/2
    for t in righe_t:
        w=f.getlength(t)/SS
        x=cx-w/2 if allinea=='c' else (x_sin if allinea=='s' else x_des-w)
        d.text((x*SS,(y+asc)*SS),t,font=f,fill=col+(255,),anchor='ls')
        y+=passo
    lay=lay.resize((W,H),Image.LANCZOS)
    img.alpha_composite(lay)
def scrivi_maiuscoletto(img,t,x,ybase,px,col,maxw,centro=None,peso=520,rap=0.80):
    # maiuscoletto: iniziali grandi, resto piccolo
    def pezzi(px):
        out=[];w=0
        for parola in t.split(' '):
            for k,ch in enumerate(parola):
                grande=(k==0 and (ch.isupper() or ch.isdigit() or ch in '"«')) or ch.isdigit() or (ch.isupper() and parola.isupper())
                p=px if grande else px*rap
                f=font(p,peso if grande else peso+60)
                c=ch.upper()
                out.append((c,f,w)); w+=f.getlength(c)/SS+px*0.035
            w+=px*0.30
        return out,w-px*0.30
    pz,w=pezzi(px)
    while w>maxw and px>4:
        px*=0.97; pz,w=pezzi(px)
    W,H=img.size
    lay=Image.new('RGBA',(W*SS,H*SS),(0,0,0,0)); d=ImageDraw.Draw(lay)
    x0=x if centro is None else centro-w/2
    for c,f,dx in pz: d.text(((x0+dx)*SS,ybase*SS),c,font=f,fill=col+(255,),anchor='ls')
    img.alpha_composite(lay.resize((W,H),Image.LANCZOS))
def impagina(t,px,peso,maxw,nmax):
    par=t.split(' '); righe=[]; cur=''
    for p in par:
        if p=='/': righe.append(cur); cur=''; continue
        prova=(cur+' '+p).strip()
        if larg(prova,px,peso)<=maxw or not cur: cur=prova
        else: righe.append(cur); cur=p
    righe.append(cur)
    return righe
def blocco(img,testo,boxes,caps,col,peso,W,allinea,extra=1.10,maxw=None):
    x0=min(b[0] for b in boxes);y0=min(b[1] for b in boxes);x1=max(b[2] for b in boxes);y1=max(b[3] for b in boxes)
    cap=sorted(caps)[len(caps)//2]
    px=cap/0.70
    n=len(set(b[1]//max(4,int(cap*0.6)) for b in boxes))
    ys=sorted(set(b[1] for b in boxes))
    passo=(max(ys)-min(ys))/(n-1) if n>1 else px*1.28
    if passo<px*1.05: passo=px*1.25
    cx=(x0+x1)/2; cy=(y0+y1)/2
    mw=maxw or (min((x1-x0)*(extra if len(boxes)>1 else 1.7)+4, 2*min(cx-W*0.035,W*0.965-cx)) if allinea=='c' else ((x1-x0)*extra+6 if len(boxes)>1 else max((x1-x0)*1.6,W*0.5)))
    if allinea=='s': mw=min(mw,W*0.975-x0)
    elif allinea=='d': mw=min(mw,x1-W*0.025)
    forz='/' in testo.split(' ')
    while True:
        rr=impagina(testo,px,peso,mw,n)
        troppo=max(larg(r,px,peso) for r in rr)>mw+0.5
        if (len(rr)<=n or (len(rr)==n+1 and n>=3 and False)) and not troppo: break
        if len(rr)<=n+1 and not troppo and px*1.25*len(rr)<= (y1-y0)+px*0.9: passo=min(passo,px*1.22); break
        px*=0.96
        if px<cap/0.70*0.62: break
    passo=min(passo,px*1.45) if len(rr)>n else passo
    scrivi(img,rr,cx,cy,px,peso,col,passo,allinea,x0,x1)
def fai(f,R,M,installa=False):
    im=Image.open(B+f).convert('RGB'); rgb=np.array(im); H,W=rgb.shape[:2]
    ch,sc=maschere(rgb); MK={'c':piccole(ch,W),'s':piccole(sc,W)}
    g0=cv2.cvtColor(rgb,cv2.COLOR_RGB2GRAY).astype(np.int16); b0=cv2.medianBlur(g0.astype(np.uint8),max(15,(W//22)|1)).astype(np.int16)
    MK['C']=piccole((g0-b0>18).astype(np.uint8),W); MK['S']=piccole((g0-b0<-18).astype(np.uint8),W)
    righe=R[f]['r'] if f in R else []
    man=M.get(f,[])
    tb=f.split('/')[1]
    lavori=[]   # (tipo, testo, boxes, caps, pol, opzioni)
    usate=set(); titolo=N.get(f); salta=set(); tit_box=None
    for l in man:
        if l.startswith('T|'): titolo=l[2:] or None; continue
        if l.startswith('TIPO|'): TIPI[f]=l[5:]; continue
        if l.startswith('TB|'): tit_box=[int(v) for v in l[3:].split(',')]; continue
        if l.startswith('-'): salta.update(int(v) for v in l[1:].split(',')); continue
        if l.startswith(('@','!')):
            a,_,t=l[1:].partition('|'); bb,pol=a.split(); bs=[[int(v) for v in q.split(',')] for q in bb.split(';')]; b=bs[0]
            cap=None
            if ':' in pol: pol,cap=pol.split(':'); cap=int(cap)
            lavori.append(('M',t if l[0]=='@' else None,bs,[cap]*len(bs),pol)); continue
        a,_,t=l.partition('|'); tok=a.split('+')
        ids=[int(v) for v in tok if not v.startswith('[')]
        usate.update(ids)
        bx=[];cp=[]
        for v in tok:
            if v.startswith('['): bx.append([int(q) for q in v[1:-1].split(',')]); cp.append(righe[ids[0]]['cap'])
            else: bx.append(righe[int(v)]['b']); cp.append(righe[int(v)]['cap'])
        lavori.append(('r',t if t else None,bx,cp,righe[ids[0]]['p']))
    trig=[]
    for i,r in enumerate(righe):
        if i in usate or i in salta: continue
        if zona_titolo(f,[W,H],r):
            if titolo: trig.append(r)
            continue
        if r['cf']<25 or sum(c.isalpha() for c in r['t'])<2: continue
        ok,t=auto(r['t'])
        if ok and t:
            b=list(r['b'])
            if t in('GILDA SPAZIALE','IMPERATORE'): b[2]+=r['cap']+3; t='<'+t
            lavori.append(('r',t,[b],[r['cap']],r['p']))
    if not any('OPPURE' in (l or '') for l in man) or True:
        for pol_ in ('c','s'):
            raw=MK[pol_.upper()]
            n_,lab_,st_,_=cv2.connectedComponentsWithStats(raw,8)
            tr=[st_[i] for i in range(1,n_) if st_[i][3]<=4 and 7<=st_[i][2]<=34 and st_[i][4]>=st_[i][2]*st_[i][3]*0.6]
            for a in tr:
                for b in tr:
                    gap=b[0]-(a[0]+a[2])
                    if abs(a[1]-b[1])<=2 and 14<=gap<=60 and abs(a[2]-b[2])<=4:
                        yc=a[1]; lett=[st_[i] for i in range(1,n_) if a[0]+a[2]<=st_[i][0] and st_[i][0]+st_[i][2]<=b[0] and st_[i][1]<yc<st_[i][1]+st_[i][3] and st_[i][3]>=6]
                        if 2<=len(lett)<=3 and all(abs(l[3]-lett[0][3])<=2 for l in lett):
                            y0_=min(l[1] for l in lett); y1_=max(l[1]+l[3] for l in lett)
                            bx=[int(a[0]),int(y0_),int(b[0]+b[2]),int(y1_)]
                            if not any(L[0]!='x' and any(abs(q[0]-bx[0])<12 and abs(q[1]-bx[1])<8 for q in L[2]) for L in lavori):
                                lavori.append(('O','—OPPURE—' if len(lett)==2 else '—E—',[bx],[int(y1_-y0_)],pol_))
    # congiunzioni piccole trovate da congiunz2.py
    for bx,k,pol_,_t in CONG.get(f,[]):
        if bx[1]<H*0.11 or (bx[2]-bx[0])<26*W/373: continue
        if any(not (bx[2]<q[0] or bx[0]>q[2] or bx[3]<q[1] or bx[1]>q[3]) for L in lavori for q in L[2]): continue
        if any(not (bx[2]<q[0] or bx[0]>q[2] or bx[3]<q[1] or bx[1]>q[3]) for q in [rr['b'] for rr in righe] if False): continue
        lavori.append(('O','—OPPURE—' if k=='O' else '—E—',[bx],[int((bx[3]-bx[1])*0.85)],pol_))
    vert=[]
    if tb.startswith('leader'):
        if W>=880: vert=[([37,446,62,526],'MAZZO',-90),([839,44,864,180],'SCARTI',90)]
        else: vert=[([32,407,54,481],'MAZZO',-90),([763,47,787,168],'SCARTI',90)]
        if f=='bl/leader_04.webp': vert[1]=([762,80,789,201],'SCARTI',90)
    if f=='bl/ambasciata.webp': vert=[([18,758,52,1048],'AMBASCIATA IXIANA',90)]
    mask=np.zeros((H,W),np.uint8); cols=[]
    # titolo: cancella tutti i bianchi piccoli nella fascia
    tinfo=None
    g_=cv2.cvtColor(rgb,cv2.COLOR_RGB2GRAY).astype(np.int16); hsv_=cv2.cvtColor(rgb,cv2.COLOR_RGB2HSV)
    bg_=cv2.medianBlur(g_.astype(np.uint8),max(15,(W//14)|1)).astype(np.int16)
    MK['t']=piccole(((g_-bg_>20)&(g_>115)&(hsv_[...,1]<95)).astype(np.uint8),W*1.4)
    MK['u']=piccole(((g_-bg_<-25)&(g_<140)).astype(np.uint8),W*1.6)
    tpol='t'
    if titolo and tb.startswith('tech'):
        tit_box=tit_box or [int(W*0.19),int(H*0.055),int(W*0.975),int(H*0.165)]; tpol='u'; trig=[]
    if titolo and not trig and not tit_box and tb.startswith('int'):
        tit_box=[int(W*0.08),int(H*0.07),int(W*0.92),int(H*0.135)]
    if titolo and not trig and not tit_box and tb.startswith('ab_'):
        tit_box=[int(W*0.15),int(H*0.06),int(W*0.85),int(H*0.17)]
    if titolo and not trig and not tit_box and tb.startswith('piter'):
        tit_box=[int(W*0.30),int(H*0.075),int(W*0.95),int(H*0.14)]
    if titolo and (trig or tit_box):
        if tit_box:
            x0,y0,x1,y1=tit_box
            z=np.zeros((H,W),np.uint8); z[y0:y1,x0:x1]=MK[tpol][y0:y1,x0:x1]
            ys,xs=np.where(z>0)
            if len(xs)>20:
                x0,x1=int(xs.min()),int(xs.max())+1; y0,y1=int(np.percentile(ys,1)),int(np.percentile(ys,99))+1
            cap=y1-y0
            if tb.startswith('tech'): cap=int(H*0.072); y1=int(H*0.147); y0=y1-cap; x0=int(W*0.225); x1=max(x1,x0+50)
        else:
            x0=min(r['b'][0] for r in trig);y0=min(r['b'][1] for r in trig);x1=max(r['b'][2] for r in trig);y1=max(r['b'][3] for r in trig)
            cap=max(r['cap'] for r in trig)
        nr=max(1,round((y1-y0)/(cap*1.25)))
        if tb.startswith(('imp','tl','sper')) and tit_box:
            ex=[x0-3,y0-3,max(x1+3,int(W*0.74)),y1+3]
        elif tb.startswith(('imp','tl','sper')):
            if x0>W*0.09: x0=int(W*0.06)
            ex=[min(x0-3,int(W*0.04)),y0-3,max(x1+3,int(W*0.74)),y1+3]
        elif tb.startswith('leader'): ex=[x0-3,y0-3,x1+int(cap*0.4),y1+3]
        elif tb.startswith('tech'): ex=[int(W*0.19),int(H*0.05),int(W*0.98),int(H*0.17)]
        elif tb.startswith('int'): ex=[int(W*0.05),min(y0-3,int(H*0.04)),int(W*0.95),max(y1+3,int(H*0.16))]
        else: ex=[min(x0-3,int(W*0.06)) if not tb.startswith('piter') else min(x0-3,int(W*0.29)),y0-3,max(x1+3,int(W*0.94)),y1+3]
        md,col=cancella(rgb,MK,ex,tpol,est=False)
        mask|=md; tinfo=(x0,y0,x1,y1,cap,nr,col or (255,255,255))
    fatti=[]
    for tipo,t,boxes,caps,pol in lavori:
        col=None
        for b in boxes:
            md,c=cancella(rgb,MK,b,pol,est=(tipo!='M')); mask|=md; col=col or c
        if tipo=='M' and caps[0] is None: caps=[int((boxes[0][3]-boxes[0][1])*0.8)]*len(boxes)
        fatti.append((t,boxes,caps,col or ((250,250,250) if pol=='c' else (40,40,40)),pol))
    tipo_lab=None
    if f in TIPI or tb.startswith(('int','piter')):
        zy0,zy1,zx0,zx1=int(H*0.895),int(H*0.975),int(W*0.08),int(W*0.92)
        g=cv2.cvtColor(rgb,cv2.COLOR_RGB2GRAY).astype(np.int16)
        bg=cv2.medianBlur(g.astype(np.uint8),31).astype(np.int16)
        mm=((g-bg>22)&(g>55)).astype(np.uint8); z=np.zeros_like(mm); z[zy0:zy1,zx0:zx1]=mm[zy0:zy1,zx0:zx1]
        ys,xs=np.where(z>0)
        if len(xs)>40 and f in TIPI:
            px_=rgb[z>0]; gg=px_.astype(int).sum(1); colt=tuple(int(v) for v in np.median(px_[gg>=np.percentile(gg,60)],0))
            y0t,y1t=np.percentile(ys,3),np.percentile(ys,97)
            mask|=cv2.dilate(z,np.ones((5,5),np.uint8))
            nomi_t={'T':'COMPLOTTO','C':'COMBATTIMENTO','F':'FINE PARTITA'}
            tipo_lab=(' / '.join(nomi_t[c] for c in TIPI[f]),(y0t+y1t)/2,y1t-y0t,colt)
    import statistics
    for pol_ in 'cs':
        cc=[c for t,bx,cp,col,p in fatti if p==pol_ and t for c in cp]
        if len(cc)>=2:
            med=statistics.median(cc)
            for k,(t,bx,cp,col,p) in enumerate(fatti):
                if p==pol_ and t and not (t.isupper() and len(t)>3): fatti[k]=(t,bx,[max(c,int(med*0.93)) if c<med*1.6 else c for c in cp],col,p)
    vcol=[]
    for bx,t,ang in vert:
        md,c=cancella(rgb,MK,bx,'C',marg=1,est=False); mask|=md; vcol.append(c or (215,205,185))
    pul=cv2.inpaint(rgb,mask,3,cv2.INPAINT_TELEA)
    img=Image.fromarray(pul).convert('RGBA')
    sin=tb.startswith('leader')
    for t,boxes,caps,col,pol in fatti:
        if t is None: continue
        al='c'; espl=t[:1] in '<>^'
        if t.startswith('<'): al='s'; t=t[1:]
        elif t.startswith('>'): al='d'; t=t[1:]
        elif t.startswith('^'): t=t[1:]
        elif sin: al='s'
        mw=None
        m=re.match(r'\{(\d+)\}',t)
        if m: mw=int(m.group(1)); t=t[m.end():]
        mai=t.isupper() and len(t)>3
        if t in ('—OPPURE—','—E—') and mw is None:
            x0,y0,x1,y1=boxes[0]; e=int((x1-x0)*0.5); gg=cv2.cvtColor(rgb,cv2.COLOR_RGB2GRAY)
            lib=float(gg[y0:y1,max(0,x0-e):x0-2].std())<14 and float(gg[y0:y1,x1+2:min(W,x1+e)].std())<14
            mw=(x1-x0)*(1.75 if lib else 1.12); espl=True
            if not lib and t=='—OPPURE—': t='—O—'
        if al=='c' and len(boxes)==1 and mw is None and not espl:
            x0,y0,x1,y1=boxes[0]; cp=max(8,caps[0]); e=int(cp*1.6)
            gg=cv2.cvtColor(rgb,cv2.COLOR_RGB2GRAY)
            def occ(a,b):
                a=max(0,a); b=min(W,b)
                return float(gg[y0:y1,a:b].std()) if b-a>3 else 99.0
            ds,ss=occ(x1+3,x1+3+e),occ(x0-3-e,x0-3)
            larga=larg(t,cp/0.70,560)>(x1-x0)*1.06
            if larga:
                if ds>22 and ss<14: al='d'
                elif ss>22 and ds<14: al='s'
                elif ds>22 and ss>22: mw=(x1-x0)*1.08+2
        blocco(img,t,boxes,caps,col,600 if mai else 560,W,al,maxw=mw)
    if tinfo:
        x0,y0,x1,y1,cap,nr,col=tinfo
        px=cap/0.70
        if tb.startswith(('imp','tl','sper')):
            scrivi_maiuscoletto(img,titolo,x0,y0+cap,px,col,max(x1-x0,W*0.77-x0))
        elif tb.startswith('leader'):
            scrivi_maiuscoletto(img,titolo,x0,y1,px,col,W*0.86-x0,rap=0.86)
        elif tb.startswith('tech'):
            scrivi_maiuscoletto(img,titolo,x0,y1,px,col,W*0.975-x0,peso=640,rap=1.0)
        else:
            cx=(x0+x1)/2 if tb.startswith('piter') else W/2; cy=(y0+y1)/2
            if tb.startswith('int'): cy=H*0.101; px=min(px,H*0.058); nr=1
            tt=titolo.upper(); pxx=px
            mw=W*0.82 if not tb.startswith('piter') else W*0.66
            if nr==1:
                rr=[tt]
                while larg(tt,pxx,600)>mw and pxx>px*0.62: pxx*=0.97
                if larg(tt,pxx,600)>mw:
                    pxx=px*0.8; rr=impagina(tt,pxx,600,mw,2)
            else:
                rr=impagina(tt,pxx,600,mw,2)
                while (len(rr)>2 or max(larg(r,pxx,600) for r in rr)>mw) and pxx>6: pxx*=0.97; rr=impagina(tt,pxx,600,mw,2)
            scrivi(img,rr,cx,cy,pxx,600,col,pxx*1.3)
    for (bx,t,ang),c in zip(vert,vcol):
        x0,y0,x1,y1=bx; larg_b=x1-x0; alt_b=y1-y0
        fz=ImageFont.truetype('/home/claude/dune/assets/font/Cinzel-Regular.ttf' if os.path.exists('/home/claude/dune/assets/font/Cinzel-Regular.ttf') else '/home/claude/dune/assets/font/Cinzel-Bold.ttf',int(larg_b*0.78*SS))
        sp=larg_b*0.22*SS
        ws=[fz.getlength(ch) for ch in t]; tot=sum(ws)+sp*(len(t)-1)
        while tot>alt_b*0.92*SS:
            fz=ImageFont.truetype(fz.path,int(fz.size*0.95)); ws=[fz.getlength(ch) for ch in t]; sp*=0.95; tot=sum(ws)+sp*(len(t)-1)
        lay=Image.new('RGBA',(int(tot)+8,int(fz.size*1.3)),(0,0,0,0)); d=ImageDraw.Draw(lay); x=4
        for ch,w in zip(t,ws): d.text((x,fz.size*1.05),ch,font=fz,fill=tuple(c)+(255,),anchor='ls'); x+=w+sp
        lay=lay.rotate(ang,expand=True,resample=Image.BICUBIC)
        lay=lay.resize((max(1,lay.width//SS),max(1,lay.height//SS)),Image.LANCZOS)
        img.alpha_composite(lay,(int((x0+x1)/2-lay.width/2),int((y0+y1)/2-lay.height/2)))
    if tipo_lab:
        t,cy,cap,colt=tipo_lab; px=cap/0.70
        while larg(t,px,600)>W*0.86: px*=0.97
        scrivi(img,[t],W/2,cy,px,600,colt,px)
    out=img.convert('RGB')
    os.makedirs(os.path.dirname(OUT+f),exist_ok=True)
    out.save(OUT+f.replace('.webp','.png'))
    if installa: out.save('/home/claude/dune/assets/img/'+f,quality=90,method=6)
if __name__=='__main__':
    R=json.load(open('righe.json')); M=leggi_manuale()
    args=[a for a in sys.argv[1:] if not a.startswith('--')]
    for f in R:
        if args and not any(a in f for a in args): continue
        try: fai(f,R,M,'--installa' in sys.argv)
        except Exception as e:
            import traceback; print('ERR',f); traceback.print_exc()

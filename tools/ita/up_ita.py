# Grafica italiana di Uprising: cancella il testo inglese delle immagini e riscrive l'italiano.
# Uso: up_ita.py [filtro...] [--installa]   -> out_up/<nome>.png e, con --installa, assets/img/up/<nome>.webp
# Le righe vengono dall'OCR (righe_up.json, ocr_up.py). Le traduzioni:
#   up_trad.txt  frasi inglesi (normalizzate) -> italiano, cercate per paragrafo e per riga
#   man_up.txt   istruzioni per immagine: "# nome", "ids|testo", "@x0,y0,x1,y1 pol[:cap]|testo", "!box pol" (solo cancella),
#                "-ids" (non toccare), "T|titolo" (titolo diverso, vuoto = niente titolo), "NOAUTO" (niente traduzioni automatiche)
#   prefissi del testo: < allinea a sinistra, > a destra, ^ centrato, {n} larghezza massima n px
import sys,os,json,re,difflib
import numpy as np, cv2
from PIL import Image,ImageDraw,ImageFont
sys.path.insert(0,'/home/claude/strumenti/ita')
from rendi import font,larg,scrivi,scrivi_maiuscoletto,impagina,blocco,cancella,piccole,SS
from rileva import maschere
from up_gruppi import paragrafi,testo
B='/home/claude/materiale/orig_en/up/'
OUT='/home/claude/strumenti/ita/out_up/'
AS='/home/claude/dune/assets/img/up/'
QUI='/home/claude/strumenti/ita/'
DIM={'h_':440,'i_':380,'o_':380,'r_':420,'l_':900,'c_':400}

def norm(t):
    t=t.lower().replace('’',"'").replace('lf ','if ')
    t=re.sub(r'(?<=[a-z])-(?=[a-z])',' ',t)
    t=re.sub(r"[^a-z0-9'+ -]",' ',t).replace(' - ',' ')
    return re.sub(r'\s+',' ',t).strip()

def leggi_trad():
    T={}
    for l in open(QUI+'up_trad.txt',encoding='utf8'):
        l=l.rstrip('\n')
        if not l.strip() or l.startswith('#') or '|' not in l: continue
        a,_,b=l.partition('|')
        T[norm(a)]=b
    return T

def leggi_man():
    M={}; cur=None
    for l in open(QUI+'man_up.txt',encoding='utf8'):
        l=l.rstrip('\n')
        if not l.strip(): continue
        if l.startswith('# '): cur=l[2:].strip(); M[cur]=[]; continue
        if cur: M[cur].append(l.strip())
    return M

def nomi():
    # titoli italiani dalle tabelle del gioco: "f" -> "nome" (anche su più righe)
    N={}; testo=open('/home/claude/dune/scripts/dati_up.gd',encoding='utf8').read()+open('/home/claude/dune/scripts/dati_bl.gd',encoding='utf8').read()
    pezzi=re.split(r'(?="nome": ")',testo)
    for p in pezzi[1:]:
        m=re.match(r'"nome": "((?:[^"\\]|\\.)*)"',p); f=re.search(r'"f": "(\w+)"',p)
        if m and f: N[f.group(1)]=m.group(1).replace('\\"','"')
    return N

TR=leggi_trad(); MAN=leggi_man(); NOMI=nomi()

def traduci(t):
    n=norm(t)
    if len(n)<2: return None
    if n in TR: return TR[n]
    cand=difflib.get_close_matches(n,TR.keys(),1,0.86)
    if cand and abs(len(cand[0])-len(n))<=max(4,len(n)*0.15):
        num=lambda x:[w for w in x.split() if w in ('one','two','three','four','another','2','3','4','2+','0-1')]
        if num(cand[0])==num(n): return TR[cand[0]]
    return None

def tipo(f):
    for k in ('h_','i_','o_','r_','l_','c_'):
        if f.startswith(k): return k
    if f.startswith(('skirmish','choam','spice','siege','seize','test','shadow','secure','protect','trade','propaganda','battle','storms')): return 'conf'
    return 'imp'

def maschere_tutte(rgb):
    H,W=rgb.shape[:2]
    ch,sc=maschere(rgb); MK={'c':piccole(ch,W),'s':piccole(sc,W)}
    g0=cv2.cvtColor(rgb,cv2.COLOR_RGB2GRAY).astype(np.int16); b0=cv2.medianBlur(g0.astype(np.uint8),max(15,(W//22)|1)).astype(np.int16)
    MK['C']=piccole((g0-b0>18).astype(np.uint8),W); MK['S']=piccole((g0-b0<-18).astype(np.uint8),W)
    hsv=cv2.cvtColor(rgb,cv2.COLOR_RGB2HSV)
    bg=cv2.medianBlur(g0.astype(np.uint8),max(15,(W//14)|1)).astype(np.int16)
    MK['t']=piccole(((g0-bg>20)&(g0>115)&(hsv[...,1]<95)).astype(np.uint8),W*1.4)
    # testi colorati chiari (etichette degli Intrighi): luminosi su fondo scuro
    MK['k']=((g0>95)&(g0-bg>30)).astype(np.uint8)
    return MK

def colore(rgb,m):
    px=rgb[m>0]
    if len(px)<6: return None
    g=px.astype(int).sum(1); sel=px[g>=np.percentile(g,55)]
    return tuple(int(v) for v in np.median(sel,0))

def pannello(rgb,boxes):
    # estensione verticale del riquadro chiaro (o scuro) che contiene il testo
    x0=min(b[0] for b in boxes);y0=min(b[1] for b in boxes);x1=max(b[2] for b in boxes);y1=max(b[3] for b in boxes)
    g=cv2.cvtColor(rgb,cv2.COLOR_RGB2GRAY).astype(np.float32)[:,x0:x1].mean(1)
    rif=g[(y0+y1)//2]; chiaro=rif>110
    a=y0
    while a>0 and ((g[a-1]>100) if chiaro else (g[a-1]<130)): a-=1
    b=y1
    while b<len(g)-1 and ((g[b+1]>100) if chiaro else (g[b+1]<130)): b+=1
    return a,b

def blocco2(img,testo_,boxes,caps,col,peso,W,al,mw,spazio=0):
    # come blocco(), ma può usare una riga in più se c'è spazio sopra e sotto: il testo resta grande
    x0=min(b[0] for b in boxes);y0=min(b[1] for b in boxes);x1=max(b[2] for b in boxes);y1=max(b[3] for b in boxes)
    cap=sorted(caps)[len(caps)//2]; base=cap/0.70; px=base
    n=len(set(b[1]//max(4,int(cap*0.6)) for b in boxes))
    ys=sorted(set(b[1] for b in boxes))
    passo0=(max(ys)-min(ys))/(n-1) if n>1 else base*1.28
    if passo0<base*1.05: passo0=base*1.25
    alt=(y1-y0)+2*spazio
    while True:
        rr=impagina(testo_,px,peso,mw,9)
        largo=max(larg(r,px,peso) for r in rr)<=mw+0.5
        passo=min(passo0*px/base,px*1.3)
        if largo and (len(rr)<=n or passo*(len(rr)-1)+px*0.72<=alt): break
        px*=0.96
        if px<base*0.6: break
    cx=(x0+x1)/2; cy=(y0+y1)/2
    if al=='s': scrivi(img,rr,cx,cy,px,peso,col,passo,'s',x0,x1)
    elif al=='d': scrivi(img,rr,cx,cy,px,peso,col,passo,'d',x0,x1)
    else: scrivi(img,rr,cx,cy,px,peso,col,passo)

_t=cv2.cvtColor(np.array(Image.open(B+'i_crysknife.webp').convert('RGB')),cv2.COLOR_RGB2GRAY)[316:341,199:319]
TPL_OR=(_t>185).astype(np.float32)

def fai(f,installa=False):
    nome=f[:-5]; k=tipo(nome)
    im=Image.open(B+f).convert('RGB'); rgb=np.array(im); H,W=rgb.shape[:2]
    MK=maschere_tutte(rgb)
    if nome in ('theSpiceMustFlow','prepareTheWay'): MK['t']=MK['S']
    R=json.load(open(QUI+'righe_up.json')).get('up/'+f,{'r':[]})['r']
    man=MAN.get(nome,[])
    lavori=[]; usate=set(); salta=set(); titolo=NOMI.get(nome); auto_on=True; extra=[]; tbox=None
    for l in man:
        if l.startswith('T|'): titolo=l[2:] or None; continue
        if l.startswith('TB|'): tbox=[int(v) for v in l[3:].split(',')]; continue
        if l=='NOAUTO': auto_on=False; continue
        if l.startswith('-'): salta.update(int(v) for v in l[1:].split(',')); continue
        if l.startswith(('@','!')):
            a,_,t=l[1:].partition('|'); bb,pol=a.split(); bs=[[int(v) for v in q.split(',')] for q in bb.split(';')]
            cap=None
            if ':' in pol: pol,cap=pol.split(':'); cap=int(cap)
            lavori.append(('M',t if l[0]=='@' else None,bs,[cap or int((bs[0][3]-bs[0][1])*0.8)]*len(bs),pol))
            for i_,r_ in enumerate(R):
                rb=r_['b']
                for q in bs:
                    ix=max(0,min(rb[2],q[2])-max(rb[0],q[0])); iy=max(0,min(rb[3],q[3])-max(rb[1],q[1]))
                    if ix*iy>0.4*(rb[2]-rb[0])*(rb[3]-rb[1]): usate.add(i_)
            continue
        a,_,t=l.partition('|')
        ids=[int(v) for v in a.split('+')]
        usate.update(ids)
        lavori.append(('r',t,[R[i]['b'] for i in ids],[int(R[i]['cap']*1.1) for i in ids],R[ids[0]]['p']))
    # zona del titolo per tipo di immagine
    zt=None
    if k=='imp': zt=[int(W*0.03),int(H*0.03),int(W*0.815),int(H*0.087)]
    elif k=='i_': zt=[int(W*0.04),int(H*0.03),int(W*0.96),int(H*0.172)]
    elif k=='r_': zt=[int(W*0.04),int(H*0.03),int(W*0.84),int(H*0.11)]
    elif k=='c_': zt=[int(W*0.04),int(H*0.03),int(W*0.80),int(H*0.11)]
    elif k=='h_': zt=None
    def in_titolo(b):
        return zt and b[1]>=zt[1]-4 and b[3]<=zt[3]+6 and b[0]>=zt[0]-8
    if auto_on:
        for g in paragrafi(R):
            ids=[r['i'] for r in g]
            if any(i in usate or i in salta for i in ids): continue
            if all(in_titolo(r['b']) for r in g) and titolo: continue
            t=traduci(testo(g))
            if t:
                lavori.append(('r',t,[r['b'] for r in g],[int(r['cap']*1.1) for r in g],g[0]['p'])); usate.update(ids); continue
            for r in g:
                t=traduci(r['t'])
                if t: lavori.append(('r',t,[r['b']],[int(r['cap']*1.1)],r['p'])); usate.add(r['i'])
    for pol_ in ('c','s'):
        raw=MK[pol_.upper()]
        n_,lab_,st_,_=cv2.connectedComponentsWithStats(raw,8)
        tr=[st_[i] for i in range(1,n_) if st_[i][3]<=4 and 7<=st_[i][2]<=34 and st_[i][4]>=st_[i][2]*st_[i][3]*0.6]
        for a in tr:
            for b in tr:
                gap=b[0]-(a[0]+a[2])
                if abs(a[1]-b[1])<=2 and 14<=gap<=95 and abs(a[2]-b[2])<=4 and a[1]>H*0.5 and k not in ('i_','h_') and a[0]+a[2]<W*0.8:
                    yc=a[1]; lett=[st_[i] for i in range(1,n_) if a[0]+a[2]<=st_[i][0] and st_[i][0]+st_[i][2]<=b[0] and st_[i][1]<yc<st_[i][1]+st_[i][3] and st_[i][3]>=6]
                    if 2<=len(lett)<=3 and all(abs(l[3]-lett[0][3])<=2 for l in lett):
                        y0_=min(l[1] for l in lett); y1_=max(l[1]+l[3] for l in lett)
                        bx=[int(a[0]),int(y0_),int(b[0]+b[2]),int(y1_)]
                        if not any(any(abs(q[0]-bx[0])<12 and abs(q[1]-bx[1])<8 for q in L[2]) for L in lavori):
                            lavori.append(('O',('—O—' if k=='l_' else '{%d}—OPPURE—' % int((bx[2]-bx[0])*1.9)) if len(lett)==2 else '—E—',[bx],[int(y1_-y0_)],pol_))
    if k=='i_':
        g_=cv2.cvtColor(rgb,cv2.COLOR_RGB2GRAY)
        m_=(g_>185).astype(np.float32)
        res=cv2.matchTemplate(m_,TPL_OR,cv2.TM_CCOEFF_NORMED)
        th,tw=TPL_OR.shape
        while True:
            _,mv,_,ml=cv2.minMaxLoc(res)
            if mv<0.55: break
            bx=[ml[0]-3,ml[1]-3,ml[0]+tw+3,ml[1]+th+3]
            res[max(0,ml[1]-th):ml[1]+th,max(0,ml[0]-tw):ml[0]+tw]=-1
            if any(any(abs(q[0]-bx[0])<20 and abs(q[1]-bx[1])<15 for q in L[2]) for L in lavori if L[0]=='M'): continue
            for i_,r_ in enumerate(R):
                rb=r_['b']
                if abs((rb[1]+rb[3])/2-(bx[1]+bx[3])/2)<12 and rb[0]<bx[2] and rb[2]>bx[0] and len(r_['t'])<=6: usate.add(i_)
            sx=g_[bx[1]:bx[3],max(0,bx[0]-45):bx[0]].std()+g_[bx[1]:bx[3],bx[2]:bx[2]+45].std()
            lavori.append(('M',('{200}' if sx<60 else '')+'—OPPURE—',[bx],[int(th*0.95)],'c'))
    if k=='c_':
        lavori=[(a,(t.upper() if (t and b and b[0][1]<H*0.2 and not t.startswith('La ')) else t),b,c,d) for a,t,b,c,d in lavori]
    mask=np.zeros((H,W),np.uint8); fatti=[]
    for tipo_,t,boxes,caps,pol in lavori:
        col=None
        for b in boxes:
            md,c=cancella(rgb,MK,b,pol,marg=4,est=(tipo_ not in('M','O'))); mask|=md; col=col or c
            if tipo_=='r' and len(boxes)>1 and t:
                # i due punti rimasti dopo la riga: il testo viene ridisposto, vanno tolti
                cp=caps[0]; xa=b[2]; xb=min(W,int(b[2]+cp*0.9))
                sub=MK[pol.upper()][b[1]-2:b[3]+3,xa:xb]
                n_,lab_,st_,_=cv2.connectedComponentsWithStats(sub,8)
                for j in range(1,n_):
                    if st_[j][2]<=cp*0.4 and st_[j][3]<=cp*0.4:
                        m_=np.zeros((H,W),np.uint8); m_[b[1]-2:b[3]+3,xa:xb][lab_==j]=1
                        mask|=cv2.dilate(m_,np.ones((5,5),np.uint8))
        fatti.append((t,boxes,caps,col or ((250,250,250) if pol in 'cC' else (40,40,40)),pol))
    # titolo
    tinfo=None
    if titolo and (zt or tbox):
        x0,y0,x1,y1=tbox or zt
        if nome in ('duneTheDesertPlanet','dagger','reconnaissance','convincingArgument','seekAllies','signetRing','diplomacy'): x0=int(W*0.075); x1=int(W*0.97)
        z=np.zeros((H,W),np.uint8); z[y0:y1,x0:x1]=MK['t'][y0:y1,x0:x1]
        ys,xs=np.where(z>0)
        if len(xs)>20:
            bx=[int(xs.min()),int(np.percentile(ys,1)),int(xs.max())+1,int(np.percentile(ys,99))+1]
            md,c=cancella(rgb,MK,[bx[0]-2,bx[1]-2,bx[2]+3,bx[3]+2],'t',est=False); mask|=md
            tinfo=(bx,(28,26,24) if nome in ('theSpiceMustFlow','prepareTheWay') else (c or (245,245,245)))
    # etichetta del tipo di Intrigo (in basso)
    etich=None
    if k=='i_':
        y0,y1,x0,x1=int(H*0.905),int(H*0.975),int(W*0.12),int(W*0.85)
        z=np.zeros((H,W),np.uint8); z[y0:y1,x0:x1]=MK['k'][y0:y1,x0:x1]
        n,lab,st,_=cv2.connectedComponentsWithStats(z,8)
        keep=np.zeros_like(z)
        for i in range(1,n):
            if st[i][3]<=H*0.06 and st[i][4]>=3: keep[lab==i]=1
        ys,xs=np.where(keep>0)
        if len(xs)>30:
            mask|=cv2.dilate(keep,np.ones((5,5),np.uint8))
            etich=(float(np.percentile(ys,2)),float(np.percentile(ys,98)))
    # titolo verticale e posti (1st, 2nd, 3rd) delle carte Conflitto
    vert=None; ordinali=[]
    if k=='conf':
        x0,x1,y0,y1=int(W*0.03),int(W*0.14),int(H*0.06),int(H*0.985)
        z=np.zeros((H,W),np.uint8); z[y0:y1,x0:x1]=MK['t'][y0:y1,x0:x1]
        ys,xs=np.where(z>0)
        if len(xs)>30:
            bx=[int(xs.min()),int(np.percentile(ys,0.5)),int(xs.max())+1,int(np.percentile(ys,99.5))+1]
            md,c=cancella(rgb,MK,[bx[0]-2,bx[1]-3,bx[2]+2,bx[3]+3],'t',est=False); mask|=md
            vert=(bx,c or (245,245,245))
        gq=cv2.cvtColor(rgb,cv2.COLOR_RGB2GRAY).astype(np.int16)
        chiaro=((gq>150)).astype(np.uint8)
        zz=np.zeros_like(chiaro); zz[:,int(W*0.17):int(W*0.36)]=chiaro[:,int(W*0.17):int(W*0.36)]
        n,lab,st,_=cv2.connectedComponentsWithStats(zz,8)
        tutti=[st[i] for i in range(1,n) if st[i][4]>=4]
        def ha_esp(d):
            return any(d[0]+d[2]-1<=q[0]<=d[0]+d[2]+W*0.05 and q[3]<d[3]*0.8 and q[3]>=d[3]*0.3 and abs(q[1]-d[1])<=d[3]*0.25 for q in tutti)
        cand=[st[i] for i in range(1,n) if H*0.038<=st[i][3]<=H*0.050 and st[i][2]<=W*0.06 and st[i][4]>=20 and W*0.17<=st[i][0]<=W*0.21 and min(abs(st[i][1]/H-v) for v in (0.058,0.4235,0.7155))<0.02]
        cand.sort(key=lambda s:s[1])
        righe=[]
        for s in cand:
            if righe and abs(righe[-1][-1][1]-s[1])<H*0.03: righe[-1].append(s)
            else: righe.append([s])
        for rr in righe[:3]:
            x0_=min(s[0] for s in rr); y0_=min(s[1] for s in rr); x1_=max(s[0]+s[2] for s in rr); y1_=max(s[1]+s[3] for s in rr)
            # l'esponente (st, nd, rd) sta a destra del numero
            box=[x0_-2,y0_-3,int(x1_+W*0.075),y1_+3]
            m=np.zeros((H,W),np.uint8); m[box[1]:box[3],box[0]:box[2]]=chiaro[box[1]:box[3],box[0]:box[2]]
            col=colore(rgb,m)
            mask|=cv2.dilate(m,np.ones((5,5),np.uint8))
            ordinali.append((x0_,y1_,y1_-y0_,col or (200,190,180)))
    # Leader: MAZZO e SCARTI verticali
    if k=='l_':
        for bx in ([25,555,80,675],[1066,58,1112,242]):
            x0,y0,x1,y1=bx
            m=np.zeros((H,W),np.uint8); m[y0:y1,x0:x1]=MK['C'][y0:y1,x0:x1]
            extra.append((bx,colore(rgb,m) or (200,195,185)))
            mask|=cv2.dilate(m,np.ones((5,5),np.uint8))
    pul=cv2.inpaint(rgb,mask,3,cv2.INPAINT_TELEA)
    img=Image.fromarray(pul).convert('RGBA')
    for t,boxes,caps,col,pol in fatti:
        if t is None: continue
        al='c'
        if t[:1] in '<>^':
            al={'<':'s','>':'d','^':'c'}[t[0]]; t=t[1:]
        mw=None
        m_=re.match(r'\{(\d+)\}',t)
        if m_: mw=int(m_.group(1)); t=t[m_.end():]
        if mw is None:
            x0=min(b[0] for b in boxes); x1=max(b[2] for b in boxes)
            mw=(x1-x0)*(0.97 if len(boxes)>1 else 1.06)+2
            if len(boxes)==1 and al=='c':
                cx=(x0+x1)/2; lib=2*min(cx-W*0.07,W*0.93-cx)
                gq=cv2.cvtColor(rgb,cv2.COLOR_RGB2GRAY)
                yb0,yb1=boxes[0][1],boxes[0][3]; e=int((x1-x0)*0.3)+8
                vuoto=lambda a,b_: float(gq[yb0:yb1,max(0,a):min(W,b_)].std())<16 if min(W,b_)-max(0,a)>3 else False
                if vuoto(x0-e,x0-3) and vuoto(x1+3,x1+e): mw=max(mw,min((x1-x0)*1.6,lib))
        mai=t.isupper() and len(t)>3
        spazio=0
        if k=='imp' and pol in 'sS' and min(b[1] for b in boxes)>H*0.6:
            pa,pb=pannello(rgb,boxes)
            y0_=min(b[1] for b in boxes); y1_=max(b[3] for b in boxes)
            spazio=max(0,min(int(caps[0]*0.75),y0_-pa-6,pb-y1_-6))
        if k=='i_' and len(boxes)>1: spazio=int(caps[0]*0.6)
        blocco2(img,t,boxes,caps,col,600 if mai else 560,W,al,mw,spazio)
    if tinfo:
        (x0,y0,x1,y1),col=tinfo; cap=y1-y0
        if k=='imp':
            scrivi_maiuscoletto(img,titolo,x0,y1,cap/0.70,col,W*0.80-x0,rap=0.80)
        elif k=='i_':
            tt=titolo.upper(); px=min(cap/0.70,H*0.052); mw=W*0.88
            nr=2 if cap>H*0.06 else 1
            rr=[tt]
            if larg(tt,px,600)>mw:
                rr=impagina(tt,px,600,mw,2)
                while (len(rr)>2 or max(larg(r,px,600) for r in rr)>mw) and px>8: px*=0.96; rr=impagina(tt,px,600,mw,2)
            scrivi(img,rr,W/2,(y0+y1)/2,px,600,col,px*1.22)
        else:
            tt=titolo.upper(); px=cap/0.70
            while larg(tt,px,600)>W*0.80-x0 and px>6: px*=0.97
            scrivi(img,[tt],x0,(y0+y1)/2,px,600,col,px,allinea='s',x_sin=x0)
    if etich:
        y0,y1=etich; tl=TIPI.get(nome,'T')
        nomi_t={'T':'COMPLOTTO','C':'COMBATTIMENTO','F':'FINE PARTITA'}
        cols={'T':(236,196,140),'C':(226,98,52),'F':(122,160,206)}
        parti=[(nomi_t[c],cols[c]) for c in tl]
        px=(y1-y0)/0.70
        tot=lambda px:sum(larg(p[0],px,560) for p in parti)+larg(' / ',px,560)*(len(parti)-1)
        while tot(px)>W*0.70: px*=0.96
        x=W/2-tot(px)/2; cy=(y0+y1)/2
        for j,(t,c) in enumerate(parti):
            if j:
                scrivi(img,['/'],x+larg(' / ',px,560)/2,cy,px,560,(236,196,140),px); x+=larg(' / ',px,560)
            w=larg(t,px,560); scrivi(img,[t],x+w/2,cy,px,560,c,px); x+=w
    if vert:
        (x0,y0,x1,y1),col=vert
        tt=NOMI.get(nome,'').upper()
        alto=y1-y0; larghezza=x1-x0
        px=larghezza/0.72
        fz=font(px,620)
        while fz.getlength(tt)/SS>H*0.80 and px>8: px*=0.97; fz=font(px,620)
        w=int(fz.getlength(tt)/SS)+8
        lay=Image.new('RGBA',(w*SS,int(px*1.4)*SS),(0,0,0,0)); d=ImageDraw.Draw(lay)
        d.text((4*SS,int(px*1.05)*SS),tt,font=fz,fill=col+(255,),anchor='ls')
        lay=lay.resize((w,int(px*1.4)),Image.LANCZOS).rotate(90,expand=True,resample=Image.BICUBIC)
        # la scritta parte dal basso, come l'originale
        img.alpha_composite(lay,(int((x0+x1)/2-lay.width/2),int(y1-lay.height+px*0.08)))
    for x0,yb,cap,col in ordinali:
        n=['1°','2°','3°'][ordinali.index((x0,yb,cap,col))]
        f1=font(cap/0.72,600)
        lay=Image.new('RGBA',(W*SS,H*SS),(0,0,0,0)); d=ImageDraw.Draw(lay)
        d.text((x0*SS,yb*SS),n,font=f1,fill=col+(255,),anchor='ls')
        img.alpha_composite(lay.resize((W,H),Image.LANCZOS))
    for (x0,y0,x1,y1),col in extra:
        t='MAZZO' if y0>300 else 'SCARTI'
        fz=ImageFont.truetype('/home/claude/dune/assets/font/Cinzel-Bold.ttf',int((x1-x0)*0.55*SS))
        sp=(x1-x0)*0.25*SS
        ws=[fz.getlength(ch) for ch in t]; tot=sum(ws)+sp*(len(t)-1)
        lay=Image.new('RGBA',(int(tot)+8,int(fz.size*1.3)),(0,0,0,0)); d=ImageDraw.Draw(lay); x=4
        for ch,w in zip(t,ws): d.text((x,fz.size*1.05),ch,font=fz,fill=tuple(col)+(255,),anchor='ls'); x+=w+sp
        lay=lay.rotate(-90 if y0>300 else 90,expand=True,resample=Image.BICUBIC)
        lay=lay.resize((max(1,lay.width//SS),max(1,lay.height//SS)),Image.LANCZOS)
        img.alpha_composite(lay,(int((x0+x1)/2-lay.width/2),int((y0+y1)/2-lay.height/2)))
    out=img.convert('RGB')
    os.makedirs(OUT,exist_ok=True)
    out.save(OUT+nome+'.png')
    if installa:
        lw=DIM.get(k,380 if k=='conf' else 440)
        if out.width>lw: out=out.resize((lw,round(out.height*lw/out.width)),Image.LANCZOS)
        out.save(AS+nome+'.webp',quality=90,method=6)
    return [testo(g) for g in paragrafi(R) if not any(r['i'] in usate or r['i'] in salta for r in g) and not all(in_titolo(r['b']) for r in g)]

def tipi_intrighi():
    T={}
    for l in open('/home/claude/dune/scripts/dati_up.gd',encoding='utf8').readlines()+open('/home/claude/dune/scripts/dati_bl.gd',encoding='utf8').readlines():
        m=re.search(r'"tipo": "(\w+)".*"f": "(\w+)"',l)
        if m: T[m.group(2)]=m.group(1)
    return T
TIPI=tipi_intrighi()

if __name__=='__main__':
    args=[a for a in sys.argv[1:] if not a.startswith('--')]
    fs=sorted(os.listdir(B))
    if args: fs=[f for f in fs if any(f.startswith(a) or a in f for a in args)]
    for f in fs:
        try:
            resto=fai(f,'--installa' in sys.argv)
            if '--resto' in sys.argv and resto: print(f,'| non tradotto:',' || '.join(resto))
        except Exception as e:
            import traceback; print('ERR',f); traceback.print_exc()

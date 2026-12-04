# Tabellone di Uprising in italiano: cancella le scritte inglesi (riquadri larghi, la scritta
# viene trovata dentro) e riscrive l'italiano con lo stesso colore e la stessa altezza.
# Uso: tab_ita.py [--installa] [--debug]
import sys,numpy as np,cv2
from PIL import Image,ImageDraw
sys.path.insert(0,'/home/claude/strumenti/ita')
from rendi import font,SS
SRC='/home/claude/materiale/up/tabellone_en.webp'
AS='/home/claude/dune/assets/img/up/'
# (x0,y0,x1,y1 riquadro di ricerca), testo, allineamento ('s' sinistra / 'c' centro), verticale, larghezza max
VOCI=[
 ((1230,60,1500,110),'GRAN CONSIGLIO','s',False,0),
 ((2650,55,2960,110),'SALA DELLE ASSEMBLEE','s',False,380),
 ((3450,50,3640,110),'SPEDIZIONI','s',False,380),
 ((3500,115,3700,150),'2 Influenza','s',False,0),
 ((1230,420,1580,465),'PRIVILEGIO IMPERIALE','s',False,380),
 ((1300,480,1480,515),'2 Influenza','s',False,0),
 ((2060,465,2340,505),'MAESTRO DI SCHERMA','s',False,380),
 ((2655,465,2960,505),'RACCOGLIERE SOSTEGNO','s',False,380),
 ((3450,465,3790,512),'ACCETTARE CONTRATTO','s',False,380),
 ((520,605,830,660),'SERVIZIO LEALE','s',False,480),
 ((2190,730,2320,765),'1/partita','c',False,0),
 ((520,195,760,240),'SARDAUKAR','s',False,480),
 ((520,1195,760,1240),'TRANSATLANTICO','s',False,480),
 ((520,1610,840,1655),'CONSEGNARE RIFORNIMENTI','s',False,480),
 ((1600,1310,1960,1360),'STAZIONE DI RICERCA','s',False,-29),
 ((2480,1220,2760,1260),'RAFFINERIA DI SPEZIA','s',False,-29),
 ((3030,1780,3300,1820),'BACINO IMPERIALE','s',False,-29),
 ((2030,1975,2260,2015),'BACINO DI HAGGA','s',False,-29),
 ((1290,2270,1530,2315),'DESERTO PROFONDO','s',False,-29),
 ((1268,1825,1440,1860),'2 Influenza','s',False,0),
 ((520,2185,760,2240),'SPIONAGGIO','s',False,480),
 ((520,2620,700,2660),'SEGRETI','s',False,480),
 ((520,3210,840,3250),'TATTICHE DEL DESERTO','s',False,480),
 ((1690,1980,1740,2010),'O','c',False,-40),
 ((2490,2085,2530,2115),'O','c',False,-40),
 ((1735,2390,1785,2420),'O','c',False,-40),
 ((1155,280,1195,830),'CONSIGLIO DEL LANDSRAAD','c',True,0),
 ((70,740,145,1030),'IMPERATORE','c',True,0),
 ((70,1590,145,2040),'GILDA SPAZIALE','c',True,0),
 ((1585,190,1640,230),'1°:','s',False,0),
 ((1585,310,1720,350),'2°+:','s',False,-24),
]

def maschera(c,deb=False):
    g=cv2.cvtColor(c,cv2.COLOR_RGB2GRAY).astype(np.int16)
    hsv=cv2.cvtColor(c,cv2.COLOR_RGB2HSV)
    bg=cv2.medianBlur(g.astype(np.uint8),31).astype(np.int16)
    return (((g-bg)>(14 if deb else 28))&(g>(70 if deb else 110))&(hsv[...,1]<(200 if deb else 150))).astype(np.uint8)

def voce(img,box,t,al,vert,mw,dbg):
    x0,y0,x1,y1=box; M=60 if vert else 320
    X0,Y0,X1,Y1=max(0,x0-M),max(0,y0-M),min(img.shape[1],x1+M),min(img.shape[0],y1+M)
    c=img[Y0:Y1,X0:X1].copy()
    if vert: c=np.ascontiguousarray(np.rot90(c,-1))  # testo che sale -> orizzontale
    m=maschera(c,vert)
    if vert: bx=(M,(X1-x1)if False else 0,0,0)
    # riquadro di ricerca nelle coordinate del ritaglio
    if not vert: r=(x0-X0,y0-Y0,x1-X0,y1-Y0)
    else:
        h0=c.shape[0]  # dopo rot90(-1): x'=H-1-y ... usiamo trasformazione esplicita
        # punto (x,y) del ritaglio originale -> (Hc-1-y, x)
        Hc=Y1-Y0
        r=(Hc-(y1-Y0),x0-X0,Hc-(y0-Y0),x1-X0)
    z=np.zeros_like(m); z[r[1]:r[3],r[0]:r[2]]=m[r[1]:r[3],r[0]:r[2]]
    n,lab,st,_=cv2.connectedComponentsWithStats(z,8)
    keep=np.zeros_like(z)
    for i in range(1,n):
        if st[i][4]>=3 and st[i][3]<=(r[3]-r[1]): keep[lab==i]=1
    ys,xs=np.where(keep>0)
    if len(xs)<5: print('niente in',box,t); return
    bx=[xs.min(),np.percentile(ys,2),xs.max()+1,np.percentile(ys,98)+1]
    px_col=c[keep>0].astype(int); s=px_col.sum(1); col=tuple(int(v) for v in np.median(px_col[s>=np.percentile(s,60)],0))
    md=cv2.dilate(keep,np.ones((7,7),np.uint8))
    c=cv2.inpaint(c,md,5,cv2.INPAINT_TELEA)
    cap=bx[3]-bx[1]
    if t[0].islower() or any(ch.islower() for ch in t): px=cap/0.72*0.95
    else: px=cap/0.72
    lim=mw or max(bx[2]-bx[0], (r[2]-r[0]) if al=='s' else 0)*1.0
    if vert: lim=r[2]-r[0]
    if mw<0: px=-mw; lim=999
    if vert:
        from PIL import ImageFont
        fv=lambda p:ImageFont.truetype('/home/claude/dune/assets/font/Cinzel-Regular.ttf',int(p*SS))
        px=cap/0.70
    else: fv=lambda p:font(p,560)
    f=fv(px)
    while f.getlength(t)/SS>lim and px>6: px*=0.97; f=fv(px)
    w=f.getlength(t)/SS
    lay=Image.new('RGBA',(c.shape[1]*SS,c.shape[0]*SS),(0,0,0,0)); d=ImageDraw.Draw(lay)
    x=bx[0] if al=='s' else (bx[0]+bx[2])/2-w/2
    yb=bx[3] if not any(ch in t for ch in 'gpq') else bx[3]
    d.text((x*SS,yb*SS),t,font=f,fill=col+(255,),anchor='ls')
    lay=lay.resize((c.shape[1],c.shape[0]),Image.LANCZOS)
    im=Image.fromarray(c).convert('RGBA'); im.alpha_composite(lay); c=np.array(im.convert('RGB'))
    if vert: c=np.ascontiguousarray(np.rot90(c,1))
    img[Y0:Y1,X0:X1]=c
    if dbg is not None: dbg.append((box,t))

if __name__=='__main__':
    img=np.array(Image.open(SRC).convert('RGB'))
    dbg=[] if '--debug' in sys.argv else None
    for box,t,al,vert,mw in VOCI: voce(img,box,t,al,vert,mw,dbg)
    out=Image.fromarray(img)
    out.save('/tmp/tab_it.png')
    if '--installa' in sys.argv:
        out.save(AS+'tabellone.webp',quality=90)
        out.resize((2048,int(2048*out.height/out.width)),Image.LANCZOS).save(AS+'tabellone_2k.webp',quality=88)
    out.convert('RGB').resize((out.width//3,out.height//3)).save('/tmp/tab_it.jpg',quality=85)

import numpy as np,cv2,sys
from PIL import Image,ImageDraw,ImageFont
S='/home/claude/materiale/up/dorsi_en/'; D='/home/claude/dune/assets/img/up/'
T={'dorso_conf1':'CONFLITTO','dorso_conf2':'CONFLITTO','dorso_conf3':'CONFLITTO','dorso_hagal':'CASA HAGAL','dorso_int':'INTRIGO','dorso_obiett':'OBIETTIVO','dorso_rivale':'RIVALE'}
for n,t in T.items():
    im=Image.open(S+n+'.webp').convert('RGB'); a=np.array(im); H,W=a.shape[:2]
    y1=int(H*(0.13 if n=='dorso_rivale' else 0.10)); g=cv2.cvtColor(a,cv2.COLOR_RGB2GRAY).astype(np.int16)
    bg=cv2.medianBlur(g.astype(np.uint8),31).astype(np.int16)
    m=np.zeros((H,W),np.uint8); z=((g-bg)>30)&(g>120); m[:y1]=z[:y1]
    n_,lab,st,_=cv2.connectedComponentsWithStats(m,8)
    k=np.zeros_like(m)
    for i in range(1,n_):
        if st[i][3]<=H*0.06 and st[i][2]<=W*0.12 and st[i][4]>=4: k[lab==i]=1
    cc=[st[i] for i in range(1,n_) if k[lab==i].any()]
    hs=np.median([c[3] for c in cc]); yc=np.median([c[1]+c[3]/2 for c in cc])
    k2=np.zeros_like(k)
    for i in range(1,n_):
        c=st[i]
        if k[lab==i].any() and abs(c[1]+c[3]/2-yc)<hs*0.6 and c[3]<=hs*1.5: k2[lab==i]=1
    k=k2
    ys,xs=np.where(k>0)
    bx=[xs.min(),ys.min(),xs.max()+1,ys.max()+1]
    col=tuple(int(v) for v in np.median(a[k>0][a[k>0].sum(1)>=np.percentile(a[k>0].sum(1),60)],0))
    a=cv2.inpaint(a,cv2.dilate(k,np.ones((7,7),np.uint8)),5,cv2.INPAINT_TELEA)
    cap=bx[3]-bx[1]; SS=3
    f=ImageFont.truetype('/home/claude/dune/assets/font/Cinzel-Regular.ttf',int(cap/0.70*SS))
    sp=cap*0.30*SS
    tot=lambda f,sp:sum(f.getlength(c) for c in t)+sp*(len(t)-1)
    lim=max(bx[2]-bx[0],W*0.6)*SS if n.startswith('dorso_conf') else max(bx[2]-bx[0],W*0.7)*SS
    if n.startswith('dorso_conf'): lim=W*0.94*SS
    while tot(f,sp)>lim: f=ImageFont.truetype('/home/claude/dune/assets/font/Cinzel-Regular.ttf',int(f.size*0.96)); sp*=0.96
    lay=Image.new('RGBA',(W*SS,H*SS),(0,0,0,0)); d=ImageDraw.Draw(lay)
    x=W/2*SS-tot(f,sp)/2
    for c in t: d.text((x,bx[3]*SS),c,font=f,fill=col+(255,),anchor='ls'); x+=f.getlength(c)+sp
    o=Image.fromarray(a).convert('RGBA'); o.alpha_composite(lay.resize((W,H),Image.LANCZOS))
    o.convert('RGB').save(D+n+'.webp',quality=90)

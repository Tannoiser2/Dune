# Scheda "Come si gioca" di Uprising (assets/img/up/aiuto.webp), stessa impaginazione di quella del gioco base
from PIL import Image,ImageDraw,ImageFont
import random
F='/home/claude/dune/assets/font/'
W,H,SS=700,993,3
img=Image.new('RGB',(W*SS,H*SS),(226,206,168)); d=ImageDraw.Draw(img)
random.seed(3)
for _ in range(9000):
    x=random.randrange(W*SS); y=random.randrange(H*SS); c=random.randint(-14,8)
    d.point((x,y),fill=(226+c,206+c,168+c))
fT=ImageFont.truetype(F+'Cinzel-Bold.ttf',24*SS); fB=ImageFont.truetype(F+'Montserrat-Regular.ttf',int(17.5*SS))
fG=ImageFont.truetype(F+'Montserrat-Bold.ttf',int(17.5*SS))
y=10
def titolo(t):
    global y
    d.rectangle([12*SS,y*SS,(W-12)*SS,(y+34)*SS],fill=(150,62,34))
    d.text((W/2*SS,(y+26)*SS),t,font=fT,fill=(250,236,206),anchor='ms'); y+=44
def riga(t,liv=0,gr=False):
    global y
    f=fG if gr else fB; x0=(70+liv*20)
    parole=t.split(' '); cur=''; prima=True
    for p in parole+[None]:
        if p is not None and f.getlength((cur+' '+p).strip())<=(W-30-x0)*SS: cur=(cur+' '+p).strip(); continue
        if prima and not gr: d.ellipse([(x0-13)*SS,(y+8)*SS,(x0-7)*SS,(y+14)*SS],fill=(60,40,25))
        d.text((x0*SS,(y+18)*SS),cur,font=f,fill=(40,28,18),anchor='ls'); y+=24; prima=False; cur=p or ''
    y+=4
titolo('INIZIO DEL ROUND')
riga('Rivelare 1 carta Conflitto'); riga('Pescare 5 carte dal proprio mazzo')
y+=6
titolo('TURNI DEI GIOCATORI')
riga('TURNO DELL\'AGENTE',-1,True)
riga('Giocare 1 carta e inviare 1 Agente su una casella libera con un\'icona della carta')
riga('Con una Spia su un posto collegato si può entrare anche in una casella occupata (infiltrarsi), oppure richiamarla per pescare 1 carta',1)
riga('Pagare i costi, ottenere gli effetti della casella e della carta; casella Fazione: +1 Influenza')
riga('Casella Combattimento: schierare le truppe reclutate in questo turno e fino a 2 della guarnigione; sui Creatori con gli Uncini si possono chiamare vermi delle sabbie',1)
riga('—OPPURE— TURNO DI RIVELAZIONE',-1,True)
riga('Rivelare la mano, acquisire carte con la persuasione')
riga('Forza: 2 per truppa, 3 per verme, +1 per spada (solo con unità nel Conflitto)')
riga('Le carte Intrigo Complotto si giocano in qualsiasi momento del proprio turno',0)
y+=6
titolo('COMBATTIMENTO')
riga('Giocare le carte Intrigo Combattimento')
riga('Ricompense per 1°, 2°, 3°: ogni verme del vincitore le raddoppia (il controllo no)')
riga('Due carte Conflitto o Obiettivo con la stessa icona di battaglia: 1 Punto Vittoria')
riga('Truppe e vermi tornano nella riserva')
y+=6
titolo('CREATORI')
riga('1 spezia bonus sulle caselle Creatore senza Agente')
y+=6
titolo('RIPRISTINO')
riga('Fine partita a 10 PV o quando finiscono i Conflitti')
riga('Richiamare gli Agenti, passare il Segnalino Primo Giocatore')
print('altezza usata',y)
img.resize((W,H),Image.LANCZOS).save('/home/claude/dune/assets/img/up/aiuto.webp',quality=90)
img.resize((W//2,H//2),Image.LANCZOS).save('/tmp/aiuto_up.jpg')

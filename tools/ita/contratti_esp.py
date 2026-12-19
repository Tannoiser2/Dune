# Contratti della CHOAM delle espansioni (Ascesa di Ix e Bloodlines) in italiano, dalle immagini del modulo TTS.
# Cancella il titolo inglese e scrive quello italiano nello stile dei contratti di Uprising.
import json, numpy as np, cv2, sys
from PIL import Image, ImageDraw, ImageFont
L = json.load(open('/tmp/contratti_tts.json'))
B = '/home/claude/materiale/upbl/'
F = '/usr/share/fonts/truetype/google-fonts/ofl/montserrat/Montserrat[wght].ttf'
IX = {'smuggling': ('c_ix_contrabbando', 'CONTRABBANDO'), 'interstellarShipping': ('c_ix_spedizioni', 'SPEDIZIONI INTERSTELLARI'),
      'techNegotiation': ('c_ix_negoziato', 'NEGOZIATO TECNOLOGICO'), 'spaceDreadnought': ('c_ix_cantiere', 'CORAZZATA'),
      'highCouncilWithContract': ('c_ix_consiglio', 'GRAN CONSIGLIO'), 'heighlinerWithContract': ('c_ix_transatlantico', 'TRANSATLANTICO'),
      'espionageWithContract': ('c_ix_spionaggio', 'SPIONAGGIO'), 'secretsWithContract': ('c_ix_segreti', 'SEGRETI'),
      'harvest3orMoreWithContract': ('c_ix_raccolta3', 'RACCOLTA'), 'harvest4orMoreWithContract': ('c_ix_raccolta4', 'RACCOLTA')}
BL = {'highCouncilWithRecall': ('c_bl_consiglio', 'GRAN CONSIGLIO'), 'spiceRefineryWithTroops': ('c_bl_raffineria', 'RAFFINERIA DI SPEZIA'),
      'deliverSuppliesWithSpy': ('c_bl_forniture', 'CONSEGNARE RIFORNIMENTI'), 'earnAllianceWithTroops': ('c_bl_alleanza', 'OTTIENI UN\'ALLEANZA'),
      'harvest4orMoreWithSpy': ('c_bl_raccolta4', 'RACCOLTA'), 'harvest3orMoreWithSpy': ('c_bl_raccolta3', 'RACCOLTA'),
      'immediateIntrigue': ('c_bl_immediato', 'IMMEDIATO'), 'secretsWithCard': ('c_bl_segreti', 'SEGRETI')}

def font(px, peso=600):
    f = ImageFont.truetype(F, px); f.set_variation_by_axes([peso]); return f

def fai(src, dst, titolo, sotto=None):
    im = Image.open(src).convert('RGBA')
    W = 400; H = round(im.height * W / im.width)
    im = im.resize((W, H), Image.LANCZOS)
    a = np.array(im)
    rgb = np.ascontiguousarray(a[:, :, :3]); al = a[:, :, 3]
    g = cv2.cvtColor(rgb, cv2.COLOR_RGB2GRAY)
    y1 = int(H * (0.30 if sotto else 0.19))
    m = np.zeros((H, W), np.uint8)
    m[int(H*0.04):y1, int(W*0.04):int(W*0.90)] = (g[int(H*0.04):y1, int(W*0.04):int(W*0.90)] > 150).astype(np.uint8) * 255
    m = cv2.dilate(m, np.ones((5, 5), np.uint8))
    out = cv2.inpaint(rgb, m, 6, cv2.INPAINT_TELEA)
    pi = Image.fromarray(np.dstack([out, al]), 'RGBA')
    d = ImageDraw.Draw(pi)
    px = 22
    f = font(px)
    while f.getlength(titolo) > W * 0.78 and px > 13:
        px -= 1; f = font(px)
    d.text((int(W * 0.065), int(H * 0.085)), titolo, font=f, fill=(250, 248, 244))
    if sotto:
        d.text((int(W * 0.065), int(H * 0.085) + px + 4), sotto, font=font(17, 520), fill=(245, 236, 222))
    pi.save(dst, 'WEBP', quality=90, method=6)

dove = {'ix': '/home/claude/dune/assets/img/up/', 'bl': '/home/claude/dune/assets/img/bl/'}
fatti = set()
for nick, gm, tags, img, retro in L:
    for tab, cart in ((IX, 'ix'), (BL, 'bl')):
        if gm in tab and gm not in fatti and (('IxContract' in tags) == (cart == 'ix')):
            nome, tit = tab[gm]
            fai(B + img, dove[cart] + nome + '.webp', tit, 'Serve una carta Intrigo' if gm == 'immediateIntrigue' else None)
            fatti.add(gm)
print(len(fatti), sorted(fatti))

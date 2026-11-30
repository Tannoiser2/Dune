import json,re,difflib
N=json.load(open('/home/claude/strumenti/ita/nomi.json'))
AUTO={
'plot':'COMPLOTTO','combat':'COMBATTIMENTO','endgame':'FINE PARTITA','plot / combat':'COMPLOTTO / COMBATTIMENTO','plot / endgame':'COMPLOTTO / FINE PARTITA','combat / endgame':'COMBATTIMENTO / FINE PARTITA',
'graft':'INNESTO','command':'Comando','lf grafted:':'Se innestata:','if grafted':'Se innestata:','reveal turn:':'Turno di Rivelazione:','round start:':'Inizio del round:','endgame:':'Fine partita:',
'—or—':'—OPPURE—','—and—':'—E—','fremen bond':'Legame Fremen','fremen bond :':'Legame Fremen :','alliance':'Alleanza','alliance:':'Alleanza:','alliance :':'Alleanza :',
'2 influence':'2 Influenza','2 influence:':'2 Influenza:','2 influence :':'2 Influenza :','3 influence':'3 Influenza','choose one:':'Scegline uno:','choose two:':'Scegline due:',
'trash this card':'Elimina questa carta','trash this card.':'Elimina questa carta.','if grafted:':'Se innestata:','emperor':'IMPERATORE','spacing guild':'GILDA SPAZIALE',
'bene gesserit':None,'fremen':None,'discard':'SCARTI','deck':'MAZZO','0-1 influence:':'0-1 Influenza:','2+ influence:':'2+ Influenza:',
'house moritani':'CASA MORITANI','house vernius':'CASA VERNIUS','house ecaz':'CASA ECAZ','house atreides':'CASA ATREIDES','house harkonnen':'CASA HARKONNEN',
}
def norm(t):
    t=t.lower().replace('~','—').replace('=','—').replace('-or-','—or—').replace('-and-','—and—')
    t=re.sub(r'[^a-z0-9+:/—\- ]','',t); return re.sub(r'\s+',' ',t).strip()
def auto(t):
    n=norm(t)
    if n in('endgame','endgame:') and not t.isupper(): return True,'Fine partita:'
    if n in AUTO: return True,AUTO[n]
    m=difflib.get_close_matches(n,AUTO.keys(),1,0.88)
    if m and abs(len(m[0])-len(n))<=1 and m[0][:1]==n[:1]: return True,AUTO[m[0]]
    return False,None
def zona_titolo(f,size,r):
    W,H=size; x0,y0,x1,y1=r['b']
    if r['p']!='c': return False
    b=f.split('/')[1]
    if b.startswith(('imp','tl','sper')): return y1<H*0.105
    if b.startswith(('int','piter')): return y1<H*0.19
    if b.startswith('tech'): return y1<H*0.18 and x0>W*0.15
    if b.startswith('leader'): return y1<H*0.12
    if b.startswith('ab_'): return y1<H*0.18
    return False

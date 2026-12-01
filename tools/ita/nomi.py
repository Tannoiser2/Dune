import re,json
D='/home/claude/dune/scripts/'
N={};TIPI={}
def sez(fn):
    cur=None
    for l in open(D+fn):
        m=re.match(r'const (\w+)',l)
        if m: cur=m.group(1)
        m=re.match(r'\s+"(\w+)": \{"nome": "((?:[^"\\]|\\.)*)"',l)
        if m:
            f=re.search(r'"f": ("?)([\w]+)\1',l)
            yield cur,m.group(1),m.group(2).replace('\\"','"'),(f.group(2) if f else None),l
for cur,id,nome,f,l in sez('dati_ix.gd'):
    if f is None: continue
    if cur=='IMPERO': N['ix/%s.webp'%f]=nome
    elif cur=='INTRIGHI': N['ix/int_%02d.webp'%int(f)]=nome; TIPI['ix/int_%02d.webp'%int(f)]=re.search(r'"tipo": "(\w+)"',l).group(1)
    elif cur=='TECH': N['ix/tech_%02d.webp'%int(f)]=nome
    elif cur=='LEADER': N['ix/leader_%02d.webp'%int(f)]=nome
for cur,id,nome,f,l in sez('dati_imm.gd'):
    if f and cur in('IMPERO','TLEILAXU','INTRIGHI'):
        N['imm/%s.webp'%f]=nome
        if cur=='INTRIGHI': TIPI['imm/%s.webp'%f]=re.search(r'"tipo": "(\w+)"',l).group(1)
N['imm/sperimentazione.webp']='Sperimentazione'
N['ix/epico.webp']='Controllo della Spezia'
N['bl/hag_tech.webp']='Acquisire Tecnologia'
for cur,id,nome,f,l in sez('dati_bl.gd'):
    if cur=='ABILITA': N['bl/ab_%s.webp'%id]=nome
    elif cur=='TECH': N['bl/tech_%02d.webp'%int(f)]=nome
    elif f is None: continue
    elif cur=='LEADER': N['bl/leader_%02d.webp'%int(f)]=nome
    else:
        N['bl/%s.webp'%f]=nome
        if cur in('INTRIGHI','CONTORTI','INTRIGHI_TECH'): TIPI['bl/%s.webp'%f]=re.search(r'"tipo": "(\w+)"',l).group(1)
json.dump(N,open('nomi.json','w'),ensure_ascii=False,indent=0); json.dump(TIPI,open('tipi.json','w'))
print(len(N))

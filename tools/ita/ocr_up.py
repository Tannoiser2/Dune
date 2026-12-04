# OCR delle righe delle immagini di Uprising -> righe_up.json
import sys,json,glob,os
from concurrent.futures import ProcessPoolExecutor
import rileva
B='/home/claude/materiale/orig_en/'
if __name__=='__main__':
    fs=sorted(os.path.relpath(p,B) for p in glob.glob(B+'up/*.webp'))
    if len(sys.argv)>1: fs=[f for f in fs if any(a in f for a in sys.argv[1:])]
    with ProcessPoolExecutor(4) as ex: R=list(ex.map(rileva.fai,fs))
    vecchio=json.load(open('righe_up.json')) if os.path.exists('righe_up.json') else {}
    for f,s,t in R: vecchio[f]={'size':s,'r':t}
    json.dump(vecchio,open('righe_up.json','w'))
    print(len(R))

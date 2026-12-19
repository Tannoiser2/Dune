class_name Dati
## Tutti i dati del gioco base: caselle del tabellone, carte, leader, conflitti, mazzo della Casa di Hagal.
## Gli effetti sono elenchi di piccole istruzioni lette dal Motore:
##   ["solari",n] ["spezia",n] ["acqua",n] ["pesca",n] ["truppe",n] ["intrigo",n] ["pers",n] ["spade",n] ["pv",n]
##   ["infl",fazione|"scelta"|"scelta3"]  ["infl2","scelta"]  ["elimina"]  ["elimina_se"]
##   ["se",condizione,[effetti]]  ["paga",{risorsa:n},[effetti]]  ["oppure",[effetti],[effetti]...]
##   ["scegli2",[effetti]...]  ["ritira",n]  ["schiera_g",n]  ["sp",nome]

const FAZIONI := ["imp", "gilda", "bg", "fremen"]
const NOME_FAZIONE := {"imp": "Imperatore", "gilda": "Gilda Spaziale", "bg": "Bene Gesserit", "fremen": "Fremen"}
const NOME_ICONA := {"imp": "Imperatore", "gilda": "Gilda Spaziale", "bg": "Bene Gesserit", "fremen": "Fremen",
	"land": "Landsraad", "citta": "Città", "spezia": "Commercio della Spezia", "spia": "Spia"}
const COL_FAZIONE := {"imp": Color(0.62, 0.62, 0.6), "gilda": Color(0.86, 0.2, 0.18), "bg": Color(0.6, 0.42, 0.85), "fremen": Color(0.25, 0.6, 0.95)}
const COL_ICONA := {"imp": Color(0.62, 0.62, 0.6), "gilda": Color(0.86, 0.2, 0.18), "bg": Color(0.6, 0.42, 0.85), "fremen": Color(0.25, 0.6, 0.95),
	"land": Color(0.2, 0.68, 0.3), "citta": Color(0.3, 0.38, 0.9), "spezia": Color(0.98, 0.76, 0.1), "spia": Color(0.75, 0.75, 0.72)}
## Bonus quando si arriva a 4 influenza
const BONUS_INFLUENZA := {"imp": [["truppe", 2]], "gilda": [["solari", 3]], "bg": [["intrigo", 1]], "fremen": [["acqua", 1]]}
const COLORI := ["rosso", "blu", "verde", "arancio"]
const COL_GIOCATORE := {"rosso": Color(0.8, 0.16, 0.14), "blu": Color(0.16, 0.36, 0.85), "verde": Color(0.16, 0.6, 0.25), "arancio": Color(0.95, 0.55, 0.1)}
const NOME_RISORSA := {"solari": "solari", "spezia": "spezia", "acqua": "acqua"}

## pos: centro del riquadro dell'Agente sul tabellone (frazioni 0-1 dell'immagine)
const CASELLE := {
	"cospirazione": {"nome": "Cospirazione", "ic": "imp", "costo": {"spezia": 4}, "fx": [["solari", 5], ["truppe", 2], ["intrigo", 1]], "pos": [0.165, 0.103]},
	"ricchezza": {"nome": "Ricchezza", "ic": "imp", "fx": [["solari", 2]], "pos": [0.165, 0.204]},
	"transatlantico": {"nome": "Transatlantico Spaziale", "ic": "gilda", "costo": {"spezia": 6}, "fx": [["truppe", 5], ["acqua", 2]], "comb": true, "pos": [0.165, 0.349]},
	"viaggi": {"nome": "Viaggi Interstellari", "ic": "gilda", "fx": [["sp", "viaggi"]], "pos": [0.165, 0.449]},
	"selezione": {"nome": "Selezione Genetica", "ic": "bg", "costo": {"spezia": 2}, "fx": [["elimina"], ["pesca", 2]], "pos": [0.165, 0.595]},
	"segreti": {"nome": "Segreti", "ic": "bg", "fx": [["intrigo", 1], ["sp", "ruba_intrighi"]], "pos": [0.165, 0.695]},
	"guerrieri": {"nome": "Guerrieri Tenaci", "ic": "fremen", "costo": {"acqua": 1}, "fx": [["truppe", 2]], "comb": true, "pos": [0.165, 0.838]},
	"tute": {"nome": "Tute Distillanti", "ic": "fremen", "fx": [["acqua", 1]], "comb": true, "pos": [0.165, 0.939]},
	"consiglio": {"nome": "Gran Consiglio", "ic": "land", "costo": {"solari": 5}, "fx": [["sp", "consiglio"]], "unica": "consiglio", "pos": [0.349, 0.063]},
	"oratoria": {"nome": "Sala dell'Oratoria", "ic": "land", "fx": [["truppe", 1], ["sp", "oratoria"]], "pos": [0.665, 0.063]},
	"mentat": {"nome": "Mentat", "ic": "land", "costo": {"solari": 2}, "fx": [["pesca", 1], ["sp", "mentat"]], "pos": [0.349, 0.151]},
	"radunare": {"nome": "Radunare Truppe", "ic": "land", "costo": {"solari": 4}, "fx": [["truppe", 4]], "pos": [0.518, 0.151]},
	"maestro": {"nome": "Maestro di Scherma", "ic": "land", "costo": {"solari": 8}, "fx": [["sp", "maestro"]], "unica": "maestro", "pos": [0.665, 0.151]},
	"melange": {"nome": "Vendere Melange", "ic": "spezia", "fx": [["sp", "melange"]], "pos": [0.833, 0.065]},
	"contratto": {"nome": "Siglare Contratto", "ic": "spezia", "fx": [["solari", 3]], "pos": [0.833, 0.153]},
	"arrakeen": {"nome": "Arrakeen", "ic": "citta", "fx": [["truppe", 1], ["pesca", 1]], "comb": true, "ctrl": ["solari", 1], "pos": [0.797, 0.295]},
	"carthag": {"nome": "Carthag", "ic": "citta", "fx": [["truppe", 1], ["intrigo", 1]], "comb": true, "ctrl": ["solari", 1], "pos": [0.622, 0.327]},
	"stazione": {"nome": "Stazione di Ricerca", "ic": "citta", "costo": {"acqua": 2}, "fx": [["pesca", 3]], "comb": true, "pos": [0.458, 0.413]},
	"sietch": {"nome": "Sietch Tabr", "ic": "citta", "req": ["fremen", 2], "fx": [["truppe", 1], ["acqua", 1]], "comb": true, "pos": [0.367, 0.522]},
	"bacino": {"nome": "Bacino Imperiale", "ic": "spezia", "fx": [["sp", "raccolta", 1]], "comb": true, "creatore": 1, "ctrl": ["spezia", 1], "pos": [0.782, 0.449]},
	"hagga": {"nome": "Bacino di Hagga", "ic": "spezia", "costo": {"acqua": 1}, "fx": [["sp", "raccolta", 2]], "comb": true, "creatore": 2, "pos": [0.588, 0.508]},
	"distesa": {"nome": "Grande Distesa", "ic": "spezia", "costo": {"acqua": 2}, "fx": [["sp", "raccolta", 3]], "comb": true, "creatore": 3, "pos": [0.328, 0.621]},
}
const ORDINE_CASELLE := ["cospirazione", "ricchezza", "transatlantico", "viaggi", "selezione", "segreti", "guerrieri", "tute",
	"consiglio", "oratoria", "mentat", "radunare", "maestro", "melange", "contratto",
	"arrakeen", "carthag", "stazione", "sietch", "bacino", "hagga", "distesa"]
## Punti del tabellone (frazioni dell'immagine)
const POS_BONUS := {"bacino": [0.881, 0.449], "hagga": [0.686, 0.508], "distesa": [0.426, 0.621]}
const POS_BANDIERA := {"arrakeen": [0.776, 0.348], "carthag": [0.603, 0.378], "bacino": [0.762, 0.506]}
const POS_MENTAT := [0.442, 0.151]
const POS_CONFLITTO := [0.712, 0.731]
const POS_GUARNIGIONI := [[0.564, 0.67], [0.862, 0.67], [0.564, 0.794], [0.862, 0.794]]
const POS_INFLUENZA := {"imp": [0.069, 0.234], "gilda": [0.069, 0.481], "bg": [0.069, 0.726], "fremen": [0.069, 0.971]}  # livello 0
const PASSO_INFLUENZA := 0.0325
const POS_PV0 := [0.962, 0.957]
const PASSO_PV := 0.0533
const POS_FORZA0 := [0.5264, 0.8865]   # indicatore di Combattimento: casella 0
const POS_FORZA1 := [0.5337, 0.9133]   # casella 1; le caselle 11-20 nella riga sotto
const PASSO_FORZA := 0.0403
const RIGA_FORZA := 0.0428
const POS_CONSIGLIO := [[0.412, 0.062], [0.445, 0.062], [0.522, 0.062], [0.555, 0.062]]

## Carte Impero (67 + mazzo). n = copie, img = indice dell'immagine
const IMPERO := {
	"stilgar": {"nome": "Stilgar", "costo": 5, "fz": ["fremen"], "ic": ["fremen", "citta", "spezia"], "ag": [["acqua", 1]], "riv": [["pers", 2], ["spade", 3]], "img": 0},
	"thufir": {"nome": "Thufir Hawat", "costo": 5, "ic": ["imp", "gilda", "bg", "fremen", "citta", "spezia"], "ag": [["pesca", 1]], "riv": [["pers", 1], ["intrigo", 1]], "img": 1},
	"gurney": {"nome": "Gurney Halleck", "costo": 6, "ic": ["citta"], "ag": [["truppe", 2], ["pesca", 1]], "riv": [["pers", 2], ["paga", {"solari": 3}, [["truppe", 2], ["schiera_n", 2]]]], "img": 2},
	"lady_jessica": {"nome": "Lady Jessica", "costo": 7, "fz": ["bg"], "ic": ["bg", "land", "citta", "spezia"], "acq": [["infl", "scelta"]], "ag": [["pesca", 2]], "riv": [["pers", 3], ["spade", 1]], "img": 3},
	"liet": {"nome": "Liet Kynes", "costo": 5, "fz": ["imp", "fremen"], "ic": ["fremen", "citta"], "acq": [["infl", "imp"]], "riv": [["sp", "liet"]], "img": 4},
	"cavalcatori": {"nome": "Cavalcatori di Vermi", "costo": 6, "fz": ["fremen"], "ic": ["citta", "spezia"], "ag": [["spezia", 2]],
		"riv": [["se", "infl:fremen:2", [["spade", 4]]], ["se", "alleanza:fremen", [["spade", 2]]]], "img": 5, "n": 2},
	"kwisatz": {"nome": "Kwisatz Haderach", "costo": 8, "fz": ["bg"], "ic": ["imp", "gilda", "bg", "fremen", "land", "citta", "spezia"], "ovunque": true, "ag": [["pesca", 1]], "riv": [], "img": 6},
	"choam": {"nome": "Direttorato della CHOAM", "costo": 8, "ic": [], "acq": [["infl", "imp"], ["infl", "gilda"], ["infl", "bg"], ["infl", "fremen"]], "riv": [["solari", 3]], "img": 8},
	"legione": {"nome": "Legione di Sardaukar", "costo": 5, "fz": ["imp"], "ic": ["imp", "land"], "ag": [["truppe", 2]], "riv": [["pers", 1], ["schiera_g", 3]], "img": 9, "n": 2},
	"mohiam": {"nome": "Reverenda Madre Mohiam", "costo": 6, "fz": ["imp", "bg"], "ic": ["imp", "bg"], "ag": [["se", "bg", [["avv_scarta", 2]]]], "riv": [["pers", 2], ["spezia", 2]], "img": 11},
	"piter": {"nome": "Piter De Vries", "costo": 5, "ic": ["land", "citta"], "ag": [["intrigo", 1]], "riv": [["pers", 3], ["spade", 1]], "img": 12},
	"opulenza": {"nome": "Opulenza", "costo": 6, "fz": ["imp"], "ic": ["imp"], "ag": [["solari", 3]], "riv": [["pers", 1], ["paga", {"solari": 6}, [["pv", 1]]]], "img": 13},
	"ala": {"nome": "Ala Trasporto", "costo": 5, "ic": ["spezia"], "doppia": true, "ag": [], "riv": [["pers", 1], ["spezia", 1]], "img": 14},
	"ornitottero_c": {"nome": "Ornitottero dei Contrabbandieri", "costo": 4, "fz": ["gilda"], "ic": ["spezia"], "ag": [["se", "infl:gilda:2", [["pesca", 2]]]], "riv": [["pers", 1], ["spezia", 1]], "img": 15, "n": 2},
	"altra_memoria": {"nome": "Altra Memoria", "costo": 4, "fz": ["bg"], "ic": ["citta", "spezia"], "ag": [["sp", "altra_memoria"]], "riv": [["pers", 2]], "img": 17},
	"gioco_potere": {"nome": "Gioco di Potere", "costo": 5, "ic": ["imp", "gilda", "bg", "fremen"], "ag": [["sp", "gioco_potere"], ["elimina_se"]], "riv": [], "img": 18, "n": 3},
	"ornitottero_a": {"nome": "Ornitottero Armato", "costo": 4, "ic": ["citta", "spezia"], "ag": [["avv_perde_guarn", 1]], "riv": [["spade", 3], ["schiera_g", 1]], "img": 21, "n": 2},
	"ambasciatore": {"nome": "Ambasciatore della Gilda", "costo": 4, "fz": ["gilda"], "ic": ["land"], "ag": [["oppure", [["infl", "gilda"]], [["spezia", 2]]]],
		"riv": [["se", "alleanza:gilda", [["paga", {"spezia": 3}, [["pv", 1]]]]]], "img": 23},
	"verifica": {"nome": "Verifica di Umanità", "costo": 3, "fz": ["bg"], "ic": ["bg", "land", "citta"], "ag": [["avv_verifica"]], "riv": [["pers", 2]], "img": 24},
	"accampamento": {"nome": "Accampamento dei Fremen", "costo": 4, "fz": ["fremen"], "ic": ["spezia"], "ag": [["paga", {"spezia": 2}, [["truppe", 3]]]], "riv": [["pers", 2], ["spade", 1]], "img": 25, "n": 2},
	"duncan": {"nome": "Duncan Idaho", "costo": 4, "ic": ["citta"], "ag": [["paga", {"acqua": 1}, [["truppe", 1], ["pesca", 1]]]], "riv": [["acqua", 1], ["spade", 2]], "img": 27},
	"presa_salda": {"nome": "Presa Salda", "costo": 4, "fz": ["imp"], "ic": ["imp", "land"], "ag": [["paga", {"solari": 2}, [["infl", "scelta3"]]]], "riv": [["se", "alleanza:imp", [["pers", 4]]]], "img": 28},
	"viaggi_spaziali": {"nome": "Viaggi Spaziali", "costo": 3, "fz": ["gilda"], "ic": ["gilda"], "ag": [["pesca", 1]], "riv": [["pers", 2]], "img": 29, "n": 2},
	"chani": {"nome": "Chani", "costo": 5, "fz": ["fremen"], "ic": ["fremen", "citta", "spezia"], "acq": [["acqua", 1]], "riv": [["pers", 2], ["ritira", 99]], "img": 31},
	"fedelta": {"nome": "Fedeltà Mutevole", "costo": 3, "ic": ["land", "spezia"], "ag": [["sp", "fedelta"]], "riv": [["pers", 2]], "img": 32, "n": 2},
	"madre_sietch": {"nome": "Reverenda Madre del Sietch", "costo": 4, "fz": ["bg", "fremen"], "ic": ["bg", "fremen"], "ag": [["elimina"]], "riv": [["se", "legame", [["pers", 3], ["spezia", 1]]]], "img": 34},
	"manipolazione": {"nome": "Manipolazione Genetica", "costo": 3, "fz": ["bg"], "ic": ["land", "citta"], "ag": [["elimina"], ["se", "bg", [["spezia", 2]]]], "riv": [["pers", 2]], "img": 35, "n": 2},
	"banchieri": {"nome": "Banchieri della Gilda", "costo": 3, "fz": ["gilda"], "ic": ["imp", "gilda", "land"], "riv": [["sp", "banchieri"]], "img": 37},
	"fedaykin": {"nome": "Commandos Fedaykin", "costo": 3, "fz": ["fremen"], "ic": ["citta", "spezia"], "ag": [["elimina"]], "riv": [["pers", 1], ["se", "legame", [["spade", 3]]]], "img": 38, "n": 2},
	"cryss": {"nome": "Cryss", "costo": 3, "fz": ["fremen"], "ic": ["fremen", "spezia"], "ag": [["solari", 1]], "riv": [["spade", 1], ["se", "legame", [["infl", "fremen"]]]], "img": 40},
	"sorella": {"nome": "Sorella Bene Gesserit", "costo": 3, "fz": ["bg"], "ic": ["bg", "land"], "riv": [["oppure", [["pers", 2]], [["spade", 2]]]], "img": 41, "n": 3},
	"contrabbandieri": {"nome": "Contrabbandieri della Spezia", "costo": 2, "fz": ["gilda"], "ic": ["citta"], "ag": [["paga", {"spezia": 2}, [["infl", "gilda"], ["solari", 3]]]], "riv": [["pers", 1], ["spade", 1]], "img": 44, "n": 2},
	"reclutatore": {"nome": "Reclutatore di Arrakis", "costo": 2, "ic": ["citta"], "ag": [["truppe", 1]], "riv": [["pers", 1], ["spade", 1]], "img": 46, "n": 2},
	"jessica_arrakis": {"nome": "Jessica di Arrakis", "costo": 3, "fz": ["bg"], "ic": ["spezia"], "ag": [["se", "bg", [["pesca", 2]]]], "riv": [["pers", 1], ["spade", 2]], "img": 48},
	"cacciatore": {"nome": "Cacciatore della Spezia", "costo": 2, "fz": ["fremen"], "ic": ["fremen", "spezia"], "riv": [["pers", 1], ["spade", 1], ["se", "legame", [["spezia", 1]]]], "img": 49, "n": 2},
	"missionaria": {"nome": "Missionaria Protectiva", "costo": 1, "fz": ["bg"], "ic": ["citta"], "ag": [["se", "bg", [["infl", "scelta"]]]], "riv": [["pers", 1]], "img": 51, "n": 2},
	"amministratore": {"nome": "Amministratore della Gilda", "costo": 2, "fz": ["gilda"], "ic": ["gilda", "spezia"], "ag": [["elimina"]], "riv": [["pers", 1]], "img": 53, "n": 2},
	"voce": {"nome": "La Voce", "costo": 2, "fz": ["bg"], "ic": ["citta", "spezia"], "ag": [["sp", "voce"]], "riv": [["pers", 2]], "img": 55, "n": 2},
	"iniziata": {"nome": "Iniziata Bene Gesserit", "costo": 3, "fz": ["bg"], "ic": ["land", "citta", "spezia"], "ag": [["pesca", 1]], "riv": [["pers", 1]], "img": 57, "n": 2},
	"spia": {"nome": "Spia Imperiale", "costo": 2, "fz": ["imp"], "ic": ["imp"], "ag": [["sp", "spia"]], "riv": [["pers", 1], ["spade", 1]], "img": 59, "n": 2},
	"fanteria": {"nome": "Fanteria Sardaukar", "costo": 1, "fz": ["imp"], "ic": [], "riv": [["pers", 1], ["spade", 2]], "img": 61, "n": 2},
	"esploratore": {"nome": "Esploratore", "costo": 1, "ic": ["citta", "spezia"], "riv": [["pers", 1], ["spade", 1], ["ritira", 2]], "img": 63, "n": 2},
	"yueh": {"nome": "Dott. Yueh", "costo": 1, "ic": ["citta"], "ag": [["pesca", 1]], "riv": [["pers", 1]], "img": 65},
	"assassinio": {"nome": "Missione di Assassinio", "costo": 1, "ic": [], "elim": [["solari", 4]], "riv": [["solari", 1], ["spade", 1]], "img": 66, "n": 2},
}
## Carte iniziali (img = indice nel mazzo iniziale) e carte di riserva
const ALTRE := {
	"argomentazione": {"nome": "Argomentazione Convincente", "ic": [], "riv": [["pers", 2]], "file": "ini_00"},
	"pugnale": {"nome": "Pugnale", "ic": ["land"], "riv": [["spade", 1]], "file": "ini_02"},
	"diplomazia": {"nome": "Diplomazia", "ic": ["imp", "gilda", "bg", "fremen"], "riv": [["pers", 1]], "file": "ini_04"},
	"ricognizione": {"nome": "Ricognizione", "ic": ["citta"], "riv": [["pers", 1]], "file": "ini_05"},
	"dune": {"nome": "Dune, il Pianeta Desertico", "ic": ["spezia"], "riv": [["pers", 1]], "file": "ini_06"},
	"anello": {"nome": "Anello con Sigillo", "ic": ["land", "citta", "spezia"], "ag": [["sp", "anello"]], "riv": [["pers", 1]], "file": "ini_08"},
	"cercare_alleati": {"nome": "Cercare Alleati", "ic": ["imp", "gilda", "bg", "fremen"], "ag": [["elimina_se"]], "riv": [], "file": "ini_09"},
	"emissari": {"nome": "Emissari di Arrakis", "costo": 2, "fz": ["fremen"], "ic": ["land", "citta"], "riv": [["pers", 2]], "file": "ris_emissari"},
	"spezia_scorrere": {"nome": "La Spezia Deve Scorrere", "costo": 9, "ic": [], "acq": [["pv", 1]], "riv": [["spezia", 1]], "file": "ris_spezia"},
	"viaggi_interstellari": {"nome": "Viaggi Interstellari", "ic": ["imp", "gilda", "bg", "fremen", "land", "citta", "spezia"], "ag": [["pesca", 1], ["elimina_se"]], "riv": [], "file": "ris_viaggi"},
}
const MAZZO_INIZIALE := ["argomentazione", "argomentazione", "pugnale", "pugnale", "diplomazia", "ricognizione", "dune", "dune", "anello", "cercare_alleati"]
const RISERVA := {"emissari": 8, "spezia_scorrere": 10, "viaggi_interstellari": 6}

## Carte Intrigo: tipo T (Trama), C (Combattimento), F (Fine partita). img = indice
const INTRIGHI := {
	"acqua_vita": {"nome": "Acqua della Vita", "tipo": "T", "costo": {"acqua": 1, "spezia": 1}, "fx": [["pesca", 3]], "img": 0},
	"venditori_acqua": {"nome": "Sindacato dei Venditori Ambulanti d'Acqua", "tipo": "T", "fx": [["acqua", 1]], "img": 1},
	"missione_urgente": {"nome": "Missione Urgente", "tipo": "T", "fx": [["sp", "richiama"]], "img": 2},
	"svolta": {"nome": "Svolta Inattesa", "tipo": "T", "fx": [["solari", 2]], "img": 3},
	"dormiente": {"nome": "Il Dormiente deve svegliarsi...", "tipo": "T", "costo": {"spezia": 4}, "fx": [["pv", 1]], "img": 4},
	"sorellanza": {"nome": "Segreto della Sorellanza", "tipo": "T", "fx": [["infl", "bg"]], "img": 5},
	"ago_bilancia": {"nome": "Ago della Bilancia", "tipo": "CF", "fx": [["spade", 2]], "fine": [["sp", "spareggio"]], "img": 6},
	"al_vincitore": {"nome": "Al Vincitore...", "tipo": "V", "fx": [["spezia", 3]], "img": 7},
	"emissario": {"nome": "Inviare un Emissario", "tipo": "T", "fx": [["sp", "emissario"]], "img": 8, "n": 2, "prima": true},
	"mobilitazione": {"nome": "Mobilitazione Rapida", "tipo": "T", "fx": [["schiera_g", 99]], "img": 10},
	"incidente": {"nome": "Incidente Inscenato", "tipo": "C", "cond": "conf3", "fx": [["sp", "incidente"]], "img": 11},
	"rinforzi": {"nome": "Rinforzi", "tipo": "T", "costo": {"solari": 3}, "fx": [["truppe", 3], ["sp", "rinforzi"]], "img": 12},
	"reclutamento": {"nome": "Missione di Reclutamento", "tipo": "T", "fx": [["sp", "reclutamento"]], "img": 13, "prima": true},
	"esercito": {"nome": "Esercito Privato", "tipo": "C", "costo": {"spezia": 2}, "fx": [["spade", 5]], "img": 14, "n": 2},
	"stratega": {"nome": "Grande Stratega", "tipo": "C", "fx": [["oppure", [["spade", 3]], [["ritira", 3]]]], "img": 16, "n": 3},
	"bindu": {"nome": "Sospensione Bindu", "tipo": "T", "fx": [["pesca", 1], ["sp", "bindu"]], "img": 18, "prima": true},
	"piani": {"nome": "Piani nei Piani", "tipo": "F", "fine": [["sp", "piani"]], "img": 19},
	"infiltrare": {"nome": "Infiltrare", "tipo": "T", "fx": [["sp", "infiltrare"]], "img": 20, "prima": true},
	"usanze": {"nome": "Conoscere le loro usanze", "tipo": "T", "fx": [["infl", "fremen"]], "img": 21},
	"autorizzazione": {"nome": "Autorizzazione della Gilda", "tipo": "T", "fx": [["infl", "gilda"]], "img": 22},
	"veleni": {"nome": "Rilevatore di Veleni", "tipo": "T", "fx": [["sp", "veleni"]], "img": 24, "n": 2},
	"rispetto": {"nome": "Esigere Rispetto", "tipo": "V", "fx": [["oppure", [["infl", "scelta"]], [["paga_obbl", {"spezia": 2}, [["infl2", "scelta"]]]]]], "img": 25},
	"doppio_gioco": {"nome": "Doppio Gioco", "tipo": "T", "costo": {"solari": 1}, "fx": [["sp", "doppio_gioco"]], "img": 26},
	"suddito": {"nome": "Suddito Prediletto", "tipo": "T", "fx": [["infl", "imp"]], "img": 27},
	"carisma": {"nome": "Carisma", "tipo": "T", "fx": [["sp", "carisma"]], "img": 29, "prima": true},
	"compenso": {"nome": "Compenso del Consigliere", "tipo": "T", "cond": "consiglio", "fx": [["spezia", 2]], "img": 30},
	"mercato": {"nome": "Mercato Monopolizzato", "tipo": "F", "fine": [["sp", "mercato"]], "img": 31},
	"corruzione": {"nome": "Corruzione", "tipo": "T", "costo": {"solari": 2}, "fx": [["infl", "scelta"]], "img": 32},
	"quote": {"nome": "Quote della CHOAM", "tipo": "T", "costo": {"solari": 7}, "fx": [["pv", 1]], "img": 33},
	"ingaggio": {"nome": "Ingaggio Calcolato", "tipo": "T", "costo": {"spezia": 1}, "cond": "mentat", "fx": [["sp", "ingaggio"]], "img": 34},
	"protocolli": {"nome": "Aggirare i Protocolli", "tipo": "T", "fx": [["sp", "protocolli"]], "img": 35},
	"armata": {"nome": "Armata Alleata", "tipo": "C", "cond": "alleanza", "costo": {"spezia": 2}, "fx": [["spade", 7]], "img": 36},
	"rifocalizzazione": {"nome": "Rifocalizzazione", "tipo": "T", "fx": [["sp", "rifocalizza"], ["pesca", 1]], "img": 37},
	"imboscata": {"nome": "Imboscata", "tipo": "C", "fx": [["spade", 4]], "img": 38, "n": 2},
}

## Carte Conflitto: livello, immagine, ricompense per 1°, 2° e 3° posto
const CONFLITTI := {
	"schermaglia_a": {"nome": "Schermaglia", "liv": 1, "file": "c1_00", "prem": [[["infl", "scelta"], ["solari", 2]], [["solari", 3]], [["solari", 2]]]},
	"schermaglia_b": {"nome": "Schermaglia", "liv": 1, "file": "c1_01", "prem": [[["infl", "scelta"], ["spezia", 1]], [["spezia", 2]], [["spezia", 1]]]},
	"schermaglia_c": {"nome": "Schermaglia", "liv": 1, "file": "c1_02", "prem": [[["pv", 1]], [["acqua", 1]], [["spezia", 1]]]},
	"schermaglia_d": {"nome": "Schermaglia", "liv": 1, "file": "c1_03", "prem": [[["pv", 1]], [["intrigo", 1], ["solari", 2]], [["solari", 2]]]},
	"proteggere_bacino": {"nome": "Proteggere il Bacino Imperiale", "liv": 2, "file": "c2_00", "luogo": "bacino", "prem": [[["pv", 1], ["controllo", "bacino"]], [["acqua", 2]], [["acqua", 1]]]},
	"assedio_arrakeen": {"nome": "Assedio di Arrakeen", "liv": 2, "file": "c2_01", "luogo": "arrakeen", "prem": [[["pv", 1], ["controllo", "arrakeen"]], [["solari", 4]], [["solari", 2]]]},
	"assedio_carthag": {"nome": "Assedio di Carthag", "liv": 2, "file": "c2_02", "luogo": "carthag", "prem": [[["pv", 1], ["controllo", "carthag"]], [["intrigo", 1], ["spezia", 1]], [["spezia", 1]]]},
	"banca_gilda": {"nome": "Assalto alla Banca della Gilda", "liv": 2, "file": "c2_03", "prem": [[["solari", 6]], [["solari", 4]], [["solari", 2]]]},
	"propositi": {"nome": "Propositi Terribili", "liv": 2, "file": "c2_04", "prem": [[["pv", 1], ["elimina"]], [["acqua", 1], ["spezia", 1]], [["spezia", 1]]]},
	"macchinazioni": {"nome": "Macchinazioni", "liv": 2, "file": "c2_05", "prem": [[["scegli2", [["infl", "imp"]], [["infl", "gilda"]], [["infl", "bg"]], [["infl", "fremen"]]]], [["acqua", 1], ["solari", 2]], [["acqua", 1]]]},
	"ordine_caos": {"nome": "Ordine nel Caos", "liv": 2, "file": "c2_06", "prem": [[["sp", "mentat_premio"], ["intrigo", 1], ["solari", 2]], [["intrigo", 1], ["solari", 2]], [["solari", 2]]]},
	"razziare": {"nome": "Razziare le Scorte", "liv": 2, "file": "c2_07", "prem": [[["intrigo", 1], ["spezia", 3]], [["spezia", 2]], [["spezia", 1]]]},
	"cappa_spada": {"nome": "Cappa e Spada", "liv": 2, "file": "c2_08", "prem": [[["infl", "scelta"], ["intrigo", 2]], [["intrigo", 1], ["spezia", 1]], [["oppure", [["intrigo", 1]], [["spezia", 1]]]]]},
	"potere_deserto": {"nome": "Potere del Deserto", "liv": 2, "file": "c2_09", "prem": [[["pv", 1], ["acqua", 1]], [["acqua", 1], ["spezia", 1]], [["spezia", 1]]]},
	"visione": {"nome": "Visione Gloriosa", "liv": 3, "file": "c3_00", "prem": [[["infl2", "scelta"], ["intrigo", 1]], [["intrigo", 1], ["spezia", 3]], [["spezia", 3]]]},
	"battaglia_bacino": {"nome": "Battaglia per il Bacino Imperiale", "liv": 3, "file": "c3_01", "luogo": "bacino", "prem": [[["pv", 2], ["controllo", "bacino"]], [["spezia", 5]], [["spezia", 3]]]},
	"battaglia_carthag": {"nome": "Battaglia per Carthag", "liv": 3, "file": "c3_02", "luogo": "carthag", "prem": [[["pv", 2], ["controllo", "carthag"]], [["intrigo", 1], ["spezia", 3]], [["spezia", 3]]]},
	"battaglia_arrakeen": {"nome": "Battaglia per Arrakeen", "liv": 3, "file": "c3_03", "luogo": "arrakeen", "prem": [[["pv", 2], ["controllo", "arrakeen"]], [["scegli2", [["intrigo", 1]], [["spezia", 2]], [["solari", 3]]]], [["intrigo", 1], ["solari", 2]]]},
}

## Mazzo Casa di Hagal: casella, effetti per il Rivale, spade in combattimento. g1/g2: carta solo per 1 o 2 giocatori
const HAGAL := [
	{"c": "tute", "fx": [["infl", "fremen"]], "spade": 4, "img": 0, "n": 2},
	{"c": "segreti", "fx": [["infl", "bg"]], "spade": 1, "img": 2},
	{"c": "guerrieri", "fx": [["infl", "fremen"], ["truppe", 2]], "spade": 5, "img": 3},
	{"c": "selezione", "fx": [["infl", "bg"]], "spade": 2, "img": 4, "n": 2},
	{"c": "viaggi", "fx": [["infl", "gilda"]], "spade": 1, "img": 6, "n": 2},
	{"c": "ricchezza", "fx": [["infl", "imp"]], "spade": 3, "img": 8},
	{"c": "transatlantico", "fx": [["infl", "gilda"], ["truppe", 3]], "spade": 6, "img": 9},
	{"c": "cospirazione", "fx": [["infl", "imp"], ["truppe", 2]], "spade": 4, "img": 10, "n": 2},
	{"c": "radunare", "fx": [["truppe", 4]], "spade": 3, "img": 12, "n": 2},
	{"c": "oratoria", "fx": [["truppe", 1]], "spade": 0, "img": 14, "n": 2},
	{"c": "raccolta", "fx": [], "spade": 2, "img": 16, "n": 5},
	{"c": "carthag", "fx": [["truppe", 1]], "spade": 0, "img": 21, "n": 3},
	{"c": "rimescola", "fx": [], "spade": 0, "img": 24, "g": 2},
	{"c": "arrakeen", "fx": [["truppe", 1], ["anello"]], "spade": 1, "img": 25, "n": 3, "g": 1},
	{"c": "arrakeen", "fx": [["truppe", 1]], "spade": 1, "img": 28, "n": 3, "g": 2},
]

## Leader: abilità a sinistra (sempre attiva) e abilità dell'Anello con Sigillo
const LEADER := {
	"paul": {"nome": "Paul Atreides", "casa": "Casa degli Atreides", "img": 0, "diff": 1, "ab": "Prescienza", "ab_testo": "Puoi guardare la carta in cima al tuo mazzo in qualsiasi momento.",
		"an": "Disciplina", "an_testo": "Pesca 1 carta.", "anello": [["pesca", 1]], "rivale": false},
	"barone": {"nome": "Barone Vladimir Harkonnen", "casa": "Casa degli Harkonnen", "img": 1, "diff": 3, "ab": "Colpo da maestro",
		"ab_testo": "All'inizio della partita scegli segretamente 2 fazioni. Quando schieri 4 o più truppe nel Conflitto in un turno, rivela le tue scelte e ottieni 1 influenza presso quelle fazioni.",
		"an": "Complotto", "an_testo": "Paga 1 solari: pesca 1 carta Intrigo.", "anello": [["paga", {"solari": 1}, [["intrigo", 1]]]], "rivale": true},
	"rabban": {"nome": "Glossu \"la Bestia\" Rabban", "casa": "Casa degli Harkonnen", "img": 2, "diff": 1, "ab": "Feudo di Arrakis", "ab_testo": "Inizi la partita con 1 spezia e 1 solari aggiuntivi.",
		"an": "Brutalità", "an_testo": "Recluta 1 truppa, oppure 2 se possiedi almeno 1 Alleanza con una fazione.", "anello": [["sp", "brutalita"]], "rivale": true},
	"memnon": {"nome": "Lord Memnon Thorvald", "casa": "Casa di Thorvald", "img": 3, "diff": 1, "ab": "Contatti", "ab_testo": "Quando ottieni un seggio nel Gran Consiglio: 1 influenza presso una fazione a scelta.",
		"an": "Deposito della spezia", "an_testo": "Ottieni 1 spezia.", "anello": [["spezia", 1]], "rivale": true},
	"ariana": {"nome": "Contessa Ariana Thorvald", "casa": "Casa di Thorvald", "img": 4, "diff": 3, "ab": "Dipendente dalla spezia", "ab_testo": "Ogni volta che raccogli spezia, ottieni 1 spezia in meno e pesca 1 carta.",
		"an": "Riserve segrete", "an_testo": "Ottieni 1 acqua.", "anello": [["acqua", 1]], "rivale": true},
	"ilban": {"nome": "Conte Ilban Richese", "casa": "Casa Richese", "img": 5, "diff": 1, "ab": "Negoziatore spietato", "ab_testo": "Ogni volta che paghi solari per il costo di una casella del tabellone: pesca 1 carta.",
		"an": "Manifattura", "an_testo": "Ottieni 1 solari.", "anello": [["solari", 1]], "rivale": true},
	"helena": {"nome": "Helena Richese", "casa": "Casa Richese", "img": 6, "diff": 2, "ab": "Occhi dappertutto", "ab_testo": "Puoi inviare un Agente sulle caselle Landsraad o Città anche se occupate da un Agente avversario.",
		"an": "Manipolazione", "an_testo": "Rimuovi e sostituisci 1 carta nella Fila dell'Impero. Nel tuo turno di Rivelazione in questo round puoi acquisire la carta rimossa per 1 persuasione in meno.",
		"anello": [["sp", "manipola"]], "rivale": false},
	"leto": {"nome": "Duca Leto Atreides", "casa": "Casa degli Atreides", "img": 7, "diff": 2, "ab": "Popolarità nel Landsraad", "ab_testo": "Inviare un Agente su una casella Landsraad del tabellone ti costa 1 solari in meno.",
		"an": "Diplomazia prudente", "an_testo": "Paga 1 spezia: ottieni 1 influenza presso una fazione dove un avversario possiede più influenza di te.", "anello": [["sp", "diplomazia_prudente"]], "rivale": true},
}
const ORDINE_LEADER := ["paul", "leto", "barone", "rabban", "memnon", "ariana", "ilban", "helena"]

const DIFFICOLTA := {
	"mercenario": {"nome": "Mercenario (novizio)", "extra_giocatore": true, "mentat5": false, "truppe_rivali": 0, "carte_maestri": 5, "intrigo_rivali": false},
	"sardaukar": {"nome": "Sardaukar (veterano)", "extra_giocatore": false, "mentat5": true, "truppe_rivali": 3, "carte_maestri": 4, "intrigo_rivali": true},
	"mentat": {"nome": "Mentat (esperto)", "extra_giocatore": false, "mentat5": true, "truppe_rivali": 3, "carte_maestri": 3, "intrigo_rivali": true, "esperto": true},
	"kwisatz": {"nome": "Kwisatz Haderach (esperto+)", "extra_giocatore": false, "mentat5": true, "truppe_rivali": 3, "carte_maestri": 3, "intrigo_rivali": true, "esperto": true, "senza_maestro": true},
}

## true quando la partita usa l'espansione Ascesa di Ix (lo imposta il Motore)
static var ix := false
## true quando la partita usa l'espansione Immortalità
static var imm := false
## true quando la partita usa l'espansione Bloodlines; tuek: c'è la casella Sietch di Tuek
static var bl := false
static var tuek := false
static var blt := false          # Modulo Tecnologia di Bloodlines
## true nelle partite di Dune: Imperium – Uprising (gioco a sé, dati in DatiUp); choam: modulo CHOAM
static var up := false
static var choam := false

static func carta(id: String) -> Dictionary:
	if up:
		if DatiUp.IMPERO.has(id):
			return DatiUp.IMPERO[id]
		if DatiUp.IMPERO_CHOAM.has(id):
			return DatiUp.IMPERO_CHOAM[id]
		if DatiBl.IMPERO_TECH.has(id):
			return DatiBl.IMPERO_TECH[id]
		if DatiUp.ALTRE.has(id):
			return DatiUp.ALTRE[id]
		# carte delle espansioni giocate con Uprising
		return _carta_espansioni(id)
	if IMPERO.has(id):
		return IMPERO[id]
	var e := _carta_espansioni(id)
	if not e.is_empty():
		return e
	return ALTRE.get(id, {})

static func _carta_espansioni(id: String) -> Dictionary:
	if DatiIx.IMPERO.has(id):
		return DatiIx.IMPERO[id]
	if DatiImm.IMPERO.has(id):
		return DatiImm.IMPERO[id]
	if DatiImm.TLEILAXU.has(id):
		return DatiImm.TLEILAXU[id]
	if id == "sperimentazione":
		return DatiImm.SPERIMENTAZIONE
	if id == "controllo_spezia":
		return DatiIx.CONTROLLO
	if DatiBl.IMPERO.has(id):
		return DatiBl.IMPERO[id]
	if DatiBl.IMPERO_UP.has(id):
		return DatiBl.IMPERO_UP[id]
	if DatiBl.IMPERO_TECH.has(id):
		return DatiBl.IMPERO_TECH[id]
	if id == "viaggi_interstellari" and up:
		return ALTRE["viaggi_interstellari"]
	return {}

static func file_carta(id: String) -> String:
	if up:
		if DatiBl.IMPERO_TECH.has(id):
			return "res://assets/img/bl/%s.webp" % DatiBl.IMPERO_TECH[id]["f"]
		if DatiUp.IMPERO.has(id) or DatiUp.IMPERO_CHOAM.has(id) or DatiUp.ALTRE.has(id):
			return "res://assets/img/up/%s.webp" % carta(id).get("f", "")
		if DatiBl.IMPERO_UP.has(id):
			return "res://assets/img/bl/%s.webp" % DatiBl.IMPERO_UP[id]["f"]
		if id == "viaggi_interstellari":
			return "res://assets/img/carte/%s.webp" % ALTRE[id]["file"]
	if IMPERO.has(id):
		return "res://assets/img/carte/imp_%02d.webp" % IMPERO[id]["img"]
	if DatiIx.IMPERO.has(id):
		return "res://assets/img/ix/%s.webp" % DatiIx.IMPERO[id]["f"]
	if DatiImm.IMPERO.has(id) or DatiImm.TLEILAXU.has(id):
		return "res://assets/img/imm/%s.webp" % carta(id)["f"]
	if id == "sperimentazione":
		return "res://assets/img/imm/sperimentazione.webp"
	if id == "controllo_spezia":
		return "res://assets/img/ix/epico.webp"
	if id == "forze":
		return DatiImm.FILE_FORZE
	if DatiBl.IMPERO.has(id):
		return "res://assets/img/bl/%s.webp" % DatiBl.IMPERO[id]["f"]
	if DatiBl.IMPERO_TECH.has(id):
		return "res://assets/img/bl/%s.webp" % DatiBl.IMPERO_TECH[id]["f"]
	return "res://assets/img/carte/%s.webp" % ALTRE[id]["file"]

static func intrigo(id: String) -> Dictionary:
	if up:
		if DatiBl.INTRIGHI_TECH.has(id):
			return DatiBl.INTRIGHI_TECH[id]
		if DatiUp.INTRIGHI.has(id):
			return DatiUp.INTRIGHI[id]
		if DatiUp.INTRIGHI_CHOAM.has(id):
			return DatiUp.INTRIGHI_CHOAM[id]
		if DatiBl.INTRIGHI_UP.has(id):
			return DatiBl.INTRIGHI_UP[id]
	if INTRIGHI.has(id):
		return INTRIGHI[id]
	if DatiBl.INTRIGHI.has(id):
		return DatiBl.INTRIGHI[id]
	if DatiBl.CONTORTI.has(id):
		return DatiBl.CONTORTI[id]
	if DatiBl.INTRIGHI_TECH.has(id):
		return DatiBl.INTRIGHI_TECH[id]
	return DatiIx.INTRIGHI[id] if DatiIx.INTRIGHI.has(id) else DatiImm.INTRIGHI[id]

static func file_intrigo(id: String) -> String:
	if up:
		if DatiBl.INTRIGHI_TECH.has(id) or DatiBl.INTRIGHI_UP.has(id):
			return "res://assets/img/bl/%s.webp" % intrigo(id)["f"]
		if DatiUp.INTRIGHI.has(id) or DatiUp.INTRIGHI_CHOAM.has(id):
			return "res://assets/img/up/%s.webp" % intrigo(id).get("f", "")
	if INTRIGHI.has(id):
		return "res://assets/img/carte/int_%02d.webp" % INTRIGHI[id]["img"]
	if DatiImm.INTRIGHI.has(id):
		return "res://assets/img/imm/%s.webp" % DatiImm.INTRIGHI[id]["f"]
	if DatiBl.INTRIGHI.has(id) or DatiBl.CONTORTI.has(id) or DatiBl.INTRIGHI_TECH.has(id):
		return "res://assets/img/bl/%s.webp" % intrigo(id)["f"]
	return "res://assets/img/ix/int_%02d.webp" % DatiIx.INTRIGHI[id]["f"]

static func conflitto(id: String) -> Dictionary:
	if up:
		return DatiUp.CONFLITTI[id] if DatiUp.CONFLITTI.has(id) else DatiBl.CONFLITTI_UP.get(id, {})
	return CONFLITTI[id] if CONFLITTI.has(id) else DatiIx.CONFLITTI.get(id, {})

static func file_conflitto(id: String) -> String:
	if up:
		if DatiBl.CONFLITTI_UP.has(id):
			return "res://assets/img/bl/%s.webp" % DatiBl.CONFLITTI_UP[id]["f"]
		return "res://assets/img/up/%s.webp" % DatiUp.CONFLITTI[id]["f"]
	if CONFLITTI.has(id):
		return "res://assets/img/carte/%s.webp" % CONFLITTI[id]["file"]
	return "res://assets/img/ix/%s.webp" % DatiIx.CONFLITTI[id]["f"]

## Carte Hagal: indici da 100 in su = carte di Ix
static func hagal(i: int) -> Dictionary:
	if up:
		if i >= 400:
			return DatiBl.HAGAL_UP[i - 400]
		if i >= 300:
			return DatiBl.HAGAL[i - 300]
		if i >= 200:
			return DatiImm.HAGAL[i - 200]
		if i >= 100:
			return DatiIx.HAGAL[i - 100]
		return DatiUp.HAGAL[i]
	if i >= 300:
		return DatiBl.HAGAL[i - 300]
	if i >= 200:
		return DatiImm.HAGAL[i - 200]
	return HAGAL[i] if i < 100 else DatiIx.HAGAL[i - 100]

static func file_hagal(i: int) -> String:
	if up and i >= 400:
		return "res://assets/img/bl/%s.webp" % DatiBl.HAGAL_UP[i - 400]["f"]
	if up and i < 100:
		return "res://assets/img/up/%s.webp" % DatiUp.HAGAL[i]["f"]
	if i >= 301:
		return "res://assets/img/bl/hag_tech.webp"
	if i >= 300:
		return "res://assets/img/bl/hag_tuek.webp"
	if i < 100:
		return "res://assets/img/carte/hag_%02d.webp" % HAGAL[i]["img"]
	if i >= 200:
		return "res://assets/img/imm/hag_%02d.webp" % DatiImm.HAGAL[i - 200]["f"]
	return "res://assets/img/ix/hag_%02d.webp" % DatiIx.HAGAL[i - 100]["f"]

static func leader_esiste(id: String) -> bool:
	if up:
		return DatiUp.LEADER.has(id) or DatiUp.RIVALI.has(id) or (ix and DatiIx.LEADER.has(id)) or (bl and (DatiBl.LEADER.has(id) or DatiBl.LEADER_UP.has(id))) or (bl and DatiBl.RIVALI_UP.has(id))
	return LEADER.has(id) or DatiIx.LEADER.has(id) or DatiBl.LEADER.has(id)

static func leader(id: String) -> Dictionary:
	if up:
		if DatiUp.LEADER.has(id):
			return DatiUp.LEADER[id]
		if DatiUp.RIVALI.has(id):
			return DatiUp.RIVALI[id]
		if DatiIx.LEADER.has(id):
			return DatiIx.LEADER[id]
		if DatiBl.LEADER_UP.has(id):
			return DatiBl.LEADER_UP[id]
		if DatiBl.RIVALI_UP.has(id):
			return DatiBl.RIVALI_UP[id]
		return DatiBl.LEADER.get(id, {})
	if DatiBl.LEADER.has(id):
		return DatiBl.LEADER[id]
	return LEADER[id] if LEADER.has(id) else DatiIx.LEADER[id]

static func file_leader(id: String) -> String:
	if up:
		if DatiIx.LEADER.has(id):
			return "res://assets/img/ix/leader_%02d.webp" % DatiIx.LEADER[id]["f"]
		if DatiBl.LEADER.has(id):
			return "res://assets/img/bl/leader_%02d.webp" % DatiBl.LEADER[id]["f"]
		if DatiBl.LEADER_UP.has(id) or DatiBl.RIVALI_UP.has(id):
			return "res://assets/img/bl/%s.webp" % leader(id).get("f", "")
		return "res://assets/img/up/%s.webp" % leader(id).get("f", "")
	if LEADER.has(id):
		return "res://assets/img/leader/leader_%d.webp" % LEADER[id]["img"]
	if DatiBl.LEADER.has(id):
		return "res://assets/img/bl/leader_%02d.webp" % DatiBl.LEADER[id]["f"]
	return "res://assets/img/ix/leader_%02d.webp" % DatiIx.LEADER[id]["f"]

static func ordine_leader() -> Array:
	if up:
		var lu: Array = DatiUp.ORDINE_LEADER.duplicate()
		if not choam:
			lu.erase("shaddam")
		if ix:
			lu += DatiIx.ORDINE_LEADER
		if bl:
			lu += DatiBl.ORDINE_LEADER + DatiBl.ORDINE_LEADER_UP
		if (bl and blt) or (ix and bl):
			lu += DatiBl.ORDINE_TECH
		return lu
	var l: Array = ORDINE_LEADER.duplicate()
	if ix:
		l += DatiIx.ORDINE_LEADER
	if bl:
		l += DatiBl.ORDINE_LEADER
	if bl and blt:
		l += DatiBl.ORDINE_TECH
	return l

static func casella(c: String) -> Dictionary:
	if up:
		if c == "tuek":
			return DatiUp.CASELLA_TUEK
		if ix and DatiIx.CASELLE.has(c):
			var dx: Dictionary = DatiIx.CASELLE[c].duplicate()
			if DatiUp.POS_IX.has(c):
				dx["pos"] = DatiUp.POS_IX[c]
			return dx
		if imm and c == "stazione":
			return DatiUp.STAZIONE_IMM
		return DatiUp.CASELLE.get(c, {})
	if c == "tuek":
		return DatiBl.CASELLA_TUEK
	if DatiIx.CASELLE.has(c):
		return DatiIx.CASELLE[c]
	if ix and DatiIx.SPOSTA.has(c):
		var d: Dictionary = CASELLE[c].duplicate()
		d["pos"] = DatiIx.SPOSTA[c]
		return d
	if imm and c == "stazione":
		var d: Dictionary = CASELLE[c].duplicate()
		d["fx"] = [["pesca", 2], ["ricerca"]]
		return d
	return CASELLE[c]

## Caselle in gioco, nell'ordine del tabellone
static func ordine_caselle() -> Array:
	if up:
		var lu := []
		for c in DatiUp.ORDINE_CASELLE:
			if not (ix and c in DatiUp.IX_COPRE):
				lu.append(c)
		if ix:
			lu += DatiIx.ORDINE
		if tuek:
			lu.append("tuek")
		return lu
	var l := []
	for c in ORDINE_CASELLE:
		if not (ix and c in DatiIx.TOLTE):
			l.append(c)
	if ix:
		l += DatiIx.ORDINE
	if tuek:
		l.append("tuek")
	return l

static func tutte_caselle() -> Array:
	if up:
		return DatiUp.ORDINE_CASELLE + ["contrabbando", "negoziato", "cantiere", "tuek"]
	return ORDINE_CASELLE + DatiIx.ORDINE + ["tuek"]

static func mazzo_impero() -> Array:
	var m := []
	if up:
		for id in DatiUp.IMPERO:
			for i in DatiUp.IMPERO[id].get("n", 1):
				m.append(id)
		if choam:
			m += DatiUp.IMPERO_CHOAM.keys()
		m += _mazzo_espansioni_up()
		return m
	for id in IMPERO:
		for i in IMPERO[id].get("n", 1):
			m.append(id)
	if ix:
		for id in DatiIx.IMPERO:
			for i in DatiIx.IMPERO[id].get("n", 1):
				m.append(id)
	if imm:
		for id in DatiImm.IMPERO:
			for i in DatiImm.IMPERO[id].get("n", 1):
				m.append(id)
	if bl:
		for id in DatiBl.IMPERO:
			for i in DatiBl.IMPERO[id].get("n", 1):
				m.append(id)
	if bl and blt:
		for id in DatiBl.IMPERO_TECH:
			for i in DatiBl.IMPERO_TECH[id].get("n", 1):
				m.append(id)
	return m

## Carte Impero delle espansioni aggiunte al mazzo di Uprising
static func _mazzo_espansioni_up() -> Array:
	var m := []
	if ix:
		for id in DatiIx.IMPERO:
			for i in DatiIx.IMPERO[id].get("n", 1):
				m.append(id)
	if imm:
		for id in DatiImm.IMPERO:
			for i in DatiImm.IMPERO[id].get("n", 1):
				m.append(id)
	if bl:
		for id in DatiBl.IMPERO:
			for i in DatiBl.IMPERO[id].get("n", 1):
				m.append(id)
		for id in DatiBl.IMPERO_UP:
			if choam or not DatiBl.IMPERO_UP[id].get("choam", false):
				for i in DatiBl.IMPERO_UP[id].get("n", 1):
					m.append(id)
	return m

static func mazzo_intrighi() -> Array:
	var m := []
	if up:
		for id in DatiUp.INTRIGHI:
			for i in DatiUp.INTRIGHI[id].get("n", 1):
				m.append(id)
		if choam:
			m += DatiUp.INTRIGHI_CHOAM.keys()
		if ix:
			m += DatiIx.INTRIGHI.keys()
		if imm:
			for id in DatiImm.INTRIGHI:
				for i in DatiImm.INTRIGHI[id].get("n", 1):
					m.append(id)
		if bl:
			m += DatiBl.INTRIGHI.keys()
			for id in DatiBl.INTRIGHI_UP:
				if choam or not DatiBl.INTRIGHI_UP[id].get("choam", false):
					m.append(id)
		return m
	for id in INTRIGHI:
		for i in INTRIGHI[id].get("n", 1):
			m.append(id)
	if ix:
		m += DatiIx.INTRIGHI.keys()
	if imm:
		for id in DatiImm.INTRIGHI:
			for i in DatiImm.INTRIGHI[id].get("n", 1):
				m.append(id)
	if bl:
		m += DatiBl.INTRIGHI.keys()
	if bl and blt:
		m += DatiBl.INTRIGHI_TECH.keys()
	return m

## Tessere Tecnologia di Ascesa di Ix e del Modulo Tecnologia di Bloodlines
static func tech(id: String) -> Dictionary:
	if DatiIx.TECH.has(id):
		return DatiIx.TECH[id]
	return DatiBl.TECH[id] if DatiBl.TECH.has(id) else DatiBl.TECH_UP.get(id, {})

static func file_tech(id: String) -> String:
	if DatiIx.TECH.has(id):
		return DatiIx.file_tech(id)
	return "res://assets/img/bl/tech_%02d.webp" % tech(id)["f"]

## Un Rivale può acquisire solo le tessere con il suo contrassegno
static func tech_rivale(id: String) -> bool:
	if DatiIx.TECH.has(id):
		return DatiIx.TECH[id]["f"] in DatiIx.TECH_RIVALI
	return tech(id).get("riv", false)

static func conflitti_per_livello() -> Dictionary:
	var liv := {1: [], 2: [], 3: []}
	if up:
		for id in DatiUp.CONFLITTI:
			liv[DatiUp.CONFLITTI[id]["liv"]].append(id)
		if bl:
			for id in DatiBl.CONFLITTI_UP:
				liv[DatiBl.CONFLITTI_UP[id]["liv"]].append(id)
		return liv
	for id in CONFLITTI:
		liv[CONFLITTI[id]["liv"]].append(id)
	if ix:
		for id in DatiIx.CONFLITTI:
			liv[DatiIx.CONFLITTI[id]["liv"]].append(id)
	return liv

## Mazzo Hagal per il numero di giocatori umani (1 o 2): indici per Dati.hagal()
static func mazzo_hagal(umani: int) -> Array:
	var m := []
	if up:
		for i in DatiUp.HAGAL.size():
			var hu: Dictionary = DatiUp.HAGAL[i]
			if hu.has("g") and hu["g"] != umani:
				continue
			for k in hu.get("n", 1):
				m.append(i)
		# supplemento Rivali: con Ix si tolgono Accettare Contratto/Spedizioni, Raccogliere Sostegno e Sala delle Assemblee
		if ix:
			var tolte := []
			for k in m.size():
				if DatiUp.HAGAL[m[k]]["c"] in ["contratto_sped", "sostegno", "assemblea"]:
					tolte.append(m[k])
			for t in tolte:
				m.erase(t)
			for i in DatiIx.HAGAL.size():
				var h: Dictionary = DatiIx.HAGAL[i]
				if h.has("g") and h["g"] != umani:
					continue
				if h.get("alt", "") == "viaggi":
					continue
				for k in h.get("n", 1):
					m.append(100 + i)
		# con Immortalità nel solitario: una Stazione di Ricerca in meno e le 4 carte di Immortalità
		if imm and umani == 1:
			for k in m.size():
				if m[k] < 100 and DatiUp.HAGAL[m[k]]["c"] == "stazione":
					m.remove_at(k)
					break
			for i in DatiImm.HAGAL.size():
				m.append(200 + i)
		# Modulo Tecnologia: 4 carte Acquisire Tecnologia, solo nel solitario e non con Ix intera
		if blt and umani == 1 and not ix:
			for k in 4:
				m.append(301)
		return m
	for i in HAGAL.size():
		var h: Dictionary = HAGAL[i]
		if h.has("g") and h["g"] != umani:
			continue
		if ix and h["c"] in ["oratoria", "radunare"]:
			continue
		if imm and umani == 1 and h["c"] == "carthag":
			continue
		for k in h.get("n", 1):
			m.append(i)
	if ix:
		for i in DatiIx.HAGAL.size():
			var h: Dictionary = DatiIx.HAGAL[i]
			if h.has("g") and h["g"] != umani:
				continue
			for k in h.get("n", 1):
				m.append(100 + i)
	if imm and umani == 1:
		for i in DatiImm.HAGAL.size():
			m.append(200 + i)
	# Modulo Tecnologia senza Ix: 4 carte Acquisire Tecnologia, solo nel solitario
	if bl and blt and not ix and umani == 1:
		for k in 4:
			m.append(301)
	return m

## Posti di osservazione di Uprising, con quelli che aggiungono le espansioni
static var _posti_cache := {}
static func posti() -> Dictionary:
	var k := "%s%s" % [ix, tuek]
	if _posti_cache.has(k):
		return _posti_cache[k]
	var p := {}
	for id in DatiUp.POSTI:
		if ix and id in ["p_land2", "p_choam"]:
			continue
		p[id] = DatiUp.POSTI[id]
	if ix:
		p.merge(DatiUp.POSTI_IX)
	if tuek:
		p.merge(DatiUp.POSTO_TUEK)
	_posti_cache[k] = p
	return p

static func ordine_posti() -> Array:
	return posti().keys()

## Contratti della CHOAM: quelli di Uprising, quelli per Ascesa di Ix e quelli di Bloodlines
static func contratto(k: String) -> Dictionary:
	if DatiUp.CONTRATTI.has(k):
		return DatiUp.CONTRATTI[k]
	if DatiUp.CONTRATTI_IX.has(k):
		return DatiUp.CONTRATTI_IX[k]
	return DatiBl.CONTRATTI_UP.get(k, {})

static func file_contratto(k: String) -> String:
	if DatiBl.CONTRATTI_UP.has(k):
		return "res://assets/img/bl/%s.webp" % DatiBl.CONTRATTI_UP[k]["f"]
	return "res://assets/img/up/%s.webp" % contratto(k).get("f", "")

## Rivali di Uprising, con quelli di Bloodlines se l'espansione è in gioco
static func ordine_rivali_up() -> Array:
	var l: Array = DatiUp.ORDINE_RIVALI.duplicate()
	if bl:
		for id in DatiBl.RIVALI_UP:
			if blt or not DatiBl.RIVALI_UP[id].get("tecnologia", false):
				l.append(id)
	return l

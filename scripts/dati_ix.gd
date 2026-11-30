class_name DatiIx
## Espansione «Ascesa di Ix»: caselle, carte, Intrighi, tessere Tecnologia, Conflitti, Leader e carte Casa di Hagal.
## Nuove istruzioni degli effetti: ["mercantile"] ["tech",sconto] ["negoziatore"] ["corazzata"]
##   ["scarta_per",n,[effetti]] (scarta n carte dalla mano per ottenere gli effetti)
## Carte: "inf" = icone con Infiltrazione, "scarico" = il riquadro Rivelazione vale anche quando la carta è scartata o eliminata.

## Caselle tolte dalla copertura e caselle nuove (pos in frazioni del tabellone; oltre 1.0 = plancia di Ix a destra)
const TOLTE := ["oratoria", "radunare", "melange", "contratto"]
const CASELLE := {
	"spedizioni": {"nome": "Spedizioni Interstellari", "ic": "spezia", "req": ["gilda", 2], "fx": [["mercantile"], ["mercantile"]], "pos": [0.708, 0.078]},
	"contrabbando": {"nome": "Contrabbando", "ic": "spezia", "fx": [["solari", 1], ["mercantile"]], "pos": [0.708, 0.165]},
	"negoziato": {"nome": "Negoziato Tecnologico", "ic": "land", "fx": [["oppure", [["tech", 1]], [["negoziatore"]]]], "pos": [1.086, 0.074]},
	"cantiere": {"nome": "Corazzata", "ic": "land", "costo": {"solari": 3}, "fx": [["corazzata"], ["tech", 0]], "pos": [1.086, 0.145]},
}
const ORDINE := ["spedizioni", "contrabbando", "negoziato", "cantiere"]
const SPOSTA := {"mentat": [0.349, 0.165], "maestro": [0.531, 0.165]}   # caselle che la copertura sposta
const POS_MENTAT := [0.452, 0.163]
const POS_CONSIGLIO := [[0.429, 0.071], [0.46, 0.071], [0.535, 0.071], [0.569, 0.071]]
const POS_ROTTA := [[0.869, 0.173], [0.869, 0.146], [0.869, 0.095], [0.869, 0.04]]
const PLANCIA := [1.03, 0.02, 0.28]          # angolo e lato della plancia di Ix
const POS_NEGOZIATORI := [1.148, 0.22]
const POS_TECH := [[1.234, 0.054], [1.234, 0.14], [1.234, 0.225]]
const NOME_ROTTA := ["in porto", "1: dividendi o spezia", "2: truppe e influenza", "3: tecnologia"]

const IMPERO := {
	"jamis": {"nome": "Jamis", "costo": 2, "fz": ["fremen"], "ic": ["fremen"], "inf": ["fremen"], "ag": [["elimina"]], "riv": [["pers", 1], ["spade", 2]], "f": "impb_00"},
	"mercante_spezia": {"nome": "Mercante di Spezia", "costo": 4, "fz": ["fremen"], "ic": ["citta", "spezia"], "ag": [["se", "infl:fremen:2", [["scarta_per", 1, [["spezia", 2]]]]]], "riv": [["pers", 2], ["spade", 1]], "f": "impb_01"},
	"delegato_choam": {"nome": "Delegato della CHOAM", "costo": 1, "ic": ["spezia"], "inf": ["spezia"], "scarico": true, "riv": [["solari", 3]], "f": "impb_02"},
	"cacciatore_taglie": {"nome": "Cacciatore di Taglie", "costo": 1, "ic": ["citta"], "inf": ["citta"], "ag": [["se", "nemico", [["solari", 2]]]], "riv": [["pers", 1], ["spade", 1]], "f": "impb_03"},
	"requisire": {"nome": "Requisire", "costo": 5, "fz": ["imp"], "ic": ["land", "spezia"], "acq": [["mercantile"]], "ag": [["se", "infl:imp:2", [["tech", 0, "solari"]]]], "riv": [["pers", 2]], "f": "impb_04"},
	"imboscata_deserto": {"nome": "Imboscata nel Deserto", "costo": 3, "fz": ["fremen"], "ic": ["spezia"], "ag": [["sp", "imboscata_deserto"]], "riv": [["pers", 1], ["spade", 1]], "f": "impb_05"},
	"sayyadina": {"nome": "Sayyadina", "costo": 3, "fz": ["bg", "fremen"], "ic": ["bg", "fremen"], "ag": [["paga", {"acqua": 3}, [["pv", 1]]]], "riv": [["se", "legame", [["pers", 3]]]], "f": "impb_06"},
	"agente_infiltrato": {"nome": "Agente Infiltrato", "costo": 5, "fz": ["bg"], "ic": ["land"], "inf": ["land"], "ag": [["se", "bg", [["mercantile"], ["mercantile"]]]], "riv": [["pers", 1], ["intrigo", 1]], "f": "impb_07"},
	"diritti_atterraggio": {"nome": "Diritti di Atterraggio", "costo": 4, "fz": ["gilda"], "ic": ["citta"], "ag": [["mercantile"]], "riv": [["pers", 2]], "f": "impb_08"},
	"assalto": {"nome": "Assalto su Vasta Scala", "costo": 8, "fz": ["imp"], "ic": ["imp", "citta"], "acq": [["corazzata"]], "ag": [["truppe", 2]], "riv": [["pers", 2], ["sp", "assalto"]], "f": "impb_09"},
	"rete_potere": {"nome": "Rete di Potere", "costo": 4, "fz": ["bg"], "ic": ["bg"], "inf": ["bg"],
		"ag": [["se", "infl:imp:2", [["solari", 2]]], ["se", "infl:gilda:2", [["pesca", 1]]], ["se", "infl:fremen:2", [["acqua", 1]]]], "riv": [["pers", 1], ["infl", "scelta"]], "f": "impb_10"},
	"patto_ix_gilda": {"nome": "Patto Ix-Gilda", "costo": 3, "fz": ["gilda"], "ic": ["gilda"], "ag": [["scarta_per", 2, [["corazzata"]]]], "scarico": true, "riv": [["negoziatore"], ["negoziatore"]], "f": "impb_11"},
	"shai_hulud": {"nome": "Shai-Hulud", "costo": 7, "fz": ["fremen"], "ic": ["spezia"], "acq": [["elimina"]], "ag": [["sp", "shai_hulud"]], "riv": [["se", "legame", [["spade", 5]]]], "f": "impb_12"},
	"truppa_assalto": {"nome": "Truppa d'Assalto Imperiale", "costo": 3, "fz": ["imp"], "ic": [], "riv": [["pers", 1], ["spade", 2], ["se", "agente_imp", [["spade", 3]]]], "f": "impb_13"},
	"accordo_gilda": {"nome": "Accordo con la Gilda", "costo": 6, "fz": ["gilda"], "ic": ["gilda"], "inf": ["gilda"], "sconto_transatlantico": 2, "scarico": true, "riv": [["acqua", 1], ["se", "alleanza:gilda", [["spezia", 3]]]], "f": "impb_14"},
	"intrigo_corte": {"nome": "Intrigo di Corte", "costo": 2, "fz": ["imp"], "ic": ["imp"], "inf": ["imp"], "ag": [["sp", "intrigo_corte"]], "riv": [["pers", 1], ["spade", 1]], "f": "impb_15"},
	"capo_gilda": {"nome": "Amministratore Capo della Gilda", "costo": 4, "fz": ["gilda"], "ic": ["gilda", "citta", "spezia"], "ag": [["scarta_per", 1, [["elimina"]]]], "riv": [["pers", 1], ["mercantile"]], "f": "impb_16"},
	"bashar": {"nome": "Bashar Imperiale", "costo": 4, "fz": ["imp"], "ic": ["citta"], "ag": [["oppure", [["truppe", 1]], [["elimina"]]]], "riv": [["pers", 1], ["spade", 2], ["sp", "bashar"]], "f": "impb_17"},
	"esmar_tuek": {"nome": "Esmar Tuek", "costo": 5, "fz": ["gilda"], "ic": ["citta", "spezia"], "ag": [["paga", {"spezia": 1}, [["infl", "gilda"], ["pesca", 1]]]], "scarico": true, "riv": [["spezia", 2], ["solari", 2]], "f": "impb_18"},
	"ricettatore": {"nome": "Ricettatore Locale", "costo": 3, "ic": ["citta"], "ag": [["oppure", [["paga_obbl", {"spezia": 2}, [["solari", 5]]]], [["paga_obbl", {"solari": 5}, [["spezia", 4]]]], [["nulla"]]]], "riv": [["pers", 2]], "f": "impb_19"},
	"arte_magica": {"nome": "Arte Magica", "costo": 3, "fz": ["bg"], "ic": ["citta", "spezia"], "ag": [["sp", "altro_turno"]], "riv": [["pers", 1], ["spade", 2]], "f": "impb_20"},
	"divieto_satelliti": {"nome": "Divieto dei Satelliti", "costo": 5, "fz": ["gilda", "fremen"], "ic": ["gilda", "fremen"], "ag": [["scarta_per", 1, [["spezia", 1], ["acqua", 1]]]], "riv": [["pers", 1], ["ritira", 2]], "f": "impb_21"},
	"venditore_acqua": {"nome": "Venditore d'Acqua", "costo": 1, "ic": [], "acq": [["acqua", 1]], "scarico": true, "riv": [["acqua", 1]], "f": "impb_22"},
	"ingegnere": {"nome": "Ingegnere Ixiano", "costo": 5, "ic": ["spezia"], "ag": [["tech", 0]], "riv": [["sp", "ingegnere"]], "f": "impa_00", "n": 2},
	"nell_ombra": {"nome": "Nell'Ombra", "costo": 2, "fz": ["bg"], "ic": ["land", "citta"], "ag": [["se", "infl:bg:2", [["scarta_per", 1, [["infl", "scelta_no_bg"]]]]]], "scarico": true, "riv": [["infl", "bg"]], "f": "impa_01", "n": 2},
	"ritirata": {"nome": "Ritirata Negoziata", "costo": 4, "ic": ["land", "citta", "spezia"], "acq": [["truppe", 1]], "riv": [["pers", 2], ["sp", "ritirata"]], "f": "impa_02", "n": 2},
	"flotta_mercantili": {"nome": "Flotta di Mercantili", "costo": 2, "ic": ["spezia"], "scarico": true, "riv": [["mercantile"]], "f": "impa_03", "n": 2},
	"tradimento": {"nome": "Tradimento", "costo": 6, "ic": ["imp", "gilda", "bg", "fremen"], "ag": [["sp", "gioco_potere"], ["elimina_se"]], "scarico": true, "riv": [["truppe", 2], ["schiera_n", 2]], "f": "impa_04", "n": 2},
	"veridica": {"nome": "Veridica", "costo": 3, "fz": ["imp", "bg"], "ic": ["imp", "bg", "land"], "ag": [["scarta_per", 1, [["pesca", 1]]]], "riv": [["pers", 1], ["spade", 1]], "f": "impa_05", "n": 2},
}

const INTRIGHI := {
	"forze_segrete": {"nome": "Forze Segrete", "tipo": "T", "cond": "consiglio", "fx": [["truppe", 2]], "f": 0},
	"armamenti": {"nome": "Armamenti Avanzati", "tipo": "TC", "fx": [["sp", "armamenti"]], "f": 1},
	"sonda": {"nome": "Sonda Ixiana", "tipo": "T", "cond": "mano2", "fx": [["scarta_per", 2, [["pesca", 2]]]], "f": 2},
	"sfoltire": {"nome": "Sfoltire", "tipo": "T", "costo": {"solari": 1}, "fx": [["elimina"]], "f": 3},
	"pugno_ferro": {"nome": "Pugno di Ferro", "tipo": "T", "fx": [["sp", "pugno_ferro"]], "f": 4},
	"quid_pro_quo": {"nome": "Quid Pro Quo", "tipo": "T", "costo": {"spezia": 2}, "fx": [["sp", "quid_pro_quo"]], "f": 5},
	"spinta": {"nome": "Spinta Strategica", "tipo": "C", "fx": [["spade", 2], ["sp", "spinta"]], "f": 6},
	"accelerare": {"nome": "Accelerare", "tipo": "T", "costo": {"spezia": 1}, "fx": [["mercantile"]], "f": 7},
	"seconda_ondata": {"nome": "Seconda Ondata", "tipo": "C", "fx": [["spade", 2], ["schiera_g", 2], ["schiera_cor"]], "f": 8},
	"ricatto": {"nome": "Ricatto", "tipo": "C", "cond": "influenza", "fx": [["sp", "ricatto"]], "f": 9},
	"cassa_guerra": {"nome": "Cassa di Guerra", "tipo": "CF", "costo_c": {"solari": 2}, "fx": [["paga_obbl", {"solari": 2}, [["spade", 4]]]], "fine": [["sp", "cassa_guerra"]], "f": 10},
	"intravedere": {"nome": "Intravedere il Sentiero", "tipo": "T", "costo": {"spezia": 1}, "fx": [["acqua", 1], ["pesca", 1]], "f": 11},
	"cultura_macchine": {"nome": "Cultura delle Macchine", "tipo": "TF", "fx": [["tech", 0]], "fine": [["sp", "cultura_macchine"]], "f": 12},
	"grande_cospirazione": {"nome": "Grande Cospirazione", "tipo": "F", "fine": [["sp", "grande_cospirazione"]], "f": 13},
	"astuzia": {"nome": "Astuzia", "tipo": "TC", "fx": [["sp", "astuzia"]], "f": 14},
	"diversivo": {"nome": "Diversivo", "tipo": "T", "cond": "schierate4", "fx": [["mercantile"]], "f": 15},
	"torrette": {"nome": "Torrette", "tipo": "C", "fx": [["spade", 2], ["sp", "torrette"]], "f": 16},
}

## Tessere Tecnologia: costo in spezia, effetto all'acquisto, abilità. "gira": si usa una volta per round nel proprio turno
const TECH := {
	"navi_invasione": {"nome": "Navi d'Invasione", "costo": 5, "acq": [["truppe", 4]], "gira": true, "uso": [["scarta_per", 1, [["sp", "infiltrare"]]]], "testo": "Gira e scarta 1 carta: gli Agenti nemici non bloccano il tuo Agente in questo turno.", "f": 0},
	"droni": {"nome": "Droni d'Addestramento", "costo": 3, "gira": true, "uso": [["truppe", 1]], "testo": "Gira: recluta 1 truppa.", "f": 1},
	"motore_holtzman": {"nome": "Motore Holtzman", "costo": 6, "testo": "Inizio del round: pesca 1 carta. Fine partita: 1 Punto Vittoria se possiedi almeno 2 La Spezia Deve Scorrere.", "f": 2},
	"artiglieria": {"nome": "Artiglieria", "costo": 1, "testo": "Rivelazione: +1 spada per ogni carta rivelata che fornisce spade.", "f": 3},
	"smaltimento": {"nome": "Impianto di Smaltimento", "costo": 3, "acq": [["elimina"]], "testo": "Rivelazione: con 6 o più persuasione puoi eliminare 1 tua carta in gioco.", "f": 4},
	"oloproiettori": {"nome": "Oloproiettori", "costo": 3, "gira": true, "uso": [["scarta_per", 1, [["pesca", 1]]]], "testo": "Gira e scarta 1 carta: pesca 1 carta.", "f": 5},
	"ordigni": {"nome": "Ordigni", "costo": 3, "testo": "Quando vinci un Conflitto con una corazzata puoi rimetterla nella scorta per 1 Punto Vittoria invece di controllare una casella.", "f": 6},
	"armi_proibite": {"nome": "Armi Proibite", "costo": 4, "testo": "Rivelazione: se hai un seggio nel Gran Consiglio, 4 spade.", "f": 7},
	"trasporti": {"nome": "Trasporti Truppe", "costo": 2, "testo": "Quando recluti truppe dalla Rotta commerciale ne recluti 1 in più e puoi schierarle nel Conflitto.", "f": 8},
	"memoregistratori": {"nome": "Memoregistratori", "costo": 2, "acq": [["infl", "scelta"]], "testo": "Fine partita: con 3 o più influenza su tutte e 4 le piste, 1 Punto Vittoria.", "f": 9},
	"trappole_vento": {"nome": "Trappole a Vento", "costo": 2, "acq": [["acqua", 1]], "testo": "Quando vinci un Conflitto: 1 acqua.", "f": 10},
	"pellicola_minimic": {"nome": "Pellicola Minimic", "costo": 2, "testo": "Rivelazione: 1 persuasione.", "f": 11},
	"satelliti_spia": {"nome": "Satelliti Spia", "costo": 4, "uso_elimina": {"spezia": 3}, "testo": "Paga 3 spezia ed elimina la tessera: 1 Punto Vittoria. Fine partita: 1 Punto Vittoria per ogni fazione dove hai 1 influenza o meno.", "f": 12},
	"chaumurky": {"nome": "Chaumurky", "costo": 4, "acq": [["intrigo", 2]], "testo": "Fine partita: vinci gli spareggi.", "f": 13},
	"spazioporto": {"nome": "Spazioporto", "costo": 5, "acq": [["pesca", 2]], "testo": "Puoi mettere le carte che acquisisci in cima al tuo mazzo.", "f": 14},
	"flotta_navette": {"nome": "Flotta di Navette", "costo": 6, "acq": [["scegli2", [["infl", "imp"]], [["infl", "gilda"]], [["infl", "bg"]], [["infl", "fremen"]]]], "testo": "Inizio del round: 2 solari.", "f": 15},
	"spie_soniche": {"nome": "Spie Soniche", "costo": 2, "acq": [["intrigo", 1]], "uso_elimina": {}, "testo": "Elimina la tessera: metti i tuoi Intrighi in fondo al mazzo e ne peschi altrettanti.", "f": 16},
	"ammiraglia": {"nome": "Ammiraglia", "costo": 8, "acq": [["pv", 1]], "gira": true, "uso": [["paga_obbl", {"solari": 4}, [["truppe", 3]]]], "costo_uso": {"solari": 4}, "testo": "Gira e paga 4 solari: recluta 3 truppe.", "f": 17},
}

const CONFLITTI := {
	"schermaglia_ix_a": {"nome": "Schermaglia", "liv": 1, "f": "conf_2", "prem": [[["mercantile"], ["truppe", 1]], [["spezia", 2]], [["spezia", 1]]]},
	"schermaglia_ix_b": {"nome": "Schermaglia", "liv": 1, "f": "conf_3", "prem": [[["mercantile"], ["spezia", 1]], [["solari", 3]], [["solari", 2]]]},
	"monopolio": {"nome": "Monopolio Commerciale", "liv": 2, "f": "conf_0", "prem": [[["mercantile"], ["mercantile"], ["truppe", 1]], [["intrigo", 1], ["acqua", 1]], [["oppure", [["intrigo", 1]], [["acqua", 1]]]]]},
	"supremazia": {"nome": "Supremazia Economica", "liv": 3, "f": "conf_1", "prem": [[["pv", 1], ["paga", {"solari": 6}, [["pv", 1]]], ["paga", {"spezia": 4}, [["pv", 1]]]], [["pv", 1]], [["spezia", 2], ["solari", 2]]]},
}

## Carte Casa di Hagal di Ix. "alt": casella alternativa se il Rivale ha meno di 2 influenza presso la Gilda
const HAGAL := [
	{"c": "spedizioni", "fx": [["mercantile"], ["mercantile"]], "alt": "contrabbando", "alt_fx": [["mercantile"]], "spade": 2, "f": 0},
	{"c": "spedizioni", "fx": [["mercantile"], ["mercantile"]], "spade": 3, "f": 1},
	{"c": "spedizioni", "fx": [["mercantile"], ["mercantile"]], "alt": "viaggi", "alt_fx": [["infl", "gilda"]], "spade": 2, "f": 2},
	{"c": "negoziato", "fx": [["sp", "rivale_negoziato"]], "spade": 0, "f": 3, "n": 2, "g": 1},
	{"c": "cantiere", "fx": [["corazzata"], ["truppe", 1]], "spade": 3, "f": 4, "n": 2, "g": 2},
	{"c": "cantiere", "fx": [["corazzata"], ["tech", 0]], "spade": 3, "f": 5, "n": 2, "g": 1},
]

const LEADER := {
	"yuna": {"nome": "\"Principessa\" Yuna Moritani", "casa": "Casa Moritani", "f": 0, "ab": "Operazione di contrabbando", "ab_testo": "Inizi la partita senza acqua. Ogni volta che ottieni solari nel tuo turno, ne ottieni 1 in più.",
		"an": "Consegna finale", "an_testo": "Paga 7 solari: 1 influenza a scelta, 1 truppa e 1 spezia.", "anello": [["paga", {"solari": 7}, [["infl", "scelta"], ["truppe", 1], ["spezia", 1]]]], "rivale": false},
	"rhombur": {"nome": "Principe Rhombur Vernius", "casa": "Casa Vernius", "f": 2, "ab": "Cannoni laser pesanti", "ab_testo": "Le tue corazzate hanno forza 4 invece di 3.",
		"an": "Tecnologia ixiana", "an_testo": "Acquisisci una tessera Tecnologia oppure invia un Negoziatore su Ix.", "anello": [["oppure", [["tech", 0]], [["negoziatore"]]]], "rivale": true},
	"armand": {"nome": "Arciduca Armand Ecaz", "casa": "Casa Ecaz", "f": 4, "ab": "Coordinamento", "ab_testo": "Rivelazione: se hai almeno 2 Agenti su caselle Landsraad, Città o Spezia puoi eliminare 1 tua carta in gioco.",
		"an": "Coscrizione", "an_testo": "Puoi acquisire una carta di costo 3 o inferiore.", "anello": [["sp", "coscrizione"]], "rivale": false},
	"hundro": {"nome": "Visconte Hundro Moritani", "casa": "Casa Moritani", "f": 5, "ab": "Intelligence", "ab_testo": "A inizio partita guarda le prime 2 carte Intrigo: tienine una e rimetti l'altra in cima.",
		"an": "Corrieri", "an_testo": "Paga 1 spezia: muovi il tuo Mercantile.", "anello": [["paga", {"spezia": 1}, [["mercantile"]]]], "rivale": true},
	"ilesa": {"nome": "Ilesa Ecaz", "casa": "Casa Ecaz", "f": 1, "ab": "Un passo avanti", "ab_testo": "A inizio round metti da parte 1 carta della mano; al tuo secondo turno del round torna in mano e, se la usi per inviare un Agente, ottieni 1 spezia (se ha una sola icona Agente) oppure 1 solari.",
		"an": "Contatti nella Gilda", "an_testo": "Paga 1 solari: acquisisci Viaggi Interstellari.", "anello": [["paga", {"solari": 1}, [["sp", "prendi_viaggi"]]]], "rivale": false},
	"tessia": {"nome": "Tessia Vernius", "casa": "Casa Vernius", "f": 3, "ab": "Osservazione attenta", "ab_testo": "Hai un Fiutaveleni a 2 influenza su ogni fazione. Quando lo raggiungi lo prendi: il 1° scarta 1 carta per 1 spezia, il 2° dà il bonus di quella fazione, il 3° 1 influenza in più lì, il 4° bonus e influenza.",
		"an": "Doppiezza", "an_testo": "Perdi 1 influenza: ottieni 1 influenza presso una fazione dove hai ancora un Fiutaveleni.", "anello": [["sp", "doppiezza"]], "rivale": false},
}
## Tessere (numero dell'immagine) con il contrassegno dei Rivali
const TECH_RIVALI := [0, 1, 2, 6, 8, 9, 10, 12, 13, 15, 16, 17]
## Modo Epico: sostituisce una copia di Dune, il Pianeta Desertico nel mazzo iniziale
const CONTROLLO := {"nome": "Controllo della Spezia", "ic": ["spezia"], "ag": [["paga", {"spezia": 1}, [["elimina"], ["truppe", 1]]]], "riv": [["pers", 1], ["spezia", 1]], "f": "epico"}
const ORDINE_LEADER := ["rhombur", "hundro", "yuna", "armand", "ilesa", "tessia"]

## Traduzione italiana dei testi delle carte di Ix (le immagini del modulo sono in inglese)
const TESTI := {
	"jamis": "Infiltrazione Fremen. Agente: elimina 1 carta. Rivelazione: 1 persuasione, 2 spade.",
	"mercante_spezia": "Agente: con 2 influenza Fremen, scarta 1 carta per ottenere 2 spezia. Rivelazione: 2 persuasione, 1 spada.",
	"delegato_choam": "Infiltrazione Commercio della Spezia. Rivelazione (anche Scarico): 3 solari.",
	"cacciatore_taglie": "Infiltrazione Città. Agente: se lo invii su una casella con un Agente nemico, 2 solari. Rivelazione: 1 persuasione, 1 spada.",
	"requisire": "Acquisizione: muovi il Mercantile. Agente: con 2 influenza Imperatore acquisisci una Tecnologia, anche pagando in solari invece che in spezia. Rivelazione: 2 persuasione.",
	"imboscata_deserto": "Agente: per ogni truppa che schieri in questo turno puoi far ritirare un'unità nemica. Rivelazione: 1 persuasione, 1 spada.",
	"sayyadina": "Agente: paga 3 acqua per 1 Punto Vittoria. Rivelazione: Legame con i Fremen, 3 persuasione.",
	"agente_infiltrato": "Infiltrazione Landsraad. Agente: se possiedi un'altra carta Bene Gesserit in gioco, muovi il Mercantile due volte. Rivelazione: 1 persuasione, 1 Intrigo.",
	"diritti_atterraggio": "Agente: muovi il Mercantile. Rivelazione: 2 persuasione.",
	"assalto": "Acquisizione: 1 corazzata. Agente: 2 truppe. Rivelazione: 2 persuasione, 3 spade per ogni tua corazzata nel Conflitto.",
	"rete_potere": "Infiltrazione Bene Gesserit. Agente: con 2 influenza Imperatore 2 solari; con 2 Gilda pesca 1 carta; con 2 Fremen 1 acqua. Rivelazione: 1 persuasione, 1 influenza a scelta.",
	"patto_ix_gilda": "Agente: scarta 2 carte per commissionare 1 corazzata. Rivelazione (anche Scarico): invia 2 Negoziatori su Ix.",
	"shai_hulud": "Acquisizione: elimina 1 carta. Agente: elimina 1 carta per reclutare 2 truppe. Rivelazione: Legame con i Fremen, 5 spade.",
	"truppa_assalto": "Rivelazione: 1 persuasione, 2 spade; se hai un Agente su una casella dell'Imperatore, altre 3 spade.",
	"accordo_gilda": "Infiltrazione Gilda. Agente: inviare un Agente al Transatlantico Spaziale con questa carta costa 2 spezia in meno. Rivelazione (anche Scarico): 1 acqua; con l'Alleanza della Gilda, 3 spezia.",
	"intrigo_corte": "Infiltrazione Imperatore. Agente: metti 1 tuo Intrigo in fondo al mazzo per pescarne 1. Rivelazione: 1 persuasione, 1 spada.",
	"capo_gilda": "Agente: scarta 1 carta per eliminare 1 carta. Rivelazione: 1 persuasione, muovi il Mercantile.",
	"bashar": "Agente: 1 truppa oppure elimina 1 carta. Rivelazione: 1 persuasione, 2 spade, più 1 spada per ogni altra carta rivelata che fornisce spade.",
	"esmar_tuek": "Agente: paga 1 spezia per 1 influenza Gilda e pescare 1 carta. Rivelazione (anche Scarico): 2 spezia, 2 solari.",
	"ricettatore": "Agente: paga 2 spezia per 5 solari, oppure paga 5 solari per 4 spezia. Rivelazione: 2 persuasione.",
	"arte_magica": "Agente: puoi svolgere subito un altro turno dopo questo. Rivelazione: 1 persuasione, 2 spade.",
	"divieto_satelliti": "Agente: scarta 1 carta per 1 spezia e 1 acqua. Rivelazione: 1 persuasione; ritira fino a 2 tue truppe.",
	"venditore_acqua": "Acquisizione: 1 acqua. Rivelazione (anche Scarico): 1 acqua.",
	"ingegnere": "Agente: acquisisci una Tecnologia. Rivelazione: con 3 o più tessere Tecnologia, elimina questa carta per 1 Punto Vittoria.",
	"nell_ombra": "Agente: con 2 influenza Bene Gesserit, scarta 1 carta per 1 influenza presso Imperatore, Gilda o Fremen. Rivelazione (anche Scarico): 1 influenza Bene Gesserit.",
	"ritirata": "Acquisizione: 1 truppa. Rivelazione: 2 persuasione; ritira 3 tue unità per 1 influenza a scelta.",
	"flotta_mercantili": "Rivelazione (anche Scarico): muovi il Mercantile.",
	"tradimento": "Agente: ottieni 2 influenza invece di 1, poi elimina questa carta. Rivelazione (anche Scarico): 2 truppe, che puoi schierare nel Conflitto.",
	"veridica": "Agente: scarta 1 carta per pescarne 1. Rivelazione: 1 persuasione, 1 spada.",
	"forze_segrete": "Trama. Se hai un seggio nel Gran Consiglio: 2 truppe.",
	"armamenti": "Trama: paga 3 solari per 1 corazzata. Oppure Combattimento: con 3 o più tessere Tecnologia, 4 spade.",
	"sonda": "Trama. Scarta 2 carte per pescarne 2.",
	"sfoltire": "Trama. Paga 1 solari per eliminare 1 carta.",
	"pugno_ferro": "Trama. Perdi 1 truppa: 1 influenza presso la fazione sulla cui casella hai inviato un Agente in questo turno.",
	"quid_pro_quo": "Trama. Paga 2 spezia: 1 influenza presso ogni fazione che ha almeno un tuo Agente sulle sue caselle.",
	"spinta": "Combattimento. 2 spade. Se vinci questo Conflitto: 2 solari.",
	"accelerare": "Trama. Paga 1 spezia per muovere il Mercantile.",
	"seconda_ondata": "Combattimento. 2 spade. Schiera fino a 2 unità dalla guarnigione nel Conflitto.",
	"ricatto": "Combattimento. Perdi 1 influenza a scelta per 5 spade.",
	"cassa_guerra": "Combattimento: paga 2 solari per 4 spade. Oppure Fine partita: con 10 o più solari, 1 Punto Vittoria.",
	"intravedere": "Trama. Paga 1 spezia per 1 acqua e pescare 1 carta.",
	"cultura_macchine": "Trama: acquisisci una Tecnologia. Oppure Fine partita: con 3 o più tessere Tecnologia, 1 Punto Vittoria.",
	"grande_cospirazione": "Fine partita. Condizioni: 2 corazzate, almeno 1 La Spezia Deve Scorrere, 4 o più influenza su almeno 2 piste, un seggio nel Gran Consiglio. Con tre: 1 Punto Vittoria. Con tutte e quattro: 2.",
	"astuzia": "Trama: perdi 1 influenza per ottenerne 1 presso un'altra fazione. Oppure Combattimento: 2 spade.",
	"diversivo": "Trama. Quando schieri 4 o più unità nel Conflitto in un solo turno: muovi il Mercantile.",
	"torrette": "Combattimento. 2 spade. Ogni avversario ritira una corazzata.",
}

static func testo_carta(id: String) -> String:
	if not TESTI.has(id):
		return ""
	var nome: String = IMPERO[id]["nome"] if IMPERO.has(id) else INTRIGHI[id]["nome"]
	return nome + ". " + TESTI[id]

static func file_tech(id: String) -> String:
	return "res://assets/img/ix/tech_%02d.webp" % TECH[id]["f"]

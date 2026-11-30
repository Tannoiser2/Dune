class_name DatiImm
## Espansione «Immortalità»: plancia Bene Tleilax (pista Tleilaxu e pista della Ricerca), carte Tleilaxu, Innesto, nuove carte.
## Nuove istruzioni: ["tleilaxu"] ["ricerca"] ["esemplare",n] ["paga_es",n,[effetti]]
## Condizioni nuove per ["se",...]: "gen:1" "gen:2" (marcatori genetici raggiunti), "innestata"
## Carte: "innesto": true = si gioca solo insieme a un'altra carta; "ic_innesto": icone in più se innestata;
##        "tl": costo in esemplari (carta Tleilaxu).

## Pista Tleilaxu: effetti delle 7 caselle (la 4 dà anche 2 spezia al primo che arriva)
const PISTA := [[], [], [["intrigo", 1]], [], [["pv", 1]], [], [["intrigo", 1]], [["pv", 1]]]
## Pista della Ricerca: "colonna_riga" -> effetti. Ci si muove solo a destra, una riga su o giù.
const RICERCA := {
	"0_2": [["esemplare", 1]],
	"1_1": [["esemplare", 1]], "1_3": [["tleilaxu"]],
	"2_0": [["ricerca"]], "2_2": [["elimina"], ["esemplare", 1]], "2_4": [["tleilaxu"], ["esemplare", 1]],
	"3_1": [["tleilaxu"]], "3_3": [["esemplare", 1]], "3_5": [["ricerca"]],
	"4_0": [["ricerca"]], "4_2": [["esemplare", 1]], "4_4": [["solari", 1]],
	"5_1": [["spezia", 1]], "5_3": [["tleilaxu"]], "5_5": [["infl", "scelta"]],
	"6_0": [["tleilaxu"]], "6_2": [["sp", "ricerca_intrigo"]], "6_4": [["elimina"], ["esemplare", 1]],
	"7_1": [["spezia", 2]], "7_3": [["tleilaxu"]], "7_5": [["paga", {"solari": 7}, [["tleilaxu"], ["tleilaxu"]]]],
}
const NOME_NODO := {"0_2": "1 esemplare", "1_1": "1 esemplare", "1_3": "avanza sulla pista Tleilaxu", "2_0": "altra Ricerca", "2_2": "elimina 1 carta e 1 esemplare",
	"2_4": "pista Tleilaxu e 1 esemplare", "3_1": "pista Tleilaxu", "3_3": "1 esemplare", "3_5": "altra Ricerca", "4_0": "altra Ricerca", "4_2": "1 esemplare", "4_4": "1 solari",
	"5_1": "1 spezia", "5_3": "pista Tleilaxu", "5_5": "1 influenza a scelta", "6_0": "pista Tleilaxu", "6_2": "elimina 1 Intrigo: pesca 1 carta e 1 Intrigo", "6_4": "elimina 1 carta e 1 esemplare",
	"7_1": "2 spezia", "7_3": "pista Tleilaxu", "7_5": "paga 7 solari: pista Tleilaxu due volte"}
## Posizioni sulla plancia (frazioni dell'immagine)
const X_RICERCA := [0.14, 0.25, 0.362, 0.47, 0.58, 0.69, 0.80, 0.915]
const Y_RICERCA := [0.375, 0.467, 0.556, 0.644, 0.735, 0.82]
const X_PISTA := [0.09, 0.215, 0.33, 0.43, 0.60, 0.75, 0.838, 0.93]

const TLEILAXU := {
	"contaminatore": {"nome": "Contaminatore", "tl": 1, "fz": ["fremen"], "ic": ["fremen"], "ag": [["tleilaxu"]], "riv": [["pers", 1]], "f": "tl_00"},
	"mentat_deviato": {"nome": "Mentat Deviato", "tl": 4, "ic": ["land", "citta"], "innesto": true, "ag": [["sp", "richiama_agente"]], "riv": [["pers", 1], ["spade", 1], ["esemplare", 1]], "f": "tl_01"},
	"canesedia": {"nome": "Canesedia", "tl": 2, "ic": ["citta"], "innesto": true, "ag": [["sp", "canesedia"]], "riv": [["pers", 1]], "f": "tl_02"},
	"soggetto_x": {"nome": "Soggetto X-137", "tl": 2, "ic": ["land", "spezia"], "acq": [["tleilaxu"]], "ag": [["se", "gen:1", [["tleilaxu"]]]], "riv": [["pers", 1]], "f": "tl_03"},
	"allevatore_slig": {"nome": "Allevatore di Slig", "tl": 2, "ic": ["land"], "innesto": true, "ag": [["sp", "slig"], ["paga", {"solari": 5}, [["tleilaxu"]]]], "riv": [["pers", 1]], "f": "tl_05"},
	"infiltrato_tl": {"nome": "Infiltrato Tleilaxu", "tl": 2, "ic": ["citta"], "innesto": true, "sblocca": true, "ag": [["pesca", 1], ["se", "gen:2", [["intrigo", 1]]]], "riv": [["pers", 1]], "f": "tl_06"},
	"orrore": {"nome": "Orrore Ricucito", "tl": 3, "ic": ["citta"], "innesto": true, "ag": [["scegli2", [["acqua", 1]], [["truppe", 1]], [["elimina"]], [["tleilaxu"]]]], "riv": [["pers", 1], ["spade", 1]], "f": "tl_07"},
	"dalle_vasche": {"nome": "Dalle Vasche", "tl": 2, "ic": ["land"], "ag": [["truppe", 2]], "riv": [["pers", 1]], "f": "tl_08"},
	"geni_corrino": {"nome": "Geni Corrino", "tl": 1, "fz": ["imp"], "ic": ["imp"], "acq": [["solari", 2]], "ag": [["se", "innestata", [["tleilaxu"]]]], "riv": [["pers", 1]], "f": "tl_09"},
	"piter_geniale": {"nome": "Piter, Consigliere Geniale", "tl": 3, "ic": ["land", "spezia"], "ag": [["sp", "piter_geniale"]], "riv": [["pers", 1], ["spade", 1]], "f": "tl_10"},
	"svolta_scientifica": {"nome": "Svolta Scientifica", "tl": 3, "ic": ["land", "citta", "spezia"], "ag": [["ricerca"], ["se", "gen:2", [["sp", "svolta"]]]], "riv": [["pers", 1], ["spade", 1]], "f": "tl_11"},
	"spionaggio": {"nome": "Spionaggio Industriale", "tl": 1, "ic": ["land"], "ag": [["pesca", 1], ["se", "innestata", [["ricerca"], ["esemplare", 1]]]], "riv": [["pers", 1]], "f": "tl_12"},
	"usurpare": {"nome": "Usurpare", "tl": 4, "ic": [], "innesto": true, "ag": [], "riv": [["pers", 1], ["spade", 1], ["esemplare", 1]], "f": "tl_13"},
	"riflessi": {"nome": "Riflessi Innaturali", "tl": 3, "ic": ["spezia"], "innesto": true, "ag": [["se", "gen:1", [["pesca", 2]]]], "riv": [["pers", 1], ["spade", 1]], "f": "tl_14"},
	"feromoni": {"nome": "Feromoni Ammalianti", "tl": 3, "ic": ["citta", "spezia"], "innesto": true, "ag": [["sp", "feromoni"]], "riv": [["pers", 1], ["spade", 1]], "f": "tl_15"},
	"ghola": {"nome": "Ghola", "tl": 3, "ic": ["citta"], "innesto": true, "ag": [["sp", "ghola"]], "riv": [["pers", 1], ["spade", 1]], "f": "tl_16"},
	"iniziato_volto": {"nome": "Iniziato Volto Danzante", "tl": 1, "fz": ["imp", "gilda", "fremen"], "ic": ["imp", "gilda", "fremen"], "innesto": true, "ag": [], "riv": [["pers", 1]], "f": "tl_17"},
	"impostore_gilda": {"nome": "Impostore della Gilda", "tl": 2, "fz": ["gilda"], "ic": ["gilda"], "innesto": true, "ag": [["sp", "impostore"]], "riv": [["pers", 1]], "f": "tl_18"},
	"volto_danzante": {"nome": "Volto Danzante", "tl": 2, "fz": ["imp", "gilda", "fremen"], "ic": ["imp", "gilda", "fremen"], "innesto": true, "ag": [["pesca", 1]], "riv": [["pers", 1]], "f": "tl_19"},
}
const FILE_FORZE := "res://assets/img/imm/tl_04.webp"

const IMPERO := {
	"contrabbandiere_corrotto": {"nome": "Contrabbandiere Corrotto", "costo": 3, "fz": ["gilda", "fremen"], "ic": ["gilda", "spezia"], "ag": [["se", "innestata", [["spezia", 2]]]], "riv": [["pers", 1], ["spade", 1]], "f": "imp_00"},
	"cospirazione_interstellare": {"nome": "Cospirazione Interstellare", "costo": 4, "ic": ["citta"], "innesto": true, "ag": [["spezia", 1], ["sp", "cospirazione_int"]], "riv": [["pers", 2]], "f": "imp_01"},
	"lisan_al_gaib": {"nome": "Lisan al Gaib", "costo": 4, "fz": ["bg", "fremen"], "ic": ["fremen", "citta", "spezia"], "acq": [["spezia", 1]], "ag": [["se", "bg", [["infl", "fremen"]]]], "riv": [["pers", 1], ["se", "legame", [["spade", 2]]]], "f": "imp_02"},
	"occhi_sostitutivi": {"nome": "Occhi Sostitutivi", "costo": 5, "ic": ["citta"], "innesto": true, "ag": [["elimina_per", [["pesca", 1]]]], "elim": [["tleilaxu"]], "riv": [["pers", 1], ["spade", 1]], "f": "imp_03"},
	"sala_trono": {"nome": "Politica della Sala del Trono", "costo": 4, "fz": ["imp", "bg"], "ic": ["imp"], "ag": [["truppe", 1], ["elimina"]], "riv": [["pers", 1], ["infl", "bg"]], "f": "imp_04"},
	"incontro_clandestino": {"nome": "Incontro Clandestino", "costo": 4, "fz": ["bg"], "ic": [], "ag": [["infl", "bg"], ["intrigo", 1]], "riv": [["pers", 2]], "f": "imp_05"},
	"fabbricante_tute": {"nome": "Fabbricante di Tute", "costo": 5, "fz": ["fremen"], "ic": ["fremen", "citta"], "ag": [["acqua", 1], ["se", "alleanza:fremen", [["sp", "torna_in_mano"]]]], "riv": [["pers", 1], ["se", "legame", [["spezia", 2]]]], "f": "imp_06"},
	"chiavi_potere": {"nome": "Chiavi del Potere", "costo": 5, "fz": ["gilda", "bg"], "ic": ["gilda", "bg", "land"], "ag": [["se", "infl:imp:2", [["spezia", 2]]]], "riv": [["pers", 2]], "f": "imp_07"},
	"chirurgo": {"nome": "Chirurgo Tleilaxu", "costo": 3, "ic": ["imp", "citta"], "ag": [["paga_es", 2, [["tleilaxu"], ["tleilaxu"]]]], "riv": [["pers", 2], ["sp", "chirurgo"]], "f": "imp_09"},
	"prova_forza": {"nome": "Prova di Forza", "costo": 3, "fz": ["imp", "fremen"], "ic": [], "ic_se": ["piu_truppe", ["land", "spezia"]], "ag": [["pesca", 2]], "riv": [["pers", 1], ["spade", 2]], "f": "imp_10"},
	"occupazione": {"nome": "Occupazione", "costo": 8, "fz": ["gilda"], "ic": ["imp", "gilda", "bg", "fremen", "citta", "spezia"], "acq": [["truppe", 3]], "ag": [["pesca", 1], ["sp", "combatti"]], "riv": [["acqua", 1], ["spezia", 1], ["truppe", 1]], "f": "imp_11"},
	"quartiermastro": {"nome": "Quartiermastro Sardaukar", "costo": 2, "fz": ["imp"], "ic": ["land", "citta"], "ag": [["se", "innestata", [["truppe", 1], ["pesca", 1]]]], "riv": [["pers", 1], ["spade", 2]], "f": "imp_12"},
	"per_umanita": {"nome": "Per l'Umanità", "costo": 7, "fz": ["bg"], "ic": ["bg", "land", "spezia"], "ag": [["infl", "scelta"]], "riv": [["pers", 2], ["se", "alleanza:bg", [["sp", "per_umanita"]]]], "f": "imp_13"},
	"ricercatore": {"nome": "Ricercatore Bene Tleilax", "costo": 4, "ic": ["land"], "innesto": true, "ag": [["ricerca"]], "riv": [["pers", 1], ["se", "gen:1", [["pers", 1]]], ["se", "gen:2", [["pers", 1]]]], "f": "imp_14"},
	"mercanti_organi": {"nome": "Mercanti di Organi", "costo": 3, "ic": ["citta", "spezia"], "ag": [["paga_es", 1, [["solari", 4]]]], "riv": [["pers", 1], ["solari", 1]], "f": "imp_15"},
	"lungo_braccio": {"nome": "Lungo Braccio", "costo": 6, "fz": ["bg"], "ic": [], "ic_se": ["bg", ["land", "citta", "spezia"]], "ag": [["scegli2", [["infl", "imp"]], [["infl", "gilda"]], [["infl", "bg"]], [["infl", "fremen"]]]], "riv": [["pers", 1], ["intrigo", 1]], "f": "imp_16"},
	"laboratorio": {"nome": "Laboratorio Bene Tleilax", "costo": 2, "ic": ["citta", "spezia"], "ag": [["esemplare", 1]], "riv": [["pers", 1], ["se", "gen:1", [["spezia", 1]]]], "f": "imp_17"},
	"tabula_rasa": {"nome": "Tabula Rasa", "costo": 1, "ic": ["land", "citta", "spezia"], "ic_innesto": ["imp", "gilda", "bg", "fremen"], "riv": [["pers", 1]], "f": "imp_18"},
	"shadout_mapes": {"nome": "Shadout Mapes", "costo": 2, "fz": ["fremen"], "ic": ["fremen", "spezia"], "riv": [["pers", 1], ["spade", 1], ["sp", "mapes"]], "f": "imp_19"},
	"cerimonia": {"nome": "Cerimonia dell'Impero", "costo": 6, "fz": ["imp", "gilda"], "ic": ["imp", "gilda", "land"], "ag": [["_x", "hundro"]], "riv": [["pers", 3]], "f": "imp_20"},
	"unione_pianificata": {"nome": "Unione Pianificata", "costo": 3, "fz": ["bg"], "ic": ["bg"], "innesto": true, "ag": [["pesca", 1]], "riv": [["pers", 1]], "f": "impb_00", "n": 2},
	"kit_dissezione": {"nome": "Kit da Dissezione", "costo": 2, "ic": ["land", "citta"], "innesto": true, "ag": [["sp", "kit_dissezione"]], "riv": [["pers", 1], ["se", "gen:1", [["tleilaxu"]]]], "f": "impb_01", "n": 2},
	"maestro_tleilaxu": {"nome": "Maestro Tleilaxu", "costo": 5, "ic": ["land", "spezia"], "ag": [["se", "gen:1", [["sp", "maestro_tl"]]]], "riv": [["pers", 1], ["ricerca"], ["ricerca"]], "f": "impb_02", "n": 2},
	"fervore": {"nome": "Fervore Spirituale", "costo": 3, "ic": ["spezia"], "acq": [["ricerca"]], "riv": [["pers", 1], ["esemplare", 1]], "f": "impb_03", "n": 2},
	"viaggio_priorita": {"nome": "Viaggio ad Alta Priorità", "costo": 1, "fz": ["gilda"], "ic": ["land", "spezia"], "ag": [["se", "infl:gilda:2", [["oppure", [["pesca", 1]], [["sp", "combatti"]]]]]], "riv": [["pers", 1], ["solari", 1]], "f": "impb_04", "n": 2},
}
const SPERIMENTAZIONE := {"nome": "Sperimentazione", "ic": ["spezia"], "ag": [["ricerca"]], "riv": [["pers", 1], ["esemplare", 1]]}

const INTRIGHI := {
	"burattino": {"nome": "Burattino Tleilaxu", "tipo": "TF", "prima": true, "fx": [["sp", "carisma1"]], "fine": [["sp", "burattino"]], "f": "int_00", "n": 2},
	"posizionamento": {"nome": "Posizionamento Economico", "tipo": "CF", "cond_c": "conf2", "fx": [["sp", "posizionamento"]], "fine": [["sp", "cassa_guerra"]], "f": "int_01"},
	"scoperta": {"nome": "Scoperta", "tipo": "T", "fx": [["ricerca"]], "f": "int_02"},
	"burocrate": {"nome": "Burocrate Travestito", "tipo": "T", "fx": [["se", "gen:1", [["spezia", 1]]], ["se", "gen:2", [["infl", "scelta"]]]], "f": "int_03"},
	"patto_oscuro": {"nome": "Patto Oscuro", "tipo": "TF", "fx": [["esemplare", 1]], "fine": [["tleilaxu"]], "f": "int_05"},
	"studiare_melange": {"nome": "Studiare il Melange", "tipo": "TF", "fx": [["spezia", 1]], "fine": [["sp", "studiare_melange"]], "f": "int_06"},
	"contrattacco": {"nome": "Contrattacco", "tipo": "TC", "fx": [["sp", "contrattacco"]], "f": "int_07"},
	"talenti_feroci": {"nome": "Talenti Feroci", "tipo": "C", "fx": [["spade", 2], ["se", "gen:1", [["spade", 2]]], ["se", "gen:2", [["spade", 2]]]], "f": "intb_00", "n": 2},
	"affari_illeciti": {"nome": "Affari Illeciti", "tipo": "T", "fx": [["tleilaxu"]], "f": "intb_01", "n": 2},
	"sacrificio": {"nome": "Sacrificio Macabro", "tipo": "C", "cond_c": "conf2", "fx": [["sp", "sacrificio"]], "f": "intb_02", "n": 2},
	"raccolta_cellule": {"nome": "Raccolta di Cellule", "tipo": "C", "fx": [["sp", "raccolta_cellule"]], "f": "intb_03", "n": 2},
}

## Carte Casa di Hagal (solo solitario): sostituiscono le tre Carthag
const HAGAL := [
	{"c": "carthag", "fx": [["truppe", 1], ["tleilaxu"]], "spade": 0, "f": 0, "g": 1},
	{"c": "carthag", "fx": [["truppe", 1], ["tleilaxu"], ["sp", "tl_sostituisci", 1]], "spade": 0, "f": 1, "g": 1},
	{"c": "stazione", "fx": [["tleilaxu"], ["tleilaxu"]], "spade": 0, "f": 2, "g": 1},
	{"c": "carthag", "fx": [["truppe", 1], ["tleilaxu"], ["sp", "tl_sostituisci", 0]], "spade": 0, "f": 3, "g": 1},
]

const TESTI := {
	"contaminatore": "Costo 1 esemplare. Agente: avanza sulla pista Tleilaxu. Rivelazione: 1 persuasione.",
	"mentat_deviato": "Costo 4 esemplari. Innesto: puoi richiamare l'Agente che hai inviato in questo turno. Rivelazione: 1 persuasione, 1 spada, 1 esemplare.",
	"canesedia": "Costo 2 esemplari. Innesto: all'inizio del tuo turno di Rivelazione riprendi in mano l'altra carta innestata. Rivelazione: 1 persuasione.",
	"soggetto_x": "Costo 2 esemplari. Acquisizione: pista Tleilaxu. Agente: con il primo marcatore genetico, pista Tleilaxu. Rivelazione: 1 persuasione.",
	"allevatore_slig": "Costo 2 esemplari. Innesto: 1 solari per ogni icona Agente sull'altra carta innestata; paga 5 solari per avanzare sulla pista Tleilaxu. Rivelazione: 1 persuasione.",
	"infiltrato_tl": "Costo 2 esemplari. Innesto: gli Agenti nemici non bloccano il tuo Agente in questo turno; pesca 1 carta; con due marcatori genetici, 1 Intrigo. Rivelazione: 1 persuasione.",
	"orrore": "Costo 3 esemplari. Innesto: scegli due fra 1 acqua, 1 truppa, eliminare 1 carta, pista Tleilaxu. Rivelazione: 1 persuasione, 1 spada.",
	"dalle_vasche": "Costo 2 esemplari. Agente: 2 truppe. Rivelazione: 1 persuasione.",
	"geni_corrino": "Costo 1 esemplare. Acquisizione: 2 solari. Agente: se innestata, pista Tleilaxu. Rivelazione: 1 persuasione.",
	"piter_geniale": "Costo 3 esemplari. Agente: perdi 1 truppa per pescare 2 carte e fare 1 Ricerca. Rivelazione: 1 persuasione, 1 spada.",
	"svolta_scientifica": "Costo 3 esemplari. Agente: 1 Ricerca; con due marcatori genetici puoi eliminare questa carta per 1 Punto Vittoria. Rivelazione: 1 persuasione, 1 spada.",
	"spionaggio": "Costo 1 esemplare. Agente: pesca 1 carta; se innestata, 1 Ricerca e 1 esemplare. Rivelazione: 1 persuasione.",
	"usurpare": "Costo 4 esemplari. Innesto (senza icone proprie). Rivelazione: 1 persuasione, 1 spada, 1 esemplare.",
	"riflessi": "Costo 3 esemplari. Innesto: con il primo marcatore genetico pesca 2 carte. Rivelazione: 1 persuasione, 1 spada.",
	"feromoni": "Costo 3 esemplari. Innesto: se hai inviato l'Agente su una casella Fazione, elimina una delle carte innestate per 1 influenza in più presso quella fazione. Rivelazione: 1 persuasione, 1 spada.",
	"ghola": "Costo 3 esemplari. Innesto: questa carta ha lo stesso riquadro Agente dell'altra carta innestata. Rivelazione: 1 persuasione, 1 spada.",
	"iniziato_volto": "Costo 1 esemplare. Innesto. Rivelazione: 1 persuasione.",
	"impostore_gilda": "Costo 2 esemplari. Innesto: se ottieni spezia in questo turno, 1 influenza Gilda. Rivelazione: 1 persuasione.",
	"volto_danzante": "Costo 2 esemplari. Innesto: pesca 1 carta. Rivelazione: 1 persuasione.",
	"contrabbandiere_corrotto": "Agente: se innestata, 2 spezia. Rivelazione: 1 persuasione, 1 spada.",
	"cospirazione_interstellare": "Innesto: 1 spezia; se innestata a una carta Imperatore o Gilda, 1 influenza a scelta. Rivelazione: 2 persuasione.",
	"lisan_al_gaib": "Acquisizione: 1 spezia. Agente: se possiedi un'altra carta Bene Gesserit in gioco, 1 influenza Fremen. Rivelazione: 1 persuasione; Legame con i Fremen, 2 spade.",
	"occhi_sostitutivi": "Innesto: elimina 1 carta per pescarne 1. Quando questa carta viene eliminata: pista Tleilaxu. Rivelazione: 1 persuasione, 1 spada.",
	"sala_trono": "Agente: 1 truppa, elimina 1 carta. Rivelazione: 1 persuasione, 1 influenza Bene Gesserit.",
	"incontro_clandestino": "Questa carta non ha icone Agente. Agente: 1 influenza Bene Gesserit, 1 Intrigo. Rivelazione: 2 persuasione.",
	"fabbricante_tute": "Agente: 1 acqua; con l'Alleanza Fremen riprendi in mano questa carta. Rivelazione: 1 persuasione; Legame con i Fremen, 2 spezia.",
	"chiavi_potere": "Agente: con 2 influenza Imperatore, 2 spezia. Rivelazione: 2 persuasione.",
	"chirurgo": "Agente: paga 2 esemplari per avanzare due volte sulla pista Tleilaxu. Rivelazione: 2 persuasione; puoi perdere 2 truppe per 2 esemplari.",
	"prova_forza": "Se hai più truppe schierate di ogni avversario, ha le icone Landsraad e Spezia. Agente: pesca 2 carte. Rivelazione: 1 persuasione, 2 spade.",
	"occupazione": "Acquisizione: 3 truppe. Agente: pesca 1 carta; la casella vale come casella di Combattimento. Rivelazione: 1 acqua, 1 spezia, 1 truppa.",
	"quartiermastro": "Agente: se innestata, 1 truppa e pesca 1 carta. Rivelazione: 1 persuasione, 2 spade.",
	"per_umanita": "Agente: 1 influenza a scelta. Rivelazione: 2 persuasione; con l'Alleanza Bene Gesserit puoi perdere 1 influenza per 1 Punto Vittoria.",
	"ricercatore": "Innesto: 1 Ricerca. Rivelazione: 1 persuasione, più 1 per ogni marcatore genetico raggiunto.",
	"mercanti_organi": "Agente: paga 1 esemplare per 4 solari. Rivelazione: 1 persuasione, 1 solari.",
	"lungo_braccio": "Se possiedi un'altra carta Bene Gesserit in gioco, ha le icone Landsraad, Città e Spezia. Agente: 1 influenza presso due fazioni a scelta. Rivelazione: 1 persuasione, 1 Intrigo.",
	"laboratorio": "Agente: 1 esemplare. Rivelazione: 1 persuasione; con il primo marcatore genetico, 1 spezia.",
	"tabula_rasa": "Se innestata ha anche le icone delle quattro fazioni. Rivelazione: 1 persuasione.",
	"shadout_mapes": "Rivelazione: 1 persuasione, 1 spada; puoi schierare o ritirare 1 tua truppa.",
	"cerimonia": "Agente: guarda le prime 2 carte Intrigo, tienine una e rimetti l'altra in cima. Rivelazione: 3 persuasione.",
	"unione_pianificata": "Innesto: pesca 1 carta. Rivelazione: 1 persuasione.",
	"kit_dissezione": "Innesto: elimina l'altra carta innestata per 1 esemplare. Rivelazione: 1 persuasione; con il primo marcatore genetico, pista Tleilaxu.",
	"maestro_tleilaxu": "Agente: con il primo marcatore genetico puoi acquisire una carta di costo 6 o meno; con due marcatori la metti in mano. Rivelazione: 1 persuasione, 2 Ricerche.",
	"fervore": "Acquisizione: 1 Ricerca. Rivelazione: 1 persuasione, 1 esemplare.",
	"viaggio_priorita": "Agente: con 2 influenza Gilda, pesca 1 carta oppure la casella vale come casella di Combattimento. Rivelazione: 1 persuasione, 1 solari.",
	"sperimentazione": "Agente: 1 Ricerca. Rivelazione: 1 persuasione, 1 esemplare.",
	"burattino": "Trama: 1 persuasione in più nel tuo turno di Rivelazione di questo round. Oppure Fine partita: con un seggio nel Gran Consiglio e due marcatori genetici, 1 Punto Vittoria.",
	"posizionamento": "Combattimento: ritira 2 tue truppe per 3 solari. Oppure Fine partita: con 10 o più solari, 1 Punto Vittoria.",
	"scoperta": "Trama. 1 Ricerca.",
	"burocrate": "Trama. Con il primo marcatore genetico 1 spezia; con due, anche 1 influenza a scelta.",
	"patto_oscuro": "Trama: 1 esemplare. Oppure Fine partita: avanza sulla pista Tleilaxu.",
	"studiare_melange": "Trama: 1 spezia. Oppure Fine partita: con 3 o più spezia e due marcatori genetici, 1 Punto Vittoria.",
	"contrattacco": "Trama: schiera fino a 2 truppe dalla guarnigione. Oppure Combattimento: se un avversario ha giocato un Intrigo Combattimento in questo Conflitto, 4 spade.",
	"talenti_feroci": "Combattimento. 2 spade, più 2 per ogni marcatore genetico raggiunto.",
	"affari_illeciti": "Trama. Avanza sulla pista Tleilaxu.",
	"sacrificio": "Combattimento. Perdi 2 tue truppe nel Conflitto: pista Tleilaxu e 2 esemplari.",
	"raccolta_cellule": "Combattimento. Quando perdi almeno 3 truppe alla fine di un Conflitto: 2 esemplari.",
}

static func nome_di(id: String) -> String:
	if TLEILAXU.has(id): return TLEILAXU[id]["nome"]
	if IMPERO.has(id): return IMPERO[id]["nome"]
	if INTRIGHI.has(id): return INTRIGHI[id]["nome"]
	return "Sperimentazione"

static func testo_carta(id: String) -> String:
	return nome_di(id) + ". " + TESTI.get(id, "")

## Nodi raggiungibili con una Ricerca da quello attuale ("" = partenza)
static func prossimi(nodo: String) -> Array:
	if nodo == "":
		return ["0_2"]
	var p := nodo.split("_")
	var c := int(p[0]) + 1
	var l := []
	for r in [int(p[1]) - 1, int(p[1]) + 1]:
		if RICERCA.has("%d_%d" % [c, r]):
			l.append("%d_%d" % [c, r])
	return l

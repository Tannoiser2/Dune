class_name DatiUp
## Dati di Dune: Imperium – Uprising (gioco a sé). Le immagini stanno in res://assets/img/up/<f>.webp
## Istruzioni nuove (lette da MotoreUp), oltre a quelle del gioco base:
##   ["spia"] ["spia", [icone]] piazza una Spia (solo su posti collegati a caselle con quelle icone)
##   ["spia_qui"] Spia sulla casella dell'Agente di questo turno, anche su un posto occupato
##   ["px", {costi}, [effetti]] costo facoltativo: solari/spezia/acqua, "scarti":n (scarta carte), "spie":n (richiama Spie),
##        "elim_intrigo":1, "elimina":1 (elimina una carta), "elim_imp":1 (elimina un'altra carta Imperatore in gioco),
##        "elim_imp_mano":1, "elim_se":1 (elimina questa carta), "ritira":n (ritira truppe), "infl":1 (perdi 1 influenza)
##   ["per", quantita, [effetti]] ripete gli effetti: "vermi", "imp_rivelate", "fremen_gioco", "altre_spade", "contratti"
##   ["verme", n] ["muro"] ["uncini"] ["contratto"] ["richiama_agente"] ["seggio"] ["schiera_ritira"]
##   ["sp", nome] effetti speciali di Uprising (vedi MotoreUp._speciale_up)
## Condizioni nuove per ["se", ...]: "spia_rich" "creatore" "spie2" "uncini" "seggio" "maestro" "unita3"
##   "contratti:n" "spia_creatore" "scartato:fazione"

const NOME_ICONA := {"imp": "Imperatore", "gilda": "Gilda Spaziale", "bg": "Bene Gesserit", "fremen": "Fremen",
	"land": "Landsraad", "citta": "Città", "spezia": "Commercio della Spezia", "spia": "Spia"}
## Bonus quando si arriva a 4 influenza
const BONUS_INFLUENZA := {"imp": [["spia"]], "gilda": [["solari", 3]], "bg": [["intrigo", 1]], "fremen": [["acqua", 1]]}

## Caselle del tabellone. pos = riquadro dell'Agente (frazioni dell'immagine del tabellone)
const CASELLE := {
	"sardaukar": {"nome": "Sardaukar", "ic": "imp", "costo": {"spezia": 4}, "fx": [["intrigo", 1], ["truppe", 4]], "pos": [0.175, 0.102]},
	"servizio": {"nome": "Servizio Leale", "ic": "imp", "fx": [["contratto"]], "pos": [0.174, 0.204]},
	"transatlantico": {"nome": "Transatlantico", "ic": "gilda", "costo": {"spezia": 5}, "fx": [["truppe", 5]], "comb": true, "pos": [0.174, 0.348]},
	"forniture": {"nome": "Consegnare Rifornimenti", "ic": "gilda", "fx": [["acqua", 1]], "pos": [0.174, 0.448]},
	"spionaggio": {"nome": "Spionaggio", "ic": "bg", "costo": {"spezia": 1}, "fx": [["pesca", 1], ["spia"]], "pos": [0.175, 0.592]},
	"segreti": {"nome": "Segreti", "ic": "bg", "fx": [["intrigo", 1], ["sp", "ruba_intrighi"]], "pos": [0.176, 0.692]},
	"tattiche": {"nome": "Tattiche del Deserto", "ic": "fremen", "costo": {"acqua": 1}, "fx": [["truppe", 1], ["elimina"]], "comb": true, "pos": [0.175, 0.836]},
	"fremkit": {"nome": "Fremkit", "ic": "fremen", "fx": [["pesca", 1]], "comb": true, "pos": [0.173, 0.938]},
	"consiglio": {"nome": "Gran Consiglio", "ic": "land", "costo": {"solari": 5}, "fx": [["sp", "consiglio"]], "pos": [0.347, 0.063]},
	"privilegio": {"nome": "Privilegio Imperiale", "ic": "land", "req": ["imp", 2], "costo": {"solari": 3},
		"fx": [["px", {"scarta_intrigo": 1}, [["intrigo", 1]]], ["richiama_agente"], ["pesca", 1]], "pos": [0.347, 0.165]},
	"maestro": {"nome": "Maestro di Scherma", "ic": "land", "costo": {"solari": 8}, "fx": [["sp", "maestro"]], "unica": "maestro", "pos": [0.551, 0.162]},
	"assemblea": {"nome": "Sala delle Assemblee", "ic": "land", "fx": [["intrigo", 1]], "pos": [0.697, 0.063]},
	"sostegno": {"nome": "Raccogliere Sostegno", "ic": "land", "fx": [["truppe", 2], ["sp", "sostegno"]], "pos": [0.694, 0.162]},
	"spedizioni": {"nome": "Spedizioni", "ic": "spezia", "req": ["gilda", 2], "costo": {"spezia": 3}, "fx": [["solari", 5], ["infl", "scelta"]], "pos": [0.890, 0.076]},
	"contratto": {"nome": "Accettare Contratto", "ic": "spezia", "fx": [["pesca", 1], ["contratto"]], "pos": [0.889, 0.163]},
	"raffineria": {"nome": "Raffineria di Spezia", "ic": "citta", "fx": [["sp", "raffineria"]], "comb": true, "ctrl": ["solari", 1], "pos": [0.648, 0.347]},
	"arrakeen": {"nome": "Arrakeen", "ic": "citta", "fx": [["truppe", 1], ["pesca", 1]], "comb": true, "ctrl": ["solari", 1], "pos": [0.809, 0.319]},
	"stazione": {"nome": "Stazione di Ricerca", "ic": "citta", "costo": {"acqua": 2}, "fx": [["truppe", 2], ["pesca", 2]], "comb": true, "pos": [0.436, 0.368]},
	"sietch": {"nome": "Sietch Tabr", "ic": "citta", "req": ["fremen", 2], "fx": [["sp", "sietch"]], "comb": true, "pos": [0.336, 0.493]},
	"bacino": {"nome": "Bacino Imperiale", "ic": "spezia", "fx": [["sp", "raccolta", 1]], "comb": true, "creatore": 1, "ctrl": ["spezia", 1], "pos": [0.784, 0.482]},
	"hagga": {"nome": "Bacino di Hagga", "ic": "spezia", "costo": {"acqua": 1}, "fx": [["sp", "raccolta", 2]], "comb": true, "creatore": 2, "vermi": 1, "pos": [0.540, 0.530]},
	"distesa": {"nome": "Deserto Profondo", "ic": "spezia", "costo": {"acqua": 3}, "fx": [["sp", "raccolta", 4]], "comb": true, "creatore": 3, "vermi": 2, "pos": [0.357, 0.603]},
}
const ORDINE_CASELLE := ["sardaukar", "servizio", "transatlantico", "forniture", "spionaggio", "segreti", "tattiche", "fremkit",
	"consiglio", "privilegio", "maestro", "assemblea", "sostegno", "spedizioni", "contratto",
	"raffineria", "arrakeen", "stazione", "sietch", "bacino", "hagga", "distesa"]
## caselle protette dal Muro Scudo (i Conflitti su di esse non ammettono vermi finché il Muro c'è)
const PROTETTE := ["arrakeen", "raffineria", "bacino"]
const CREATORI := ["bacino", "hagga", "distesa"]

## Posti di osservazione delle Spie: caselle collegate e posizione sul tabellone
const POSTI := {
	"p_imp": {"c": ["sardaukar", "servizio"], "pos": [0.251, 0.151]},
	"p_gilda": {"c": ["transatlantico", "forniture"], "pos": [0.251, 0.395]},
	"p_bg": {"c": ["spionaggio", "segreti"], "pos": [0.252, 0.639]},
	"p_fremen": {"c": ["tattiche", "fremkit"], "pos": [0.251, 0.884]},
	"p_land1": {"c": ["consiglio", "privilegio", "maestro"], "pos": [0.475, 0.122]},
	"p_land2": {"c": ["assemblea", "sostegno"], "pos": [0.779, 0.110]},
	"p_choam": {"c": ["spedizioni", "contratto"], "pos": [0.961, 0.117]},
	"p_raff_arr": {"c": ["raffineria", "arrakeen"], "pos": [0.754, 0.269]},
	"p_staz_raff": {"c": ["stazione", "raffineria"], "pos": [0.549, 0.313]},
	"p_sietch_staz": {"c": ["sietch", "stazione"], "pos": [0.385, 0.428]},
	"p_distesa": {"c": ["distesa"], "pos": [0.438, 0.551]},
	"p_hagga": {"c": ["hagga"], "pos": [0.621, 0.479]},
	"p_bacino": {"c": ["bacino"], "pos": [0.863, 0.431]},
}
const ORDINE_POSTI := ["p_imp", "p_gilda", "p_bg", "p_fremen", "p_land1", "p_land2", "p_choam", "p_raff_arr", "p_staz_raff", "p_sietch_staz", "p_distesa", "p_hagga", "p_bacino"]

## Punti del tabellone (frazioni dell'immagine)
const POS_BONUS := {"bacino": [0.881, 0.482], "hagga": [0.621, 0.544], "distesa": [0.436, 0.617]}
const POS_BANDIERA := {"raffineria": [0.629, 0.392], "arrakeen": [0.789, 0.366], "bacino": [0.763, 0.527]}
const POS_MURO := [0.670, 0.462]
const POS_CONTRATTI := [[0.349, 0.252], [0.459, 0.252]]
const POS_CONSIGLIO := [[0.422, 0.055], [0.461, 0.055], [0.499, 0.055], [0.536, 0.054]]
const POS_CONFLITTO := [0.333, 0.722]
const POS_GUARNIGIONI := [[0.447, 0.717], [0.857, 0.717], [0.446, 0.831], [0.857, 0.831]]
const POS_UNCINI := [[0.410, 0.689], [0.893, 0.689], [0.410, 0.856], [0.892, 0.857]]
const POS_CAMPO := [[0.566, 0.716], [0.738, 0.715], [0.566, 0.827], [0.737, 0.827]]
## piste dell'influenza: x, y del livello 0 per ogni fazione; i livelli salgono di DELTA_INFL[k]
const POS_INFLUENZA := {"imp": [0.075, 0.2248], "gilda": [0.075, 0.4708], "bg": [0.075, 0.7158], "fremen": [0.075, 0.9628]}
const DELTA_INFL := [0.0, 0.0248, 0.0598, 0.0988, 0.1338, 0.1658, 0.1948]
const POS_PV0 := [0.963, 0.943]
const PASSO_PV := 0.0527
## pista del Combattimento: 0 nel cerchio, 1-10 sulla prima riga, 11-20 sulla seconda
const POS_FORZA0 := [0.436, 0.954]
const POS_FORZA1 := [0.507, 0.932]
const PASSO_FORZA := 0.0436
const RIGA_FORZA := 0.044

## Carte Impero. f = nome del file dell'immagine
const IMPERO := {
	"lealta": {"nome": "Lealtà Incrollabile", "costo": 1, "fz": ["fremen"], "ic": [], "riv": [["pers", 1], ["truppe", 1], ["se", "legame", [["schiera_ritira"]]]], "f": "unswervingLoyalty", "n": 2},
	"piegatura": {"nome": "Piegatura dello Spazio-Tempo", "costo": 1, "fz": ["gilda"], "ic": ["gilda"],
		"ag": [["px", {"scarti": 1}, [["pesca", 1]]], ["se", "scartato:gilda", [["pesca", 1]]]], "riv": [["pers", 1]], "f": "spaceTimeFolding"},
	"donna_strana": {"nome": "Donna della Via Strana", "costo": 1, "fz": ["bg"], "ic": ["citta", "spezia"], "ag": [["se", "bg", [["sp", "torna_mano"]]]], "riv": [["pers", 1], ["spade", 1]], "f": "weirdingWoman", "n": 2},
	"soldato_sard": {"nome": "Soldato Sardaukar", "costo": 1, "fz": ["imp"], "ic": ["citta"], "elim": [["intrigo", 1]], "riv": [["pers", 1], ["spade", 1]], "f": "sardaukarSoldier"},
	"raccoglitrice": {"nome": "Raccoglitrice dei Contrabbandieri", "costo": 1, "fz": ["gilda"], "ic": ["spezia"], "ag": [["se", "creatore", [["spezia", 1]]]], "riv": [["pers", 1]], "f": "smugglerHarvester", "n": 2},
	"custode": {"nome": "Custode del Creatore", "costo": 2, "fz": ["bg", "fremen"], "ic": ["citta"],
		"ag": [["se", "infl:bg:2", [["acqua", 1]]], ["se", "infl:fremen:2", [["spezia", 1]]]], "riv": [["pers", 2]], "f": "makerKeeper", "n": 2},
	"informatore": {"nome": "Informatore Affidabile", "costo": 2, "fz": ["gilda"], "ic": ["gilda"], "ag": [["spia", ["imp", "bg", "fremen"]]], "riv": [["pers", 1], ["solari", 1]], "f": "reliableInformant"},
	"missiva": {"nome": "Missiva Nascosta", "costo": 2, "fz": ["bg"], "ic": ["land"], "ag": [["se", "infl:bg:2", [["truppe", 1], ["pesca", 1]]]], "riv": [["pers", 1], ["spade", 1]], "f": "hiddenMissive"},
	"ruote": {"nome": "Ruote nelle Ruote", "costo": 2, "fz": ["imp", "gilda"], "ic": ["spia"],
		"ag": [["se", "infl:imp:2", [["solari", 2]]], ["se", "infl:gilda:2", [["spezia", 1]]]], "riv": [["pers", 1], ["spia"]], "f": "wheelsWithinWheels"},
	"tenda": {"nome": "Tenda Distillante dei Fedaykin", "costo": 2, "fz": ["fremen"], "ic": ["spezia"], "ag": [["se", "creatore", [["truppe", 1]]]], "riv": [["acqua", 1]], "f": "fedaykinStilltent"},
	"capo_spie": {"nome": "Capo delle Spie Imperiale", "costo": 2, "fz": ["imp"], "ic": ["imp", "spia"], "ag": [["se", "spia_rich", [["intrigo", 1]]]], "riv": [["pers", 1], ["spade", 1]], "f": "imperialSpymaster"},
	"rete_spie": {"nome": "Rete di Spie", "costo": 2, "fz": ["imp", "gilda"], "ic": [], "acq": [["spia"]],
		"riv": [["pers", 2], ["spade", 1], ["se", "spie2", [["px", {"spie": 1}, [["intrigo", 1]]]]]], "f": "spyNetwork"},
	"sopravvivenza": {"nome": "Sopravvivenza nel Deserto", "costo": 2, "fz": ["fremen"], "ic": ["spezia"], "ag": [["elimina"]], "riv": [["pers", 1], ["spade", 1]], "f": "desertSurvival", "n": 2},
	"infiltrato": {"nome": "Agente Infiltrato", "costo": 2, "fz": ["imp", "gilda"], "ic": ["land", "citta", "spezia"], "ag": [["sp", "ignora_req"]],
		"riv": [["oppure", [["spia"]], [["spade", 2]]]], "f": "undercoverAsset"},
	"operativa": {"nome": "Operativa Bene Gesserit", "costo": 3, "fz": ["bg"], "ic": ["bg"], "ag": [["spia"]], "riv": [["pers", 1], ["se", "spie2", [["pers", 2]]]], "f": "beneGesseritOperative", "n": 2},
	"pistola": {"nome": "Pistola Maula", "costo": 3, "fz": ["fremen"], "ic": ["citta", "spezia"], "ag": [["pesca", 1]], "riv": [["pers", 1], ["spade", 1]], "f": "maulaPistol", "n": 2},
	"martellatore": {"nome": "Martellatore", "costo": 3, "fz": ["fremen"], "ic": ["spezia"], "ag": [["sp", "doppia_bonus"]], "riv": [["pers", 1], ["spezia", 1]], "f": "thumper"},
	"mastro_acqua": {"nome": "Maestro dell'Acqua del Nord", "costo": 3, "fz": ["fremen"], "ic": ["citta"], "ag": [["acqua", 1]], "riv": [["pers", 1], ["se", "legame", [["spezia", 2]]]], "f": "nothernWatermaster"},
	"operazione": {"nome": "Operazione Segreta", "costo": 3, "ic": ["spia"], "ag": [["avv_scarta", 1]], "riv": [["spia"], ["spia"]], "f": "covertOperation"},
	"doppiogiochista": {"nome": "Doppiogiochista", "costo": 3, "fz": ["imp", "gilda"], "ic": ["land", "citta", "spezia"], "ag": [["spia_qui"]], "riv": [["pers", 1], ["spade", 1]], "f": "doubleAgent", "n": 2},
	"inviato": {"nome": "Inviato della Gilda", "costo": 3, "fz": ["gilda"], "ic": ["imp", "gilda", "bg", "fremen"],
		"ag": [["px", {"scarti": 1}, []], ["se", "scartato:gilda", [["pesca", 2]]]], "riv": [["pers", 1]], "f": "guildEnvoy"},
	"fornitore": {"nome": "Fornitore Ribelle", "costo": 3, "fz": ["fremen"], "ic": ["citta"], "ag": [["se", "spia_rich", [["truppe", 2]]]], "riv": [["spezia", 1], ["spade", 1]], "f": "rebelSupplier", "n": 2},
	"calcolo": {"nome": "Calcolo del Potere", "costo": 3, "fz": ["imp"], "ic": ["citta", "spia"], "ag": [["elimina"]],
		"riv": [["pers", 2], ["px", {"elim_imp": 1}, [["spade", 3]]]], "f": "calculusOfPower", "n": 2},
	"spia_gilda": {"nome": "Spia della Gilda", "costo": 3, "fz": ["gilda"], "ic": ["spia"], "acq": [["spia"]],
		"ag": [["px", {"scarti": 1}, [["pesca", 1]]], ["se", "scartato:gilda", [["intrigo", 1]]]], "riv": [["pers", 2], ["sp", "spia_gilda"]], "f": "guildSpy"},
	"retorica": {"nome": "Retorica Pericolosa", "costo": 3, "ic": ["land", "spia"], "ag": [["px", {"elim_se": 1}, [["infl", "scelta"]]]], "riv": [["pers", 1], ["spade", 1]], "f": "dangerousRhetoric"},
	"sentiero": {"nome": "Sentiero Ramificato", "costo": 3, "fz": ["bg"], "ic": ["bg", "citta"],
		"ag": [["se", "alleanza:bg", [["px", {"elim_intrigo": 1}, [["intrigo", 1], ["spezia", 2]]]]]], "riv": [["pers", 2]], "f": "branchingPath"},
	"stazione_eco": {"nome": "Stazione di Prova Ecologica", "costo": 3, "fz": ["fremen"], "ic": ["fremen", "citta"],
		"ag": [["paga", {"acqua": 2}, [["pesca", 2]]]], "riv": [["pers", 1], ["se", "legame", [["acqua", 1]]]], "f": "ecologicalTestingStation"},
	"bottino": {"nome": "Il Bottino della Bestia", "costo": 3, "fz": ["imp"], "ic": ["citta"], "ag": [["sp", "icone_battaglia"]], "riv": [["spade", 3]], "f": "theBeastSpoils"},
	"rifugio": {"nome": "Rifugio dei Contrabbandieri", "costo": 4, "fz": ["gilda"], "ic": ["gilda", "spezia"],
		"ag": [["paga", {"spezia": 4}, [["pv", 1]]]], "riv": [["pers", 1], ["se", "spia_creatore", [["spezia", 2]]]], "f": "smugglerHaven"},
	"shishakli": {"nome": "Shishakli", "costo": 4, "fz": ["fremen"], "ic": ["citta", "spezia"], "ag": [["px", {"elimina": 1}, [["pesca", 1]]]],
		"riv": [["spade", 2], ["se", "legame", [["infl", "fremen"]]]], "f": "shishakli"},
	"paracompasso": {"nome": "Paracompasso", "costo": 4, "ic": ["citta"], "ag": [["solari", 2]],
		"riv": [["se", "seggio", [["pers", 2], ["se", "maestro", [["pers", 1]]]]]], "f": "paracompass"},
	"coordinazione": {"nome": "Coordinazione Sardaukar", "costo": 4, "fz": ["imp"], "ic": ["imp", "land"], "ag": [["sp", "schiera_tutto"]],
		"riv": [["pers", 2], ["per", "imp_rivelate", [["spade", 1]]]], "f": "sardaukarCoordination", "n": 2},
	"trance": {"nome": "Trance della Verità", "costo": 4, "fz": ["bg"], "ic": ["imp", "gilda", "bg", "fremen"], "riv": [["pers", 1]], "f": "truthtrance", "n": 2},
	"spettacolo": {"nome": "Pubblico Spettacolo", "costo": 4, "fz": ["imp"], "ic": ["spia"], "ag": [["se", "spia_rich", [["infl", "scelta"]]]], "riv": [["pers", 1], ["spia"]], "f": "publicSpectable", "n": 2},
	"anziani": {"nome": "Anziani del Sud", "costo": 4, "fz": ["bg", "fremen"], "ic": ["bg", "fremen"], "ag": [["se", "bg", [["truppe", 2]]]],
		"riv": [["acqua", 1], ["se", "legame", [["pers", 2]]]], "f": "southernElders"},
	"oscurita": {"nome": "Camminare nell'Oscurità", "costo": 4, "fz": ["bg"], "ic": ["land", "citta", "spezia"],
		"ag": [["se", "bg", [["px", {"elimina": 1}, [["pesca", 1]]]]]], "riv": [["pers", 2], ["spade", 1]], "f": "treadInDarkness", "n": 2},
	"favore_gilda": {"nome": "Il Favore della Gilda Spaziale", "costo": 5, "fz": ["gilda"], "ic": ["gilda", "spezia"], "scartata": [["spezia", 2]], "ag": [["pesca", 1]],
		"riv": [["pers", 2], ["paga", {"spezia": 3}, [["infl", "scelta"]]]], "f": "spacingGuildFavor", "n": 2},
	"mentat_prigioniero": {"nome": "Mentat Prigioniero", "costo": 5, "ic": ["land", "spezia"], "ag": [["px", {"scarti": 1}, [["intrigo", 1], ["pesca", 1]]]],
		"riv": [["pers", 1], ["px", {"infl": 1}, [["infl", "scelta"]]]], "f": "capturedMentat"},
	"consigliere": {"nome": "Consigliere Sovversivo", "costo": 5, "ic": ["spia"], "acq": [["spia"]], "ag": [["sp", "consigliere"]], "riv": [["pers", 1]], "f": "subversiveAdvisor"},
	"comando": {"nome": "Comando", "costo": 5, "fz": ["fremen"], "ic": ["fremen", "spezia"], "ag": [["per", "vermi", [["pesca", 1]]]],
		"riv": [["pers", 2], ["spade", 1], ["per", "altre_spade", [["spade", 1]]]], "f": "leadership"},
	"altolocati": {"nome": "In Alto Loco", "costo": 5, "fz": ["imp", "bg"], "ic": ["imp", "bg"], "acq": [["spia"]], "ag": [["se", "bg", [["pesca", 1], ["spia"]]]],
		"riv": [["pers", 2], ["px", {"spie": 2}, [["pers", 3]]]], "f": "inHighPlaces"},
	"flotta": {"nome": "Flotta d'Assalto", "costo": 5, "ic": ["spia"], "acq": [["spia"]], "ag": [["se", "spia_rich", [["truppe", 3]]]], "riv": [["pers", 1], ["spade", 3]], "f": "strikeFleet"},
	"manovra": {"nome": "Manovra Infida", "costo": 5, "fz": ["imp"], "ic": ["imp", "gilda", "bg", "fremen"], "ag": [["px", {"elim_se": 1, "elim_imp_mano": 1}, [["sp", "infl_extra"]]]],
		"riv": [["pers", 1], ["intrigo", 1]], "f": "trecherousManeuver"},
	"chani_tattica": {"nome": "Chani, Tattica Astuta", "costo": 5, "fz": ["fremen"], "ic": ["fremen", "citta", "spezia"], "ag": [["se", "unita3", [["intrigo", 1]]]],
		"riv": [["px", {"ritira": 2}, [["spade", 4]]], ["se", "legame", [["pers", 2]]]], "f": "chaniCleverTactician"},
	"quartier_generale": {"nome": "Quartier Generale dello Snodo", "costo": 6, "fz": ["gilda"], "ic": ["land", "citta", "spezia"],
		"ag": [["se", "alleanza:gilda", [["px", {"elim_intrigo": 1, "spezia": 2}, [["pv", 1]]]]]], "riv": [["pers", 1], ["acqua", 1], ["truppe", 1]], "f": "junctionHeadquarters"},
	"corrinth": {"nome": "Città di Corrinth", "costo": 6, "fz": ["imp"], "ic": ["imp", "land"], "ag": [["px", {"scarti": 2, "solari": 5}, [["pv", 1]]]],
		"riv": [["sp", "corrinth"]], "f": "corrinthCity"},
	"stilgar_devoto": {"nome": "Stilgar, il Devoto", "costo": 6, "fz": ["fremen"], "ic": ["fremen", "citta", "spezia"], "ag": [["truppe", 2]],
		"riv": [["per", "fremen_gioco", [["pers", 2]]]], "f": "stilgarTheDevoted"},
	"potere_deserto": {"nome": "Potere del Deserto", "costo": 6, "fz": ["fremen"], "ic": ["spezia"], "ag": [["se", "creatore", [["spezia", 2]]]],
		"riv": [["oppure", [["pers", 2]], [["sp", "potere_deserto"]]]], "f": "desertPower"},
	"rivolta": {"nome": "Rivolta su Arrakis", "costo": 6, "fz": ["fremen"], "ic": ["citta"], "acq": [["truppe", 1]],
		"ag": [["se", "uncini", [["paga", {"spezia": 2}, [["muro"], ["verme", 1]]]]]], "riv": [["pers", 1], ["spade", 3]], "f": "arrakisRevolt"},
	"senza_prezzo": {"nome": "Il Prezzo Non Conta", "costo": 6, "fz": ["imp", "bg"], "ic": ["imp", "bg"], "acq": [["solari", 2]], "ag": [["sp", "acq_solari"]],
		"riv": [["pers", 2], ["solari", 2]], "f": "priceIsNoObject"},
	"lunga_vita": {"nome": "Lunga Vita ai Combattenti", "costo": 7, "fz": ["fremen"], "ic": ["fremen", "citta"], "ag": [["sp", "guarda3"]], "riv": [["pers", 2], ["spade", 3]], "f": "longLiveTheFighters"},
	"rovesciare": {"nome": "Rovesciamento", "costo": 8, "ic": ["imp", "gilda", "bg", "fremen"], "acq": [["intrigo", 1]], "ag": [["sp", "infl_extra"]],
		"riv": [["pers", 2], ["spade", 2], ["truppe", 1]], "f": "overthrow"},
	"timoniere": {"nome": "Timoniere", "costo": 8, "fz": ["gilda"], "ic": ["gilda", "land", "citta", "spezia"], "acq": [["infl", "gilda"]], "ag": [["pesca", 1], ["richiama_agente"]],
		"riv": [["pers", 2], ["spezia", 2]], "f": "steersman"},
}
## Carte Impero del modulo CHOAM
const IMPERO_CHOAM := {
	"corriere": {"nome": "Corriere di Merci", "costo": 3, "fz": ["gilda"], "ic": ["land", "citta", "spezia"], "choam": true,
		"ag": [["se", "contratti:2", [["pesca", 1]]], ["se", "contratti:4", [["pesca", 1]]]], "riv": [["pers", 1]], "f": "cargoRunner"},
	"accordo_consegna": {"nome": "Accordo di Consegna", "costo": 5, "fz": ["gilda"], "ic": ["citta"], "choam": true, "ag": [["px", {"scarti": 1}, [["contratto"]]]],
		"riv": [["oppure", [["spezia", 1]], [["se", "contratti:4", [["px", {"elim_se": 1}, [["pv", 1]]]]]]]], "f": "deliveryAgreement"},
	"contratti_prio": {"nome": "Contratti Prioritari", "costo": 6, "fz": ["gilda"], "ic": ["land", "spezia"], "choam": true, "ag": [["contratto"]],
		"riv": [["oppure", [["spezia", 2]], [["se", "contratti:4", [["px", {"elim_se": 1}, [["pv", 1]]]]]]]], "f": "priorityContracts"},
	"commercio": {"nome": "Commercio Interstellare", "costo": 7, "fz": ["gilda"], "ic": ["land", "citta", "spezia"], "choam": true, "acq": [["contratto"]],
		"ag": [["infl", "scelta"]], "riv": [["per", "contratti", [["pers", 1]]]], "f": "interstellarTrade"},
}
## Mazzo iniziale e carte di riserva
const ALTRE := {
	"argomentazione": {"nome": "Argomentazione Convincente", "ic": [], "riv": [["pers", 2]], "f": "convincingArgument"},
	"pugnale": {"nome": "Pugnale", "ic": ["land"], "riv": [["spade", 1]], "f": "dagger"},
	"diplomazia": {"nome": "Diplomazia", "ic": ["imp", "gilda", "bg", "fremen"], "riv": [["pers", 1]], "f": "diplomacy"},
	"ricognizione": {"nome": "Ricognizione", "ic": ["citta"], "riv": [["pers", 1]], "f": "reconnaissance"},
	"dune": {"nome": "Dune, il Pianeta Desertico", "ic": ["spezia"], "riv": [["pers", 1]], "f": "duneTheDesertPlanet"},
	"anello": {"nome": "Anello con Sigillo", "ic": ["land", "citta", "spezia"], "ag": [["sp", "anello"]], "riv": [["pers", 1]], "f": "signetRing"},
	"cercare_alleati": {"nome": "Cercare Alleati", "ic": ["imp", "gilda", "bg", "fremen"], "ag": [["elimina_se"]], "riv": [], "f": "seekAllies"},
	"preparare": {"nome": "Preparare la Via", "costo": 2, "fz": ["bg"], "ic": ["land", "citta"], "ag": [["se", "infl:bg:2", [["pesca", 1]]]], "riv": [["pers", 2]], "f": "prepareTheWay"},
	"spezia_scorrere": {"nome": "La Spezia Deve Scorrere", "costo": 9, "fz": ["gilda"], "ic": [], "acq": [["pv", 1]], "riv": [["spezia", 1]], "f": "theSpiceMustFlow"},
}
const MAZZO_INIZIALE := ["argomentazione", "argomentazione", "pugnale", "pugnale", "diplomazia", "ricognizione", "dune", "dune", "anello", "cercare_alleati"]
const RISERVA := {"preparare": 8, "spezia_scorrere": 10}

## Carte Intrigo: tipo T (Trama), C (Combattimento), F (Fine partita); fx_c = effetto se giocata in Combattimento
const INTRIGHI := {
	"rituale": {"nome": "Rituale del Sietch", "tipo": "T", "cond": "mano1", "fx": [["px", {"scarti": 1}, [["oppure", [["infl", "bg"]], [["infl", "fremen"]]]]]], "f": "i_sietchRitual"},
	"mercenari": {"nome": "Mercenari", "tipo": "T", "costo": {"solari": 3}, "fx": [["intrigo", 1], ["truppe", 2]], "f": "i_mercenaries"},
	"ambizione": {"nome": "Ambizione del Consigliere", "tipo": "T", "cond": "consiglio", "fx": [["acqua", 2]], "f": "i_councilorAmbition"},
	"scorte": {"nome": "Scorte Strategiche", "tipo": "T", "fx": [["paga", {"spezia": 5}, [["pv", 1]]], ["se", "infl:fremen:3", [["paga", {"acqua": 3}, [["pv", 1]]]]]], "f": "i_strategicStockpiling"},
	"detonazione": {"nome": "Detonazione", "tipo": "T", "fx": [["oppure", [["muro"]], [["schiera_g", 4]]]], "f": "i_detonation", "n": 2},
	"partire": {"nome": "Partire per Arrakis", "tipo": "T", "fx": [["paga", {"spezia": 2}, [["truppe", 3]]], ["se", "infl:gilda:3", [["pesca", 1]]]], "f": "i_departForArrakis"},
	"astuzia": {"nome": "Astuzia", "tipo": "T", "fx": [["oppure", [["pesca", 1]], [["paga_obbl", {"spezia": 1}, [["pesca", 1], ["elimina"]]]]]], "f": "i_cunning"},
	"opportunismo": {"nome": "Opportunismo", "tipo": "T", "fx": [["px", {"infl": 2, "solari": 2}, [["pv", 1]]]], "f": "i_opportunism"},
	"cambiare": {"nome": "Cambiare Fedeltà", "tipo": "T", "fx": [["px", {"infl": 1}, [["infl", "scelta"]]], ["paga", {"spezia": 3}, [["infl", "scelta"]]]], "f": "i_changeAllegiances"},
	"missione": {"nome": "Missione Speciale", "tipo": "T", "fx": [["oppure", [["spia", ["citta"]]], [["px", {"spie": 1}, [["muro"], ["spezia", 2]]]]]], "f": "i_specialMission", "n": 2},
	"alleati": {"nome": "Alleati Inattesi", "tipo": "T", "costo": {"acqua": 2}, "fx": [["muro"], ["verme", 1]], "f": "i_unexpectedAllies"},
	"chiamata": {"nome": "Chiamata alle Armi", "tipo": "T", "fx": [["sp", "chiamata"]], "f": "i_callToArms"},
	"accesso": {"nome": "Comprare l'Accesso", "tipo": "T", "costo": {"solari": 5}, "fx": [["scegli2", [["infl", "imp"]], [["infl", "gilda"]], [["infl", "bg"]], [["infl", "fremen"]]]], "f": "i_buyAccess"},
	"politica": {"nome": "Politica dell'Impero", "tipo": "T", "costo": {"solari": 1}, "fx": [["oppure", [["infl", "imp"]], [["infl", "gilda"]]]], "f": "i_imperiumPolitics"},
	"favore_shaddam": {"nome": "Il Favore di Shaddam", "tipo": "T", "fx": [["truppe", 1], ["se", "infl:imp:3", [["solari", 3]]]], "f": "i_shaddamFavor"},
	"rapporto": {"nome": "Rapporto dei Servizi", "tipo": "T", "fx": [["pesca", 1], ["se", "spie2", [["pesca", 1]]]], "f": "i_intelligenceReport"},
	"manipolare": {"nome": "Manipolare", "tipo": "T", "fx": [["sp", "manipola"]], "f": "i_manipulate"},
	"distrazione": {"nome": "Distrazione", "tipo": "T", "cond": "schierate3", "fx": [["spia_libera"]], "f": "i_distraction", "n": 2},
	"opportunita": {"nome": "Opportunità di Mercato", "tipo": "T", "fx": [["oppure", [["paga_obbl", {"spezia": 2}, [["solari", 5]]]], [["paga_obbl", {"solari": 5}, [["spezia", 5]]]]]], "f": "i_marketOpportunity"},
	"macchia": {"nome": "Darsi alla Macchia", "tipo": "C", "cond_c": "conf1", "fx": [["px", {"ritira": 1}, [["spia"], ["ritira", 1]]]], "f": "i_goToGround"},
	"piano": {"nome": "Piano di Riserva", "tipo": "TC", "fx": [["solari", 2]], "fx_c": [["spade", 3]], "f": "i_contingencyPlan", "n": 3},
	"timore": {"nome": "Incutere Timore", "tipo": "T", "fx": [["sp", "acquisisci3"]], "f": "i_inspireAwe"},
	"debolezza": {"nome": "Trovare il Punto Debole", "tipo": "C", "fx": [["spade", 2], ["px", {"spie": 1}, [["spade", 3]]]], "f": "i_findWeakness"},
	"spezia_potere": {"nome": "La Spezia è Potere", "tipo": "C", "fx": [["oppure", [["px", {"ritira": 3}, [["spezia", 3]]]], [["paga_obbl", {"spezia": 3}, [["spade", 6]]]]]], "f": "i_spiceIsPower"},
	"divorare": {"nome": "Divorare", "tipo": "C", "cond_c": "vermi", "fx": [["spade", 2], ["elimina"]], "f": "i_devour"},
	"impressionare": {"nome": "Impressionare", "tipo": "C", "fx": [["spade", 2], ["sp", "acquisisci3"]], "f": "i_impress"},
	"trappola": {"nome": "Far Scattare la Trappola", "tipo": "C", "cond_c": "spie2", "fx": [["px", {"spie": 2}, [["spade", 7]]]], "f": "i_springTheTrap"},
	"via_strana": {"nome": "Combattimento della Via Strana", "tipo": "C", "fx": [["spade", 3], ["se", "infl:bg:3", [["spade", 2]]]], "f": "i_weirdingCombat"},
	"opzione": {"nome": "Opzione Tattica", "tipo": "C", "fx": [["oppure", [["spade", 2]], [["ritira", 99]]]], "f": "i_tacticalOption"},
	"metodi": {"nome": "Metodi Discutibili", "tipo": "C", "fx": [["spade", 1], ["px", {"infl": 1}, [["spade", 4]]]], "f": "i_questionableMethods"},
	"topo": {"nome": "Topo del Deserto", "tipo": "TF", "fx": [["oppure", [["spezia", 1]], [["sp", "gira_icona", "topo"]]]], "fine": [["sp", "gira_icona", "topo"]], "f": "i_desertMouse"},
	"ornitottero": {"nome": "Ornitottero", "tipo": "TF", "fx": [["oppure", [["spezia", 1]], [["sp", "gira_icona", "orni"]]]], "fine": [["sp", "gira_icona", "orni"]], "f": "i_ornithopter"},
	"cryss": {"nome": "Cryss", "tipo": "TF", "fx": [["oppure", [["spezia", 1]], [["sp", "gira_icona", "cryss"]]]], "fine": [["sp", "gira_icona", "cryss"]], "f": "i_crysknife"},
	"alleanza_ombra": {"nome": "Alleanza nell'Ombra", "tipo": "F", "fine": [["sp", "alleanza_ombra"]], "f": "i_shadowAlliance"},
	"commercio_sicuro": {"nome": "Commercio della Spezia Sicuro", "tipo": "F", "fine": [["sp", "commercio_sicuro"]], "f": "i_secureSpiceTrade"},
}
const INTRIGHI_CHOAM := {
	"leva": {"nome": "Leva", "tipo": "T", "cond": "spezia_turno", "fx": [["contratto"], ["solari", 1]], "f": "i_leverage"},
	"sostegno_choam": {"nome": "Sostenuti dalla CHOAM", "tipo": "TC", "fx": [["px", {"infl": 1}, [["solari", 4]]]], "fx_c": [["se", "contratti:2", [["spade", 4]]]], "f": "i_backedByChoam"},
	"accordo": {"nome": "Raggiungere un Accordo", "tipo": "C", "cond_c": "conf1", "fx": [["px", {"ritira": 1}, [["contratto"], ["ritira", 1]]]], "f": "i_reachAgreement"},
	"profitti": {"nome": "Profitti della CHOAM", "tipo": "F", "fine": [["se", "contratti:4", [["pv", 1]]]], "f": "i_choamProfits"},
}

## Carte Conflitto: livello, icona di battaglia (cryss, orni, topo, jolly), luogo conteso, ricompense
const CONFLITTI := {
	"schermaglia_a": {"nome": "Schermaglia", "liv": 1, "icona": "cryss", "f": "skirmishA", "prem": [[["infl", "scelta"]], [["intrigo", 1], ["spezia", 1]], [["spezia", 1]]]},
	"schermaglia_b": {"nome": "Schermaglia", "liv": 1, "icona": "orni", "f": "skirmishB", "prem": [[["intrigo", 1], ["solari", 1]], [["intrigo", 1], ["solari", 2]], [["intrigo", 1]]]},
	"schermaglia_c": {"nome": "Schermaglia", "liv": 1, "icona": "topo", "f": "skirmishC", "prem": [[["solari", 2]], [["solari", 3]], [["solari", 2]]]},
	"sicurezza_choam": {"nome": "Sicurezza della CHOAM", "liv": 2, "icona": "cryss", "f": "choamSecurity", "prem": [[["infl", "gilda"], ["contratto"], ["truppe", 1]], [["acqua", 1], ["solari", 2], ["truppe", 2]], [["intrigo", 1], ["truppe", 1]]]},
	"cargo_spezia": {"nome": "Cargo della Spezia", "liv": 2, "icona": "cryss", "f": "spiceFreighters", "prem": [[["infl", "scelta"], ["paga", {"spezia": 3}, [["pv", 1]]]], [["acqua", 1], ["spezia", 1], ["truppe", 1]], [["spezia", 1], ["truppe", 1]]]},
	"assedio_arrakeen": {"nome": "Assedio di Arrakeen", "liv": 2, "icona": "orni", "luogo": "arrakeen", "f": "siegeOfArrakeen", "prem": [[["controllo", "arrakeen"], ["solari", 2], ["truppe", 2]], [["solari", 4], ["truppe", 1]], [["solari", 3]]]},
	"presa_raffineria": {"nome": "Conquista della Raffineria", "liv": 2, "icona": "cryss", "luogo": "raffineria", "f": "seizeSpiceRefinery", "prem": [[["controllo", "raffineria"], ["spia"], ["spezia", 2]], [["intrigo", 1], ["spezia", 1], ["truppe", 1]], [["spezia", 2]]]},
	"prova_lealta": {"nome": "Prova di Lealtà", "liv": 2, "icona": "orni", "f": "testOfLoyalty", "prem": [[["infl", "imp"], ["spia"], ["solari", 2]], [["solari", 4], ["truppe", 1]], [["solari", 3]]]},
	"contesa_ombre": {"nome": "Contesa nelle Ombre", "liv": 2, "icona": "orni", "f": "shadowContest", "prem": [[["infl", "bg"], ["intrigo", 1]], [["intrigo", 1], ["spezia", 1], ["truppe", 1]], [["spezia", 1], ["truppe", 1]]]},
	"difendere_bacino": {"nome": "Difendere il Bacino Imperiale", "liv": 2, "icona": "topo", "luogo": "bacino", "f": "secureImperialBasin", "prem": [[["controllo", "bacino"], ["spezia", 2], ["truppe", 1]], [["acqua", 2], ["truppe", 1]], [["acqua", 1], ["truppe", 1]]]},
	"proteggere_sietch": {"nome": "Proteggere i Sietch", "liv": 2, "icona": "topo", "f": "protectTheSietches", "prem": [[["infl", "fremen"], ["acqua", 1], ["truppe", 1]], [["spezia", 3], ["truppe", 1]], [["spezia", 2]]]},
	"disputa": {"nome": "Disputa Commerciale", "liv": 2, "icona": "topo", "f": "tradeDispute", "prem": [[["contratto"], ["acqua", 1], ["elimina"]], [["acqua", 1], ["spezia", 1], ["elimina"]], [["acqua", 1], ["truppe", 1]]]},
	"propaganda": {"nome": "Propaganda", "liv": 3, "icona": "jolly", "f": "propaganda", "prem": [[["scegli2", [["infl", "imp"]], [["infl", "gilda"]], [["infl", "bg"]], [["infl", "fremen"]]]], [["intrigo", 1], ["spezia", 3]], [["spezia", 3]]]},
	"battaglia_bacino": {"nome": "Battaglia per il Bacino Imperiale", "liv": 3, "icona": "orni", "luogo": "bacino", "f": "battleForImperialBasin", "prem": [[["pv", 1], ["controllo", "bacino"], ["paga", {"spezia": 4}, [["pv", 1]]]], [["spezia", 5]], [["spezia", 3]]]},
	"battaglia_arrakeen": {"nome": "Battaglia per Arrakeen", "liv": 3, "icona": "cryss", "luogo": "arrakeen", "f": "battleForArrakeen", "prem": [[["pv", 1], ["controllo", "arrakeen"], ["px", {"spie": 2}, [["pv", 1]]]], [["intrigo", 1], ["spezia", 1], ["solari", 3]], [["spezia", 2], ["solari", 2]]]},
	"battaglia_raffineria": {"nome": "Battaglia per la Raffineria", "liv": 3, "icona": "topo", "luogo": "raffineria", "f": "battleForSpiceRefinery", "prem": [[["pv", 1], ["controllo", "raffineria"], ["paga", {"solari": 6}, [["pv", 1]]]], [["intrigo", 1], ["spezia", 3]], [["spezia", 3]]]},
}
const NOME_ICONA_BATTAGLIA := {"cryss": "Cryss", "orni": "Ornitottero", "topo": "Topo del Deserto", "jolly": "jolly"}

## Obiettivi: contano come carte Conflitto già vinte. g = per quanti giocatori (1-3 oppure 4)
const OBIETTIVI := {
	"ob_orni": {"icona": "orni", "g": [1, 2, 3], "f": "o_ornithopter1to3p"},
	"ob_topo_primo": {"icona": "topo", "g": [1, 2, 3, 4], "primo": true, "f": "o_muadDibFirstPlayer"},
	"ob_cryss": {"icona": "cryss", "g": [1, 2, 3, 4], "f": "o_crysknife"},
	"ob_topo4": {"icona": "topo", "g": [4], "f": "o_muadDib4to6p"},
	"ob_cryss4": {"icona": "cryss", "g": [4], "f": "o_crysknife4to6p"},
}

## Contratti della CHOAM: c = casella che li completa ("" = subito, "raccolta3/4" = raccogliere spezia, "smf" = acquisire La Spezia Deve Scorrere)
const CONTRATTI := {
	"k_raff_acqua": {"c": "raffineria", "fx": [["acqua", 1]], "f": "c_raff_acqua"},
	"k_raff_carte": {"c": "raffineria", "fx": [["pesca", 2]], "f": "c_raff_carta"},
	"k_staz_spia": {"c": "stazione", "fx": [["solari", 2], ["spia"]], "f": "c_staz_spia"},
	"k_staz_solari": {"c": "stazione", "fx": [["solari", 3]], "f": "c_staz_sol"},
	"k_arr_spia": {"c": "arrakeen", "fx": [["truppe", 1], ["spia"]], "f": "c_arr_spia"},
	"k_arr_acqua": {"c": "arrakeen", "fx": [["acqua", 1]], "f": "c_arr_acqua"},
	"k_spionaggio": {"c": "spionaggio", "fx": [["solari", 3]], "f": "c_spionaggio", "n": 2},
	"k_sard_richiama": {"c": "sardaukar", "fx": [["richiama_agente"]], "f": "c_sard_rich", "sard": true},
	"k_sard_carte": {"c": "sardaukar", "fx": [["pesca", 2]], "f": "c_sard_carta", "sard": true},
	"k_cons_solari": {"c": "consiglio", "fx": [["solari", 3]], "f": "c_cons_sol"},
	"k_cons_infl": {"c": "consiglio", "fx": [["infl", "bg"]], "f": "c_cons_infl"},
	"k_immediato": {"c": "", "fx": [["solari", 2]], "f": "c_immediato"},
	"k_hl_truppe": {"c": "transatlantico", "fx": [["truppe", 2]], "f": "c_hl_truppe"},
	"k_hl_acqua": {"c": "transatlantico", "fx": [["acqua", 2]], "f": "c_hl_acqua"},
	"k_forniture": {"c": "forniture", "fx": [["solari", 3]], "f": "c_forniture"},
	"k_smf": {"c": "smf", "fx": [["infl", "gilda"], ["solari", 3]], "f": "c_acquisto"},
	"k_raccolta3": {"c": "raccolta3", "fx": [["solari", 3]], "f": "c_raccolta", "n": 2},
	"k_raccolta4": {"c": "raccolta4", "fx": [["solari", 4]], "f": "c_raccolta2"},
}
## Ascesa di Ix con il modulo CHOAM: 10 contratti speciali, due a testa; ciascuno ne tiene uno
const CONTRATTI_IX := {
	"kx_contrabbando": {"c": "contrabbando", "fx": [["contratto"]], "f": "c_ix_contrabbando", "ix": true},
	"kx_spedizioni": {"c": "spedizioni", "fx": [["tech", 0], ["contratto"]], "f": "c_ix_spedizioni", "ix": true},
	"kx_negoziato": {"c": "negoziato", "fx": [["contratto"]], "f": "c_ix_negoziato", "ix": true},
	"kx_cantiere": {"c": "cantiere", "fx": [["tech", 0], ["contratto"]], "f": "c_ix_cantiere", "ix": true},
	"kx_consiglio": {"c": "consiglio", "fx": [["tech", 0], ["contratto"]], "f": "c_ix_consiglio", "ix": true},
	"kx_transatlantico": {"c": "transatlantico", "fx": [["solari", 3], ["contratto"]], "f": "c_ix_transatlantico", "ix": true},
	"kx_spionaggio": {"c": "spionaggio", "fx": [["solari", 1], ["contratto"]], "f": "c_ix_spionaggio", "ix": true},
	"kx_segreti": {"c": "segreti", "fx": [["contratto"]], "f": "c_ix_segreti", "ix": true},
	"kx_raccolta3": {"c": "raccolta3", "fx": [["contratto"]], "f": "c_ix_raccolta3", "ix": true},
	"kx_raccolta4": {"c": "raccolta4", "fx": [["solari", 2], ["contratto"]], "f": "c_ix_raccolta4", "ix": true},
}

## Leader. pista: Addestramento di Feyd (nodi collegati, ricompense)
const LEADER := {
	"muaddib": {"nome": "Muad'Dib", "casa": "Casa degli Atreides", "f": "l_muaddib", "diff": 1, "ab": "Nemico imprevedibile",
		"ab_testo": "Turno di Rivelazione: se hai uno o più vermi delle sabbie nel Conflitto, pesca 1 carta Intrigo.",
		"an": "Aprire la via", "an_testo": "Pesca 1 carta.", "anello": [["pesca", 1]]},
	"gurney": {"nome": "Gurney Halleck", "casa": "Casa degli Atreides", "f": "l_gurney", "diff": 1, "ab": "Sempre sorridente",
		"ab_testo": "Turno di Rivelazione: se hai forza 6 o più nel Conflitto, ottieni 1 persuasione.",
		"an": "Maestro d'armi", "an_testo": "Recluta 1 truppa.", "anello": [["truppe", 1]]},
	"margot": {"nome": "Lady Margot Fenring", "casa": "Casa Fenring", "f": "l_margot", "diff": 1, "ab": "Lealtà",
		"ab_testo": "Quando raggiungi 2 influenza presso le Bene Gesserit: 2 spezia.",
		"an": "Informatrice di Arrakis", "an_testo": "Piazza una Spia su un posto di osservazione collegato a una casella Città.", "anello": [["spia", ["citta"]]]},
	"amber": {"nome": "Lady Amber Metulli", "casa": "Casa Metulli", "f": "l_amber", "diff": 1, "ab": "Esploratori del deserto",
		"ab_testo": "Turno di Rivelazione: puoi ritirare una delle tue truppe.",
		"an": "Riempire i forzieri", "an_testo": "1 solari e, se hai un'Alleanza, 1 spezia.", "anello": [["solari", 1], ["se", "alleanza", [["spezia", 1]]]]},
	"feyd": {"nome": "Feyd-Rautha Harkonnen", "casa": "Casa degli Harkonnen", "f": "l_feyd", "diff": 1, "ab": "Forza subdola",
		"ab_testo": "Turno di Rivelazione: richiama una Spia per ottenere 2 spade.",
		"an": "Addestramento personale", "an_testo": "Muovi la pedina di Feyd di uno spazio a destra sulla pista di Addestramento e ottieni la ricompensa.", "anello": [["sp", "addestramento"]]},
	"irulan": {"nome": "Principessa Irulan", "casa": "Casa Corrino", "f": "l_irulan", "diff": 2, "ab": "Diritto di nascita imperiale",
		"ab_testo": "Quando raggiungi 2 influenza presso l'Imperatore: pesca 1 carta Intrigo.",
		"an": "L'intuito della cronista", "an_testo": "Acquisisci in mano una carta di costo 1, oppure elimina una carta dalla mano: se costa 1 o più, 2 spezia.", "anello": [["sp", "cronista"]]},
	"jessica": {"nome": "Lady Jessica", "casa": "Casa degli Atreides", "f": "l_jessica", "f2": "l_jessica2", "diff": 2, "ab": "Altre memorie",
		"ab_testo": "Quando invii un Agente su una casella Bene Gesserit puoi riprendere tutte le tue memorie, pescando 1 carta per ciascuna. Poi gira il Leader.",
		"an": "Agonia della spezia", "an_testo": "Paga 1 spezia: pesca 1 Intrigo e sposta una truppa dalla tua scorta all'area Bene Gesserit: ora è una memoria.", "anello": [["paga", {"spezia": 1}, [["intrigo", 1], ["sp", "memoria"]]]],
		"ab2": "Reverenda Madre", "ab2_testo": "Una volta per turno, quando invii un Agente su una casella Bene Gesserit o Fremen, puoi spendere 1 acqua per ripeterne gli effetti stampati.",
		"an2": "Acqua della Vita", "an2_testo": "Paga 1 spezia: 1 acqua.", "anello2": [["paga", {"spezia": 1}, [["acqua", 1]]]]},
	"staban": {"nome": "Staban Tuek", "casa": "Contrabbandieri", "f": "l_staban", "diff": 3, "ab": "Contrabbandare la spezia",
		"ab_testo": "Cominci senza Diplomazia nel mazzo. Quando un altro giocatore invia un Agente su una casella Creatore che tu stai spiando: 1 spezia.",
		"an": "Rete invisibile", "an_testo": "Piazza una Spia. Su un posto del Landsraad: paga 1 spezia per 3 solari. Su un posto di una fazione: paga 2 solari per 1 Intrigo.", "anello": [["sp", "rete_invisibile"]]},
	"shaddam": {"nome": "Shaddam Corrino IV", "casa": "Casa Corrino", "f": "l_shaddam", "diff": 2, "choam": true, "ab": "Comandante Sardaukar",
		"ab_testo": "Metti da parte i due contratti Sardaukar: solo tu puoi prenderli durante la partita.",
		"an": "Imperatore dell'Universo Conosciuto", "an_testo": "Non puoi schierare unità nel Conflitto in questo turno. 1 solari e 1 truppa, oppure paga 3 solari per 1 influenza a scelta.",
		"anello": [["sp", "imperatore"], ["oppure", [["solari", 1], ["truppe", 1]], [["paga_obbl", {"solari": 3}, [["infl", "scelta"]]]]]]},
}
const ORDINE_LEADER := ["muaddib", "gurney", "margot", "amber", "feyd", "irulan", "jessica", "staban", "shaddam"]
## Pista di Addestramento di Feyd-Rautha: da ogni nodo si va ai nodi indicati
const PISTA_FEYD := [
	{"va": [1, 2], "fx": []},
	{"va": [3], "fx": [["paga", {"solari": 1}, [["elimina"]]]]},
	{"va": [3], "fx": [["spia"]]},
	{"va": [4, 5], "fx": [["elimina"]]},
	{"va": [7], "fx": [["elimina"]]},
	{"va": [6], "fx": [["spia"]]},
	{"va": [7], "fx": [["spezia", 2]]},
	{"va": [], "fx": [["truppe", 1], ["spia"]]},
]

## Rivali (solitario e due giocatori): valore del Maestro di Scherma, Anello, Piano, ordine delle fazioni
const RIVALI := {
	"r_barone": {"nome": "Barone Vladimir Harkonnen", "f": "r_vladimirHarkonnen", "maestro": 6, "anello": [["intrigo", 1]], "piano": [["solari", 2], ["truppe", 2]], "fz": ["gilda", "imp", "bg", "fremen"]},
	"r_muaddib": {"nome": "Muad'Dib", "f": "r_muadDib", "maestro": 4, "anello": [["infl", "fremen"]], "piano": [["uncini"], ["muro"], ["intrigo", 1]], "fz": ["fremen", "bg", "gilda", "imp"]},
	"r_jessica": {"nome": "Lady Jessica", "f": "r_jessica", "maestro": 6, "anello": [["sp", "alleanza_vicina", 1]], "piano": [["acqua", 2]], "fz": ["bg", "fremen", "gilda", "imp"]},
	"r_feyd": {"nome": "Feyd-Rautha Harkonnen", "f": "r_feydRauthaHarkonnen", "maestro": 4, "anello": [["truppe", 2]], "piano": [["infl", "scelta"]], "fz": ["imp", "bg", "gilda", "fremen"]},
	"r_margot": {"nome": "Lady Margot Fenring", "f": "r_margotFenring", "maestro": 8, "anello": [["solari", 1]], "piano": [["infl", "bg"]], "fz": ["bg", "imp", "fremen", "gilda"]},
	"r_staban": {"nome": "Staban Tuek", "f": "r_stabanTuek", "maestro": 9, "anello": [["spezia", 1]], "piano": [["truppe", 2]], "fz": ["gilda", "fremen", "bg", "imp"]},
	"r_amber": {"nome": "Lady Amber Metulli", "f": "r_amberMetulli", "maestro": 9, "anello": [["truppe", 1]], "piano": [["truppe", 3]], "fz": ["fremen", "imp", "gilda", "bg"], "senza_punti": true},
	"r_irulan": {"nome": "Principessa Irulan", "f": "r_irulanCorrino", "maestro": 7, "anello": [["spia"]], "piano": [["infl", "scelta"], ["truppe", 1]], "fz": ["imp", "bg", "fremen", "gilda"]},
	"r_gurney": {"nome": "Gurney Halleck", "f": "r_gurneyHalleck", "maestro": 8, "anello": [["truppe", 1]], "piano": [["sp", "infl_massima"]], "fz": ["fremen", "gilda", "imp", "bg"]},
	"r_rabban": {"nome": "Glossu \"la Bestia\" Rabban", "f": "r_glossuRabban", "maestro": 7, "anello": [["sp", "brutalita"]], "piano": [["sp", "alleanza_vicina", 2]], "fz": ["imp", "gilda", "bg", "fremen"], "senza_punti": true},
}
const ORDINE_RIVALI := ["r_margot", "r_staban", "r_amber", "r_gurney", "r_irulan", "r_rabban", "r_barone", "r_jessica", "r_feyd", "r_muaddib"]

## Mazzo della Casa di Hagal. c = casella (o regola speciale), fx = effetti per il Rivale, spade in combattimento
##   "fz1".."fz4": influenza presso la fazione in quella posizione dell'ordine del Rivale
const HAGAL := [
	{"c": "spia_spezia", "fx": [], "spade": 2, "f": "h_placeSpyYellow"},
	{"c": "spia_citta", "fx": [], "spade": 2, "f": "h_placeSpyBlue"},
	{"c": "spia_land", "fx": [], "spade": 2, "f": "h_placeSpyGreen"},
	{"c": "sardaukar", "fx": [["infl", "imp"], ["truppe", 2]], "spade": 4, "f": "h_sardaukar", "n": 2},
	{"c": "servizio", "fx": [["infl", "imp"]], "spade": 2, "f": "h_dutifulService"},
	{"c": "transatlantico", "fx": [["infl", "gilda"], ["truppe", 3]], "spade": 5, "f": "h_heighliner"},
	{"c": "forniture_hl", "fx": [["infl", "gilda"]], "fx3": [["infl", "gilda"], ["truppe", 2]], "spade": 1, "f": "h_deliverSuppliesAndHeighliner", "n": 2},
	{"c": "spionaggio", "fx": [["infl", "bg"], ["spia"]], "spade": 2, "f": "h_espionage", "n": 2},
	{"c": "segreti", "fx": [["infl", "bg"], ["sp", "ruba_intrighi"]], "spade": 1, "f": "h_secrets"},
	{"c": "tattiche", "fx": [["infl", "fremen"], ["truppe", 1], ["sp", "muro_se_uncini"]], "spade": 3, "f": "h_desertTactics", "n": 2},
	{"c": "fremkit", "fx": [["infl", "fremen"]], "spade": 1, "f": "h_fremkit", "n": 2},
	{"c": "assemblea", "fx": [["intrigo", 1], ["se", "infl:imp:2", [["infl", "fz1"]]]], "spade": 0, "f": "h_assemblyHall"},
	{"c": "sostegno", "fx": [["truppe", 1], ["se", "infl:imp:2", [["infl", "fz2"]]]], "spade": 0, "f": "h_gatherSupport1"},
	{"c": "sostegno", "fx": [["truppe", 1], ["se", "infl:imp:2", [["infl", "fz2"]]]], "spade": 2, "f": "h_gatherSupport2"},
	{"c": "contratto_sped", "fx": [["solari", 2]], "fx_sped": [["solari", 2], ["infl", "fz1"]], "spade": 2, "f": "h_acceptContractAndShipping1"},
	{"c": "contratto_sped", "fx": [["solari", 2]], "fx_sped": [["solari", 2], ["infl", "fz3"]], "spade": 2, "f": "h_acceptContractAndShipping2"},
	{"c": "stazione", "fx": [["truppe", 2]], "spade": 2, "f": "h_researchStation", "n": 2},
	{"c": "raffineria", "fx": [["anello"]], "spade": 1, "f": "h_spiceRefinery", "n": 3},
	{"c": "arrakeen", "fx": [["truppe", 1], ["anello"]], "spade": 1, "f": "h_arrakeen", "n": 2},
	{"c": "sietch", "req": ["fremen", 2], "fx": [["uncini"], ["truppe", 1], ["acqua", 1]], "spade": 3, "f": "h_sietchTabr", "n": 3},
	{"c": "hagga_bacino", "fx": [["sp", "muro_se_uncini"]], "spade": 2, "f": "h_haggaBasinAndImperialBasin", "n": 4},
	{"c": "distesa", "fx": [], "spade": 2, "f": "h_deepDesert", "n": 2},
	{"c": "rimescola", "fx": [], "spade": 0, "f": "h_reshuffle", "g": 2},
]
const DIFFICOLTA := {
	"mercenario": {"nome": "Mercenario (novizio)", "truppe_rivali": 0, "intrigo_giocatore": true},
	"sardaukar": {"nome": "Sardaukar (veterano)", "truppe_rivali": 3},
	"mentat": {"nome": "Mentat (esperto)", "truppe_rivali": 3, "esperto": true},
	"kwisatz": {"nome": "Kwisatz Haderach (esperto+)", "truppe_rivali": 3, "esperto": true, "senza_maestro": true},
}

# ================================================================== espansioni dentro Uprising
## Regolamento di Uprising, «Combining Uprising with other Dune: Imperium products»:
## Ascesa di Ix — la copertura CHOAM piegata a metà va nell'angolo in alto a destra: copre Sala delle Assemblee,
## Raccogliere Sostegno e la sezione CHOAM di Uprising; un posto di osservazione collega Spedizioni Interstellari
## e Contrabbando, un altro le due caselle della plancia di Ix.
const IX_COPRE := ["assemblea", "sostegno", "spedizioni", "contratto"]
const POS_IX := {"spedizioni": [0.712, 0.083], "contrabbando": [0.712, 0.162]}
## area dove si incolla la metà CHOAM della copertura (x, y, larghezza, altezza in frazioni del tabellone)
const COPERTURA_IX := [0.645, 0.010, 0.335, 0.2126]
const POS_ROTTA := [[0.860, 0.184], [0.860, 0.142], [0.860, 0.093], [0.860, 0.045]]
const POSTI_IX := {
	"p_ixchoam": {"c": ["spedizioni", "contrabbando"], "pos": [0.798, 0.116]},
	"p_ix": {"c": ["negoziato", "cantiere"], "pos": [1.163, 0.108]},
}
## Immortalità — la copertura della Stazione di Ricerca: 2 acqua, pesca 2 carte e Ricerca (resta casella di Combattimento)
const STAZIONE_IMM := {"nome": "Stazione di Ricerca", "ic": "citta", "costo": {"acqua": 2}, "fx": [["pesca", 2], ["ricerca"]], "comb": true, "pos": [0.436, 0.368]}
const COPERTURA_IMM := [0.3861, 0.3215, 0.1504, 0.0819]
## Bloodlines — caselle con un Comandante Sardaukar (la sesta solo in 4 giocatori); con Ix intera le due coperte vanno su Corazzata e Negoziato
const CASELLE_SARD := ["sardaukar", "servizio", "forniture", "consiglio", "sostegno", "assemblea"]
const CASELLE_SARD_IX := ["sardaukar", "servizio", "forniture", "consiglio", "cantiere", "negoziato"]
## Sietch di Tuek sotto il tabellone, con il suo posto di osservazione
const CASELLA_TUEK := {"nome": "Sietch di Tuek", "ic": "spezia", "fx": [["oppure", [["spezia", 1]], [["pesca", 1]]], ["sp", "tuek_bonus"]], "comb": true, "creatore": 0, "pos": [0.42, 1.075]}
const POSTO_TUEK := {"p_tuek": {"c": ["tuek"], "pos": [0.52, 1.03]}}

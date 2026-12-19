class_name DatiBl
## Espansione «Bloodlines» giocata con Dune: Imperium (gioco base), come indica il suo regolamento:
## Comandanti Sardaukar con le loro Abilità, 18 carte Impero, 10 Intrighi, 5 Leader.
## Restano fuori i componenti che richiedono Uprising (spie, vermi, contratti CHOAM) e il Modulo Tecnologia.
## Nuove istruzioni: ["comando",[effetti]] (Rivelazione con 6 o più persuasione), ["combatti"] (schiera come su una casella di Combattimento)

## Caselle che ospitano un Comandante a inizio partita (la sesta solo in 4 giocatori)
const CASELLE_SARD := ["cospirazione", "ricchezza", "viaggi", "consiglio", "radunare", "oratoria"]
const CASELLE_SARD_IX := ["cospirazione", "ricchezza", "viaggi", "consiglio", "cantiere", "negoziato"]

## Abilità dei Comandanti (2 copie ciascuna): valgono finché hai almeno un Comandante nel Conflitto, una volta per round
const ABILITA := {
	"carismatico": {"nome": "Carismatico", "testo": "Turno di Rivelazione: 1 persuasione."},
	"scaltro": {"nome": "Scaltro", "testo": "Se hai un Agente su una casella Landsraad: 2 spade."},
	"disperato": {"nome": "Disperato", "testo": "Turno di Rivelazione: puoi eliminare questa Abilità per 3 spade."},
	"leale": {"nome": "Leale", "testo": "Con 3 influenza presso l'Imperatore: 2 spade."},
	"determinato": {"nome": "Determinato", "testo": "Turno di Rivelazione: 1 spezia."},
	"tenace": {"nome": "Tenace", "testo": "Turno di Rivelazione: recluta 1 truppa."},
	"feroce": {"nome": "Feroce", "testo": "1 spada; 2 spade se un avversario ha un verme delle sabbie nel Conflitto.", "up": true},
}

## Carte della Casa di Hagal: 300 = Sietch di Tuek (solo con Esmar Tuek), 301 = Acquisire Tecnologia (Modulo Tecnologia)
const HAGAL := [{"c": "tuek", "fx": [["spezia", 1], ["sp", "tuek_bonus"]], "spade": 2}, {"c": "tech", "fx": [], "spade": 1}]
const CASELLA_TUEK := {"nome": "Sietch di Tuek", "ic": "spezia", "fx": [["oppure", [["spezia", 1]], [["pesca", 1]]], ["sp", "tuek_bonus"]], "comb": true, "creatore": 0, "pos": [0.42, 1.075]}

const IMPERO := {
	"tattiche_disturbo": {"nome": "Tattiche di Disturbo", "costo": 2, "fz": ["fremen"], "ic": ["fremen", "spezia"], "ag": [["sp", "ritira_nemico"]], "riv": [["pers", 1], ["sp", "elimina_per_combattere"]], "f": "imp_00"},
	"litania": {"nome": "Litania contro la Paura", "costo": 3, "fz": ["bg"], "ic": [], "litania": true, "riv": [["pers", 2]], "f": "imp_01"},
	"centro_comando": {"nome": "Centro di Comando", "costo": 3, "fz": ["imp"], "ic": ["imp", "citta"], "ag": [["se", "infl:imp:2", [["truppe", 1]]]], "riv": [["pers", 1], ["sp", "ritira2_pers"]], "f": "imp_02"},
	"magniloquenza": {"nome": "Magniloquenza", "costo": 1, "fz": ["imp"], "ic": ["land"], "riv": [["pers", 1], ["comando", [["solari", 3], ["sp", "elimina_rivelata"]]]], "f": "imp_03"},
	"io_credo": {"nome": "Io Credo", "costo": 3, "fz": ["fremen"], "ic": ["fremen", "citta"], "ag": [["scarta_per", 1, [["pesca", 1]]]], "riv": [["pers", 1], ["comando", [["truppe", 2]]]], "f": "imp_04"},
	"miracolo": {"nome": "Miracolo Costruito", "costo": 3, "fz": ["bg"], "ic": ["fremen", "spezia"], "ag": [["scarta_per", 1, [["acqua", 1]]]], "riv": [["pers", 1], ["comando", [["sp", "miracolo"]]]], "f": "imp_05"},
	"nave_trono": {"nome": "Nave del Trono Imperiale", "costo": 7, "fz": ["imp"], "ic": ["imp", "gilda", "bg", "land", "citta", "spezia"], "acq": [["infl", "imp"]], "ag": [["intrigo", 1]], "riv": [["pers", 2], ["se", "guarnigione4", [["pers", 1], ["solari", 3]]]], "f": "imp_06"},
	"stendardo": {"nome": "Stendardo Sardaukar", "costo": 4, "fz": ["imp"], "ic": ["imp", "citta"], "elim": [["sp", "comandante_banca"]], "riv": [["pers", 2], ["truppe", 1]], "f": "imp_07"},
	"nome_guerra": {"nome": "Nome di Guerra Fremen", "costo": 4, "fz": ["fremen"], "ic": ["fremen", "spezia"], "ag": [["se", "spezia2", [["truppe", 1], ["pesca", 1]]]], "riv": [["pers", 2], ["se", "legame", [["spade", 2]]]], "f": "imp_08"},
	"fede_sud": {"nome": "Fede del Sud", "costo": 5, "fz": ["bg", "fremen"], "ic": ["fremen", "citta"], "ag": [["sp", "fede_sud"]], "riv": [["pers", 1], ["spade", 2], ["comando", [["spezia", 2]]]], "f": "imp_09"},
	"futuri_possibili": {"nome": "Futuri Possibili", "costo": 8, "fz": ["bg", "fremen"], "ic": ["land", "citta", "spezia"], "acq": [["acqua", 1]], "ag": [["sp", "futuri"]], "riv": [["pers", 2], ["acqua", 1]], "f": "imp_10"},
	"forze_elite": {"nome": "Forze d'Élite", "costo": 3, "fz": ["imp", "gilda"], "ic": ["imp", "gilda"], "ag": [["sp", "forze_elite"]], "riv": [["pers", 1], ["spade", 1]], "f": "imp_11"},
	"sedare": {"nome": "Sedare la Ribellione", "costo": 5, "fz": ["imp"], "ic": ["imp", "gilda", "land"], "ag": [["solari", 2]], "riv": [["spade", 2], ["se", "comandante", [["pers", 2]]]], "f": "imp_13", "n": 2},
	"shigawire": {"nome": "Shigawire Urgente", "costo": 2, "fz": ["bg"], "ic": ["bg", "citta"], "ag": [["sp", "shigawire"]], "riv": [["pers", 1]], "f": "imp_14", "n": 2},
	"passo_sabbie": {"nome": "Passo delle Sabbie", "costo": 1, "fz": ["fremen"], "ic": ["spezia"], "ag": [["se", "spezia2", [["pesca", 1]]]], "riv": [["pers", 1], ["spade", 1], ["se", "legame", [["pers", 1]]]], "f": "imp_15", "n": 2},
}

const INTRIGHI := {
	"forti_sopravvivono": {"nome": "I Forti Sopravvivono", "tipo": "C", "fx": [["sp", "forti"]], "f": "int_01"},
	"sostegno_deserto": {"nome": "Sostegno del Deserto", "tipo": "C", "costo_c": {"acqua": 1}, "fx": [["paga_obbl", {"acqua": 1}, [["spade", 5]]]], "f": "int_02"},
	"ricambiare": {"nome": "Ricambiare il Favore", "tipo": "C", "fx": [["sp", "ricambiare"]], "f": "int_03"},
	"accordo_ritirata": {"nome": "Accordo di Ritirata", "tipo": "C", "cond_c": "conf3", "fx": [["sp", "accordo_ritirata"]], "f": "int_05"},
	"tattiche_adattive": {"nome": "Tattiche Adattive", "tipo": "T", "costo": {"spezia": 1}, "fx": [["truppe", 1], ["schiera_g", 3]], "f": "int_06"},
	"guardia_onore": {"nome": "Guardia d'Onore", "tipo": "T", "fx": [["truppe", 1], ["sp", "guardia_onore"]], "f": "int_07"},
	"requisire_produzione": {"nome": "Requisire la Produzione", "tipo": "T", "fx": [["sp", "requisire_produzione"]], "f": "int_08"},
	"invito_imperatore": {"nome": "Invito dell'Imperatore", "tipo": "T", "prima": true, "fx": [["sp", "invito"]], "f": "int_14"},
	"legame_tenue": {"nome": "Legame Tenue", "tipo": "TC", "fx": [["sp", "legame_tenue"]], "f": "int_15"},
	"pozze_sacre": {"nome": "Pozze Sacre", "tipo": "TF", "cond": "mano1", "fx": [["scarta_per", 1, [["acqua", 1]]]], "fine": [["sp", "pozze_sacre"]], "f": "int_16"},
}

## Intrighi Contorti di Piter De Vries (ne pesca uno a inizio round)
const CONTORTI := {
	"pieno_risorse": {"nome": "Pieno di Risorse", "tipo": "T", "prima": true, "fx": [["sp", "pieno_risorse"]], "f": "piter_00"},
	"astuto": {"nome": "Astuto", "tipo": "C", "cond_c": "conf1", "fx": [["sp", "perdi_conf", 1, [["spezia", 1]]]], "f": "piter_01"},
	"sinistro": {"nome": "Sinistro", "tipo": "C", "cond_c": "truppe2", "fx": [["sp", "perdi_truppe", 2, [["intrigo", 1], ["solari", 1]]]], "f": "piter_02"},
	"sadico": {"nome": "Sadico", "tipo": "T", "cond": "truppe1", "fx": [["sp", "perdi_truppe", 1, [["pesca", 1]]]], "f": "piter_03"},
	"schivo": {"nome": "Schivo", "tipo": "T", "prima": true, "fx": [["sp", "bindu"]], "f": "piter_04"},
	"calcolatore": {"nome": "Calcolatore", "tipo": "T", "fx": [["sp", "calcolatore"]], "f": "piter_05"},
	"ambizioso": {"nome": "Ambizioso", "tipo": "T", "cond": "truppe3", "fx": [["sp", "perdi_truppe", 3, [["sp", "infl_inseguita"]]]], "f": "piter_06"},
	"perspicace": {"nome": "Perspicace", "tipo": "T", "fx": [["sp", "perspicace"]], "f": "piter_07"},
	"insidioso": {"nome": "Insidioso", "tipo": "T", "cond": "altro_intrigo", "fx": [["sp", "insidioso"]], "f": "piter_08"},
	"innaturale": {"nome": "Innaturale", "tipo": "T", "cond": "altro_intrigo", "fx": [["sp", "innaturale"]], "f": "piter_09"},
	"controllato": {"nome": "Controllato", "tipo": "TC", "fx": [["sp", "controllato"]], "f": "piter_10"},
	"subdolo": {"nome": "Subdolo", "tipo": "T", "fx": [["oppure", [["sp", "elimina_mano"]], [["schiera_g", 2]]]], "f": "piter_11"},
}

## Carte Navigazione del Timoniere Y'rkoon (quella con la Spia è esclusa nel gioco base)
const NAVIGAZIONE := {
	"nav0": {"testo": "1 truppa, oppure paga 3 solari per 3 truppe", "fx": [["oppure", [["truppe", 1]], [["paga_obbl", {"solari": 3}, [["truppe", 3]]]]]], "f": "nav_00"},
	"nav1": {"testo": "1 spezia; con un'Alleanza anche 1 Intrigo", "fx": [["spezia", 1], ["se", "alleanza", [["intrigo", 1]]]], "f": "nav_01"},
	"nav2": {"testo": "perdi 1 influenza per ottenerne 1 altrove", "fx": [["sp", "astuzia_nav"]], "f": "nav_02"},
	"nav3": {"testo": "1 acqua; se giocata per la Gilda anche 1 spezia", "fx": [["acqua", 1], ["se", "nav_gilda", [["spezia", 1]]]], "f": "nav_03"},
	"nav5": {"testo": "pesca 1 carta, oppure paga 5 spezia per 1 Punto Vittoria", "fx": [["oppure", [["pesca", 1]], [["paga_obbl", {"spezia": 5}, [["pv", 1]]]]]], "f": "nav_05"},
	"nav6": {"testo": "elimina 1 carta; se costa 1 o più, 2 spezia", "fx": [["sp", "nav_elimina"]], "f": "nav_06"},
	"nav7": {"testo": "1 spezia, oppure paga 2 solari per 1 influenza presso un'altra fazione dove ne hai 2 o più", "fx": [["sp", "nav_influenza"]], "f": "nav_07"},
	"nav8": {"testo": "1 spezia; oppure, nel primo posto, paga 1 acqua per acquisire La Spezia Deve Scorrere", "fx": [["sp", "nav_smf"]], "f": "nav_08"},
	"nav9": {"testo": "2 solari; nel quarto posto, 1 persuasione in ogni tuo turno di Rivelazione per il resto della partita", "fx": [["solari", 2], ["sp", "nav_pers"]], "f": "nav_09"},
}

const LEADER := {
	"kota": {"nome": "Kota Odax di Ix", "casa": "Ix", "f": 0, "ab": "Progetto Segreto", "ab_testo": "Inizio partita: guardi l'ultima tessera di ogni pila e ne metti una coperta sul tuo Leader. Ogni volta che puoi acquisire una tessera Tecnologia puoi scegliere questa, con 1 spezia di sconto.",
		"an": "Ingegneria Inversa", "an_testo": "1 spezia, oppure elimina una tua tessera Tecnologia per pescare 1 carta Intrigo e 1 carta.", "anello": [["oppure", [["spezia", 1]], [["sp", "ingegneria_inversa"]]]], "rivale": false, "tecnologia": true},
	"duncan": {"nome": "Duncan Idaho", "casa": "Casa degli Atreides", "f": 1, "ab": "Maestro di Spada dei Ginaz", "ab_testo": "La casella Maestro di Scherma ti costa 2 solari in meno.",
		"an": "Nella mischia", "an_testo": "Puoi prendere l'Agente inviato in questo turno e schierarlo nel Conflitto come unità di forza 2 che non può essere ritirata (forza 3 se hai il Maestro di Scherma).", "anello": [["sp", "nella_mischia"]], "rivale": false},
	"chani_bl": {"nome": "Chani", "casa": "Fremen", "f": 2, "ab": "Stratega", "ab_testo": "Ogni volta che ritiri o perdi truppe dal Conflitto avanzi di altrettanti passi sul tracciato delle Tattiche: 1 spezia al terzo passo, 1 acqua all'ottavo, poi si ricomincia.",
		"an": "Manovra Fedaykin", "an_testo": "Ritira un numero qualsiasi di tue truppe, oppure con 2 influenza Fremen paga 1 acqua per pescare 2 carte.", "anello": [["sp", "manovra_fedaykin"]], "rivale": false},
	"piter_bl": {"nome": "Piter De Vries", "casa": "Casa degli Harkonnen", "f": 3, "ab": "Genio contorto", "ab_testo": "All'inizio di ogni round peschi una carta Intrigo Contorto dal tuo mazzo personale.",
		"an": "Consigliere degli Harkonnen", "an_testo": "Recluta 1 truppa, che non puoi schierare nel Conflitto in questo turno.", "anello": [["sp", "truppa_ferma"]], "rivale": true},
	"yrkoon": {"nome": "Timoniere Y'rkoon", "casa": "Gilda Spaziale", "f": 4, "ab": "Forma strana, fame di spezia", "ab_testo": "Inizi senza acqua e senza Anello con Sigillo. Ogni volta che ottieni 3 o più spezia in un solo turno, peschi 1 carta. A inizio partita scegli 4 carte Navigazione: ne giochi una ogni volta che raggiungi 2 influenza presso una fazione.",
		"an": "Tracciare la rotta", "an_testo": "Non ha l'Anello con Sigillo nel mazzo.", "anello": [], "rivale": false},
	"tuek": {"nome": "Esmar Tuek", "casa": "Contrabbandieri", "f": 5, "ab": "Sietch di Tuek", "ab_testo": "Aggiunge la casella Sietch di Tuek. Quando ci invii un Agente: 1 solari. Quando ce lo invia un avversario: peschi 1 Intrigo.",
		"an": "Contrabbando di spezia", "an_testo": "Metti 1 spezia bonus sul Sietch di Tuek, oppure prendi 1 spezia bonus da una casella del deserto.", "anello": [["sp", "contrabbando_tuek"]], "rivale": true},
}
const ORDINE_LEADER := ["duncan", "chani_bl", "piter_bl", "tuek", "yrkoon"]

const TESTI := {
	"tattiche_disturbo": "Agente: costringi una truppa nemica a ritirarsi. Rivelazione: 1 persuasione; puoi eliminare questa carta per schierare truppe come su una casella di Combattimento.",
	"litania": "Senza icone Agente. All'inizio del tuo turno puoi metterla in gioco: peschi 1 carta e passi il turno. Rivelazione: 2 persuasione.",
	"centro_comando": "Agente: con 2 influenza Imperatore, 1 truppa. Rivelazione: 1 persuasione; ritira due truppe per altre 2 persuasione.",
	"magniloquenza": "Rivelazione: 1 persuasione. Comando (6 o più persuasione): 3 solari ed elimina questa carta.",
	"io_credo": "Agente: scarta 1 carta per pescarne 1. Rivelazione: 1 persuasione. Comando (6 o più persuasione): 2 truppe.",
	"miracolo": "Agente: scarta 1 carta per 1 acqua. Rivelazione: 1 persuasione. Comando (6 o più persuasione): elimina questa carta per acquisire gratis una carta della Fila dell'Impero.",
	"nave_trono": "Acquisizione: 1 influenza Imperatore. Agente: 1 Intrigo. Rivelazione: 2 persuasione; con 4 o più unità in guarnigione, altra 1 persuasione e 3 solari.",
	"stendardo": "Quando questa carta viene eliminata: acquisisci e recluta il Comandante Sardaukar della banca. Rivelazione: 2 persuasione, 1 truppa.",
	"nome_guerra": "Agente: se hai ottenuto 2 o più spezia in questo turno, 1 truppa e pesca 1 carta. Rivelazione: 2 persuasione; Legame con i Fremen, 2 spade.",
	"fede_sud": "Agente: pesca 1 carta, oppure 1 influenza Bene Gesserit se hai un'altra carta Bene Gesserit in gioco. Rivelazione: 1 persuasione, 2 spade. Comando (6 o più persuasione): 2 spezia.",
	"futuri_possibili": "Acquisizione: 1 acqua. Agente: 1 influenza a scelta oppure 2 truppe; entrambi se hai un'altra carta Bene Gesserit in gioco. Rivelazione: 2 persuasione, 1 acqua.",
	"forze_elite": "Agente: puoi eliminare una carta dalla mano; se è una carta Imperatore: 1 Intrigo, 1 truppa e puoi schierare come su una casella di Combattimento. Rivelazione: 1 persuasione, 1 spada.",
	"sedare": "Agente: 2 solari. Rivelazione: 2 spade; con almeno un Comandante Sardaukar nel Conflitto, 2 persuasione.",
	"shigawire": "Agente: la prossima carta Bene Gesserit che giochi in questo round ha tutte le icone Agente e in più fa pescare 1 carta. Rivelazione: 1 persuasione.",
	"passo_sabbie": "Agente: se hai ottenuto 2 o più spezia in questo turno, pesca 1 carta. Rivelazione: 1 persuasione, 1 spada; Legame con i Fremen, altra 1 persuasione.",
	"forti_sopravvivono": "Combattimento. 3 spade, oppure ritira una tua truppa per eliminare 1 carta.",
	"sostegno_deserto": "Combattimento. Paga 1 acqua per 5 spade.",
	"ricambiare": "Combattimento. 1 spada, più 1 per ogni fazione presso cui hai 2 o più influenza.",
	"accordo_ritirata": "Combattimento. Ritira tre tue truppe per 1 influenza a scelta.",
	"tattiche_adattive": "Trama. Paga 1 spezia: 1 truppa, e puoi schierare come su una casella di Combattimento.",
	"guardia_onore": "Trama. 1 truppa. In questo turno reclutare un Comandante Sardaukar ti costa 1 solari in meno.",
	"requisire_produzione": "Trama. 2 solari, oppure 2 spezia se hai almeno un Comandante Sardaukar nel Conflitto.",
	"invito_imperatore": "Trama. Pesca 1 carta, oppure la carta che giochi in questo turno ha l'icona Imperatore.",
	"legame_tenue": "Trama: perdi 1 influenza per ottenerne 1 presso un'altra fazione. Oppure Combattimento: elimina dagli scarti una carta di costo 1 o più per 4 spade.",
	"pozze_sacre": "Trama: scarta 1 carta per 1 acqua. Oppure Fine partita: con 3 o più acqua, 1 Punto Vittoria.",
	"pieno_risorse": "Trama. La carta che giochi in questo turno ha le icone Landsraad, Città e Spezia.",
	"astuto": "Combattimento. Perdi una tua truppa nel Conflitto per 1 spezia.",
	"sinistro": "Combattimento. Perdi due tue truppe per 1 Intrigo e 1 solari.",
	"sadico": "Trama. Perdi una tua truppa per pescare 1 carta.",
	"schivo": "Trama. All'inizio del tuo turno: passa il turno.",
	"calcolatore": "Trama. 1 solari per ogni tipo di unità che hai nel Conflitto.",
	"ambizioso": "Trama. Perdi tre tue truppe: 1 influenza presso una fazione dove un avversario ne ha più di te.",
	"perspicace": "Trama. Scarta 1 carta per pescarne 1; oppure, con un'Alleanza, pesca 1 carta.",
	"insidioso": "Trama. Dai a un avversario un Intrigo dalla tua mano per 1 spezia; 2 se non è un Intrigo Contorto.",
	"innaturale": "Trama. Elimina un tuo Intrigo per pescarne 1; se non era Contorto, anche 1 truppa.",
	"controllato": "Trama: guarda la prima carta del mazzo; puoi lasciarla, scartarla o pagare 1 solari per pescarla. Oppure Combattimento: 1 spada.",
	"subdolo": "Trama. Elimina una carta dalla mano, oppure schiera fino a 2 truppe dalla guarnigione.",
}

static func testo_carta(id: String) -> String:
	var nome := ""
	if IMPERO.has(id): nome = IMPERO[id]["nome"]
	elif INTRIGHI.has(id): nome = INTRIGHI[id]["nome"]
	elif CONTORTI.has(id): nome = CONTORTI[id]["nome"] + " (Intrigo Contorto)"
	return nome + ". " + TESTI.get(id, "")

static func mazzo_abilita() -> Array:
	var m := []
	for a in ABILITA:
		if ABILITA[a].get("up", false) and not Dati.up:
			continue
		m.append(a)
		m.append(a)
	return m

# ------------------------------------------------------------------ Modulo Tecnologia
## Tessere Tecnologia del Modulo Tecnologia di Bloodlines usabili con il gioco base
## (escluse quelle che richiedono spie, contratti o le carte di Uprising). "riv" = contrassegno dei Rivali.
const TECH := {
	"matrice_planetaria": {"nome": "Matrice Planetaria", "costo": 2, "acq": [["elimina"]], "riv": true, "testo": "Quando vinci un Conflitto: pesca 1 carta.", "f": 0},
	"servoricevitori": {"nome": "Servoricevitori", "costo": 2, "acq": [["sp", "anello"]], "riv": true, "testo": "Il tuo Anello con Sigillo ha anche le icone Imperatore, Gilda Spaziale, Bene Gesserit e Fremen.", "f": 1},
	"tute_sospensori": {"nome": "Tute a Sospensione", "costo": 3, "riv": false, "testo": "Per ogni carta Intrigo che peschi o rubi nel tuo turno: recluta 1 truppa e schierala nel Conflitto.", "f": 3},
	"deposito_addestramento": {"nome": "Deposito d'Addestramento", "costo": 1, "riv": true, "testo": "Rivelazione: con 6 o più persuasione, 2 spade.", "f": 4},
	"lame_plastacciaio": {"nome": "Lame di Plastacciaio", "costo": 3, "acq": [["solari", 4]], "riv": false, "testo": "Quando recluti un Comandante Sardaukar puoi eliminare questa tessera per prendere un'altra Abilità dei Comandanti.", "f": 5},
	"navette_sbarco": {"nome": "Navette da Sbarco Rapide", "costo": 4, "acq": [["truppe", 2]], "riv": true, "per_turno": true, "uso": [["sp", "navette_sbarco"]], "testo": "Turno Agente: elimina un Intrigo dalla mano per schierare unità nel Conflitto come su una casella di combattimento.", "f": 6},
	"alto_comando": {"nome": "Alto Comando Sardaukar", "costo": 7, "acq": [["pv", 1]], "riv": true, "testo": "Reclutare un Comandante Sardaukar (anche quando lo acquisisci) ti costa 1 solari in meno.", "f": 7},
	"messaggi_autodistruttivi": {"nome": "Messaggi Autodistruttivi", "costo": 4, "acq": [["intrigo", 2]], "riv": true, "testo": "Rivelazione: 1 persuasione.", "f": 8},
	"baia_consegna": {"nome": "Baia di Consegna", "costo": 3, "acq": [["pesca", 1]], "riv": true, "testo": "Rivelazione: con 6 o più persuasione, 2 solari.", "f": 10},
	"camera_navigazione": {"nome": "Camera di Navigazione", "costo": 5, "acq": [["infl", "scelta"]], "riv": false, "testo": "Le caselle del tabellone ti costano 1 spezia o 1 solari in meno.", "f": 14},
	"globi_luminosi": {"nome": "Globi Luminosi", "costo": 2, "acq": [["infl", "scelta"]], "riv": true, "testo": "Puoi guardare la prima carta del tuo mazzo in qualsiasi momento.", "f": 15},
	"caveau_genetico": {"nome": "Caveau Genetico", "costo": 2, "acq": [["oppure", [["intrigo", 1]], [["pesca", 1]]]], "riv": true, "testo": "I tuoi Intrighi non possono essere rubati, a meno che tu non ne abbia cinque o più.", "f": 16},
}
## Tessere del Modulo Tecnologia che si usano solo con Uprising (spie, contratti, icone di battaglia)
const TECH_UP := {
	"droni_spia": {"nome": "Droni Spia", "costo": 5, "acq": [["spia"], ["spia"]], "riv": true, "gira": true, "uso": [["solari", 1], ["sp", "droni_spia"]], "testo": "Gira la tessera: 1 solari e, se in questo turno hai richiamato una Spia, elimina una carta.", "f": 2},
	"analisi_dati": {"nome": "Analisi Avanzata dei Dati", "costo": 3, "riv": false, "elimina_spia": true, "gira": true, "uso": [["intrigo", 1]], "testo": "Per acquisirla elimini una tua Spia dal tabellone. Gira la tessera: pesca 1 Intrigo.", "f": 9},
	"armi_vietate": {"nome": "Armi Proibite", "costo": 2, "acq": [["muro"], ["truppe", 1]], "riv": false, "testo": "Turno di Rivelazione, devi scegliere: 3 spade e perdi 1 influenza, oppure perdi tutta la spezia ed elimina questa tessera.", "f": 11},
	"panottico": {"nome": "Panottico", "costo": 5, "riv": true, "testo": "Turno di Rivelazione: piazza 1 Spia e recluta 1 truppa. Fine partita: 1 influenza presso ogni Fazione dove ne hai 1 o meno.", "f": 12},
	"flotta_ornitotteri": {"nome": "Flotta di Ornitotteri", "costo": 4, "acq": [["truppe", 2]], "riv": true, "testo": "Tutte le tue icone di battaglia sono Ornitotteri.", "f": 13},
	"trasporti_choam": {"nome": "Trasporti CHOAM", "costo": 6, "acq": [["contratto"]], "riv": false, "choam": true, "testo": "Quando completi un contratto: pesca 1 carta. Fine partita: 1 Punto Vittoria se hai completato quattro o più contratti.", "f": 17},
}
## Tessere del modulo che con Uprising non si usano (servono i Comandanti Sardaukar di Bloodlines)
const TECH_NO_UP := ["lame_plastacciaio", "alto_comando"]
## Carta Impero del modulo (2 copie)
const IMPERO_TECH := {
	"ambasciatrice_ix": {"nome": "Ambasciatrice Ixiana", "costo": 4, "fz": [], "ic": ["land"], "ag": [["spezia", 1]], "riv": [["pers", 1], ["se", "tech:2", [["infl", "scelta"]]]], "n": 2, "f": "imp_tech"},
}
## Intrighi del modulo
const INTRIGHI_TECH := {
	"ricerca_campo": {"nome": "Ricerca sul Campo di Battaglia", "tipo": "CF", "cond_c": "conf1", "fx": [["sp", "ricerca_campo"]], "fine": [["se", "tech:3", [["pv", 1]]]], "f": "int_11"},
	"ingegneria_rapida": {"nome": "Ingegneria Rapida", "tipo": "T", "fx": [["oppure", [["scarta_per", 1, [["tech", 1]]]], [["se", "tech:3", [["sp", "due_influenze"]]]]]], "f": "int_12"},
}
## Carta della Casa di Hagal del modulo (4 copie, solo nel solitario): indice 301
const ORDINE_TECH := ["kota"]

# ================================================================== Bloodlines con Uprising
## Componenti che il regolamento riserva alle partite con Uprising (spie, vermi, contratti della CHOAM).
## Nuove istruzioni: ["spia_copertura", filtro] Spia con copertura profonda (può ignorare le Spie avversarie),
## condizioni "vermi" (vermi nel Conflitto), "contratto_fatto" (contratto completato in questo turno).
const IMPERO_UP := {
	"osservatore": {"nome": "Osservatore di Arrakis", "costo": 3, "fz": ["gilda"], "ic": ["citta", "spezia"],
		"ag": [["px", {"scarti": 1}, [["spia_copertura"]]], ["se", "scartato:gilda", [["spezia", 2]]]], "riv": [["pers", 1], ["px", {"spie": 1}, [["spade", 3]]]], "f": "blArrakisObserver"},
	"eliminare_alleati": {"nome": "Eliminare gli Alleati", "costo": 2, "fz": ["imp"], "ic": ["spia"], "elim": [["truppe", 2]],
		"ag": [["elimina"]], "riv": [["pers", 1], ["spade", 1]], "f": "blEliminateAllies"},
	"guerra_santa": {"nome": "Guerra Santa", "costo": 5, "fz": ["fremen"], "ic": ["imp", "gilda", "bg", "land"],
		"ag": [["sp", "guerra_santa"]], "riv": [["pers", 1], ["truppe", 1], ["se", "legame", [["px", {"elim_se": 1}, []]]]], "f": "blHolyWar"},
	"addestramento": {"nome": "Addestramento dei Servizi", "costo": 3, "fz": ["imp"], "ic": ["land", "citta"], "acq": [["spia"]],
		"riv": [["pers", 1], ["spade", 1], ["comando", [["spia"]]]], "f": "blIntelligenceTraining", "n": 2},
	"indicare_via": {"nome": "Indicare la Via", "costo": 6, "fz": ["fremen"], "ic": ["fremen", "citta", "spezia"],
		"ag": [["se", "vermi", [["intrigo", 1]]]], "riv": [["pers", 1], ["spade", 2], ["comando", [["infl", "scelta"]]]], "f": "blPointingTheWay"},
	"consiglio_velato": {"nome": "Consiglio Velato", "costo": 4, "fz": ["bg"], "ic": ["spia"],
		"ag": [["intrigo", 1]], "riv": [["pers", 1], ["comando", [["elimina"]]]], "f": "blShroudedCounsel"},
	# modulo CHOAM
	"pretese_choam": {"nome": "Le Pretese della CHOAM", "costo": 6, "fz": ["gilda"], "ic": ["land", "citta", "spezia"],
		"ag": [["sp", "completa_uno"]], "riv": [["se", "contratti:4", [["px", {"elim_se": 1}, [["infl", "imp"], ["infl", "gilda"], ["infl", "bg"], ["infl", "fremen"]]]]]], "f": "blChoamDemands", "choam": true},
	"burocrate": {"nome": "Burocrate Corrotto", "costo": 4, "fz": ["gilda"], "ic": ["gilda", "land", "spia"], "scartata": [["solari", 3]],
		"ag": [["se", "spia_rich", [["contratto"]]]], "riv": [["pers", 2]], "f": "blCorruptBureaucrat", "choam": true},
	"logistica": {"nome": "Logistica delle Consegne", "costo": 2, "fz": ["gilda"], "ic": [], "ic_contratti": true,
		"riv": [["oppure", [["pers", 1]], [["contratto"]]]], "f": "blDeliveryLogistics", "choam": true, "n": 2},
	"affari": {"nome": "Affari Mercantili", "costo": 5, "fz": ["bg"], "ic": ["bg", "citta", "spezia", "spia"], "acq": [["contratto"]],
		"ag": [["se", "contratto_fatto", [["intrigo", 1]]]], "riv": [["pers", 2]], "f": "blMercantileAffairs", "choam": true},
}
const INTRIGHI_UP := {
	"ordini_falsi": {"nome": "Ordini Falsi", "tipo": "T", "cond": "agente_turno", "fx": [["sp", "sposta_spie"], ["spia_qui"]], "f": "i_blFalseOrders"},
	"afferrare_arrakis": {"nome": "Afferrare Arrakis", "tipo": "CF", "fx": [["spade", 3]], "fine": [["sp", "gira_due"]], "f": "i_blGraspArrakis"},
	"informazioni": {"nome": "Informazioni Riservate", "tipo": "T", "fx": [["oppure", [["px", {"spie": 1}, [["elimina"], ["pesca", 1]]]], [["sp", "ignora_req_turno"]]]], "f": "i_blInsiderInformation"},
	"increspature": {"nome": "Increspature nella Sabbia", "tipo": "C", "fx": [["spade", 3], ["se", "vermi", [["intrigo", 1]]]], "f": "i_blRipplesInTheSand"},
	"unita_dormiente": {"nome": "Unità Dormiente", "tipo": "T", "fx": [["oppure", [["paga_obbl", {"solari": 1}, [["spia"]]]], [["px", {"spie": 1}, [["truppe", 2]]]]]], "f": "i_blSleeperUnit"},
	"negoziazione": {"nome": "Negoziazione Coercitiva", "tipo": "T", "cond": "schierate3", "fx": [["sp", "negoziazione_coercitiva"]], "f": "i_blCoerciveNegotiation", "choam": true},
}
const CONFLITTI_UP := {
	"schermaglia_bl": {"nome": "Schermaglia", "liv": 1, "icona": "jolly", "f": "skirmishBl", "prem": [[["elimina"]], [["acqua", 1], ["solari", 1]], [["solari", 2]]]},
	"tempeste": {"nome": "Tempeste nel Sud", "liv": 2, "icona": "jolly", "f": "stormsInTheSouth", "prem": [[["spia_copertura"], ["spezia", 2]], [["intrigo", 2], ["solari", 2]], [["intrigo", 1], ["solari", 2]]]},
}
const HAGAL_UP := []
const LEADER_UP := {
	"fenring": {"nome": "Conte Hasimir Fenring", "casa": "Casa Fenring", "f": "l_hasimir", "diff": 2, "ab": "Assassino", "ab_testo": "Ogni volta che elimini una carta: 1 solari (non per gli Intrighi).",
		"an": "Collegamento Corrino", "an_testo": "Puoi eliminare una carta che hai in gioco, oppure piazzare una Spia con copertura profonda su un posto dell'Imperatore.",
		"anello": [["oppure", [["elimina_in_gioco"]], [["spia_copertura", ["imp"]]]]]},
	"mohiam": {"nome": "Gaius Helen Mohiam", "casa": "Bene Gesserit", "f": "l_mohiam", "diff": 3, "ab": "Clandestina", "ab_testo": "Ogni carta che giochi ha l'icona Spia. Quando potresti richiamare una Spia per raccogliere informazioni, devi farlo.",
		"an": "Ascoltatori", "an_testo": "Una Spia su un posto del Landsraad, oppure paga 1 spezia per una Spia.",
		"anello": [["oppure", [["spia", ["land"]]], [["paga_obbl", {"spezia": 1}, [["spia"]]]]]]},
	"liet": {"nome": "Liet Kynes", "casa": "Fremen", "f": "l_lietBl", "diff": 3, "ab": "Planetologo di Arrakis", "ab_testo": "Ignori il requisito di influenza del Sietch Tabr. Non evochi vermi: per ognuno che evocheresti elimini invece 1 carta e ottieni 1 spezia e 1 Intrigo (anche col Muro Scudo).",
		"an": "Giudice del Cambiamento", "an_testo": "Se in questo turno hai inviato l'Agente su una casella Landsraad e hai 2 influenza presso l'Imperatore: 1 acqua; Città: 1 solari; Commercio della Spezia: 1 spezia.",
		"anello": [["sp", "giudice"]]},
}
const ORDINE_LEADER_UP := ["fenring", "mohiam", "liet"]
## Rivali di Bloodlines per Uprising: costo del Maestro di Scherma, Anello con Sigillo, Piano (terza Spia), ordine delle Fazioni
const RIVALI_UP := {
	"r_duncan": {"nome": "Duncan Idaho", "f": "r_blDuncan", "maestro": 8, "anello": [["truppe", 1], ["se", "maestro", [["spezia", 1]]]], "piano": [["infl", "fremen"]], "fz": ["fremen", "bg", "gilda", "imp"]},
	"r_kota": {"nome": "Kota Odax di Ix", "f": "r_blKota", "maestro": 7, "anello": [["spezia", 1]], "piano": [["infl", "scelta"], ["spezia", 2]], "fz": ["gilda", "bg", "fremen", "imp"], "solo": true},
	"r_piter": {"nome": "Piter De Vries", "f": "r_blPiter", "maestro": 7, "anello": [["solari", 1], ["se", "alleanza", [["intrigo", 1]]]], "piano": [["infl", "scelta"], ["solari", 1]], "fz": ["gilda", "imp", "bg", "fremen"]},
	"r_fenring": {"nome": "Conte Hasimir Fenring", "f": "r_blFenring", "maestro": 5, "anello": [["solari", 1], ["truppe", 1]], "piano": [["intrigo", 1], ["solari", 3]], "fz": ["imp", "bg", "gilda", "fremen"], "inizio": [["infl", "imp"]]},
	"r_mohiam": {"nome": "Gaius Helen Mohiam", "f": "r_blMohiam", "maestro": 4, "anello": [["spia"], ["truppe", 1]], "piano": [["intrigo", 1], ["sp", "alleanza_vicina", 1]], "fz": ["bg", "imp", "fremen", "gilda"]},
	"r_chani": {"nome": "Chani", "f": "r_blChani", "maestro": 6, "anello": [["acqua", 1]], "piano": [["sp", "spezia_da_tutti"]], "fz": ["fremen", "gilda", "bg", "imp"]},
}
const CONTRATTI_UP := {
	"kb_consiglio": {"c": "consiglio", "fx": [["richiama_agente"]], "f": "c_bl_consiglio"},
	"kb_raffineria": {"c": "raffineria", "fx": [["truppe", 2]], "f": "c_bl_raffineria"},
	"kb_forniture": {"c": "forniture", "fx": [["solari", 1], ["spia"]], "f": "c_bl_forniture"},
	"kb_alleanza": {"c": "alleanza", "fx": [["solari", 2], ["truppe", 2]], "f": "c_bl_alleanza"},
	"kb_raccolta4": {"c": "raccolta4", "fx": [["solari", 3], ["spia"]], "f": "c_bl_raccolta4"},
	"kb_raccolta3": {"c": "raccolta3", "fx": [["solari", 2], ["spia"]], "f": "c_bl_raccolta3"},
	"kb_immediato": {"c": "", "fx": [["px", {"elim_intrigo": 1}, [["intrigo", 1], ["pesca", 1]]]], "f": "c_bl_immediato", "serve_intrigo": true},
	"kb_segreti": {"c": "segreti", "fx": [["solari", 2], ["pesca", 1]], "f": "c_bl_segreti"},
}
## la carta Navigazione che piazza o richiama una Spia (solo con Uprising)
const NAVIGAZIONE_UP := {
	"nav4": {"testo": "una Spia, oppure richiama una Spia per 1 Intrigo e 2 spezia", "fx": [["oppure", [["spia"]], [["px", {"spie": 1}, [["intrigo", 1], ["spezia", 2]]]]]], "f": "nav_04"},
}

static func nav(id: String) -> Dictionary:
	return NAVIGAZIONE[id] if NAVIGAZIONE.has(id) else NAVIGAZIONE_UP.get(id, {})

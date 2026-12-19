class_name Motore
extends RefCounted
## Regole di Dune: Imperium (gioco base) con i Rivali della Casa di Hagal.
## Tutto lo stato sta nel dizionario S (solo numeri, testi, elenchi: si salva in JSON così com'è).
## Il gioco avanza da solo finché serve una decisione: allora S["attesa"] dice chi deve decidere e cosa.
##   attesa.tipo: "turno" | "compra" | "scelta" | "combattimento" | "fine"
## Le decisioni si danno con fai(azione).

var S: Dictionary = {}

# ------------------------------------------------------------------ preparazione
## cfg: {"modo": "solitario"|"locale", "giocatori": [{"nome","leader"}], "rivali": [leader, leader],
##       "difficolta": "mercenario"..., "seme": int}
static func nuova(cfg: Dictionary) -> Motore:
	var m: Motore = MotoreUp.new() if cfg.get("up", false) else Motore.new()
	Dati.up = cfg.get("up", false)
	Dati.choam = Dati.up and cfg.get("choam", false)
	m._prepara(cfg)
	return m

static func da_json(testo: String) -> Motore:
	var d = JSON.parse_string(testo)
	var m: Motore = MotoreUp.new() if d is Dictionary and d.get("up", false) else Motore.new()
	Dati.up = d is Dictionary and d.get("up", false)
	Dati.choam = Dati.up and d.get("choam", false)
	if d is Dictionary:
		m.S = _interi(d)
		Dati.ix = m.S.get("ix", false)
		Dati.imm = m.S.get("imm", false)
		Dati.bl = m.S.get("bl", false)
		Dati.blt = m.S.get("blt", false)
		Dati.tuek = m.S.get("tuek", false)
	return m

func in_json() -> String:
	return JSON.stringify(S)

static func _interi(v):
	if v is float:
		return int(v) if v == floor(v) else v
	if v is Array:
		for i in v.size():
			v[i] = _interi(v[i])
	elif v is Dictionary:
		for k in v.keys():
			v[k] = _interi(v[k])
	return v

func _rnd(n: int) -> int:
	S["seme"] = (int(S["seme"]) * 1103515245 + 12345) & 0x7fffffff
	return (int(S["seme"]) >> 8) % max(1, n)

func _mescola(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := _rnd(i + 1)
		var t = a[i]
		a[i] = a[j]
		a[j] = t

func _nuovo_giocatore(nome: String, tipo: String, leader: String, colore: String) -> Dictionary:
	return {"nome": nome, "tipo": tipo, "leader": leader, "colore": colore,
		"mazzo": [], "mano": [], "scarti": [], "giocate": [], "rivelate": [], "intrighi": [],
		"solari": 0, "spezia": 0, "acqua": 1, "pv": 0, "infl": {"imp": 0, "gilda": 0, "bg": 0, "fremen": 0},
		"agenti": 2, "maestro": false, "consiglio": false, "guarn": 0, "scorta": 12, "conf": 0,
		"spade": 0, "pers": 0, "pers_bonus": 0, "rivelato": false, "recl": 0, "schierate": 0,
		"sconto_smf": 0, "in_cima": false, "emissario": false, "infiltra": false, "puo_passare": false,
		"mentat_prossimo": false, "helena": "", "barone": [], "barone_fatto": false, "spareggio": 0,
		"cor_scorta": 2, "cor_guarn": 0, "cor_conf": 0, "mercantile": 0, "negoziatori": 0, "tech": [], "tech_girate": [],
		"carte_spade": 0, "turno_extra": false, "spinta": false, "ultima_casella": "",
		"tleilaxu": 0, "nodo": "", "esemplari": 0, "gen": 0, "atomiche": true, "spezia_turno": false, "canesedia": "", "raccolta_cellule": false,
		"imboscata": false, "richiama": "", "impostore": false, "combatti": false,
		"sard_scorta": 0, "sard_guarn": 0, "sard_conf": 0, "abilita": [], "sard_turno": false, "sconto_sard": 0, "turno_comb": false,
		"comandi": [], "spezia_presa": 0, "shigawire": false, "invito": false, "risorse": false, "duncan_conf": 0,
		"tattica": 0, "chani_prec": 0, "contorti": [], "nav": [], "nav_mano": [], "nav_giocate": 0, "nav_pers": false}

func _prepara(cfg: Dictionary) -> void:
	var modo: String = cfg.get("modo", "solitario")
	Dati.ix = cfg.get("ix", false)
	Dati.imm = cfg.get("imm", false)
	Dati.bl = cfg.get("bl", false)
	Dati.blt = Dati.bl and cfg.get("blt", false)
	Dati.tuek = false
	S = {"modo": modo, "seme": int(cfg.get("seme", 12345)) & 0x7fffffff, "round": 0, "fase": "agenti", "stadio": "inizio",
		"G": [], "caselle": {}, "bonus": {"bacino": 0, "hagga": 0, "distesa": 0, "tuek": 0},
		"controllo": {"arrakeen": -1, "carthag": -1, "bacino": -1}, "alleanze": {"imp": -1, "gilda": -1, "bg": -1, "fremen": -1},
		"fila": [], "impero": [], "riserva": Dati.RISERVA.duplicate(), "intrighi": [], "scarti_intrighi": [],
		"conflitti": [], "conflitto": "", "hagal": [], "scarti_hagal": [], "ultima_hagal": -1, "mentat": -1, "mentat5": false,
		"primo": 0, "turno": 0, "coda": [], "attesa": null, "log": [], "voce": {}, "difficolta": cfg.get("difficolta", "mercenario"),
		"maestri_al_round": 0, "esperto": false, "senza_maestro": false, "dopo_hagal": -1, "ultimo_agente": false,
		"cgiro": [], "ci": 0, "cpass": 0, "cstadio": "", "esito": [], "fine": false,
		"bl": Dati.bl, "tuek": false, "sard_caselle": [], "sard_banca": 0, "ab_mazzo": [], "ab_fila": [],
		"imm": Dati.imm, "tl_mazzo": [], "tl_fila": [], "tl_spezia": 2, "c_intrighi": [],
		"ix": Dati.ix, "blt": Dati.blt, "kota_tech": "", "tech_pile": [[], [], []], "cor_luogo": {"arrakeen": -1, "carthag": -1, "bacino": -1}, "cor_round": {"arrakeen": 0, "carthag": 0, "bacino": 0}}
	for c in Dati.tutte_caselle():
		S["caselle"][c] = []
	var lista_umani: Array = cfg.get("giocatori", [{"nome": "Giocatore", "leader": "paul"}])
	var i := 0
	for u in lista_umani:
		S["G"].append(_nuovo_giocatore(u.get("nome", "Giocatore %d" % (i + 1)), "umano", u.get("leader", "paul"), Dati.COLORI[i]))
		S["G"][i]["ia"] = u.get("ia", false)
		S["G"][i]["stile"] = u.get("stile", "")
		i += 1
	var diff: Dictionary = Dati.DIFFICOLTA.get(S["difficolta"], Dati.DIFFICOLTA["mercenario"])
	if modo == "solitario":
		var riv: Array = cfg.get("rivali", ["memnon", "rabban"])
		for r in riv:
			var g := _nuovo_giocatore(Dati.leader(r)["nome"], "rivale", r, Dati.COLORI[i])
			g["guarn"] = diff["truppe_rivali"]
			g["scorta"] = 12 - g["guarn"]
			S["G"].append(g)
			i += 1
		S["hagal"] = Dati.mazzo_hagal(1)
		S["mentat5"] = diff["mentat5"]
		S["maestri_al_round"] = diff["carte_maestri"]
		S["esperto"] = diff.get("esperto", false)
		S["senza_maestro"] = diff.get("senza_maestro", false)
	elif lista_umani.size() == 2:
		var h := _nuovo_giocatore("Casa di Hagal", "hagal", "", Dati.COLORI[2])
		h["agenti"] = 3
		h["acqua"] = 0
		S["G"].append(h)
		S["hagal"] = Dati.mazzo_hagal(2)
	_mescola(S["hagal"])
	S["impero"] = Dati.mazzo_impero()
	_mescola(S["impero"])
	S["intrighi"] = Dati.mazzo_intrighi()
	_mescola(S["intrighi"])
	# mazzo dei Conflitti: 1 carta I sopra, poi 5 carte II, in fondo 4 carte III
	var liv := Dati.conflitti_per_livello()
	for l in liv:
		_mescola(liv[l])
	S["conflitti"] = [liv[1][0]] + liv[2].slice(0, 5) + liv[3].slice(0, 4)
	# traguardo: 10 Punti Vittoria, 11 con la variante dei solitari, 12 nel Modo Epico di Ascesa di Ix
	S["traguardo"] = int(cfg.get("traguardo", 10))
	S["epico"] = S["traguardo"] == 12 and S["ix"]
	if S["epico"]:
		S["conflitti"] = liv[2].slice(0, 5) + liv[3].slice(0, 5)
	for k in 5:
		S["fila"].append(S["impero"].pop_back())
	if S["bl"]:
		_prepara_bl()
	if S["imm"]:
		S["tl_mazzo"] = DatiImm.TLEILAXU.keys()
		_mescola(S["tl_mazzo"])
		S["tl_fila"] = [S["tl_mazzo"].pop_back(), S["tl_mazzo"].pop_back()]
	# tessere Tecnologia: quelle di Ix, quelle del Modulo Tecnologia di Bloodlines, o tutte insieme in tre pile
	var tessere: Array = []
	if S["ix"]:
		tessere += DatiIx.TECH.keys()
	if S["blt"]:
		tessere += DatiBl.TECH.keys()
	_mescola(tessere)
	for k in tessere.size():
		S["tech_pile"][k % 3].append(tessere[k])
	# Progetto Segreto di Kota Odax: sceglie una delle ultime tessere delle pile
	for gk in S["G"].size():
		if S["G"][gk]["leader"] == "kota" and S["G"][gk]["tipo"] == "umano" and not tessere.is_empty():
			S["coda"].append({"g": gk, "fx": [["_x", "kota_inizio"]], "ctx": {}})
	for gi in S["G"].size():
		var g: Dictionary = S["G"][gi]
		if g["tipo"] == "umano":
			g["mazzo"] = Dati.MAZZO_INIZIALE.duplicate()
			if S["imm"]:
				for k in g["mazzo"].size():
					if g["mazzo"][k] == "dune":
						g["mazzo"][k] = "sperimentazione"
			if S["epico"]:
				g["mazzo"][g["mazzo"].find("dune") if "dune" in g["mazzo"] else g["mazzo"].find("sperimentazione")] = "controllo_spezia"
			_mescola(g["mazzo"])
			g["guarn"] = 5 if S["epico"] else 3
			g["scorta"] = 12 - g["guarn"]
			if S["epico"]:
				S["coda"].append({"g": gi, "fx": [["intrigo", 1]], "ctx": {}})
			if g["leader"] == "rabban":
				g["spezia"] += 1
				g["solari"] += 1
			_prepara_leader_esp(gi)
			if modo == "solitario" and diff["extra_giocatore"]:
				g["spezia"] += 1
				g["solari"] += 1
		elif g["tipo"] == "rivale" and diff["intrigo_rivali"]:
			_intrigo(gi, 1)
	# primo giocatore: in solitario il Rivale alla sinistra del giocatore
	S["primo"] = 1 if modo == "solitario" else _rnd(lista_umani.size())
	_log("Comincia la partita.")
	# il Barone sceglie due fazioni in segreto
	for gi in S["G"].size():
		if S["G"][gi]["tipo"] == "umano" and S["G"][gi]["leader"] == "barone":
			S["coda"].append({"g": gi, "fx": [["_x", "barone", 1], ["_x", "barone", 2]], "ctx": {}})
		if S["G"][gi]["tipo"] == "umano" and S["G"][gi]["leader"] == "hundro":
			S["coda"].append({"g": gi, "fx": [["_x", "hundro"]], "ctx": {}})
	S["coda"].append({"g": 0, "fx": [["_x", "nuovo_round"]], "ctx": {}})
	_gira()

# ------------------------------------------------------------------ strumenti
func _log(t: String) -> void:
	S["log"].append(t)
	if S["log"].size() > 400:
		S["log"] = S["log"].slice(S["log"].size() - 300)

func G(i: int) -> Dictionary:
	return S["G"][i]

func nome(i: int) -> String:
	return S["G"][i]["nome"]

## Il giocatore è guidato dall'intelligenza artificiale?
func e_ia(gi: int) -> bool:
	return gi >= 0 and gi < S["G"].size() and S["G"][gi].get("ia", false)

func umani() -> Array:
	var l := []
	for i in S["G"].size():
		if S["G"][i]["tipo"] == "umano":
			l.append(i)
	return l

func _spingi(gi: int, fx: Array, ctx := {}) -> void:
	if fx.is_empty():
		return
	S["coda"].push_front({"g": gi, "fx": fx.duplicate(true), "ctx": ctx.duplicate(true)})

func _puo_pagare(gi: int, costo: Dictionary) -> bool:
	for r in costo:
		if S["G"][gi][r] < costo[r]:
			return false
	return true

func _paga(gi: int, costo: Dictionary) -> void:
	for r in costo:
		S["G"][gi][r] -= costo[r]

func _pesca(gi: int, n: int) -> void:
	var g: Dictionary = S["G"][gi]
	if g["tipo"] != "umano":
		return
	for k in n:
		if g["mazzo"].is_empty():
			if g["scarti"].is_empty():
				return
			g["mazzo"] = g["scarti"]
			g["scarti"] = []
			_mescola(g["mazzo"])
		g["mano"].append(g["mazzo"].pop_back())

## Tute a Sospensione: ogni Intrigo pescato o rubato nel proprio turno porta una truppa nel Conflitto
func _tute(gi: int) -> void:
	var g: Dictionary = S["G"][gi]
	if "tute_sospensori" in g["tech"] and g["tipo"] == "umano" and S["turno"] == gi and S["fase"] == "agenti" and g["scorta"] > 0:
		g["scorta"] -= 1
		g["conf"] += 1
		_log("%s: Tute a Sospensione, 1 truppa nel Conflitto." % g["nome"])

func _intrigo(gi: int, n: int) -> void:
	var g: Dictionary = S["G"][gi]
	if g["tipo"] == "hagal":
		return
	for k in n:
		if S["intrighi"].is_empty():
			if S["scarti_intrighi"].is_empty():
				return
			S["intrighi"] = S["scarti_intrighi"]
			S["scarti_intrighi"] = []
			_mescola(S["intrighi"])
		g["intrighi"].append(S["intrighi"].pop_back())
		_tute(gi)

func _pv(gi: int, n: int) -> void:
	var g: Dictionary = S["G"][gi]
	if g["tipo"] == "hagal":
		return
	g["pv"] = max(0, g["pv"] + n)

func _influenza(gi: int, f: String, n: int) -> void:
	var g: Dictionary = S["G"][gi]
	var prima: int = g["infl"][f]
	var dopo: int = clamp(prima + n, 0, 6)
	g["infl"][f] = dopo
	if prima < 2 and dopo >= 2:
		_pv(gi, 1)
		if f in g.get("fiuta", []) and g["tipo"] == "umano":
			g["fiuta"].erase(f)
			var quale: int = g["fiuta_n"]
			g["fiuta_n"] += 1
			_log("%s raggiunge il Fiutaveleni presso %s (%d di 4)." % [g["nome"], Dati.NOME_FAZIONE[f], quale + 1])
			match quale:
				0: _spingi(gi, [["scarta_per", 1, [["spezia", 1]]]], {})
				1: _spingi(gi, Dati.BONUS_INFLUENZA[f], {})
				2: _spingi(gi, [["infl", f]], {})
				_: _spingi(gi, Dati.BONUS_INFLUENZA[f] + [["infl", f]], {})
		if g["leader"] == "yrkoon" and g["tipo"] == "umano" and g["nav_giocate"] < g["nav"].size():
			var nid: String = g["nav"][g["nav_giocate"]]
			_log("%s gioca una carta Navigazione: %s." % [g["nome"], DatiBl.nav(nid)["testo"]])
			_spingi(gi, DatiBl.nav(nid)["fx"], {"fazione": f, "slot": g["nav_giocate"]})
			g["nav_giocate"] += 1
	if prima >= 2 and dopo < 2:
		_pv(gi, -1)
	if n > 0:
		_log("%s: influenza %d presso %s." % [g["nome"], dopo, Dati.NOME_FAZIONE[f]])
		if prima < 4 and dopo >= 4 and g["tipo"] == "umano":
			_spingi(gi, Dati.BONUS_INFLUENZA[f], {})
		if dopo >= 4:
			var h: int = S["alleanze"][f]
			if h == -1 or (h != gi and dopo > S["G"][h]["infl"][f]):
				if h != -1:
					_pv(h, -1)
				S["alleanze"][f] = gi
				_pv(gi, 1)
				_log("%s ottiene l'Alleanza con %s." % [g["nome"], Dati.NOME_FAZIONE[f]])
	elif n < 0:
		_log("%s: influenza %d presso %s." % [g["nome"], dopo, Dati.NOME_FAZIONE[f]])
		if S["alleanze"][f] == gi:
			var migliore := -1
			for j in S["G"].size():
				if j != gi and S["G"][j]["infl"][f] >= 4 and S["G"][j]["infl"][f] > dopo:
					if migliore == -1 or S["G"][j]["infl"][f] > S["G"][migliore]["infl"][f]:
						migliore = j
			if migliore != -1 or dopo < 4:
				_pv(gi, -1)
				S["alleanze"][f] = migliore
				if migliore != -1:
					_pv(migliore, 1)

func ha_alleanza(gi: int, f := "") -> bool:
	if f != "":
		return S["alleanze"][f] == gi
	for k in S["alleanze"]:
		if S["alleanze"][k] == gi:
			return true
	return false

func _in_gioco(gi: int, fazione: String, ctx: Dictionary) -> int:
	var n := 0
	var g: Dictionary = S["G"][gi]
	for id in g["giocate"] + g["rivelate"]:
		if fazione in Dati.carta(id).get("fz", []):
			n += 1
	return n

func _cond(gi: int, c: String, ctx: Dictionary) -> bool:
	var p := c.split(":")
	match p[0]:
		"bg", "legame":
			var f := "bg" if p[0] == "bg" else "fremen"
			var n := _in_gioco(gi, f, ctx)
			if f in Dati.carta(ctx.get("carta", "")).get("fz", []):
				n -= 1
			return n > 0
		"infl":
			return S["G"][gi]["infl"][p[1]] >= int(p[2])
		"alleanza":
			return ha_alleanza(gi, p[1] if p.size() > 1 else "")
		"consiglio":
			return S["G"][gi]["consiglio"]
		"nemico":
			return ctx.get("nemico", false)
		"gen":
			return S["G"][gi]["gen"] >= int(p[1])
		"guarnigione4":
			return S["G"][gi]["guarn"] + S["G"][gi]["cor_guarn"] + S["G"][gi]["sard_guarn"] >= 4
		"spezia2":
			return S["G"][gi]["spezia_presa"] >= 2
		"comandante":
			return S["G"][gi]["sard_conf"] > 0
		"tech":
			return S["G"][gi]["tech"].size() >= int(p[1])
		"nav_gilda":
			return ctx.get("fazione", "") == "gilda"
		"innestata":
			return ctx.get("innestata", false)
		"agente_imp":
			# un Agente su una casella dell'Imperatore (gioco base o Uprising)
			for ci in Dati.ordine_caselle():
				if Dati.casella(ci)["ic"] == "imp" and gi in S["caselle"][ci]:
					return true
			return false
	return false

func _avversari(gi: int) -> Array:
	var l := []
	for j in S["G"].size():
		if j != gi:
			l.append(j)
	return l

## Chi decide per un giocatore: lui stesso se umano, altrimenti il primo umano (regola dei Rivali)
func _decisore(gi: int) -> int:
	if S["G"][gi]["tipo"] == "umano":
		return gi
	return umani()[0]

func _chiedi(gi: int, k: String, titolo: String, op: Array, dati := {}) -> void:
	S["attesa"] = {"tipo": "scelta", "g": _decisore(gi), "per": gi, "k": k, "titolo": titolo, "op": op, "dati": dati}

# ------------------------------------------------------------------ testi degli effetti
static func testo_fx(fx: Array) -> String:
	var p := []
	for f in fx:
		p.append(testo_uno(f))
	return ", ".join(p)

static func testo_uno(f: Array) -> String:
	match f[0]:
		"solari": return "%d solari" % f[1]
		"spezia": return "%d spezia" % f[1]
		"acqua": return "%d acqua" % f[1]
		"pesca": return "pesca %d" % f[1]
		"truppe": return "%d truppe" % f[1] if f[1] != 1 else "1 truppa"
		"intrigo": return "%d Intrigo" % f[1]
		"pers": return "%d persuasione" % f[1]
		"spade": return "%d spade" % f[1]
		"pv": return "%d Punti Vittoria" % f[1] if f[1] != 1 else "1 Punto Vittoria"
		"infl":
			if f[1] == "scelta": return "1 influenza a scelta"
			if f[1] == "scelta3": return "1 influenza (Gilda, Bene Gesserit o Fremen)"
			if f[1] == "scelta_no_bg": return "1 influenza (Imperatore, Gilda o Fremen)"
			return "1 influenza " + Dati.NOME_FAZIONE[f[1]]
		"infl2": return "2 influenza presso una fazione"
		"elimina": return "elimina 1 carta"
		"ritira": return "ritira truppe"
		"controllo": return "controllo di " + Dati.casella(f[1])["nome"]
		"paga", "paga_obbl": return "paga %s: %s" % [testo_costo(f[1]), testo_fx(f[2])]
		"mercantile": return "muovi il Mercantile"
		"tech": return "acquisisci Tecnologia"
		"tleilaxu": return "pista Tleilaxu"
		"ricerca": return "1 Ricerca"
		"esemplare": return "%d esemplari" % f[1] if f[1] != 1 else "1 esemplare"
		"negoziatore": return "invia un Negoziatore"
		"corazzata": return "1 corazzata"
		"nulla": return "niente"
		"spia", "spia_libera", "spia_qui": return "piazza 1 Spia"
		"spia_copertura": return "1 Spia con copertura profonda"
		"elimina_in_gioco": return "elimina 1 carta in gioco"
		"verme": return "evoca %d %s" % [f[1], "verme" if f[1] == 1 else "vermi"]
		"muro": return "fai saltare il Muro Scudo"
		"uncini": return "Uncini da Creatore"
		"contratto": return "1 contratto" if Dati.choam else "2 solari"
		"richiama_agente": return "richiama 1 Agente"
		"seggio": return "seggio nel Gran Consiglio"
		"schiera_g": return "schiera fino a %d truppe" % f[1]
		"px": return testo_fx(f[2])
		"se": return testo_fx(f[2])
		"oppure":
			var alt := []
			for k in range(1, f.size()):
				alt.append(testo_fx(f[k]))
			return " oppure ".join(alt)
		"elimina_per": return "elimina 1 carta: " + testo_fx(f[1])
		"sp":
			if f[1] == "mentat_premio": return "il Mentat"
			if f[1] == "dividendi": return "5 solari (1 a ogni avversario)"
			if f[1] == "infiltrare": return "gli Agenti nemici non ti bloccano"
			if f[1] == "spezia_da_tutti": return "1 spezia da ogni avversario"
			if f[1] == "completa_uno": return "completa un tuo contratto"
			return ""
	return ""

static func testo_costo(c: Dictionary) -> String:
	var p := []
	for r in c:
		p.append("%d %s" % [c[r], r])
	return " e ".join(p)

# ------------------------------------------------------------------ ciclo principale
func _gira() -> void:
	var giri := 0
	while S["attesa"] == null and giri < 20000:
		giri += 1
		if S["bl"]:
			_tattiche_chani()
		if S["coda"].is_empty():
			_prossimo_passo()
			continue
		var fr: Dictionary = S["coda"][0]
		if fr["fx"].is_empty():
			S["coda"].pop_front()
			continue
		var f: Array = fr["fx"].pop_front()
		_esegui(fr["g"], f, fr["ctx"])

func _prossimo_passo() -> void:
	if S["fine"]:
		S["attesa"] = {"tipo": "fine", "g": -1}
		return
	if S["fase"] == "agenti":
		var gi: int = S["turno"]
		var g: Dictionary = S["G"][gi]
		match S["stadio"]:
			"inizio":
				if g["tipo"] == "umano":
					if str(g.get("ilesa", "")) != "" and int(g.get("ilesa_turni", 0)) >= 1:
						g["mano"].append(g["ilesa"])
						g["ilesa_torna"] = g["ilesa"]
						_log("%s rivela la carta messa da parte: %s torna in mano." % [g["nome"], Dati.carta(g["ilesa"])["nome"]])
						g["ilesa"] = ""
					S["attesa"] = {"tipo": "turno", "g": gi}
				elif S.get("lento", false) and not S.get("via_rivale", false):
					# il tavolo mostra i turni dei Rivali uno alla volta
					S["attesa"] = {"tipo": "rivale", "g": gi}
				else:
					S["via_rivale"] = false
					_turno_rivale(gi)
			"dopo":
				if g["tipo"] == "umano" and not _intrighi_giocabili(gi, "T").is_empty():
					S["attesa"] = {"tipo": "turno", "g": gi}
				else:
					_passa_turno()
			"compra":
				S["attesa"] = {"tipo": "compra", "g": gi}
	elif S["fase"] == "combattimento":
		match S["cstadio"]:
			"intrighi":
				while S["cpass"] < S["cgiro"].size():
					var c: int = S["cgiro"][S["ci"]]
					if _intrighi_giocabili(c, "C").is_empty():
						S["cpass"] += 1
						S["ci"] = (S["ci"] + 1) % S["cgiro"].size()
					else:
						S["attesa"] = {"tipo": "combattimento", "g": c}
						return
				S["cstadio"] = "risolvi"
			"risolvi":
				_risolvi_conflitto()
			_:
				_fine_round()

# ------------------------------------------------------------------ azioni possibili
## Icone con cui si può giocare la carta in mano (tenendo conto di Inviare un Emissario)
func icone_carta(gi: int, id: String, innestata := false) -> Array:
	var d: Dictionary = Dati.carta(id)
	var ic: Array = d.get("ic", []).duplicate()
	if id == "anello" and "servoricevitori" in S["G"][gi]["tech"]:
		ic += ["imp", "gilda", "bg", "fremen"]
	if innestata:
		ic += d.get("ic_innesto", [])
	if d.has("ic_se"):
		var vale := false
		if d["ic_se"][0] == "bg":
			vale = _in_gioco(gi, "bg", {}) > 0
		else:
			vale = tc(gi) > 0
			for j in _avversari(gi):
				if tc(j) >= tc(gi):
					vale = false
		if vale:
			ic += d["ic_se"][1]
	if S["G"][gi]["emissario"]:
		for f in Dati.FAZIONI:
			if not f in ic:
				ic.append(f)
	if S["G"][gi]["invito"]:
		ic.append("imp")
	if S["G"][gi]["risorse"]:
		ic += ["land", "citta", "spezia"]
	if S["G"][gi]["shigawire"] and "bg" in d.get("fz", []):
		ic += ["imp", "gilda", "bg", "fremen", "land", "citta", "spezia"]
	return ic

func costo_casella(gi: int, c: String, id := "") -> Dictionary:
	var k: Dictionary = Dati.casella(c).get("costo", {}).duplicate()
	if c == "transatlantico" and id != "":
		k["spezia"] = max(0, k["spezia"] - Dati.carta(id).get("sconto_transatlantico", 0))
	if c == "mentat" and S["mentat5"]:
		k["solari"] = 5
	if c == "maestro" and S["G"][gi]["leader"] == "duncan":
		k["solari"] = max(0, k["solari"] - 2)
	if Dati.casella(c)["ic"] == "land" and S["G"][gi]["leader"] == "leto" and k.has("solari"):
		k["solari"] = max(0, k["solari"] - 1)
	if "camera_navigazione" in S["G"][gi]["tech"]:
		if k.get("solari", 0) > 0:
			k["solari"] -= 1
		elif k.get("spezia", 0) > 0:
			k["spezia"] -= 1
	return k

## Motivo per cui non si può andare sulla casella ("" = si può)
func blocco_casella(gi: int, c: String, id: String, id2 := "") -> String:
	var g: Dictionary = S["G"][gi]
	var d: Dictionary = Dati.casella(c)
	var carta: Dictionary = Dati.carta(id).duplicate()
	var icone := icone_carta(gi, id, id2 != "")
	if id2 != "":
		# due carte innestate: valgono le icone e i permessi di entrambe
		var altra: Dictionary = Dati.carta(id2)
		icone += icone_carta(gi, id2, true)
		carta["inf"] = carta.get("inf", []) + altra.get("inf", [])
		carta["ovunque"] = carta.get("ovunque", false) or altra.get("ovunque", false)
		carta["sblocca"] = carta.get("sblocca", false) or altra.get("sblocca", false)
	if not d["ic"] in icone:
		return "icona mancante"
	var occupata := false
	for a in S["caselle"][c]:
		if a == gi:
			return "c'è già un tuo Agente"
		occupata = true
	if occupata and not carta.get("ovunque", false) and not carta.get("sblocca", false) and not g["infiltra"] and not d["ic"] in carta.get("inf", []):
		if not (g["leader"] == "helena" and d["ic"] in ["land", "citta"]):
			return "occupata"
	if S["voce"].get("c", "") == c and S["voce"].get("g", -1) != gi:
		return "bloccata dalla Voce"
	if d.has("req") and g["infl"][d["req"][0]] < d["req"][1]:
		return "servono %d influenza %s" % [d["req"][1], Dati.NOME_FAZIONE[d["req"][0]]]
	if d.get("unica", "") == "consiglio" and g["consiglio"]:
		return "hai già un seggio"
	if d.get("unica", "") == "maestro" and (g["maestro"] or S["senza_maestro"]):
		return "non disponibile"
	if c == "melange" and g["spezia"] < 2:
		return "servono almeno 2 spezia"
	if not _puo_pagare(gi, costo_casella(gi, c, id)):
		return "non puoi pagare"
	return ""

func caselle_per_carta(gi: int, mano_i: int, mano_j := -1) -> Array:
	var l := []
	var g: Dictionary = S["G"][gi]
	if mano_i < 0 or mano_i >= g["mano"].size() or mano_j >= g["mano"].size() or mano_i == mano_j:
		return l
	var id: String = g["mano"][mano_i]
	var id2: String = g["mano"][mano_j] if mano_j >= 0 else ""
	# Innesto: una carta con Innesto si gioca solo in coppia; una coppia ha almeno una carta con Innesto
	if id2 == "" and Dati.carta(id).get("innesto", false):
		return l
	if id2 != "" and not Dati.carta(id).get("innesto", false) and not Dati.carta(id2).get("innesto", false):
		return l
	var agente_libero: bool = g["agenti"] > 0
	if not agente_libero and not (Dati.carta(id).get("ovunque", false) and _agenti_sul_tabellone(gi) > 0):
		return l
	for c in Dati.ordine_caselle():
		if blocco_casella(gi, c, id, id2) == "":
			l.append(c)
	return l

func _agenti_sul_tabellone(gi: int) -> int:
	var n := 0
	for c in S["caselle"]:
		if gi in S["caselle"][c]:
			n += 1
	return n

func _intrighi_giocabili(gi: int, tipo: String) -> Array:
	var l := []
	var g: Dictionary = S["G"][gi]
	if g["tipo"] != "umano":
		return l
	for i in g["intrighi"].size():
		var d: Dictionary = Dati.intrigo(g["intrighi"][i])
		if not tipo in d["tipo"]:
			continue
		if d.has("costo") and not _puo_pagare(gi, d["costo"]):
			continue
		if d.get("prima", false) and g["rivelato"]:
			continue
		match d.get("cond", ""):
			"consiglio":
				if not g["consiglio"]: continue
			"mentat":
				if S["mentat"] != -1: continue
			"alleanza":
				if not ha_alleanza(gi): continue
			"conf3":
				if tc(gi) < 3: continue
			"mano2":
				if g["mano"].size() < 2: continue
			"influenza":
				if g["infl"].values().max() < 1: continue
			"schierate4":
				if g["schierate"] < 4: continue
			"mano1":
				if tipo == "T" and g["mano"].is_empty(): continue
			"truppe1":
				if g["guarn"] + tc(gi) < 1: continue
			"truppe3":
				if g["guarn"] + tc(gi) < 3: continue
			"altro_intrigo":
				if g["intrighi"].size() < 2: continue
		if tipo == "C" and _unita_nel_conflitto(gi) == 0:
			continue
		if tipo == "C" and d.get("cond_c", "") == "conf1" and tc(gi) < 1:
			continue
		if tipo == "C" and d.get("cond_c", "") == "conf3" and tc(gi) < 3:
			continue
		if tipo == "C" and d.get("cond_c", "") == "truppe2" and g["guarn"] + tc(gi) < 2:
			continue
		if tipo == "C" and d.has("costo_c") and not _puo_pagare(gi, d["costo_c"]):
			continue
		if tipo == "C" and d.get("cond_c", "") == "conf2" and tc(gi) < 2:
			continue
		if tipo == "C" and g["intrighi"][i] == "contrattacco":
			var altri := false
			for j in S["c_intrighi"]:
				if j != gi:
					altri = true
			if not altri:
				continue
		if tipo == "T" and g["intrighi"][i] == "contrattacco" and g["guarn"] == 0:
			continue
		if id_speciale(g["intrighi"][i]) == "armamenti":
			if tipo == "C" and g["tech"].size() < 3: continue
			if tipo == "T" and (g["solari"] < 3 or g["cor_scorta"] < 1): continue
		if id_speciale(g["intrighi"][i]) == "astuzia" and tipo == "T" and g["infl"].values().max() < 1:
			continue
		l.append(i)
	return l

## Carte acquistabili adesso: [{"da","i","id","costo"}]
func acquisti(gi: int) -> Array:
	var l := []
	var g: Dictionary = S["G"][gi]
	for i in S["fila"].size():
		var id: String = S["fila"][i]
		var k: int = Dati.carta(id)["costo"]
		if k <= g["pers"]:
			l.append({"da": "fila", "i": i, "id": id, "costo": k})
	for id in ["emissari", "spezia_scorrere"]:
		if S["riserva"][id] > 0:
			var k: int = Dati.carta(id)["costo"]
			if id == "spezia_scorrere":
				k = max(0, k - g["sconto_smf"])
			if k <= g["pers"]:
				l.append({"da": "ris", "i": 0, "id": id, "costo": k})
	if g["helena"] != "":
		var k: int = max(0, Dati.carta(g["helena"])["costo"] - 1)
		if k <= g["pers"]:
			l.append({"da": "helena", "i": 0, "id": g["helena"], "costo": k})
	if S["imm"]:
		for i in S["tl_fila"].size():
			if DatiImm.TLEILAXU[S["tl_fila"][i]]["tl"] <= g["esemplari"]:
				l.append({"da": "tl", "i": i, "id": S["tl_fila"][i], "costo": DatiImm.TLEILAXU[S["tl_fila"][i]]["tl"]})
		if g["esemplari"] >= 3:
			l.append({"da": "forze", "i": 0, "id": "forze", "costo": 3})
	return l

## Elenco completo delle azioni valide per chi deve decidere (usato da prove e giocatori automatici)
func azioni() -> Array:
	var a := []
	var att = S["attesa"]
	if att == null:
		return a
	var gi: int = att["g"]
	if att["tipo"] == "rivale":
		return [{"t": "continua"}]
	match att["tipo"]:
		"turno":
			var g: Dictionary = S["G"][gi]
			for i in _intrighi_giocabili(gi, "T"):
				a.append({"t": "intrigo", "i": i})
			for id in tech_usabili(gi):
				a.append({"t": "tech", "id": id})
			if puo_reclutare_comandante(gi):
				a.append({"t": "sardaukar"})
			if S["stadio"] == "inizio" and str(g.get("usurpata", "")) != "":
				for z in _coppie_usurpa(gi):
					a.append(z)
				if a.is_empty() or not a.any(func(z): return z["t"] == "agente"):
					a.append({"t": "rivela"})
			elif S["stadio"] == "inizio":
				for m in g["mano"].size():
					if Dati.carta(g["mano"][m]).get("litania", false):
						a.append({"t": "litania", "carta": m})
				for m in g["mano"].size():
					for c in caselle_per_carta(gi, m):
						a.append({"t": "agente", "carta": m, "casella": c})
					if S["imm"]:
						for m2 in range(m + 1, g["mano"].size()):
							for c in caselle_per_carta(gi, m, m2):
								a.append({"t": "agente", "carta": m, "casella": c, "innesto": m2})
				if S["imm"] and g["atomiche"]:
					a.append({"t": "atomiche"})
				if puo_usurpare(gi):
					for uf in S["fila"].size():
						if usurpa_ok(gi, uf):
							a.append({"t": "usurpa", "fila": uf})
				a.append({"t": "rivela"})
				if g["puo_passare"]:
					a.append({"t": "passa"})
			else:
				a.append({"t": "fine_turno"})
		"compra":
			for x in acquisti(gi):
				a.append({"t": "compra", "da": x["da"], "i": x["i"], "id": x["id"]})
			for i in _intrighi_giocabili(gi, "T"):
				a.append({"t": "intrigo", "i": i})
			if puo_reclutare_comandante(gi):
				a.append({"t": "sardaukar"})
			a.append({"t": "fine_turno"})
		"scelta":
			for i in att["op"].size():
				a.append({"t": "scelta", "i": i})
		"combattimento":
			for i in _intrighi_giocabili(gi, "C"):
				a.append({"t": "intrigo", "i": i})
			a.append({"t": "passa"})
	return a

# ------------------------------------------------------------------ decisioni
func fai(a: Dictionary) -> bool:
	var att = S["attesa"]
	if att == null or att["tipo"] == "fine":
		return false
	var gi: int = att["g"]
	var g: Dictionary = S["G"][gi]
	var t: String = a.get("t", "")
	if att["tipo"] == "rivale":
		if t != "continua":
			return false
		S["attesa"] = null
		S["via_rivale"] = true
		_gira()
		return true
	match att["tipo"]:
		"turno":
			if t == "intrigo":
				if not int(a["i"]) in _intrighi_giocabili(gi, "T"):
					return false
				S["attesa"] = null
				_gioca_intrigo(gi, int(a["i"]))
			elif t == "tech":
				if not a.get("id", "") in tech_usabili(gi):
					return false
				S["attesa"] = null
				_usa_tech(gi, a["id"])
			elif t == "sardaukar":
				if not puo_reclutare_comandante(gi):
					return false
				S["attesa"] = null
				_recluta_dalla_scorta(gi)
			elif t == "litania" and S["stadio"] == "inizio":
				var k := int(a.get("carta", -1))
				if k < 0 or k >= g["mano"].size() or not Dati.carta(g["mano"][k]).get("litania", false):
					return false
				S["attesa"] = null
				g["giocate"].append(g["mano"][k])
				g["mano"].remove_at(k)
				_pesca(gi, 1)
				_log("%s recita la Litania contro la Paura: pesca 1 carta e passa il turno." % g["nome"])
				_passa_turno()
			elif t == "agente" and S["stadio"] == "inizio":
				if not a["casella"] in caselle_per_carta(gi, int(a["carta"]), int(a.get("innesto", -1))):
					return false
				if str(g.get("usurpata", "")) != "" and not _e_coppia_usurpa(gi, int(a["carta"]), int(a.get("innesto", -1))):
					return false
				S["attesa"] = null
				_azione_agente(gi, int(a["carta"]), a["casella"], int(a.get("innesto", -1)))
			elif t == "atomiche" and S["stadio"] == "inizio" and S["imm"] and g["atomiche"] and str(g.get("usurpata", "")) == "":
				S["attesa"] = null
				g["atomiche"] = false
				_log("%s usa le Atomiche di Famiglia: la Fila dell'Impero viene sostituita." % g["nome"])
				S["fila"] = []
				for k in 5:
					if not S["impero"].is_empty():
						S["fila"].append(S["impero"].pop_back())
			elif t == "usurpa" and S["stadio"] == "inizio" and puo_usurpare(gi) and int(a.get("fila", -1)) >= 0 and int(a["fila"]) < S["fila"].size():
				S["attesa"] = null
				var presa: String = S["fila"][int(a["fila"])]
				S["fila"].remove_at(int(a["fila"]))
				if not S["impero"].is_empty():
					S["fila"].insert(int(a["fila"]), S["impero"].pop_back())
				g["mano"].append(presa)
				g["usurpata"] = presa
				if _coppie_usurpa(gi).is_empty():
					# nessuna casella raggiungibile: la carta torna nella Fila e Usurpare resta in mano
					g["mano"].erase(presa)
					g["usurpata"] = ""
					if S["fila"].size() > int(a["fila"]):
						S["impero"].append(S["fila"][int(a["fila"])])
						S["fila"][int(a["fila"])] = presa
					S["attesa"] = {"tipo": "turno", "g": gi}
					return false
				_log("%s usa Usurpare su %s: va giocata insieme a Usurpare e a fine turno viene eliminata." % [g["nome"], Dati.carta(presa)["nome"]])
			elif t == "rivela" and S["stadio"] == "inizio" and (str(g.get("usurpata", "")) == "" or _coppie_usurpa(gi).is_empty()):
				S["attesa"] = null
				_azione_rivela(gi)
			elif t == "passa" and S["stadio"] == "inizio" and g["puo_passare"] and str(g.get("usurpata", "")) == "":
				S["attesa"] = null
				g["puo_passare"] = false
				_log("%s passa il turno (Sospensione Bindu)." % g["nome"])
				_passa_turno()
			elif t == "fine_turno" and S["stadio"] == "dopo":
				S["attesa"] = null
				_passa_turno()
			else:
				return false
		"compra":
			if t == "compra":
				var ok := false
				for x in acquisti(gi):
					if x["da"] == a["da"] and x["i"] == int(a.get("i", 0)) and x["id"] == a.get("id", x["id"]):
						S["attesa"] = null
						_compra(gi, x)
						ok = true
						break
				if not ok:
					return false
			elif t == "intrigo":
				if not int(a["i"]) in _intrighi_giocabili(gi, "T"):
					return false
				S["attesa"] = null
				_gioca_intrigo(gi, int(a["i"]))
			elif t == "sardaukar":
				if not puo_reclutare_comandante(gi):
					return false
				S["attesa"] = null
				_recluta_dalla_scorta(gi)
			elif t == "fine_turno":
				S["attesa"] = null
				_fine_rivelazione(gi)
			else:
				return false
		"scelta":
			var i := int(a.get("i", -1))
			if t != "scelta" or i < 0 or i >= att["op"].size():
				return false
			S["attesa"] = null
			_risposta(att, i)
		"combattimento":
			if t == "intrigo":
				if not int(a["i"]) in _intrighi_giocabili(gi, "C"):
					return false
				S["attesa"] = null
				S["cpass"] = 0
				S["c_intrighi"].append(gi)
				S["ci"] = (S["ci"] + 1) % S["cgiro"].size()
				_gioca_intrigo(gi, int(a["i"]))
			elif t == "passa":
				S["attesa"] = null
				S["cpass"] += 1
				S["ci"] = (S["ci"] + 1) % S["cgiro"].size()
			else:
				return false
	_gira()
	return true

# ------------------------------------------------------------------ turno dell'Agente
func _azione_agente(gi: int, mano_i: int, c: String, mano_j := -1) -> void:
	var g: Dictionary = S["G"][gi]
	var id: String = g["mano"][mano_i]
	var id2: String = g["mano"][mano_j] if mano_j >= 0 else ""
	g["mano"].remove_at(max(mano_i, mano_j))
	if mano_j >= 0:
		g["mano"].remove_at(min(mano_i, mano_j))
		g["giocate"].append(id2)
	g["giocate"].append(id)
	var d: Dictionary = Dati.casella(c)
	var nemico := false
	for a in S["caselle"][c]:
		if a != gi:
			nemico = true
	g["ultima_casella"] = c
	if str(g.get("ilesa_torna", "")) != "" and g["ilesa_torna"] == id:
		g["ilesa_torna"] = ""
		if Dati.carta(id).get("ic", []).size() == 1:
			_spingi(gi, [["spezia", 1]], {})
		else:
			_spingi(gi, [["solari", 1]], {})
		_log("Un passo avanti: %s usa la carta messa da parte." % g["nome"])
	if g["agenti"] > 0:
		g["agenti"] -= 1
	else:
		# Kwisatz Haderach: sposta un Agente già sul tabellone (se sono più d'uno si sceglie quale)
		var dove := []
		for k in Dati.ordine_caselle():
			if gi in S["caselle"][k]:
				dove.append(k)
		if not dove.is_empty():
			S["caselle"][dove[0]].erase(gi)
			if dove.size() > 1 and g["tipo"] == "umano":
				_spingi(gi, [["_x", "kwisatz_da", dove]], {})
	S["caselle"][c].append(gi)
	g["emissario"] = false
	g["infiltra"] = false
	g["recl"] = 0
	g["dep"] = 0
	g["cor_recl"] = 0
	g["sard_recl"] = 0
	g["schierate"] = 0
	g["spezia_turno"] = false
	g["imboscata"] = false
	g["richiama"] = ""
	g["impostore"] = false
	g["combatti"] = false
	g["spezia_presa"] = 0
	g["turno_comb"] = d.get("comb", false)
	var bg_urgente: bool = g["shigawire"] and ("bg" in Dati.carta(id).get("fz", []) or (id2 != "" and "bg" in Dati.carta(id2).get("fz", [])))
	if bg_urgente:
		g["shigawire"] = false
	g["invito"] = false
	g["risorse"] = false
	S["ultimo_agente"] = true
	if id2 != "":
		_log("%s gioca %s innestata a %s e invia un Agente a %s." % [g["nome"], Dati.carta(id)["nome"], Dati.carta(id2)["nome"], d["nome"]])
	else:
		_log("%s gioca %s e invia un Agente a %s." % [g["nome"], Dati.carta(id)["nome"], d["nome"]])
	var costo := costo_casella(gi, c, id)
	if id2 != "" and c == "transatlantico":
		costo["spezia"] = min(costo["spezia"], costo_casella(gi, c, id2)["spezia"])
	_paga(gi, costo)
	var fx := []
	if costo.get("solari", 0) > 0 and g["leader"] == "ilban":
		fx.append(["pesca", 1])
	if d["ic"] in Dati.FAZIONI:
		fx.append(["infl", d["ic"]])
	_bonus_controllo(c)
	fx += d["fx"]
	if S["blt"] and not S["ix"] and d["ic"] == "land":
		fx.append(["sp", "ambasciata"])
	if bg_urgente:
		fx.append(["pesca", 1])
	if c in S["sard_caselle"]:
		fx.append(["_x", "sardaukar"])
	if c == "tuek":
		for j in S["G"].size():
			if S["G"][j]["leader"] == "tuek" and S["G"][j]["tipo"] == "umano":
				if j == gi:
					fx.append(["solari", 1])
				else:
					_intrigo(j, 1)
	var base := {"casella": c, "turno": true, "nemico": nemico, "innestata": id2 != "",
		"doppia": Dati.carta(id).get("doppia", false) or (id2 != "" and Dati.carta(id2).get("doppia", false))}
	var cornici := []
	var c1: Dictionary = base.duplicate()
	c1["carta"] = id
	c1["altra"] = id2
	cornici.append({"g": gi, "fx": fx.duplicate(true), "ctx": c1.duplicate(true)})
	cornici.append({"g": gi, "fx": Dati.carta(id).get("ag", []).duplicate(true), "ctx": c1.duplicate(true)})
	if id2 != "":
		var c2: Dictionary = base.duplicate()
		c2["carta"] = id2
		c2["altra"] = id
		cornici.append({"g": gi, "fx": Dati.carta(id2).get("ag", []).duplicate(true), "ctx": c2})
	cornici.append({"g": gi, "fx": [["_x", "schiera_se"], ["sp", "imboscata_ora"], ["sp", "fine_innesti"], ["_x", "fine_azione"]], "ctx": c1.duplicate(true)})
	cornici.reverse()
	for k in cornici:
		S["coda"].push_front(k)

## Chi controlla la casella: la corazzata che la occupa, altrimenti il segnalino Controllo
func controllore(c: String) -> int:
	if not S["controllo"].has(c):
		return -1
	if S["cor_luogo"][c] != -1:
		return S["cor_luogo"][c]
	return S["controllo"][c]

func _bonus_controllo(c: String) -> void:
	if controllore(c) != -1:
		var p: int = controllore(c)
		var b: Array = Dati.casella(c)["ctrl"]
		S["G"][p][b[0]] += b[1]
		_log("%s controlla %s: %d %s." % [S["G"][p]["nome"], Dati.casella(c)["nome"], b[1], b[0]])

## Con una carta usurpata in mano l'unico Agente possibile è Usurpare innestata su di essa
func _e_coppia_usurpa(gi: int, i: int, j: int) -> bool:
	var g: Dictionary = S["G"][gi]
	if i < 0 or j < 0 or i >= g["mano"].size() or j >= g["mano"].size():
		return false
	var due := [g["mano"][i], g["mano"][j]]
	return "usurpare" in due and g["usurpata"] in due and (due[0] != due[1] or g["mano"].count("usurpare") > 1)

## Si può usurpare la carta k della Fila solo se poi Usurpare innestata su di essa raggiunge almeno una casella
func usurpa_ok(gi: int, k: int) -> bool:
	var g: Dictionary = S["G"][gi]
	if k < 0 or k >= S["fila"].size():
		return false
	g["mano"].append(S["fila"][k])
	g["usurpata"] = S["fila"][k]
	var ok := not _coppie_usurpa(gi).is_empty()
	g["mano"].pop_back()
	g["usurpata"] = ""
	return ok

func _coppie_usurpa(gi: int) -> Array:
	var g: Dictionary = S["G"][gi]
	var a := []
	for m in g["mano"].size():
		for m2 in range(m + 1, g["mano"].size()):
			if _e_coppia_usurpa(gi, m, m2):
				for c in caselle_per_carta(gi, m, m2):
					a.append({"t": "agente", "carta": m, "casella": c, "innesto": m2})
	return a

## Usurpare (Immortalità): si può innestare su una carta della Fila dell'Impero senza acquisirla
func puo_usurpare(gi: int) -> bool:
	var g: Dictionary = S["G"][gi]
	return S["imm"] and g["agenti"] > 0 and "usurpare" in g["mano"] and str(g.get("usurpata", "")) == ""

func _passa_turno() -> void:
	var n: int = S["G"].size()
	var da: int = S["turno"]
	for id in S["G"][da].get("tech_turno", []):
		S["G"][da]["tech_girate"].erase(id)
	S["G"][da]["tech_turno"] = []
	S["G"][da]["ilesa_turni"] = int(S["G"][da].get("ilesa_turni", 0)) + 1
	if int(S["G"][da]["ilesa_turni"]) >= 2:
		S["G"][da]["ilesa_torna"] = ""
	var usu: String = str(S["G"][da].get("usurpata", ""))
	if usu != "":
		S["G"][da]["usurpata"] = ""
		for zona in ["giocate", "mano", "scarti", "rivelate"]:
			if usu in S["G"][da][zona]:
				S["G"][da][zona].erase(usu)
				_log("%s: la carta usurpata (%s) viene eliminata." % [S["G"][da]["nome"], Dati.carta(usu)["nome"]])
				break
	S["G"][da]["puo_passare"] = false
	S["G"][da]["sard_turno"] = false
	S["G"][da]["sconto_sard"] = 0
	if S["G"][da]["turno_extra"]:
		S["G"][da]["turno_extra"] = false
		if not S["G"][da]["rivelato"]:
			S["stadio"] = "inizio"
			return
	# partita a due: la Casa di Hagal agisce dopo ogni turno dell'Agente del Primo Giocatore
	var ih := _indice_hagal()
	if ih != -1:
		if da == ih:
			da = S["dopo_hagal"]
		elif da == S["primo"] and S["ultimo_agente"] and S["G"][ih]["agenti"] > 0:
			S["dopo_hagal"] = da
			S["turno"] = ih
			S["stadio"] = "inizio"
			S["ultimo_agente"] = false
			return
	S["ultimo_agente"] = false
	for k in range(1, n + 1):
		var j := (da + k) % n
		if j == ih:
			continue
		var g: Dictionary = S["G"][j]
		if g["tipo"] == "umano" and not g["rivelato"]:
			S["turno"] = j
			S["stadio"] = "inizio"
			return
		if g["tipo"] == "rivale" and g["agenti"] > 0:
			S["turno"] = j
			S["stadio"] = "inizio"
			return
	_inizio_combattimento()

func _indice_hagal() -> int:
	for i in S["G"].size():
		if S["G"][i]["tipo"] == "hagal":
			return i
	return -1

# ------------------------------------------------------------------ turno di Rivelazione
func _azione_rivela(gi: int) -> void:
	var g: Dictionary = S["G"][gi]
	g["rivelato"] = true
	if str(g.get("ilesa", "")) != "":
		g["mano"].append(g["ilesa"])
		g["ilesa"] = ""
	if g["canesedia"] != "" and g["canesedia"] in g["giocate"]:
		g["giocate"].erase(g["canesedia"])
		g["mano"].append(g["canesedia"])
	g["canesedia"] = ""
	g["rivelate"] = g["mano"]
	g["mano"] = []
	g["pers"] = g["pers_bonus"] + (2 if g["consiglio"] else 0) + (1 if g["nav_pers"] else 0)
	g["comandi"] = []
	g["spezia_presa"] = 0
	g["turno_comb"] = false
	if S["ix"] and gi in S["caselle"]["negoziato"]:
		g["pers"] += 1
	if "pellicola_minimic" in g["tech"]:
		g["pers"] += 1
	g["carte_spade"] = 0
	g["recl"] = 0
	g["dep"] = 0
	g["cor_recl"] = 0
	g["sard_recl"] = 0
	g["schierate"] = 0
	S["stadio"] = "compra"
	_log("%s rivela %d carte." % [g["nome"], g["rivelate"].size()])
	var fr := []
	for id in g["rivelate"]:
		var r: Array = Dati.carta(id).get("riv", [])
		if not r.is_empty():
			fr.append({"g": gi, "fx": r.duplicate(true), "ctx": {"carta": id, "riv": true}})
	fr.append({"g": gi, "fx": [["_x", "dopo_rivela"]], "ctx": {}})
	fr.reverse()
	for f in fr:
		S["coda"].push_front(f)

func _compra(gi: int, x: Dictionary) -> void:
	var g: Dictionary = S["G"][gi]
	var id: String = x["id"]
	if x["da"] in ["tl", "forze"]:
		g["esemplari"] -= x["costo"]
		g["scorta"] += x["costo"]
		if x["da"] == "forze":
			_log("%s usa le Forze Recuperate." % g["nome"])
			_spingi(gi, [["oppure", [["truppe", 2]], [["tleilaxu"]]]], {})
			return
		S["tl_fila"].remove_at(x["i"])
		if not S["tl_mazzo"].is_empty():
			S["tl_fila"].insert(x["i"], S["tl_mazzo"].pop_back())
		_acquisisci(gi, id, g["gen"] >= 1 or "spazioporto" in g["tech"])
		return
	g["pers"] -= x["costo"]
	match x["da"]:
		"fila":
			S["fila"].remove_at(x["i"])
			if not S["impero"].is_empty():
				S["fila"].insert(x["i"], S["impero"].pop_back())
		"ris":
			S["riserva"][id] -= 1
		"helena":
			g["helena"] = ""
	_acquisisci(gi, id, g["in_cima"] or "spazioporto" in g["tech"])

func _acquisisci(gi: int, id: String, in_cima: bool) -> void:
	var g: Dictionary = S["G"][gi]
	if in_cima:
		g["mazzo"].append(id)
	else:
		g["scarti"].append(id)
	_log("%s acquisisce %s." % [g["nome"], Dati.carta(id)["nome"]])
	_spingi(gi, Dati.carta(id).get("acq", []), {"carta": id})

func _fine_rivelazione(gi: int) -> void:
	var g: Dictionary = S["G"][gi]
	g["scarti"] += g["giocate"] + g["rivelate"]
	g["giocate"] = []
	g["rivelate"] = []
	g["pers"] = 0
	g["in_cima"] = false
	g["sconto_smf"] = 0
	if g["helena"] != "":
		g["helena"] = ""
	_passa_turno()

# ------------------------------------------------------------------ carte Intrigo
func _gioca_intrigo(gi: int, i: int) -> void:
	var g: Dictionary = S["G"][gi]
	var id: String = g["intrighi"][i]
	var d: Dictionary = Dati.intrigo(id)
	g["intrighi"].remove_at(i)
	if not DatiBl.CONTORTI.has(id):
		S["scarti_intrighi"].append(id)
	_log("%s gioca l'Intrigo %s." % [g["nome"], d["nome"]])
	if d.has("costo"):
		_paga(gi, d["costo"])
	_spingi(gi, d.get("fx", []), {"intrigo": id, "comb": S["fase"] == "combattimento"})

# ------------------------------------------------------------------ esecuzione degli effetti
func _esegui(gi: int, f: Array, ctx: Dictionary) -> void:
	var g: Dictionary = S["G"][gi]
	var rivale: bool = g["tipo"] != "umano"
	match f[0]:
		"solari", "spezia", "acqua":
			if g["tipo"] != "hagal":
				var q: int = f[1]
				if f[0] == "solari" and g["leader"] == "yuna" and g["tipo"] == "umano" and S["fase"] == "agenti" and S["turno"] == gi:
					q += 1
				g[f[0]] += q
				if f[0] == "spezia" and S["fase"] == "agenti" and S["turno"] == gi:
					g["spezia_turno"] = true
					_presa_spezia(gi, q)
				_log("%s ottiene %d %s." % [g["nome"], f[1], f[0]])
		"pesca":
			_pesca(gi, f[1])
		"intrigo":
			_intrigo(gi, f[1])
			if not rivale:
				_log("%s pesca %d carte Intrigo." % [g["nome"], f[1]])
		"pers":
			g["pers"] += f[1]
		"spade":
			g["spade"] += f[1]
			if ctx.get("riv", false) and not ctx.get("contata", false):
				ctx["contata"] = true
				g["carte_spade"] += 1
		"pv":
			_pv(gi, f[1])
			_log("%s ottiene %d Punti Vittoria (totale %d)." % [g["nome"], f[1], g["pv"]])
		"truppe":
			var n: int = min(f[1], g["scorta"])
			g["scorta"] -= n
			if rivale and ctx.get("comb_rivale", false):
				g["conf"] += n
			else:
				g["guarn"] += n
				if ctx.get("turno", false):
					g["recl"] += n
			if n > 0:
				_log("%s recluta %d truppe." % [g["nome"], n])
		"infl":
			_fx_influenza(gi, f[1], 1)
		"infl2":
			_fx_influenza(gi, f[1], 2)
		"elimina":
			if not rivale:
				var op := [{"t": "Nessuna carta"}]
				for zona in ["mano", "scarti", "giocate"]:
					var visti := {}
					for id in g[zona]:
						if not visti.has(id):
							visti[id] = true
							op.append({"t": Dati.carta(id)["nome"] + {"mano": " (mano)", "scarti": " (scarti)", "giocate": " (in gioco)"}[zona], "zona": zona, "id": id, "carta": id})
				if op.size() > 1:
					_chiedi(gi, "elimina", "Elimina 1 carta", op)
		"elimina_se":
			var id: String = ctx.get("carta", "")
			if id in g["giocate"]:
				g["giocate"].erase(id)
				_eliminata(gi, id)
		"se":
			if not rivale and _cond(gi, f[1], ctx):
				_spingi(gi, f[2], ctx)
		"paga":
			if not rivale and _puo_pagare(gi, f[1]):
				_chiedi(gi, "paga", "Pagare %s per ottenere: %s?" % [testo_costo(f[1]), testo_fx(f[2])],
					[{"t": "Sì, pago"}, {"t": "No"}], {"costo": f[1], "fx": f[2], "ctx": ctx})
		"paga_obbl":
			if _puo_pagare(gi, f[1]):
				_paga(gi, f[1])
				_spingi(gi, f[2], ctx)
		"oppure":
			var op := []
			for k in range(1, f.size()):
				op.append({"t": _maiuscola(testo_fx(f[k])), "fx": f[k]})
			# toglie le opzioni che richiedono un pagamento impossibile
			var valide := []
			for o in op:
				var prima: Array = o["fx"][0]
				if prima[0] == "paga_obbl" and not _puo_pagare(gi, prima[1]):
					continue
				valide.append(o)
			if valide.size() == 1:
				_spingi(gi, valide[0]["fx"], ctx)
			elif valide.size() > 1:
				_chiedi(gi, "oppure", ("%s: scegli tu 1 effetto" % g["nome"]) if rivale else "Scegli 1 effetto", valide, {"ctx": ctx})
		"scegli2":
			var op := []
			for k in range(1, f.size()):
				op.append({"t": _maiuscola(testo_fx(f[k])), "fx": f[k]})
			_chiedi(gi, "scegli2", ("%s: scegli tu 2 effetti (primo)" % g["nome"]) if rivale else "Scegli 2 effetti (primo)", op, {"ctx": ctx, "resto": 1})
		"ritira":
			var n: int = min(f[1], tc(gi))
			if not rivale and n > 0:
				_chiedi(gi, "ritira", "Quante truppe ritiri dal Conflitto?", _numeri(0, n))
		"schiera_g", "schiera_n":
			var n: int = min(f[1], g["guarn"])
			if not rivale and n > 0:
				_chiedi(gi, "schiera", "Quante truppe schieri nel Conflitto?", _numeri(0, n))
		"controllo":
			if g["tipo"] == "hagal":
				S["controllo"][f[1]] = -1
			else:
				S["controllo"][f[1]] = gi
				_log("%s prende il controllo di %s." % [g["nome"], Dati.casella(f[1])["nome"]])
		"avv_scarta":
			for j in _avversari(gi):
				if S["G"][j]["tipo"] == "umano" and not S["G"][j]["mano"].is_empty():
					_spingi(j, [["_x", "scarta", f[1]]], {})
		"avv_perde_guarn":
			for j in _avversari(gi):
				if S["G"][j]["guarn"] > 0:
					S["G"][j]["guarn"] -= 1
					S["G"][j]["scorta"] += 1
			_log("Ogni avversario perde 1 truppa nella guarnigione.")
		"avv_verifica":
			for j in _avversari(gi):
				_spingi(j, [["_x", "verifica"]], {})
		"anello":
			# Rivale: abilità dell'Anello del suo Leader
			_anello_rivale(gi)
		"nulla":
			pass
		"tleilaxu", "ricerca", "esemplare", "paga_es":
			_esegui_imm(gi, f, ctx)
		"comando":
			g["comandi"].append({"fx": f[1], "ctx": ctx.duplicate(true)})
		"_scarico":
			_scartata(gi, f[1])
		"mercantile", "tech", "negoziatore", "corazzata", "scarta_per", "schiera_cor", "elimina_in_gioco", "elimina_per":
			_esegui_ix(gi, f, ctx)
		"sp":
			_speciale(gi, f, ctx)
		"_x":
			_flusso(gi, f, ctx)

func _maiuscola(t: String) -> String:
	return t.substr(0, 1).to_upper() + t.substr(1) if t != "" else t

func _numeri(da: int, a: int) -> Array:
	var op := []
	for n in range(da, a + 1):
		op.append({"t": str(n), "n": n})
	return op

func _eliminata(gi: int, id: String) -> void:
	_log("%s elimina %s." % [S["G"][gi]["nome"], Dati.carta(id)["nome"]])
	_spingi(gi, Dati.carta(id).get("elim", []), {})
	# Conte Hasimir Fenring (Bloodlines con Uprising): 1 solari ogni volta che elimina una carta
	if S["G"][gi]["leader"] == "fenring" and S["G"][gi]["tipo"] == "umano":
		S["G"][gi]["solari"] += 1
		_log("Assassino: %s ottiene 1 solari." % S["G"][gi]["nome"])
	if Dati.carta(id).get("scarico", false):
		_spingi(gi, Dati.carta(id)["riv"], {"carta": id, "scarico": true})

## Carta scartata per un effetto: i riquadri con lo Scarico si attivano
func _scartata(gi: int, id: String) -> void:
	if Dati.carta(id).has("scartata"):
		_spingi(gi, Dati.carta(id)["scartata"], {})
	if Dati.carta(id).get("scarico", false):
		_log("%s scarta %s: si attiva lo Scarico." % [S["G"][gi]["nome"], Dati.carta(id)["nome"]])
		_spingi(gi, Dati.carta(id)["riv"], {"carta": id, "scarico": true})

func _fx_influenza(gi: int, chi: String, n: int) -> void:
	var g: Dictionary = S["G"][gi]
	if chi in Dati.FAZIONI:
		_influenza(gi, chi, n)
		return
	var lista: Array = Dati.FAZIONI if chi == "scelta" else ["gilda", "bg", "fremen"]
	if chi == "scelta_no_bg":
		lista = ["imp", "gilda", "fremen"]
	if g["tipo"] != "umano":
		# il Rivale sceglie la fazione dove ha meno influenza; in parità decide il giocatore
		var minimo := 99
		for f in lista:
			minimo = min(minimo, g["infl"][f])
		var pari := []
		for f in lista:
			if g["infl"][f] == minimo:
				pari.append(f)
		if pari.size() == 1 or umani().is_empty():
			_influenza(gi, pari[0], n)
			return
		lista = pari
	var op := []
	for f in lista:
		op.append({"t": Dati.NOME_FAZIONE[f], "f": f})
	var titolo := "Influenza: scegli la fazione" if n == 1 else "2 influenza: scegli la fazione"
	if g["tipo"] != "umano":
		titolo = "%s: scegli tu la fazione" % g["nome"]
	_chiedi(gi, "infl", titolo, op, {"n": n})

func _schiera(gi: int, n: int) -> void:
	var g: Dictionary = S["G"][gi]
	n = min(n, g["guarn"])
	if n <= 0:
		return
	g["guarn"] -= n
	g["conf"] += n
	g["schierate"] += n
	_log("%s schiera %d truppe nel Conflitto." % [g["nome"], n])
	if g["leader"] == "barone" and g["tipo"] == "umano" and not g["barone_fatto"] and g["schierate"] >= 4 and g["barone"].size() == 2:
		g["barone_fatto"] = true
		_log("Colpo da maestro: il Barone rivela %s e %s." % [Dati.NOME_FAZIONE[g["barone"][0]], Dati.NOME_FAZIONE[g["barone"][1]]])
		_spingi(gi, [["infl", g["barone"][0]], ["infl", g["barone"][1]]], {})

# ------------------------------------------------------------------ effetti speciali
func _speciale(gi: int, f: Array, ctx: Dictionary) -> void:
	var g: Dictionary = S["G"][gi]
	match f[1]:
		"viaggi":
			if S["riserva"].get("viaggi_interstellari", 0) > 0:
				S["riserva"]["viaggi_interstellari"] -= 1
				g["scarti"].append("viaggi_interstellari")
				_log("%s prende una carta Viaggi Interstellari." % g["nome"])
		"ruba_intrighi":
			for j in _avversari(gi):
				var a: Dictionary = S["G"][j]
				if a["intrighi"].size() >= 4 and (not "caveau_genetico" in a["tech"] or a["intrighi"].size() >= 5):
					var k := _rnd(a["intrighi"].size())
					g["intrighi"].append(a["intrighi"][k])
					a["intrighi"].remove_at(k)
					_log("%s ruba un Intrigo a %s." % [g["nome"], a["nome"]])
					_tute(gi)
		"consiglio":
			g["consiglio"] = true
			_log("%s ottiene un seggio nel Gran Consiglio." % g["nome"])
			if g["leader"] == "memnon":
				_spingi(gi, [["infl", "scelta"]], {})
		"oratoria":
			g["pers_bonus"] += 1
		"mentat":
			if S["mentat"] == -1:
				S["mentat"] = gi
				g["agenti"] += 1
				_log("%s prende il Mentat." % g["nome"])
		"maestro":
			g["maestro"] = true
			g["agenti"] += 1
			_log("%s ottiene il Maestro di Scherma: terzo Agente." % g["nome"])
		"melange":
			var op := []
			var ricavo := {2: 6, 3: 8, 4: 10, 5: 12}
			for n in range(2, 6):
				if g["spezia"] >= n:
					op.append({"t": "%d spezia: %d solari" % [n, ricavo[n]], "n": n, "s": ricavo[n]})
			if not op.is_empty():
				_chiedi(gi, "melange", "Vendere Melange", op)
		"raccolta":
			var c: String = ctx["casella"]
			var base: int = f[2]
			if ctx.get("doppia", false):
				base *= 2
			var n: int = base + S["bonus"][c]
			S["bonus"][c] = 0
			if g["leader"] == "ariana" and g["tipo"] == "umano":
				n -= 1
				_pesca(gi, 1)
			g["spezia"] += n
			g["spezia_turno"] = true
			_presa_spezia(gi, n)
			_log("%s raccoglie %d spezia." % [g["nome"], n])
		"anello":
			_log("%s usa l'Anello con Sigillo: %s." % [g["nome"], Dati.leader(g["leader"])["an"]])
			_spingi(gi, Dati.leader(g["leader"])["anello"], ctx)
		"brutalita":
			_spingi(gi, [["truppe", 2 if ha_alleanza(gi) else 1]], ctx)
		"manipola":
			var op := []
			for i in S["fila"].size():
				op.append({"t": Dati.carta(S["fila"][i])["nome"], "i": i, "carta": S["fila"][i]})
			if not op.is_empty():
				_chiedi(gi, "manipola", "Manipolazione: rimuovi 1 carta dalla Fila", op)
		"diplomazia_prudente":
			if g["spezia"] >= 1:
				var op := [{"t": "Non uso l'abilità"}]
				for fz in Dati.FAZIONI:
					for j in _avversari(gi):
						if S["G"][j]["infl"][fz] > g["infl"][fz]:
							op.append({"t": "Paga 1 spezia: influenza " + Dati.NOME_FAZIONE[fz], "f": fz})
							break
				if op.size() > 1:
					_chiedi(gi, "dipl", "Diplomazia prudente", op)
		"liet":
			g["pers"] += 2 * _in_gioco(gi, "fremen", ctx)
		"altra_memoria":
			var op := [{"t": "Pesca 1 carta"}]
			var visti := {}
			for id in g["scarti"]:
				if "bg" in Dati.carta(id).get("fz", []) and not visti.has(id):
					visti[id] = true
					op.append({"t": "Riprendi " + Dati.carta(id)["nome"], "id": id, "carta": id})
			if op.size() == 1:
				_pesca(gi, 1)
			else:
				_chiedi(gi, "memoria", "Altra Memoria", op)
		"gioco_potere":
			var ic: String = Dati.casella(ctx["casella"])["ic"]
			if ic in Dati.FAZIONI:
				_influenza(gi, ic, 1)
		"fedelta":
			if g["spezia"] >= 2:
				var op := [{"t": "Non uso l'effetto"}]
				for fz in Dati.FAZIONI:
					if g["infl"][fz] >= 1:
						op.append({"t": "Perdi 1 influenza " + Dati.NOME_FAZIONE[fz], "f": fz})
				if op.size() > 1:
					_chiedi(gi, "fedelta", "Fedeltà Mutevole: paga 2 spezia e perdi 1 influenza per ottenerne 2", op)
		"voce":
			var op := []
			for c in Dati.ordine_caselle():
				op.append({"t": Dati.casella(c)["nome"], "c": c})
			_chiedi(gi, "voce", "La Voce: scegli la casella vietata agli avversari", op)
		"spia":
			_chiedi(gi, "spia", "Eliminare Spia Imperiale per pescare 1 Intrigo?", [{"t": "Sì"}, {"t": "No"}], {"ctx": ctx})
		"banchieri":
			g["sconto_smf"] = 3
		"richiama":
			var op := []
			for c in Dati.ordine_caselle():
				if gi in S["caselle"][c]:
					op.append({"t": Dati.casella(c)["nome"], "c": c})
			if not op.is_empty():
				_chiedi(gi, "richiama", "Missione Urgente: richiama 1 Agente", op)
		"emissario":
			g["emissario"] = true
		"infiltrare":
			g["infiltra"] = true
		"reclutamento":
			g["pers_bonus"] += 1
			g["in_cima"] = true
		"carisma":
			g["pers_bonus"] += 2
		"bindu":
			if S["fase"] == "agenti" and S["stadio"] == "inizio":
				g["puo_passare"] = true
		"veleni":
			if g["mazzo"].is_empty() and not g["scarti"].is_empty():
				g["mazzo"] = g["scarti"]
				g["scarti"] = []
				_mescola(g["mazzo"])
			if not g["mazzo"].is_empty():
				var id: String = g["mazzo"][-1]
				_chiedi(gi, "veleni", "In cima al mazzo: " + Dati.carta(id)["nome"], [{"t": "Pescala", "carta": id}, {"t": "Eliminala", "carta": id}])
		"doppio_gioco":
			var op := []
			for j in _avversari(gi):
				if tc(j) > 0:
					op.append({"t": S["G"][j]["nome"], "j": j})
			if op.is_empty():
				_doppio(gi, -1)
			else:
				_chiedi(gi, "doppio", "Doppio Gioco: chi perde 1 truppa nel Conflitto?", op)
		"ingaggio":
			if S["mentat"] == -1:
				S["mentat"] = gi
				g["agenti"] += 1
				_log("%s prende il Mentat." % g["nome"])
		"protocolli":
			var op := [{"t": "Acquisisci 1 carta di costo 3 o meno", "m": 3}]
			if g["spezia"] >= 2:
				op.append({"t": "Paga 2 spezia: carta di costo 5 o meno in cima al mazzo", "m": 5})
			_chiedi(gi, "protocolli", "Aggirare i Protocolli", op)
		"rifocalizza":
			g["mazzo"] += g["scarti"]
			g["scarti"] = []
			_mescola(g["mazzo"])
		"rinforzi":
			if S["fase"] == "agenti" and S["stadio"] == "compra" and S["turno"] == gi:
				_spingi(gi, [["schiera_g", 3]], ctx)
		"incidente":
			if tc(gi) >= 3:
				_togli_conf(gi, 3, "scorta")
				_spingi(gi, [["pv", 1]], ctx)
		"mentat_premio":
			g["mentat_prossimo"] = true
			_log("%s ottiene il Mentat per il prossimo round." % g["nome"])
		"spareggio":
			g["spareggio"] += 10
		"piani":
			var n := 0
			for fz in Dati.FAZIONI:
				if g["infl"][fz] >= 3:
					n += 1
			if n >= 4:
				_spingi(gi, [["pv", 2]], ctx)
			elif n >= 3:
				_spingi(gi, [["pv", 1]], ctx)
		"ritira_nemico", "elimina_per_combattere", "ritira2_pers", "elimina_rivelata", "miracolo", "comandante_banca", "fede_sud", "futuri", "forze_elite", "shigawire", "forti", "ricambiare", "accordo_ritirata", "guardia_onore", "requisire_produzione", "invito", "legame_tenue", "pozze_sacre", "pieno_risorse", "perdi_conf", "perdi_truppe", "calcolatore", "infl_inseguita", "perspicace", "insidioso", "innaturale", "controllato", "elimina_mano", "astuzia_nav", "nav_elimina", "nav_influenza", "nav_smf", "nav_pers", "nella_mischia", "manovra_fedaykin", "truppa_ferma", "contrabbando_tuek", "tuek_bonus", "ambasciata", "navette_sbarco", "ingegneria_inversa", "ricerca_campo", "due_influenze", "lame":
			_speciale_bl(gi, f, ctx)
		"richiama_agente", "canesedia", "slig", "piter_geniale", "svolta", "feromoni", "ghola", "impostore", "cospirazione_int", "torna_in_mano", "chirurgo", "combatti", "per_umanita", "mapes", "kit_dissezione", "maestro_tl", "ricerca_intrigo", "carisma1", "burattino", "posizionamento", "studiare_melange", "contrattacco", "sacrificio", "raccolta_cellule", "tl_sostituisci", "fine_innesti":
			_speciale_imm(gi, f, ctx)
		"prendi_viaggi", "doppiezza", "imboscata_deserto", "imboscata_ora", "shai_hulud", "assalto", "bashar", "ingegnere", "ritirata", "intrigo_corte", "altro_turno", "coscrizione", "armamenti", "pugno_ferro", "quid_pro_quo", "spinta", "ricatto", "cassa_guerra", "cultura_macchine", "grande_cospirazione", "astuzia", "torrette", "rivale_negoziato", "dividendi", "truppe_rotta":
			_speciale_ix(gi, f, ctx)
		"mercato":
			var mie := _conta_smf(gi)
			var punti := 0
			if mie >= 2:
				punti += 1
			var piu := true
			for j in _avversari(gi):
				if _conta_smf(j) >= mie:
					piu = false
			if piu and mie > 0:
				punti += 1
			if punti > 0:
				_spingi(gi, [["pv", punti]], ctx)

func _conta_smf(gi: int) -> int:
	var g: Dictionary = S["G"][gi]
	if g["tipo"] == "rivale":
		return 2
	if g["tipo"] == "hagal":
		return 0
	var n := 0
	for zona in ["mazzo", "mano", "scarti", "giocate", "rivelate"]:
		n += g[zona].count("spezia_scorrere")
	return n

func _doppio(gi: int, j: int) -> void:
	var g: Dictionary = S["G"][gi]
	if j >= 0:
		_togli_conf(j, 1, "scorta")
	if g["scorta"] > 0:
		g["scorta"] -= 1
		g["conf"] += 1
		_log("%s schiera 1 truppa dalla scorta." % g["nome"])

# ------------------------------------------------------------------ risposte alle scelte
func _risposta(att: Dictionary, i: int) -> void:
	var gi: int = att["per"]
	var g: Dictionary = S["G"][gi]
	var o: Dictionary = att["op"][i]
	var d: Dictionary = att.get("dati", {})
	match att["k"]:
		"kwisatz_da":
			if o["c"] != d["tolto"] and gi in S["caselle"][o["c"]]:
				S["caselle"][o["c"]].erase(gi)
				S["caselle"][d["tolto"]].append(gi)
		"cellule_compra":
			if o.has("k"):
				var tid: String = S["tl_fila"][o["k"]]
				var prezzo: int = DatiImm.TLEILAXU[tid]["tl"]
				g["esemplari"] -= prezzo
				g["scorta"] += prezzo
				S["tl_fila"].remove_at(o["k"])
				if not S["tl_mazzo"].is_empty():
					S["tl_fila"].insert(o["k"], S["tl_mazzo"].pop_back())
				_acquisisci(gi, tid, g["gen"] >= 1 or "spazioporto" in g["tech"])
		"insidioso_a":
			S["G"][o["j"]]["intrighi"].append(d["id"])
			_log("%s dà un Intrigo a %s." % [g["nome"], S["G"][o["j"]]["nome"]])
		"elimina":
			if o.has("id"):
				g[o["zona"]].erase(o["id"])
				_eliminata(gi, o["id"])
		"paga":
			if i == 0:
				_paga(gi, d["costo"])
				_spingi(gi, d["fx"], d["ctx"])
		"oppure":
			_spingi(gi, o["fx"], d["ctx"])
		"scegli2":
			_spingi(gi, o["fx"], d["ctx"])
			if d["resto"] > 0:
				# la seconda scelta viene chiesta subito; il primo effetto resta in coda
				var op: Array = att["op"].duplicate(true)
				op.remove_at(i)
				_chiedi(gi, "scegli2", "Scegli 2 effetti (secondo)", op, {"ctx": d["ctx"], "resto": 0})
		"ritira":
			_togli_conf(gi, o["n"], "guarn")
		"schiera":
			if d.get("lim", false):
				g["dep"] = int(g.get("dep", 0)) + max(0, int(o["n"]) - int(g["recl"]))
			_schiera(gi, o["n"])
		"infl":
			_influenza(gi, o["f"], d["n"])
		"melange":
			g["spezia"] -= o["n"]
			g["solari"] += o["s"]
			_log("%s vende %d spezia per %d solari." % [g["nome"], o["n"], o["s"]])
		"manipola":
			g["helena"] = S["fila"][o["i"]]
			S["fila"].remove_at(o["i"])
			if not S["impero"].is_empty():
				S["fila"].insert(o["i"], S["impero"].pop_back())
		"dipl":
			if o.has("f"):
				g["spezia"] -= 1
				_influenza(gi, o["f"], 1)
		"memoria":
			if o.has("id"):
				g["scarti"].erase(o["id"])
				g["mano"].append(o["id"])
			else:
				_pesca(gi, 1)
		"fedelta":
			if o.has("f"):
				g["spezia"] -= 2
				_influenza(gi, o["f"], -1)
				_spingi(gi, [["infl2", "scelta"]], {})
		"voce":
			S["voce"] = {"c": o["c"], "g": gi}
			_log("La Voce: %s è vietata agli avversari in questo round." % Dati.casella(o["c"])["nome"])
		"spia":
			if i == 0:
				_spingi(gi, [["elimina_se"], ["intrigo", 1]], d["ctx"])
		"richiama":
			S["caselle"][o["c"]].erase(gi)
			g["agenti"] += 1
		"veleni":
			var id: String = g["mazzo"].pop_back()
			if i == 0:
				g["mano"].append(id)
			else:
				_eliminata(gi, id)
		"doppio":
			_doppio(gi, o["j"])
		"protocolli":
			if o["m"] == 5:
				g["spezia"] -= 2
			var op := []
			for k in S["fila"].size():
				if Dati.carta(S["fila"][k])["costo"] <= o["m"]:
					op.append({"t": Dati.carta(S["fila"][k])["nome"], "da": "fila", "i": k, "id": S["fila"][k], "carta": S["fila"][k]})
			var ris2: String = "preparare" if Dati.up else "emissari"
			if S["riserva"].get(ris2, 0) > 0:
				op.append({"t": Dati.carta(ris2)["nome"], "da": "ris", "i": 0, "id": ris2, "carta": ris2})
			if not op.is_empty():
				_chiedi(gi, "protocolli2", "Scegli la carta da acquisire", op, {"cima": o["m"] == 5})
		"protocolli2":
			if o["da"] == "fila":
				S["fila"].remove_at(o["i"])
				if not S["impero"].is_empty():
					S["fila"].insert(o["i"], S["impero"].pop_back())
			else:
				S["riserva"][o["id"]] -= 1
			_acquisisci(gi, o["id"], d["cima"])
		"barone":
			g["barone"].append(o["f"])
		"scarta":
			g["mano"].erase(o["id"])
			g["scarti"].append(o["id"])
			_scartata(gi, o["id"])
			if d["resto"] > 1 and not g["mano"].is_empty():
				_spingi(gi, [["_x", "scarta", d["resto"] - 1]], {})
		"verifica":
			if o["v"] == "carta":
				_spingi(gi, [["_x", "scarta", 1]], {})
			else:
				_togli_conf(gi, 1, "scorta")
		"vittoria":
			if i == 0:
				var k: int = g["intrighi"].find(d["id"])
				if k != -1:
					_gioca_intrigo(gi, k)
		"navette", "ing_inv", "ric_campo", "due_infl", "lame", "kota_inizio", "sard_compra", "sard_abilita", "schiera_sard", "rit_nemico", "elim_comb", "rit2", "miracolo", "elite", "forti", "tenue_c", "insidioso", "innaturale", "controllato", "elim_mano", "nav_scegli", "nav_el", "nav_infl", "nav_smf", "mischia", "fedaykin", "tuek_anello", "disperato":
			_risposta_bl(att, i)
		"ricerca", "paga_es", "piter", "svolta", "feromoni", "chirurgo", "umanita", "mapes", "kit", "maestro_tl", "ricerca_intrigo", "richiama_ag":
			_risposta_imm(att, i)
		_:
			_risposta_ix(att, i)

# ------------------------------------------------------------------ passi del flusso di gioco
func _flusso(gi: int, f: Array, ctx: Dictionary) -> void:
	var g: Dictionary = S["G"][gi]
	match f[1]:
		"kota_inizio":
			var opk := []
			for p in 3:
				if not S["tech_pile"][p].is_empty():
					var id: String = S["tech_pile"][p][S["tech_pile"][p].size() - 1]
					opk.append({"t": "%s (%d spezia)" % [Dati.tech(id)["nome"], Dati.tech(id)["costo"]], "p": p, "tech": id})
			if not opk.is_empty():
				_chiedi(gi, "kota_inizio", "Progetto Segreto: quale tessera tieni da parte?", opk)
		"togli_conf":
			_chiedi(gi, "togli_conf", "Quali unità ritiri dal Conflitto?" if f[2] == "guarn" else "Quali unità perdi nel Conflitto?", f[3], {"dove": f[2]})
		"barone":
			var op := []
			for fz in Dati.FAZIONI:
				if not fz in g["barone"]:
					op.append({"t": Dati.NOME_FAZIONE[fz], "f": fz})
			_chiedi(gi, "barone", "Colpo da maestro: scegli in segreto la %s fazione" % ("prima" if f[2] == 1 else "seconda"), op)
		"cellule_compra":
			if g["tipo"] == "umano":
				var opc := [{"t": "Nessuna carta"}]
				for k in S["tl_fila"].size():
					var tid: String = S["tl_fila"][k]
					if DatiImm.TLEILAXU[tid]["tl"] <= g["esemplari"]:
						opc.append({"t": "%s (%d esemplari)" % [DatiImm.TLEILAXU[tid]["nome"], DatiImm.TLEILAXU[tid]["tl"]], "k": k, "carta": tid})
				if opc.size() > 1:
					_chiedi(gi, "cellule_compra", "Raccolta di Cellule: puoi acquisire una carta Tleilaxu", opc)
		"kwisatz_da":
			var opk := []
			for k in f[2]:
				opk.append({"t": Dati.casella(k)["nome"], "c": k})
			_chiedi(gi, "kwisatz_da", "Kwisatz Haderach: quale Agente hai spostato?", opk, {"tolto": f[2][0]})
		"schiera_se":
			if Dati.casella(ctx["casella"]).get("comb", false) or g["combatti"]:
				g["turno_comb"] = true
				_spingi(gi, [["_x", "schiera"], ["schiera_cor"], ["_x", "schiera_sard"]], ctx)
		"schiera":
			var da_guarn: int = min(2, g["guarn"] - g["recl"])
			var massimo: int = min(g["guarn"], g["recl"] + max(0, da_guarn))
			if massimo > 0:
				_chiedi(gi, "schiera", "Quante truppe schieri nel Conflitto?", _numeri(0, massimo), {"lim": true})
		"fine_azione":
			S["stadio"] = "dopo"
		"scarta":
			if not g["mano"].is_empty():
				var op := []
				var visti := {}
				for id in g["mano"]:
					if not visti.has(id):
						visti[id] = true
						op.append({"t": Dati.carta(id)["nome"], "id": id, "carta": id})
				_chiedi(gi, "scarta", "%s: scarta 1 carta" % g["nome"], op, {"resto": f[2]})
		"verifica":
			if g["tipo"] == "umano":
				var op := []
				if not g["mano"].is_empty():
					op.append({"t": "Scarto 1 carta", "v": "carta"})
				if tc(gi) > 0:
					op.append({"t": "Perdo 1 truppa schierata", "v": "truppa"})
				if op.size() == 1:
					_risposta({"per": gi, "k": "verifica", "op": op, "dati": {}}, 0)
				elif op.size() > 1:
					_chiedi(gi, "verifica", "Verifica di Umanità: %s sceglie" % g["nome"], op)
			elif tc(gi) > 0:
				_togli_conf(gi, 1, "scorta")
		"rivale_spende":
			_rivale_spende(gi)
		"rivale_fine":
			if g["agenti"] <= 0 and g["tipo"] == "rivale":
				if "deposito_addestramento" in g["tech"]:
					g["spade"] += 2
				if "baia_consegna" in g["tech"]:
					g["solari"] += 2
			_passa_turno()
		"vittoria":
			for id in g["intrighi"]:
				if Dati.intrigo(id)["tipo"] == "V":
					var d: Dictionary = Dati.intrigo(id)
					_chiedi(gi, "vittoria", "Hai vinto il Conflitto: giocare %s?" % d["nome"], [{"t": "Sì, la gioco", "intrigo": id}, {"t": "No"}], {"id": id})
					S["coda"].push_front({"g": gi, "fx": [["_x", "vittoria_altre", id]], "ctx": {}})
					return
		"vittoria_altre":
			for id in g["intrighi"]:
				if Dati.intrigo(id)["tipo"] == "V" and id != f[2]:
					_chiedi(gi, "vittoria", "Hai vinto il Conflitto: giocare %s?" % Dati.intrigo(id)["nome"], [{"t": "Sì, la gioco", "intrigo": id}, {"t": "No"}], {"id": id})
					return
		"dopo_conflitto":
			_corazzate_dopo(gi)
		"dopo_conflitto2":
			for j in S["G"].size():
				var cellule: bool = S["G"][j]["raccolta_cellule"] and S["G"][j]["conf"] >= 3
				S["G"][j]["raccolta_cellule"] = false
				if cellule:
					_spingi(j, [["esemplare", 2], ["_x", "cellule_compra"]], {})
				S["G"][j]["scorta"] += S["G"][j]["conf"]
				S["G"][j]["conf"] = 0
				S["G"][j]["chani_prec"] = 0
				S["G"][j]["spade"] = 0
				if S["G"][j]["tipo"] == "umano":
					S["G"][j]["sard_scorta"] += S["G"][j]["sard_conf"]
				S["G"][j]["sard_conf"] = 0
				S["G"][j]["duncan_conf"] = 0
				if S["G"][j]["tipo"] == "rivale":
					_rivale_spende(j)
			S["cstadio"] = "fine"
		"nuovo_round":
			_nuovo_round()
		"vinto", "dopo_rivela", "hundro", "ilesa_metti":
			_flusso_ix(gi, f, ctx)
		"sardaukar", "schiera_sard", "nav_scegli", "dopo_rivela_bl":
			_flusso_bl(gi, f, ctx)
		"fine_partita":
			_fine_partita()
		"chiudi":
			S["fine"] = true
			var cl := classifica()
			_log("Fine della partita. Vince %s con %d Punti Vittoria." % [S["G"][cl[0]]["nome"], S["G"][cl[0]]["pv"]])

# ------------------------------------------------------------------ Rivali della Casa di Hagal
func _pesca_hagal() -> int:
	var i := -1
	for k in 50:
		if S["hagal"].is_empty():
			S["hagal"] = S["scarti_hagal"]
			S["scarti_hagal"] = []
			_mescola(S["hagal"])
		i = S["hagal"].pop_back()
		if Dati.hagal(i)["c"] != "rimescola":
			break
		# Rimescola: tutte le carte tornano nel mazzo, poi se ne rivela un'altra
		S["hagal"] += S["scarti_hagal"]
		S["hagal"].append(i)
		S["scarti_hagal"] = []
		_mescola(S["hagal"])
		_log("Casa di Hagal: si rimescola il mazzo.")
	S["scarti_hagal"].append(i)
	S["ultima_hagal"] = i
	return i

func _turno_rivale(gi: int) -> void:
	var g: Dictionary = S["G"][gi]
	if g["agenti"] <= 0:
		_passa_turno()
		return
	for tentativo in 80:
		var i := _pesca_hagal()
		var h: Dictionary = Dati.hagal(i)
		var c: String = h["c"]
		var hfx: Array = h["fx"]
		if c == "spedizioni" and g["infl"]["gilda"] < 2:
			if not h.has("alt"):
				continue
			c = h["alt"]
			hfx = h["alt_fx"]
		if c == "cantiere" and g["cor_scorta"] <= 0:
			continue
		if c == "tuek" and (not S["tuek"] or S["bonus"].get("tuek", 0) <= 0):
			continue
		if c == "tech":
			if g["maestro"]:
				_rivale_tech_bl(gi)
			continue
		if c == "raccolta":
			c = ""
			var meglio := -1
			for k in ["bacino", "hagga", "distesa"]:
				if not S["caselle"][k].is_empty() or S["bonus"][k] <= 0:
					continue
				var valore: int = S["bonus"][k] * 100 + Dati.casella(k)["creatore"]
				if valore > meglio:
					meglio = valore
					c = k
			if c == "":
				continue
		if not S["caselle"][c].is_empty():
			continue
		if S["voce"].get("c", "") == c and S["voce"].get("g", -1) != gi:
			continue
		g["agenti"] -= 1
		S["caselle"][c].append(gi)
		var d: Dictionary = Dati.casella(c)
		_log("%s invia un Agente a %s." % [g["nome"], d["nome"]])
		_bonus_controllo(c)
		var comb: bool = d.get("comb", false)
		if c in S["sard_caselle"]:
			if g["tipo"] == "hagal":
				S["sard_caselle"].erase(c)
				_log("La Casa di Hagal rimuove il Comandante Sardaukar da %s." % d["nome"])
			elif g["maestro"] and g["solari"] >= costo_comandante(gi):
				g["solari"] -= costo_comandante(gi)
				S["sard_caselle"].erase(c)
				g["sard_guarn"] += 1
				_log("%s paga %d solari per il Comandante Sardaukar." % [g["nome"], costo_comandante(gi)])
		# difficoltà Esperto: nei Conflitti I e II non schiera se è già in vantaggio di 2 o più truppe
		var schiera := comb
		if comb and S["esperto"] and g["tipo"] == "rivale" and Dati.conflitto(S["conflitto"])["liv"] < 3:
			var altri := 0
			for j in _avversari(gi):
				altri = max(altri, S["G"][j]["conf"])
			if g["conf"] >= altri + 2:
				schiera = false
		if h["c"] == "raccolta":
			var n: int = Dati.casella(c)["creatore"] + S["bonus"][c]
			S["bonus"][c] = 0
			if g["tipo"] == "rivale":
				g["spezia"] += n
				_log("%s raccoglie %d spezia." % [g["nome"], n])
		var fx: Array = hfx.duplicate(true)
		fx.append(["_x", "rivale_spende"])
		fx.append(["_x", "rivale_fine"])
		_spingi(gi, fx, {"comb_rivale": schiera, "casella": c})
		if schiera:
			g["cor_conf"] += g["cor_guarn"]
			g["cor_guarn"] = 0
			g["sard_conf"] += g["sard_guarn"]
			g["sard_guarn"] = 0
			var n: int = min(2, g["guarn"])
			g["guarn"] -= n
			g["conf"] += n
			if n > 0:
				_log("%s schiera %d truppe dalla guarnigione." % [g["nome"], n])
		return
	g["agenti"] = 0
	_passa_turno()

func _anello_rivale(gi: int) -> void:
	var g: Dictionary = S["G"][gi]
	if g["tipo"] != "rivale":
		return
	_log("%s usa l'Anello con Sigillo: %s." % [g["nome"], Dati.leader(g["leader"])["an"]])
	match g["leader"]:
		"memnon":
			g["spezia"] += 1
		"ariana":
			g["acqua"] += 1
		"ilban":
			g["solari"] += 1
		"piter_bl":
			_spingi(gi, [["truppe", 1]], {})
		"tuek":
			var meglio := ""
			for k in ["bacino", "hagga", "distesa"]:
				if S["bonus"][k] > 0 and (meglio == "" or S["bonus"][k] > S["bonus"][meglio]):
					meglio = k
			if meglio != "":
				S["bonus"][meglio] -= 1
				g["spezia"] += 1
		"rabban":
			_spingi(gi, [["truppe", 2 if ha_alleanza(gi) else 1]], {"comb_rivale": true})
		"barone":
			if g["solari"] >= 1:
				g["solari"] -= 1
				_intrigo(gi, 1)
		"leto":
			if g["spezia"] >= 1:
				var scelta := ""
				for fz in Dati.FAZIONI:
					for j in _avversari(gi):
						if S["G"][j]["infl"][fz] > g["infl"][fz]:
							if scelta == "" or g["infl"][fz] < g["infl"][scelta]:
								scelta = fz
							break
				if scelta != "":
					g["spezia"] -= 1
					_influenza(gi, scelta, 1)

func _rivale_spende(gi: int) -> void:
	var g: Dictionary = S["G"][gi]
	if g["tipo"] != "rivale":
		return
	while g["intrighi"].size() >= 3:
		for k in 3:
			S["scarti_intrighi"].append(g["intrighi"].pop_back())
		_pv(gi, 1)
		_log("%s spende 3 Intrighi: 1 Punto Vittoria." % g["nome"])
	for r in [["acqua", 3], ["solari", 7], ["spezia", 7]]:
		# con Ix i Rivali tengono la spezia per la Tecnologia, tranne nei Conflitti III
		if r[0] == "spezia" and (S["ix"] or (S["blt"] and g["maestro"])) and Dati.conflitto(S["conflitto"]).get("liv", 3) < 3:
			continue
		while g[r[0]] >= r[1]:
			g[r[0]] -= r[1]
			_pv(gi, 1)
			_log("%s spende %d %s: 1 Punto Vittoria." % [g["nome"], r[1], r[0]])

# ------------------------------------------------------------------ Combattimento
func forza(gi: int) -> int:
	var g: Dictionary = S["G"][gi]
	if _unita_nel_conflitto(gi) <= 0:
		return 0
	var f: int = g["conf"] * 2 + g["cor_conf"] * (4 if g["leader"] == "rhombur" else 3) + g["spade"] + g["duncan_conf"]
	# Comandanti Sardaukar: forza 2 (4 quelli dei Rivali) più le Abilità di combattimento
	f += g["sard_conf"] * (2 if g["tipo"] == "umano" else 4)
	if g["sard_conf"] > 0:
		if "leale" in g["abilita"] and g["infl"]["imp"] >= 3:
			f += 2
		if "scaltro" in g["abilita"]:
			for c in Dati.ordine_caselle():
				if Dati.casella(c)["ic"] == "land" and gi in S["caselle"][c]:
					f += 2
					break
	return f

func _inizio_combattimento() -> void:
	S["fase"] = "combattimento"
	S["cstadio"] = "intrighi"
	S["c_intrighi"] = []
	_log("Combattimento: %s." % Dati.conflitto(S["conflitto"])["nome"])
	var n: int = S["G"].size()
	S["cgiro"] = []
	for k in n:
		var j: int = (S["primo"] + k) % n
		var g: Dictionary = S["G"][j]
		if g["tipo"] == "umano":
			S["cgiro"].append(j)
		elif _unita_nel_conflitto(j) > 0:
			var i := _pesca_hagal()
			g["spade"] += Dati.hagal(i)["spade"]
			_log("%s rivela una carta Casa di Hagal: %d spade." % [g["nome"], Dati.hagal(i)["spade"]])
	S["ci"] = 0
	S["cpass"] = 0

func _risolvi_conflitto() -> void:
	var n: int = S["G"].size()
	var ordine := []
	for j in n:
		if forza(j) > 0:
			ordine.append(j)
	ordine.sort_custom(func(a, b): return forza(a) > forza(b))
	var gruppi := []
	for j in ordine:
		if not gruppi.is_empty() and forza(gruppi[-1][0]) == forza(j):
			gruppi[-1].append(j)
		else:
			gruppi.append([j])
	var prem: Array = Dati.conflitto(S["conflitto"])["prem"]
	var quattro: bool = n == 4
	var assegna := []   # [giocatore, posto (0-2)]
	if gruppi.size() > 0:
		if gruppi[0].size() == 1:
			assegna.append([gruppi[0][0], 0])
			if gruppi.size() > 1:
				if gruppi[1].size() == 1:
					assegna.append([gruppi[1][0], 1])
					if quattro and gruppi.size() > 2 and gruppi[2].size() == 1:
						assegna.append([gruppi[2][0], 2])
				else:
					for j in gruppi[1]:
						assegna.append([j, 2])
		else:
			for j in gruppi[0]:
				assegna.append([j, 1])
			if quattro and gruppi.size() > 1 and gruppi[1].size() == 1:
				assegna.append([gruppi[1][0], 2])
	S["esito"] = []
	for j in n:
		S["esito"].append({"g": j, "forza": forza(j), "posto": -1})
	S["cstadio"] = "premi"
	var cornici := []
	for a in assegna:
		var j: int = a[0]
		S["esito"][j]["posto"] = a[1]
		_log("%s: %d° posto nel Conflitto (forza %d)." % [S["G"][j]["nome"], a[1] + 1, forza(j)])
		if S["G"][j]["tipo"] == "hagal":
			# la Casa di Hagal non riscuote ricompense, ma toglie il controllo se vince
			var luogo: String = Dati.conflitto(S["conflitto"]).get("luogo", "")
			if a[1] == 0 and luogo != "":
				S["controllo"][luogo] = -1
			continue
		var fx: Array = prem[a[1]].duplicate(true)
		if a[1] == 0:
			fx.append(["_x", "vinto"])
		if a[1] == 0 and S["G"][j]["tipo"] == "umano":
			fx.append(["_x", "vittoria"])
		cornici.append({"g": j, "fx": fx, "ctx": {"premio": true}})
	if assegna.is_empty():
		_log("Nessuno combatte: nessuna ricompensa.")
	cornici.append({"g": 0, "fx": [["_x", "dopo_conflitto"]], "ctx": {}})
	for c in cornici:
		S["coda"].push_back(c)

# ------------------------------------------------------------------ fine del round
func _fine_round() -> void:
	# Creatori: 1 spezia sulle caselle del deserto senza Agenti
	for c in ["bacino", "hagga", "distesa"]:
		if S["caselle"][c].is_empty():
			S["bonus"][c] += 1
	if S["tuek"] and S["caselle"]["tuek"].is_empty():
		S["bonus"]["tuek"] += 1
	# Ripristino
	# cronaca per il riepilogo finale: i Punti Vittoria di tutti alla fine di ogni round
	if not S.has("storia"):
		S["storia"] = []
	var punti := []
	for g in S["G"]:
		punti.append(g["pv"])
	S["storia"].append({"round": S["round"], "pv": punti, "conflitto": Dati.conflitto(S["conflitto"]).get("nome", "") if str(S["conflitto"]) != "" else ""})
	var finita: bool = S["conflitti"].is_empty()
	for g in S["G"]:
		if g["pv"] >= int(S.get("traguardo", 10)):
			finita = true
	if finita:
		S["coda"].append({"g": 0, "fx": [["_x", "fine_partita"]], "ctx": {}})
		S["cstadio"] = "chiuso"
		S["fase"] = "fine"
		return
	S["mentat"] = -1
	for c in S["caselle"]:
		S["caselle"][c] = []
	var n: int = S["G"].size()
	var ih := _indice_hagal()
	for k in range(1, n + 1):
		var j: int = (S["primo"] + k) % n
		if j != ih:
			S["primo"] = j
			break
	S["coda"].append({"g": 0, "fx": [["_x", "nuovo_round"]], "ctx": {}})
	S["fase"] = "agenti"
	S["cstadio"] = ""

func _nuovo_round() -> void:
	S["round"] += 1
	S["fase"] = "agenti"
	S["stadio"] = "inizio"
	S["voce"] = {}
	S["esito"] = []
	S["conflitto"] = S["conflitti"].pop_front()
	var cf: Dictionary = Dati.conflitto(S["conflitto"])
	_log("Round %d. Conflitto: %s." % [S["round"], cf["nome"]])
	for gi in S["G"].size():
		var g: Dictionary = S["G"][gi]
		g["rivelato"] = false
		g["pers"] = 0
		g["pers_bonus"] = 0
		g["spade"] = 0
		g["emissario"] = false
		g["infiltra"] = false
		g["puo_passare"] = false
		g["agenti"] = (3 if g["tipo"] == "hagal" else 2) + (1 if g["maestro"] else 0)
		if g["mentat_prossimo"]:
			g["mentat_prossimo"] = false
			g["agenti"] += 1
			S["mentat"] = gi
		g["tech_girate"] = []
		g["shigawire"] = false
		g["invito"] = false
		g["risorse"] = false
		g["sard_turno"] = false
		if g["leader"] == "piter_bl" and g["tipo"] == "umano" and not g["contorti"].is_empty():
			g["intrighi"].append(g["contorti"].pop_back())
		g["spinta"] = false
		g["turno_extra"] = false
		if g["tipo"] == "umano":
			if str(g.get("ilesa", "")) != "":
				g["scarti"].append(g["ilesa"])
			g["ilesa"] = ""
			g["ilesa_torna"] = ""
			g["ilesa_turni"] = 0
			_pesca(gi, 5 - g["mano"].size())
			if "motore_holtzman" in g["tech"]:
				_pesca(gi, 1)
			if g["leader"] == "ilesa":
				S["coda"].append({"g": gi, "fx": [["_x", "ilesa_metti"]], "ctx": {}})
		if "flotta_navette" in g["tech"] and g["tipo"] != "hagal":
			g["solari"] += 2
	# i Maestri di Scherma dei Rivali
	if S["modo"] == "solitario" and S["round"] == S["maestri_al_round"]:
		for g in S["G"]:
			if g["tipo"] == "rivale" and not g["maestro"]:
				g["maestro"] = true
				g["agenti"] += 1
		_log("I Rivali ottengono il loro Maestro di Scherma: terzo Agente.")
	# bonus difensivo di chi controlla la casella contesa
	var luogo: String = cf.get("luogo", "")
	if luogo != "" and controllore(luogo) != -1:
		var p: Dictionary = S["G"][controllore(luogo)]
		if p["scorta"] > 0:
			p["scorta"] -= 1
			p["conf"] += 1
			_log("%s difende %s: 1 truppa nel Conflitto." % [p["nome"], Dati.casella(luogo)["nome"]])
	S["turno"] = S["primo"]
	S["ultimo_agente"] = false

func _fine_partita() -> void:
	# carte Intrigo di Fine partita
	for gi in umani():
		var g: Dictionary = S["G"][gi]
		for id in g["intrighi"].duplicate():
			var d: Dictionary = Dati.intrigo(id)
			if "F" in d["tipo"]:
				g["intrighi"].erase(id)
				_log("%s rivela %s." % [g["nome"], d["nome"]])
				_spingi(gi, d["fine"], {})
	if S["ix"]:
		_fine_ix()
	# "chiudi" arriva dopo gli effetti di fine partita
	S["coda"].append({"g": 0, "fx": [["_x", "chiudi"]], "ctx": {}})

func classifica() -> Array:
	var l := []
	for gi in S["G"].size():
		if S["G"][gi]["tipo"] != "hagal":
			l.append(gi)
	l.sort_custom(func(a, b):
		var x: Dictionary = S["G"][a]
		var y: Dictionary = S["G"][b]
		if x["pv"] != y["pv"]: return x["pv"] > y["pv"]
		if ("chaumurky" in x["tech"]) != ("chaumurky" in y["tech"]): return "chaumurky" in x["tech"]
		if x["spezia"] + x["spareggio"] != y["spezia"] + y["spareggio"]: return x["spezia"] + x["spareggio"] > y["spezia"] + y["spareggio"]
		if x["solari"] != y["solari"]: return x["solari"] > y["solari"]
		if x["acqua"] != y["acqua"]: return x["acqua"] > y["acqua"]
		return x["guarn"] > y["guarn"])
	return l

# ================================================================== Ascesa di Ix
func id_speciale(id: String) -> String:
	return id

## Ritira n unità dal Conflitto: prima le truppe, poi i Comandanti Sardaukar, poi le corazzate
func _ritira_unita(gi: int, n: int) -> void:
	_togli_conf(gi, n, "guarn", true)

func _unita_nel_conflitto(gi: int) -> int:
	var g: Dictionary = S["G"][gi]
	return g["conf"] + g["cor_conf"] + g["sard_conf"] + (1 if g["duncan_conf"] > 0 else 0)

## Tessere Tecnologia che il giocatore può usare adesso
func tech_usabili(gi: int) -> Array:
	var l := []
	var g: Dictionary = S["G"][gi]
	if not (S["ix"] or S["blt"]) or g["tipo"] != "umano" or S["fase"] != "agenti":
		return l
	for id in g["tech"]:
		var d: Dictionary = Dati.tech(id)
		if d.get("per_turno", false):
			if not id in g["tech_girate"] and S["turno"] == gi and S["stadio"] == "inizio" and not g["intrighi"].is_empty() and not g["combatti"]:
				l.append(id)
			continue
		if d.get("gira", false) and not id in g["tech_girate"]:
			if d.has("costo_uso") and not _puo_pagare(gi, d["costo_uso"]):
				continue
			if d["uso"][0][0] == "scarta_per" and g["mano"].size() < d["uso"][0][1]:
				continue
			if id in ["droni", "ammiraglia"] and g["scorta"] <= 0:
				continue
			l.append(id)
		elif d.has("uso_elimina") and _puo_pagare(gi, d["uso_elimina"]):
			if id == "spie_soniche" and g["intrighi"].is_empty():
				continue
			l.append(id)
	return l

func _usa_tech(gi: int, id: String) -> void:
	var g: Dictionary = S["G"][gi]
	var d: Dictionary = Dati.tech(id)
	_log("%s usa la tessera %s." % [g["nome"], d["nome"]])
	if d.get("per_turno", false):
		# vale per questo turno: si segna tra le girate e torna libera al turno successivo
		g["tech_girate"].append(id)
		g["tech_turno"] = g.get("tech_turno", []) + [id]
		_spingi(gi, d["uso"], {"turno": true})
		return
	if d.get("gira", false):
		g["tech_girate"].append(id)
		_spingi(gi, d["uso"], {"turno": true})
		return
	_paga(gi, d["uso_elimina"])
	g["tech"].erase(id)
	if id == "satelliti_spia":
		_spingi(gi, [["pv", 1]], {})
	elif id == "spie_soniche":
		_spie_soniche(gi, 0)

## Spie Soniche: si sceglie quali Intrighi mettere in fondo al mazzo, poi se ne pescano altrettanti
func _spie_soniche(gi: int, messi: int) -> void:
	var g: Dictionary = S["G"][gi]
	var op := [{"t": "Basta così" if messi > 0 else "Nessuno"}]
	for k in g["intrighi"].size():
		op.append({"t": "In fondo: " + Dati.intrigo(g["intrighi"][k])["nome"], "i": k, "intrigo": g["intrighi"][k]})
	if op.size() > 1:
		_chiedi(gi, "spie_soniche", "Spie Soniche: quali Intrighi metti in fondo al mazzo? (finora %d)" % messi, op, {"n": messi})
	elif messi > 0:
		_intrigo(gi, messi)

func _costo_tech(gi: int, pila: int, sconto: int, in_solari: bool) -> Dictionary:
	var g: Dictionary = S["G"][gi]
	var id: String
	if pila == -1:
		# Progetto Segreto di Kota Odax: la tessera coperta costa 1 spezia in meno
		if g["leader"] != "kota" or str(S["kota_tech"]) == "":
			return {}
		id = S["kota_tech"]
		sconto += 1
	elif S["tech_pile"][pila].is_empty():
		return {}
	else:
		id = S["tech_pile"][pila][0]
	var pieno: int = max(0, Dati.tech(id)["costo"] - sconto)
	var neg: int = min(g["negoziatori"], pieno)
	var paga: int = pieno - neg
	var ris := "spezia"
	if g["spezia"] < paga:
		if in_solari and g["solari"] >= paga:
			ris = "solari"
		else:
			return {}
	return {"id": id, "paga": paga, "neg": neg, "ris": ris, "pila": pila}

func _compra_tech(gi: int, k: Dictionary) -> void:
	var g: Dictionary = S["G"][gi]
	g["negoziatori"] -= k["neg"]
	g["scorta"] += k["neg"]
	g[k["ris"]] -= k["paga"]
	if k["pila"] == -1:
		S["kota_tech"] = ""
	else:
		S["tech_pile"][k["pila"]].pop_front()
	g["tech"].append(k["id"])
	_log("%s acquisisce la tessera %s per %d %s." % [g["nome"], Dati.tech(k["id"])["nome"], k["paga"], k["ris"]])
	var acq: Array = Dati.tech(k["id"]).get("acq", [])
	if g["tipo"] != "umano":
		# i Rivali: Servoricevitori usano l'abilità dell'Anello del Rivale, Caveau Genetico dà un Intrigo
		if k["id"] == "servoricevitori":
			acq = [["anello"]]
		elif k["id"] == "caveau_genetico":
			acq = [["intrigo", 1]]
		elif k["id"] == "matrice_planetaria":
			acq = []
	_spingi(gi, acq, {})

## Carta Hagal Acquisire Tecnologia: senza tessere col contrassegno visibili se ne scarta una dalla pila più alta
func _rivale_tech_bl(gi: int) -> void:
	for giro in 6:
		var visibile := false
		for p in 3:
			if not S["tech_pile"][p].is_empty() and Dati.tech_rivale(S["tech_pile"][p][0]):
				visibile = true
		if visibile:
			break
		var alta := -1
		for p in 3:
			if not S["tech_pile"][p].is_empty() and (alta == -1 or S["tech_pile"][p].size() > S["tech_pile"][alta].size()):
				alta = p
		if alta == -1:
			return
		_log("Nessuna tessera per i Rivali: %s viene scartata." % Dati.tech(S["tech_pile"][alta][0])["nome"])
		S["tech_pile"][alta].pop_front()
	_rivale_tech(gi, 1)

func _rivale_tech(gi: int, sconto: int) -> bool:
	var meglio := {}
	for p in 3:
		var k := _costo_tech(gi, p, sconto, false)
		# i Rivali acquisiscono solo le tessere con il loro contrassegno nell'angolo
		if not k.is_empty() and not Dati.tech_rivale(k["id"]):
			continue
		if not k.is_empty() and (meglio.is_empty() or Dati.tech(k["id"])["costo"] > Dati.tech(meglio["id"])["costo"]):
			meglio = k
	if meglio.is_empty():
		return false
	_compra_tech(gi, meglio)
	return true

func _esegui_ix(gi: int, f: Array, ctx: Dictionary) -> void:
	var g: Dictionary = S["G"][gi]
	var umano: bool = g["tipo"] == "umano"
	if not S["ix"] and not (f[0] == "tech" and S["blt"]) and f[0] != "elimina_in_gioco" and f[0] != "elimina_per" and f[0] != "scarta_per" and f[0] != "schiera_cor":
		return
	match f[0]:
		"mercantile":
			if g["tipo"] == "hagal":
				return
			if not umano:
				if g["mercantile"] < 2:
					g["mercantile"] += 1
					_log("%s avanza il Mercantile." % g["nome"])
				else:
					g["mercantile"] = 0
					g["solari"] += 5
					for j in _avversari(gi):
						if S["G"][j]["tipo"] != "hagal":
							S["G"][j]["solari"] += 1
					_log("%s richiama il Mercantile: dividendi, 2 truppe e 1 influenza." % g["nome"])
					_spingi(gi, [["truppe", 2], ["infl", "scelta"]], ctx)
				return
			var op := []
			if g["mercantile"] < 3:
				op.append({"t": "Avanza il Mercantile al livello %d" % (g["mercantile"] + 1), "v": "avanza"})
			if g["mercantile"] > 0:
				op.append({"t": "Richiama il Mercantile e riscuoti le ricompense fino al livello %d" % g["mercantile"], "v": "richiama"})
			_chiedi(gi, "mercantile", "Mercantile sulla Rotta commerciale", op, {"ctx": ctx})
		"tech":
			var sconto: int = f[1]
			if g["tipo"] == "rivale":
				_rivale_tech(gi, sconto)
				return
			if not umano:
				return
			var op := [{"t": "Non acquisto"}]
			for p in [0, 1, 2, -1]:
				var k := _costo_tech(gi, p, sconto, f.size() > 2)
				if not k.is_empty():
					var t := "%s: %d %s" % [Dati.tech(k["id"])["nome"], k["paga"], k["ris"]]
					if k["neg"] > 0:
						t += " e %d Negoziatori" % k["neg"]
					op.append({"t": t, "k": k, "tech": k["id"]})
			if op.size() > 1:
				_chiedi(gi, "tech", "Acquisire una tessera Tecnologia?", op)
		"negoziatore":
			if g["scorta"] > 0:
				g["scorta"] -= 1
				g["negoziatori"] += 1
				_log("%s invia un Negoziatore su Ix." % g["nome"])
		"corazzata":
			if g["cor_scorta"] > 0:
				g["cor_scorta"] -= 1
				if not umano and ctx.get("comb_rivale", false):
					g["cor_conf"] += 1
				else:
					g["cor_guarn"] += 1
					g["cor_recl"] = int(g.get("cor_recl", 0)) + 1
				_log("%s commissiona una corazzata." % g["nome"])
		"scarta_per":
			if umano and g["mano"].size() >= f[1]:
				_chiedi_scarto(gi, f[1], f[2], ctx, true)
		"schiera_cor":
			# le unità della guarnigione schierabili in un turno sono 2 in tutto (truppe, corazzate, Comandanti)
			var mc: int = min(int(g["cor_guarn"]), int(g.get("cor_recl", 0)) + max(0, 2 - int(g.get("dep", 0))))
			if umano and mc > 0:
				_chiedi(gi, "schiera_cor", "Quante corazzate schieri nel Conflitto?", _numeri(0, mc))
		"elimina_in_gioco", "elimina_per":
			if not umano:
				return
			var op := [{"t": "Nessuna carta"}]
			var zone := ["giocate", "rivelate"] if f[0] == "elimina_in_gioco" else ["mano", "scarti", "giocate"]
			for zona in zone:
				var visti := {}
				for id in g[zona]:
					if not visti.has(id):
						visti[id] = true
						op.append({"t": Dati.carta(id)["nome"], "zona": zona, "id": id, "carta": id})
			if op.size() > 1:
				_chiedi(gi, "elimina_per", "Elimina 1 carta" + (" in gioco" if f[0] == "elimina_in_gioco" else ""), op, {"fx": f[1] if f.size() > 1 else [], "ctx": ctx})

func _chiedi_scarto(gi: int, resta: int, fx: Array, ctx: Dictionary, facoltativo: bool) -> void:
	var g: Dictionary = S["G"][gi]
	var op := []
	if facoltativo:
		op.append({"t": "Non scarto"})
	var visti := {}
	for id in g["mano"]:
		if not visti.has(id):
			visti[id] = true
			op.append({"t": Dati.carta(id)["nome"], "id": id, "carta": id})
	_chiedi(gi, "scarta_per", "Scarta %d carte per ottenere: %s" % [resta, testo_fx(fx)] if resta > 1 else "Scarta 1 carta per ottenere: %s" % testo_fx(fx), op, {"resta": resta, "fx": fx, "ctx": ctx})

func _risposta_ix(att: Dictionary, i: int) -> void:
	var gi: int = att["per"]
	var g: Dictionary = S["G"][gi]
	var o: Dictionary = att["op"][i]
	var d: Dictionary = att.get("dati", {})
	match att["k"]:
		"togli_conf":
			_applica_togli(gi, o["combo"], d["dove"])
		"spie_soniche":
			if o.has("i"):
				S["intrighi"].push_front(g["intrighi"][o["i"]])
				g["intrighi"].remove_at(o["i"])
				_spie_soniche(gi, d["n"] + 1)
			elif d["n"] > 0:
				_intrigo(gi, d["n"])
		"ilesa_metti":
			g["mano"].erase(o["id"])
			g["ilesa"] = o["id"]
			_log("%s mette da parte una carta." % g["nome"])
		"doppiezza1":
			if o.has("f"):
				_influenza(gi, o["f"], -1)
				var opd := []
				for fz in g["fiuta"]:
					opd.append({"t": Dati.NOME_FAZIONE[fz], "f": fz})
				if opd.size() == 1:
					_influenza(gi, opd[0]["f"], 1)
				elif opd.size() > 1:
					_chiedi(gi, "infl", "Doppiezza: scegli la fazione con il Fiutaveleni", opd, {"n": 1})
		"mercantile":
			if o["v"] == "avanza":
				g["mercantile"] += 1
				_log("%s avanza il Mercantile al livello %d." % [g["nome"], g["mercantile"]])
			else:
				var liv: int = g["mercantile"]
				g["mercantile"] = 0
				_log("%s richiama il Mercantile dal livello %d." % [g["nome"], liv])
				var fx := [["oppure", [["sp", "dividendi"]], [["spezia", 2]]]]
				if liv >= 2:
					fx += [["sp", "truppe_rotta"], ["infl", "scelta"]]
				if liv >= 3:
					fx.append(["tech", 2])
				_spingi(gi, fx, d["ctx"])
		"tech":
			if o.has("k"):
				_compra_tech(gi, o["k"])
		"scarta_per":
			if o.has("id"):
				g["mano"].erase(o["id"])
				g["scarti"].append(o["id"])
				if d["resta"] > 1:
					_chiedi_scarto(gi, d["resta"] - 1, d["fx"], d["ctx"], false)
					S["coda"].push_front({"g": gi, "fx": [["_scarico", o["id"]]], "ctx": {}})
				else:
					_spingi(gi, d["fx"], d["ctx"])
					_scartata(gi, o["id"])
		"schiera_cor":
			g["dep"] = int(g.get("dep", 0)) + max(0, int(o["n"]) - int(g.get("cor_recl", 0)))
			g["cor_guarn"] -= o["n"]
			g["cor_conf"] += o["n"]
			g["schierate"] += o["n"]
			if o["n"] > 0:
				_log("%s schiera %d corazzate nel Conflitto." % [g["nome"], o["n"]])
		"elimina_per":
			if o.has("id"):
				g[o["zona"]].erase(o["id"])
				_spingi(gi, d["fx"], d["ctx"])
				_eliminata(gi, o["id"])
		"cor_luogo":
			g["cor_conf"] -= 1
			if o.has("c"):
				S["cor_luogo"][o["c"]] = gi
				S["cor_round"][o["c"]] = S["round"]
				_log("La corazzata di %s controlla %s fino al prossimo Combattimento." % [g["nome"], Dati.casella(o["c"])["nome"]])
			else:
				g["cor_scorta"] += 1
				_spingi(gi, [["pv", 1]], {})
			g["cor_guarn"] += g["cor_conf"]
			g["cor_conf"] = 0
		"ritirata":
			if i == 0:
				_ritira_unita(gi, 3)
				_spingi(gi, [["infl", "scelta"]], {})
		"ingegnere":
			if i == 0:
				g["rivelate"].erase("ingegnere")
				_spingi(gi, [["pv", 1]], {})
				_eliminata(gi, "ingegnere")
		"intrigo_corte":
			if o.has("i"):
				S["intrighi"].push_front(g["intrighi"][o["i"]])
				g["intrighi"].remove_at(o["i"])
				_intrigo(gi, 1)
		"ricatto":
			_influenza(gi, o["f"], -1)
			g["spade"] += 5
		"astuzia1":
			_influenza(gi, o["f"], -1)
			var op := []
			for fz in Dati.FAZIONI:
				if fz != o["f"]:
					op.append({"t": Dati.NOME_FAZIONE[fz], "f": fz})
			_chiedi(gi, "infl", "Astuzia: dove ottieni 1 influenza?", op, {"n": 1})
		"imboscata":
			if o.has("j"):
				var a: Dictionary = S["G"][o["j"]]
				_ritira_unita(o["j"], 1)
				_log("%s deve ritirare un'unità." % a["nome"])
				if d["resta"] > 1:
					_imboscata(gi, d["resta"] - 1)
		"hundro":
			var tenuta: String = S["intrighi"][S["intrighi"].size() - 1 - o["i"]]
			S["intrighi"].erase(tenuta)
			g["intrighi"].append(tenuta)

func _imboscata(gi: int, resta: int) -> void:
	var op := [{"t": "Basta così"}]
	for j in _avversari(gi):
		if _unita_nel_conflitto(j) > 0:
			op.append({"t": "%s ritira un'unità" % S["G"][j]["nome"], "j": j})
	if op.size() > 1:
		_chiedi(gi, "imboscata", "Imboscata nel Deserto: puoi far ritirare ancora %d unità nemiche" % resta, op, {"resta": resta})

func _flusso_ix(gi: int, f: Array, ctx: Dictionary) -> void:
	var g: Dictionary = S["G"][gi]
	match f[1]:
		"ilesa_metti":
			if not g["mano"].is_empty():
				var opi := []
				var gia := {}
				for cid in g["mano"]:
					if not gia.has(cid):
						gia[cid] = true
						opi.append({"t": Dati.carta(cid)["nome"], "id": cid, "carta": cid})
				_chiedi(gi, "ilesa_metti", "Un passo avanti: quale carta metti da parte fino al tuo secondo turno?", opi)
		"vinto":
			if "matrice_planetaria" in g["tech"] and g["tipo"] == "umano":
				_pesca(gi, 1)
				_log("%s: Matrice Planetaria, pesca 1 carta." % g["nome"])
			if "trappole_vento" in g["tech"]:
				g["acqua"] += 1
				_log("%s: Trappole a Vento, 1 acqua." % g["nome"])
			if g["spinta"]:
				g["solari"] += 2
		"dopo_rivela":
			S["coda"].push_front({"g": gi, "fx": [["_x", "dopo_rivela_bl"]], "ctx": {}})
			if "messaggi_autodistruttivi" in g["tech"]:
				g["pers"] += 1
			if "deposito_addestramento" in g["tech"] and g["pers"] >= 6:
				g["spade"] += 2
			if "baia_consegna" in g["tech"] and g["pers"] >= 6:
				g["solari"] += 2
			if "artiglieria" in g["tech"]:
				g["spade"] += g["carte_spade"]
			if "armi_proibite" in g["tech"] and g["consiglio"]:
				g["spade"] += 4
			g["spade"] += g["rivelate"].count("bashar") * max(0, g["carte_spade"] - 1)
			if "smaltimento" in g["tech"] and g["pers"] >= 6:
				_spingi(gi, [["elimina_in_gioco"]], {})
			if g["leader"] == "armand":
				var n := 0
				for c in Dati.ordine_caselle():
					if gi in S["caselle"][c] and Dati.casella(c)["ic"] in ["land", "citta", "spezia"]:
						n += 1
				if n >= 2:
					_spingi(gi, [["elimina_in_gioco"]], {})
		"hundro":
			if S["intrighi"].size() >= 2:
				var a: String = S["intrighi"][-1]
				var b: String = S["intrighi"][-2]
				_chiedi(gi, "hundro", "Intelligence: quale Intrigo tieni?", [{"t": Dati.intrigo(a)["nome"], "intrigo": a, "i": 0}, {"t": Dati.intrigo(b)["nome"], "intrigo": b, "i": 1}])

func _speciale_ix(gi: int, f: Array, ctx: Dictionary) -> void:
	var g: Dictionary = S["G"][gi]
	var umano: bool = g["tipo"] == "umano"
	match f[1]:
		"prendi_viaggi":
			if S["riserva"].get("viaggi_interstellari", 0) > 0:
				S["riserva"]["viaggi_interstellari"] -= 1
				_acquisisci(gi, "viaggi_interstellari", false)
		"doppiezza":
			var opd := []
			for fz in Dati.FAZIONI:
				if g["infl"][fz] >= 1:
					opd.append({"t": "Perdi 1 influenza " + Dati.NOME_FAZIONE[fz], "f": fz})
			if umano and not opd.is_empty() and not g.get("fiuta", []).is_empty():
				opd.push_front({"t": "Non uso l'effetto"})
				_chiedi(gi, "doppiezza1", "Doppiezza: perdi 1 influenza per ottenerne 1 dove hai un Fiutaveleni", opd)
		"imboscata_deserto":
			# si risolve dopo lo schieramento di questo turno
			g["imboscata"] = true
		"imboscata_ora":
			if g["imboscata"] and g["schierate"] > 0:
				_imboscata(gi, g["schierate"])
		"shai_hulud":
			_spingi(gi, [["elimina_per", [["truppe", 2]]]], ctx)
		"assalto":
			g["spade"] += 3 * g["cor_conf"]
		"bashar":
			pass
		"ingegnere":
			if umano and g["tech"].size() >= 3:
				_chiedi(gi, "ingegnere", "Eliminare Ingegnere Ixiano per 1 Punto Vittoria?", [{"t": "Sì"}, {"t": "No"}])
		"ritirata":
			if umano and _unita_nel_conflitto(gi) >= 3:
				_chiedi(gi, "ritirata", "Ritirare 3 unità per ottenere 1 influenza?", [{"t": "Sì"}, {"t": "No"}])
		"intrigo_corte":
			if umano and not g["intrighi"].is_empty():
				var op := [{"t": "Non uso l'effetto"}]
				for k in g["intrighi"].size():
					op.append({"t": Dati.intrigo(g["intrighi"][k])["nome"], "i": k, "intrigo": g["intrighi"][k]})
				_chiedi(gi, "intrigo_corte", "Metti 1 Intrigo in fondo al mazzo per pescarne 1", op)
		"altro_turno":
			g["turno_extra"] = true
		"coscrizione":
			var op := []
			for k in S["fila"].size():
				if Dati.carta(S["fila"][k])["costo"] <= 3:
					op.append({"t": Dati.carta(S["fila"][k])["nome"], "da": "fila", "i": k, "id": S["fila"][k], "carta": S["fila"][k]})
			var ris2: String = "preparare" if Dati.up else "emissari"
			if S["riserva"].get(ris2, 0) > 0:
				op.append({"t": Dati.carta(ris2)["nome"], "da": "ris", "i": 0, "id": ris2, "carta": ris2})
			if umano and not op.is_empty():
				_chiedi(gi, "protocolli2", "Coscrizione: scegli la carta da acquisire", op, {"cima": false})
		"armamenti":
			if S["fase"] == "combattimento":
				g["spade"] += 4
			elif g["solari"] >= 3:
				g["solari"] -= 3
				_spingi(gi, [["corazzata"]], ctx)
		"pugno_ferro":
			var c: String = g["ultima_casella"]
			if c != "" and Dati.casella(c)["ic"] in Dati.FAZIONI and g["guarn"] + tc(gi) > 0:
				_perdi_truppe(gi, 1)
				_influenza(gi, Dati.casella(c)["ic"], 1)
		"quid_pro_quo":
			for fz in Dati.FAZIONI:
				for c in Dati.ordine_caselle():
					if Dati.casella(c)["ic"] == fz and gi in S["caselle"][c]:
						_influenza(gi, fz, 1)
						break
		"spinta":
			g["spinta"] = true
		"ricatto":
			var op := []
			for fz in Dati.FAZIONI:
				if g["infl"][fz] >= 1:
					op.append({"t": "Perdi 1 influenza " + Dati.NOME_FAZIONE[fz], "f": fz})
			if not op.is_empty():
				_chiedi(gi, "ricatto", "Ricatto: perdi 1 influenza per 5 spade", op)
		"cassa_guerra":
			if g["solari"] >= 10:
				_spingi(gi, [["pv", 1]], ctx)
		"cultura_macchine":
			if g["tech"].size() >= 3:
				_spingi(gi, [["pv", 1]], ctx)
		"grande_cospirazione":
			var n := 0
			if g["cor_scorta"] == 0:
				n += 1
			if _conta_smf(gi) >= 1:
				n += 1
			var alte := 0
			for fz in Dati.FAZIONI:
				if g["infl"][fz] >= 4:
					alte += 1
			if alte >= 2:
				n += 1
			if g["consiglio"]:
				n += 1
			if n >= 3:
				_spingi(gi, [["pv", 2 if n == 4 else 1]], ctx)
		"astuzia":
			if S["fase"] == "combattimento":
				g["spade"] += 2
			else:
				var op := []
				for fz in Dati.FAZIONI:
					if g["infl"][fz] >= 1:
						op.append({"t": "Perdi 1 influenza " + Dati.NOME_FAZIONE[fz], "f": fz})
				if not op.is_empty():
					_chiedi(gi, "astuzia1", "Astuzia: perdi 1 influenza per ottenerne 1 altrove", op)
		"torrette":
			for j in _avversari(gi):
				if S["G"][j]["cor_conf"] > 0:
					S["G"][j]["cor_conf"] -= 1
					S["G"][j]["cor_guarn"] += 1
		"rivale_negoziato":
			if not _rivale_tech(gi, 1):
				_spingi(gi, [["negoziatore"]], ctx)
		"dividendi":
			for j in _avversari(gi):
				if S["G"][j]["tipo"] != "hagal":
					S["G"][j]["solari"] += 1
			_spingi(gi, [["solari", 5]], ctx)
		"truppe_rotta":
			var n := 2 + (1 if "trasporti" in g["tech"] else 0)
			var fx := [["truppe", n]]
			if "trasporti" in g["tech"]:
				fx.append(["schiera_g", n])
			_spingi(gi, fx, ctx)

## Fine del Combattimento: le corazzate tornano in guarnigione, quella del vincitore prende una casella
func _corazzate_dopo(gi: int) -> void:
	S["coda"].push_front({"g": 0, "fx": [["_x", "dopo_conflitto2"]], "ctx": {}})
	for c in S["cor_luogo"]:
		if S["cor_luogo"][c] != -1 and S["cor_round"][c] < S["round"]:
			S["G"][S["cor_luogo"][c]]["cor_guarn"] += 1
			S["cor_luogo"][c] = -1
	var primi := []
	for e in S["esito"]:
		if e["posto"] == 0:
			primi.append(e["g"])
	var vincitore: int = primi[0] if primi.size() == 1 else -1
	for j in S["G"].size():
		var g: Dictionary = S["G"][j]
		if j != vincitore or g["tipo"] == "hagal":
			g["cor_guarn"] += g["cor_conf"]
			g["cor_conf"] = 0
	if vincitore == -1 or S["G"][vincitore]["cor_conf"] <= 0:
		return
	var v: Dictionary = S["G"][vincitore]
	var liberi := []
	for c in ["bacino", "arrakeen", "carthag", "raffineria"]:
		if S["cor_luogo"].has(c) and S["cor_luogo"][c] == -1:
			liberi.append(c)
	if v["tipo"] == "umano":
		var op := []
		for c in liberi:
			op.append({"t": "Controlla " + Dati.casella(c)["nome"], "c": c})
		if "ordigni" in v["tech"]:
			op.append({"t": "Ordigni: rimetti la corazzata nella scorta per 1 Punto Vittoria"})
		if op.is_empty():
			v["cor_guarn"] += v["cor_conf"]
			v["cor_conf"] = 0
		else:
			_chiedi(vincitore, "cor_luogo", "La tua corazzata prende il controllo di una casella", op)
		return
	# Rivale: copre il Controllo di un avversario, evita il proprio; poi Bacino, Arrakeen, Carthag
	var scelta := ""
	for c in liberi:
		if S["controllo"][c] != -1 and S["controllo"][c] != vincitore:
			scelta = c
			break
	if scelta == "":
		for c in liberi:
			if S["controllo"][c] != vincitore:
				scelta = c
				break
	if scelta == "" and not liberi.is_empty():
		scelta = liberi[0]
	if scelta != "":
		v["cor_conf"] -= 1
		S["cor_luogo"][scelta] = vincitore
		S["cor_round"][scelta] = S["round"]
		_log("La corazzata di %s controlla %s." % [v["nome"], Dati.casella(scelta)["nome"]])
	v["cor_guarn"] += v["cor_conf"]
	v["cor_conf"] = 0

func _fine_ix() -> void:
	for gi in S["G"].size():
		var g: Dictionary = S["G"][gi]
		if g["tipo"] == "hagal":
			continue
		var punti := 0
		if "motore_holtzman" in g["tech"] and _conta_smf(gi) >= 2:
			punti += 1
		if "memoregistratori" in g["tech"] and g["infl"].values().min() >= 3:
			punti += 1
		if "satelliti_spia" in g["tech"]:
			for fz in Dati.FAZIONI:
				if g["infl"][fz] <= 1:
					punti += 1
		if punti > 0:
			_log("%s: %d Punti Vittoria dalle tessere Tecnologia." % [g["nome"], punti])
			_pv(gi, punti)

# ================================================================== Immortalità
func _muovi_ricerca(gi: int, nodo: String) -> void:
	var g: Dictionary = S["G"][gi]
	g["nodo"] = nodo
	var col := int(nodo.split("_")[0])
	if col >= 3:
		g["gen"] = max(g["gen"], 1)
	if col >= 7:
		g["gen"] = 2
	_log("%s avanza nella Ricerca: %s." % [g["nome"], DatiImm.NOME_NODO[nodo]])
	_spingi(gi, DatiImm.RICERCA[nodo], {})

func _esegui_imm(gi: int, f: Array, ctx: Dictionary) -> void:
	var g: Dictionary = S["G"][gi]
	if not S["imm"] or g["tipo"] == "hagal":
		return
	var umano: bool = g["tipo"] == "umano"
	match f[0]:
		"tleilaxu":
			if g["tleilaxu"] < 7:
				g["tleilaxu"] += 1
				_log("%s avanza sulla pista Tleilaxu (%d)." % [g["nome"], g["tleilaxu"]])
				if g["tleilaxu"] == 4 and S["tl_spezia"] > 0:
					g["spezia"] += S["tl_spezia"]
					S["tl_spezia"] = 0
				_spingi(gi, DatiImm.PISTA[g["tleilaxu"]], {})
		"ricerca":
			if not umano:
				return
			if g["gen"] >= 2:
				_pesca(gi, 1)
				return
			var pross := DatiImm.prossimi(g["nodo"])
			if pross.size() == 1:
				_muovi_ricerca(gi, pross[0])
			elif pross.size() > 1:
				var op := []
				for n in pross:
					op.append({"t": DatiImm.NOME_NODO[n], "nodo": n})
				_chiedi(gi, "ricerca", "Ricerca: scegli dove avanzare", op)
		"esemplare":
			if umano:
				var n: int = min(f[1], g["scorta"])
				g["scorta"] -= n
				g["esemplari"] += n
				if n > 0:
					_log("%s genera %d esemplari." % [g["nome"], n])
		"paga_es":
			if umano and g["esemplari"] >= f[1]:
				_chiedi(gi, "paga_es", "Spendere %d esemplari per ottenere: %s?" % [f[1], testo_fx(f[2])], [{"t": "Sì"}, {"t": "No"}], {"n": f[1], "fx": f[2], "ctx": ctx})

func _speciale_imm(gi: int, f: Array, ctx: Dictionary) -> void:
	var g: Dictionary = S["G"][gi]
	var umano: bool = g["tipo"] == "umano"
	var altra: String = ctx.get("altra", "")
	match f[1]:
		"richiama_agente":
			g["richiama"] = ctx.get("casella", "")
		"canesedia":
			g["canesedia"] = altra
		"slig":
			if altra != "":
				_spingi(gi, [["solari", Dati.carta(altra).get("ic", []).size()]], ctx)
		"piter_geniale":
			if umano and g["guarn"] + tc(gi) > 0:
				_chiedi(gi, "piter", "Perdere 1 truppa per pescare 2 carte e fare 1 Ricerca?", [{"t": "Sì"}, {"t": "No"}])
		"svolta":
			if umano:
				_chiedi(gi, "svolta", "Eliminare Svolta Scientifica per 1 Punto Vittoria?", [{"t": "Sì"}, {"t": "No"}], {"carta": ctx.get("carta", "")})
		"feromoni":
			var ic: String = Dati.casella(ctx["casella"])["ic"]
			if umano and ic in Dati.FAZIONI and altra != "":
				var op := [{"t": "Non uso l'effetto"}]
				for id in [ctx["carta"], altra]:
					if id in g["giocate"]:
						op.append({"t": "Elimina " + Dati.carta(id)["nome"], "id": id, "carta": id})
				_chiedi(gi, "feromoni", "Feromoni Ammalianti: elimina una carta innestata per 1 influenza in più", op, {"f": ic})
		"ghola":
			if altra != "" and altra != "ghola":
				var c2: Dictionary = ctx.duplicate(true)
				c2["carta"] = "ghola"
				_spingi(gi, Dati.carta(altra).get("ag", []), c2)
		"impostore":
			g["impostore"] = true
		"cospirazione_int":
			if altra != "" and ("imp" in Dati.carta(altra).get("fz", []) or "gilda" in Dati.carta(altra).get("fz", [])):
				_spingi(gi, [["infl", "scelta"]], ctx)
		"torna_in_mano":
			var id: String = ctx.get("carta", "")
			if id in g["giocate"]:
				g["giocate"].erase(id)
				g["mano"].append(id)
		"chirurgo":
			if umano and g["guarn"] >= 2:
				_chiedi(gi, "chirurgo", "Perdere 2 truppe della guarnigione per 2 esemplari?", [{"t": "Sì"}, {"t": "No"}])
		"combatti":
			g["combatti"] = true
		"per_umanita":
			if umano:
				var op := [{"t": "Non uso l'effetto"}]
				for fz in Dati.FAZIONI:
					if g["infl"][fz] >= 1:
						op.append({"t": "Perdi 1 influenza " + Dati.NOME_FAZIONE[fz], "f": fz})
				if op.size() > 1:
					_chiedi(gi, "umanita", "Per l'Umanità: perdi 1 influenza per 1 Punto Vittoria", op)
		"mapes":
			if umano:
				var op := [{"t": "Niente"}]
				if g["guarn"] > 0:
					op.append({"t": "Schiera 1 truppa", "v": "schiera"})
				if tc(gi) > 0:
					op.append({"t": "Ritira 1 truppa", "v": "ritira"})
				if op.size() > 1:
					_chiedi(gi, "mapes", "Shadout Mapes", op)
		"kit_dissezione":
			if umano and altra != "" and altra in g["giocate"]:
				_chiedi(gi, "kit", "Eliminare %s per 1 esemplare?" % Dati.carta(altra)["nome"], [{"t": "Sì"}, {"t": "No"}], {"id": altra})
		"maestro_tl":
			if umano:
				var op := [{"t": "Nessuna carta"}]
				for k in S["fila"].size():
					if Dati.carta(S["fila"][k])["costo"] <= 6:
						op.append({"t": Dati.carta(S["fila"][k])["nome"], "i": k, "id": S["fila"][k], "carta": S["fila"][k]})
				if op.size() > 1:
					_chiedi(gi, "maestro_tl", "Maestro Tleilaxu: acquisisci una carta di costo 6 o meno", op)
		"ricerca_intrigo":
			if umano and not g["intrighi"].is_empty():
				var op := [{"t": "Non uso l'effetto"}]
				for k in g["intrighi"].size():
					op.append({"t": Dati.intrigo(g["intrighi"][k])["nome"], "i": k, "intrigo": g["intrighi"][k]})
				_chiedi(gi, "ricerca_intrigo", "Elimina 1 Intrigo per pescare 1 carta e 1 Intrigo", op)
		"carisma1":
			g["pers_bonus"] += 1
		"burattino":
			if g["consiglio"] and g["gen"] >= 2:
				_spingi(gi, [["pv", 1]], ctx)
		"posizionamento":
			if tc(gi) >= 2:
				_togli_conf(gi, 2, "guarn")
				_spingi(gi, [["solari", 3]], ctx)
		"studiare_melange":
			if g["spezia"] >= 3 and g["gen"] >= 2:
				_spingi(gi, [["pv", 1]], ctx)
		"contrattacco":
			if S["fase"] == "combattimento":
				g["spade"] += 4
			else:
				_spingi(gi, [["schiera_g", 2]], ctx)
		"sacrificio":
			if tc(gi) >= 2:
				_togli_conf(gi, 2, "scorta")
				_spingi(gi, [["tleilaxu"], ["esemplare", 2]], ctx)
		"raccolta_cellule":
			g["raccolta_cellule"] = true
		"tl_sostituisci":
			if S["tl_fila"].size() > f[2] and not S["tl_mazzo"].is_empty():
				S["tl_fila"][f[2]] = S["tl_mazzo"].pop_back()
		"fine_innesti":
			if g["impostore"] and g["spezia_turno"]:
				_influenza(gi, "gilda", 1)
			g["impostore"] = false
			if umano and g["richiama"] != "" and gi in S["caselle"][g["richiama"]]:
				_chiedi(gi, "richiama_ag", "Mentat Deviato: richiamare l'Agente appena inviato?", [{"t": "Sì"}, {"t": "No"}])

func _risposta_imm(att: Dictionary, i: int) -> void:
	var gi: int = att["per"]
	var g: Dictionary = S["G"][gi]
	var o: Dictionary = att["op"][i]
	var d: Dictionary = att.get("dati", {})
	match att["k"]:
		"ricerca":
			_muovi_ricerca(gi, o["nodo"])
		"paga_es":
			if i == 0:
				g["esemplari"] -= d["n"]
				g["scorta"] += d["n"]
				_spingi(gi, d["fx"], d["ctx"])
		"piter":
			if i == 0:
				_perdi_truppe(gi, 1)
				_spingi(gi, [["pesca", 2], ["ricerca"]], {})
		"svolta":
			if i == 0 and d["carta"] in g["giocate"]:
				g["giocate"].erase(d["carta"])
				_spingi(gi, [["pv", 1]], {})
				_eliminata(gi, d["carta"])
		"feromoni":
			if o.has("id"):
				g["giocate"].erase(o["id"])
				_influenza(gi, d["f"], 1)
				_eliminata(gi, o["id"])
		"chirurgo":
			if i == 0:
				g["guarn"] -= 2
				g["esemplari"] += 2
		"umanita":
			if o.has("f"):
				_influenza(gi, o["f"], -1)
				_spingi(gi, [["pv", 1]], {})
		"mapes":
			if o.get("v", "") == "schiera":
				_schiera(gi, 1)
			elif o.get("v", "") == "ritira":
				_togli_conf(gi, 1, "guarn")
		"kit":
			if i == 0 and d["id"] in g["giocate"]:
				g["giocate"].erase(d["id"])
				_spingi(gi, [["esemplare", 1]], {})
				_eliminata(gi, d["id"])
		"maestro_tl":
			if o.has("id"):
				S["fila"].remove_at(o["i"])
				if not S["impero"].is_empty():
					S["fila"].insert(o["i"], S["impero"].pop_back())
				if g["gen"] >= 2:
					g["mano"].append(o["id"])
					_log("%s acquisisce %s e la mette in mano." % [g["nome"], Dati.carta(o["id"])["nome"]])
					_spingi(gi, Dati.carta(o["id"]).get("acq", []), {"carta": o["id"]})
				else:
					_acquisisci(gi, o["id"], false)
		"ricerca_intrigo":
			if o.has("i"):
				S["scarti_intrighi"].append(g["intrighi"][o["i"]])
				g["intrighi"].remove_at(o["i"])
				_spingi(gi, [["pesca", 1], ["intrigo", 1]], {})
		"richiama_ag":
			if i == 0:
				S["caselle"][g["richiama"]].erase(gi)
				g["agenti"] += 1
				_log("%s richiama l'Agente." % g["nome"])
			g["richiama"] = ""

# ================================================================== Bloodlines
## Preparazione dei Leader di Ascesa di Ix e di Bloodlines (anche quando si gioca con Uprising)
func _prepara_leader_esp(gi: int) -> void:
	var g: Dictionary = S["G"][gi]
	if g["leader"] == "yuna":
		g["acqua"] = 0
	g["ilesa"] = ""
	g["ilesa_torna"] = ""
	g["ilesa_turni"] = 0
	g["fiuta"] = Dati.FAZIONI.duplicate() if g["leader"] == "tessia" else []
	g["fiuta_n"] = 0
	if g["leader"] == "yrkoon":
		g["acqua"] = 0
		g["mazzo"].erase("anello")
		var nav: Array = DatiBl.NAVIGAZIONE.keys()
		if Dati.up:
			nav += DatiBl.NAVIGAZIONE_UP.keys()
		_mescola(nav)
		g["nav_mano"] = nav.slice(0, 5)
		S["coda"].append({"g": gi, "fx": [["_x", "nav_scegli"], ["_x", "nav_scegli"], ["_x", "nav_scegli"], ["_x", "nav_scegli"]], "ctx": {}})
	if g["leader"] == "piter_bl":
		g["contorti"] = DatiBl.CONTORTI.keys()
		_mescola(g["contorti"])

func _prepara_bl() -> void:
	var umani_n := 0
	for g in S["G"]:
		if g["tipo"] == "umano":
			umani_n += 1
			if g["leader"] == "tuek":
				S["tuek"] = true
				Dati.tuek = true
				if not S["hagal"].is_empty() and not 300 in S["hagal"]:
					S["hagal"].append(300)
					if Dati.up:
						S["hagal"].append(300)
					_mescola(S["hagal"])
	var lista: Array = (DatiBl.CASELLE_SARD_IX if S["ix"] else DatiBl.CASELLE_SARD).duplicate()
	if Dati.up:
		lista = (DatiUp.CASELLE_SARD_IX if S["ix"] else DatiUp.CASELLE_SARD).duplicate()
	S["sard_caselle"] = lista.slice(0, 6 if S["G"].size() == 4 and _indice_hagal() == -1 else 5)
	S["sard_banca"] = 1
	S["ab_mazzo"] = DatiBl.mazzo_abilita()
	_mescola(S["ab_mazzo"])
	for k in 4:
		S["ab_fila"].append(S["ab_mazzo"].pop_back())

func costo_comandante(gi: int) -> int:
	return max(0, 2 - S["G"][gi]["sconto_sard"] - (1 if "alto_comando" in S["G"][gi]["tech"] else 0))

## Una volta per turno si può pagare per reclutare un Comandante dalla propria scorta
func puo_reclutare_comandante(gi: int) -> bool:
	var g: Dictionary = S["G"][gi]
	return S["bl"] and g["tipo"] == "umano" and S["fase"] == "agenti" and g["sard_scorta"] > 0 and not g["sard_turno"] and g["solari"] >= costo_comandante(gi)

func _recluta_dalla_scorta(gi: int) -> void:
	var g: Dictionary = S["G"][gi]
	g["solari"] -= costo_comandante(gi)
	g["sard_turno"] = true
	g["sard_scorta"] -= 1
	if g["turno_comb"] and S["stadio"] != "inizio":
		g["sard_conf"] += 1
		_log("%s recluta un Comandante Sardaukar e lo schiera nel Conflitto." % g["nome"])
	else:
		g["sard_guarn"] += 1
		g["sard_recl"] = int(g.get("sard_recl", 0)) + 1
		_log("%s recluta un Comandante Sardaukar nella guarnigione." % g["nome"])

## Acquisire un Comandante: entra in guarnigione e fa scegliere un'Abilità
func _prendi_comandante(gi: int) -> void:
	var g: Dictionary = S["G"][gi]
	g["sard_guarn"] += 1
	g["sard_recl"] = int(g.get("sard_recl", 0)) + 1
	_log("%s acquisisce un Comandante Sardaukar." % g["nome"])
	if g["tipo"] != "umano":
		return
	if "lame_plastacciaio" in g["tech"]:
		S["coda"].push_front({"g": gi, "fx": [["sp", "lame"]], "ctx": {}})
	var op := []
	for k in S["ab_fila"].size():
		var a: String = S["ab_fila"][k]
		if not a in g["abilita"]:
			op.append({"t": "%s - %s" % [DatiBl.ABILITA[a]["nome"], DatiBl.ABILITA[a]["testo"]], "k": k})
	if not op.is_empty():
		_chiedi(gi, "sard_abilita", "Scegli l'Abilità del Comandante Sardaukar", op)

func _presa_spezia(gi: int, n: int) -> void:
	var g: Dictionary = S["G"][gi]
	var prima: int = g["spezia_presa"]
	g["spezia_presa"] += n
	if g["leader"] == "yrkoon" and g["tipo"] == "umano" and prima < 3 and g["spezia_presa"] >= 3:
		_log("%s: fame di spezia, pesca 1 carta." % g["nome"])
		_pesca(gi, 1)

## Truppe nel Conflitto: per il regolamento di Bloodlines i Comandanti Sardaukar sono truppe
func tc(gi: int) -> int:
	return int(S["G"][gi]["conf"]) + int(S["G"][gi].get("sard_conf", 0))

## Toglie n truppe dal Conflitto ("guarn" = ritirata, "scorta" = perdita); con cor anche le corazzate.
## Se ha unità di tipi diversi il giocatore sceglie quali; i Rivali tolgono prima le truppe normali.
func _togli_conf(gi: int, n: int, dove: String, cor := false) -> void:
	var g: Dictionary = S["G"][gi]
	var chiavi := ["conf", "sard_conf", "cor_conf"] if cor else ["conf", "sard_conf"]
	var tipi := []
	var tot := 0
	for k in chiavi:
		if int(g.get(k, 0)) > 0:
			tipi.append(k)
			tot += int(g[k])
	n = min(n, tot)
	if n <= 0:
		return
	if g["tipo"] == "umano" and tipi.size() > 1:
		var op := []
		for combo in _combinazioni(g, n, tipi):
			op.append({"t": _testo_combo(combo), "combo": combo})
		if op.size() > 1:
			_spingi(gi, [["_x", "togli_conf", dove, op]], {})
			return
	var combo := {}
	var resto := n
	for k in chiavi:
		var t: int = min(resto, int(g.get(k, 0)))
		combo[k] = t
		resto -= t
	_applica_togli(gi, combo, dove)

func _combinazioni(g: Dictionary, n: int, tipi: Array) -> Array:
	var out := []
	var a: int = int(g[tipi[0]])
	var b: int = int(g[tipi[1]])
	var c: int = int(g[tipi[2]]) if tipi.size() > 2 else 0
	for i in range(min(a, n), -1, -1):
		for j in range(min(b, n - i), -1, -1):
			var k: int = n - i - j
			if k > c or (tipi.size() < 3 and k > 0):
				continue
			var d := {tipi[0]: i, tipi[1]: j}
			if tipi.size() > 2:
				d[tipi[2]] = k
			out.append(d)
	return out.slice(0, 12)

func _testo_combo(combo: Dictionary) -> String:
	var p := []
	var nomi := {"conf": ["truppa", "truppe"], "sard_conf": ["Comandante Sardaukar", "Comandanti Sardaukar"], "cor_conf": ["corazzata", "corazzate"]}
	for k in ["conf", "sard_conf", "cor_conf"]:
		if int(combo.get(k, 0)) > 0:
			p.append("%d %s" % [combo[k], nomi[k][0] if combo[k] == 1 else nomi[k][1]])
	return " e ".join(p)

func _applica_togli(gi: int, combo: Dictionary, dove: String) -> void:
	var g: Dictionary = S["G"][gi]
	var verso := {"conf": "guarn" if dove == "guarn" else "scorta", "sard_conf": "sard_guarn" if dove == "guarn" else "sard_scorta", "cor_conf": "cor_guarn" if dove == "guarn" else "cor_scorta"}
	for k in combo:
		var t: int = min(int(combo[k]), int(g.get(k, 0)))
		g[k] -= t
		g[verso[k]] += t
	_log("%s %s %s." % [g["nome"], "ritira" if dove == "guarn" else "perde", _testo_combo(combo)])

func _tattiche_chani() -> void:
	for g in S["G"]:
		if g["leader"] != "chani_bl" or g["tipo"] != "umano":
			continue
		var cala: int = g["chani_prec"] - (g["conf"] + g["sard_conf"])
		g["chani_prec"] = g["conf"] + g["sard_conf"]
		for k in max(0, cala):
			g["tattica"] += 1
			if g["tattica"] == 3:
				g["spezia"] += 1
				_log("%s: Tattiche, 1 spezia." % g["nome"])
			elif g["tattica"] >= 8:
				g["acqua"] += 1
				g["tattica"] = 0
				_log("%s: Tattiche, 1 acqua. Il tracciato ricomincia." % g["nome"])
				break

## Perdere truppe senza dire da dove: prima dalla guarnigione, poi dal Conflitto
func _perdi_truppe(gi: int, n: int) -> void:
	var g: Dictionary = S["G"][gi]
	var t: int = min(n, g["guarn"])
	g["guarn"] -= t
	g["scorta"] += t
	if n - t > 0:
		_togli_conf(gi, n - t, "scorta")

func _flusso_bl(gi: int, f: Array, ctx: Dictionary) -> void:
	var g: Dictionary = S["G"][gi]
	match f[1]:
		"sardaukar":
			var c: String = ctx["casella"]
			if g["tipo"] == "umano" and c in S["sard_caselle"] and g["solari"] >= costo_comandante(gi):
				_chiedi(gi, "sard_compra", "Pagare %d solari per il Comandante Sardaukar di questa casella?" % costo_comandante(gi), [{"t": "Sì, lo recluto"}, {"t": "No"}], {"c": c})
		"schiera_sard":
			var ms: int = min(int(g["sard_guarn"]), int(g.get("sard_recl", 0)) + max(0, 2 - int(g.get("dep", 0))))
			if g["tipo"] == "umano" and ms > 0:
				_chiedi(gi, "schiera_sard", "Quanti Comandanti Sardaukar schieri nel Conflitto?", _numeri(0, ms))
		"nav_scegli":
			var op := []
			for id in g["nav_mano"]:
				op.append({"t": _maiuscola(DatiBl.nav(id)["testo"]), "id": id})
			_chiedi(gi, "nav_scegli", "Tracciare la rotta: scegli la carta Navigazione per il posto %d" % (g["nav"].size() + 1), op)
		"dopo_rivela_bl":
			if g["sard_conf"] > 0:
				if "carismatico" in g["abilita"]:
					g["pers"] += 1
				if "determinato" in g["abilita"]:
					g["spezia"] += 1
				if "tenace" in g["abilita"]:
					_spingi(gi, [["truppe", 1]], {})
			# Comando: gli effetti che chiedono 6 o più persuasione
			if g["pers"] >= 6:
				for k in g["comandi"]:
					S["coda"].push_back({"g": gi, "fx": k["fx"].duplicate(true), "ctx": k["ctx"]})
			g["comandi"] = []
			if g["sard_conf"] > 0 and "disperato" in g["abilita"] and g["tipo"] == "umano":
				_chiedi(gi, "disperato", "Eliminare l'Abilità Disperato per 3 spade?", [{"t": "Sì"}, {"t": "No"}])

func _scelta_carte(gi: int, zone: Array, vuota: String) -> Array:
	var g: Dictionary = S["G"][gi]
	var op := [{"t": vuota}]
	for zona in zone:
		var visti := {}
		for id in g[zona]:
			if not visti.has(id):
				visti[id] = true
				op.append({"t": Dati.carta(id)["nome"], "zona": zona, "id": id, "carta": id})
	return op

func _speciale_bl(gi: int, f: Array, ctx: Dictionary) -> void:
	var g: Dictionary = S["G"][gi]
	var umano: bool = g["tipo"] == "umano"
	var comb: bool = S["fase"] == "combattimento"
	match f[1]:
		# ---- Modulo Tecnologia
		"ambasciata":
			# Ambasciata Ixiana: dopo una casella del Landsraad, 1 spezia di sconto con un seggio nel Gran Consiglio
			if umano:
				_spingi(gi, [["tech", 1 if g["consiglio"] else 0]], ctx)
		"navette_sbarco":
			if umano and not g["intrighi"].is_empty():
				var op := []
				for k in g["intrighi"].size():
					op.append({"t": "Elimina " + Dati.intrigo(g["intrighi"][k])["nome"], "i": k, "intrigo": g["intrighi"][k]})
				_chiedi(gi, "navette", "Navette da Sbarco Rapide: quale Intrigo elimini?", op)
		"ingegneria_inversa":
			if umano and not g["tech"].is_empty():
				var op := [{"t": "Nessuna"}]
				for id in g["tech"]:
					op.append({"t": "Elimina " + Dati.tech(id)["nome"], "id": id, "tech": id})
				_chiedi(gi, "ing_inv", "Ingegneria Inversa: elimina una tua tessera per 1 Intrigo e 1 carta", op)
		"ricerca_campo":
			if umano and tc(gi) > 0:
				var op := [{"t": "Ritira 1 truppa", "n": 1}]
				if tc(gi) >= 2:
					op.append({"t": "Ritira 2 truppe", "n": 2})
				_chiedi(gi, "ric_campo", "Ricerca sul Campo di Battaglia: ritira truppe per acquisire una tessera con 1 spezia di sconto", op)
		"due_influenze":
			if umano:
				var op := []
				for fz in Dati.FAZIONI:
					op.append({"t": Dati.NOME_FAZIONE[fz], "f": fz})
				_chiedi(gi, "due_infl", "Scegli la prima Fazione (1 Influenza)", op, {"primo": ""})
		"lame":
			if "lame_plastacciaio" in g["tech"] and not S["ab_fila"].is_empty():
				_chiedi(gi, "lame", "Lame di Plastacciaio: eliminare la tessera per prendere un'altra Abilità dei Comandanti?", [{"t": "Sì"}, {"t": "No"}])
		"ritira_nemico":
			var op := []
			for j in _avversari(gi):
				if tc(j) > 0:
					op.append({"t": S["G"][j]["nome"], "j": j})
			if umano and not op.is_empty():
				_chiedi(gi, "rit_nemico", "Tattiche di Disturbo: chi deve ritirare una truppa?", op)
		"elimina_per_combattere":
			if umano and g["guarn"] + g["sard_guarn"] > 0:
				_chiedi(gi, "elim_comb", "Eliminare Tattiche di Disturbo per schierare fino a 2 truppe dalla guarnigione?", [{"t": "Sì"}, {"t": "No"}], {"carta": ctx.get("carta", "")})
		"ritira2_pers":
			if umano and tc(gi) >= 2:
				_chiedi(gi, "rit2", "Ritirare 2 truppe per altre 2 persuasione?", [{"t": "Sì"}, {"t": "No"}])
		"elimina_rivelata":
			var id: String = ctx.get("carta", "")
			if id in g["rivelate"]:
				g["rivelate"].erase(id)
				_eliminata(gi, id)
		"miracolo":
			if umano and ctx.get("carta", "") in g["rivelate"]:
				var op := [{"t": "Non elimino la carta"}]
				for k in S["fila"].size():
					op.append({"t": Dati.carta(S["fila"][k])["nome"], "i": k, "id": S["fila"][k], "carta": S["fila"][k]})
				_chiedi(gi, "miracolo", "Miracolo Costruito: eliminala per acquisire gratis una carta della Fila", op, {"carta": ctx["carta"]})
		"comandante_banca":
			if S["bl"] and S["sard_banca"] > 0:
				S["sard_banca"] -= 1
				_prendi_comandante(gi)
		"fede_sud":
			if _cond(gi, "bg", ctx):
				_spingi(gi, [["oppure", [["pesca", 1]], [["infl", "bg"]]]], ctx)
			else:
				_pesca(gi, 1)
		"futuri":
			if _cond(gi, "bg", ctx):
				_spingi(gi, [["infl", "scelta"], ["truppe", 2]], ctx)
			else:
				_spingi(gi, [["oppure", [["infl", "scelta"]], [["truppe", 2]]]], ctx)
		"forze_elite":
			if umano and not g["mano"].is_empty():
				_chiedi(gi, "elite", "Forze d'Élite: puoi eliminare una carta dalla mano", _scelta_carte(gi, ["mano"], "Nessuna carta"), {"ctx": ctx})
		"shigawire":
			g["shigawire"] = true
		"forti":
			var op := [{"t": "3 spade", "v": "spade"}]
			if tc(gi) > 0:
				op.append({"t": "Ritira una truppa per eliminare 1 carta", "v": "ritira"})
			if op.size() == 1:
				g["spade"] += 3
			else:
				_chiedi(gi, "forti", "I Forti Sopravvivono", op)
		"ricambiare":
			var n := 1
			for fz in Dati.FAZIONI:
				if g["infl"][fz] >= 2:
					n += 1
			g["spade"] += n
		"accordo_ritirata":
			if tc(gi) >= 3:
				_togli_conf(gi, 3, "guarn")
				_spingi(gi, [["infl", "scelta"]], ctx)
		"guardia_onore":
			g["sconto_sard"] = 1
		"requisire_produzione":
			if g["sard_conf"] > 0:
				_spingi(gi, [["oppure", [["solari", 2]], [["spezia", 2]]]], ctx)
			else:
				_spingi(gi, [["solari", 2]], ctx)
		"invito":
			if S["fase"] == "agenti" and S["stadio"] == "inizio":
				_chiedi(gi, "forti", "Invito dell'Imperatore", [{"t": "Pesca 1 carta", "v": "pesca"}, {"t": "La carta che giochi in questo turno ha l'icona Imperatore", "v": "invito"}])
			else:
				_pesca(gi, 1)
		"legame_tenue":
			if comb:
				var op := []
				var visti := {}
				for id in g["scarti"]:
					if Dati.carta(id).get("costo", 0) >= 1 and not visti.has(id):
						visti[id] = true
						op.append({"t": Dati.carta(id)["nome"], "id": id, "carta": id})
				if not op.is_empty():
					_chiedi(gi, "tenue_c", "Legame Tenue: elimina una carta dagli scarti per 4 spade", op)
			else:
				_speciale_bl(gi, ["sp", "astuzia_nav"], ctx)
		"astuzia_nav":
			var op := []
			for fz in Dati.FAZIONI:
				if g["infl"][fz] >= 1:
					op.append({"t": "Perdi 1 influenza " + Dati.NOME_FAZIONE[fz], "f": fz})
			if umano and not op.is_empty():
				_chiedi(gi, "astuzia1", "Perdi 1 influenza per ottenerne 1 presso un'altra fazione", op)
		"pozze_sacre":
			if g["acqua"] >= 3:
				_spingi(gi, [["pv", 1]], ctx)
		"pieno_risorse":
			g["risorse"] = true
		"perdi_conf":
			if tc(gi) >= f[2]:
				_togli_conf(gi, f[2], "scorta")
				_spingi(gi, f[3], ctx)
		"perdi_truppe":
			if g["guarn"] + tc(gi) >= f[2]:
				_perdi_truppe(gi, f[2])
				_spingi(gi, f[3], ctx)
		"calcolatore":
			var n := 0
			for k in ["conf", "cor_conf", "sard_conf", "duncan_conf"]:
				if g[k] > 0:
					n += 1
			if n > 0:
				_spingi(gi, [["solari", n]], ctx)
		"infl_inseguita":
			var op := []
			for fz in Dati.FAZIONI:
				for j in _avversari(gi):
					if S["G"][j]["infl"][fz] > g["infl"][fz]:
						op.append({"t": Dati.NOME_FAZIONE[fz], "f": fz})
						break
			if not op.is_empty():
				_chiedi(gi, "infl", "Ambizioso: scegli la fazione", op, {"n": 1})
		"perspicace":
			if ha_alleanza(gi):
				_pesca(gi, 1)
			else:
				_spingi(gi, [["scarta_per", 1, [["pesca", 1]]]], ctx)
		"insidioso", "innaturale":
			var op := []
			for k in g["intrighi"].size():
				op.append({"t": Dati.intrigo(g["intrighi"][k])["nome"], "i": k, "intrigo": g["intrighi"][k]})
			if not op.is_empty():
				_chiedi(gi, f[1], "Insidioso: quale Intrigo dai all'avversario?" if f[1] == "insidioso" else "Innaturale: quale Intrigo elimini?", op)
		"controllato":
			if comb:
				g["spade"] += 1
			else:
				if g["mazzo"].is_empty() and not g["scarti"].is_empty():
					g["mazzo"] = g["scarti"]
					g["scarti"] = []
					_mescola(g["mazzo"])
				if not g["mazzo"].is_empty():
					var id: String = g["mazzo"][-1]
					var op := [{"t": "Lasciala in cima", "carta": id, "v": "lascia"}, {"t": "Scartala", "carta": id, "v": "scarta"}]
					if g["solari"] >= 1:
						op.append({"t": "Paga 1 solari e pescala", "carta": id, "v": "pesca"})
					_chiedi(gi, "controllato", "In cima al mazzo: " + Dati.carta(id)["nome"], op)
		"elimina_mano":
			if not g["mano"].is_empty():
				_chiedi(gi, "elim_mano", "Elimina una carta dalla mano", _scelta_carte(gi, ["mano"], "Nessuna carta"))
		"nav_elimina":
			var op := _scelta_carte(gi, ["mano", "scarti", "giocate"], "Nessuna carta")
			if op.size() > 1:
				_chiedi(gi, "nav_el", "Navigazione: elimina 1 carta (2 spezia se costa 1 o più)", op)
		"nav_influenza":
			var op := [{"t": "1 spezia"}]
			if g["solari"] >= 2:
				for fz in Dati.FAZIONI:
					if fz != ctx.get("fazione", "") and g["infl"][fz] >= 2:
						op.append({"t": "Paga 2 solari: 1 influenza " + Dati.NOME_FAZIONE[fz], "f": fz})
			if op.size() == 1:
				_spingi(gi, [["spezia", 1]], ctx)
			else:
				_chiedi(gi, "nav_infl", "Navigazione", op)
		"nav_smf":
			if ctx.get("slot", -1) == 0 and g["acqua"] >= 1 and S["riserva"]["spezia_scorrere"] > 0:
				_chiedi(gi, "nav_smf", "Navigazione", [{"t": "1 spezia"}, {"t": "Paga 1 acqua: acquisisci La Spezia Deve Scorrere"}])
			else:
				_spingi(gi, [["spezia", 1]], ctx)
		"nav_pers":
			if ctx.get("slot", -1) == 3:
				g["nav_pers"] = true
		"nella_mischia":
			var c: String = g["ultima_casella"]
			if umano and c != "" and gi in S["caselle"][c] and g["duncan_conf"] == 0:
				_chiedi(gi, "mischia", "Nella mischia: schierare l'Agente nel Conflitto (forza %d, non si può ritirare)?" % (3 if g["maestro"] else 2), [{"t": "Sì"}, {"t": "No"}], {"c": c})
		"manovra_fedaykin":
			var op := [{"t": "Niente"}]
			for n in range(1, tc(gi) + 1):
				op.append({"t": "Ritira %d truppe" % n if n > 1 else "Ritira 1 truppa", "n": n})
			if g["infl"]["fremen"] >= 2 and g["acqua"] >= 1:
				op.append({"t": "Paga 1 acqua: pesca 2 carte", "v": "acqua"})
			if op.size() > 1:
				_chiedi(gi, "fedaykin", "Manovra Fedaykin", op)
		"truppa_ferma":
			_spingi(gi, [["truppe", 1]], {})
		"contrabbando_tuek":
			var op := [{"t": "Metti 1 spezia bonus sul Sietch di Tuek", "v": "metti"}]
			for k in ["bacino", "hagga", "distesa", "tuek"]:
				if S["bonus"][k] > 0:
					op.append({"t": "Prendi 1 spezia bonus da " + Dati.casella(k)["nome"], "c": k})
			_chiedi(gi, "tuek_anello", "Contrabbando di spezia", op)
		"tuek_bonus":
			var n: int = S["bonus"]["tuek"]
			S["bonus"]["tuek"] = 0
			if n > 0 and g["tipo"] != "hagal":
				g["spezia"] += n
				_presa_spezia(gi, n)
				_log("%s prende %d spezia bonus dal Sietch di Tuek." % [g["nome"], n])

func _risposta_bl(att: Dictionary, i: int) -> void:
	var gi: int = att["per"]
	var g: Dictionary = S["G"][gi]
	var o: Dictionary = att["op"][i]
	var d: Dictionary = att.get("dati", {})
	match att["k"]:
		"navette":
			var id: String = g["intrighi"][o["i"]]
			g["intrighi"].remove_at(o["i"])
			_log("%s elimina l'Intrigo %s: le sue unità possono andare nel Conflitto in questo turno." % [g["nome"], Dati.intrigo(id)["nome"]])
			g["combatti"] = true
		"ing_inv":
			if o.has("id"):
				g["tech"].erase(o["id"])
				_log("%s elimina la tessera %s." % [g["nome"], Dati.tech(o["id"])["nome"]])
				_spingi(gi, [["intrigo", 1], ["pesca", 1]], {})
		"ric_campo":
			_togli_conf(gi, o["n"], "guarn")
			_spingi(gi, [["tech", 1]], {})
		"due_infl":
			_influenza(gi, o["f"], 1)
			if d["primo"] == "":
				var op := []
				for fz in Dati.FAZIONI:
					if fz != o["f"]:
						op.append({"t": Dati.NOME_FAZIONE[fz], "f": fz})
				_chiedi(gi, "due_infl", "Scegli la seconda Fazione (1 Influenza)", op, {"primo": o["f"]})
		"lame":
			if i == 0 and "lame_plastacciaio" in g["tech"]:
				g["tech"].erase("lame_plastacciaio")
				_log("%s elimina Lame di Plastacciaio per un'altra Abilità." % g["nome"])
				var op := []
				for k in S["ab_fila"].size():
					var a: String = S["ab_fila"][k]
					if not a in g["abilita"]:
						op.append({"t": "%s - %s" % [DatiBl.ABILITA[a]["nome"], DatiBl.ABILITA[a]["testo"]], "k": k})
				if not op.is_empty():
					_chiedi(gi, "sard_abilita", "Scegli un'altra Abilità dei Comandanti", op)
		"kota_inizio":
			var id: String = S["tech_pile"][o["p"]].pop_back()
			S["kota_tech"] = id
			_log("%s mette da parte una tessera Tecnologia coperta." % g["nome"])
		"sard_compra":
			if i == 0:
				g["solari"] -= costo_comandante(gi)
				S["sard_caselle"].erase(d["c"])
				_prendi_comandante(gi)
		"sard_abilita":
			g["abilita"].append(S["ab_fila"][o["k"]])
			S["ab_fila"].remove_at(o["k"])
			if not S["ab_mazzo"].is_empty():
				S["ab_fila"].append(S["ab_mazzo"].pop_back())
		"schiera_sard":
			g["sard_guarn"] -= o["n"]
			g["sard_conf"] += o["n"]
			g["schierate"] += o["n"]
			if o["n"] > 0:
				_log("%s schiera %d Comandanti Sardaukar nel Conflitto." % [g["nome"], o["n"]])
		"rit_nemico":
			_log("%s deve ritirare una truppa." % S["G"][o["j"]]["nome"])
			_togli_conf(o["j"], 1, "guarn")
		"elim_comb":
			if i == 0 and d["carta"] in g["rivelate"]:
				g["rivelate"].erase(d["carta"])
				_spingi(gi, [["schiera_g", 2], ["_x", "schiera_sard"]], {})
				_eliminata(gi, d["carta"])
		"rit2":
			if i == 0:
				_togli_conf(gi, 2, "guarn")
				g["pers"] += 2
		"miracolo":
			if o.has("id") and d["carta"] in g["rivelate"]:
				g["rivelate"].erase(d["carta"])
				S["fila"].remove_at(o["i"])
				if not S["impero"].is_empty():
					S["fila"].insert(o["i"], S["impero"].pop_back())
				_acquisisci(gi, o["id"], false)
				_eliminata(gi, d["carta"])
		"elite":
			if o.has("id"):
				g["mano"].erase(o["id"])
				if "imp" in Dati.carta(o["id"]).get("fz", []):
					g["combatti"] = true
					_spingi(gi, [["intrigo", 1], ["truppe", 1]], d["ctx"])
				_eliminata(gi, o["id"])
		"forti":
			match o["v"]:
				"spade":
					g["spade"] += 3
				"ritira":
					_togli_conf(gi, 1, "guarn")
					_spingi(gi, [["elimina"]], {})
				"pesca":
					_pesca(gi, 1)
				"invito":
					g["invito"] = true
		"tenue_c":
			g["scarti"].erase(o["id"])
			g["spade"] += 4
			_eliminata(gi, o["id"])
		"insidioso":
			var id: String = g["intrighi"][o["i"]]
			g["intrighi"].remove_at(o["i"])
			var chi := []
			for j in _avversari(gi):
				if S["G"][j]["tipo"] != "hagal":
					chi.append({"t": S["G"][j]["nome"], "j": j})
			_spingi(gi, [["spezia", 1 if DatiBl.CONTORTI.has(id) else 2]], {})
			if chi.size() == 1:
				S["G"][chi[0]["j"]]["intrighi"].append(id)
				_log("%s dà un Intrigo a %s." % [g["nome"], chi[0]["t"]])
			elif chi.size() > 1:
				_chiedi(gi, "insidioso_a", "Insidioso: a quale avversario dai l'Intrigo?", chi, {"id": id})
		"innaturale":
			var id: String = g["intrighi"][o["i"]]
			g["intrighi"].remove_at(o["i"])
			var fx := [["intrigo", 1]]
			if not DatiBl.CONTORTI.has(id):
				S["scarti_intrighi"].append(id)
				fx.append(["truppe", 1])
			_spingi(gi, fx, {})
		"controllato":
			if o["v"] == "scarta":
				g["scarti"].append(g["mazzo"].pop_back())
			elif o["v"] == "pesca":
				g["solari"] -= 1
				g["mano"].append(g["mazzo"].pop_back())
		"elim_mano":
			if o.has("id"):
				g["mano"].erase(o["id"])
				_eliminata(gi, o["id"])
		"nav_scegli":
			g["nav"].append(o["id"])
			g["nav_mano"].erase(o["id"])
		"nav_el":
			if o.has("id"):
				g[o["zona"]].erase(o["id"])
				if Dati.carta(o["id"]).get("costo", 0) >= 1:
					_spingi(gi, [["spezia", 2]], {})
				_eliminata(gi, o["id"])
		"nav_infl":
			if o.has("f"):
				g["solari"] -= 2
				_influenza(gi, o["f"], 1)
			else:
				_spingi(gi, [["spezia", 1]], {})
		"nav_smf":
			if i == 0:
				_spingi(gi, [["spezia", 1]], {})
			else:
				g["acqua"] -= 1
				S["riserva"]["spezia_scorrere"] -= 1
				_acquisisci(gi, "spezia_scorrere", false)
		"mischia":
			if i == 0 and gi in S["caselle"][d["c"]]:
				S["caselle"][d["c"]].erase(gi)
				g["duncan_conf"] = 3 if g["maestro"] else 2
				_log("%s entra nella mischia con il suo Agente." % g["nome"])
		"fedaykin":
			if o.has("n"):
				_togli_conf(gi, o["n"], "guarn")
			elif o.get("v", "") == "acqua":
				g["acqua"] -= 1
				_pesca(gi, 2)
		"tuek_anello":
			if o.get("v", "") == "metti":
				S["bonus"]["tuek"] += 1
			else:
				S["bonus"][o["c"]] -= 1
				g["spezia"] += 1
				_presa_spezia(gi, 1)
		"disperato":
			if i == 0:
				g["abilita"].erase("disperato")
				g["spade"] += 3

class_name MotoreUp
extends Motore
## Regole di Dune: Imperium – Uprising (gioco a sé) con i Rivali per 1 e 2 giocatori.
## Riusa il motore del gioco base (coda di effetti, scelte, carte Intrigo, acquisti) e ne cambia le parti diverse:
## Spie e posti di osservazione, vermi delle sabbie, Muro Scudo, Uncini da Creatore, contratti della CHOAM,
## icone di battaglia e Obiettivi, Rivali con il Maestro di Scherma comprato con le risorse.

# ------------------------------------------------------------------ preparazione
func _giocatore_up(nome: String, tipo: String, leader: String, colore: String) -> Dictionary:
	var g := _nuovo_giocatore(nome, tipo, leader, colore)
	g["spie"] = 3
	g["uncini"] = false
	g["vermi"] = 0
	g["contratti"] = []
	g["completati"] = []
	g["vinti"] = []          # carte Conflitto vinte e Obiettivi: {"id","icona","su"}
	g["spia_turno"] = false  # ha richiamato una Spia in questo turno
	g["contratto_fatto"] = false
	g["ignora_req_t"] = false
	g["creatore_turno"] = false
	g["scartato_fz"] = []
	g["doppia_bonus"] = false
	g["schiera_tutto"] = false
	g["no_schiera"] = false
	g["fazione_turno"] = ""
	g["spezia_raccolta"] = 0
	g["chiamata"] = false
	g["spia_gilda"] = false
	g["feyd"] = 0
	g["memorie"] = 0
	g["rm"] = false          # Lady Jessica girata: Reverenda Madre
	g["rm_usata"] = false
	g["rivale"] = ""
	g["senza_punti"] = false
	return g

func _prepara(cfg: Dictionary) -> void:
	var modo: String = cfg.get("modo", "solitario")
	# espansioni giocate con Uprising, come indica il suo regolamento
	Dati.ix = cfg.get("ix", false)
	Dati.imm = cfg.get("imm", false)
	Dati.bl = cfg.get("bl", false)
	Dati.blt = cfg.get("blt", false)
	Dati.tuek = false
	Dati.up = true
	Dati.choam = cfg.get("choam", false)
	var lista_cfg: Array = cfg.get("giocatori", [])
	if Dati.bl:
		for u in lista_cfg:
			if u.get("leader", "") == "tuek":
				Dati.tuek = true
	S = {"modo": modo, "up": true, "choam": Dati.choam, "seme": int(cfg.get("seme", 12345)) & 0x7fffffff, "round": 0, "fase": "agenti", "stadio": "inizio",
		"G": [], "caselle": {}, "bonus": {"bacino": 0, "hagga": 0, "distesa": 0},
		"controllo": {"arrakeen": -1, "raffineria": -1, "bacino": -1}, "alleanze": {"imp": -1, "gilda": -1, "bg": -1, "fremen": -1},
		"fila": [], "impero": [], "riserva": DatiUp.RISERVA.duplicate(), "intrighi": [], "scarti_intrighi": [],
		"conflitti": [], "conflitto": "", "hagal": [], "scarti_hagal": [], "ultima_hagal": -1, "mentat": -1, "mentat5": false,
		"primo": 0, "turno": 0, "coda": [], "attesa": null, "log": [], "voce": {}, "difficolta": cfg.get("difficolta", "sardaukar"),
		"maestri_al_round": 0, "esperto": false, "senza_maestro": false, "dopo_hagal": -1, "ultimo_agente": false,
		"cgiro": [], "ci": 0, "cpass": 0, "cstadio": "", "esito": [], "fine": false,
		"bl": Dati.bl, "tuek": Dati.tuek, "sard_caselle": [], "imm": Dati.imm, "ix": Dati.ix, "blt": Dati.blt, "tl_fila": [], "tl_mazzo": [], "tl_spezia": 2, "c_intrighi": [],
		"sard_banca": 0, "ab_mazzo": [], "ab_fila": [], "kota_tech": "", "epico": false,
		"tech_pile": [[], [], []], "cor_luogo": {"arrakeen": -1, "raffineria": -1, "bacino": -1}, "cor_round": {"arrakeen": 0, "raffineria": 0, "bacino": 0},
		"spie": {}, "muro": true, "contratti_fila": [], "contratti_mazzo": [], "contratti_sard": [], "ordine": [], "traguardo": 10}
	for c in Dati.ordine_caselle():
		S["caselle"][c] = []
	for p in Dati.ordine_posti():
		S["spie"][p] = []
	var lista_umani: Array = cfg.get("giocatori", [{"nome": "Giocatore", "leader": "muaddib"}])
	var i := 0
	for u in lista_umani:
		var ld: String = u.get("leader", "muaddib")
		if not DatiUp.LEADER.has(ld) and not (Dati.ix and DatiIx.LEADER.has(ld)) and not (Dati.bl and (DatiBl.LEADER.has(ld) or DatiBl.LEADER_UP.has(ld))):
			ld = "muaddib"
		S["G"].append(_giocatore_up(u.get("nome", "Giocatore %d" % (i + 1)), "umano", ld, Dati.COLORI[i]))
		S["G"][i]["ia"] = u.get("ia", false)
		S["G"][i]["stile"] = u.get("stile", "")
		i += 1
	var diff: Dictionary = DatiUp.DIFFICOLTA.get(S["difficolta"], DatiUp.DIFFICOLTA["sardaukar"])
	var riv: Array = []
	if modo == "solitario":
		riv = cfg.get("rivali", ["r_margot", "r_staban"])
		S["esperto"] = diff.get("esperto", false)
		S["senza_maestro"] = diff.get("senza_maestro", false)
	elif lista_umani.size() == 2:
		riv = [cfg.get("rivale", "r_gurney")]
	for r in riv:
		var rid: String = r if (DatiUp.RIVALI.has(r) or (Dati.bl and DatiBl.RIVALI_UP.has(r))) else "r_margot"
		var dr: Dictionary = DatiUp.RIVALI[rid] if DatiUp.RIVALI.has(rid) else DatiBl.RIVALI_UP[rid]
		var g := _giocatore_up(dr["nome"], "rivale", rid, Dati.COLORI[i])
		g["rivale"] = rid
		g["senza_punti"] = dr.get("senza_punti", false)
		for x in dr.get("inizio", []):
			if x[0] == "infl":
				g["infl"][x[1]] += 1
		g["guarn"] = 0 if (modo == "solitario" and diff["truppe_rivali"] == 0) else 3
		g["scorta"] = 12 - g["guarn"]
		S["G"].append(g)
		i += 1
	if not riv.is_empty():
		S["hagal"] = Dati.mazzo_hagal(1 if modo == "solitario" else 2)
		_mescola(S["hagal"])
	S["impero"] = Dati.mazzo_impero()
	S["intrighi"] = Dati.mazzo_intrighi()
	var tessere: Array = []
	if S["ix"]:
		# Ascesa di Ix: le sue 18 tessere sulla plancia di Ix
		tessere += DatiIx.TECH.keys()
	if S["blt"]:
		# Modulo Tecnologia di Bloodlines: Ambasciatrice Ixiana, due Intrighi e tre pile di tessere
		for id in DatiBl.IMPERO_TECH:
			for k in DatiBl.IMPERO_TECH[id].get("n", 1):
				S["impero"].append(id)
		S["intrighi"] += DatiBl.INTRIGHI_TECH.keys()
		for id in DatiBl.TECH:
			# le due tessere dei Comandanti Sardaukar solo se si gioca anche Bloodlines
			if not id in DatiBl.TECH_NO_UP or S["bl"]:
				tessere.append(id)
		for id in DatiBl.TECH_UP:
			if S["choam"] or not DatiBl.TECH_UP[id].get("choam", false):
				tessere.append(id)
	_mescola(tessere)
	for k in tessere.size():
		S["tech_pile"][k % 3].append(tessere[k])
	_mescola(S["impero"])
	_mescola(S["intrighi"])
	# mazzo dei Conflitti: 1 carta I sopra, poi 5 carte II, in fondo 4 carte III
	var liv := Dati.conflitti_per_livello()
	for l in liv:
		_mescola(liv[l])
	S["conflitti"] = [liv[1][0]] + liv[2].slice(0, 5) + liv[3].slice(0, 4)
	for k in 5:
		S["fila"].append(S["impero"].pop_back())
	if S["tuek"]:
		S["bonus"]["tuek"] = 0
	if S["bl"]:
		_prepara_bl()
	if S["imm"]:
		S["tl_mazzo"] = DatiImm.TLEILAXU.keys()
		_mescola(S["tl_mazzo"])
		S["tl_fila"] = [S["tl_mazzo"].pop_back(), S["tl_mazzo"].pop_back()]
	# Ilesa Ecaz può acquisire i Viaggi Interstellari del gioco base (nessun altro può)
	for u in lista_cfg:
		if u.get("leader", "") == "ilesa":
			S["riserva"]["viaggi_interstellari"] = 6
	# contratti della CHOAM: due scoperti sul tabellone; quelli Sardaukar da parte se c'è Shaddam
	if S["choam"]:
		var mazzo := []
		var shaddam := false
		for g in S["G"]:
			if g["tipo"] == "umano" and g["leader"] == "shaddam":
				shaddam = true
		var tutti: Array = DatiUp.CONTRATTI.keys()
		if S["bl"]:
			tutti += DatiBl.CONTRATTI_UP.keys()
		for id in tutti:
			for k in Dati.contratto(id).get("n", 1):
				if shaddam and Dati.contratto(id).get("sard", false):
					S["contratti_sard"].append(id)
				else:
					mazzo.append(id)
		_mescola(mazzo)
		S["contratti_mazzo"] = mazzo
		_rifornisci_contratti()
	# giocatori: mazzo iniziale, 1 acqua, 3 truppe in guarnigione; in 4 si parte da 1 Punto Vittoria
	for gi in S["G"].size():
		var g: Dictionary = S["G"][gi]
		g["acqua"] = 1
		if g["tipo"] == "umano":
			g["mazzo"] = DatiUp.MAZZO_INIZIALE.duplicate()
			if g["leader"] == "staban":
				g["mazzo"].erase("diplomazia")
			if S["imm"]:
				# Immortalità: Sperimentazione al posto di Dune, il Pianeta Desertico
				for k in g["mazzo"].size():
					if g["mazzo"][k] == "dune":
						g["mazzo"][k] = "sperimentazione"
			_prepara_leader_esp(gi)
			_mescola(g["mazzo"])
			g["guarn"] = 3
			g["scorta"] = 9
			if S["G"].size() == 4:
				g["pv"] = 1
			if modo == "solitario" and diff.get("intrigo_giocatore", false):
				S["coda"].append({"g": gi, "fx": [["intrigo", 1]], "ctx": {}})
	# Obiettivi: decidono il Primo Giocatore
	var n_ob: int = S["G"].size()
	var obiettivi := []
	for id in DatiUp.OBIETTIVI:
		if min(n_ob, 4) in DatiUp.OBIETTIVI[id]["g"]:
			obiettivi.append(id)
	_mescola(obiettivi)
	if modo != "solitario" and not riv.is_empty():
		# partita a due: l'Ornitottero va al Rivale, che non è mai Primo Giocatore
		obiettivi.erase("ob_orni")
		_dai_obiettivo(S["G"].size() - 1, "ob_orni")
		for k in lista_umani.size():
			_dai_obiettivo(k, obiettivi[k])
	else:
		for k in S["G"].size():
			_dai_obiettivo(k, obiettivi[k % obiettivi.size()])
	S["primo"] = 0
	for k in S["G"].size():
		for v in S["G"][k]["vinti"]:
			if DatiUp.OBIETTIVI[v["id"]].get("primo", false):
				S["primo"] = k
	# Leader delle espansioni con una scelta a inizio partita
	for gk in S["G"].size():
		var gg: Dictionary = S["G"][gk]
		if gg["tipo"] != "umano":
			continue
		if gg["leader"] == "kota" and not tessere.is_empty():
			S["coda"].append({"g": gk, "fx": [["_x", "kota_inizio"]], "ctx": {}})
		if gg["leader"] == "hundro":
			S["coda"].append({"g": gk, "fx": [["_x", "hundro"]], "ctx": {}})
	_contratti_ix()
	_log("Comincia la partita di Dune: Imperium – Uprising.")
	S["coda"].append({"g": 0, "fx": [["_x", "nuovo_round"]], "ctx": {}})
	_gira()

## Modulo CHOAM con Ascesa di Ix: due contratti di Ix a ogni giocatore, ne tiene uno (gli altri tornano nella scatola)
func _contratti_ix() -> void:
	if not (S["choam"] and S["ix"]):
		return
	var mazzo: Array = DatiUp.CONTRATTI_IX.keys()
	_mescola(mazzo)
	for gi in S["G"].size():
		if S["G"][gi]["tipo"] != "umano" or mazzo.size() < 2:
			continue
		var due := [mazzo.pop_back(), mazzo.pop_back()]
		var op := []
		for id in due:
			op.append({"t": testo_contratto(id), "id": id, "contratto": id})
		S["coda"].append({"g": gi, "fx": [["_x", "chiedi_contratto_ix", op]], "ctx": {}})

func _dai_obiettivo(gi: int, id: String) -> void:
	S["G"][gi]["vinti"].append({"id": id, "icona": DatiUp.OBIETTIVI[id]["icona"], "su": true, "ob": true})

func _rifornisci_contratti() -> void:
	while S["contratti_fila"].size() < 2 and not S["contratti_mazzo"].is_empty():
		S["contratti_fila"].append(S["contratti_mazzo"].pop_back())

# ------------------------------------------------------------------ Spie
func spie_sul_tabellone(gi: int) -> int:
	var n := 0
	for p in S["spie"]:
		n += S["spie"][p].count(gi)
	return n

func posti_di(gi: int) -> Array:
	var l := []
	for p in Dati.ordine_posti():
		if gi in S["spie"][p]:
			l.append(p)
	return l

## Posti dove gi ha una Spia collegati alla casella c
func spie_collegate(gi: int, c: String) -> Array:
	var l := []
	for p in Dati.ordine_posti():
		if gi in S["spie"][p] and c in Dati.posti()[p]["c"]:
			l.append(p)
	return l

static func nome_posto(p: String) -> String:
	var nomi := []
	for c in Dati.posti()[p]["c"]:
		nomi.append(Dati.casella(c)["nome"])
	return " / ".join(nomi)

## Posti liberi (o tutti, se condivisa) che rispettano il filtro sulle icone delle caselle collegate
func _posti_validi(gi: int, filtro: Array, condivisa := false, qui := "") -> Array:
	var l := []
	for p in Dati.ordine_posti():
		if gi in S["spie"][p]:
			continue
		if not condivisa and not S["spie"][p].is_empty():
			continue
		if qui != "" and not qui in Dati.posti()[p]["c"]:
			continue
		if not filtro.is_empty():
			var ok := false
			for c in Dati.posti()[p]["c"]:
				if Dati.casella(c)["ic"] in filtro:
					ok = true
			if not ok:
				continue
		l.append(p)
	return l

func _metti_spia(gi: int, p: String) -> void:
	var g: Dictionary = S["G"][gi]
	if g["spie"] <= 0:
		return
	g["spie"] -= 1
	S["spie"][p].append(gi)
	_log("%s piazza una Spia su %s." % [g["nome"], nome_posto(p)])

func _togli_spia(gi: int, p: String) -> void:
	if gi in S["spie"][p]:
		S["spie"][p].erase(gi)
		S["G"][gi]["spie"] += 1

## Piazza una Spia (scegliendo il posto); senza Spie in scorta prima se ne richiama una
func _chiedi_spia(gi: int, filtro: Array, condivisa := false, qui := "", dopo := "") -> void:
	var g: Dictionary = S["G"][gi]
	if g["tipo"] != "umano":
		_spia_rivale(gi, "")
		return
	var posti := _posti_validi(gi, filtro, condivisa, qui)
	if posti.is_empty():
		return
	if g["spie"] <= 0:
		var op := []
		for p in posti_di(gi):
			op.append({"t": "Richiama la Spia da " + nome_posto(p), "p": p, "posto": p})
		if op.is_empty():
			return
		_chiedi(gi, "spia_libera", "Non hai Spie in scorta: quale richiami prima di piazzarne una?", op, {"filtro": filtro, "condivisa": condivisa, "qui": qui, "dopo": dopo})
		return
	var op := []
	for p in posti:
		op.append({"t": nome_posto(p), "p": p, "posto": p})
	_chiedi(gi, "spia_metti", "Dove piazzi la Spia?", op, {"dopo": dopo})

## Richiama n Spie (scelta del giocatore se ne ha più di n)
func _chiedi_richiamo(gi: int, n: int, motivo: String) -> void:
	var posti := posti_di(gi)
	if posti.size() <= n:
		for p in posti:
			_togli_spia(gi, p)
		S["G"][gi]["spia_turno"] = true
		return
	var op := []
	for p in posti:
		op.append({"t": nome_posto(p), "p": p, "posto": p})
	_chiedi(gi, "spia_richiama", motivo, op, {"resto": n})

# ------------------------------------------------------------------ caselle e Agenti
func icone_carta(gi: int, id: String, innestata := false) -> Array:
	# le icone di base, con quelle aggiunte dalle espansioni (Innesto, Emissario, Invito, Shigawire...)
	var ic: Array = []
	for x in super.icone_carta(gi, id, innestata):
		if not x in ic:
			ic.append(x)
	var g: Dictionary = S["G"][gi]
	# Gaius Helen Mohiam (Bloodlines): ogni carta giocata ha l'icona Spia
	if g["leader"] == "mohiam" and g["tipo"] == "umano" and not "spia" in ic:
		ic.append("spia")
	# Logistica delle Consegne: le icone delle caselle dei contratti non completati
	if Dati.carta(id).get("ic_contratti", false):
		for k in g["contratti"]:
			var cc: String = Dati.contratto(k)["c"]
			if cc in Dati.ordine_caselle() and not Dati.casella(cc)["ic"] in ic:
				ic.append(Dati.casella(cc)["ic"])
	return ic

func costo_casella(gi: int, c: String, id := "") -> Dictionary:
	var d: Dictionary = Dati.casella(c)
	var k: Dictionary = d.get("costo", {}).duplicate()
	var g: Dictionary = S["G"][gi]
	if c == "maestro":
		for p in S["G"]:
			if p["maestro"]:
				k["solari"] = 6
		if g["leader"] == "duncan":
			k["solari"] = max(0, k["solari"] - 2)
	if c == "transatlantico" and id != "" and k.has("spezia"):
		k["spezia"] = max(0, k["spezia"] - Dati.carta(id).get("sconto_transatlantico", 0))
	if "camera_navigazione" in g["tech"]:
		if k.get("spezia", 0) > 0:
			k["spezia"] -= 1
		elif k.get("solari", 0) > 0:
			k["solari"] -= 1
	return k

func _ignora_req(id: String) -> bool:
	for f in Dati.carta(id).get("ag", []):
		if f[0] == "sp" and f[1] == "ignora_req":
			return true
	return false

func blocco_casella(gi: int, c: String, id: String, id2 := "") -> String:
	var g: Dictionary = S["G"][gi]
	var d: Dictionary = Dati.casella(c)
	if d.is_empty():
		return "non c'è"
	var carta: Dictionary = Dati.carta(id).duplicate()
	var icone := icone_carta(gi, id, id2 != "")
	if id2 != "":
		# due carte innestate (Immortalità): valgono le icone e i permessi di entrambe
		var altra: Dictionary = Dati.carta(id2)
		icone += icone_carta(gi, id2, true)
		carta["inf"] = carta.get("inf", []) + altra.get("inf", [])
		carta["ovunque"] = carta.get("ovunque", false) or altra.get("ovunque", false)
	var via_spia: bool = "spia" in icone and not spie_collegate(gi, c).is_empty()
	if not d["ic"] in icone and not via_spia:
		return "icona mancante"
	var occupata := false
	for a in S["caselle"][c]:
		if a == gi:
			return "c'è già un tuo Agente"
		occupata = true
	# si entra in una casella occupata con una Spia collegata, con l'Infiltrazione di Ix o con carte che lo permettono
	if occupata and spie_collegate(gi, c).is_empty() and not carta.get("ovunque", false) and not g["infiltra"] and not d["ic"] in carta.get("inf", []):
		return "occupata"
	if S["voce"].get("c", "") == c and S["voce"].get("g", -1) != gi:
		return "bloccata dalla Voce"
	var liet_tabr: bool = c == "sietch" and g["leader"] == "liet" and g["tipo"] == "umano"
	if d.has("req") and g["infl"][d["req"][0]] < d["req"][1] and not _ignora_req(id) and not (id2 != "" and _ignora_req(id2)) and not g.get("ignora_req_t", false) and not liet_tabr:
		return "servono %d influenza %s" % [d["req"][1], Dati.NOME_FAZIONE[d["req"][0]]]
	if c == "maestro" and (g["maestro"] or (S["senza_maestro"] and g["tipo"] == "umano")):
		return "non disponibile"
	if not _puo_pagare(gi, costo_casella(gi, c, id)):
		return "non puoi pagare"
	return ""

## Chi controlla la casella: la corazzata che la occupa (Ascesa di Ix), altrimenti il segnalino Controllo
func controllore(c: String) -> int:
	if S["cor_luogo"].get(c, -1) != -1:
		return int(S["cor_luogo"][c])
	return int(S["controllo"].get(c, -1))

func _azione_agente(gi: int, mano_i: int, c: String, mano_j := -1) -> void:
	var g: Dictionary = S["G"][gi]
	var id: String = g["mano"][mano_i]
	# Immortalità: due carte innestate si giocano insieme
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
	# entrando in una casella occupata serve una Spia collegata, a meno di Infiltrazione o carte che lo permettono
	var inf: Array = Dati.carta(id).get("inf", []) + (Dati.carta(id2).get("inf", []) if id2 != "" else [])
	var serve_spia: bool = nemico and not g["infiltra"] and not d["ic"] in inf and not Dati.carta(id).get("ovunque", false)
	# Ilesa Ecaz: la carta messa da parte, usata per inviare un Agente
	if str(g.get("ilesa_torna", "")) != "" and g["ilesa_torna"] == id:
		g["ilesa_torna"] = ""
		_spingi(gi, [["spezia", 1]] if Dati.carta(id).get("ic", []).size() == 1 else [["solari", 1]], {})
		_log("Un passo avanti: %s usa la carta messa da parte." % g["nome"])
	if g["agenti"] > 0:
		g["agenti"] -= 1
	else:
		# carte che spostano un Agente già sul tabellone
		for k in Dati.ordine_caselle():
			if gi in S["caselle"][k]:
				S["caselle"][k].erase(gi)
				break
	S["caselle"][c].append(gi)
	for k in ["recl", "dep", "schierate", "spezia_presa", "spezia_raccolta", "cor_recl", "sard_recl"]:
		g[k] = 0
	g["spezia_turno"] = false
	g["spia_turno"] = false
	g["contratto_fatto"] = false
	g["creatore_turno"] = c in DatiUp.CREATORI or c == "tuek"
	g["scartato_fz"] = []
	g["no_schiera"] = false
	g["rm_usata"] = false
	g["emissario"] = false
	g["infiltra"] = false
	g["imboscata"] = false
	g["richiama"] = ""
	g["impostore"] = false
	g["combatti"] = false
	g["fazione_turno"] = d["ic"] if d["ic"] in Dati.FAZIONI else ""
	g["turno_comb"] = d.get("comb", false)
	var bg_urgente: bool = g["shigawire"] and ("bg" in Dati.carta(id).get("fz", []) or (id2 != "" and "bg" in Dati.carta(id2).get("fz", [])))
	if bg_urgente:
		g["shigawire"] = false
	g["invito"] = false
	g["risorse"] = false
	S["ultimo_agente"] = true
	# effetti della carta che valgono già per la casella: Martellatore e Coordinazione Sardaukar
	g["doppia_bonus"] = false
	g["schiera_tutto"] = false
	for x in Dati.carta(id).get("ag", []) + (Dati.carta(id2).get("ag", []) if id2 != "" else []):
		if x[0] == "sp" and x[1] == "doppia_bonus":
			g["doppia_bonus"] = true
		if x[0] == "sp" and x[1] == "schiera_tutto":
			g["schiera_tutto"] = true
	if id2 != "":
		_log("%s gioca %s innestata a %s e invia un Agente a %s." % [g["nome"], Dati.carta(id)["nome"], Dati.carta(id2)["nome"], d["nome"]])
	else:
		_log("%s gioca %s e invia un Agente a %s." % [g["nome"], Dati.carta(id)["nome"], d["nome"]])
	var costo := costo_casella(gi, c, id)
	if id2 != "" and c == "transatlantico":
		costo["spezia"] = min(costo.get("spezia", 0), costo_casella(gi, c, id2).get("spezia", 0))
	_paga(gi, costo)
	var ctx := {"casella": c, "turno": true, "nemico": nemico, "carta": id, "altra": id2, "innestata": id2 != "", "contratti": g["contratti"].duplicate(),
		"doppia": Dati.carta(id).get("doppia", false) or (id2 != "" and Dati.carta(id2).get("doppia", false))}
	var fx_casella := []
	if d["ic"] in Dati.FAZIONI:
		fx_casella.append(["infl", d["ic"]])
	_bonus_controllo(c)
	fx_casella += d["fx"]
	if S["blt"] and not S["ix"] and d["ic"] == "land":
		fx_casella.append(["sp", "ambasciata"])
	if bg_urgente:
		fx_casella.append(["pesca", 1])
	# Bloodlines: un Comandante Sardaukar sulla casella si acquisisce per 2 solari
	if c in S["sard_caselle"]:
		fx_casella.append(["_x", "sardaukar"])
	# Sietch di Tuek: Esmar Tuek prende 1 solari se ci va lui, 1 Intrigo se ci va un altro
	if c == "tuek":
		for j in S["G"].size():
			if S["G"][j]["leader"] == "tuek" and S["G"][j]["tipo"] == "umano":
				if j == gi:
					fx_casella.append(["solari", 1])
				else:
					_intrigo(j, 1)
	# contratti completati su questa casella (presi prima di questo turno)
	for k in g["contratti"]:
		if Dati.contratto(k)["c"] == c:
			fx_casella.append(["_x", "completa", k])
	# Staban Tuek: chi spia una casella Creatore prende 1 spezia quando un altro ci va
	if c in DatiUp.CREATORI:
		for j in S["G"].size():
			if j != gi and S["G"][j]["leader"] == "staban" and S["G"][j]["tipo"] == "umano" and not spie_collegate(j, c).is_empty():
				S["G"][j]["spezia"] += 1
				_log("%s contrabbanda la spezia: 1 spezia." % S["G"][j]["nome"])
	var cornici := []
	if serve_spia:
		cornici.append({"g": gi, "fx": [["_x", "infiltra"]], "ctx": ctx.duplicate(true)})
	cornici.append({"g": gi, "fx": [["_x", "informazioni"]], "ctx": ctx.duplicate(true)})
	cornici.append({"g": gi, "fx": fx_casella, "ctx": ctx.duplicate(true)})
	cornici.append({"g": gi, "fx": Dati.carta(id).get("ag", []).duplicate(true), "ctx": ctx.duplicate(true)})
	if id2 != "":
		var c2: Dictionary = ctx.duplicate(true)
		c2["carta"] = id2
		c2["altra"] = id
		cornici.append({"g": gi, "fx": Dati.carta(id2).get("ag", []).duplicate(true), "ctx": c2})
	if g["leader"] == "jessica" and g["tipo"] == "umano" and d["ic"] in ["bg", "fremen"]:
		cornici.append({"g": gi, "fx": [["_x", "jessica"]], "ctx": ctx.duplicate(true)})
	var fine := [["_x", "schiera_se"], ["_x", "raccolte"]]
	if S["ix"]:
		fine.append(["sp", "imboscata_ora"])
	if S["imm"]:
		fine.append(["sp", "fine_innesti"])
	fine.append(["_x", "fine_azione"])
	cornici.append({"g": gi, "fx": fine, "ctx": ctx.duplicate(true)})
	cornici.reverse()
	for k in cornici:
		S["coda"].push_front(k)

func _passa_turno() -> void:
	var da: int = S["turno"]
	var gd: Dictionary = S["G"][da]
	gd["no_schiera"] = false
	gd["ignora_req_t"] = false
	# tessere girate solo per questo turno, Ilesa, Usurpare, Comandanti, turno in più (espansioni)
	for id in gd.get("tech_turno", []):
		gd["tech_girate"].erase(id)
	gd["tech_turno"] = []
	gd["ilesa_turni"] = int(gd.get("ilesa_turni", 0)) + 1
	if int(gd["ilesa_turni"]) >= 2:
		gd["ilesa_torna"] = ""
	var usu: String = str(gd.get("usurpata", ""))
	if usu != "":
		gd["usurpata"] = ""
		for zona in ["giocate", "mano", "scarti", "rivelate"]:
			if usu in gd[zona]:
				gd[zona].erase(usu)
				_log("%s: la carta usurpata (%s) viene eliminata." % [gd["nome"], Dati.carta(usu)["nome"]])
				break
	gd["puo_passare"] = false
	gd["sard_turno"] = false
	gd["sconto_sard"] = 0
	if gd["turno_extra"]:
		gd["turno_extra"] = false
		if not gd["rivelato"]:
			S["stadio"] = "inizio"
			return
	S["ultimo_agente"] = false
	var ordine: Array = S["ordine"]
	var n: int = ordine.size()
	var pos: int = ordine.find(da)
	for k in range(1, n + 1):
		var j: int = ordine[(pos + k) % n]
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

# ------------------------------------------------------------------ Rivelazione e acquisti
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
	g["pers"] = g["pers_bonus"] + (2 if g["consiglio"] else 0) + (1 if S["caselle"].has("assemblea") and gi in S["caselle"]["assemblea"] else 0) + (1 if g["nav_pers"] else 0)
	if S["ix"] and gi in S["caselle"]["negoziato"]:
		g["pers"] += 1
	if "pellicola_minimic" in g["tech"]:
		g["pers"] += 1
	g["comandi"] = []
	g["spezia_presa"] = 0
	g["turno_comb"] = false
	g["carte_spade"] = 0
	for k in ["recl", "dep", "schierate", "cor_recl", "sard_recl"]:
		g[k] = 0
	g["spia_turno"] = false
	g["scartato_fz"] = []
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

func acquisti(gi: int) -> Array:
	var l := []
	var g: Dictionary = S["G"][gi]
	for i in S["fila"].size():
		var id: String = S["fila"][i]
		var k: int = Dati.carta(id)["costo"]
		if k <= g["pers"]:
			l.append({"da": "fila", "i": i, "id": id, "costo": k})
	for id in ["preparare", "spezia_scorrere"]:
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
	# Immortalità: la fila dei Bene Tleilax si compra con gli esemplari
	if S["imm"]:
		for i in S["tl_fila"].size():
			if DatiImm.TLEILAXU[S["tl_fila"][i]]["tl"] <= g["esemplari"]:
				l.append({"da": "tl", "i": i, "id": S["tl_fila"][i], "costo": DatiImm.TLEILAXU[S["tl_fila"][i]]["tl"]})
		if g["esemplari"] >= 3:
			l.append({"da": "forze", "i": 0, "id": "forze", "costo": 3})
	return l

func _acquisisci(gi: int, id: String, in_cima: bool) -> void:
	var g: Dictionary = S["G"][gi]
	if in_cima:
		g["mazzo"].append(id)
	else:
		g["scarti"].append(id)
	_log("%s acquisisce %s." % [g["nome"], Dati.carta(id)["nome"]])
	_spingi(gi, Dati.carta(id).get("acq", []), {"carta": id})
	if g["chiamata"] and g["rivelato"]:
		_spingi(gi, [["truppe", 1]], {})
	if id == "spezia_scorrere":
		for k in g["contratti"].duplicate():
			if Dati.contratto(k)["c"] == "smf":
				_spingi(gi, [["_x", "completa", k]], {})
		if g["spia_gilda"]:
			for f in Dati.FAZIONI:
				if gi in S["spie"]["p_" + f]:
					_spingi(gi, [["infl", f]], {})

func _fine_rivelazione(gi: int) -> void:
	var g: Dictionary = S["G"][gi]
	g["chiamata"] = false
	g["spia_gilda"] = false
	super._fine_rivelazione(gi)

func _gioca_intrigo(gi: int, i: int) -> void:
	var g: Dictionary = S["G"][gi]
	var id: String = g["intrighi"][i]
	var d: Dictionary = Dati.intrigo(id)
	g["intrighi"].remove_at(i)
	S["scarti_intrighi"].append(id)
	_log("%s gioca l'Intrigo %s." % [g["nome"], d["nome"]])
	if d.has("costo"):
		_paga(gi, d["costo"])
	var comb: bool = S["fase"] == "combattimento"
	var fx: Array = d.get("fx_c", d.get("fx", [])) if comb else d.get("fx", [])
	_spingi(gi, fx, {"intrigo": id, "comb": comb})

func _intrighi_giocabili(gi: int, tipo: String) -> Array:
	var l := []
	var g: Dictionary = S["G"][gi]
	for i in super._intrighi_giocabili(gi, tipo):
		var d: Dictionary = Dati.intrigo(g["intrighi"][i])
		match d.get("cond", ""):
			"spezia_turno":
				if not (g["spezia_turno"] and S["turno"] == gi and S["fase"] == "agenti"): continue
			"schierate3":
				if g["schierate"] < 3 or S["turno"] != gi: continue
			"mano1":
				if g["mano"].is_empty(): continue
		if tipo == "C":
			match d.get("cond_c", ""):
				"vermi":
					if g["vermi"] <= 0: continue
				"spie2":
					if spie_sul_tabellone(gi) < 2: continue
		l.append(i)
	return l

func _unita_nel_conflitto(gi: int) -> int:
	# truppe, corazzate, Comandanti Sardaukar e Duncan (espansioni) più i vermi delle sabbie
	return super._unita_nel_conflitto(gi) + int(S["G"][gi]["vermi"])

func tc(gi: int) -> int:
	# per Bloodlines i Comandanti Sardaukar sono truppe
	return int(S["G"][gi]["conf"]) + int(S["G"][gi]["sard_conf"])

func forza(gi: int) -> int:
	var g: Dictionary = S["G"][gi]
	if _unita_nel_conflitto(gi) <= 0:
		return 0
	# truppe 2, corazzate 3, Comandanti 2 (4 per i Rivali) e Abilità, spade: come nel gioco base; più i vermi (3)
	var f: int = super.forza(gi) + int(g["vermi"]) * 3
	if g["sard_conf"] > 0 and "feroce" in g["abilita"]:
		var altri := false
		for j in _avversari(gi):
			if S["G"][j]["vermi"] > 0:
				altri = true
		f += 2 if altri else 1
	return f

## Il Conflitto attuale è protetto dal Muro Scudo?
func protetto() -> bool:
	return S["muro"] and Dati.conflitto(S["conflitto"]).get("luogo", "") in DatiUp.PROTETTE

func _vermi(gi: int, n: int) -> void:
	var g: Dictionary = S["G"][gi]
	if n <= 0:
		return
	if g["leader"] == "liet" and g["tipo"] == "umano":
		# Liet Kynes non evoca vermi: per ognuno elimina 1 carta, 1 spezia e 1 Intrigo (anche col Muro Scudo)
		_log("Liet Kynes odia il Creatore: niente vermi.")
		for k in n:
			_spingi(gi, [["elimina"], ["spezia", 1], ["intrigo", 1]], {})
		return
	if protetto():
		_log("Il Muro Scudo protegge il Conflitto: niente vermi.")
		return
	if g["no_schiera"]:
		return
	g["vermi"] += n
	g["schierate"] += n
	_log("%s evoca %s nel Conflitto." % [g["nome"], "un verme delle sabbie" if n == 1 else "%d vermi delle sabbie" % n])

# ------------------------------------------------------------------ influenza e punti
func _pv(gi: int, n: int) -> void:
	var g: Dictionary = S["G"][gi]
	if g["senza_punti"] and not S.get("_pv_alleanza", false):
		return
	g["pv"] = max(0, g["pv"] + n)

func _pv_alleanza(gi: int, n: int) -> void:
	S["_pv_alleanza"] = true
	_pv(gi, n)
	S["_pv_alleanza"] = false

func _influenza(gi: int, f: String, n: int) -> void:
	var g: Dictionary = S["G"][gi]
	var prima: int = g["infl"][f]
	var dopo: int = clamp(prima + n, 0, 6)
	g["infl"][f] = dopo
	if prima < 2 and dopo >= 2:
		_pv(gi, 1)
		if g["tipo"] == "umano" and g["leader"] == "margot" and f == "bg":
			_log("Lealtà: %s ottiene 2 spezia." % g["nome"])
			g["spezia"] += 2
		if g["tipo"] == "umano" and g["leader"] == "irulan" and f == "imp":
			_log("Diritto di nascita imperiale: %s pesca 1 Intrigo." % g["nome"])
			_intrigo(gi, 1)
		# Tessia Vernius (Ascesa di Ix): i Fiutaveleni a 2 influenza
		if f in g.get("fiuta", []) and g["tipo"] == "umano":
			g["fiuta"].erase(f)
			var quale: int = g["fiuta_n"]
			g["fiuta_n"] += 1
			_log("%s raggiunge il Fiutaveleni presso %s (%d di 4)." % [g["nome"], Dati.NOME_FAZIONE[f], quale + 1])
			match quale:
				0: _spingi(gi, [["scarta_per", 1, [["spezia", 1]]]], {})
				1: _spingi(gi, DatiUp.BONUS_INFLUENZA[f], {})
				2: _spingi(gi, [["infl", f]], {})
				_: _spingi(gi, DatiUp.BONUS_INFLUENZA[f] + [["infl", f]], {})
		# Timoniere Y'rkoon (Bloodlines): la prossima carta Navigazione
		if g["leader"] == "yrkoon" and g["tipo"] == "umano" and g["nav_giocate"] < g["nav"].size():
			var nid: String = g["nav"][g["nav_giocate"]]
			_log("%s gioca una carta Navigazione: %s." % [g["nome"], DatiBl.nav(nid)["testo"]])
			_spingi(gi, DatiBl.nav(nid)["fx"], {"fazione": f, "slot": g["nav_giocate"]})
			g["nav_giocate"] += 1
	if prima >= 2 and dopo < 2:
		_pv(gi, -1)
	if dopo != prima:
		_log("%s: influenza %d presso %s." % [g["nome"], dopo, Dati.NOME_FAZIONE[f]])
	if n > 0:
		if prima < 4 and dopo >= 4 and g["tipo"] == "umano":
			_spingi(gi, DatiUp.BONUS_INFLUENZA[f], {})
		if dopo >= 4:
			var h: int = S["alleanze"][f]
			if h == -1 or (h != gi and dopo > S["G"][h]["infl"][f]):
				if h != -1:
					_pv_alleanza(h, -1)
				S["alleanze"][f] = gi
				_pv_alleanza(gi, 1)
				_log("%s ottiene l'Alleanza con %s." % [g["nome"], Dati.NOME_FAZIONE[f]])
				for k in g["contratti"].duplicate():
					if Dati.contratto(k)["c"] == "alleanza":
						_completa(gi, k)
	elif n < 0 and S["alleanze"][f] == gi:
		var migliore := -1
		for j in S["G"].size():
			if j != gi and S["G"][j]["infl"][f] >= 4 and S["G"][j]["infl"][f] > dopo:
				if migliore == -1 or S["G"][j]["infl"][f] > S["G"][migliore]["infl"][f]:
					migliore = j
		if migliore != -1 or dopo < 4:
			_pv_alleanza(gi, -1)
			S["alleanze"][f] = migliore
			if migliore != -1:
				_pv_alleanza(migliore, 1)

## Il Rivale sceglie la fazione con meno influenza; a parità quella che viene prima nel suo ordine
func _fazione_rivale(gi: int, lista: Array) -> String:
	var g: Dictionary = S["G"][gi]
	var ordine: Array = Dati.leader(g["rivale"])["fz"]
	var meglio := ""
	for f in ordine:
		if not f in lista:
			continue
		if meglio == "" or g["infl"][f] < g["infl"][meglio]:
			meglio = f
	return meglio

func _fx_influenza(gi: int, chi: String, n: int) -> void:
	var g: Dictionary = S["G"][gi]
	if g["tipo"] == "rivale":
		var f := chi
		if chi.begins_with("fz"):
			f = Dati.leader(g["rivale"])["fz"][int(chi.substr(2)) - 1]
		elif not chi in Dati.FAZIONI:
			f = _fazione_rivale(gi, Dati.FAZIONI)
		_influenza(gi, f, n)
		return
	super._fx_influenza(gi, chi, n)

## Influenza che manca per prendere l'Alleanza (0 se ce l'ha già)
func _costo_alleanza(gi: int, f: String) -> int:
	var h: int = S["alleanze"][f]
	if h == gi:
		return 0
	var serve: int = 4 if h == -1 else int(S["G"][h]["infl"][f]) + 1
	return max(1, serve - int(S["G"][gi]["infl"][f]))

# ------------------------------------------------------------------ esecuzione degli effetti
func _cond(gi: int, c: String, ctx: Dictionary) -> bool:
	var g: Dictionary = S["G"][gi]
	var p := c.split(":")
	match p[0]:
		"spia_rich":
			return g["spia_turno"]
		"creatore":
			return g["creatore_turno"]
		"spie2":
			return spie_sul_tabellone(gi) >= 2
		"uncini":
			return g["uncini"]
		"seggio":
			return g["consiglio"]
		"maestro":
			return g["maestro"]
		"unita3":
			return _unita_nel_conflitto(gi) >= 3
		"contratti":
			return g["completati"].size() >= int(p[1])
		"spia_creatore":
			for k in DatiUp.CREATORI:
				if not spie_collegate(gi, k).is_empty():
					return true
			return false
		"scartato":
			return p[1] in g["scartato_fz"]
		"vermi":
			return int(g["vermi"]) > 0
		"contratto_fatto":
			return g.get("contratto_fatto", false)
		"alleanza":
			return ha_alleanza(gi, p[1] if p.size() > 1 else "")
	return super._cond(gi, c, ctx)

func _esegui(gi: int, f: Array, ctx: Dictionary) -> void:
	var g: Dictionary = S["G"][gi]
	var rivale: bool = g["tipo"] != "umano"
	match f[0]:
		"solari", "spezia", "acqua":
			if rivale and g["senza_punti"] and g["maestro"]:
				return
			var q: int = f[1]
			# Yuna Moritani: 1 solari in più quando ne ottiene nel suo turno
			if f[0] == "solari" and g["leader"] == "yuna" and not rivale and S["fase"] == "agenti" and S["turno"] == gi:
				q += 1
			g[f[0]] += q
			if f[0] == "spezia" and S["fase"] == "agenti" and S["turno"] == gi:
				g["spezia_turno"] = true
				g["spezia_raccolta"] += q
				_presa_spezia(gi, q)
			_log("%s ottiene %d %s." % [g["nome"], f[1], f[0]])
		"se":
			if _cond(gi, f[1], ctx):
				_spingi(gi, f[2], ctx)
		"paga":
			if rivale:
				if _puo_pagare(gi, f[1]):
					_paga(gi, f[1])
					_spingi(gi, f[2], ctx)
			else:
				super._esegui(gi, f, ctx)
		"truppe":
			var n: int = min(f[1], g["scorta"])
			g["scorta"] -= n
			if rivale and ctx.get("comb_rivale", false):
				g["conf"] += n
			else:
				g["guarn"] += n
				if ctx.get("turno", false) or (S["fase"] == "agenti" and S["turno"] == gi):
					g["recl"] += n
			if n > 0:
				_log("%s recluta %d truppe." % [g["nome"], n])
		"spia":
			_chiedi_spia(gi, f[1] if f.size() > 1 else [])
		"spia_libera":
			_chiedi_spia(gi, [], true)
		"spia_copertura":
			# Bloodlines: la Spia con copertura profonda può stare dove ci sono Spie avversarie
			_chiedi_spia(gi, f[1] if f.size() > 1 else [], true)
		"spia_qui":
			_chiedi_spia(gi, [], true, str(g["ultima_casella"]))
		"px":
			_px(gi, f[1], f[2], ctx)
		"per":
			var n := _quanti(gi, f[1], ctx)
			for k in n:
				_spingi(gi, f[2], ctx)
		"verme":
			_vermi(gi, f[1])
		"muro":
			if S["muro"]:
				if rivale:
					S["muro"] = false
					_log("%s distrugge il Muro Scudo." % g["nome"])
				else:
					_chiedi(gi, "muro", "Fai saltare il Muro Scudo? I vermi potranno arrivare in ogni Conflitto.", [{"t": "Sì, lo faccio saltare"}, {"t": "No"}])
		"uncini":
			if not g["uncini"]:
				g["uncini"] = true
				_log("%s prende gli Uncini da Creatore." % g["nome"])
		"contratto":
			_prendi_contratto(gi)
		"richiama_agente":
			if not rivale:
				var op := []
				for c in Dati.ordine_caselle():
					if gi in S["caselle"][c] and c != ctx.get("casella", ""):
						op.append({"t": Dati.casella(c)["nome"], "c": c})
				if not op.is_empty():
					_chiedi(gi, "richiama", "Richiama uno dei tuoi Agenti", op)
		"seggio":
			if not g["consiglio"]:
				g["consiglio"] = true
				_log("%s prende un seggio nel Gran Consiglio." % g["nome"])
		"schiera_ritira":
			var op := [{"t": "Niente"}]
			if g["guarn"] > 0:
				op.append({"t": "Schiera 1 truppa dalla guarnigione", "v": "schiera"})
			if g["conf"] > 0:
				op.append({"t": "Ritira 1 truppa dal Conflitto", "v": "ritira"})
			if op.size() > 1:
				_chiedi(gi, "schiera_ritira", "Lealtà Incrollabile", op)
		"scegli2":
			if rivale:
				var l: Array = Dati.FAZIONI.duplicate()
				for k in 2:
					var fz := _fazione_rivale(gi, l)
					l.erase(fz)
					_influenza(gi, fz, 1)
			else:
				super._esegui(gi, f, ctx)
		"anello":
			if rivale:
				_log("%s usa l'Anello con Sigillo." % g["nome"])
				_spingi(gi, Dati.leader(g["rivale"])["anello"], ctx)
		"pv":
			_pv(gi, f[1])
			_log("%s ottiene %d Punti Vittoria (totale %d)." % [g["nome"], f[1], g["pv"]])
		"sp":
			_speciale_up(gi, f, ctx)
		"_x":
			_flusso_up(gi, f, ctx)
		_:
			super._esegui(gi, f, ctx)

func _quanti(gi: int, che: String, ctx: Dictionary) -> int:
	var g: Dictionary = S["G"][gi]
	match che:
		"vermi":
			return g["vermi"]
		"imp_rivelate":
			var n := 0
			for id in g["rivelate"]:
				if "imp" in Dati.carta(id).get("fz", []):
					n += 1
			return n
		"fremen_gioco":
			return _in_gioco(gi, "fremen", ctx)
		"altre_spade":
			var n := 0
			for id in g["rivelate"]:
				if id == ctx.get("carta", ""):
					continue
				for x in Dati.carta(id).get("riv", []):
					if x[0] == "spade":
						n += 1
						break
			return n
		"contratti":
			return g["completati"].size()
	return 0

## Costo facoltativo con più parti: se si può pagare si chiede, poi si paga un pezzo alla volta
func _px_possibile(gi: int, costi: Dictionary, ctx: Dictionary) -> bool:
	var g: Dictionary = S["G"][gi]
	for k in costi:
		var n: int = costi[k]
		match k:
			"solari", "spezia", "acqua":
				if g[k] < n: return false
			"scarti":
				if g["mano"].size() < n: return false
			"spie":
				if spie_sul_tabellone(gi) < n: return false
			"elim_intrigo", "scarta_intrigo":
				if g["intrighi"].size() < n: return false
			"elimina":
				if g["mano"].size() + g["scarti"].size() + g["giocate"].size() + g["rivelate"].size() < n: return false
			"elim_imp":
				var c := 0
				for id in g["giocate"] + g["rivelate"]:
					if "imp" in Dati.carta(id).get("fz", []):
						c += 1
				if c - 1 < n: return false
			"elim_imp_mano":
				var c := 0
				for id in g["mano"]:
					if "imp" in Dati.carta(id).get("fz", []):
						c += 1
				if c < n: return false
			"elim_se":
				var id: String = ctx.get("carta", "")
				if not (id in g["giocate"] or id in g["rivelate"]): return false
			"ritira":
				if g["conf"] < n: return false
			"infl":
				var tot := 0
				for f in Dati.FAZIONI:
					tot += g["infl"][f]
				if tot < n: return false
	return true

func _testo_costi(costi: Dictionary) -> String:
	var p := []
	for k in costi:
		var n: int = costi[k]
		match k:
			"solari", "spezia", "acqua": p.append("%d %s" % [n, k])
			"scarti": p.append("scarta %d %s" % [n, "carta" if n == 1 else "carte"])
			"spie": p.append("richiama %d %s" % [n, "Spia" if n == 1 else "Spie"])
			"elim_intrigo": p.append("elimina 1 Intrigo")
			"scarta_intrigo": p.append("scarta 1 Intrigo")
			"elimina": p.append("elimina 1 carta")
			"elim_imp": p.append("elimina un'altra carta Imperatore in gioco")
			"elim_imp_mano": p.append("elimina una carta Imperatore dalla mano")
			"elim_se": p.append("elimina questa carta")
			"ritira": p.append("ritira %d %s" % [n, "truppa" if n == 1 else "truppe"])
			"infl": p.append("perdi %d influenza" % n)
	return ", ".join(p)

func _px(gi: int, costi: Dictionary, fx: Array, ctx: Dictionary) -> void:
	var g: Dictionary = S["G"][gi]
	if not _px_possibile(gi, costi, ctx):
		return
	if g["tipo"] != "umano":
		# i Rivali pagano sempre quando possono (per esempio le Spie della Battaglia per Arrakeen)
		_paga_px(gi, costi, fx, ctx)
		return
	var testo := testo_fx(fx)
	var dom := "%s per ottenere %s?" % [_maiuscola(_testo_costi(costi)), testo if testo != "" else "l'effetto"]
	if ctx.has("titolo"):
		dom = "%s: %s" % [ctx["titolo"], dom.substr(0, 1).to_lower() + dom.substr(1)]
	_chiedi(gi, "px", dom,
		[{"t": "Sì"}, {"t": "No"}], {"costi": costi, "fx": fx, "ctx": ctx})

func _paga_px(gi: int, costi: Dictionary, fx: Array, ctx: Dictionary) -> void:
	var g: Dictionary = S["G"][gi]
	var passi := []
	for k in costi:
		var n: int = costi[k]
		match k:
			"solari", "spezia", "acqua":
				g[k] -= n
			"elim_se":
				var id: String = ctx.get("carta", "")
				for zona in ["giocate", "rivelate"]:
					if id in g[zona]:
						g[zona].erase(id)
						_eliminata(gi, id)
						break
			_:
				for t in n:
					passi.append(["_x", "px_passo", k])
	_spingi(gi, passi + fx, ctx)

func _speciale_up(gi: int, f: Array, ctx: Dictionary) -> void:
	var g: Dictionary = S["G"][gi]
	var rivale: bool = g["tipo"] != "umano"
	match f[1]:
		"consiglio":
			if not g["consiglio"]:
				g["consiglio"] = true
				_log("%s prende un seggio nel Gran Consiglio." % g["nome"])
			else:
				_spingi(gi, [["spezia", 2], ["intrigo", 1], ["truppe", 3]], ctx)
		"maestro":
			g["maestro"] = true
			g["agenti"] += 1
			_log("%s ottiene il Maestro di Scherma: terzo Agente." % g["nome"])
		"sostegno":
			_spingi(gi, [["paga", {"solari": 2}, [["acqua", 1]]]], ctx)
		"raffineria":
			_spingi(gi, [["oppure", [["solari", 2]], [["paga_obbl", {"spezia": 1}, [["solari", 4]]]]]], ctx)
		"sietch":
			var a := [["acqua", 1], ["truppe", 1]]
			if not g["uncini"]:
				a = [["uncini"], ["truppe", 1], ["acqua", 1]]
			if S["muro"]:
				_chiedi(gi, "oppure", "Sietch Tabr: scegli 1 effetto", [{"t": "Uncini da Creatore, 1 truppa e 1 acqua" if not g["uncini"] else "1 truppa e 1 acqua", "fx": a},
					{"t": "1 acqua e fai saltare il Muro Scudo", "fx": [["acqua", 1], ["muro"]]}], {"ctx": ctx})
			else:
				_spingi(gi, a, ctx)
		"raccolta":
			var c: String = ctx["casella"]
			var bonus: int = S["bonus"][c]
			S["bonus"][c] = 0
			if g["doppia_bonus"]:
				bonus *= 2
			if bonus > 0:
				_spingi(gi, [["spezia", bonus]], ctx)
			var base: int = f[2]
			var v: int = Dati.casella(c).get("vermi", 0)
			if v > 0 and g["uncini"] and not protetto() and not g["no_schiera"]:
				_chiedi(gi, "oppure", "%s: spezia o vermi?" % Dati.casella(c)["nome"],
					[{"t": "%d spezia" % base, "fx": [["spezia", base]]}, {"t": "Evoca %s" % ("1 verme" if v == 1 else "%d vermi" % v), "fx": [["verme", v]]}], {"ctx": ctx})
			else:
				_spingi(gi, [["spezia", base]], ctx)
		"ruba_intrighi":
			for j in _avversari(gi):
				var a: Dictionary = S["G"][j]
				if a["intrighi"].size() >= 4:
					var k := _rnd(a["intrighi"].size())
					g["intrighi"].append(a["intrighi"][k])
					a["intrighi"].remove_at(k)
					_log("%s ruba un Intrigo a %s." % [g["nome"], a["nome"]])
		"anello":
			var ld: Dictionary = Dati.leader(g["leader"])
			if g["leader"] == "jessica" and g["rm"]:
				_log("%s usa l'Anello con Sigillo: %s." % [g["nome"], ld["an2"]])
				_spingi(gi, ld["anello2"], ctx)
			else:
				_log("%s usa l'Anello con Sigillo: %s." % [g["nome"], ld["an"]])
				_spingi(gi, ld["anello"], ctx)
		"torna_mano":
			var id: String = ctx.get("carta", "")
			if id in g["giocate"]:
				g["giocate"].erase(id)
				g["mano"].append(id)
				_log("%s riprende in mano %s." % [g["nome"], Dati.carta(id)["nome"]])
		"ignora_req", "doppia_bonus":
			pass
		"schiera_tutto":
			g["schiera_tutto"] = true
		"icone_battaglia":
			var fx := []
			for v in g["vinti"]:
				if v["su"]:
					match v["icona"]:
						"cryss": fx.append(["elimina"])
						"topo": fx.append(["spezia", 1])
						"orni": fx.append(["truppe", 1])
			_spingi(gi, fx, ctx)
		"infl_extra":
			var fz: String = g["fazione_turno"]
			if fz != "":
				_influenza(gi, fz, 1)
		"consigliere":
			var fz: String = g["fazione_turno"]
			if fz != "":
				_influenza(gi, fz, 1)
				var id: String = ctx.get("carta", "")
				if id in g["giocate"]:
					g["giocate"].erase(id)
					_eliminata(gi, id)
		"corrinth":
			var op := [{"t": "5 solari", "fx": [["solari", 5]]}]
			if not g["consiglio"] and g["solari"] >= 5:
				op.append({"t": "Paga 5 solari: prendi il tuo seggio nel Gran Consiglio", "fx": [["paga_obbl", {"solari": 5}, [["seggio"]]]]})
			if op.size() == 1:
				_spingi(gi, op[0]["fx"], ctx)
			else:
				_chiedi(gi, "oppure", "Città di Corrinth: scegli 1 effetto", op, {"ctx": ctx})
		"potere_deserto":
			if g["uncini"]:
				_spingi(gi, [["paga", {"acqua": 1}, [["verme", 1]]]], ctx)
		"guarda3":
			if g["mazzo"].size() >= 3:
				var tre: Array = g["mazzo"].slice(g["mazzo"].size() - 3)
				g["mazzo"].resize(g["mazzo"].size() - 3)
				var op := []
				for k in 3:
					op.append({"t": Dati.carta(tre[k])["nome"], "k": k, "carta": tre[k]})
				_chiedi(gi, "guarda3", "Lunga Vita ai Combattenti: quale carta peschi?", op, {"tre": tre})
		"acq_solari":
			var op := [{"t": "Nessuna carta"}]
			for k in S["fila"].size():
				var cid: String = S["fila"][k]
				if Dati.carta(cid)["costo"] <= g["solari"]:
					op.append({"t": "%s (%d solari)" % [Dati.carta(cid)["nome"], Dati.carta(cid)["costo"]], "da": "fila", "i": k, "id": cid, "carta": cid})
			for cid in ["preparare", "spezia_scorrere"]:
				if S["riserva"][cid] > 0 and Dati.carta(cid)["costo"] <= g["solari"]:
					op.append({"t": "%s (%d solari)" % [Dati.carta(cid)["nome"], Dati.carta(cid)["costo"]], "da": "ris", "i": 0, "id": cid, "carta": cid})
			if op.size() > 1:
				_chiedi(gi, "acq_carta", "Il Prezzo Non Conta: acquisisci in mano una carta pagando solari", op, {"solari": true, "mano": true})
		"acquisisci3":
			var op := [{"t": "Nessuna carta"}]
			for k in S["fila"].size():
				var cid: String = S["fila"][k]
				if Dati.carta(cid)["costo"] <= 3:
					op.append({"t": Dati.carta(cid)["nome"], "da": "fila", "i": k, "id": cid, "carta": cid})
			if S["riserva"]["preparare"] > 0:
				op.append({"t": Dati.carta("preparare")["nome"], "da": "ris", "i": 0, "id": "preparare", "carta": "preparare"})
			if op.size() > 1:
				_chiedi(gi, "acq_carta", "Acquisisci una carta di costo 3 o meno", op, {"solari": false, "mano": g["vermi"] > 0 and ctx.get("intrigo", "") == "timore"})
		"chiamata":
			g["chiamata"] = true
		"spia_gilda":
			g["spia_gilda"] = true
		"manipola":
			super._speciale(gi, f, ctx)
		"gira_icona":
			var quale: String = f[2]
			for v in g["vinti"]:
				if v["su"] and (_icona(gi, v) == quale or v["icona"] == "jolly"):
					v["su"] = false
					_log("%s gira una carta con l'icona %s." % [g["nome"], DatiUp.NOME_ICONA_BATTAGLIA[v["icona"]]])
					_spingi(gi, [["pv", 1]], ctx)
					break
		"alleanza_ombra":
			for fz in Dati.FAZIONI:
				var h: int = S["alleanze"][fz]
				if g["infl"][fz] >= 4 and h != -1 and h != gi:
					_spingi(gi, [["pv", 1]], ctx)
					break
		"commercio_sicuro":
			var n := 0
			for zona in ["mazzo", "mano", "scarti", "giocate", "rivelate"]:
				n += g[zona].count("spezia_scorrere")
			if n >= 2:
				_spingi(gi, [["pv", 1], ["spezia", 2]], ctx)
		"addestramento":
			var va: Array = DatiUp.PISTA_FEYD[g["feyd"]]["va"]
			if va.size() == 1:
				_avanza_feyd(gi, va[0])
			elif va.size() > 1:
				var op := []
				for k in va:
					op.append({"t": _maiuscola(testo_fx(DatiUp.PISTA_FEYD[k]["fx"])) if testo_fx(DatiUp.PISTA_FEYD[k]["fx"]) != "" else "Avanza", "k": k})
				_chiedi(gi, "feyd", "Addestramento personale: dove sposti Feyd?", op)
		"cronista":
			var op := [{"t": "Niente"}]
			for k in S["fila"].size():
				if Dati.carta(S["fila"][k])["costo"] == 1:
					op.append({"t": "Acquisisci in mano " + Dati.carta(S["fila"][k])["nome"], "v": "acq", "i": k, "carta": S["fila"][k]})
			var visti := {}
			for id in g["mano"]:
				if not visti.has(id):
					visti[id] = true
					op.append({"t": "Elimina dalla mano " + Dati.carta(id)["nome"], "v": "elim", "id": id, "carta": id})
			if op.size() > 1:
				_chiedi(gi, "cronista", "L'intuito della cronista", op)
		"memoria":
			if g["scorta"] > 0:
				g["scorta"] -= 1
				g["memorie"] += 1
				_log("%s: una truppa diventa una memoria (%d)." % [g["nome"], g["memorie"]])
		"rete_invisibile":
			_chiedi_spia(gi, [], false, "", "rete")
		"imperatore":
			g["no_schiera"] = true
		"muro_se_uncini":
			if g["uncini"] and S["muro"]:
				S["muro"] = false
				_log("%s distrugge il Muro Scudo." % g["nome"])
		"guerra_santa":
			for j in _avversari(gi):
				var h: Dictionary = S["G"][j]
				if h["guarn"] > 0:
					h["guarn"] -= 1
					h["scorta"] += 1
					_log("%s perde una truppa (Guerra Santa)." % h["nome"])
			_sposta_spie_avversarie(gi)
		"sposta_spie":
			_sposta_spie_avversarie(gi)
		"completa_uno":
			if not rivale and not g["contratti"].is_empty():
				var op := []
				for k in g["contratti"]:
					op.append({"t": testo_contratto(k), "k": k})
				_chiedi(gi, "completa_uno", "Quale contratto completi?", op)
		"gira_due":
			var su := []
			for v in g["vinti"]:
				if v["su"]:
					su.append(v)
			if su.size() >= 2:
				su[0]["su"] = false
				su[1]["su"] = false
				_log("%s gira due carte Conflitto (Afferrare Arrakis)." % g["nome"])
				_spingi(gi, [["pv", 1]], ctx)
		"ignora_req_turno":
			g["ignora_req_t"] = true
			_log("%s ignora i requisiti di influenza in questo turno." % g["nome"])
		"negoziazione_coercitiva":
			if not rivale:
				var tre := []
				for k in S["contratti_mazzo"].slice(0, 3):
					tre.append(k)
				for k in tre:
					S["contratti_mazzo"].erase(k)
				if tre.size() == 1:
					g["contratti"].append(tre[0])
				elif tre.size() > 1:
					var op := []
					for k in tre:
						op.append({"t": testo_contratto(k), "k": k})
					_chiedi(gi, "negoziazione", "Quale contratto prendi? Gli altri sono eliminati.", op)
		"giudice":
			var c: String = g["ultima_casella"]
			if c != "" and c in Dati.ordine_caselle():
				match Dati.casella(c)["ic"]:
					"land":
						if g["infl"]["imp"] >= 2:
							_spingi(gi, [["acqua", 1]], ctx)
					"citta":
						_spingi(gi, [["solari", 1]], ctx)
					"spezia":
						_spingi(gi, [["spezia", 1]], ctx)
		"spezia_da_tutti":
			for j in _avversari(gi):
				if S["G"][j]["spezia"] > 0:
					S["G"][j]["spezia"] -= 1
					g["spezia"] += 1
					_log("%s prende 1 spezia da %s." % [g["nome"], S["G"][j]["nome"]])
		"alleanza_vicina":
			var n: int = f[2]
			var l := []
			for fz in Dati.FAZIONI:
				var cst := _costo_alleanza(gi, fz)
				if S["alleanze"][fz] != gi and cst <= n:
					l.append(fz)
			if l.is_empty():
				l = Dati.FAZIONI.duplicate()
			_influenza(gi, _fazione_rivale(gi, l), n)
		"infl_massima":
			var ordine: Array = Dati.leader(g["rivale"])["fz"]
			var meglio: String = ordine[0]
			for fz in ordine:
				if g["infl"][fz] > g["infl"][meglio]:
					meglio = fz
			_influenza(gi, meglio, 1)
		"brutalita":
			_spingi(gi, [["truppe", 2 if ha_alleanza(gi) else 1]], ctx)
		"droni_spia":
			if g["spia_turno"] and not rivale:
				_spingi(gi, [["elimina"]], ctx)
		"armi_vietate":
			if rivale:
				g["spade"] += 3
			else:
				_chiedi(gi, "armi_vietate", "Armi Proibite: cosa scegli?", [{"t": "3 spade e perdi 1 influenza", "v": "spade"}, {"t": "Perdi tutta la spezia ed elimina la tessera", "v": "via"}])
		_:
			super._speciale(gi, f, ctx)

func _avanza_feyd(gi: int, k: int) -> void:
	var g: Dictionary = S["G"][gi]
	g["feyd"] = k
	_log("%s avanza sulla pista di Addestramento." % g["nome"])
	_spingi(gi, DatiUp.PISTA_FEYD[k]["fx"], {})

# ------------------------------------------------------------------ contratti della CHOAM
func _prendi_contratto(gi: int) -> void:
	var g: Dictionary = S["G"][gi]
	if not S["choam"] or g["tipo"] != "umano":
		_spingi(gi, [["solari", 2]], {})
		return
	var op := []
	for k in S["contratti_fila"].size():
		var id: String = S["contratti_fila"][k]
		op.append({"t": testo_contratto(id), "id": id, "da": "fila", "contratto": id})
	if g["leader"] == "shaddam":
		for id in S["contratti_sard"]:
			op.append({"t": testo_contratto(id), "id": id, "da": "sard", "contratto": id})
	if op.is_empty():
		_spingi(gi, [["solari", 2]], {})
	elif op.size() == 1:
		_risposta({"per": gi, "k": "contratto", "op": op, "dati": {}}, 0)
	else:
		_chiedi(gi, "contratto", "Prendi un contratto della CHOAM", op)

static func testo_contratto(id: String) -> String:
	var d: Dictionary = Dati.contratto(id)
	var dove := ""
	match d["c"]:
		"": dove = "subito"
		"smf": dove = "acquisire La Spezia Deve Scorrere"
		"raccolta3": dove = "raccogliere 3+ spezia"
		"alleanza": dove = "ottenere un'Alleanza"
		"raccolta4": dove = "raccogliere 4+ spezia"
		_: dove = Dati.casella(d["c"])["nome"]
	return "%s: %s" % [dove, testo_fx(d["fx"])]

func _completa(gi: int, id: String) -> void:
	var g: Dictionary = S["G"][gi]
	if not id in g["contratti"]:
		return
	g["contratti"].erase(id)
	g["completati"].append(id)
	g["contratto_fatto"] = true
	_log("%s completa un contratto (%s)." % [g["nome"], testo_contratto(id)])
	_spingi(gi, Dati.contratto(id)["fx"], {})
	if "trasporti_choam" in g["tech"] and g["tipo"] == "umano":
		_pesca(gi, 1)
		_log("%s: Trasporti CHOAM, pesca 1 carta." % g["nome"])

# ------------------------------------------------------------------ risposte alle scelte
func _risposta(att: Dictionary, i: int) -> void:
	var gi: int = att["per"]
	var g: Dictionary = S["G"][gi]
	var o: Dictionary = att["op"][i]
	var d: Dictionary = att.get("dati", {})
	match att["k"]:
		"spia_metti":
			_metti_spia(gi, o["p"])
			if d.get("dopo", "") == "rete":
				# Rete invisibile di Staban Tuek
				var collegate: Array = Dati.posti()[o["p"]]["c"]
				var ic: String = Dati.casella(collegate[0])["ic"]
				if ic == "land":
					_spingi(gi, [["paga", {"spezia": 1}, [["solari", 3]]]], {})
				elif ic in Dati.FAZIONI:
					_spingi(gi, [["paga", {"solari": 2}, [["intrigo", 1]]]], {})
		"spia_libera":
			_togli_spia(gi, o["p"])
			_chiedi_spia(gi, d["filtro"], d["condivisa"], d["qui"], d.get("dopo", ""))
		"spia_richiama":
			_togli_spia(gi, o["p"])
			g["spia_turno"] = true
			_log("%s richiama la Spia da %s." % [g["nome"], nome_posto(o["p"])])
			if d["resto"] > 1:
				_chiedi_richiamo(gi, d["resto"] - 1, "Quale altra Spia richiami?")
		"infiltra":
			_togli_spia(gi, o["p"])
			g["spia_turno"] = true
			_log("%s infiltra la casella richiamando la Spia da %s." % [g["nome"], nome_posto(o["p"])])
		"informazioni":
			if o.has("p"):
				_togli_spia(gi, o["p"])
				g["spia_turno"] = true
				_log("%s raccoglie informazioni: richiama la Spia da %s e pesca 1 carta." % [g["nome"], nome_posto(o["p"])])
				_pesca(gi, 1)
		"px":
			if i == 0:
				_paga_px(gi, d["costi"], d["fx"], d["ctx"])
		"px_passo":
			_px_applica(gi, d["k"], o)
		"muro":
			if i == 0 and S["muro"]:
				S["muro"] = false
				_log("%s fa saltare il Muro Scudo." % g["nome"])
		"contratto_ix":
			var id: String = o["id"]
			g["contratti"].append(id)
			_log("%s inizia con il contratto: %s." % [g["nome"], testo_contratto(id)])
		"completa_uno":
			_completa(gi, o["k"])
		"negoziazione":
			g["contratti"].append(o["k"])
			_log("%s prende un contratto: %s." % [g["nome"], testo_contratto(o["k"])])
		"contratto":
			var id: String = o["id"]
			if o["da"] == "fila":
				S["contratti_fila"].erase(id)
				_rifornisci_contratti()
			else:
				S["contratti_sard"].erase(id)
			g["contratti"].append(id)
			_log("%s prende un contratto: %s." % [g["nome"], testo_contratto(id)])
			if Dati.contratto(id)["c"] == "":
				_completa(gi, id)
		"schiera_ritira":
			match o.get("v", ""):
				"schiera":
					_schiera(gi, 1)
				"ritira":
					_togli_conf(gi, 1, "guarn")
		"guarda3":
			var tre: Array = d["tre"]
			g["mano"].append(tre[o["k"]])
			var resto := []
			for k in 3:
				if k != o["k"]:
					resto.append(tre[k])
			_chiedi(gi, "guarda3b", "Quale carta elimini? L'altra va negli scarti.", [{"t": Dati.carta(resto[0])["nome"], "k": 0, "carta": resto[0]}, {"t": Dati.carta(resto[1])["nome"], "k": 1, "carta": resto[1]}], {"resto": resto})
		"guarda3b":
			var resto: Array = d["resto"]
			_eliminata(gi, resto[o["k"]])
			g["scarti"].append(resto[1 - int(o["k"])])
		"acq_carta":
			if o.has("id"):
				var id: String = o["id"]
				if o["da"] == "fila":
					S["fila"].remove_at(o["i"])
					if not S["impero"].is_empty():
						S["fila"].insert(o["i"], S["impero"].pop_back())
				else:
					S["riserva"][id] -= 1
				if d.get("solari", false):
					g["solari"] -= Dati.carta(id)["costo"]
				_acquisisci(gi, id, false)
				if d.get("mano", false):
					g["scarti"].erase(id)
					g["mano"].append(id)
		"feyd":
			_avanza_feyd(gi, o["k"])
		"cronista":
			match o.get("v", ""):
				"acq":
					var id: String = S["fila"][o["i"]]
					S["fila"].remove_at(o["i"])
					if not S["impero"].is_empty():
						S["fila"].insert(o["i"], S["impero"].pop_back())
					_acquisisci(gi, id, false)
					g["scarti"].erase(id)
					g["mano"].append(id)
				"elim":
					g["mano"].erase(o["id"])
					_eliminata(gi, o["id"])
					if Dati.carta(o["id"]).get("costo", 0) >= 1:
						_spingi(gi, [["spezia", 2]], {})
		"jessica":
			match o.get("v", ""):
				"memorie":
					var n: int = g["memorie"]
					g["memorie"] = 0
					g["scorta"] += n
					g["rm"] = true
					_pesca(gi, n)
					_log("Altre memorie: %s riprende %d memorie, pesca %d carte e diventa la Reverenda Madre Jessica." % [g["nome"], n, n])
				"ripeti":
					g["acqua"] -= 1
					g["rm_usata"] = true
					_log("Reverenda Madre: %s spende 1 acqua e ripete gli effetti della casella." % g["nome"])
					_spingi(gi, Dati.casella(d["c"])["fx"].duplicate(true), d["ctx"])
		"armi_vietate":
			if o.get("v", "") == "spade":
				g["spade"] += 3
				_log("%s: Armi Proibite, 3 spade." % g["nome"])
				var op := []
				for fz in Dati.FAZIONI:
					if g["infl"][fz] > 0:
						op.append({"t": "Perdi 1 influenza %s" % Dati.NOME_FAZIONE[fz], "f": fz})
				if op.size() == 1:
					_influenza(gi, op[0]["f"], -1)
				elif not op.is_empty():
					_chiedi(gi, "armi_infl", "Armi Proibite: presso quale Fazione perdi 1 influenza?", op)
			else:
				_log("%s perde %d spezia ed elimina Armi Proibite." % [g["nome"], g["spezia"]])
				g["spezia"] = 0
				g["tech"].erase("armi_vietate")
		"armi_infl":
			_influenza(gi, o["f"], -1)
		_:
			super._risposta(att, i)

## Un pezzo del costo facoltativo (carte da scartare, Spie da richiamare...): chiede quale
func _px_chiedi(gi: int, k: String, ctx: Dictionary) -> void:
	var g: Dictionary = S["G"][gi]
	var op := []
	var titolo := ""
	match k:
		"scarti":
			titolo = "Quale carta scarti?"
			var visti := {}
			for id in g["mano"]:
				if not visti.has(id):
					visti[id] = true
					op.append({"t": Dati.carta(id)["nome"], "id": id, "carta": id})
		"spie":
			titolo = "Quale Spia richiami?"
			for p in posti_di(gi):
				op.append({"t": nome_posto(p), "p": p, "posto": p})
		"elim_intrigo", "scarta_intrigo":
			titolo = "Quale Intrigo %s?" % ("elimini" if k == "elim_intrigo" else "scarti")
			for j in g["intrighi"].size():
				op.append({"t": Dati.intrigo(g["intrighi"][j])["nome"], "j": j, "intrigo": g["intrighi"][j]})
		"elimina":
			titolo = "Quale carta elimini?"
			for zona in ["mano", "scarti", "giocate", "rivelate"]:
				var visti := {}
				for id in g[zona]:
					if not visti.has(id):
						visti[id] = true
						op.append({"t": Dati.carta(id)["nome"] + {"mano": " (mano)", "scarti": " (scarti)", "giocate": " (in gioco)", "rivelate": " (in gioco)"}[zona], "zona": zona, "id": id, "carta": id})
		"elim_imp":
			titolo = "Quale altra carta Imperatore elimini?"
			var saltata := false
			for zona in ["giocate", "rivelate"]:
				for id in g[zona]:
					if "imp" in Dati.carta(id).get("fz", []):
						if id == ctx.get("carta", "") and not saltata:
							saltata = true
							continue
						op.append({"t": Dati.carta(id)["nome"], "zona": zona, "id": id, "carta": id})
		"elim_imp_mano":
			titolo = "Quale carta Imperatore elimini dalla mano?"
			for id in g["mano"]:
				if "imp" in Dati.carta(id).get("fz", []):
					op.append({"t": Dati.carta(id)["nome"], "zona": "mano", "id": id, "carta": id})
		"ritira":
			_togli_conf(gi, 1, "guarn")
			return
		"infl":
			titolo = "Presso quale fazione perdi 1 influenza?"
			for f in Dati.FAZIONI:
				if g["infl"][f] > 0:
					op.append({"t": Dati.NOME_FAZIONE[f], "f": f})
	if op.size() == 1:
		_px_applica(gi, k, op[0])
	elif op.size() > 1:
		_chiedi(gi, "px_passo", titolo, op, {"k": k})

func _px_applica(gi: int, k: String, o: Dictionary) -> void:
	var g: Dictionary = S["G"][gi]
	match k:
		"scarti":
			g["mano"].erase(o["id"])
			g["scarti"].append(o["id"])
			for fz in Dati.carta(o["id"]).get("fz", []):
				g["scartato_fz"].append(fz)
			_log("%s scarta %s." % [g["nome"], Dati.carta(o["id"])["nome"]])
			_scartata(gi, o["id"])
		"spie":
			_togli_spia(gi, o["p"])
			g["spia_turno"] = true
			_log("%s richiama la Spia da %s." % [g["nome"], nome_posto(o["p"])])
		"elim_intrigo":
			var id: String = g["intrighi"][o["j"]]
			g["intrighi"].remove_at(o["j"])
			_log("%s elimina l'Intrigo %s." % [g["nome"], Dati.intrigo(id)["nome"]])
		"scarta_intrigo":
			var id: String = g["intrighi"][o["j"]]
			g["intrighi"].remove_at(o["j"])
			S["scarti_intrighi"].append(id)
			_log("%s scarta l'Intrigo %s." % [g["nome"], Dati.intrigo(id)["nome"]])
		"elimina", "elim_imp", "elim_imp_mano":
			g[o["zona"]].erase(o["id"])
			_eliminata(gi, o["id"])
		"infl":
			_influenza(gi, o["f"], -1)

# ------------------------------------------------------------------ passi del flusso
func _flusso_up(gi: int, f: Array, ctx: Dictionary) -> void:
	var g: Dictionary = S["G"][gi]
	match f[1]:
		"px_passo":
			_px_chiedi(gi, f[2], ctx)
		"chiedi_contratto_ix":
			_chiedi(gi, "contratto_ix", "Ascesa di Ix: con quale contratto della CHOAM cominci?", f[2])
		"completa":
			_completa(gi, f[2])
		"infiltra":
			var posti := spie_collegate(gi, ctx["casella"])
			if posti.size() == 1:
				_risposta({"per": gi, "k": "infiltra", "op": [{"p": posti[0]}], "dati": {}}, 0)
			elif posti.size() > 1:
				var op := []
				for p in posti:
					op.append({"t": nome_posto(p), "p": p, "posto": p})
				_chiedi(gi, "infiltra", "Infiltrarsi: quale Spia richiami?", op)
		"informazioni":
			var posti := spie_collegate(gi, ctx["casella"])
			if g["tipo"] == "umano" and not posti.is_empty():
				var op := [{"t": "No, tengo le Spie"}]
				for p in posti:
					op.append({"t": "Richiama la Spia da %s e pesca 1 carta" % nome_posto(p), "p": p, "posto": p})
				_chiedi(gi, "informazioni", "Raccogliere informazioni?", op)
		"schiera_se":
			if g["no_schiera"]:
				return
			var comb_qui: bool = Dati.casella(ctx["casella"]).get("comb", false) or g["combatti"]
			if comb_qui or g["schiera_tutto"]:
				g["turno_comb"] = true
				# dopo le truppe: corazzate (Ascesa di Ix) e Comandanti Sardaukar (Bloodlines), sempre al massimo 2 unità dalla guarnigione
				if comb_qui and (S["ix"] or S["bl"]):
					_spingi(gi, [["schiera_cor"], ["_x", "schiera_sard"]], ctx)
				var da_guarn: int = min(2 - int(g.get("dep", 0)), g["guarn"] - g["recl"])
				var massimo: int = min(g["guarn"], g["recl"] + max(0, da_guarn))
				if g["schiera_tutto"] and not comb_qui:
					massimo = min(g["guarn"], g["recl"])
				if massimo > 0:
					_chiedi(gi, "schiera", "Quante truppe schieri nel Conflitto?", _numeri(0, massimo), {"lim": true})
		"raccolte":
			# contratti di raccolta: inviato un Agente su una casella Creatore e raccolta abbastanza spezia
			if g["creatore_turno"]:
				for k in ctx.get("contratti", []):
					var cc: String = Dati.contratto(k)["c"]
					if (cc == "raccolta3" and g["spezia_raccolta"] >= 3) or (cc == "raccolta4" and g["spezia_raccolta"] >= 4):
						_completa(gi, k)
		"jessica":
			var c: String = ctx["casella"]
			var op := [{"t": "No"}]
			if not g["rm"] and Dati.casella(c)["ic"] == "bg" and g["memorie"] > 0:
				op.append({"t": "Altre memorie: riprendi %d memorie e pesca %d carte, poi diventi la Reverenda Madre" % [g["memorie"], g["memorie"]], "v": "memorie"})
			if g["rm"] and not g["rm_usata"] and g["acqua"] >= 1:
				op.append({"t": "Reverenda Madre: spendi 1 acqua per ripetere gli effetti della casella", "v": "ripeti"})
			if op.size() > 1:
				_chiedi(gi, "jessica", "Lady Jessica", op, {"c": c, "ctx": ctx})
		"fine_azione":
			S["stadio"] = "dopo"
			g["schiera_tutto"] = false
			g["doppia_bonus"] = false
		"dopo_rivela":
			if g["tipo"] == "umano":
				if g["leader"] == "muaddib" and g["vermi"] > 0:
					_log("Nemico imprevedibile: %s pesca 1 Intrigo." % g["nome"])
					_intrigo(gi, 1)
				if g["leader"] == "gurney" and forza(gi) >= 6:
					_log("Sempre sorridente: %s ottiene 1 persuasione." % g["nome"])
					g["pers"] += 1
				if g["leader"] == "amber" and g["conf"] > 0:
					_chiedi(gi, "schiera_ritira", "Esploratori del deserto: ritiri una truppa?", [{"t": "No"}, {"t": "Ritira 1 truppa", "v": "ritira"}])
				if g["leader"] == "feyd" and spie_sul_tabellone(gi) > 0:
					_spingi(gi, [["px", {"spie": 1}, [["spade", 2]]]], {"titolo": "Forza subdola"})
			# tessere di Ix e di Bloodlines, Comando e Abilità dei Comandanti, Armand Ecaz (come nel gioco base)
			_flusso_ix(gi, f, ctx)
			_tech_rivelazione(gi)
		"vinto":
			var cid: String = S["conflitto"]
			var ic: String = Dati.conflitto(cid)["icona"]
			g["vinti"].append({"id": cid, "icona": ic, "su": true})
			if "matrice_planetaria" in g["tech"] and g["tipo"] == "umano":
				_pesca(gi, 1)
				_log("%s: Matrice Planetaria, pesca 1 carta." % g["nome"])
			if "trappole_vento" in g["tech"]:
				g["acqua"] += 1
				_log("%s: Trappole a Vento, 1 acqua." % g["nome"])
			if g["spinta"]:
				g["solari"] += 2
			if "flotta_ornitotteri" in g["tech"] and ic != "jolly":
				ic = "orni"
			if ic != "jolly":
				for v in g["vinti"]:
					if v["su"] and _icona(gi, v) == ic and v["id"] != cid:
						v["su"] = false
						g["vinti"][-1]["su"] = false
						_log("%s abbina due icone %s: 1 Punto Vittoria." % [g["nome"], DatiUp.NOME_ICONA_BATTAGLIA[ic]])
						_pv(gi, 1)
						break
		"dopo_conflitto":
			# corazzate (Ascesa di Ix): tornano in guarnigione, quella del vincitore prende il controllo di una casella
			if S["ix"]:
				_corazzate_dopo(gi)
			else:
				S["coda"].push_front({"g": 0, "fx": [["_x", "dopo_conflitto2"]], "ctx": {}})
		"dopo_conflitto2":
			# truppe, Comandanti e vermi lasciano il Conflitto; i Rivali spendono (gioco base per il resto)
			for j in S["G"].size():
				S["G"][j]["vermi"] = 0
				# i Comandanti dei Rivali tornano nella scatola
				if S["G"][j]["tipo"] == "rivale":
					S["G"][j]["sard_conf"] = 0
			super._flusso(gi, f, ctx)
		"rivale_spende":
			_rivale_spende(gi)
		"rivale_fine":
			if g["agenti"] <= 0 and g["tipo"] == "rivale":
				if "deposito_addestramento" in g["tech"]:
					g["spade"] += 2
				if "baia_consegna" in g["tech"]:
					g["solari"] += 2
			_passa_turno()
		"turno_rivale":
			_turno_rivale(gi)
		"nuovo_round":
			_nuovo_round()
		"fine_partita":
			_fine_partita()
		_:
			super._flusso(gi, f, ctx)

# ------------------------------------------------------------------ Rivali
func _turno_rivale(gi: int) -> void:
	var g: Dictionary = S["G"][gi]
	if g["agenti"] <= 0:
		_passa_turno()
		return
	for tentativo in 80:
		var i := _pesca_hagal()
		if i == 301:
			# Acquisire Tecnologia: solo con il Maestro di Scherma, poi si rivela un'altra carta
			if g["maestro"]:
				_rivale_tech_bl(gi)
			continue
		var h: Dictionary = Dati.hagal(i)
		var c: String = h["c"]
		var hfx: Array = h["fx"]
		if i >= 100:
			# carte Hagal di Ascesa di Ix, Immortalità e Bloodlines (supplemento Rivali di Uprising)
			if c == "spedizioni" and g["infl"]["gilda"] < 2:
				if not h.has("alt"):
					continue
				c = h["alt"]
				hfx = h["alt_fx"]
			if c == "cantiere" and g["cor_scorta"] <= 0:
				continue
			if c == "tuek" and (not S["tuek"] or S["bonus"].get("tuek", 0) <= 0):
				continue
			if c == "carthag":
				# niente Carthag in Uprising: ignora casella e truppa, fa il resto e rivela un'altra carta
				var resto := []
				for x in hfx:
					if x[0] != "truppe":
						resto.append(x)
				_spingi(gi, resto + [["_x", "turno_rivale"]], {"comb_rivale": false})
				return
		match c:
			"spia_spezia", "spia_citta", "spia_land":
				# la Spia non costa l'Agente: dopo (ed eventualmente dopo il Piano) si rivela un'altra carta
				_spingi(gi, [["_x", "turno_rivale"]], {})
				_spia_rivale(gi, c)
				return
			"contratto_sped":
				if g["infl"]["gilda"] >= 2:
					c = "spedizioni"
					hfx = h["fx_sped"]
				else:
					c = "contratto"
			"forniture_hl":
				if Dati.conflitto(S["conflitto"])["liv"] >= 3:
					c = "transatlantico"
					hfx = h["fx3"]
				else:
					c = "forniture"
			"hagga_bacino":
				if S["bonus"]["hagga"] <= 0 and S["bonus"]["bacino"] <= 0:
					continue
				c = "hagga" if S["bonus"]["hagga"] >= S["bonus"]["bacino"] else "bacino"
			"distesa":
				if S["bonus"]["distesa"] <= 0:
					continue
		if h.has("req") and g["infl"][h["req"][0]] < h["req"][1]:
			continue
		if not S["caselle"][c].is_empty():
			continue
		# Politica accorta (Mentat e oltre): ignora le caselle di fazione gratuite in certi casi
		if not Dati.casella(c).is_empty() and S["esperto"] and c in ["servizio", "forniture", "segreti", "fremkit"]:
			var fz: String = Dati.casella(c)["ic"]
			var capo := 0
			for j in _avversari(gi):
				capo = max(capo, S["G"][j]["infl"][fz])
			if (S["alleanze"][fz] == gi and g["infl"][fz] >= capo + 1) or (g["infl"][fz] >= 2 and g["infl"][fz] <= capo - 2):
				continue
		g["agenti"] -= 1
		S["caselle"][c].append(gi)
		var d: Dictionary = Dati.casella(c)
		_log("%s invia un Agente a %s." % [g["nome"], d["nome"]])
		_bonus_controllo(c)
		if c in DatiUp.CREATORI:
			for j in S["G"].size():
				if j != gi and S["G"][j]["leader"] == "staban" and S["G"][j]["tipo"] == "umano" and not spie_collegate(j, c).is_empty():
					S["G"][j]["spezia"] += 1
		var comb: bool = d.get("comb", false)
		# Comandanti Sardaukar (Bloodlines): solo dopo il Maestro di Scherma; a due giocatori il Rivale lo toglie e basta
		if c in S["sard_caselle"] and g["maestro"]:
			if S["modo"] != "solitario":
				S["sard_caselle"].erase(c)
				_log("%s toglie il Comandante Sardaukar da %s." % [g["nome"], d["nome"]])
			elif g["solari"] >= 2:
				g["solari"] -= 2
				S["sard_caselle"].erase(c)
				g["sard_guarn"] += 1
				_log("%s paga 2 solari per il Comandante Sardaukar." % g["nome"])
		var fx: Array = hfx.duplicate(true)
		# caselle Creatore: la spezia bonus sempre; con gli Uncini i vermi, altrimenti la spezia di base
		if c in DatiUp.CREATORI:
			var bonus: int = S["bonus"][c]
			S["bonus"][c] = 0
			var v: int = d.get("vermi", 0)
			var base: int = d["fx"][0][2]
			if v > 0 and g["uncini"] and not protetto():
				_vermi(gi, v)
				fx.push_front(["spezia", bonus])
			else:
				fx.push_front(["spezia", bonus + base])
		# Schieramento esperto: nei Conflitti I e II non schiera truppe se è avanti di 3 unità
		var schiera := comb
		if comb and S["esperto"] and Dati.conflitto(S["conflitto"])["liv"] < 3:
			var altri := 0
			for j in _avversari(gi):
				altri = max(altri, _unita_nel_conflitto(j))
			if _unita_nel_conflitto(gi) >= altri + 3:
				schiera = false
		fx.append(["_x", "rivale_spende"])
		fx.append(["_x", "rivale_fine"])
		_spingi(gi, fx, {"comb_rivale": schiera, "casella": c})
		if schiera:
			# corazzate tutte; poi 2 unità dalla guarnigione, prima i Comandanti Sardaukar
			g["cor_conf"] += g["cor_guarn"]
			g["cor_guarn"] = 0
			var n_s: int = min(2, int(g["sard_guarn"]))
			g["sard_guarn"] -= n_s
			g["sard_conf"] += n_s
			var n: int = min(2 - n_s, g["guarn"])
			g["guarn"] -= n
			g["conf"] += n
			if n + n_s > 0:
				_log("%s schiera %d unità dalla guarnigione." % [g["nome"], n + n_s])
		return
	g["agenti"] = 0
	_passa_turno()

## Spia del Rivale: sui posti indicati dalla carta Hagal, altrimenti sul primo posto di fazione libero del suo ordine
func _spia_rivale(gi: int, tipo: String) -> void:
	var g: Dictionary = S["G"][gi]
	var scelta := ""
	var liberi := func(p: String) -> bool: return S["spie"].has(p) and S["spie"][p].is_empty()
	match tipo:
		"spia_spezia":
			var choam_p := "p_ixchoam" if S["ix"] else "p_choam"
			if liberi.call(choam_p):
				scelta = choam_p
			else:
				for p in ["p_bacino", "p_hagga", "p_distesa"]:
					if liberi.call(p):
						scelta = p
						break
		"spia_citta":
			for p in ["p_raff_arr", "p_staz_raff", "p_sietch_staz"]:
				if liberi.call(p):
					scelta = p
					break
		"spia_land":
			for p in (["p_ix", "p_land1"] if S["ix"] else ["p_land2", "p_land1"]):
				if liberi.call(p):
					scelta = p
					break
		_:
			for fz in Dati.leader(g["rivale"])["fz"]:
				if liberi.call("p_" + fz):
					scelta = "p_" + fz
					break
	if scelta == "":
		return
	if g["spie"] <= 0:
		var mie := posti_di(gi)
		if mie.is_empty():
			return
		_togli_spia(gi, mie[0])
	var prima := posti_di(gi)
	_metti_spia(gi, scelta)
	# il Piano: piazzata la terza Spia, richiama le altre due e attiva il Piano del Rivale
	if g["spie"] == 0:
		for p in prima:
			_togli_spia(gi, p)
		_log("%s attiva il suo Piano." % g["nome"])
		_spingi(gi, Dati.leader(g["rivale"])["piano"], {"comb_rivale": false})

func _anello_rivale(gi: int) -> void:
	var g: Dictionary = S["G"][gi]
	if g["tipo"] == "rivale":
		_spingi(gi, Dati.leader(g["rivale"])["anello"], {})

## Il Rivale compra il Maestro di Scherma con le risorse, poi trasforma le risorse in Punti Vittoria
func _rivale_spende(gi: int) -> void:
	var g: Dictionary = S["G"][gi]
	if g["tipo"] != "rivale":
		return
	var valore: int = Dati.leader(g["rivale"])["maestro"]
	if not g["maestro"]:
		var capitale: int = g["solari"] + g["spezia"] + g["intrighi"].size() + g["acqua"]
		if capitale >= valore:
			var resto := valore
			for r in ["solari", "spezia", "intrighi", "acqua"]:
				if resto <= 0:
					break
				if r == "intrighi":
					while resto > 0 and not g["intrighi"].is_empty():
						S["scarti_intrighi"].append(g["intrighi"].pop_back())
						resto -= 1
				else:
					var t: int = min(resto, g[r])
					g[r] -= t
					resto -= t
			g["maestro"] = true
			g["agenti"] += 1
			_log("%s ottiene il suo Maestro di Scherma." % g["nome"])
	if not g["maestro"] or g["senza_punti"]:
		return
	while true:
		if g["intrighi"].size() >= 3:
			for k in 3:
				S["scarti_intrighi"].append(g["intrighi"].pop_back())
			_pv(gi, 1)
			_log("%s spende 3 Intrighi: 1 Punto Vittoria." % g["nome"])
		elif g["spezia"] >= 7:
			g["spezia"] -= 7
			_pv(gi, 1)
			_log("%s spende 7 spezia: 1 Punto Vittoria." % g["nome"])
		elif g["acqua"] >= 3:
			g["acqua"] -= 3
			_pv(gi, 1)
			_log("%s spende 3 acqua: 1 Punto Vittoria." % g["nome"])
		elif g["solari"] >= 7:
			g["solari"] -= 7
			_pv(gi, 1)
			_log("%s spende 7 solari: 1 Punto Vittoria." % g["nome"])
		else:
			break

func _pesca_hagal() -> int:
	var i := -1
	for k in 50:
		if S["hagal"].is_empty():
			S["hagal"] = S["scarti_hagal"]
			S["scarti_hagal"] = []
			_mescola(S["hagal"])
		i = S["hagal"].pop_back()
		if i >= 100 or DatiUp.HAGAL[i]["c"] != "rimescola":
			break
		S["hagal"] += S["scarti_hagal"]
		S["hagal"].append(i)
		S["scarti_hagal"] = []
		_mescola(S["hagal"])
		_log("Casa di Hagal: si rimescola il mazzo.")
	S["scarti_hagal"].append(i)
	S["ultima_hagal"] = i
	return i

# ------------------------------------------------------------------ Combattimento
func _inizio_combattimento() -> void:
	S["fase"] = "combattimento"
	S["cstadio"] = "intrighi"
	S["c_intrighi"] = []
	_log("Combattimento: %s." % Dati.conflitto(S["conflitto"])["nome"])
	S["cgiro"] = []
	for j in S["ordine"]:
		var g: Dictionary = S["G"][j]
		if g["tipo"] == "umano":
			S["cgiro"].append(j)
		elif _unita_nel_conflitto(j) > 0:
			var carte := 2 if S["esperto"] and Dati.conflitto(S["conflitto"])["liv"] == 3 else 1
			for k in carte:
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
	var quattro: bool = n >= 4
	var assegna := []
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
			if quattro and gruppi[0].size() == 2 and gruppi.size() > 1 and gruppi[1].size() == 1:
				assegna.append([gruppi[1][0], 2])
	S["esito"] = []
	for j in n:
		S["esito"].append({"g": j, "forza": forza(j), "posto": -1})
	S["cstadio"] = "premi"
	var cornici := []
	for a in assegna:
		var j: int = a[0]
		var p: Dictionary = S["G"][j]
		S["esito"][j]["posto"] = a[1]
		_log("%s: %d° posto nel Conflitto (forza %d)." % [p["nome"], a[1] + 1, forza(j)])
		var fx: Array = prem[a[1]].duplicate(true)
		if p["vermi"] > 0:
			# i vermi raddoppiano le ricompense (non il controllo)
			var doppio := []
			for x in fx:
				if x[0] != "controllo":
					doppio.append(x.duplicate(true))
			fx += doppio
			_log("%s ha vermi nel Conflitto: ricompense raddoppiate." % p["nome"])
		if a[1] == 0:
			fx.append(["_x", "vinto"])
		cornici.append({"g": j, "fx": fx, "ctx": {"premio": true}})
	if assegna.is_empty():
		_log("Nessuno combatte: nessuna ricompensa.")
	cornici.append({"g": 0, "fx": [["_x", "dopo_conflitto"]], "ctx": {}})
	for c in cornici:
		S["coda"].push_back(c)

# ------------------------------------------------------------------ fine del round
func _fine_round() -> void:
	for c in DatiUp.CREATORI:
		if S["caselle"][c].is_empty():
			S["bonus"][c] += 1
	if S["tuek"] and S["caselle"]["tuek"].is_empty():
		S["bonus"]["tuek"] += 1
	if not S.has("storia"):
		S["storia"] = []
	var punti := []
	for g in S["G"]:
		punti.append(g["pv"])
	S["storia"].append({"round": S["round"], "pv": punti, "conflitto": Dati.conflitto(S["conflitto"]).get("nome", "")})
	var finita: bool = S["conflitti"].is_empty()
	for g in S["G"]:
		if g["pv"] >= int(S.get("traguardo", 10)):
			finita = true
	if finita:
		S["coda"].append({"g": 0, "fx": [["_x", "fine_partita"]], "ctx": {}})
		S["cstadio"] = "chiuso"
		S["fase"] = "fine"
		return
	for c in S["caselle"]:
		S["caselle"][c] = []
	# il Primo Giocatore passa a sinistra; a due giocatori solo tra i due umani
	var n: int = S["G"].size()
	var due: bool = S["modo"] != "solitario" and umani().size() == 2 and n == 3
	for k in range(1, n + 1):
		var j: int = (S["primo"] + k) % n
		if not due or S["G"][j]["tipo"] == "umano":
			S["primo"] = j
			break
	S["coda"].append({"g": 0, "fx": [["_x", "nuovo_round"]], "ctx": {}})
	S["fase"] = "agenti"
	S["cstadio"] = ""

func _ordine_turni() -> Array:
	var n: int = S["G"].size()
	var o := []
	if S["modo"] != "solitario" and umani().size() == 2 and n == 3:
		# a due giocatori il Rivale siede sempre alla sinistra del Primo Giocatore
		var altro: int = 1 - int(S["primo"])
		return [S["primo"], 2, altro]
	for k in n:
		o.append((int(S["primo"]) + k) % n)
	return o

func _nuovo_round() -> void:
	S["round"] += 1
	S["fase"] = "agenti"
	S["stadio"] = "inizio"
	S["voce"] = {}
	S["esito"] = []
	S["conflitto"] = S["conflitti"].pop_front()
	S["ordine"] = _ordine_turni()
	var cf: Dictionary = Dati.conflitto(S["conflitto"])
	_log("Round %d. Conflitto: %s." % [S["round"], cf["nome"]])
	for gi in S["G"].size():
		var g: Dictionary = S["G"][gi]
		g["rivelato"] = false
		g["pers"] = 0
		g["pers_bonus"] = 0
		g["spade"] = 0
		g["agenti"] = 2 + (1 if g["maestro"] else 0)
		g["chiamata"] = false
		g["helena"] = ""
		g["tech_girate"] = []
		# espansioni: effetti che durano un round, Piter De Vries, Ilesa Ecaz, tessere di inizio round
		g["emissario"] = false
		g["infiltra"] = false
		g["puo_passare"] = false
		g["shigawire"] = false
		g["invito"] = false
		g["risorse"] = false
		g["sard_turno"] = false
		g["spinta"] = false
		g["turno_extra"] = false
		if g["leader"] == "piter_bl" and g["tipo"] == "umano" and not g["contorti"].is_empty():
			g["intrighi"].append(g["contorti"].pop_back())
		if "flotta_navette" in g["tech"]:
			g["solari"] += 2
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
	for gi in umani():
		var g: Dictionary = S["G"][gi]
		for id in g["intrighi"].duplicate():
			var d: Dictionary = Dati.intrigo(id)
			if "F" in d["tipo"]:
				g["intrighi"].erase(id)
				_log("%s rivela %s." % [g["nome"], d["nome"]])
				_spingi(gi, d["fine"], {})
	# tessere Tecnologia di fine partita (quelle di Ix come nel gioco base)
	if S["ix"]:
		_fine_ix()
	for gi in S["G"].size():
		var g: Dictionary = S["G"][gi]
		if "panottico" in g["tech"]:
			for fz in Dati.FAZIONI:
				if g["infl"][fz] <= 1:
					_influenza(gi, fz, 1)
			_log("%s: Panottico, 1 influenza presso le Fazioni dove ne aveva 1 o meno." % g["nome"])
		if "trasporti_choam" in g["tech"] and g["completati"].size() >= 4:
			_pv(gi, 1)
			_log("%s: Trasporti CHOAM, 1 Punto Vittoria." % g["nome"])
	# fine partita: ogni icona jolly scoperta si abbina a un'altra icona scoperta
	for gi in S["G"].size():
		var g: Dictionary = S["G"][gi]
		for v in g["vinti"]:
			if v["su"] and v["icona"] == "jolly":
				for w in g["vinti"]:
					if w["su"] and w != v and w["icona"] != "jolly":
						v["su"] = false
						w["su"] = false
						_pv(gi, 1)
						_log("%s abbina l'icona jolly: 1 Punto Vittoria." % g["nome"])
						break
	S["coda"].append({"g": 0, "fx": [["_x", "chiudi"]], "ctx": {}})

func classifica() -> Array:
	var l := []
	for gi in S["G"].size():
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

# ------------------------------------------------------------------ Modulo Tecnologia
## Icona di battaglia di una carta vinta: con la Flotta di Ornitotteri sono tutte Ornitotteri
func _icona(gi: int, v: Dictionary) -> String:
	if "flotta_ornitotteri" in S["G"][gi]["tech"] and v["icona"] != "jolly":
		return "orni"
	return v["icona"]

## Le tessere che agiscono nel Turno di Rivelazione
func _tech_rivelazione(gi: int) -> void:
	var g: Dictionary = S["G"][gi]
	if "panottico" in g["tech"]:
		_spingi(gi, [["spia"], ["truppe", 1]], {})
	if "armi_vietate" in g["tech"]:
		_spingi(gi, [["sp", "armi_vietate"]], {})

## Analisi Avanzata dei Dati si acquisisce solo eliminando una propria Spia dal tabellone
func _costo_tech(gi: int, pila: int, sconto: int, in_solari: bool) -> Dictionary:
	var k := super._costo_tech(gi, pila, sconto, in_solari)
	if not k.is_empty() and Dati.tech(k["id"]).get("elimina_spia", false) and spie_sul_tabellone(gi) == 0:
		return {}
	return k

func _compra_tech(gi: int, k: Dictionary) -> void:
	var g: Dictionary = S["G"][gi]
	if Dati.tech(k["id"]).get("elimina_spia", false):
		for p in Dati.ordine_posti():
			if gi in S["spie"][p]:
				S["spie"][p].erase(gi)
				g["spie_via"] = int(g.get("spie_via", 0)) + 1
				_log("%s elimina la sua Spia da %s." % [g["nome"], nome_posto(p)])
				break
	super._compra_tech(gi, k)
	if k["id"] == "flotta_ornitotteri":
		# le carte vinte ancora scoperte ora sono tutte Ornitotteri: si abbinano a due a due
		var su := []
		for v in g["vinti"]:
			if v["su"] and v["icona"] != "jolly":
				su.append(v)
		for j in range(0, su.size() - 1, 2):
			su[j]["su"] = false
			su[j + 1]["su"] = false
			_pv(gi, 1)
			_log("%s abbina due icone Ornitottero: 1 Punto Vittoria." % g["nome"])

## Ordini Falsi / Guerra Santa: le Spie avversarie collegate alla casella dell'ultimo Agente si spostano altrove
func _sposta_spie_avversarie(gi: int) -> void:
	var c: String = S["G"][gi]["ultima_casella"]
	if c == "":
		return
	for p in Dati.ordine_posti():
		if not c in Dati.posti()[p]["c"]:
			continue
		for j in S["spie"][p].duplicate():
			if j == gi:
				continue
			S["spie"][p].erase(j)
			var dove := ""
			for q in Dati.ordine_posti():
				if q != p and S["spie"][q].is_empty():
					dove = q
					break
			if dove == "":
				S["G"][j]["spie"] += 1
				_log("La Spia di %s torna in scorta." % S["G"][j]["nome"])
			else:
				S["spie"][dove].append(j)
				_log("La Spia di %s si sposta su %s." % [S["G"][j]["nome"], nome_posto(dove)])

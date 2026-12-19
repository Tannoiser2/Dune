class_name Cronaca
extends RefCounted
## I commenti dei giocatori IA: dopo ogni mossa guarda che cosa è successo (Conflitti, Alleanze, Punti
## Vittoria, sorpassi, acquisti, colpi speciali, mosse sbagliate o ottime degli umani) e fa parlare
## un'IA con il suo carattere. Le frasi vanno nel diario come «Nome: «frase»», così le vedono tutti.

const SITUAZIONI_PESO := {
	"vittoria": 10, "sconfitta": 10, "umano_errore": 8, "io_vinco_conflitto": 7, "umano_spreco": 7,
	"io_perdo_conflitto": 6, "altro_vince_conflitto": 5, "alleanza_persa": 7, "io_alleanza": 6, "altro_alleanza": 4,
	"altro_quasi_vince": 7, "mi_sorpassa": 5, "umano_ottimo": 5, "colpo_speciale": 4, "altro_colpo_speciale": 4,
	"io_maestro": 5, "io_compra_bene": 3, "io_in_testa": 4, "io_ultimo": 3, "mano_brutta": 3, "mano_buona": 2,
	"io_pv": 2, "round": 1, "inizio": 9,
}

var rng := RandomNumberGenerator.new()
var prec := {}
var qualita := {}       # valutazione dell'ultima mossa principale di un umano
var detto_quasi := {}   # chi è già stato segnalato vicino alla vittoria
var finito := false
var usate := {}

func _init() -> void:
	rng.randomize()

## Caratteri ancora liberi, a caso
static func stile_a_caso(usati: Array) -> String:
	var liberi: Array = Frasi.NOMI.keys().filter(func(s): return not s in usati)
	if liberi.is_empty():
		liberi = Frasi.NOMI.keys()
	return liberi[randi() % liberi.size()]

static func ci_sono_ia(m: Motore) -> bool:
	for g in m.S["G"]:
		if g.get("ia", false) and g.get("stile", "") != "":
			return true
	return false

## Prima di una mossa di un umano: quanto vale rispetto alle alternative (solo le mosse principali del turno)
func prima_mossa(m: Motore, a: Dictionary) -> void:
	qualita = {}
	var att = m.S["attesa"]
	if att == null or att["tipo"] != "turno" or m.e_ia(att["g"]) or m.S["G"][att["g"]]["tipo"] != "umano":
		return
	if not ci_sono_ia(m):
		return
	var gi: int = att["g"]
	var l: Array = IA.valori_mosse(m, gi, 400)
	if l.size() < 3:
		return
	var mio := -INF
	for x in l:
		if x[1] == a:
			mio = x[0]
	if mio == -INF:
		return
	qualita = {"g": gi, "perdita": l[0][0] - mio, "migliore": l[0][1] == a, "stacco": l[0][0] - l[1][0]}

## Fotografia dello stato prima della prossima mossa
func _foto(m: Motore) -> Dictionary:
	var S: Dictionary = m.S
	var pv := []
	var maestro := []
	for g in S["G"]:
		pv.append(int(g["pv"]))
		maestro.append(g["maestro"])
	return {"pv": pv, "maestro": maestro, "alleanze": S["alleanze"].duplicate(), "log": S["log"].size(), "ultima": S["log"][-1] if not S["log"].is_empty() else ""}

## Dopo una mossa: aggiunge al diario le frasi delle IA (al massimo due) e le restituisce
func dopo(m: Motore) -> Array:
	var S: Dictionary = m.S
	if not ci_sono_ia(m) or finito:
		prec = _foto(m)
		return []
	var ev := []   # [peso, chi parla, situazione, valori]
	var ia := []
	for j in S["G"].size():
		if S["G"][j].get("ia", false) and S["G"][j].get("stile", "") != "":
			ia.append(j)
	if prec.is_empty():
		if int(S["round"]) > 1:
			prec = _foto(m)
			return []
		for j in ia:
			ev.append([SITUAZIONI_PESO["inizio"], j, "inizio", {}])
		prec = _foto(m)
		return _parla(m, ev, 1)
	# righe nuove del diario
	var nuove: Array = []
	var n0: int = prec["log"]
	if n0 > S["log"].size() or (n0 > 0 and n0 <= S["log"].size() and S["log"][n0 - 1] != prec["ultima"]):
		n0 = max(0, S["log"].size() - 15)
	nuove = S["log"].slice(n0)
	var nomi := {}
	for j in S["G"].size():
		nomi[j] = S["G"][j]["nome"]
	var posti := {}
	for t in nuove:
		var r := str(t)
		if r.begins_with("Round "):
			for j in ia:
				var q := _qualita_mano(S["G"][j])
				if q < 0:
					ev.append([SITUAZIONI_PESO["mano_brutta"], j, "mano_brutta", {}])
				elif q > 0:
					ev.append([SITUAZIONI_PESO["mano_buona"], j, "mano_buona", {}])
				else:
					ev.append([SITUAZIONI_PESO["round"], j, "round", {}])
				if _ultimo(S, j) and rng.randf() < 0.5:
					ev.append([SITUAZIONI_PESO["io_ultimo"], j, "io_ultimo", {}])
		for j in nomi:
			if not r.begins_with(str(nomi[j])):
				continue
			if "° posto nel Conflitto (forza " in r:
				var p := int(r.split(": ")[1].split("°")[0]) if ": " in r else 0
				var f := int(r.split("(forza ")[1].split(")")[0])
				posti[j] = [p, f]
			elif " acquisisce " in r and j in ia and not "tessera" in r:
				var c := _carta_da_nome(S["G"][j], r.substr(r.find(" acquisisce ") + 12).trim_suffix(".").split(" e la mette")[0])
				if c != "" and int(Dati.carta(c).get("costo", 0)) >= 6:
					ev.append([SITUAZIONI_PESO["io_compra_bene"], j, "io_compra_bene", {"c": Dati.carta(c)["nome"]}])
			elif " evoca " in r or "completa un contratto" in r or " infiltra" in r or "acquisisce la tessera" in r or "Corazzata" in r or "Comandante Sardaukar" in r:
				if j in ia:
					ev.append([SITUAZIONI_PESO["colpo_speciale"], j, "colpo_speciale", {}])
				else:
					ev.append([SITUAZIONI_PESO["altro_colpo_speciale"], -1, "altro_colpo_speciale", {"b": nomi[j], "_su": j}])
	# Conflitto
	for j in posti:
		var p: int = posti[j][0]
		if p == 1:
			if j in ia:
				ev.append([SITUAZIONI_PESO["io_vinco_conflitto"], j, "io_vinco_conflitto", {}])
			else:
				ev.append([SITUAZIONI_PESO["altro_vince_conflitto"], -1, "altro_vince_conflitto", {"b": nomi[j], "_su": j}])
		else:
			if j in ia:
				ev.append([SITUAZIONI_PESO["io_perdo_conflitto"], j, "io_perdo_conflitto", {}])
			elif S["G"][j]["tipo"] == "umano" and posti[j][1] >= 8:
				ev.append([SITUAZIONI_PESO["umano_spreco"], -1, "umano_spreco", {"b": nomi[j], "_su": j}])
	# Alleanze
	for fz in S["alleanze"]:
		var ora: int = int(S["alleanze"][fz])
		var prima: int = int(prec["alleanze"].get(fz, -1))
		if ora == prima or ora < 0:
			continue
		var nf: String = Dati.NOME_FAZIONE.get(fz, fz)
		if prima >= 0 and prima in ia:
			ev.append([SITUAZIONI_PESO["alleanza_persa"], prima, "alleanza_persa", {"b": nomi[ora], "f": nf}])
		if ora in ia:
			ev.append([SITUAZIONI_PESO["io_alleanza"], ora, "io_alleanza", {"f": nf}])
		else:
			ev.append([SITUAZIONI_PESO["altro_alleanza"], -1, "altro_alleanza", {"b": nomi[ora], "f": nf, "_su": ora}])
	# Punti Vittoria, sorpassi, quasi vittoria
	var trag: int = int(S.get("traguardo", 10))
	for j in S["G"].size():
		var pv: int = int(S["G"][j]["pv"])
		var pv0: int = prec["pv"][j] if j < prec["pv"].size() else pv
		if pv > pv0 and j in ia:
			ev.append([SITUAZIONI_PESO["io_pv"], j, "io_pv", {}])
			if _primo(S, j) and not _primo_pv(prec["pv"], j):
				ev.append([SITUAZIONI_PESO["io_in_testa"], j, "io_in_testa", {}])
		if pv > pv0:
			for k in ia:
				if k != j and pv > int(S["G"][k]["pv"]) and pv0 <= prec["pv"][k]:
					ev.append([SITUAZIONI_PESO["mi_sorpassa"], k, "mi_sorpassa", {"b": nomi[j]}])
		if pv >= trag - 2 and not detto_quasi.has(j) and S["G"][j]["tipo"] != "hagal":
			detto_quasi[j] = true
			ev.append([SITUAZIONI_PESO["altro_quasi_vince"], -1, "altro_quasi_vince", {"b": nomi[j], "_su": j}])
		if j in ia and S["G"][j]["maestro"] and not prec["maestro"][j]:
			ev.append([SITUAZIONI_PESO["io_maestro"], j, "io_maestro", {}])
	# qualità della mossa di un umano
	if not qualita.is_empty():
		var q := qualita
		qualita = {}
		if q["perdita"] >= 15.0:
			ev.append([SITUAZIONI_PESO["umano_errore"] + min(3.0, q["perdita"] / 20.0), -1, "umano_errore", {"b": nomi[q["g"]], "_su": q["g"]}])
		elif q["migliore"] and q["stacco"] >= 10.0 and rng.randf() < 0.6:
			ev.append([SITUAZIONI_PESO["umano_ottimo"], -1, "umano_ottimo", {"b": nomi[q["g"]], "_su": q["g"]}])
	# fine partita
	if S["attesa"] != null and S["attesa"]["tipo"] == "fine":
		finito = true
		var cl: Array = m.classifica()
		for j in ia:
			ev.append([20, j, "vittoria" if cl[0] == j else "sconfitta", {}])
		prec = _foto(m)
		return _parla(m, ev, ia.size())
	prec = _foto(m)
	return _parla(m, ev, 1 if ev.size() < 4 else 2)

## Sceglie gli eventi più importanti (i minori solo ogni tanto) e li fa dire
func _parla(m: Motore, ev: Array, quanti: int) -> Array:
	var S: Dictionary = m.S
	var ia := []
	for j in S["G"].size():
		if S["G"][j].get("ia", false) and S["G"][j].get("stile", "") != "":
			ia.append(j)
	if ia.is_empty() or ev.is_empty():
		return []
	ev.sort_custom(func(x, y): return x[0] > y[0])
	var detti := []
	var chi_ha_parlato := []
	for e in ev:
		if detti.size() >= quanti:
			break
		var peso: float = e[0]
		# eventi minori: non sempre, se no si parla troppo
		if peso < 5 and rng.randf() > 0.15 + peso * 0.08:
			continue
		var chi: int = e[1]
		var val: Dictionary = e[3].duplicate()
		if chi < 0:
			# commenta un'IA diversa da quella di cui si parla, se possibile; meglio se l'altro è umano
			var su: int = int(val.get("_su", -1))
			var cand: Array = ia.filter(func(k): return k != su and not k in chi_ha_parlato)
			if cand.is_empty():
				continue
			chi = cand[rng.randi() % cand.size()]
		if chi in chi_ha_parlato and e[2] != "vittoria" and e[2] != "sconfitta":
			continue
		val.erase("_su")
		val["io"] = S["G"][chi]["nome"]
		var t := Frasi.frase(S["G"][chi]["stile"], e[2], val, rng, usate)
		if t == "":
			continue
		var riga := "%s: «%s»" % [S["G"][chi]["nome"], t]
		S["log"].append(riga)
		detti.append(riga)
		chi_ha_parlato.append(chi)
	return detti

func _qualita_mano(g: Dictionary) -> int:
	var tot := 0
	for id in g.get("mano", []):
		var c = Dati.carta(str(id)).get("costo", 0)
		if c is int or c is float:
			tot += int(c)
	if g.get("mano", []).size() >= 4 and tot <= 2:
		return -1
	if tot >= 14:
		return 1
	return 0

func _ultimo(S: Dictionary, j: int) -> bool:
	for k in S["G"].size():
		if k != j and S["G"][k]["tipo"] != "hagal" and int(S["G"][k]["pv"]) <= int(S["G"][j]["pv"]):
			return false
	return true

func _primo(S: Dictionary, j: int) -> bool:
	for k in S["G"].size():
		if k != j and int(S["G"][k]["pv"]) >= int(S["G"][j]["pv"]):
			return false
	return true

func _primo_pv(pv: Array, j: int) -> bool:
	for k in pv.size():
		if k != j and pv[k] >= pv[j]:
			return false
	return true

func _carta_da_nome(g: Dictionary, n: String) -> String:
	for zona in ["scarti", "mano", "mazzo", "giocate"]:
		for id in g.get(zona, []):
			if Dati.carta(str(id)).get("nome", "") == n:
				return str(id)
	return ""

class_name IA
extends RefCounted
## Giocatore artificiale: gioca con le stesse regole e le stesse azioni di un giocatore umano.
## Per ogni azione possibile copia la partita, la prova, completa il resto del proprio turno
## scegliendo ogni volta la mossa migliore del momento e valuta la posizione che ne esce.

const MAX_PROVE := 70
## Pesi della valutazione (si possono cambiare per le prove di taratura)
## Round in cui si sta decidendo: gli Agenti non ancora piazzati valgono solo in questo round
static var R0 := -1
## Profili degli avversari calcolati per chi sta decidendo (OSSERVATORE)
static var PROFILI := {}
static var OSSERVATORE := -1
const DEBOLI := ["pugnale", "dune", "ricognizione", "cercare_alleati"]
static var W := {"pv": 30.0, "pv_fine": 40.0, "altri": 8.0, "altri_fine": 18.0, "infl": 6.0, "infl_oltre": 1.5,
	"spezia": 3.0, "acqua": 4.5, "solari_ob": 2.8, "solari": 1.8, "intrighi": 5.5, "guarn": 3.0, "carte": 1.0,
	"iniziali": 0.8, "maestro": 42.0, "consiglio": 34.0, "spie": 3.5, "uncini": 16.0, "contratti": 3.0,
	"icona": 5.0, "agente": 5.0, "conflitto": 1.0, "conf": 0.5, "fin": 12, "camp": 3, "danno": 0.3, "giri": 1}
const MAX_PASSI := 8
## Tempo massimo per una decisione (millisecondi): oltre, si sceglie con quello che si è già provato
const TEMPO_MAX := 1500
const FINALISTE := 6
const CAMPIONI := 2

## Sceglie l'azione per chi deve decidere adesso (S.attesa.g).
## Prima valuta tutte le mosse fino alla fine della propria fase; poi le migliori si giocano fino alla
## fine del round (Conflitto compreso) su più copie con le carte coperte rimescolate, e si fa la media.
static func scegli(m: Motore) -> Dictionary:
	var gi0: int = int(m.S["attesa"]["g"]) if m.S["attesa"] != null else -1
	if WG.has(gi0):
		var salvati := W.duplicate()
		for k in WG[gi0]:
			W[k] = WG[gi0][k]
		var r := _scegli(m)
		W = salvati
		return r
	return _scegli(m)

## Pesi diversi per singolo giocatore (solo per le prove: IA nuova contro IA vecchia)
static var WG := {}

static func _scegli(m: Motore) -> Dictionary:
	var az: Array = m.azioni()
	if az.is_empty():
		return {}
	if az.size() == 1:
		return az[0]
	var gi: int = m.S["attesa"]["g"]
	R0 = int(m.S["round"])
	OSSERVATORE = gi
	PROFILI[gi] = profili(m, gi)
	var log_salvato: Array = m.S["log"]
	m.S["log"] = []
	if az.size() > MAX_PROVE:
		az = az.slice(0, MAX_PROVE)
	var t0 := Time.get_ticks_msec()
	var prime := []
	for a in az:
		if Time.get_ticks_msec() - t0 > TEMPO_MAX * 0.5 and prime.size() >= 3:
			break
		var c := _copia(m, true, gi)
		if not c.fai(a):
			continue
		_completa_turno(c, gi)
		prime.append([valuta(c, gi), a])
	if prime.is_empty():
		m.S["log"] = log_salvato
		return az[0]
	prime.sort_custom(func(x, y): return x[0] > y[0])
	var meglio: Dictionary = prime[0][1]
	var v_meglio := -INF
	for x in prime.slice(0, int(W.get("fin", FINALISTE))):
		if Time.get_ticks_msec() - t0 > TEMPO_MAX and v_meglio > -INF:
			break
		var tot := 0.0
		for k in int(W.get("camp", CAMPIONI)):
			var c := _copia(m, true, gi)
			if not c.fai(x[1]):
				tot = -INF
				break
			tot += _gioca_round(c, gi)
		tot /= float(int(W.get("camp", CAMPIONI)))
		# la prima stima conta un po': evita scelte dovute solo al caso dei mescolamenti
		tot += x[0] * 0.15
		if tot > v_meglio:
			v_meglio = tot
			meglio = x[1]
	m.S["log"] = log_salvato
	return meglio

## Valuta velocemente tutte le mosse di gi (solo la prima fase): [[valore, azione], ...] dalla migliore.
## Serve ai commenti, per capire se un umano ha fatto una mossa sbagliata o ottima.
static func valori_mosse(m: Motore, gi: int, tempo_ms: int) -> Array:
	var az: Array = m.azioni()
	if az.size() < 2:
		return []
	var r0_salvato := R0
	var oss_salvato := OSSERVATORE
	R0 = int(m.S["round"])
	OSSERVATORE = gi
	PROFILI[gi] = profili(m, gi)
	var log_salvato: Array = m.S["log"]
	m.S["log"] = []
	var t0 := Time.get_ticks_msec()
	var l := []
	for a in az.slice(0, MAX_PROVE):
		if Time.get_ticks_msec() - t0 > tempo_ms:
			break
		var c := _copia(m, true, gi)
		if not c.fai(a):
			continue
		_completa_turno(c, gi)
		l.append([valuta(c, gi), a])
	m.S["log"] = log_salvato
	R0 = r0_salvato
	OSSERVATORE = oss_salvato
	l.sort_custom(func(x, y): return x[0] > y[0])
	return l

## Gioca tutti (sé stesso e gli altri, con una mossa avida a testa) fino alla fine del round
## Restituisce il valore per gi: a fine round o, se si guarda più avanti, media pesata fra la fine di
## questo round e quella dei successivi (più lontano, meno peso: le previsioni sono meno sicure)
static func _gioca_round(m: Motore, gi: int) -> float:
	var r0: int = int(m.S["round"])
	var giri: int = int(W.get("giri", 1))
	var somma := 0.0
	var pesi := 0.0
	var peso := 1.0
	var r_visto := r0
	for passo in 140 * giri:
		var att = m.S["attesa"]
		if int(m.S["round"]) != r_visto or att == null or att["tipo"] == "fine":
			somma += valuta(m, gi) * peso
			pesi += peso
			peso *= 0.5
			r_visto = int(m.S["round"])
		if att == null or att["tipo"] == "fine" or int(m.S["round"]) >= r0 + giri:
			break
		var oltre: bool = int(m.S["round"]) > r0
		if att["tipo"] == "rivale":
			if not m.fai({"t": "continua"}):
				break
			continue
		var chi: int = int(att["g"])
		var az: Array = m.azioni()
		if az.is_empty():
			break
		var meglio: Dictionary = az[0]
		if az.size() > 1:
			var v_meglio := -INF
			for a in az.slice(0, (24 if chi == gi else 12) if not oltre else (10 if chi == gi else 6)):
				var c := _copia(m)
				if not c.fai(a):
					continue
				var v := valuta(c, chi)
				if v > v_meglio:
					v_meglio = v
					meglio = a
		if not m.fai(meglio):
			break
	if pesi == 0.0:
		return valuta(m, gi)
	return somma / pesi

## Copia della partita su cui provare le mosse. Le carte coperte (mazzi dei giocatori, Impero, Intrighi,
## Casa di Hagal) si rimescolano: l'IA non deve sapere che cosa verrà pescato.
static func _copia(m: Motore, mescola := false, gi := -1) -> Motore:
	var c: Motore = m.get_script().new()
	c.S = m.S.duplicate(true)
	if mescola and W.get("mescola", 1.0) > 0.5:
		for j in c.S["G"].size():
			var g: Dictionary = c.S["G"][j]
			if j != gi and gi >= 0 and g["tipo"] == "umano":
				# la mano e gli Intrighi degli avversari non si vedono: si ridistribuiscono a caso
				var pool: Array = g["mano"] + g["mazzo"]
				pool.shuffle()
				var n: int = g["mano"].size()
				g["mano"] = pool.slice(0, n)
				g["mazzo"] = pool.slice(n)
				var ni: int = g["intrighi"].size()
				if ni > 0 and c.S["intrighi"] is Array:
					var pi: Array = g["intrighi"] + c.S["intrighi"]
					pi.shuffle()
					g["intrighi"] = pi.slice(0, ni)
					c.S["intrighi"] = pi.slice(ni)
			else:
				g["mazzo"].shuffle()
		for k in ["impero", "intrighi", "hagal", "contratti_mazzo"]:
			if c.S.get(k) is Array:
				c.S[k].shuffle()
		# i Conflitti futuri si conoscono solo per livello
		var cf: Array = c.S["conflitti"]
		var per_liv := {}
		for id in cf:
			var lv: int = int(Dati.conflitto(id).get("liv", 0))
			if not per_liv.has(lv):
				per_liv[lv] = []
			per_liv[lv].append(id)
		for lv in per_liv:
			per_liv[lv].shuffle()
		for k in cf.size():
			var lv: int = int(Dati.conflitto(cf[k]).get("liv", 0))
			cf[k] = per_liv[lv].pop_front()
	return c

## Finisce le decisioni che restano al giocatore in questo turno, una mossa avida alla volta
static func _completa_turno(m: Motore, gi: int) -> void:
	var r0 = m.S["round"]
	var f0 = m.S["fase"]
	for passo in MAX_PASSI:
		var att = m.S["attesa"]
		if att == null or att["tipo"] == "fine" or int(att["g"]) != gi or att["tipo"] == "rivale":
			return
		# ci si ferma alla fine della fase: il Conflitto lo valuta valuta(), senza conoscerne l'esito
		if m.S["round"] != r0 or m.S["fase"] != f0:
			return
		var az: Array = m.azioni()
		if az.is_empty():
			return
		var meglio: Dictionary = az[0]
		if az.size() > 1:
			var v_meglio := -INF
			for a in az.slice(0, 30):
				var c := _copia(m)
				if not c.fai(a):
					continue
				var v := valuta(c, gi)
				if v > v_meglio:
					v_meglio = v
					meglio = a
		if not m.fai(meglio):
			return

## Spade del Turno di Rivelazione delle carte in mano
static func _spade_in_mano(g: Dictionary) -> float:
	var t := 0.0
	for id in g.get("mano", []):
		for e in Dati.carta(str(id)).get("riv", []):
			if e is Array and e.size() > 1 and str(e[0]) == "spade" and (e[1] is int or e[1] is float):
				t += float(e[1])
	return t

static func _valore_carte(g: Dictionary) -> float:
	var t := 0.0
	for k in ["mazzo", "mano", "scarti", "giocate", "rivelate"]:
		for id in g.get(k, []):
			var c: Dictionary = Dati.carta(str(id))
			var costo = c.get("costo", 0)
			if costo is int or costo is float:
				t += float(costo) * 1.6
	return t

## Valore approssimato di un elenco di effetti (ricompense dei Conflitti)
static func _valore_fx(fx: Array) -> float:
	var t := 0.0
	for e in fx:
		if not e is Array or e.is_empty():
			continue
		var n := 1.0
		if e.size() > 1 and (e[1] is int or e[1] is float):
			n = float(e[1])
		match str(e[0]):
			"pv": t += 30.0 * n
			"infl": t += 7.0 * n
			"solari": t += 1.8 * n
			"spezia": t += 3.0 * n
			"acqua": t += 4.0 * n
			"truppe": t += 2.5 * n
			"intrigo": t += 5.0 * n
			"controllo": t += 8.0
			_: t += 4.0
	return t

## Valore atteso del Conflitto per gi: probabilità di arrivare 1°, 2°, 3° contro le forze (stimate) degli altri
static func _valore_conflitto(m: Motore, gi: int) -> float:
	var S: Dictionary = m.S
	if str(S.get("conflitto", "")) == "":
		return 0.0
	var f := float(m.forza(gi))
	if f <= 0.0:
		return 0.0
	var mio: Dictionary = S["G"][gi]
	if S["fase"] == "agenti" and not mio.get("rivelato", false):
		# spade che arriveranno rivelando le carte rimaste in mano (circa)
		f += _spade_in_mano(mio) * 0.6 + float(mio.get("agenti", 0)) * 1.8
	var c: Dictionary = Dati.conflitto(S["conflitto"])
	var prem: Array = c.get("prem", [])
	# probabilità di avere davanti 0, 1, 2... avversari
	var dist := [1.0]
	for j in S["G"].size():
		if j == gi:
			continue
		var g: Dictionary = S["G"][j]
		var fj := float(m.forza(j))
		var incerto := 2.5
		if S["fase"] == "agenti":
			var ag := float(g.get("agenti", 0))
			if g["tipo"] == "rivale":
				# i Rivali schierano truppe con le caselle di combattimento e rivelano 1-2 carte Hagal di spade
				fj += ag * 2.0 + (1.5 if fj > 0.0 else 0.0)
				incerto = 3.0
			elif not g.get("rivelato", false):
				fj += ag * 2.0 + (2.5 if fj > 0.0 else 0.0)
				incerto = 3.5
		if fj <= 0.0 and S["fase"] != "agenti":
			continue
		var p_davanti := 1.0 / (1.0 + exp(-(fj - f) / incerto))
		if fj <= 0.0:
			p_davanti *= 0.4
		var nuova := []
		nuova.resize(dist.size() + 1)
		nuova.fill(0.0)
		for k in dist.size():
			nuova[k] += dist[k] * (1.0 - p_davanti)
			nuova[k + 1] += dist[k] * p_davanti
		dist = nuova
	var molt := 2.0 if int(S["G"][gi].get("vermi", 0)) > 0 else 1.0
	var v := 0.0
	for k in min(dist.size(), prem.size()):
		v += dist[k] * _valore_fx(prem[k]) * (molt if k < 3 else 1.0)
	# l'icona di battaglia del primo posto: un'altra uguale scoperta vale 1 PV
	if S.has("spie") and c.has("icona"):
		var ha := false
		for w in S["G"][gi].get("vinti", []):
			if w.get("su", false) and (w["icona"] == c["icona"] or w["icona"] == "jolly"):
				ha = true
		v += dist[0] * (24.0 if ha else 6.0)
	return v

## Quanto vale la posizione per il giocatore gi (più alto è meglio)
static func _componenti(m: Motore, gi: int) -> Dictionary:
	var S: Dictionary = m.S
	var g: Dictionary = S["G"][gi]
	var K := {"pv": 0.0, "infl": 0.0, "risorse": 0.0, "mazzo": 0.0, "cariche": 0.0, "rete": 0.0, "conflitto": 0.0}
	var v := 0.0
	var round_: int = int(S["round"])
	var trag: int = int(S.get("traguardo", 10))
	K["pv"] = float(g["pv"]) * (W["pv_fine"] if round_ >= 8 or g["pv"] >= trag - 2 else W["pv"])
	# Influenza: punta all'Alleanza e a stare almeno due passi avanti a chi insegue
	v = 0.0
	for fz in g["infl"]:
		var n: int = int(g["infl"][fz])
		var capo := 0
		for j in S["G"].size():
			if j != gi:
				capo = max(capo, int(S["G"][j]["infl"].get(fz, 0)))
		v += min(n, 4) * W["infl"] + max(0, n - 4) * W["infl_oltre"]
		if S["alleanze"].get(fz, -1) == gi:
			v += 4.0 if n >= capo + 2 else 0.0
		elif n >= 3 and n >= capo:
			v += 4.0
	K["infl"] = v
	v = 0.0
	# Risorse: l'acqua è la più rara; guarnigione da 2-4 truppe
	v += float(g["spezia"]) * W["spezia"] + float(g["acqua"]) * W["acqua"]
	# i solari servono soprattutto a comprare Maestro di Scherma e seggio nel Consiglio presto: risparmiarli vale di più
	var sol: int = int(g["solari"])
	var obiettivo := 0
	if round_ <= 6 and not g["maestro"]:
		obiettivo = 8
	elif round_ <= 6 and not g.get("consiglio", false):
		obiettivo = 5
	v += min(sol, obiettivo) * W["solari_ob"] + max(0, sol - obiettivo) * W["solari"]
	v += float(g["intrighi"].size()) * W["intrighi"]
	var gu: int = int(g["guarn"])
	v += min(gu, 4) * W["guarn"] + max(0, gu - 4) * W["guarn"] * 0.5
	# espansioni: corazzate, Comandanti Sardaukar, Mercantile e Negoziatori, pista Tleilaxu ed esemplari
	if S.get("ix", false):
		v += float(g["cor_guarn"]) * 4.5 + float(g["mercantile"]) * 1.6 + float(g["negoziatori"]) * 1.3
	if S.get("bl", false):
		v += float(g["sard_guarn"]) * 4.0 + float(g["sard_scorta"]) * 1.5 + float(g["abilita"].size()) * 1.5
	if S.get("imm", false):
		v += float(g["tleilaxu"]) * 2.4 + float(g["esemplari"]) * 1.1 + float(g["gen"]) * 3.0
	K["risorse"] = v
	v = 0.0
	# Mazzo: compatto, carte buone; le carte comprate tardi girano poche volte
	var resto: float = clampf(float(11 - round_) / 8.0, 0.25, 1.0)
	v += _valore_carte(g) * resto * W["carte"]
	var iniziali := 0
	var tot := 0
	for k in ["mazzo", "mano", "scarti", "giocate", "rivelate"]:
		for id in g.get(k, []):
			tot += 1
			# carte iniziali deboli da eliminare (consiglio comune: Pugnale, Dune, Ricognizione, Cercare Alleati)
			if str(id) in DEBOLI:
				iniziali += 1
	v -= float(iniziali) * W["iniziali"] * resto
	v -= max(0, tot - 18) * 1.0
	K["mazzo"] = v
	v = 0.0
	# Maestro di Scherma e Alto Consiglio: molto presto, poi valgono sempre meno
	if g["maestro"]:
		v += max(6.0, W["maestro"] - 4.5 * round_)
	if g.get("consiglio", false):
		v += max(6.0, W["consiglio"] - 3.0 * round_)
	v += float(g.get("tech", []).size()) * 8.0
	K["cariche"] = v
	v = 0.0
	# Uprising: Spie, Uncini, contratti, icone di battaglia scoperte
	if S.has("spie"):
		var mie := 0
		for p in S["spie"]:
			if gi in S["spie"][p]:
				mie += 1
		v += mie * W["spie"]
		if g.get("uncini", false):
			v += max(4.0, W["uncini"] - round_)
		v += float(g.get("contratti", []).size()) * W["contratti"]
		for w in g.get("vinti", []):
			if w.get("su", false):
				v += W["icona"]
	K["rete"] = v
	v = 0.0
	# Agenti ancora da piazzare: valgono finché si è nella fase degli Agenti
	if S["fase"] == "agenti" and not g.get("rivelato", false) and round_ == R0:
		v += float(g["agenti"]) * W["agente"]
	# Conflitto: ricompense attese, e un piccolo costo per ogni unità impegnata (vincere col margine minimo)
	if S["fase"] == "agenti" or S["fase"] == "combattimento":
		v += _valore_conflitto(m, gi) * W["conflitto"]
		v -= float(g["conf"]) * W["conf"]
	K["conflitto"] = v
	return K

## Quanto vale la posizione per gi: il suo valore meno una parte di quello degli avversari, pesato secondo
## la strategia che ciascuno sta seguendo (profilo) e secondo quanto è vicino alla vittoria.
## Così, a parità di guadagno, l'IA preferisce la mossa che toglie di più a chi è più pericoloso.
static func valuta(m: Motore, gi: int) -> float:
	var S: Dictionary = m.S
	if S["attesa"] != null and S["attesa"]["tipo"] == "fine":
		var cl: Array = m.classifica()
		return 10000.0 if cl[0] == gi else float(S["G"][gi]["pv"]) * 40.0
	var mio := _componenti(m, gi)
	var v := 0.0
	for k in mio:
		v += mio[k]
	var lam: float = W.get("danno", 0.3)
	if lam <= 0.0:
		return v
	var trag: int = int(S.get("traguardo", 10))
	var pv_mio: int = int(S["G"][gi]["pv"])
	var prof: Dictionary = PROFILI.get(gi, {}) if gi == OSSERVATORE else {}
	for j in S["G"].size():
		if j == gi or S["G"][j]["tipo"] == "hagal":
			continue
		var pj: int = int(S["G"][j]["pv"])
		var peso := clampf(1.0 + 0.15 * float(pj - pv_mio), 0.6, 2.0)
		if pj >= trag - 2:
			peso *= 1.6
		var suo := _componenti(m, j)
		var pr: Dictionary = prof.get(j, {})
		var d := 0.0
		for k in suo:
			d += suo[k] * float(pr.get(k, 1.0))
		v -= lam * peso * d
	return v

## Profilo di ogni avversario, ricavato da quello che ha fatto finora: per quali voci punta di più
## (Conflitti, una Fazione, risorse, mazzo, Spie e vermi). Le voci su cui punta pesano di più nel danno.
static func profili(m: Motore, gi: int) -> Dictionary:
	var S: Dictionary = m.S
	var out := {}
	var nomi := {}
	for j in S["G"].size():
		nomi[S["G"][j]["nome"]] = j
	var primi := {}
	var schierate := {}
	var spie := {}
	var vermi := {}
	for l in S["log"]:
		var t := str(l)
		var chi := -1
		for n in nomi:
			if t.begins_with(n):
				chi = nomi[n]
				break
		if chi < 0:
			continue
		if "1° posto nel Conflitto" in t:
			primi[chi] = primi.get(chi, 0) + 1
		elif " schiera " in t:
			schierate[chi] = schierate.get(chi, 0) + 1
		elif "piazza una Spia" in t or "infiltra" in t:
			spie[chi] = spie.get(chi, 0) + 1
		elif " evoca " in t:
			vermi[chi] = vermi.get(chi, 0) + 1
	var r: float = max(1.0, float(S["round"]))
	for j in S["G"].size():
		if j == gi:
			continue
		var g: Dictionary = S["G"][j]
		var pr := {}
		# militare: Conflitti vinti e truppe schierate per round
		var mil := (float(primi.get(j, 0)) * 1.5 + float(schierate.get(j, 0)) * 0.5) / r
		pr["conflitto"] = 1.0 + clampf(mil, 0.0, 0.8)
		# politica: corsa a un'Alleanza (una Fazione a 3 o più)
		var mx := 0
		for fz in g["infl"]:
			mx = max(mx, int(g["infl"][fz]))
		pr["infl"] = 1.0 + (0.6 if mx >= 3 else (0.3 if mx >= 2 else 0.0))
		# economia: accumula risorse
		var ris := float(g["spezia"]) + float(g["solari"]) * 0.5 + float(g["acqua"])
		pr["risorse"] = 1.0 + clampf(ris / 12.0, 0.0, 0.6)
		# costruzione del mazzo
		var carte: int = g.get("mazzo", []).size() + g.get("scarti", []).size() + g.get("mano", []).size()
		pr["mazzo"] = 1.0 + clampf(float(carte - 10) / 10.0, 0.0, 0.6)
		# rete di Spie e vermi (Uprising)
		pr["rete"] = 1.0 + clampf(float(spie.get(j, 0) + vermi.get(j, 0)) / (r * 1.5), 0.0, 0.6)
		pr["pv"] = 1.0
		pr["cariche"] = 1.0
		out[j] = pr
	return out

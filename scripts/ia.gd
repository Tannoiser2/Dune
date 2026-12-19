class_name IA
extends RefCounted
## Giocatore artificiale: gioca con le stesse regole e le stesse azioni di un giocatore umano.
## Per ogni azione possibile copia la partita, la prova, completa il resto del proprio turno
## scegliendo ogni volta la mossa migliore del momento e valuta la posizione che ne esce.

const MAX_PROVE := 70
const MAX_PASSI := 8

## Sceglie l'azione per chi deve decidere adesso (S.attesa.g)
static func scegli(m: Motore) -> Dictionary:
	var az: Array = m.azioni()
	if az.is_empty():
		return {}
	if az.size() == 1:
		return az[0]
	var gi: int = m.S["attesa"]["g"]
	var log_salvato: Array = m.S["log"]
	m.S["log"] = []
	if az.size() > MAX_PROVE:
		az = az.slice(0, MAX_PROVE)
	var meglio: Dictionary = az[0]
	var v_meglio := -INF
	for a in az:
		var c := _copia(m)
		if not c.fai(a):
			continue
		_completa_turno(c, gi)
		var v := valuta(c, gi)
		if v > v_meglio:
			v_meglio = v
			meglio = a
	m.S["log"] = log_salvato
	return meglio

static func _copia(m: Motore) -> Motore:
	var c: Motore = m.get_script().new()
	c.S = m.S.duplicate(true)
	return c

## Finisce le decisioni che restano al giocatore in questo turno, una mossa avida alla volta
static func _completa_turno(m: Motore, gi: int) -> void:
	for passo in MAX_PASSI:
		var att = m.S["attesa"]
		if att == null or att["tipo"] == "fine" or int(att["g"]) != gi or att["tipo"] == "rivale":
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
		if S["fase"] == "agenti" and not g.get("rivelato", false):
			# chi non ha ancora rivelato aggiunge spade, e gli Agenti rimasti possono schierare truppe
			fj += 2.0 + float(g.get("agenti", 0)) * 1.5 + (2.0 if fj > 0.0 else 0.0)
			incerto = 3.5
		var p_davanti := 1.0 / (1.0 + exp(-(fj - f) / incerto)) if fj > 0.0 or S["fase"] == "agenti" else 0.0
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
static func valuta(m: Motore, gi: int) -> float:
	var S: Dictionary = m.S
	var g: Dictionary = S["G"][gi]
	var v := 0.0
	var round_: int = int(S["round"])
	if S["attesa"] != null and S["attesa"]["tipo"] == "fine":
		var cl: Array = m.classifica()
		return 10000.0 if cl[0] == gi else float(g["pv"]) * 40.0
	var trag: int = int(S.get("traguardo", 10))
	# Punti Vittoria; quelli degli avversari pesano contro (soprattutto di chi è in testa: «allarme rosso» a 8)
	var max_altri := 0
	for j in S["G"].size():
		if j != gi and S["G"][j]["tipo"] != "hagal":
			max_altri = max(max_altri, int(S["G"][j]["pv"]))
	v += float(g["pv"]) * (40.0 if round_ >= 8 or g["pv"] >= trag - 2 else 30.0)
	v -= float(max_altri) * (18.0 if max_altri >= trag - 2 else 8.0)
	# Influenza: punta all'Alleanza e a stare almeno due passi avanti a chi insegue
	for fz in g["infl"]:
		var n: int = int(g["infl"][fz])
		var capo := 0
		for j in S["G"].size():
			if j != gi:
				capo = max(capo, int(S["G"][j]["infl"].get(fz, 0)))
		v += min(n, 4) * 6.0 + max(0, n - 4) * 1.5
		if S["alleanze"].get(fz, -1) == gi:
			v += 4.0 if n >= capo + 2 else 0.0
		elif n >= 3 and n >= capo:
			v += 4.0
	# Risorse: l'acqua è la più rara; guarnigione da 2-4 truppe
	v += float(g["spezia"]) * 3.0 + float(g["acqua"]) * 4.5
	# i solari servono soprattutto a comprare Maestro di Scherma e seggio nel Consiglio presto: risparmiarli vale di più
	var sol: int = int(g["solari"])
	var obiettivo := 0
	if round_ <= 6 and not g["maestro"]:
		obiettivo = 8
	elif round_ <= 6 and not g.get("consiglio", false):
		obiettivo = 5
	v += min(sol, obiettivo) * 2.8 + max(0, sol - obiettivo) * 1.8
	v += float(g["intrighi"].size()) * (5.0 if round_ < 5 else 6.5)
	var gu: int = int(g["guarn"])
	v += min(gu, 4) * 3.0 + max(0, gu - 4) * 1.5
	# Mazzo: compatto, carte buone; le carte comprate tardi girano poche volte
	var resto: float = clampf(float(11 - round_) / 8.0, 0.25, 1.0)
	v += _valore_carte(g) * resto
	var iniziali := 0
	var tot := 0
	for k in ["mazzo", "mano", "scarti", "giocate", "rivelate"]:
		for id in g.get(k, []):
			tot += 1
			var costo = Dati.carta(str(id)).get("costo", 0)
			if not (costo is int or costo is float) or int(costo) == 0:
				iniziali += 1
	v -= float(iniziali) * 0.8 * resto
	v -= max(0, tot - 18) * 1.0
	# Maestro di Scherma e Alto Consiglio: molto presto, poi valgono sempre meno
	if g["maestro"]:
		v += max(6.0, 42.0 - 4.5 * round_)
	if g.get("consiglio", false):
		v += max(6.0, 34.0 - 3.0 * round_)
	v += float(g.get("tech", []).size()) * 8.0
	# Uprising: Spie, Uncini, contratti, icone di battaglia scoperte
	if S.has("spie"):
		var mie := 0
		for p in S["spie"]:
			if gi in S["spie"][p]:
				mie += 1
		v += mie * 3.5
		if g.get("uncini", false):
			v += max(4.0, 16.0 - round_)
		v += float(g.get("contratti", []).size()) * 3.0
		for w in g.get("vinti", []):
			if w.get("su", false):
				v += 5.0
	# Agenti ancora da piazzare: valgono finché si è nella fase degli Agenti
	if S["fase"] == "agenti" and not g.get("rivelato", false):
		v += float(g["agenti"]) * 5.0
	# Conflitto: ricompense attese, e un piccolo costo per ogni unità impegnata (vincere col margine minimo)
	if S["fase"] == "agenti" or S["fase"] == "combattimento":
		v += _valore_conflitto(m, gi)
		v -= float(g["conf"]) * 1.2
	return v

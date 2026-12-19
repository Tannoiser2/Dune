extends SceneTree
## Esegue uno per uno gli effetti dei componenti di Bloodlines per Uprising e risolve le scelte a caso.
func _risolvi(m) -> void:
	var rng := RandomNumberGenerator.new()
	var k := 0
	while m.S["attesa"] != null and m.S["attesa"]["tipo"] == "scelta" and k < 50:
		k += 1
		var az: Array = m.azioni()
		if az.is_empty(): break
		m.fai(az[rng.randi() % az.size()])

func _init() -> void:
	Dati.up = true; Dati.bl = true; Dati.choam = true; Dati.ix = false; Dati.imm = false
	var gioc := [{"nome": "A", "leader": "liet"}, {"nome": "B", "leader": "mohiam"}, {"nome": "C", "leader": "fenring"}]
	var m := Motore.nuova({"up": true, "choam": true, "bl": true, "modo": "locale", "giocatori": gioc, "seme": 5})
	var g: Dictionary = m.S["G"][0]
	g["solari"] = 20; g["spezia"] = 20; g["acqua"] = 5
	var prove := []
	for id in DatiBl.IMPERO_UP:
		var d: Dictionary = DatiBl.IMPERO_UP[id]
		for campo in ["ag", "riv", "acq", "elim", "scartata"]:
			if d.has(campo): prove.append([id + "." + campo, d[campo], {"carta": id}])
	for id in DatiBl.INTRIGHI_UP:
		var d: Dictionary = DatiBl.INTRIGHI_UP[id]
		prove.append([id, d["fx"], {"intrigo": id}])
		if d.has("fine"): prove.append([id + ".fine", d["fine"], {}])
	for id in DatiBl.CONFLITTI_UP:
		for pr in DatiBl.CONFLITTI_UP[id]["prem"]:
			prove.append([id, pr, {}])
	for id in DatiBl.LEADER_UP:
		prove.append([id + ".anello", DatiBl.LEADER_UP[id]["anello"], {}])
	for id in DatiBl.CONTRATTI_UP:
		prove.append([id, DatiBl.CONTRATTI_UP[id]["fx"], {}])
	prove.append(["nav4", DatiBl.NAVIGAZIONE_UP["nav4"]["fx"], {}])
	g["ultima_casella"] = "sietch"
	m.S["G"][1]["intrighi"].append("ordini_falsi")
	for pr in prove:
		for gi in 3:
			m.S["G"][gi]["leader"] = ["fenring", "mohiam", "liet"][(gi + prove.find(pr)) % 3]
		g["intrighi"].append("increspature")
		var att = m.S["attesa"]
		m.S["attesa"] = null
		m._spingi(0, pr[1], pr[2])
		m._gira()
		_risolvi(m)
		print("ok ", pr[0], " -> ", Motore.testo_fx(pr[1]))
	g["leader"] = "liet"
	m.S["attesa"] = null
	m._vermi(0, 2)
	m._gira(); _risolvi(m)
	print("Liet vermi: ", g["vermi"], " intrighi ", g["intrighi"].size())
	print("icone mohiam: ", m.icone_carta(1, "pugnale") if Dati.carta("pugnale").size() > 0 else "")
	for l in m.S["log"]: print("  ", l)
	quit()

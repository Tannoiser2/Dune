extends SceneTree
## Partite automatiche di Uprising con le espansioni (Ix, Immortalità, Bloodlines) e scelte a caso.
## Uso: godot --headless --path . -s tests/sim_up.gd -- [partite]

func _init() -> void:
	var n := 40
	var arg := OS.get_cmdline_user_args()
	if arg.size() > 0:
		n = int(arg[0])
	var errori := 0
	var somma_round := 0
	var vittorie := {"umano": 0, "rivale": 0}
	var conta := 0
	var usati := {}
	var vermi := 0
	var contratti := 0
	var abbinati := 0
	var tessere := {}
	var cor := 0
	var sard := 0
	var tl := 0
	print("via")
	for conf in [["solitario", 1], ["locale", 2], ["locale", 3], ["locale", 4]]:
		for p in n:
			var choam: bool = p % 2 == 0
			var ix: bool = p % 2 == 1 or p % 5 == 0
			var imm: bool = p % 3 != 2
			var bl: bool = p % 4 != 3
			Dati.up = true
			Dati.choam = choam
			Dati.ix = ix
			Dati.imm = imm
			Dati.bl = bl
			Dati.blt = p % 3 != 0
			var gioc := []
			var ld: Array = Dati.ordine_leader()
			var rmix := RandomNumberGenerator.new()
			rmix.seed = p * 101 + conf[1]
			for q in range(ld.size() - 1, 0, -1):
				var w := rmix.randi() % (q + 1)
				var tmp = ld[q]
				ld[q] = ld[w]
				ld[w] = tmp
			for k in conf[1]:
				gioc.append({"nome": "G%d" % (k + 1), "leader": ld[k]})
			var rv: Array = Dati.ordine_rivali_up()
			rv = rv.slice(rv.size() - 6) + rv.slice(0, rv.size() - 6) if bl else rv
			var diff: String = DatiUp.DIFFICOLTA.keys()[p % 4]
			var m := Motore.nuova({"up": true, "choam": choam, "blt": p % 3 != 0, "ix": ix, "imm": imm, "bl": bl, "modo": conf[0], "giocatori": gioc, "rivali": [rv[p % rv.size()], rv[(p + 3) % rv.size()]],
				"rivale": rv[(p + 5) % rv.size()], "difficolta": diff, "seme": 2000 + p * 7 + conf[1]})
			var rng := RandomNumberGenerator.new()
			rng.seed = p * 37 + conf[1]
			var passi := 0
			var visti_vermi := false
			while m.S["attesa"] != null and m.S["attesa"]["tipo"] != "fine" and passi < 8000:
				passi += 1
				var az := m.azioni()
				if az.is_empty():
					print("ERRORE nessuna azione: ", m.S["attesa"])
					errori += 1
					break
				var a = az[rng.randi() % az.size()]
				if a["t"] == "rivela" and az.size() > 1 and rng.randf() < 0.7:
					a = az[rng.randi() % az.size()]
				if passi % 89 == 0:
					m = Motore.da_json(m.in_json())
				if not m.fai(a):
					print("ERRORE azione rifiutata: ", a, " ", m.S["attesa"])
					errori += 1
					break
				for g in m.S["G"]:
					if g["vermi"] > 0 and not visti_vermi:
						visti_vermi = true
						vermi += 1
			if m.S["attesa"] == null or m.S["attesa"]["tipo"] != "fine":
				print("ERRORE partita non finita: modo=%s giocatori=%d seme=%d passi=%d attesa=%s" % [conf[0], conf[1], p, passi, m.S["attesa"]])
				errori += 1
				continue
			for gi in m.S["G"].size():
				var g: Dictionary = m.S["G"][gi]
				if g["conf"] < 0 or g["guarn"] < 0 or g["scorta"] < 0:
					print("ERRORE unita negative: ", g["nome"])
					errori += 1
				if g["scorta"] + g["guarn"] + g["conf"] + g["memorie"] + g["esemplari"] + g["negoziatori"] != 12:
					print("ERRORE truppe: ", g["nome"], " ", g["scorta"], " ", g["guarn"], " ", g["conf"], " ", g["memorie"])
					errori += 1
				var sul := 0
				for p2 in m.S["spie"]:
					sul += m.S["spie"][p2].count(gi)
				if sul + g["spie"] + int(g.get("spie_via", 0)) != 3:
					print("ERRORE spie: ", g["nome"], " ", sul, " ", g["spie"])
					errori += 1
				for r in ["solari", "spezia", "acqua", "pv"]:
					if g[r] < 0:
						print("ERRORE risorsa negativa: ", g["nome"], " ", r)
						errori += 1
				contratti += g["completati"].size()
				for t in g["tech"]:
					tessere[t] = tessere.get(t, 0) + 1
				if g["cor_scorta"] + g["cor_guarn"] + g["cor_conf"] + (1 if m.S["cor_luogo"].values().has(gi) else 0) < 2 or g["cor_guarn"] > 0:
					cor += 1
				if g["sard_scorta"] + g["sard_guarn"] > 0:
					sard += 1
				tl += g["tleilaxu"]
				if g["cor_conf"] < 0 or g["cor_guarn"] < 0 or g["sard_conf"] < 0 or g["sard_guarn"] < 0:
					print("ERRORE unita espansioni negative: ", g["nome"])
					errori += 1
				for v in g["vinti"]:
					if not v["su"]:
						abbinati += 1
				if g["tipo"] == "umano":
					usati[g["leader"]] = usati.get(g["leader"], 0) + 1
			somma_round += m.S["round"]
			conta += 1
			var cl := m.classifica()
			vittorie["umano" if m.S["G"][cl[0]]["tipo"] == "umano" else "rivale"] += 1
	print("partite finite: %d, round medi: %.1f, vittorie: %s, errori: %d" % [conta, float(somma_round) / max(1, conta), vittorie, errori])
	print("leader usati: ", usati, " - partite con vermi: ", vermi, " - contratti completati: ", contratti, " - carte abbinate: ", abbinati)
	print("tessere Tecnologia acquisite: ", tessere.size(), " - giocatori con corazzate: ", cor, " - con Comandanti: ", sard, " - pista Tleilaxu totale: ", tl)
	Dati.up = true
	Dati.choam = true
	Dati.ix = true
	Dati.imm = true
	Dati.bl = true
	print("mazzi: impero %d, intrighi %d, hagal solitario %d, hagal due %d" % [Dati.mazzo_impero().size(), Dati.mazzo_intrighi().size(), Dati.mazzo_hagal(1).size(), Dati.mazzo_hagal(2).size()])
	quit(1 if errori > 0 else 0)

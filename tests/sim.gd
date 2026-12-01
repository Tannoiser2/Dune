extends SceneTree
## Partite automatiche con scelte a caso: controlla che il motore arrivi sempre alla fine senza bloccarsi.
## Uso: godot --headless --path . -s tests/sim.gd -- [partite]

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
	var comandanti := 0
	var tessere := 0
	print("via")
	for conf in [["solitario", 1], ["locale", 2], ["locale", 3], ["locale", 4]]:
		for p in n:
			var gioc := []
			for k in conf[1]:
				Dati.ix = p % 2 == 1
				Dati.imm = p % 3 != 0
				Dati.bl = p % 4 >= 2
				Dati.blt = Dati.bl and p % 8 != 3
				var ld: Array = Dati.ordine_leader()
				gioc.append({"nome": "G%d" % (k + 1), "leader": ld[(p + k * 3) % ld.size()]})
			var diff: String = Dati.DIFFICOLTA.keys()[p % 4]
			var m := Motore.nuova({"modo": conf[0], "giocatori": gioc, "rivali": ["memnon", "rabban"] if p % 2 == 0 else (["rhombur", "hundro"] if p % 4 == 1 else (["piter_bl", "tuek"] if p % 4 == 3 else ["leto", "barone"])), "difficolta": diff, "seme": 1000 + p * 7 + conf[1], "ix": p % 2 == 1, "imm": p % 3 != 0, "bl": p % 4 >= 2, "blt": p % 4 >= 2 and p % 8 != 3, "traguardo": [10, 11, 12][p % 3]})
			var rng := RandomNumberGenerator.new()
			rng.seed = p * 31 + conf[1]
			var passi := 0
			while m.S["attesa"] != null and m.S["attesa"]["tipo"] != "fine" and passi < 6000:
				passi += 1
				var az := m.azioni()
				if az.is_empty():
					print("ERRORE nessuna azione: ", m.S["attesa"])
					errori += 1
					break
				# preferisce agire piuttosto che rivelare subito, per provare più regole
				var a = az[rng.randi() % az.size()]
				if a["t"] == "rivela" and az.size() > 1 and rng.randf() < 0.7:
					a = az[rng.randi() % az.size()]
				if passi % 97 == 0:
					# salva e ricarica: lo stato deve reggere il passaggio in JSON
					m = Motore.da_json(m.in_json())
				if not m.fai(a):
					print("ERRORE azione rifiutata: ", a, " ", m.S["attesa"])
					errori += 1
					break
			if m.S["attesa"] == null or m.S["attesa"]["tipo"] != "fine":
				print("ERRORE partita non finita: modo=%s giocatori=%d seme=%d passi=%d attesa=%s" % [conf[0], conf[1], p, passi, m.S["attesa"]])
				errori += 1
				continue
			# controlli di coerenza
			for g in m.S["G"]:
				var su_caselle := 0
				for c in m.S["cor_luogo"]:
					if m.S["cor_luogo"][c] == m.S["G"].find(g):
						su_caselle += 1
				if g["sard_scorta"] < 0 or g["sard_guarn"] < 0 or g["sard_conf"] < 0 or g["conf"] < 0 or g["guarn"] < 0:
					print("ERRORE unita negative: ", g["nome"])
					errori += 1
				if g["cor_scorta"] + g["cor_guarn"] + g["cor_conf"] + su_caselle != 2:
					print("ERRORE corazzate: ", g["nome"], " ", g["cor_scorta"], g["cor_guarn"], g["cor_conf"], su_caselle)
					errori += 1
				if g["scorta"] + g["guarn"] + g["conf"] + g["negoziatori"] + g["esemplari"] != 12:
					print("ERRORE truppe: ", g["nome"], " ", g["scorta"], " ", g["guarn"], " ", g["conf"])
					errori += 1
				for r in ["solari", "spezia", "acqua", "pv"]:
					if g[r] < 0:
						print("ERRORE risorsa negativa: ", g["nome"], " ", r)
						errori += 1
			for g in m.S["G"]:
				if g["tipo"] == "umano":
					usati[g["leader"]] = usati.get(g["leader"], 0) + 1
					comandanti += g["abilita"].size()
			somma_round += m.S["round"]
			conta += 1
			for g in m.S["G"]:
				tessere += g["tech"].size()
			var cl := m.classifica()
			vittorie["umano" if m.S["G"][cl[0]]["tipo"] == "umano" else "rivale"] += 1
	print("partite finite: %d, round medi: %.1f, vittorie: %s, errori: %d" % [conta, float(somma_round) / max(1, conta), vittorie, errori])
	Dati.ix = true
	Dati.imm = true
	Dati.bl = true
	Dati.blt = false
	assert(Dati.mazzo_intrighi().size() == 83)
	assert(Dati.mazzo_impero().size() == 151)
	print("leader usati: ", usati, " - Abilita dei Comandanti prese: ", comandanti, " - tessere Tecnologia in mano a fine partita: ", tessere)
	print("mazzi: impero %d, intrighi %d, hagal solitario %d, hagal due %d" % [Dati.mazzo_impero().size(), Dati.mazzo_intrighi().size(), Dati.mazzo_hagal(1).size(), Dati.mazzo_hagal(2).size()])
	quit(1 if errori > 0 else 0)

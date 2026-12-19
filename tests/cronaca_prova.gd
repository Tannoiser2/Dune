extends SceneTree
## Partita con 3 IA (caratteri diversi) e un "umano" che gioca a caso: stampa i commenti
func _init():
	var args := OS.get_cmdline_user_args()
	var up := "up" in args
	var seme := 7
	for x in args:
		if x.begins_with("seme:"):
			seme = int(x.substr(5))
	var g := [{"nome": "Stefano", "leader": "paul" if not up else "feyd", "ia": false}]
	var st := ["piagnucolone", "aggressivo", "ironico", "sadico", "mentat", "fanatico"]
	st.shuffle()
	var lead := ["leto", "ariana", "rabban"] if not up else ["shaddam", "jessica", "gurney"]
	for k in 3:
		g.append({"nome": "IA%d" % k, "leader": lead[k], "ia": true, "stile": st[k]})
	var cfg := {"up": up, "modo": "locale", "giocatori": g, "seme": seme, "ix": not up, "imm": not up, "bl": not up, "traguardo": 10}
	var m := Motore.nuova(cfg)
	IA.W["fin"] = 4
	IA.W["camp"] = 1
	var cr := Cronaca.new()
	cr.dopo(m)
	var rng := RandomNumberGenerator.new()
	rng.seed = seme
	var passi := 0
	var t_q := 0
	while m.S["attesa"] != null and m.S["attesa"]["tipo"] != "fine" and passi < 4000:
		passi += 1
		var att: Dictionary = m.S["attesa"]
		var a: Dictionary
		if att["tipo"] == "rivale":
			a = {"t": "continua"}
		elif m.e_ia(att["g"]):
			a = IA.scegli(m)
		else:
			var az: Array = m.azioni()
			a = az[rng.randi() % az.size()]
			var t0 := Time.get_ticks_msec()
			cr.prima_mossa(m, a)
			t_q = max(t_q, Time.get_ticks_msec() - t0)
		if not m.fai(a):
			break
		cr.dopo(m)
	for gg in g:
		print(gg["nome"], " = ", gg.get("stile", "umano"))
	for l in m.S["log"]:
		if ": «" in l or l.begins_with("Round"):
			print(l)
	print("PASSI ", passi, " fine ", m.S["attesa"]["tipo"] if m.S["attesa"] != null else "null", " max ms qualità ", t_q)
	for s in st:
		print(s, " varianti ", Frasi.varianti(s))
	quit()

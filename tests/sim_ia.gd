extends SceneTree
## Partite tra IA e giocatori a caso: l'IA deve vincere quasi sempre
func _init():
	var args := OS.get_cmdline_user_args()
	var n := int(args[0]) if args.size() > 0 else 4
	var up := args.size() > 1 and args[1].begins_with("up")
	var esp := args.size() > 1 and args[1] == "upesp"
	var vinte := 0
	var tempo_tot := 0
	var mosse_ia := 0
	var errori := 0
	for p in n:
		var leaders := ["muaddib", "gurney", "feyd", "irulan"] if up else ["paul", "leto", "barone", "rabban"]
		if esp:
			leaders = ["rhombur", "tuek", "duncan", "yuna"]
		var gg := []
		for k in 3:
			gg.append({"nome": "G%d" % k, "leader": leaders[k], "ia": k == (p % 3)})
		var m := Motore.nuova({"up": up, "modo": "locale", "giocatori": gg, "seme": 100 + p, "ix": esp, "imm": esp, "bl": esp, "choam": esp})
		var rng := RandomNumberGenerator.new()
		rng.seed = p
		var passi := 0
		while m.S["attesa"] != null and m.S["attesa"]["tipo"] != "fine" and passi < 6000:
			passi += 1
			var att: Dictionary = m.S["attesa"]
			var a: Dictionary
			if att["tipo"] == "rivale":
				a = {"t": "continua"}
			elif m.e_ia(att["g"]):
				var t0 := Time.get_ticks_msec()
				a = IA.scegli(m)
				tempo_tot += Time.get_ticks_msec() - t0
				mosse_ia += 1
			else:
				var az := m.azioni()
				a = az[rng.randi() % az.size()]
			if not m.fai(a):
				errori += 1
				break
		var cl := m.classifica()
		var ia_i := p % 3
		if cl[0] == ia_i:
			vinte += 1
		var pv := []
		for g in m.S["G"]:
			pv.append(g["pv"])
		print("partita ", p, " round ", m.S["round"], " pv ", pv, " IA=", ia_i, " vince ", cl[0])
	print("IA vince ", vinte, "/", n, " - ms medi per mossa: ", tempo_tot / max(1, mosse_ia), " - errori ", errori)
	quit()

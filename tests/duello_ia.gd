extends SceneTree
## Tre IA: una con i pesi «nuovi» (argomenti k=v), due con i pesi «vecchi» (argomenti v:k=v). Il posto ruota.
func _init():
	var args := OS.get_cmdline_user_args()
	var n := int(args[0])
	var up := false
	var da := 0
	var nuovi := {}
	var vecchi := {}
	for a in args.slice(1):
		if a == "up": up = true
		elif a.begins_with("da:"): da = int(a.substr(3))
		elif a.begins_with("v:"): vecchi[a.substr(2).split("=")[0]] = float(a.substr(2).split("=")[1])
		elif "=" in a: nuovi[a.split("=")[0]] = float(a.split("=")[1])
	var vinte := 0
	var diff := 0.0
	for p in range(da, da + n):
		var leaders := ["muaddib", "gurney", "feyd", "irulan", "jessica", "margot"] if up else ["paul", "leto", "barone", "rabban", "ilban", "ariana"]
		var gg := []
		for k in 3:
			gg.append({"nome": "G%d" % k, "leader": leaders[(p + k) % leaders.size()], "ia": true})
		var m := Motore.nuova({"up": up, "modo": "locale", "giocatori": gg, "seme": 900 + p})
		var io := p % 3
		IA.WG = {}
		for k in 3:
			IA.WG[k] = nuovi if k == io else vecchi
		var passi := 0
		while m.S["attesa"] != null and m.S["attesa"]["tipo"] != "fine" and passi < 8000:
			passi += 1
			var att: Dictionary = m.S["attesa"]
			var a: Dictionary = {"t": "continua"} if att["tipo"] == "rivale" else IA.scegli(m)
			if not m.fai(a):
				print("ERRORE mossa")
				break
		var mx := 0
		for j in 3:
			if j != io: mx = max(mx, m.S["G"][j]["pv"])
		diff += float(m.S["G"][io]["pv"] - mx)
		if m.classifica()[0] == io: vinte += 1
		var pv := []
		for g in m.S["G"]: pv.append(g["pv"])
		print("partita ", p, " nuova=", io, " pv ", pv)
	print("DIFF ", snapped(diff / n, 0.01), " NUOVA vince ", vinte, "/", n)
	quit()

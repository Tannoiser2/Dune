extends SceneTree
## L'IA al posto del giocatore nel solitario contro i Rivali
func _init():
	var args := OS.get_cmdline_user_args()
	var n := int(args[0]) if args.size() > 0 else 4
	var up := args.size() > 1 and args[1] == "up"
	for a in args.slice(1):
		if "=" in a:
			IA.W[a.split("=")[0]] = float(a.split("=")[1])
	var vinte := 0
	var errori := 0
	for p in n:
		var cfg := {"up": up, "modo": "solitario", "giocatori": [{"nome": "IA", "leader": "muaddib" if up else "paul", "ia": true}], "seme": 300 + p}
		if up:
			cfg["rivali"] = ["r_margot", "r_staban"]
			cfg["difficolta"] = "sardaukar"
		else:
			cfg["rivali"] = ["memnon", "rabban"]
			cfg["difficolta"] = "sardaukar"
		var m := Motore.nuova(cfg)
		var passi := 0
		while m.S["attesa"] != null and m.S["attesa"]["tipo"] != "fine" and passi < 6000:
			passi += 1
			var att: Dictionary = m.S["attesa"]
			var a: Dictionary = {"t": "continua"} if att["tipo"] == "rivale" else IA.scegli(m)
			if not m.fai(a):
				errori += 1
				break
		var cl := m.classifica()
		if cl[0] == 0:
			vinte += 1
		var pv := []
		for g in m.S["G"]:
			pv.append(g["pv"])
		var g0: Dictionary = m.S["G"][0]
		var tot: int = g0["mazzo"].size() + g0["mano"].size() + g0["scarti"].size() + g0["giocate"].size() + g0["rivelate"].size()
		var ms := ""
		for l in m.S["log"]:
			var t := str(l)
			if t.begins_with("IA ") and ("Maestro" in t or "Consiglio" in t or "Alleanza" in t or "vince" in t or "acquisisce" in t):
				ms += "\n    R? " + t
		print("partita ", p, " round ", m.S["round"], " pv ", pv, " mazzo ", tot, " maestro ", g0["maestro"], " consiglio ", g0.get("consiglio", false), ms)
	print("IA vince ", vinte, "/", n, " errori ", errori)
	quit()

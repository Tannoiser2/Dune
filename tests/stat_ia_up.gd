extends SceneTree
## Statistiche dell'IA in Uprising contro i Rivali: da dove vengono i punti, cosa usa
func _init():
	var args := OS.get_cmdline_user_args()
	var n := int(args[0]) if args.size() > 0 else 6
	var choam := false
	var base := false
	var da := 0
	var diff_s := "sardaukar"
	for a in args.slice(1):
		if a == "choam": choam = true
		elif a == "base": base = true
		elif a.begins_with("da:"): da = int(a.substr(3))
		elif a.begins_with("diff:"): diff_s = a.substr(5)
		elif "=" in a:
			IA.W[a.split("=")[0]] = float(a.split("=")[1])
	var vinte := 0
	var tempo := 0
	var diff := 0.0
	var mosse := 0
	var tmax := 0
	var conti := {}
	var leaders := ["muaddib", "gurney", "feyd", "irulan", "jessica", "margot", "amber", "staban"]
	for p in range(da, da + n):
		var cfg := {"up": not base, "choam": choam, "modo": "solitario", "giocatori": [{"nome": "IA", "leader": leaders[p % leaders.size()], "ia": true}], "seme": 500 + p, "rivali": ["r_margot", "r_staban"], "difficolta": diff_s}
		if base:
			cfg["giocatori"][0]["leader"] = ["paul", "leto", "barone", "rabban", "ilban", "ariana", "memnon", "helena"][p % 8]
			cfg["rivali"] = ["memnon", "rabban"] if cfg["giocatori"][0]["leader"] != "memnon" and cfg["giocatori"][0]["leader"] != "rabban" else ["leto", "ariana"]
		var m := Motore.nuova(cfg)
		var passi := 0
		while m.S["attesa"] != null and m.S["attesa"]["tipo"] != "fine" and passi < 6000:
			passi += 1
			var att: Dictionary = m.S["attesa"]
			var t0 := Time.get_ticks_msec()
			var a: Dictionary = {"t": "continua"} if att["tipo"] == "rivale" else IA.scegli(m)
			if att["tipo"] != "rivale":
				tempo += Time.get_ticks_msec() - t0
				mosse += 1
				tmax = max(tmax, Time.get_ticks_msec() - t0)
			if not m.fai(a):
				break
		var mx := 0
		for j in range(1, m.S["G"].size()): mx = max(mx, m.S["G"][j]["pv"])
		diff += float(m.S["G"][0]["pv"] - mx)
		if m.classifica()[0] == 0:
			vinte += 1
		var pv := []
		for g in m.S["G"]:
			pv.append(g["pv"])
		for l in m.S["log"]:
			var t := str(l)
			for chi in ["IA", m.S["G"][1]["nome"]]:
				if not t.begins_with(chi + " "):
					continue
				var k := ""
				if "evoca" in t: k = "vermi"
				elif "piazza una Spia" in t: k = "spie"
				elif "raccoglie informazioni" in t: k = "info"
				elif "infiltra" in t: k = "infiltra"
				elif "completa un contratto" in t: k = "contratti"
				elif "Uncini" in t: k = "uncini"
				elif "abbina" in t: k = "icone"
				elif "Punti Vittoria" in t or "Punto Vittoria" in t: k = "pv_eventi"
				elif "acquisisce" in t: k = "carte"
				elif "Maestro" in t: k = "maestro"
				if k != "":
					var kk := ("ia_" if chi == "IA" else "riv_") + k
					conti[kk] = conti.get(kk, 0) + 1
		var G0: Dictionary = m.S["G"][0]
		print("partita ", p, " ", G0["leader"], " round ", m.S["round"], " pv ", pv, " maestro ", G0["maestro"], " consiglio ", G0.get("consiglio", false), " uncini ", G0.get("uncini", false), " infl ", G0["infl"], " carte ", G0["mazzo"].size() + G0["scarti"].size() + G0["mano"].size() + G0["giocate"].size())
	print("DIFF ", snapped(diff / n, 0.01), " IA vince ", vinte, "/", n, " ms medi ", tempo / max(1, mosse), " max ", tmax)
	var ks := conti.keys()
	ks.sort()
	for k in ks:
		print("  ", k, ": ", conti[k])
	quit()

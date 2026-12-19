extends SceneTree
func _init():
	var cfg := {"up": true, "modo": "solitario", "giocatori": [{"nome": "IA", "leader": "muaddib", "ia": true}], "seme": 500, "rivali": ["r_margot", "r_staban"], "difficolta": "sardaukar"}
	var m := Motore.nuova(cfg)
	var passi := 0
	var r := -1
	while m.S["attesa"] != null and m.S["attesa"]["tipo"] != "fine" and passi < 6000:
		passi += 1
		var att: Dictionary = m.S["attesa"]
		if m.S["round"] != r:
			r = m.S["round"]
			var g: Dictionary = m.S["G"][0]
			print("R", r, " guarn ", g["guarn"], " sol ", g["solari"], " spe ", g["spezia"], " acq ", g["acqua"], " intr ", g["intrighi"].size(), " mazzo ", g["mazzo"].size() + g["scarti"].size() + g["mano"].size(), " | rivali guarn ", m.S["G"][1]["guarn"], " ", m.S["G"][2]["guarn"])
		var a: Dictionary = {"t": "continua"} if att["tipo"] == "rivale" else IA.scegli(m)
		if not m.fai(a):
			break
	for l in m.S["log"]:
		print(l)
	quit()

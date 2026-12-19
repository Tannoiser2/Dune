extends SceneTree
func _init() -> void:
	Dati.up = true; Dati.bl = true; Dati.choam = true; Dati.ix = false
	var mancanti := []
	var imp := Dati.mazzo_impero()
	for id in DatiBl.IMPERO_UP:
		if not id in imp: mancanti.append("mazzo:" + id)
		if not FileAccess.file_exists(Dati.file_carta(id)): mancanti.append(Dati.file_carta(id))
	var intr := Dati.mazzo_intrighi()
	for id in DatiBl.INTRIGHI_UP:
		if not id in intr: mancanti.append("intr:" + id)
		if not FileAccess.file_exists(Dati.file_intrigo(id)): mancanti.append(Dati.file_intrigo(id))
	for id in DatiBl.CONFLITTI_UP:
		if not FileAccess.file_exists(Dati.file_conflitto(id)): mancanti.append(Dati.file_conflitto(id))
	for id in DatiBl.LEADER_UP.keys() + DatiBl.RIVALI_UP.keys():
		if not FileAccess.file_exists(Dati.file_leader(id)): mancanti.append(Dati.file_leader(id))
		if not Dati.leader_esiste(id): mancanti.append("esiste:" + id)
	for id in DatiBl.CONTRATTI_UP:
		if not FileAccess.file_exists(Dati.file_contratto(id)): mancanti.append(Dati.file_contratto(id))
	print("rivali: ", Dati.ordine_rivali_up())
	print("leader: ", Dati.ordine_leader())
	print("conflitti: ", Dati.conflitti_per_livello())
	print("mancanti: ", mancanti)
	quit()

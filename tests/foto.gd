extends SceneTree
## Fotografie dell'interfaccia a varie risoluzioni: menu, partita, scelte.
## Uso: xvfb-run godot --path . -s tests/foto.gd -- LARGxALT cartella

var main
var cart := "/tmp/foto"
var pref := ""

func _init() -> void:
	var arg := OS.get_cmdline_user_args()
	var dim := Vector2i(1920, 1080)
	if arg.size() > 0:
		var p := arg[0].split("x")
		dim = Vector2i(int(p[0]), int(p[1]))
	if arg.size() > 1:
		cart = arg[1]
	pref = "%dx%d" % [dim.x, dim.y]
	DirAccess.make_dir_recursive_absolute(cart)
	root.size = dim
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	_giro()

func scatta(nome: String) -> void:
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s_%s.png" % [cart, pref, nome])

func _giro() -> void:
	await scatta("1_menu")
	main._menu_solitario()
	await scatta("2_solitario")
	main._menu_locale()
	await scatta("3_locale")
	main.scelte["leader"] = "leto"
	main._avvia({"modo": "solitario", "giocatori": [{"nome": "Tu", "leader": "leto"}], "rivali": ["memnon", "rabban"], "difficolta": "sardaukar", "seme": 77})
	await scatta("4_partita")
	main._tocca_mano(0)
	await scatta("5_carta_scelta")
	# qualche turno a caso per popolare il tabellone
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var m = main.m
	for k in 60:
		if m.S["attesa"] == null or m.S["attesa"]["tipo"] == "fine" or m.S["round"] >= 4:
			break
		var az = m.azioni()
		var a = az[rng.randi() % az.size()]
		m.fai(a)
	main._dopo_mossa()
	await scatta("6_avanti")
	main.tavolo.imposta_2d(true)
	main._ridisegna()
	await scatta("7_due_d")
	main.tavolo.imposta_2d(false)
	for k in 400:
		if m.S["attesa"] == null or m.S["attesa"]["tipo"] in ["fine", "scelta", "compra"]:
			break
		var az = m.azioni()
		m.fai(az[rng.randi() % az.size()])
	main._dopo_mossa()
	await scatta("8_scelta_o_compra")
	if m.S["attesa"]["tipo"] == "compra":
		main._tocca_fila("fila", 0, m.S["fila"][0])
		await scatta("9_anteprima")
	# Ascesa di Ix
	main.scelte["ix"] = true
	main._menu_solitario()
	await scatta("a_ix_menu")
	main._avvia({"modo": "solitario", "giocatori": [{"nome": "Tu", "leader": "rhombur"}], "rivali": ["hundro", "rabban"], "difficolta": "sardaukar", "seme": 91, "ix": true})
	m = main.m
	for k in 500:
		if m.S["attesa"] == null or m.S["attesa"]["tipo"] == "fine" or m.S["round"] >= 6:
			break
		var az = m.azioni()
		m.fai(az[rng.randi() % az.size()])
	main._dopo_mossa()
	await scatta("b_ix_partita")
	main._finestra_tech()
	await scatta("c_ix_tech")
	main._anteprima(Dati.file_carta("esmar_tuek"), [])
	await scatta("d_ix_carta")
	# Immortalità insieme a Ix
	main.scelte["imm"] = true
	main._menu_solitario()
	await scatta("e_imm_menu")
	main._avvia({"modo": "solitario", "giocatori": [{"nome": "Tu", "leader": "paul"}], "rivali": ["memnon", "rabban"], "difficolta": "mercenario", "seme": 23, "ix": true, "imm": true})
	m = main.m
	for k in 700:
		if m.S["attesa"] == null or m.S["attesa"]["tipo"] == "fine" or m.S["round"] >= 7:
			break
		var az = m.azioni()
		m.fai(az[rng.randi() % az.size()])
	main._dopo_mossa()
	await scatta("f_imm_partita")
	main._finestra_tleilax()
	await scatta("g_imm_plancia")
	main._anteprima(Dati.file_carta("ghola"), [])
	await scatta("h_imm_carta")
	# Bloodlines con le altre due espansioni
	main.scelte["bl"] = true
	main._menu_solitario()
	await scatta("i_bl_menu")
	main._avvia({"modo": "solitario", "giocatori": [{"nome": "Tu", "leader": "tuek"}], "rivali": ["piter_bl", "rabban"], "difficolta": "mercenario", "seme": 51, "ix": true, "imm": true, "bl": true})
	m = main.m
	for k in 900:
		if m.S["attesa"] == null or m.S["attesa"]["tipo"] == "fine" or m.S["round"] >= 6:
			break
		var az = m.azioni()
		m.fai(az[rng.randi() % az.size()])
	main._dopo_mossa()
	await scatta("j_bl_partita")
	main._finestra_sardaukar()
	await scatta("k_bl_sardaukar")
	UI.svuota(main.strato_dialogo)
	for gi in m.S["G"].size():
		var gg: Dictionary = m.S["G"][gi]
		gg["cor_guarn"] = 1
		gg["cor_conf"] = 1
		gg["sard_guarn"] = 1
		gg["sard_conf"] = 1
		gg["conf"] = 3
		gg["maestro"] = true
		gg["agenti"] = 1
	for cc in m.S["controllo"]:
		m.S["controllo"][cc] = 0 if cc == "arrakeen" else 1
	main._ridisegna()
	var vecchio: Vector3 = main.tavolo.centro
	main.tavolo.centro = Tavolo.p3(Dati.POS_BANDIERA["arrakeen"])
	main.tavolo.dist = 9.0
	main.tavolo._camera()
	await scatta("q_stendardi")
	main.tavolo.centro = Tavolo.p3(Dati.POS_CONFLITTO)
	main.tavolo.dist = 8.5
	main.tavolo._camera()
	await scatta("p_miniature")
	main.tavolo.centro = vecchio
	main.tavolo.dist = 31.0
	main.tavolo._camera()
	# Modulo Tecnologia di Bloodlines senza Ix, con Kota Odax
	main._avvia({"modo": "solitario", "giocatori": [{"nome": "Tu", "leader": "kota"}], "rivali": ["piter_bl", "tuek"], "difficolta": "mercenario", "seme": 52, "bl": true, "blt": true})
	m = main.m
	for k in 600:
		if m.S["attesa"] == null or m.S["attesa"]["tipo"] == "fine" or m.S["round"] >= 4:
			break
		var az3 = m.azioni()
		m.fai(az3[rng.randi() % az3.size()])
	if m.S["G"][0]["tech"].is_empty():
		m.S["G"][0]["tech"] = ["servoricevitori", "globi_luminosi", "navette_sbarco"]
	main._dopo_mossa()
	await scatta("l_bl_tecnologia")
	main._finestra_tech()
	await scatta("l2_tech_finestra")
	UI.svuota(main.strato_dialogo)
	main.scelte["bl"] = true
	main.scelte["blt"] = true
	main.scelte["ix"] = false
	main._menu_solitario()
	await scatta("l3_menu_tecnologia")
	m = main.m
	for k in 8000:
		if m.S["attesa"] == null or m.S["attesa"]["tipo"] == "fine":
			break
		var az2 = m.azioni()
		m.fai(az2[rng.randi() % az2.size()])
	main._dopo_mossa()
	await scatta("m_fine")
	main._replay()
	for i in 260:
		await process_frame
	await scatta("n_replay")
	main._menu_solitario()
	main.scelte["ix"] = true
	main.scelte["trag"] = 12
	main._menu_solitario()
	await scatta("o_menu_epica")
	quit()

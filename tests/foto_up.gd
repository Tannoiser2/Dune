extends SceneTree
## Fotografie di Uprising: menu, partita in solitario con il modulo CHOAM, scelte, finestre.
## Uso: xvfb-run godot --path . -s tests/foto_up.gd -- LARGxALT cartella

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
	root.get_texture().get_image().save_png("%s/%s_up_%s.png" % [cart, pref, nome])

func _giro() -> void:
	for i in 4:
		await process_frame
	main._usa_gioco("up")
	main._menu()
	await scatta("1_menu")
	main.scelte["choam"] = true
	main.scelte["tec_up"] = true
	main._menu_solitario()
	await scatta("2_solitario")
	main.scelte["n"] = 2
	main._menu_locale()
	await scatta("3_locale")
	main.scelte["leader"] = "feyd"
	main._avvia({"modo": "solitario", "giocatori": [{"nome": "Tu", "leader": "feyd"}], "rivali": ["r_margot", "r_muaddib"], "difficolta": "sardaukar", "seme": 77})
	await scatta("4_partita")
	main._tocca_mano(0)
	await scatta("5_carta_scelta")
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var m = main.m
	for k in 900:
		if m.S["attesa"] == null or m.S["attesa"]["tipo"] == "fine" or m.S["round"] >= 6:
			break
		var az = m.azioni()
		var a = az[rng.randi() % az.size()]
		if a["t"] == "rivela" and az.size() > 1:
			a = az[rng.randi() % az.size()]
		m.fai(a)
	m.S["G"][0]["vermi"] = 2
	m.S["G"][1]["vermi"] = 1
	main._dopo_mossa()
	await scatta("6_avanti")
	main.tavolo.imposta_2d(true)
	main._ridisegna()
	await scatta("7_due_d")
	main.tavolo.imposta_2d(false)
	main._ridisegna()
	for k in 400:
		if m.S["attesa"] == null or m.S["attesa"]["tipo"] in ["fine", "scelta"]:
			break
		var az = m.azioni()
		m.fai(az[rng.randi() % az.size()])
	main._dopo_mossa()
	await scatta("8_scelta")
	main._finestra_vinti()
	await scatta("9_vinti")
	main._finestra_contratti()
	await scatta("a_contratti")
	UI.svuota(main.strato_dialogo)
	main._finestra_tech()
	await scatta("a2_tech")
	UI.svuota(main.strato_dialogo)
	for k in 3000:
		if m.S["attesa"] == null or m.S["attesa"]["tipo"] == "fine":
			break
		var az = m.azioni()
		m.fai(az[rng.randi() % az.size()])
	main._dopo_mossa()
	await scatta("b_fine")
	quit()

extends SceneTree
## Fotografie di Uprising con le espansioni (Ix, Immortalità, Bloodlines): menu, tabellone, pedine
var main
var cart := "/tmp/foto"
var pref := ""

func _init() -> void:
	var arg := OS.get_cmdline_user_args()
	var dim := Vector2i(1920, 1080)
	if arg.size() > 0:
		var p := arg[0].split("x")
		dim = Vector2i(int(p[0]), int(p[1]))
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
	root.get_texture().get_image().save_png("%s/%s_upx_%s.png" % [cart, pref, nome])

func _giro() -> void:
	for i in 4:
		await process_frame
	main.scelte["ix"] = true
	main.scelte["imm"] = true
	main.scelte["bl"] = true
	main.scelte["choam"] = true
	main._usa_gioco("up")
	main._menu_solitario()
	await scatta("1_solitario")
	main._menu_locale()
	await scatta("2_locale")
	main._avvia({"modo": "locale", "giocatori": [{"nome": "Rosso", "leader": "mohiam"}, {"nome": "Blu", "leader": "tuek"}, {"nome": "Verde", "leader": "liet"}, {"nome": "Giallo", "leader": "fenring"}], "seme": 31})
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var m = main.m
	for k in 1400:
		if m.S["attesa"] == null or m.S["attesa"]["tipo"] == "fine" or m.S["round"] >= 5:
			break
		var az = m.azioni()
		var a = az[rng.randi() % az.size()]
		if a["t"] == "rivela" and az.size() > 1:
			a = az[rng.randi() % az.size()]
		m.fai(a)
	m.S["G"][0]["cor_guarn"] = 1
	m.S["G"][0]["cor_conf"] = 1
	m.S["G"][1]["sard_guarn"] = 1
	m.S["G"][2]["sard_conf"] = 1
	m.S["G"][0]["negoziatori"] = 2
	m.S["G"][1]["mercantile"] = 2
	main._ridisegna()
	await scatta("3_partita")
	if m.S["attesa"] != null and m.S["attesa"]["tipo"] == "turno":
		var gi: int = m.S["attesa"]["g"]
		m.S["G"][gi]["mano"] = ["osservatore", "guerra_santa", "pretese_choam", "logistica", "affari"]
		m.S["G"][gi]["intrighi"] = ["ordini_falsi", "negoziazione", "afferrare_arrakis"]
		main._ridisegna()
		await scatta("3b_mano")
	main.tavolo.dist *= 0.55
	main.tavolo.centro = Tavolo.p3([0.85, 0.15])
	main.tavolo._camera()
	await scatta("4_ix")
	main.tavolo.centro = Tavolo.p3([0.45, 0.4])
	main.tavolo._camera()
	await scatta("5_stazione")
	main.tavolo.centro = Tavolo.p3([0.6, 0.85])
	main.tavolo._camera()
	await scatta("6_tuek")
	quit()

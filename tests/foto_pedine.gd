extends SceneTree
## Fotografie delle pedine: Muro Scudo, Uncini, gettoni delle Alleanze e segnalini di Combattimento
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
	root.get_texture().get_image().save_png("%s/%s_ped_%s.png" % [cart, pref, nome])

func _prepara(m, up: bool) -> void:
	var G: Array = m.S["G"]
	G[0]["conf"] = 4; G[0]["spade"] = 3
	G[1]["conf"] = 2; G[1]["spade"] = 0
	if G.size() > 2:
		G[2]["conf"] = 9; G[2]["spade"] = 7
	if up:
		G[0]["uncini"] = true
		G[1]["uncini"] = true
		G[1]["vermi"] = 1
	m.S["alleanze"]["fremen"] = 0
	m.S["alleanze"]["imp"] = 1

func _giro() -> void:
	for i in 4:
		await process_frame
	main._usa_gioco("up")
	main._avvia({"modo": "locale", "giocatori": [{"nome": "Rosso", "leader": "feyd"}, {"nome": "Blu", "leader": "jessica"}, {"nome": "Verde", "leader": "gurney"}], "seme": 77})
	_prepara(main.m, true)
	main._ridisegna()
	await scatta("1_up")
	main.tavolo.dist *= 0.5
	main.tavolo.centro = Tavolo.p3([0.55, 0.72])
	main.tavolo._camera()
	await scatta("2_up_vicino")
	main.tavolo.centro = Tavolo.p3([0.68, 0.46])
	main.tavolo._camera()
	await scatta("3_up_muro")
	main._usa_gioco("base")
	main._avvia({"modo": "locale", "giocatori": [{"nome": "Rosso", "leader": "paul"}, {"nome": "Blu", "leader": "leto"}, {"nome": "Verde", "leader": "barone"}], "seme": 77, "ix": false, "imm": false, "bl": false})
	_prepara(main.m, false)
	main._ridisegna()
	await scatta("4_base")
	main.tavolo.dist *= 0.5
	main.tavolo.centro = Tavolo.p3([0.7, 0.85])
	main.tavolo._camera()
	await scatta("5_base_vicino")
	quit()

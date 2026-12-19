extends SceneTree
## Fotografie dei menu con l'IA e di una partita contro l'IA che avanza da sola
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
	root.get_texture().get_image().save_png("%s/%s_ia_%s.png" % [cart, pref, nome])

func _giro() -> void:
	for i in 4:
		await process_frame
	main.scelte["avv_ia"] = true
	main.scelte["n_ia"] = 3
	main._menu_solitario()
	await scatta("1_solitario")
	main.scelte["gioco"] = "up"
	main._usa_gioco("up")
	main._menu_solitario()
	await scatta("2_solitario_up")
	main.scelte["n"] = 4
	main.scelte["ia_l"] = [false, true, false, true]
	main._menu_locale()
	await scatta("3_locale_up")
	main.scelte["gioco"] = "base"
	main._usa_gioco("base")
	main._menu_locale()
	await scatta("4_locale")
	# partita: tutti IA tranne nessuno, per vederla avanzare da sola
	main.scelte["ia_l"] = [true, true, true, true]
	main.scelte["n"] = 3
	main._avvia({"modo": "locale", "giocatori": [{"nome": "Paul (IA)", "leader": "paul", "ia": true}, {"nome": "Leto (IA)", "leader": "leto", "ia": true}, {"nome": "Barone (IA)", "leader": "barone", "ia": true}], "seme": 7})
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 8000 and main.m.S["round"] < 3:
		await create_timer(0.5).timeout
	await scatta("5_partita")
	t0 = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 20000 and not (main.fumetto != null and is_instance_valid(main.fumetto) and main.fumetto.modulate.a > 0.95):
		await create_timer(0.1).timeout
	await scatta("6_commento")
	print("fumetto: ", main.ultimo_fumetto)
	print("round raggiunto ", main.m.S["round"], " mosse ", main.contatore)
	quit()

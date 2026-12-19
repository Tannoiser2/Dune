extends Control
## Dune: Imperium - schermata principale: menu, tavolo di gioco, mano, scelte, stanza con i telefoni.

const CHIAVE := "dune_partita"
const LARG_DESTRA := 560.0
const ALT_MANO := 268.0

var m: Motore = null
var rete: Rete
var tavolo: Tavolo
var strato_gioco: Control
var strato_menu: Control
var strato_dialogo: Control
## commenti dei giocatori IA (li calcola chi ospita) e fumetto sullo schermo
var cronaca: Cronaca = null
var fumetto: PanelContainer = null
var ultimo_fumetto := ""
var pannello_giu: PanelContainer
var box_destra: VBoxContainer
var box_fila: HBoxContainer
var box_mano: HBoxContainer
var box_azioni: HBoxContainer
var lab_messaggio: Label
var carta_scelta := -1
const PAUSA_RIVALE := 1.1        # secondi fra un turno dei Rivali e il successivo
const PAUSA_IA := 0.9            # secondi prima di ogni mossa di un giocatore IA
var codice_salva := ""          # codice per riprendere la partita da un altro dispositivo
var chiesto_remoto := false
var carta_innesto := -1          # seconda carta della coppia innestata (Immortalità)
var vista := 0                 # il giocatore di cui si vede la mano
var tv := false                # tavolo per i telefoni: le mani stanno sui telefoni
var online := false            # chi ospita una partita online: gioca dal suo schermo, gli altri dal loro
var ospite := false            # entrato nella partita online di un altro: lo stato arriva da chi ospita
var mio_uid := ""
var tieni_finestra := false
var remoti := {}               # posto (indice giocatore) -> uid del telefono
var lobby := {}                # uid -> {"nome", "leader"}
var contatore := 0
var codice_stanza := ""
var url_stanza := ""
var qr_dati := ""
var diario_aperto := false
var scelte := {"leader": "paul", "diff": "mercenario", "n": 2, "leader_l": ["paul", "leto", "barone", "rabban"], "ia_l": [false, false, false, false], "avv_ia": false, "n_ia": 2, "ia_tv": 0, "ix": false, "imm": false, "bl": false, "blt": false, "tec_up": false, "trag": 10,
	"gioco": "base", "choam": false, "rivali": ["r_margot", "r_staban"], "rivale2": "r_gurney", "diff_up": "sardaukar"}
var dialogo_chiave := ""
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	UI.prepara()
	theme = UI.tema()
	rng.randomize()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var sfondo := ColorRect.new()
	sfondo.color = UI.SCURO
	sfondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sfondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sfondo)
	rete = Rete.new()
	add_child(rete)
	rete.evento.connect(_evento_rete)
	# le espansioni si possono accendere anche dall'indirizzo: ?ix=1&imm=1
	var par := rete.parametri()
	scelte["ix"] = str(par.get("ix", "")) == "1"
	scelte["imm"] = str(par.get("imm", "")) == "1"
	scelte["bl"] = str(par.get("bl", "")) == "1"
	scelte["blt"] = scelte["bl"] and str(par.get("blt", "")) == "1"
	var entra_subito: String = str(par.get("entra", ""))
	scelte["choam"] = str(par.get("choam", "")) == "1"
	scelte["tec_up"] = str(par.get("blt", "")) == "1"
	if str(par.get("up", "")) == "1":
		_usa_gioco("up")
	Dati.bl = scelte["bl"]
	Dati.blt = scelte["blt"]
	Dati.ix = scelte["ix"]
	_costruisci_gioco()
	strato_menu = Control.new()
	strato_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(strato_menu)
	strato_dialogo = Control.new()
	strato_dialogo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	strato_dialogo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(strato_dialogo)
	_menu()
	if entra_subito != "":
		_finestra_entra(entra_subito.to_upper())

# ================================================================== struttura del tavolo di gioco
func _costruisci_gioco() -> void:
	strato_gioco = Control.new()
	strato_gioco.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	strato_gioco.visible = false
	add_child(strato_gioco)
	tavolo = Tavolo.new()
	tavolo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tavolo.offset_right = -LARG_DESTRA
	tavolo.offset_bottom = -ALT_MANO
	tavolo.offset_top = 150
	strato_gioco.add_child(tavolo)
	tavolo.casella_toccata.connect(_casella)
	# in alto: la Fila dell'Impero
	var su := UI.pannello(UI.PANNELLO, Color(0.45, 0.35, 0.18), 8)
	su.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	su.offset_right = -LARG_DESTRA
	su.offset_bottom = 150
	strato_gioco.add_child(su)
	var sc := ScrollContainer.new()
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	su.add_child(sc)
	box_fila = HBoxContainer.new()
	box_fila.add_theme_constant_override("separation", 10)
	sc.add_child(box_fila)
	# in basso: messaggio, mano e pulsanti
	var giu := UI.pannello(UI.PANNELLO, Color(0.45, 0.35, 0.18), 8)
	giu.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	giu.offset_right = -LARG_DESTRA
	giu.offset_top = -ALT_MANO
	strato_gioco.add_child(giu)
	pannello_giu = giu
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)
	giu.add_child(vb)
	lab_messaggio = UI.testo("", 20, UI.ORO)
	lab_messaggio.custom_minimum_size = Vector2(600, 52)
	lab_messaggio.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lab_messaggio.max_lines_visible = 2
	lab_messaggio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_child(lab_messaggio)
	var riga := HBoxContainer.new()
	riga.add_theme_constant_override("separation", 12)
	riga.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(riga)
	var sm := ScrollContainer.new()
	sm.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sm.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	sm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sm.custom_minimum_size = Vector2(300, 190)
	riga.add_child(sm)
	box_mano = HBoxContainer.new()
	box_mano.add_theme_constant_override("separation", 8)
	sm.add_child(box_mano)
	box_azioni = HBoxContainer.new()
	box_azioni.add_theme_constant_override("separation", 8)
	box_azioni.alignment = BoxContainer.ALIGNMENT_END
	riga.add_child(box_azioni)
	# a destra: round, Conflitto, giocatori, diario
	var dx := UI.pannello(UI.PANNELLO, Color(0.45, 0.35, 0.18), 10)
	dx.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	dx.offset_left = -LARG_DESTRA
	strato_gioco.add_child(dx)
	var sd := ScrollContainer.new()
	sd.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sd.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	dx.add_child(sd)
	box_destra = VBoxContainer.new()
	box_destra.add_theme_constant_override("separation", 8)
	box_destra.custom_minimum_size.x = LARG_DESTRA - 34
	box_destra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sd.add_child(box_destra)

# ================================================================== menu
func _pagina_menu(titolo: String) -> VBoxContainer:
	UI.svuota(strato_menu)
	UI.svuota(strato_dialogo)
	strato_menu.visible = true
	strato_gioco.visible = false
	var fondo := TextureRect.new()
	fondo.texture = UI.img("res://assets/img/up/tabellone_2k.webp" if scelte["gioco"] == "up" else "res://assets/img/tabellone_2k.webp")
	fondo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fondo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.modulate = Color(0.22, 0.19, 0.16) if scelte["gioco"] == "up" else Color(0.32, 0.27, 0.22)
	strato_menu.add_child(fondo)
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	strato_menu.add_child(centro)
	var p := UI.pannello(Color(0.08, 0.06, 0.05, 0.94), UI.ORO.darkened(0.3), 30)
	centro.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	p.add_child(v)
	var t := UI.testo("D U N E", 92, UI.ORO, true)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var s := UI.testo(titolo, 30, UI.SABBIA, true)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(s)
	return v

## Sceglie il gioco: Dune: Imperium (con le espansioni) oppure Uprising
func _usa_gioco(g: String) -> void:
	scelte["gioco"] = g
	Dati.up = g == "up"
	Dati.choam = Dati.up and scelte["choam"]
	Dati.ix = scelte["ix"]
	Dati.imm = scelte["imm"]
	Dati.bl = scelte["bl"]
	Dati.blt = scelte["tec_up"] if Dati.up else (scelte["bl"] and scelte["blt"])
	var l: Array = Dati.ordine_leader()
	if not scelte["leader"] in l:
		scelte["leader"] = l[0]
	for k in 4:
		if not scelte["leader_l"][k] in l:
			scelte["leader_l"][k] = l[(k * 2) % l.size()]

func _sottotitolo() -> String:
	return "U P R I S I N G" if scelte["gioco"] == "up" else "I M P E R I U M"

func _menu() -> void:
	_usa_gioco(scelte["gioco"])
	var v := _pagina_menu(_sottotitolo())
	m = null
	tv = false
	online = false
	ospite = false
	var rg := HBoxContainer.new()
	rg.add_theme_constant_override("separation", 12)
	rg.add_child(UI.bottone("Dune: Imperium", func(): _usa_gioco("base"); _menu(), 304, 24, UI.ORO if scelte["gioco"] == "base" else UI.GRIGIO))
	rg.add_child(UI.bottone("Uprising", func(): _usa_gioco("up"); _menu(), 304, 24, UI.ORO if scelte["gioco"] == "up" else UI.GRIGIO))
	v.add_child(rg)
	v.add_child(UI.bottone("Solitario contro i Rivali" if scelte["gioco"] == "up" else "Solitario contro la Casa di Hagal", _menu_solitario, 620, 30))
	v.add_child(UI.bottone("Partita sullo stesso schermo", _menu_locale, 620, 30))
	v.add_child(UI.bottone("Tavolo sulla TV con i telefoni", _menu_tv, 620, 30))
	var ro := HBoxContainer.new()
	ro.add_theme_constant_override("separation", 12)
	ro.add_child(UI.bottone("Crea partita online", _menu_online, 304, 26))
	ro.add_child(UI.bottone("Entra in partita online", _finestra_entra, 304, 26))
	v.add_child(ro)
	if rete.carica(CHIAVE) != "":
		v.add_child(UI.bottone("Riprendi la partita salvata", _riprendi, 620, 30, UI.SABBIA))
	elif rete.web and not chiesto_remoto:
		chiesto_remoto = true
		rete.chiedi_remoto()
	if rete.web:
		v.add_child(UI.bottone("Riprendi con il codice di un altro dispositivo", _finestra_codice, 620, 24, UI.SABBIA))
	v.add_child(UI.bottone("Come si gioca", _aiuto, 620, 30, UI.SABBIA))
	var nota := UI.paragrafo("Versione digitale non ufficiale di Dune: Imperium, delle sue espansioni e di Dune: Imperium – Uprising.", 620, 18, UI.GRIGIO)
	nota.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(nota)

func _aiuto() -> void:
	_anteprima("res://assets/img/up/aiuto.webp" if scelte["gioco"] == "up" else "res://assets/img/segnalini/aiuto.webp", [])

## Riga con i pulsanti che accendono o spengono le espansioni; rifà la pagina del menu
func _interruttore_ix(rifai: Callable, larg := 270.0, px := 19) -> Control:
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 10)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	if scelte["gioco"] == "up":
		# Uprising: i suoi due moduli e, sotto, le espansioni che il regolamento permette di aggiungere
		var due := VBoxContainer.new()
		due.add_theme_constant_override("separation", 8)
		due.add_child(r)
		r.add_child(UI.bottone("Modulo CHOAM: %s" % ("SI" if scelte["choam"] else "NO"), func():
			scelte["choam"] = not scelte["choam"]
			_usa_gioco("up")
			rifai.call(), larg * 1.1, px, UI.ORO if scelte["choam"] else UI.GRIGIO))
		r.add_child(UI.bottone("Modulo Tecnologia: %s" % ("SI" if scelte["tec_up"] else "NO"), func():
			scelte["tec_up"] = not scelte["tec_up"]
			rifai.call(), larg * 1.1, px, UI.ORO if scelte["tec_up"] else UI.GRIGIO))
		var r2 := HBoxContainer.new()
		r2.add_theme_constant_override("separation", 10)
		r2.alignment = BoxContainer.ALIGNMENT_CENTER
		due.add_child(r2)
		for e in [["ix", "Ascesa di Ix"], ["imm", "Immortalità"], ["bl", "Bloodlines"]]:
			r2.add_child(UI.bottone("%s: %s" % [e[1], "SI" if scelte[e[0]] else "NO"], func():
				scelte[e[0]] = not scelte[e[0]]
				_usa_gioco("up")
				rifai.call(), larg * 0.76, px, UI.ORO if scelte[e[0]] else UI.GRIGIO))
		return due
	larg *= 0.76
	if scelte["trag"] == 12 and not scelte["ix"]:
		scelte["trag"] = 10
	r.add_child(UI.bottone({10: "Fine a 10 PV", 11: "Fine a 11 PV", 12: "Epica: 12 PV"}[scelte["trag"]], func():
		scelte["trag"] = 11 if scelte["trag"] == 10 else (12 if scelte["trag"] == 11 and scelte["ix"] else 10)
		rifai.call(), larg, px, UI.GRIGIO if scelte["trag"] == 10 else UI.ORO))
	for e in [["ix", "Ix"], ["imm", "Immortalità"], ["bl", "Bloodlines"]]:
		var etichetta := "%s: %s" % [e[1], "SI" if scelte[e[0]] else "NO"]
		if e[0] == "bl" and scelte["bl"] and scelte["blt"]:
			etichetta = "Bloodlines + Tecn."
		r.add_child(UI.bottone(etichetta, func():
			# Bloodlines: NO, poi SI, poi SI con il Modulo Tecnologia
			if e[0] == "bl" and scelte["bl"] and not scelte["blt"]:
				scelte["blt"] = true
			else:
				scelte[e[0]] = not scelte[e[0]]
				if e[0] == "bl":
					scelte["blt"] = false
			Dati.ix = scelte["ix"]
			Dati.bl = scelte["bl"]
			Dati.blt = scelte["bl"] and scelte["blt"]
			if not scelte["leader"] in Dati.ordine_leader():
				scelte["leader"] = "paul"
			scelte["leader_l"] = ["paul", "leto", "barone", "rabban"]
			rifai.call(), larg, px, UI.ORO if scelte[e[0]] else UI.GRIGIO))
	return r

func _griglia_leader(scelto: String, quando: Callable, solo_rivali := false, quota := 0.85) -> GridContainer:
	var g := GridContainer.new()
	Dati.ix = scelte["ix"]
	Dati.bl = scelte["bl"]
	Dati.blt = scelte["bl"] and scelte["blt"]
	_usa_gioco(scelte["gioco"])
	var quanti: int = Dati.ordine_leader().size()
	var alt_l := 168.0 if quanti <= 8 else (118.0 if quanti <= 12 else 92.0)
	g.columns = 4 if quanti <= 8 else 6
	if Dati.up:
		# con le espansioni i Leader sono molti: più colonne e carte più piccole, sempre senza scorrere.
		# Le carte dei Leader sono orizzontali: la larghezza disponibile decide la grandezza.
		g.columns = 5 if quanti <= 10 else 6
		var righe: int = int(ceil(float(quanti) / g.columns))
		var larg_disp: float = get_viewport().get_visible_rect().size.x * quota
		alt_l = clampf((larg_disp / g.columns - 10.0) / 1.42, 64.0, 132.0)
		alt_l = min(alt_l, 380.0 / righe)
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	for id in Dati.ordine_leader():
		var b := UI.carta(Dati.file_leader(id), alt_l, quando.bind(id))
		b.modulate = Color.WHITE if id == scelto else Color(0.5, 0.5, 0.5)
		g.add_child(b)
	return g

func _menu_solitario() -> void:
	if scelte["gioco"] == "up":
		_menu_solitario_up()
		return
	var v := _pagina_menu("Solitario")
	v.add_child(UI.testo("Scegli il tuo Leader", 24, UI.ORO))
	v.add_child(_griglia_leader(scelte["leader"], func(id): scelte["leader"] = id; _menu_solitario()))
	var l: Dictionary = Dati.leader(scelte["leader"])
	v.add_child(UI.paragrafo("%s - %s: %s  Anello, %s: %s" % [l["nome"], l["ab"], l["ab_testo"], l["an"], l["an_testo"]], 960, 20))
	v.add_child(_interruttore_ix(_menu_solitario))
	v.add_child(_riga_avversari(_menu_solitario))
	if not scelte["avv_ia"]:
		v.add_child(UI.testo("Difficoltà dei Rivali", 24, UI.ORO))
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 10)
	for d in Dati.DIFFICOLTA:
		var b := UI.bottone(Dati.DIFFICOLTA[d]["nome"], func(): scelte["diff"] = d; _menu_solitario(), 236, 19, UI.ORO if d == scelte["diff"] else UI.GRIGIO)
		r.add_child(b)
	if not scelte["avv_ia"]:
		v.add_child(r)
	var r2 := HBoxContainer.new()
	r2.add_theme_constant_override("separation", 14)
	r2.alignment = BoxContainer.ALIGNMENT_CENTER
	r2.add_child(UI.bottone("Indietro", _menu, 220, 26, UI.SABBIA))
	r2.add_child(UI.bottone("Comincia la partita", _avvia_solitario, 380, 28))
	v.add_child(r2)

## Solitario di Uprising: Leader, due carte Rivale, difficoltà, modulo CHOAM
func _menu_solitario_up() -> void:
	var v := _pagina_menu("Uprising - Solitario")
	var r0 := HBoxContainer.new()
	r0.add_theme_constant_override("separation", 24)
	v.add_child(r0)
	var c1 := VBoxContainer.new()
	c1.add_theme_constant_override("separation", 8)
	r0.add_child(c1)
	c1.add_child(UI.testo("Il tuo Leader", 24, UI.ORO))
	c1.add_child(_griglia_leader(scelte["leader"], func(id): scelte["leader"] = id; _menu_solitario_up(), false, 0.5))
	var c2 := VBoxContainer.new()
	c2.add_theme_constant_override("separation", 8)
	r0.add_child(c2)
	c2.add_child(UI.testo("I due Rivali" if not scelte["avv_ia"] else "I due Rivali (solo contro i Rivali)", 24, UI.ORO if not scelte["avv_ia"] else UI.GRIGIO))
	var gr := GridContainer.new()
	var rivali_l: Array = Dati.ordine_rivali_up()
	gr.columns = 5 if rivali_l.size() <= 10 else 8
	var alt_r: float = clampf((get_viewport().get_visible_rect().size.x * 0.38 / gr.columns - 6.0) / 0.72, 80.0, 150.0)
	gr.add_theme_constant_override("h_separation", 6)
	gr.add_theme_constant_override("v_separation", 6)
	for id in rivali_l:
		var b := UI.carta(Dati.file_leader(id), alt_r, func():
			var l: Array = scelte["rivali"]
			if id in l:
				return
			l.pop_front()
			l.append(id)
			_menu_solitario_up())
		b.modulate = Color.WHITE if id in scelte["rivali"] else Color(0.45, 0.45, 0.45)
		gr.add_child(b)
	c2.add_child(gr)
	var l: Dictionary = Dati.leader(scelte["leader"])
	v.add_child(UI.paragrafo("%s - %s: %s  Anello, %s: %s" % [l["nome"], l["ab"], l["ab_testo"], l["an"], l["an_testo"]], 1100, 18))
	v.add_child(_riga_avversari(_menu_solitario_up))
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 10)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	for d in DatiUp.DIFFICOLTA:
		r.add_child(UI.bottone(DatiUp.DIFFICOLTA[d]["nome"], func(): scelte["diff_up"] = d; _menu_solitario_up(), 250, 18, UI.ORO if d == scelte["diff_up"] else UI.GRIGIO))
	if not scelte["avv_ia"]:
		v.add_child(r)
	v.add_child(_interruttore_ix(_menu_solitario_up))
	var r2 := HBoxContainer.new()
	r2.add_theme_constant_override("separation", 14)
	r2.alignment = BoxContainer.ALIGNMENT_CENTER
	r2.add_child(UI.bottone("Indietro", _menu, 220, 26, UI.SABBIA))
	r2.add_child(UI.bottone("Comincia la partita", _avvia_solitario, 380, 28))
	v.add_child(r2)

## Riga del solitario: contro i Rivali della Casa di Hagal o contro giocatori IA (1-3)
func _riga_avversari(rifai: Callable) -> HBoxContainer:
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 10)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	r.add_child(UI.bottone("Contro i Rivali", func(): scelte["avv_ia"] = false; rifai.call(), 250, 18, UI.GRIGIO if scelte["avv_ia"] else UI.ORO))
	for n in [1, 2, 3]:
		var t := "Contro %d IA" % n
		r.add_child(UI.bottone(t, func(): scelte["avv_ia"] = true; scelte["n_ia"] = n; rifai.call(), 200, 18,
			UI.ORO if scelte["avv_ia"] and scelte["n_ia"] == n else UI.GRIGIO))
	return r

func _avvia_solitario() -> void:
	if scelte["avv_ia"]:
		var g := [{"nome": "Tu", "leader": scelte["leader"]}]
		_aggiungi_ia(g, scelte["n_ia"])
		tv = false
		remoti = {}
		_avvia({"modo": "locale", "giocatori": g, "seme": rng.randi(), "ix": scelte["ix"], "imm": scelte["imm"], "bl": scelte["bl"]})
		return
	if scelte["gioco"] == "up":
		tv = false
		remoti = {}
		_avvia({"modo": "solitario", "giocatori": [{"nome": "Tu", "leader": scelte["leader"]}], "rivali": scelte["rivali"].duplicate(), "difficolta": scelte["diff_up"], "seme": rng.randi()})
		return
	var possibili := []
	for id in Dati.ordine_leader():
		if Dati.leader(id)["rivale"] and id != scelte["leader"]:
			possibili.append(id)
	possibili.shuffle()
	tv = false
	remoti = {}
	_avvia({"modo": "solitario", "giocatori": [{"nome": "Tu", "leader": scelte["leader"]}], "rivali": [possibili[0], possibili[1]],
		"difficolta": scelte["diff"], "seme": rng.randi(), "ix": scelte["ix"], "imm": scelte["imm"], "bl": scelte["bl"]})

func _menu_locale() -> void:
	var v := _pagina_menu(("Uprising - " if scelte["gioco"] == "up" else "") + "Partita sullo stesso schermo")
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 10)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	for n in [2, 3, 4]:
		r.add_child(UI.bottone("%d giocatori" % n, func(): scelte["n"] = n; _menu_locale(), 240, 24, UI.ORO if scelte["n"] == n else UI.GRIGIO))
	v.add_child(r)
	Dati.ix = scelte["ix"]
	v.add_child(_interruttore_ix(_menu_locale))
	if scelte["n"] == 2 and scelte["gioco"] == "up":
		var rr := HBoxContainer.new()
		rr.add_theme_constant_override("separation", 12)
		rr.alignment = BoxContainer.ALIGNMENT_CENTER
		rr.add_child(UI.testo("Rivale condiviso:", 22, UI.SABBIA))
		rr.add_child(UI.bottone(Dati.leader(scelte["rivale2"])["nome"], func():
			var lr: Array = Dati.ordine_rivali_up()
			var k: int = lr.find(scelte["rivale2"])
			scelte["rivale2"] = lr[(k + 1) % lr.size()]
			_menu_locale(), 460, 20, UI.SABBIA))
		v.add_child(rr)
	elif scelte["n"] == 2:
		v.add_child(UI.paragrafo("In due giocatori la Casa di Hagal fa da terzo incomodo: occupa caselle e combatte nei Conflitti.", 900, 20))
	for i in scelte["n"]:
		var riga := HBoxContainer.new()
		riga.add_theme_constant_override("separation", 12)
		var nome := UI.testo("Giocatore %d (%s)" % [i + 1, Dati.COLORI[i]], 24, Dati.COL_GIOCATORE[Dati.COLORI[i]].lightened(0.35))
		nome.custom_minimum_size.x = 330
		riga.add_child(nome)
		var id: String = scelte["leader_l"][i]
		riga.add_child(UI.bottone(Dati.leader(id)["nome"], func():
			var k: int = Dati.ordine_leader().find(scelte["leader_l"][i])
			scelte["leader_l"][i] = Dati.ordine_leader()[(k + 1) % Dati.ordine_leader().size()]
			_menu_locale(), 520, 22, UI.SABBIA))
		riga.add_child(UI.bottone("IA" if scelte["ia_l"][i] else "Umano", func():
			scelte["ia_l"][i] = not scelte["ia_l"][i]
			_menu_locale(), 160, 22, UI.ORO if scelte["ia_l"][i] else UI.GRIGIO))
		v.add_child(riga)
	v.add_child(UI.paragrafo("Tocca il nome del Leader per cambiarlo; tocca «Umano» per affidare quel posto all'IA.", 900, 18, UI.GRIGIO))
	var r2 := HBoxContainer.new()
	r2.add_theme_constant_override("separation", 14)
	r2.alignment = BoxContainer.ALIGNMENT_CENTER
	r2.add_child(UI.bottone("Indietro", _menu, 220, 26, UI.SABBIA))
	r2.add_child(UI.bottone("Comincia la partita", func():
		var g := []
		for i in scelte["n"]:
			var ia: bool = scelte["ia_l"][i]
			var nm := ("%s (IA)" % Dati.leader(scelte["leader_l"][i])["nome"].split(" ")[0]) if ia else "Giocatore %d" % (i + 1)
			g.append({"nome": nm, "leader": scelte["leader_l"][i], "ia": ia})
		tv = false
		remoti = {}
		_avvia({"modo": "locale", "giocatori": g, "seme": rng.randi(), "ix": scelte["ix"], "imm": scelte["imm"], "bl": scelte["bl"]}), 380, 28))
	v.add_child(r2)

# ------------------------------------------------------------------ stanza con i telefoni
func _menu_tv() -> void:
	lobby = {}
	codice_stanza = ""
	qr_dati = ""
	if not rete.web:
		var v := _pagina_menu("Tavolo con i telefoni")
		v.add_child(UI.paragrafo("La stanza con i telefoni funziona nella versione web del gioco (dal browser della TV, dell'iPad o del computer).", 800, 22))
		v.add_child(UI.bottone("Indietro", _menu, 220, 26, UI.SABBIA))
		return
	rete.avvia("")
	_lobby()

func _lobby() -> void:
	var v := _pagina_menu("Tavolo con i telefoni")
	if codice_stanza == "":
		v.add_child(UI.testo("Apro la stanza...", 26))
		v.add_child(UI.bottone("Indietro", func(): rete.chiudi(); _menu(), 220, 26, UI.SABBIA))
		return
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 30)
	v.add_child(r)
	var q := QR.new()
	# il telefono propone anche i Leader delle espansioni accese
	q.dati = rete.qr(url_stanza + _parametri_gioco()) if url_stanza != "" else qr_dati
	q.custom_minimum_size = Vector2(340, 340)
	r.add_child(q)
	var c := VBoxContainer.new()
	c.add_theme_constant_override("separation", 8)
	r.add_child(c)
	c.add_child(UI.paragrafo("Inquadra il codice con il telefono. Codice della stanza:", 520, 22))
	c.add_child(UI.testo(codice_stanza, 84, UI.ORO, true))
	c.add_child(UI.testo("Giocatori entrati: %d" % lobby.size(), 24, UI.ORO))
	for uid in lobby:
		var led: String = lobby[uid].get("leader", "")
		c.add_child(UI.testo("%s - %s" % [lobby[uid]["nome"], Dati.leader(led)["nome"] if led != "" else "sceglie il Leader"], 22))
	if lobby.is_empty():
		c.add_child(UI.paragrafo("Da 1 a 4 telefoni. Con un solo telefono si gioca in solitario contro i Rivali; in due c'è %s." % ("un Rivale" if scelte["gioco"] == "up" else "la Casa di Hagal"), 520, 19, UI.GRIGIO))
	c.add_child(_interruttore_ix(_lobby, 168.0, 14))
	c.add_child(_bottone_ia_stanza(_lobby, lobby.size()))
	var r2 := HBoxContainer.new()
	r2.add_theme_constant_override("separation", 14)
	r2.alignment = BoxContainer.ALIGNMENT_CENTER
	r2.add_child(UI.bottone("Indietro", func(): rete.chiudi(); _menu(), 220, 26, UI.SABBIA))
	var b := UI.bottone("Comincia la partita", _avvia_tv, 380, 28)
	b.disabled = lobby.is_empty() or lobby.size() + scelte["ia_tv"] > 4
	r2.add_child(b)
	v.add_child(r2)

## Partita online: chi ospita gioca dal suo schermo, gli altri entrano con il codice dal gioco completo o dal telefono
func _menu_online() -> void:
	lobby = {}
	codice_stanza = ""
	qr_dati = ""
	if not rete.web:
		var v := _pagina_menu("Partita online")
		v.add_child(UI.paragrafo("La partita online funziona nella versione web del gioco (dal browser).", 800, 22))
		v.add_child(UI.bottone("Indietro", _menu, 220, 26, UI.SABBIA))
		return
	online = true
	rete.avvia("")
	_lobby_online()

func _lobby_online() -> void:
	var v := _pagina_menu("Partita online")
	if codice_stanza == "":
		v.add_child(UI.testo("Apro la stanza...", 26))
		v.add_child(UI.bottone("Indietro", func(): rete.chiudi(); _menu(), 220, 26, UI.SABBIA))
		return
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 30)
	v.add_child(r)
	var c := VBoxContainer.new()
	c.add_theme_constant_override("separation", 8)
	c.custom_minimum_size.x = 560
	r.add_child(c)
	c.add_child(UI.paragrafo("Gli altri giocatori aprono il gioco sul loro computer o tablet, scelgono «Entra in partita online» e scrivono il codice. Chi non ha il gioco aperto può usare questo indirizzo:", 560, 19))
	c.add_child(UI.testo(codice_stanza, 76, UI.ORO, true))
	var ind := UI.paragrafo(_url_online(), 560, 16, UI.SABBIA)
	c.add_child(ind)
	var nome := LineEdit.new()
	nome.max_length = 16
	nome.text = rete.carica("dune_nome")
	nome.placeholder_text = "Il tuo nome"
	nome.custom_minimum_size = Vector2(360, 44)
	nome.add_theme_font_size_override("font_size", 22)
	nome.text_changed.connect(func(t): rete.salva("dune_nome", t.strip_edges()))
	c.add_child(nome)
	c.add_child(UI.testo("Al tavolo: %d" % (lobby.size() + 1), 22, UI.ORO))
	c.add_child(UI.testo("Tu - %s" % Dati.leader(scelte["leader"])["nome"], 19))
	for uid in lobby:
		var led: String = lobby[uid].get("leader", "")
		c.add_child(UI.testo("%s - %s" % [lobby[uid]["nome"], Dati.leader(led)["nome"] if led != "" else "sceglie il Leader"], 19))
	var d := VBoxContainer.new()
	d.add_theme_constant_override("separation", 6)
	r.add_child(d)
	d.add_child(UI.testo("Il tuo Leader", 22, UI.ORO))
	d.add_child(_griglia_leader(scelte["leader"], func(id): scelte["leader"] = id; _lobby_online()))
	v.add_child(_interruttore_ix(_lobby_online, 168.0, 14))
	v.add_child(_bottone_ia_stanza(_lobby_online, lobby.size() + 1))
	var r2 := HBoxContainer.new()
	r2.add_theme_constant_override("separation", 14)
	r2.alignment = BoxContainer.ALIGNMENT_CENTER
	r2.add_child(UI.bottone("Indietro", func(): rete.chiudi(); _menu(), 220, 26, UI.SABBIA))
	var b := UI.bottone("Comincia la partita" if not lobby.is_empty() or scelte["ia_tv"] > 0 else "Aspetto gli altri giocatori", _avvia_online, 380, 28)
	b.disabled = (lobby.is_empty() and scelte["ia_tv"] == 0) or lobby.size() + 1 + scelte["ia_tv"] > 4
	r2.add_child(b)
	v.add_child(r2)

## Pulsante della stanza che aggiunge giocatori IA ai posti liberi
func _bottone_ia_stanza(rifai: Callable, umani: int) -> Button:
	var posti: int = max(0, 4 - umani)
	if scelte["ia_tv"] > posti:
		scelte["ia_tv"] = posti
	return UI.bottone("Giocatori IA: %d" % scelte["ia_tv"], func():
		scelte["ia_tv"] = 0 if scelte["ia_tv"] >= posti else scelte["ia_tv"] + 1
		rifai.call(), 300, 18, UI.ORO if scelte["ia_tv"] > 0 else UI.GRIGIO)

func _url_online() -> String:
	return url_stanza.replace("telefono.html?s=", "index.html?entra=") + _parametri_gioco()

## Parametri dell'indirizzo che dicono al telefono o all'ospite quale gioco e quali espansioni ci sono
func _parametri_gioco() -> String:
	if scelte["gioco"] == "up":
		return "&up=1" + ("&choam=1" if scelte["choam"] else "") + ("&blt=1" if scelte["tec_up"] else "") + ("&ix=1" if scelte["ix"] else "") + ("&imm=1" if scelte["imm"] else "") + ("&bl=1" if scelte["bl"] else "")
	return ("&ix=1" if scelte["ix"] else "") + ("&imm=1" if scelte["imm"] else "") + ("&bl=1" if scelte["bl"] else "") + ("&blt=1" if scelte["bl"] and scelte["blt"] else "")

func _avvia_online() -> void:
	var mio_nome: String = rete.carica("dune_nome")
	var g := [{"nome": mio_nome if mio_nome != "" else "Chi ospita", "leader": scelte["leader"]}]
	remoti = {}
	var liberi: Array = Dati.ordine_leader().duplicate()
	liberi.erase(scelte["leader"])
	for uid in lobby:
		liberi.erase(lobby[uid].get("leader", ""))
	liberi.shuffle()
	var i := 1
	for uid in lobby:
		var led: String = lobby[uid].get("leader", "")
		if led == "" or led == scelte["leader"]:
			led = liberi.pop_back()
		g.append({"nome": lobby[uid]["nome"], "leader": led})
		remoti[i] = uid
		i += 1
	_aggiungi_ia(g, scelte["ia_tv"])
	tv = false
	online = true
	vista = 0
	_avvia({"modo": "locale", "giocatori": g, "seme": rng.randi(), "ix": scelte["ix"], "imm": scelte["imm"], "bl": scelte["bl"]})

## Entrare nella partita online di un altro: codice della stanza e nome
func _finestra_entra(codice := "") -> void:
	if not rete.web:
		_finestra("Partita online", "La partita online funziona nella versione web del gioco (dal browser).", [["Chiudi", func(): UI.svuota(strato_dialogo)]])
		return
	var centro := _velo()
	var p := UI.pannello(Color(0.09, 0.07, 0.055), UI.ORO.darkened(0.2), 24)
	centro.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	p.add_child(v)
	v.add_child(UI.testo("Entra in una partita online", 30, UI.ORO, true))
	v.add_child(UI.paragrafo("Il codice di 4 lettere è sullo schermo di chi ospita la partita.", 520, 20))
	var campo := LineEdit.new()
	campo.max_length = 4
	campo.text = codice
	campo.placeholder_text = "Codice"
	campo.custom_minimum_size = Vector2(520, 60)
	campo.add_theme_font_size_override("font_size", 34)
	campo.alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(campo)
	var nome := LineEdit.new()
	nome.max_length = 16
	nome.text = rete.carica("dune_nome")
	nome.placeholder_text = "Il tuo nome"
	nome.custom_minimum_size = Vector2(520, 52)
	nome.add_theme_font_size_override("font_size", 26)
	nome.alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(nome)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	v.add_child(h)
	h.add_child(UI.bottone("Entra", func():
		var c := campo.text.strip_edges().to_upper()
		var n := nome.text.strip_edges()
		if c.length() != 4:
			return
		if n == "":
			n = "Giocatore"
		rete.salva("dune_nome", n)
		ospite = true
		m = null
		UI.svuota(strato_dialogo)
		var pg := _pagina_menu("Partita online")
		pg.add_child(UI.testo("Entro nella stanza %s..." % c, 26))
		rete.entra(c, n), 250, 24))
	h.add_child(UI.bottone("Annulla", func(): UI.svuota(strato_dialogo), 250, 24, UI.SABBIA))
	campo.grab_focus() if codice == "" else nome.grab_focus()

## Ospite in attesa che chi ospita cominci: sceglie il Leader
func _attesa_ospite() -> void:
	var v := _pagina_menu("Partita online")
	v.add_child(UI.testo("Sei nella stanza %s" % rete.codice, 30, UI.ORO, true))
	v.add_child(UI.paragrafo("Scegli il tuo Leader; la partita comincia quando chi ospita la avvia.", 900, 20))
	var scelto: String = scelte.get("leader_ospite", "")
	v.add_child(_griglia_leader(scelto, func(id):
		scelte["leader_ospite"] = id
		rete.azione("leader", {"id": id})
		_attesa_ospite()))
	if scelto != "":
		var l: Dictionary = Dati.leader(scelto)
		v.add_child(UI.paragrafo("%s - %s: %s  Anello, %s: %s" % [l["nome"], l["ab"], l["ab_testo"], l["an"], l["an_testo"]], 960, 18))
	v.add_child(UI.bottone("Esci dalla stanza", func(): rete.chiudi(); _menu(), 300, 24, UI.SABBIA))

## Arriva lo stato da chi ospita: lo si mostra così com'è
func _stato_ospite(j: String) -> void:
	var d = JSON.parse_string(j)
	if not d is Dictionary or not d.has("S"):
		return
	var posti: Dictionary = d.get("posti", {})
	if not posti.has(mio_uid):
		return
	var nuovo := m == null
	m = Motore.da_json(JSON.stringify(d["S"]))
	contatore = int(d.get("n", 0))
	remoti = {}
	for uid in posti:
		if uid != mio_uid:
			remoti[int(posti[uid])] = uid
	# per l'ospite sono "remoti" tutti gli altri posti umani, compreso chi ospita
	for gi in m.S["G"].size():
		if gi != int(posti[mio_uid]) and m.S["G"][gi]["tipo"] == "umano" and not remoti.has(gi):
			remoti[gi] = "ospite"
	vista = int(posti[mio_uid])
	carta_scelta = -1
	carta_innesto = -1
	if nuovo:
		strato_menu.visible = false
		UI.svuota(strato_menu)
		strato_gioco.visible = true
		tavolo.offset_bottom = -ALT_MANO
		pannello_giu.offset_top = -ALT_MANO
		tavolo.imposta_2d(false)
	# una finestra aperta dal giocatore (Tecnologia, Leader...) resta aperta, a meno che tocchi a lui scegliere
	tieni_finestra = strato_dialogo.get_child_count() > 0 and not (m.S["attesa"] != null and m.S["attesa"]["tipo"] == "scelta" and _locale(m.S["attesa"]["g"]))
	_ridisegna()
	tieni_finestra = false

func _avvia_tv() -> void:
	var g := []
	remoti = {}
	var liberi: Array = Dati.ordine_leader().duplicate()
	for uid in lobby:
		liberi.erase(lobby[uid].get("leader", ""))
	liberi.shuffle()
	var i := 0
	for uid in lobby:
		var led: String = lobby[uid].get("leader", "")
		if led == "":
			led = liberi.pop_back()
		g.append({"nome": lobby[uid]["nome"], "leader": led})
		remoti[i] = uid
		i += 1
	_aggiungi_ia(g, scelte["ia_tv"])
	tv = true
	if g.size() == 1 and scelte["gioco"] == "up":
		_avvia({"modo": "solitario", "giocatori": g, "rivali": scelte["rivali"].duplicate(), "difficolta": scelte["diff_up"], "seme": rng.randi()})
	elif g.size() == 1:
		var possibili := []
		for id in Dati.ordine_leader():
			if Dati.leader(id)["rivale"] and id != g[0]["leader"]:
				possibili.append(id)
		possibili.shuffle()
		_avvia({"modo": "solitario", "giocatori": g, "rivali": [possibili[0], possibili[1]], "difficolta": scelte["diff"], "seme": rng.randi(), "ix": scelte["ix"], "imm": scelte["imm"], "bl": scelte["bl"]})
	else:
		_avvia({"modo": "locale", "giocatori": g, "seme": rng.randi(), "ix": scelte["ix"], "imm": scelte["imm"], "bl": scelte["bl"]})

func _evento_rete(e: Dictionary) -> void:
	match e.get("e", ""):
		"stanza":
			codice_stanza = e.get("codice", "")
			url_stanza = e.get("url", "")
			qr_dati = rete.qr(url_stanza)
			if m == null:
				_lobby_online() if online else _lobby()
			else:
				_pubblica()
		"dentro":
			mio_uid = e.get("uid", "")
			if m == null:
				_attesa_ospite()
		"stato":
			if ospite:
				_stato_ospite(str(e.get("j", "")))
		"errore":
			if ospite and m == null:
				var pg := _pagina_menu("Partita online")
				pg.add_child(UI.paragrafo("Non riesco a entrare: %s." % str(e.get("msg", "")), 800, 22))
				pg.add_child(UI.bottone("Indietro", _menu, 220, 26, UI.SABBIA))
		"entra":
			if m == null:
				if not lobby.has(e["uid"]):
					lobby[e["uid"]] = {"nome": e.get("nome", "Giocatore"), "leader": ""}
				else:
					lobby[e["uid"]]["nome"] = e.get("nome", "Giocatore")
				_lobby_online() if online else _lobby()
		"esce":
			if m == null and lobby.has(e["uid"]):
				lobby.erase(e["uid"])
				_lobby_online() if online else _lobby()
		"azione":
			_azione_remota(e)
		"salvataggio":
			if m == null and str(e.get("j", "")) != "" and rete.carica(CHIAVE) == "":
				rete.salva(CHIAVE, str(e["j"]))
				_menu()
		"campionato":
			if str(e.get("dati", "")) != "":
				rete.salva(CHIAVE, str(e["dati"]))
				UI.svuota(strato_dialogo)
				_riprendi()
			else:
				_finestra("Codice non trovato", "Nessuna partita salvata con il codice %s." % str(e.get("codice", "")), [["Chiudi", func(): UI.svuota(strato_dialogo)]])

func _azione_remota(e: Dictionary) -> void:
	var p = JSON.parse_string(str(e.get("p", "")))
	if not p is Dictionary:
		return
	var uid: String = e.get("uid", "")
	if e.get("k", "") == "leader":
		if m == null and lobby.has(uid) and Dati.leader_esiste(p.get("id", "")):
			lobby[uid]["leader"] = p["id"]
			_lobby_online() if online else _lobby()
		return
	if m == null or m.S["attesa"] == null:
		return
	var att: Dictionary = m.S["attesa"]
	if int(p.get("n", -1)) != contatore or att["tipo"] == "fine":
		return
	if remoti.get(int(att["g"]), "") != uid:
		return
	var a = Motore._interi(p.get("a", {}))
	if a is Dictionary and cronaca != null:
		cronaca.prima_mossa(m, a)
	if a is Dictionary and m.fai(a):
		_dopo_mossa()

# ================================================================== partita
func _avvia(cfg: Dictionary) -> void:
	cfg["up"] = scelte["gioco"] == "up"
	cfg["choam"] = scelte["choam"]
	if cfg["up"]:
		cfg["ix"] = scelte["ix"]
		cfg["imm"] = scelte["imm"]
		cfg["bl"] = scelte["bl"]
		cfg["blt"] = scelte["tec_up"]
		cfg["traguardo"] = 10
		if not cfg.has("rivale"):
			cfg["rivale"] = scelte["rivale2"]
		if cfg.get("modo", "") == "solitario" and not cfg.has("difficolta"):
			cfg["difficolta"] = scelte["diff_up"]
		# Leader non validi per questo gioco: si scelgono fra quelli liberi
		var liberi: Array = Dati.ordine_leader().duplicate()
		for gg in cfg.get("giocatori", []):
			liberi.erase(gg.get("leader", ""))
		liberi.shuffle()
		for gg in cfg.get("giocatori", []):
			if not gg.get("leader", "") in Dati.ordine_leader():
				gg["leader"] = liberi.pop_back()
	if not cfg.has("blt"):
		cfg["blt"] = scelte["bl"] and scelte["blt"]
	if not cfg.has("traguardo"):
		cfg["traguardo"] = scelte["trag"] if scelte["trag"] != 12 or cfg.get("ix", false) else 10
	var usati := []
	for gg in cfg.get("giocatori", []):
		if gg.get("ia", false) and str(gg.get("stile", "")) == "":
			gg["stile"] = Cronaca.stile_a_caso(usati)
		usati.append(str(gg.get("stile", "")))
	m = Motore.nuova(cfg)
	codice_salva = ""
	for k in 6:
		codice_salva += "ABCDEFGHJKLMNPQRSTUVWXYZ"[rng.randi() % 24]
	_entra_in_gioco()

func _riprendi() -> void:
	var d = JSON.parse_string(rete.carica(CHIAVE))
	if not d is Dictionary or not d.has("S"):
		return
	codice_salva = str(d.get("cs", ""))
	m = Motore.da_json(JSON.stringify(d["S"]))
	scelte["gioco"] = "up" if m.S.get("up", false) else "base"
	Dati.ix = m.S.get("ix", false)
	Dati.imm = m.S.get("imm", false)
	Dati.bl = m.S.get("bl", false)
	Dati.blt = m.S.get("blt", false)
	Dati.tuek = m.S.get("tuek", false)
	tv = d.get("tv", false)
	online = d.get("online", false)
	ospite = false
	remoti = {}
	for k in d.get("remoti", {}):
		remoti[int(k)] = d["remoti"][k]
	if (tv or online) and rete.web:
		rete.avvia(d.get("codice", ""))
	_entra_in_gioco()

func _entra_in_gioco() -> void:
	m.S["lento"] = true
	strato_menu.visible = false
	UI.svuota(strato_menu)
	strato_gioco.visible = true
	carta_scelta = -1
	# sulla TV le mani stanno sui telefoni: più spazio al tabellone
	var alt := 96.0 if tv else ALT_MANO
	tavolo.offset_bottom = -alt
	pannello_giu.offset_top = -alt
	tavolo.imposta_2d(tv)
	cronaca = null if ospite else Cronaca.new()
	ultimo_fumetto = ""
	_dopo_mossa()

func _salva() -> void:
	var r := {}
	for k in remoti:
		r[str(k)] = remoti[k]
	if ospite:
		return
	var j := JSON.stringify({"S": m.S, "tv": tv, "online": online, "remoti": r, "codice": codice_stanza, "cs": codice_salva})
	rete.salva(CHIAVE, j)
	rete.salva_remoto(j)
	if codice_salva != "":
		rete.salva_campionato(codice_salva, j)

func _dopo_mossa() -> void:
	if cronaca != null and not ospite:
		cronaca.dopo(m)
	contatore += 1
	carta_scelta = -1
	carta_innesto = -1
	if m.S["attesa"] != null and m.S["attesa"]["tipo"] == "fine":
		rete.salva(CHIAVE, "")
	else:
		_salva()
	_pubblica()
	_ridisegna()
	if m.S["attesa"] != null and m.S["attesa"]["tipo"] == "rivale":
		_turno_rivale_tra_poco(contatore)
	elif not ospite and m.S["attesa"] != null and m.S["attesa"]["tipo"] != "fine" and m.e_ia(m.S["attesa"]["g"]):
		_turno_ia_tra_poco(contatore)

## Le mosse dei giocatori IA: una alla volta, con una piccola pausa perché si veda cosa fanno
func _turno_ia_tra_poco(quando: int) -> void:
	get_tree().create_timer(PAUSA_IA).timeout.connect(func():
		if m == null or contatore != quando or m.S["attesa"] == null or m.S["attesa"]["tipo"] == "fine" or not m.e_ia(m.S["attesa"]["g"]):
			return
		if strato_dialogo.get_child_count() > 0:
			_turno_ia_tra_poco(quando)
			return
		var a := IA.scegli(m)
		if not a.is_empty() and m.fai(a):
			_dopo_mossa())

## Aggiunge n giocatori IA con Leader liberi presi a caso
func _aggiungi_ia(g: Array, n: int) -> void:
	var liberi: Array = Dati.ordine_leader().duplicate()
	for x in g:
		liberi.erase(x.get("leader", ""))
	liberi.shuffle()
	for k in n:
		if liberi.is_empty() or g.size() >= 4:
			return
		var id: String = liberi.pop_back()
		g.append({"nome": "%s (IA)" % Dati.leader(id)["nome"].split(" ")[0], "leader": id, "ia": true})

## I turni dei Rivali avanzano da soli; se il giocatore ha aperto una finestra si aspetta che la chiuda
func _turno_rivale_tra_poco(quando: int) -> void:
	get_tree().create_timer(PAUSA_RIVALE).timeout.connect(func():
		if m == null or contatore != quando or m.S["attesa"] == null or m.S["attesa"]["tipo"] != "rivale":
			return
		if strato_dialogo.get_child_count() > 0:
			_turno_rivale_tra_poco(quando)
			return
		if m.fai({"t": "continua"}):
			_dopo_mossa())

func _locale(gi: int) -> bool:
	if ospite:
		return gi == vista
	return gi >= 0 and m.S["G"][gi]["tipo"] == "umano" and not remoti.has(gi) and not m.e_ia(gi)

# ------------------------------------------------------------------ disegno
func _ridisegna() -> void:
	if m == null:
		return
	var S: Dictionary = m.S
	var att = S["attesa"]
	if att != null and att["tipo"] != "fine" and _locale(att["g"]):
		vista = att["g"]
	elif not _locale(vista):
		vista = -1
		for gi in m.umani():
			if _locale(gi):
				vista = gi
				break
	tavolo.forze = []
	for j in S["G"].size():
		tavolo.forze.append(m.forza(j))
	tavolo.aggiorna(S)
	tavolo.evidenzia([])
	_disegna_fila()
	_disegna_destra()
	_disegna_mano()
	if not tieni_finestra:
		_disegna_dialogo()
	_controlla_fumetto()

## Mostra per qualche secondo l'ultima frase detta da un giocatore IA
func _controlla_fumetto() -> void:
	var l: Array = m.S["log"]
	var riga := ""
	for k in range(l.size() - 1, max(-1, l.size() - 8), -1):
		if ": «" in str(l[k]):
			riga = str(l[k])
			break
	if riga == "" or riga == ultimo_fumetto:
		return
	var prima := ultimo_fumetto == "" and contatore > 3 and not ospite
	ultimo_fumetto = riga
	if prima:
		return
	if fumetto != null and is_instance_valid(fumetto):
		fumetto.queue_free()
	var chi := riga.substr(0, riga.find(": «"))
	var frase := riga.substr(riga.find(": «") + 2)
	fumetto = UI.pannello(Color(0.1, 0.07, 0.04, 0.94), UI.ORO, 12)
	fumetto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fumetto.add_child(v)
	var col := UI.ORO
	for g in m.S["G"]:
		if g["nome"] == chi:
			col = Dati.COL_GIOCATORE.get(g["colore"], UI.ORO).lightened(0.25)
	var t := UI.testo(chi, 18, col, true)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(t)
	var largo: float = clamp(tavolo.size.x - 60.0, 300.0, 620.0)
	var p := UI.paragrafo(frase, largo, 20, UI.SABBIA)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(p)
	strato_gioco.add_child(fumetto)
	fumetto.position = Vector2(tavolo.position.x + (tavolo.size.x - largo - 28.0) * 0.5, tavolo.position.y + 12.0)
	var tw := fumetto.create_tween()
	fumetto.modulate.a = 0.0
	tw.tween_property(fumetto, "modulate:a", 1.0, 0.25)
	tw.tween_interval(4.5 + frase.length() * 0.03)
	tw.tween_property(fumetto, "modulate:a", 0.0, 0.6)
	tw.tween_callback(fumetto.queue_free)

func _disegna_fila() -> void:
	UI.svuota(box_fila)
	var S: Dictionary = m.S
	var compra: bool = S["attesa"] != null and S["attesa"]["tipo"] == "compra" and _locale(S["attesa"]["g"])
	var acq := []
	if compra:
		acq = m.acquisti(S["attesa"]["g"])
	var alt_fila := 108.0 if S["imm"] else 128.0
	box_fila.add_theme_constant_override("separation", 6 if S["imm"] else 10)
	var et := UI.testo("Fila\ndell'Impero", 16 if S["imm"] else 19, UI.ORO, true)
	et.custom_minimum_size.x = 100 if S["imm"] else 150
	box_fila.add_child(et)
	for i in S["fila"].size():
		var id: String = S["fila"][i]
		var ok := false
		for x in acq:
			if x["da"] == "fila" and x["i"] == i:
				ok = true
		var b := UI.carta(Dati.file_carta(id), alt_fila, _tocca_fila.bind("fila", i, id))
		b.modulate = Color.WHITE if (ok or not compra) else Color(0.45, 0.45, 0.45)
		box_fila.add_child(b)
	var sep := Control.new()
	sep.custom_minimum_size.x = 18
	box_fila.add_child(sep)
	for id in (["preparare", "spezia_scorrere"] if S.get("up", false) else ["emissari", "spezia_scorrere", "viaggi_interstellari"]):
		var ok := false
		for x in acq:
			if x["da"] == "ris" and x["id"] == id:
				ok = true
		var b := UI.carta(Dati.file_carta(id), alt_fila, _tocca_fila.bind("ris", 0, id))
		b.modulate = Color.WHITE if (ok or not compra) else Color(0.45, 0.45, 0.45)
		box_fila.add_child(b)
		var n := UI.testo("x%d" % S["riserva"][id], 16 if S["imm"] else 18, UI.GRIGIO)
		n.custom_minimum_size.x = 30 if S["imm"] else 40
		box_fila.add_child(n)
	if S["imm"]:
		var st := UI.testo("Tleilaxu", 15, Color(0.6, 0.9, 0.4), true)
		box_fila.add_child(st)
		var lista: Array = S["tl_fila"].duplicate()
		for i in lista.size() + 1:
			var id: String = lista[i] if i < lista.size() else "forze"
			var da := "tl" if i < lista.size() else "forze"
			var ok := false
			for x in acq:
				if x["da"] == da and x["i"] == (i if da == "tl" else 0):
					ok = true
			var b := UI.carta(Dati.file_carta(id), alt_fila, _tocca_fila.bind(da, i if da == "tl" else 0, id))
			b.modulate = Color.WHITE if (ok or not compra) else Color(0.45, 0.45, 0.45)
			box_fila.add_child(b)
	if vista >= 0 and S["G"][vista]["helena"] != "":
		var b := UI.carta(Dati.file_carta(S["G"][vista]["helena"]), alt_fila, _tocca_fila.bind("helena", 0, S["G"][vista]["helena"]))
		box_fila.add_child(b)
		box_fila.add_child(UI.testo("Messa da parte\n(Helena)", 16, UI.GRIGIO))

func _tocca_fila(da: String, i: int, id: String) -> void:
	var S: Dictionary = m.S
	var bottoni := []
	if S["attesa"] != null and S["attesa"]["tipo"] == "compra" and _locale(S["attesa"]["g"]):
		for x in m.acquisti(S["attesa"]["g"]):
			if x["da"] == da and x["i"] == i and x["id"] == id:
				bottoni.append([("Acquisisci per %d esemplari" if da in ["tl", "forze"] else "Acquisisci per %d persuasione") % x["costo"], func(): _fai({"t": "compra", "da": da, "i": i, "id": id})])
	_anteprima(Dati.file_carta(id), bottoni)

func _disegna_destra() -> void:
	UI.svuota(box_destra)
	var S: Dictionary = m.S
	var att = S["attesa"]
	var larg := LARG_DESTRA - 40
	# round e fase
	var fase := "Turni dei giocatori"
	if S["fase"] == "combattimento":
		fase = "Combattimento"
	if att != null and att["tipo"] == "fine":
		fase = "Fine della partita"
	var testa := HBoxContainer.new()
	testa.add_theme_constant_override("separation", 10)
	var cf: Dictionary = Dati.conflitto(S["conflitto"])
	if not cf.is_empty():
		testa.add_child(UI.carta(Dati.file_conflitto(S["conflitto"]), 190, func(): _anteprima(Dati.file_conflitto(S["conflitto"]), [])))
	var tv2 := VBoxContainer.new()
	tv2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv2.add_child(UI.testo("Round %d di 10" % S["round"], 28, UI.ORO, true))
	tv2.add_child(UI.paragrafo(fase, 300, 21))
	if not cf.is_empty():
		tv2.add_child(UI.paragrafo("Conflitto: %s" % cf["nome"], 300, 19, UI.SABBIA))
		if S.get("up", false):
			var nota := "Icona: %s" % DatiUp.NOME_ICONA_BATTAGLIA[cf["icona"]]
			if cf.get("luogo", "") in DatiUp.PROTETTE:
				nota += " - protetto dal Muro Scudo" if S["muro"] else " - Muro Scudo distrutto"
			tv2.add_child(UI.paragrafo(nota, 300, 16, UI.GRIGIO))
		for k in 3:
			if k == 2 and S["G"].size() < 4:
				continue
			tv2.add_child(UI.paragrafo("%d°: %s" % [k + 1, Motore.testo_fx(cf["prem"][k])], 300, 16, UI.GRIGIO))
	testa.add_child(tv2)
	box_destra.add_child(testa)
	# giocatori
	for gi in S["G"].size():
		var g: Dictionary = S["G"][gi]
		var col: Color = Dati.COL_GIOCATORE[g["colore"]]
		var di_turno: bool = att != null and att["tipo"] != "fine" and att["g"] == gi
		var p := UI.pannello(col.darkened(0.72), col if di_turno else col.darkened(0.4), 8)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 2)
		p.add_child(v)
		var r1 := HBoxContainer.new()
		r1.add_theme_constant_override("separation", 8)
		var nome := UI.testo(g["nome"], 22, col.lightened(0.55), true)
		nome.clip_text = true
		nome.custom_minimum_size.x = 250
		nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r1.add_child(nome)
		# con 4+ giocatori e le espansioni di Uprising il leader sta sulla riga del nome
		var stretto: bool = S.get("up", false) and (S["ix"] or S["imm"] or S["bl"]) and S["G"].size() >= 4
		if stretto and g["tipo"] == "umano" and g["leader"] != "":
			nome.custom_minimum_size.x = 80
			nome.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			var bl0 := UI.testo(Dati.leader(g["leader"])["nome"] + (" - ha rivelato" if g["rivelato"] else ""), 15, UI.GRIGIO)
			bl0.clip_text = true
			bl0.custom_minimum_size.x = 120
			bl0.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			r1.add_child(bl0)
		if S["primo"] == gi:
			r1.add_child(UI.icona("res://assets/img/segnalini/primo.webp", 30))
		if g["tipo"] != "hagal":
			r1.add_child(UI.testo("%d PV" % g["pv"], 26, UI.ORO, true))
		v.add_child(r1)
		if g["tipo"] == "umano" and g["leader"] != "" and not stretto:
			var bl := UI.testo(Dati.leader(g["leader"])["nome"] + (" - ha rivelato" if g["rivelato"] else ""), 16, UI.GRIGIO)
			bl.clip_text = true
			bl.custom_minimum_size.x = larg - 40
			v.add_child(bl)
		var r2 := HBoxContainer.new()
		r2.add_theme_constant_override("separation", 10)
		if g["tipo"] != "hagal":
			r2.add_child(UI.testo("Solari %d" % g["solari"], 19, Color(0.85, 0.85, 0.88)))
			r2.add_child(UI.testo("Spezia %d" % g["spezia"], 19, UI.SPEZIA.lightened(0.2)))
			r2.add_child(UI.testo("Acqua %d" % g["acqua"], 19, Color(0.5, 0.78, 1.0)))
			r2.add_child(UI.testo("Intrighi %d" % g["intrighi"].size(), 19, UI.ORO))
		r2.add_child(UI.testo("Agenti %d" % g["agenti"], 18))
		v.add_child(r2)
		var forza := m.forza(gi)
		var t3 := "Guarnigione %d   Conflitto %d" % [g["guarn"], g["conf"]]
		if forza > 0:
			t3 += "   Forza %d" % forza
		if not stretto:
			v.add_child(UI.testo(t3, 18, UI.SABBIA))
		# con Uprising e le espansioni i dettagli stanno in due righe compatte (il resto nelle finestre)
		var compatto: bool = S.get("up", false) and (S["ix"] or S["imm"] or S["bl"])
		if compatto and g["tipo"] != "hagal":
			var pz := []
			if stretto:
				pz.append("Guarnigione %d" % g["guarn"])
				pz.append("Conflitto %d" % g["conf"])
				if forza > 0:
					pz.append("Forza %d" % forza)
			if S["ix"]:
				pz.append("Mercantile %d" % g["mercantile"])
				pz.append("Corazzate %d+%d" % [g["cor_guarn"], g["cor_conf"]])
				pz.append("Negoziatori %d" % g["negoziatori"])
			if S["bl"]:
				pz.append("Comandanti %d+%d" % [g["sard_guarn"], g["sard_conf"]])
			if S["imm"]:
				pz.append("Tleilaxu %d/7" % g["tleilaxu"])
				pz.append("Esemplari %d" % g["esemplari"])
			if S["ix"] or S.get("blt", false):
				pz.append("Tecnologie %d" % g["tech"].size())
			if g["leader"] == "chani_bl":
				pz.append("Tattiche %d/8" % g["tattica"])
			if g["leader"] == "yrkoon":
				pz.append("Rotta %d/4" % g["nav_giocate"])
			# lo spazio non separabile tiene insieme nome e numero quando la riga va a capo
			for k in pz.size():
				pz[k] = pz[k].replace(" ", "\u00a0")
			var le := UI.paragrafo("   ".join(pz), larg - 30, 14, Color(0.8, 0.85, 0.65))
			v.add_child(le)
		if S["bl"] and g["tipo"] != "hagal" and not compatto:
			var tb := "Comandanti %d+%d (scorta %d)" % [g["sard_guarn"], g["sard_conf"], g["sard_scorta"]]
			var nomi := []
			for ab in g["abilita"]:
				nomi.append(DatiBl.ABILITA[ab]["nome"])
			if not nomi.is_empty():
				tb += "  " + ", ".join(nomi)
			if g["leader"] == "chani_bl":
				tb += "  Tattiche %d/8" % g["tattica"]
			if g["leader"] == "yrkoon":
				tb += "  Rotta %d/4" % g["nav_giocate"]
			var lb := UI.testo(tb, 15, Color(0.95, 0.75, 0.7))
			lb.clip_text = true
			lb.custom_minimum_size.x = larg - 40
			v.add_child(lb)
		if S.get("up", false):
			var tu := "Spie %d/3" % (3 - int(g["spie"]))
			if g["vermi"] > 0:
				tu += "   Vermi %d" % g["vermi"]
			if g["uncini"]:
				tu += "   Uncini"
			if S["choam"]:
				tu += "   Contratti %d (fatti %d)" % [g["contratti"].size(), g["completati"].size()]
			if S.get("blt", false) and not g["tech"].is_empty() and not compatto:
				tu += "   Tecnologie %d" % g["tech"].size()
			var icone := []
			for vv in g["vinti"]:
				if vv["su"]:
					icone.append(DatiUp.NOME_ICONA_BATTAGLIA[m._icona(gi, vv)])
			if not icone.is_empty():
				tu += "   " + ", ".join(icone)
			var lu := UI.testo(tu, 15, Color(0.85, 0.8, 0.6))
			lu.clip_text = true
			lu.custom_minimum_size.x = larg - 40
			v.add_child(lu)
		if S["imm"] and g["tipo"] != "hagal" and not compatto:
			v.add_child(UI.testo("Tleilaxu %d/7   Marcatori %d   Esemplari %d" % [g["tleilaxu"], g["gen"], g["esemplari"]], 15, Color(0.85, 0.65, 0.95)))
		if S["ix"] and g["tipo"] != "hagal" and not compatto:
			v.add_child(UI.testo("Mercantile %d   Corazzate %d+%d   Negoziatori %d   Tecnologie %d" % [g["mercantile"], g["cor_guarn"], g["cor_conf"], g["negoziatori"], g["tech"].size()], 15, Color(0.75, 0.9, 0.6)))
		var r4 := HBoxContainer.new()
		r4.add_theme_constant_override("separation", 6)
		for f in Dati.FAZIONI:
			var q := UI.testo("%s %d%s" % [Dati.NOME_FAZIONE[f].substr(0, 4), g["infl"][f], "A" if S["alleanze"][f] == gi else ""], 17, Dati.COL_FAZIONE[f].lightened(0.3))
			q.custom_minimum_size.x = 92
			r4.add_child(q)
		var extra := ""
		if g["consiglio"]:
			extra += "Seggio "
		if g["maestro"]:
			extra += "Maestro"
		if extra != "":
			r4.add_child(UI.testo(extra, 15, UI.GRIGIO))
		v.add_child(r4)
		box_destra.add_child(p)
	# diario
	var quante_esp: int = int(S["ix"]) + int(S["imm"]) + int(S["bl"])
	if S.get("up", false):
		quante_esp = min(3, (1 if quante_esp > 0 else 0) + 1 + (1 if S["G"].size() >= 4 else 0))
	var n: int = 14 if diario_aperto else [5, 4, 3, 2][quante_esp]
	var righe: Array = S["log"].slice(max(0, S["log"].size() - n))
	var pd := UI.pannello(Color(0.06, 0.05, 0.04), Color(0.3, 0.24, 0.14), 8)
	var vd := VBoxContainer.new()
	vd.add_theme_constant_override("separation", 1)
	pd.add_child(vd)
	for t in righe:
		vd.add_child(UI.paragrafo(t, larg - 30, 15, UI.ORO if ": «" in str(t) else UI.GRIGIO))
	box_destra.add_child(pd)
	var rb := HBoxContainer.new()
	rb.add_theme_constant_override("separation", 6)
	rb.add_child(UI.bottone("Diario", func(): diario_aperto = not diario_aperto; _disegna_destra(), 120, 17, UI.SABBIA))
	rb.add_child(UI.bottone("Vista 3D" if tavolo.due_d else "Vista 2D", func(): tavolo.imposta_2d(not tavolo.due_d); _disegna_destra(), 130, 17, UI.SABBIA))
	rb.add_child(UI.bottone("Leader", _mostra_leader, 110, 17, UI.SABBIA))
	# i pulsanti delle espansioni stanno su una riga sola
	var esp := []
	var tanti: bool = (int(S["ix"] or S.get("blt", false)) + int(S["imm"]) + int(S["bl"]) + (2 if S.get("up", false) and S["choam"] else (1 if S.get("up", false) else 0))) >= 4
	if S["ix"] or S.get("blt", false):
		esp.append(["Tecnologia", _finestra_tech, Color(0.7, 0.85, 0.5)])
	if S["imm"]:
		esp.append(["Tleilax" if tanti else "Bene Tleilax", _finestra_tleilax, Color(0.8, 0.6, 0.95)])
	if S["bl"]:
		esp.append(["Sardaukar", _finestra_sardaukar, Color(0.95, 0.7, 0.65)])
	if S.get("up", false):
		esp.append(["Vinti" if tanti else "Conflitti vinti", _finestra_vinti, Color(0.9, 0.8, 0.55)])
		if S["choam"]:
			esp.append(["Contratti", _finestra_contratti, Color(0.95, 0.6, 0.45)])
	if not esp.is_empty():
		var re := HBoxContainer.new()
		re.add_theme_constant_override("separation", 6)
		for e in esp:
			re.add_child(UI.bottone(e[0], e[1], 506.0 / esp.size() - 6, 15 if esp.size() >= 5 else 17, e[2]))
		box_destra.add_child(re)
	rb.add_child(UI.bottone("Menu", _chiedi_menu, 100, 17, UI.SABBIA))
	box_destra.add_child(rb)
	if tv and codice_stanza != "":
		box_destra.add_child(UI.testo("Stanza %s" % codice_stanza, 20, UI.ORO, true))

func _mostra_leader() -> void:
	if vista >= 0:
		var g: Dictionary = m.S["G"][vista]
		if m.S.get("up", false) and g["leader"] == "jessica" and g["rm"]:
			_anteprima("res://assets/img/up/l_jessica2.webp", [])
			return
		_anteprima(Dati.file_leader(g["leader"]), [])

## Uprising: carte Conflitto vinte e Obiettivi di ogni giocatore (girate quelle già abbinate)
func _finestra_vinti() -> void:
	var centro := _velo()
	var p := UI.pannello(Color(0.09, 0.07, 0.055), UI.ORO.darkened(0.2), 20)
	centro.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	v.add_child(UI.testo("Conflitti vinti e Obiettivi", 28, UI.ORO, true))
	v.add_child(UI.paragrafo("Due carte scoperte con la stessa icona di battaglia si girano e danno 1 Punto Vittoria; a fine partita l'icona jolly vale come una qualsiasi.", 1000, 17, UI.GRIGIO))
	var alt: float = clamp((size.y - 330.0) / max(1, m.S["G"].size()), 90.0, 190.0)
	for g in m.S["G"]:
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", 8)
		var n := UI.testo(g["nome"], 20, Dati.COL_GIOCATORE[g["colore"]].lightened(0.45), true)
		n.custom_minimum_size.x = 270
		n.clip_text = true
		r.add_child(n)
		for vv in g["vinti"]:
			var f: String = "res://assets/img/up/%s.webp" % (DatiUp.OBIETTIVI[vv["id"]]["f"] if vv.get("ob", false) else DatiUp.CONFLITTI[vv["id"]]["f"])
			if not vv["su"]:
				f = "res://assets/img/up/%s.webp" % ("dorso_obiett" if vv.get("ob", false) else "dorso_conf%d" % DatiUp.CONFLITTI[vv["id"]]["liv"])
			r.add_child(UI.carta(f, alt, _anteprima.bind(f, [])))
		v.add_child(r)
	v.add_child(UI.bottone("Chiudi", func(): UI.svuota(strato_dialogo); _disegna_dialogo(), 300, 22, UI.SABBIA))

## Uprising con il modulo CHOAM: contratti scoperti e contratti dei giocatori
func _finestra_contratti() -> void:
	var centro := _velo()
	var p := UI.pannello(Color(0.09, 0.07, 0.055), UI.ORO.darkened(0.2), 20)
	centro.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	v.add_child(UI.testo("Contratti della CHOAM", 28, UI.ORO, true))
	var r0 := HBoxContainer.new()
	r0.add_theme_constant_override("separation", 10)
	r0.add_child(UI.testo("Scoperti", 20, UI.SABBIA))
	for id in m.S["contratti_fila"]:
		r0.add_child(UI.carta(Dati.file_contratto(id), 110, func(): pass))
	v.add_child(r0)
	for g in m.S["G"]:
		if g["tipo"] != "umano":
			continue
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", 8)
		var n := UI.testo(g["nome"], 20, Dati.COL_GIOCATORE[g["colore"]].lightened(0.45), true)
		n.custom_minimum_size.x = 270
		n.clip_text = true
		r.add_child(n)
		for id in g["contratti"]:
			r.add_child(UI.carta(Dati.file_contratto(id), 110, func(): pass))
		if not g["completati"].is_empty():
			r.add_child(UI.testo("completati: %d" % g["completati"].size(), 18, UI.GRIGIO))
		v.add_child(r)
	v.add_child(UI.bottone("Chiudi", func(): UI.svuota(strato_dialogo); _disegna_dialogo(), 300, 22, UI.SABBIA))

func _chiedi_menu() -> void:
	if ospite:
		_finestra("Uscire dalla partita online?", "Chi ospita può continuare la partita; puoi rientrare con lo stesso codice finché la stanza è aperta.", [
			["Esci", func(): rete.chiudi(); _menu()], ["Continua a giocare", func(): UI.svuota(strato_dialogo); _disegna_dialogo()]])
		return
	_finestra("Tornare al menu?", "La partita resta salvata: puoi riprenderla dal menu." + ("\nPer riprenderla da un altro dispositivo usa il codice %s." % codice_salva if codice_salva != "" and rete.web else ""), [
		["Torna al menu", func(): rete.chiudi(); _menu()], ["Continua a giocare", func(): UI.svuota(strato_dialogo); _disegna_dialogo()]])

func _disegna_mano() -> void:
	UI.svuota(box_mano)
	UI.svuota(box_azioni)
	var S: Dictionary = m.S
	var att = S["attesa"]
	var msg := ""
	if att == null:
		lab_messaggio.text = ""
		return
	var tocca_a_me: bool = att["tipo"] != "fine" and _locale(att["g"])
	if att["tipo"] == "fine":
		msg = "La partita è finita."
	elif not tocca_a_me:
		msg = ("Tocca a %s." if att["tipo"] == "rivale" or online or ospite or m.e_ia(att["g"]) else "In attesa di %s (dal telefono).") % m.nome(att["g"])
	if vista < 0:
		lab_messaggio.text = msg
		return
	var g: Dictionary = S["G"][vista]
	var tipo: String = att["tipo"]
	var intr_ok := []
	if tocca_a_me:
		for a in m.azioni():
			if a["t"] == "intrigo":
				intr_ok.append(a["i"])
	# le carte si restringono se non stanno tutte nella riga (niente scorrimento)
	var serve: float = g["mano"].size() * 140 + (g["giocate"] + g["rivelate"]).size() * 114 + g["intrighi"].size() * 120 + 230
	var disp: float = get_viewport().get_visible_rect().size.x - LARG_DESTRA - 230
	var sc: float = clamp(disp / serve, 0.6, 1.0)
	# carte in mano
	for i in g["mano"].size():
		var id: String = g["mano"][i]
		var b := UI.carta(Dati.file_carta(id), 186 * sc, _tocca_mano.bind(i))
		if tocca_a_me and tipo == "turno" and S["stadio"] == "inizio":
			if m.caselle_per_carta(vista, i).is_empty() and not Dati.carta(id).get("innesto", false):
				b.modulate = Color(0.55, 0.55, 0.55)
			if i == carta_scelta or i == carta_innesto:
				b.modulate = Color(1.25, 1.2, 0.9)
		box_mano.add_child(b)
	# carte già giocate o rivelate in questo round
	if not (g["giocate"] + g["rivelate"]).is_empty():
		var sep := UI.testo("In gioco", 15, UI.GRIGIO)
		box_mano.add_child(sep)
		for id in g["giocate"] + g["rivelate"]:
			var b := UI.carta(Dati.file_carta(id), 150 * sc, func(): _anteprima(Dati.file_carta(id), []))
			b.modulate = Color(0.75, 0.75, 0.75)
			box_mano.add_child(b)
	# carte Intrigo
	if not g["intrighi"].is_empty():
		box_mano.add_child(UI.testo("Intrighi", 15, UI.GRIGIO))
		for i in g["intrighi"].size():
			var b := UI.carta(Dati.file_intrigo(g["intrighi"][i]), 170 * sc, _tocca_intrigo.bind(i))
			b.modulate = Color.WHITE if i in intr_ok else Color(0.6, 0.6, 0.6)
			box_mano.add_child(b)
	var conta := UI.testo("Mazzo %d\nScarti %d" % [g["mazzo"].size(), g["scarti"].size()], 16, UI.GRIGIO)
	# Globi Luminosi: si vede la prima carta del mazzo
	if "globi_luminosi" in g["tech"] and not g["mazzo"].is_empty():
		conta.text += "\nIn cima:\n" + Dati.carta(g["mazzo"][g["mazzo"].size() - 1])["nome"]
	box_mano.add_child(conta)
	if g["leader"] == "paul" and not g["mazzo"].is_empty():
		var bp := UI.bottone("Prescienza", func(): _anteprima(Dati.file_carta(g["mazzo"][-1]), []), 150, 17, UI.SABBIA)
		bp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		box_mano.add_child(bp)
	# pulsanti
	if tocca_a_me:
		match tipo:
			"turno":
				if S["stadio"] == "inizio":
					msg = "%s: gioca una carta e scegli una casella, oppure rivela la mano. Agenti liberi: %d." % [g["nome"], g["agenti"]]
					var usurpata: String = str(g.get("usurpata", ""))
					if usurpata != "" and carta_scelta < 0:
						msg = "Usurpare: tocca Usurpare e poi %s per inviare l'Agente con le due carte insieme." % Dati.carta(usurpata)["nome"]
					if carta_scelta >= 0:
						msg = "Scegli una casella evidenziata sul tabellone per %s." % Dati.carta(g["mano"][carta_scelta])["nome"]
						if carta_innesto >= 0:
							msg = "Innesto di %s e %s: scegli una casella evidenziata." % [Dati.carta(g["mano"][carta_scelta])["nome"], Dati.carta(g["mano"][carta_innesto])["nome"]]
						elif Dati.carta(g["mano"][carta_scelta]).get("innesto", false):
							msg = "%s ha l'Innesto: tocca una seconda carta da giocare insieme." % Dati.carta(g["mano"][carta_scelta])["nome"]
					if S["imm"] and g["atomiche"] and usurpata == "":
						box_azioni.add_child(UI.bottone("Atomiche\ndi Famiglia", func(): _finestra("Usare le Atomiche di Famiglia?", "Una sola volta per partita: tutte le carte della Fila dell'Impero vengono sostituite.", [["Sì, le uso", func(): _fai({"t": "atomiche"})], ["No", func(): UI.svuota(strato_dialogo)]]), 150, 17, UI.SABBIA))
					if m.puo_usurpare(vista):
						box_azioni.add_child(UI.bottone("Usurpare", func(): _finestra_usurpa(), 130, 17, UI.SABBIA))
					if usurpata == "" or not m.azioni().any(func(z): return z["t"] == "agente"):
						box_azioni.add_child(UI.bottone("Rivela\nla mano", func(): _conferma_rivela(), 170, 22))
					if g["puo_passare"] and usurpata == "":
						box_azioni.add_child(UI.bottone("Passa", func(): _fai({"t": "passa"}), 130, 22, UI.SABBIA))
				else:
					msg = "%s: puoi giocare un Intrigo Trama oppure chiudere il turno." % g["nome"]
					box_azioni.add_child(UI.bottone("Fine\ndel turno", func(): _fai({"t": "fine_turno"}), 170, 22))
			"compra":
				msg = "%s: hai %d persuasione. Tocca una carta della Fila per acquisirla. Spade rivelate: %d." % [g["nome"], g["pers"], g["spade"]]
				box_azioni.add_child(UI.bottone("Fine\ndel turno", func(): _fai({"t": "fine_turno"}), 170, 22))
			"combattimento":
				msg = "%s: Combattimento. Gioca un Intrigo Combattimento oppure passa. La tua forza: %d." % [g["nome"], m.forza(vista)]
				box_azioni.add_child(UI.bottone("Passo", func(): _fai({"t": "passa"}), 170, 24))
			"scelta":
				msg = att["titolo"]
	if tocca_a_me and tipo in ["turno", "compra"] and m.puo_reclutare_comandante(vista):
		box_azioni.add_child(UI.bottone("Recluta\nComandante", func(): _fai({"t": "sardaukar"}), 150, 17, UI.SABBIA))
		box_azioni.move_child(box_azioni.get_child(box_azioni.get_child_count() - 1), 0)
	for b in box_azioni.get_children():
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lab_messaggio.text = msg

func _conferma_rivela() -> void:
	var g: Dictionary = m.S["G"][vista]
	if g["agenti"] > 0 and not g["mano"].is_empty():
		_finestra("Rivelare la mano?", "Hai ancora %d Agenti liberi. Dopo la Rivelazione non svolgi altri turni in questo round." % g["agenti"],
			[["Sì, rivelo", func(): _fai({"t": "rivela"})], ["No, torno indietro", func(): UI.svuota(strato_dialogo)]])
	else:
		_fai({"t": "rivela"})

func _tocca_mano(i: int) -> void:
	var S: Dictionary = m.S
	var att = S["attesa"]
	var g: Dictionary = S["G"][vista]
	if att != null and att["tipo"] == "turno" and S["stadio"] == "inizio" and att["g"] == vista and Dati.carta(g["mano"][i]).get("litania", false):
		_anteprima(Dati.file_carta(g["mano"][i]), [["Mettila in gioco: pesca 1 carta e passa il turno", func(): _fai({"t": "litania", "carta": i})]])
	elif att != null and att["tipo"] == "turno" and S["stadio"] == "inizio" and att["g"] == vista:
		if carta_scelta == i or carta_innesto == i:
			carta_scelta = -1
			carta_innesto = -1
			_anteprima(Dati.file_carta(g["mano"][i]), [])
		elif carta_scelta >= 0 and S["imm"] and (Dati.carta(g["mano"][i]).get("innesto", false) or Dati.carta(g["mano"][carta_scelta]).get("innesto", false)):
			# seconda carta della coppia innestata
			carta_innesto = i
		else:
			carta_scelta = i
			carta_innesto = -1
		var l: Array = m.caselle_per_carta(vista, carta_scelta, carta_innesto) if carta_scelta >= 0 else []
		_disegna_mano()
		tavolo.evidenzia(l)
		if carta_scelta >= 0 and l.is_empty() and (carta_innesto >= 0 or not Dati.carta(g["mano"][carta_scelta]).get("innesto", false)):
			lab_messaggio.text = "Con questa scelta non puoi inviare Agenti adesso (nessuna casella disponibile o nessun Agente libero)."
	else:
		_anteprima(Dati.file_carta(g["mano"][i]), [])

func _tocca_intrigo(i: int) -> void:
	var g: Dictionary = m.S["G"][vista]
	var id: String = g["intrighi"][i]
	var bottoni := []
	var att = m.S["attesa"]
	if att != null and att["tipo"] != "fine" and att["g"] == vista:
		for a in m.azioni():
			if a["t"] == "intrigo" and a["i"] == i:
				bottoni.append(["Gioca questa carta", func(): _fai({"t": "intrigo", "i": i})])
	_anteprima(Dati.file_intrigo(id), bottoni)

func _casella(c: String) -> void:
	if m == null or m.S["attesa"] == null:
		return
	var att: Dictionary = m.S["attesa"]
	var d: Dictionary = Dati.casella(c)
	if att["tipo"] == "turno" and _locale(att["g"]) and carta_scelta >= 0 and c in m.caselle_per_carta(att["g"], carta_scelta, carta_innesto):
		var az := {"t": "agente", "carta": carta_scelta, "casella": c}
		if carta_innesto >= 0:
			az["innesto"] = carta_innesto
		_fai(az)
		return
	var t: String = d["nome"] + " (" + Dati.NOME_ICONA[d["ic"]] + ")"
	var costo := m.costo_casella(max(vista, 0), c)
	if not costo.is_empty():
		t += " - costo: " + Motore.testo_costo(costo)
	if att["tipo"] == "turno" and _locale(att["g"]) and carta_scelta >= 0:
		var blocco := m.blocco_casella(att["g"], c, m.S["G"][att["g"]]["mano"][carta_scelta], m.S["G"][att["g"]]["mano"][carta_innesto] if carta_innesto >= 0 else "")
		if blocco != "":
			t += " - non puoi: " + blocco
	lab_messaggio.text = t

func _fai(a: Dictionary) -> void:
	UI.svuota(strato_dialogo)
	if ospite:
		# la mossa la fa chi ospita: qui si manda e si aspetta il nuovo stato
		rete.azione("mossa", {"n": contatore, "a": a})
		lab_messaggio.text = "Mossa inviata..."
		return
	if cronaca != null:
		cronaca.prima_mossa(m, a)
	if m.fai(a):
		_dopo_mossa()
	else:
		_ridisegna()

# ------------------------------------------------------------------ finestre
func _velo() -> Control:
	UI.svuota(strato_dialogo)
	var velo := ColorRect.new()
	velo.color = Color(0, 0, 0, 0.62)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	strato_dialogo.add_child(velo)
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	strato_dialogo.add_child(centro)
	return centro

func _finestra(titolo: String, testo: String, bottoni: Array) -> void:
	var centro := _velo()
	var p := UI.pannello(Color(0.09, 0.07, 0.055), UI.ORO.darkened(0.2), 24)
	centro.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	p.add_child(v)
	var t := UI.paragrafo(titolo, 700, 30, UI.ORO)
	t.add_theme_font_override("font", UI.font_titoli)
	v.add_child(t)
	if testo != "":
		v.add_child(UI.paragrafo(testo, 700, 22))
	for b in bottoni:
		v.add_child(UI.bottone(b[0], b[1], 700, 24))

func _anteprima(file: String, bottoni: Array) -> void:
	var centro := _velo()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	centro.add_child(v)
	var alt: float = min(760.0, size.y - 240.0)
	var c := UI.carta(file, alt, func(): UI.svuota(strato_dialogo); _disegna_dialogo())
	c.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(c)
	for b in bottoni:
		var bt := UI.bottone(b[0], b[1], 460, 26)
		bt.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(bt)
	var ch := UI.bottone("Chiudi", func(): UI.svuota(strato_dialogo); _disegna_dialogo(), 300, 24, UI.SABBIA)
	ch.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(ch)

func _disegna_dialogo() -> void:
	UI.svuota(strato_dialogo)
	if m == null or m.S["attesa"] == null:
		return
	var att: Dictionary = m.S["attesa"]
	if att["tipo"] == "fine":
		_fine()
		return
	if att["tipo"] != "scelta" or not _locale(att["g"]):
		return
	var centro := _velo()
	strato_dialogo.get_child(0).color = Color(0, 0, 0, 0.35)
	var p := UI.pannello(Color(0.09, 0.07, 0.055), UI.ORO.darkened(0.2), 22)
	centro.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	p.add_child(v)
	var chi := ""
	if m.umani().size() > 1:
		chi = m.nome(att["g"]) + " - "
	var t := UI.paragrafo(chi + att["titolo"], 760, 28, UI.ORO)
	t.add_theme_font_override("font", UI.font_titoli)
	v.add_child(t)
	var op: Array = att["op"]
	var con_carte := false
	for o in op:
		if o.has("carta") or o.has("intrigo") or o.has("tech") or o.has("contratto"):
			con_carte = true
	if con_carte:
		# le opzioni vanno a capo invece di scorrere: tutto resta nella finestra
		var tot := 0.0
		for o in op:
			tot += (300.0 if o.has("tech") else 190.0)
		var h := HFlowContainer.new()
		h.add_theme_constant_override("h_separation", 10)
		h.add_theme_constant_override("v_separation", 10)
		h.alignment = FlowContainer.ALIGNMENT_CENTER
		h.custom_minimum_size.x = min(tot, get_viewport_rect().size.x * 0.86)
		v.add_child(h)
		for i in op.size():
			var o: Dictionary = op[i]
			var col := VBoxContainer.new()
			col.custom_minimum_size.x = 290 if o.has("tech") else 180
			if o.has("carta"):
				col.add_child(UI.carta(Dati.file_carta(o["carta"]), 230, _fai.bind({"t": "scelta", "i": i})))
			elif o.has("intrigo"):
				col.add_child(UI.carta(Dati.file_intrigo(o["intrigo"]), 230, _fai.bind({"t": "scelta", "i": i})))
			elif o.has("tech"):
				col.add_child(UI.carta(Dati.file_tech(o["tech"]), 110, _fai.bind({"t": "scelta", "i": i})))
			elif o.has("contratto"):
				col.add_child(UI.carta(Dati.file_contratto(o["contratto"]), 114, _fai.bind({"t": "scelta", "i": i})))
			var bt := UI.bottone(o["t"], _fai.bind({"t": "scelta", "i": i}), 180, 15)
			bt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			bt.custom_minimum_size = Vector2(180, 70)
			col.add_child(bt)
			h.add_child(col)
	else:
		var numeri: bool = op.size() > 0 and op[0].has("n") and str(op[0]["t"]).length() <= 2
		if numeri or op.size() > 8:
			var g := GridContainer.new()
			g.columns = 6 if numeri else 3
			g.add_theme_constant_override("h_separation", 8)
			g.add_theme_constant_override("v_separation", 8)
			for i in op.size():
				g.add_child(UI.bottone(op[i]["t"], _fai.bind({"t": "scelta", "i": i}), 110 if numeri else 300, 30 if numeri else 19))
			v.add_child(g)
		else:
			for i in op.size():
				v.add_child(UI.bottone(op[i]["t"], _fai.bind({"t": "scelta", "i": i}), 760, 23))
	v.add_child(UI.bottone("Guarda il tabellone", func(): UI.svuota(strato_dialogo); _bottone_scelta(), 760, 19, UI.SABBIA))

## Dopo aver chiuso la scelta per guardare il tabellone, un pulsante la riapre
func _bottone_scelta() -> void:
	UI.svuota(box_azioni)
	box_azioni.add_child(UI.bottone("Torna\nalla scelta", _disegna_dialogo, 190, 22))

func _fine() -> void:
	var cl := m.classifica()
	var righe := ""
	for k in cl.size():
		var g: Dictionary = m.S["G"][cl[k]]
		righe += "%d. %s - %d Punti Vittoria (spezia %d, solari %d, acqua %d)\n" % [k + 1, g["nome"], g["pv"], g["spezia"], g["solari"], g["acqua"]]
	var v: Dictionary = m.S["G"][cl[0]]
	var titolo := "Vince %s" % v["nome"]
	if m.S["modo"] == "solitario":
		titolo = "Hai vinto!" if v["tipo"] == "umano" else "Vince il Rivale %s" % v["nome"]
	_finestra(titolo, righe, [["Rivedi la partita", _replay], ["Guarda il tabellone", func(): UI.svuota(strato_dialogo); _bottone_scelta()], ["Torna al menu", func(): rete.chiudi(); _menu()]])

# ================================================================== stato per i telefoni
func _f(percorso: String) -> String:
	return percorso.replace("res://assets/", "")

func _pubblica() -> void:
	if not (tv or online) or ospite or m == null or codice_stanza == "":
		return
	var S: Dictionary = m.S
	var att = S["attesa"]
	var gioc := []
	for gi in S["G"].size():
		var g: Dictionary = S["G"][gi]
		gioc.append({"nome": g["nome"], "col": g["colore"], "tipo": g["tipo"], "pv": g["pv"], "solari": g["solari"], "spezia": g["spezia"], "acqua": g["acqua"],
			"agenti": g["agenti"], "guarn": g["guarn"], "conf": g["conf"], "forza": m.forza(gi), "infl": g["infl"], "intrighi": g["intrighi"].size(),
			"rivelato": g["rivelato"], "pers": g["pers"], "leader": g["leader"]})
	var mani := {}
	for gi in remoti:
		var g: Dictionary = S["G"][gi]
		var mano := []
		for id in g["mano"]:
			mano.append({"nome": Dati.carta(id)["nome"], "img": _f(Dati.file_carta(id))})
		var intr := []
		for id in g["intrighi"]:
			intr.append({"nome": Dati.intrigo(id)["nome"], "img": _f(Dati.file_intrigo(id))})
		mani[remoti[gi]] = {"posto": gi, "mano": mano, "intrighi": intr, "mazzo": g["mazzo"].size(), "scarti": g["scarti"].size(),
			"leader_img": _f(Dati.file_leader(g["leader"]))}
	var d := {"n": contatore, "round": S["round"], "fase": S["fase"], "G": gioc, "mani": mani, "log": S["log"].slice(max(0, S["log"].size() - 6)),
		"conflitto": {"nome": Dati.conflitto(S["conflitto"])["nome"], "img": _f(Dati.file_conflitto(S["conflitto"]))} if S["conflitto"] != "" else {}, "att": null}
	if att != null:
		if att["tipo"] == "fine":
			var cl := []
			for gi in m.classifica():
				cl.append({"nome": m.nome(gi), "pv": S["G"][gi]["pv"]})
			d["att"] = {"tipo": "fine", "classifica": cl}
		elif remoti.has(int(att["g"])):
			d["att"] = _menu_telefono(att)
		else:
			d["att"] = {"tipo": "aspetta", "chi": m.nome(att["g"])}
	if online:
		# gli ospiti con il gioco completo ricevono lo stato intero (con il diario accorciato)
		var copia: Dictionary = S.duplicate()
		copia["log"] = S["log"].slice(max(0, S["log"].size() - 40))
		d["S"] = copia
		var posti := {}
		for gi in remoti:
			posti[remoti[gi]] = gi
		d["posti"] = posti
	rete.stato(d)

## Le scelte possibili, già pronte da mostrare sul telefono di chi deve decidere
func _menu_telefono(att: Dictionary) -> Dictionary:
	var S: Dictionary = m.S
	var gi: int = att["g"]
	var g: Dictionary = S["G"][gi]
	var r := {"tipo": att["tipo"], "uid": remoti[gi], "titolo": "", "carte": [], "op": []}
	var az := m.azioni()
	match att["tipo"]:
		"turno":
			r["titolo"] = "Tocca a te: gioca una carta oppure rivela la mano" if S["stadio"] == "inizio" else "Puoi giocare un Intrigo o chiudere il turno"
			if S["stadio"] == "inizio":
				for i in g["mano"].size():
					var cas := []
					for c in m.caselle_per_carta(gi, i):
						var dc: Dictionary = Dati.casella(c)
						var costo := m.costo_casella(gi, c)
						cas.append({"nome": dc["nome"], "ic": dc["ic"], "costo": Motore.testo_costo(costo), "a": {"t": "agente", "carta": i, "casella": c}})
					r["carte"].append({"nome": Dati.carta(g["mano"][i])["nome"], "img": _f(Dati.file_carta(g["mano"][i])), "caselle": cas})
				if S["imm"]:
					# coppie innestate: una voce in più per ogni coppia giocabile
					for i in g["mano"].size():
						for j in range(i + 1, g["mano"].size()):
							var cas := []
							for c in m.caselle_per_carta(gi, i, j):
								var dc: Dictionary = Dati.casella(c)
								cas.append({"nome": dc["nome"], "ic": dc["ic"], "costo": Motore.testo_costo(m.costo_casella(gi, c)), "a": {"t": "agente", "carta": i, "casella": c, "innesto": j}})
							if not cas.is_empty():
								r["carte"].append({"nome": "Innesto: %s + %s" % [Dati.carta(g["mano"][i])["nome"], Dati.carta(g["mano"][j])["nome"]], "img": _f(Dati.file_carta(g["mano"][i])), "caselle": cas})
		"compra":
			r["titolo"] = "Hai %d persuasione: acquisisci carte oppure chiudi il turno" % g["pers"]
		"combattimento":
			r["titolo"] = "Combattimento: gioca un Intrigo oppure passa (forza %d)" % m.forza(gi)
		"scelta":
			r["titolo"] = att["titolo"]
	for a in az:
		var o := {"a": a, "t": "", "img": ""}
		match a["t"]:
			"agente":
				continue
			"rivela":
				o["t"] = "Rivela la mano"
			"passa":
				o["t"] = "Passo"
			"fine_turno":
				o["t"] = "Fine del turno"
			"tech":
				o["t"] = "Usa " + Dati.tech(a["id"])["nome"]
				o["img"] = _f(Dati.file_tech(a["id"]))
			"intrigo":
				o["t"] = "Gioca " + Dati.intrigo(g["intrighi"][a["i"]])["nome"]
				o["img"] = _f(Dati.file_intrigo(g["intrighi"][a["i"]]))
			"atomiche":
				o["t"] = "Usa le Atomiche di Famiglia (sostituisce la Fila dell'Impero)"
			"sardaukar":
				o["t"] = "Recluta un Comandante Sardaukar dalla scorta (%d solari)" % m.costo_comandante(gi)
			"usurpa":
				o["t"] = "Usurpare: innesta su " + Dati.carta(S["fila"][a["fila"]])["nome"]
				o["img"] = _f(Dati.file_carta(S["fila"][a["fila"]]))
			"litania":
				o["t"] = "Litania contro la Paura: pesca 1 carta e passa il turno"
				o["img"] = _f(Dati.file_carta("litania"))
			"compra":
				o["t"] = "Acquisisci " + ("Forze Recuperate" if a["id"] == "forze" else Dati.carta(a["id"])["nome"])
				o["img"] = _f(Dati.file_carta(a["id"]))
			"scelta":
				var x: Dictionary = att["op"][a["i"]]
				o["t"] = x["t"]
				if x.has("carta"):
					o["img"] = _f(Dati.file_carta(x["carta"]))
				elif x.has("intrigo"):
					o["img"] = _f(Dati.file_intrigo(x["intrigo"]))
				elif x.has("tech"):
					o["img"] = _f(Dati.file_tech(x["tech"]))
		r["op"].append(o)
	return r

func _finestra_tech() -> void:
	var S: Dictionary = m.S
	var centro := _velo()
	var p := UI.pannello(Color(0.09, 0.07, 0.055), UI.ORO.darkened(0.2), 20)
	centro.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	v.add_child(UI.testo("Tecnologia di Ix" if S["ix"] else "Ambasciata Ixiana", 28, UI.ORO, true))
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 12)
	for k in 3:
		var pila: Array = S["tech_pile"][k]
		var col := VBoxContainer.new()
		col.custom_minimum_size.x = 330
		if pila.is_empty():
			col.add_child(UI.testo("Pila esaurita", 18, UI.GRIGIO))
		else:
			col.add_child(UI.carta(Dati.file_tech(pila[0]), 126, func(): _anteprima(Dati.file_tech(pila[0]), [])))
			col.add_child(UI.paragrafo("%s - %d spezia (%d nella pila)" % [Dati.tech(pila[0])["nome"], Dati.tech(pila[0])["costo"], pila.size()], 320, 16))
		r.add_child(col)
	v.add_child(r)
	if S["ix"]:
		v.add_child(UI.paragrafo("Rotta commerciale. Livello 1: 5 solari (1 a ogni avversario) oppure 2 spezia. Livello 2: 2 truppe e 1 influenza. Livello 3: Tecnologia con sconto di 2. Richiamando il Mercantile riscuoti tutti i livelli raggiunti.", 1010, 17, UI.GRIGIO))
	else:
		v.add_child(UI.paragrafo("Quando invii un Agente su una casella del Landsraad puoi acquisire una delle tessere scoperte pagando la spezia indicata; con un seggio nel Gran Consiglio costa 1 spezia in meno.", 1010, 17, UI.GRIGIO))
	if vista >= 0 and S["G"][vista]["leader"] == "kota" and str(S.get("kota_tech", "")) != "":
		v.add_child(UI.paragrafo("Progetto Segreto: hai da parte %s (costa 1 spezia in meno)." % Dati.tech(S["kota_tech"])["nome"], 1010, 17, UI.SABBIA))
	if vista >= 0:
		var g: Dictionary = S["G"][vista]
		v.add_child(UI.testo("Le tessere di %s" % g["nome"], 22, UI.ORO))
		if g["tech"].is_empty():
			v.add_child(UI.testo("Nessuna tessera.", 18, UI.GRIGIO))
		var usabili := []
		if S["attesa"] != null and S["attesa"]["tipo"] == "turno" and S["attesa"]["g"] == vista:
			usabili = m.tech_usabili(vista)
		var gr := GridContainer.new()
		gr.columns = 3
		gr.add_theme_constant_override("h_separation", 12)
		gr.add_theme_constant_override("v_separation", 8)
		for id in g["tech"]:
			var col := VBoxContainer.new()
			col.custom_minimum_size.x = 330
			var im := UI.carta(Dati.file_tech(id), 110, func(): _anteprima(Dati.file_tech(id), []))
			if id in g["tech_girate"]:
				im.modulate = Color(0.45, 0.45, 0.45)
			col.add_child(im)
			if id in usabili:
				col.add_child(UI.bottone("Usa " + Dati.tech(id)["nome"], func(): _fai({"t": "tech", "id": id}), 320, 16))
			gr.add_child(col)
		v.add_child(gr)
	v.add_child(UI.bottone("Chiudi", func(): UI.svuota(strato_dialogo); _disegna_dialogo(), 300, 22, UI.SABBIA))


## Comandanti Sardaukar: Abilità disponibili, caselle con un Comandante, Abilità del giocatore
func _finestra_sardaukar() -> void:
	var S: Dictionary = m.S
	var centro := _velo()
	var p := UI.pannello(Color(0.09, 0.07, 0.055), UI.ORO.darkened(0.2), 20)
	centro.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	v.add_child(UI.testo("Comandanti Sardaukar", 28, UI.ORO, true))
	v.add_child(UI.paragrafo("Inviando un Agente su una casella con un Comandante puoi pagare 2 solari per acquisirlo e reclutarlo: scegli una delle Abilità qui sotto. Vale come una truppa (forza 2); dopo il Conflitto torna nella tua scorta, da cui lo recluti di nuovo per 2 solari, una volta per turno. Le Abilità valgono finché hai almeno un Comandante nel Conflitto.", 980, 17, UI.GRIGIO))
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 10)
	for a in S["ab_fila"]:
		var col := VBoxContainer.new()
		col.custom_minimum_size.x = 236
		var im := UI.icona("res://assets/img/bl/ab_%s.webp" % a, 150)
		col.add_child(im)
		col.add_child(UI.paragrafo("%s. %s" % [DatiBl.ABILITA[a]["nome"], DatiBl.ABILITA[a]["testo"]], 226, 15))
		r.add_child(col)
	v.add_child(r)
	var nomi := []
	for c in S["sard_caselle"]:
		nomi.append(Dati.casella(c)["nome"])
	v.add_child(UI.paragrafo("Comandanti sul tabellone: " + (", ".join(nomi) if not nomi.is_empty() else "nessuno") + (". Uno in banca (Stendardo Sardaukar)." if S["sard_banca"] > 0 else "."), 980, 18))
	if vista >= 0:
		var g: Dictionary = S["G"][vista]
		var mie := []
		for a in g["abilita"]:
			mie.append("%s (%s)" % [DatiBl.ABILITA[a]["nome"], DatiBl.ABILITA[a]["testo"]])
		v.add_child(UI.paragrafo("Le tue Abilità: " + (" ".join(mie) if not mie.is_empty() else "nessuna."), 980, 18, UI.ORO))
		if g["leader"] == "yrkoon":
			var rotta := []
			for k in g["nav"].size():
				rotta.append("%d) %s%s" % [k + 1, DatiBl.nav(g["nav"][k])["testo"], " [giocata]" if k < g["nav_giocate"] else ""])
			v.add_child(UI.paragrafo("La tua rotta: " + "; ".join(rotta), 980, 16))
	v.add_child(UI.bottone("Chiudi", func(): UI.svuota(strato_dialogo); _disegna_dialogo(), 300, 22, UI.SABBIA))

## Plancia Bene Tleilax con i segnalini di tutti i giocatori
func _finestra_tleilax() -> void:
	var S: Dictionary = m.S
	var centro := _velo()
	var p := UI.pannello(Color(0.09, 0.07, 0.055), UI.ORO.darkened(0.2), 16)
	centro.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	v.add_child(UI.testo("Bene Tleilax", 26, UI.ORO, true))
	var larg: float = min(1000.0, size.x - 120.0)
	var alt := larg * 1071.0 / 1515.0
	var tela := Plancia.new()
	tela.custom_minimum_size = Vector2(larg, alt)
	tela.stato = S
	v.add_child(tela)
	v.add_child(UI.paragrafo("In alto la pista Tleilaxu: Intrigo alle caselle 2 e 6, Punto Vittoria alla 4 (più 2 spezia al primo) e alla 7. Sotto la Ricerca: ci si muove solo a destra, una riga su o giù. Primo marcatore genetico alla quarta colonna, secondo all'ultima.", larg, 16, UI.GRIGIO))
	v.add_child(UI.bottone("Chiudi", func(): UI.svuota(strato_dialogo); _disegna_dialogo(), 300, 22, UI.SABBIA))

class Plancia extends Control:
	var stato: Dictionary = {}
	func _draw() -> void:
		var t := UI.img("res://assets/img/imm/plancia.webp")
		draw_texture_rect(t, Rect2(Vector2.ZERO, size), false)
		var G: Array = stato["G"]
		for gi in G.size():
			var g: Dictionary = G[gi]
			if g["tipo"] == "hagal":
				continue
			var col: Color = Dati.COL_GIOCATORE[g["colore"]]
			var d := Vector2((gi - 1.5) * size.x * 0.016, (gi % 2) * size.y * 0.03)
			var pt := Vector2(DatiImm.X_PISTA[g["tleilaxu"]] * size.x, 0.165 * size.y) + d
			draw_circle(pt, size.x * 0.013, Color.BLACK)
			draw_circle(pt, size.x * 0.0105, col)
			if g["tipo"] != "umano":
				continue
			var pr := Vector2(0.05 * size.x, 0.5 * size.y)
			if g["nodo"] != "":
				var k: PackedStringArray = g["nodo"].split("_")
				pr = Vector2(DatiImm.X_RICERCA[int(k[0])] * size.x, (DatiImm.Y_RICERCA[int(k[1])] - 0.05) * size.y)
			pr += d
			draw_rect(Rect2(pr - Vector2.ONE * size.x * 0.012, Vector2.ONE * size.x * 0.024), Color.BLACK)
			draw_rect(Rect2(pr - Vector2.ONE * size.x * 0.0095, Vector2.ONE * size.x * 0.019), col)
			for e in g["esemplari"]:
				draw_rect(Rect2(Vector2((0.05 + e * 0.022) * size.x, (0.9 + gi * 0.022) * size.y), Vector2.ONE * size.x * 0.016), col)


## Codice QR disegnato dal gioco (i moduli arrivano dalla pagina web)
class QR extends Control:
	var dati := ""
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color.WHITE)
		if dati == "":
			return
		var n := int(round(sqrt(float(dati.length()))))
		var lato: float = min(size.x, size.y) - 24.0
		var q := lato / n
		for y in n:
			for x in n:
				if dati[y * n + x] == "1":
					draw_rect(Rect2(12 + x * q, 12 + y * q, q + 0.5, q + 0.5), Color.BLACK)

## Usurpare: scelta della carta della Fila dell'Impero su cui innestarla
func _finestra_usurpa() -> void:
	var S: Dictionary = m.S
	var b := []
	for i in S["fila"].size():
		var k: int = i
		if not m.usurpa_ok(vista, k):
			continue
		b.append([Dati.carta(S["fila"][i])["nome"], func(): _fai({"t": "usurpa", "fila": k})])
	b.append(["Annulla", func(): UI.svuota(strato_dialogo)])
	_finestra("Usurpare", "Scegli la carta della Fila dell'Impero: la prendi in mano senza acquisirla, la giochi insieme a Usurpare e a fine turno viene eliminata.", b)

## Riprendere una partita con il codice mostrato su un altro dispositivo (salvataggio su Firebase)
func _finestra_codice() -> void:
	var centro := _velo()
	var p := UI.pannello(Color(0.09, 0.07, 0.055), UI.ORO.darkened(0.2), 24)
	centro.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	p.add_child(v)
	v.add_child(UI.testo("Codice della partita", 30, UI.ORO, true))
	v.add_child(UI.paragrafo("Il codice di 6 lettere compare nella finestra Menu della partita da riprendere.", 520, 20))
	var campo := LineEdit.new()
	campo.max_length = 6
	campo.custom_minimum_size = Vector2(520, 60)
	campo.add_theme_font_size_override("font_size", 34)
	campo.alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(campo)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	v.add_child(h)
	h.add_child(UI.bottone("Riprendi", func():
		var c := campo.text.strip_edges().to_upper()
		if c.length() == 6:
			rete.chiedi_campionato(c), 250, 24))
	h.add_child(UI.bottone("Annulla", func(): UI.svuota(strato_dialogo), 250, 24, UI.SABBIA))
	campo.grab_focus()

## Riepilogo animato della partita: la corsa ai Punti Vittoria, round dopo round, senza interruzioni
func _replay() -> void:
	var centro := _velo()
	var p := UI.pannello(Color(0.09, 0.07, 0.055), UI.ORO.darkened(0.2), 24)
	centro.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	p.add_child(v)
	v.add_child(UI.testo("La corsa ai Punti Vittoria", 30, UI.ORO, true))
	var gr := Corsa.new()
	gr.storia = m.S.get("storia", [])
	gr.traguardo = int(m.S.get("traguardo", 10))
	for g in m.S["G"]:
		if g["tipo"] != "hagal":
			gr.nomi.append(g["nome"])
			gr.colori.append(Dati.COL_GIOCATORE[g["colore"]].lightened(0.25))
		else:
			gr.nomi.append("")
			gr.colori.append(Color.TRANSPARENT)
	var lato: Vector2 = get_viewport_rect().size
	gr.custom_minimum_size = Vector2(min(1300.0, lato.x * 0.8), min(620.0, lato.y * 0.6))
	v.add_child(gr)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 16)
	v.add_child(h)
	h.add_child(UI.bottone("Da capo", func(): gr.t = 0.0, 200, 22, UI.SABBIA))
	h.add_child(UI.bottone("Chiudi", func(): _fine(), 200, 22))

class Corsa extends Control:
	var storia: Array = []
	var nomi: Array = []
	var colori: Array = []
	var traguardo := 10
	var t := 0.0
	var car: Font = load("res://assets/font/Montserrat-SemiBold.ttf")
	func _process(d: float) -> void:
		if t < float(storia.size()):
			t = min(float(storia.size()), t + d * 0.9)
			queue_redraw()
	func _draw() -> void:
		var n: int = max(1, storia.size())
		var mx := 62.0
		var my := 34.0
		var w := size.x - mx - 240.0
		var hh := size.y - my * 2.0
		var cima := float(traguardo + 2)
		for pv in storia:
			for x in pv["pv"]:
				cima = max(cima, float(x) + 1.0)
		draw_rect(Rect2(mx, my, w, hh), Color(0.05, 0.04, 0.03))
		for k in range(0, int(cima) + 1, 2):
			var y := my + hh - hh * k / cima
			draw_line(Vector2(mx, y), Vector2(mx + w, y), Color(1, 1, 1, 0.08), 1.0)
			draw_string(car, Vector2(mx - 40, y + 6), str(k), HORIZONTAL_ALIGNMENT_RIGHT, 32, 16, Color(0.75, 0.7, 0.6))
		var yt := my + hh - hh * traguardo / cima
		draw_line(Vector2(mx, yt), Vector2(mx + w, yt), Color(0.9, 0.7, 0.25, 0.7), 2.0)
		for r in n:
			var x := mx + w * (r + 1) / n
			draw_line(Vector2(x, my), Vector2(x, my + hh), Color(1, 1, 1, 0.05), 1.0)
			draw_string(car, Vector2(x - 20, my + hh + 22), str(r + 1), HORIZONTAL_ALIGNMENT_CENTER, 40, 16, Color(0.75, 0.7, 0.6))
		var intero := int(floor(t))
		var fraz := t - intero
		var etichette := []
		for gi in nomi.size():
			if nomi[gi] == "":
				continue
			var punti := PackedVector2Array([Vector2(mx, my + hh)])
			var ultimo := 0.0
			for r in min(intero, storia.size()):
				ultimo = float(storia[r]["pv"][gi])
				punti.append(Vector2(mx + w * (r + 1) / n, my + hh - hh * ultimo / cima))
			if intero < storia.size():
				var prossimo := float(storia[intero]["pv"][gi])
				var val: float = lerp(ultimo, prossimo, fraz)
				punti.append(Vector2(mx + w * (intero + fraz) / n, my + hh - hh * val / cima))
				ultimo = val
			if punti.size() >= 2:
				draw_polyline(punti, colori[gi], 4.0, true)
			var fine: Vector2 = punti[punti.size() - 1]
			draw_circle(fine, 7.0, colori[gi])
			etichette.append([fine.y, fine.x, gi, "%s  %d" % [nomi[gi], int(round(ultimo))]])
		# le etichette non si sovrappongono quando i punteggi coincidono
		etichette.sort_custom(func(a, b): return a[0] < b[0])
		for k in range(1, etichette.size()):
			if etichette[k][0] - etichette[k - 1][0] < 22.0:
				etichette[k][0] = etichette[k - 1][0] + 22.0
		for e in etichette:
			draw_string(car, Vector2(e[1] + 14, e[0] + 6), e[3], HORIZONTAL_ALIGNMENT_LEFT, 230, 17, colori[e[2]])
		if intero < storia.size():
			draw_string(car, Vector2(mx + 12, my + 24), "Round %d: %s" % [intero + 1, str(storia[intero].get("conflitto", ""))], HORIZONTAL_ALIGNMENT_LEFT, w - 20, 20, Color(0.95, 0.85, 0.6))

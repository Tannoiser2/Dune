extends SceneTree
## Prova della partita online: due giochi completi nello stesso processo, collegati da una rete finta
## che si comporta come web/js/ponte.js (stanza, ingresso, mosse, stato). Uno ospita, l'altro entra.
## Uso: xvfb-run godot --path . -s tests/online.gd -- LARGxALT cartella

var cart := "/tmp/foto"
var pref := ""
var host
var ospite
var rng := RandomNumberGenerator.new()

## Centralino: consegna i messaggi come farebbe Firebase, un fotogramma dopo
class Centralino:
	var codice := ""
	var host_rete = null
	var ospiti := {}        # uid -> rete
	var ultimo_stato := ""
	var mosse := 0
	func consegna(r, e: Dictionary) -> void:
		r.coda.append(e)

class Finta extends Rete:
	var hub: Centralino
	var mio := ""
	var coda := []
	var dati := {}
	func _ready() -> void:
		web = true
	func _process(_d: float) -> void:
		var l := coda.duplicate()
		coda.clear()
		for e in l:
			if e.get("e") == "stanza":
				codice = e["codice"]
				url = e["url"]
				uid = e["uid"]
			elif e.get("e") == "dentro":
				codice = e["codice"]
				uid = e["uid"]
			evento.emit(e)
	func parametri() -> Dictionary:
		return {}
	func avvia(_riprendi := "") -> void:
		hub.codice = "DUNA"
		hub.host_rete = self
		hub.consegna(self, {"e": "stanza", "codice": "DUNA", "url": "https://prova/telefono.html?s=DUNA", "uid": mio})
	func entra(c: String, nome: String) -> void:
		hub.ospiti[mio] = self
		hub.consegna(self, {"e": "dentro", "codice": c, "uid": mio})
		hub.consegna(hub.host_rete, {"e": "entra", "uid": mio, "nome": nome})
		if hub.ultimo_stato != "":
			hub.consegna(self, {"e": "stato", "j": hub.ultimo_stato})
	func chiudi() -> void:
		pass
	func stato(d: Dictionary) -> void:
		hub.ultimo_stato = JSON.stringify(d)
		for u in hub.ospiti:
			hub.consegna(hub.ospiti[u], {"e": "stato", "j": hub.ultimo_stato})
	func azione(k: String, d: Dictionary) -> void:
		hub.mosse += 1
		hub.consegna(hub.host_rete, {"e": "azione", "uid": mio, "p": JSON.stringify(d), "k": k})
	func qr(_t: String) -> String:
		return ""
	func salva(k: String, v: String) -> void:
		dati[k] = v
	func carica(k: String) -> String:
		return dati.get(k, "")
	func salva_remoto(_v: String) -> void:
		pass
	func salva_campionato(_c: String, _v: String) -> void:
		pass
	func chiedi_remoto() -> void:
		pass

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
	rng.seed = 7
	_giro()

func _nuovo(hub: Centralino, uid: String):
	var mm = load("res://scenes/main.tscn").instantiate()
	root.add_child(mm)
	await process_frame
	var f := Finta.new()
	f.hub = hub
	f.mio = uid
	mm.rete.evento.disconnect(mm._evento_rete)
	mm.rete.queue_free()
	mm.rete = f
	mm.add_child(f)
	f.evento.connect(mm._evento_rete)
	return mm

func scatta(chi, nome: String) -> void:
	host.visible = chi == host
	ospite.visible = chi == ospite
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s_%s.png" % [cart, pref, nome])

func aspetta(n := 3) -> void:
	for i in n:
		await process_frame

func _giro() -> void:
	var hub := Centralino.new()
	host = await _nuovo(hub, "uid_host")
	ospite = await _nuovo(hub, "uid_bea")
	# chi ospita crea la partita online con Bloodlines e il Modulo Tecnologia
	host.scelte["bl"] = true
	host.scelte["blt"] = true
	host._menu_online()
	await aspetta()
	# l'ospite entra con il codice e sceglie il Leader
	ospite.scelte["bl"] = true
	ospite.scelte["blt"] = true
	ospite.ospite = true
	ospite.m = null
	ospite.rete.entra("DUNA", "Bea")
	await aspetta()
	ospite.rete.azione("leader", {"id": "kota"})
	await aspetta()
	await scatta(host, "on_1_lobby")
	await scatta(ospite, "on_2_attesa")
	print("lobby: ", host.lobby)
	host._avvia_online()
	await aspetta(4)
	if ospite.m == null:
		print("ERRORE l'ospite non ha ricevuto lo stato")
		quit(1)
		return
	print("posto ospite: ", ospite.vista, " leader ", ospite.m.S["G"][ospite.vista]["leader"])
	await scatta(ospite, "on_3_ospite_inizio")
	# si gioca: chi ospita muove per sé (e per i Rivali), l'ospite manda le sue mosse
	var mosse_ospite := 0
	var bloccato := 0
	for passo in 4000:
		var S: Dictionary = host.m.S
		var att = S["attesa"]
		if att == null or att["tipo"] == "fine" or S["round"] > 3:
			break
		if att["tipo"] == "rivale":
			host.m.fai({"t": "continua"})
			host._dopo_mossa()
		elif host._locale(att["g"]):
			var az: Array = host.m.azioni()
			host._fai(az[rng.randi() % az.size()])
		else:
			# tocca all'ospite: sceglie fra le azioni che vede nella sua copia dello stato
			if ospite.contatore != host.contatore:
				bloccato += 1
				if bloccato > 50:
					print("ERRORE l'ospite non si aggiorna: ", ospite.contatore, " ", host.contatore)
					quit(1)
					return
				await aspetta(2)
				continue
			bloccato = 0
			var az2: Array = ospite.m.azioni()
			ospite._fai(az2[rng.randi() % az2.size()])
			mosse_ospite += 1
			if mosse_ospite == 6:
				await aspetta(3)
				await scatta(ospite, "on_4_ospite_partita")
		await aspetta(2)
	await aspetta(4)
	var fine: bool = host.m.S["round"] > 3
	var uguali: bool = JSON.stringify(host.m.S["G"]) == JSON.stringify(ospite.m.S["G"])
	print("arrivati al round 4: ", fine, " - round ", host.m.S["round"], " - mosse dell'ospite: ", mosse_ospite, " - stato uguale sui due schermi: ", uguali)
	await scatta(ospite, "on_5_ospite_fine")
	quit(0 if fine and uguali else 1)

class_name Tavolo
extends SubViewportContainer
## Il tabellone: vista 3D (orbita, pan, zoom anche con le dita) oppure tavolo 2D dall'alto per la TV.
## Le pedine restano ferme sul tavolo, non girano verso la camera.

signal casella_toccata(id: String)

const LATO := 20.0
var vp: SubViewport
var cam: Camera3D
var pezzi: Node3D
var segni: Node3D
var S: Dictionary = {}
var evidenziate: Array = []
var due_d := false
# camera
var centro := Vector3(0.0, 0, 0.9)
var dist := 28.5
var giro := 0.0
var alza := 1.12
# gesti
var tocchi := {}
var mosso := 0.0
var premuto := false
var destro := false
var ultimo_agente := ""
var mesh_agente: Mesh
var mesh_mentat: Mesh
var mesh_soldato: Mesh
var mesh_corazzata: Mesh
var mesh_sardaukar: Mesh
var mesh_maestro: Mesh
var mat_tabellone: StandardMaterial3D
var piano_ix: MeshInstance3D
var piano_amb: MeshInstance3D       # Ambasciata Ixiana del Modulo Tecnologia di Bloodlines
var con_amb := false
## Ambasciata Ixiana: angolo, larghezza (frazioni del tabellone) e centri delle tre pile sulla plancia
const AMB := [1.03, 0.04, 0.17]
const AMB_PILE := [[0.514, 0.311], [0.514, 0.563], [0.514, 0.828]]
var piano_tuek: MeshInstance3D
var con_ix := false
var con_up := false             # tabellone di Uprising
var mesh_verme: Mesh
var tempo := 0.0

func _ready() -> void:
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	vp = SubViewport.new()
	vp.msaa_3d = Viewport.MSAA_2X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var mondo := Node3D.new()
	vp.add_child(mondo)
	# ambiente morbido: niente bianchi bruciati
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.045, 0.035, 0.03)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.86, 0.8, 0.72)
	env.ambient_light_energy = 0.62
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 1.6
	var we := WorldEnvironment.new()
	we.environment = env
	mondo.add_child(we)
	var sole := DirectionalLight3D.new()
	sole.rotation_degrees = Vector3(-58, 35, 0)
	sole.light_energy = 0.55
	sole.light_color = Color(1.0, 0.93, 0.82)
	sole.shadow_enabled = true
	sole.shadow_opacity = 0.55
	mondo.add_child(sole)
	cam = Camera3D.new()
	cam.fov = 38
	cam.far = 200
	mondo.add_child(cam)
	# tabellone: immagine originale, non illuminata (resta com'è stampata)
	var piano := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(LATO, LATO)
	piano.mesh = pm
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = load("res://assets/img/tabellone.webp")
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.92, 0.92, 0.92)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	piano.material_override = mat
	mat_tabellone = mat
	mondo.add_child(piano)
	# plancia di Ix, a destra del tabellone (si vede solo con l'espansione)
	piano_ix = MeshInstance3D.new()
	var pix := PlaneMesh.new()
	var lato_ix: float = DatiIx.PLANCIA[2] * LATO
	pix.size = Vector2(lato_ix, lato_ix * 1.0165)
	piano_ix.mesh = pix
	var mix := StandardMaterial3D.new()
	mix.albedo_texture = load("res://assets/img/ix/plancia_ix.webp")
	mix.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mix.albedo_color = Color(0.92, 0.92, 0.92)
	piano_ix.material_override = mix
	piano_ix.position = p3([DatiIx.PLANCIA[0] + DatiIx.PLANCIA[2] * 0.5, DatiIx.PLANCIA[1] + DatiIx.PLANCIA[2] * 0.508], 0.01)
	piano_ix.visible = false
	mondo.add_child(piano_ix)
	# Ambasciata Ixiana, a destra del tabellone (Modulo Tecnologia senza Ix)
	piano_amb = MeshInstance3D.new()
	var pam := PlaneMesh.new()
	pam.size = Vector2(AMB[2] * LATO, AMB[2] * LATO * 1098.0 / 510.0)
	piano_amb.mesh = pam
	var mam := StandardMaterial3D.new()
	mam.albedo_texture = load("res://assets/img/bl/ambasciata.webp")
	mam.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mam.albedo_color = Color(0.92, 0.92, 0.92)
	piano_amb.material_override = mam
	piano_amb.position = p3([AMB[0] + AMB[2] * 0.5, AMB[1] + AMB[2] * 0.5 * 1098.0 / 510.0], 0.01)
	piano_amb.visible = false
	mondo.add_child(piano_amb)
	# tessera del Sietch di Tuek, sotto il tabellone (solo se un giocatore usa Esmar Tuek)
	piano_tuek = MeshInstance3D.new()
	var ptk := PlaneMesh.new()
	ptk.size = Vector2(4.4, 2.5)
	piano_tuek.mesh = ptk
	var mtk := StandardMaterial3D.new()
	mtk.albedo_texture = load("res://assets/img/bl/tuek.webp")
	mtk.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mtk.albedo_color = Color(0.92, 0.92, 0.92)
	piano_tuek.material_override = mtk
	piano_tuek.position = p3([0.5, 1.075], 0.01)
	piano_tuek.visible = false
	mondo.add_child(piano_tuek)
	# bordo e tavolo
	var bordo := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(LATO + 0.5, 0.3, LATO + 0.5)
	bordo.mesh = bm
	bordo.position.y = -0.16
	bordo.material_override = _mat(Color(0.1, 0.075, 0.05), 0.9)
	mondo.add_child(bordo)
	var tavolo := MeshInstance3D.new()
	var tm := PlaneMesh.new()
	tm.size = Vector2(90, 90)
	tavolo.mesh = tm
	tavolo.position.y = -0.31
	tavolo.material_override = _mat(Color(0.17, 0.12, 0.085), 1.0)
	mondo.add_child(tavolo)
	pezzi = Node3D.new()
	mondo.add_child(pezzi)
	segni = Node3D.new()
	mondo.add_child(segni)
	mesh_agente = load("res://assets/modelli/meshy_agente.obj")
	mesh_mentat = load("res://assets/modelli/meshy_mentat.obj")
	mesh_soldato = load("res://assets/modelli/meshy_soldato.obj")
	mesh_corazzata = load("res://assets/modelli/meshy_corazzata.obj")
	mesh_sardaukar = load("res://assets/modelli/meshy_sardaukar.obj")
	mesh_maestro = load("res://assets/modelli/meshy_maestro.obj")
	if ResourceLoader.exists("res://assets/modelli/meshy_verme.obj"):
		mesh_verme = load("res://assets/modelli/meshy_verme.obj")
	_camera()

func _mat(c: Color, ruv := 0.75) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = ruv
	m.metallic_specular = 0.25
	return m

static func p3(fr: Array, y := 0.0) -> Vector3:
	return Vector3((fr[0] - 0.5) * LATO, y, (fr[1] - 0.5) * LATO)

func imposta_2d(si: bool) -> void:
	due_d = si
	if si:
		centro = Vector3.ZERO
	else:
		centro = Vector3(0.0, 0, 0.9)
	_camera()

func _camera() -> void:
	if cam == null:
		return
	if due_d:
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = clamp(dist * 0.8, 6.0, 21.0)
		cam.position = centro + Vector3(0, 40, 0)
		cam.rotation_degrees = Vector3(-90, 0, 0)
		return
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	alza = clamp(alza, 0.35, 1.5)
	dist = clamp(dist, 6.0, 46.0)
	centro.x = clamp(centro.x, -11.0, 17.0)
	centro.z = clamp(centro.z, -11.0, 13.0)
	var d := Vector3(sin(giro) * cos(alza), sin(alza), cos(giro) * cos(alza)) * dist
	cam.position = centro + d
	cam.look_at(centro, Vector3.UP)

# ------------------------------------------------------------------ gesti: mouse e dita
func _gui_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed:
			tocchi[e.index] = e.position
			if tocchi.size() == 1:
				mosso = 0.0
		else:
			var era_uno: bool = tocchi.size() == 1
			tocchi.erase(e.index)
			if era_uno and mosso < 14.0:
				_tocco(e.position)
		accept_event()
	elif e is InputEventScreenDrag:
		if tocchi.size() >= 2 and tocchi.has(e.index):
			var ids := tocchi.keys()
			var a: Vector2 = tocchi[ids[0]]
			var b: Vector2 = tocchi[ids[1]]
			tocchi[e.index] = e.position
			var a2: Vector2 = tocchi[ids[0]]
			var b2: Vector2 = tocchi[ids[1]]
			# pizzico: zoom; torsione: rotazione; due dita insieme: inclinazione
			var prima := a.distance_to(b)
			var dopo := a2.distance_to(b2)
			if prima > 1.0:
				dist *= prima / max(1.0, dopo)
			if not due_d:
				giro -= (b - a).angle_to(b2 - a2)
				alza += ((a2.y + b2.y) - (a.y + b.y)) * 0.002
			mosso += 99.0
			_camera()
		elif tocchi.has(e.index):
			tocchi[e.index] = e.position
			mosso += e.relative.length()
			_sposta(e.relative)
		accept_event()
	elif e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			dist *= 0.9
			_camera()
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			dist *= 1.1
			_camera()
		elif e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				premuto = true
				mosso = 0.0
			else:
				if premuto and mosso < 8.0 and tocchi.is_empty():
					_tocco(e.position)
				premuto = false
		elif e.button_index == MOUSE_BUTTON_RIGHT or e.button_index == MOUSE_BUTTON_MIDDLE:
			destro = e.pressed
	elif e is InputEventMouseMotion and tocchi.is_empty():
		if destro and not due_d:
			giro -= e.relative.x * 0.006
			alza += e.relative.y * 0.005
			_camera()
		elif premuto:
			mosso += e.relative.length()
			_sposta(e.relative)
	elif e is InputEventMagnifyGesture:
		dist /= e.factor
		_camera()
	elif e is InputEventPanGesture:
		_sposta(-e.delta * 12.0)

func _sposta(rel: Vector2) -> void:
	var k: float = dist * 0.0016 * (1080.0 / max(200.0, size.y))
	if due_d:
		k = cam.size / max(200.0, size.y)
		centro += Vector3(-rel.x, 0, -rel.y) * k
	else:
		var dx := Vector3(cos(giro), 0, -sin(giro))
		var dz := Vector3(sin(giro), 0, cos(giro))
		centro += (-dx * rel.x - dz * rel.y) * k
	_camera()

func _tocco(pos: Vector2) -> void:
	# dal punto dello schermo al piano del tabellone
	var scala := Vector2(vp.size) / size
	var p := pos * scala
	var da := cam.project_ray_origin(p)
	var dir := cam.project_ray_normal(p)
	if abs(dir.y) < 0.0001:
		return
	var t := -da.y / dir.y
	if t < 0:
		return
	var q := da + dir * t
	var meglio := ""
	var dmin := 1.25
	for c in Dati.ordine_caselle():
		var d := q.distance_to(p3(Dati.casella(c)["pos"]))
		if d < dmin:
			dmin = d
			meglio = c
	if meglio != "":
		casella_toccata.emit(meglio)

# ------------------------------------------------------------------ pedine
func evidenzia(l: Array) -> void:
	evidenziate = l
	for n in segni.get_children():
		n.queue_free()
	for c in l:
		var m := MeshInstance3D.new()
		var t := TorusMesh.new()
		t.inner_radius = 0.62
		t.outer_radius = 0.78
		t.rings = 24
		t.ring_segments = 8
		m.mesh = t
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(1.0, 0.82, 0.25)
		mat.emission_enabled = true
		mat.emission = Color(1.0, 0.7, 0.15)
		mat.emission_energy_multiplier = 0.9
		m.material_override = mat
		m.position = p3(Dati.casella(c)["pos"], 0.06)
		segni.add_child(m)

func _process(d: float) -> void:
	tempo += d
	var s := 1.0 + sin(tempo * 4.0) * 0.07
	for n in segni.get_children():
		n.scale = Vector3(s, 1, s)

func _cubo(pos: Vector3, col: Color, lato := 0.26) -> void:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(lato, lato, lato)
	m.mesh = b
	m.material_override = _mat(col, 0.6)
	m.position = pos + Vector3(0, lato * 0.5, 0)
	pezzi.add_child(m)

## Stendardo del controllo: basamento, asta di bronzo con traversa e gonfalone a coda di rondine nel colore del giocatore
func _stendardo(base: Vector3, c: Color) -> void:
	var bronzo := Color(0.55, 0.42, 0.22)
	_disco(base, bronzo.darkened(0.45), 0.350, 0.088)
	_disco(base + Vector3(0, 0.088, 0), bronzo.darkened(0.3), 0.228, 0.088)
	_disco(base + Vector3(0, 0.175, 0), bronzo, 0.052, 1.838)
	# traversa e puntale
	var tr := MeshInstance3D.new()
	var tc := CylinderMesh.new()
	tc.top_radius = 0.038
	tc.bottom_radius = 0.038
	tc.height = 0.875
	tr.mesh = tc
	tr.material_override = _mat(bronzo, 0.4)
	tr.rotation_degrees = Vector3(0, 0, 90)
	tr.position = base + Vector3(0, 1.890, 0)
	pezzi.add_child(tr)
	var pu := MeshInstance3D.new()
	var ps := SphereMesh.new()
	ps.radius = 0.096
	ps.height = 0.193
	pu.mesh = ps
	pu.material_override = _mat(bronzo.lightened(0.25), 0.3)
	pu.position = base + Vector3(0, 2.100, 0)
	pezzi.add_child(pu)
	# drappo e fregio, appena davanti all'asta
	for strato in 2:
		var w := 0.385 if strato == 0 else 0.175
		var alto := 1.085 if strato == 0 else 0.350
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var punti: Array
		if strato == 0:
			punti = [Vector3(-w, 0, 0), Vector3(w, 0, 0), Vector3(w, -alto, 0), Vector3(0, -alto + 0.245, 0), Vector3(-w, -alto, 0)]
		else:
			punti = [Vector3(0, 0, 0), Vector3(w, -alto * 0.5, 0), Vector3(0, -alto, 0), Vector3(-w, -alto * 0.5, 0)]
		for k in range(1, punti.size() - 1):
			for q in [punti[0], punti[k], punti[k + 1]]:
				st.set_normal(Vector3(0, 0, 1))
				st.add_vertex(q)
		var dr := MeshInstance3D.new()
		dr.mesh = st.commit()
		var mt := _mat(c if strato == 0 else c.darkened(0.45), 0.7)
		mt.cull_mode = BaseMaterial3D.CULL_DISABLED
		dr.material_override = mt
		dr.position = base + Vector3(0, 1.855 if strato == 0 else 1.610, 0.061 + strato * 0.018)
		pezzi.add_child(dr)

## Truppa: miniatura del soldato nel colore del giocatore, ferma sul tavolo
func _soldato(pos: Vector3, col: Color) -> void:
	var m := MeshInstance3D.new()
	m.mesh = mesh_soldato
	m.material_override = _mat(col, 0.5)
	m.scale = Vector3(0.5, 0.5, 0.5)
	m.position = pos
	pezzi.add_child(m)

func _disco(pos: Vector3, col: Color, raggio := 0.2, alto := 0.1) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = raggio
	c.bottom_radius = raggio
	c.height = alto
	c.radial_segments = 20
	m.mesh = c
	m.material_override = _mat(col, 0.5)
	m.position = pos + Vector3(0, alto * 0.5, 0)
	pezzi.add_child(m)
	return m

func _scritta(pos: Vector3, testo: String, col := Color.WHITE, px := 0.012) -> void:
	# scritta stesa sul tabellone, non gira verso la camera
	var l := Label3D.new()
	l.text = testo
	l.font = UI.font_titoli
	l.font_size = 64
	l.pixel_size = px
	l.modulate = col
	l.outline_size = 14
	l.outline_modulate = Color(0, 0, 0, 0.9)
	l.rotation_degrees = Vector3(-90, 0, 0)
	l.position = pos
	pezzi.add_child(l)

func aggiorna(stato: Dictionary) -> void:
	S = stato
	for n in pezzi.get_children():
		n.queue_free()
	if S.is_empty():
		return
	if S.get("up", false) != con_up:
		con_up = S.get("up", false)
		mat_tabellone.albedo_texture = load("res://assets/img/up/tabellone.webp" if con_up else "res://assets/img/tabellone.webp")
	if con_up:
		var amb_up: bool = S.get("blt", false)
		if amb_up != con_amb:
			con_amb = amb_up
			piano_amb.visible = amb_up
			centro.x = 1.3 if amb_up else 0.0
			dist = 30.5 if amb_up else 28.5
			_camera()
		piano_ix.visible = false
		con_ix = false
		_aggiorna_up()
		if amb_up:
			_pile_tech()
		return
	if S.get("ix", false) != con_ix:
		con_ix = S.get("ix", false)
		mat_tabellone.albedo_texture = load("res://assets/img/ix/tabellone_ix.webp" if con_ix else "res://assets/img/tabellone.webp")
		piano_ix.visible = con_ix
		# con la plancia di Ix l'inquadratura si allarga verso destra
		centro.x = 1.7 if con_ix else 0.0
		dist = 31.5 if con_ix else 28.5
		_camera()
	var amb: bool = S.get("blt", false) and not S.get("ix", false)
	if amb != con_amb:
		con_amb = amb
		piano_amb.visible = amb
		centro.x = 1.3 if amb else 0.0
		dist = 30.5 if amb else 28.5
		_camera()
	if S.get("tuek", false) != piano_tuek.visible:
		# con la tessera del Sietch di Tuek l'inquadratura scende un po'
		piano_tuek.visible = S.get("tuek", false)
		centro.z = 2.2 if piano_tuek.visible else 0.9
		dist += 2.5 if piano_tuek.visible else -2.5
		_camera()
	var G: Array = S["G"]
	var col := []
	for g in G:
		col.append(Dati.COL_GIOCATORE[g["colore"]])
	# Agenti sulle caselle
	for c in S["caselle"]:
		var l: Array = S["caselle"][c]
		for k in l.size():
			var m := MeshInstance3D.new()
			# con tutti e tre gli Agenti sul tabellone, l'ultimo inviato è il Maestro di Scherma
			var gk: Dictionary = G[l[k]]
			var scherma: bool = gk.get("maestro", false) and int(gk.get("agenti", 1)) == 0 and str(gk.get("ultima_casella", "")) == c
			m.mesh = mesh_maestro if scherma else mesh_agente
			m.material_override = _mat(col[l[k]], 0.45)
			m.scale = Vector3(1.45, 1.45, 1.45) if scherma else Vector3(1.05, 1.05, 1.05)
			m.position = p3(Dati.casella(c)["pos"]) + Vector3((k - (l.size() - 1) * 0.5) * 0.7, 0, 0.05)
			pezzi.add_child(m)
	# il Maestro di Scherma non ancora inviato aspetta accanto alla guarnigione
	for gi in G.size():
		if G[gi].get("maestro", false) and int(G[gi].get("agenti", 0)) > 0 and G[gi]["tipo"] != "hagal":
			var ms := MeshInstance3D.new()
			ms.mesh = mesh_maestro
			ms.material_override = _mat(col[gi], 0.45)
			ms.scale = Vector3(1.45, 1.45, 1.45)
			ms.position = p3(Dati.POS_GUARNIGIONI[gi]) + Vector3(-1.35, 0, 0.15)
			pezzi.add_child(ms)
	# Mentat sulla sua casella finché nessuno lo prende
	if S["mentat"] == -1:
		var m := MeshInstance3D.new()
		m.mesh = mesh_mentat
		m.material_override = _mat(Color(0.12, 0.12, 0.14), 0.4)
		m.scale = Vector3(0.9, 0.9, 0.9)
		m.position = p3(DatiIx.POS_MENTAT if con_ix else Dati.POS_MENTAT)
		pezzi.add_child(m)
	# spezia bonus dei Creatori
	for c in S["bonus"]:
		if c == "tuek":
			continue
		var n: int = S["bonus"][c]
		for k in min(n, 6):
			_disco(p3(Dati.POS_BONUS[c]) + Vector3(0, k * 0.1, 0), Color(0.93, 0.42, 0.08), 0.24, 0.09)
		if n > 0:
			_scritta(p3(Dati.POS_BONUS[c], 0.02) + Vector3(0.62, 0, 0), "+%d" % n, Color(1, 0.85, 0.5))
	# bandiere del controllo
	for c in S["controllo"]:
		var p: int = S["controllo"][c]
		if p != -1:
			_stendardo(p3(Dati.POS_BANDIERA[c]), col[p])
	# influenza, Punti Vittoria, guarnigioni e truppe nel Conflitto
	for gi in G.size():
		var g: Dictionary = G[gi]
		var dx := (gi - (G.size() - 1) * 0.5) * 0.34
		for f in Dati.FAZIONI:
			var b: Array = Dati.POS_INFLUENZA[f]
			_cubo(p3([b[0], b[1] - g["infl"][f] * Dati.PASSO_INFLUENZA]) + Vector3(dx, 0, 0), col[gi], 0.24)
			if S["alleanze"][f] == gi:
				_disco(p3([b[0] + 0.035, b[1] - 6.6 * Dati.PASSO_INFLUENZA]), col[gi], 0.3, 0.08)
			# Fiutaveleni di Tessia Vernius, al livello 2 del tracciato finché non viene raggiunto
			if f in g.get("fiuta", []):
				var pf := p3([b[0] + 0.03, b[1] - 2 * Dati.PASSO_INFLUENZA])
				_disco(pf, Color(0.12, 0.1, 0.14), 0.2, 0.07)
				_disco(pf + Vector3(0, 0.07, 0), col[gi], 0.1, 0.05)
		if g["tipo"] != "hagal":
			_disco(p3([Dati.POS_PV0[0], Dati.POS_PV0[1] - min(g["pv"], 12) * Dati.PASSO_PV]) + Vector3(dx * 0.9, 0, 0), col[gi], 0.15, 0.2)
		var pg := p3(Dati.POS_GUARNIGIONI[gi])
		for k in g["guarn"]:
			_soldato(pg + Vector3((k % 4 - 1.5) * 0.4, 0, (int(k / 4) - 1) * 0.4), col[gi])
		if g["guarn"] > 0:
			_scritta(pg + Vector3(0, 0.02, 1.0), str(g["guarn"]), col[gi].lightened(0.45), 0.01)
		var pc := p3(Dati.POS_CONFLITTO) + (pg - p3(Dati.POS_CONFLITTO)) * 0.3
		for k in g["conf"]:
			_soldato(pc + Vector3((k % 4 - 1.5) * 0.4, 0, (int(k / 4) - 0.5) * 0.4), col[gi].lightened(0.12))
		if g["consiglio"]:
			_disco(p3(DatiIx.POS_CONSIGLIO[gi] if con_ix else Dati.POS_CONSIGLIO[gi]), col[gi], 0.2, 0.14)
	if con_ix:
		_pezzi_ix(G, col)
	if con_ix or con_amb:
		_pile_tech()
	if S.get("bl", false):
		_pezzi_bl(G, col)
	# la Voce
	if S["voce"].has("c"):
		_scritta(p3(Dati.casella(S["voce"]["c"])["pos"], 0.03) + Vector3(0, 0, 0.75), "VIETATA", Color(0.9, 0.6, 1.0), 0.008)

## Corazzata: scafo allungato nel colore del giocatore
func _corazzata(pos: Vector3, c: Color) -> void:
	var m := MeshInstance3D.new()
	m.mesh = mesh_corazzata
	m.material_override = _mat(c.darkened(0.1), 0.4)
	m.scale = Vector3(1.15, 1.15, 1.15)
	m.position = pos + Vector3(0, 0.06, 0)
	pezzi.add_child(m)

func _pezzi_ix(G: Array, col: Array) -> void:
	for gi in G.size():
		var g: Dictionary = G[gi]
		var dx := (gi - (G.size() - 1) * 0.5) * 0.3
		# Mercantile sulla Rotta commerciale
		if g["tipo"] != "hagal":
			_disco(p3(DatiIx.POS_ROTTA[g["mercantile"]]) + Vector3(dx, 0, 0), col[gi], 0.13, 0.16)
		# Negoziatori su Ix
		for k in g["negoziatori"]:
			_cubo(p3(DatiIx.POS_NEGOZIATORI) + Vector3(dx * 1.4, k * 0.27, 0), col[gi], 0.24)
		# corazzate in guarnigione e nel Conflitto
		var pg := p3(Dati.POS_GUARNIGIONI[gi])
		for k in g["cor_guarn"]:
			_corazzata(pg + Vector3(-0.6 + k * 1.1, 0, -1.0), col[gi])
		var pc := p3(Dati.POS_CONFLITTO) + (pg - p3(Dati.POS_CONFLITTO)) * 0.3
		for k in g["cor_conf"]:
			_corazzata(pc + Vector3(-0.5 + k * 1.0, 0, 0.75), col[gi].lightened(0.12))
	for c in S["cor_luogo"]:
		if S["cor_luogo"][c] != -1:
			_corazzata(p3(Dati.POS_BANDIERA[c]) + Vector3(0.1, 0, 0.45), col[S["cor_luogo"][c]])

## Tessere Tecnologia in cima alle tre pile (plancia di Ix o Ambasciata Ixiana)
func _pile_tech() -> void:
	for k in 3:
		var pila: Array = S["tech_pile"][k]
		if pila.is_empty():
			continue
		var m := MeshInstance3D.new()
		var q := PlaneMesh.new()
		q.size = Vector2(2.3, 0.89)
		if con_amb:
			var lt: float = AMB[2] * LATO * 0.72
			q.size = Vector2(lt, lt / 1.5)
		m.mesh = q
		var mt := StandardMaterial3D.new()
		mt.albedo_texture = UI.img(Dati.file_tech(pila[0]))
		mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mt.albedo_color = Color(0.92, 0.92, 0.92)
		m.material_override = mt
		m.position = p3(DatiIx.POS_TECH[k], 0.03 + pila.size() * 0.012)
		if con_amb:
			var alto: float = AMB[2] * 1098.0 / 510.0
			m.position = p3([AMB[0] + AMB[2] * AMB_PILE[k][0], AMB[1] + alto * AMB_PILE[k][1]], 0.03 + pila.size() * 0.012)
		pezzi.add_child(m)

## Comandante Sardaukar: pedina alta e chiara con la base nel colore di chi lo possiede
func _comandante(pos: Vector3, c: Color) -> void:
	_disco(pos, c, 0.24, 0.06)
	var m := MeshInstance3D.new()
	m.mesh = mesh_sardaukar
	m.material_override = _mat(Color(0.7, 0.68, 0.63).lerp(c, 0.2), 0.5)
	m.scale = Vector3(0.95, 0.95, 0.95)
	m.position = pos + Vector3(0, 0.06, 0)
	pezzi.add_child(m)

func _pezzi_bl(G: Array, col: Array) -> void:
	for c in S["sard_caselle"]:
		_comandante(p3(Dati.casella(c)["pos"]) + Vector3(0.75, 0, -0.35), Color(0.35, 0.33, 0.3))
	for gi in G.size():
		var g: Dictionary = G[gi]
		var pg := p3(Dati.POS_GUARNIGIONI[gi])
		for k in g["sard_guarn"]:
			_comandante(pg + Vector3(-0.75 + k * 0.5, 0, 0.85), col[gi])
		var pc := p3(Dati.POS_CONFLITTO) + (pg - p3(Dati.POS_CONFLITTO)) * 0.3
		for k in g["sard_conf"]:
			_comandante(pc + Vector3(-0.6 + k * 0.5, 0, -0.7), col[gi].lightened(0.12))
		if g["duncan_conf"] > 0:
			var m := MeshInstance3D.new()
			m.mesh = mesh_agente
			m.material_override = _mat(col[gi], 0.45)
			m.position = pc + Vector3(0.9, 0, -0.5)
			pezzi.add_child(m)
	if S.get("tuek", false):
		var n: int = S["bonus"]["tuek"]
		var pt := p3([0.5, 1.075])
		for k in min(n, 6):
			_disco(pt + Vector3(1.75, k * 0.1, 0.6), Color(0.93, 0.42, 0.08), 0.24, 0.09)
		if n > 0:
			_scritta(pt + Vector3(2.5, 0.02, 0.6), "+%d" % n, Color(1, 0.85, 0.5))

# ================================================================== Uprising
## Spia: cilindretto con il cappuccio nel colore del giocatore
func _spia(pos: Vector3, c: Color) -> void:
	_disco(pos, c.darkened(0.25), 0.17, 0.30)
	var t := MeshInstance3D.new()
	var sf := SphereMesh.new()
	sf.radius = 0.17
	sf.height = 0.17
	sf.is_hemisphere = true
	t.mesh = sf
	t.material_override = _mat(c, 0.45)
	t.position = pos + Vector3(0, 0.30, 0)
	pezzi.add_child(t)

## Verme delle sabbie: miniatura (o, se manca il modello, una spirale di anelli)
func _verme(pos: Vector3, c: Color) -> void:
	_disco(pos, c, 0.42, 0.05)
	if mesh_verme != null:
		var m := MeshInstance3D.new()
		m.mesh = mesh_verme
		m.material_override = _mat(Color(0.4, 0.3, 0.2), 0.9)
		m.scale = Vector3(1.1, 1.1, 1.1)
		m.rotation_degrees = Vector3(0, 35, 0)
		m.position = pos + Vector3(0, 0.05, 0)
		pezzi.add_child(m)
		return
	for k in 5:
		var a := MeshInstance3D.new()
		var t := TorusMesh.new()
		t.inner_radius = 0.13 - k * 0.012
		t.outer_radius = 0.26 - k * 0.022
		a.mesh = t
		a.material_override = _mat(Color(0.62, 0.5, 0.36).darkened(k * 0.05), 0.7)
		a.rotation_degrees = Vector3(70, 0, 0)
		a.position = pos + Vector3(0, 0.22 + k * 0.16, -k * 0.05)
		pezzi.add_child(a)

func _aggiorna_up() -> void:
	var G: Array = S["G"]
	var col := []
	for g in G:
		col.append(Dati.COL_GIOCATORE[g["colore"]])
	# Agenti sulle caselle
	for c in S["caselle"]:
		var l: Array = S["caselle"][c]
		for k in l.size():
			var m := MeshInstance3D.new()
			var gk: Dictionary = G[l[k]]
			var scherma: bool = gk.get("maestro", false) and int(gk.get("agenti", 1)) == 0 and str(gk.get("ultima_casella", "")) == c
			m.mesh = mesh_maestro if scherma else mesh_agente
			m.material_override = _mat(col[l[k]], 0.45)
			m.scale = Vector3(1.45, 1.45, 1.45) if scherma else Vector3(1.05, 1.05, 1.05)
			m.position = p3(DatiUp.CASELLE[c]["pos"]) + Vector3((k - (l.size() - 1) * 0.5) * 0.7, 0, 0.05)
			pezzi.add_child(m)
	# Spie sui posti di osservazione
	for p in S["spie"]:
		var l: Array = S["spie"][p]
		for k in l.size():
			_spia(p3(DatiUp.POSTI[p]["pos"]) + Vector3((k - (l.size() - 1) * 0.5) * 0.38, 0, 0), col[l[k]])
	# Maestri di Scherma non ancora inviati, accanto alla guarnigione
	for gi in G.size():
		if G[gi].get("maestro", false) and int(G[gi].get("agenti", 0)) > 0:
			var ms := MeshInstance3D.new()
			ms.mesh = mesh_maestro
			ms.material_override = _mat(col[gi], 0.45)
			ms.scale = Vector3(1.45, 1.45, 1.45)
			ms.position = p3(DatiUp.POS_GUARNIGIONI[gi]) + Vector3(-1.2, 0, -0.9)
			pezzi.add_child(ms)
	# spezia bonus dei Creatori
	for c in S["bonus"]:
		var n: int = S["bonus"][c]
		for k in min(n, 6):
			_disco(p3(DatiUp.POS_BONUS[c]) + Vector3(0, k * 0.1, 0), Color(0.93, 0.42, 0.08), 0.24, 0.09)
		if n > 0:
			_scritta(p3(DatiUp.POS_BONUS[c], 0.02) + Vector3(0.62, 0, 0), "+%d" % n, Color(1, 0.85, 0.5))
	# Muro Scudo
	if S["muro"]:
		var mu := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1.1, 0.32, 0.42)
		mu.mesh = bm
		mu.material_override = _mat(Color(0.55, 0.45, 0.34), 0.95)
		mu.position = p3(DatiUp.POS_MURO, 0.16)
		mu.rotation_degrees = Vector3(0, 18, 0)
		pezzi.add_child(mu)
		for k in 3:
			var cr := MeshInstance3D.new()
			var pm := PrismMesh.new()
			pm.size = Vector3(0.34, 0.3, 0.4)
			cr.mesh = pm
			cr.material_override = _mat(Color(0.5, 0.41, 0.31), 0.95)
			cr.position = p3(DatiUp.POS_MURO, 0.47) + Vector3((k - 1) * 0.34, 0, (1 - k) * 0.11)
			cr.rotation_degrees = Vector3(0, 18, 0)
			pezzi.add_child(cr)
	# contratti scoperti della CHOAM
	for k in S["contratti_fila"].size():
		var q := MeshInstance3D.new()
		var pm := PlaneMesh.new()
		pm.size = Vector2(2.0, 1.27)
		q.mesh = pm
		var mt := StandardMaterial3D.new()
		mt.albedo_texture = UI.img("res://assets/img/up/%s.webp" % DatiUp.CONTRATTI[S["contratti_fila"][k]]["f"])
		mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mt.albedo_color = Color(0.92, 0.92, 0.92)
		q.material_override = mt
		q.position = p3(DatiUp.POS_CONTRATTI[k], 0.02)
		pezzi.add_child(q)
	# bandiere del controllo
	for c in S["controllo"]:
		var p: int = S["controllo"][c]
		if p != -1:
			_stendardo(p3(DatiUp.POS_BANDIERA[c]), col[p])
	# influenza, Punti Vittoria, guarnigioni, Uncini, truppe e vermi nel Conflitto, seggi
	for gi in G.size():
		var g: Dictionary = G[gi]
		var dx := (gi - (G.size() - 1) * 0.5) * 0.34
		for f in Dati.FAZIONI:
			var b: Array = DatiUp.POS_INFLUENZA[f]
			_cubo(p3([b[0], b[1] - DatiUp.DELTA_INFL[min(g["infl"][f], 6)]]) + Vector3(dx, 0, 0), col[gi], 0.24)
			if S["alleanze"][f] == gi:
				_disco(p3([b[0] + 0.03, b[1] - 0.205]), col[gi], 0.3, 0.08)
		_disco(p3([DatiUp.POS_PV0[0], DatiUp.POS_PV0[1] - min(g["pv"], 12) * DatiUp.PASSO_PV]) + Vector3(dx * 0.9, 0, 0), col[gi], 0.15, 0.2)
		var pg := p3(DatiUp.POS_GUARNIGIONI[gi])
		for k in g["guarn"]:
			_soldato(pg + Vector3((k % 4 - 1.5) * 0.4, 0, (int(k / 4) - 1) * 0.4), col[gi])
		if g["guarn"] > 0:
			_scritta(pg + Vector3(0, 0.02, 1.0), str(g["guarn"]), col[gi].lightened(0.45), 0.01)
		if g["uncini"]:
			var pu := p3(DatiUp.POS_UNCINI[gi])
			_disco(pu, Color(0.75, 0.6, 0.3), 0.3, 0.06)
			_disco(pu + Vector3(0, 0.06, 0), col[gi], 0.14, 0.05)
		var pc := p3(DatiUp.POS_CAMPO[gi])
		for k in g["conf"]:
			_soldato(pc + Vector3((k % 4 - 1.5) * 0.4, 0, (int(k / 4) - 0.5) * 0.4), col[gi].lightened(0.12))
		for k in g["vermi"]:
			_verme(pc + Vector3(-0.9 + k * 0.9, 0, 0.9), col[gi])
		if g["consiglio"]:
			_disco(p3(DatiUp.POS_CONSIGLIO[gi]), col[gi], 0.2, 0.14)
		# segnalino del Combattimento sulla sua pista
		var f: int = 0
		if int(g["conf"]) + int(g["vermi"]) > 0:
			f = int(g["conf"]) * 2 + int(g["vermi"]) * 3 + int(g["spade"])
		if f > 0:
			var r: int = (f - 1) % 20
			var pf := p3([DatiUp.POS_FORZA1[0] + (r % 10) * DatiUp.PASSO_FORZA, DatiUp.POS_FORZA1[1] + int(r / 10) * DatiUp.RIGA_FORZA])
			_disco(pf + Vector3(dx * 0.5, 0, 0), col[gi], 0.2, 0.12 if f <= 20 else 0.24)

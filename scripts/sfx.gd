extends Node
## Efeitos (gravações em assets/sons, montadas por art/sons.py) e música.
## Os arquivos já vêm com o volume nivelado: os dB daqui são só ajuste fino.

const DIR := "res://assets/sons/"
## tempo mínimo entre dois sons iguais, para multidão não virar chiado
const GAP := {"moeda": 0.055, "chute": 0.05, "grito": 0.16, "grito_f": 0.16, "ai": 0.12, "mola": 0.22, "bola": 0.09, "robo": 0.09,
	"bota": 0.12, "perna_robo": 0.12, "pezao": 0.14, "nuclear": 0.2, "vidrinho": 0.35, "papel": 0.5, "novo": 0.6, "ouro": 0.4, "elevador": 5.0, "negado": 0.2, "passar": 0.03, "wilhelm": 25.0}
const VOICES := 5        # gritos ao mesmo tempo

var tocados := {}        # quantas vezes cada som tocou (testes)
var _sounds := {}
var _last := {}
var _when := {}
var _pool: Array[AudioStreamPlayer] = []
var _pool3: Array[AudioStreamPlayer3D] = []
var _next := 0
var _next3 := 0
var _held := {}
var _mus: AudioStreamPlayer
var _track := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for f: String in ResourceLoader.list_directory(DIR):
		if f.ends_with(".ogg"):
			var id := f.get_basename()
			var st := load(DIR + f) as AudioStreamOggVorbis
			if id.begins_with("laco_"):
				st.loop = true
				_sounds[id] = st
			else:
				id = id.substr(0, id.rfind("_"))
				_sounds.get_or_add(id, []).append(st)
	# "Mundo" = sons do escritório, com um pouco de eco de sala; tudo termina num limitador
	if AudioServer.get_bus_index("Mundo") < 0:
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, "Mundo")
		AudioServer.set_bus_send(i, "Efeitos")
		var r := AudioEffectReverb.new()
		r.room_size = 0.35
		r.damping = 0.7
		r.wet = 0.09
		r.dry = 0.95
		r.hipass = 0.25
		AudioServer.add_bus_effect(i, r)
		var lim := AudioEffectHardLimiter.new()
		lim.ceiling_db = -1.0
		AudioServer.add_bus_effect(0, lim)
	for i in 16:
		var p := AudioStreamPlayer.new()
		p.bus = "Efeitos"
		add_child(p)
		_pool.append(p)
	for i in 20:
		var p := _new3()
		add_child(p)
		_pool3.append(p)


func _new3() -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.bus = "Mundo"
	p.unit_size = 7.0
	p.max_db = 0.0
	p.max_distance = 90.0
	p.panning_strength = 0.7
	p.attenuation_filter_cutoff_hz = 9000.0
	return p


## Escolhe uma variação diferente da última; null se ainda é cedo para repetir.
func _pick(id: String) -> AudioStream:
	var now := Time.get_ticks_msec() * 0.001
	if now - float(_when.get(id, -99.0)) < float(GAP.get(id, 0.0)):
		return null
	_when[id] = now
	tocados[id] = int(tocados.get(id, 0)) + 1
	var v: Array = _sounds[id]
	var i := randi() % v.size()
	if v.size() > 1 and i == int(_last.get(id, -1)):
		i = (i + 1) % v.size()
	_last[id] = i
	return v[i]


## Som "na cara": interface e tudo que é do próprio jogador.
func play(id: String, db := 0.0, pitch := 1.0) -> void:
	var st := _pick(id)
	if st == null:
		return
	var p := _pool[_next]
	_next = (_next + 1) % _pool.size()
	p.stream = st
	p.volume_db = db
	p.pitch_scale = pitch * randf_range(0.96, 1.04)
	p.play()


## Som que vem de um lugar da cena.
func at(id: String, pos: Vector3, db := 0.0, pitch := 1.0) -> void:
	var st := _pick(id)
	if st == null:
		return
	var p := _pool3[_next3]
	_next3 = (_next3 + 1) % _pool3.size()
	p.stream = st
	p.global_position = pos
	p.volume_db = db
	p.pitch_scale = pitch * randf_range(0.94, 1.06)
	p.play()


## Grito que vai junto com quem está voando e cai de tom enquanto some.
func scream(who: Node3D, woman := false, db := 0.0) -> void:
	if get_tree().get_nodes_in_group("gritos").size() >= VOICES:
		return
	var id := "grito"
	var pitch := randf_range(0.92, 1.12)
	if randf() < 0.012:
		id = "wilhelm"
	elif woman:
		if randf() < 0.5:
			id = "grito_f"
		else:
			pitch *= 1.28
	var st := _pick(id)
	if st == null:
		return
	var p := _new3()
	p.add_to_group("gritos")
	p.stream = st
	p.volume_db = db
	p.pitch_scale = pitch
	who.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
	p.create_tween().tween_property(p, "pitch_scale", pitch * 0.78, 1.8).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)


## Som contínuo preso a um objeto; quem chama controla volume e tom.
func loop_on(who: Node3D, id: String, pos := Vector3.ZERO) -> AudioStreamPlayer3D:
	var p := _new3()
	p.stream = _sounds["laco_" + id]
	p.position = pos
	p.volume_db = -60.0
	who.add_child(p)
	p.play(randf())
	return p


## Som contínuo enquanto for chamado a cada quadro; some sozinho quando param de chamar.
func hold(id: String, db := 0.0) -> void:
	if not _held.has(id):
		var p := AudioStreamPlayer.new()
		p.bus = "Efeitos"
		p.stream = _sounds["laco_" + id]
		p.volume_db = -60.0
		add_child(p)
		_held[id] = {"p": p, "v": 0.0, "db": db, "t": 0.0}
		tocados["laco_" + id] = 1
	_held[id].db = db
	_held[id].t = 0.12


func _process(delta: float) -> void:
	for id: String in _held:
		var h: Dictionary = _held[id]
		var p: AudioStreamPlayer = h.p
		h.t -= delta
		h.v = move_toward(h.v, 1.0 if h.t > 0.0 else 0.0, delta * 6.0)
		p.volume_db = linear_to_db(maxf(h.v, 0.001)) + h.db
		if h.v > 0.0 and not p.playing:
			p.play()
		elif h.v <= 0.0 and p.playing:
			p.stop()


func music(id: String, fade := 0.6) -> void:
	if id == _track:
		return
	_track = id
	if _mus:
		var old := _mus
		var tw := create_tween()
		tw.tween_property(old, "volume_db", -50.0, fade)
		tw.tween_callback(old.queue_free)
		_mus = null
	if id == "":
		return
	var st := load("res://assets/musica/%s.ogg" % id) as AudioStreamOggVorbis
	st.loop = true
	_mus = AudioStreamPlayer.new()
	_mus.stream = st
	_mus.bus = "Musica"
	_mus.volume_db = -12.0
	add_child(_mus)
	_mus.play()

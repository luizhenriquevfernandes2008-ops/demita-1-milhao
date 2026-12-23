class_name Viagem
extends Intro
## Promoção: o prédio inteiro decola com você dentro. Usa o mesmo motor da abertura.

const PARA_LUA := [["liga", 9.6], ["sobe", 5.6], ["nuvens", 4.0], ["espaco", 5.0], ["pousa", 6.4], ["bolo", 6.4]]
const PARA_GALAXIA := [["liga", 8.4], ["sobe", 4.6], ["espaco", 5.4], ["pousa", 6.8]]
var _rota: Array
var _destino := 1
var _fogo: Array[CPUParticles3D] = []
var _motor: Node3D
var _nuvens: Array[Node3D] = []
var _globo: MeshInstance3D
var _alvo: MeshInstance3D
var _riscos: CPUParticles3D


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_destino = Game.fase + 1
	_rota = PARA_LUA if _destino == 1 else PARA_GALAXIA
	shots = _rota.map(func(r: Array) -> float: return r[1])
	_cam = Camera3D.new()
	_cam.far = 2600
	add_child(_cam)
	_cam.make_current()
	_set = Node3D.new()
	add_child(_set)
	_boss = Rig.make("chefe")
	_vic = Rig.make("astro_a")
	for r: Rig in [_boss, _vic]:
		add_child(r)
	_cake = _obj("bolo", _set)
	_desk = _obj("mesa", _set)
	_desk.position = Vector3(1.15, 0, 9.0)
	_desk.rotation.y = PI
	_phone = _obj("telefone", _set)
	_phone.position = Vector3(0.73, 0.78, 8.72)
	_phone.rotation.y = PI + 0.25
	_hand = _obj("fone", _phone)
	for i in 6:
		_fogo.append(_chama(Vector3(-46.0 + i * 10.4, -57.0, -5.0)))
	_motor = _obj("motores", self)
	for i in 34:
		var c := _obj("nuvem", self)
		c.scale = Vector3.ONE * randf_range(1.2, 3.4)
		Build.tingir(c, Color(0.66, 0.7, 0.84), 0.0)
		for m: MeshInstance3D in c.find_children("*", "MeshInstance3D", true, false):
			for si in m.mesh.get_surface_count():
				(m.get_surface_override_material(si) as BaseMaterial3D).emission_enabled = false   # com volume e sombra
		c.position = Vector3(randf_range(-170, 130), randf_range(-190, 150), randf_range(-60, 190) if i % 4 else randf_range(-75, -45))
		_nuvens.append(c)
	_globo = _planeta(520.0, "terra" if _destino == 1 else "lua")
	_globo.rotation = Vector3(0.9, 0.6, 1.1)   # polos fora do quadro
	(_globo.mesh.surface_get_material(0) as ShaderMaterial if _globo.material_override == null else _globo.material_override as ShaderMaterial).set_shader_parameter("aro", 0.3)
	_alvo = _planeta(46.0, "lua" if _destino == 1 else "terra")
	_riscos = _estrelas()
	_build_ui()
	Sfx.music("", 0.3)


func _planeta(r: float, sh: String) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 128
	s.rings = 64
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/%s.gdshader" % sh)
	var n := Build.add_mesh(self, s, Vector3.ZERO, m)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n


## Riscos de luz passando: dão a sensação de velocidade no vácuo.
func _estrelas() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(0.25, 16, 0.25)
	b.material = Build.mat(Color("dff2ff") if _destino == 1 else Color("f0b8ff"), 0.9, 3.0)
	p.mesh = b
	p.amount = 170
	p.lifetime = 1.6
	p.preprocess = 1.6
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(190, 20, 130)
	p.direction = Vector3.DOWN
	p.spread = 0.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 170.0
	p.initial_velocity_max = 260.0
	p.position = Vector3(-20, 170, 30)
	add_child(p)
	return p


func _chama(pos: Vector3) -> CPUParticles3D:
	var f := CPUParticles3D.new()
	var s := SphereMesh.new()
	s.radius = 3.4
	s.height = 6.8
	s.radial_segments = 10
	s.rings = 5
	var m := Build.mat(Color.WHITE, 0.9, 1.2)
	m.vertex_color_use_as_albedo = true
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	s.material = m
	f.mesh = s
	f.amount = 34
	f.lifetime = 1.3
	f.direction = Vector3.DOWN
	f.spread = 13.0
	f.gravity = Vector3.ZERO
	f.initial_velocity_min = 24.0
	f.initial_velocity_max = 44.0
	f.scale_amount_curve = Machine._fade()
	var g := Gradient.new()
	g.colors = PackedColorArray([Color("fff6c9"), Color("ffb52e"), Color("ff5a2e"), Color("5b5f70")])
	g.offsets = PackedFloat32Array([0.0, 0.25, 0.6, 1.0])
	f.color_ramp = g
	f.position = pos
	f.emitting = false
	add_child(f)
	return f


func _fim() -> void:
	if Game.fase < _destino:   # pulou antes de chegar
		Game.promote()
	main.viagem_done()


func _enter(n: int) -> void:
	var q: String = _rota[n][0]
	_set.visible = q in ["liga", "bolo"]
	_desk.visible = q == "liga"
	_phone.visible = q == "liga"
	_boss.visible = q in ["liga", "bolo"]
	_vic.visible = q == "bolo"
	_cake.visible = q == "bolo"
	_cam.fov = 45
	_cam.h_offset = 0.0
	_cam.v_offset = 0.0
	main.cinema(q in ["sobe", "nuvens", "espaco", "pousa"])
	_motor.visible = q in ["sobe", "nuvens", "espaco"]
	for c in _nuvens:
		c.visible = q == "nuvens"
	_globo.visible = q == "espaco"
	_alvo.visible = q == "espaco"
	_riscos.visible = q == "espaco"
	main.fora.visible = not q in ["nuvens", "espaco"]
	for f in _fogo:
		f.emitting = q in ["sobe", "nuvens", "espaco", "pousa"]
	if q == "sobe" and _destino == 2:
		main.sem_filial()
	if q in ["nuvens", "espaco"]:
		main.ceu(maxi(1, Game.fase))
		main.cinema(true)
		_flash.color.a = 1.0
	if q == "pousa":
		main.fora_extra = -230.0
		if Game.fase < _destino:
			Game.promote()
		main._refresh()
		main.sem_filial()
		main.ceu(_destino)
		main.cinema(true)
		_flash.color.a = 1.0
	elif q == "bolo":
		main.fora_extra = 0.0


func _play_shot(n: int, u: float) -> void:
	call("_v_" + String(_rota[n][0]), u)


func _v_liga(u: float) -> void:
	_pose_boss(u)
	if _once("ring", true):
		Sfx.play("telefone", -2.0)
	var atende := _e((u - 0.7) / 0.4)
	_boss.turn("armR", -0.75 * atende, 0.0, -0.35 * atende)
	_boss.turn("foreR", -1.95 * atende, 0.0, 0.25 * atende)
	if atende < 0.6:
		_hand.position = Vector3(0, 0.135 + absf(sin(u * 40.0)) * 0.018, 0.02)
		_hand.rotation = Vector3.ZERO
	else:
		_hand.global_position = Vector3(0.37, 1.41, 9.8)
		_hand.global_rotation = Vector3(0.0, PI / 2, PI / 2)
	_look(Vector3(-0.55, 1.5, 7.0).lerp(Vector3(-0.08, 1.52, 8.55), _e(u / 9.0)), Vector3(0.05, 1.42, 9.9))
	_cam.fov = 40
	var falas := [[0.9, "CONSELHO", "Um milhão de demitidos. Você foi promovido.", 1], [3.6, "CHEFE", "Promovido pra onde, senhor?", 0], [5.6, "CONSELHO", "Filial da Lua. Pode levar o prédio.", 1], [8.0, "CHEFE", "...o prédio?", 0]] if _destino == 1 else [
		[0.9, "CONSELHO", "Acabou a Lua. Falta o resto da galáxia.", 1], [3.6, "CHEFE", "Vou precisar de mais café.", 0], [5.6, "CONSELHO", "Segura firme.", 1]]
	for f: Array in falas:
		if u >= f[0] and (f == falas[-1] or u < falas[falas.find(f) + 1][0]):
			_talk(f[1], f[2], f[3])


func _treme(k: float) -> void:
	_cam.h_offset = randf_range(-1, 1) * k
	_cam.v_offset = randf_range(-1, 1) * k


## Quem "sobe" é o prédio: na verdade o mundo lá fora desce.
func _v_sobe(u: float) -> void:
	if _once("bum", true):
		Sfx.play("decolagem", 1.0)
	var k := maxf(0.0, u - 1.0)
	main.fora_extra = -5.5 * k * k
	var cx := -20.0
	_look(Vector3(cx + 92, 24, -88).lerp(Vector3(cx + 74, 6, -92), _e(u / 5.0)), Vector3(cx, lerpf(16.0, -4.0, _e(u / 5.0)), -4))
	_cam.fov = 76
	_treme(0.45 * _e(u))
	for i in 5:   # poeira na base
		if _once("po%d" % i, u > 0.5 + i * 0.4):
			for j in 5:
				main.fumaca(Vector3(-50.0 + j * 15.0, -42.0 + main.fora_extra + 22.0 * float(Game.fase == 0), -20.0 - i * 4.0), Color("cfc3b2") if Game.fase == 0 else Color("a9acb8"), 6, 20.0)
	if u > 0.8:
		_talk("", "E assim a Tchau S.A. decolou." if _destino == 1 else "A Lua ficou pequena.")
	if _once("branco", u > shots[_shot] - 0.15):
		_flash.color.a = 1.0


func _dia(v: float) -> void:
	(main._noite.sky_material as ShaderMaterial).set_shader_parameter("dia", v)


## Atravessa as nuvens enquanto o céu escurece.
func _v_nuvens(u: float) -> void:
	_dia(1.0 - _e((u - 0.8) / 3.0))
	for c in _nuvens:
		c.position.y -= get_process_delta_time() * (60.0 + 25.0 * u)
		if c.position.y < -190.0 and u < 2.0:
			c.position.y += 340.0
	_look(Vector3(90, -50, -150).lerp(Vector3(108, -22, -132), _e(u / 4.0)), Vector3(-20, -8, 0))
	_cam.fov = 68
	_treme(0.3 * (1.0 - _e(u / 4.0)))


## No vácuo, com a Terra (ou a Lua) ficando para trás.
func _v_espaco(u: float) -> void:
	_dia(0.0)
	if _once("som", true):
		Sfx.play("foguete", -4.0, 0.7)
	_globo.position = Vector3(-60, -640.0 - u * 26.0, 330.0)
	_globo.rotation.x = 0.9 + u * 0.02
	_alvo.position = Vector3(-385, 118.0 - u * 3.0, 112.0)
	_alvo.scale = Vector3.ONE * (1.0 + u * 0.09)
	_look(Vector3(106, 14, -142).lerp(Vector3(84, 28, -152), _e(u / 5.0)), Vector3(-44, -8, 20))
	_cam.fov = 62
	if u > 0.5:
		_talk("", "Três dias de viagem. Sem hora extra." if _destino == 1 else "Próxima parada: o centro da galáxia.")
	if _once("branco", u > shots[_shot] - 0.15):
		_flash.color.a = 1.0


func _v_pousa(u: float) -> void:
	if _once("bum", true):
		Sfx.play("decolagem", -4.0, 0.8)
		Sfx.music("elevador")
	var k := 1.0 - pow(1.0 - clampf(u / 4.0, 0.0, 1.0), 3.0)
	main.fora_extra = -230.0 * (1.0 - k)
	if _destino == 1:
		_look(Vector3(96, -26, -104).lerp(Vector3(66, -20, -112), _e(u / 6.4)), Vector3(-30, -8, 0))
		_cam.fov = 60
	else:
		_look(Vector3(92, -34, -150).lerp(Vector3(26, 18, -164), _e(u / 6.8)), Vector3(-30, 2, 0))
		_cam.fov = 60
	_treme(0.25 * (1.0 - k))
	for f in _fogo:
		f.emitting = u < 3.2 and _destino == 1
	if _once("chao", u > 3.5):
		Sfx.play("totem", 0.0, 0.6)
		if _destino == 1:
			for j in 9:
				main.fumaca(Vector3(-76.0 + j * 13.0, -41.0, -26.0), Color("b9bcc8"), 9, 15.0)
	if u > 0.6:
		_talk("", "Filial da Lua. Meta: 1 bilhão." if _destino == 1 else "Centro da Galáxia. Meta: 1 trilhão.")


## A mesma piada da abertura, agora com gravidade baixa.
func _v_bolo(u: float) -> void:
	var kick := 3.7
	_vic.position = Vector3(0, absf(sin(u * 3.0)) * 0.08, -12.3)
	_vic.rotation = Vector3.ZERO
	_vic.walk(0.0, 0.0)
	_vic.turn("armL", -0.85, 0.0, -0.75)
	_vic.turn("armR", -0.85, 0.0, 0.75)
	_vic.turn("foreL", -0.75, 0.0, -0.1)
	_vic.turn("foreR", -0.75, 0.0, 0.1)
	_cake.position = _vic.position + Vector3(0, 0.86, 0.44)
	_cake.rotation = Vector3.ZERO
	var w := clampf(u / 2.6, 0.0, 1.0)
	_boss.position = Vector3(0.05, 0, lerpf(-7.5, -11.15, w))
	_boss.rotation.y = PI
	_boss.walk(u * 8.0, 1.0 if w < 1.0 else 0.0)
	_look(Vector3(4.2, 1.35, -9.3).lerp(Vector3(3.0, 1.0, -9.9), _e(u / 5.0)), Vector3(-0.4, 1.35, -12.4))
	_cam.fov = 48
	if u < 2.9:
		_talk("CLÉBER", "Chefe! Eu vim de foguete te trazer um bo...", 3)
	else:
		_talk("", "")
		var back := _e((u - 2.9) / 0.6)
		var hit := _e((u - kick + 0.14) / 0.14)
		_boss.turn("legR", 0.85 * back - 2.35 * hit)
		_boss.turn("shinR", 1.1 * back * (1.0 - hit))
		_boss.turn("spine", 0.18 * back - 0.5 * hit)
	if u >= kick:
		if _once("hit", true):
			Sfx.play("chute_forte")
			Sfx.scream(_vic, false, 2.0)
			main.puff(Vector3(0, 0.9, -11.9), Ui.YELLOW, 14, 0.08)
			_flash.color.a = 0.6
		var f := u - kick
		_vic.position = Vector3(-0.35 * f, 0.4 + 1.05 * f, -12.3 - 3.2 * f)
		_vic.rotation = Vector3(-1.1 * f, 0, 0.35 * f)
		_vic.flail(u * 9.0)
		_cake.position = Vector3(0.5 * f, 1.3 + 0.7 * f, -11.8 - 1.8 * f)
		_cake.rotation = Vector3(1.6 * f, 0.4 * f, 0.9 * f)

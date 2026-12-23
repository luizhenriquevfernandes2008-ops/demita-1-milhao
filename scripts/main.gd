extends Node3D
## Monta o escritório, contrata gente e controla as máquinas.

const MAX_EMPLOYEES := 70
const STREET_Y := -45.0

var player: Player
var hud: Hud
var _hire := 0.0
var _glove_t := 2.0
var _belt: Node3D
var _belt_hum: AudioStreamPlayer3D
var _stripes: Array[Node3D] = []
var _glove: Node3D
var _tower: Node3D
var _tower_sign: Label3D
var _rain: CPUParticles3D
var _wings := {}      # ala -> Node3D
var _walls := {}      # divisória -> [Node3D, quebrada?]
var _machine := {}    # upgrade -> Machine
var _final: Station
var _env: Environment
var state := "menu"     # menu, intro, jogo
var menu: Menu
var intro: Intro
var _menu_cam: Camera3D
var _fade: ColorRect
var _flyer := 0.0
var _facades := {}
var _rug: Node3D
var _paper_t := 0.0
var fora: Node3D        # tudo que fica do lado de fora: desce quando o prédio cresce ou decola
var fora_extra := 0.0   # deslocamento da decolagem
var pilha: Pilha
var _terra: Node3D
var _lua: Lua
var _city: City
var _bag: StaticBody3D
var _sede: Node3D
var _sun: DirectionalLight3D
var _dia: Sky
var _noite: Sky
var _fase_montada := -1
var _nivel_montado := -1
var _fora_y := 0.0
var _luxo := {}         # nível -> nós que só aparecem a partir dele
var _luzes: Array[OmniLight3D] = []
var _tiers := {}
var viagem: Intro
var cenas := true       # os testes desligam a cena de reforma
var _sede_id := ""


func _ready() -> void:
	Rede.main = self
	_environment()
	fora = Node3D.new()
	add_child(fora)
	_office()
	_rua()
	_machines()
	player = Player.new()
	add_child(player)
	hud = Hud.new()
	hud.player = player
	add_child(hud)
	Game.bought.connect(func(_id: String) -> void: _refresh())
	Game.won.connect(func() -> void:
		hud.toast("META BATIDA! O botão do conselho caiu do lado do elevador", "final")
		Sfx.play("novo")
		_refresh())
	Game.ending.connect(_on_won)
	Game.nivel_up.connect(_subiu)
	Game.fired.connect(func(_p: float, _c: float) -> void: _papers())
	add_to_group("mundo")
	menu = Menu.new()
	menu.main = self
	add_child(menu)
	var fl := CanvasLayer.new()
	fl.layer = 9
	fl.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(fl)
	_fade = ColorRect.new()
	_fade.color = Ui.NAVY
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fl.add_child(_fade)
	_menu_cam = Camera3D.new()
	_menu_cam.fov = 52
	_menu_cam.far = 700
	var foco := CameraAttributesPractical.new()   # desfoca os prédios lá atrás no menu
	foco.dof_blur_far_enabled = true
	foco.dof_blur_far_distance = 34.0
	foco.dof_blur_far_transition = 30.0
	foco.dof_blur_amount = 0.07
	_menu_cam.attributes = foco
	add_child(_menu_cam)
	_refresh()
	crowd()
	qualidade()
	cenas = not Game.skip_menu
	if Game.skip_menu:
		start_play()
		_fade.color.a = 0.0
	elif not Config.viu_abertura:
		start_intro()
	else:
		to_menu()


func crowd() -> void:
	if Game.espelho:
		return
	for i in 6:
		_spawn(Vector3(randf_range(-5, 5), 0.9, randf_range(-10, 1)), 0)


## Chamado pelas opções.
func qualidade() -> void:
	_env.ssao_enabled = Config.qualidade > 0
	_env.glow_enabled = Config.qualidade > 0
	_env.ssr_enabled = Config.qualidade > 1
	_env.ssil_enabled = Config.qualidade > 1
	Build.detalhar(Config.qualidade > 1)


func fade_in(t := 0.5) -> void:
	_fade.color.a = 1.0
	var tw := _fade.create_tween()
	tw.tween_property(_fade, "color:a", 0.0, t)


func start_play() -> void:
	get_tree().paused = false
	menu.close()
	state = "jogo"
	Game.playing = true
	player.frozen = false
	player.cam.make_current()
	hud.show_play(true)
	Sfx.music("expediente")
	fade_in()
	for e: Employee in get_tree().get_nodes_in_group("employees"):
		if e.prop:
			e.queue_free()
	if not Game.skip_menu:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _away(s: String) -> void:
	get_tree().paused = false
	menu.close()
	state = s
	Game.save_game()
	Game.playing = false
	player.frozen = true
	hud.show_play(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	fade_in(0.7)


func to_menu() -> void:
	if Rede.ativo:
		Rede.sair()
	_away("menu")
	_menu_cam.make_current()
	Sfx.music("elevador")
	menu.title()


func start_intro() -> void:
	_away("intro")
	menu.close()
	get_tree().call_group("employees", "queue_free")
	intro = Intro.new()
	intro.main = self
	add_child(intro)


func intro_done() -> void:
	intro = null
	Config.viu_abertura = true
	Config.salvar()
	crowd()
	to_menu()


func pause() -> void:
	if state != "jogo":
		return
	Game.save_game()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if Rede.ativo:   # no coop o jogo não para para os outros
		player.frozen = true
	else:
		get_tree().paused = true
	menu.pause()


func unpause() -> void:
	menu.close()
	player.frozen = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


# ---- coop

## Volta a mostrar a empresa do próprio jogador depois de sair da sala de outro.
func recarregar() -> void:
	get_tree().call_group("employees", "queue_free")
	bonecos.clear()
	_nivel_montado = -1
	_refresh()
	player.position = Player.START
	crowd()


func entrar_coop() -> void:
	get_tree().call_group("employees", "queue_free")
	bonecos.clear()
	_nivel_montado = -1
	_refresh()
	player.position = Player.START + Vector3(randf_range(-2, 2), 0, randf_range(-1, 1))
	start_play()
	hud.toast("Você entrou na empresa de " + String(Rede.jogadores.get(1, ["um amigo"])[0]), "m_amigos")


func caiu(motivo: String) -> void:
	if viagem:
		viagem.queue_free()
		viagem = null
		fora_extra = 0.0
		fora.visible = true
		cinema(false)
		ceu(Game.fase)
	if player.ejected:
		player.come_back()
	hud.fechar_fim()
	to_menu()
	menu.recado(motivo)


var bonecos := {}

func espelhar_gente(d: Dictionary) -> void:
	for id: int in bonecos.keys():
		if not is_instance_valid(bonecos[id]):
			bonecos.erase(id)
		elif not d.has(id):
			(bonecos[id] as Node).queue_free()
			bonecos.erase(id)
	for id: int in d:
		if not bonecos.has(id):
			var e := Employee.new()
			e.boneco = true
			e.nid = id
			e.quem = d[id][1]
			e.gold = d[id][0] & 4
			e.position = d[id][2]
			e.wing = clampi(roundi(-e.position.x / 20.2), 0, Game.wings() - 1)
			e.add_to_group("employees")
			e.add_to_group("kickable")
			add_child(e)
			bonecos[id] = e
		(bonecos[id] as Employee).seguir(d[id])


## Chute dado de um ponto: vale para o jogador daqui e para os amigos. Devolve quantos acertou.
func golpe(pos: Vector3, fwd: Vector3) -> int:
	var hits := 0
	for n: Node in get_tree().get_nodes_in_group("kickable"):
		var b := n as RigidBody3D
		var d := b.global_position - pos
		d.y = 0.0
		if d.length() > Game.kick_range() or (d.length() > 0.7 and d.normalized().dot(fwd) < Game.kick_cone()):
			continue
		var v := (fwd + d.normalized() * 0.15).normalized() * Game.kick_speed() * randf_range(0.9, 1.1)
		v.y = 3.0 + Game.lv("kick") * 0.15
		if b is Employee:
			if b.counted or b.held or (b.boneco and b.flying):
				continue
			b.rastro = true
			b.launch(v, Game.kick_mult())
			if hits < 3:
				impact(b.global_position + Vector3(0, 0.1, 0), hits == 0)
			hits += 1
		else:
			b.linear_velocity = v
			b.angular_velocity = Vector3(randf(), randf(), randf()) * 8.0
	return hits


func sopro(pos: Vector3, fwd: Vector3, delta: float) -> void:
	for e: Employee in get_tree().get_nodes_in_group("employees"):
		var d := e.global_position - pos
		d.y = 0.0
		if d.length() < Game.blower_range() and d.normalized().dot(fwd) > 0.86:
			e.blow((fwd + Vector3(0, 0.1, 0)) * (20.0 + 4.0 * Game.lv("blower")), delta)


# ---- efeitos

## Partículas com um desenho da interface (estrela, moeda) sempre de frente para a câmera.
func figurinhas(pos: Vector3, icone: String, qtd: int, tam: float, forca := 5.0, vida := 0.8) -> void:
	var m := StandardMaterial3D.new()
	m.albedo_texture = Ui.tex(icone)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	var q := QuadMesh.new()
	q.size = Vector2.ONE * tam
	q.material = m
	var p := CPUParticles3D.new()
	p.mesh = q
	p.amount = qtd
	p.one_shot = true
	p.explosiveness = 0.95
	p.lifetime = vida
	p.direction = Vector3.UP
	p.spread = 75.0
	p.gravity = Vector3(0, -9.0, 0)
	p.initial_velocity_min = forca * 0.5
	p.initial_velocity_max = forca
	p.angle_min = -40.0
	p.angle_max = 40.0
	p.angular_velocity_min = -260.0
	p.angular_velocity_max = 260.0
	p.scale_amount_min = 0.6
	p.scale_amount_curve = _murcha()
	p.position = pos
	add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


static func _murcha() -> Curve:
	var c := Curve.new()
	c.add_point(Vector2(0, 0.3))
	c.add_point(Vector2(0.15, 1.0))
	c.add_point(Vector2(0.7, 0.9))
	c.add_point(Vector2(1, 0))
	return c


## Anel de choque que abre e some.
func anel(pos: Vector3, cor: Color, tam: float, deitado := false) -> void:
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 2.0
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/anel.gdshader")
	m.set_shader_parameter("cor", cor)
	var n := Build.add_mesh(self, q, pos, m)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if deitado:
		n.rotation.x = -PI / 2
	else:
		n.look_at_from_position(pos, player.cam.global_position, Vector3.UP, true)
	n.scale = Vector3.ONE * tam
	var tw := n.create_tween()
	tw.tween_method(func(k: float) -> void: m.set_shader_parameter("k", k), 0.0, 1.0, 0.32)
	tw.tween_callback(n.queue_free)


## Compra feita no totem.
func comemorar(s: Station) -> void:
	var at := s.global_position + s.global_basis.z * 0.5
	anel(at + Vector3(0, 0.05, 0), Ui.YELLOW, 1.8, true)
	figurinhas(at + Vector3(0, 1.3, 0), "m_estrela", 9, 0.24, 4.5)
	figurinhas(at + Vector3(0, 1.1, 0), "moeda", 7, 0.2, 5.5)


func wipe() -> void:
	Game.companies = 0
	Game.reset()
	_nivel_montado = -1
	Game.save_game()
	get_tree().call_group("employees", "queue_free")
	_refresh()
	crowd()


func quit() -> void:
	Rede.sair()
	Game.save_game()
	get_tree().quit()


const POWS := ["PLAFT!", "TCHAU!", "VAZA!", "POU!", "FUI!", "RUA!"]


## Impacto do chute: poeira, estrelas e, às vezes, uma onomatopeia.
func impact(pos: Vector3, word: bool) -> void:
	puff(pos, Color("fff3dc"), 8, 0.13)
	puff(pos, Ui.YELLOW, 6, 0.08)
	anel(pos, Color("fff3c4"), 1.1)
	figurinhas(pos, "m_estrela", 5, 0.26, 5.0, 0.6)
	if not word or randf() < 0.45:
		return
	# quadrinho: explosão colorida, palavra torta com sombra de tinta, tudo virado para a câmera
	var cor: Array = [["ffd23f", "e8322e"], ["ff5a4a", "fff3c4"], ["35c9e8", "ffe14d"], ["ff7ac0", "fff3c4"], ["8fe04a", "ffffff"]].pick_random()
	var n := Node3D.new()
	add_child(n)
	var at := pos + Vector3(randf_range(-0.6, 0.6), 0.75, 0)
	n.look_at_from_position(at, player.cam.global_position, Vector3.UP, true)
	n.rotate_object_local(Vector3.BACK, randf_range(-0.22, 0.22))
	var palavra: String = POWS.pick_random()
	var larg := Ui.black.get_string_size(palavra, HORIZONTAL_ALIGNMENT_LEFT, -1, 121).x * 0.004
	var e := Sprite3D.new()
	e.texture = load("res://assets/ui/estouro.png")
	e.modulate = Color(cor[0])
	e.pixel_size = 0.0046
	e.scale = Vector3(maxf(0.8, larg / 1.15), 1.0, 1.0)
	e.no_depth_test = true
	e.render_priority = 1
	n.add_child(e)
	for k in 2:
		var l := Build.text(n, palavra, Vector3(0.028, -0.034, 0) * (1 - k), 110, Color(cor[1]) if k else Ui.NAVY)
		l.outline_size = 26
		l.no_depth_test = true
		l.outline_render_priority = 2 + k * 2
		l.render_priority = 3 + k * 2
	n.scale = Vector3.ONE * 0.15
	var tw := n.create_tween()
	tw.tween_property(n, "scale", Vector3.ONE * randf_range(0.85, 1.05), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.24)
	tw.tween_property(n, "scale", Vector3(1.25, 0.02, 1.0), 0.1).set_ease(Tween.EASE_IN)
	tw.tween_callback(n.queue_free)


## Papelada voando pela janela quando alguém sai.
func _papers() -> void:
	if _paper_t > 0.0:
		return
	Sfx.play("papel", -3.0)
	_paper_t = 0.35
	var p := CPUParticles3D.new()
	var m := BoxMesh.new()
	m.size = Vector3(0.21, 0.005, 0.3)
	m.material = Build.mat(Color("fffdf4"), 0.9, 0.15)
	p.mesh = m
	p.amount = 9
	p.one_shot = true
	p.explosiveness = 0.9
	p.lifetime = 2.6
	p.direction = Vector3(0, 0.5, -1)
	p.spread = 40.0
	p.gravity = Vector3(0, -1.6, 0)
	p.damping_min = 1.0
	p.damping_max = 3.0
	p.initial_velocity_min = 4.0
	p.initial_velocity_max = 9.0
	p.angular_velocity_min = -260.0
	p.angular_velocity_max = 260.0
	p.particle_flag_rotate_y = true
	p.position = Vector3(clampf(player.position.x, wing_x(Game.wings() - 1) - 8.0, 8.0) + randf_range(-3, 3), 1.8, -14.6)
	add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


func _environment() -> void:
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color("1f62c4")
	sm.sky_horizon_color = Color("a9d3f2")
	sm.sky_curve = 0.22
	sm.ground_horizon_color = Color("cfeaff")
	sm.ground_bottom_color = Color("8fb4d8")
	sm.sun_angle_max = 12.0
	var env := Environment.new()
	_env = env
	env.sky = Sky.new()
	_dia = env.sky
	env.sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("aab4ea")
	env.ambient_light_energy = 0.3
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 3.2
	env.tonemap_exposure = 0.9
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.22
	env.adjustment_contrast = 1.16
	env.ssao_enabled = true
	env.ssao_intensity = 3.6
	env.ssao_radius = 1.8
	env.ssao_light_affect = 0.25
	env.fog_enabled = true
	env.fog_light_color = Color("c6e2fb")
	env.fog_density = 0.0011
	env.glow_intensity = 0.55
	env.glow_bloom = 0.06
	env.glow_hdr_threshold = 1.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, 150, 0)
	sun.light_color = Color("ffd08a")
	sun.light_energy = 1.75
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 45.0
	add_child(sun)
	_sun = sun
	for z: float in [-9.0, 0.0, 9.0]:
		var o := OmniLight3D.new()
		o.position = Vector3(0, 2.9, z)
		o.omni_range = 12.0
		o.omni_attenuation = 1.35
		o.light_energy = 0.9
		o.light_color = Color("ffe9c9")
		add_child(o)
		_luzes.append(o)


func _put(id: String, pos: Vector3, deg := 0.0, parent: Node = self) -> Node3D:
	var n := (load("res://assets/modelos/%s.glb" % id) as PackedScene).instantiate() as Node3D
	n.name = id
	n.position = pos
	n.rotation_degrees.y = deg
	Build.lustrar(n)
	parent.add_child(n)
	return n


func _wall(size: Vector3, pos: Vector3, layer := 1, parent: Node = self) -> void:
	Build.solid(parent, size, pos, null, layer)


func wing_x(w: int) -> float:
	return Game.WING_X[w]


## Casca de uma ala: piso, teto, janelas, elevador e luzes.
func _shell(w: int) -> Node3D:
	var fim := w == (3 if Game.fase > 0 else 2)
	var n := Node3D.new()
	n.position.x = wing_x(w)
	add_child(n)
	n.set_meta("tipo", 0 if w == 0 else (2 if fim else 1))
	_piso(n)
	_wall(Vector3(20.4, 0.6, 28.4), Vector3(0, -0.3, 0), 1, n)
	_wall(Vector3(20.4, 0.6, 28.4), Vector3(0, 5.0, 0), 1, n)
	_wall(Vector3(20.4, 6, 1), Vector3(0, 2.3, 14.5), 1, n)
	if w == 0 or fim:
		_wall(Vector3(1, 6, 29), Vector3(10.5 if w == 0 else -10.5, 2.3, 0), 1, n)
	for x: float in [-9.75, -3.18, 3.18, 9.75]:
		_wall(Vector3(0.5, 5, 0.5), Vector3(x, 2.3, -14), 1, n)
	_wall(Vector3(20.4, 1.2, 0.5), Vector3(0, 4.3, -14), 1, n)
	_wall(Vector3(20.4, 6, 0.4), Vector3(0, 3, -13.9), 8, n)   # só o jogador bate aqui
	for x: float in [-6.35, 0.0, 6.35]:
		_put("janela", Vector3(x, 0, -14), 0.0, n)
	_put("elevador", Vector3(0, 0, 13.95), 180, n)
	var sign_ := Build.text(n, "NOVOS TALENTOS", Vector3(0, 3.2, 13.8), 64, Color("ffd166"))
	sign_.rotation.y = PI
	if w == 0:
		_put("neon_saida", Vector3(0, 4.18, -13.68), 0.0, n)
	else:
		Build.text(n, (Game.WING_NAMES[w] as String).to_upper(), Vector3(0, 4.25, -13.7), 110, Color("ff5a5f"))
	_enfeitar(w, n)
	for x: float in [-6.35, 0.0, 6.35]:
		_beam(n, x)
	for i in 5:
		for x: float in [-5.0, 5.0]:
			_put("luminaria", Vector3(x, 4.68, -11.0 + i * 5.0), 0.0, n)
	if w > 0:
		for z: float in [-7.0, 6.0]:
			var o := OmniLight3D.new()
			o.position = Vector3(0, 2.9, z)
			o.omni_range = 13.0
			o.omni_attenuation = 1.35
			o.light_energy = 0.75
			o.light_color = Color("ffe9c9") if w == 1 else Color("d5ecff")
			n.add_child(o)
		# decoração encostada nas paredes, fora do caminho das máquinas
		var deco := [["planta", -9.0, 12.6], ["planta", 9.0, 12.6], ["copiadora", 9.0, -9.0], ["copiadora", 9.0, -7.6], ["bebedouro", 9.2, 6.0], ["lixeira", 9.2, 7.2],
			["arquivo", -9.2, -12.0], ["arquivo", -9.2, -11.4], ["mesa", -9.0, 7.5], ["mesa", -9.0, 10.0], ["planta", 3.4, -13.0], ["planta", -3.4, -13.0]] if w == 1 else [
			["mesa", -9.0, 9.5], ["mesa", -9.0, 6.0], ["mesa", -9.0, -6.0], ["mesa", -9.0, -9.5], ["planta", -9.0, 12.4], ["arquivo", 9.2, 9.0], ["arquivo", 9.2, 8.4], ["bebedouro", 9.2, 6.0],
			["planta", 9.0, -12.6], ["copiadora", 9.0, -8.0], ["planta", 3.4, -13.0], ["planta", -3.4, -13.0]]
		deco = deco.filter(func(d: Array) -> bool: return d[2] < 4.0 or d[2] > 12.0 or absf(d[1]) < 8.0)   # lugar dos totens pequenos
		for d: Array in deco:
			_put(d[0], Vector3(d[1], 0, d[2]), 90.0 if d[1] < -5.0 else (-90.0 if d[1] > 5.0 else 0.0), n)
			_wall(Vector3(0.8, 1.2, 1.7 if d[0] == "mesa" else 0.7), Vector3(d[1], 0.6, d[2]), 1, n)
		var k := 0
		for id: String in Game.UPGRADES:
			if int(Game.UPGRADES[id].ala) == w and not Game.is_mini(id):
				var x := (2.9 + (k / 2) * 1.85) * (1.0 if k % 2 else -1.0)
				_station(id, Vector3(x, 0, 13.55), PI, n)
				k += 1
		k = 0
		for id: String in Game.UPGRADES:
			if int(Game.UPGRADES[id].ala) == w and Game.is_mini(id):
				var side := -1.0 if k % 2 else 1.0
				_station(id, Vector3(9.45 * side, 0, 4.9 + (k / 2) * 1.75), -PI / 2 * side, n)
				k += 1
	return n


## Móveis novos. Na sala principal aparecem conforme a empresa sobe de nível.
func _enfeitar(w: int, n: Node3D) -> void:
	var itens := []   # [modelo, x, y, z, giro, nível, colisão x, colisão z]
	if w == 0:
		itens = [["extintor", 1.95, 0.95, 13.85, 180, 0, 0, 0], ["ar_cond", -9.78, 4.2, -7.6, 90, 1, 0, 0], ["ar_cond", -9.78, 4.2, 6.4, 90, 1, 0, 0], ["tv0", -5.2, 4.7, -4.0, 0, 1, 0, 0], ["tv1", 5.2, 4.7, -4.0, 0, 2, 0, 0],
			["maq_vendas", 5.35, 0, 13.45, 180, 2, 1.1, 0.8], ["estacao_cafe", 7.2, 0, 13.55, 180, 2, 1.6, 0.7], ["bandeirinhas", 0, 4.62, -6.5, 0, 2, 0, 0], ["bandeirinhas", 0, 4.62, 6.0, 0, 2, 0, 0], ["puff", -5.4, 0, 9.4, 200, 3, 0, 0], ["puff_b", -4.3, 0, 8.7, 160, 3, 0, 0]]
	else:
		itens = [["tv1", -5.6, 4.7, -5.0, 0, 0, 0, 0], ["tv0", 5.6, 4.7, -5.0, 0, 0, 0, 0], ["bandeirinhas", 0, 4.62, 9.5, 0, 0, 0, 0]]
		if w == 1:
			itens += [["estante", -9.65, 0, -9.4, 90, 0, 0.5, 1.3], ["fliperama", -9.3, 0, -7.2, 90, 0, 0.9, 0.8], ["maq_vendas", 9.3, 0, -11.2, -90, 0, 0.8, 1.1], ["quadro_branco", 9.3, 0, -5.8, -90, 0, 0.6, 1.9]]
		else:
			itens += [["aquario", 9.4, 0, -10.5, -90, 0, 0.7, 1.8], ["monstera", -9.1, 0, -12.4, 30, 0, 0.6, 0.6], ["monstera", 9.1, 0, -6.4, 80, 0, 0.6, 0.6], ["puff", -6.6, 0, -12.6, 160, 0, 0, 0], ["puff_b", -5.4, 0, -12.9, 190, 0, 0, 0]]
	for i: Array in itens:
		var d := Node3D.new()
		n.add_child(d)
		_put(i[0], Vector3(i[1], i[2], i[3]), i[4], d)
		if i[6] > 0:
			_wall(Vector3(i[6], 1.9, i[7]), Vector3(i[1], 0.95, i[3]), 1, d)
		if i[5] > 0:
			_luxo.get_or_add(i[5], []).append(d)
	# poeirinha dourada na luz das janelas
	var p := CPUParticles3D.new()
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 0.022
	var m := Build.mat(Color("ffe9b8"), 1.0, 1.4)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	q.material = m
	p.mesh = q
	p.amount = 50
	p.lifetime = 9.0
	p.preprocess = 9.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(9, 1.9, 6)
	p.position = Vector3(0, 2.2, -7)
	p.gravity = Vector3.ZERO
	p.spread = 180.0
	p.initial_velocity_min = 0.05
	p.initial_velocity_max = 0.2
	p.scale_amount_curve = _murcha()
	n.add_child(p)


## Reflexos da sala no piso e nos metais: fotografa uma vez a cada reforma.
func _refletir(n: Node3D) -> void:
	if n.has_meta("sonda"):
		(n.get_meta("sonda") as Node).queue_free()
	var s := ReflectionProbe.new()
	s.size = Vector3(20.4, 5.4, 28.6)
	s.position = Vector3(0, 2.3, 0)
	s.box_projection = true
	s.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
	s.intensity = 0.8
	s.max_distance = 80.0
	s.update_mode = ReflectionProbe.UPDATE_ONCE
	n.add_child(s)
	n.set_meta("sonda", s)


## Feixe de sol entrando pela janela.
func _beam(parent: Node, x: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for y0: float in [0.5, 1.5, 2.5, 3.4]:   # lâminas inclinadas na direção do sol
		var a := Vector3(-2.8, y0, 0)
		var b := Vector3(2.8, y0, 0)
		var d := Vector3(3.0, -y0, 5.4) * minf(1.0, 0.35 + y0 * 0.2)
		for v: Array in [[a, 0.055], [b, 0.055], [b + d, 0.0], [a, 0.055], [b + d, 0.0], [a + d, 0.0]]:
			st.set_color(Color(1.0, 0.86, 0.6, v[1]))
			st.add_vertex(v[0])
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.disable_fog = true
	m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA   # some quando a câmera está dentro do feixe
	m.distance_fade_min_distance = 2.0
	m.distance_fade_max_distance = 8.0
	var mi := Build.add_mesh(parent, st.commit(), Vector3(x, 0.1, -13.7), m)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.add_to_group("feixe")
	mi.visible = Game.fase == 0


func _station(id: String, pos: Vector3, yaw: float, parent: Node) -> Station:
	var s := Station.new()
	s.position = pos
	s.rotation.y = yaw
	parent.add_child(s)
	s.setup(id)
	return s


## Divisória entre a ala i e a próxima.
func _divider(i: int, broken: bool) -> void:
	if _walls.has(i):
		if _walls[i][1] == broken:
			return
		(_walls[i][0] as Node).queue_free()
	var n := Node3D.new()
	n.position.x = wing_x(i) - 10.1
	add_child(n)
	_walls[i] = [n, broken]
	Build.tingir(_put("parede_quebrada" if broken else "parede_ala", Vector3.ZERO, 0.0, n), PAREDE[estilo()], 0.0)
	if broken:
		_wall(Vector3(0.4, 5, 11.2), Vector3(0, 2.3, 8.6), 1, n)
		_wall(Vector3(0.4, 5, 10.0), Vector3(0, 2.3, -9.2), 1, n)
		_wall(Vector3(0.4, 1.2, 7.2), Vector3(0, 4.1, -0.6), 1, n)
	else:
		_wall(Vector3(0.4, 5, 28.4), Vector3(0, 2.3, 0), 1, n)


## Fumaça macia das cenas de fora: manchas grandes que crescem e somem.
func fumaca(pos: Vector3, cor: Color, qtd := 10, tam := 16.0, larg := Vector3(5, 2, 3)) -> void:
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1, 1, 1, 0.9), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
	g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 64
	tex.height = 64
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.proximity_fade_enabled = true
	m.proximity_fade_distance = 5.0
	var q := QuadMesh.new()
	q.size = Vector2.ONE * tam
	q.material = m
	var p := CPUParticles3D.new()
	p.mesh = q
	p.amount = qtd
	p.one_shot = true
	p.explosiveness = 0.8
	p.lifetime = 2.6
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = larg
	p.direction = Vector3(0, 1, -0.6)
	p.spread = 70.0
	p.gravity = Vector3(0, 1.2, 0)
	p.initial_velocity_min = 5.0
	p.initial_velocity_max = 16.0
	p.damping_min = 5.0
	p.damping_max = 9.0
	p.angle_min = -180.0
	p.angle_max = 180.0
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.3
	var c := Curve.new()
	c.add_point(Vector2(0, 0.35))
	c.add_point(Vector2(1, 1.0))
	p.scale_amount_curve = c
	var r := Gradient.new()
	r.colors = PackedColorArray([Color(cor, 0.0), Color(cor, 0.85), Color(cor.lightened(0.2), 0.0)])
	r.offsets = PackedFloat32Array([0.0, 0.12, 1.0])
	p.color_ramp = r
	p.position = pos
	add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


func puff(pos: Vector3, color: Color, amount := 24, size := 0.5) -> void:
	var p := CPUParticles3D.new()
	var m := SphereMesh.new()
	m.radius = size
	m.height = size * 2.0
	m.radial_segments = 8
	m.rings = 4
	m.material = Build.mat(color, 0.95)
	p.mesh = m
	p.amount = amount
	p.one_shot = true
	p.explosiveness = 0.95
	p.lifetime = 0.9
	p.spread = 180.0
	p.gravity = Vector3(0, 1.5, 0)
	p.initial_velocity_min = size * 5.0
	p.initial_velocity_max = size * 16.0
	p.damping_min = 4.0
	p.damping_max = 8.0
	p.scale_amount_curve = Machine._fade()
	p.position = pos
	add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


## Reunião Surpresa: a caixa de rosquinhas atrai todo mundo e depois explode.
func meeting(pos: Vector3, v: Vector3) -> void:
	var b := RigidBody3D.new()
	b.collision_layer = 0
	b.collision_mask = 1 | 8
	b.position = pos
	b.linear_velocity = v
	b.axis_lock_angular_x = true
	b.axis_lock_angular_z = true
	var c := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = Vector3(0.9, 0.16, 0.7)
	c.shape = s
	b.add_child(c)
	add_child(b)
	_put("rosquinhas", Vector3(0, -0.08, 0), 0.0, b).scale = Vector3.ONE * 1.3
	var l := Build.text(b, "REUNIÃO RÁPIDA!", Vector3(0, 1.0, 0), 70, Color("ff8fbd"))
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	var r := Game.meeting_radius()
	for i in 11:
		await get_tree().create_timer(0.25).timeout
		for e: Employee in get_tree().get_nodes_in_group("employees"):
			if not e.flying and not e.held and e.global_position.distance_to(b.global_position) < r * 1.7:
				e.lure = b.global_position
	var at := b.global_position
	b.queue_free()
	puff(at + Vector3(0, 0.5, 0), Color("ff8fbd"), 30, 0.45)
	puff(at + Vector3(0, 0.5, 0), Color("fff3dc"), 20, 0.3)
	Sfx.at("explosao", at)
	Sfx.at("gosma", at)
	if player.global_position.distance_to(at) < 14.0:
		player.shake(0.12)
	for e: Employee in get_tree().get_nodes_in_group("employees"):
		if e.held or e.counted:
			continue
		e.lure = Vector3.INF
		var d := e.global_position - at
		if d.length() < r:
			e.launch(Vector3(d.x * 1.2, randf_range(5.5, 7.5), -23.0 - randf() * 5.0), 1.5)


func _office() -> void:
	_wings[0] = _shell(0)
	for i in 5:
		var z := -10.0 + i * 4.7
		var d := Node3D.new()
		add_child(d)
		if i == 2:
			d.add_to_group("no_caminho")   # some quando a parede cai
		_put("mesa", Vector3(-9.2, 0, z), 90, d)
		_wall(Vector3(0.9, 0.85, 1.7), Vector3(-9.2, 0.42, z), 1, d)
		_chair(Vector3(-8.1, 0.56, z), 100.0 + i * 13.0)
	var posters := [["SOMOS UMA FAMÍLIA", "hire", "d9593f"], ["PENSE FORA DA JANELA", "wing1", "2f5d8a"], ["FUNCIONÁRIO DO SEGUNDO", "combo", "3c8f63"], ["VISTA A CAMISA", "pay", "8a4fa3"]]
	for i in 4:
		var d := Node3D.new()
		add_child(d)
		if i == 1 or i == 2:
			d.add_to_group("no_caminho")
		_poster(d, Vector3(-9.93, 2.75, -7.6 + i * 4.7), PI / 2, posters[i])
	for p: Array in [[-7.05, "NÃO TEMOS PARAQUEDAS", "area", "d9593f"], [-2.35, "SORRIA, VOCÊ ESTÁ DEMITIDO", "final", "2b57c9"], [2.35, "META BATIDA É META DOBRADA", "rocket", "3c8f63"], [7.05, "TRAGA SEU CRACHÁ", "hire", "b8762c"]]:
		_poster(self, Vector3(9.93, 3.45, p[0]), -PI / 2, [p[1], p[2], p[3]])
	_rug = Node3D.new()
	add_child(_rug)
	Build.box(_rug, Vector3(3.6, 0.012, 21.0), Vector3(0, 0.006, 0.4), Build.mat(Color("ffc42e"), 0.95))
	Build.box(_rug, Vector3(3.3, 0.016, 20.7), Vector3(0, 0.008, 0.4), Build.mat(Color("b5372f"), 0.95))
	var tl := Build.text(_rug, "TCHAU S.A.", Vector3(0, 0.03, 4.0), 150, Color("ffd98a"))
	tl.rotation = Vector3(-PI / 2, 0, 0)
	tl.font = Ui.black
	tl.outline_size = 0
	_put("sofa", Vector3(-7.6, 0, 11.6), 90)
	_wall(Vector3(0.9, 0.8, 1.9), Vector3(-7.6, 0.4, 11.6))
	for z: float in [-7.65, 6.45]:
		_put("divisoria", Vector3(-9.05, 0, z), 0)
		_wall(Vector3(1.7, 1.3, 0.2), Vector3(-9.05, 0.65, z))
	for z: float in [-10.15, -4.75, 4.0, 9.1]:
		_put("planta", Vector3(9.4, 0, z) if absf(z) > 99.0 else Vector3(-9.5, 0, z - 1.35), 0).scale = Vector3.ONE * 0.8
	_put("relogio", Vector3(4.5, 3.4, 13.95), 180)
	for p: Array in [["planta", 3.4, -13.0, 0.4], ["planta", -3.4, -13.0, 0.4], ["planta", -9.2, 13.0, 0.4], ["arquivo", -6.8, 13.6, 0.6], ["arquivo", -6.2, 13.6, 0.6], ["copiadora", -4.6, 13.5, 0.8], ["bebedouro", -2.6, 13.6, 0.4]]:
		_put(p[0], Vector3(p[1], 0, p[2]), 180)
		_wall(Vector3(p[3], 1.2, p[3]), Vector3(p[1], 0.6, p[2]))
	var i := 0
	for id: String in Game.UPGRADES:
		if int(Game.UPGRADES[id].ala) == 0 and not Game.is_mini(id):
			_station(id, Vector3(9.3, 0, -11.5 + i * 2.7), -PI / 2, self)
			i += 1
	i = 0
	for id: String in Game.UPGRADES:
		if int(Game.UPGRADES[id].ala) == 0 and Game.is_mini(id):
			_station(id, Vector3(9.42, 0, -10.15 + i * 2.7), -PI / 2, self)
			i += 1
	_luxos()
	_final = _station("final", Vector3(3.2, 0, 13.55), PI, self)


func _poster(parent: Node, pos: Vector3, yaw: float, p: Array) -> void:
	var n := Node3D.new()
	n.position = pos
	n.rotation.y = yaw
	parent.add_child(n)
	Build.box(n, Vector3(2.5, 1.62, 0.05), Vector3.ZERO, Build.mat(Color("6d4328"), 0.5))
	Build.box(n, Vector3(2.32, 1.44, 0.06), Vector3(0, 0, 0.005), Build.mat(Color(p[2]), 0.85))
	var ic := Sprite3D.new()
	ic.texture = Ui.tex(p[1])
	ic.pixel_size = 0.0042
	ic.position = Vector3(-0.7, 0, 0.05)
	n.add_child(ic)
	var l := Build.text(n, p[0], Vector3(0.4, 0, 0.05), 50)
	l.font = Ui.black
	l.width = 390
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.outline_size = 0


func _chair(pos: Vector3, deg: float) -> void:
	var b := RigidBody3D.new()
	b.collision_layer = 2
	b.collision_mask = 1 | 2
	b.position = pos
	b.rotation_degrees.y = deg
	b.mass = 0.6
	b.add_to_group("kickable")
	b.set_meta("home", pos)
	b.add_to_group("chairs")
	var c := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = Vector3(0.6, 1.08, 0.6)
	c.shape = s
	b.add_child(c)
	add_child(b)
	_put("cadeira", Vector3(0, -0.54, 0), 0, b)


func _rua() -> void:
	_terra = Node3D.new()
	fora.add_child(_terra)
	_city = City.new()
	_terra.add_child(_city)
	pilha = Pilha.new()
	fora.add_child(pilha)
	var bag := Build.solid(_terra, Vector3(130, 4, 62), Vector3(-20, STREET_Y + 2, -52), Build.mat(Color("ffb703"), 0.5))
	var pm := PhysicsMaterial.new()
	pm.bounce = 0.85
	bag.physics_material_override = pm
	_bag = bag
	for x: float in [-72.0, -46.0, -20.0, 6.0, 32.0]:
		Build.box(_terra, Vector3(12, 0.1, 62.2), Vector3(x, STREET_Y + 4.0, -52), Build.mat(Color("fb5607"), 0.5))
	for z: float in [-83.0, -21.0]:
		Build.box(_terra, Vector3(132, 5.4, 2.4), Vector3(-20, STREET_Y + 2.6, z), Build.mat(Color("e23b34"), 0.5))
	var t := Build.text(_terra, "SEGURO-DESEMPREGO", Vector3(-20, STREET_Y + 4.2, -52), 900)
	t.rotation.x = -PI / 2
	t.pixel_size = 0.012
	_tower = _put("filial", Vector3(-22, STREET_Y, -118), 0.0, fora)
	_tower_sign = Build.text(fora, "", Vector3.ZERO, 400)
	_tower_sign.pixel_size = 0.018
	_tower_sign.font = Ui.black
	_rain = CPUParticles3D.new()
	var pb := CapsuleMesh.new()
	pb.radius = 0.45
	pb.height = 2.0
	pb.radial_segments = 6
	pb.rings = 2
	pb.material = Build.mat(Color("5aa9e6"))
	_rain.mesh = pb
	_rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_rain.direction = Vector3(0, 0.3, 1)
	_rain.spread = 25
	_rain.initial_velocity_min = 6
	_rain.initial_velocity_max = 14
	_rain.angular_velocity_min = -300
	_rain.angular_velocity_max = 300
	_rain.particle_flag_rotate_y = true
	_rain.lifetime = 3.2
	fora.add_child(_rain)


func _machines() -> void:
	_belt = Node3D.new()
	add_child(_belt)
	for i in 12:
		_stripes.append(_put("esteira", Vector3(0, 0, 11.0 - i * 2.0), 180, _belt))
	_glove = Node3D.new()
	_glove.position = Vector3(6.2, 1.2, 11.2)
	add_child(_glove)
	_put("luva", Vector3.ZERO, 180, _glove)
	Build.box(_glove, Vector3(0.22, 0.22, 14), Vector3(0, 0, 9.6), Build.mat(Color("8a93a6"), 0.3))


const MACHINES := {"ball": [1, Vector3(0, 0, 0)], "catapult": [1, Vector3(-6.0, 0, 3.0)], "fan": [1, Vector3(6.2, 0, 8.0)],
	"vacuum": [1, Vector3(-6.0, 0, -8.0)], "cannon": [2, Vector3(-5.5, 0, 0.0)], "ufo": [0, Vector3(0, 4, -21)],
	"rocket": [0, Vector3(24, STREET_Y + 1.0, -118)], "robot": [0, Vector3.ZERO],
	"laser": [3, Vector3(0, 0, 3.0)], "antigrav": [3, Vector3(-4.5, 0, -6.0)], "hole": [0, Vector3(34, 14, -95)], "planet": [0, Vector3(-120, 70, -300)]}


func _refresh() -> void:
	_cenario()
	var opened := false
	for w in [1, 2, 3]:
		var open: bool = w < Game.wings()
		if open and not _wings.has(w):
			_wings[w] = _shell(w)
			opened = true
		elif not open and _wings.has(w):
			(_wings[w] as Node).queue_free()
			_wings.erase(w)
	_divider(0, Game.wings() > 1)
	if Game.wings() > 1:
		_divider(1, Game.wings() > 2)
	elif _walls.has(1):
		(_walls[1][0] as Node).queue_free()
		_walls.erase(1)
	if Game.wings() > 3:
		_divider(2, true)
	elif _walls.has(2):
		(_walls[2][0] as Node).queue_free()
		_walls.erase(2)
	for n: Node in get_tree().get_nodes_in_group("no_caminho"):
		(n as Node3D).position.y = -200.0 if Game.wings() > 1 else 0.0
	if opened and player:
		var x := wing_x(Game.wings() - 2) - 10.1
		for z: float in [-3.0, -0.5, 2.0]:
			puff(Vector3(x, 1.6, z), Color("d9c7a8"), 26, 0.55)
		puff(Vector3(x, 2.0, -0.6), Color("c4603f"), 24, 0.3)
		Sfx.play("parede")
		player.shake(0.16)
		hud.toast("NOVA ÁREA: " + Game.WING_NAMES[Game.wings() - 1], "wing%d" % (Game.wings() - 1) if Game.wings() < 4 else "domo")
		for i in 8:
			_spawn(Vector3(wing_x(Game.wings() - 1) + randf_range(-6, 6), 0.9, randf_range(-8, 8)), Game.wings() - 1)
	for id: String in MACHINES:
		if Game.lv(id) > 0 and not _machine.has(id):
			var w: int = MACHINES[id][0]
			_machine[id] = Machine.make(self, id, w, (MACHINES[id][1] as Vector3) + Vector3(wing_x(w), 0, 0))
		elif Game.lv(id) == 0 and _machine.has(id):
			(_machine[id] as Node).queue_free()
			_machine.erase(id)
	_final.set_shown(Game.final_ready())
	_belt.visible = Game.lv("belt") > 0
	_rug.visible = not _belt.visible and Game.nivel() >= 1
	for w in [1, 2]:   # fachada fechada enquanto a ala não abre
		var f := "fachada%d" % mini(estilo(), 4)
		if _facades.has(w) and String((_facades[w] as Node).get_meta("id")) != f:
			(_facades[w] as Node).queue_free()
			_facades.erase(w)
		if not _facades.has(w):
			_facades[w] = _put(f, Vector3(wing_x(w), 0, -14.0))
			(_facades[w] as Node).set_meta("id", f)
		(_facades[w] as Node3D).visible = w >= Game.wings() and not _sede_id in ["sede0", "sede1"]
	_glove.visible = Game.lv("glove") > 0
	_pintar("glove", _glove)
	_pintar("belt", _belt)
	for id: String in _machine:
		_pintar(id, _machine[id])
	var b := Game.lv("branch")
	_tower.visible = b > 0
	_tower_sign.visible = b > 0
	_rain.emitting = b > 0
	_rain.visible = true
	if b > 0:
		var h := 35.0 + b * 7.0
		_tower.scale.y = h / 62.0
		_tower_sign.text = "FILIAL Nº %d" % b
		var tx := -22.0 if Game.fase == 0 else 62.0   # no espaço sai da frente da vista
		_tower.position.x = tx
		_tower_sign.position = Vector3(tx, STREET_Y + h + 6, -110)
		_rain.position = Vector3(tx, STREET_Y + h * 0.8, -106)
		_rain.emission_box_extents = Vector3(9, h * 0.15, 0.5)
		var amount := mini(8 + b * 14, 250)
		if _rain.amount != amount:
			_rain.amount = amount


## A filial some nas cenas do espaço: ficava na frente da câmera.
func sem_filial() -> void:
	_tower.visible = false
	_tower_sign.visible = false
	_rain.visible = false


func _process(delta: float) -> void:
	_paper_t -= delta
	var alvo := _nivel_y()
	_fora_y = move_toward(_fora_y, alvo, delta * maxf(2.0, absf(alvo - _fora_y) * 1.4))
	fora.position.y = _fora_y + fora_extra
	if Game.fase == 0:
		_city.esvaziar(Game.progresso())
	if state == "menu":
		_menu_scene(delta)
	if _belt.visible:
		if _belt_hum == null:
			_belt_hum = Sfx.loop_on(_belt, "esteira")
		_belt_hum.volume_db = -3.0
		_belt_hum.pitch_scale = 0.8 + 0.08 * Game.belt_speed()
		for s in _stripes:
			s.position.z -= Game.belt_speed() * delta
			if s.position.z < -13.0:
				s.position.z += 24.0


## No menu a câmera fica na rua vendo gente voar pela janela.
func _menu_scene(delta: float) -> void:
	var t := Time.get_ticks_msec() * 0.001
	_menu_cam.position = Vector3(9.5 + sin(t * 0.23) * 1.2, -0.6 + sin(t * 0.31) * 0.5, -33.0)
	_menu_cam.look_at(Vector3(7.4, 2.4, -14))
	_flyer -= delta
	if _flyer <= 0.0:
		_flyer = randf_range(0.5, 1.1)
		var e := _spawn(Vector3(randf_range(-2.0, 1.0), 1.1, -12.6), 0)
		e.prop = true
		e.launch(Vector3(randf_range(-3.0, 1.5), randf_range(4.0, 7.0), randf_range(-13, -9)))
		Sfx.at("chute", e.position, -2.0)
		if randf() < 0.6:
			Sfx.scream(e, e._woman)
		puff(Vector3(e.position.x, 1.2, -13.4), Color("fff3dc"), 8, 0.2)


func _physics_process(delta: float) -> void:
	if state != "jogo":
		return
	_hire -= delta
	if _hire <= 0.0 and not player.ejected and not Game.espelho:
		_hire = Game.hire_interval()
		# metade vai para a ala onde o jogador está, para sempre ter quem chutar
		var perto: Node3D = ([player] + Rede.avatares.values()).pick_random()
		var w := clampi(roundi(-perto.position.x / 20.2), 0, Game.wings() - 1) if randf() < 0.45 else randi() % Game.wings()
		var count := [0, 0, 0, 0]
		for e: Employee in get_tree().get_nodes_in_group("employees"):
			if not e.counted:
				count[e.wing] += 1
		if count[w] >= MAX_EMPLOYEES / Game.wings():   # ala cheia: manda para a mais vazia
			w = count.slice(0, Game.wings()).find(count.slice(0, Game.wings()).min())
		if count[w] < MAX_EMPLOYEES / Game.wings():
			_spawn(Vector3(wing_x(w) + randf_range(-1, 1), 0.9, 12.6), w)
			Sfx.at("elevador", Vector3(wing_x(w), 2.4, 12.6), -5.0)
	if not Game.espelho and not player.ejected:
		_dev_t -= delta
		if _dev_t <= 0.0:
			_dev_t = randf_range(300.0, 540.0)
			chamar_dev()
	if Game.lv("glove") > 0:
		_glove_t -= delta
		if _glove_t <= 0.0:
			_glove_t = Game.glove_interval()
			_punch()
	for c: Node in get_tree().get_nodes_in_group("chairs"):
		var b := c as RigidBody3D
		if b.position.y < -30.0:
			b.position = b.get_meta("home")
			b.linear_velocity = Vector3.ZERO


func _punch() -> void:
	Sfx.at("luva", _glove.global_position, -1.0)
	var tw := create_tween()
	tw.tween_property(_glove, "position:z", 0.0, 0.12)
	tw.tween_property(_glove, "position:z", 11.2, 0.6)
	for n: Node in get_tree().get_nodes_in_group("employees"):
		var e := n as Employee
		if not e.flying and not e.held and absf(e.position.x - 5.7) < 2.0 and e.position.z > -1.0:
			e.launch(Vector3(randf_range(-4, 0), randf_range(3, 5), -26))


## Easter egg: o programador do jogo sai do elevador. O primeiro vem com uns 4 minutos de partida.
var _dev_t := 240.0

func chamar_dev() -> Employee:
	if is_instance_valid(Employee.dev_vivo):
		return Employee.dev_vivo
	var w := clampi(roundi(-player.position.x / 20.2), 0, Game.wings() - 1)
	var e := _spawn(Vector3(wing_x(w), 0.9, 12.4), w, Employee.DEV)
	Sfx.at("elevador", Vector3(wing_x(w), 2.4, 12.6))
	return e


func dev_foi_embora(e: Employee) -> void:
	puff(e.global_position, Programador.VERDE, 26, 0.35)
	anel(e.global_position, Programador.VERDE, 3.0, true)
	hud.toast("O Programador foi trabalhar de casa", "novo")
	e.queue_free()


## O jogo finge que travou por um segundo.
func travadinha(cash: float) -> void:
	hud.travou(cash)


func _spawn(pos: Vector3, w: int, quem := "") -> Employee:
	var e := Employee.new()
	e.position = pos
	e.wing = w
	e.quem = quem
	e.gold = quem == "" and randf() < Game.gold_chance()
	e.to_belt = quem == "" and w == 0 and randf() < 0.15 * Game.lv("belt")
	e.add_to_group("employees")
	e.add_to_group("kickable")
	add_child(e)
	return e


## Quanto o lado de fora sobe para o prédio parecer mais baixo no começo.
func _nivel_y() -> float:
	return [27.0, 20.0, 13.0, 6.0, 0.0][maxi(_nivel_montado, 0)]


## Troca o cenário quando a fase muda e arruma o escritório conforme o nível da empresa.
func _cenario() -> void:
	if _fase_montada != Game.fase:
		_fase_montada = Game.fase
		_nivel_montado = -1
		var espaco := Game.fase > 0
		for w: int in _wings.keys():   # a última ala muda de lado aberto
			if w > 0:
				(_wings[w] as Node).queue_free()
				_wings.erase(w)
		_terra.visible = not espaco
		_terra.process_mode = Node.PROCESS_MODE_DISABLED if espaco else Node.PROCESS_MODE_INHERIT
		_bag.collision_layer = 0 if espaco else 1
		if _lua:
			_lua.queue_free()
			_lua = null
		if espaco:
			_lua = Lua.new()
			fora.add_child(_lua)
			_lua.montar(Game.fase)
		ceu(Game.fase)
		pilha.atualizar(true)
		_fora_y = [27.0, 20.0, 13.0, 6.0, 0.0][Game.nivel()]
	if _nivel_montado != Game.nivel():
		_nivel_montado = Game.nivel()
		_escritorio(_nivel_montado)
	var id := "sede%d" % estilo()
	if estilo() < 2 and Game.wings() > 1:
		id += "_larga"   # prédio pequeno, mas já com alas ao lado
	if id != _sede_id:
		_sede_id = id
		if _sede:
			_sede.queue_free()
		_sede = _put(id, Vector3.ZERO)


func ceu(fase: int) -> void:
	var espaco := fase > 0
	if espaco and _noite == null:
		_noite = Sky.new()
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/ceu.gdshader")
		_noite.sky_material = m
	if espaco:
		(_noite.sky_material as ShaderMaterial).set_shader_parameter("galaxia", 1.0 if fase == 2 else 0.0)
	_env.sky = _noite if espaco else _dia
	_env.fog_enabled = not espaco
	_env.ambient_light_color = [Color("f3e9ea"), Color("cfd8f2"), Color("e3c6f5")][fase]
	_env.ambient_light_energy = [0.56, 0.5, 0.52][fase]
	_sun.light_color = [Color("ffe2b0"), Color("fff6e6"), Color("ffc9a0")][fase]


## Estilo do prédio e da sala: 0 a 4 na Terra, 5 na Lua, 6 na galáxia.
func estilo() -> int:
	return Game.nivel() if Game.fase == 0 else 4 + Game.fase


## (Re)coloca piso, paredes e teto da ala no estilo atual.
func _piso(n: Node3D) -> void:
	if n.has_meta("sala"):
		(n.get_meta("sala") as Node).queue_free()
	n.set_meta("sala", _put("sala%d_%d" % [estilo(), n.get_meta("tipo")], Vector3.ZERO, 0.0, n))
	_refletir(n)


const LUZ := ["dfe8b0", "fff0d6", "ffd9a0", "f2f6ff", "ffdf9e", "cfeaff", "d9a8ff"]
const PAREDE := [Color(0.74, 0.7, 0.5), Color(1.0, 1.0, 1.01), Color(1.02, 0.98, 0.9), Color(0.3, 0.42, 0.7), Color(0.6, 0.16, 0.2), Color(0.95, 1.0, 1.1), Color(0.28, 0.2, 0.6)]
const LUZ_F := [0.5, 0.72, 0.78, 0.8, 0.85, 0.85, 0.95]
const MOVEIS := [Color(0.62, 0.55, 0.42), Color.WHITE, Color(1.15, 0.78, 0.5), Color(1.05, 1.08, 1.12), Color(0.5, 0.3, 0.24), Color(0.8, 1.0, 1.25), Color(0.62, 0.45, 1.2)]


## Repagina a sala inteira: casca, luz, cor dos móveis e enfeites.
func _escritorio(n: int) -> void:
	var e := estilo()
	for w: Node3D in _wings.values():
		if not w.is_queued_for_deletion():
			_piso(w)
			for o: Node in w.find_children("*", "OmniLight3D", false, false):
				(o as OmniLight3D).light_color = Color(LUZ[e])
	for id: String in ["mesa*", "divisoria*", "arquivo*"]:
		for m: Node in find_children(id, "Node3D", true, false):
			if not m is MeshInstance3D:
				Build.tingir(m, MOVEIS[e], 0.0)
	for d: Array in _walls.values():
		if is_instance_valid(d[0]) and not (d[0] as Node).is_queued_for_deletion():
			Build.tingir(d[0], PAREDE[e], 0.0)
	for f: Node in get_tree().get_nodes_in_group("feixe"):
		(f as Node3D).visible = Game.fase == 0
	for o in _luzes:
		o.light_energy = LUZ_F[e]
		o.light_color = Color(LUZ[e])
	for k: int in _luxo:
		for x: Node3D in _luxo[k]:
			x.visible = (n >= k and (k != 3 or Game.fase == 0)) if k >= 0 else n <= -k - 1
	_rug.visible = n >= 1 and Game.lv("belt") == 0


func _subiu(n: int) -> void:
	if state != "jogo":
		return
	if cenas:   # mostra a reforma por fora; a sala nova espera lá dentro
		_away("viagem")
		viagem = Reforma.new()
		viagem.main = self
		add_child(viagem)
		return
	_refresh()
	festa(n)


func festa(n: int) -> void:
	hud.nivel(n)
	Sfx.play("nivel")
	player.shake(0.2)
	for i in 4:
		puff(player.global_position + Vector3(randf_range(-3, 3), 2.5, randf_range(-6, -2)), [Ui.YELLOW, Color("ff6b4a"), Color("7df0ff"), Ui.CREAM][i], 14, 0.12)


func reforma_done() -> void:
	viagem = null
	cinema(false)
	_refresh()
	_fora_y = _nivel_y()
	start_play()
	festa(Game.nivel())


## Luz de cinema para as cenas do lado de fora: sol baixo, sombras longas e brilho.
func cinema(on: bool) -> void:
	var sm := _dia.sky_material as ProceduralSkyMaterial
	sm.sky_top_color = Color("2f66c8") if on else Color("2f7fe0")
	sm.sky_horizon_color = Color("ffb98a") if on else Color("cfeaff")
	sm.ground_horizon_color = Color("f2b98c") if on else Color("cfeaff")
	sm.sky_curve = 0.13 if on else 0.22
	_env.glow_enabled = on or Config.qualidade > 0
	_env.fog_density = 0.0004 if on else 0.0011
	_env.fog_sky_affect = 0.12 if on else 1.0
	_env.glow_intensity = 0.3 if on else 0.55
	_env.glow_bloom = 0.0 if on else 0.06
	_env.glow_hdr_threshold = 1.35 if on else 1.0
	_env.fog_light_color = Color("e8c3b4") if on else Color("c6e2fb")
	_env.ambient_light_energy = ([0.4, 0.2, 0.42] if on else [0.56, 0.5, 0.52])[Game.fase]
	if Game.fase == 0:
		_env.ambient_light_color = Color("b9c4f0") if on else Color("f3e9ea")
		_sun.light_color = Color("ffc27a") if on else Color("ffe2b0")
	_sun.light_energy = (1.75 if Game.fase == 0 else 1.45) if on else 1.65
	_sun.rotation_degrees = Vector3(-27, 118, 0) if on else Vector3(-38, 150, 0)
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if on else DirectionalLight3D.SHADOW_ORTHOGONAL
	_sun.directional_shadow_max_distance = 420.0 if on else 45.0
	_city.sombras(on)


## Máquinas mudam de cor no nível 3 (turbinada) e no 5 (dourada).
func _pintar(id: String, n: Node3D) -> void:
	var t := Game.tier(id)
	if _tiers.get(n.get_instance_id(), 0) == t:
		return
	_tiers[n.get_instance_id()] = t
	Build.tingir(n, [Color.WHITE, Color(0.62, 0.86, 1.35), Color(1.5, 1.12, 0.42)][t], [0.0, 0.35, 0.75][t])
	if t > 0 and state == "jogo":
		hud.toast("%s: %s" % [Game.uname(id), ["", "VERSÃO TURBO!", "VERSÃO DE OURO!"][t]], id)


func _luxos() -> void:
	# nível -1: só na salinha mofada; níveis 1+: aparecem e ficam
	var add := func(k: int, x: Node3D) -> void: _luxo.get_or_add(k, []).append(x)
	var papelao := Build.mat(Color("b98a5a"), 0.95)
	for p: Array in [[-6.9, 0.35, -11.8, 0.7], [-6.1, 0.3, -12.3, 0.6], [-6.6, 0.95, -12.0, 0.5], [5.2, 0.35, 12.6, 0.7], [6.0, 0.3, 12.2, 0.6]]:
		var b := Build.box(self, Vector3.ONE * p[3], Vector3(p[0], p[1], p[2]), papelao)
		b.rotation.y = p[0] * 1.7
		Build.box(b, Vector3(p[3] * 1.01, p[3] * 0.12, p[3] * 1.01), Vector3(0, p[3] * 0.25, 0), Build.mat(Color("e0c08a"), 0.7))
		add.call(-2, b)
	var ouro := Build.mat(Color("ffcf3f"), 0.22)
	ouro.metallic = 0.8
	ouro.emission_enabled = true
	ouro.emission = Color("7a5210")
	for x: float in [-3.18, 3.18]:   # frisos dourados nos pilares e lustres
		for y: float in [0.35, 3.3]:
			add.call(3, Build.box(self, Vector3(0.62, 0.16, 0.62), Vector3(x, y, -14), ouro))
	for z: float in [-7.0, 3.0]:
		var l := Node3D.new()
		l.position = Vector3(0, 3.95, z)
		add_child(l)
		Build.box(l, Vector3(0.05, 0.8, 0.05), Vector3(0, 0.4, 0), ouro)
		for r: Array in [[0.85, 0.0, 14], [0.5, -0.28, 9]]:
			for i in int(r[2]):
				var a := TAU * i / float(r[2])
				var s := SphereMesh.new()
				s.radius = 0.075
				s.height = 0.17
				s.radial_segments = 8
				s.rings = 4
				Build.add_mesh(l, s, Vector3(cos(a) * r[0], r[1], sin(a) * r[0]), Build.mat(Color("fff3c4"), 0.2, 1.6))
			var t := TorusMesh.new()
			t.inner_radius = r[0] - 0.05
			t.outer_radius = r[0] + 0.05
			t.rings = 24
			t.ring_segments = 6
			Build.add_mesh(l, t, Vector3(0, r[1] - 0.09, 0), ouro)
		add.call(3, l)
	var est := Node3D.new()   # estátua de ouro do chefe
	est.position = Vector3(-4.4, 0, 10.6)
	est.rotation.y = PI
	add_child(est)
	Build.box(est, Vector3(1.1, 0.5, 1.1), Vector3(0, 0.25, 0), Build.mat(Color("7a1f24"), 0.35))
	Build.box(est, Vector3(1.2, 0.1, 1.2), Vector3(0, 0.52, 0), ouro)
	var r := Rig.make("chefe")
	est.add_child(r)
	r.position.y = 0.57
	r.turn("armR", -2.5, 0.0, 0.3)
	for m: Node in r.find_children("*", "MeshInstance3D", true, false):
		(m as MeshInstance3D).material_override = ouro
	add.call(4, est)


## Leva a empresa para a próxima fase com a cena da decolagem.
func viajar() -> void:
	_away("viagem")
	get_tree().call_group("employees", "queue_free")
	viagem = Viagem.new()
	viagem.main = self
	add_child(viagem)


func viagem_done() -> void:
	viagem = null
	fora_extra = 0.0
	fora.visible = true
	cinema(false)
	ceu(Game.fase)
	_refresh()
	player.position = Vector3(wing_x(3) + 3.0, 0.1, 6.0) if Game.fase == 1 else Player.START
	player.rotation.y = 0.0
	player.velocity = Vector3.ZERO
	crowd()
	for i in (0 if Game.espelho else 7):
		_spawn(Vector3(wing_x(3) + randf_range(-6, 6), 0.9, randf_range(-9, 2)), 3)
	start_play()
	hud.toast("BEM-VINDO: " + (["", "FILIAL DA LUA", "CENTRO DA GALÁXIA"][Game.fase] as String) + ". Nova meta: " + Game.GOAL_NAMES[Game.fase], ["", "domo", "hole"][Game.fase])


func _on_won() -> void:
	Rede.cena_final()
	Game.save_game()
	if Game.fase < 2:
		viajar()
		return
	Sfx.music("elevador")
	get_tree().call_group("employees", "queue_free")   # não sobrou ninguém: agora vai o conselho
	player.eject()
	hud.show_play(false)
	await get_tree().create_timer(4.2).timeout
	if not player.ejected:   # a sala caiu no meio
		return
	hud.show_end(func(restart: bool) -> void:
		Rede.escolha(restart)
		voltar_do_fim(restart))


func voltar_do_fim(restart: bool) -> void:
	hud.fechar_fim()
	player.come_back()
	if restart:
		player.position = Player.START
		_nivel_montado = -1
	_refresh()
	crowd()
	hud.show_play(true)
	Sfx.music("expediente")
	Game.save_game()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

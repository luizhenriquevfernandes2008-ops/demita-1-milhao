class_name Employee
extends RigidBody3D
## Anda pelo escritório até ser chutado; conta como demitido quando cruza a janela.

const WINDOW_Z := -14.4
const LINES := ["E meu vale-refeição?!", "Mas eu acabei de chegar!", "Eu vou no sindicato!", "Tá no meu contrato?",
	"Eu tinha férias marcadas!", "Foi o estagiário!", "Isso é home office?", "Manda no meu e-mail!",
	"Quem vai regar minha planta?", "Eu trouxe bolo!", "Posso levar a cadeira?", "Nem deu tempo do café!",
	"Cadê o RH?!", "Mas hoje é sexta!", "Avisa minha mãe!", "Eu era o próximo da promoção!", "Fui eu que pedi pizza?", "Deixei o fone na mesa!", "Só faltava um mês!", "Isso vai pro meu LinkedIn!",
	"Aceito meio período!", "Eu ia pedir aumento!", "Nem bati o ponto!", "Era pegadinha, né?", "Boa sorte com a impressora!", "Eu sei voaaaar!", "Pelo menos não tem reunião!", "Que vista linda!"]
const CAST := ["cleber", "sandra", "jorge", "paula", "bruno", "neide", "valdir", "kelly", "enzo", "marcos", "amina", "rai", "tonho"]
const ASTROS := ["astro_a", "astro_b", "astro_c", "astro_d", "astro_e"]
## Easter egg: raro, só o chute de um jogador consegue demitir.
const DEV := "dev"
const FALAS_DEV := ["Quem vai consertar os bugs agora?!", "Na minha máquina funcionava!", "Eu nem dei commit!", "Eu que programei esse chute!", "Vou te deletar do código!", "Isso não tava no escopo!"]
const DEV_VALE := 60.0
static var BRACO := [-0.15, -1.25, 0.35]
const DEV_FICA := 55.0
static var dev_vivo: Employee
const MULHERES := ["sandra", "paula", "neide", "kelly", "amina", "astro_b", "astro_e"]
## O que só aquele personagem fala.
const FALAS := {"bruno": ["Tentou desligar e ligar?", "Quem tem a senha do Wi-Fi sou eu!", "Eu nem fiz commit!"], "neide": ["E quem vai fazer o café?!", "Eu tava aqui antes do prédio!", "Leva um casaco, menino!"], "valdir": ["Sem crachá não sai!", "Eu que devia te barrar!", "Câmbio, tô caindo!"], "kelly": ["Vamos alinhar isso!", "Isso não tava no meu mindset!", "Bora de networking!"], "enzo": ["Eu nem recebo!", "Mãe, vem me buscar!", "Conta como hora complementar?"], "marcos": ["Você sabe quem eu sou?!", "Meu bônus!", "Fala com meu advogado!"], "amina": ["A planilha não fechou!", "Falta uma nota fiscal!", "Isso vai dar auditoria!"], "rai": ["Cuidado, obra!", "Tô de capacete, tá de boa!", "Quem vai rebocar isso?"], "tonho": ["Meu feijão tá no fogo!", "Hoje era dia de lasanha!", "Sem gorjeta?!"]}
const LINES_LUA := ["Eu sou formado em gravidade!", "Cadê meu adicional de oxigênio?", "Me liga quando eu pousar!", "Dá pra ver minha casa daqui!", "Eu tenho medo de altuuuura!", "Isso conta como hora extra?", "Pelo menos a vista é boa...", "Houston, fui demitido!", "Um pequeno passo pra fora...", "Esqueci o protetor solar!", "Aqui não pega sinal!", "Quem apagou a gravidade?", "Vou orbitar o RH!"]

var flying := false
var counted := false
var to_belt := false
var prop := false        # figurante do menu: não vale nada
var held := false        # nas mãos de uma máquina
var mult := 1.0
var gold := false
var dev := false
var _tam := 1.0
var _destaque: Programador
var _idade := 0.0
var wing := 0
var lure := Vector3.INF  # chamado para a reunião surpresa
var _anchor: Node3D
var _hold := Vector3.ZERO
var _from := Vector3.ZERO
var _k := 0.0
var _dur := 1.0
var _shrink := 1.0
var _target := Vector3.ZERO
var _wait := 0.0
var _speed := 2.0
var _air := 0.0
var _phase := randf() * 10.0
var _vis: Rig
var quem := ""
var nid := 0              # número do funcionário na rede
var boneco := false       # cópia no coop: quem manda na posição é o anfitrião
var rastro := false
var _alvo_pos := Vector3.ZERO
var _alvo_yaw := 0.0
var _alvo_esc := 1.0
static var _conta := 0
var _step := 0.0
var _label: Label3D
var _balao: Sprite3D
var _mancha: MeshInstance3D   # sombra
var _woman := false
var _landed := false
var _bounds := Rect2(-6, -11, 13, 21)


func _ready() -> void:
	_conta = (_conta + 1) % 65000
	dev = quem == DEV
	if dev:
		dev_vivo = self
		_tam = 1.28
	if not boneco:
		nid = _conta
	collision_layer = 0 if boneco else 2
	collision_mask = 0 if boneco else 1 | 2
	freeze = boneco
	mass = 1.0
	axis_lock_angular_x = true
	axis_lock_angular_y = true
	axis_lock_angular_z = true
	continuous_cd = true
	can_sleep = false
	var pm := PhysicsMaterial.new()
	pm.friction = 0.35
	pm.bounce = 0.3
	physics_material_override = pm
	var c := CollisionShape3D.new()
	var s := CapsuleShape3D.new()
	s.radius = 0.3
	s.height = 1.7
	c.shape = s
	add_child(c)
	_speed = 2.2 if dev else randf_range(1.6, 3.0) if not gold else 4.5
	_make_visual()
	_pick()


func _make_visual() -> void:
	if quem == "":
		quem = (ASTROS if Game.fase > 0 else CAST).pick_random()
	_woman = quem in MULHERES
	_vis = Rig.make(quem if dev else quem + "_leve")
	_vis.set_base(-0.85)
	_vis.rotation.y = PI
	add_child(_vis)
	if dev:
		_vis.scale = Vector3.ONE * _tam
		Programador.contornar(_vis)
		Programador.notebook(_vis)
		_destaque = Programador.new()
		_destaque.position.y = -0.85
		add_child(_destaque)
	_mancha = Build.sombra(self, -0.825)
	if gold:
		_gild()
	_label = Build.text(self, Game.title(), Vector3(0, 1.12, 0), 26)
	if Game.people_per_body() > 1.0:
		_label.text += "\nequipe de " + Game.fmt(Game.people_per_body())
	if gold:
		_label.text = "Sobrinho do dono\nvale 20x"
		_label.modulate = Color("ffd84d")
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.visibility_range_begin = 1.8
	_label.visibility_range_end = 5.5
	if dev:
		_label.visible = false
		_label.position.y = 1.75


func _gild() -> void:
	var m := Build.mat(Color("ffcf3f"), 0.22)
	m.metallic = 0.75
	m.emission_enabled = true
	m.emission = Color("b87a10")
	for n: Node in _vis.find_children("*", "MeshInstance3D", true, false):
		(n as MeshInstance3D).material_override = m
	var at := BoneAttachment3D.new()
	_vis._sk.add_child(at)
	at.bone_name = "head"
	var c := (load("res://assets/modelos/coroa.glb") as PackedScene).instantiate() as Node3D
	at.add_child(c)
	c.global_position = global_position + Vector3(0, 0.93, 0)
	c.global_rotation = Vector3.ZERO
	c.scale = Vector3.ONE * 1.25


func _pick() -> void:
	_target = Vector3(Game.WING_X[wing] + randf_range(_bounds.position.x, _bounds.end.x), 0, randf_range(_bounds.position.y, _bounds.end.y))
	_wait = randf_range(0.5, 2.5)
	if dev:   # anda pelo meio da sala, onde dá para ver
		_target = Vector3(Game.WING_X[wing] + randf_range(-3.5, 3.5), 0, randf_range(-6.0, 6.0))
		_wait = randf_range(2.5, 4.5)
		return
	# quanto maior o nível da luva e da turbina, mais gente passa na frente delas
	if wing == 0 and randf() < 0.11 * Game.lv("glove"):
		_target = Vector3(randf_range(4.6, 6.6), 0, randf_range(0.0, 8.0))
	elif wing == 1 and randf() < 0.11 * Game.lv("fan"):
		_target = Vector3(Game.WING_X[1] + randf_range(5.2, 7.2), 0, randf_range(-8.0, 5.0))


func _physics_process(delta: float) -> void:
	_mancha.visible = not flying and not held and position.y > 0.6 and position.y < 1.2
	if boneco:
		return
	if held:
		_carried(delta)
	elif flying:
		_fly(delta)
	else:
		_walk(delta)


## Coop: 12 bytes por pessoa. Só o que o amigo precisa para desenhar.
static func empacotar(todos: Array) -> PackedByteArray:
	var elenco := CAST + ASTROS + [DEV]
	var b := PackedByteArray()
	var vivos := todos.filter(func(e: Employee) -> bool: return not e.prop and not e.is_queued_for_deletion())
	b.resize(vivos.size() * 12 + 1)   # um byte sobrando: pacote vazio não passa na rede
	var i := 0
	for e: Employee in vivos:
		b.encode_u16(i, e.nid)
		b[i + 2] = int(e.flying) | int(e.held) << 1 | int(e.gold) << 2 | int(e.counted) << 3
		b[i + 3] = elenco.find(e.quem)
		b.encode_half(i + 4, e.global_position.x)
		b.encode_half(i + 6, e.global_position.y)
		b.encode_half(i + 8, e.global_position.z)
		b[i + 10] = int(wrapf(e._vis.rotation.y, 0.0, TAU) / TAU * 255.0)
		b[i + 11] = int(clampf(e._vis.scale.x / e._tam, 0.0, 1.0) * 255.0)
		i += 12
	return b


static func desempacotar(b: PackedByteArray) -> Dictionary:
	var elenco := CAST + ASTROS + [DEV]
	var d := {}
	for i in range(0, b.size() - 11, 12):
		d[b.decode_u16(i)] = [b[i + 2], elenco[mini(b[i + 3], elenco.size() - 1)], Vector3(b.decode_half(i + 4), b.decode_half(i + 6), b.decode_half(i + 8)), b[i + 10] / 255.0 * TAU, b[i + 11] / 255.0]
	return d


func seguir(d: Array) -> void:
	var voava := flying
	flying = d[0] & 1
	held = d[0] & 2
	_alvo_pos = d[2]
	_alvo_yaw = d[3]
	_alvo_esc = d[4]
	if flying and not voava and not held:
		_falar()
	if d[0] & 8 and not counted:
		counted = true
		get_parent()._papers()
		if dev:
			get_parent().travadinha(0.0)
		if randf() < 0.55:
			Sfx.scream(self, _woman)
	if global_position.distance_to(_alvo_pos) > 12.0:
		global_position = _alvo_pos


func _process(delta: float) -> void:
	if not boneco:
		return
	var antes := global_position
	global_position = global_position.lerp(_alvo_pos, minf(delta * 13.0, 1.0))
	_vis.scale = Vector3.ONE * maxf(0.05, lerpf(_vis.scale.x, _alvo_esc * _tam, minf(delta * 12.0, 1.0)))
	if flying or held:
		_phase += delta * 22.0
		_vis.flail(_phase * 0.6)
		if flying and not held:
			rotation += Vector3(4.0, 1.5, 2.0) * delta
		return
	rotation = Vector3.ZERO
	_vis.rotation.y = lerp_angle(_vis.rotation.y, _alvo_yaw, minf(delta * 12.0, 1.0))
	var v := Vector2(global_position.x - antes.x, global_position.z - antes.z).length() / maxf(delta, 0.001)
	_phase += delta * minf(v, 6.0) * 3.0
	_step = move_toward(_step, 1.0 if v > 0.25 else 0.0, delta * 6.0)
	_vis.walk(_phase, _step)
	if dev:
		_digitar()


## Braços na frente, digitando no notebook (e mostrando a tatuagem).
func _digitar() -> void:
	var t := Time.get_ticks_msec() * 0.001
	_vis.turn("armL", BRACO[0], 0.0, -0.66)
	_vis.turn("armR", BRACO[0], 0.0, 0.66)
	_vis.turn("foreL", BRACO[1] + sin(t * 17.0) * 0.05, -BRACO[2], 0.0)
	_vis.turn("foreR", BRACO[1] + cos(t * 15.0) * 0.05, BRACO[2], 0.0)
	_vis.turn("head", 0.12 if fmod(t, 6.0) < 4.2 else -0.05, sin(t * 0.7) * 0.15)


func _walk(delta: float) -> void:
	var p := global_position
	if p.z < WINDOW_Z + 0.2:
		launch(Vector3(0, 2.0, -3.0))
		return
	if p.y < -3.0:
		queue_free()
		return
	if dev:
		_idade += delta
		if _idade > DEV_FICA:   # ninguém chutou: vai trabalhar de casa
			get_parent().dev_foi_embora(self)
			return
	var on_belt := not dev and Game.lv("belt") > 0 and absf(p.x) < 1.5 and p.z < 9.5
	var goal := Vector3(0, 0, -20) if to_belt else _target
	if lure.is_finite():
		goal = lure
	var d := goal - p
	d.y = 0.0
	var v := Vector3.ZERO
	if on_belt and to_belt and not lure.is_finite():
		v = Vector3(-p.x, 0, -Game.belt_speed())
		_vis.rotation.y = lerp_angle(_vis.rotation.y, 0.0, delta * 8.0)  # corre contra a esteira
		_phase += delta * 9.0
	elif d.length() > 0.4:
		v = d.normalized() * (_speed if not lure.is_finite() else 6.0)
		_vis.rotation.y = lerp_angle(_vis.rotation.y, atan2(d.x, d.z), delta * 8.0)
		_phase += delta * _speed * 3.0
		if on_belt:
			v.z -= Game.belt_speed()
	else:
		_wait -= delta
		if _wait <= 0.0:
			_pick()
	if not dev and is_instance_valid(dev_vivo) and not dev_vivo.flying:   # abre uma roda em volta do programador
		var f := p - dev_vivo.global_position
		f.y = 0.0
		if f.length() < 2.3:
			v = f.normalized() * 2.6
	linear_velocity = Vector3(v.x, linear_velocity.y, v.z)
	_step = move_toward(_step, 1.0 if v.length() > 0.2 else 0.0, delta * 6.0)
	_vis.walk(_phase, _step)
	if dev:
		_digitar()


func _fly(delta: float) -> void:
	_air += delta
	_phase += delta * 22.0
	_vis.flail(_phase * 0.6)
	if not counted and global_position.z < WINDOW_Z:
		counted = true
		_pay()
	if counted and Game.fase > 0:   # sai flutuando devagar até a Terra (ou o buraco negro)
		var para := (Lua.ASTRO_POS - global_position).normalized()
		linear_velocity = linear_velocity.lerp(para * 15.0, delta * 0.8)
		angular_velocity *= 1.0 - delta * 0.6
	if not _landed and Game.fase == 0 and global_position.y < _chao():   # quicou no colchão lá embaixo
		_landed = true
		if Game.playing:
			Sfx.play("mola", -17.0, randf_range(0.85, 1.3))
	if counted:
		if _air > (9.0 if Game.fase > 0 else 5.0) or (_landed and _air > 1.0 and global_position.y < _chao() - 2.0):
			queue_free()
	elif _air > 1.6 and linear_velocity.length() < 1.0:
		_get_up()


func _pay() -> void:
	if prop or not Game.playing:
		return
	var cash := Game.fire_body(mult * (DEV_VALE if dev else 20.0 if gold else 1.0))
	get_tree().call_group("hud", "popup", "+$" + Game.fmt(cash), gold or dev)
	if dev:
		get_parent().travadinha(cash)
	Sfx.play("moeda", -9.0, 0.9 + 0.02 * mini(Game.combo, 30))   # sobe de tom junto com o combo
	if gold or dev or Game.combo % 50 == 0:
		Sfx.play("ouro", -5.0)
	if randf() < 0.12:
		Sfx.at("vidrinho", global_position)
	if randf() < 0.55:
		Sfx.scream(self, _woman)


func launch(v: Vector3, m := 1.0) -> void:
	if boneco or _imune():
		return
	if _destaque:
		_destaque.soltar()
	mult = m
	lure = Vector3.INF
	flying = true
	_air = 0.0
	axis_lock_angular_x = false
	axis_lock_angular_y = false
	axis_lock_angular_z = false
	linear_velocity = v
	if Game.fase > 0:
		gravity_scale = 0.3
	angular_velocity = Vector3(randf_range(-9, 9), randf_range(-5, 5), randf_range(-9, 9))
	_falar()
	if rastro and get_tree().get_nodes_in_group("rastros").size() < 7:
		_fazer_rastro()


## Fumacinha atrás de quem levou um chute.
func _fazer_rastro() -> void:
	var p := CPUParticles3D.new()
	var m := SphereMesh.new()
	m.radius = 0.16
	m.height = 0.32
	m.radial_segments = 8
	m.rings = 4
	m.material = Build.mat(Color("ffd84d") if gold else Color("fff6e4"), 1.0, 0.25)
	p.mesh = m
	p.amount = 16
	p.lifetime = 0.55
	p.local_coords = false
	p.gravity = Vector3(0, 0.8, 0)
	p.spread = 180.0
	p.initial_velocity_max = 0.6
	p.scale_amount_curve = Machine._fade()
	add_child(p)
	p.add_to_group("rastros")
	get_tree().create_timer(1.1).timeout.connect(func() -> void:
		if is_instance_valid(p):
			p.emitting = false
			p.remove_from_group("rastros"))


func _falar() -> void:
	_label.visible = dev or randf() < 0.3
	var falas: Array = FALAS_DEV if dev else LINES_LUA if Game.fase > 0 else (FALAS[quem] if FALAS.has(quem) and randf() < 0.6 else LINES)
	_label.text = falas.pick_random()
	_label.font_size = 46
	_label.modulate = Color("23264a")
	_label.outline_size = 0
	_label.render_priority = 3
	if _balao == null:
		_balao = Sprite3D.new()
		_balao.texture = load("res://assets/ui/balao.png")
		_balao.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_balao.pixel_size = 0.004
		_balao.render_priority = 1
		_balao.offset = Vector2(0, -12)
		add_child(_balao)
	_balao.position = _label.position
	_balao.visible = _label.visible
	_balao.scale = Vector3(maxf(0.55, Ui.black.get_string_size(_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 46).x / 285.0), 0.8, 1.0)
	_label.visibility_range_end = 30.0


## Máquina nenhuma demite o programador: ele que fez as máquinas.
func _imune() -> bool:
	return dev and not rastro and global_position.z > WINDOW_Z + 0.25


## Vento contínuo (turbina e soprador): tira do chão e acelera.
func blow(accel: Vector3, delta: float) -> void:
	if boneco or held or counted or _imune():
		return
	if not flying:
		launch(accel * 0.18 + Vector3(0, 2.2, 0))
	elif linear_velocity.length() < 26.0:
		linear_velocity += accel * delta


## Uma máquina pega o funcionário e leva até um ponto preso nela.
func carry(anchor: Node3D, at: Vector3, time: float, shrink := 1.0) -> void:
	if boneco or dev:
		return
	held = true
	freeze = true
	collision_layer = 0
	_anchor = anchor
	_hold = at
	_from = global_position
	_k = 0.0
	_dur = time
	_shrink = shrink
	_label.visible = false
	if _balao:
		_balao.visible = false


func _carried(delta: float) -> void:
	if not is_instance_valid(_anchor):
		queue_free()
		return
	_k = minf(_k + delta / _dur, 1.0)
	var to := _anchor.to_global(_hold)
	global_position = _from.lerp(to, _k * _k * (3.0 - 2.0 * _k)) + Vector3(0, sin(_k * PI) * 1.4, 0)
	_vis.scale = Vector3.ONE * lerpf(1.0, _shrink, _k)
	_phase += delta * 22.0
	_vis.flail(_phase * 0.6)
	if _abducted and _k >= 1.0:
		counted = true
		_pay()
		queue_free()


func release(pos: Vector3, v: Vector3, m: float) -> void:
	if boneco:
		return
	held = false
	freeze = false
	collision_layer = 2
	global_position = pos
	_vis.scale = Vector3.ONE
	launch(v, m)


var _abducted := false
func abduct(ship: Node3D, m: float) -> void:
	if boneco or dev:
		return
	mult = m
	_abducted = true
	carry(ship, Vector3(0, -0.6, 0), 1.3, 0.25)


## Altura em que ele cai em cima do colchão ou da pilha.
func _chao() -> float:
	var m := get_parent()
	return m.fora.position.y - 45.0 + maxf(4.9, m.pilha.altura(global_position.x, global_position.z) + 0.5)


func _get_up() -> void:
	flying = false
	if dev:
		rastro = false
		_destaque.queue_free()
		_destaque = Programador.new()
		_destaque.position.y = -0.85
		add_child(_destaque)
	gravity_scale = 1.0
	mult = 1.0
	wing = clampi(roundi(-global_position.x / 20.2), 0, Game.wings() - 1)
	global_transform = Transform3D(Basis.IDENTITY, Vector3(global_position.x, 0.9, global_position.z))
	angular_velocity = Vector3.ZERO
	axis_lock_angular_x = true
	axis_lock_angular_y = true
	axis_lock_angular_z = true
	_falar()
	_label.visible = true
	_balao.visible = true
	_balao.scale.x = 0.55
	_label.text = "Ufa..."
	_pick()

class_name Intro
extends Node3D
## Abertura em 6 tomadas, animada por código no próprio cenário. Espaço, Enter, Esc ou clique pulam.

const SHOTS := [5.6, 6.0, 4.6, 12.4, 7.4, 3.0, 3.6]   # duração de cada tomada
var shots := SHOTS
var main: Node3D
var auto := true        # os testes param o relógio e escolhem o instante
var t := 0.0
var _shot := -1
var _cam: Camera3D
var _set: Node3D
var _boss: Rig
var _vic: Rig
var _cake: Node3D
var _phone: Node3D
var _desk: Node3D
var _hand: Node3D
var _glass: MeshInstance3D
var _extras: Array = []
var _ui: CanvasLayer
var _cap: PanelContainer
var _who: Label
var _say: Label
var _flash: ColorRect
var _logo: TextureRect
var _said := ""
var _chars := 0.0
var _voice := 0
var _done: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_cam = Camera3D.new()
	_cam.far = 700
	add_child(_cam)
	_cam.make_current()
	_set = Node3D.new()
	add_child(_set)
	_boss = Rig.make("chefe")
	_vic = Rig.make("cleber")
	for r: Rig in [_boss, _vic]:
		add_child(r)
	_cake = _obj("bolo", _set)
	var desk := _obj("mesa", _set)
	desk.position = Vector3(0, 0, 9.0)
	desk.rotation.y = PI
	_desk = desk
	_phone = _obj("telefone", _set)
	_phone.position = Vector3(-0.42, 0.78, 8.72)
	_phone.rotation.y = PI + 0.25
	_hand = _obj("fone", _phone)
	_glass = Build.box(self, Vector3(5.9, 3.5, 0.03), Vector3(0, 1.85, -14.0), null)
	var gm := Build.mat(Color(0.72, 0.9, 1.0, 0.25), 0.05)
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_glass.material_override = gm
	for i in 7:
		var r := Rig.make(["paula_leve", "jorge_leve", "sandra_leve", "cleber_leve", "paula_leve", "sandra_leve", "jorge_leve"][i])
		add_child(r)
		_extras.append(r)
	_build_ui()
	Sfx.music("elevador")


func _obj(id: String, parent: Node) -> Node3D:
	var n := (load("res://assets/modelos/%s.glb" % id) as PackedScene).instantiate() as Node3D
	parent.add_child(n)
	return n


func _build_ui() -> void:
	_ui = CanvasLayer.new()
	_ui.layer = 4
	add_child(_ui)
	for top: bool in [true, false]:
		var b := ColorRect.new()
		b.color = Color("0d0f1e")
		_ui.add_child(b)
		b.anchor_right = 1.0
		b.anchor_top = 0.0 if top else 1.0
		b.anchor_bottom = b.anchor_top
		b.offset_top = 0.0 if top else -74.0
		b.offset_bottom = 74.0 if top else 0.0
	_cap = Ui.card(Color(0.106, 0.122, 0.227, 0.94), 22)
	_ui.add_child(_cap)
	_cap.anchor_left = 0.5
	_cap.anchor_right = 0.5
	_cap.anchor_top = 1.0
	_cap.anchor_bottom = 1.0
	_cap.offset_top = -96
	_cap.offset_bottom = -96
	_cap.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_cap.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var v := Ui.vbox(0)
	_cap.add_child(v)
	_who = Ui.label("", 17, Ui.YELLOW)
	v.add_child(_who)
	_say = Ui.label("", 28)
	v.add_child(_say)
	_cap.visible = false
	var skip := Ui.hbox(8)
	_ui.add_child(skip)
	skip.anchor_left = 1.0
	skip.anchor_right = 1.0
	skip.anchor_top = 1.0
	skip.anchor_bottom = 1.0
	skip.offset_left = -24
	skip.offset_right = -24
	skip.offset_top = -52
	skip.offset_bottom = -20
	skip.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	skip.add_child(Ui.key("Espaço", 14))
	skip.add_child(Ui.label("pular", 16))
	_logo = TextureRect.new()
	_logo.texture = load("res://assets/ui/logo.png")
	_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo.visible = false
	_ui.add_child(_logo)
	_logo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash = ColorRect.new()
	_flash.color = Color(1, 1, 1, 0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_flash)
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _input(e: InputEvent) -> void:
	var key: bool = e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_ESCAPE]
	if t > 0.4 and (key or (e is InputEventMouseButton and e.pressed)):
		get_viewport().set_input_as_handled()
		finish()


func finish() -> void:
	set_process(false)
	set_process_input(false)
	queue_free()
	_fim()


func _fim() -> void:
	main.cinema(false)
	main.intro_done()


func _process(delta: float) -> void:
	if auto:
		seek(t + minf(delta, 0.05), delta)


## Leva a cena para o instante dado.
func seek(to: float, delta := 0.016) -> void:
	t = to
	var u := t
	var n := 0
	while n < shots.size() and u >= shots[n]:
		u -= shots[n]
		n += 1
	if n >= shots.size():
		finish()
		return
	if n != _shot:
		_shot = n
		_said = ""
		_cap.visible = false
		_done.clear()
		_enter(n)
	_flash.color.a = move_toward(_flash.color.a, 0.0, delta * 2.2)
	_play_shot(n, u)
	_type(delta)


func _play_shot(n: int, u: float) -> void:
	call("_s%d" % n, u)


func _enter(n: int) -> void:
	main.cinema(n in [0, 5, 6])
	for r: Rig in _extras:
		r.visible = n < 2
	_set.visible = n >= 1
	_desk.position.x = 1.15 if n == 3 else 0.0
	_phone.position.x = 0.73 if n == 3 else -0.42
	_desk.visible = n < 4
	_phone.visible = n < 4
	_boss.visible = n in [2, 3, 4]
	_vic.visible = n in [4, 5]
	_cake.visible = n in [1, 4, 5]
	_cake.scale = Vector3.ONE
	_glass.visible = n < 5
	_cam.fov = 45
	_cam.h_offset = 0.0
	_cam.v_offset = 0.0


## Dispara algo uma única vez dentro da tomada.
func _once(id: String, when: bool) -> bool:
	if not when or _done.has(id):
		return false
	_done[id] = true
	return true


func _talk(who: String, line: String, voice := -1) -> void:
	var k := who + line
	if _said == k:
		return
	_said = k
	_who.text = who
	_who.visible = who != ""
	_say.text = line
	_say.visible_characters = 0
	_chars = 0.0
	_voice = voice
	_cap.visible = line != ""
	_cap.reset_size()


func _type(delta: float) -> void:
	if not _cap.visible or _say.visible_characters >= _say.text.length():
		return
	var before := int(_chars)
	_chars += delta * 34.0
	_say.visible_characters = int(_chars)
	if _voice >= 0 and int(_chars) / 3 != before / 3:
		Sfx.play("fala", 0.0, [0.75, 0.55, 1.3, 1.0][_voice] * randf_range(0.92, 1.1))


func _look(from: Vector3, to: Vector3) -> void:
	_cam.position = from
	_cam.look_at(to)


static func _e(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)


## 1: a cidade e a sede.
func _s0(u: float) -> void:
	var k := _e(u / 5.6)
	var cx := 0.0 if main._sede_id in ["sede0", "sede1"] else -18.0
	_look(Vector3(cx + 62, 40, -100).lerp(Vector3(cx + 22, 9, -52), k), Vector3(cx, 2, -10).lerp(Vector3(cx, 1.5, -12), k))
	_cam.fov = 50
	if u > 0.7:
		_talk("", "Segunda-feira, 8h da manhã. Sede da Tchau S.A.")


## 2: o escritório feliz.
func _s1(u: float) -> void:
	_look(Vector3(-3.6 + u * 0.35, 1.75, 3.2), Vector3(0.6 + u * 0.12, 1.15, -5.0))
	_cam.fov = 52
	for i in 5:   # gente passando
		var r: Rig = _extras[i + 2]
		var dir := 1.0 if i % 2 else -1.0
		r.position = Vector3(dir * (u * 1.5 - 5.0) + i * 0.8 - 1.0, 0, -4.2 - i * 1.7)
		r.rotation.y = PI / 2 * dir
		r.walk(u * 6.0 + i, 1.0)
	var a: Rig = _extras[0]
	var b: Rig = _extras[1]
	a.position = Vector3(0.1, 0, -1.6)
	a.rotation.y = 0.75
	b.position = Vector3(1.55, 0, -1.3)
	b.rotation.y = -0.95
	for r: Rig in [a, b]:
		r.walk(0.0, 0.0)
	a.turn("armR", -1.1 + sin(u * 7.0) * 0.25, 0.0, 0.2)
	a.turn("foreR", -0.7)
	a.turn("head", sin(u * 6.0) * 0.08, 0.1, sin(u * 3.0) * 0.08)
	b.turn("head", sin(u * 5.0) * 0.1, 0.0, 0.1)
	b.position.y = absf(sin(u * 7.0)) * 0.03
	_cake.position = Vector3(0.85, 0.0, -1.35)
	_cake.visible = false
	if u > 0.3:
		_talk("PAULA", "Adoro trabalhar aqui. Somos uma família!", 2) if u < 3.1 else _talk("JORGE", "Falta só um mês pra eu me aposentar!", 0)


## 3: o telefone vermelho.
func _s2(u: float) -> void:
	if _once("para", u >= 0.0):
		Sfx.music("", 0.15)
	_pose_boss(0.0)
	_look(Vector3(-0.75, 1.32 - u * 0.03, 7.45 + u * 0.09), Vector3(-0.42, 0.88, 8.75))
	for i in 3:
		if _once("ring%d" % i, u > 0.25 + i * 1.35):
			Sfx.play("telefone", -2.0)
	var on := fmod(u - 0.25, 1.35) < 0.9 and u > 0.25
	_hand.position = Vector3(0, 0.135 + (absf(sin(u * 40.0)) * 0.018 if on else 0.0), 0.02)
	_hand.rotation = Vector3(0, 0, sin(u * 55.0) * 0.07 if on else 0.0)
	_phone.position.x = -0.42 + (sin(u * 60.0) * 0.004 if on else 0.0)
	if u > 1.0:
		_talk("", "Até que o telefone vermelho tocou.")


func _pose_boss(u: float) -> void:
	_boss.position = Vector3(0.0, 0, 9.95)
	_boss.rotation.y = PI
	_boss.walk(0.0, 0.0)
	_boss.turn("head", sin(u * 2.0) * 0.03, sin(u * 0.9) * 0.05, 0.0)


## 4: a ordem do conselho.
func _s3(u: float) -> void:
	_pose_boss(u)
	_boss.turn("armR", -0.75, 0.0, -0.35)
	_boss.turn("foreR", -1.95, 0.0, 0.25)
	_hand.global_position = Vector3(0.37, 1.41, 9.8)
	_hand.global_rotation = Vector3(0.0, PI / 2, PI / 2)
	var k := _e(u / 11.0)
	_look(Vector3(-0.55, 1.5, 7.0).lerp(Vector3(-0.08, 1.52, 8.55), k), Vector3(0.05, 1.42, 9.9))
	_cam.fov = 40
	if u < 3.2:
		_talk("CONSELHO", "O lucro caiu 0,01%. Demita todo mundo.", 1)
	elif u < 5.4:
		_talk("CHEFE", "Todo mundo quem, senhor?", 0)
	elif u < 8.4:
		_talk("CONSELHO", "Um milhão de pessoas. Até sexta.", 1)
	else:
		_talk("CHEFE", "...pode deixar comigo.", 0)
		_boss.turn("head", 0.16 * _e((u - 8.6) * 2.0), 0.0, 0.0)
		if _once("dun", u > 8.5):
			Sfx.play("suspense")


## 5: o bolo.
func _s4(u: float) -> void:
	var kick := 5.0
	_vic.position = Vector3(0, 0, -12.3)
	_vic.rotation.y = 0.0
	_vic.walk(0.0, 0.0)
	_vic.turn("armL", -0.85, 0.0, -0.75)
	_vic.turn("armR", -0.85, 0.0, 0.75)
	_vic.turn("foreL", -0.75, 0.0, -0.1)
	_vic.turn("foreR", -0.75, 0.0, 0.1)
	_vic.turn("head", sin(u * 5.0) * 0.05, 0.0, sin(u * 3.0) * 0.09)
	_vic.position.y = absf(sin(u * 5.0)) * 0.03
	_cake.position = _vic.position + Vector3(0, 0.86, 0.44)
	_cake.rotation = Vector3.ZERO
	var w := clampf(u / 3.6, 0.0, 1.0)
	_boss.position = Vector3(0.05, 0, lerpf(-4.5, -11.15, w))
	_boss.rotation.y = PI
	_boss.walk(u * 8.0, 1.0 if w < 1.0 else 0.0)
	_look(Vector3(4.2, 1.35, -9.3).lerp(Vector3(3.3, 1.2, -10.7), _e(u / 5.0)), Vector3(0, 1.05, -11.8))
	_cam.fov = 44
	if u < 3.9:
		_talk("CLÉBER", "Chefe! Eu fiz um bolo pro seu aniver...", 3)
	else:
		_talk("", "")
	if u > 3.9:   # puxa a perna para trás e chuta
		var back := _e((u - 3.9) / 0.8)
		var hit := _e((u - kick + 0.14) / 0.14)
		_boss.turn("legR", 0.85 * back - 2.35 * hit)
		_boss.turn("shinR", 1.1 * back * (1.0 - hit))
		_boss.turn("spine", 0.18 * back - 0.5 * hit)
		_boss.turn("armL", -0.8 * back, 0.0, 0.4 * back)
		_boss.turn("armR", 0.8 * back, 0.0, -0.4 * back)
	if u >= kick:
		if _once("hit", true):
			Sfx.play("chute_forte")
			Sfx.play("ai", -3.0)
			main.puff(Vector3(0, 0.9, -11.9), Ui.YELLOW, 14, 0.08)
			main.puff(Vector3(0, 0.9, -11.9), Color("fff3dc"), 12, 0.11)
			_flash.color.a = 0.75
		var f := (u - kick) * 0.55        # câmera lenta
		_vic.position = Vector3(0, 0.35 + 2.0 * f - 1.2 * f * f, -12.3 - 3.4 * f)
		_vic.rotation = Vector3(-1.15 * _e(f * 1.6), 0, 0.2 * f)
		_vic.flail(u * 13.0)
		_cake.position = Vector3(0.25 * f, 1.3 + 2.1 * f - 2.0 * f * f, -11.8 - 1.7 * f)
		_cake.rotation = Vector3(2.6 * f, 0.6 * f, 1.4 * f)
		_cam.h_offset = randf_range(-1, 1) * maxf(0.0, 0.05 - f * 0.12)
		_cam.v_offset = randf_range(-1, 1) * maxf(0.0, 0.05 - f * 0.12)
		if _once("vidro", _vic.position.z < -13.45):
			Sfx.play("vidro")
			_shards()
			_glass.visible = false


func _shards() -> void:
	var p := CPUParticles3D.new()
	var m := PrismMesh.new()
	m.size = Vector3(0.28, 0.36, 0.015)
	var mt := Build.mat(Color(0.8, 0.95, 1.0, 0.65), 0.05, 0.25)
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.material = mt
	p.mesh = m
	p.amount = 110
	p.one_shot = true
	p.explosiveness = 1.0
	p.lifetime = 2.4
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(2.4, 1.4, 0.05)
	p.direction = Vector3(0, 0.25, -1)
	p.spread = 45.0
	p.initial_velocity_min = 1.5
	p.initial_velocity_max = 6.0
	p.gravity = Vector3(0, -3.5, 0)
	p.angular_velocity_min = -400.0
	p.angular_velocity_max = 400.0
	p.particle_flag_rotate_y = true
	p.scale_amount_min = 0.3
	p.scale_amount_max = 1.2
	p.position = Vector3(0, 1.8, -14.0)
	add_child(p)
	p.emitting = true


## 6: visto da rua, voando na direção da câmera.
func _s5(u: float) -> void:
	if _once("vidro2", true):
		_shards()
		Sfx.scream(_vic, false, 5.0)
	var f := u / 3.0
	_look(Vector3(1.6, 2.6, -31.0), Vector3(0.0, 2.2, -14.0))
	_cam.fov = 50
	_vic.position = Vector3(0.0, 1.2, -14.6).lerp(Vector3(1.45, 1.55, -30.0), pow(f, 1.25)) + Vector3(0, sin(f * PI) * 2.1, 0)
	_vic.rotation = Vector3(f * 5.0, PI, sin(f * 5.0) * 0.5)
	_vic.flail(u * 15.0)
	_cake.position = Vector3(0.6, 1.8, -15.0).lerp(Vector3(2.7, 2.4, -29.0), f) + Vector3(0, sin(f * PI) * 2.8, 0)
	_cake.rotation = Vector3(f * 9.0, f * 4.0, f * 6.0)
	if _once("branco", u > 2.82):
		_flash.color.a = 1.0


## 7: o título.
func _s6(u: float) -> void:
	if _once("titulo", true):
		_logo.visible = true
		_flash.color.a = 1.0
		Sfx.play("titulo")
		Sfx.music("elevador")
	_look(Vector3(9.5, -0.6, -33.0), Vector3(7.4, 2.4, -14))
	_cam.fov = 52
	_logo.pivot_offset = _logo.size / 2
	var k := clampf(u / 0.28, 0.0, 1.0)
	_logo.scale = Vector2.ONE * (lerpf(2.6, 0.92, k * k) + (0.05 * exp(-(u - 0.28) * 7.0) * cos((u - 0.28) * 34.0) if u > 0.28 else 0.0))
	_logo.position = Vector2(randf_range(-7, 7), randf_range(-7, 7)) * exp(-u * 5.0)

class_name Player
extends CharacterBody3D

const START := Vector3(3.0, 0.1, 5.0)
const SENS := 0.0022

var cam: Camera3D
var frozen := false   # usado pelos testes
var ejected := false
var _leg: Node3D
var _cool := 0.0
var _repeat := 0.0
var _shake := 0.0
var _ray: RayCast3D
var _t := 0.0
var _gun: Node3D
var _stride := 0.0
var bomb_cool := 0.0
var _perna_t := -1
var _conselho: Array = []


func _ready() -> void:
	collision_layer = 4
	collision_mask = 1 | 8
	var c := CollisionShape3D.new()
	var s := CapsuleShape3D.new()
	s.radius = 0.35
	s.height = 1.8
	c.shape = s
	c.position.y = 0.9
	add_child(c)
	cam = Camera3D.new()
	cam.position.y = 1.65
	cam.fov = 80
	cam.far = 600
	add_child(cam)
	_ray = RayCast3D.new()
	_ray.target_position = Vector3(0, 0, -4)
	_ray.collision_mask = 1
	cam.add_child(_ray)
	_leg = Node3D.new()
	_leg.position = Vector3(0.2, -0.8, 0.15)
	cam.add_child(_leg)
	_leg.visible = false
	_gun = (load("res://assets/modelos/soprador.glb") as PackedScene).instantiate() as Node3D
	_gun.position = Vector3(0.34, -0.36, -0.42)
	_gun.rotation = Vector3(0.04, PI + 0.08, 0)
	_gun.scale = Vector3.ONE * 0.62
	_gun.visible = false
	cam.add_child(_gun)
	position = START


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-e.relative.x * SENS * Config.sensibilidade)
		cam.rotation.x = clampf(cam.rotation.x - e.relative.y * SENS * Config.sensibilidade, -1.45, 1.45)
	elif e is InputEventMouseButton and e.pressed and not frozen and not ejected:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE and not frozen and not ejected:
		get_parent().pause()


## Troca o modelo da perna conforme o nível do chute.
func _perna() -> void:
	var t := Game.perna()
	if t == _perna_t:
		return
	if _perna_t >= 0 and t > _perna_t and not frozen:
		get_parent().hud.toast("PERNA NOVA: " + Game.uname("kick"), Game.uicon("kick"))
		Sfx.play("novo")
	_perna_t = t
	for c in _leg.get_children():
		c.queue_free()
	var m := (load("res://assets/modelos/%s.glb" % ["perna_chefe", "perna_bota", "perna_robo", "perna_gigante", "perna_nuclear"][t]) as PackedScene).instantiate() as Node3D
	m.rotation.y = PI
	m.scale = Vector3.ONE * [1.0, 1.05, 1.1, 1.5, 1.25][t]
	_leg.add_child(m)


func looking_at() -> Station:
	return _ray.get_collider() as Station


func _physics_process(delta: float) -> void:
	_perna()
	_cool -= delta
	_repeat -= delta
	bomb_cool -= delta
	_gun.visible = false
	_shake = move_toward(_shake, 0.0, delta * 0.25)
	cam.h_offset = randf_range(-_shake, _shake)
	cam.v_offset = randf_range(-_shake, _shake)
	cam.fov = lerpf(cam.fov, 80.0, delta * 8.0)
	velocity.y -= 18.0 * delta
	if ejected:
		_t += delta
		for c: Array in _conselho:
			var r := c[0] as Rig
			if _t < c[2]:
				r.walk(0.0, 0.0)
				continue
			if not r.has_meta("foi"):
				r.set_meta("foi", true)
				Sfx.at("luva", r.global_position)
				Sfx.scream(r, false, 3.0)
				get_parent().impact(r.global_position + Vector3(0, 1, 0), true)
			r.position += c[1] * delta
			c[1] = (c[1] as Vector3).lerp((Lua.ASTRO_POS - r.global_position).normalized() * 16.0, delta * 0.5)
			r.rotation += Vector3(-1.4, 0.5, 0.0) * delta
			r.flail(_t * 13.0)
		return
	var active := not frozen and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	var dir := Vector3.ZERO
	if active:
		dir.x = float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
		dir.z = float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
		dir = (global_basis * dir).normalized() * (8.5 if Input.is_physical_key_pressed(KEY_SHIFT) else 5.5)
		if Input.is_physical_key_pressed(KEY_SPACE) and is_on_floor():
			velocity.y = 6.5
			Sfx.play("pulo")
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			kick()
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			blow(delta)
		if Input.is_physical_key_pressed(KEY_Q):
			throw_meeting()
		if Input.is_physical_key_pressed(KEY_E):
			if _repeat <= 0.0 and looking_at():
				looking_at().press()
				_repeat = 0.22
	velocity.x = move_toward(velocity.x, dir.x, delta * 60.0)
	velocity.z = move_toward(velocity.z, dir.z, delta * 60.0)
	var fall := velocity.y
	move_and_slide()
	if is_on_floor():
		if fall < -4.0:
			Sfx.play("cair")
		_stride += Vector2(velocity.x, velocity.z).length() * delta
		if _stride > 2.3:
			_stride = 0.0
			Sfx.play("passo")
	# quanto mais perto da janela, mais se ouve a rua
	if Game.fase == 0:
		Sfx.hold("cidade", clampf(remap(position.z, -13.0, 8.0, 2.0, -14.0), -14.0, 2.0))


func kick() -> void:
	if _cool > 0.0:
		return
	_cool = 0.42
	Sfx.play("vento_pe", -3.0)
	_leg.visible = true
	_leg.rotation.x = -1.1
	var tw := create_tween()
	tw.tween_property(_leg, "rotation:x", 0.35, 0.09)
	tw.tween_property(_leg, "rotation:x", -1.2, 0.22)
	tw.tween_callback(func() -> void: _leg.visible = false)
	var fwd := -global_basis.z
	var hits: int = get_parent().golpe(global_position, fwd)
	Rede.chutou(global_position, fwd)
	if hits > 0:
		Sfx.play("chute_forte" if hits > 3 else "chute", -1.0)
		_efeito_perna()
		if randf() < 0.5:
			Sfx.play("ai", -7.0, randf_range(0.9, 1.25))
		_shake = minf(0.03 + hits * 0.008, 0.09)
		cam.fov = 86.0


## Cada perna bate de um jeito.
func _efeito_perna() -> void:
	var at := cam.global_position - global_basis.z * 1.6 + Vector3(0, -0.6, 0)
	match Game.perna():
		1:
			Sfx.play("bota")
		2:
			Sfx.play("perna_robo")
			get_parent().puff(at, Color("4fe3ff"), 10, 0.08)
		3:
			Sfx.play("pezao")
			_shake = maxf(_shake, 0.06)
			get_parent().puff(at, Color("e9d8bd"), 14, 0.22)
		4:
			Sfx.play("nuclear", -2.0)
			_shake = maxf(_shake, 0.09)
			get_parent().puff(at - global_basis.z, Color("ffb02e"), 18, 0.32)
			get_parent().puff(at - global_basis.z + Vector3(0, 0.6, 0), Color("b6ff6a"), 12, 0.2)


func shake(v: float) -> void:
	_shake = maxf(_shake, v)


## Soprador: empurra todo mundo na frente enquanto o botão direito estiver apertado.
func blow(delta: float) -> void:
	var l := Game.lv("blower")
	if l == 0:
		return
	_gun.visible = true
	_gun.position = Vector3(0.34, -0.36, -0.42) + Vector3(randf(), randf(), randf()) * 0.012
	Sfx.hold("soprador")
	var fwd := -global_basis.z
	if Game.espelho:
		Rede.soprou(global_position, fwd, delta)
	else:
		get_parent().sopro(global_position, fwd, delta)


func throw_meeting() -> void:
	if Game.lv("meeting") == 0 or bomb_cool > 0.0:
		return
	bomb_cool = Game.meeting_cooldown()
	Sfx.play("rosquinha")
	var de := cam.global_position - cam.global_basis.z * 0.8
	var v := -cam.global_basis.z * 10.0 + Vector3(0, 2.5, 0)
	get_parent().meeting(de, v)
	Rede.reuniao(de, v)


## Final: o chefe demite o conselho inteiro.
func eject() -> void:
	ejected = true
	_leg.visible = false
	velocity = Vector3.ZERO
	position = Vector3(1.0, 0.1, -3.0)
	rotation.y = 0.1
	cam.rotation = Vector3(0.03, 0, 0)
	_t = 0.0
	for i in 5:
		var r := Rig.make(["marcos", "chefe_b", "chefe_c", "sandra", "chefe_d"][i])
		get_parent().add_child(r)
		r.position = Vector3(-3.0 + i * 1.6, 0.3, -9.5 - (i % 2) * 0.8)
		_conselho.append([r, Vector3((i - 2) * 0.5, 5.0 + randf() * 1.5, -8.0 - randf() * 2.0), 0.7 + i * 0.35])
	Sfx.play("luva")
	Sfx.play("aplauso", -5.0)


func come_back() -> void:
	ejected = false
	for c: Array in _conselho:
		(c[0] as Node).queue_free()
	_conselho.clear()
	collision_mask = 1 | 8
	velocity = Vector3.ZERO
	position = START
	cam.rotation = Vector3.ZERO

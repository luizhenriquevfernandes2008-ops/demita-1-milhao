extends Node3D
## Vitrine dos modelos: setas trocam, arrastar gira, roda aproxima.

const NAMES := ["cena", "chefe", "cleber", "sandra", "jorge", "paula", "mesa", "cadeira", "totem", "luva", "janela",
	"elevador", "esteira", "copiadora", "bebedouro", "arquivo", "divisoria", "planta", "lixeira", "relogio", "luminaria", "perna_chefe"]
var _i := 0
var _holder: Node3D
var _cam := Camera3D.new()
var _label := Label.new()
var _yaw := 0.4
var _pitch := 0.15
var _dist := 3.0
var _center := Vector3.ZERO


func _ready() -> void:
	Game.save_enabled = false
	Game.set_process(false)
	var env := Environment.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color("4a9be8")
	sm.sky_horizon_color = Color("d9efff")
	sm.ground_horizon_color = Color("d9efff")
	sm.ground_bottom_color = Color("9cc4e0")
	env.sky = Sky.new()
	env.sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff1e2")
	env.ambient_light_energy = 0.62
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 1.6
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.12
	env.adjustment_contrast = 1.04
	env.ssao_enabled = true
	env.glow_enabled = false
	env.glow_intensity = 0.3
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	_light(Vector3(-38, 150, 0), Color("ffedcf"), 1.7, true)
	_light(Vector3(-35, -40, 0), Color("dfe9ff"), 0.6, false)
	_cam.fov = 45
	add_child(_cam)
	var ui := CanvasLayer.new()
	add_child(ui)
	_label.position = Vector2(24, 18)
	_label.add_theme_font_size_override("font_size", 26)
	_label.add_theme_color_override("font_outline_color", Color("22304a"))
	_label.add_theme_constant_override("outline_size", 8)
	ui.add_child(_label)
	show_model(0)


func _light(rot: Vector3, c: Color, e: float, shadow: bool) -> void:
	var l := DirectionalLight3D.new()
	l.rotation_degrees = rot
	l.light_color = c
	l.light_energy = e
	l.shadow_enabled = shadow
	add_child(l)


func put(id: String, pos := Vector3.ZERO, deg := 0.0) -> Node3D:
	var n := (load("res://assets/modelos/%s.glb" % id) as PackedScene).instantiate() as Node3D
	n.position = pos
	n.rotation_degrees.y = deg
	_holder.add_child(n)
	return n


## Baixa os braços da pose de modelagem.
func relax(n: Node3D) -> void:
	var sk := n.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	for s: Array in [["armL", -38.0], ["armR", 38.0]]:
		var b := sk.find_bone(s[0])
		var g := sk.get_bone_global_rest(b).basis
		var r := Basis(Vector3.BACK, deg_to_rad(s[1]))
		sk.set_bone_pose_rotation(b, (sk.get_bone_rest(b).basis * (g.inverse() * r * g)).get_rotation_quaternion())


func show_model(i: int) -> void:
	_i = posmod(i, NAMES.size())
	if _holder:
		_holder.free()
	_holder = Node3D.new()
	add_child(_holder)
	var id: String = NAMES[_i]
	_label.text = "%s   (%d/%d)\n← → trocar   arrastar: girar   roda: zoom" % [id, _i + 1, NAMES.size()]
	if id == "cena":
		_scene()
		return
	var n := put(id)
	if n.find_children("*", "Skeleton3D", true, false).size() > 0:
		relax(n)
	var box := AABB()
	for m: Node in n.find_children("*", "MeshInstance3D", true, false):
		var a := (m as MeshInstance3D).global_transform * (m as MeshInstance3D).get_aabb()
		box = a if box.size == Vector3.ZERO else box.merge(a)
	_center = box.get_center()
	_dist = box.size.length() * 1.4
	_yaw = 0.4
	_pitch = 0.15


func _scene() -> void:
	put("sala")
	for x: float in [-6.35, 0.0, 6.35]:
		put("janela", Vector3(x, 0, -14))
	put("elevador", Vector3(0, 0, 13.95), 180)
	for i in 11:
		put("esteira", Vector3(0, 0, 11.0 - i * 2.0), 180)
	for i in 5:
		put("mesa", Vector3(-6.6, 0, -11.0 + i * 4.4), -90)
		put("cadeira", Vector3(-7.7, 0, -11.0 + i * 4.4), 75)
		put("luminaria", Vector3(-5, 4.68, -11.0 + i * 5.0))
		put("luminaria", Vector3(5, 4.68, -11.0 + i * 5.0))
	for i in 4:
		put("totem", Vector3(9.3, 0, -10.5 + i * 3.0), -90)
	put("arquivo", Vector3(9.4, 0, 3), -90)
	put("copiadora", Vector3(9.3, 0, 5), -90)
	put("bebedouro", Vector3(9.4, 0, 6.6), -90)
	put("planta", Vector3(3.4, 0, -13))
	put("planta", Vector3(-3.4, 0, -13), 70)
	put("lixeira", Vector3(-5.2, 0, -9.5))
	put("luva", Vector3(5, 1.3, 9), 180)
	var who := ["cleber", "sandra", "jorge", "paula"]
	for i in 8:
		relax(put(who[i % 4], Vector3([3.2, -3.0, 4.6, 2.4, -4.0, 5.5, -2.6, 0.0][i], 0.1 if i == 7 else 0.0, -9.5 + i * 1.6), [20, -15, -30, 10, 30, -40, 0, 0][i]))
	relax(put("chefe", Vector3(0.6, 0.1, -10.5), -10))
	for z: float in [-10.0, -4.0, 2.0, 8.0]:
		var o := OmniLight3D.new()
		o.position = Vector3(0, 4.0, z)
		o.omni_range = 12.0
		o.light_energy = 1.0
		o.light_color = Color("ffe9c9")
		_holder.add_child(o)
	_center = Vector3(0, 1.3, -7)
	_dist = 9.0
	_yaw = 0.25
	_pitch = 0.12


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_yaw -= e.relative.x * 0.008
		_pitch = clampf(_pitch + e.relative.y * 0.006, -0.3, 1.4)
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: _dist *= 0.9
		if e.button_index == MOUSE_BUTTON_WHEEL_DOWN: _dist *= 1.1
	elif e is InputEventKey and e.pressed:
		if e.keycode == KEY_RIGHT: show_model(_i + 1)
		if e.keycode == KEY_LEFT: show_model(_i - 1)


func _process(_d: float) -> void:
	_cam.position = _center + Vector3(sin(_yaw) * cos(_pitch), sin(_pitch), cos(_yaw) * cos(_pitch)) * _dist
	_cam.look_at(_center)

class_name Lua
extends Node3D
## Cenário de fora na Lua (fase 1) e no centro da galáxia (fase 2).

const ASTRO_POS := Vector3(-20, 62, -330)
const Y := -45.0
var _terra: MeshInstance3D
var _disco: MeshInstance3D
var _jipes: Array = []


func montar(fase: int) -> void:
	for c in get_children():
		c.queue_free()
	_jipes.clear()
	if fase == 1:
		_terra = _bola(48.0, null)
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/terra.gdshader")
		_terra.material_override = m
		_solo()
	else:
		_bola(17.0, Build.mat(Color.BLACK, 1.0))
		var q := QuadMesh.new()
		q.size = Vector2(150, 150)
		for i in 2:   # disco de gás e o arco de luz por cima
			var m := ShaderMaterial.new()
			m.shader = load("res://shaders/buraco.gdshader")
			m.set_shader_parameter("forca", 1.0 if i == 0 else 0.4)
			var d := MeshInstance3D.new()
			d.mesh = q
			d.material_override = m
			d.position = ASTRO_POS
			d.rotation = Vector3(-PI / 2 + 0.42, 0, 0) if i == 0 else Vector3.ZERO
			d.scale = Vector3.ONE * (1.0 if i == 0 else 0.62)
			d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(d)
		var rng := RandomNumberGenerator.new()
		rng.seed = 3
		for i in 46:   # o prédio fica num pedaço de Lua cercado de pedras
			var p := _put("pedra_lua", Vector3(rng.randf_range(-190, 150), rng.randf_range(-70, 30), rng.randf_range(-260, -60)))
			p.scale = Vector3.ONE * rng.randf_range(3.0, 22.0)
			p.rotation = Vector3(rng.randf(), rng.randf(), rng.randf()) * TAU


func _bola(r: float, m: Material) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 64
	s.rings = 32
	return Build.add_mesh(self, s, ASTRO_POS, m)


func _solo() -> void:
	var s := SphereMesh.new()   # horizonte curvo e perto: é uma lua
	s.radius = 1100.0
	s.height = 2200.0
	s.radial_segments = 160
	s.rings = 120
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/lua.gdshader")
	Build.add_mesh(self, s, Vector3(-20, Y - 1100.0, -40), m).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	for i in 34:
		var x := rng.randf_range(-230, 190)
		var z := rng.randf_range(-300, -40)
		var c := _put("cratera", Vector3(x, _alt(x, z) - 0.2, z))
		c.scale = Vector3.ONE * rng.randf_range(0.8, 4.2)
	for i in 60:
		var x := rng.randf_range(-190, 150)
		var z := rng.randf_range(-240, -30)
		var p := _put("pedra_lua", Vector3(x, _alt(x, z), z))
		p.scale = Vector3.ONE * rng.randf_range(2.0, 9.0)
		p.rotation.y = rng.randf() * TAU
	for d: Array in [[-78, -92, 1.5], [-60, -118, 1.1], [44, -100, 1.7], [70, -140, 1.2], [-110, -150, 2.0]]:
		_put("domo", Vector3(d[0], _alt(d[0], d[1]), d[1])).scale = Vector3.ONE * d[2]
	for i in 5:
		_put("bandeira", Vector3(-46 + i * 13, _alt(-46 + i * 13, -46), -46)).scale = Vector3.ONE * 7.0
	for i in 5:
		var j := _put("jipe_lua", Vector3.ZERO)
		j.scale = Vector3.ONE * 2.0
		_jipes.append([j, -60.0 - i * 13.0, rng.randf_range(-120, 90), (1.0 if i % 2 else -1.0) * rng.randf_range(5, 10)])


func _alt(x: float, z: float) -> float:
	return Y - 1100.0 + sqrt(1100.0 * 1100.0 - (x + 20.0) * (x + 20.0) - (z + 40.0) * (z + 40.0))


func _put(id: String, pos: Vector3) -> Node3D:
	var n := (load("res://assets/modelos/%s.glb" % id) as PackedScene).instantiate() as Node3D
	n.position = pos
	add_child(n)
	for m: Node in n.find_children("*", "GeometryInstance3D", true, false):
		(m as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n


func _process(delta: float) -> void:
	if is_instance_valid(_terra) and Game.fase == 1:
		_terra.rotate_y(delta * 0.02)
	for j: Array in _jipes:
		j[2] = wrapf(j[2] + j[3] * delta, -150.0, 110.0)
		var n := j[0] as Node3D
		n.position = Vector3(j[2], _alt(j[2], j[1]) + absf(sin(j[2] * 0.5)) * 0.6, j[1])
		n.rotation = Vector3(0, -PI / 2 if j[3] > 0 else PI / 2, 0)

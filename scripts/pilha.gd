class_name Pilha
extends Node3D
## O progresso visto pela janela: monte de gente na Terra, anel em volta dela na Lua, braços da galáxia no fim.

const CENTRO := Vector2(-20, -62)
const CORES := ["2c6fbf", "e8a26c", "f2b92e", "262b45", "d6342c", "efe9d8", "7c3f94", "3c8f63"]
const ASTRO := ["f3f4f7", "ff8a3d", "ffd23f", "dfe6f2"]
var topo := 0.0
var raio := 30.0
var _mat_monte := ShaderMaterial.new()
var _mat_gente := ShaderMaterial.new()
var _gente: MultiMeshInstance3D
var _chao: MeshInstance3D
var _anel: MultiMeshInstance3D
var _fase := -1
var _f := -1.0


func _ready() -> void:
	_mat_monte.shader = load("res://shaders/monte.gdshader")
	_mat_gente.shader = load("res://shaders/gente.gdshader")
	var pl := PlaneMesh.new()
	pl.size = Vector2(330, 230)
	pl.subdivide_width = 90
	pl.subdivide_depth = 64
	_chao = MeshInstance3D.new()
	_chao.mesh = pl
	_chao.material_override = _mat_monte
	_chao.position = Vector3(CENTRO.x, main_y(), -131)
	_chao.custom_aabb = AABB(Vector3(-170, -2, -120), Vector3(340, 60, 240))
	_chao.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_chao)
	var at: Array[Transform3D] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	for i in 2800:   # mais gente perto da janela, onde dá para ver
		var z := -17.0 - 110.0 * pow(rng.randf(), 1.7) if i % 3 else rng.randf_range(-23.0, -17.0)
		var x := CENTRO.x + rng.randfn(0.0, 26.0 + absf(z) * 0.35)
		var b := Basis.from_euler(Vector3(rng.randf_range(-0.6, 0.6), rng.randf() * TAU, rng.randf_range(-0.7, 0.7))).scaled(Vector3.ONE * rng.randf_range(1.0, 1.5))
		at.append(Transform3D(b, Vector3(x, main_y() + rng.randf_range(-0.2, 0.5), z)))
	_gente = _multi(at, CORES, rng)
	_gente.material_override = _mat_gente
	_gente.custom_aabb = AABB(Vector3(-200, -50, -140), Vector3(360, 110, 140))


static func main_y() -> float:
	return -45.0


func _multi(at: Array[Transform3D], cores: Array, rng: RandomNumberGenerator) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var src := (load("res://assets/modelos/gentinha.glb") as PackedScene).instantiate()
	mm.mesh = (src.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	src.free()
	mm.instance_count = at.size()
	for i in at.size():
		mm.set_instance_transform(i, at[i])
		mm.set_instance_color(i, Color(cores[rng.randi() % cores.size()]).srgb_to_linear())
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	return n


## Anel em volta da Terra (fase 1) ou espiral em volta do buraco negro (fase 2).
func _montar(fase: int) -> void:
	if _anel:
		_anel.queue_free()
		_anel = null
	_chao.visible = fase == 0
	_gente.visible = fase == 0
	if fase == 0:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var at: Array[Transform3D] = []
	for i in 2600:
		var r := 0.0
		var a := rng.randf() * TAU
		if fase == 1:
			r = 62.0 + 34.0 * pow(rng.randf(), 0.8)
			if r > 78.0 and r < 81.0:   # falha no anel, como em Saturno
				r += 4.0
		else:
			r = lerpf(40.0, 190.0, pow(rng.randf(), 0.8))
			a = float(i % 4) * PI * 0.5 + r * 0.028 + rng.randfn(0.0, 0.16)
		var b := Basis.from_euler(Vector3(rng.randf() * TAU, rng.randf() * TAU, 0)).scaled(Vector3.ONE * rng.randf_range(1.1, 1.9))
		at.append(Transform3D(b, Vector3(cos(a) * r, rng.randfn(0.0, 0.7), sin(a) * r)))
	_anel = _multi(at, ASTRO, rng)
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.emission_enabled = true
	m.emission = Color(0.22, 0.22, 0.28)
	m.disable_fog = true
	_anel.material_override = m
	_anel.position = Lua.ASTRO_POS
	_anel.rotation = Vector3(0.36, 0, -0.22) if fase == 1 else Vector3(0.5, 0, 0.12)


func atualizar(forcar := false) -> void:
	if _fase != Game.fase:
		_fase = Game.fase
		_montar(_fase)
	var f := Game.progresso()
	_f = f if forcar or _f < 0.0 else _f
	_f = lerpf(_f, f, 0.05)
	topo = 43.6 * pow(_f, 2.0)
	raio = 26.0 + 118.0 * _f
	for m: ShaderMaterial in [_mat_monte, _mat_gente]:
		m.set_shader_parameter("topo", topo)
		m.set_shader_parameter("raio", raio)
	if _anel:
		_anel.multimesh.visible_instance_count = maxi(4, int(2600 * _f))


## Altura do monte acima do chão neste ponto.
func altura(x: float, z: float) -> float:
	if Game.fase > 0:
		return -1.0
	var d := Vector2((x - CENTRO.x) * 0.8, z - CENTRO.y).length() / raio
	return topo * pow(maxf(0.0, 1.0 - d * d), 0.8) * smoothstep(-15.5, -21.0, z)


func _process(delta: float) -> void:
	atualizar()
	if _anel:
		_anel.rotate_object_local(Vector3.UP, delta * 0.012)

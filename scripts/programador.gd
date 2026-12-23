class_name Programador
extends Node3D
## O easter egg: tudo que faz o programador se destacar na multidão (holofote, contorno, código girando e placa).

const VERDE := Color("4dff9a")
const CODIGO := ["{ }", "</>", "01", "if", ";", "10", "( )", "bug", "&&", "404"]
var _voltas: Array[Label3D] = []
var _placa: Node3D
var _anel: MeshInstance3D
var _feixe: MeshInstance3D
var _t := randf() * 9.0


static func brilho(cor: Color, alfa: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(cor, alfa)
	m.vertex_color_use_as_albedo = true
	return m


## Contorno verde em volta do corpo inteiro.
static func contornar(vis: Node3D) -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/contorno.gdshader")
	m.set_shader_parameter("cor", VERDE)
	for n: Node in vis.find_children("*", "MeshInstance3D", true, false):
		(n as MeshInstance3D).material_overlay = m


static func notebook(vis: Node3D) -> void:
	var n := Node3D.new()
	n.position = Vector3(0, 0.77, 0.40)
	n.scale = Vector3.ONE * 0.82
	vis.add_child(n)
	var casco := Build.mat(Color("2b2f3d"), 0.35)
	var tela := Build.mat(Color("103b2a"), 0.3)
	tela.emission_enabled = true
	tela.emission = VERDE
	tela.emission_energy_multiplier = 0.5
	for p: Array in [[Vector3(0.40, 0.022, 0.27), Vector3.ZERO, 0.0, casco], [Vector3(0.40, 0.27, 0.018), Vector3(0, 0.13, 0.165), 0.28, casco], [Vector3(0.36, 0.23, 0.01), Vector3(0, 0.13, 0.153), 0.28, tela]]:
		var b := MeshInstance3D.new()
		var x := BoxMesh.new()
		x.size = p[0]
		x.material = p[3]
		b.mesh = x
		b.position = p[1]
		b.rotation.x = p[2]
		n.add_child(b)
	var l := Build.text(n, "</>", Vector3(0, 0.135, 0.178), 30, VERDE)
	l.rotation.x = 0.28
	l.outline_size = 0


func _ready() -> void:
	# feixe de luz que vem do teto e some embaixo
	_feixe = MeshInstance3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 28
	for i in n:
		var a := TAU * i / n
		var b := TAU * (i + 1) / n
		var pts := [Vector3(cos(a) * 0.35, 4.6, sin(a) * 0.35), Vector3(cos(b) * 0.35, 4.6, sin(b) * 0.35), Vector3(cos(b) * 1.15, 0.03, sin(b) * 1.15), Vector3(cos(a) * 1.15, 0.03, sin(a) * 1.15)]
		for k: int in [0, 1, 2, 0, 2, 3]:
			st.set_color(Color(1, 1, 1, 1.0 if k < 2 else 0.12))
			st.add_vertex(pts[k])
	_feixe.mesh = st.commit()
	_feixe.material_override = brilho(VERDE, 0.2)
	(_feixe.material_override as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_BACK   # só o fundo do cone: não pinta o rosto
	_feixe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_feixe)
	_anel = MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 1.02
	t.outer_radius = 1.12
	t.rings = 40
	t.ring_segments = 6
	_anel.mesh = t
	_anel.scale.y = 0.15
	_anel.position.y = 0.04
	_anel.material_override = brilho(VERDE, 0.95)
	_anel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_anel)
	var luz := OmniLight3D.new()
	luz.light_color = Color("fff4e2")
	luz.light_energy = 0.7
	luz.omni_range = 4.2
	luz.position = Vector3(0, 2.9, 0)
	add_child(luz)
	for i in CODIGO.size():
		var l := Build.text(self, CODIGO[i], Vector3.ZERO, 32 if i % 3 else 42, VERDE if i % 2 else Color("d8ffe8"))
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_voltas.append(l)
	# placa em cima da cabeça: aparece por cima de todo mundo
	_placa = Node3D.new()
	add_child(_placa)
	for p: Array in [["O PROGRAMADOR", 0.0, 74, VERDE], ["chute raro!", -0.34, 44, Color("ffd84d")]]:
		var l := Build.text(_placa, p[0], Vector3(0, p[1], 0), p[2], p[3])
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.render_priority = 5
		l.outline_render_priority = 4
		l.outline_size = 26


func _process(delta: float) -> void:
	_t += delta
	for i in _voltas.size():
		var a := _t * 1.1 + TAU * i / _voltas.size()
		_voltas[i].position = Vector3(cos(a) * 1.3, 0.75 + sin(_t * 1.7 + i * 1.9) * 0.5, sin(a) * 1.3)
	_placa.position.y = 3.02 + sin(_t * 2.4) * 0.07
	var s := 1.0 + sin(_t * 3.2) * 0.07
	_anel.scale = Vector3(s, 0.15, s)


## Levou o chute: só a placa e o código vão junto.
func soltar() -> void:
	_feixe.visible = false
	_anel.visible = false

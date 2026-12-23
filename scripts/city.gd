class_name City
extends Node3D
## A cidade vista da janela: ruas em grade, prédios, árvores, carros e nuvens.

const Y := -45.0
const PITCH := 44.0
const X0 := -20.0
const Z0 := -118.0
var _cars: Array = []
var _clouds: Array[Node3D] = []


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var asphalt := Build.solid(self, Vector3(1400, 1, 1400), Vector3(-20, Y - 0.5, -60), Build.mat(Color("4d5364"), 0.95))
	asphalt.name = "chao"
	var pads: Array[Vector3] = []
	var trees: Array[Vector3] = []
	var dashes: Array[Transform3D] = []
	var tall := ["predio_a", "predio_b", "predio_c", "predio_d", "predio_e", "predio_f", "predio_c", "predio_d"]
	for row in range(-4, 6):
		var z := Z0 - PITCH * row
		if row == -1 or row == -2 or row == -3:   # a fileira da praça e da sede
			z = [-52.0, 0.0, 44.0][-row - 1]
		for i in range(-6, 7):
			var x := X0 + PITCH * i
			var plaza := row in [-1, -2] and absi(i) < 2
			if not plaza:
				pads.append(Vector3(x, Y + 0.12, z))
			if row in [-1, -2] and absi(i) < 3 and not (absi(i) == 2):
				continue
			if row == 0 and (i == 0 or i == 1):
				continue   # filial e foguete
			var id: String = tall[rng.randi() % tall.size()]
			if row <= 0 and row > -3 or rng.randf() < 0.16:
				id = ["predio_g", "predio_h", "predio_a", "predio_b"][rng.randi() % 4]
			var b := _put(id, Vector3(x, Y, z))
			b.rotation.y = PI * 0.5 * rng.randi_range(0, 3)
			b.scale = Vector3(1, rng.randf_range(0.85, 1.25), 1)
			for t in 4:
				trees.append(Vector3(x + (14.5 if t % 2 else -14.5), Y, z + (15.0 if t < 2 else -15.0)))
	for x in range(-88, 56, 12):   # alameda em volta do colchão
		trees.append(Vector3(x, Y, -86))
	_multi(_box(Vector3(34, 0.25, 34), Color("b9bdc4")), pads.map(func(p: Vector3) -> Transform3D: return Transform3D(Basis(), p)))
	_multi(_box(Vector3(26, 0.3, 26), Color("7fae6b")), pads.map(func(p: Vector3) -> Transform3D: return Transform3D(Basis(), p)))
	for i in range(-6, 6):
		for k in 70:
			dashes.append(Transform3D(Basis(), Vector3(X0 + PITCH * (i + 0.5), Y + 0.06, 120 - k * 7.0)))
	for row in range(0, 5):
		for k in 80:
			dashes.append(Transform3D(Basis(Vector3.UP, PI / 2), Vector3(-300 + k * 7.0, Y + 0.06, -96 - PITCH * row)))
	_multi(_box(Vector3(0.35, 0.05, 3.0), Color("f5e6b8")), dashes)
	var tree := _mesh_of("arvore")
	_multi(tree, trees.map(func(p: Vector3) -> Transform3D:
		return Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.9, 1.5)), p)))
	for n in 18:
		var c := _put(["carro_a", "carro_b", "carro_c"][n % 3], Vector3.ZERO)
		c.scale = Vector3.ONE * 1.25
		var dir := 1.0 if n % 2 else -1.0
		var across := n % 3 != 0
		var lane := (-96.0 - PITCH * (n % 2)) if across else X0 + PITCH * (rng.randi_range(-3, 3) + 0.5)
		c.rotation.y = (PI / 2 if dir > 0 else -PI / 2) if across else (0.0 if dir > 0 else PI)
		_cars.append([c, across, lane + dir * 2.6, dir * rng.randf_range(9, 16), rng.randf_range(-190, 190)])
	_arredores(rng)
	for n in 11:
		var c := _put("nuvem", Vector3(rng.randf_range(-330, 330), rng.randf_range(70, 130), -230 - rng.randf() * 170 if n < 8 else 160.0 + rng.randf() * 60))
		c.scale = Vector3.ONE * rng.randf_range(1.0, 2.1)
		_clouds.append(c)


func _put(id: String, pos: Vector3) -> Node3D:
	var n := (load("res://assets/modelos/%s.glb" % id) as PackedScene).instantiate() as Node3D
	n.position = pos
	add_child(n)
	for m: Node in n.find_children("*", "GeometryInstance3D", true, false):
		(m as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n


func _mesh_of(id: String) -> Mesh:
	var n := (load("res://assets/modelos/%s.glb" % id) as PackedScene).instantiate()
	var m: Mesh = (n.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	n.free()
	return m


func _box(size: Vector3, c: Color) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = size
	m.material = Build.mat(c, 0.95)
	return m


func _multi(mesh: Mesh, at: Array) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = at.size()
	for i in at.size():
		mm.set_instance_transform(i, at[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)


## Bairros, campo e montanhas em volta, para o horizonte não ser um chão vazio.
func _arredores(rng: RandomNumberGenerator) -> void:
	var campo := CylinderMesh.new()
	campo.top_radius = 1900.0
	campo.bottom_radius = 1900.0
	campo.height = 1.0
	campo.radial_segments = 48
	campo.material = Build.mat(Color("7fae6b"), 0.95)
	Build.add_mesh(self, campo, Vector3(-20, Y - 1.6, -60), campo.material)
	var cores := ["e8d6bd", "d98f6a", "c7cfdb", "b9a58c", "e9b872", "9fb4c9"]
	var casas := []
	for c in cores.size():
		casas.append([])
	for i in 1500:
		var a := rng.randf() * TAU
		var r := 700.0 + 520.0 * pow(rng.randf(), 1.4)
		var p := Vector3(-20 + cos(a) * r, 0, -60 + sin(a) * r).snapped(Vector3(26, 1, 26))
		var h := rng.randf_range(8, 22) + (26.0 * rng.randf() if r < 850.0 else 0.0)
		(casas[rng.randi() % cores.size()] as Array).append(Transform3D(Basis().scaled(Vector3(rng.randf_range(12, 20), h, rng.randf_range(12, 20))), Vector3(p.x, Y - 1.0 + h * 0.5, p.z)))
	# quarteirões simples entre a cidade detalhada e os bairros
	for ix in range(-17, 18):
		for iz in range(-17, 18):
			var x := X0 + PITCH * ix
			var z := Z0 - PITCH * iz
			if (absi(ix) <= 6 and z < 80.0 and z > -360.0) or rng.randf() < 0.12:
				continue
			var h := rng.randf_range(12, 44)
			(casas[rng.randi() % cores.size()] as Array).append(Transform3D(Basis().scaled(Vector3(rng.randf_range(18, 27), h, rng.randf_range(18, 27))), Vector3(x, Y + h * 0.5, z)))
	for c in cores.size():
		var m := _box(Vector3.ONE, Color(cores[c]))
		var sh := ShaderMaterial.new()
		sh.shader = load("res://shaders/janelas.gdshader")
		sh.set_shader_parameter("cor", Color(cores[c]))
		m.material = sh
		_multi(m, casas[c])
	var mont: Array[Transform3D] = []
	for i in 40:
		var a := TAU * i / 40.0 + rng.randf_range(-0.05, 0.05)
		var r := rng.randf_range(1350, 1650)
		var s := rng.randf_range(210, 420)
		mont.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.7, 1.15), s)), Vector3(-20 + cos(a) * r, Y - 4, -60 + sin(a) * r)))
	_multi(_mesh_of("montanha"), mont)


## Sombras da cidade só nas cenas de fora: na partida custariam desempenho.
func sombras(on: bool) -> void:
	for g: Node in find_children("*", "GeometryInstance3D", true, false):
		(g as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## A cidade vai ficando sem ninguém: some carro por carro.
func esvaziar(f: float) -> void:
	for i in _cars.size():
		(_cars[i][0] as Node3D).visible = float(i) / _cars.size() > f - 0.05


func _process(delta: float) -> void:
	for c: Array in _cars:
		c[4] = wrapf(c[4] + c[3] * delta, -200.0, 200.0)
		(c[0] as Node3D).position = Vector3(c[4], Y, c[2]) if c[1] else Vector3(c[2], Y, c[4] - 120.0)
	for c in _clouds:
		c.position.x = wrapf(c.position.x + delta * 1.6, -360.0, 360.0)

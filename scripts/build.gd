class_name Build
## Atalhos para montar geometria simples.

static func mat(color: Color, rough := 0.8, glow := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	if glow > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = glow
	return m


static func box(parent: Node, size: Vector3, pos: Vector3, m: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return add_mesh(parent, mesh, pos, m)


static func add_mesh(parent: Node, mesh: Mesh, pos: Vector3, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = pos
	parent.add_child(mi)
	return mi


static func solid(parent: Node, size: Vector3, pos: Vector3, m: Material, layer := 1) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.collision_layer = layer
	b.collision_mask = 0
	b.position = pos
	var c := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = size
	c.shape = s
	b.add_child(c)
	if m:
		box(b, size, Vector3.ZERO, m)
	parent.add_child(b)
	return b


static var _sombra: QuadMesh


## Mancha de sombra macia para quem está em pé.
static func sombra(parent: Node, y: float) -> MeshInstance3D:
	if _sombra == null:
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(0.03, 0.03, 0.1, 0.62), Color(0.03, 0.03, 0.1, 0.0)])
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		var m := StandardMaterial3D.new()
		m.albedo_texture = t
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_sombra = QuadMesh.new()
		_sombra.size = Vector2(1.15, 1.0)
		_sombra.material = m
	var n := add_mesh(parent, _sombra, Vector3(0, y, 0), null)
	n.rotation.x = -PI / 2
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n


static func text(parent: Node, t: String, pos: Vector3, size := 48, color := Color.WHITE) -> Label3D:
	var l := Label3D.new()
	l.text = t
	l.position = pos
	l.font = Ui.black
	l.font_size = int(size * 1.1)
	l.pixel_size = 0.004
	l.outline_size = maxi(8, size / 4)
	l.outline_modulate = Ui.NAVY
	l.modulate = color
	parent.add_child(l)
	return l


static var _lustrados: Array[BaseMaterial3D] = []
static var _detalhe := false
static var _grao: NoiseTexture2D
static var _relevo: NoiseTexture2D


## Dá um contorno de luz suave aos materiais dos modelos (e grão fino na qualidade bonita).
static func lustrar(n: Node) -> void:
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		if m.mesh == null:
			continue
		for i in m.mesh.get_surface_count():
			var b := m.mesh.surface_get_material(i) as BaseMaterial3D
			if b and not b.has_meta("lustrado") and b.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
				b.set_meta("lustrado", true)
				b.rim_enabled = true
				b.rim = 0.07
				b.rim_tint = 0.65
				_lustrados.append(b)
				_grao_em(b)


static func detalhar(on: bool) -> void:
	_detalhe = on
	if on and _grao == null:
		for k in 2:
			var t := NoiseTexture2D.new()
			var f := FastNoiseLite.new()
			f.frequency = 0.035
			f.fractal_octaves = 4
			t.noise = f
			t.seamless = true
			t.width = 256
			t.height = 256
			t.generate_mipmaps = true
			if k == 0:
				var g := Gradient.new()
				g.colors = PackedColorArray([Color(0.86, 0.86, 0.88), Color.WHITE])
				t.color_ramp = g
				_grao = t
			else:
				t.as_normal_map = true
				t.bump_strength = 1.6
				_relevo = t
	for b in _lustrados:
		_grao_em(b)


static func _grao_em(b: BaseMaterial3D) -> void:
	b.detail_enabled = _detalhe
	if _detalhe:
		b.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2
		b.uv2_triplanar = true
		b.uv2_scale = Vector3.ONE * 0.9
		b.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL
		b.detail_albedo = _grao
		b.detail_normal = _relevo


## Tinge um modelo importado sem mexer no material compartilhado. Cor branca devolve o original.
static func tingir(n: Node, cor: Color, metal := 0.0) -> void:
	for m: Node in ([n] if n is MeshInstance3D else []) + n.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh == null or not mi.mesh is ArrayMesh:
			continue
		for i in mi.mesh.get_surface_count():
			var base := mi.mesh.surface_get_material(i) as BaseMaterial3D
			if base == null or base.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				continue
			if cor == Color.WHITE and metal == 0.0:
				mi.set_surface_override_material(i, null)
				continue
			var d := base.duplicate() as BaseMaterial3D
			d.albedo_color = Color(cor.r, cor.g, cor.b)
			if metal > 0.0:
				d.metallic_texture = null
				d.metallic = metal
				d.roughness = 0.6
			mi.set_surface_override_material(i, d)

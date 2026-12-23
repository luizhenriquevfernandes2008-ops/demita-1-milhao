class_name Station
extends StaticBody3D
## Totem de upgrade: olhe para ele e aperte E.

var id := ""
var _info: Label3D
var _nome: Label3D
var _desc: Label3D
var _ic: Sprite3D
var _prop: Node3D
var _pos := Vector3.ZERO
var _button: MeshInstance3D
var _on := Build.mat(Color("38d66b"), 0.5, 1.2)
var _off := Build.mat(Color("7a2e35"), 0.6)
var _max := Build.mat(Color("ffc93c"), 0.5, 0.8)


func setup(upgrade: String) -> void:
	id = upgrade
	collision_layer = 1
	collision_mask = 0
	var c := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = Vector3(1.4, 2.3, 0.7)
	c.shape = s
	c.position.y = 1.15
	add_child(c)
	if Game.is_mini(id):
		_setup_mini(s, c)
		return
	add_child((load("res://assets/modelos/totem.glb") as PackedScene).instantiate())
	var u: Dictionary = Game.UPGRADES.get(id, {"name": "Botão do Conselho", "desc": "Eles querem falar com você"})
	_nome = _line(u.name, 1.88, 23, Color("ffd166"))
	_nome.autowrap_mode = TextServer.AUTOWRAP_OFF
	_desc = _line(u.desc, 1.75, 19, Color("cfd6ea"))
	_info = _line("", 1.6, 25, Color.WHITE)
	_info.position.x = 0.2
	_info.width = 300
	var ic := Sprite3D.new()
	_ic = ic
	ic.texture = Ui.tex(id)
	ic.pixel_size = 0.0021
	ic.position = Vector3(-0.29, 1.4, 0.172)
	add_child(ic)
	_button = Build.box(self, Vector3(0.9, 0.07, 0.02), Vector3(0, 1.12, 0.17), _off)
	if id == "final":
		_info.text = "NÃO APERTE"
		_button.material_override = _max
		set_shown(false)
		return
	Game.changed.connect(refresh)
	Game.revealed.connect(func(which: String) -> void:
		if which == id:
			_drop())
	refresh()


## Totem pequeno: um pedestal com a bugiganga girando em cima.
func _setup_mini(s: BoxShape3D, c: CollisionShape3D) -> void:
	s.size = Vector3(0.95, 1.9, 0.75)
	c.position.y = 0.95
	add_child((load("res://assets/modelos/pedestal.glb") as PackedScene).instantiate())
	_prop = Node3D.new()
	_prop.position.y = 1.03
	add_child(_prop)
	var m := (load("res://assets/modelos/%s.glb" % Game.UPGRADES[id].mini) as PackedScene).instantiate() as Node3D
	_prop.add_child(m)
	var box := AABB()
	var first := true
	for x: Node in m.find_children("*", "MeshInstance3D", true, false):   # encolhe qualquer modelo para caber no pedestal
		var a := (x as MeshInstance3D).transform * (x as MeshInstance3D).mesh.get_aabb()
		box = a if first else box.merge(a)
		first = false
	var k := 0.62 / maxf(box.size.y, maxf(box.size.x, box.size.z))
	m.scale = Vector3.ONE * k
	m.position = -Vector3(box.get_center().x, box.position.y, box.get_center().z) * k
	_nome = _line(Game.uname(id), 1.95, 21, Color("ffd166"))
	_nome.width = 700
	_nome.autowrap_mode = TextServer.AUTOWRAP_OFF
	_nome.position.z = 0.1
	_info = _line("", 0.74, 21, Color.WHITE)
	_info.position.z = 0.315
	_info.width = 270
	_button = Build.box(self, Vector3(0.44, 0.05, 0.02), Vector3(0, 0.42, 0.29), _off)
	Game.changed.connect(refresh)
	Game.revealed.connect(func(which: String) -> void:
		if which == id:
			_drop())
	refresh()


func _process(delta: float) -> void:
	if _prop and visible:
		_prop.rotate_y(delta * 0.9)


func _line(t: String, y: float, size: int, color: Color) -> Label3D:
	var l := Build.text(self, t, Vector3(0, y, 0.17), size * 2, color)
	l.pixel_size = 0.002
	if y > 1.8:
		l.font = Ui.black
		l.font_size -= 4
	l.width = 490
	var fit := 19.0 if y > 1.8 else 24.0   # textos compridos encolhem para caber numa linha
	if t.length() > fit:
		l.font_size = int(l.font_size * fit / t.length())
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func set_shown(on: bool) -> void:
	visible = on
	collision_layer = 1 if on else 0


## Totem novo cai do teto.
func _drop() -> void:
	set_shown(true)
	position.y = 5.5
	if not is_inside_tree():
		position.y = 0.0
		return
	create_tween().tween_property(self, "position:y", 0.0, 0.9).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


func refresh() -> void:
	if id == "kick":
		_nome.text = Game.uname(id)
		_desc.text = Game.udesc(id)
		_ic.texture = Ui.tex(Game.uicon(id))
	if visible != Game.is_revealed(id):
		set_shown(Game.is_revealed(id))
	if Game.maxed(id):
		_info.text = "MÁXIMO"
		_brilhar(false)
		_button.material_override = _max
		return
	_info.text = ("NOVO!" if Game.lv(id) == 0 else "Nível %d" % Game.lv(id)) + "\n$" + Game.fmt(Game.cost(id))
	_button.material_override = _on if Game.can_buy(id) else _off
	_brilhar(Game.can_buy(id))


var _halo: MeshInstance3D


## Anel de luz no chão quando já dá para comprar.
func _brilhar(on: bool) -> void:
	if on and _halo == null:
		var q := QuadMesh.new()
		q.size = Vector2.ONE * (1.7 if _prop else 2.5)
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/halo.gdshader")
		_halo = Build.add_mesh(self, q, Vector3(0, 0.02, 0.35), m)
		_halo.rotation.x = -PI / 2
		_halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if _halo:
		_halo.visible = on


func press() -> void:
	if id == "final":
		if Game.espelho:
			Rede.comprar(id)
		else:
			Game.ending.emit()
		return
	if Game.buy(id):
		Sfx.play("compra", -2.0)
		get_tree().call_group("mundo", "comemorar", self)
		scale = Vector3(1.06, 0.93, 1.06)
		create_tween().tween_property(self, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		Sfx.play("negado", -2.0)

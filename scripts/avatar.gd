class_name Avatar
extends Node3D
## O chefe de outro jogador no coop.

var nome := ""
var cor := 0
var _rig: Rig
var _pos := Player.START
var _yaw := 0.0
var _pitch := 0.0
var _fase := 0.0
var _passo := 0.0
var _chute := 0.0


func _ready() -> void:
	_rig = Rig.make(Rede.CORES[cor])
	_rig.rotation.y = PI
	add_child(_rig)
	Build.sombra(self, 0.02)
	var l := Build.text(self, nome, Vector3(0, 2.02, 0), 60, [Color("ffd166"), Color("ff8f9f"), Color("7df0b0"), Color("c9a6ff")][cor])
	l.font = Ui.black
	l.outline_size = 18
	l.outline_modulate = Ui.NAVY
	l.pixel_size = 0.0032
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	position = _pos


func mover(pos: Vector3, yaw: float, pitch: float, visivel: bool) -> void:
	if pos.distance_to(_pos) > 6.0:
		position = pos
	_pos = pos
	_yaw = yaw
	_pitch = pitch
	visible = visivel


func chutar() -> void:
	_chute = 1.0
	if visible:
		Sfx.at("chute", global_position, -5.0)


func _process(delta: float) -> void:
	var antes := position
	position = position.lerp(_pos, minf(delta * 14.0, 1.0))
	rotation.y = lerp_angle(rotation.y, _yaw, minf(delta * 14.0, 1.0))
	var v := Vector2(position.x - antes.x, position.z - antes.z).length() / maxf(delta, 0.001)
	_fase += delta * minf(v, 9.0) * 1.9
	_passo = move_toward(_passo, 1.0 if v > 0.4 else 0.0, delta * 7.0)
	_rig.walk(_fase, _passo)
	_rig.turn("head", -_pitch * 0.6)
	if _chute > 0.0:
		_chute = maxf(0.0, _chute - delta * 3.2)
		var k := sin((1.0 - _chute) * PI)
		_rig.turn("legR", -1.7 * k)
		_rig.turn("shinR", 0.5 * (1.0 - k))
		_rig.turn("spine", -0.3 * k)

class_name Rig
extends Node3D
## Personagem do Blender com animação feita por código (frente = +Z).

var _sk: Skeleton3D
var _bones := {}   # nome -> [índice, rotação de repouso local, rotação de repouso global]


static func make(id: String) -> Rig:
	var r := Rig.new()
	var m := (load("res://assets/modelos/%s.glb" % id) as PackedScene).instantiate()
	Build.lustrar(m)
	r.add_child(m)
	r._sk = m.find_children("*", "Skeleton3D", true, false)[0]
	for i in r._sk.get_bone_count():
		r._bones[r._sk.get_bone_name(i)] = [i, r._sk.get_bone_rest(i).basis.get_rotation_quaternion(),
			r._sk.get_bone_global_rest(i).basis.get_rotation_quaternion()]
	r.walk(0.0, 0.0)
	return r


## Gira um osso em eixos do personagem (radianos).
func turn(bone: String, x: float, y := 0.0, z := 0.0) -> void:
	var b: Array = _bones[bone]
	var g: Quaternion = b[2]
	var q := Quaternion.from_euler(Vector3(x, y, z))
	_sk.set_bone_pose_rotation(b[0], (b[1] as Quaternion) * g.inverse() * q * g)


func walk(phase: float, amount: float) -> void:
	var s := sin(phase) * amount
	turn("legL", s * 0.75)
	turn("legR", -s * 0.75)
	turn("shinL", maxf(0.0, cos(phase)) * amount * 0.9)
	turn("shinR", maxf(0.0, -cos(phase)) * amount * 0.9)
	turn("armL", -s * 0.7, 0.0, -0.66)
	turn("armR", s * 0.7, 0.0, 0.66)
	turn("foreL", -0.15 - amount * 0.6)
	turn("foreR", -0.15 - amount * 0.6)
	turn("spine", amount * 0.08, s * 0.12)
	turn("head", sin(phase * 0.5) * 0.04, -s * 0.1, sin(phase) * amount * 0.06)
	position.y = _base + absf(cos(phase)) * amount * 0.05


func flail(t: float) -> void:
	turn("legL", sin(t) * 0.9 - 0.4)
	turn("legR", sin(t + 2.6) * 0.9 - 0.4)
	turn("shinL", 0.7 + sin(t + 1.0) * 0.6)
	turn("shinR", 0.7 + sin(t + 3.4) * 0.6)
	turn("armL", cos(t * 1.1) * 0.8, 0.0, 0.9 + sin(t * 1.1) * 0.7)
	turn("armR", cos(t * 1.1 + 2.0) * 0.8, 0.0, -0.9 - sin(t * 1.1 + 2.0) * 0.7)
	turn("foreL", 0.0, 0.0, sin(t * 1.7) * 0.5)
	turn("foreR", 0.0, 0.0, sin(t * 1.7 + 1.0) * 0.5)
	turn("spine", sin(t * 0.7) * 0.2, 0.0, sin(t * 0.9) * 0.15)
	turn("head", sin(t * 1.3) * 0.25, 0.0, sin(t) * 0.2)


var _base := 0.0
func set_base(y: float) -> void:
	_base = y
	position.y = y

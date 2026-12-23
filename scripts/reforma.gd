class_name Reforma
extends Intro
## Subir de nível: vê o prédio velho por fora, uma nuvem de poeira e o prédio novo crescendo.

const TROCA := 1.7
var _n := 0
var _cx := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	shots = [5.6]
	_n = Game.nivel()
	_cx = 0.0 if main._sede_id in ["sede0", "sede1"] else -20.0
	_cam = Camera3D.new()
	_cam.far = 2600
	add_child(_cam)
	_cam.make_current()
	_build_ui()
	main.cinema(true)
	Sfx.music("", 0.3)


func _fim() -> void:
	main.reforma_done()


func _enter(_x: int) -> void:
	pass


func _play_shot(_x: int, u: float) -> void:
	var alto := 34.0 if _n >= 4 else (6.0 if _n >= 2 else 0.0)
	var perto := 0.62 if _n <= 1 else (1.0 if _n < 4 else 1.12)
	var k := _e(u / 5.6)
	_look(Vector3(_cx + 78 * perto, 16 + alto * 0.4, -92 * perto - 8).lerp(Vector3(_cx + 40 * perto, 8 + alto * 0.7, -96 * perto - 8), k), Vector3(_cx, -7 + alto * _e((u - TROCA) * 0.7), -4))
	_cam.fov = 58 if _n < 4 else 70
	if _once("texto", u > 0.2):
		_talk("", "%s demitidos. Hora de reformar." % Game.fmt([0, 100, 1000, 10000, 100000][_n]))
	if u < TROCA:
		main._sede.rotation.z = sin(u * 60.0) * 0.004 * _e(u / TROCA)
		_cam.h_offset = randf_range(-1, 1) * 0.25 * _e(u / TROCA)
		if _once("treme", true):
			Sfx.play("decolagem", -7.0, 1.2)
	if _once("po", u > TROCA - 0.45):
		var larg := 24.0 if _n <= 1 else 58.0
		for i in 14:
			var p := Vector3(_cx - larg / 2 + larg * (i % 7) / 6.0, -22.0 + 17.0 * (i / 7), -17.0)
			main.fumaca(p, [Color("e9d8bd"), Color("d2b48c"), Color("fff3dc")][i % 3], 9, 17.0)
	if _once("troca", u > TROCA):
		_flash.color.a = 0.5
		Sfx.play("parede", -5.0, 0.8)
		main._refresh()
		_cx = 0.0 if main._sede_id in ["sede0", "sede1"] else -20.0
		_talk("", "Nível %d: %s" % [_n + 1, Game.NIVEL_NOMES[_n]])
	if u >= TROCA:   # o prédio novo dá um pulinho de desenho animado
		var v := u - TROCA
		main._sede.scale.y = 1.0 + 0.16 * exp(-v * 4.0) * cos(v * 15.0)
		_cam.h_offset = 0.0
		if _once("confete", v > 0.5):
			Sfx.play("nivel")
			for i in 8:
				main.puff(Vector3(_cx - 24 + i * 7, 16 + randf() * 8, -20), [Ui.YELLOW, Color("ff6b4a"), Color("7df0ff"), Color("ff8fbd")][i % 4], 20, 0.9)

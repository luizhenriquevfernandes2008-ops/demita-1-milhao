class_name Machine
extends Node3D
## Máquinas das alas. Cada uma some/aparece sozinha conforme o nível do upgrade.

var kind := ""
var main: Node3D
var wing := 0
var _t := 1.0
var _phase := 0.0
var _parts: Array[Node3D] = []
var _bodies: Array = []
var _busy := false
var _hum: AudioStreamPlayer3D


static func make(m: Node3D, k: String, w: int, pos: Vector3) -> Machine:
	var n := Machine.new()
	n.main = m
	n.kind = k
	n.wing = w
	n.position = pos
	(m.fora if k in ["rocket", "hole", "planet"] else m).add_child(n)
	n._build()
	return n


func _part(id: String, pos := Vector3.ZERO, deg := 180.0, parent: Node = self) -> Node3D:
	var p: Node3D = main._put(id, pos, deg, parent)
	_parts.append(p)
	return p


func lv() -> int:
	return Game.lv(kind)


func _build() -> void:
	if kind == "fan":
		_hum = Sfx.loop_on(self, "turbina", Vector3(0, 1.7, 0))
	elif kind == "ufo":
		_hum = Sfx.loop_on(self, "drone")
		_hum.volume_db = 0.0
	elif kind == "hole":
		_hum = Sfx.loop_on(self, "buraco")
		_hum.volume_db = 6.0
	match kind:
		"ball":
			for i in 3:
				_part("bola", Vector3(0, 4.62, 1.0 - i * 5.0))
		"catapult":
			_part("catapulta")
			_part("catapulta_braco", Vector3(0, 1.6, 0))
			_parts[1].rotation.x = -0.45
			var l := Build.text(self, "PROMOÇÃO!", Vector3(0, 0.72, 1.48), 60, Color("d6303a"))
			l.outline_size = 0
			var l2 := Build.text(self, "PROMOÇÃO!", Vector3(0, 2.6, 0), 70, Color("ffd166"))
			l2.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			main._wall(Vector3(1.8, 1.6, 2.8), Vector3(0, 0.8, 0), 1, self)
		"fan":
			_part("ventilador")
			_part("ventilador_helice", Vector3(0, 1.7, 0))
			main._wall(Vector3(3.2, 3.2, 0.8), Vector3(0, 1.6, 0), 1, self)
			var p := CPUParticles3D.new()
			var q := BoxMesh.new()
			q.size = Vector3(0.03, 0.03, 0.9)
			q.material = Build.mat(Color("e8f6ff"), 0.9, 0.4)
			p.mesh = q
			p.amount = 40
			p.lifetime = 1.0
			p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			p.emission_box_extents = Vector3(1.2, 1.1, 0.1)
			p.direction = Vector3(0, 0, -1)
			p.spread = 4.0
			p.gravity = Vector3.ZERO
			p.initial_velocity_min = 14.0
			p.initial_velocity_max = 20.0
			p.position = Vector3(0, 1.7, -0.5)
			p.emitting = false
			add_child(p)
			_parts.append(p)
		"vacuum":
			_part("aspirador")
		"cannon":
			_part("canhao")
			main._wall(Vector3(2.4, 2.4, 2.6), Vector3(0, 1.2, 0), 1, self)
		"ufo":
			_part("drone")
			var m := CylinderMesh.new()
			m.top_radius = 0.6
			m.bottom_radius = 2.6
			m.height = 7.0
			m.cap_top = false
			m.cap_bottom = false
			var mt := Build.mat(Color(0.55, 0.9, 1.0, 0.16), 0.9, 0.6)
			mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mt.cull_mode = BaseMaterial3D.CULL_DISABLED
			mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			var beam := Build.add_mesh(self, m, Vector3(0, -4.0, 0), mt)
			beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_parts.append(beam)
		"rocket":
			_part("foguete", Vector3.ZERO, 0.0)
			_parts[0].scale = Vector3.ONE * 2.4
			var base := Build.box(self, Vector3(16, 1.2, 16), Vector3(0, -0.4, 0), Build.mat(Color("3a4054"), 0.6))
			base.name = "base"
			var f := CPUParticles3D.new()
			var s := SphereMesh.new()
			s.radius = 1.3
			s.height = 2.6
			s.radial_segments = 8
			s.rings = 4
			s.material = Build.mat(Color("ffb347"), 0.9, 1.6)
			f.mesh = s
			f.amount = 40
			f.lifetime = 1.1
			f.local_coords = false
			f.direction = Vector3.DOWN
			f.spread = 18.0
			f.initial_velocity_min = 12.0
			f.initial_velocity_max = 22.0
			f.gravity = Vector3.ZERO
			f.scale_amount_curve = _fade()
			f.emitting = false
			_parts[0].add_child(f)
			_parts.append(f)
		"laser":
			_part("laser")
			var raio := Build.box(self, Vector3(0.09, 0.09, 17.0), Vector3.ZERO, Build.mat(Color("ff3b4e"), 0.5, 4.0))
			(raio.mesh as BoxMesh).size = Vector3(0.09, 0.09, 17.0)
			raio.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			raio.visible = false
			_parts.append(raio)
			main._wall(Vector3(0.9, 2.0, 0.9), Vector3(0, 1.0, 0), 1, self)
		"antigrav":
			_part("antigravidade")
			var c := CylinderMesh.new()
			c.top_radius = 2.0
			c.bottom_radius = 1.8
			c.height = 4.2
			c.cap_top = false
			c.cap_bottom = false
			var g := Build.mat(Color(0.72, 0.5, 1.0, 0.18), 0.9, 1.0)
			g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			g.cull_mode = BaseMaterial3D.CULL_DISABLED
			g.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			var luz := Build.add_mesh(self, c, Vector3(0, 2.3, 0), g)
			luz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_parts.append(luz)
		"hole":
			var s := SphereMesh.new()
			s.radius = 1.5
			s.height = 3.0
			_parts.append(Build.add_mesh(self, s, Vector3.ZERO, Build.mat(Color.BLACK, 1.0)))
			var q := QuadMesh.new()
			q.size = Vector2(13, 13)
			var sm := ShaderMaterial.new()
			sm.shader = load("res://shaders/buraco.gdshader")
			var d := Build.add_mesh(self, q, Vector3.ZERO, sm)
			d.rotation.x = -PI / 2 + 0.5
			_parts.append(d)
			var l := Build.text(self, "TOTÓ", Vector3(0, 3.0, 0), 200, Color("ffd166"))
			l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		"planet":
			_parts.append(Node3D.new())
			add_child(_parts[0])
			_novo_planeta()
		"robot":
			for i in 6:
				var r := _part("robo", Vector3.ZERO, 0.0)
				r.position = Vector3(main.wing_x([2, 0, 1, 2, 0, 1][i]) + randf_range(-4, 4), 0, randf_range(-6, 6))


static func _fade() -> Curve:
	var c := Curve.new()
	c.add_point(Vector2(0, 1))
	c.add_point(Vector2(1, 0))
	return c


## Funcionários livres desta ala (ou de qualquer uma, com w = -1), os mais perto primeiro.
func _near(from: Vector3, n: int, w: int, reach := 40.0) -> Array:
	var all: Array = get_tree().get_nodes_in_group("employees").filter(func(e: Employee) -> bool:
		return not e.flying and not e.held and not e.dev and (w < 0 or e.wing == w) and e.global_position.distance_to(from) < reach)
	all.sort_custom(func(a: Employee, b: Employee) -> bool:
		return a.global_position.distance_squared_to(from) < b.global_position.distance_squared_to(from))
	return all.slice(0, n)


func _process(delta: float) -> void:
	if main.player.ejected:
		return
	match kind:
		"ball": _ball(delta)
		"catapult": _catapult(delta)
		"fan": _fan(delta)
		"vacuum": _vacuum(delta)
		"cannon": _cannon(delta)
		"ufo": _ufo(delta)
		"rocket": _rocket(delta)
		"robot": _robots(delta)
		"laser": _laser(delta)
		"antigrav": _antigrav(delta)
		"hole": _hole(delta)
		"planet": _planet(delta)


func _tick(delta: float, every: float) -> bool:
	_t -= delta
	if _t > 0.0 or _busy:
		return false
	_t = every
	return true


func _ball(delta: float) -> void:
	_phase += delta * (1.7 + 0.12 * lv())
	for i in 3:
		var b := _parts[i]
		b.visible = i < Game.ball_count()
		if not b.visible:
			continue
		var a := _phase + i * 0.9
		b.rotation.x = sin(a) * 1.0
		if cos(a) < 0.15:   # só empurra quando vai na direção da janela
			continue
		var c: Vector3 = b.global_transform * Vector3(0, -3.0, 0)
		for e: Employee in get_tree().get_nodes_in_group("employees"):
			if e.flying or e.held:
				continue
			var d := e.global_position - c
			if absf(d.x) < 1.15 + 0.1 * lv() and absf(d.z) < 1.1 and absf(d.y) < 1.5:
				e.launch(Vector3(randf_range(-2, 2), randf_range(5, 7), -19.0 - randf() * 5.0))
				Sfx.at("bola", c, -1.0)


func _catapult(delta: float) -> void:
	if not _tick(delta, Game.catapult_interval()):
		return
	var got := _near(global_position, Game.catapult_load(), wing)
	if got.is_empty():
		_t = 0.5
		return
	_busy = true
	var arm := _parts[1]
	for e: Employee in got:
		e.carry(arm, Vector3(randf_range(-0.25, 0.25), 1.0, -2.05), 0.7)
	Sfx.at("range", global_position)
	await get_tree().create_timer(0.95).timeout
	Sfx.at("catapulta", global_position)
	var tw := create_tween()
	tw.tween_property(arm, "rotation:x", 1.75, 0.16).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		for e: Variant in got:
			if is_instance_valid(e):
				e.release(Vector3(global_position.x + randf_range(-0.6, 0.6), 2.9, global_position.z - 1.0), Vector3(randf_range(-2, 2), 2.0, -24.0), 2.0))
	tw.tween_property(arm, "rotation:x", -0.45, 0.8).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func() -> void: _busy = false)


func _fan(delta: float) -> void:
	_phase += delta
	var cycle := 6.0
	var on := fmod(_phase, cycle) < Game.fan_time()
	_t = move_toward(_t, 26.0 if on else 3.0, delta * 30.0)
	_parts[1].rotation.z += _t * delta
	(_parts[2] as CPUParticles3D).emitting = on
	_hum.pitch_scale = 0.45 + 0.65 * _t / 26.0
	_hum.volume_db = remap(_t, 3.0, 26.0, -16.0, 0.0)
	if not on:
		return
	for e: Employee in get_tree().get_nodes_in_group("employees"):
		if e.held or e.counted:
			continue
		var d := e.global_position - global_position
		if absf(d.x) < 1.5 + 0.12 * lv() and d.z < 0.0:
			e.blow(Vector3(0, 0.12, -1.0) * (24.0 + 3.0 * lv()), delta)


func _vacuum(delta: float) -> void:
	_parts[0].scale = Vector3.ONE * (1.0 + 0.012 * sin(Time.get_ticks_msec() * 0.03)) if _busy else Vector3.ONE
	if not _tick(delta, Game.vacuum_interval()):
		return
	var got := _near(global_position, Game.vacuum_load(), wing)
	if got.is_empty():
		_t = 0.4
		return
	_busy = true
	Sfx.at("aspirar", global_position)
	for e: Employee in got:
		e.carry(self, Vector3(0, 2.7, 0), 0.55, 0.35)
	await get_tree().create_timer(0.75).timeout
	Sfx.at("cuspir", global_position)
	for e: Variant in got:
		if is_instance_valid(e):
			e.release(global_position + Vector3(randf_range(-0.2, 0.2), 4.1, -7.0), Vector3(randf_range(-3, 3), 2.0, -17.0), 2.0)
	_busy = false


func _cannon(delta: float) -> void:
	if not _tick(delta, Game.cannon_interval()):
		return
	var got := _near(global_position, Game.cannon_load(), wing)
	if got.is_empty():
		_t = 0.5
		return
	_busy = true
	for e: Employee in got:
		e.carry(self, Vector3(0, 2.4, -1.4), 0.6, 0.3)
	await get_tree().create_timer(1.0).timeout
	Sfx.at("canhao", global_position, -1.0)
	main.puff(global_position + Vector3(0, 2.6, -1.9), Color("d9dde6"), 18, 0.35)
	for e: Variant in got:
		if is_instance_valid(e):
			e.release(global_position + Vector3(randf_range(-0.3, 0.3), 2.4, -2.0), Vector3(randf_range(-3, 3), 3.0, -46.0 - randf() * 10.0), 4.0)
	var tw := create_tween()
	tw.tween_property(_parts[0], "position:z", 0.8, 0.07)
	tw.tween_property(_parts[0], "position:z", 0.0, 0.6)
	tw.tween_callback(func() -> void: _busy = false)


## O drone passeia na frente das janelas das alas e puxa gente para fora.
func _ufo(delta: float) -> void:
	_phase += delta * 0.32
	position = Vector3(main.wing_x(1) + sin(_phase) * 20.0, 4.4 + sin(_phase * 5.0) * 0.4, -21.0)
	rotation = Vector3(sin(_phase * 4.0) * 0.06, PI + sin(_phase * 0.7) * 0.5, -cos(_phase) * 0.16)
	_parts[1].visible = _busy or fmod(_phase, 0.4) < 0.3
	if not _tick(delta, Game.ufo_interval()):
		return
	var got := _near(global_position, Game.ufo_load(), -1, 32.0)
	if got.is_empty():
		_t = 0.5
		return
	Sfx.at("drone", global_position, 2.0)
	for e: Employee in got:
		e.abduct(self, 6.0)


func _rocket(delta: float) -> void:
	if not _tick(delta, Game.rocket_interval()):
		return
	_busy = true
	var r := _parts[0]
	var f := _parts[1] as CPUParticles3D
	f.emitting = true
	Sfx.at("foguete", global_position, 6.0)
	var tw := create_tween()
	tw.tween_property(r, "position:y", 260.0, 5.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		var n := Game.rocket_people()
		Game.lump(n)
		get_tree().call_group("hud", "toast", "FOGUETE LANÇADO: +%s demitidos para Marte" % Game.fmt(n), "rocket")
		f.emitting = false
		r.position.y = -40.0)
	tw.tween_property(r, "position:y", 0.0, 2.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func() -> void: _busy = false)


func _robots(delta: float) -> void:
	_phase += delta
	for i in 6:
		var r := _parts[i]
		r.visible = i < Game.robot_count()
		if not r.visible:
			continue
		var w: int = [2, 0, 1, 2, 0, 1][i]
		var cool: float = r.get_meta("cool", 0.0) - delta
		r.set_meta("cool", cool)
		var goal: Variant = r.get_meta("goal") if r.has_meta("goal") else null
		if not is_instance_valid(goal) or goal.flying or goal.held:
			var near := _near(r.global_position, 6, w)
			if near.is_empty():
				continue
			goal = near.pick_random()
			r.set_meta("goal", goal)
		var d: Vector3 = (goal.global_position + Vector3(0, 0, 1.0)) - r.global_position   # chega por trás
		d.y = 0.0
		var spd := Game.robot_speed()
		if d.length() > 0.5:
			r.position += d.normalized() * minf(spd * delta, d.length())
			r.rotation.y = lerp_angle(r.rotation.y, atan2(d.x, d.z), delta * 9.0)
			r.rotation.x = 0.14
		elif cool <= 0.0:
			r.set_meta("cool", 0.55)
			r.rotation = Vector3(-0.35, PI, 0)
			for e: Employee in _near(r.global_position + Vector3(0, 0.8, -0.8), 3, w, 1.5):
				e.launch(Vector3(randf_range(-2, 2), randf_range(4, 6), -21.0 - randf() * 5.0), 1.5)
			Sfx.at("robo", r.global_position)
		r.position.y = absf(sin(_phase * 7.0 + i)) * 0.04


## Varre a ala com um raio e joga pela janela quem estiver no caminho.
func _laser(delta: float) -> void:
	if not _tick(delta, Game.laser_interval()):
		return
	if _near(global_position, 1, wing).is_empty():
		_t = 0.5
		return
	_busy = true
	Sfx.at("laser", global_position)
	var raio := _parts[1]
	raio.visible = true
	var tw := create_tween()
	tw.tween_method(func(a: float) -> void:
		_parts[0].rotation.y = PI + a
		var dir := Vector3(-sin(a), 0, -cos(a))
		raio.position = Vector3(0, 1.5, 0) + dir * 8.8
		raio.rotation.y = a
		for e: Employee in _near(global_position, 60, wing, 18.0):
			var d := e.global_position - global_position
			var frente := d.dot(dir)
			if frente > 0.0 and absf(d.dot(Vector3(dir.z, 0, -dir.x))) < 0.7:
				e.launch(Vector3(randf_range(-2, 2), randf_range(4, 6), -21.0 - randf() * 5.0), 8.0)
				main.puff(e.global_position, Color("ff8a5c"), 6, 0.1)
		, PI, -PI, 1.5)
	tw.tween_callback(func() -> void:
		raio.visible = false
		_busy = false)


## Junta gente em cima da plataforma, faz flutuar e solta pela janela.
func _antigrav(delta: float) -> void:
	_phase += delta
	_parts[0].rotation.y = PI + _phase * (3.0 if _busy else 0.4)
	_parts[1].visible = _busy
	if not _tick(delta, Game.antigrav_interval()):
		return
	var got := _near(global_position, Game.antigrav_load(), wing)
	if got.is_empty():
		_t = 0.5
		return
	_busy = true
	Sfx.at("flutuar", global_position)
	for e: Employee in got:
		var a := randf() * TAU
		e.carry(self, Vector3(cos(a) * randf_range(0.3, 1.5), randf_range(1.6, 3.6), sin(a) * randf_range(0.3, 1.5)), randf_range(0.8, 1.3))
	await get_tree().create_timer(1.5).timeout
	Sfx.at("cuspir", global_position)
	for e: Variant in got:
		if is_instance_valid(e):
			e.release(Vector3(e.global_position.x, clampf(e.global_position.y, 1.2, 2.6), e.global_position.z), Vector3(randf_range(-1, 1), 0.6, -17.0 - randf() * 5.0), 10.0)
	_busy = false


## Buraco negro de estimação: puxa gente de qualquer ala.
func _hole(delta: float) -> void:
	_phase += delta
	position = Vector3(main.wing_x(2) + 6.0 + sin(_phase * 0.15) * 26.0, 7.0 + sin(_phase * 0.8) * 0.8, -36.0)
	_parts[0].scale = _parts[0].scale.lerp(Vector3.ONE, delta * 3.0)
	if not _tick(delta, Game.hole_interval()):
		return
	var got := _near(global_position, Game.hole_load(), -1, 90.0)
	if got.is_empty():
		_t = 0.5
		return
	_parts[0].scale = Vector3.ONE * 1.35
	Sfx.at("aspirar", global_position, 4.0, 0.7)
	for e: Employee in got:
		e.abduct(self, 20.0)


const PLANETAS := [["e8935a", "c9683a"], ["6fb1e8", "3f78c4"], ["c98be0", "8a4fa3"], ["8fd694", "4a9b5e"], ["f2d16b", "c79a35"]]


func _novo_planeta() -> void:
	var p := _parts[0]
	for c in p.get_children():
		c.queue_free()
	var cor: Array = PLANETAS.pick_random()
	var s := SphereMesh.new()
	s.radius = 13.0
	s.height = 26.0
	Build.add_mesh(p, s, Vector3.ZERO, Build.mat(Color(cor[0]), 0.8))
	for y: float in [-6.0, 0.5, 5.5]:
		var f := TorusMesh.new()
		var r := sqrt(169.0 - y * y)
		f.inner_radius = r - 1.4
		f.outer_radius = r + 0.12
		f.rings = 40
		f.ring_segments = 8
		Build.add_mesh(p, f, Vector3(0, y, 0), Build.mat(Color(cor[1]), 0.8))
	if randf() < 0.5:
		var a := TorusMesh.new()
		a.inner_radius = 17.0
		a.outer_radius = 24.0
		a.rings = 48
		a.ring_segments = 4
		Build.add_mesh(p, a, Vector3.ZERO, Build.mat(Color("ffe2a8"), 0.7)).scale.y = 0.04
	p.rotation = Vector3(0.4, 0, randf_range(-0.4, 0.4))
	p.position = Vector3(-60, 0, 0)
	p.scale = Vector3.ONE * 0.05


## Um planeta chega, leva o carimbo e é jogado no buraco negro.
func _planet(delta: float) -> void:
	_parts[0].rotate_object_local(Vector3.UP, delta * 0.3)
	if not _tick(delta, Game.planet_interval()):
		return
	_busy = true
	var p := _parts[0]
	var tw := create_tween()
	tw.tween_property(p, "scale", Vector3.ONE, 2.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(p, "position", Vector3(62, -36, 185), 2.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_callback(func() -> void:
		var n := Game.planet_people()
		Game.lump(n)
		Sfx.at("planeta", p.global_position, 12.0)
		get_tree().call_group("hud", "toast", "PLANETA DEMITIDO: +%s habitantes" % Game.fmt(n), "planet")
		var l := Build.text(self, "DEMITIDO", p.position + Vector3(0, 0, 18), 1500, Color("ff4a4f"))
		l.font = Ui.black
		l.outline_size = 200
		l.pixel_size = 0.012
		l.rotation.z = 0.2
		l.create_tween().tween_property(l, "modulate:a", 0.0, 1.6).finished.connect(l.queue_free))
	tw.tween_interval(0.7)
	tw.tween_property(p, "position", to_local(main.fora.to_global(Lua.ASTRO_POS)), 1.8).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_property(p, "scale", Vector3.ONE * 0.05, 1.8).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		_novo_planeta()
		_busy = false)

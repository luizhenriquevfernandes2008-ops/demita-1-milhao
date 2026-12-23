extends Node
## Fotografa cada fase. uso: ... res://tests/fases.tscn -- <pasta> <grupo a|b|c>
var m: Node3D
var pasta := ""

func foto(n: String) -> void:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/f_%s.png" % [pasta, n])

func espera(t: float) -> void:
	await get_tree().create_timer(t).timeout

func total(v: float) -> void:
	Game.total = v
	Game._add(0.0, 0.0)
	m._refresh()

func olhar(p: Vector3, yaw: float, pitch := 0.0) -> void:
	m.player.position = p
	m.player.velocity = Vector3.ZERO
	m.player.rotation.y = yaw
	m.player.cam.rotation.x = pitch

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	pasta = a[0]
	Game.save_enabled = false
	Game.skip_menu = true
	Game.reset()
	m = (load("res://main.tscn") as PackedScene).instantiate()
	add_child(m)
	await espera(0.5)
	m.player.frozen = true
	await call(a[1])
	print("FIM ", a[1])
	get_tree().quit()

func tudo(fase: int, nivel: int) -> void:
	for id: String in Game.UPGRADES:
		if int(Game.UPGRADES[id].get("fase", 0)) <= fase:
			Game.levels[id] = mini(nivel, int(Game.UPGRADES[id].max))
	Game._calc()
	Game._reveal()
	Game.changed.emit()
	m._refresh()

func a() -> void:   # Terra: níveis e pilha
	Game.money = 500
	Game.earned = 1e4
	Game._reveal()
	olhar(Vector3(-1, 0.1, 8), 0.0)
	await espera(2.5)
	await foto("a0")
	for v: Array in [[1500.0, 2], [2e4, 4], [9e5, 9]]:
		total(v[0])
		Game.levels.kick = v[1]
		await espera(2.0)
		await foto("a%d_sala" % v[1])
		await espera(2.6)
		olhar(Vector3(0, 0.1, -12.6), 0.25, -0.5)
		await espera(0.5)
		await foto("a%d_rua" % v[1])
		olhar(Vector3(-1, 0.1, 8), 0.0)

func b() -> void:   # totens pequenos e alas
	tudo(0, 5)
	total(5e5)
	await espera(1.0)
	for p: Array in [["b_minis0", Vector3(3.5, 0.1, -1), -PI / 2 - 0.3], ["b_minis1", Vector3(-20, 0.1, 1), PI - 0.6], ["b_ala1", Vector3(-20, 0.1, 9), 0.2], ["b_ala2", Vector3(-40, 0.1, 9), -0.1]]:
		olhar(p[1], p[2])
		await espera(1.2)
		await foto(p[0])

func c() -> void:   # viagem e Lua
	tudo(0, 5)
	total(1e6)
	await espera(0.5)
	m.viajar()
	var v: Viagem = m.viagem
	for t: Array in [["c_liga", 4.6], ["c_sobe", 12.4], ["c_pousa", 18.6], ["c_chegou", 21.9], ["c_bolo", 24.3], ["c_voa", 27.4]]:
		while is_instance_valid(v) and v.t < t[1]:
			await get_tree().process_frame
		await foto(t[0])
	while is_instance_valid(m.viagem):
		await get_tree().process_frame
	m.player.frozen = true
	print("fase ", Game.fase, " fora ", m.fora.position.y, " alas ", Game.wings())
	tudo(1, 4)
	total(3e8)
	olhar(Vector3(-57, 0.1, 10), -0.1)
	await espera(3.0)
	await foto("c_domo")
	olhar(Vector3(-20, 0.1, -12.6), 0.0, 0.1)
	await espera(1.5)
	await foto("c_janela")

func d() -> void:   # galáxia e final
	Game.fase = 2
	Game._reveal()
	tudo(2, 5)
	total(3e11)
	m._refresh()
	await espera(1.0)
	olhar(Vector3(-20, 0.1, -12.6), 0.0, 0.12)
	await espera(2.0)
	await foto("d_janela")
	for i in 40:
		await espera(0.1)
		if m._machine.planet._busy:
			break
	await espera(2.0)
	await foto("d_planeta")
	olhar(Vector3(-57, 0.1, 10), 0.1)
	await espera(3.0)
	await foto("d_domo")
	total(1e12)
	Game.ending.emit()
	await espera(1.9)
	await foto("d_conselho")
	await espera(3.6)
	await foto("d_fim")

func e() -> void:   # planeta, pernas e totens da Lua
	Game.fase = 2
	Game._reveal()
	tudo(2, 5)
	olhar(Vector3(-20, 0.1, -12.6), 0.0, 0.12)
	m._machine.planet._t = 0.3
	await espera(3.0)
	await foto("e_planeta")
	olhar(Vector3(-60, 0.1, 6), PI)
	await espera(1.0)
	await foto("e_totens")
	olhar(Vector3(-57, 0.1, 8), PI * 1.5)
	await espera(0.3)
	await foto("e_minis")
	for n: int in [0, 2, 4, 6, 9]:
		Game.levels.kick = n
		olhar(Vector3(0, 0.1, 2), 0.0, 0.0)
		await espera(0.5)
		m.player.kick()
		await espera(0.1)
		await foto("e_perna%d" % n)

func f() -> void:   # decolagem e final
	tudo(0, 5)
	total(1e6)
	m.viajar()
	var v: Viagem = m.viagem
	for t: Array in [["f_sobe1", 11.6], ["f_sobe2", 13.6], ["f_sobe3", 15.2]]:
		v.seek(9.7)
		v.auto = true
		while v.t < t[1]:
			await get_tree().process_frame
		await foto(t[0])
	v.finish()
	print("pulou: fase ", Game.fase, " estado ", m.state, " fora ", m.fora_extra)
	Game.fase = 2
	Game.total = 1e12
	m._refresh()
	Game.ending.emit()
	await espera(1.0)
	await foto("f_conselho")
	await espera(3.8)
	print("empresas antes ", Game.companies)
	(m.hud._end.find_children("*", "Button", true, false)[1] as Button).pressed.emit()
	await espera(1.0)
	print("recomecou: fase ", Game.fase, " total ", Game.total, " empresas ", Game.companies, " alas ", Game.wings(), " terra ", m._terra.visible)
	await foto("f_recomeco")

func g() -> void:   # todos os totens da Lua e o planeta
	Game.fase = 2
	Game.earned = 1e30
	Game.levels.wing1 = 1
	Game.levels.wing2 = 1
	for i in 80:
		Game._reveal()
	Game.levels.planet = 3
	Game.levels.hole = 2
	Game.levels.laser = 2
	Game.changed.emit()
	m._refresh()
	olhar(Vector3(-20, 0.1, -12.6), 0.0, 0.12)
	m._machine.planet._t = 0.1
	await espera(2.4)
	await foto("g_planeta")
	var vis := 0
	for s: Node in m.find_children("*", "StaticBody3D", true, false):
		if s is Station and s.visible and s.id != "final":
			vis += 1
	print("totens visiveis ", vis, " de ", Game.UPGRADES.size())
	olhar(Vector3(-60, 0.1, 5), PI)
	await espera(1.6)
	await foto("g_totens")
	olhar(Vector3(-57.5, 0.1, 3), PI + 1.0)
	await espera(0.3)
	await foto("g_minis")
	Game.save_enabled = true   # salva numa cópia e relê
	Game.total = 5e10
	print("salvo e lido: ", Game.has_method("save_game"))
	Game.save_enabled = false

func h() -> void:
	Game.fase = 2
	Game.levels.planet = 3
	m._refresh()
	olhar(Vector3(-20, 0.1, -12.6), 0.0, 0.12)
	var k: Machine = m._machine.planet
	k._t = 0.1
	await espera(2.0)
	for i in 3:
		print(k.global_position, k._parts[0].position, k._parts[0].scale, k._parts[0].get_child_count(), k._parts[0].is_visible_in_tree())
		await foto("h%d" % i)
		await espera(0.35)

func niveis() -> void:   # reforma e sala de cada nível
	m.cenas = true
	Game.levels.wing1 = 0
	for n in [1, 2, 3, 4]:
		if n == 3:
			Game.levels.wing1 = 1
			m._refresh()
		m.state = "jogo"
		Game.total = Game.NIVEIS[n - 1]
		Game._add(0.0, 0.0)
		var v: Intro = m.viagem
		while v.t < 1.0:
			await get_tree().process_frame
		if n == 1: await foto("n0_fora")
		while v.t < 4.6:
			await get_tree().process_frame
		await foto("n%d_fora" % n)
		v.finish()
		m.player.frozen = true
		olhar(Vector3(3, 0.1, -10), PI + 0.35)
		await espera(3.4)
		await foto("n%d_sala" % n)

func viaja() -> void:
	Game.fase = int(OS.get_cmdline_user_args()[2])
	tudo(Game.fase, 3)
	total([1e6, 1e9][Game.fase])
	m.viajar()
	var v: Viagem = m.viagem
	var i := 0
	var ini := 0.0
	for r: Array in v._rota:
		if r[0] != "liga" and r[0] != "bolo":
			for q: float in [0.35, 0.8]:
				if v.t < ini - 0.1: v.seek(ini - 0.05)
				while v.t < ini + r[1] * q: await get_tree().process_frame
				await foto("v%s_%d" % [OS.get_cmdline_user_args()[2], i])
				i += 1
		ini += r[1]
	v.finish()
	m.player.frozen = true
	olhar(Vector3(-37, 0.1, -9), PI + 0.3)
	await espera(1.5)
	await foto("v%s_sala" % OS.get_cmdline_user_args()[2])

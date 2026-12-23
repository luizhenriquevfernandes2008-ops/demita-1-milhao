extends "res://tests/fases.gd"
## Menus e salas. uso: telas.tscn -- <pasta> menus | salas
func menus() -> void:
	m.to_menu()
	await espera(1.6)
	await foto("t_menu")
	m.menu.options(m.menu.title)
	await espera(0.6)
	await foto("t_opcoes")
	m.menu.amigos()
	await espera(0.6)
	await foto("t_amigos")
	Rede.criar()
	m.menu.sala()
	await espera(0.6)
	await foto("t_sala")
	m.start_play()
	m.player.frozen = true
	await espera(1.0)
	m.pause()
	await espera(0.6)
	await foto("t_pausa")
	Rede.sair()

func salas() -> void:
	Game.money = 500
	Game.earned = 1e6
	Game._reveal()
	for v: Array in [[0.0, "s0"], [2e4, "s2"], [2e5, "s4"]]:
		total(v[0])
		olhar(Vector3(-1, 0.1, 9), 0.0)
		await espera(3.2)
		await foto(v[1])
	olhar(Vector3(1, 0.1, 3), PI - 0.5)
	await espera(0.6)
	await foto("s_fundo")
	tudo(0, 3)
	total(2e5)
	olhar(Vector3(-20, 0.1, 6), 0.15)
	await espera(1.5)
	await foto("s_ala1")
	olhar(Vector3(-40, 0.1, 6), -0.15)
	await espera(1.5)
	await foto("s_ala2")
	olhar(Vector3(-2, 0.1, 4), 0.0)
	Game.money = 1e9
	Game.changed.emit()
	for i in 6:
		var e: Employee = m._spawn(Vector3(-3.4 + i * 0.55, 0.9, 2.6 - (i % 2) * 0.5), 0)
		e._speed = 0.0
	await espera(0.25)
	m.player.kick()
	for i in 12:
		if m.find_children("*", "Sprite3D", false, false).size() + m.get_children().filter(func(c: Node) -> bool: return c is Node3D and c.get_child_count() == 3 and c.get_child(0) is Sprite3D).size() > 0:
			break
		m.impact(m.player.position + Vector3(-1.2 + i * 0.2, 1.5, -3.5), true)
	await espera(0.22)
	await foto("s_chute")

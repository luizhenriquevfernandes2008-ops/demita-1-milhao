extends "res://tests/fases.gd"
## O Programador. uso: dev.tscn -- <pasta> easter
func ok(c: bool, t: String) -> void:
	print("OK    " if c else "FALHA ", t)

func easter() -> void:
	Game.money = 500
	total(2e4)
	Game.levels["glove"] = 6
	Game.levels["belt"] = 5
	m._refresh()
	olhar(Vector3(-1, 0.1, 9), 0.0)
	m._dev_t = 9999.0
	for i in 34:
		m._spawn(Vector3(randf_range(-6, 6), 0.9, randf_range(-9, 5)), 0)
	m._dev_t = 0.05
	await espera(0.4)
	var e: Employee = Employee.dev_vivo
	ok(is_instance_valid(e) and e.dev, "apareceu sozinho pelo relógio")
	e.position = Vector3(5.7, 0.9, 2.0)
	m._punch()
	await espera(0.3)
	ok(not e.flying, "a luva não demite o programador")
	e.position = Vector3(-1.2, 0.9, 1.0)
	e._target = Vector3(-1.2, 0, 1.0)
	e._wait = 99.0
	e._vis.rotation.y = 0.0
	await espera(2.5)
	await foto("d_longe")
	var perto := 9.0
	for x: Employee in get_tree().get_nodes_in_group("employees"):
		if x != e and not x.flying:
			perto = minf(perto, Vector2(x.position.x - e.position.x, x.position.z - e.position.z).length())
	print("      mais perto dele: %.2f m" % perto)
	olhar(Vector3(-0.6, 0.1, 4.3), 0.17)
	await espera(0.3)
	await foto("d_perto")
	var d := Employee.desempacotar(Employee.empacotar([e]))
	ok(d[e.nid][1] == "dev" and absf(d[e.nid][4] - 1.0) < 0.02, "vai certo pela rede do coop")
	var t0 := Game.total
	e.rastro = true
	e.launch(Vector3(0, 4, -24), Game.kick_mult())
	await espera(0.12)
	await foto("d_voo")
	for i in 60:
		if Game.total > t0 + 30: break
		await espera(0.05)
	ok(Game.total > t0 + 30, "chute pagou o bônus")
	await espera(0.5)
	await foto("d_travou")
	await espera(1.1)
	await foto("d_bonus")
	await espera(6.5)
	ok(get_tree().get_first_node_in_group("travou") == null and not is_instance_valid(Employee.dev_vivo), "tudo voltou ao normal")
	var f: Employee = m.chamar_dev()
	f._idade = 54.9
	await espera(0.5)
	ok(not is_instance_valid(f), "vai embora se ninguém chutar")

func posar() -> void:
	total(2e4)
	olhar(Vector3(-0.55, 0.1, 3.6), 0.2)
	m._dev_t = 9999.0
	m._hire = 9999.0
	await espera(3.0)
	var e: Employee = m.chamar_dev()
	e.position = Vector3(-1.2, 0.9, 1.0)
	e._target = Vector3(-1.2, 0, 1.0)
	e._wait = 99.0
	e._vis.rotation.y = 0.25
	var i := 0
	for b: Array in [[-0.15, -1.25, 0.35], [-0.15, -1.25, -0.35], [0.15, -1.45, 0.6]]:
		Employee.BRACO = b
		e._vis.rotation.y = 0.45 if i < 2 else 0.0
		await espera(0.4)
		await foto("p%d" % i)
		i += 1

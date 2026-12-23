extends Node
## Duas cópias do jogo na mesma máquina. uso: coop.tscn -- sala | visita <pasta de fotos>
var m: Node3D
var quem := ""
var foto_em := ""

func check(ok: bool, msg: String) -> void:
	print(quem, " OK    " if ok else " FALHA ", msg)

func espera(t: float) -> void:
	await get_tree().create_timer(t).timeout

func ate(f: Callable, t: float) -> bool:
	while t > 0.0 and not f.call():
		await espera(0.1)
		t -= 0.1
	return f.call()

func foto(n: String) -> void:
	if foto_em != "":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/f_%s.png" % [foto_em, n])

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	quem = a[0]
	foto_em = a[1] if a.size() > 1 else ""
	Game.skip_menu = true
	Game.path = "user://save_coop_%s.json" % quem
	Game.reset()
	m = (load("res://main.tscn") as PackedScene).instantiate()
	add_child(m)
	await espera(0.5)
	if quem == "sala":
		await sala()
	else:
		await visita()
	Rede.sair()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Game.path))
	print(quem, " FIM")
	get_tree().quit()

func sala() -> void:
	Config.apelido = "Ana"
	check(Rede.enderecos(Rede.codificar("187.10.20.30", "192.168.77.5")) == ["187.10.20.30", "192.168.77.5"], "código guarda os dois endereços")
	check(Rede.enderecos("banana").is_empty() and Rede.enderecos("26.1.2.3") == ["26.1.2.3"], "código errado é recusado, IP digitado vale")
	check(not Rede.publico("100.70.1.1") and not Rede.publico("192.168.0.2") and Rede.publico("187.10.20.30"), "reconhece IP que não é da internet")
	check(Rede.criar(), "sala criada")
	Game.money = 50.0
	Game.earned = 5000.0
	Game.levels["blower"] = 2
	Game.levels["meeting"] = 1
	Game._calc()
	Game._reveal()
	check(await ate(func() -> bool: return Rede.jogadores.size() == 2, 25.0), "amigo entrou")
	check(Rede.avatares.size() == 1 and Game.jogadores == 2, "amigo tem boneco")
	var antes := Game.total
	check(await ate(func() -> bool: return Game.total > antes, 12.0), "chute do amigo demite aqui")
	check(await ate(func() -> bool: return Game.lv("kick") == 1, 10.0), "compra do amigo vale aqui")
	await espera(5.0)
	m.cenas = true
	Game._add(Game.goal(), 0.0)
	await espera(0.3)
	m._final.press()
	check(await ate(func() -> bool: return m.state == "viagem" or Game.fase == 1, 6.0), "viagem começou")
	check(await ate(func() -> bool: return Game.fase == 1 and m.state == "jogo", 40.0), "chegou na Lua")
	await espera(24.0)   # a cena do amigo pode terminar depois

func visita() -> void:
	Config.apelido = "Beto"
	Game.money = 777.0
	Game.total = 42.0
	Game.save_game()
	await espera(1.5)
	Rede.entrar("127.0.0.1")
	check(await ate(func() -> bool: return Rede.dentro, 10.0), "entrei na sala")
	check(absf(Game.money - 50.0) < 40.0 and Game.lv("blower") == 2, "vejo a empresa da Ana")
	check(await ate(func() -> bool: return get_tree().get_nodes_in_group("employees").size() > 3, 5.0), "vejo os funcionários")
	await espera(1.0)
	var es := get_tree().get_nodes_in_group("employees")
	check(es.all(func(e: Employee) -> bool: return e.boneco and e.position.is_finite()), "todos são cópias")
	var p: Player = m.player
	p.frozen = true
	var antes := Game.total
	for i in 14:   # vai até alguém e chuta
		var alvo: Employee = null
		for e: Employee in get_tree().get_nodes_in_group("employees"):
			if not e.flying and not e.counted and (alvo == null or e.position.z < alvo.position.z):
				alvo = e
		if alvo:
			p.position = Vector3(alvo.position.x, 0.1, alvo.position.z + 1.0)
			p.rotation.y = 0.0
			await get_tree().physics_frame
			p.kick()
			if i == 2:
				await espera(0.12)
				await foto("coop_chute")
		await espera(0.45)
	check(await ate(func() -> bool: return Game.total > antes, 4.0), "meu chute conta")
	Game.buy("kick")
	check(await ate(func() -> bool: return Game.lv("kick") >= 1, 4.0), "minha compra volta para mim")
	p.position = Vector3(0, 0.1, 9)
	(Rede.avatares.values()[0] as Avatar).chutar()
	await espera(0.3)
	var av: Avatar = Rede.avatares.values()[0]
	p.position = av.position + Vector3(0.6, 0, 2.6)
	p.rotation.y = 0.2
	await espera(0.4)
	await foto("coop_avatar")
	check(await ate(func() -> bool: return m.state == "viagem", 15.0), "fui junto para a viagem")
	var t0 := Time.get_ticks_msec()
	check(await ate(func() -> bool: return m.state == "jogo" and Game.fase == 1, 60.0), "cheguei na Lua junto")
	print("viagem: ", (Time.get_ticks_msec() - t0) / 1000.0, " s, estado ", m.state, " fase ", Game.fase)
	await espera(1.5)
	await foto("coop_lua")
	check(await ate(func() -> bool: return not Rede.ativo, 40.0), "sala fechada pelo anfitrião")
	check(Game.money == 777.0 and Game.total == 42.0 and not Game.espelho and Game.fase == 0, "minha empresa voltou inteira")
	check(m.state == "menu", "voltei para o menu")
	await espera(0.5)
	await foto("coop_aviso")

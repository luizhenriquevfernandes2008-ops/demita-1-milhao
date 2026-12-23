extends Node
## Joga sozinho: chuta de verdade, compra olhando para os totens, mede quadros e tira fotos.
## godot res://tests/robo.tscn -- <pasta>

var dir := ""
var main: Node
var p: Player


func shot(n: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/r_%s.png" % [dir, n])


func frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


## Fica atrás de alguém, virado para a janela, e chuta.
func hunt(seconds: float) -> void:
	for k in int(seconds / 0.45):
		var best: Employee = null
		for e: Node in get_tree().get_nodes_in_group("employees"):
			var w := e as Employee
			if not w.flying and absf(w.position.x) < 8.0 and (best == null or w.position.z < best.position.z):
				best = w
		if best:
			p.position = Vector3(best.position.x, 0.1, minf(best.position.z + 1.3, 12.5))
			p.rotation.y = 0.0
			p.cam.rotation.x = -0.12
			await frames(2)
			p.kick()
		await frames(25)


func check(ok: bool, msg: String) -> void:
	print("OK    " if ok else "FALHA ", msg)


func _ready() -> void:
	dir = OS.get_cmdline_user_args()[0]
	Game.save_enabled = false
	Game.skip_menu = true
	Game.reset()
	main = load("res://main.tscn").instantiate()
	add_child(main)
	p = main.player
	p.frozen = true
	await frames(40)
	await shot("inicio")
	await hunt(9.0)
	check(Game.total > 0, "chutes contam: %d demitidos, $%.1f" % [Game.total, Game.money])
	check(main.get_tree().get_nodes_in_group("employees").size() > 0, "tem gente no escritório")
	Game.earned = 1e13
	Game.money = 1e13
	Game._reveal()
	await frames(70)
	main.hud._queue.clear()
	var bought := 0
	for w in 3:   # compra ala por ala; a última compra de cada uma abre a parede
		for s: Station in main.find_children("*", "StaticBody3D", true, false).filter(func(n: Node) -> bool: return n is Station and n.id != "final" and int(Game.UPGRADES[n.id].ala) == w):
			p.global_position = s.global_position + s.global_basis.z * 2.0 + Vector3(0, 0.1, 0)
			p.rotation.y = s.global_rotation.y
			p.cam.rotation.x = -0.05
			await frames(4)
			if p.looking_at() == s:
				s.press()
				bought += Game.lv(s.id)
			else:
				print("nao mirou ", s.id)
		await frames(70)
		if w == 1: await shot("totens")
	check(bought == main.hud._tem(), "totens comprados olhando para eles: %d de %d" % [bought, main.hud._tem()])
	p.position = Vector3(-6.0, 0.1, -0.6)
	p.rotation.y = PI / 2
	p.cam.rotation.x = 0.0
	await frames(30)
	await shot("parede")
	for id: String in Game.UPGRADES:
		Game.levels[id] = mini(4, int(Game.UPGRADES[id].max))
	Game.levels["hire"] = 12
	main._refresh()
	p.position = Vector3(-15.5, 0.1, 11.0)
	p.rotation.y = 0.35
	p.cam.rotation.x = -0.05
	await frames(200)
	for k in 3:
		await frames(35)
		await shot("ala1_%d" % k)
	p.position = Vector3(-36.0, 0.1, 9.0)
	p.rotation.y = 0.3
	for k in 3:
		await frames(40)
		await shot("ala2_%d" % k)
	p.position = Vector3(-20.0, 0.1, 6.0)
	p.rotation.y = 0.0
	p.throw_meeting()
	await frames(150)
	await shot("reuniao")
	await frames(28)
	await shot("explosao")
	for k in 40:
		p.blow(1.0 / 60)
		await frames(1)
	p.blow(1.0 / 60)
	p.set_physics_process(false)
	await shot("soprador")
	p.set_physics_process(true)
	p.position = Vector3(-15.5, 0.1, 11)
	p.rotation.y = -0.5
	var before := Game.total
	await frames(240)
	check(Game.total - before > Game.branch_rate() * 4.5, "máquinas demitem sozinhas: +%d em 4 s" % (Game.total - before))
	await shot("cheio")
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var t0 := Time.get_ticks_msec()
	var f0 := Engine.get_frames_drawn()
	await get_tree().create_timer(4.0).timeout
	print("ms/quadro %.1f com %d funcionários, %d prims" % [float(Time.get_ticks_msec() - t0) / (Engine.get_frames_drawn() - f0), get_tree().get_nodes_in_group("employees").size(), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	p.position = Vector3(1.5, 0.1, -13.2)
	p.rotation.y = 0.15
	p.cam.rotation.x = -0.45
	await frames(20)
	await shot("rua")
	p.position = Vector3(-20.2, 0.1, -13.0)
	p.rotation.y = 0.0
	p.cam.rotation.x = 0.0
	for k in 5:
		await frames(70)
		await shot("ceu_%d" % k)
	p.cam.rotation.x = -0.12
	var tgt: Employee = null
	for e: Node in get_tree().get_nodes_in_group("employees"):
		var w := e as Employee
		if not w.flying and w.position.z < -2.0: tgt = w
	if tgt:
		p.position = tgt.position + Vector3(0, -0.75, 1.3)
		p.rotation.y = 0
		await frames(2)
		p.kick()
		await frames(5)
		await shot("chute")
	Game._add(Game.goal(), 0)
	await frames(90)
	check(not p.ejected and main._final.visible, "bater a meta não acaba o jogo, só mostra o botão")
	await shot("meta")
	Game.fase = 2
	Game.total = 1e12
	main._refresh()
	main._final.press()
	await frames(40)
	await shot("final")
	await get_tree().create_timer(4.6).timeout
	check(main.hud._end != null, "tela final aparece")
	await shot("fim")
	get_tree().quit()

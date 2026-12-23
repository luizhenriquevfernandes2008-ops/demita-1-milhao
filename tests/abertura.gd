extends Node
## Fotografa a abertura em vários instantes, o menu, a pausa e as opções; confere o fluxo entre eles.

var dir := ""
var main: Node3D


func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/a_%s.png" % [dir, n])


func check(ok: bool, msg: String) -> void:
	print("OK    " if ok else "FALHA ", msg)


func key(k: Key) -> void:
	for down: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.pressed = down
		Input.parse_input_event(e)


func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	dir = OS.get_cmdline_user_args()[0]
	Game.save_enabled = false
	Game.reset()
	Config.viu_abertura = false
	Config.set_meta("teste", true)
	main = load("res://main.tscn").instantiate()
	add_child(main)
	await wait(0.8)
	check(main.state == "intro" and main.intro != null, "primeira vez abre com a cena de abertura")
	var it: Intro = main.intro
	it.auto = false
	var n := 0
	for at: float in [3.0, 5.4, 7.6, 10.5, 13.5, 18.0, 25.5, 30.0, 32.7, 33.9, 34.6, 35.4, 37.4, 38.6, 40.0]:
		while it.t < at - 0.6:
			it.seek(it.t + 0.4, 0.4)
		while it.t < at:
			it.seek(it.t + 0.033, 0.033)
			await get_tree().process_frame
		await shot("intro_%02d" % n)
		n += 1
	key(KEY_SPACE)
	await wait(0.9)
	check(main.state == "menu" and main.intro == null, "espaço pula para o menu")
	await wait(2.0)
	await shot("menu")
	check(Game.total == 0.0, "gente voando no menu não conta como demissão")
	main.menu.options(main.menu.title)
	await wait(0.2)
	await shot("opcoes")
	main.menu.title()
	var b: Button = main.menu._box.find_children("*", "Button", true, false)[0]
	b.pressed.emit()
	await wait(0.8)
	check(main.state == "jogo" and Game.playing and main.hud._root.visible and not main.player.frozen, "JOGAR começa a partida")
	await shot("jogo")
	key(KEY_ESCAPE)
	await wait(0.2)
	check(get_tree().paused, "Esc pausa")
	await shot("pausa")
	(main.menu._box.find_children("*", "Button", true, false)[0] as Button).pressed.emit()
	await wait(0.2)
	check(not get_tree().paused and main.menu._box == null, "Continuar volta ao jogo")
	Game._add(500, 900)
	main.pause()
	main.to_menu()
	await wait(0.3)
	check(not get_tree().paused and main.state == "menu", "dá para voltar ao menu")
	var labels: Array = main.menu._box.find_children("*", "Button", true, false).map(func(x: Button) -> String: return x.text)
	check("CONTINUAR" in labels and "Começar do zero" in labels, "menu mostra CONTINUAR com partida salva")
	main.wipe()
	check(Game.total == 0.0, "começar do zero apaga")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().quit()

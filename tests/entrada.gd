extends Node
## Testa teclado, mouse, save e os botões do final com eventos de entrada.

func key(k: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = down
	Input.parse_input_event(e)


func click(down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	Input.parse_input_event(e)


func frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func check(ok: bool, msg: String) -> void:
	print("OK    " if ok else "FALHA ", msg)


func _ready() -> void:
	Game.save_enabled = false
	Game.skip_menu = true
	Game.reset()
	var main: Node = load("res://main.tscn").instantiate()
	add_child(main)
	var p: Player = main.player
	await frames(10)
	click(true)
	await frames(12)
	check(Input.mouse_mode == Input.MOUSE_MODE_CAPTURED, "clique prende o mouse")
	var e := Employee.new()
	e.position = p.position + Vector3(0, 0.85, -1.2)
	e.add_to_group("employees")
	e.add_to_group("kickable")
	main.add_child(e)
	e._speed = 0.0   # parado: antes ele às vezes saía andando do alcance do chute
	await frames(40)
	click(false)
	check(e.flying or e.position.z < p.position.z - 3.0, "segurar o clique chuta")
	var z := p.position.z
	key(KEY_W, true)
	await frames(40)
	key(KEY_W, false)
	check(p.position.z < z - 2.0, "W anda para frente")
	p.position = Vector3(5, 0.1, -13.0)
	key(KEY_W, true)
	key(KEY_SHIFT, true)
	await frames(60)
	key(KEY_W, false)
	key(KEY_SHIFT, false)
	check(p.position.z > -14.0 and p.position.y > -0.5, "jogador não cai pela janela")
	Game.money = 8
	p.position = Vector3(7.4, 0.1, -11.5)
	p.rotation.y = -PI / 2
	await frames(4)
	key(KEY_E, true)
	await frames(3)
	key(KEY_E, false)
	check(Game.lv("kick") == 1 and Game.money < 8, "E compra no totem")
	await _new_things(main, p)
	for restart: bool in [false, true]:
		Game.fase = 2   # o final só existe na galáxia
		Game.has_won = false
		Game._add(Game.goal(), 0)
		await frames(3)
		main._final.press()
		await get_tree().create_timer(4.8).timeout
		var b: Array[Node] = main.hud._end.find_children("*", "Button", true, false)
		(b[1 if restart else 0] as Button).pressed.emit()
		await frames(150)
		check(not p.ejected and main.hud._root.visible and get_tree().get_nodes_in_group("employees").size() > 0 and (Game.total < 10) == restart,
			"recomeçar do zero" if restart else "continuar depois do final")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().quit()


func _new_things(main: Node, p: Player) -> void:
	Game.levels["blower"] = 3
	Game.levels["meeting"] = 1
	Game.levels["wing1"] = 1
	main._refresh()
	check(main._wings.has(1), "comprar a parede abre a ala nova")
	p.position = Vector3(-7.0, 0.1, -0.6)
	p.rotation.y = PI / 2
	key(KEY_W, true)
	await frames(80)
	key(KEY_W, false)
	check(p.position.x < -12.0, "dá para atravessar o buraco na parede")
	p.rotation.y = 0.0
	p.position = Vector3(-20, 0.1, 4)
	await frames(2)
	var e := Employee.new()
	e.wing = 1
	e.position = Vector3(-20, 0.9, 1.5)
	e.add_to_group("employees")
	main.add_child(e)
	var b := InputEventMouseButton.new()
	b.button_index = MOUSE_BUTTON_RIGHT
	b.pressed = true
	Input.parse_input_event(b)
	await frames(50)
	check(e.position.z < -3.0, "botão direito sopra")
	b = b.duplicate()
	b.pressed = false
	Input.parse_input_event(b)
	key(KEY_Q, true)
	await frames(4)
	key(KEY_Q, false)
	check(p.bomb_cool > 0.0, "Q joga a reunião")
	await frames(200)
	Game.save_enabled = true   # grava e lê num arquivo só de teste
	Game.path = "user://save_teste.json"
	Game.money = 123.0
	Game.save_game()
	Game.reset()
	Game.load_game()
	check(Game.money == 123.0 and Game.lv("wing1") == 1, "save guarda e carrega")
	var f := FileAccess.open(Game.path, FileAccess.WRITE)
	f.store_string('{"levels":{"kick":10},"money":5,"total":99,"won":true}')
	f.close()
	Game.reset()
	Game.load_game()
	check(Game.total == 0.0 and FileAccess.file_exists("user://save_teste_v1.json"), "save antigo é guardado e o jogo começa do zero")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Game.path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://save_teste_v1.json"))
	Game.save_enabled = false
	main._refresh()

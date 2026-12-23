extends Node
## Liga uma máquina por vez, em tempo acelerado, e conta quanta gente ela demite.

func _ready() -> void:
	Game.save_enabled = false
	Game.skip_menu = true
	Game.reset()
	var main: Node = load("res://main.tscn").instantiate()
	add_child(main)
	main.player.frozen = true
	Engine.time_scale = 4.0
	Engine.physics_ticks_per_second = 240
	Engine.max_physics_steps_per_frame = 32
	var n := [0]
	Game.fired.connect(func(_p: float, _c: float) -> void: n[0] += 1)
	for id: String in OS.get_cmdline_user_args():
		for level: int in [1, 6]:
			Game.reset()
			Game.levels["hire"] = 9
			Game.levels["wing1"] = 1
			Game.levels["wing2"] = 1
			Game.levels[id] = level
			Game.fase = 2 if id in ["laser", "antigrav", "hole", "planet"] else 0
			main._refresh()
			await get_tree().create_timer(5.0).timeout
			n[0] = 0
			var t0 := Game.total
			await get_tree().create_timer(40.0 if id in ["rocket", "planet"] else 16.0).timeout
			var ok: bool = Game.total - t0 > 500 if id in ["rocket", "planet"] else n[0] > 0
			print("%s %-9s nv%d: %.2f corpos/s, total +%d" % ["OK   " if ok else "FALHA", id, level, n[0] / 16.0, Game.total - t0])
	get_tree().quit()

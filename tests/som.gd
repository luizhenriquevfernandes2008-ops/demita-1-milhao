extends Node
## Grava o som do jogo (abertura ou partida cheia) e confere ids, volume geral e canais.
## uso: tests/som.tscn -- <pasta> abertura|inicio|cheio

func _ready() -> void:
	Game.save_enabled = false
	Game.skip_menu = true
	Game.reset()
	var a := OS.get_cmdline_user_args()
	var re := RegEx.create_from_string("Sfx\\.(?:play|at)\\(\"(\\w+)\"(?: if [^\"]*\"(\\w+)\")?")
	var miss := []
	for f: String in DirAccess.get_files_at("res://scripts"):
		if f.ends_with(".gd"):
			for m in re.search_all(FileAccess.get_file_as_string("res://scripts/" + f)):
				for g in [1, 2]:
					if m.get_string(g) != "" and not Sfx._sounds.has(m.get_string(g)):
						miss.append(f + ":" + m.get_string(g))
	print("%s todos os sons chamados existem %s" % ["FALHA" if miss else "OK   ", miss])
	var ok := true
	for i in range(1, AudioServer.bus_count):
		ok = ok and AudioServer.get_bus_index(AudioServer.get_bus_send(i)) < i
	print("%s canais: %s" % ["OK   " if ok else "FALHA", range(AudioServer.bus_count).map(func(i: int) -> String: return "%s>%s" % [AudioServer.get_bus_name(i), AudioServer.get_bus_send(i)])])
	var rec := AudioEffectRecord.new()
	AudioServer.add_bus_effect(0, rec)
	var main: Node = load("res://main.tscn").instantiate()
	add_child(main)
	var secs := 22.0
	if a[1] == "abertura":
		main.start_intro()
		secs = 44.0
	else:
		if a[1] == "cheio":
			for id: String in Game.UPGRADES:
				if id != "final":
					Game.levels[id] = 3 if int(Game.UPGRADES[id].max) >= 3 else 1
			main._refresh()
		main.player.frozen = true
	await get_tree().create_timer(0.5).timeout
	rec.set_recording_active(true)
	var t := 0.0
	while t < secs:
		if a[1] != "abertura":
			main.player.position.z = -9.0 + 3.0 * sin(t * 0.7)
			main.player.kick()
			if a[1] == "cheio" and fmod(t, 6.0) > 4.0:
				main.player.blow(0.016)
		await get_tree().process_frame
		t += get_process_delta_time()
	rec.set_recording_active(false)
	rec.get_recording().save_to_wav(a[0] + "/som_%s.wav" % a[1])
	print("tocados ", Sfx.tocados)
	get_tree().quit()

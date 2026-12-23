extends Node
## Preferências do jogador (volume, sensibilidade, qualidade, tela cheia). Ficam separadas do progresso.

const PATH := "user://config.cfg"
var musica := 0.6
var efeitos := 0.8
var sensibilidade := 1.0
var qualidade := 1        # 0 leve, 1 normal, 2 bonito
var tela_cheia := false
var viu_abertura := false
var apelido := "Chefe"    # nome no coop


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for b: String in ["Musica", "Efeitos"]:
		if AudioServer.get_bus_index(b) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
	var f := ConfigFile.new()
	if f.load(PATH) == OK:
		for k: String in ["musica", "efeitos", "sensibilidade", "qualidade", "tela_cheia", "viu_abertura", "apelido"]:
			set(k, f.get_value("jogo", k, get(k)))
	aplicar()


func aplicar() -> void:
	for p: Array in [["Musica", musica], ["Efeitos", efeitos]]:
		var i := AudioServer.get_bus_index(p[0])
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(p[1], 0.0001)))
		AudioServer.set_bus_mute(i, p[1] < 0.01)
	var v := get_viewport()
	v.scaling_3d_scale = [0.6, 0.77, 1.0][qualidade]
	v.msaa_3d = Viewport.MSAA_DISABLED if qualidade == 0 else Viewport.MSAA_2X
	if DisplayServer.get_name() != "headless" and not Game.skip_menu:
		var m := DisplayServer.WINDOW_MODE_FULLSCREEN if tela_cheia else DisplayServer.WINDOW_MODE_WINDOWED
		var cur := DisplayServer.window_get_mode()
		if tela_cheia != (cur == DisplayServer.WINDOW_MODE_FULLSCREEN):
			DisplayServer.window_set_mode(m)
	get_tree().call_group("mundo", "qualidade")


func salvar() -> void:
	aplicar()
	if Game.skip_menu or has_meta("teste"):   # testes não mexem nas preferências de verdade
		return
	var f := ConfigFile.new()
	for k: String in ["musica", "efeitos", "sensibilidade", "qualidade", "tela_cheia", "viu_abertura", "apelido"]:
		f.set_value("jogo", k, get(k))
	f.save(PATH)

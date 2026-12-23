extends Node
## Coop online: quem cria a sala roda o jogo de verdade; os amigos recebem uma cópia e mandam o que fazem.

signal mudou                      # lista de jogadores ou situação da conexão
const PORTA := 24545
const MAX := 4
const VERSAO := 1
const LETRAS := "0123456789ABCDEFGHJKMNPQRSTVWXYZ"
const CORES := ["chefe", "chefe_b", "chefe_c", "chefe_d"]

var main: Node3D
var ativo := false
var dentro := false               # cliente já aceito na sala
var jogadores := {}               # id -> [nome, cor]
var avatares := {}
var codigo := ""
var aviso := ""
var internet := 0                 # 0 procurando, 1 porta aberta, -1 não deu
var _upnp: UPNP
var _thread: Thread
var _tentar: Array = []
var _espera := 0.0
var _t_eu := 0.0
var _t_gente := 0.0
var _t_estado := 0.0
var _guardado: Array = []         # último estado recebido enquanto o cliente via uma cena
var _ult_chute := {}
var _sopro := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	multiplayer.peer_disconnected.connect(_saiu)
	multiplayer.connected_to_server.connect(func() -> void:
		_espera = 8.0
		_ola.rpc_id(1, VERSAO, Config.apelido))
	multiplayer.connection_failed.connect(_proximo)
	multiplayer.server_disconnected.connect(func() -> void: _cair("O anfitrião fechou a sala."))


func anfitriao() -> bool:
	return ativo and not Game.espelho


# ---- criar, entrar e sair

func criar() -> bool:
	sair()
	var p := ENetMultiplayerPeer.new()
	if p.create_server(PORTA, MAX - 1) != OK:
		aviso = "Não consegui abrir a sala. Já tem outro jogo aberto neste PC?"
		mudou.emit()
		return false
	multiplayer.multiplayer_peer = p
	ativo = true
	aviso = ""
	internet = 0
	jogadores = {1: [Config.apelido, 0]}
	_contar()
	codigo = codificar("0.0.0.0", ip_local())
	if not Game.skip_menu:   # o roteador pode demorar para responder: fora da linha principal
		_thread = Thread.new()
		_thread.start(_abrir_porta)
	mudou.emit()
	return true


func _abrir_porta() -> void:
	var u := UPNP.new()
	var ip := ""
	if u.discover(2000, 2, "InternetGatewayDevice") == UPNP.UPNP_RESULT_SUCCESS and u.get_gateway() and u.get_gateway().is_valid_gateway():
		var ok := u.add_port_mapping(PORTA, PORTA, "Demita 1 Milhao", "UDP", 14400)
		if ok != UPNP.UPNP_RESULT_SUCCESS:   # alguns roteadores só aceitam sem prazo
			ok = u.add_port_mapping(PORTA, PORTA, "Demita 1 Milhao", "UDP", 0)
		if ok == UPNP.UPNP_RESULT_SUCCESS:
			ip = u.query_external_address()
	_porta_pronta.call_deferred(u, ip)


func _porta_pronta(u: UPNP, ip: String) -> void:
	_thread.wait_to_finish()
	_thread = null
	if not anfitriao():
		if ip != "":
			u.delete_port_mapping(PORTA, "UDP")
		return
	_upnp = u if ip != "" else null
	internet = 1 if publico(ip) else -1
	if internet == 1:
		codigo = codificar(ip, ip_local())
	mudou.emit()


func entrar(texto: String) -> void:
	sair()
	_tentar = enderecos(texto)
	if _tentar.is_empty():
		aviso = "Esse código não parece certo. Confere com quem criou a sala."
		mudou.emit()
		return
	_proximo()


func _proximo() -> void:
	if _tentar.is_empty():
		sair()
		aviso = "Não deu para conectar. A sala está aberta? Se vocês não estão na mesma rede, veja a ajuda no LEIA-ME."
		mudou.emit()
		return
	var p := ENetMultiplayerPeer.new()
	if p.create_client(_tentar.pop_front(), PORTA) != OK:
		_proximo()
		return
	multiplayer.multiplayer_peer = p
	aviso = "Procurando a sala..."
	_espera = 6.0
	mudou.emit()


func sair() -> void:
	_espera = 0.0
	_tentar.clear()
	if multiplayer.multiplayer_peer is ENetMultiplayerPeer:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	if _upnp:
		_upnp.delete_port_mapping(PORTA, "UDP")
		_upnp = null
	for a: Node in avatares.values():
		a.queue_free()
	avatares.clear()
	jogadores.clear()
	_ult_chute.clear()
	_guardado.clear()
	codigo = ""
	ativo = false
	dentro = false
	if Game.espelho:   # volta para a empresa do próprio jogador
		Game.espelho = false
		Game.companies = 0
		Game.reset()
		Game.load_game()
		if main:
			main.recarregar()
	_contar()
	mudou.emit()


func _cair(motivo: String) -> void:
	var jogando := dentro
	sair()
	aviso = motivo
	if jogando and main:
		main.caiu(motivo)
	mudou.emit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		sair()
	elif what == NOTIFICATION_PREDELETE and _thread:
		_thread.wait_to_finish()


func _contar() -> void:
	Game.jogadores = maxi(1, jogadores.size())


# ---- código da sala: os dois endereços (internet e rede local) em 13 letras

static func ip_local() -> String:
	var bom := "127.0.0.1"
	var nota := 0
	for ip: String in IP.get_local_addresses():
		var n := 3 if ip.begins_with("192.168.") else (2 if ip.begins_with("10.") else (1 if ip.begins_with("172.") else 0))
		if ip.count(".") == 3 and n > nota:
			nota = n
			bom = ip
	return bom


static func publico(ip: String) -> bool:
	var p := ip.split(".")
	if p.size() != 4 or not ip.is_valid_ip_address():
		return false
	var a := int(p[0])
	var b := int(p[1])
	return not (a in [0, 10, 127] or a >= 224 or (a == 192 and b == 168) or (a == 172 and b >= 16 and b < 32) or (a == 100 and b >= 64 and b < 128) or (a == 169 and b == 254))


static func codificar(ext: String, loc: String) -> String:
	var bits := ""
	for ip: String in [ext, loc]:
		for x: String in ip.split("."):
			bits += String.num_int64(int(x), 2).lpad(8, "0")
	bits += "0"
	var s := ""
	for i in 13:
		s += LETRAS[bits.substr(i * 5, 5).bin_to_int()]
	return "%s-%s-%s" % [s.substr(0, 5), s.substr(5, 4), s.substr(9, 4)]


static func enderecos(texto: String) -> Array:
	var t := texto.strip_edges()
	if t.count(".") == 3:
		return [t] if t.is_valid_ip_address() else []
	t = t.to_upper().replace("-", "").replace(" ", "").replace("O", "0").replace("I", "1").replace("L", "1")
	if t.length() != 13:
		return []
	var bits := ""
	for c in t:
		var i := LETRAS.find(c)
		if i < 0:
			return []
		bits += String.num_int64(i, 2).lpad(5, "0")
	var ips := ["", ""]
	for k in 2:
		var p: Array[String] = []
		for i in 4:
			p.append(str(bits.substr((k * 4 + i) * 8, 8).bin_to_int()))
		ips[k] = ".".join(p)
	var perto: bool = (ips[1] as String).get_base_dir() == "" and (ips[1] as String).rsplit(".", true, 1)[0] == ip_local().rsplit(".", true, 1)[0]
	var r := []
	if perto:
		r.append(ips[1])
	if ips[0] != "0.0.0.0":
		r.append(ips[0])
	if not perto:
		r.append(ips[1])
	return r


# ---- entrada na sala

@rpc("any_peer", "call_remote", "reliable")
func _ola(versao: int, nome: String) -> void:
	if not anfitriao():
		return
	var id := multiplayer.get_remote_sender_id()
	if jogadores.has(id):
		return
	if versao != VERSAO:
		_recusar.rpc_id(id, "Vocês estão com versões diferentes do jogo.")
		return
	var usadas := jogadores.values().map(func(j: Array) -> int: return j[1])
	var cor := 1
	while cor in usadas:
		cor += 1
	jogadores[id] = [limpar(nome), mini(cor, MAX - 1)]
	_contar()
	_lista.rpc(jogadores)
	_bemvindo.rpc_id(id, Game.estado(), main.state == "viagem")
	_arrumar()
	main.hud.toast("%s entrou na sala" % jogadores[id][0], "m_amigos")


static func limpar(nome: String) -> String:
	var n := nome.strip_edges().strip_escapes().replace("|", "").left(14)
	return n if n != "" else "Chefe"


@rpc("authority", "call_remote", "reliable")
func _recusar(motivo: String) -> void:
	_cair(motivo)


@rpc("authority", "call_remote", "reliable")
func _lista(l: Dictionary) -> void:
	jogadores = l
	_contar()
	_arrumar()


@rpc("authority", "call_remote", "reliable")
func _bemvindo(e: Array, _em_cena: bool) -> void:
	Game.save_game()   # guarda a empresa do próprio jogador antes de virar visita
	_espera = 0.0
	_tentar.clear()
	Game.reset()
	Game.espelho = true
	ativo = true
	dentro = true
	aviso = ""
	Game.espelhar(e, true)
	_arrumar()
	main.entrar_coop()


func _saiu(id: int) -> void:
	if not jogadores.has(id):
		return
	if main and anfitriao():
		main.hud.toast("%s saiu da sala" % jogadores[id][0], "m_amigos")
		jogadores.erase(id)
		_contar()
		_lista.rpc(jogadores)
	_arrumar()


## Um boneco para cada um dos outros jogadores.
func _arrumar() -> void:
	var eu := multiplayer.get_unique_id()
	for id: int in avatares.keys():
		if not jogadores.has(id):
			(avatares[id] as Node).queue_free()
			avatares.erase(id)
	for id: int in jogadores:
		if id != eu and not avatares.has(id) and main:
			var a := Avatar.new()
			a.nome = jogadores[id][0]
			a.cor = clampi(jogadores[id][1], 0, CORES.size() - 1)
			main.add_child(a)
			avatares[id] = a
	mudou.emit()


# ---- o tempo todo

func _process(delta: float) -> void:
	if _espera > 0.0:
		_espera -= delta
		if _espera <= 0.0:
			_proximo()
	if not ativo or main == null or jogadores.size() < 2 or (Game.espelho and not dentro):
		return
	_t_eu -= delta
	if _t_eu <= 0.0:
		_t_eu = 1.0 / 15.0
		var p: Player = main.player
		_eu.rpc(p.global_position, p.rotation.y, p.cam.rotation.x, main.state == "jogo" and not p.ejected)
	if Game.espelho:
		if main.state == "jogo" and not _guardado.is_empty():
			var e := _guardado
			_guardado = []
			_mostrar(e)
		return
	_t_gente -= delta
	if _t_gente <= 0.0 and main.state == "jogo":
		_t_gente = 1.0 / 15.0
		_gente.rpc(Employee.empacotar(get_tree().get_nodes_in_group("employees")))
	_t_estado -= delta
	if _t_estado <= 0.0:
		_t_estado = 0.2
		_estado.rpc(Game.estado())


@rpc("any_peer", "call_remote", "unreliable_ordered", 1)
func _eu(pos: Vector3, yaw: float, pitch: float, visivel: bool) -> void:
	var a: Avatar = avatares.get(multiplayer.get_remote_sender_id())
	if a and pos.is_finite() and is_finite(yaw) and is_finite(pitch):
		a.mover(pos, yaw, pitch, visivel)


@rpc("authority", "call_remote", "unreliable_ordered", 2)
func _gente(b: PackedByteArray) -> void:
	if dentro and main.state == "jogo":
		main.espelhar_gente(Employee.desempacotar(b))


@rpc("authority", "call_remote", "reliable", 3)
func _estado(e: Array) -> void:
	if not dentro:
		return
	if main.state == "jogo":
		_mostrar(e)
	else:
		_guardado = e


func _mostrar(e: Array) -> void:
	var ganho := Game.espelhar(e)
	if ganho > 0.0:
		get_tree().call_group("hud", "popup", "+$" + Game.fmt(ganho))
		Sfx.play("moeda", -9.0, 0.9 + 0.02 * mini(Game.combo, 30))


# ---- pedidos dos amigos para o anfitrião

func _vale(pos: Vector3, dir: Vector3) -> bool:
	return anfitriao() and jogadores.has(multiplayer.get_remote_sender_id()) and main.state == "jogo" and not main.player.ejected and pos.is_finite() and dir.is_finite()


func chutou(pos: Vector3, dir: Vector3) -> void:
	if ativo:
		_gesto.rpc()
		if Game.espelho:
			_chutar.rpc_id(1, pos, dir)


@rpc("any_peer", "call_remote", "reliable")
func _chutar(pos: Vector3, dir: Vector3) -> void:
	var id := multiplayer.get_remote_sender_id()
	var agora := Time.get_ticks_msec()
	if not _vale(pos, dir) or agora - int(_ult_chute.get(id, -9999)) < 300:
		return
	_ult_chute[id] = agora
	main.golpe(pos, Vector3(dir.x, 0, dir.z).normalized())


@rpc("any_peer", "call_remote", "unreliable")
func _gesto() -> void:
	var a: Avatar = avatares.get(multiplayer.get_remote_sender_id())
	if a:
		a.chutar()


func soprou(pos: Vector3, dir: Vector3, delta: float) -> void:
	_sopro += delta
	if _sopro > 0.05:
		_soprar.rpc_id(1, pos, dir, _sopro)
		_sopro = 0.0


@rpc("any_peer", "call_remote", "unreliable")
func _soprar(pos: Vector3, dir: Vector3, delta: float) -> void:
	if _vale(pos, dir) and is_finite(delta):
		main.sopro(pos, Vector3(dir.x, 0, dir.z).normalized(), clampf(delta, 0.0, 0.1))


func reuniao(pos: Vector3, v: Vector3) -> void:
	if ativo:
		_reuniao.rpc(pos, v)


@rpc("any_peer", "call_remote", "reliable")
func _reuniao(pos: Vector3, v: Vector3) -> void:
	var id := multiplayer.get_remote_sender_id()
	if not jogadores.has(id) or main.state != "jogo" or not pos.is_finite() or not v.is_finite() or Game.lv("meeting") == 0:
		return
	var agora := Time.get_ticks_msec()
	if agora - int(_ult_chute.get(-id, -99999)) < Game.meeting_cooldown() * 800.0:
		return
	_ult_chute[-id] = agora
	main.meeting(pos, v.limit_length(14.0))


func comprar(id: String) -> void:
	_comprar.rpc_id(1, id)


@rpc("any_peer", "call_remote", "reliable")
func _comprar(id: String) -> void:
	if not _vale(Vector3.ZERO, Vector3.ZERO):
		return
	if id == "final":
		if Game.final_ready():
			Game.ending.emit()
	elif Game.UPGRADES.has(id) and Game.is_revealed(id):
		Game.buy(id)
		_t_estado = 0.0


# ---- cenas: o anfitrião puxa todo mundo

func cena_final() -> void:
	if anfitriao():
		_cena_final.rpc(Game.estado())


@rpc("authority", "call_remote", "reliable", 3)
func _cena_final(e: Array) -> void:
	if dentro and main.state == "jogo":
		Game.espelhar(e, true)
		main._on_won()


func escolha(restart: bool) -> void:
	if anfitriao():
		_escolha.rpc(restart)


@rpc("authority", "call_remote", "reliable", 3)
func _escolha(restart: bool) -> void:
	if dentro:
		main.voltar_do_fim(restart)

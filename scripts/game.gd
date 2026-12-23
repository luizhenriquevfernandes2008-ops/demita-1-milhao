extends Node
## Estado, economia e save. Todo o balanceamento fica em UPGRADES e nas funções abaixo.

signal changed
signal fired(people: float, cash: float)
signal bought(id: String)
signal won
signal revealed(id: String)
signal ending
signal nivel_up(n: int)

## Metas de cada fase: Terra, Lua e galáxia.
const GOALS := [1e6, 1e9, 1e12]
const GOAL_NAMES := ["1.000.000", "1 bilhão", "1 trilhão"]
const PLACES := ["Terra", "Lua", "Centro da Galáxia"]
## A empresa sobe de nível nestes totais de demitidos (só na Terra).
const NIVEIS := [100.0, 1e3, 1e4, 1e5]
const NIVEL_NOMES := ["Salinha Mofada", "Escritório de Verdade", "Andar Inteiro", "Empresa Chique", "Arranha-céu Dourado"]
const PERNAS := [["Sapato Social", "Chute mais forte"], ["Bota de Aço", "Vale 1,5x por chute"], ["Perna Robótica", "Vale 2x por chute"], ["Pezão Gigante", "Vale 3x por chute"], ["Perna Nuclear", "Vale 5x por chute"]]
const PERNA_NV := [0, 2, 4, 6, 9]
const PERNA_MULT := [1.0, 1.5, 2.0, 3.0, 5.0]
const SAVE_PATH := "user://save.json"

const SAVE_VERSION := 3

## ala: onde fica o totem (0 = escritório, 1 = automação, 2 = laboratório).
const UPGRADES := {
	"kick": {"ala": 0, "name": "Sapato Social", "desc": "Chute mais forte", "base": 4.0, "growth": 6.42, "max": 10},
	"hire": {"ala": 0, "name": "Vaga no LinkedIn", "desc": "Contrata mais rápido", "base": 10.0, "growth": 4.56, "max": 12},
	"pay": {"ala": 0, "name": "Corte de Custos", "desc": "Mais dinheiro por demissão", "base": 10.0, "growth": 3.36, "max": 20},
	"area": {"ala": 0, "name": "Demissão em Massa", "desc": "Chuta mais gente de uma vez", "base": 11.0, "growth": 10.66, "max": 8},
	"belt": {"ala": 0, "name": "Esteira do RH", "desc": "Leva direto pra janela", "base": 93.0, "growth": 12.82, "max": 6},
	"blower": {"ala": 0, "name": "Soprador de Gente", "desc": "Botão direito: sopra todo mundo", "base": 73.0, "growth": 18.67, "max": 6},
	"batch": {"ala": 0, "name": "Plano de Carreira", "desc": "Cada um leva a equipe junto", "base": 140.0, "growth": 6.29, "max": 12},
	"glove": {"ala": 0, "name": "Feedback Construtivo", "desc": "Uma luva de boxe gigante", "base": 300.0, "growth": 18.35, "max": 6},
	"wing1": {"ala": 0, "name": "Quebrar a Parede", "desc": "Abre a Ala de Automação", "base": 1100.0, "growth": 1.00, "max": 1},
	"ball": {"ala": 1, "name": "Bola de Demolição", "desc": "Reestruturação pesada", "base": 1600.0, "growth": 16.03, "max": 6},
	"meeting": {"ala": 1, "name": "Reunião Surpresa", "desc": "Q: rosquinhas que explodem", "base": 13000.0, "growth": 9.15, "max": 6},
	"catapult": {"ala": 1, "name": "Catapulta de Promoção", "desc": "Você vai longe na empresa", "base": 17000.0, "growth": 14.69, "max": 6},
	"branch": {"ala": 1, "name": "Abrir Filial", "desc": "Demite sozinha, o tempo todo", "base": 48000.0, "growth": 2.95, "max": 15},
	"fan": {"ala": 1, "name": "Ventos da Mudança", "desc": "Turbina que varre o corredor", "base": 87000.0, "growth": 10.12, "max": 6},
	"gold": {"ala": 1, "name": "Sobrinho do Dono", "desc": "Aparece gente dourada: vale 20x", "base": 560000.0, "growth": 8.82, "max": 6},
	"vacuum": {"ala": 1, "name": "Aspirador de Talentos", "desc": "Suga e cospe pela janela", "base": 2600000.0, "growth": 5.38, "max": 6},
	"wing2": {"ala": 1, "name": "Quebrar Outra Parede", "desc": "Abre o Laboratório do RH", "base": 1700000.0, "growth": 1.00, "max": 1},
	"robot": {"ala": 2, "name": "Robô do RH", "desc": "Caça e chuta sozinho", "base": 2800000.0, "growth": 7.31, "max": 6},
	"combo": {"ala": 2, "name": "Meta do Trimestre", "desc": "Combo maior e mais longo", "base": 32000000.0, "growth": 4.13, "max": 6},
	"cannon": {"ala": 2, "name": "Canhão de Talentos", "desc": "Cada tiro vale 4x", "base": 34000000.0, "growth": 4.94, "max": 6},
	"ufo": {"ala": 2, "name": "Drone de Entregas", "desc": "Busca gente pela janela: vale 6x", "base": 75000000.0, "growth": 5.57, "max": 6},
	"rocket": {"ala": 2, "name": "Realocação em Marte", "desc": "Foguetes lotados de gente", "base": 360000000.0, "growth": 3.30, "max": 8},
	# --- só na Lua (fase 1) e no centro da galáxia (fase 2)
	"rent": {"ala": 3, "fase": 1, "name": "Aluguel do Ar", "desc": "Respirar agora é descontado", "base": 1.2e10, "growth": 5.9, "max": 20, "fx": "pay", "k": 1.5},
	"clone": {"ala": 3, "fase": 1, "name": "Clonagem Trabalhista", "desc": "Muito mais gente por demissão", "base": 3.4e11, "growth": 4.27, "max": 20, "fx": "gente", "k": 1.5},
	"laser": {"ala": 3, "fase": 1, "name": "Demissão a Laser", "desc": "Varre a ala inteira: vale 8x", "base": 1.8e12, "growth": 6.28, "max": 6},
	"franquia": {"ala": 3, "fase": 1, "name": "Franquia Lunar", "desc": "Filiais em toda cratera", "base": 8.3e12, "growth": 3.74, "max": 20},
	"antigrav": {"ala": 3, "fase": 1, "name": "Botão Antigravidade", "desc": "Sobe todo mundo: vale 10x", "base": 7.9e13, "growth": 4.99, "max": 6},
	"planet": {"ala": 3, "fase": 2, "name": "Demitir Planeta Inteiro", "desc": "Um planeta por vez", "base": 8e17, "growth": 8.2, "max": 8},
	"hole": {"ala": 3, "fase": 2, "name": "Buraco Negro de Estimação", "desc": "Engole gente: vale 20x", "base": 2.7e19, "growth": 9.18, "max": 6},
	# --- totens pequenos: baratos, para sempre ter o que comprar
	"cafe": {"ala": 0, "fase": 0, "mini": "cafe", "name": "Café Requentado", "desc": "+4% de contratação", "base": 6.0, "growth": 4.71, "max": 8, "fx": "hire", "k": 1.04},
	"grampo": {"ala": 0, "fase": 0, "mini": "grampeador", "name": "Grampeador Pesado", "desc": "+5% de dinheiro", "base": 11.0, "growth": 5.97, "max": 8, "fx": "pay", "k": 1.05},
	"clipe": {"ala": 0, "fase": 0, "mini": "clipe", "name": "Clipe Prestativo", "desc": "+5% de dinheiro", "base": 24.0, "growth": 6.14, "max": 8, "fx": "pay", "k": 1.05},
	"banheiro": {"ala": 0, "fase": 0, "mini": "rolo", "name": "Banheiro Pago", "desc": "+5% de dinheiro", "base": 73.0, "growth": 5.91, "max": 8, "fx": "pay", "k": 1.05},
	"cadeira": {"ala": 0, "fase": 0, "mini": "cadeira", "name": "Cadeira Que Range", "desc": "+4% de contratação", "base": 120.0, "growth": 5.32, "max": 8, "fx": "hire", "k": 1.04},
	"ponto": {"ala": 0, "fase": 0, "mini": "relogio", "name": "Relógio de Ponto", "desc": "+6% de tempo de combo", "base": 250.0, "growth": 5.50, "max": 8, "fx": "combo", "k": 1.06},
	"agua": {"ala": 0, "fase": 0, "mini": "bebedouro", "name": "Água da Torneira", "desc": "+5% de dinheiro", "base": 130.0, "growth": 7.54, "max": 8, "fx": "pay", "k": 1.05},
	"email": {"ala": 0, "fase": 0, "mini": "envelope", "name": "E-mail Com Cópia", "desc": "+4% de gente", "base": 740.0, "growth": 5.82, "max": 8, "fx": "gente", "k": 1.04},
	"xerox": {"ala": 1, "fase": 0, "mini": "copiadora", "name": "Xerox de Funcionário", "desc": "+4% de gente", "base": 5500.0, "growth": 5.19, "max": 8, "fx": "gente", "k": 1.04},
	"arquivo": {"ala": 1, "fase": 0, "mini": "arquivo", "name": "Arquivo Morto", "desc": "+5% de dinheiro", "base": 11000.0, "growth": 5.36, "max": 8, "fx": "pay", "k": 1.05},
	"planta": {"ala": 1, "fase": 0, "mini": "planta", "name": "Planta de Plástico", "desc": "+5% de dinheiro", "base": 64000.0, "growth": 4.12, "max": 8, "fx": "pay", "k": 1.05},
	"graxa": {"ala": 1, "fase": 0, "mini": "graxa", "name": "Graxa nas Máquinas", "desc": "Máquinas 4% mais rápidas", "base": 180000.0, "growth": 4.75, "max": 8, "fx": "maq", "k": 1.04},
	"bolo": {"ala": 1, "fase": 0, "mini": "bolo", "name": "Bolo de Despedida", "desc": "+5% de dinheiro", "base": 67000.0, "growth": 5.57, "max": 8, "fx": "pay", "k": 1.05},
	"ramal": {"ala": 1, "fase": 0, "mini": "telefone", "name": "Ramal do Chefe", "desc": "+6% de tempo de combo", "base": 600000.0, "growth": 4.38, "max": 8, "fx": "combo", "k": 1.06},
	"sofa": {"ala": 1, "fase": 0, "mini": "sofa", "name": "Sofá Motivacional", "desc": "+4% de contratação", "base": 300000.0, "growth": 5.44, "max": 8, "fx": "hire", "k": 1.04},
	"luz": {"ala": 1, "fase": 0, "mini": "luminaria", "name": "Meia-Luz", "desc": "+5% de dinheiro", "base": 1100000.0, "growth": 4.85, "max": 8, "fx": "pay", "k": 1.05},
	"postit": {"ala": 2, "fase": 0, "mini": "postit", "name": "Post-it Motivacional", "desc": "+5% de dinheiro", "base": 15000000.0, "growth": 2.60, "max": 8, "fx": "pay", "k": 1.05},
	"pilha": {"ala": 2, "fase": 0, "mini": "pilha", "name": "Pilha Recarregável", "desc": "Máquinas 4% mais rápidas", "base": 54000000.0, "growth": 2.32, "max": 8, "fx": "maq", "k": 1.04},
	"tubos": {"ala": 2, "fase": 0, "mini": "tubos", "name": "Estagiário de Proveta", "desc": "+4% de gente", "base": 160000000.0, "growth": 2.14, "max": 8, "fx": "gente", "k": 1.04},
	"ima": {"ala": 2, "fase": 0, "mini": "ima", "name": "Ímã de Currículos", "desc": "+4% de contratação", "base": 330000000.0, "growth": 2.69, "max": 8, "fx": "hire", "k": 1.04},
	"vaga": {"ala": 2, "fase": 0, "mini": "carro_a", "name": "Vaga do Diretor", "desc": "+5% de dinheiro", "base": 1.6e09, "growth": 1.73, "max": 8, "fx": "pay", "k": 1.05},
	"nuvem": {"ala": 2, "fase": 0, "mini": "nuvem", "name": "Tudo na Nuvem", "desc": "+4% de gente", "base": 560000000.0, "growth": 2.68, "max": 8, "fx": "gente", "k": 1.04},
	"mesa": {"ala": 2, "fase": 0, "mini": "mesa", "name": "Mesa em Pé", "desc": "+5% de dinheiro", "base": 4.1e09, "growth": 1.96, "max": 8, "fx": "pay", "k": 1.05},
	"foguetinho": {"ala": 2, "fase": 0, "mini": "foguete", "name": "Foguetinho de Mesa", "desc": "Máquinas 4% mais rápidas", "base": 2.2e09, "growth": 2.78, "max": 8, "fx": "maq", "k": 1.04},
	"bandeira": {"ala": 3, "fase": 1, "mini": "bandeira", "name": "Bandeirinha na Lua", "desc": "+12% de dinheiro", "base": 1.2e9, "growth": 6.2, "max": 16, "fx": "pay", "k": 1.12},
	"queijo": {"ala": 3, "fase": 1, "mini": "queijo", "name": "Queijo da Lua", "desc": "+10% de gente", "base": 1.3e12, "growth": 4.75, "max": 16, "fx": "gente", "k": 1.1},
	"pedra": {"ala": 3, "fase": 1, "mini": "pedra_lua", "name": "Pedra Lunar", "desc": "+12% de dinheiro", "base": 2.9e12, "growth": 4.54, "max": 16, "fx": "pay", "k": 1.12},
	"capacete": {"ala": 3, "fase": 1, "mini": "capacete", "name": "Capacete Usado", "desc": "+10% de gente", "base": 1.4e13, "growth": 4.18, "max": 16, "fx": "gente", "k": 1.1},
	"jipe": {"ala": 3, "fase": 1, "mini": "jipe_lua", "name": "Jipe Lunar", "desc": "+12% de dinheiro", "base": 1.5e14, "growth": 4.13, "max": 16, "fx": "pay", "k": 1.12},
	"domo": {"ala": 3, "fase": 1, "mini": "domo", "name": "Casa com Vista", "desc": "+10% de gente", "base": 8.2e14, "growth": 3.79, "max": 16, "fx": "gente", "k": 1.1},
}
const WING_X := [0.0, -20.2, -40.4, -60.6]
const WING_NAMES := ["Escritório", "Ala de Automação", "Laboratório do RH", "Domo Lunar"]
const TITLES := ["Estagiário", "Assistente", "Analista", "Analista Sênior", "Coordenador", "Gerente",
	"Gerente de Gerentes", "Diretor", "Vice-Presidente", "CEO", "CEO do CEO", "Acionista", "Coach"]

var money := 0.0
var total := 0.0
var earned := 0.0   # tudo que já ganhou; decide quais totens já apareceram
var companies := 0  # recomeços: cada um dá bônus permanente
var seen := {}
var combo := 0
var combo_left := 0.0
var has_won := false       # já bateu a meta desta fase
var fase := 0             # 0 Terra, 1 Lua, 2 galáxia
var _nivel := 0
var _fx := {}
var levels := {}
var playing := false      # só conta dinheiro com a partida rodando
var skip_menu := false    # testes entram direto no jogo
var save_enabled := true
var path := SAVE_PATH
var _autosave := 0.0
var espelho := false      # visita no coop: só mostra o estado que o anfitrião manda
var jogadores := 1


func _ready() -> void:
	reset()
	load_game()
	_reveal()


func _process(delta: float) -> void:
	if not playing:
		return
	if combo > 0:
		combo_left -= delta
		if combo_left <= 0.0:
			combo = 0
	if espelho:
		return
	var rate := branch_rate()
	if rate > 0.0:
		_add(rate * delta, rate * delta * pay_each())
	_autosave += delta
	if _autosave > 10.0:
		_autosave = 0.0
		save_game()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()


func reset() -> void:
	money = 0.0
	total = 0.0
	earned = 0.0
	seen.clear()
	combo = 0
	has_won = false
	fase = 0
	_nivel = 0
	for id: String in UPGRADES:
		levels[id] = 0
	_calc()
	_reveal()
	changed.emit()


func lv(id: String) -> int:
	return int(levels[id])


func cost(id: String) -> float:
	var u: Dictionary = UPGRADES[id]
	return floorf(float(u.base) * pow(float(u.growth), lv(id)))


func maxed(id: String) -> bool:
	return lv(id) >= int(UPGRADES[id].max)


func can_buy(id: String) -> bool:
	return not maxed(id) and money >= cost(id)


func buy(id: String) -> bool:
	if not can_buy(id):
		return false
	if espelho:
		Rede.comprar(id)
		return true
	money -= cost(id)
	levels[id] = lv(id) + 1
	_calc()
	_reveal()
	bought.emit(id)
	changed.emit()
	return true


## Bônus somados dos totens pequenos (e dos que só multiplicam alguma coisa).
func _calc() -> void:
	_fx = {"pay": 1.0, "gente": 1.0, "hire": 1.0, "maq": 1.0, "combo": 1.0}
	for id: String in UPGRADES:
		if UPGRADES[id].has("fx"):
			_fx[UPGRADES[id].fx] *= pow(float(UPGRADES[id].k), lv(id))


func fx(k: String) -> float:
	return _fx[k]


func is_mini(id: String) -> bool:
	return UPGRADES.has(id) and UPGRADES[id].has("mini")


func goal() -> float:
	return GOALS[fase]


## Nível da empresa pelo total já demitido.
func nivel() -> int:
	if fase > 0:
		return NIVEIS.size()
	var n := 0
	while n < NIVEIS.size() and total >= NIVEIS[n]:
		n += 1
	return n


## 0 a 1: quanto da fase atual já andou, em escala que cresce o tempo todo.
func progresso() -> float:
	var a: float = [1.0, 6.0, 9.0][fase]
	var b: float = [6.0, 9.0, 12.0][fase]
	return clampf((log(maxf(total, 1.0)) / log(10.0) - a) / (b - a), 0.0, 1.0)


## Promoção: leva a empresa inteira para a próxima fase.
func promote() -> void:
	fase = mini(fase + 1, GOALS.size() - 1)
	has_won = false
	levels["wing1"] = 1
	levels["wing2"] = 1
	_nivel = NIVEIS.size()
	combo = 0
	_reveal()
	changed.emit()
	save_game()


func perna() -> int:
	var t := 0
	while t + 1 < PERNA_NV.size() and lv("kick") >= PERNA_NV[t + 1]:
		t += 1
	return t


func kick_mult() -> float:
	return PERNA_MULT[perna()]


## Aparência das máquinas: 0 normal, 1 turbinada (nível 3), 2 dourada (nível 5).
func tier(id: String) -> int:
	return 2 if lv(id) >= 5 else (1 if lv(id) >= 3 else 0)


func uname(id: String) -> String:
	return PERNAS[perna()][0] if id == "kick" else String(UPGRADES[id].name)


func udesc(id: String) -> String:
	return PERNAS[perna()][1] if id == "kick" else String(UPGRADES[id].desc)


func uicon(id: String) -> String:
	return "perna%d" % perna() if id == "kick" else id


func wings() -> int: return 1 + lv("wing1") + lv("wing2") + (1 if fase > 0 else 0)
func kick_speed() -> float: return 8.0 + 2.0 * lv("kick")
func kick_range() -> float: return 2.6 + 0.5 * lv("area")
func kick_cone() -> float: return 0.8 - 0.07 * lv("area")
func hire_interval() -> float: return maxf(0.13, 1.5 * pow(0.83, lv("hire")) / fx("hire") / (1.0 + 0.1 * nivel()) / (1.0 + 0.4 * (jogadores - 1)))
func pay_each() -> float: return pow(1.55, lv("pay")) * (1.0 + 0.5 * companies) * fx("pay")
func people_per_body() -> float: return ceilf(pow(1.35, lv("batch")) * fx("gente"))
func title() -> String: return TITLES[mini(lv("batch"), TITLES.size() - 1)]
func belt_speed() -> float: return 0.0 if lv("belt") == 0 else 1.5 + lv("belt")
func glove_interval() -> float: return 6.0 * pow(0.78, lv("glove") - 1) / fx("maq")
func branch_rate() -> float: return ((0.0 if lv("branch") == 0 else 2.0 * pow(1.38, lv("branch") - 1)) + (0.0 if lv("franquia") == 0 else 60.0 * pow(1.6, lv("franquia") - 1))) * fx("gente")
func blower_range() -> float: return 4.5 + 1.1 * lv("blower")
func meeting_radius() -> float: return 4.0 + 0.6 * lv("meeting")
func meeting_cooldown() -> float: return 14.0 - 1.5 * lv("meeting")
func ball_count() -> int: return 0 if lv("ball") == 0 else 1 + (lv("ball") - 1) / 2
func catapult_interval() -> float: return 4.5 * pow(0.88, lv("catapult") - 1) / fx("maq")
func catapult_load() -> int: return 1 + lv("catapult") / 2
func fan_time() -> float: return 1.5 + 0.6 * lv("fan")
func gold_chance() -> float: return 0.0 if lv("gold") == 0 else 0.015 + 0.01 * lv("gold")
func vacuum_interval() -> float: return 3.6 * pow(0.86, lv("vacuum") - 1) / fx("maq")
func vacuum_load() -> int: return 1 + (lv("vacuum") + 1) / 2
func robot_count() -> int: return lv("robot")
func robot_speed() -> float: return 4.5 + 0.4 * lv("robot")
func cannon_interval() -> float: return 5.0 * pow(0.86, lv("cannon") - 1) / fx("maq")
func cannon_load() -> int: return 1 + (lv("cannon") + 1) / 2
func ufo_interval() -> float: return 4.0 * pow(0.86, lv("ufo") - 1) / fx("maq")
func ufo_load() -> int: return 1 + lv("ufo") / 3
func rocket_interval() -> float: return 26.0 - 1.5 * lv("rocket")
func rocket_people() -> float: return 700.0 * pow(1.4, lv("rocket") - 1) * fx("gente")
func combo_time() -> float: return (2.0 + 0.4 * lv("combo")) * fx("combo")
func laser_interval() -> float: return 7.0 * pow(0.88, lv("laser") - 1)
func antigrav_interval() -> float: return 9.0 * pow(0.88, lv("antigrav") - 1)
func antigrav_load() -> int: return 4 + 2 * lv("antigrav")
func hole_interval() -> float: return 3.0 * pow(0.85, lv("hole") - 1)
func hole_load() -> int: return 2 + lv("hole") / 2
func planet_interval() -> float: return 20.0 - 1.2 * lv("planet")
func planet_people() -> float: return 4000.0 * pow(1.9, lv("planet") - 1) * fx("gente")
func combo_cap() -> int: return 20 + 20 * lv("combo")


## O totem existe quando a ala está aberta e o jogador já ganhou perto do preço.
func is_revealed(id: String) -> bool:
	return seen.has(id)


func _reveal() -> void:
	for id: String in UPGRADES:
		if not seen.has(id) and fase >= int(UPGRADES[id].get("fase", 0)) and int(UPGRADES[id].ala) < wings() and earned >= float(UPGRADES[id].base) * 0.3 - 2.0:
			seen[id] = true
			revealed.emit(id)


func final_ready() -> bool:
	return total >= goal()


func combo_mult() -> float:
	return 1.0 + 0.05 * mini(maxi(combo - 1, 0), combo_cap())


## Chamado quando um funcionário passa pela janela.
func fire_body(mult := 1.0) -> float:
	if not playing or espelho:
		return 0.0
	combo += 1
	combo_left = combo_time()
	var people := people_per_body() * mult
	var cash := people * pay_each() * combo_mult()
	_add(people, cash)
	fired.emit(people, cash)
	return cash


## Demissões em lote que não passam pela janela (foguete).
func lump(people: float) -> void:
	if not playing or espelho:
		return
	_add(people, people * pay_each())


func _add(people: float, cash: float) -> void:
	total += people
	money += cash
	earned += cash
	_reveal()
	changed.emit()
	if nivel() > _nivel:
		_nivel = nivel()
		nivel_up.emit(_nivel)
	if total >= goal() and not has_won:
		has_won = true
		won.emit()


func save_game() -> void:
	if not save_enabled or espelho:
		return
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"v": SAVE_VERSION, "money": money, "earned": earned, "companies": companies, "total": total, "fase": fase, "won": has_won, "levels": levels}))


## Retrato da partida para mandar aos amigos no coop.
func estado() -> Array:
	var l := PackedByteArray()
	for id: String in UPGRADES:
		l.append(lv(id))
	return [money, total, earned, companies, fase, combo, combo_left, has_won, l]


## Copia o retrato do anfitrião; devolve quanto dinheiro entrou desde o último.
func espelhar(e: Array, quieto := false) -> float:
	var antes := earned
	var fase_antes := fase
	var ganhou := has_won
	money = e[0]
	total = e[1]
	earned = e[2]
	companies = e[3]
	fase = clampi(e[4], 0, GOALS.size() - 1)
	combo = e[5]
	combo_left = e[6]
	has_won = e[7]
	var novo := fase != fase_antes
	var i := 0
	for id: String in UPGRADES:
		novo = novo or levels[id] != e[8][i]
		levels[id] = int(e[8][i])
		i += 1
	if earned < antes:   # recomeçaram do zero
		seen.clear()
		novo = true
	_calc()
	_reveal()
	changed.emit()
	if novo:
		bought.emit("")
	var n := nivel()
	var subiu := n > _nivel and fase == fase_antes and not quieto
	_nivel = n
	if subiu:
		nivel_up.emit(n)
	if has_won and not ganhou and not quieto:
		won.emit()
	return earned - antes


func load_game() -> void:
	if not FileAccess.file_exists(path):
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary:
		return
	if int(data.get("v", 1)) < 2:   # a economia mudou: guarda o antigo e começa de novo
		DirAccess.copy_absolute(ProjectSettings.globalize_path(path), ProjectSettings.globalize_path(path.get_basename() + "_v1.json"))
		return
	earned = float(data.get("earned", 0))
	companies = int(data.get("companies", 0))
	money = float(data.get("money", 0))
	total = float(data.get("total", 0))
	has_won = bool(data.get("won", false))
	fase = clampi(int(data.get("fase", 0)), 0, GOALS.size() - 1)
	_nivel = nivel()
	var saved: Dictionary = data.get("levels", {})
	for id: String in UPGRADES:
		levels[id] = clampi(int(saved.get(id, 0)), 0, int(UPGRADES[id].max))
	_calc()
	_reveal()
	changed.emit()


## 1234567 -> "1.234.567"; acima de 10 milhões abrevia.
static func fmt(v: float) -> String:
	if v >= 1e24: return ("%.2fe%d" % [v / pow(10.0, floorf(log(v) / log(10.0))), int(floorf(log(v) / log(10.0)))]).replace(".", ",")
	for u: Array in [[1e21, "sex"], [1e18, "qui"], [1e15, "qua"], [1e12, "tri"]]:
		if v >= u[0]: return ("%.2f " % (v / u[0])).replace(".", ",") + u[1]
	if v >= 1e9: return ("%.2f bi" % (v / 1e9)).replace(".", ",")
	if v >= 1e7: return ("%.2f mi" % (v / 1e6)).replace(".", ",")
	var s := str(int(v))
	var out := ""
	while s.length() > 3:
		out = "." + s.right(3) + out
		s = s.left(-3)
	return s + out

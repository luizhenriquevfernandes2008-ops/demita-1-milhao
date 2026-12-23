extends Node
## Calcula os preços: diz QUANDO cada totem deve aparecer e acabar (min) e mede quanto dinheiro haverá na hora.

const T1 := 52.0
const T2 := 80.0
const QUANDO := {"kick": [0.3, 40], "cafe": [0.7, 30], "hire": [1.1, 42], "grampo": [1.6, 32], "pay": [2.2, 50], "clipe": [3, 34], "area": [4, 40], "belt": [5.3, 38], "banheiro": [6.3, 36], "cadeira": [7, 36],
	"blower": [8, 42], "batch": [9, 50], "ponto": [10, 38], "agua": [11, 38], "glove": [12, 42], "email": [13, 40], "wing1": [15, 15], "ball": [16, 44], "xerox": [17, 42], "meeting": [18, 44], "arquivo": [19, 43],
	"catapult": [20, 46], "planta": [21, 44], "branch": [22, 50], "graxa": [23, 45], "fan": [24, 47], "bolo": [25, 45], "gold": [26, 48], "ramal": [27, 46], "vacuum": [28, 48], "sofa": [29, 46], "luz": [30, 47],
	"wing2": [31.5, 31.5], "robot": [32.5, 49], "postit": [33, 48], "combo": [34, 49], "pilha": [35, 48], "cannon": [36, 50], "tubos": [37, 49], "ufo": [38, 51], "ima": [39, 50], "vaga": [40, 50], "rocket": [41, 51.5], "nuvem": [42, 51], "mesa": [43, 51], "foguetinho": [44, 51.5],
	"rent": [52.4, 98], "bandeira": [53, 94], "clone": [54, 98], "queijo": [55, 94], "laser": [56.5, 74], "pedra": [58, 95], "franquia": [60, 98], "capacete": [62, 95], "antigrav": [64.5, 78], "jipe": [67, 96], "domo": [70, 96],
	"planet": [80.6, 97], "hole": [83, 97]}

func _ready() -> void:
	Game.save_enabled = false
	Game.set_process(false)
	Game.reset()
	var fila := []
	for id: String in Game.UPGRADES:
		var n := int(Game.UPGRADES[id].max)
		for i in n:
			var k := pow(float(i) / maxi(n - 1, 1), 0.85)   # um pouco mais espaçado no começo
			fila.append([lerpf(QUANDO[id][0], QUANDO[id][1], k), id])
	fila.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var preco := {}
	var t := 0.0
	var marcas := [10.0, 20.0, 30.0, 40.0, T1, T2, 98.0]
	while not fila.is_empty() or not marcas.is_empty():
		t += 0.5
		Sim.renda()
		if not marcas.is_empty() and t / 60 >= marcas[0]:
			marcas.pop_front()
			print("   %3.0f min total %s" % [t / 60, Game.fmt(Game.total)])
		if t / 60 >= T1 and Game.fase == 0 or t / 60 >= T2 and Game.fase == 1:
			Game.promote()
		var agora := []
		while not fila.is_empty() and fila[0][0] * 60 <= t:
			agora.append(fila.pop_front()[1])
		for id: String in agora:
			preco.get_or_add(id, []).append(Game.money / agora.size())
			Game.levels[id] = Game.lv(id) + 1
		if not agora.is_empty():
			Game.money = 0.0
			Game._calc()
	var out := []
	for id: String in preco:   # reta em escala log: preço = base * growth^nível
		var p: Array = preco[id]
		var n := p.size()
		var sx := 0.0; var sy := 0.0; var sxx := 0.0; var sxy := 0.0
		for i in n:
			var y := log(maxf(p[i], 1.0))
			sx += i; sy += y; sxx += i * i; sxy += i * y
		var b := (n * sxy - sx * sy) / (n * sxx - sx * sx) if n > 1 else 0.0
		out.append("'%s':(%s,%.3f)" % [id, String.num(exp((sy - b * sx) / n), 3), maxf(exp(b), 1.0)])
	print("PRECOS {", ",".join(out), "}")
	get_tree().quit()

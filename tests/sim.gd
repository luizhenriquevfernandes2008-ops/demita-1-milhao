class_name Sim
extends Node
## Estima a duração da partida: compra sempre o upgrade mais barato disponível.

func _ready() -> void:
	Game.save_enabled = false
	Game.set_process(false)
	Game.reset()
	var t := 0.0
	var next := 60.0
	var buys := 0
	var last_buy := 0.0
	var worst := 0.0
	var goal_t := 0.0
	var gaps := []
	while not (Game.fase == 2 and Game.final_ready()) and t < 5 * 3600:
		t += 0.5
		renda()
		var best := ""
		for id: String in Game.UPGRADES:
			if Game.is_revealed(id) and not Game.maxed(id) and (best == "" or Game.cost(id) < Game.cost(best)):
				best = id
		if best != "" and Game.buy(best):
			if Game.lv(best) == 1: print("   %5.1f min  NOVO %s" % [t / 60, best])
			buys += 1
			gaps.append(t - last_buy)
			worst = maxf(worst, t - last_buy)
			last_buy = t
		if Game.final_ready() and Game.fase < 2:
			gaps.sort()
			var left: Array = Game.UPGRADES.keys().filter(func(i: String) -> bool: return Game.is_revealed(i) and not Game.maxed(i))
			print("*** META fase %d em %.1f min; $%s, faltavam %d totens; espera mediana %.0fs, 90%% %.0fs, maior %.0fs, %d compras" % [Game.fase, t / 60, Game.fmt(Game.money), left.size(), gaps[gaps.size() / 2], gaps[gaps.size() * 9 / 10], gaps[-1], gaps.size()])
			gaps.clear()
			last_buy = t
			Game.promote()
		if t >= next:
			next += 600.0
			if false: print("%4.0f min  total=%-10s $%-10s compras=%d" % [t / 60, Game.fmt(Game.total), Game.fmt(Game.money), buys])
	print("TUDO comprado em %.1f min, %d compras, maior espera %.0fs" % [t / 60, buys, worst])
	get_tree().quit()


## Meio segundo de jogo de um jogador médio.
static func renda() -> void:
	var L := func(id: String) -> int: return Game.lv(id)
	var hire := 1.0 / Game.hire_interval()
	var hands := Game.kick_mult() * minf(0.35 + 0.05 * L.call("kick") + 0.2 * L.call("area") + 0.35 * L.call("blower"), 3.0)
	if L.call("meeting") > 0: hands += 6.0 / (Game.meeting_cooldown() + 2.0)
	var auto := [0.0, 0.0, 0.0]   # corpos/s por multiplicador 1, 2, 4..6
	auto[0] = 0.05 * L.call("belt") * hire + (0.8 / Game.glove_interval() if L.call("glove") > 0 else 0.0) + 0.35 * Game.ball_count() + 0.1 * L.call("fan")
	if L.call("catapult") > 0: auto[1] += Game.catapult_load() / (Game.catapult_interval() + 1.1)
	if L.call("vacuum") > 0: auto[1] += Game.vacuum_load() / (Game.vacuum_interval() + 0.75)
	auto[1] += 0.8 * Game.robot_count()
	if L.call("cannon") > 0: auto[2] += Game.cannon_load() / (Game.cannon_interval() + 1.6)
	if L.call("ufo") > 0: auto[2] += 1.3 * Game.ufo_load() / Game.ufo_interval()
	var far := 0.0
	if L.call("laser") > 0: far += 8.0 * 6.0 / (Game.laser_interval() + 1.3)
	if L.call("antigrav") > 0: far += 10.0 * Game.antigrav_load() / (Game.antigrav_interval() + 1.5)
	if L.call("hole") > 0: far += 20.0 * Game.hole_load() / Game.hole_interval()
	var want: float = hands / Game.kick_mult() + auto[0] + auto[1] + auto[2] + far / 10.0
	var k := minf(1.0, hire / want) * 0.5
	var people: float = (hands + auto[0] + auto[1] * 1.8 + auto[2] * 4.6 + far) * k * Game.people_per_body() * (1.0 + 19.0 * Game.gold_chance())
	var mid := 1.0 + 0.05 * minf(Game.combo_cap(), want * Game.combo_time() * 3.0)
	Game._add(people, people * Game.pay_each() * mid)
	var br := Game.branch_rate() * 0.5
	if L.call("rocket") > 0: br += Game.rocket_people() / (Game.rocket_interval() + 7.5) * 0.5
	if L.call("planet") > 0: br += Game.planet_people() / (Game.planet_interval() + 3.0) * 0.5
	Game._add(br, br * Game.pay_each())

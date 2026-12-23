class_name Hud
extends CanvasLayer

var player: Player
var _root: Control
var _end: Control
var _pops: Control
var _queue: Array[String] = []
var _toast_t := 0.0
var _toast: PanelContainer
var _toast_text: Label
var _toast_icon: TextureRect
var _count: Label
var _bar: ProgressBar
var _runner: TextureRect
var _money: Label
var _rate: Label
var _got: Label
var _goal: PanelContainer
var _goal_icon: TextureRect
var _goal_name: Label
var _goal_cost: Label
var _goal_bar: ProgressBar
var _combo_box: VBoxContainer
var _combo: Label
var _combo_bar: ProgressBar
var _prompt: PanelContainer
var _prompt_icon: TextureRect
var _prompt_text: Label
var _prompt_sub: Label
var _prompt_key: Control
var _slots := {}
var _help: Control
var _last_combo := 0
var _shown_money := 0.0
var _riscos: ColorRect
var _sala: Label
var _played := 0.0


func _ready() -> void:
	add_to_group("hud")
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_root.add_child(Ui.vignette())
	_riscos = ColorRect.new()
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/velocidade.gdshader")
	_riscos.material = sm
	_riscos.set_anchors_preset(Control.PRESET_FULL_RECT)
	_riscos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_riscos)
	_pops = Control.new()
	_pops.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pops.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_pops)
	_build_top()
	_build_left()
	_build_bottom()
	var dot := Panel.new()
	dot.add_theme_stylebox_override("panel", Ui.box(Ui.CREAM, 5, 2, Ui.NAVY, 0))
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dot)
	_anchor(dot, 0.5, 0.5, -5, -5, 5, 5)
	Game.revealed.connect(func(id: String) -> void:
		if Game.earned > 0.0:
			toast("NOVO TOTEM: %s" % Game.uname(id), Game.uicon(id))
			Sfx.play("novo", -4.0))


func _anchor(c: Control, ax: float, ay: float, l: float, t: float, r: float, b: float) -> void:
	c.anchor_left = ax
	c.anchor_right = ax
	c.anchor_top = ay
	c.anchor_bottom = ay
	c.offset_left = l
	c.offset_top = t
	c.offset_right = r
	c.offset_bottom = b


func _build_top() -> void:
	var c := Ui.card()
	_root.add_child(c)
	_anchor(c, 0.5, 0.0, -290, 14, 290, 14)
	var v := Ui.vbox(5)
	c.add_child(v)
	_count = Ui.label("", 25)
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_count)
	_bar = Ui.bar(Ui.RED, 16)
	v.add_child(_bar)
	_runner = Ui.icon("kick", 38)
	_runner.flip_h = false
	_bar.add_child(_runner)
	_combo_box = Ui.vbox(0)
	_root.add_child(_combo_box)
	_anchor(_combo_box, 0.5, 0.0, -170, 98, 170, 160)
	_combo = Ui.label("", 46, Ui.YELLOW, true, 18)
	_combo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_combo_box.add_child(_combo)
	_combo_bar = Ui.bar(Ui.YELLOW, 6)
	_combo_bar.max_value = 1.0
	_combo_bar.custom_minimum_size = Vector2(150, 6)
	_combo_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_combo_box.add_child(_combo_bar)
	_toast = Ui.card(Color("2b57c9"), 12)
	_root.add_child(_toast)
	_anchor(_toast, 1.0, 0.0, -20, 18, -20, 18)
	_toast.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	var h := Ui.hbox(10)
	_toast.add_child(h)
	_toast_icon = Ui.icon("moeda", 54)
	h.add_child(_toast_icon)
	_toast_text = Ui.label("", 18)
	_toast_text.custom_minimum_size = Vector2(230, 0)
	_toast_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(_toast_text)
	_toast.visible = false


func _build_left() -> void:
	var col := Ui.vbox(10)
	_root.add_child(col)
	col.position = Vector2(18, 14)
	var c := Ui.card()
	c.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	col.add_child(c)
	var h := Ui.hbox(10)
	c.add_child(h)
	var coin := Ui.icon("moeda", 42)
	coin.self_modulate = Color(1.7, 1.55, 1.3)
	h.add_child(coin)
	_money = Ui.label("$0", 32, Ui.GREEN)
	h.add_child(_money)
	_goal = Ui.card()
	_goal.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	col.add_child(_goal)
	var g := Ui.hbox(10)
	_goal.add_child(g)
	_goal_icon = Ui.icon("kick", 50)
	g.add_child(_goal_icon)
	var v := Ui.vbox(2)
	g.add_child(v)
	_goal_name = Ui.label("", 16)
	v.add_child(_goal_name)
	_goal_cost = Ui.label("", 14, Color("cfd6f5"), false)
	v.add_child(_goal_cost)
	_goal_bar = Ui.bar(Ui.GREEN, 8)
	_goal_bar.max_value = 1.0
	_goal_bar.custom_minimum_size = Vector2(170, 8)
	v.add_child(_goal_bar)
	_got = Ui.label("", 15, Ui.CREAM, true, 6)
	col.add_child(_got)
	_rate = Ui.label("", 15, Ui.CREAM, true, 6)
	col.add_child(_rate)
	_sala = Ui.label("", 15, Color("7df0b0"), true, 6)
	col.add_child(_sala)


func _build_bottom() -> void:
	_prompt = Ui.card()
	_root.add_child(_prompt)
	_anchor(_prompt, 0.5, 1.0, 0, -92, 0, -92)
	_prompt.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_prompt.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var h := Ui.hbox(14)
	_prompt.add_child(h)
	_prompt_icon = Ui.icon("kick", 58)
	h.add_child(_prompt_icon)
	var v := Ui.vbox(0)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(v)
	_prompt_text = Ui.label("", 22)
	v.add_child(_prompt_text)
	_prompt_sub = Ui.label("", 17, Ui.GREEN)
	v.add_child(_prompt_sub)
	_prompt_key = Ui.key("E", 24)
	_prompt_key.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(_prompt_key)
	# ferramentas
	var tools := Ui.hbox(10)
	_root.add_child(tools)
	_anchor(tools, 1.0, 1.0, -18, -18, -18, -18)
	tools.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	tools.grow_vertical = Control.GROW_DIRECTION_BEGIN
	for t: Array in [["kick", "Clique"], ["blower", "Botão direito"], ["meeting", "Q"]]:
		var c := Ui.card(Color(0.106, 0.122, 0.227, 0.86), 9)
		var b := Ui.vbox(4)
		c.add_child(b)
		var ic := Ui.icon(t[0], 48)
		b.add_child(ic)
		var cd := Ui.label("", 28, Ui.CREAM, true, 8)
		cd.set_anchors_preset(Control.PRESET_FULL_RECT)
		cd.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cd.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ic.add_child(cd)
		var k := Ui.key(t[1], 12)
		k.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		b.add_child(k)
		tools.add_child(c)
		_slots[t[0]] = [c, ic, cd]
	# ajuda, some depois de um tempo jogando
	_help = Ui.hbox(6)
	_root.add_child(_help)
	_anchor(_help, 0.0, 1.0, 18, -18, 18, -18)
	_help.grow_vertical = Control.GROW_DIRECTION_BEGIN
	for p: Array in [["WASD", "andar"], ["Shift", "correr"], ["Espaço", "pular"], ["Esc", "pausa"]]:
		_help.add_child(Ui.key(p[0], 13))
		_help.add_child(Ui.label(p[1] + "  ", 14, Ui.CREAM, true, 6))


func _process(delta: float) -> void:
	if not _root.visible or not player:
		return
	_played += delta
	_help.modulate.a = clampf(75.0 - _played, 0.0, 1.0)
	_count.text = "%s / %s de demitidos" % [Game.fmt(Game.total), Game.GOAL_NAMES[Game.fase]] if Game.fase > 0 else "%s / 1.000.000 demitidos" % Game.fmt(Game.total)
	_bar.max_value = Game.goal()
	_bar.value = minf(Game.total, Game.goal())
	_runner.position = Vector2(_bar.size.x * _bar.value / Game.goal() - 19, -13)
	if absf(Game.money - _shown_money) < maxf(1.0, Game.money * 0.002):
		_shown_money = Game.money
	else:
		_shown_money = lerpf(_shown_money, Game.money, minf(delta * 10.0, 1.0))
	_money.text = "$" + Game.fmt(_shown_money)
	_rate.visible = Game.lv("branch") > 0
	_rate.text = "Filiais: %s demissões/s" % Game.fmt(Game.branch_rate())
	_sala.visible = Rede.ativo
	if Rede.ativo:
		_sala.text = "Na sala: " + ", ".join(Rede.jogadores.values().map(func(j: Array) -> String: return j[0]))
	_goal_ui()
	_combo_ui()
	_prompt_ui()
	(_slots["kick"][1] as TextureRect).texture = Ui.tex(Game.uicon("kick"))
	for id: String in _slots:
		var s: Array = _slots[id]
		(s[0] as Control).visible = id == "kick" or Game.lv(id) > 0
	var cd: float = player.bomb_cool
	(_slots["meeting"][2] as Label).text = str(ceili(cd)) if cd > 0.0 else ""
	(_slots["meeting"][1] as Control).self_modulate = Color(0.45, 0.45, 0.5) if cd > 0.0 else Color.WHITE
	_toast_ui(delta)


## Próxima compra: a novidade mais barata; sem novidade, o upgrade mais barato.
func _goal_ui() -> void:
	var got := 0
	var goal := ""
	var cheap := ""
	for id: String in Game.UPGRADES:
		if Game.lv(id) > 0:
			got += 1
		elif Game.is_revealed(id) and (goal == "" or Game.cost(id) < Game.cost(goal)):
			goal = id
		if Game.is_revealed(id) and not Game.maxed(id) and (cheap == "" or Game.cost(id) < Game.cost(cheap)):
			cheap = id
	if goal == "":
		goal = cheap
	_got.text = "%s\nUpgrades: %d de %d" % [Game.NIVEL_NOMES[Game.nivel()] if Game.fase == 0 else ["", "Filial da Lua", "Matriz da Galáxia"][Game.fase], got, _tem()]
	_goal.visible = goal != ""
	if goal == "":
		return
	_goal_icon.texture = Ui.tex(Game.uicon(goal))
	_goal_name.text = Game.uname(goal)
	var c := Game.cost(goal)
	_goal_cost.text = "Já dá para comprar!" if Game.money >= c else "Faltam $" + Game.fmt(ceilf(c - Game.money))
	_goal_bar.value = clampf(Game.money / c, 0.0, 1.0)


func _combo_ui() -> void:
	_combo_box.visible = Game.combo >= 3
	if Game.combo != _last_combo:
		if Game.combo > _last_combo and Game.combo >= 3:
			_combo.pivot_offset = _combo.size / 2
			_combo.scale = Vector2.ONE * 1.22
			_combo.rotation = randf_range(-0.05, 0.05)
			_combo.create_tween().tween_property(_combo, "scale", Vector2.ONE, 0.16)
		_last_combo = Game.combo
	_combo.text = "COMBO x%d" % Game.combo
	var heat := clampf(Game.combo / 60.0, 0.0, 1.0)
	_combo.add_theme_color_override("font_color", Ui.YELLOW.lerp(Color("ff5b3a"), heat))
	(_riscos.material as ShaderMaterial).set_shader_parameter("forca", clampf((Game.combo - 12) / 50.0, 0.0, 0.5))
	_riscos.visible = Game.combo > 12
	_combo_bar.value = clampf(Game.combo_left / Game.combo_time(), 0.0, 1.0)


func _prompt_ui() -> void:
	var s := player.looking_at()
	_prompt.visible = s != null
	if not s:
		return
	_prompt.reset_size()
	_prompt_icon.texture = Ui.tex(Game.uicon(s.id))
	_prompt_key.visible = true
	_prompt_key.modulate.a = 1.0
	if s.id == "final":
		_prompt_text.text = "Apertar o botão do conselho"
		_prompt_sub.text = "Eles têm uma proposta para você" if Game.fase < 2 else "Demitir o conselho. É o final do jogo"
		return
	_prompt_text.text = Game.uname(s.id)
	if Game.maxed(s.id):
		_prompt_sub.text = "Já está no máximo"
		_prompt_sub.add_theme_color_override("font_color", Ui.YELLOW)
		_prompt_key.visible = false
	elif Game.can_buy(s.id):
		_prompt_sub.text = "Comprar por $" + Game.fmt(Game.cost(s.id))
		_prompt_sub.add_theme_color_override("font_color", Ui.GREEN)
	else:
		_prompt_sub.text = "Faltam $" + Game.fmt(ceilf(Game.cost(s.id) - Game.money))
		_prompt_sub.add_theme_color_override("font_color", Color("ff8f8a"))
		_prompt_key.modulate.a = 0.35


func _toast_ui(delta: float) -> void:
	_toast_t -= delta
	if _toast_t <= 0.0:
		_toast.visible = not _queue.is_empty()
		if _toast.visible:
			var p: PackedStringArray = (_queue.pop_front() as String).split("|")
			_toast_text.text = p[0]
			_toast_icon.texture = Ui.tex(p[1])
			_toast.reset_size()
			_toast_t = 3.0
			_toast.offset_left = 380
			_toast.offset_right = 380
			var tw := _toast.create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(_toast, "offset_left", -20.0, 0.35)
			tw.tween_property(_toast, "offset_right", -20.0, 0.35)
	_toast.modulate.a = clampf(_toast_t * 4.0, 0.0, 1.0)


func show_play(on: bool) -> void:
	_root.visible = on


func toast(t: String, icon := "moeda") -> void:
	if not Game.playing:
		return
	_queue.append(t + "|" + icon)
	while _queue.size() > 3:   # muita novidade junta: fica só com as mais recentes
		_queue.pop_front()


func popup(t: String, gold := false) -> void:
	if _pops.get_child_count() > 22 or not _root.visible:
		return
	var l := Ui.label(t, 48 if gold else 31, Color("ffd84d") if gold else Color("8dff7a"), true, 14)
	l.rotation = randf_range(-0.12, 0.12)
	_pops.add_child(l)
	l.position = _root.size * 0.5 + Vector2(randf_range(-210, 130), randf_range(-150, -40))
	l.pivot_offset = Vector2(50, 20)
	l.scale = Vector2.ONE * 0.4
	var tw := l.create_tween().set_parallel()
	tw.tween_property(l, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "position:y", l.position.y - 90, 0.85)
	tw.tween_property(l, "modulate:a", 0.0, 0.85).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	tw.chain().tween_callback(l.queue_free)


## Piada do programador: a tela congela, fica sem cor e abre um aviso de mentira.
func travou(cash: float) -> void:
	if not _root.visible or get_tree().get_first_node_in_group("travou"):
		return
	await RenderingServer.frame_post_draw
	var c := Control.new()
	c.add_to_group("travou")
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	var foto := TextureRect.new()
	foto.texture = ImageTexture.create_from_image(get_viewport().get_texture().get_image())
	foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	foto.set_anchors_preset(Control.PRESET_FULL_RECT)
	foto.modulate = Color(0.72, 0.8, 0.76)
	foto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(foto)
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("12251d")
	sb.border_color = Programador.VERDE
	sb.set_border_width_all(5)
	sb.border_width_top = 26
	sb.set_corner_radius_all(14)
	sb.set_content_margin_all(26)
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(p)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	p.add_child(v)
	var a := Ui.label("demita.exe parou de funcionar", 40, Programador.VERDE, true, 8)
	var b := Ui.label("Motivo: você demitiu o programador", 27, Color.WHITE, true, 6)
	for l: Label in [a, b]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	p.reset_size()
	p.position = (_root.size - p.size) * 0.5
	p.pivot_offset = p.size * 0.5
	await get_tree().create_timer(1.15).timeout
	foto.queue_free()
	a.text = "Brincadeira."
	b.text = "Bônus: +$" + Game.fmt(cash) if cash > 0.0 else "Bônus para a equipe toda!"
	b.add_theme_color_override("font_color", Ui.YELLOW)
	Sfx.play("ouro", -3.0)
	var tw := c.create_tween()
	tw.tween_property(p, "scale", Vector2.ONE * 1.12, 0.1)
	tw.tween_property(p, "scale", Vector2.ONE, 0.12)
	tw.tween_interval(1.0)
	tw.tween_property(c, "modulate:a", 0.0, 0.3)
	tw.tween_callback(c.queue_free)


## Quantos upgrades existem até a fase atual.
func _tem() -> int:
	return Game.UPGRADES.values().filter(func(u: Dictionary) -> bool: return int(u.get("fase", 0)) <= Game.fase).size()


## Faixa grande quando a empresa sobe de nível.
func nivel(n: int) -> void:
	var v := Ui.vbox(0)
	_root.add_child(v)
	_anchor(v, 0.5, 0.0, -400, 175, 400, 300)
	for r: Array in [["EMPRESA NÍVEL %d" % (n + 1), 26, Ui.CREAM], [(Game.NIVEL_NOMES[n] as String).to_upper(), 54, Ui.YELLOW]]:
		var l := Ui.label(r[0], r[1], r[2], true, 12)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	v.pivot_offset = Vector2(400, 60)
	v.scale = Vector2.ONE * 0.2
	var tw := v.create_tween()
	tw.tween_property(v, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(2.6)
	tw.tween_property(v, "modulate:a", 0.0, 0.4)
	tw.tween_callback(v.queue_free)


func fechar_fim() -> void:
	if is_instance_valid(_end):
		_end.queue_free()
	_end = null


func show_end(on_continue: Callable) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.08, 0.17, 0.82)
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_end = bg
	var center := CenterContainer.new()
	bg.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box := Ui.vbox(18)
	center.add_child(box)
	var ic := Ui.icon("combo", 150)
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(ic)
	for row: Array in [["1 TRILHÃO DE DEMITIDOS", 60, Ui.YELLOW], ["Não sobrou ninguém no universo, então você demitiu o conselho.\nParabéns: agora o conselho é você.", 24, Ui.CREAM]]:
		var l := Ui.label(row[0], row[1], row[2], true, 12)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(l)
	if Game.espelho:   # quem decide é o dono da empresa
		var l := Ui.label("Esperando o anfitrião decidir...", 22, Ui.GREEN)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(l)
		return
	var again := func(restart: bool) -> void:
		fechar_fim()
		if restart:
			_queue.clear()
			_toast_t = 0.0
			Game.companies += 1
			Game.reset()
			_queue.clear()
		on_continue.call(restart)
	for row: Array in [["Continuar na galáxia", false, Ui.YELLOW], ["Abrir outra empresa (do zero, com +50% de dinheiro para sempre)", true, Color("5b7ff0")]]:
		var b := Ui.button(row[0], again.bind(row[1]), row[2], 22)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		box.add_child(b)

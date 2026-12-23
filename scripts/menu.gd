class_name Menu
extends CanvasLayer
## Menu principal, pausa e opções.

var main: Node3D
var _box: Control


func _ready() -> void:
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS


func close() -> void:
	if _box:
		_box.queue_free()
		_box = null


func _page(dim: float) -> Control:
	close()
	_box = Control.new()
	add_child(_box)
	_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.08, 0.17, dim)
	_box.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return _box


func title() -> void:
	var p := _page(0.0)
	# faixa escura só do lado do texto
	var g := Gradient.new()
	g.colors = [Color(0.07, 0.08, 0.17, 0.78), Color(0.07, 0.08, 0.17, 0.0)]
	var gt := GradientTexture2D.new()
	gt.gradient = g
	var side := TextureRect.new()
	side.texture = gt
	side.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	side.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(side)
	side.anchor_bottom = 1.0
	side.anchor_right = 0.62
	var logo := TextureRect.new()
	logo.texture = load("res://assets/ui/logo.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.size = Vector2(580, 333)
	logo.position = Vector2(20, -2)
	logo.scale = Vector2.ONE * 0.95
	logo.pivot_offset = logo.size / 2
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(logo)
	var tw := logo.create_tween().set_loops()
	tw.tween_property(logo, "rotation", 0.012, 1.6).set_trans(Tween.TRANS_SINE)
	tw.tween_property(logo, "rotation", -0.012, 1.6).set_trans(Tween.TRANS_SINE)
	var chefe := Ui.imagem("pose_chefe", Vector2(200, 556))   # o chefe na frente da vitrine
	p.add_child(chefe)
	chefe.anchor_left = 1.0
	chefe.anchor_right = 1.0
	chefe.anchor_top = 1.0
	chefe.anchor_bottom = 1.0
	chefe.offset_left = -250
	chefe.offset_right = -50
	chefe.offset_top = -470
	chefe.offset_bottom = 86
	chefe.pivot_offset = Vector2(100, 540)
	var tc := chefe.create_tween().set_loops()
	tc.tween_property(chefe, "rotation", 0.02, 1.3).set_trans(Tween.TRANS_SINE)
	tc.tween_property(chefe, "rotation", -0.02, 1.3).set_trans(Tween.TRANS_SINE)
	var v := Ui.vbox(4)
	p.add_child(v)
	v.position = Vector2(66, 306)
	v.custom_minimum_size = Vector2(350, 0)
	var started := Game.total > 0.0 or Game.earned > 0.0
	var first := Ui.button("CONTINUAR" if started else "JOGAR", main.start_play, Ui.YELLOW, 28, "kick")
	v.add_child(first)
	v.add_child(Ui.button("Jogar com amigos", amigos, Ui.GREEN, 21, "m_amigos"))
	if started:
		v.add_child(Ui.button("Começar do zero", _confirm, Color("5b7ff0"), 19, "m_zero"))
	v.add_child(Ui.button("Ver a abertura", main.start_intro, Color("5b7ff0"), 19, "m_filme"))
	v.add_child(Ui.button("Opções", options.bind(title), Color("5b7ff0"), 19, "m_opcoes"))
	v.add_child(Ui.button("Sair", main.quit, Color("2a3058"), 19, "m_sair"))
	_entrar_um_por_um(v)
	if started:
		var i := Ui.label("%s demitidos   $%s" % [Game.fmt(Game.total), Game.fmt(Game.money)], 16, Ui.CREAM, true, 7)
		i.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(i)
	first.grab_focus()


## Os botões chegam deslizando, um depois do outro.
func _entrar_um_por_um(v: Control) -> void:
	var i := 0
	for b: Control in v.get_children():
		b.modulate.a = 0.0
		var tw := b.create_tween()
		tw.tween_interval(0.05 * i)
		tw.tween_property(b, "modulate:a", 1.0, 0.18)
		i += 1


func _confirm() -> void:
	var v := _panel("Começar do zero?")
	var l := Ui.label("Você perde %s demitidos e todos os upgrades." % Game.fmt(Game.total), 18, Ui.NAVY, false)
	v.add_child(l)
	v.add_child(Ui.button("Apagar e começar do zero", func() -> void:
		main.wipe()
		main.start_play(), Ui.RED, 20, "m_zero"))
	var b := Ui.button("Voltar", title, Color("5b7ff0"), 20)
	v.add_child(b)
	b.grab_focus()


func _panel(t: String) -> VBoxContainer:
	var p := _page(0.0)
	var f := ColorRect.new()
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fundo_menu.gdshader")
	f.material = m
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(f)
	f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for q: Array in [["pose_chefe", 0.0, 60, 196, 545], ["pose_cleber", 1.0, -336, 281, 545]]:   # um de cada lado
		var im := Ui.imagem(q[0], Vector2(q[3], q[4]))
		p.add_child(im)
		im.anchor_left = q[1]
		im.anchor_right = q[1]
		im.anchor_top = 1.0
		im.anchor_bottom = 1.0
		im.offset_left = q[2]
		im.offset_right = q[2] + q[3]
		im.offset_top = -q[4] + 20
		im.offset_bottom = 20
	var c := CenterContainer.new()
	p.add_child(c)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var k := PanelContainer.new()   # prancheta
	k.add_theme_stylebox_override("panel", Ui.peca("painel", [44, 44, 44, 44], [58, 72, 58, 50]))
	k.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(k)
	var v := Ui.vbox(9)
	v.custom_minimum_size = Vector2(440, 0)
	k.add_child(v)
	var l := Ui.label(t, 36, Ui.RED)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	var solto := Control.new()   # clipe de metal por cima da prancheta
	solto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.add_child(solto)
	var cl := Ui.imagem("clipe", Vector2(200, 111))
	solto.add_child(cl)
	var ajustar := func() -> void: cl.position = Vector2(solto.size.x / 2 - 100, -128)
	solto.resized.connect(ajustar)
	k.scale = Vector2.ONE * 0.9
	k.resized.connect(func() -> void: k.pivot_offset = k.size / 2)
	k.create_tween().tween_property(k, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return v


func _nota(v: Control, t: String, tam := 15) -> Label:
	var l := Ui.label(t, tam, Color("4a4f6e"), false)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(440, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	return l


func recado(t: String) -> void:
	var v := _panel("AVISO")
	_nota(v, t, 19)
	v.add_child(Ui.button("Voltar", title, Ui.YELLOW, 22))


# ---- coop

func amigos() -> void:
	var v := _panel("COM AMIGOS")
	v.add_child(Ui.label("Seu nome", 16, Ui.NAVY))
	var nome := Ui.campo(Config.apelido, "Chefe", 14)
	v.add_child(nome)
	var guardar := func() -> void:
		Config.apelido = Rede.limpar(nome.text)
		Config.salvar()
	v.add_child(Ui.button("Criar sala", func() -> void:
		guardar.call()
		if Rede.criar():
			sala(), Ui.YELLOW, 24, "m_amigos"))
	v.add_child(Ui.label("Ou entre na sala de um amigo", 16, Ui.NAVY))
	var h := Ui.hbox(8)
	v.add_child(h)
	var cod := Ui.campo("", "Código da sala", 20)
	cod.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cod.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(cod)
	var ir := func(_t := "") -> void:
		guardar.call()
		Rede.entrar(cod.text)
	cod.text_submitted.connect(ir)
	h.add_child(Ui.button("Entrar", ir, Ui.GREEN, 20))
	var st := _nota(v, "")
	Rede.aviso = ""
	var ver := func() -> void: st.text = Rede.aviso if Rede.aviso != "" else "Até 4 pessoas. Você joga na empresa de quem criou a sala, e a sua fica guardada."
	ver.call()
	_ouvir(v, ver)
	v.add_child(Ui.button("Voltar", func() -> void:
		Rede.sair()
		title(), Color("2a3058"), 18))


## Atualiza um pedaço do menu enquanto ele existir.
func _ouvir(dono: Node, f: Callable) -> void:
	Rede.mudou.connect(f)
	dono.tree_exiting.connect(func() -> void:
		if Rede.mudou.is_connected(f):
			Rede.mudou.disconnect(f))


func sala() -> void:
	var v := _panel("SUA SALA")
	_dados_da_sala(v)
	var b := Ui.button("Começar", main.start_play, Ui.YELLOW, 26, "kick")
	v.add_child(b)
	v.add_child(Ui.button("Fechar a sala", func() -> void:
		Rede.sair()
		amigos(), Color("2a3058"), 18))
	b.grab_focus()


func _dados_da_sala(v: Control) -> void:
	if not Game.espelho:
		var h := Ui.hbox(8)
		v.add_child(h)
		var c := Ui.campo(Rede.codigo, "", 20)
		c.editable = false
		c.alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_theme_color_override("font_uneditable_color", Ui.NAVY)
		c.add_theme_stylebox_override("read_only", Ui.box(Color("ffe9a8"), 10, 2, Color("d9a93a"), 10))
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(c)
		var cp: Button
		cp = Ui.button("Copiar", func() -> void:
			DisplayServer.clipboard_set(Rede.codigo)
			cp.text = "Copiado!", Ui.GREEN, 18)
		h.add_child(cp)
		_ouvir(c, func() -> void: c.text = Rede.codigo)
	var quem := _nota(v, "", 18)
	quem.add_theme_font_override("font", Ui.black)
	var st := _nota(v, "")
	var ver := func() -> void:
		quem.text = "Na sala: " + ", ".join(Rede.jogadores.values().map(func(j: Array) -> String: return j[0]))
		if Game.espelho:
			st.text = ""
		else:
			st.text = ["Preparando a internet...", "Mande o código para os amigos. Funciona pela internet e na mesma rede.", "Este código só vale na mesma rede (Wi-Fi): o roteador não abriu a porta. Pela internet, usem um programa tipo Radmin VPN e digitem o IP dele no lugar do código."][Rede.internet]
	ver.call()
	_ouvir(st, ver)


func pause() -> void:
	var v := _panel("PAUSA")
	if Rede.ativo:
		_dados_da_sala(v)
	var b := Ui.button("Continuar", main.unpause, Ui.YELLOW, 25, "kick")
	v.add_child(b)
	v.add_child(Ui.button("Opções", options.bind(pause), Color("5b7ff0"), 19, "m_opcoes"))
	v.add_child(Ui.button("Sair da sala" if Rede.ativo else "Menu principal", main.to_menu, Color("5b7ff0"), 19, "m_filme" if not Rede.ativo else "m_amigos"))
	v.add_child(Ui.button("Salvar e sair", main.quit, Color("2a3058"), 19, "m_sair"))
	b.grab_focus()


func options(back: Callable) -> void:
	var v := _panel("OPÇÕES")
	for r: Array in [["Música", "musica", 0.0, 1.0, "m_musica"], ["Efeitos", "efeitos", 0.0, 1.0, "m_som"], ["Mouse", "sensibilidade", 0.3, 2.5, "m_mouse"]]:
		var h := Ui.hbox(14)
		v.add_child(h)
		h.add_child(Ui.icon(r[4], 40))
		var l := Ui.label(r[0], 19, Ui.NAVY)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		var s := HSlider.new()
		s.min_value = r[2]
		s.max_value = r[3]
		s.step = 0.05
		s.value = Config.get(r[1])
		s.custom_minimum_size = Vector2(230, 26)
		s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		s.add_theme_stylebox_override("slider", Ui.box(Color("cdbf9f"), 6, 0, Ui.NAVY, 5))
		s.add_theme_stylebox_override("grabber_area", Ui.box(Ui.YELLOW, 6, 0, Ui.NAVY, 5))
		s.add_theme_stylebox_override("grabber_area_highlight", Ui.box(Ui.YELLOW, 6, 0, Ui.NAVY, 5))
		s.value_changed.connect(func(x: float) -> void:
			Config.set(r[1], x)
			Config.aplicar())
		s.drag_ended.connect(func(_c: bool) -> void: Sfx.play("moeda"))
		h.add_child(s)
	var q: Button
	q = Ui.button("", func() -> void:
		Config.qualidade = (Config.qualidade + 1) % 3
		Config.aplicar()
		_names(q), Color("5b7ff0"), 19, "m_estrela")
	_names(q)
	v.add_child(q)
	var f: Button
	f = Ui.button("", func() -> void:
		Config.tela_cheia = not Config.tela_cheia
		Config.aplicar()
		f.text = "Tela cheia: " + ("sim" if Config.tela_cheia else "não"), Color("5b7ff0"), 19, "m_tela")
	f.text = "Tela cheia: " + ("sim" if Config.tela_cheia else "não")
	v.add_child(f)
	var b := Ui.button("Pronto", func() -> void:
		Config.salvar()
		back.call(), Ui.YELLOW, 24)
	v.add_child(b)
	b.grab_focus()


func _names(b: Button) -> void:
	b.text = "Qualidade: " + ["leve", "normal", "bonita"][Config.qualidade]

class_name Ui
## Peças de interface: cartões, ícones, teclas e botões no mesmo estilo.

const NAVY := Color("1b1f3a")
const CREAM := Color("fff8ea")
const YELLOW := Color("ffc42e")
const RED := Color("e23b34")
const GREEN := Color("4fe08a")
static var black: Font = _fonte()


static func box(color: Color, radius := 14, border := 0, bcolor := NAVY, pad := 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(radius)
	s.set_border_width_all(border)
	s.border_color = bcolor
	s.content_margin_left = pad
	s.content_margin_right = pad
	s.content_margin_top = pad * 0.55
	s.content_margin_bottom = pad * 0.55
	return s


## Peça renderizada no Blender, esticada em 9 fatias.
static func peca(id: String, m: Array, pad: Array) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load("res://assets/ui/%s.png" % id)
	for i in 4:   # esquerda, cima, direita, baixo
		s.set_texture_margin(i, m[i])
		s.set_content_margin(i, pad[i])
	return s


static func card(color := Color(0.106, 0.122, 0.227, 0.86), pad := 14) -> PanelContainer:
	var p := PanelContainer.new()
	if color.b < 0.3:
		var t := peca("cartao", [18, 16, 18, 18], [pad + 4, pad * 0.55 + 4, pad + 4, pad * 0.55 + 6])
		t.modulate_color = Color(1, 1, 1, 0.93)
		p.add_theme_stylebox_override("panel", t)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return p
	var s := box(color, 16, 3, Color(1, 1, 1, 0.13), pad)
	s.shadow_color = Color(0, 0, 0, 0.28)
	s.shadow_size = 6
	s.shadow_offset = Vector2(0, 3)
	p.add_theme_stylebox_override("panel", s)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


static func _fonte() -> Font:
	var f: FontFile = load("res://assets/fontes/LilitaOne-Regular.ttf")
	f.fallbacks = [load("res://assets/fontes/NotoSans-Black.ttf")]   # sinais que a Lilita não tem
	return f


static func label(t: String, size: int, color := CREAM, heavy := true, outline := 0) -> Label:
	var l := Label.new()
	l.text = t
	if heavy:
		l.add_theme_font_override("font", black)
		size = int(size * 1.12)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if outline > 0:
		l.add_theme_color_override("font_outline_color", NAVY)
		l.add_theme_constant_override("outline_size", outline)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func tex(id: String) -> Texture2D:
	return load("res://assets/ui/ic_%s.png" % id)


static func icon(id: String, size: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex(id)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(size, size)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


static func key(t: String, size := 15) -> PanelContainer:
	var p := PanelContainer.new()
	var s := box(CREAM, 7, 0, NAVY, 8)
	s.border_width_bottom = 4
	s.border_color = Color("c9bfa8")
	s.content_margin_top = 1
	s.content_margin_bottom = 4
	p.add_theme_stylebox_override("panel", s)
	p.add_child(label(t, size, NAVY))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


static func bar(color: Color, h: float) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.step = 0.0
	b.custom_minimum_size = Vector2(0, h)
	if h >= 14.0:
		b.custom_minimum_size.y = 20
		var f := peca("barra", [10, 9, 10, 9], [0, 0, 0, 0])
		f.modulate_color = color
		b.add_theme_stylebox_override("fill", f)
		b.add_theme_stylebox_override("background", peca("trilho", [10, 9, 10, 9], [0, 0, 0, 0]))
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return b
	b.add_theme_stylebox_override("fill", box(color, int(h / 2), 0, NAVY, 0))
	b.add_theme_stylebox_override("background", box(Color(0, 0, 0, 0.45), int(h / 2), 0, NAVY, 0))
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b


static func button(t: String, call: Callable, color := YELLOW, size := 24, ic := "") -> Button:
	var b := Button.new()
	b.text = t
	b.add_theme_font_override("font", black)
	b.add_theme_font_size_override("font_size", int(size * 1.18))
	var nome := "amarelo" if color.is_equal_approx(YELLOW) else ("vermelho" if color.is_equal_approx(RED) else ("verde" if color.is_equal_approx(GREEN) else ("escuro" if color.get_luminance() < 0.3 else "azul")))
	var claro := nome == "amarelo"
	for k: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, Color("5a2d08") if claro else CREAM)
	if not claro:
		b.add_theme_color_override("font_outline_color", Color(0.05, 0.06, 0.16, 0.75))
		b.add_theme_constant_override("outline_size", 6)
	if ic != "":
		b.icon = tex(ic)
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", int(size * 1.9))
		b.add_theme_constant_override("h_separation", 12)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size.y = maxf(58.0, size * 2.45)
	for st: String in ["normal", "hover", "pressed", "focus"]:
		var s := peca("btn_" + nome, [28, 28, 28, 28], [26, 4, 26, 12])
		if st == "hover":
			s.modulate_color = Color(1.12, 1.12, 1.12)
		elif st == "pressed":
			s.modulate_color = Color(0.86, 0.86, 0.86)
			s.set_content_margin(SIDE_TOP, 9)
			s.set_content_margin(SIDE_BOTTOM, 7)
		if st == "focus":
			var f := box(Color(1, 1, 1, 0), 20, 3, Color(1, 1, 1, 0.75), 0)
			f.set_expand_margin_all(-3)
			b.add_theme_stylebox_override(st, f)
		else:
			b.add_theme_stylebox_override(st, s)
	b.pressed.connect(func() -> void:
		Sfx.play("clique")
		call.call())
	b.mouse_entered.connect(func() -> void:
		Sfx.play("passar")
		b.pivot_offset = b.size / 2
		var tw := b.create_tween().set_parallel()
		tw.tween_property(b, "scale", Vector2.ONE * 1.05, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(b, "rotation", randf_range(-0.012, 0.012), 0.12))
	b.mouse_exited.connect(func() -> void:
		var tw := b.create_tween().set_parallel()
		tw.tween_property(b, "scale", Vector2.ONE, 0.12)
		tw.tween_property(b, "rotation", 0.0, 0.12))
	return b


static func imagem(id: String, tam: Vector2) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load("res://assets/ui/%s.png" % id)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.size = tam
	t.custom_minimum_size = tam
	t.pivot_offset = tam / 2
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


static func campo(texto: String, dica: String, limite: int) -> LineEdit:
	var l := LineEdit.new()
	l.text = texto
	l.placeholder_text = dica
	l.max_length = limite
	l.custom_minimum_size = Vector2(0, 46)
	l.add_theme_font_override("font", black)
	l.add_theme_font_size_override("font_size", 21)
	l.add_theme_color_override("font_color", NAVY)
	l.add_theme_color_override("caret_color", NAVY)
	l.add_theme_color_override("font_placeholder_color", Color(0.1, 0.12, 0.23, 0.4))
	l.add_theme_stylebox_override("normal", box(Color.WHITE, 10, 2, Color("bba98a"), 14))
	l.add_theme_stylebox_override("focus", box(Color(1, 1, 1, 0), 10, 3, Color("4a7df0"), 14))
	return l


static func vbox(sep := 8) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v


static func hbox(sep := 8) -> HBoxContainer:
	var v := HBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v


## Escurece as bordas da tela.
static func vignette(strength := 0.42) -> TextureRect:
	var g := Gradient.new()
	g.offsets = [0.0, 0.62, 1.0]
	g.colors = [Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0.05, 0.03, 0.12, strength)]
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.08, 1.08)
	var r := TextureRect.new()
	r.texture = t
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

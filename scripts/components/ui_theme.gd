class_name UITheme
extends RefCounted

const COL_WOOD_DARK := Color(0.28, 0.14, 0.10, 0.94)
const COL_WOOD_MID := Color(0.47, 0.22, 0.17, 0.96)
const COL_MAROON := Color(0.42, 0.15, 0.14, 1.0)
const COL_CREAM := Color(0.99, 0.92, 0.80, 0.98)
const COL_CREAM_SOFT := Color(0.96, 0.87, 0.74, 0.95)
const COL_GOLD := Color(0.94, 0.74, 0.28, 1.0)
const COL_GOLD_BRIGHT := Color(1.0, 0.87, 0.45, 1.0)
const COL_GOLD_DARK := Color(0.68, 0.44, 0.16, 1.0)
const COL_TEXT_DARK := Color(0.32, 0.13, 0.11, 1.0)
const COL_TEXT_CREAM := Color(1.0, 0.96, 0.88, 1.0)
const COL_ROSE := Color(0.90, 0.44, 0.54, 1.0)
const COL_TEAL := Color(0.14, 0.58, 0.56, 1.0)
const COL_MAGENTA := Color(0.80, 0.18, 0.46, 1.0)

const BTN_TEX_BASIC := "res://assets/ui_new/btn_basic.png"
const BTN_TEX_HOVER := "res://assets/ui_new/btn_hover.png"
const BTN_TEX_PRIMARY := "res://assets/ui_new/btn_primary.png"

static func style_box(bg: Color, border: Color, radius: int = 16, bw: int = 3, shadow_size: int = 6, pad_h: int = 16, pad_v: int = 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0.16, 0.08, 0.04, 0.30)
	sb.shadow_size = shadow_size
	sb.shadow_offset = Vector2(0, 3)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	return sb

static func _tex_button_box(tex_path: String, pad_h: int = 24, pad_v: int = 8) -> StyleBox:
	var tex := OutfitCatalog.load_texture_safe(tex_path)
	if tex == null:
		return style_box(COL_MAROON, COL_GOLD, 22, 3, 5, pad_h, pad_v)
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	return sb

static func make_wood_panel(alpha: float = 0.92, radius: int = 18) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", style_box(Color(0.27, 0.12, 0.10, alpha), COL_GOLD, radius, 3, 8, 18, 14))
	return p

static func make_cream_panel(radius: int = 18) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", style_box(COL_CREAM, COL_MAROON, radius, 3, 8, 18, 14))
	return p

static func make_pill_panel(bg: Color = Color(0.28, 0.13, 0.11, 0.92), border: Color = COL_GOLD) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", style_box(bg, border, 24, 2, 4, 14, 6))
	return p

static func make_gold_button(label_text: String, font_size: int = 22, min_size: Vector2 = Vector2(240, 58)) -> Button:
	var b := Button.new()
	b.text = label_text
	b.custom_minimum_size = min_size
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", COL_TEXT_CREAM)
	b.add_theme_color_override("font_hover_color", COL_GOLD_BRIGHT)
	b.add_theme_color_override("font_pressed_color", COL_CREAM)
	b.add_theme_stylebox_override("normal", _tex_button_box(BTN_TEX_PRIMARY, 26, 8))
	b.add_theme_stylebox_override("hover", _tex_button_box(BTN_TEX_HOVER, 26, 8))
	b.add_theme_stylebox_override("pressed", _tex_button_box(BTN_TEX_PRIMARY, 26, 10))
	attach_juicy_button(b)
	return b

static func make_wood_button(label_text: String, font_size: int = 18, min_size: Vector2 = Vector2(200, 48)) -> Button:
	var b := Button.new()
	b.text = label_text
	b.custom_minimum_size = min_size
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", COL_TEXT_DARK)
	b.add_theme_color_override("font_hover_color", COL_TEXT_CREAM)
	b.add_theme_color_override("font_pressed_color", COL_GOLD_BRIGHT)
	b.add_theme_stylebox_override("normal", _tex_button_box(BTN_TEX_BASIC, 20, 6))
	b.add_theme_stylebox_override("hover", _tex_button_box(BTN_TEX_HOVER, 20, 6))
	b.add_theme_stylebox_override("pressed", _tex_button_box(BTN_TEX_PRIMARY, 20, 8))
	attach_juicy_button(b)
	return b

static func make_icon_button(icon_path: String, size_px: int = 44) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(size_px, size_px)
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var tex := OutfitCatalog.load_texture_safe(icon_path)
	if tex != null:
		b.icon = tex
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.expand_icon = true
	b.add_theme_stylebox_override("normal", style_box(COL_CREAM, COL_MAROON, size_px / 2, 2, 4, 8, 8))
	b.add_theme_stylebox_override("hover", style_box(Color(1.0, 0.98, 0.93, 1.0), COL_GOLD, size_px / 2, 2, 7, 8, 8))
	b.add_theme_stylebox_override("pressed", style_box(COL_CREAM_SOFT, COL_TEXT_DARK, size_px / 2, 2, 2, 8, 8))
	attach_juicy_button(b)
	return b

static func attach_juicy_button(b: Button) -> void:
	b.pivot_offset = b.custom_minimum_size * 0.5
	b.resized.connect(func():
		if is_instance_valid(b):
			b.pivot_offset = b.size * 0.5
	)
	var kill_prev := func():
		if is_instance_valid(b) and b.has_meta("_juicy_tw"):
			var old = b.get_meta("_juicy_tw")
			if old is Tween and old.is_valid():
				old.kill()
	b.mouse_entered.connect(func():
		if not is_instance_valid(b):
			return
		AudioManager.play_sfx("hover", 0.05, 0.45)
		kill_prev.call()
		var tw := b.create_tween()
		b.set_meta("_juicy_tw", tw)
		tw.tween_property(b, "scale", Vector2(1.035, 1.035), 0.09).set_trans(Tween.TRANS_SINE)
	)
	b.mouse_exited.connect(func():
		if not is_instance_valid(b):
			return
		kill_prev.call()
		var tw := b.create_tween()
		b.set_meta("_juicy_tw", tw)
		tw.tween_property(b, "scale", Vector2.ONE, 0.11).set_trans(Tween.TRANS_SINE)
	)
	b.pressed.connect(func():
		if not is_instance_valid(b):
			return
		AudioManager.play_sfx("click", 0.04, 0.72)
		kill_prev.call()
		var tw := b.create_tween()
		b.set_meta("_juicy_tw", tw)
		tw.tween_property(b, "scale", Vector2(0.96, 0.96), 0.06)
		tw.tween_property(b, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_SINE)
	)

static func make_label(txt: String, font_size: int = 20, col: Color = COL_TEXT_CREAM, h_align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = txt
	l.horizontal_alignment = h_align
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_shadow_color", Color(0.10, 0.05, 0.02, 0.45))
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l

static func make_vignette(parent: Node, intensity: float = 0.22) -> ColorRect:
	var v := ColorRect.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	var sh := load("res://shaders/soft_vignette.gdshader") as Shader
	if sh != null:
		mat.shader = sh
		mat.set_shader_parameter("intensity", intensity)
		v.material = mat
	else:
		v.color = Color(0, 0, 0, 0)
	parent.add_child(v)
	return v

static func add_ambient_petals(parent: Node, use_melati: bool = true) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.position = Vector2(640, -20)
	p.amount = 12
	p.lifetime = 9.0
	p.preprocess = 4.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(660, 20)
	p.direction = Vector2(0.16, 1.0)
	p.spread = 24.0
	p.gravity = Vector2(10, 14)
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 46.0
	p.angular_velocity_min = -36.0
	p.angular_velocity_max = 36.0
	p.scale_amount_min = 0.20
	p.scale_amount_max = 0.36
	var tex_path := "res://assets/ui_v2/petal_melati.png" if use_melati else "res://assets/ui_v2/sparkle.png"
	var t := OutfitCatalog.load_texture_safe(tex_path)
	if t != null:
		p.texture = t
	p.color = Color(1, 0.96, 0.88, 0.55)
	parent.add_child(p)
	return p

static func add_confetti_burst(parent: Node, pos: Vector2, amount: int = 36) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.position = pos
	p.one_shot = true
	p.explosiveness = 0.92
	p.amount = amount
	p.lifetime = 2.2
	p.direction = Vector2(0, -1)
	p.spread = 110.0
	p.gravity = Vector2(0, 420)
	p.initial_velocity_min = 200.0
	p.initial_velocity_max = 420.0
	p.angular_velocity_min = -240.0
	p.angular_velocity_max = 240.0
	p.scale_amount_min = 0.24
	p.scale_amount_max = 0.44
	var sp := OutfitCatalog.load_texture_safe("res://assets/ui_v2/sparkle.png")
	if sp != null:
		p.texture = sp
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 0.88, 0.36, 1.0))
	grad.add_point(0.35, Color(0.95, 0.42, 0.65, 1.0))
	grad.add_point(0.7, Color(0.24, 0.84, 0.80, 1.0))
	grad.set_color(1, Color(1.0, 0.95, 0.8, 0.0))
	p.color_ramp = grad
	parent.add_child(p)
	p.emitting = true
	return p

static func add_batik_corners(ctrl: Control, inset: float = 8.0, size_px: float = 34.0) -> void:
	var tex := OutfitCatalog.load_texture_safe("res://assets/ui_v2/batik_corner.png")
	if tex == null:
		return
	var overlay := Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ctrl.add_child(overlay)
	var configs := [
		[Control.PRESET_TOP_LEFT, false, false],
		[Control.PRESET_TOP_RIGHT, true, false],
		[Control.PRESET_BOTTOM_LEFT, false, true],
		[Control.PRESET_BOTTOM_RIGHT, true, true],
	]
	for cfg in configs:
		var tr := TextureRect.new()
		tr.texture = tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		tr.custom_minimum_size = Vector2(size_px, size_px)
		tr.size = Vector2(size_px, size_px)
		tr.flip_h = cfg[1]
		tr.flip_v = cfg[2]
		tr.modulate = Color(1.0, 0.94, 0.78, 0.78)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr.set_anchors_preset(cfg[0])
		if cfg[0] == Control.PRESET_TOP_LEFT:
			tr.offset_left = inset; tr.offset_top = inset
			tr.offset_right = inset + size_px; tr.offset_bottom = inset + size_px
		elif cfg[0] == Control.PRESET_TOP_RIGHT:
			tr.offset_left = -inset - size_px; tr.offset_top = inset
			tr.offset_right = -inset; tr.offset_bottom = inset + size_px
		elif cfg[0] == Control.PRESET_BOTTOM_LEFT:
			tr.offset_left = inset; tr.offset_top = -inset - size_px
			tr.offset_right = inset + size_px; tr.offset_bottom = -inset
		else:
			tr.offset_left = -inset - size_px; tr.offset_top = -inset - size_px
			tr.offset_right = -inset; tr.offset_bottom = -inset
		overlay.add_child(tr)

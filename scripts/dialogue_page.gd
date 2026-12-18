extends Control

var _bg: TextureRect
var _sekala: TextureRect
var _alya_default: TextureRect
var _alya_chibi_outro: ChibiPreview
var _speaker_lbl: Label
var _body_lbl: Label
var _next_btn: Button
var _emote: TextureRect
var _occasion_banner: PanelContainer
var _occasion_lbl: Label

var _lines: Array = []
var _line_idx: int = 0
var _char_count: int = 0
var _typing: bool = false
var _type_timer: float = 0.0
var _time: float = 0.0
var _emote_base_y: float = 155.0
var _pause: CanvasLayer

const SEKALA_BASE_Y := 145.0
const ALYA_BASE_Y := 180.0
const ALYA_OUTRO_BASE_Y := 355.0

func _ready() -> void:
	var lvl := GameState.get_current_level()
	AudioManager.play_bgm("menu" if GameState.dialogue_mode != "outro" else str(lvl.get("bgm", "menu")), 0.85)
	_build_script_lines()
	_build_ui()
	_show_line(0)

func _build_script_lines() -> void:
	_lines.clear()
	var lvl := GameState.get_current_level()
	var lvl_num: int = int(lvl["id"])
	var lang := GameState.language

	if GameState.dialogue_mode == "intro":
		_lines.append({
			"speaker": "Sekala Boutique",
			"text": GameState.t(
				"Suatu pagi yang hangat di negeri fantasi Nusantara, tempat tiga ras hidup berdampingan penuh harmoni...",
				"One warm morning in a fantasy Nusantara realm, where three distinct races live in harmony..."
			),
			"show_sekala": false, "show_alya": false, "emote": ""
		})
		_lines.append({
			"speaker": "Sekala",
			"text": GameState.t(
				"Halo! Selamat datang di Sekala Boutique. Aku Sekala, pemilik butik ini!",
				"Hello! Welcome to Sekala Boutique. I'm Sekala, the owner of this boutique!"
			),
			"show_sekala": true, "show_alya": false, "emote": "sparkle"
		})
		_lines.append({
			"speaker": "Sekala",
			"text": GameState.t(
				"Tugasmu membantuku memilihkan busana terbaik yang memadukan pesona Nusantara dan gaya personal tiap pelanggan.",
				"Your job is to help me style outfits that blend Nusantara heritage with every guest's personal flair!"
			),
			"show_sekala": true, "show_alya": false, "emote": "heart"
		})
		for txt in lvl["intro_lines"][lang]:
			_lines.append({
				"speaker": "Alya",
				"text": txt,
				"show_sekala": true, "show_alya": true, "emote": "note"
			})
	elif GameState.dialogue_mode == "briefing":
		_lines.append({
			"speaker": "Sekala",
			"text": GameState.t(
				"Alya kembali lagi! Wah, kali ini ada acara spesial — Level %d: %s!" % [lvl_num, GameState.get_level_title(GameState.current_level_idx)],
				"Alya is back! Oooh, we have a special occasion — Level %d: %s!" % [lvl_num, GameState.get_level_title(GameState.current_level_idx)]
			),
			"show_sekala": true, "show_alya": false, "emote": "sparkle"
		})
		for txt in lvl["intro_lines"][lang]:
			_lines.append({
				"speaker": "Alya",
				"text": txt,
				"show_sekala": true, "show_alya": true, "emote": "note"
			})
	else:
		var res: Dictionary = GameState.level_results[GameState.current_level_idx]
		var sc: int = int(res.get("score", 0))
		for txt in lvl["outro_lines"][lang]:
			_lines.append({
				"speaker": "Alya",
				"text": txt,
				"show_sekala": true, "show_alya": true, "emote": "heart" if sc >= 70 else "sparkle"
			})
		var praise := GameState.t(
			"Kerja luar biasa! Skor Level %d: %d/100 (Rank %s)." % [lvl_num, sc, str(res.get("rank", "B"))],
			"Wonderful job! Level %d Score: %d/100 (Rank %s)." % [lvl_num, sc, str(res.get("rank", "B"))]
		)
		_lines.append({
			"speaker": "Sekala",
			"text": praise,
			"show_sekala": true, "show_alya": true, "emote": "sparkle"
		})

func _build_ui() -> void:
	var lvl := GameState.get_current_level()
	_bg = TextureRect.new()
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var bg_tex: Texture2D = null
	if GameState.dialogue_mode == "outro":
		bg_tex = OutfitCatalog.load_texture_safe(str(lvl.get("bg_bonus", "")))
	if bg_tex == null:
		bg_tex = OutfitCatalog.load_texture_safe("res://assets/backgrounds/background.png")
	_bg.texture = bg_tex
	add_child(_bg)

	UITheme.add_ambient_petals(self, GameState.dialogue_mode != "outro")
	UITheme.make_vignette(self, 0.24)

	_sekala = TextureRect.new()
	_sekala.texture = OutfitCatalog.get_cropped_character("res://assets/characters/Sekala/Sekala default.png")
	_sekala.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sekala.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_sekala.size = Vector2(280, 495)
	_sekala.position = Vector2(130, SEKALA_BASE_Y)
	_sekala.pivot_offset = Vector2(140, 440)
	add_child(_sekala)

	_alya_default = TextureRect.new()
	_alya_default.texture = OutfitCatalog.get_cropped_character("res://assets/characters/Alya/Alya default.png")
	_alya_default.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_alya_default.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_alya_default.size = Vector2(260, 460)
	_alya_default.position = Vector2(880, ALYA_BASE_Y)
	_alya_default.pivot_offset = Vector2(130, 410)
	add_child(_alya_default)

	_alya_chibi_outro = ChibiPreview.new()
	_alya_chibi_outro.position = Vector2(950, ALYA_OUTRO_BASE_Y)
	_alya_chibi_outro.set_display_scale(Vector2(0.195, 0.195))
	_alya_chibi_outro.visible = false
	add_child(_alya_chibi_outro)
	if GameState.dialogue_mode == "outro":
		_alya_chibi_outro.apply_outfit(GameState.level_outfits[GameState.current_level_idx])

	_emote = TextureRect.new()
	_emote.size = Vector2(54, 54)
	_emote.z_index = 20
	_emote.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_emote.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_emote.visible = false
	add_child(_emote)

	var top := HBoxContainer.new()
	top.position = Vector2(28, 20)
	top.z_index = 20
	top.add_theme_constant_override("separation", 10)
	add_child(top)

	for i in range(GameState.TOTAL_LEVELS):
		var active := (i == GameState.current_level_idx)
		var pill := UITheme.make_pill_panel(
			UITheme.COL_GOLD if active else Color(0.26, 0.14, 0.09, 0.78),
			UITheme.COL_TEXT_DARK if active else UITheme.COL_GOLD
		)
		var l := UITheme.make_label(
			"Lv.%d %s" % [i+1, GameState.get_level_title(i)],
			14,
			UITheme.COL_TEXT_DARK if active else UITheme.COL_CREAM
		)
		l.add_theme_color_override("font_shadow_color", Color(0,0,0,0))
		pill.add_child(l)
		top.add_child(pill)

	var top_r := HBoxContainer.new()
	top_r.position = Vector2(1065, 20)
	top_r.z_index = 20
	top_r.add_theme_constant_override("separation", 8)
	add_child(top_r)

	var btn_skip := UITheme.make_wood_button(GameState.t("Lewati ▸▸", "Skip ▸▸"), 14, Vector2(115, 40))
	btn_skip.pressed.connect(_finish_dialogue)
	top_r.add_child(btn_skip)

	var btn_pause := UITheme.make_wood_button("II", 16, Vector2(46, 40))
	btn_pause.pressed.connect(func(): _pause.toggle())
	top_r.add_child(btn_pause)

	_occasion_banner = UITheme.make_pill_panel(Color(0.22, 0.12, 0.08, 0.90), UITheme.COL_GOLD_BRIGHT)
	_occasion_banner.position = Vector2(460, 74)
	_occasion_banner.z_index = 20
	_occasion_banner.custom_minimum_size = Vector2(360, 42)
	_occasion_lbl = UITheme.make_label(
		"%s: %s" % [GameState.t("Tema", "Theme"), GameState.get_level_theme(GameState.current_level_idx)],
		16, UITheme.COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_CENTER
	)
	_occasion_banner.add_child(_occasion_lbl)
	add_child(_occasion_banner)

	var dlg := UITheme.make_wood_panel(0.92, 20)
	dlg.z_index = 20
	dlg.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	dlg.offset_left = 48; dlg.offset_right = -48
	dlg.offset_top = -188; dlg.offset_bottom = -20
	dlg.mouse_filter = Control.MOUSE_FILTER_STOP
	dlg.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_on_advance()
	)
	add_child(dlg)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	dlg.add_child(vb)

	var head := HBoxContainer.new()
	var sp_pill := UITheme.make_pill_panel(UITheme.COL_GOLD, UITheme.COL_TEXT_DARK)
	_speaker_lbl = UITheme.make_label("Sekala", 19, UITheme.COL_TEXT_DARK)
	_speaker_lbl.add_theme_color_override("font_shadow_color", Color(0,0,0,0))
	sp_pill.add_child(_speaker_lbl)
	head.add_child(sp_pill)
	vb.add_child(head)

	var body_row := HBoxContainer.new()
	body_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_row.add_theme_constant_override("separation", 16)
	vb.add_child(body_row)

	_body_lbl = UITheme.make_label("", 22, UITheme.COL_CREAM)
	_body_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_row.add_child(_body_lbl)

	_next_btn = UITheme.make_gold_button(GameState.t("Lanjut ▸", "Next ▸"), 18, Vector2(180, 48))
	_next_btn.size_flags_vertical = Control.SIZE_SHRINK_END
	_next_btn.pressed.connect(_on_advance)
	body_row.add_child(_next_btn)

	var ps := load("res://scenes/pause_overlay.tscn") as PackedScene
	if ps:
		_pause = ps.instantiate()
		add_child(_pause)

	if GameState.dialogue_mode == "outro":
		UITheme.add_confetti_burst(self, Vector2(960, 260), 36)
		AudioManager.play_sfx("shutter", 0.02, 0.7)

func _process(delta: float) -> void:
	_time += delta
	_sekala.position.y = SEKALA_BASE_Y + sin(_time * 1.6) * 3.5
	_alya_default.position.y = ALYA_BASE_Y + cos(_time * 1.5) * 3.5
	if _alya_chibi_outro.visible:
		_alya_chibi_outro.position.y = ALYA_OUTRO_BASE_Y + cos(_time * 1.8) * 4.5
	if _emote.visible:
		_emote.position.y = _emote_base_y + sin(_time * 4.5) * 4.0

	if _typing:
		_type_timer += delta
		if _type_timer >= 0.022:
			_type_timer = 0.0
			var full_txt: String = _lines[_line_idx]["text"]
			if _char_count < full_txt.length():
				_char_count += 1
				_body_lbl.visible_characters = _char_count
				var ch := full_txt[_char_count - 1]
				if ch != " " and _char_count % 2 == 0:
					AudioManager.play_sfx("type", 0.14, 0.25)
			else:
				_typing = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE):
		_on_advance()

func _show_line(idx: int) -> void:
	_line_idx = idx
	var entry: Dictionary = _lines[idx]
	var sp: String = entry["speaker"]
	_speaker_lbl.text = sp
	_body_lbl.text = entry["text"]
	_body_lbl.visible_characters = 0
	_char_count = 0
	_typing = true

	var show_s: bool = entry["show_sekala"]
	var show_a: bool = entry["show_alya"]
	var is_outro := (GameState.dialogue_mode == "outro")

	var s_col := Color(1, 1, 1, 1) if sp == "Sekala" else Color(0.76, 0.72, 0.70, 0.92)
	var a_col := Color(1, 1, 1, 1) if sp == "Alya" else Color(0.78, 0.74, 0.72, 0.92)

	var sekala_entering := show_s and not _sekala.visible
	_sekala.visible = show_s
	_sekala.modulate = s_col
	if sekala_entering:
		_sekala.modulate.a = 0.0
		create_tween().tween_property(_sekala, "modulate:a", s_col.a, 0.35)
		AudioManager.play_sfx("bell", 0.02, 0.45)

	if is_outro:
		_alya_default.visible = false
		_alya_chibi_outro.visible = show_a
		_alya_chibi_outro.modulate = a_col
	else:
		_alya_chibi_outro.visible = false
		var alya_entering := show_a and not _alya_default.visible
		_alya_default.visible = show_a
		_alya_default.modulate = a_col
		if alya_entering:
			_alya_default.modulate.a = 0.0
			create_tween().tween_property(_alya_default, "modulate:a", a_col.a, 0.35)
			AudioManager.play_sfx("bell", 0.02, 0.55)

	var em: String = entry.get("emote", "")
	if em != "":
		var em_path := "res://assets/ui_v2/%s.png" % ("heart_pink" if em == "heart" else ("note_icon" if em == "note" else "sparkle"))
		_emote.texture = OutfitCatalog.load_texture_safe(em_path)
		var em_pos := Vector2(360, 152) if sp == "Sekala" else (Vector2(822, 168) if is_outro else Vector2(860, 185))
		_emote.position = em_pos
		_emote_base_y = em_pos.y
		_emote.visible = (_emote.texture != null)
		_emote.scale = Vector2(0.4, 0.4)
		create_tween().tween_property(_emote, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK)
	else:
		_emote.visible = false

	if idx == _lines.size() - 1:
		if GameState.dialogue_mode == "outro":
			if GameState.current_level_idx + 1 < GameState.TOTAL_LEVELS:
				_next_btn.text = GameState.t("Level Berikutnya ▸", "Next Level ▸")
			else:
				_next_btn.text = GameState.t("Lihat Finale ★", "Grand Finale ★")
		else:
			_next_btn.text = GameState.t("Ke Ruang Ganti ▸", "Dress Up! ▸")
	else:
		_next_btn.text = GameState.t("Lanjut ▸", "Next ▸")

func _on_advance() -> void:
	if _typing:
		_typing = false
		_body_lbl.visible_characters = -1
		return
	if _line_idx + 1 < _lines.size():
		_show_line(_line_idx + 1)
	else:
		_finish_dialogue()

func _finish_dialogue() -> void:
	if GameState.dialogue_mode == "outro":
		if GameState.current_level_idx + 1 < GameState.TOTAL_LEVELS:
			GameState.current_level_idx += 1
			GameState.dialogue_mode = "briefing"
			SceneTransition.go_to("res://scenes/dialogue_page.tscn")
		else:
			GameState.finish_full_run()
			SceneTransition.go_to("res://scenes/ending_page.tscn")
	else:
		SceneTransition.go_to("res://scenes/dress_up_page.tscn")

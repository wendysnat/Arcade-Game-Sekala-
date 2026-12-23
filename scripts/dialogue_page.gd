extends Control

var _bg: TextureRect
var _sekala: TextureRect
var _alya_default: TextureRect
var _alya_chibi_outro: ChibiPreview
var _speaker_pill: PanelContainer
var _speaker_lbl: Label
var _body_lbl: Label
var _next_btn: Button
var _occasion_banner: PanelContainer
var _occasion_lbl: Label

var _lines: Array = []
var _line_idx: int = 0
var _char_count: int = 0
var _typing: bool = false
var _type_timer: float = 0.0
var _pause: CanvasLayer

const SEKALA_BASE_Y := 145.0
const ALYA_BASE_Y := 180.0

func _ready() -> void:
	var lvl := GameState.get_current_level()
	AudioManager.play_bgm("menu" if GameState.dialogue_mode != "outro" else str(lvl.get("bgm", "menu")), 0.85)
	_build_script_lines()
	_build_ui()
	_show_line(0)

# Intro/briefing: Sekala & Alya story sprites (no floating emotes).
# Outro/result: Pure narration only (no speaker pill, no "Narasi" label).
func _build_script_lines() -> void:
	_lines.clear()
	var lvl := GameState.get_current_level()
	var lvl_num: int = int(lvl["id"])
	var lang := GameState.language

	if GameState.dialogue_mode == "intro":
		_lines.append({
			"speaker": "",
			"text": GameState.t(
				"Di negeri fantasi Nusantara, Sekala Boutique memadukan kekayaan wastra lokal dengan gaya personal setiap pelanggan...",
				"In a fantasy Nusantara realm, Sekala Boutique blends rich local heritage fashion with every guest's personal style..."
			),
			"show_sekala": false, "show_alya": false
		})
		_lines.append({
			"speaker": "Sekala",
			"text": GameState.t(
				"Halo! Selamat datang di Sekala Boutique. Aku Sekala, pemilik butik ini!",
				"Hello! Welcome to Sekala Boutique. I'm Sekala, the owner of this boutique!"
			),
			"show_sekala": true, "show_alya": false
		})
		_lines.append({
			"speaker": "Sekala",
			"text": GameState.t(
				"Tugasmu membantuku memilihkan busana terbaik yang memadukan pesona Nusantara dan gaya personal tiap pelanggan.",
				"Your job is to help me style outfits that blend Nusantara heritage with every guest's personal flair!"
			),
			"show_sekala": true, "show_alya": false
		})
		for txt in lvl["intro_lines"][lang]:
			_lines.append({
				"speaker": "Alya",
				"text": txt,
				"show_sekala": true, "show_alya": true
			})
	elif GameState.dialogue_mode == "briefing":
		_lines.append({
			"speaker": "Sekala",
			"text": GameState.t(
				"Alya kembali lagi! Kali ini ada acara spesial — Level %d: %s (%s)!" % [lvl_num, GameState.get_level_title(GameState.current_level_idx), GameState.get_level_theme(GameState.current_level_idx)],
				"Alya is back! We have a special occasion — Level %d: %s (%s)!" % [lvl_num, GameState.get_level_title(GameState.current_level_idx), GameState.get_level_theme(GameState.current_level_idx)]
			),
			"show_sekala": true, "show_alya": false
		})
		for txt in lvl["intro_lines"][lang]:
			_lines.append({
				"speaker": "Alya",
				"text": txt,
				"show_sekala": true, "show_alya": true
			})
	else:
		var res: Dictionary = GameState.level_results[GameState.current_level_idx]
		var sc: int = int(res.get("score", 0))
		for txt in lvl["narration_outro"][lang]:
			_lines.append({
				"speaker": "",
				"text": txt,
				"show_sekala": false, "show_alya": false
			})
		_lines.append({
			"speaker": "",
			"text": GameState.t(
				"Skor akhir Level %d (%s): %d/100 — Rank %s." % [lvl_num, GameState.get_level_theme(GameState.current_level_idx), sc, str(res.get("rank", "B"))],
				"Final Level %d (%s) Score: %d/100 — Rank %s." % [lvl_num, GameState.get_level_theme(GameState.current_level_idx), sc, str(res.get("rank", "B"))]
			),
			"show_sekala": false, "show_alya": false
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

	UITheme.make_vignette(self, 0.22)

	_sekala = TextureRect.new()
	_sekala.texture = OutfitCatalog.get_cropped_character("res://assets/characters/Sekala/Sekala default.png")
	_sekala.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sekala.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_sekala.size = Vector2(280, 495)
	_sekala.position = Vector2(130, SEKALA_BASE_Y)
	_sekala.pivot_offset = Vector2(140, 440)
	_sekala.visible = false
	add_child(_sekala)

	_alya_default = TextureRect.new()
	_alya_default.texture = OutfitCatalog.get_cropped_character("res://assets/characters/Alya/Alya default.png")
	_alya_default.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_alya_default.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_alya_default.size = Vector2(260, 460)
	_alya_default.position = Vector2(880, ALYA_BASE_Y)
	_alya_default.pivot_offset = Vector2(130, 410)
	_alya_default.visible = false
	add_child(_alya_default)

	# Show styled Chibi Alya cleanly in the center ONLY during outro showcase
	_alya_chibi_outro = ChibiPreview.new()
	_alya_chibi_outro.position = Vector2(640 + OutfitCatalog.CHIBI_VISUAL_OFFSET.x * 0.21, 342)
	_alya_chibi_outro.set_display_scale(Vector2(0.21, 0.21))
	_alya_chibi_outro.visible = (GameState.dialogue_mode == "outro")
	add_child(_alya_chibi_outro)
	if GameState.dialogue_mode == "outro":
		_alya_chibi_outro.apply_outfit(GameState.level_outfits[GameState.current_level_idx])

	var top := HBoxContainer.new()
	top.position = Vector2(28, 20)
	top.z_index = 20
	top.add_theme_constant_override("separation", 10)
	add_child(top)

	for i in range(GameState.TOTAL_LEVELS):
		var active := (i == GameState.current_level_idx)
		var pill := UITheme.make_pill_panel(
			UITheme.COL_GOLD if active else Color(0.27, 0.12, 0.10, 0.84),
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
	top_r.position = Vector2(1054, 20)
	top_r.z_index = 20
	top_r.add_theme_constant_override("separation", 8)
	add_child(top_r)

	var btn_skip := UITheme.make_wood_button(GameState.t("Lewati ▸▸", "Skip ▸▸"), 14, Vector2(126, 40))
	btn_skip.pressed.connect(_finish_dialogue)
	top_r.add_child(btn_skip)

	var btn_pause := UITheme.make_wood_button("II", 15, Vector2(54, 40))
	btn_pause.pressed.connect(func(): _pause.toggle())
	top_r.add_child(btn_pause)

	_occasion_banner = UITheme.make_pill_panel(Color(0.27, 0.12, 0.10, 0.90), UITheme.COL_GOLD_BRIGHT)
	_occasion_banner.position = Vector2(430, 74)
	_occasion_banner.z_index = 20
	_occasion_banner.custom_minimum_size = Vector2(420, 42)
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
	_speaker_pill = UITheme.make_pill_panel(UITheme.COL_GOLD, UITheme.COL_TEXT_DARK)
	_speaker_lbl = UITheme.make_label("", 17, UITheme.COL_TEXT_DARK)
	_speaker_lbl.add_theme_color_override("font_shadow_color", Color(0,0,0,0))
	_speaker_pill.add_child(_speaker_lbl)
	head.add_child(_speaker_pill)
	vb.add_child(head)

	var body_row := HBoxContainer.new()
	body_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_row.add_theme_constant_override("separation", 16)
	vb.add_child(body_row)

	_body_lbl = UITheme.make_label("", 21, UITheme.COL_CREAM)
	_body_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_row.add_child(_body_lbl)

	_next_btn = UITheme.make_gold_button(GameState.t("Lanjut ▸", "Next ▸"), 17, Vector2(210, 48))
	_next_btn.size_flags_vertical = Control.SIZE_SHRINK_END
	_next_btn.pressed.connect(_on_advance)
	body_row.add_child(_next_btn)

	var ps := load("res://scenes/pause_overlay.tscn") as PackedScene
	if ps:
		_pause = ps.instantiate()
		add_child(_pause)

func _process(delta: float) -> void:
	if _typing:
		_type_timer += delta
		if _type_timer >= 0.020:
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
	var sp := str(entry.get("speaker", ""))
	_speaker_pill.visible = not sp.is_empty()
	_speaker_lbl.text = sp
	_body_lbl.text = str(entry["text"])
	_body_lbl.visible_characters = 0
	_char_count = 0
	_typing = true

	var show_s := bool(entry.get("show_sekala", false))
	var show_a := bool(entry.get("show_alya", false))
	_sekala.visible = show_s
	_alya_default.visible = show_a and GameState.dialogue_mode != "outro"

	if show_s:
		var active_s := (sp == "Sekala")
		_sekala.modulate = Color(1, 1, 1, 1) if active_s else Color(0.74, 0.70, 0.68, 0.94)
		_sekala.scale = Vector2(1.03, 1.03) if active_s else Vector2(0.97, 0.97)
	if _alya_default.visible:
		var active_a := (sp == "Alya")
		_alya_default.modulate = Color(1, 1, 1, 1) if active_a else Color(0.74, 0.70, 0.68, 0.94)
		_alya_default.scale = Vector2(1.03, 1.03) if active_a else Vector2(0.97, 0.97)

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

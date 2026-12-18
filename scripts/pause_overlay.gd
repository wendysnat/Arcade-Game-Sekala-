extends CanvasLayer

signal resumed
signal restart_requested

var _backdrop: ColorRect
var _is_open: bool = false

func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_backdrop.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		toggle()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_P:
		toggle()

func toggle() -> void:
	_is_open = not _is_open
	_backdrop.visible = _is_open
	get_tree().paused = _is_open
	if _is_open:
		AudioManager.play_sfx("click", 0.02, 0.6)
	else:
		resumed.emit()

func _build_ui() -> void:
	_backdrop = ColorRect.new()
	_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop.color = Color(0.14, 0.07, 0.04, 0.62)
	add_child(_backdrop)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop.add_child(center)

	var card := UITheme.make_wood_panel(0.97, 24)
	card.custom_minimum_size = Vector2(460, 420)
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	card.add_child(vb)

	var title := UITheme.make_label(GameState.t("JEDA", "PAUSED"), 30, UITheme.COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_CENTER)
	vb.add_child(title)

	var m_row := HBoxContainer.new()
	m_row.add_theme_constant_override("separation", 10)
	var m_lbl := UITheme.make_label(GameState.t("Musik", "Music"), 17)
	m_lbl.custom_minimum_size = Vector2(90, 0)
	var m_sl := HSlider.new()
	m_sl.min_value = 0.0; m_sl.max_value = 1.0; m_sl.step = 0.05; m_sl.value = GameState.music_volume
	m_sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m_sl.value_changed.connect(func(v):
		GameState.music_volume = v
		GameState.music_muted = (v <= 0.01)
		AudioManager.apply_volumes()
		GameState.save_data()
	)
	m_row.add_child(m_lbl); m_row.add_child(m_sl)
	vb.add_child(m_row)

	var s_row := HBoxContainer.new()
	s_row.add_theme_constant_override("separation", 10)
	var s_lbl := UITheme.make_label(GameState.t("Efek Suara", "SFX"), 17)
	s_lbl.custom_minimum_size = Vector2(90, 0)
	var s_sl := HSlider.new()
	s_sl.min_value = 0.0; s_sl.max_value = 1.0; s_sl.step = 0.05; s_sl.value = GameState.sfx_volume
	s_sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s_sl.value_changed.connect(func(v):
		GameState.sfx_volume = v
		GameState.sfx_muted = (v <= 0.01)
		GameState.save_data()
	)
	s_row.add_child(s_lbl); s_row.add_child(s_sl)
	vb.add_child(s_row)

	var l_row := HBoxContainer.new()
	l_row.alignment = BoxContainer.ALIGNMENT_CENTER
	l_row.add_theme_constant_override("separation", 10)
	var btn_id := UITheme.make_wood_button("Bahasa ID", 15, Vector2(125, 38))
	var btn_en := UITheme.make_wood_button("English EN", 15, Vector2(125, 38))
	btn_id.pressed.connect(func():
		GameState.set_language("id")
		get_tree().paused = false
		SceneTransition.go_to(get_tree().current_scene.scene_file_path, false)
	)
	btn_en.pressed.connect(func():
		GameState.set_language("en")
		get_tree().paused = false
		SceneTransition.go_to(get_tree().current_scene.scene_file_path, false)
	)
	l_row.add_child(btn_id); l_row.add_child(btn_en)
	vb.add_child(l_row)

	var btn_resume := UITheme.make_gold_button(GameState.t("Lanjut Main", "Resume"), 20, Vector2(260, 48))
	btn_resume.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn_resume.pressed.connect(toggle)
	vb.add_child(btn_resume)

	var btn_restart := UITheme.make_wood_button(GameState.t("Ulang Level Ini", "Restart Level"), 18, Vector2(260, 42))
	btn_restart.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn_restart.pressed.connect(func():
		_is_open = false; _backdrop.visible = false; get_tree().paused = false
		restart_requested.emit()
		SceneTransition.go_to("res://scenes/dress_up_page.tscn")
	)
	vb.add_child(btn_restart)

	var btn_menu := UITheme.make_wood_button(GameState.t("Menu Utama", "Main Menu"), 18, Vector2(260, 42))
	btn_menu.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn_menu.pressed.connect(func():
		_is_open = false; _backdrop.visible = false; get_tree().paused = false
		SceneTransition.go_to("res://scenes/main_menu.tscn")
	)
	vb.add_child(btn_menu)

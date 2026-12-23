extends Control

var _bg_rect: TextureRect
var _btn_music: Button
var _btn_sfx: Button
var _modal_layer: Control

func _ready() -> void:
	AudioManager.play_bgm("menu", 1.1)
	_build_ui()

func _build_ui() -> void:
	# New Main Menu artwork from SEKALA BOUTIQUE/Background/MAIN MENU.png (matching Main menu reference.png)
	_bg_rect = TextureRect.new()
	_bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_rect.texture = OutfitCatalog.load_texture_safe("res://assets/backgrounds/bg_main_menu.png")
	add_child(_bg_rect)

	UITheme.make_vignette(self, 0.14)

	# Top-right compact audio + language controls
	var top_bar := HBoxContainer.new()
	top_bar.position = Vector2(1078, 18)
	top_bar.add_theme_constant_override("separation", 10)
	add_child(top_bar)

	var btn_lang := UITheme.make_wood_button("ID" if GameState.language == "id" else "EN", 15, Vector2(68, 42))
	btn_lang.pressed.connect(func():
		GameState.set_language("en" if GameState.language == "id" else "id")
		get_tree().reload_current_scene()
	)
	top_bar.add_child(btn_lang)

	_btn_music = UITheme.make_icon_button("res://assets/ui_v2/music_off.png" if GameState.music_muted else "res://assets/ui_v2/music_on.png", 42)
	_btn_music.pressed.connect(func():
		AudioManager.toggle_music_mute()
		_sync_audio_icons()
	)
	top_bar.add_child(_btn_music)

	_btn_sfx = UITheme.make_icon_button("res://assets/ui_v2/sound_off.png" if GameState.sfx_muted else "res://assets/ui_v2/sound_on.png", 42)
	_btn_sfx.pressed.connect(func():
		AudioManager.toggle_sfx_mute()
		_sync_audio_icons()
	)
	top_bar.add_child(_btn_sfx)

	# Official hand-lettered Sekala Boutique LOGO.png positioned cleanly in the upper-right archway
	var logo := TextureRect.new()
	logo.texture = OutfitCatalog.load_texture_safe("res://assets/ui_new/logo.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.position = Vector2(772, 62)
	logo.size = Vector2(436, 260)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(logo)

	# Scalloped boutique button stack matching Main menu reference.png
	var btn_box := VBoxContainer.new()
	btn_box.position = Vector2(842, 332)
	btn_box.custom_minimum_size = Vector2(296, 0)
	btn_box.add_theme_constant_override("separation", 10)
	add_child(btn_box)

	var btn_play := UITheme.make_gold_button(GameState.t("▸  Mulai", "▸  Play"), 23, Vector2(296, 58))
	btn_play.pressed.connect(func():
		AudioManager.play_sfx("bell", 0.01, 0.72)
		GameState.start_new_game()
		SceneTransition.go_to("res://scenes/dialogue_page.tscn")
	)
	btn_box.add_child(btn_play)

	var btn_levels := UITheme.make_wood_button(GameState.t("Pilih Level", "Level Select"), 19, Vector2(296, 52))
	btn_levels.pressed.connect(_open_level_select)
	btn_box.add_child(btn_levels)

	var btn_how := UITheme.make_wood_button(GameState.t("Cara Bermain", "How to Play"), 19, Vector2(296, 52))
	btn_how.pressed.connect(_open_how_to_play)
	btn_box.add_child(btn_how)

	var btn_set := UITheme.make_wood_button(GameState.t("Pengaturan", "Settings"), 19, Vector2(296, 52))
	btn_set.pressed.connect(_open_settings)
	btn_box.add_child(btn_set)

	var btn_cred := UITheme.make_wood_button(GameState.t("Kredit", "Credits"), 19, Vector2(296, 52))
	btn_cred.pressed.connect(_open_credits)
	btn_box.add_child(btn_cred)

	var footer := UITheme.make_pill_panel(Color(0.28, 0.13, 0.11, 0.88), UITheme.COL_GOLD)
	footer.position = Vector2(786, 654)
	footer.custom_minimum_size = Vector2(408, 36)
	var f_lbl := UITheme.make_label(
		GameState.t(
			"Rekor: %d / 300  •  ★ %d / 9  •  Sekala Boutique",
			"Best: %d / 300  •  ★ %d / 9  •  Sekala Boutique"
		) % [GameState.best_total_score, GameState.get_best_total_stars()],
		14, UITheme.COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_CENTER
	)
	footer.add_child(f_lbl)
	add_child(footer)

	_modal_layer = Control.new()
	_modal_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_layer.visible = false
	add_child(_modal_layer)

func _sync_audio_icons() -> void:
	if _btn_music:
		var ic := OutfitCatalog.load_texture_safe("res://assets/ui_v2/music_off.png" if GameState.music_muted else "res://assets/ui_v2/music_on.png")
		if ic: _btn_music.icon = ic
	if _btn_sfx:
		var ic2 := OutfitCatalog.load_texture_safe("res://assets/ui_v2/sound_off.png" if GameState.sfx_muted else "res://assets/ui_v2/sound_on.png")
		if ic2: _btn_sfx.icon = ic2

func _show_modal(title_text: String, content_builder: Callable, size: Vector2 = Vector2(600, 420)) -> void:
	for ch in _modal_layer.get_children():
		ch.queue_free()
	_modal_layer.visible = true

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.12, 0.06, 0.04, 0.65)
	_modal_layer.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_layer.add_child(center)

	var card := UITheme.make_wood_panel(0.97, 24)
	card.custom_minimum_size = size
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	card.add_child(vb)

	vb.add_child(UITheme.make_label(title_text, 28, UITheme.COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_CENTER))
	var body := VBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 10)
	vb.add_child(body)
	content_builder.call(body)

	var close_btn := UITheme.make_gold_button(GameState.t("Tutup", "Close"), 18, Vector2(190, 46))
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(func(): _modal_layer.visible = false)
	vb.add_child(close_btn)

	card.scale = Vector2(0.92, 0.92)
	card.pivot_offset = size * 0.5
	var tw := create_tween()
	tw.tween_property(card, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_SINE)

func _open_level_select() -> void:
	_show_modal(GameState.t("PILIH LEVEL", "LEVEL SELECT"), func(body: VBoxContainer):
		for i in range(GameState.TOTAL_LEVELS):
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 14)
			var panel := UITheme.make_cream_panel(14)
			panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var inner := HBoxContainer.new()
			inner.add_theme_constant_override("separation", 14)
			panel.add_child(inner)

			var info := VBoxContainer.new()
			info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var t_lbl := UITheme.make_label("Lv.%d — %s" % [i+1, GameState.get_level_title(i)], 18, UITheme.COL_TEXT_DARK)
			t_lbl.add_theme_color_override("font_shadow_color", Color(0,0,0,0))
			var th_lbl := UITheme.make_label(
				"%s  •  %s: %d  (%s)" % [GameState.get_level_theme(i), GameState.t("Skor", "Best"), GameState.best_scores[i], GameState.best_ranks[i]],
				14, Color(0.45, 0.24, 0.18, 1.0)
			)
			th_lbl.add_theme_color_override("font_shadow_color", Color(0,0,0,0))
			info.add_child(t_lbl); info.add_child(th_lbl)
			inner.add_child(info)

			var stars_box := HBoxContainer.new()
			for s in range(3):
				var st := TextureRect.new()
				st.texture = OutfitCatalog.load_texture_safe("res://assets/ui_v2/star_gold.png" if s < GameState.best_stars[i] else "res://assets/ui_v2/star_empty.png")
				st.custom_minimum_size = Vector2(26, 26)
				st.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				st.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				stars_box.add_child(st)
			inner.add_child(stars_box)

			var go := UITheme.make_gold_button(GameState.t("Main", "Play"), 15, Vector2(106, 40))
			var idx := i
			go.pressed.connect(func():
				AudioManager.play_sfx("bell", 0.02, 0.65)
				GameState.start_specific_level(idx)
				SceneTransition.go_to("res://scenes/dialogue_page.tscn")
			)
			inner.add_child(go)
			row.add_child(panel)
			body.add_child(row)
	, Vector2(680, 440))

func _open_how_to_play() -> void:
	_show_modal(GameState.t("CARA BERMAIN", "HOW TO PLAY"), func(body: VBoxContainer):
		var tips := GameState.t(
			"1. Baca narasi tema acara Alya sebelum masuk ke ruang ganti Sekala Boutique.\n" +
			"2. Pilih kombinasi Top, Bottom, Outer, dan Accessories sesuai syarat setiap level.\n" +
			"3. Perhatikan Style Meter & respon Alya secara real-time, lalu selesaikan sebelum 05:00.\n" +
			"4. 3 Level: Hangout (Pastel Feminine) → Concert (Indie Pop) → Fashion Week (Avant-Garde).\n" +
			"Pintasan: Esc/P = Jeda  •  Ctrl+Z = Undo  •  Spasi/Enter = Lanjut Narasi.",
			"1. Read Alya's occasion narration before entering Sekala Boutique's dressing room.\n" +
			"2. Mix Tops, Bottoms, Outers, and Accessories to satisfy each level's rubric.\n" +
			"3. Watch the live Style Meter & Alya's reaction, and finish before the 05:00 timer ends.\n" +
			"4. 3 Levels: Hangout (Pastel Feminine) → Concert (Indie Pop) → Fashion Week (Avant-Garde).\n" +
			"Shortcuts: Esc/P = Pause  •  Ctrl+Z = Undo  •  Space/Enter = Next Narration."
		)
		var lbl := UITheme.make_label(tips, 16, UITheme.COL_CREAM)
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.add_child(lbl)
	, Vector2(650, 390))

func _open_settings() -> void:
	_show_modal(GameState.t("PENGATURAN", "SETTINGS"), func(body: VBoxContainer):
		var mr := HBoxContainer.new()
		mr.add_child(UITheme.make_label(GameState.t("Volume Musik:  ", "Music Volume:  "), 17))
		var ms := HSlider.new()
		ms.min_value = 0.0; ms.max_value = 1.0; ms.step = 0.05; ms.value = GameState.music_volume
		ms.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ms.value_changed.connect(func(v):
			GameState.music_volume = v; GameState.music_muted = (v <= 0.01)
			AudioManager.apply_volumes(); GameState.save_data(); _sync_audio_icons()
		)
		mr.add_child(ms); body.add_child(mr)

		var sr := HBoxContainer.new()
		sr.add_child(UITheme.make_label(GameState.t("Volume SFX:     ", "SFX Volume:     "), 17))
		var ss := HSlider.new()
		ss.min_value = 0.0; ss.max_value = 1.0; ss.step = 0.05; ss.value = GameState.sfx_volume
		ss.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ss.value_changed.connect(func(v):
			GameState.sfx_volume = v; GameState.sfx_muted = (v <= 0.01)
			GameState.save_data(); _sync_audio_icons()
		)
		sr.add_child(ss); body.add_child(sr)

		var hc := CheckButton.new()
		hc.text = GameState.t(" Tampilkan Ikon Hint Gaya", " Show Style Hint Dots")
		hc.button_pressed = GameState.selected_hints_enabled
		hc.toggled.connect(func(on):
			GameState.selected_hints_enabled = on; GameState.save_data()
		)
		body.add_child(hc)

		var reset := UITheme.make_wood_button(GameState.t("Reset Semua Rekor", "Reset Saved Progress"), 15, Vector2(240, 42))
		reset.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		reset.pressed.connect(func():
			GameState.reset_progress()
			get_tree().reload_current_scene()
		)
		body.add_child(reset)
	, Vector2(560, 360))

func _open_credits() -> void:
	_show_modal(GameState.t("KREDIT", "CREDITS"), func(body: VBoxContainer):
		var text := GameState.t(
			"SEKALA BOUTIQUE\n\n" +
			"Kreator, Seni Karakter & Konsep IP:\nWendyta Bella Nathalia (5030241050)\n\n" +
			"Engine: Godot 4.7 (GL Compatibility — Desktop & Web)\n" +
			"Tipografi: Fraunces & Noto Symbols\n" +
			"Audio: Musik Nusantara Lo-Fi, Akustik, Indie-Pop & Hipdut\n\n" +
			"Terima kasih telah bermain!",
			"SEKALA BOUTIQUE\n\n" +
			"Creator, Character Art & IP Concept:\nWendyta Bella Nathalia (5030241050)\n\n" +
			"Engine: Godot 4.7 (GL Compatibility — Desktop & Web)\n" +
			"Typography: Fraunces & Noto Symbols\n" +
			"Audio: Nusantara Lo-Fi, Acoustic, Indie-Pop & Hipdut\n\n" +
			"Thank you for playing!"
		)
		var l := UITheme.make_label(text, 16, UITheme.COL_CREAM, HORIZONTAL_ALIGNMENT_CENTER)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.add_child(l)
	, Vector2(560, 410))

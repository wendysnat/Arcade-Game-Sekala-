extends Control

func _ready() -> void:
	AudioManager.play_bgm("ending", 0.9)
	AudioManager.play_sfx("ending", 0.01, 0.85)
	_build_ui()

func _build_ui() -> void:
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var runway_tex := OutfitCatalog.load_texture_safe("res://assets/backgrounds/bg_fashion_show.jpg")
	bg.texture = runway_tex if runway_tex != null else OutfitCatalog.load_texture_safe("res://assets/backgrounds/background.png")
	add_child(bg)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.18, 0.08, 0.04, 0.56)
	add_child(dim)

	UITheme.add_ambient_petals(self, true)
	UITheme.add_ambient_petals(self, false)
	UITheme.add_confetti_burst(self, Vector2(640, 175), 44)

	var total_score := GameState.get_session_total_score()
	var total_stars := GameState.get_session_total_stars()
	var master_title := GameState.get_master_title(total_score)

	var crown := TextureRect.new()
	crown.texture = OutfitCatalog.load_texture_safe("res://assets/ui_v2/crown_gold.png")
	crown.position = Vector2(604, 18)
	crown.size = Vector2(72, 54)
	crown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crown.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(crown)

	var title := UITheme.make_label(
		GameState.t("SELAMAT! KOLEKSI SEKALA SELESAI!", "CONGRATULATIONS! GRAND SHOWCASE!"),
		34, UITheme.COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_CENTER
	)
	title.position = Vector2(140, 68); title.size = Vector2(1000, 44)
	add_child(title)

	var sub := UITheme.make_label(
		"%s  •  %s: %d / 300  •  ★ %d / 9" % [master_title, GameState.t("Total Skor", "Total Score"), total_score, total_stars],
		20, UITheme.COL_CREAM, HORIZONTAL_ALIGNMENT_CENTER
	)
	sub.position = Vector2(140, 114); sub.size = Vector2(1000, 32)
	add_child(sub)

	var gallery := HBoxContainer.new()
	gallery.position = Vector2(115, 162)
	gallery.size = Vector2(1050, 424)
	gallery.alignment = BoxContainer.ALIGNMENT_CENTER
	gallery.add_theme_constant_override("separation", 24)
	add_child(gallery)

	for i in range(GameState.TOTAL_LEVELS):
		var frame := UITheme.make_wood_panel(0.92, 20)
		frame.custom_minimum_size = Vector2(328, 412)
		gallery.add_child(frame)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 8)
		frame.add_child(vb)

		var lv_lbl := UITheme.make_label("Lv.%d · %s" % [i+1, GameState.get_level_title(i)], 17, UITheme.COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_CENTER)
		vb.add_child(lv_lbl)

		var stage := Panel.new()
		stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
		stage.clip_contents = true
		stage.add_theme_stylebox_override("panel", UITheme.style_box(Color(0.98, 0.92, 0.84, 1.0), UITheme.COL_GOLD, 12, 2, 0, 0, 0))
		vb.add_child(stage)

		var chibi := ChibiPreview.new()
		var c_scale := 0.106
		chibi.set_display_scale(Vector2(c_scale, c_scale))
		chibi.position = Vector2(143.0 + OutfitCatalog.CHIBI_VISUAL_OFFSET.x * c_scale, 122.0)
		stage.add_child(chibi)
		chibi.apply_outfit(GameState.level_outfits[i])

		var r_data: Dictionary = GameState.level_results[i]
		var sc: int = int(r_data.get("score", GameState.best_scores[i]))
		var st: int = int(r_data.get("stars", GameState.best_stars[i]))
		var rk: String = str(r_data.get("rank", GameState.best_ranks[i]))

		var s_row := HBoxContainer.new()
		s_row.alignment = BoxContainer.ALIGNMENT_CENTER
		s_row.add_theme_constant_override("separation", 4)
		for k in range(3):
			var si := TextureRect.new()
			si.texture = OutfitCatalog.load_texture_safe("res://assets/ui_v2/star_gold.png" if k < st else "res://assets/ui_v2/star_empty.png")
			si.custom_minimum_size = Vector2(26, 26)
			si.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			si.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			s_row.add_child(si)
		vb.add_child(s_row)

		vb.add_child(UITheme.make_label("%d/100 (Rank %s)" % [sc, rk], 16, UITheme.COL_CREAM, HORIZONTAL_ALIGNMENT_CENTER))

		var b_rp := UITheme.make_wood_button(GameState.t("Ulang Lv.%d", "Replay Lv.%d") % (i+1), 14, Vector2(160, 34))
		b_rp.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var idx := i
		b_rp.pressed.connect(func():
			GameState.start_specific_level(idx)
			SceneTransition.go_to("res://scenes/dress_up_page.tscn")
		)
		vb.add_child(b_rp)

	var actions := HBoxContainer.new()
	actions.position = Vector2(307, 616)
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 18)
	add_child(actions)

	var b_replay := UITheme.make_gold_button(GameState.t("← MAIN LAGI (SEMUA)", "← PLAY AGAIN (ALL)"), 20, Vector2(270, 56))
	b_replay.pressed.connect(func():
		AudioManager.play_sfx("bell", 0.01, 0.72)
		GameState.start_new_game()
		SceneTransition.go_to("res://scenes/dialogue_page.tscn")
	)
	actions.add_child(b_replay)

	var b_menu := UITheme.make_wood_button(GameState.t("Menu Utama", "Main Menu"), 19, Vector2(190, 54))
	b_menu.pressed.connect(func(): SceneTransition.go_to("res://scenes/main_menu.tscn"))
	actions.add_child(b_menu)

	var b_shot := UITheme.make_wood_button(GameState.t("📷 Simpan Foto", "📷 Snapshot"), 17, Vector2(170, 54))
	b_shot.pressed.connect(_save_snapshot)
	actions.add_child(b_shot)

func _save_snapshot() -> void:
	AudioManager.play_sfx("shutter", 0.02, 0.85)
	var toast_txt := ""
	if OS.has_feature("web"):
		toast_txt = GameState.t("Gunakan Screenshot browser untuk menyimpan foto!", "Use your browser screenshot to save this photo!")
	else:
		var img := get_viewport().get_texture().get_image()
		if img != null:
			var fn := "user://sekala_finale_%d.png" % Time.get_unix_time_from_system()
			img.save_png(fn)
			toast_txt = GameState.t("Foto tersimpan!", "Snapshot saved!")
	if toast_txt != "":
		var pill := UITheme.make_pill_panel(Color(0.22, 0.12, 0.08, 0.94), UITheme.COL_GOLD_BRIGHT)
		pill.position = Vector2(440, 566)
		pill.z_index = 30
		pill.add_child(UITheme.make_label(toast_txt, 15, UITheme.COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_CENTER))
		add_child(pill)
		var tw := create_tween()
		tw.tween_interval(1.8)
		tw.tween_property(pill, "modulate:a", 0.0, 0.4)
		tw.tween_callback(pill.queue_free)

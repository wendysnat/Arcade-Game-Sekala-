extends Control

var _bg_rect: TextureRect
var _sekala: TextureRect
var _alya: TextureRect
var _crest: Control
var _btn_music: Button
var _btn_sfx: Button
var _time: float = 0.0
var _modal_layer: Control

const SEKALA_BASE_Y := 178.0
const ALYA_BASE_Y := 218.0
const CREST_BASE_Y := 56.0

func _ready() -> void:
	AudioManager.play_bgm("menu", 1.1)
	_build_ui()

func _process(delta: float) -> void:
	_time += delta
	if _bg_rect:
		var s := 1.04 + sin(_time * 0.25) * 0.015
		_bg_rect.scale = Vector2(s, s)
		_bg_rect.position = Vector2(sin(_time * 0.19) * -10.0 - 25.0, cos(_time * 0.16) * -6.0 - 15.0)
	if _sekala:
		_sekala.position.y = SEKALA_BASE_Y + sin(_time * 1.45) * 4.0
	if _alya:
		_alya.position.y = ALYA_BASE_Y + cos(_time * 1.55) * 4.0
	if _crest:
		_crest.position.y = CREST_BASE_Y + sin(_time * 1.1) * 4.5

func _build_ui() -> void:
	_bg_rect = TextureRect.new()
	_bg_rect.size = Vector2(1340, 756)
	_bg_rect.position = Vector2(-25, -15)
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_rect.texture = OutfitCatalog.load_texture_safe("res://assets/backgrounds/background.png")
	add_child(_bg_rect)

	var glow := ColorRect.new()
	glow.set_anchors_preset(Control.PRESET_FULL_RECT)
	glow.color = Color(0.24, 0.12, 0.05, 0.22)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(glow)

	UITheme.add_ambient_petals(self, true)
	UITheme.add_ambient_petals(self, false)

	_sekala = TextureRect.new()
	_sekala.texture = OutfitCatalog.get_cropped_character("res://assets/characters/Sekala/Sekala default.png")
	_sekala.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sekala.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_sekala.size = Vector2(280, 490)
	_sekala.position = Vector2(78, SEKALA_BASE_Y)
	_sekala.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_sekala)

	_alya = TextureRect.new()
	_alya.texture = OutfitCatalog.get_cropped_character("res://assets/characters/Alya/Alya default.png")
	_alya.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_alya.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_alya.size = Vector2(260, 450)
	_alya.position = Vector2(936, ALYA_BASE_Y)
	_alya.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_alya)

	UITheme.make_vignette(self, 0.34)

	var top_bar := HBoxContainer.new()
	top_bar.position = Vector2(1015, 22)
	top_bar.add_theme_constant_override("separation", 10)
	add_child(top_bar)

	var btn_lang := UITheme.make_wood_button("ID" if GameState.language == "id" else "EN", 15, Vector2(60, 44))
	btn_lang.pressed.connect(func():
		GameState.set_language("en" if GameState.language == "id" else "id")
		get_tree().reload_current_scene()
	)
	top_bar.add_child(btn_lang)

	_btn_music = UITheme.make_icon_button("res://assets/ui_v2/music_off.png" if GameState.music_muted else "res://assets/ui_v2/music_on.png", 44)
	_btn_music.pressed.connect(func():
		AudioManager.toggle_music_mute()
		_sync_audio_icons()
	)
	top_bar.add_child(_btn_music)

	_btn_sfx = UITheme.make_icon_button("res://assets/ui_v2/sound_off.png" if GameState.sfx_muted else "res://assets/ui_v2/sound_on.png", 44)
	_btn_sfx.pressed.connect(func():
		AudioManager.toggle_sfx_mute()
		_sync_audio_icons()
	)
	top_bar.add_child(_btn_sfx)

	_crest = Control.new()
	_crest.position = Vector2(360, CREST_BASE_Y)
	_crest.size = Vector2(560, 240)
	add_child(_crest)

	var bonus_crest := OutfitCatalog.load_texture_safe("res://assets/ui_v2/boutique_crest.png")
	if bonus_crest != null:
		var logo := TextureRect.new()
		logo.texture = bonus_crest
		logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		logo.size = Vector2(142, 142)
		logo.position = Vector2(209, -40)
		var sh := load("res://shaders/shimmer_gold.gdshader") as Shader
		if sh:
			var m := ShaderMaterial.new(); m.shader = sh; logo.material = m
		_crest.add_child(logo)

	var banner := TextureRect.new()
	banner.texture = OutfitCatalog.load_texture_safe("res://assets/ui_v2/title_crest_fallback.png")
	banner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	banner.stretch_mode = TextureRect.STRETCH_SCALE
	banner.size = Vector2(540, 124)
	banner.position = Vector2(10, 108 if bonus_crest != null else 30)
	var sh2 := load("res://shaders/shimmer_gold.gdshader") as Shader
	if sh2:
		var m2 := ShaderMaterial.new(); m2.shader = sh2; m2.set_shader_parameter("strength", 0.22); banner.material = m2
	_crest.add_child(banner)

	var title_lbl := UITheme.make_label("SEKALA BOUTIQUE", 38, UITheme.COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_CENTER)
	title_lbl.position = Vector2(20, (124 if bonus_crest != null else 46))
	title_lbl.size = Vector2(520, 52)
	_crest.add_child(title_lbl)

	var sub_lbl := UITheme.make_label(
		GameState.t("Butik Fantasi Nusantara", "Nusantara Fantasy Styling Studio"),
		18, UITheme.COL_CREAM, HORIZONTAL_ALIGNMENT_CENTER
	)
	sub_lbl.position = Vector2(20, (176 if bonus_crest != null else 98))
	sub_lbl.size = Vector2(520, 30)
	_crest.add_child(sub_lbl)

	var btn_box := VBoxContainer.new()
	btn_box.position = Vector2(490, 318)
	btn_box.custom_minimum_size = Vector2(300, 0)
	btn_box.add_theme_constant_override("separation", 12)
	add_child(btn_box)

	var btn_play := UITheme.make_gold_button(GameState.t("✦ MULAI MAIN", "✦ PLAY GAME"), 25, Vector2(300, 62))
	btn_play.pressed.connect(func():
		AudioManager.play_sfx("bell", 0.01, 0.72)
		GameState.start_new_game()
		SceneTransition.go_to("res://scenes/dialogue_page.tscn")
	)
	btn_box.add_child(btn_play)

	var btn_levels := UITheme.make_wood_button(GameState.t("Pilih Level", "Level Select"), 19, Vector2(300, 46))
	btn_levels.pressed.connect(_open_level_select)
	btn_box.add_child(btn_levels)

	var btn_how := UITheme.make_wood_button(GameState.t("Cara Bermain", "How to Play"), 19, Vector2(300, 46))
	btn_how.pressed.connect(_open_how_to_play)
	btn_box.add_child(btn_how)

	var row_sub := HBoxContainer.new()
	row_sub.add_theme_constant_override("separation", 12)
	var btn_set := UITheme.make_wood_button(GameState.t("Pengaturan", "Settings"), 16, Vector2(144, 42))
	btn_set.pressed.connect(_open_settings)
	var btn_cred := UITheme.make_wood_button(GameState.t("Kredit", "Credits"), 16, Vector2(144, 42))
	btn_cred.pressed.connect(_open_credits)
	row_sub.add_child(btn_set); row_sub.add_child(btn_cred)
	btn_box.add_child(row_sub)

	var footer := UITheme.make_pill_panel(Color(0.22, 0.11, 0.07, 0.84), UITheme.COL_GOLD)
	footer.position = Vector2(405, 650)
	footer.custom_minimum_size = Vector2(470, 38)
	var f_lbl := UITheme.make_label(
		GameState.t(
			"Rekor: %d / 300   •   ★ %d / 9   •   Sekala v1.0",
			"Best: %d / 300   •   ★ %d / 9   •   Sekala v1.0"
		) % [GameState.best_total_score, GameState.get_best_total_stars()],
		15, UITheme.COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_CENTER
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

func _show_modal(title_text: String, content_builder: Callable, size: Vector2 = Vector2(580, 400)) -> void:
	for ch in _modal_layer.get_children():
		ch.queue_free()
	_modal_layer.visible = true

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.12, 0.06, 0.03, 0.65)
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

	var close_btn := UITheme.make_gold_button(GameState.t("Tutup", "Close"), 18, Vector2(180, 44))
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(func(): _modal_layer.visible = false)
	vb.add_child(close_btn)

	card.scale = Vector2(0.9, 0.9)
	card.pivot_offset = size * 0.5
	var tw := create_tween()
	tw.tween_property(card, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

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
			var t_lbl := UITheme.make_label("Lv.%d — %s" % [i+1, GameState.get_level_title(i)], 19, UITheme.COL_TEXT_DARK)
			t_lbl.add_theme_color_override("font_shadow_color", Color(0,0,0,0))
			var th_lbl := UITheme.make_label(
				"%s  •  %s: %d  (%s)" % [GameState.get_level_theme(i), GameState.t("Skor", "Best"), GameState.best_scores[i], GameState.best_ranks[i]],
				14, Color(0.45, 0.28, 0.18, 1.0)
			)
			th_lbl.add_theme_color_override("font_shadow_color", Color(0,0,0,0))
			info.add_child(t_lbl); info.add_child(th_lbl)
			inner.add_child(info)

			var stars_box := HBoxContainer.new()
			for s in range(3):
				var st := TextureRect.new()
				st.texture = OutfitCatalog.load_texture_safe("res://assets/ui_v2/star_gold.png" if s < GameState.best_stars[i] else "res://assets/ui_v2/star_empty.png")
				st.custom_minimum_size = Vector2(28, 28)
				st.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				st.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				stars_box.add_child(st)
			inner.add_child(stars_box)

			var go := UITheme.make_gold_button(GameState.t("Main", "Play"), 16, Vector2(96, 40))
			var idx := i
			go.pressed.connect(func():
				AudioManager.play_sfx("bell", 0.02, 0.65)
				GameState.start_specific_level(idx)
				SceneTransition.go_to("res://scenes/dialogue_page.tscn")
			)
			inner.add_child(go)
			row.add_child(panel)
			body.add_child(row)
	, Vector2(660, 420))

func _open_how_to_play() -> void:
	_show_modal(GameState.t("CARA BERMAIN", "HOW TO PLAY"), func(body: VBoxContainer):
		var tips := GameState.t(
			"1. Dengarkan permintaan & tema acara Alya di butik Sekala.
" +
			"2. Di ruang ganti, pilih Top, Bottom, Outer & berbagai Accessories (kamu bisa pakai banyak aksesori sekaligus!).
" +
			"3. Perhatikan reaksi Alya dan bar Style Meter secara real-time—senyum & bintang artinya dia suka!
" +
			"4. Selesaikan sebelum waktu 05:00 habis. Tabrakan warna kontras & sentuhan Nusantara memberi bonus skor!
" +
			"5. Taklukkan 3 level: Hangout (Soft) → Konser (Bold) → Fashion Show (Hipdut Kontras).
" +
			"Pintasan: Esc/P = Jeda  •  Ctrl+Z = Undo  •  Spasi/Enter = Lanjut Dialog.",
			"1. Listen to Alya's occasion request & theme inside Sekala's boutique.
" +
			"2. In the dressing room, mix Tops, Bottoms, Outers & multiple Accessories at once!
" +
			"3. Watch Alya's live expressions & Style Meter—sparkles mean she loves it!
" +
			"4. Finish before the 05:00 timer runs out. Color harmony & Nusantara heritage grant bonus points!
" +
			"5. Complete all 3 levels: Hangout (Soft) → Concert (Bold) → Fashion Show (Hipdut Contrast).
" +
			"Shortcuts: Esc/P = Pause  •  Ctrl+Z = Undo  •  Space/Enter = Next Dialogue."
		)
		var lbl := UITheme.make_label(tips, 17, UITheme.COL_CREAM)
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.add_child(lbl)
	, Vector2(640, 390))

func _open_settings() -> void:
	_show_modal(GameState.t("PENGATURAN", "SETTINGS"), func(body: VBoxContainer):
		var mr := HBoxContainer.new()
		mr.add_child(UITheme.make_label(GameState.t("Volume Musik:  ", "Music Volume:  "), 18))
		var ms := HSlider.new()
		ms.min_value = 0.0; ms.max_value = 1.0; ms.step = 0.05; ms.value = GameState.music_volume
		ms.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ms.value_changed.connect(func(v):
			GameState.music_volume = v; GameState.music_muted = (v <= 0.01)
			AudioManager.apply_volumes(); GameState.save_data(); _sync_audio_icons()
		)
		mr.add_child(ms); body.add_child(mr)

		var sr := HBoxContainer.new()
		sr.add_child(UITheme.make_label(GameState.t("Volume SFX:     ", "SFX Volume:     "), 18))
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

		var reset := UITheme.make_wood_button(GameState.t("Reset Semua Rekor", "Reset Saved Progress"), 16, Vector2(240, 40))
		reset.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		reset.pressed.connect(func():
			GameState.reset_progress()
			get_tree().reload_current_scene()
		)
		body.add_child(reset)
	, Vector2(540, 360))

func _open_credits() -> void:
	_show_modal(GameState.t("KREDIT", "CREDITS"), func(body: VBoxContainer):
		var text := GameState.t(
			"SEKALA BOUTIQUE

" +
			"Konsep, Dunia Nusantara & Seni Karakter:
Tim Sekala Boutique

" +
			"Engine: Godot 4.7 (GL Compatibility — Desktop & Web)
" +
			"Audio: Musik Pentatonik, Akustik, Indie-Pop & Hipdut Orisinal
" +
			"UI, Animasi, Scoring & Aksesori Tambahan: Dibuat Khusus

" +
			"Terima kasih telah bermain!",
			"SEKALA BOUTIQUE

" +
			"Concept, Nusantara Lore & Character Art:
Sekala Boutique Team

" +
			"Engine: Godot 4.7 (GL Compatibility — Desktop & Web)
" +
			"Audio: Original Gamelan-LoFi, Acoustic, Synth-Pop & Hipdut Loops
" +
			"UI, Polish, Scoring & Bonus Accessories: Custom Crafted

" +
			"Thank you for playing!"
		)
		var l := UITheme.make_label(text, 17, UITheme.COL_CREAM, HORIZONTAL_ALIGNMENT_CENTER)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.add_child(l)
	, Vector2(540, 390))

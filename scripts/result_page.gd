extends Control

var _res: Dictionary
var _score_lbl: Label
var _anim_score: float = 0.0
var _target_score: int = 0
var _counting: bool = true

func _ready() -> void:
	var idx := GameState.current_level_idx
	_res = GameState.level_results[idx]
	_target_score = int(_res.get("score", 0))
	if _target_score >= 70:
		AudioManager.play_sfx("win", 0.01, 0.85)
	else:
		AudioManager.play_sfx("low", 0.01, 0.78)
	_build_ui()

func _process(delta: float) -> void:
	if _counting:
		_anim_score = move_toward(_anim_score, float(_target_score), maxf(45.0, float(_target_score) * 1.4) * delta)
		_score_lbl.text = "%d / 100" % int(round(_anim_score))
		if int(round(_anim_score)) >= _target_score:
			_counting = false
			_score_lbl.text = "%d / 100" % _target_score

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	var mat := ShaderMaterial.new()
	var sh := load("res://shaders/sunburst.gdshader") as Shader
	if sh:
		mat.shader = sh; bg.material = mat
	else:
		bg.color = Color(0.99, 0.89, 0.56, 1.0)
	add_child(bg)

	UITheme.add_ambient_petals(self, false)
	if _target_score >= 70:
		UITheme.add_confetti_burst(self, Vector2(640, 180), 60)

	var hbox := HBoxContainer.new()
	hbox.position = Vector2(90, 86)
	hbox.size = Vector2(1100, 520)
	hbox.add_theme_constant_override("separation", 34)
	add_child(hbox)

	var polaroid := PanelContainer.new()
	polaroid.custom_minimum_size = Vector2(360, 490)
	polaroid.rotation_degrees = -2.2
	polaroid.pivot_offset = Vector2(180, 245)
	polaroid.add_theme_stylebox_override("panel", UITheme.style_box(Color(1.0, 0.99, 0.96, 1.0), UITheme.COL_WOOD_MID, 10, 3, 14, 16, 16))
	hbox.add_child(polaroid)

	var pvb := VBoxContainer.new()
	pvb.add_theme_constant_override("separation", 10)
	polaroid.add_child(pvb)

	var photo_bg := Panel.new()
	photo_bg.size_flags_vertical = Control.SIZE_EXPAND_FILL
	photo_bg.add_theme_stylebox_override("panel", UITheme.style_box(Color(0.96, 0.89, 0.82, 1.0), UITheme.COL_GOLD, 8, 2, 0, 0, 0))
	photo_bg.clip_contents = true
	pvb.add_child(photo_bg)

	var chibi := ChibiPreview.new()
	var c_scale := 0.168
	chibi.set_display_scale(Vector2(c_scale, c_scale))
	chibi.position = Vector2(164.0 + OutfitCatalog.CHIBI_VISUAL_OFFSET.x * c_scale, 214.0)
	photo_bg.add_child(chibi)
	chibi.apply_outfit(GameState.level_outfits[GameState.current_level_idx])

	var cap := UITheme.make_label(
		"Lv.%d · %s" % [GameState.current_level_idx + 1, GameState.get_level_title(GameState.current_level_idx)],
		17, UITheme.COL_TEXT_DARK, HORIZONTAL_ALIGNMENT_CENTER
	)
	cap.add_theme_color_override("font_shadow_color", Color(0,0,0,0))
	pvb.add_child(cap)

	var card := UITheme.make_wood_panel(0.94, 24)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(card)
	UITheme.add_batik_corners(card, 8.0, 32.0)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	card.add_child(vb)

	var headline := str(_res.get("summary_id" if GameState.language == "id" else "summary_en", "Congrats!"))
	var h_lbl := UITheme.make_label(headline, 26, UITheme.COL_GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_CENTER)
	h_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(h_lbl)

	var top_score := HBoxContainer.new()
	top_score.alignment = BoxContainer.ALIGNMENT_CENTER
	top_score.add_theme_constant_override("separation", 18)
	vb.add_child(top_score)

	var stars_earned := int(_res.get("stars", 0))
	var stars_box := HBoxContainer.new()
	stars_box.add_theme_constant_override("separation", 6)
	for s in range(3):
		var st := TextureRect.new()
		st.texture = OutfitCatalog.load_texture_safe("res://assets/ui_v2/star_gold.png" if s < stars_earned else "res://assets/ui_v2/star_empty.png")
		st.custom_minimum_size = Vector2(46, 46)
		st.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		st.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		st.pivot_offset = Vector2(23, 23)
		st.scale = Vector2.ZERO
		stars_box.add_child(st)
		var tw := create_tween()
		tw.tween_interval(0.2 + s * 0.16)
		tw.tween_property(st, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK)
	top_score.add_child(stars_box)

	var rank_pill := UITheme.make_pill_panel(UITheme.COL_GOLD, UITheme.COL_TEXT_DARK)
	var r_lbl := UITheme.make_label("Rank %s" % str(_res.get("rank", "C")), 22, UITheme.COL_TEXT_DARK)
	r_lbl.add_theme_color_override("font_shadow_color", Color(0,0,0,0))
	rank_pill.add_child(r_lbl)
	top_score.add_child(rank_pill)

	_score_lbl = UITheme.make_label("0 / 100", 34, UITheme.COL_CREAM)
	top_score.add_child(_score_lbl)

	var metrics := [
		[GameState.t("Kesesuaian Tema", "Theme Match"), int(_res.get("theme_pts", 0)), 45],
		[GameState.t("Kelengkapan Busana", "Outfit Coverage"), int(_res.get("coverage_pts", 0)), 25],
		[GameState.t("Harmoni / Kontras", "Color Harmony"), int(_res.get("harmony_pts", 0)), 12],
		[GameState.t("Pesona Nusantara", "Nusantara Heritage"), int(_res.get("heritage_pts", 0)), 10],
		[GameState.t("Bonus Kecepatan", "Speed Bonus"), int(_res.get("speed_pts", 0)), 8],
	]
	for m in metrics:
		var mr := HBoxContainer.new()
		mr.add_theme_constant_override("separation", 10)
		var ml := UITheme.make_label(m[0], 15, UITheme.COL_CREAM)
		ml.custom_minimum_size = Vector2(180, 0)
		var pb := ProgressBar.new()
		pb.min_value = 0; pb.max_value = float(m[2]); pb.value = 0; pb.show_percentage = false
		pb.custom_minimum_size = Vector2(0, 16)
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pb.add_theme_stylebox_override("background", UITheme.style_box(Color(0.14, 0.08, 0.05, 0.9), UITheme.COL_WOOD_MID, 8, 1, 0, 0, 0))
		pb.add_theme_stylebox_override("fill", UITheme.style_box(UITheme.COL_GOLD, UITheme.COL_GOLD_BRIGHT, 8, 1, 0, 0, 0))
		create_tween().tween_property(pb, "value", float(m[1]), 0.7).set_trans(Tween.TRANS_SINE)
		var mv := UITheme.make_label("%d/%d" % [m[1], m[2]], 15, UITheme.COL_GOLD_BRIGHT)
		mv.custom_minimum_size = Vector2(56, 0)
		mr.add_child(ml); mr.add_child(pb); mr.add_child(mv)
		vb.add_child(mr)

	var badges: Array = _res.get("badges", [])
	if not badges.is_empty():
		var bb := HBoxContainer.new()
		bb.alignment = BoxContainer.ALIGNMENT_CENTER
		bb.add_theme_constant_override("separation", 8)
		for b_txt in badges:
			var bp := UITheme.make_pill_panel(Color(0.84, 0.24, 0.50, 0.92), UITheme.COL_GOLD_BRIGHT)
			var bl := UITheme.make_label(str(b_txt), 13, UITheme.COL_CREAM)
			bp.add_child(bl)
			bb.add_child(bp)
		vb.add_child(bb)

	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 18)
	btns.position = Vector2(426, 628)
	add_child(btns)

	var b_retry := UITheme.make_wood_button(GameState.t("← Ulang Level", "← Re-style"), 18, Vector2(190, 50))
	b_retry.pressed.connect(func(): SceneTransition.go_to("res://scenes/dress_up_page.tscn"))
	btns.add_child(b_retry)

	var b_next := UITheme.make_gold_button(GameState.t("Lihat Alya ▸", "See Alya ▸"), 20, Vector2(220, 52))
	b_next.pressed.connect(func():
		GameState.dialogue_mode = "outro"
		SceneTransition.go_to("res://scenes/dialogue_page.tscn")
	)
	btns.add_child(b_next)

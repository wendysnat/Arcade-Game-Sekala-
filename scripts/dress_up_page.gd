extends Control

const ITEMS_PER_PAGE := 8

var _lvl: Dictionary
var _current_cat: String = "Top"
var _page_idx: int = 0
var _time_left: float = 300.0
var _timer_active: bool = true
var _last_tick_sec: int = -1
var _submitted: bool = false

var _equipped: Dictionary = {
	"Top": null, "Bottom": null, "Outer": null, "Accessories": {}
}
var _undo_stack: Array = []

var _chibi: ChibiPreview
var _timer_lbl: Label
var _timer_pill: PanelContainer
var _style_bar: ProgressBar
var _style_val_lbl: Label
var _grid: Control
var _page_bar: HBoxContainer
var _page_lbl: Label
var _tab_btns: Dictionary = {}
var _tab_frames: Dictionary = {}
var _reaction_lbl: Label
var _portrait: TextureRect
var _emote_badge: TextureRect
var _wearing_bar: HBoxContainer
var _finish_btn: Button
var _flash_rect: ColorRect
var _hint_popup: PanelContainer
var _pause: CanvasLayer
var _btn_music: Button
var _portrait_tween: Tween
var _pulse_time: float = 0.0

const PORTRAIT_POS := Vector2(1088, 536)
const PORTRAIT_SIZE := Vector2(172, 196)

# Original painted-shelf coordinates from 982a1df:scenes/dress_up_page.tscn
const OLD_TAB_RECTS := {
	"Top":         Rect2(773, 130, 72, 79),
	"Bottom":      Rect2(773, 264, 72, 79),
	"Outer":       Rect2(773, 387, 72, 79),
	"Accessories": Rect2(773, 492, 72, 79),
}
const OLD_SLOT_RECTS := [
	Rect2(892, 100, 134, 80),
	Rect2(1072, 100, 128, 80),
	Rect2(892, 220, 134, 80),
	Rect2(1072, 220, 128, 80),
	Rect2(892, 342, 134, 80),
	Rect2(1072, 342, 128, 80),
	Rect2(892, 468, 134, 84),
	Rect2(1072, 468, 128, 84),
]
const OLD_NAV_BG := Color(0.988, 0.941, 0.886, 0.96)
const OLD_NAV_BORDER := Color(0.541, 0.337, 0.243, 1.0)
const OLD_NAV_INK := Color(0.361, 0.204, 0.141, 1.0)
const OLD_SLOT_SELECTED_BG := Color(0.97, 0.84, 0.78, 0.32)
const OLD_SLOT_SELECTED_BORDER := Color(0.76, 0.44, 0.36, 0.95)
const OLD_CAT_SELECTED_BORDER := Color(0.85, 0.52, 0.36, 1.0)

func _ready() -> void:
	_lvl = GameState.get_current_level()
	_time_left = float(_lvl.get("time_limit", 300.0))
	AudioManager.play_bgm(str(_lvl.get("bgm", "hangout")), 0.85)
	_build_ui()
	_refresh_all()

func _process(delta: float) -> void:
	if _finish_btn and not _finish_btn.is_hovered() and _finish_btn.scale != Vector2.ONE:
		_finish_btn.scale = _finish_btn.scale.lerp(Vector2.ONE, minf(1.0, delta * 12.0))

	if _timer_active and not _submitted:
		_time_left -= delta
		if _time_left <= 0.0:
			_time_left = 0.0
			_timer_active = false
			_update_timer_display()
			_on_submit()
			return
		_update_timer_display()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_Z and event.ctrl_pressed:
			_on_undo()

func _update_timer_display() -> void:
	var secs_total := int(ceil(_time_left))
	var mm := secs_total / 60
	var ss := secs_total % 60
	_timer_lbl.text = "%02d:%02d" % [mm, ss]
	if secs_total <= 30:
		_timer_lbl.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35, 1.0))
		if secs_total != _last_tick_sec and secs_total > 0:
			_last_tick_sec = secs_total
			AudioManager.play_sfx("tick", 0.03, 0.55)
	elif secs_total <= 60:
		_timer_lbl.add_theme_color_override("font_color", Color(1.0, 0.80, 0.32, 1.0))
	else:
		_timer_lbl.add_theme_color_override("font_color", UITheme.COL_CREAM)

func _build_ui() -> void:
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.texture = OutfitCatalog.load_texture_safe("res://assets/backgrounds/Background dress up.png")
	add_child(bg)

	UITheme.add_ambient_petals(self, false)
	UITheme.make_vignette(self, 0.18)

	_chibi = ChibiPreview.new()
	_chibi.position = OutfitCatalog.CHARACTER_CENTER
	_chibi.set_display_scale(OutfitCatalog.CHARACTER_SCALE)
	add_child(_chibi)

	# Balanced Top HUD: Left (Level pill + wearing chips) | Right (Style meter, Timer, Music, Pause)
	var lvl_pill := UITheme.make_pill_panel(Color(0.24, 0.13, 0.08, 0.90), UITheme.COL_GOLD)
	lvl_pill.position = Vector2(20, 14)
	lvl_pill.z_index = 15
	var lvl_lbl := UITheme.make_label(
		"Lv.%d  %s  •  %s" % [int(_lvl["id"]), GameState.get_level_title(GameState.current_level_idx), GameState.get_level_theme(GameState.current_level_idx)],
		15, UITheme.COL_GOLD_BRIGHT
	)
	lvl_pill.add_child(lvl_lbl)
	add_child(lvl_pill)

	var right_hud := HBoxContainer.new()
	right_hud.position = Vector2(698, 14)
	right_hud.size = Vector2(562, 42)
	right_hud.alignment = BoxContainer.ALIGNMENT_END
	right_hud.z_index = 15
	right_hud.add_theme_constant_override("separation", 8)
	add_child(right_hud)

	var meter_pill := UITheme.make_pill_panel(Color(0.24, 0.13, 0.08, 0.88), UITheme.COL_GOLD)
	var mh := HBoxContainer.new()
	mh.add_theme_constant_override("separation", 8)
	mh.add_child(UITheme.make_label(GameState.t("Gaya", "Style"), 14, UITheme.COL_CREAM))
	_style_bar = ProgressBar.new()
	_style_bar.min_value = 0; _style_bar.max_value = 100; _style_bar.value = 0
	_style_bar.show_percentage = false
	_style_bar.custom_minimum_size = Vector2(140, 16)
	_style_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_style_bar.add_theme_stylebox_override("background", UITheme.style_box(Color(0.14, 0.08, 0.05, 0.95), UITheme.COL_WOOD_MID, 9, 1, 0, 0, 0))
	_style_bar.add_theme_stylebox_override("fill", UITheme.style_box(UITheme.COL_GOLD, UITheme.COL_GOLD_BRIGHT, 9, 1, 0, 0, 0))
	mh.add_child(_style_bar)
	_style_val_lbl = UITheme.make_label("0%", 14, UITheme.COL_GOLD_BRIGHT)
	_style_val_lbl.custom_minimum_size = Vector2(40, 0)
	mh.add_child(_style_val_lbl)
	meter_pill.add_child(mh)
	right_hud.add_child(meter_pill)

	_timer_pill = UITheme.make_pill_panel(Color(0.26, 0.14, 0.09, 0.92), UITheme.COL_GOLD)
	var th := HBoxContainer.new()
	th.add_theme_constant_override("separation", 6)
	var ck := TextureRect.new()
	ck.texture = OutfitCatalog.load_texture_safe("res://assets/ui_v2/clock_icon.png")
	ck.custom_minimum_size = Vector2(20, 20); ck.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ck.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	th.add_child(ck)
	_timer_lbl = UITheme.make_label("05:00", 17, UITheme.COL_CREAM)
	th.add_child(_timer_lbl)
	_timer_pill.add_child(th)
	right_hud.add_child(_timer_pill)

	_btn_music = UITheme.make_icon_button("res://assets/ui_v2/music_off.png" if GameState.music_muted else "res://assets/ui_v2/music_on.png", 40)
	_btn_music.pressed.connect(func():
		AudioManager.toggle_music_mute()
		_sync_music_icon()
	)
	right_hud.add_child(_btn_music)

	var btn_pause := UITheme.make_wood_button("II", 15, Vector2(42, 40))
	btn_pause.pressed.connect(func(): _pause.toggle())
	right_hud.add_child(btn_pause)

	# Original open wardrobe UI aligned directly onto the painted wooden shelves of Background dress up.png
	var wardrobe_ui := Control.new()
	wardrobe_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	wardrobe_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wardrobe_ui.z_index = 10
	add_child(wardrobe_ui)

	for cat in OutfitCatalog.CATEGORIES:
		var rect: Rect2 = OLD_TAB_RECTS[cat]
		var frame := Panel.new()
		frame.position = rect.position - Vector2(5, 5)
		frame.size = rect.size + Vector2(10, 10)
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.add_theme_stylebox_override("panel", UITheme.style_box(Color(1.0, 0.96, 0.90, 0.35), OLD_CAT_SELECTED_BORDER, 10, 3, 0, 0, 0))
		frame.visible = false
		wardrobe_ui.add_child(frame)
		_tab_frames[cat] = frame

		var tb := TextureButton.new()
		tb.position = rect.position
		tb.size = rect.size
		tb.ignore_texture_size = true
		tb.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		tb.tooltip_text = cat
		tb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var ic := OutfitCatalog.load_texture_safe("res://assets/ui/%s.png" % cat)
		if ic != null:
			tb.texture_normal = ic
		tb.pivot_offset = rect.size * 0.5
		tb.mouse_entered.connect(func():
			AudioManager.play_sfx("hover", 0.05, 0.45)
			create_tween().tween_property(tb, "scale", Vector2(1.08, 1.08), 0.10).set_trans(Tween.TRANS_BACK)
		)
		tb.mouse_exited.connect(func():
			create_tween().tween_property(tb, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_SINE)
		)
		tb.pressed.connect(func():
			AudioManager.play_sfx("tab", 0.05, 0.7)
			_current_cat = cat
			_page_idx = 0
			_refresh_tabs()
			_populate_grid()
		)
		_tab_btns[cat] = tb
		wardrobe_ui.add_child(tb)

	_grid = Control.new()
	_grid.set_anchors_preset(Control.PRESET_FULL_RECT)
	_grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wardrobe_ui.add_child(_grid)

	_page_bar = HBoxContainer.new()
	_page_bar.position = Vector2(920, 557)
	_page_bar.size = Vector2(156, 28)
	_page_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	_page_bar.add_theme_constant_override("separation", 8)
	var b_prev := Button.new()
	b_prev.text = "<"
	b_prev.custom_minimum_size = Vector2(36, 26)
	b_prev.focus_mode = Control.FOCUS_NONE
	b_prev.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b_prev.add_theme_font_size_override("font_size", 14)
	b_prev.add_theme_color_override("font_color", OLD_NAV_INK)
	b_prev.add_theme_stylebox_override("normal", UITheme.style_box(OLD_NAV_BG, OLD_NAV_BORDER, 6, 2, 0, 4, 2))
	b_prev.add_theme_stylebox_override("hover", UITheme.style_box(Color(0.965, 0.851, 0.784, 1.0), OLD_NAV_INK, 6, 2, 0, 4, 2))
	b_prev.add_theme_stylebox_override("pressed", UITheme.style_box(Color(0.894, 0.733, 0.655, 1.0), OLD_NAV_INK, 6, 2, 0, 4, 2))
	b_prev.pressed.connect(func():
		AudioManager.play_sfx("click", 0.04, 0.55)
		var total_pages := maxi(1, int(ceil(float(OutfitCatalog.get_items(_current_cat).size()) / float(ITEMS_PER_PAGE))))
		if total_pages > 1:
			_page_idx = (_page_idx - 1 + total_pages) % total_pages
			_populate_grid()
	)
	_page_lbl = Label.new()
	_page_lbl.text = "1 / 1"
	_page_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_page_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_page_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_page_lbl.add_theme_font_size_override("font_size", 14)
	_page_lbl.add_theme_color_override("font_color", OLD_NAV_INK)
	var b_next := Button.new()
	b_next.text = ">"
	b_next.custom_minimum_size = Vector2(36, 26)
	b_next.focus_mode = Control.FOCUS_NONE
	b_next.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b_next.add_theme_font_size_override("font_size", 14)
	b_next.add_theme_color_override("font_color", OLD_NAV_INK)
	b_next.add_theme_stylebox_override("normal", UITheme.style_box(OLD_NAV_BG, OLD_NAV_BORDER, 6, 2, 0, 4, 2))
	b_next.add_theme_stylebox_override("hover", UITheme.style_box(Color(0.965, 0.851, 0.784, 1.0), OLD_NAV_INK, 6, 2, 0, 4, 2))
	b_next.add_theme_stylebox_override("pressed", UITheme.style_box(Color(0.894, 0.733, 0.655, 1.0), OLD_NAV_INK, 6, 2, 0, 4, 2))
	b_next.pressed.connect(func():
		AudioManager.play_sfx("click", 0.04, 0.55)
		var total_pages := maxi(1, int(ceil(float(OutfitCatalog.get_items(_current_cat).size()) / float(ITEMS_PER_PAGE))))
		if total_pages > 1:
			_page_idx = (_page_idx + 1) % total_pages
			_populate_grid()
	)
	_page_bar.add_child(b_prev); _page_bar.add_child(_page_lbl); _page_bar.add_child(b_next)
	wardrobe_ui.add_child(_page_bar)

	# Wearing chips neatly underneath the Level pill on the top-left
	_wearing_bar = HBoxContainer.new()
	_wearing_bar.position = Vector2(20, 62)
	_wearing_bar.z_index = 15
	_wearing_bar.add_theme_constant_override("separation", 6)
	add_child(_wearing_bar)

	# Bottom Reaction Textbox (shortened vertically so Undo/Acak/Lepas/Tips sit neatly underneath!)
	var rbox := UITheme.make_wood_panel(0.92, 18)
	rbox.position = Vector2(20, 582)
	rbox.size = Vector2(1044, 82)
	rbox.z_index = 15
	add_child(rbox)

	var rvb := VBoxContainer.new()
	rvb.add_theme_constant_override("separation", 2)
	rbox.add_child(rvb)

	var a_name := UITheme.make_label("Alya", 16, UITheme.COL_GOLD_BRIGHT)
	rvb.add_child(a_name)

	_reaction_lbl = UITheme.make_label(
		GameState.t(
			"Pilih pakaian dari lemari di kanan! Aku butuh gaya: %s.",
			"Pick clothes from the wardrobe on the right! I'm going for: %s."
		) % GameState.get_level_theme(GameState.current_level_idx),
		17, UITheme.COL_CREAM
	)
	_reaction_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_reaction_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rvb.add_child(_reaction_lbl)

	# Utility buttons in one neat horizontal row directly UNDER the textbox
	var util := HBoxContainer.new()
	util.position = Vector2(20, 672)
	util.size = Vector2(1044, 34)
	util.z_index = 15
	util.add_theme_constant_override("separation", 10)
	add_child(util)

	var b_undo := UITheme.make_wood_button(GameState.t("↩ Undo", "↩ Undo"), 13, Vector2(110, 34))
	b_undo.pressed.connect(_on_undo)
	var b_rand := UITheme.make_wood_button(GameState.t("🎲 Acak", "🎲 Random"), 13, Vector2(116, 34))
	b_rand.pressed.connect(_on_randomize)
	var b_clr := UITheme.make_wood_button(GameState.t("✕ Lepas", "✕ Clear"), 13, Vector2(112, 34))
	b_clr.pressed.connect(_on_clear_all)
	var b_hint := UITheme.make_wood_button(GameState.t("💡 Tips", "💡 Hint"), 13, Vector2(106, 34))
	b_hint.pressed.connect(_toggle_hint)
	util.add_child(b_undo); util.add_child(b_rand); util.add_child(b_clr); util.add_child(b_hint)

	# Finish & Score aligned on the bottom-right next to the utility row, cleanly left of Alya's portrait
	_finish_btn = UITheme.make_gold_button(GameState.t("★ SELESAI & NILAI", "★ FINISH & SCORE"), 16, Vector2(250, 42))
	_finish_btn.position = Vector2(510, 530)
	_finish_btn.z_index = 15
	_finish_btn.pressed.connect(_on_submit)
	add_child(_finish_btn)

	_portrait = TextureRect.new()
	_portrait.position = PORTRAIT_POS
	_portrait.size = PORTRAIT_SIZE
	_portrait.z_index = 16
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.pivot_offset = Vector2(PORTRAIT_SIZE.x * 0.5, PORTRAIT_SIZE.y * 0.9)
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait.texture = OutfitCatalog.get_alya_portrait("default")
	add_child(_portrait)

	# Expression icon tucked right next to Alya's hair/head with clear gap from pagination bar
	_emote_badge = TextureRect.new()
	_emote_badge.position = Vector2(1096, 558)
	_emote_badge.size = Vector2(30, 30)
	_emote_badge.z_index = 17
	_emote_badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_emote_badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_emote_badge.visible = false
	_emote_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_emote_badge)

	_hint_popup = UITheme.make_cream_panel(16)
	_hint_popup.position = Vector2(22, 102)
	_hint_popup.z_index = 18
	_hint_popup.custom_minimum_size = Vector2(360, 0)
	_hint_popup.visible = false
	var hl := UITheme.make_label(GameState.get_level_hint(GameState.current_level_idx), 14, UITheme.COL_TEXT_DARK)
	hl.add_theme_color_override("font_shadow_color", Color(0,0,0,0))
	hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint_popup.add_child(hl)
	add_child(_hint_popup)

	_flash_rect = ColorRect.new()
	_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash_rect.z_index = 30
	_flash_rect.color = Color(1, 0.98, 0.92, 0.0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash_rect)

	var ps := load("res://scenes/pause_overlay.tscn") as PackedScene
	if ps:
		_pause = ps.instantiate()
		_pause.resumed.connect(_sync_music_icon)
		add_child(_pause)

func _sync_music_icon() -> void:
	if _btn_music:
		var ic := OutfitCatalog.load_texture_safe("res://assets/ui_v2/music_off.png" if GameState.music_muted else "res://assets/ui_v2/music_on.png")
		if ic: _btn_music.icon = ic

func _refresh_all() -> void:
	_refresh_tabs()
	_populate_grid()
	_chibi.apply_outfit(_equipped)
	_update_style_meter()
	_refresh_wearing_chips()

func _refresh_tabs() -> void:
	for cat in OutfitCatalog.CATEGORIES:
		var tb: TextureButton = _tab_btns[cat]
		var active: bool = (cat == _current_cat)
		tb.modulate = Color(1.0, 1.0, 1.0, 1.0) if active else Color(0.86, 0.80, 0.76, 0.85)
		if _tab_frames.has(cat):
			_tab_frames[cat].visible = active

func _populate_grid() -> void:
	for ch in _grid.get_children():
		ch.queue_free()

	var all_items := OutfitCatalog.get_items(_current_cat)
	var total_pages := maxi(1, int(ceil(float(all_items.size()) / float(ITEMS_PER_PAGE))))
	_page_idx = clampi(_page_idx, 0, total_pages - 1)
	_page_bar.visible = (all_items.size() > ITEMS_PER_PAGE)
	_page_lbl.text = "%d / %d" % [_page_idx + 1, total_pages]

	var start := _page_idx * ITEMS_PER_PAGE
	for slot_i in range(OLD_SLOT_RECTS.size()):
		var item_i := start + slot_i
		if item_i >= all_items.size():
			break
		var rect: Rect2 = OLD_SLOT_RECTS[slot_i]
		var item: Dictionary = all_items[item_i]
		var is_eq := _is_item_equipped(item)

		if is_eq:
			var frame := Panel.new()
			frame.position = rect.position - Vector2(6, 6)
			frame.size = rect.size + Vector2(12, 12)
			frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
			frame.add_theme_stylebox_override("panel", UITheme.style_box(OLD_SLOT_SELECTED_BG, OLD_SLOT_SELECTED_BORDER, 8, 3, 0, 0, 0))
			_grid.add_child(frame)

		var btn := TextureButton.new()
		btn.position = rect.position
		btn.size = rect.size
		btn.ignore_texture_size = true
		btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		btn.texture_normal = OutfitCatalog.get_cropped_thumbnail(str(item["path"]))
		btn.tooltip_text = OutfitCatalog.get_item_display_name(item)
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.pivot_offset = rect.size * 0.5
		btn.mouse_entered.connect(func():
			AudioManager.play_sfx("hover", 0.05, 0.35)
			create_tween().tween_property(btn, "scale", Vector2(1.08, 1.08), 0.10).set_trans(Tween.TRANS_BACK)
		)
		btn.mouse_exited.connect(func():
			create_tween().tween_property(btn, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_SINE)
		)
		var it_ref := item
		btn.pressed.connect(func(): _toggle_equip(it_ref))
		_grid.add_child(btn)

		if GameState.selected_hints_enabled:
			var mood := OutfitCatalog.evaluate_item_mood(item, _lvl)
			var dot := ColorRect.new()
			dot.size = Vector2(9, 9)
			dot.position = rect.position + Vector2(2, 2)
			dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			dot.color = Color(0.24, 0.78, 0.42, 0.95) if mood == "love" else (Color(0.92, 0.72, 0.24, 0.85) if mood == "neutral" else Color(0.86, 0.36, 0.36, 0.85))
			_grid.add_child(dot)

		if is_eq:
			var ck := TextureRect.new()
			ck.texture = OutfitCatalog.load_texture_safe("res://assets/ui_v2/check_badge.png")
			ck.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ck.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ck.custom_minimum_size = Vector2(22, 22)
			ck.size = Vector2(22, 22)
			ck.position = rect.position + Vector2(rect.size.x - 20, 2)
			ck.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_grid.add_child(ck)

func _is_item_equipped(item: Dictionary) -> bool:
	var cat: String = item["category"]
	if cat == "Accessories":
		var slot_key: String = item["slot"]
		var cur = _equipped["Accessories"].get(slot_key, null)
		return cur != null and cur["id"] == item["id"]
	else:
		var cur = _equipped.get(cat, null)
		return cur != null and cur["id"] == item["id"]

func _push_undo() -> void:
	_undo_stack.append(_equipped.duplicate(true))
	if _undo_stack.size() > 25:
		_undo_stack.pop_front()

func _toggle_equip(item: Dictionary) -> void:
	_push_undo()
	var cat: String = item["category"]
	var equipping := true
	if cat == "Accessories":
		var slot_key: String = item["slot"]
		if _is_item_equipped(item):
			_equipped["Accessories"].erase(slot_key)
			equipping = false
		else:
			_equipped["Accessories"][slot_key] = item
	else:
		if _is_item_equipped(item):
			_equipped[cat] = null
			equipping = false
		else:
			_equipped[cat] = item

	_chibi.apply_outfit(_equipped)
	_chibi.pop_bounce()
	_populate_grid()
	_update_style_meter()
	_refresh_wearing_chips()

	if equipping:
		AudioManager.play_sfx("equip", 0.06, 0.72)
		_trigger_live_reaction(item)
	else:
		AudioManager.play_sfx("unequip", 0.05, 0.65)
		_reaction_lbl.text = GameState.t("Oke, aku lepas %s dulu ya.", "Okay, taking off %s for now.") % OutfitCatalog.get_item_display_name(item)

func _trigger_live_reaction(item: Dictionary) -> void:
	var mood := OutfitCatalog.evaluate_item_mood(item, _lvl)
	var nm := OutfitCatalog.get_item_display_name(item)
	var occ := GameState.get_level_title(GameState.current_level_idx)
	var th := GameState.get_level_theme(GameState.current_level_idx)

	if _portrait_tween and _portrait_tween.is_valid():
		_portrait_tween.kill()
	_portrait.position = PORTRAIT_POS
	_portrait.scale = Vector2.ONE

	if mood == "love":
		AudioManager.play_sfx("like", 0.03, 0.60)
		_portrait.texture = OutfitCatalog.get_alya_portrait("love")
		_portrait.modulate = Color(1.04, 1.0, 1.02, 1.0)
		_emote_badge.texture = OutfitCatalog.load_texture_safe("res://assets/ui_v2/heart_pink.png")
		_emote_badge.visible = true
		var lines_id := [
			"Wah, aku suka banget sama %s! Pas banget buat %s!",
			"Aaa %s ini cantik banget! Makin pede deh buat %s!"
		]
		var lines_en := [
			"Ooh, I LOVE %s! It's so perfect for %s!",
			"Ahhh %s is gorgeous! I feel so confident for %s!"
		]
		var pool := lines_id if GameState.language == "id" else lines_en
		_reaction_lbl.text = pool[randi() % pool.size()] % [nm, occ]
		UITheme.add_confetti_burst(self, OutfitCatalog.CHARACTER_CENTER + Vector2(0, -40), 14)
		_portrait_tween = create_tween()
		_portrait_tween.tween_property(_portrait, "scale", Vector2(1.03, 1.03), 0.10).set_trans(Tween.TRANS_SINE)
		_portrait_tween.tween_property(_portrait, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_SINE)
	elif mood == "dislike":
		AudioManager.play_sfx("dislike", 0.05, 0.60)
		_portrait.texture = OutfitCatalog.get_alya_portrait("dislike")
		_portrait.modulate = Color(0.94, 0.92, 0.98, 1.0)
		_emote_badge.texture = OutfitCatalog.load_texture_safe("res://assets/ui_v2/sweatdrop.png")
		_emote_badge.visible = true
		_reaction_lbl.text = GameState.t(
			"Hmm... kayaknya %s kurang cocok deh buat tema %s.",
			"Hmm... I'm not sure %s really fits the %s theme."
		) % [nm, th]
		_portrait_tween = create_tween()
		_portrait_tween.tween_property(_portrait, "position:y", PORTRAIT_POS.y + 4.0, 0.08).set_trans(Tween.TRANS_SINE)
		_portrait_tween.tween_property(_portrait, "position:y", PORTRAIT_POS.y, 0.12).set_trans(Tween.TRANS_SINE)
	else:
		AudioManager.play_sfx("neutral", 0.04, 0.45)
		_portrait.texture = OutfitCatalog.get_alya_portrait("default")
		_portrait.modulate = Color.WHITE
		_emote_badge.texture = OutfitCatalog.load_texture_safe("res://assets/ui_v2/sparkle.png")
		_emote_badge.visible = true
		_reaction_lbl.text = GameState.t(
			"Lumayan juga %s! Yuk coba padukan dengan item lainnya.",
			"%s looks nice! Let's see how it pairs with other pieces."
		) % nm

func _update_style_meter() -> void:
	var eval := OutfitCatalog.score_outfit(_equipped, _lvl, _time_left)
	var sc: int = int(eval["score"])
	create_tween().tween_property(_style_bar, "value", float(sc), 0.25).set_trans(Tween.TRANS_SINE)
	_style_val_lbl.text = "%d%%" % sc
	var col := Color(0.32, 0.86, 0.50, 1.0) if sc >= 74 else (UITheme.COL_GOLD if sc >= 50 else Color(0.92, 0.50, 0.42, 1.0))
	_style_bar.add_theme_stylebox_override("fill", UITheme.style_box(col, UITheme.COL_CREAM, 9, 1, 0, 0, 0))

func _refresh_wearing_chips() -> void:
	for ch in _wearing_bar.get_children():
		ch.queue_free()
	var count := 0
	var max_chips := 4
	for cat in ["Top", "Bottom", "Outer"]:
		if _equipped[cat] != null and count < max_chips:
			_add_chip(_equipped[cat])
			count += 1
	for sk in _equipped["Accessories"].keys():
		if count >= max_chips: break
		_add_chip(_equipped["Accessories"][sk])
		count += 1

func _add_chip(it: Dictionary) -> void:
	var b := Button.new()
	b.text = "%s ×" % OutfitCatalog.get_item_display_name(it).left(12)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 11)
	b.add_theme_stylebox_override("normal", UITheme.style_box(Color(0.24, 0.13, 0.08, 0.88), UITheme.COL_GOLD, 12, 1, 2, 8, 3))
	b.add_theme_color_override("font_color", UITheme.COL_CREAM)
	b.pressed.connect(func(): _toggle_equip(it))
	_wearing_bar.add_child(b)

func _on_undo() -> void:
	if _undo_stack.is_empty():
		return
	_equipped = _undo_stack.pop_back()
	AudioManager.play_sfx("unequip", 0.03, 0.5)
	_refresh_all()

func _on_clear_all() -> void:
	_push_undo()
	_equipped = {"Top": null, "Bottom": null, "Outer": null, "Accessories": {}}
	AudioManager.play_sfx("unequip", 0.03, 0.65)
	_refresh_all()

func _on_randomize() -> void:
	_push_undo()
	for cat in ["Top", "Bottom", "Outer"]:
		var list := OutfitCatalog.get_items(cat)
		_equipped[cat] = list[randi() % list.size()] if not list.is_empty() else null
	_equipped["Accessories"] = {}
	var accs := OutfitCatalog.get_items("Accessories")
	var picks := mini(4, accs.size())
	var shuffled := accs.duplicate()
	shuffled.shuffle()
	for i in range(picks):
		var a: Dictionary = shuffled[i]
		_equipped["Accessories"][a["slot"]] = a
	AudioManager.play_sfx("like", 0.06, 0.55)
	UITheme.add_confetti_burst(self, OutfitCatalog.CHARACTER_CENTER, 20)
	_refresh_all()
	_reaction_lbl.text = GameState.t("Surprise mix! Bagaimana menurutmu?", "Surprise mix! What do you think?")

func _toggle_hint() -> void:
	_hint_popup.visible = not _hint_popup.visible

func _on_submit() -> void:
	if _submitted:
		return
	_submitted = true
	_timer_active = false
	AudioManager.play_sfx("shutter", 0.02, 0.85)
	var tw := create_tween()
	tw.tween_property(_flash_rect, "color:a", 0.92, 0.08)
	tw.tween_property(_flash_rect, "color:a", 0.0, 0.35)
	await tw.finished

	var result := OutfitCatalog.score_outfit(_equipped, _lvl, _time_left)
	GameState.record_level_result(GameState.current_level_idx, _equipped, result)
	SceneTransition.go_to("res://scenes/result_page.tscn", false)

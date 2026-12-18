extends CanvasLayer

var _rect: ColorRect
var _busy: bool = false

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rect = ColorRect.new()
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.color = Color(0.24, 0.12, 0.08, 0.0)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rect)

func go_to(scene_path: String, with_whoosh: bool = true) -> void:
	if _busy:
		return
	_busy = true
	get_tree().paused = false
	_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	if with_whoosh:
		AudioManager.play_sfx("whoosh", 0.03, 0.65)
	var tw := create_tween()
	tw.tween_property(_rect, "color:a", 1.0, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tw.finished
	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame
	var tw2 := create_tween()
	tw2.tween_property(_rect, "color:a", 0.0, 0.34).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await tw2.finished
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false

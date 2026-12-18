class_name ChibiPreview
extends Node2D

var _base_sprite: Sprite2D
var _layers: Node2D
var _base_scale: Vector2 = Vector2.ONE
var _bounce_tween: Tween

func _ready() -> void:
	_base_scale = scale
	_layers = Node2D.new()
	add_child(_layers)
	_base_sprite = Sprite2D.new()
	_base_sprite.z_index = 1
	var base_tex := OutfitCatalog.load_texture_safe(OutfitCatalog.BASE_CHAR_PATH)
	if base_tex != null:
		_base_sprite.texture = base_tex
	add_child(_base_sprite)

func set_display_scale(s: Vector2) -> void:
	scale = s
	_base_scale = s

func apply_outfit(equipped: Dictionary) -> void:
	if _layers == null:
		return
	for ch in _layers.get_children():
		ch.queue_free()

	var acc_dict: Dictionary = equipped.get("Accessories", {})
	for slot_key in acc_dict.keys():
		var item = acc_dict[slot_key]
		if item == null:
			continue
		var slot_cfg: Dictionary = OutfitCatalog.ACCESSORY_SLOTS.get(slot_key, {})
		_spawn_layer(item, slot_cfg, int(slot_cfg.get("z_index", 6)))

	if equipped.get("Bottom", null) != null:
		_spawn_layer(equipped["Bottom"], {}, 2)
	if equipped.get("Top", null) != null:
		_spawn_layer(equipped["Top"], {}, 3)
	if equipped.get("Outer", null) != null:
		_spawn_layer(equipped["Outer"], {}, 5)

func _spawn_layer(item: Dictionary, slot_cfg: Dictionary, z_idx: int) -> void:
	var tex := OutfitCatalog.load_texture_safe(str(item.get("path", "")))
	if tex == null:
		return
	var spr := Sprite2D.new()
	spr.texture = tex
	spr.z_index = z_idx
	var tex_size := tex.get_size()
	var is_full_canvas := (absf(tex_size.x - OutfitCatalog.FULL_CANVAS_SIZE.x) <= 8.0 and absf(tex_size.y - OutfitCatalog.FULL_CANVAS_SIZE.y) <= 8.0)
	var file_name: String = str(item.get("file_name", ""))

	if is_full_canvas:
		spr.position = Vector2.ZERO
		spr.scale = Vector2.ONE
	elif OutfitCatalog.ITEM_LOCAL_OVERRIDES.has(file_name):
		var ov: Dictionary = OutfitCatalog.ITEM_LOCAL_OVERRIDES[file_name]
		spr.position = ov.get("local_pos", Vector2.ZERO)
		spr.scale = ov.get("local_scale", Vector2.ONE)
	elif not slot_cfg.is_empty():
		spr.position = slot_cfg.get("local_pos", Vector2.ZERO)
		spr.scale = slot_cfg.get("local_scale", Vector2.ONE)
	else:
		spr.position = Vector2.ZERO
		spr.scale = Vector2.ONE
	_layers.add_child(spr)

func pop_bounce() -> void:
	if _bounce_tween and _bounce_tween.is_valid():
		_bounce_tween.kill()
		scale = _base_scale
	_bounce_tween = create_tween()
	_bounce_tween.tween_property(self, "scale", _base_scale * Vector2(1.045, 0.96), 0.08)
	_bounce_tween.tween_property(self, "scale", _base_scale * Vector2(0.985, 1.03), 0.10).set_trans(Tween.TRANS_BACK)
	_bounce_tween.tween_property(self, "scale", _base_scale, 0.10).set_trans(Tween.TRANS_SINE)

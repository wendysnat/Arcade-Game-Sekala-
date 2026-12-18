class_name ChibiPreview
extends Node2D

var _base_sprite: Sprite2D
var _layers: Node2D

func _ready() -> void:
	_layers = Node2D.new()
	add_child(_layers)
	_base_sprite = Sprite2D.new()
	_base_sprite.z_index = 1
	var base_tex := OutfitCatalog.load_texture_safe(OutfitCatalog.BASE_CHAR_PATH)
	if base_tex != null:
		_base_sprite.texture = base_tex
	add_child(_base_sprite)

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

	if is_full_canvas or slot_cfg.is_empty():
		spr.position = Vector2.ZERO
		spr.scale = Vector2.ONE
	else:
		var global_anchor: Vector2 = slot_cfg.get("position", OutfitCatalog.CHARACTER_CENTER)
		var local_pos := (global_anchor - OutfitCatalog.CHARACTER_CENTER) / OutfitCatalog.CHARACTER_SCALE
		var target_scale: Vector2 = slot_cfg.get("scale", OutfitCatalog.CHARACTER_SCALE)
		spr.position = local_pos
		spr.scale = target_scale / OutfitCatalog.CHARACTER_SCALE
	_layers.add_child(spr)

func pop_bounce() -> void:
	var orig := scale
	var tw := create_tween()
	tw.tween_property(self, "scale", orig * Vector2(1.045, 0.96), 0.08)
	tw.tween_property(self, "scale", orig * Vector2(0.985, 1.03), 0.10).set_trans(Tween.TRANS_BACK)
	tw.tween_property(self, "scale", orig, 0.10).set_trans(Tween.TRANS_SINE)

extends Node

const BASE_CHAR_PATH := "res://assets/characters/Alya/Base chibi Alya.png"
const FULL_CANVAS_SIZE := Vector2(1536, 2048)
const CHARACTER_CENTER := Vector2(408, 336)
const CHARACTER_SCALE := Vector2(0.195, 0.195)
const CHIBI_VISUAL_OFFSET := Vector2(86, 0)

# Exact portrait crop (3:4) on Alya default.png matching alya_happy.png & alya_dislike.png (540x720)
const ALYA_DEFAULT_PORTRAIT_RECT := Rect2(500, 310, 510, 680)

const CATEGORIES := ["Top", "Bottom", "Outer", "Accessories"]

# Layer order: Base(1) < Shoes(2) < Bottom(3) < Top(4) < Belt/Obi(5) < Outer(6) < Earring(8) < Ribbon(10)
const ACCESSORY_SLOTS := {
	"shoes":   {"local_pos": Vector2(0, 0), "local_scale": Vector2(1.0, 1.0), "local_rot_deg": 0.0, "z_index": 2,  "under_clothes": true},
	"belt":    {"local_pos": Vector2(0, 0), "local_scale": Vector2(1.0, 1.0), "local_rot_deg": 0.0, "z_index": 5,  "under_clothes": false},
	"earring": {"local_pos": Vector2(0, 0), "local_scale": Vector2(1.0, 1.0), "local_rot_deg": 0.0, "z_index": 8,  "under_clothes": false},
	"ribbon":  {"local_pos": Vector2(0, 0), "local_scale": Vector2(1.0, 1.0), "local_rot_deg": 0.0, "z_index": 10, "under_clothes": false},
}

# Subtle alignment offsets for the 19 full-canvas (1536x2048) hand-drawn pieces from SEKALA BOUTIQUE
const ITEM_LOCAL_OVERRIDES := {
	"shoes_white.png":         {"local_pos": Vector2(-4.0, -12.0), "local_scale": Vector2(0.997, 0.997), "local_rot_deg": 0.0},
	"shoes_purple.png":        {"local_pos": Vector2(0.0, -10.0),  "local_scale": Vector2(1.0, 1.0),     "local_rot_deg": 0.0},
	"shoes_boots_black.png":   {"local_pos": Vector2(0.0, -8.0),   "local_scale": Vector2(1.0, 1.0),     "local_rot_deg": 0.0},
	"shoes_boots_blue.png":    {"local_pos": Vector2(0.0, -8.0),   "local_scale": Vector2(1.0, 1.0),     "local_rot_deg": 0.0},
	"bottom_skirt_pastel.png": {"local_pos": Vector2(4.0, 20.0),   "local_scale": Vector2(0.992, 0.992), "local_rot_deg": 0.0},
	"top_kebaya_magenta.png":  {"local_pos": Vector2(-4.0, -8.0),  "local_scale": Vector2(0.96, 0.94),   "local_rot_deg": 0.0},
	"outer_lace_cream.png":    {"local_pos": Vector2(-14.0, 4.0),  "local_scale": Vector2(1.0, 1.0),     "local_rot_deg": 0.0},
}

const KNOWN_MANIFEST := {
	"Top": [
		"top_camisole_pink.png",
		"top_kebaya_magenta.png",
		"top_beskap_olive.png",
		"top_batik_violet.png",
		"top_tanktop_black.png"
	],
	"Bottom": [
		"bottom_skirt_pastel.png",
		"bottom_skirt_green.png",
		"bottom_skirt_blue.png",
		"bottom_skirt_batik.png",
		"bottom_shorts_black.png"
	],
	"Outer": [
		"outer_lace_cream.png",
		"outer_overskirt_violet.png"
	],
	"Accessories": [
		"shoes_white.png",
		"shoes_purple.png",
		"shoes_boots_black.png",
		"shoes_boots_blue.png",
		"ribbon_bow_pink.png",
		"earring_gold_drop.png",
		"belt_obi_pastel.png"
	]
}

const ITEM_META := {
	# Tops
	"top_camisole_pink.png":    {"name_id": "Camisole Pink Pastel", "name_en": "Pastel Pink Camisole", "tags": ["pastel", "feminine", "soft", "cute", "romantic", "casual", "simple"], "hue_family": "pastel_pink"},
	"top_kebaya_magenta.png":   {"name_id": "Kebaya Floral Magenta", "name_en": "Magenta Floral Kebaya", "tags": ["indiepop", "bold", "playful", "contrast", "concert", "nusantara", "traditional", "avantgarde"], "hue_family": "vivid_magenta"},
	"top_beskap_olive.png":     {"name_id": "Beskap Olive Nusantara", "name_en": "Olive Nusantara Beskap", "tags": ["avantgarde", "nusantara", "dramatic", "traditional", "formal", "bold"], "hue_family": "olive_gold"},
	"top_batik_violet.png":     {"name_id": "Vest Batik Ungu", "name_en": "Violet Avant-Garde Batik Vest", "tags": ["avantgarde", "dramatic", "nusantara", "traditional", "layered", "bold", "contrast"], "hue_family": "royal_violet"},
	"top_tanktop_black.png":    {"name_id": "Tanktop Hitam Edgy", "name_en": "Edgy Black Tanktop", "tags": ["indiepop", "bold", "edgy", "concert", "dark", "casual", "simple"], "hue_family": "charcoal_dark"},
	# Bottoms
	"bottom_skirt_pastel.png":  {"name_id": "Rok Layer Pastel", "name_en": "Pastel Layered Skirt", "tags": ["pastel", "feminine", "soft", "cute", "romantic", "casual", "layered"], "hue_family": "pastel_pink"},
	"bottom_skirt_green.png":   {"name_id": "Rok Mini Hijau Soft", "name_en": "Soft Sage Mini Skirt", "tags": ["pastel", "feminine", "soft", "cute", "casual", "playful"], "hue_family": "pastel_green"},
	"bottom_skirt_blue.png":    {"name_id": "Rok Biru Floral Bold", "name_en": "Bold Blue Floral Skirt", "tags": ["indiepop", "bold", "playful", "contrast", "concert", "nusantara"], "hue_family": "deep_blue"},
	"bottom_skirt_batik.png":   {"name_id": "Rok Kain Batik", "name_en": "Nusantara Batik Skirt", "tags": ["avantgarde", "nusantara", "traditional", "dramatic", "formal"], "hue_family": "olive_gold"},
	"bottom_shorts_black.png":  {"name_id": "Celana Hitam Indie", "name_en": "Indie Black Culottes", "tags": ["indiepop", "bold", "edgy", "concert", "dark", "casual"], "hue_family": "charcoal_dark"},
	# Outers / Layering
	"outer_lace_cream.png":     {"name_id": "Outer Puff Cream", "name_en": "Cream Puff-Sleeve Outer", "tags": ["pastel", "feminine", "soft", "romantic", "layered", "nusantara", "avantgarde"], "hue_family": "cream_white"},
	"outer_overskirt_violet.png":{"name_id": "Overskirt Ungu Layer", "name_en": "Avant-Garde Purple Overskirt", "tags": ["avantgarde", "dramatic", "layered", "bold", "contrast", "indiepop"], "hue_family": "royal_violet"},
	# Accessories
	"shoes_white.png":          {"name_id": "Sepatu Putih Santai", "name_en": "Soft White Shoes", "tags": ["pastel", "feminine", "soft", "casual", "cute"], "hue_family": "cream_white"},
	"shoes_purple.png":         {"name_id": "Sepatu Ungu Elegan", "name_en": "Dramatic Purple Shoes", "tags": ["avantgarde", "dramatic", "bold", "contrast", "feminine"], "hue_family": "royal_violet"},
	"shoes_boots_black.png":    {"name_id": "Boots Hitam Edgy", "name_en": "Edgy Black Boots", "tags": ["indiepop", "bold", "edgy", "concert", "dark", "boots", "avantgarde"], "hue_family": "charcoal_dark"},
	"shoes_boots_blue.png":     {"name_id": "Boots Biru Statement", "name_en": "Statement Blue Boots", "tags": ["indiepop", "bold", "playful", "concert", "contrast", "boots"], "hue_family": "deep_blue"},
	"ribbon_bow_pink.png":      {"name_id": "Pita Pink Manis", "name_en": "Sweet Pink Ribbon Bow", "tags": ["pastel", "feminine", "soft", "cute", "romantic"], "hue_family": "pastel_pink"},
	"earring_gold_drop.png":    {"name_id": "Anting Tetes Emas", "name_en": "Gold Drop Earrings", "tags": ["pastel", "feminine", "indiepop", "avantgarde", "dramatic", "nusantara", "bold"], "hue_family": "vivid_gold"},
	"belt_obi_pastel.png":      {"name_id": "Obi Pita Nusantara", "name_en": "Nusantara Pastel Obi Sash", "tags": ["pastel", "feminine", "soft", "romantic", "nusantara", "layered", "avantgarde"], "hue_family": "pastel_blue"}
}

var _items_by_cat: Dictionary = {}
var _thumb_cache: Dictionary = {}
var _tex_cache: Dictionary = {}
var _cropped_char_cache: Dictionary = {}
var _alya_portrait_cache: Dictionary = {}

func _ready() -> void:
	scan_all_categories()

func scan_all_categories() -> void:
	_items_by_cat.clear()
	for cat in CATEGORIES:
		var folder := "res://assets/outfits/%s" % cat
		var found_files: Array[String] = []
		var seen := {}

		for m_fn in KNOWN_MANIFEST.get(cat, []):
			var full_p := "%s/%s" % [folder, m_fn]
			if ResourceLoader.exists(full_p) and not seen.has(m_fn):
				seen[m_fn] = true
				found_files.append(m_fn)

		var dir := DirAccess.open(folder)
		if dir != null:
			dir.list_dir_begin()
			var fn := dir.get_next()
			while fn != "":
				if not dir.current_is_dir() and not fn.begins_with("."):
					var clean_fn := fn
					if clean_fn.ends_with(".import"):
						clean_fn = clean_fn.trim_suffix(".import")
					elif clean_fn.ends_with(".remap"):
						clean_fn = clean_fn.trim_suffix(".remap")
					var ext := clean_fn.get_extension().to_lower()
					if ext in ["png", "webp", "jpg", "jpeg"] and not seen.has(clean_fn):
						seen[clean_fn] = true
						found_files.append(clean_fn)
				fn = dir.get_next()
			dir.list_dir_end()

		var list: Array[Dictionary] = []
		for f_name in found_files:
			var item := _build_item_entry(cat, f_name, "%s/%s" % [folder, f_name])
			if item.is_empty():
				continue
			list.append(item)
		_items_by_cat[cat] = list

func _build_item_entry(cat: String, file_name: String, res_path: String) -> Dictionary:
	var acc_slot := ""
	if cat == "Accessories":
		var base := file_name.get_basename()
		var us_idx := base.find("_")
		if us_idx <= 0 or us_idx >= base.length() - 1:
			return {}
		acc_slot = base.substr(0, us_idx).to_lower()
		if not ACCESSORY_SLOTS.has(acc_slot):
			return {}

	var meta: Dictionary = ITEM_META.get(file_name, {})
	var tags: Array = meta.get("tags", ["casual", "soft"]).duplicate()
	var hue_fam: String = str(meta.get("hue_family", "cream_white"))
	var name_id: String = str(meta.get("name_id", file_name.get_basename().replace("_", " ").capitalize()))
	var name_en: String = str(meta.get("name_en", name_id))

	return {
		"id": "%s::%s" % [cat, file_name],
		"category": cat,
		"slot": acc_slot if cat == "Accessories" else cat.to_lower(),
		"file_name": file_name,
		"path": res_path,
		"name_id": name_id,
		"name_en": name_en,
		"tags": tags,
		"hue_family": hue_fam
	}

func get_items(cat: String) -> Array:
	return _items_by_cat.get(cat, [])

func get_item_display_name(item: Dictionary) -> String:
	return str(item.get("name_id" if GameState.language == "id" else "name_en", item.get("file_name", "")))

func load_texture_safe(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path]
	if ResourceLoader.exists(path):
		var tex := load(path) as Texture2D
		if tex != null:
			_tex_cache[path] = tex
			return tex
	return null

func get_cropped_character(path: String) -> Texture2D:
	if _cropped_char_cache.has(path):
		return _cropped_char_cache[path]
	var tex := load_texture_safe(path)
	if tex == null:
		return null
	var img := tex.get_image()
	if img != null and img.get_width() > 0:
		if img.is_compressed():
			img.decompress()
		var used := img.get_used_rect()
		if used.size.x > 16 and used.size.y > 16:
			var pad := 4
			var x0 := maxi(0, used.position.x - pad)
			var y0 := maxi(0, used.position.y - pad)
			var x1 := mini(img.get_width(), used.end.x + pad)
			var y1 := mini(img.get_height(), used.end.y + pad)
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(x0, y0, x1 - x0, y1 - y0)
			_cropped_char_cache[path] = at
			return at
	_cropped_char_cache[path] = tex
	return tex

func get_alya_portrait(mood: String = "default") -> Texture2D:
	if _alya_portrait_cache.has(mood):
		return _alya_portrait_cache[mood]
	var tex: Texture2D = null
	if mood == "love" or mood == "happy":
		tex = load_texture_safe("res://assets/characters/Alya/alya_happy.png")
	elif mood == "dislike":
		tex = load_texture_safe("res://assets/characters/Alya/alya_dislike.png")
	if tex == null:
		var base := load_texture_safe("res://assets/characters/Alya/Alya default.png")
		if base != null:
			var at := AtlasTexture.new()
			at.atlas = base
			at.region = ALYA_DEFAULT_PORTRAIT_RECT
			tex = at
	if tex != null:
		_alya_portrait_cache[mood] = tex
	return tex

func get_cropped_thumbnail(path: String) -> Texture2D:
	if _thumb_cache.has(path):
		return _thumb_cache[path]
	var tex := load_texture_safe(path)
	if tex == null:
		return null
	var img := tex.get_image()
	if img != null and img.get_width() > 0:
		if img.is_compressed():
			img.decompress()
		var used := img.get_used_rect()
		if used.size.x > 4 and used.size.y > 4:
			var pad := 6
			var x0 := maxi(0, used.position.x - pad)
			var y0 := maxi(0, used.position.y - pad)
			var x1 := mini(img.get_width(), used.end.x + pad)
			var y1 := mini(img.get_height(), used.end.y + pad)
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(x0, y0, x1 - x0, y1 - y0)
			_thumb_cache[path] = at
			return at
	_thumb_cache[path] = tex
	return tex

func evaluate_item_mood(item: Dictionary, level_data: Dictionary) -> String:
	var req: Array = level_data.get("required_tags", [])
	var bon: Array = level_data.get("bonus_tags", [])
	var dis: Array = level_data.get("disliked_tags", [])
	var req_hits := 0
	var bon_hits := 0
	var dis_hits := 0
	for tg in item.get("tags", []):
		if tg in req: req_hits += 1
		if tg in bon: bon_hits += 1
		if tg in dis: dis_hits += 1
	if req_hits >= 1 and dis_hits == 0:
		return "love"
	if req_hits >= 2 and dis_hits <= 1:
		return "love"
	if dis_hits > req_hits:
		return "dislike"
	if bon_hits >= 1 and dis_hits == 0:
		return "love"
	return "neutral"

# Exact rubric scoring matching GAMEPLAY_GUIDE.pdf Page 3
func score_outfit(equipped: Dictionary, level_data: Dictionary, _time_left: float) -> Dictionary:
	var worn_items: Array[Dictionary] = []
	var has_top := equipped.get("Top", null) != null
	var has_bot := equipped.get("Bottom", null) != null
	var has_out := equipped.get("Outer", null) != null
	var acc_dict: Dictionary = equipped.get("Accessories", {})
	var acc_count := acc_dict.size()

	for cat in ["Top", "Bottom", "Outer"]:
		var it = equipped.get(cat, null)
		if it != null:
			worn_items.append(it)
	for slot_key in acc_dict.keys():
		var ait = acc_dict[slot_key]
		if ait != null:
			worn_items.append(ait)

	if worn_items.is_empty():
		return {
			"score": 0, "stars": 0, "rank": "C",
			"metrics": [], "penalty": 0, "badges": [],
			"summary_id": "Belum ada pakaian yang dipilih!", "summary_en": "No outfit selected yet!"
		}

	var mode: String = str(level_data.get("harmony_mode", "pastel"))
	var love_count := 0
	var dislike_count := 0
	var nusantara_count := 0
	var pastel_count := 0
	var bold_count := 0
	var dark_count := 0
	var formal_count := 0
	var layered_count := 0
	var hues: Dictionary = {}

	for it in worn_items:
		var mood := evaluate_item_mood(it, level_data)
		if mood == "love": love_count += 1
		elif mood == "dislike": dislike_count += 1
		var tags: Array = it.get("tags", [])
		if "nusantara" in tags or "traditional" in tags: nusantara_count += 1
		if "pastel" in tags or "soft" in tags: pastel_count += 1
		if "bold" in tags or "contrast" in tags or "indiepop" in tags: bold_count += 1
		if "dark" in tags: dark_count += 1
		if "formal" in tags: formal_count += 1
		if "layered" in tags or "dramatic" in tags: layered_count += 1
		hues[str(it.get("hue_family", "cream_white"))] = true

	var fit_ratio := clampf((float(love_count) + float(worn_items.size() - love_count - dislike_count) * 0.55) / float(worn_items.size()), 0.0, 1.0)
	var metrics: Array = []
	var raw_total := 0
	var penalty := 0

	if mode == "pastel":
		# Level 1: Style 40 + Color 25 + Occasion 25 + Accessories 10
		var style_pts := int(round(fit_ratio * 40.0))
		var color_pts := clampi(int(round(clampf(float(pastel_count) / maxf(2.0, float(worn_items.size())), 0.0, 1.0) * 25.0)), 0, 25)
		var occ_pts := (10 if has_top else 0) + (10 if has_bot else 0) + (5 if has_out or acc_count >= 1 else 0)
		var acc_pts := clampi(acc_count * 4 + (2 if has_out else 0), 0, 10)
		if dark_count > 0: penalty += 15
		if formal_count > 0: penalty += 15
		raw_total = style_pts + color_pts + occ_pts + acc_pts
		metrics = [
			[GameState.t("Style (Pastel Feminine)", "Style (Pastel Feminine)"), style_pts, 40],
			[GameState.t("Color (Warna Soft/Pastel)", "Color (Soft Pastel)"), color_pts, 25],
			[GameState.t("Occasion (Hangout Santai)", "Occasion (Hangout)"), occ_pts, 25],
			[GameState.t("Accessories", "Accessories"), acc_pts, 10],
		]
	elif mode == "indiepop":
		# Level 2: Style 30 + Color 20 + Occasion 25 + Accessories 15 + Nusantara 10
		var style_pts := int(round(fit_ratio * 30.0))
		var color_pts := clampi(int(round(clampf(float(bold_count) / maxf(2.0, float(worn_items.size())), 0.0, 1.0) * 16.0)) + (4 if hues.size() >= 2 else 0), 0, 20)
		var occ_pts := (10 if has_top else 0) + (10 if has_bot else 0) + (5 if acc_dict.has("shoes") else 0)
		var acc_pts := clampi(acc_count * 6 + (3 if has_out else 0), 0, 15)
		var nus_pts := clampi(nusantara_count * 5, 0, 10)
		if pastel_count >= 3 and bold_count == 0: penalty += 15
		if formal_count >= 2: penalty += 15
		raw_total = style_pts + color_pts + occ_pts + acc_pts + nus_pts
		metrics = [
			[GameState.t("Style (Indie Pop)", "Style (Indie Pop)"), style_pts, 30],
			[GameState.t("Color (Bold & Kontras)", "Color (Bold Contrast)"), color_pts, 20],
			[GameState.t("Occasion (Konser)", "Occasion (Concert)"), occ_pts, 25],
			[GameState.t("Accessories", "Accessories"), acc_pts, 15],
			[GameState.t("Nusantara Elements", "Nusantara Elements"), nus_pts, 10],
		]
	else:
		# Level 3: Silhouette 30 + Creativity 30 + Nusantara 25 + Styling Details 15
		var sil_pts := (10 if has_top else 0) + (10 if has_bot else 0) + (10 if has_out else 0)
		var cre_pts := int(round(fit_ratio * 22.0)) + clampi(layered_count * 4, 0, 8)
		var nus_pts := clampi(nusantara_count * 10, 0, 25)
		var det_pts := clampi(acc_count * 5 + (5 if has_out else 0), 0, 15)
		if worn_items.size() <= 2: penalty += 20
		if nusantara_count == 0: penalty += 20
		raw_total = sil_pts + cre_pts + nus_pts + det_pts
		metrics = [
			[GameState.t("Silhouette (Bentuk Unik)", "Silhouette"), sil_pts, 30],
			[GameState.t("Creativity (Eksperimental)", "Creativity"), cre_pts, 30],
			[GameState.t("Nusantara Elements", "Nusantara Elements"), nus_pts, 25],
			[GameState.t("Styling Details", "Styling Details"), det_pts, 15],
		]

	var total := clampi(raw_total - penalty, 0, 100)
	var badges: Array[String] = []
	if nusantara_count >= 2:
		badges.append("★ Nusantara Chic")
	if has_out and acc_count >= 2:
		badges.append(GameState.t("★ Detail Maksimal", "★ Styling Pro"))
	if mode == "pastel" and total >= 80:
		badges.append(GameState.t("★ Pastel Impian", "★ Pastel Dream"))
	elif mode == "indiepop" and total >= 80:
		badges.append(GameState.t("★ Siap Konser!", "★ Stage Ready!"))
	elif mode == "avantgarde" and total >= 80:
		badges.append(GameState.t("★ Ikon Avant-Garde", "★ Avant-Garde Icon"))

	var stars := 1
	var rank := "C"
	if total >= 88:
		stars = 3; rank = "S"
	elif total >= 74:
		stars = 3; rank = "A"
	elif total >= 58:
		stars = 2; rank = "B"
	else:
		stars = 1; rank = "C"

	var sum_id := "Selamat! Alya pasti suka banget gaya ini!" if total >= 74 else ("Bagus! Sedikit lagi jadi sempurna!" if total >= 58 else "Hmm... coba sesuaikan lagi dengan syarat temanya ya!")
	var sum_en := "Congrats! Alya would definitely like this!" if total >= 74 else ("Lovely! Just a few tweaks from perfection!" if total >= 58 else "Hmm... try matching the level rubric closer!")

	return {
		"score": total,
		"stars": stars,
		"rank": rank,
		"metrics": metrics,
		"penalty": penalty,
		"badges": badges,
		"summary_id": sum_id,
		"summary_en": sum_en
	}

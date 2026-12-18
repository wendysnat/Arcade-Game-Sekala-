extends Node

const BASE_CHAR_PATH := "res://assets/characters/Alya/Base chibi Alya.png"
const FULL_CANVAS_SIZE := Vector2(1536, 2048)
const CHARACTER_CENTER := Vector2(408, 336)
const CHARACTER_SCALE := Vector2(0.195, 0.195)
# Base chibi Alya content bbox is x=185..1179 (center x=682 vs 768 => -86px).
const CHIBI_VISUAL_OFFSET := Vector2(86, 0)

# Exact portrait crop (3:4) on Alya default.png matching alya_happy.png & alya_dislike.png (540x720)
const ALYA_DEFAULT_PORTRAIT_RECT := Rect2(500, 310, 510, 680)

const CATEGORIES := ["Top", "Bottom", "Outer", "Accessories"]

# Layer order: Base(1) < Shoes(2) < Bottom(3) < Top(4) < Necklace(5) < Outer(6) < Armband/Glove(7) < Ring/Bag/Earring(8) < Glasses(9) < Ribbon(10) < Hat(11)
const ACCESSORY_SLOTS := {
	"shoes":    {"local_pos": Vector2(-4.7, -14.0), "local_scale": Vector2(0.997, 0.997), "local_rot_deg": 0.0,   "z_index": 2,  "under_clothes": true},
	"necklace": {"local_pos": Vector2(-124, -142),  "local_scale": Vector2(1.04, 1.04),   "local_rot_deg": -2.0,  "z_index": 5,  "under_clothes": false},
	"armband":  {"local_pos": Vector2(231, 216),    "local_scale": Vector2(0.72, 0.72),   "local_rot_deg": -26.5, "z_index": 7,  "under_clothes": false},
	"glove":    {"local_pos": Vector2(235, 250),    "local_scale": Vector2(0.95, 0.95),   "local_rot_deg": -24.0, "z_index": 7,  "under_clothes": false},
	"ring":     {"local_pos": Vector2(318, 326),    "local_scale": Vector2(0.46, 0.46),   "local_rot_deg": -18.0, "z_index": 8,  "under_clothes": false},
	"earring":  {"local_pos": Vector2(117, -330),   "local_scale": Vector2(0.82, 0.82),   "local_rot_deg": -4.0,  "z_index": 8,  "under_clothes": false},
	"bag":      {"local_pos": Vector2(-408, 415),   "local_scale": Vector2(1.22, 1.22),   "local_rot_deg": 10.0,  "z_index": 8,  "under_clothes": false},
	"glasses":  {"local_pos": Vector2(-158, -498),  "local_scale": Vector2(1.42, 1.42),   "local_rot_deg": -4.3,  "z_index": 9,  "under_clothes": false},
	"ribbon":   {"local_pos": Vector2(45, -720),    "local_scale": Vector2(1.10, 1.10),   "local_rot_deg": 26.0,  "z_index": 10, "under_clothes": false},
	"hat":      {"local_pos": Vector2(-175, -805),  "local_scale": Vector2(1.90, 1.90),   "local_rot_deg": -4.3,  "z_index": 11, "under_clothes": false},
}

# Artist-tuned per-item transforms (from 982a1df + pixel measurements on Base chibi Alya 1536x2048)
const ITEM_LOCAL_OVERRIDES := {
	# Garments (full-canvas fits converted relative to BaseCharacter)
	"Skirt.png":                 {"local_pos": Vector2(4.7, 37.3),   "local_scale": Vector2(0.991, 0.991), "local_rot_deg": 0.0},
	"Blue skirt.png":            {"local_pos": Vector2(0.0, -4.7),   "local_scale": Vector2(0.947, 0.947), "local_rot_deg": 0.0},
	"Green skirt.png":           {"local_pos": Vector2(-4.7, -14.0), "local_scale": Vector2(0.957, 0.957), "local_rot_deg": 0.0},
	"Top.png":                   {"local_pos": Vector2(-112.0, 28.0),"local_scale": Vector2(0.955, 0.950), "local_rot_deg": 0.0},
	"Kebaya top.png":            {"local_pos": Vector2(-4.7, -9.3),  "local_scale": Vector2(0.938, 0.903), "local_rot_deg": 0.0},
	"Outer.png":                 {"local_pos": Vector2(-18.7, 4.7),  "local_scale": Vector2(0.999, 0.999), "local_rot_deg": 0.0},
	# Shoes (drawn ON TOP of BaseCharacter feet, UNDER long skirts)
	"shoes_white.png":           {"local_pos": Vector2(-4.7, -14.0), "local_scale": Vector2(0.997, 0.997), "local_rot_deg": 0.0},
	# Hair ribbons
	"ribbon_bow.png":            {"local_pos": Vector2(18.7, 102.7), "local_scale": Vector2(1.130, 1.130), "local_rot_deg": 0.0},
	"ribbon_black_rock.png":     {"local_pos": Vector2(58.0, -708),  "local_scale": Vector2(1.08, 1.08),   "local_rot_deg": 28.0},
	"ribbon_gold_hipdut.png":    {"local_pos": Vector2(54.0, -704),  "local_scale": Vector2(1.05, 1.05),   "local_rot_deg": 24.0},
	# Hats & Crown (tilted to match Alya's -4.3 deg head angle)
	"hat_beanie_concert.png":    {"local_pos": Vector2(-186, -786),  "local_scale": Vector2(2.38, 2.02),   "local_rot_deg": -5.0},
	"hat_beret_maroon.png":      {"local_pos": Vector2(-168, -822),  "local_scale": Vector2(2.10, 1.98),   "local_rot_deg": -10.5},
	"hat_bucket_hipdut.png":     {"local_pos": Vector2(-180, -792),  "local_scale": Vector2(1.88, 1.82),   "local_rot_deg": -4.3},
	"hat_melati_crown.png":      {"local_pos": Vector2(-172, -736),  "local_scale": Vector2(1.78, 1.72),   "local_rot_deg": -4.3},
	# Glasses (aligned to eye midpoint (-158, -498) and -4.3 deg tilt)
	"glasses_neon_hipdut.png":   {"local_pos": Vector2(-156, -498),  "local_scale": Vector2(1.30, 1.32),   "local_rot_deg": -4.3},
	"glasses_round_gold.png":    {"local_pos": Vector2(-156, -498),  "local_scale": Vector2(1.48, 1.48),   "local_rot_deg": -4.3},
	"glasses_star_concert.png":  {"local_pos": Vector2(-156, -500),  "local_scale": Vector2(1.52, 1.50),   "local_rot_deg": -4.3},
	# Necklaces (snug around neck at x=-126, y=855)
	"necklace_choker_bold.png":  {"local_pos": Vector2(-126, -182),  "local_scale": Vector2(0.86, 0.86),   "local_rot_deg": -2.0},
	"necklace_pearl_soft.png":   {"local_pos": Vector2(-124, -142),  "local_scale": Vector2(1.04, 1.04),   "local_rot_deg": -2.0},
	"necklace_emas_nusantara.png":{"local_pos": Vector2(-122, -108), "local_scale": Vector2(1.12, 1.12),   "local_rot_deg": -2.0},
	# Earrings (dangling below earlobe at x=+117, bottom_y=649)
	"earring_pearl_drop.png":    {"local_pos": Vector2(117, -333),   "local_scale": Vector2(0.78, 0.78),   "local_rot_deg": -2.0},
	"earring_gold_jawa.png":     {"local_pos": Vector2(117, -318),   "local_scale": Vector2(0.84, 0.84),   "local_rot_deg": -2.0},
	# Armband (wrapped snugly across tilted viewer-right wrist at -26.5 deg)
	"armband_batik_gold.png":    {"local_pos": Vector2(231, 216),    "local_scale": Vector2(0.72, 0.72),   "local_rot_deg": -26.5},
	# Ring (worn on viewer-right hand finger)
	"ring_emerald_gold.png":     {"local_pos": Vector2(318, 326),    "local_scale": Vector2(0.46, 0.46),   "local_rot_deg": -18.0},
	# Bags (held in viewer-left hand)
	"bag_rotan_soft.png":        {"local_pos": Vector2(-412, 418),   "local_scale": Vector2(1.25, 1.25),   "local_rot_deg": 10.0},
	"bag_clutch_magenta.png":    {"local_pos": Vector2(-398, 358),   "local_scale": Vector2(1.06, 1.06),   "local_rot_deg": -12.0},
}

const KNOWN_MANIFEST := {
	"Top": [
		"Top.png",
		"Kebaya top.png"
	],
	"Bottom": [
		"Skirt.png",
		"Blue skirt.png",
		"Green skirt.png"
	],
	"Outer": [
		"Outer.png"
	],
	"Accessories": [
		"shoes_white.png",
		"ribbon_bow.png",
		"hat_beret_maroon.png",
		"hat_melati_crown.png",
		"hat_bucket_hipdut.png",
		"hat_beanie_concert.png",
		"glasses_round_gold.png",
		"glasses_star_concert.png",
		"glasses_neon_hipdut.png",
		"ribbon_gold_hipdut.png",
		"ribbon_black_rock.png",
		"necklace_pearl_soft.png",
		"necklace_emas_nusantara.png",
		"necklace_choker_bold.png",
		"earring_pearl_drop.png",
		"earring_gold_jawa.png",
		"armband_batik_gold.png",
		"bag_rotan_soft.png",
		"bag_clutch_magenta.png",
		"ring_emerald_gold.png"
	]
}

const ITEM_META := {
	"Top.png": {"name_id": "Atasan Camisole Soft", "name_en": "Soft Pink Camisole", "tags": ["casual", "soft", "pastel", "sweet"], "hue_family": "pastel_pink"},
	"Kebaya top.png": {"name_id": "Kebaya Magenta Nusantara", "name_en": "Magenta Kebaya", "tags": ["bold", "hipdut", "contrast", "nusantara", "traditional", "concert"], "hue_family": "vivid_magenta"},
	"Skirt.png": {"name_id": "Rok Pastel Klasik", "name_en": "Pastel Pink Skirt", "tags": ["casual", "soft", "pastel", "sweet"], "hue_family": "pastel_pink"},
	"Blue skirt.png": {"name_id": "Rok Biru Statement", "name_en": "Bold Blue Skirt", "tags": ["bold", "concert", "contrast", "cool", "casual"], "hue_family": "deep_blue"},
	"Green skirt.png": {"name_id": "Rok Hijau Kontras", "name_en": "Contrast Green Skirt", "tags": ["casual", "contrast", "hipdut", "nusantara", "nature"], "hue_family": "emerald_green"},
	"Outer.png": {"name_id": "Outer Butik Sekala", "name_en": "Sekala Boutique Outer", "tags": ["casual", "soft", "bold", "nusantara", "layered"], "hue_family": "warm_neutral"},
	"shoes_white.png": {"name_id": "Sepatu Putih Santai", "name_en": "White Classic Shoes", "tags": ["casual", "soft", "pastel", "versatile"], "hue_family": "cream_white"},
	"ribbon_bow.png": {"name_id": "Pita Pink Manis", "name_en": "Pastel Pink Bow", "tags": ["casual", "soft", "pastel", "sweet", "cute"], "hue_family": "pastel_pink"},
	"hat_beret_maroon.png": {"name_id": "Baret Maroon Emas", "name_en": "Maroon Gold Beret", "tags": ["casual", "soft", "nusantara", "classic"], "hue_family": "warm_maroon"},
	"hat_melati_crown.png": {"name_id": "Mahkota Melati", "name_en": "Jasmine Melati Crown", "tags": ["soft", "pastel", "nusantara", "traditional", "sweet"], "hue_family": "cream_gold"},
	"hat_bucket_hipdut.png": {"name_id": "Bucket Hat Hipdut", "name_en": "Hipdut Bucket Hat", "tags": ["hipdut", "contrast", "bold", "nusantara", "concert"], "hue_family": "teal_magenta"},
	"hat_beanie_concert.png": {"name_id": "Beanie Stud Konser", "name_en": "Studded Concert Beanie", "tags": ["bold", "concert", "statement", "cool"], "hue_family": "dark_gold"},
	"glasses_round_gold.png": {"name_id": "Kacamata Bulat Emas", "name_en": "Round Gold Glasses", "tags": ["casual", "soft", "pastel", "sweet"], "hue_family": "cream_gold"},
	"glasses_star_concert.png": {"name_id": "Kacamata Bintang", "name_en": "Star Concert Shades", "tags": ["bold", "concert", "statement", "contrast"], "hue_family": "vivid_magenta"},
	"glasses_neon_hipdut.png": {"name_id": "Kacamata Neon Hipdut", "name_en": "Neon Hipdut Shades", "tags": ["hipdut", "contrast", "bold", "concert"], "hue_family": "teal_magenta"},
	"ribbon_gold_hipdut.png": {"name_id": "Pita Teal-Magenta", "name_en": "Hipdut Ribbon Bow", "tags": ["hipdut", "contrast", "bold", "nusantara"], "hue_family": "teal_magenta"},
	"ribbon_black_rock.png": {"name_id": "Pita Rock Hitam", "name_en": "Black Rock Bow", "tags": ["bold", "concert", "statement"], "hue_family": "dark_gold"},
	"necklace_pearl_soft.png": {"name_id": "Kalung Mutiara Soft", "name_en": "Soft Pearl Necklace", "tags": ["casual", "soft", "pastel", "sweet"], "hue_family": "cream_white"},
	"necklace_emas_nusantara.png": {"name_id": "Kalung Susun Emas", "name_en": "Nusantara Gold Collar", "tags": ["hipdut", "contrast", "nusantara", "traditional", "bold"], "hue_family": "vivid_gold"},
	"necklace_choker_bold.png": {"name_id": "Choker Hitam Emas", "name_en": "Bold Gold Choker", "tags": ["bold", "concert", "statement"], "hue_family": "dark_gold"},
	"earring_pearl_drop.png": {"name_id": "Anting Mutiara", "name_en": "Pearl Drop Earrings", "tags": ["casual", "soft", "pastel"], "hue_family": "cream_white"},
	"earring_gold_jawa.png": {"name_id": "Anting Emas Jawa", "name_en": "Javanese Gold Earrings", "tags": ["hipdut", "nusantara", "traditional", "contrast", "bold"], "hue_family": "vivid_gold"},
	"armband_batik_gold.png": {"name_id": "Gelang Batik Emas", "name_en": "Batik Gold Armband", "tags": ["hipdut", "nusantara", "contrast", "bold", "traditional"], "hue_family": "vivid_gold"},
	"bag_rotan_soft.png": {"name_id": "Tas Rotan Bali", "name_en": "Rattan Woven Bag", "tags": ["casual", "soft", "nusantara", "pastel"], "hue_family": "warm_neutral"},
	"bag_clutch_magenta.png": {"name_id": "Clutch Magenta Emas", "name_en": "Magenta Gold Clutch", "tags": ["bold", "hipdut", "contrast", "concert", "statement"], "hue_family": "vivid_magenta"},
	"ring_emerald_gold.png": {"name_id": "Cincin Zamrud Emas", "name_en": "Emerald Gold Ring", "tags": ["nusantara", "contrast", "soft", "bold"], "hue_family": "emerald_green"}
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

		for m_fn in KNOWN_MANIFEST.get(cat, []):
			if not seen.has(m_fn):
				var full_p := "%s/%s" % [folder, m_fn]
				if ResourceLoader.exists(full_p):
					seen[m_fn] = true
					found_files.append(m_fn)

		found_files.sort()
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
			push_warning("[Sekala] Skipping invalid accessory filename (expected <type>_<name>.png): " + file_name)
			return {}
		acc_slot = base.substr(0, us_idx).to_lower()
		if not ACCESSORY_SLOTS.has(acc_slot):
			push_warning("[Sekala] Skipping unknown accessory slot prefix '%s': %s" % [acc_slot, file_name])
			return {}

	var meta: Dictionary = ITEM_META.get(file_name, {})
	var tags: Array = []
	var hue_fam: String = "warm_neutral"
	var name_id: String = ""
	var name_en: String = ""

	if not meta.is_empty():
		tags = meta.get("tags", []).duplicate()
		hue_fam = str(meta.get("hue_family", "warm_neutral"))
		name_id = str(meta.get("name_id", file_name.get_basename()))
		name_en = str(meta.get("name_en", file_name.get_basename()))
	else:
		var lower := file_name.get_basename().to_lower()
		var pretty := lower.replace("_", " ").capitalize()
		name_id = pretty
		name_en = pretty
		for kw in ["soft", "pastel", "pink", "cream", "white", "casual", "sweet", "cute", "floral", "rotan"]:
			if lower.contains(kw) and not ("soft" in tags): tags.append("soft")
			if lower.contains(kw) and not ("casual" in tags): tags.append("casual")
		for kw in ["bold", "black", "dark", "rock", "concert", "neon", "red", "blue", "gold", "emas"]:
			if lower.contains(kw) and not ("bold" in tags): tags.append("bold")
		for kw in ["hipdut", "batik", "tenun", "kebaya", "nusantara", "jawa", "melati", "contrast"]:
			if lower.contains(kw):
				if not ("nusantara" in tags): tags.append("nusantara")
				if not ("hipdut" in tags): tags.append("hipdut")
				if not ("contrast" in tags): tags.append("contrast")
		if tags.is_empty():
			tags = ["casual", "soft"]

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

func score_outfit(equipped: Dictionary, level_data: Dictionary, time_left: float) -> Dictionary:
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
			"theme_pts": 0, "coverage_pts": 0, "harmony_pts": 0, "heritage_pts": 0, "speed_pts": 0,
			"badges": [], "summary_id": "Belum ada pakaian yang dipilih!", "summary_en": "No outfit selected yet!"
		}

	var item_sum := 0.0
	var nusantara_count := 0
	var hues: Dictionary = {}
	for it in worn_items:
		var mood := evaluate_item_mood(it, level_data)
		var tags: Array = it.get("tags", [])
		if "nusantara" in tags or "traditional" in tags:
			nusantara_count += 1
		var hf: String = str(it.get("hue_family", "warm_neutral"))
		hues[hf] = true
		if mood == "love":
			item_sum += 1.0
		elif mood == "neutral":
			item_sum += 0.55
		else:
			item_sum += 0.12
	var avg_fit := item_sum / float(worn_items.size())
	var theme_pts := int(round(clampf(avg_fit, 0.0, 1.0) * 45.0))

	var cov := 0
	if has_top: cov += 8
	if has_bot: cov += 8
	if has_out: cov += 4
	cov += mini(5, acc_count * 2)
	var coverage_pts := clampi(cov, 0, 25)

	var harmony_mode: String = str(level_data.get("harmony_mode", "soft"))
	var h_pts := 4
	if harmony_mode == "soft":
		if hues.has("pastel_pink") or hues.has("cream_white") or hues.has("cream_gold"):
			h_pts += 6
		if not hues.has("teal_magenta") and not hues.has("dark_gold"):
			h_pts += 2
	elif harmony_mode == "bold":
		if hues.has("vivid_magenta") or hues.has("deep_blue") or hues.has("dark_gold"):
			h_pts += 6
		if hues.size() >= 2:
			h_pts += 2
	else:
		var has_warm := hues.has("vivid_magenta") or hues.has("vivid_gold") or hues.has("warm_maroon")
		var has_cool := hues.has("emerald_green") or hues.has("teal_magenta") or hues.has("deep_blue")
		if has_warm and has_cool:
			h_pts = 12
		elif hues.size() >= 3:
			h_pts = 9
		else:
			h_pts = 5
	var harmony_pts := clampi(h_pts, 0, 12)

	var heritage_pts := clampi(nusantara_count * 4, 0, 10)
	var time_limit: float = float(level_data.get("time_limit", 300.0))
	var ratio := clampf(time_left / maxf(1.0, time_limit), 0.0, 1.0)
	var speed_pts := int(round(ratio * 8.0))
	var total := clampi(theme_pts + coverage_pts + harmony_pts + heritage_pts + speed_pts, 0, 100)

	var badges: Array[String] = []
	if nusantara_count >= 2:
		badges.append("★ Nusantara Chic")
	if acc_count >= 3:
		badges.append(GameState.t("★ Detail Maksimal", "★ Accessorized Pro"))
	if harmony_mode == "contrast" and harmony_pts >= 10:
		badges.append(GameState.t("★ Ratu Kontras Hipdut", "★ Hipdut Contrast Royalty"))
	if harmony_mode == "soft" and theme_pts >= 38:
		badges.append(GameState.t("★ Pastel Impian", "★ Pastel Dream"))
	if harmony_mode == "bold" and theme_pts >= 36:
		badges.append(GameState.t("★ Siap Panggung!", "★ Stage Ready!"))
	if speed_pts >= 6:
		badges.append(GameState.t("★ Kilat Berkelas", "★ Speed Stylist"))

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

	var sum_id := "Selamat! Alya pasti suka banget gaya ini!" if total >= 74 else ("Bagus! Sedikit lagi jadi sempurna!" if total >= 58 else "Hmm... coba sesuaikan lagi dengan temanya ya!")
	var sum_en := "Congrats! Alya would definitely like this!" if total >= 74 else ("Lovely! Just a few tweaks from perfection!" if total >= 58 else "Hmm... try matching the occasion theme a bit closer!")

	return {
		"score": total,
		"stars": stars,
		"rank": rank,
		"theme_pts": theme_pts,
		"coverage_pts": coverage_pts,
		"harmony_pts": harmony_pts,
		"heritage_pts": heritage_pts,
		"speed_pts": speed_pts,
		"badges": badges,
		"summary_id": sum_id,
		"summary_en": sum_en
	}

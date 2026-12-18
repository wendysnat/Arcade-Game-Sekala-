extends Node

signal language_changed(lang: String)
signal save_updated

const SAVE_PATH := "user://sekala_save.cfg"
const TOTAL_LEVELS := 3

var current_level_idx: int = 0
var dialogue_mode: String = "intro" # "intro", "briefing", "outro"
var language: String = "id" # "id" (Indonesian - original GDD) or "en" (English)
var selected_hints_enabled: bool = true

var level_outfits: Array = [{}, {}, {}]
var level_results: Array = [{}, {}, {}]

var best_scores: Array[int] = [0, 0, 0]
var best_stars: Array[int] = [0, 0, 0]
var best_ranks: Array[String] = ["-", "-", "-"]
var total_plays: int = 0
var best_total_score: int = 0

var music_volume: float = 0.55
var sfx_volume: float = 0.60
var music_muted: bool = false
var sfx_muted: bool = false

var levels: Array[Dictionary] = [
	{
		"id": 1,
		"code": "hangout",
		"bgm": "hangout",
		"bg_bonus": "res://assets/backgrounds/bg_hangout.jpg",
		"bg_fallback": "res://assets/backgrounds/background.png",
		"accent": Color(0.95, 0.70, 0.74, 1.0),
		"accent_dark": Color(0.68, 0.36, 0.42, 1.0),
		"time_limit": 300.0,
		"required_tags": ["casual", "soft"],
		"bonus_tags": ["pastel", "sweet", "cute", "nusantara"],
		"disliked_tags": ["bold", "hipdut", "contrast", "concert"],
		"harmony_mode": "soft",
		"title": {"id": "Pergi Hangout", "en": "Casual Hangout"},
		"theme": {"id": "Santai & Soft", "en": "Casual & Soft"},
		"brief": {
			"id": "Padukan warna lembut & santai untuk nongkrong bareng teman!",
			"en": "Mix cozy, pastel, and relaxed pieces for a café hangout!"
		},
		"hint": {
			"id": "Tips Sekala: Pilih atasan & rok pastel lembut, lalu tambah pita, kacamata bulat, atau tas rotan!",
			"en": "Sekala's Tip: Pair soft pastel tops & skirts with a bow, round glasses, or a rattan bag!"
		},
		"intro_lines": {
			"id": [
				"Akhir pekan ini aku mau pergi hangout santai bareng temen-temenku di kafe taman!",
				"Aku pengen gaya yang santai dan warna-warna soft biar kelihatan manis dan nyaman.",
				"Bisa bantu aku meracik outfit yang paling pas, ya?"
			],
			"en": [
				"This weekend I'm meeting my friends for a relaxed hangout at a garden café!",
				"I'd love something casual in soft, cozy colors—sweet and effortless.",
				"Can you help me put together the cutest look?"
			]
		},
		"outro_lines": {
			"id": [
				"Aku pergi hangout sama temen-temenku dulu ya!",
				"Terima kasih banyak, Sekala & asisten stylist terbaik!"
			],
			"en": [
				"I'm off to hang out with my friends now!",
				"Thank you so much, Sekala and the best stylist assistant!"
			]
		}
	},
	{
		"id": 2,
		"code": "concert",
		"bgm": "concert",
		"bg_bonus": "res://assets/backgrounds/bg_concert.jpg",
		"bg_fallback": "res://assets/backgrounds/background.png",
		"accent": Color(0.55, 0.36, 0.78, 1.0),
		"accent_dark": Color(0.32, 0.18, 0.52, 1.0),
		"time_limit": 300.0,
		"required_tags": ["bold", "concert"],
		"bonus_tags": ["contrast", "statement", "cool"],
		"disliked_tags": ["soft", "pastel", "sweet"],
		"harmony_mode": "bold",
		"title": {"id": "Nonton Konser", "en": "Live Concert"},
		"theme": {"id": "Style Lebih Bold", "en": "Bold & Statement"},
		"brief": {
			"id": "Tampil stand-out, berani, dan penuh energi untuk konser malam!",
			"en": "Go bold, striking, and stage-ready for tonight's live concert!"
		},
		"hint": {
			"id": "Tips Sekala: Coba kebaya magenta atau rok biru tegas, lengkapi choker, kacamata bintang, atau beanie!",
			"en": "Sekala's Tip: Try bold pieces like the magenta kebaya or blue skirt with star glasses, choker, or beanie!"
		},
		"intro_lines": {
			"id": [
				"Hore! Malam ini akhirnya aku bisa nonton konser band favoritku!",
				"Kali ini aku nggak mau terlalu kalem—stylenya harus lebih bold dan stand out!",
				"Yuk sulap penampilanku jadi bintang di tengah keramaian!"
			],
			"en": [
				"Yay! Tonight I'm finally seeing my favorite band live in concert!",
				"This time I don't want anything shy—make the style bolder and stand out!",
				"Let's turn me into a star in the crowd!"
			]
		},
		"outro_lines": {
			"id": [
				"Wih, keren banget! Aura panggungku langsung nyala!",
				"Aku siap buat nonton konser dan nyanyi paling keras!"
			],
			"en": [
				"Whoa, this looks amazing! My concert energy is through the roof!",
				"I'm ready to sing my heart out at the show!"
			]
		}
	},
	{
		"id": 3,
		"code": "fashion_show",
		"bgm": "hipdut",
		"bg_bonus": "res://assets/backgrounds/bg_fashion_show.jpg",
		"bg_fallback": "res://assets/backgrounds/background.png",
		"accent": Color(0.92, 0.24, 0.56, 1.0),
		"accent_dark": Color(0.08, 0.54, 0.52, 1.0),
		"time_limit": 300.0,
		"required_tags": ["hipdut", "contrast"],
		"bonus_tags": ["nusantara", "bold", "traditional"],
		"disliked_tags": ["soft", "pastel"],
		"harmony_mode": "contrast",
		"title": {"id": "Fashion Show", "en": "Fashion Show"},
		"theme": {"id": "Hipdut & Warna Kontras", "en": "Hipdut & Bold Contrast"},
		"brief": {
			"id": "Padukan semangat Hipdut Nusantara dengan tabrakan warna kontras berani!",
			"en": "Blend vibrant Nusantara Hipdut flair with fearless contrasting colors!"
		},
		"hint": {
			"id": "Tips Sekala: Tabrakkan kebaya magenta dengan rok hijau/biru, bucket hat hipdut, kacamata neon & perhiasan emas!",
			"en": "Sekala's Tip: Clash magenta kebaya with green/blue skirt, hipdut bucket hat, neon shades & gold jewelry!"
		},
		"intro_lines": {
			"id": [
				"Ini momen terbesar kita! Aku diundang tampil di panggung Fashion Show Nusantara!",
				"Temanya HIPDUT dengan warna kontras—perpaduan street groove & keanggunan tradisi kita!",
				"Jangan ragu berkreasi liar ya, aku percaya penuh sama selera kalian!"
			],
			"en": [
				"This is our biggest moment yet! I'm walking in the Nusantara Fashion Show!",
				"The theme is HIPDUT with bold contrasting colors—street groove meets heritage!",
				"Don't hold back—I trust your styling instincts completely!"
			]
		},
		"outro_lines": {
			"id": [
				"LUAR BIASA!! Ini definisi fashion show Hipdut Nusantara sejati!",
				"Aku siap melenggang di runway dan bikin semua orang terpukau!"
			],
			"en": [
				"EXTRAORDINARY!! This is true Nusantara Hipdut runway magic!",
				"I'm ready to own that catwalk and leave everyone speechless!"
			]
		}
	}
]

func _ready() -> void:
	load_save()

func t(id_text: String, en_text: String) -> String:
	return id_text if language == "id" else en_text

func set_language(lang: String) -> void:
	if lang != "id" and lang != "en":
		return
	language = lang
	save_data()
	language_changed.emit(language)

func get_current_level() -> Dictionary:
	return levels[clampi(current_level_idx, 0, levels.size() - 1)]

func get_level_title(idx: int) -> String:
	return levels[idx]["title"].get(language, levels[idx]["title"]["id"])

func get_level_theme(idx: int) -> String:
	return levels[idx]["theme"].get(language, levels[idx]["theme"]["id"])

func get_level_brief(idx: int) -> String:
	return levels[idx]["brief"].get(language, levels[idx]["brief"]["id"])

func get_level_hint(idx: int) -> String:
	return levels[idx]["hint"].get(language, levels[idx]["hint"]["id"])

func start_new_game() -> void:
	current_level_idx = 0
	level_outfits = [{}, {}, {}]
	level_results = [{}, {}, {}]
	dialogue_mode = "intro"

func start_specific_level(idx: int) -> void:
	current_level_idx = clampi(idx, 0, TOTAL_LEVELS - 1)
	dialogue_mode = "intro" if current_level_idx == 0 else "briefing"

func record_level_result(idx: int, equipped_copy: Dictionary, result_data: Dictionary) -> void:
	level_outfits[idx] = equipped_copy.duplicate(true)
	level_results[idx] = result_data.duplicate(true)
	var sc: int = int(result_data.get("score", 0))
	var st: int = int(result_data.get("stars", 0))
	var rk: String = str(result_data.get("rank", "C"))
	if sc >= best_scores[idx]:
		best_scores[idx] = sc
		best_stars[idx] = max(best_stars[idx], st)
		best_ranks[idx] = rk
	save_data()
	save_updated.emit()

func finish_full_run() -> void:
	total_plays += 1
	var total := get_session_total_score()
	if total > best_total_score:
		best_total_score = total
	save_data()
	save_updated.emit()

func get_session_total_score() -> int:
	var sum := 0
	for i in range(TOTAL_LEVELS):
		sum += int(level_results[i].get("score", 0))
	return sum

func get_session_total_stars() -> int:
	var sum := 0
	for i in range(TOTAL_LEVELS):
		sum += int(level_results[i].get("stars", 0))
	return sum

func get_best_total_stars() -> int:
	var sum := 0
	for s in best_stars:
		sum += s
	return sum

func get_master_title(total_score: int) -> String:
	if total_score >= 270:
		return t("Legenda Mode Nusantara", "Nusantara Couture Legend")
	elif total_score >= 230:
		return t("Desainer Bintang", "Star Boutique Designer")
	elif total_score >= 180:
		return t("Penata Gaya Handal", "Rising Fashion Stylist")
	else:
		return t("Magang Kreatif Sekala", "Sekala's Creative Apprentice")

func save_data() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("settings", "language", language)
	cfg.set_value("settings", "music_volume", music_volume)
	cfg.set_value("settings", "sfx_volume", sfx_volume)
	cfg.set_value("settings", "music_muted", music_muted)
	cfg.set_value("settings", "sfx_muted", sfx_muted)
	cfg.set_value("settings", "hints_enabled", selected_hints_enabled)
	cfg.set_value("progress", "best_scores", best_scores)
	cfg.set_value("progress", "best_stars", best_stars)
	cfg.set_value("progress", "best_ranks", best_ranks)
	cfg.set_value("progress", "total_plays", total_plays)
	cfg.set_value("progress", "best_total_score", best_total_score)
	cfg.save(SAVE_PATH)

func load_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	language = str(cfg.get_value("settings", "language", "id"))
	music_volume = float(cfg.get_value("settings", "music_volume", 0.55))
	sfx_volume = float(cfg.get_value("settings", "sfx_volume", 0.60))
	music_muted = bool(cfg.get_value("settings", "music_muted", false))
	sfx_muted = bool(cfg.get_value("settings", "sfx_muted", false))
	selected_hints_enabled = bool(cfg.get_value("settings", "hints_enabled", true))
	var sc = cfg.get_value("progress", "best_scores", [0, 0, 0])
	var st = cfg.get_value("progress", "best_stars", [0, 0, 0])
	var rk = cfg.get_value("progress", "best_ranks", ["-", "-", "-"])
	for i in range(TOTAL_LEVELS):
		if i < sc.size(): best_scores[i] = int(sc[i])
		if i < st.size(): best_stars[i] = int(st[i])
		if i < rk.size(): best_ranks[i] = str(rk[i])
	total_plays = int(cfg.get_value("progress", "total_plays", 0))
	best_total_score = int(cfg.get_value("progress", "best_total_score", 0))

func reset_progress() -> void:
	best_scores = [0, 0, 0]
	best_stars = [0, 0, 0]
	best_ranks = ["-", "-", "-"]
	total_plays = 0
	best_total_score = 0
	level_outfits = [{}, {}, {}]
	level_results = [{}, {}, {}]
	save_data()
	save_updated.emit()

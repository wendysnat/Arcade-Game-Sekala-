extends Node

signal language_changed(lang: String)
signal save_updated

const SAVE_PATH := "user://sekala_save.cfg"
const TOTAL_LEVELS := 3

var current_level_idx: int = 0
var dialogue_mode: String = "intro" # "intro", "briefing", "outro"
var language: String = "id"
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

# Level themes, rubrics, and narrations aligned directly to GAMEPLAY_GUIDE.pdf
var levels: Array[Dictionary] = [
	{
		"id": 1,
		"code": "hangout",
		"bgm": "hangout",
		"bg_boutique": "res://assets/backgrounds/background.png",
		"bg_bonus": "res://assets/backgrounds/bg_hangout.jpg",
		"bg_fallback": "res://assets/backgrounds/background.png",
		"accent": Color(0.95, 0.70, 0.74, 1.0),
		"accent_dark": Color(0.68, 0.36, 0.42, 1.0),
		"time_limit": 300.0,
		"required_tags": ["pastel", "feminine", "soft"],
		"bonus_tags": ["cute", "romantic", "casual", "nusantara"],
		"disliked_tags": ["dark", "formal", "edgy", "avantgarde"],
		"harmony_mode": "pastel",
		"title": {"id": "Hangout", "en": "Hangout"},
		"theme": {"id": "Pastel Feminine", "en": "Pastel Feminine"},
		"brief": {
			"id": "Soft · Cute · Romantic — Padukan warna lembut untuk jalan-jalan santai!",
			"en": "Soft · Cute · Romantic — Mix soft pastel colors for a relaxed weekend hangout!"
		},
		"hint": {
			"id": "Tips: Pilih camisole pink, rok pastel atau hijau lembut, outer cream, pita pink, obi pastel, dan sepatu putih. Hindari warna gelap!",
			"en": "Tip: Pair the pink camisole, pastel or soft green skirt, cream lace outer, pink bow, pastel obi, and white shoes. Avoid dark pieces!"
		},
		"narration_intro": {
			"id": [
				"Di negeri fantasi Nusantara, Sekala Boutique memadukan kekayaan wastra lokal dengan gaya personal setiap pelanggan.",
				"Level 1 — Hangout (Pastel Feminine): Akhir pekan ini Alya ingin pergi hangout santai bersama teman-temannya.",
				"Ia menginginkan gaya feminin, cute, dan romantis dengan warna lembut seperti pink atau cream, nyaman dipakai, serta tanpa kesan gelap atau terlalu formal."
			],
			"en": [
				"In a fantasy Nusantara realm, Sekala Boutique blends rich local heritage fashion with every guest's personal style.",
				"Level 1 — Hangout (Pastel Feminine): This weekend Alya is heading out for a relaxed café hangout with friends.",
				"Style her in a soft, cute, romantic pastel look—comfortable for hanging out, avoiding dark or overly formal outfits."
			]
		},
		"intro_lines": {
			"id": [
				"Akhir pekan ini aku mau pergi hangout santai bareng teman-temanku!",
				"Aku pengen gaya Pastel Feminine yang soft, cute, dan romantis — nyaman dipakai, tanpa warna gelap atau kesan terlalu formal.",
				"Bisa bantu aku meracik outfit yang paling pas, ya?"
			],
			"en": [
				"This weekend I'm heading out for a relaxed hangout with my friends!",
				"I'd love a Pastel Feminine look—soft, cute, and romantic, comfortable to wear without dark or overly formal pieces.",
				"Can you help me put together the sweetest outfit?"
			]
		},
		"narration_outro": {
			"id": [
				"Penampilan Pastel Feminine Alya selesai diracik! Ia pun melangkah percaya diri untuk pergi hangout bersama teman-temannya."
			],
			"en": [
				"Alya's Pastel Feminine look is complete! She heads out happily to meet her friends for the weekend hangout."
			]
		}
	},
	{
		"id": 2,
		"code": "concert",
		"bgm": "concert",
		"bg_boutique": "res://assets/backgrounds/bg_boutique_lv2.png",
		"bg_bonus": "res://assets/backgrounds/bg_concert.png",
		"bg_fallback": "res://assets/backgrounds/background.png",
		"accent": Color(0.55, 0.36, 0.78, 1.0),
		"accent_dark": Color(0.32, 0.18, 0.52, 1.0),
		"time_limit": 300.0,
		"required_tags": ["indiepop", "bold", "edgy"],
		"bonus_tags": ["playful", "contrast", "concert", "nusantara", "boots"],
		"disliked_tags": ["pastel", "formal", "soft"],
		"harmony_mode": "indiepop",
		"title": {"id": "Concert", "en": "Concert"},
		"theme": {"id": "Indie Pop", "en": "Indie Pop"},
		"brief": {
			"id": "Bold · Playful · Expressive — Warna berani & nyaman bergerak untuk konser!",
			"en": "Bold · Playful · Expressive — Vibrant concert energy with freedom to move!"
		},
		"hint": {
			"id": "Tips: Padukan kebaya magenta atau tanktop hitam dengan rok biru/celana hitam, boots biru/hitam, dan anting emas. Jangan terlalu pucat!",
			"en": "Tip: Pair the magenta kebaya or black tanktop with the blue skirt or black shorts, lace-up boots, and gold earrings. Avoid pale pastel tones!"
		},
		"narration_intro": {
			"id": [
				"Level 2 — Concert (Indie Pop): Setelah penampilannya dipuji teman-teman, Alya kembali untuk persiapan konser minggu depan.",
				"Ia ingin tampil lebih bold, playful, dan sedikit edgy dengan warna kontras mencolok, sentuhan Nusantara, serta tetap leluasa bergerak saat konser."
			],
			"en": [
				"Level 2 — Concert (Indie Pop): After her friends loved her last outfit, Alya returns for next week's live concert.",
				"Create a bold, playful, slightly edgy Indie Pop look with vibrant contrast, a Nusantara touch, and easy movement for jumping in the crowd."
			]
		},
		"intro_lines": {
			"id": [
				"Teman-temanku suka banget outfit kemarin! Minggu depan aku mau nonton konser!",
				"Kali ini aku mau gaya Indie Pop yang lebih bold, playful, dan sedikit edgy dengan warna kontras serta sentuhan Nusantara.",
				"Pastikan tetap nyaman buat bergerak bebas saat konser ya!"
			],
			"en": [
				"My friends loved my last outfit! Next week I'm going to a live concert!",
				"This time I want an Indie Pop look—bold, playful, slightly edgy with vibrant contrast and a Nusantara touch.",
				"Make sure it's comfortable to move and jump in the crowd!"
			]
		},
		"narration_outro": {
			"id": [
				"Gaya Indie Pop Alya tampil penuh energi dan siap mencuri perhatian di tengah meriahnya konser malam!"
			],
			"en": [
				"Alya's Indie Pop concert look shines with stage-ready energy for tonight's live show!"
			]
		}
	},
	{
		"id": 3,
		"code": "fashion_week",
		"bgm": "hipdut",
		"bg_boutique": "res://assets/backgrounds/bg_boutique_lv3.png",
		"bg_bonus": "res://assets/backgrounds/bg_fashion_show.png",
		"bg_fallback": "res://assets/backgrounds/background.png",
		"accent": Color(0.82, 0.22, 0.50, 1.0),
		"accent_dark": Color(0.28, 0.14, 0.38, 1.0),
		"time_limit": 300.0,
		"required_tags": ["avantgarde", "nusantara", "dramatic"],
		"bonus_tags": ["layered", "bold", "contrast", "traditional"],
		"disliked_tags": ["casual", "simple", "pastel"],
		"harmony_mode": "avantgarde",
		"title": {"id": "Fashion Week", "en": "Fashion Week"},
		"theme": {"id": "Avant-Garde", "en": "Avant-Garde"},
		"brief": {
			"id": "Artistic · Dramatic · Experimental — Siluet unik, layering & unsur Nusantara!",
			"en": "Artistic · Dramatic · Experimental — Bold silhouettes, layering & Nusantara heritage!"
		},
		"hint": {
			"id": "Tips: Eksplorasi vest batik ungu atau beskap olive, rok batik Nusantara, layer overskirt ungu, anting emas, dan sepatu ungu atau boots!",
			"en": "Tip: Layer the violet batik vest or olive beskap with the batik skirt, sheer purple overskirt, gold drop earrings, and purple shoes or boots!"
		},
		"narration_intro": {
			"id": [
				"Level 3 — Fashion Week (Avant-Garde): Momen puncak tiba! Alya diundang menghadiri ajang Fashion Week bergengsi.",
				"Tantangan terakhirmu adalah merancang busana Avant-Garde yang artistik, dramatis, kaya layering, dan menonjolkan pesona Nusantara secara berani."
			],
			"en": [
				"Level 3 — Fashion Week (Avant-Garde): The grand showcase has arrived! Alya is attending Fashion Week.",
				"Craft an artistic, dramatic Avant-Garde ensemble with bold silhouettes, rich layering, and unmistakable Nusantara heritage."
			]
		},
		"intro_lines": {
			"id": [
				"Ini momen terbesar kita! Aku diundang menghadiri ajang Fashion Week bergengsi!",
				"Temanya Avant-Garde — aku mau busana artistik, dramatis, kaya layering, dan menonjolkan pesona Nusantara secara berani.",
				"Jangan ragu bereksperimen ya, aku percaya penuh sama selera kalian!"
			],
			"en": [
				"This is our biggest moment! I've been invited to attend Fashion Week!",
				"The theme is Avant-Garde—I want an artistic, dramatic, richly layered ensemble that boldly showcases Nusantara heritage.",
				"Don't hold back—I trust your creative instincts completely!"
			]
		},
		"narration_outro": {
			"id": [
				"Mahakarya Avant-Garde Nusantara berhasil tercipta! Alya melenggang anggun di panggung Fashion Week dan memukau seluruh penonton."
			],
			"en": [
				"A Nusantara Avant-Garde masterpiece! Alya commands the Fashion Week runway and leaves the audience mesmerized."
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
	if total_score >= 265:
		return t("Legenda Mode Nusantara", "Nusantara Couture Legend")
	elif total_score >= 225:
		return t("Desainer Bintang", "Star Boutique Designer")
	elif total_score >= 175:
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

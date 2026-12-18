extends Node

const BGM_PATHS := {
	"menu": "res://assets/audio/bgm_menu.mp3",
	"hangout": "res://assets/audio/bgm_hangout.mp3",
	"concert": "res://assets/audio/bgm_concert.mp3",
	"hipdut": "res://assets/audio/bgm_hipdut.mp3",
	"ending": "res://assets/audio/bgm_ending.mp3"
}

const SFX_PATHS := {
	"hover": "res://assets/audio/sfx_ui_hover.wav",
	"click": "res://assets/audio/sfx_ui_click.wav",
	"tab": "res://assets/audio/sfx_tab_switch.wav",
	"equip": "res://assets/audio/sfx_equip_cloth.wav",
	"unequip": "res://assets/audio/sfx_unequip.wav",
	"like": "res://assets/audio/sfx_like_chime.wav",
	"neutral": "res://assets/audio/sfx_neutral_blip.wav",
	"dislike": "res://assets/audio/sfx_dislike_bonk.wav",
	"type": "res://assets/audio/sfx_dialogue_type.wav",
	"whoosh": "res://assets/audio/sfx_scene_whoosh.wav",
	"tick": "res://assets/audio/sfx_timer_tick.wav",
	"shutter": "res://assets/audio/sfx_camera_shutter.wav",
	"bell": "res://assets/audio/sfx_boutique_bell.wav",
	"win": "res://assets/audio/sfx_result_fanfare_win.wav",
	"low": "res://assets/audio/sfx_result_fanfare_low.wav",
	"level_complete": "res://assets/audio/sfx_level_complete.wav",
	"ending": "res://assets/audio/sfx_grand_ending.wav"
}

const BGM_HEADROOM := 0.50
const SFX_HEADROOM := 0.62

const SFX_GAIN := {
	"hover": 0.48,
	"type": 0.42,
	"click": 0.72,
	"whoosh": 0.65,
	"shutter": 0.75,
	"tick": 0.65,
}

var _bgm_a: AudioStreamPlayer
var _bgm_b: AudioStreamPlayer
var _active_bgm: AudioStreamPlayer
var _current_track: String = ""
var _fade_tween: Tween

var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_cache: Dictionary = {}
var _bgm_cache: Dictionary = {}
var _sfx_idx: int = 0
var _last_type_ms: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_bgm_a = AudioStreamPlayer.new()
	_bgm_b = AudioStreamPlayer.new()
	add_child(_bgm_a)
	add_child(_bgm_b)
	_bgm_a.finished.connect(func(): _on_bgm_finished(_bgm_a))
	_bgm_b.finished.connect(func(): _on_bgm_finished(_bgm_b))
	_active_bgm = _bgm_a

	for i in range(10):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_sfx_pool.append(p)

	for key in SFX_PATHS.keys():
		var path: String = SFX_PATHS[key]
		if ResourceLoader.exists(path):
			_sfx_cache[key] = load(path)
	apply_volumes()

func _on_bgm_finished(player: AudioStreamPlayer) -> void:
	if player == _active_bgm and _current_track != "" and not GameState.music_muted:
		player.play()

func _lin_to_db(val: float) -> float:
	if val <= 0.001:
		return -80.0
	return linear_to_db(clampf(val, 0.0, 1.0))

func apply_volumes() -> void:
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()
	var target_db := -80.0 if GameState.music_muted else _lin_to_db(GameState.music_volume * BGM_HEADROOM)
	if _active_bgm != null:
		if GameState.music_muted:
			_active_bgm.volume_db = -80.0
		else:
			_active_bgm.volume_db = target_db
			if not _active_bgm.playing and _current_track != "" and _active_bgm.stream != null:
				_active_bgm.play()

func play_bgm(track_key: String, fade_time: float = 0.9) -> void:
	if track_key == _current_track and _active_bgm.playing:
		apply_volumes()
		return
	var path: String = BGM_PATHS.get(track_key, "")
	if path == "" or not ResourceLoader.exists(path):
		return
	var stream: AudioStream = _bgm_cache.get(track_key, null)
	if stream == null:
		stream = load(path)
		if stream is AudioStreamMP3:
			(stream as AudioStreamMP3).loop = true
		elif stream is AudioStreamOggVorbis:
			(stream as AudioStreamOggVorbis).loop = true
		elif stream is AudioStreamWAV:
			var wav := stream as AudioStreamWAV
			wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
			var bytes_per_sample := 2
			if wav.stereo:
				bytes_per_sample = 4
			if wav.format == AudioStreamWAV.FORMAT_16_BITS and wav.data.size() > 0:
				wav.loop_begin = 0
				wav.loop_end = int(wav.data.size() / bytes_per_sample)
		_bgm_cache[track_key] = stream

	var prev := _active_bgm
	var next := _bgm_b if _active_bgm == _bgm_a else _bgm_a
	_active_bgm = next
	_current_track = track_key

	next.stream = stream
	var target_db := -80.0 if GameState.music_muted else _lin_to_db(GameState.music_volume * BGM_HEADROOM)
	next.volume_db = -60.0 if not GameState.music_muted else -80.0
	next.play()

	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween().set_parallel(true)
	_fade_tween.tween_property(next, "volume_db", target_db, fade_time)
	if prev.playing:
		_fade_tween.tween_property(prev, "volume_db", -70.0, fade_time)
		_fade_tween.chain().tween_callback(prev.stop)

func play_sfx(key: String, pitch_jitter: float = 0.04, vol_scale: float = 1.0) -> void:
	if GameState.sfx_muted:
		return
	if key == "type":
		var now := Time.get_ticks_msec()
		if now - _last_type_ms < 58:
			return
		_last_type_ms = now
	var stream: AudioStream = _sfx_cache.get(key, null)
	if stream == null:
		return
	var p := _sfx_pool[_sfx_idx]
	_sfx_idx = (_sfx_idx + 1) % _sfx_pool.size()
	var key_gain: float = float(SFX_GAIN.get(key, 1.0))
	p.stream = stream
	p.volume_db = _lin_to_db(GameState.sfx_volume * vol_scale * key_gain * SFX_HEADROOM)
	p.pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter) if pitch_jitter > 0.0 else 1.0
	p.play()

func toggle_music_mute() -> void:
	GameState.music_muted = not GameState.music_muted
	GameState.save_data()
	apply_volumes()

func toggle_sfx_mute() -> void:
	GameState.sfx_muted = not GameState.sfx_muted
	GameState.save_data()
	if not GameState.sfx_muted:
		play_sfx("click", 0.0)

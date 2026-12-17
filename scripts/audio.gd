extends Node

const SAVE_PATH := "user://save.cfg"
const SOUNDS := {
	"pop": preload("res://art/audio/pop.wav"),
	"whoosh": preload("res://art/audio/whoosh.wav"),
	"land": preload("res://art/audio/land.wav"),
	"chime": preload("res://art/audio/chime.wav"),
	"seal": preload("res://art/audio/seal.wav"),
	"win": preload("res://art/audio/win.wav"),
	"wake": preload("res://art/audio/wake.wav"),
	"error": preload("res://art/audio/error.wav"),
	"click": preload("res://art/audio/click.wav"),
	"hint": preload("res://art/audio/hint.wav"),
	"unlock": preload("res://art/audio/unlock.wav"),
}

const DAILY_REWARDS := [50, 75, 100, 150, 200, 250, 500]

var music_on := true
var sound_on := true
var vibration_on := true
var _music: AudioStreamPlayer
var _pool: Array[AudioStreamPlayer] = []
var _cfg: ConfigFile = ConfigFile.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if _cfg.load(SAVE_PATH) == OK:
		music_on = bool(_cfg.get_value("settings", "music", true))
		sound_on = bool(_cfg.get_value("settings", "sound", true))
		vibration_on = bool(_cfg.get_value("settings", "vibration", true))
		var loc: String = str(_cfg.get_value("settings", "locale", ""))
		if loc != "":
			TranslationServer.set_locale(loc)
	_music = AudioStreamPlayer.new()
	_music.stream = preload("res://art/audio/music.ogg")
	_music.volume_db = -8.0
	_music.finished.connect(func():
		if music_on and is_instance_valid(_music):
			_music.play())
	add_child(_music)
	for i in 10:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	if music_on:
		_music.play()


func play(sound_name: String, pitch_spread := 0.08, volume_db := 0.0) -> void:
	if not sound_on or not SOUNDS.has(sound_name):
		return
	for p in _pool:
		if not p.playing:
			p.stream = SOUNDS[sound_name]
			p.pitch_scale = 1.0 + randf_range(-pitch_spread, pitch_spread)
			p.volume_db = volume_db
			p.play()
			return
	# If all players are busy, reuse the first one so rapid sounds are never silently dropped
	var fallback := _pool[0]
	fallback.stream = SOUNDS[sound_name]
	fallback.pitch_scale = 1.0 + randf_range(-pitch_spread, pitch_spread)
	fallback.volume_db = volume_db
	fallback.play()


func vibrate(ms: int) -> void:
	if vibration_on and (OS.get_name() == "Android" or OS.get_name() == "iOS"):
		Input.vibrate_handheld(ms)


func set_setting(key: String, value: Variant) -> void:
	match key:
		"music":
			music_on = bool(value)
			if music_on and not _music.playing:
				_music.play()
			elif not music_on:
				_music.stop()
		"sound":
			sound_on = bool(value)
		"vibration":
			vibration_on = bool(value)
		"locale":
			TranslationServer.set_locale(str(value))
	_cfg.set_value("settings", key, value)
	_cfg.save(SAVE_PATH)


func get_save(section: String, key: String, default: Variant) -> Variant:
	return _cfg.get_value(section, key, default)


func set_save(section: String, key: String, value: Variant) -> void:
	_cfg.set_value(section, key, value)
	_cfg.save(SAVE_PATH)


func get_level_stars(level_idx: int) -> int:
	return int(_cfg.get_value("stars", str(level_idx), 0))


func set_level_stars(level_idx: int, stars: int) -> void:
	var prev := get_level_stars(level_idx)
	if stars > prev:
		_cfg.set_value("stars", str(level_idx), stars)
		_cfg.save(SAVE_PATH)


func get_total_stars() -> int:
	if not _cfg.has_section("stars"):
		return 0
	var total := 0
	for k in _cfg.get_section_keys("stars"):
		total += int(_cfg.get_value("stars", k, 0))
	return total


func get_max_unlocked_level() -> int:
	var cur: int = int(_cfg.get_value("progress", "level", 0))
	var mx: int = int(_cfg.get_value("progress", "max_level", cur))
	return maxi(cur, mx)


func set_progress(current_idx: int) -> void:
	var mx: int = maxi(get_max_unlocked_level(), current_idx)
	_cfg.set_value("progress", "level", current_idx)
	_cfg.set_value("progress", "max_level", mx)
	_cfg.save(SAVE_PATH)


func can_claim_daily() -> bool:
	var today := Time.get_date_string_from_system()
	var last := str(_cfg.get_value("daily", "last_date", ""))
	return last != today


func get_daily_streak() -> int:
	return int(_cfg.get_value("daily", "streak", 0))


func get_next_daily_reward() -> int:
	var idx := get_daily_streak() % DAILY_REWARDS.size()
	return DAILY_REWARDS[idx]


func claim_daily() -> int:
	if not can_claim_daily():
		return 0
	var today := Time.get_date_string_from_system()
	var streak := get_daily_streak()
	var reward: int = DAILY_REWARDS[streak % DAILY_REWARDS.size()]
	_cfg.set_value("daily", "last_date", today)
	_cfg.set_value("daily", "streak", streak + 1)
	_cfg.save(SAVE_PATH)
	return reward

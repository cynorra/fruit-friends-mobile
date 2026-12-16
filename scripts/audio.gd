
extends Node

const SAVE_PATH: = "user://save.cfg"
const SOUNDS: = {
	"pop": preload("res://art/audio/pop.wav"), "whoosh": preload("res://art/audio/whoosh.wav"), 
	"land": preload("res://art/audio/land.wav"), "chime": preload("res://art/audio/chime.wav"), 
	"seal": preload("res://art/audio/seal.wav"), "win": preload("res://art/audio/win.wav"), 
	"wake": preload("res://art/audio/wake.wav"), "error": preload("res://art/audio/error.wav"), 
	"click": preload("res://art/audio/click.wav"), "hint": preload("res://art/audio/hint.wav"), 
	"unlock": preload("res://art/audio/unlock.wav"), 
}

var music_on: = true
var sound_on: = true
var vibration_on: = true
var _music: AudioStreamPlayer
var _pool: Array[AudioStreamPlayer] = []


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	var cfg: = ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		music_on = cfg.get_value("settings", "music", true)
		sound_on = cfg.get_value("settings", "sound", true)
		vibration_on = cfg.get_value("settings", "vibration", true)
		var loc: String = cfg.get_value("settings", "locale", "")
		if loc != "":
			TranslationServer.set_locale(loc)
	_music = AudioStreamPlayer.new()
	_music.stream = preload("res://art/audio/music.ogg")
	_music.volume_db = -8.0
	_music.finished.connect( func(): if music_on: _music.play())
	add_child(_music)
	for i in 8:
		var p: = AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	if music_on:
		_music.play()


func play(name: String, pitch_spread: = 0.08, volume_db: = 0.0) -> void :
	if not sound_on or not SOUNDS.has(name):
		return
	for p in _pool:
		if not p.playing:
			p.stream = SOUNDS[name]
			p.pitch_scale = 1.0 + randf_range( - pitch_spread, pitch_spread)
			p.volume_db = volume_db
			p.play()
			return


func vibrate(ms: int) -> void :
	if vibration_on:
		Input.vibrate_handheld(ms)


func set_setting(key: String, value: Variant) -> void :
	match key:
		"music":
			music_on = value
			if music_on and not _music.playing:
				_music.play()
			elif not music_on:
				_music.stop()
		"sound":
			sound_on = value
		"vibration":
			vibration_on = value
		"locale":
			TranslationServer.set_locale(value)
	var cfg: = ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value("settings", key, value)
	cfg.save(SAVE_PATH)


func get_save(section: String, key: String, default: Variant) -> Variant:
	var cfg: = ConfigFile.new()
	cfg.load(SAVE_PATH)
	return cfg.get_value(section, key, default)


func set_save(section: String, key: String, value: Variant) -> void :
	var cfg: = ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value(section, key, value)
	cfg.save(SAVE_PATH)

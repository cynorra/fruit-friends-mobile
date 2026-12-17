extends Node

signal profile_synced(ok: bool)

var player_id: String = ""
var _http: HTTPRequest
var _sync_timer: Timer
var _sync_pending: bool = false
var _sync_in_flight: bool = false


func _ready() -> void:
	player_id = _ensure_player_id()
	Firebase.set_user_id(player_id)

	_http = HTTPRequest.new()
	_http.timeout = 8.0
	_http.request_completed.connect(_on_request_completed)
	add_child(_http)

	_sync_timer = Timer.new()
	_sync_timer.one_shot = true
	_sync_timer.wait_time = 6.0
	_sync_timer.timeout.connect(_flush_sync)
	add_child(_sync_timer)

	Shop.changed.connect(request_sync)
	_update_firebase_properties()
	request_sync()


func _ensure_player_id() -> String:
	var existing: String = str(Sfx.get_save("account", "player_id", ""))
	if existing != "":
		return existing
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var parts: PackedStringArray = PackedStringArray()
	for i in 4:
		parts.append("%08x" % rng.randi())
	var generated: String = "ff_" + "_".join(parts)
	Sfx.set_save("account", "player_id", generated)
	return generated


func _update_firebase_properties() -> void:
	Firebase.set_user_property("app_version", Config.APP_VERSION)
	Firebase.set_user_property("max_level", str(Sfx.get_max_unlocked_level() + 1))
	Firebase.set_user_property("total_stars", str(Sfx.get_total_stars()))
	Firebase.set_user_property("has_no_ads", "true" if Shop.has_no_ads() else "false")


func build_profile_payload() -> Dictionary:
	return {
		"player_id": player_id,
		"package": Config.PACKAGE_NAME,
		"app_version": Config.APP_VERSION,
		"platform": OS.get_name(),
		"level": int(Sfx.get_save("progress", "level", 0)) + 1,
		"max_level": Sfx.get_max_unlocked_level() + 1,
		"total_stars": Sfx.get_total_stars(),
		"coins": Shop.coins(),
		"hints": Shop.hints(),
		"no_ads": Shop.has_no_ads(),
		"daily_streak": Sfx.get_daily_streak(),
		"win_streak": Sfx.get_win_streak(),
		"invite_code": str(Sfx.get_save("social", "invite_code", "")),
		"redeemed_code": str(Sfx.get_save("social", "redeemed_code", "")),
		"shares": Sfx.get_stat("shares"),
		"daily_challenge_wins": Sfx.get_daily_challenge_wins(),
		"updated_at": int(Time.get_unix_time_from_system()),
	}


func request_sync() -> void:
	_update_firebase_properties()
	if Config.BACKEND_BASE_URL == "":
		return
	_sync_pending = true
	if _sync_timer and _sync_timer.is_stopped():
		_sync_timer.start()


func _flush_sync() -> void:
	if not _sync_pending or _sync_in_flight or Config.BACKEND_BASE_URL == "":
		return
	_sync_pending = false
	_sync_in_flight = true
	var url: String = "%s/players/%s.json" % [Config.BACKEND_BASE_URL.trim_suffix("/"), player_id]
	var headers: PackedStringArray = PackedStringArray(["Content-Type: application/json"])
	if Config.BACKEND_API_KEY != "":
		headers.append("X-API-Key: " + Config.BACKEND_API_KEY)
	var body: String = JSON.stringify(build_profile_payload())
	var err: Error = _http.request(url, headers, HTTPClient.METHOD_PUT, body)
	if err != OK:
		_sync_in_flight = false
		profile_synced.emit(false)


func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	_sync_in_flight = false
	var ok: bool = result == HTTPRequest.RESULT_SUCCESS and response_code >= 200 and response_code < 300
	profile_synced.emit(ok)
	if _sync_pending and _sync_timer and _sync_timer.is_stopped():
		_sync_timer.start()

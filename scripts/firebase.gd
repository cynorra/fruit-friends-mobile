extends Node

var _core: Object = null
var _analytics: Object = null
var _crashlytics: Object = null
var _initialized: bool = false


func _ready() -> void:
	if Engine.has_singleton("GodotxFirebaseCore"):
		_core = Engine.get_singleton("GodotxFirebaseCore")
		if _core.has_signal("core_initialized"):
			_core.connect("core_initialized", _on_core_initialized)
		if _core.has_method("initialize"):
			_core.initialize()
	else:
		_bind_services()


func _on_core_initialized(success: bool) -> void:
	_initialized = success
	if success:
		_bind_services()


func _bind_services() -> void:
	if Engine.has_singleton("GodotxFirebaseAnalytics"):
		_analytics = Engine.get_singleton("GodotxFirebaseAnalytics")
		_initialized = true
	if Engine.has_singleton("GodotxFirebaseCrashlytics"):
		_crashlytics = Engine.get_singleton("GodotxFirebaseCrashlytics")


func set_user_id(uid: String) -> void:
	if _analytics != null and _analytics.has_method("set_user_id"):
		_analytics.set_user_id(uid)
	if _crashlytics != null and _crashlytics.has_method("set_user_id"):
		_crashlytics.set_user_id(uid)


func set_user_property(prop_name: String, prop_value: String) -> void:
	if _analytics != null and _analytics.has_method("set_user_property"):
		_analytics.set_user_property(prop_name, prop_value)


func log_event(event_name: String, params: Dictionary = {}) -> void:
	if _analytics != null and _analytics.has_method("log_event"):
		_analytics.log_event(event_name, params)


func log_level_start(level_number: int) -> void:
	log_event("level_start", {"level_number": level_number})


func log_level_complete(level_number: int, moves: int, stars: int) -> void:
	log_event("level_end", {
		"level_number": level_number,
		"moves": moves,
		"stars": stars,
		"success": true,
	})


func log_level_restart(level_number: int, moves: int) -> void:
	log_event("level_restart", {"level_number": level_number, "moves": moves})


func log_level_stuck(level_number: int) -> void:
	log_event("level_stuck", {"level_number": level_number})


func log_booster_used(booster_type: String, level_number: int) -> void:
	log_event("booster_used", {"type": booster_type, "level_number": level_number})


func log_daily_reward(streak_day: int, coins: int) -> void:
	log_event("daily_reward_claimed", {"day": streak_day, "coins": coins})


func log_purchase(product_id: String, price: String) -> void:
	log_event("in_app_purchase", {
		"product_id": product_id,
		"price": price,
	})


func record_error(message: String) -> void:
	if _crashlytics != null and _crashlytics.has_method("log"):
		_crashlytics.log(message)

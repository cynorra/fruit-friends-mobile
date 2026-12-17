extends Node

const SHARE_DAILY_REWARD := 75
const REFERRAL_REWARD_COINS := 150
const REFERRAL_REWARD_HINTS := 2
const CODE_ALPHABET := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"


func get_invite_code() -> String:
	var code: String = str(Sfx.get_save("social", "invite_code", ""))
	if code != "":
		return code
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var chars: String = ""
	for i in 6:
		var idx: int = rng.randi_range(0, CODE_ALPHABET.length() - 1)
		chars += CODE_ALPHABET.substr(idx, 1)
	code = "FF-" + chars
	Sfx.set_save("social", "invite_code", code)
	return code


func get_store_url(with_referrer: bool = true) -> String:
	var base: String = "https://play.google.com/store/apps/details?id=" + Config.PACKAGE_NAME
	if not with_referrer:
		return base
	var code: String = get_invite_code()
	var ref: String = ("utm_source=invite&utm_medium=friend&invite_code=" + code).uri_encode()
	return base + "&referrer=" + ref


func build_invite_message() -> String:
	var code: String = get_invite_code()
	var url: String = get_store_url(true)
	return (TranslationServer.translate("INVITE_SHARE_MSG") % [code, url])


func build_win_share_message(level_num: int, stars: int, moves: int, streak: int, is_daily: bool = false) -> String:
	var star_str: String = ""
	for i in 3:
		star_str += "⭐" if i < stars else "☆"
	var url: String = get_store_url(true)
	var header: String = ("📅 %s (%s)" % [TranslationServer.translate("DAILY_CHAL"), Time.get_date_string_from_system()]) if is_daily else (TranslationServer.translate("LEVEL") % level_num)
	var msg: String = "🍓 Fruit Friends: Sort Puzzle\n🏆 %s — %s (%s)\n" % [
		header,
		star_str,
		TranslationServer.translate("MOVES") % moves,
	]
	if streak >= 2:
		msg += "🔥 %s\n" % (TranslationServer.translate("STREAK_BONUS") % (mini((streak - 1) * 5, 25)))
	msg += "%s\n%s" % [TranslationServer.translate("SHARE_CHALLENGE"), url]
	return msg


func can_claim_share_bonus() -> bool:
	var today: String = Time.get_date_string_from_system()
	return str(Sfx.get_save("social", "last_share_date", "")) != today


func _record_share(channel: String) -> int:
	Sfx.add_stat("shares", 1)
	Firebase.log_event("social_share", {"channel": channel, "invite_code": get_invite_code()})
	var bonus: int = 0
	if can_claim_share_bonus():
		Sfx.set_save("social", "last_share_date", Time.get_date_string_from_system())
		bonus = SHARE_DAILY_REWARD
		Shop.add_coins(bonus)
	Backend.request_sync()
	return bonus


func share_to_whatsapp(text: String) -> int:
	var url: String = "https://wa.me/?text=" + text.uri_encode()
	DisplayServer.clipboard_set(text)
	OS.shell_open(url)
	return _record_share("whatsapp")


func share_to_telegram(text: String) -> int:
	var store_url: String = get_store_url(true)
	var url: String = "https://t.me/share/url?url=" + store_url.uri_encode() + "&text=" + text.uri_encode()
	DisplayServer.clipboard_set(text)
	OS.shell_open(url)
	return _record_share("telegram")


func share_to_x(text: String) -> int:
	var url: String = "https://twitter.com/intent/tweet?text=" + text.uri_encode()
	DisplayServer.clipboard_set(text)
	OS.shell_open(url)
	return _record_share("x")


func copy_share_text(text: String) -> int:
	DisplayServer.clipboard_set(text)
	return _record_share("clipboard")


func has_redeemed_referral() -> bool:
	return str(Sfx.get_save("social", "redeemed_code", "")) != ""


func redeem_invite_code(raw_code: String) -> String:
	var code: String = raw_code.strip_edges().to_upper()
	if not code.begins_with("FF-") and code.length() == 6:
		code = "FF-" + code
	if has_redeemed_referral():
		return "REF_ALREADY"
	if code == get_invite_code():
		return "REF_SELF"
	if not code.begins_with("FF-") or code.length() != 9:
		return "REF_INVALID"
	var body: String = code.substr(3, 6)
	for i in body.length():
		if CODE_ALPHABET.find(body.substr(i, 1)) == -1:
			return "REF_INVALID"
	Sfx.set_save("social", "redeemed_code", code)
	Shop.add_coins(REFERRAL_REWARD_COINS)
	Shop.add_hints(REFERRAL_REWARD_HINTS)
	Firebase.log_event("referral_redeemed", {"code": code, "own_code": get_invite_code()})
	Backend.request_sync()
	return "OK"


const RATE_COOLDOWN_SECONDS := 259200 # 3 days


func should_prompt_rate_on_launch() -> bool:
	if Sfx.get_max_unlocked_level() < 2:
		return false
	if bool(Sfx.get_save("social", "rated", false)):
		return false
	if bool(Sfx.get_save("social", "rate_never", false)):
		return false
	var now: int = int(Time.get_unix_time_from_system())
	var next_allowed: int = int(Sfx.get_save("social", "rate_next_ts", 0))
	return now >= next_allowed


func should_prompt_rate(completed_level: int) -> bool:
	if bool(Sfx.get_save("social", "rated", false)) or bool(Sfx.get_save("social", "rate_never", false)):
		return false
	var last_prompt_lvl: int = int(Sfx.get_save("social", "rate_prompt_lvl", 0))
	return (completed_level == 3 or completed_level == 8 or completed_level == 15) and last_prompt_lvl < completed_level


func mark_rate_prompted(completed_level: int) -> void:
	Sfx.set_save("social", "rate_prompt_lvl", completed_level)


func defer_rate_prompt() -> void:
	var next_ts: int = int(Time.get_unix_time_from_system()) + RATE_COOLDOWN_SECONDS
	Sfx.set_save("social", "rate_next_ts", next_ts)
	Firebase.log_event("rate_us_later", {})


func dismiss_rate_forever() -> void:
	Sfx.set_save("social", "rate_never", true)
	Firebase.log_event("rate_us_never", {})


func open_store_rating() -> void:
	Sfx.set_save("social", "rated", true)
	Firebase.log_event("rate_us_clicked", {"package": Config.PACKAGE_NAME})
	if OS.get_name() == "Android":
		var err: Error = OS.shell_open("market://details?id=" + Config.PACKAGE_NAME)
		if err != OK:
			OS.shell_open(get_store_url(false))
	else:
		OS.shell_open(get_store_url(false))

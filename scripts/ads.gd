extends Node

# Google AdMob official test unit IDs (replace with production IDs before Play Store release)
const ANDROID_REWARDED_ID := "ca-app-pub-3940256099942544/5224354917"
const ANDROID_INTERSTITIAL_ID := "ca-app-pub-3940256099942544/1033173712"
const IOS_REWARDED_ID := "ca-app-pub-3940256099942544/1712485313"
const IOS_INTERSTITIAL_ID := "ca-app-pub-3940256099942544/4411468910"

const INTERSTITIAL_EVERY_N_LEVELS := 2
const INTERSTITIAL_MIN_LEVEL := 2
const RETRY_DELAYS := [5.0, 15.0, 30.0]

var _initialized := false
var _rewarded_ad: RewardedAd = null
var _interstitial_ad: InterstitialAd = null
var _levels_since_interstitial := 0
var _loading_rewarded := false
var _loading_interstitial := false
var _rewarded_retries := 0
var _interstitial_retries := 0


func _ready() -> void:
	Shop.changed.connect(_on_shop_changed)
	if not _is_mobile_plugin_available():
		return
	var listener := OnInitializationCompleteListener.new()
	listener.on_initialization_complete = func(_status: InitializationStatus):
		_initialized = true
		_load_rewarded()
		if not Shop.has_no_ads():
			_load_interstitial()
	MobileAds.initialize(listener)


func _on_shop_changed() -> void:
	if Shop.has_no_ads() and _interstitial_ad != null:
		_interstitial_ad.destroy()
		_interstitial_ad = null


func _is_mobile_plugin_available() -> bool:
	return (OS.get_name() == "Android" or OS.get_name() == "iOS") and Engine.has_singleton("PoingGodotAdMob")


func _rewarded_unit_id() -> String:
	return IOS_REWARDED_ID if OS.get_name() == "iOS" else ANDROID_REWARDED_ID


func _interstitial_unit_id() -> String:
	return IOS_INTERSTITIAL_ID if OS.get_name() == "iOS" else ANDROID_INTERSTITIAL_ID


func _load_rewarded() -> void:
	if not _initialized or _loading_rewarded or _rewarded_ad != null:
		return
	_loading_rewarded = true
	var cb := RewardedAdLoadCallback.new()
	cb.on_ad_loaded = func(ad: RewardedAd):
		_loading_rewarded = false
		_rewarded_retries = 0
		_rewarded_ad = ad
	cb.on_ad_failed_to_load = func(_err: LoadAdError):
		_loading_rewarded = false
		_rewarded_ad = null
		var delay: float = RETRY_DELAYS[min(_rewarded_retries, RETRY_DELAYS.size() - 1)]
		_rewarded_retries += 1
		if is_inside_tree():
			get_tree().create_timer(delay).timeout.connect(_load_rewarded)
	RewardedAdLoader.new().load(_rewarded_unit_id(), AdRequest.new(), cb)


func _load_interstitial() -> void:
	if not _initialized or _loading_interstitial or _interstitial_ad != null or Shop.has_no_ads():
		return
	_loading_interstitial = true
	var cb := InterstitialAdLoadCallback.new()
	cb.on_ad_loaded = func(ad: InterstitialAd):
		_loading_interstitial = false
		_interstitial_retries = 0
		_interstitial_ad = ad
	cb.on_ad_failed_to_load = func(_err: LoadAdError):
		_loading_interstitial = false
		_interstitial_ad = null
		var delay: float = RETRY_DELAYS[min(_interstitial_retries, RETRY_DELAYS.size() - 1)]
		_interstitial_retries += 1
		if is_inside_tree():
			get_tree().create_timer(delay).timeout.connect(_load_interstitial)
	InterstitialAdLoader.new().load(_interstitial_unit_id(), AdRequest.new(), cb)


func show_rewarded(parent: Control, on_rewarded: Callable, on_cancelled: Callable = Callable()) -> void:
	if _rewarded_ad != null:
		var ad := _rewarded_ad
		_rewarded_ad = null
		var earned := false
		var reward_listener := OnUserEarnedRewardListener.new()
		reward_listener.on_user_earned_reward = func(_item: RewardedItem):
			earned = true
		ad.full_screen_content_callback.on_ad_dismissed_full_screen_content = func():
			ad.destroy()
			_load_rewarded()
			if earned:
				Firebase.log_event("ad_rewarded_completed", {"placement": "rewarded"})
				if on_rewarded.is_valid():
					on_rewarded.call()
			elif on_cancelled.is_valid():
				on_cancelled.call()
		ad.full_screen_content_callback.on_ad_failed_to_show_full_screen_content = func(_err: AdError):
			ad.destroy()
			_load_rewarded()
			if on_cancelled.is_valid():
				on_cancelled.call()
		ad.show(reward_listener)
		return

	# Fallback for desktop editor / when ad is not cached yet
	_load_rewarded()
	if is_instance_valid(parent):
		UiKit.fake_rewarded_ad(parent, func():
			Firebase.log_event("ad_rewarded_completed", {"placement": "fallback"})
			if on_rewarded.is_valid():
				on_rewarded.call())
	elif on_cancelled.is_valid():
		on_cancelled.call()


func on_level_completed(level_number: int, on_done: Callable) -> void:
	if Shop.has_no_ads() or level_number < INTERSTITIAL_MIN_LEVEL:
		if on_done.is_valid():
			on_done.call()
		return
	_levels_since_interstitial += 1
	if _levels_since_interstitial < INTERSTITIAL_EVERY_N_LEVELS:
		if on_done.is_valid():
			on_done.call()
		return
	if _interstitial_ad != null:
		_levels_since_interstitial = 0
		var ad := _interstitial_ad
		_interstitial_ad = null
		ad.full_screen_content_callback.on_ad_dismissed_full_screen_content = func():
			ad.destroy()
			_load_interstitial()
			Firebase.log_event("ad_interstitial_shown", {"level": level_number})
			if on_done.is_valid():
				on_done.call()
		ad.full_screen_content_callback.on_ad_failed_to_show_full_screen_content = func(_err: AdError):
			ad.destroy()
			_load_interstitial()
			if on_done.is_valid():
				on_done.call()
		ad.show()
	else:
		_load_interstitial()
		if on_done.is_valid():
			on_done.call()

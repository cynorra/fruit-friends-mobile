extends Node

signal rewarded_ready_changed(ready: bool)
signal ad_shown(ad_type: String)

const RETRY_DELAYS := [5.0, 15.0, 30.0]

var _initialized: bool = false
var _banner_view: AdView = null
var _banner_wanted: bool = false
var _rewarded_ad: RewardedAd = null
var _interstitial_ad: InterstitialAd = null
var _levels_since_interstitial: int = 0
var _loading_rewarded: bool = false
var _loading_interstitial: bool = false
var _rewarded_retries: int = 0
var _interstitial_retries: int = 0


func _ready() -> void:
	Shop.changed.connect(_on_shop_changed)
	if not _is_mobile_plugin_available():
		return
	_request_consent_then_init()


func _request_consent_then_init() -> void:
	if Engine.has_singleton("PoingGodotAdMobUserMessagingPlatform"):
		var params := ConsentRequestParameters.new()
		UserMessagingPlatform.consent_information.update(
			params,
			func():
				if UserMessagingPlatform.consent_information.get_is_consent_form_available():
					UserMessagingPlatform.load_consent_form(
						func(form: ConsentForm):
							if UserMessagingPlatform.consent_information.get_consent_status() == ConsentInformation.ConsentStatus.REQUIRED:
								form.show(func(_err: FormError): _init_mobile_ads())
							else:
								_init_mobile_ads(),
						func(_err: FormError): _init_mobile_ads()
					)
				else:
					_init_mobile_ads(),
			func(_err: FormError): _init_mobile_ads()
		)
	else:
		_init_mobile_ads()


func _init_mobile_ads() -> void:
	if _initialized:
		return
	var listener := OnInitializationCompleteListener.new()
	listener.on_initialization_complete = func(_status: InitializationStatus):
		_initialized = true
		_load_rewarded()
		if not Shop.has_no_ads():
			_load_interstitial()
			if _banner_wanted:
				show_banner()
	MobileAds.initialize(listener)


func _on_shop_changed() -> void:
	if Shop.has_no_ads():
		destroy_banner()
		if _interstitial_ad != null:
			_interstitial_ad.destroy()
			_interstitial_ad = null


func _is_mobile_plugin_available() -> bool:
	return (OS.get_name() == "Android" or OS.get_name() == "iOS") and Engine.has_singleton("PoingGodotAdMob")


func is_rewarded_ready() -> bool:
	return _rewarded_ad != null


func show_banner() -> void:
	_banner_wanted = true
	if Shop.has_no_ads() or not _initialized:
		return
	if _banner_view != null:
		_banner_view.show()
		return
	var unit_id: String = Config.get_banner_id()
	if unit_id == "":
		return
	var ad_size: AdSize = AdSize.get_current_orientation_anchored_adaptive_banner_ad_size(AdSize.FULL_WIDTH)
	_banner_view = AdView.new(unit_id, ad_size, AdPosition.BOTTOM)
	_banner_view.ad_listener.on_ad_loaded = func():
		if _banner_view != null and _banner_wanted and not Shop.has_no_ads():
			_banner_view.show()
	_banner_view.load_ad(AdRequest.new())


func hide_banner() -> void:
	_banner_wanted = false
	if _banner_view != null:
		_banner_view.hide()


func destroy_banner() -> void:
	_banner_wanted = false
	if _banner_view != null:
		_banner_view.destroy()
		_banner_view = null


func _load_rewarded() -> void:
	var unit_id: String = Config.get_rewarded_id()
	if not _initialized or _loading_rewarded or _rewarded_ad != null or unit_id == "":
		return
	_loading_rewarded = true
	var cb := RewardedAdLoadCallback.new()
	cb.on_ad_loaded = func(ad: RewardedAd):
		_loading_rewarded = false
		_rewarded_retries = 0
		_rewarded_ad = ad
		rewarded_ready_changed.emit(true)
	cb.on_ad_failed_to_load = func(_err: LoadAdError):
		_loading_rewarded = false
		_rewarded_ad = null
		rewarded_ready_changed.emit(false)
		var delay: float = float(RETRY_DELAYS[mini(_rewarded_retries, RETRY_DELAYS.size() - 1)])
		_rewarded_retries += 1
		if is_inside_tree():
			get_tree().create_timer(delay).timeout.connect(_load_rewarded)
	RewardedAdLoader.new().load(unit_id, AdRequest.new(), cb)


func _load_interstitial() -> void:
	var unit_id: String = Config.get_interstitial_id()
	if not _initialized or _loading_interstitial or _interstitial_ad != null or Shop.has_no_ads() or unit_id == "":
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
		var delay: float = float(RETRY_DELAYS[mini(_interstitial_retries, RETRY_DELAYS.size() - 1)])
		_interstitial_retries += 1
		if is_inside_tree():
			get_tree().create_timer(delay).timeout.connect(_load_interstitial)
	InterstitialAdLoader.new().load(unit_id, AdRequest.new(), cb)


func show_rewarded(parent: Control, on_rewarded: Callable, on_cancelled: Callable = Callable()) -> void:
	if _rewarded_ad != null:
		var ad: RewardedAd = _rewarded_ad
		_rewarded_ad = null
		rewarded_ready_changed.emit(false)
		var earned: bool = false
		var reward_listener := OnUserEarnedRewardListener.new()
		reward_listener.on_user_earned_reward = func(_item: RewardedItem):
			earned = true
		ad.full_screen_content_callback.on_ad_dismissed_full_screen_content = func():
			ad.destroy()
			_load_rewarded()
			if earned:
				ad_shown.emit("rewarded")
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
			ad_shown.emit("rewarded_fallback")
			Firebase.log_event("ad_rewarded_completed", {"placement": "fallback"})
			if on_rewarded.is_valid():
				on_rewarded.call())
	elif on_cancelled.is_valid():
		on_cancelled.call()


func on_level_completed(level_number: int, on_done: Callable) -> void:
	if Shop.has_no_ads() or Config.get_interstitial_id() == "" or level_number < Config.INTERSTITIAL_MIN_LEVEL:
		if on_done.is_valid():
			on_done.call()
		return
	_levels_since_interstitial += 1
	if _levels_since_interstitial < Config.INTERSTITIAL_EVERY_N_LEVELS:
		if on_done.is_valid():
			on_done.call()
		return
	if _interstitial_ad != null:
		_levels_since_interstitial = 0
		var ad: InterstitialAd = _interstitial_ad
		_interstitial_ad = null
		ad.full_screen_content_callback.on_ad_dismissed_full_screen_content = func():
			ad.destroy()
			_load_interstitial()
			ad_shown.emit("interstitial")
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

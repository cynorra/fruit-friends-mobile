extends Node

# ==============================================================================
# Fruit Friends - Centralized App, AdMob & Backend Configuration
# ==============================================================================
const APP_VERSION := "1.0.17"
const PACKAGE_NAME := "com.zulphugarli.fruitfriends"

# Set to false and fill PRODUCTION IDs below before Play Store / App Store release
const USE_TEST_ADS := true

# Google official test Ad Unit IDs
const TEST_ANDROID_BANNER_ID := "ca-app-pub-3940256099942544/9214589741"
const TEST_ANDROID_INTERSTITIAL_ID := "ca-app-pub-3940256099942544/1033173712"
const TEST_ANDROID_REWARDED_ID := "ca-app-pub-3940256099942544/5224354917"

const TEST_IOS_BANNER_ID := "ca-app-pub-3940256099942544/2435281174"
const TEST_IOS_INTERSTITIAL_ID := "ca-app-pub-3940256099942544/4411468910"
const TEST_IOS_REWARDED_ID := "ca-app-pub-3940256099942544/1712485313"

# Production Ad Unit IDs (replace with your AdMob Console unit IDs)
const PROD_ANDROID_BANNER_ID := ""
const PROD_ANDROID_INTERSTITIAL_ID := ""
const PROD_ANDROID_REWARDED_ID := ""

const PROD_IOS_BANNER_ID := ""
const PROD_IOS_INTERSTITIAL_ID := ""
const PROD_IOS_REWARDED_ID := ""

# Ad frequency rules
const INTERSTITIAL_EVERY_N_LEVELS := 2
const INTERSTITIAL_MIN_LEVEL := 2

# Optional REST / Firebase Realtime Database backend base URL (no trailing slash)
# Example: "https://your-project-default-rtdb.firebaseio.com" or "https://api.yourdomain.com/v1"
# Leave empty ("") for offline-first mode (Firebase Analytics/Crashlytics still work via google-services.json)
const BACKEND_BASE_URL := ""
const BACKEND_API_KEY := ""


func get_banner_id() -> String:
	var is_ios: bool = OS.get_name() == "iOS"
	if USE_TEST_ADS:
		return TEST_IOS_BANNER_ID if is_ios else TEST_ANDROID_BANNER_ID
	var prod: String = PROD_IOS_BANNER_ID if is_ios else PROD_ANDROID_BANNER_ID
	return prod if prod != "" else (TEST_IOS_BANNER_ID if is_ios else TEST_ANDROID_BANNER_ID)


func get_interstitial_id() -> String:
	var is_ios: bool = OS.get_name() == "iOS"
	if USE_TEST_ADS:
		return TEST_IOS_INTERSTITIAL_ID if is_ios else TEST_ANDROID_INTERSTITIAL_ID
	var prod: String = PROD_IOS_INTERSTITIAL_ID if is_ios else PROD_ANDROID_INTERSTITIAL_ID
	return prod if prod != "" else (TEST_IOS_INTERSTITIAL_ID if is_ios else TEST_ANDROID_INTERSTITIAL_ID)


func get_rewarded_id() -> String:
	var is_ios: bool = OS.get_name() == "iOS"
	if USE_TEST_ADS:
		return TEST_IOS_REWARDED_ID if is_ios else TEST_ANDROID_REWARDED_ID
	var prod: String = PROD_IOS_REWARDED_ID if is_ios else PROD_ANDROID_REWARDED_ID
	return prod if prod != "" else (TEST_IOS_REWARDED_ID if is_ios else TEST_ANDROID_REWARDED_ID)

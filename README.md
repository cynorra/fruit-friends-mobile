# Fruit Friends (Godot 4.8 Mobile)

Cute fruit-sorting puzzle game built with **Godot 4.8** (`GL Compatibility` renderer) for Android.

- **Package ID:** `com.cynora.fruitfriends`
- **Store Title (ASO):** `Fruit Friends: Sort Puzzle` (TR: `Fruit Friends: Meyve Sıralama`) — see `store_listing/GOOGLE_PLAY_ASO.md`
- **Version:** `1.0.20` (`versionCode: 20`)
- **Min / Target SDK:** `24` / `36`
- **Languages:** EN, TR, AZ, RU, ES, PT, DE, FR

## Installed Plugins & Integrations

1. **Google Play Billing** (`addons/GodotGooglePlayBilling`, `billing-ktx:9.1.0`)
   - Managed via `Shop` autoload (`scripts/shop.gd`).
   - Products: `no_ads`, `starter_pack`, `coins_500`, `coins_1500`, `coins_4000`.
2. **Google AdMob** (`addons/admob` — Poing Studios v5.1.0 + Android v4.8.0 binaries)
   - Managed via `Ads` autoload (`scripts/ads.gd`).
   - Rewarded ads for extra box and hints; interstitial ads between levels (disabled automatically when `no_ads` is owned).
   - Currently configured with Google's official **test** App ID and Ad Unit IDs. Before releasing to Play Store, replace:
     - `admob/general/android/app_id` in `project.godot`
     - `ANDROID_REWARDED_ID` and `ANDROID_INTERSTITIAL_ID` in `scripts/ads.gd`
3. **Firebase** (`addons/godotx_firebase_*` — Core, Analytics, Crashlytics)
   - Managed via `Firebase` autoload (`scripts/firebase.gd`).
   - Tracks `level_start`, `level_end`, `in_app_purchase`, `ad_rewarded_completed`, and `ad_interstitial_shown`.
   - Place your Firebase Console `google-services.json` inside `android/build/google-services.json` before release builds.

## Building for Android

1. Open the project in **Godot 4.8** (`project.godot`).
2. Install the Android Build Template (`Project -> Install Android Build Template...`) and place `google-services.json` in `android/build/`.
3. Export using the **Android** (APK) or **Android AAB** preset in `export_presets.cfg`.
4. GitHub Actions CI (`.github/workflows/android-build.yml`) automatically builds a debug APK on push to `main` and increments `version/code` using `GITHUB_RUN_NUMBER`.

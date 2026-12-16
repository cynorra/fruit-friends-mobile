
class_name Art
extends RefCounted

const ITEMS: Array[Texture2D] = [
	preload("res://art/fruit/item_0.png"), preload("res://art/fruit/item_1.png"), 
	preload("res://art/fruit/item_2.png"), preload("res://art/fruit/item_3.png"), 
	preload("res://art/fruit/item_4.png"), preload("res://art/fruit/item_5.png"), 
	preload("res://art/fruit/item_6.png"), preload("res://art/fruit/item_7.png"), 
	preload("res://art/fruit/item_8.png"), preload("res://art/fruit/item_9.png"), 
	preload("res://art/fruit/item_10.png"), preload("res://art/fruit/item_11.png"), 
]
const BLINK: Array[Texture2D] = [
	preload("res://art/fruit/item_0_blink.png"), preload("res://art/fruit/item_1_blink.png"), 
	preload("res://art/fruit/item_2_blink.png"), preload("res://art/fruit/item_3_blink.png"), 
	preload("res://art/fruit/item_4_blink.png"), preload("res://art/fruit/item_5_blink.png"), 
	preload("res://art/fruit/item_6_blink.png"), preload("res://art/fruit/item_7_blink.png"), 
	preload("res://art/fruit/item_8_blink.png"), preload("res://art/fruit/item_9_blink.png"), 
	preload("res://art/fruit/item_10_blink.png"), preload("res://art/fruit/item_11_blink.png"), 
]
const SLEEPY: = preload("res://art/fruit/sleepy.png")
const BOX: = preload("res://art/fruit/box.png")
const BOX_LOCKED: = preload("res://art/fruit/box_locked.png")
const BACKGROUND: = preload("res://art/fruit/background.png")
const BACKGROUND_GAME: = preload("res://art/fruit/background_game.png")
const BTN_SHUFFLE: = preload("res://art/ui/btn_shuffle.png")
const BTN_SKINS: = preload("res://art/ui/btn_skins.png")

const BOX_SKINS: = {
	"wood": preload("res://art/fruit/box.png"), 
	"walnut": preload("res://art/skins/box_walnut.png"), 
	"white": preload("res://art/skins/box_white.png"), 
	"glass": preload("res://art/skins/box_glass.png"), 
}
const BG_SKINS: = {
	"sky": preload("res://art/fruit/background_game.png"), 
	"mint": preload("res://art/skins/bg_mint.png"), 
	"peach": preload("res://art/skins/bg_peach.png"), 
	"night": preload("res://art/skins/bg_night.png"), 
}
const COIN: = preload("res://art/ui/coin.png")
const SUNBURST: = preload("res://art/ui/sunburst.png")
const BAR: = preload("res://art/ui/bar.png")
const GLOW: = preload("res://art/ui/glow.png")
const MEDAL: = preload("res://art/ui/medal.png")
const LOCK: = preload("res://art/ui/lock.png")
const SPARKLE: = preload("res://art/ui/sparkle.png")
const ICE: = preload("res://art/ui/ice.png")
const SNOWFLAKE: = preload("res://art/ui/snowflake.png")
const TAG: = preload("res://art/ui/tag.png")
const BOARD: = preload("res://art/ui/board.png")
const ARROW_OUT: = preload("res://art/ui/arrow_out.png")
const SHOP_GIFT: = preload("res://art/ui/shop_gift.png")
const SHOP_NOADS: = preload("res://art/ui/shop_noads.png")
const SHOP_COINS: Array[Texture2D] = [preload("res://art/ui/shop_coins_1.png"), preload("res://art/ui/shop_coins_2.png"), preload("res://art/ui/shop_coins_3.png")]
const STAR: = preload("res://art/ui/star.png")
const STAR_EMPTY: = preload("res://art/ui/star_empty.png")
const PANEL: = preload("res://art/ui/panel.png")
const RIBBON: = preload("res://art/ui/ribbon.png")
const BTN_UNDO: = preload("res://art/ui/btn_undo.png")
const BTN_RESTART: = preload("res://art/ui/btn_restart.png")
const BTN_EXTRA: = preload("res://art/ui/btn_extra.png")
const BTN_LANG: = preload("res://art/ui/btn_lang.png")
const BTN_NEXT: = preload("res://art/ui/btn_next.png")
const BTN_HINT: = preload("res://art/ui/btn_hint.png")
const BTN_HOME: = preload("res://art/ui/btn_home.png")
const BTN_SETTINGS: = preload("res://art/ui/btn_settings.png")
const BTN_MUSIC: = preload("res://art/ui/btn_music.png")
const BTN_SOUND: = preload("res://art/ui/btn_sound.png")
const BTN_VIBRATE: = preload("res://art/ui/btn_vibrate.png")
const BTN_CLOSE: = preload("res://art/ui/btn_close.png")
const BTN_AD: = preload("res://art/ui/btn_ad.png")
const BTN_PLAY: = preload("res://art/ui/btn_play.png")
const LOGO: = preload("res://art/ui/logo.png")
const FONT: = preload("res://art/fonts/nunito_black.tres")

const SELECT_COLOR: = Color("#2bff7a")

const JUICE: Array[Color] = [
	Color("#ffe03b"), Color("#ff3150"), Color("#4d6bff"), Color("#7fdc4a"), 
	Color("#a659d6"), Color("#ff9a1f"), Color("#ff9fb0"), Color("#ff4f6d"), 
	Color("#8be03a"), Color("#e8173f"), Color("#ffc21f"), Color("#ff2fa8"), 
]

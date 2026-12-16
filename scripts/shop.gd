


extends Node

signal changed
signal purchase_done(product_id: String, ok: bool)

const PLUGIN: = "GodotGooglePlayBilling"

const PRODUCTS: = {
	"no_ads": {"price": "$2.99", "consumable": false}, 
	"starter_pack": {"price": "$4.99", "consumable": false}, 
	"coins_500": {"price": "$1.99", "consumable": true, "coins": 500}, 
	"coins_1500": {"price": "$4.99", "consumable": true, "coins": 1500}, 
	"coins_4000": {"price": "$9.99", "consumable": true, "coins": 4000}, 
}
const STARTER_COINS: = 1500
const STARTER_HINTS: = 10
const HINT_PACK: = 3
const HINT_PACK_COST: = 150
const EXTRA_BOX_COST: = 200
const MAX_EXTRA_BOXES: = 2
const SHUFFLE_COST: = 150

var _billing: Object = null
var _ready_ok: = false
var prices: = {}


func _ready() -> void :
	for id in PRODUCTS:
		prices[id] = PRODUCTS[id]["price"]
	if Engine.has_singleton(PLUGIN):
		_billing = Engine.get_singleton(PLUGIN)
		_billing.initPlugin()
		_billing.connect("connected", _on_connected)
		_billing.connect("disconnected", func(): _ready_ok = false)
		_billing.connect("connect_error", func(code, msg): push_warning("billing connect error %s %s" % [code, msg]))
		_billing.connect("query_product_details_response", _on_details)
		_billing.connect("query_purchases_response", _on_purchases)
		_billing.connect("on_purchase_updated", _on_purchases)
		_billing.startConnection()


func is_test_mode() -> bool:
	return _billing == null




func coins() -> int:
	return int(Sfx.get_save("economy", "coins", 100))


func hints() -> int:
	return int(Sfx.get_save("economy", "hints", 3))


func has_no_ads() -> bool:
	return bool(Sfx.get_save("economy", "no_ads", false))


func owns(product_id: String) -> bool:
	return bool(Sfx.get_save("owned", product_id, false))


func add_coins(n: int) -> void :
	Sfx.set_save("economy", "coins", coins() + n)
	changed.emit()


func add_hints(n: int) -> void :
	Sfx.set_save("economy", "hints", hints() + n)
	changed.emit()


func buy_hints_with_coins() -> bool:
	if coins() < HINT_PACK_COST:
		return false
	Sfx.set_save("economy", "coins", coins() - HINT_PACK_COST)
	add_hints(HINT_PACK)
	return true


func spend(n: int) -> bool:
	if coins() < n:
		return false
	Sfx.set_save("economy", "coins", coins() - n)
	changed.emit()
	return true



const SKINS: = {
	"box": [["wood", 0], ["walnut", 500], ["white", 800], ["glass", 1200]], 
	"bg": [["sky", 0], ["mint", 500], ["peach", 500], ["night", 1000]], 
}


func skin_owned(kind: String, id: String) -> bool:
	return SKINS[kind][0][0] == id or bool(Sfx.get_save("skins", kind + "_" + id, false))


func skin_selected(kind: String) -> String:
	return str(Sfx.get_save("skins", kind, SKINS[kind][0][0]))


func skin_cost(kind: String, id: String) -> int:
	for e in SKINS[kind]:
		if e[0] == id:
			return e[1]
	return 0


func use_skin(kind: String, id: String) -> bool:

	if not skin_owned(kind, id):
		if not spend(skin_cost(kind, id)):
			return false
		Sfx.set_save("skins", kind + "_" + id, true)
	Sfx.set_save("skins", kind, id)
	changed.emit()
	return true


func box_texture() -> Texture2D:
	return Art.BOX_SKINS.get(skin_selected("box"), Art.BOX)


func bg_texture() -> Texture2D:
	return Art.BG_SKINS.get(skin_selected("bg"), Art.BACKGROUND_GAME)




func buy(product_id: String) -> void :
	if not PRODUCTS[product_id]["consumable"] and owns(product_id):
		purchase_done.emit(product_id, false)
		return
	if _billing == null:

		_grant(product_id)
		purchase_done.emit(product_id, true)
		return
	if not _ready_ok:
		_billing.startConnection()
		purchase_done.emit(product_id, false)
		return
	var res: Dictionary = _billing.purchase(product_id, "", "", false)
	if int(res.get("response_code", 6)) != 0:
		purchase_done.emit(product_id, false)


func restore() -> void :
	if _billing and _ready_ok:
		_billing.queryPurchases("inapp", false)


func _grant(product_id: String) -> void :
	var p: Dictionary = PRODUCTS[product_id]
	Firebase.log_purchase(product_id, str(prices.get(product_id, p.get("price", ""))))
	if p["consumable"]:
		add_coins(int(p.get("coins", 0)))
		return
	if owns(product_id):
		return
	Sfx.set_save("owned", product_id, true)
	Sfx.set_save("economy", "no_ads", true)
	if product_id == "starter_pack":
		Sfx.set_save("economy", "coins", coins() + STARTER_COINS)
		Sfx.set_save("economy", "hints", hints() + STARTER_HINTS)
	changed.emit()




func _on_connected() -> void :
	_ready_ok = true
	_billing.queryProductDetails(PackedStringArray(PRODUCTS.keys()), "inapp")
	_billing.queryPurchases("inapp", false)


func _on_details(res: Dictionary) -> void :
	if int(res.get("response_code", 6)) != 0:
		return
	for d in res.get("product_details", []):
		var offers = d.get("one_time_purchase_offer_details_list")
		if offers and offers.size() > 0:
			prices[d["product_id"]] = offers[0].get("formatted_price", prices.get(d["product_id"], ""))
	changed.emit()


func _on_purchases(res: Dictionary) -> void :
	var code: = int(res.get("response_code", 6))
	if code != 0:
		purchase_done.emit("", false)
		return
	for p in res.get("purchases", []):
		if int(p.get("purchase_state", 0)) != 1:
			continue
		var token: String = p.get("purchase_token", "")
		for id in p.get("product_ids", []):
			if not PRODUCTS.has(id):
				continue
			if PRODUCTS[id]["consumable"]:

				if not bool(Sfx.get_save("tokens", token.md5_text(), false)):
					Sfx.set_save("tokens", token.md5_text(), true)
					_grant(id)
					purchase_done.emit(id, true)
				_billing.consumePurchase(token)
			else:
				var fresh: = not owns(id)
				_grant(id)
				if fresh:
					purchase_done.emit(id, true)
				if not bool(p.get("is_acknowledged", false)):
					_billing.acknowledgePurchase(token)

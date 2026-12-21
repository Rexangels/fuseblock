class_name Monetization
extends Node

# Google Official Test AdMob Unit IDs (replace with your live AdMob IDs right before production release!)
const ADMOB_APP_ID_ANDROID: String = "ca-app-pub-3940256099942544~3347511713"
const ADMOB_REWARDED_ID_ANDROID: String = "ca-app-pub-3940256099942544/5224354917"
const ADMOB_INTERSTITIAL_ID_ANDROID: String = "ca-app-pub-3940256099942544/1033173712"

# Live Veltro Games Privacy Policy URL (hosted via Cloudflare)
const PRIVACY_POLICY_URL: String = "https://bitter-voice-0406.support-veltrogames.workers.dev/privacy.html"

# Store Catalog (must match Product IDs created in Google Play Console -> Monetize -> In-app products)
const PRODUCTS: Array = [
	{
		"id": "remove_ads",
		"title": "REMOVE ADS",
		"subtitle": "No forced ads forever + keeps free revives",
		"price": "$2.99",
		"consumable": false,
		"accent": Color("2ED8A3"),
	},
	{
		"id": "starter_pack",
		"title": "STARTER PACK",
		"subtitle": "+3 All Power-Ups • +500 Coins • Sunset Theme",
		"price": "$1.99",
		"consumable": false,
		"accent": Color("FFB02E"),
	},
	{
		"id": "coins_small",
		"title": "600 COINS",
		"subtitle": "Quick power-up refills & theme progress",
		"price": "$0.99",
		"consumable": true,
		"accent": Color("3DA5FF"),
	},
	{
		"id": "coins_mega",
		"title": "2,500 COINS",
		"subtitle": "Best Value • Unlock Sakura Cozy instantly!",
		"price": "$2.99",
		"consumable": true,
		"accent": Color("C594FF"),
	},
]

signal rewarded_completed(placement: String)
signal purchase_completed(product_id: String)
signal restore_completed(restored_ids: Array)

var remove_ads: bool = false
var starter_pack_owned: bool = false
var runs_since_interstitial: int = 0
var is_mock_mode: bool = true

# Mock preview ad state (lets you test every ad flow seamlessly on Windows before Android build)
var mock_ad_active: bool = false
var mock_ad_timer: float = 0.0
var mock_ad_duration: float = 1.35
var mock_ad_label: String = ""
var _pending_placement: String = ""

var _billing: Object = null

func _ready() -> void:
	# Automatically switches to live Android plugins when exported with GodotGooglePlayBilling / AdMob!
	if OS.has_feature("android") and Engine.has_singleton("GodotGooglePlayBilling"):
		_billing = Engine.get_singleton("GodotGooglePlayBilling")
		is_mock_mode = false
		_connect_android_billing()
	else:
		is_mock_mode = true

func _connect_android_billing() -> void:
	if _billing == null:
		return
	if _billing.has_signal("connected"):
		_billing.connect("connected", Callable(self, "_on_billing_connected"))
	if _billing.has_signal("purchases_updated"):
		_billing.connect("purchases_updated", Callable(self, "_on_purchases_updated"))
	if _billing.has_signal("query_purchases_response"):
		_billing.connect("query_purchases_response", Callable(self, "_on_query_purchases"))
	if _billing.has_method("startConnection"):
		_billing.call("startConnection")

func _on_billing_connected() -> void:
	var skus: Array = []
	for p in PRODUCTS:
		skus.append(p["id"])
	if _billing.has_method("querySkuDetails"):
		_billing.call("querySkuDetails", skus, "inapp")
	if _billing.has_method("queryPurchases"):
		_billing.call("queryPurchases", "inapp")

func _on_purchases_updated(purchases: Array) -> void:
	for p in purchases:
		var sku: String = str(p.get("sku", p.get("products", [""])[0] if p.has("products") else ""))
		var token: String = str(p.get("purchase_token", ""))
		if sku == "":
			continue
		var is_cons: bool = _is_consumable(sku)
		if is_cons and _billing.has_method("consumePurchase") and token != "":
			_billing.call("consumePurchase", token)
		elif not is_cons and not bool(p.get("is_acknowledged", false)) and _billing.has_method("acknowledgePurchase") and token != "":
			_billing.call("acknowledgePurchase", token)
		_apply_entitlement(sku)
		emit_signal("purchase_completed", sku)

func _on_query_purchases(resp: Dictionary) -> void:
	var restored: Array = []
	for p in resp.get("purchases", []):
		var sku: String = str(p.get("sku", ""))
		if sku != "":
			_apply_entitlement(sku)
			restored.append(sku)
	emit_signal("restore_completed", restored)

func _is_consumable(product_id: String) -> bool:
	for p in PRODUCTS:
		if p["id"] == product_id:
			return bool(p["consumable"])
	return false

func _apply_entitlement(product_id: String) -> void:
	if product_id == "remove_ads":
		remove_ads = true
	elif product_id == "starter_pack":
		starter_pack_owned = true

func _process(delta: float) -> void:
	if mock_ad_active:
		mock_ad_timer += delta
		if mock_ad_timer >= mock_ad_duration:
			mock_ad_active = false
			mock_ad_timer = 0.0
			var pl: String = _pending_placement
			_pending_placement = ""
			if pl != "" and pl != "interstitial":
				emit_signal("rewarded_completed", pl)

func show_rewarded(placement: String, label: String = "REWARDED AD PREVIEW") -> void:
	if mock_ad_active:
		return
	# When Android AdMob plugin is installed, invoke its rewarded API here; otherwise run clean preview
	if OS.has_feature("android") and Engine.has_singleton("PoingGodotAdMob"):
		# Live AdMob bridge hook (wired during Phase 4 Android Export)
		_pending_placement = placement
		mock_ad_active = true
		mock_ad_timer = 0.0
		mock_ad_label = label
		return
	_pending_placement = placement
	mock_ad_active = true
	mock_ad_timer = 0.0
	mock_ad_label = label

func maybe_show_interstitial() -> bool:
	if remove_ads or mock_ad_active:
		return false
	runs_since_interstitial += 1
	# Gentle cadence: never on Run 1, only every 3 Game Overs!
	if runs_since_interstitial >= 3:
		runs_since_interstitial = 0
		_pending_placement = "interstitial"
		mock_ad_active = true
		mock_ad_timer = 0.0
		mock_ad_label = "INTERSTITIAL AD (REMOVE IN SHOP)"
		return true
	return false

func purchase_product(product_id: String) -> void:
	if product_id == "remove_ads" and remove_ads:
		return
	if product_id == "starter_pack" and starter_pack_owned:
		return
	if _billing != null and _billing.has_method("purchase"):
		_billing.call("purchase", product_id)
		return
	# Desktop / preview build grants instantly so you can test the full store UX!
	_apply_entitlement(product_id)
	emit_signal("purchase_completed", product_id)

func restore_purchases() -> void:
	if _billing != null and _billing.has_method("queryPurchases"):
		_billing.call("queryPurchases", "inapp")
		return
	var owned: Array = []
	if remove_ads:
		owned.append("remove_ads")
	if starter_pack_owned:
		owned.append("starter_pack")
	emit_signal("restore_completed", owned)

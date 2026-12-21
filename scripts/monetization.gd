class_name Monetization
extends Node

# Google Official Test AdMob Unit IDs (replace with your live AdMob IDs right before production release!)
const ADMOB_APP_ID_ANDROID: String = "ca-app-pub-3940256099942544~3347511713"
const ADMOB_REWARDED_ID_ANDROID: String = "ca-app-pub-3940256099942544/5224354917"
const ADMOB_INTERSTITIAL_ID_ANDROID: String = "ca-app-pub-3940256099942544/1033173712"

# Live Veltro Games Privacy Policy URL (hosted via Cloudflare)
const PRIVACY_POLICY_URL: String = "https://fuseblock.support-veltrogames.workers.dev/privacy.html"

# Store Catalog (must match exact Product IDs created in Google Play Console -> Monetize -> In-app products)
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
var billing_connected: bool = false
var localized_prices: Dictionary = {}

# Mock preview ad state (lets you test every ad flow seamlessly on Windows before live AdMob IDs)
var mock_ad_active: bool = false
var mock_ad_timer: float = 0.0
var mock_ad_duration: float = 1.35
var mock_ad_label: String = ""
var _pending_placement: String = ""

var _billing: BillingClient = null
var _processed_tokens: Dictionary = {}
var _pending_consume_tokens: Dictionary = {} # token -> product_id

func _ready() -> void:
	# Official GodotGooglePlayBilling v3.2.0 (Google Play Billing Library 8.3.0)
	if OS.has_feature("android") and Engine.has_singleton("GodotGooglePlayBilling"):
		_billing = BillingClient.new()
		add_child(_billing)
		is_mock_mode = false
		_billing.connected.connect(_on_billing_connected)
		_billing.disconnected.connect(_on_billing_disconnected)
		_billing.connect_error.connect(_on_billing_connect_error)
		_billing.query_product_details_response.connect(_on_product_details)
		_billing.query_purchases_response.connect(_on_query_purchases)
		_billing.on_purchase_updated.connect(_on_purchases_updated)
		_billing.consume_purchase_response.connect(_on_consume_response)
		_billing.acknowledge_purchase_response.connect(_on_acknowledge_response)
		_billing.start_connection()
	else:
		is_mock_mode = true

func get_display_price(product_id: String, fallback: String) -> String:
	if localized_prices.has(product_id) and str(localized_prices[product_id]) != "":
		return str(localized_prices[product_id])
	return fallback

func _on_billing_connected() -> void:
	billing_connected = true
	var skus := PackedStringArray()
	for p in PRODUCTS:
		skus.append(str(p["id"]))
	_billing.query_product_details(skus, BillingClient.ProductType.INAPP)
	_billing.query_purchases(BillingClient.ProductType.INAPP)

func _on_billing_disconnected() -> void:
	billing_connected = false

func _on_billing_connect_error(_code: int, _msg: String) -> void:
	billing_connected = false

func _on_product_details(response: Dictionary) -> void:
	if int(response.get("response_code", -1)) != BillingClient.BillingResponseCode.OK:
		return
	for item in response.get("product_details", []):
		if item is Dictionary:
			var pid: String = str(item.get("product_id", ""))
			var offer = item.get("one_time_purchase_offer_details", {})
			if offer is Dictionary and offer.has("formatted_price"):
				localized_prices[pid] = str(offer["formatted_price"])

func _extract_product_id(purchase: Dictionary) -> String:
	var pids = purchase.get("product_ids", [])
	if pids is Array and pids.size() > 0:
		return str(pids[0])
	if purchase.has("sku"):
		return str(purchase["sku"])
	return ""

func _handle_purchase(purchase: Dictionary, is_restore: bool) -> String:
	if int(purchase.get("purchase_state", 0)) != BillingClient.PurchaseState.PURCHASED:
		return ""
	var pid: String = _extract_product_id(purchase)
	var token: String = str(purchase.get("purchase_token", ""))
	if pid == "" or token == "":
		return ""

	if _is_consumable(pid):
		if not _processed_tokens.has(token):
			_pending_consume_tokens[token] = pid
			_billing.consume_purchase(token)
		return pid

	# Non-consumable: acknowledge promptly so Google Play never auto-refunds after 3 days!
	if not bool(purchase.get("is_acknowledged", false)):
		_billing.acknowledge_purchase(token)
	var already_owned: bool = (pid == "remove_ads" and remove_ads) or (pid == "starter_pack" and starter_pack_owned)
	_apply_entitlement(pid)
	if not is_restore and not _processed_tokens.has(token) and not already_owned:
		_processed_tokens[token] = true
		emit_signal("purchase_completed", pid)
	return pid

func _on_purchases_updated(response: Dictionary) -> void:
	if int(response.get("response_code", -1)) != BillingClient.BillingResponseCode.OK:
		return
	for p in response.get("purchases", []):
		if p is Dictionary:
			_handle_purchase(p, false)

func _on_consume_response(response: Dictionary) -> void:
	if int(response.get("response_code", -1)) != BillingClient.BillingResponseCode.OK:
		return
	var token: String = str(response.get("token", response.get("purchase_token", "")))
	if _pending_consume_tokens.has(token) and not _processed_tokens.has(token):
		var pid: String = str(_pending_consume_tokens[token])
		_pending_consume_tokens.erase(token)
		_processed_tokens[token] = true
		emit_signal("purchase_completed", pid)

func _on_acknowledge_response(_response: Dictionary) -> void:
	pass

func _on_query_purchases(response: Dictionary) -> void:
	var restored: Array = []
	if int(response.get("response_code", -1)) == BillingClient.BillingResponseCode.OK:
		for p in response.get("purchases", []):
			if p is Dictionary:
				var pid: String = _handle_purchase(p, true)
				if pid != "":
					restored.append(pid)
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
	_pending_placement = placement
	mock_ad_active = true
	mock_ad_timer = 0.0
	mock_ad_label = label

func maybe_show_interstitial() -> bool:
	if remove_ads or mock_ad_active:
		return false
	runs_since_interstitial += 1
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
	if _billing != null and billing_connected:
		_billing.purchase(product_id)
		return
	if _billing != null and not billing_connected:
		_billing.start_connection()
		return
	# Desktop preview build grants only after user confirms the test IAP modal
	_apply_entitlement(product_id)
	emit_signal("purchase_completed", product_id)

func restore_purchases() -> void:
	if _billing != null and billing_connected:
		_billing.query_purchases(BillingClient.ProductType.INAPP)
		return
	var owned: Array = []
	if remove_ads:
		owned.append("remove_ads")
	if starter_pack_owned:
		owned.append("starter_pack")
	emit_signal("restore_completed", owned)

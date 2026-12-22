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

# Retention-safe interstitial guardrails (shields Session-1 FTUE & limits ad shock)
const GRACE_SESSIONS: int = 1
const GRACE_RUNS_IN_SESSION: int = 2
const MIN_FIRST_AD_SEC: int = 90
const INTERSTITIAL_COOLDOWN_SEC: int = 150
const MAX_INTERSTITIALS_PER_SESSION: int = 2
const AD_EXIT_WINDOW_MS: int = 15000

signal rewarded_completed(placement: String)
signal purchase_completed(product_id: String)
signal restore_completed(restored_ids: Array)
signal ad_impression_gated(action: String, session_sec: int, run_num: int)
signal ad_exit_detected(ad_type: String, placement: String, elapsed_ms: int)
signal rv_funnel_event(stage: String, placement: String)
signal iap_entitlement_event(sku: String, state: String, ads_suppressed: int)

var remove_ads: bool = false
var starter_pack_owned: bool = false
var runs_since_interstitial: int = 0
var session_count: int = 1
var runs_completed_this_session: int = 0
var interstitials_shown_this_session: int = 0
var session_start_ms: int = 0
var last_interstitial_ms: int = -9999999
var last_ad_closed_ms: int = -9999999
var last_ad_type: String = ""
var last_ad_placement: String = ""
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
	session_start_ms = Time.get_ticks_msec()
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

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		on_app_paused()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		# Re-verify Play Billing entitlements on resume so remove_ads never lags behind.
		if _billing != null and billing_connected:
			_billing.query_purchases(BillingClient.ProductType.INAPP)

func set_session_count(count: int) -> void:
	session_count = maxi(1, count)

func set_entitlement_remove_ads(owned: bool, source: String = "sync") -> void:
	remove_ads = owned
	if owned:
		# Immediately cancel any pending/active interstitial so paying users never see an ad leak.
		if mock_ad_active and _pending_placement == "interstitial":
			mock_ad_active = false
			mock_ad_timer = 0.0
			_pending_placement = ""
	emit_signal("iap_entitlement_event", "remove_ads", source, 1 if remove_ads else 0)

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
	_apply_entitlement(pid, "restore" if is_restore else "purchase")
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
		emit_signal("iap_entitlement_event", pid, "consumed", 1 if remove_ads else 0)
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

func _apply_entitlement(product_id: String, source: String = "purchase") -> void:
	if product_id == "remove_ads":
		set_entitlement_remove_ads(true, source)
	elif product_id == "starter_pack":
		starter_pack_owned = true
		emit_signal("iap_entitlement_event", product_id, source, 1 if remove_ads else 0)
	else:
		emit_signal("iap_entitlement_event", product_id, source, 1 if remove_ads else 0)

func _process(delta: float) -> void:
	if mock_ad_active:
		mock_ad_timer += delta
		if mock_ad_timer >= mock_ad_duration:
			finish_active_ad(Time.get_ticks_msec())

func finish_active_ad(now_ms: int = -1) -> void:
	if not mock_ad_active:
		return
	var now: int = Time.get_ticks_msec() if now_ms < 0 else now_ms
	mock_ad_active = false
	mock_ad_timer = 0.0
	var pl: String = _pending_placement
	_pending_placement = ""
	last_ad_closed_ms = now
	last_ad_type = "interstitial" if pl == "interstitial" else "rewarded"
	last_ad_placement = pl
	if pl != "" and pl != "interstitial":
		emit_signal("rv_funnel_event", "complete", pl)
		emit_signal("rewarded_completed", pl)

func on_app_paused(now_ms: int = -1) -> void:
	if last_ad_closed_ms < 0:
		return
	var now: int = Time.get_ticks_msec() if now_ms < 0 else now_ms
	var dt: int = now - last_ad_closed_ms
	if dt >= 0 and dt <= AD_EXIT_WINDOW_MS:
		emit_signal("ad_exit_detected", last_ad_type, last_ad_placement, dt)
		last_ad_closed_ms = -9999999

func track_rv_offer(placement: String) -> void:
	emit_signal("rv_funnel_event", "offer", placement)

func show_rewarded(placement: String, label: String = "REWARDED AD PREVIEW") -> void:
	if mock_ad_active:
		return
	_pending_placement = placement
	mock_ad_active = true
	mock_ad_timer = 0.0
	mock_ad_label = label
	emit_signal("rv_funnel_event", "start", placement)

func can_show_interstitial(is_natural_break: bool = true, now_ms: int = -1) -> String:
	var now: int = Time.get_ticks_msec() if now_ms < 0 else now_ms
	if remove_ads:
		return "blocked_iap"
	if mock_ad_active:
		return "blocked_active"
	if not is_natural_break:
		return "blocked_mid_play"
	if session_count <= GRACE_SESSIONS:
		return "blocked_grace_session"
	if runs_completed_this_session < GRACE_RUNS_IN_SESSION:
		return "blocked_grace_runs"
	if (now - session_start_ms) < MIN_FIRST_AD_SEC * 1000:
		return "blocked_first_delay"
	if last_interstitial_ms >= 0 and (now - last_interstitial_ms) < INTERSTITIAL_COOLDOWN_SEC * 1000:
		return "blocked_cooldown"
	if interstitials_shown_this_session >= MAX_INTERSTITIALS_PER_SESSION:
		return "blocked_session_cap"
	return "allow"

func maybe_show_interstitial(is_natural_break: bool = true, now_ms: int = -1) -> bool:
	var now: int = Time.get_ticks_msec() if now_ms < 0 else now_ms
	runs_completed_this_session += 1
	runs_since_interstitial += 1
	var decision: String = can_show_interstitial(is_natural_break, now)
	var session_sec: int = maxi(0, int((now - session_start_ms) / 1000.0))
	emit_signal("ad_impression_gated", "shown" if decision == "allow" else decision, session_sec, runs_completed_this_session)
	if decision != "allow":
		return false
	runs_since_interstitial = 0
	last_interstitial_ms = now
	interstitials_shown_this_session += 1
	_pending_placement = "interstitial"
	mock_ad_active = true
	mock_ad_timer = 0.0
	mock_ad_label = "INTERSTITIAL AD (REMOVE IN SHOP)"
	return true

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
	_apply_entitlement(product_id, "purchase")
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

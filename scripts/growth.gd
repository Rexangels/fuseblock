extends RefCounted

const BASE := "https://fuseblock.support-veltrogames.workers.dev/challenge.html"
const PATH := "user://growth.cfg"
const SOURCES := ["player","tiktok","youtube","instagram","organic","google-play"]
var bridge
var log_node
var config := ConfigFile.new()
var path := PATH
var timer := 0.0
var target := -1
var target_date := ""
var pending := {}
var busy := false

func setup(logger, returning: bool, storage := PATH) -> void:
	log_node = logger
	path = storage
	config.load(path)
	if Engine.has_singleton("FuseGrowth"):
		bridge = Engine.get_singleton("FuseGrowth")
	if not config.has_section_key("install","day"):
		config.set_value("install","day",Time.get_date_string_from_system(true))
		config.set_value("install","existing",returning)
		config.save(path)
		logger.track("tracking_started" if returning else "first_open",{"cohort":config.get_value("install","day")})
	if bridge != null and not config.has_section_key("install","source"):
		bridge.fetchReferral()

func poll(g, delta: float) -> void:
	if bridge == null:
		return
	timer -= delta
	if timer > 0:
		return
	timer = 0.5
	var raw: String = bridge.takeReferral()
	if raw != "":
		accept(raw,true)
	var link: String = bridge.takeLink()
	if link.begins_with("fuseblock://challenge?"):
		accept(link.get_slice("?",1),false)
	if not pending.is_empty() and g.state == g.State.TITLE and not g.splash_active:
		var request := pending
		pending = {}
		if request.day == GameData.get_today_key():
			target_date = request.day
			target = request.score
			log_node.track("challenge_started",request)
			g._start_daily_challenge(false)
		else:
			g.motion.notify_reward("New daily puzzle","That challenge has ended")

static func parse(raw: String) -> Dictionary:
	var values := {}
	for pair in raw.split("&"):
		var key := pair.get_slice("=",0)
		if key in ["utm_source","utm_campaign","ref","day","score"]:
			values[key] = pair.get_slice("=",1).uri_decode()
	var source: String = values.get("utm_source","organic")
	if not source in SOURCES:
		source = "other"
	var campaign: String = values.get("utm_campaign","")
	var token: String = values.get("ref","")
	var day: String = values.get("day","")
	var score: String = values.get("score","")
	var regex := RegEx.new()
	regex.compile("^[a-z0-9_-]{1,40}$")
	if regex.search(campaign) == null:
		campaign = ""
	regex.compile("^[a-f0-9]{16}$")
	if regex.search(token) == null:
		token = ""
	regex.compile("^[0-9]{4}-[0-9]{2}-[0-9]{2}$")
	if regex.search(day) == null:
		day = ""
	regex.compile("^[0-9]{1,10}$")
	return {"source":source,"campaign":campaign,"invite":token,"day":day,"score":int(score) if regex.search(score) != null else 0}

func accept(raw: String, install: bool) -> void:
	var data := parse(raw)
	if install:
		if config.has_section_key("install","source"):
			return
		for key in ["source","campaign","invite"]:
			config.set_value("install",key,data[key])
		config.save(path)
		log_node.track("install_attributed",data)
	else:
		log_node.track("link_open",data)
	if data.campaign == "daily" and data.day != "" and data.invite != "":
		pending = data

func played(event: Dictionary, daily: bool, today := Time.get_date_string_from_system(true)) -> void:
	var changed := false
	var context := {"mode":"daily" if daily else "classic","source":config.get_value("install","source","unknown"),
		"campaign":config.get_value("install","campaign",""),"cohort":config.get_value("install","day",today),
		"existing":config.get_value("install","existing",false)}
	if config.get_value("play","last","") != today:
		context["age_days"] = GameData.date_key_delta_days(context.cohort,today)
		context["play_day"] = today
		config.set_value("play","last",today)
		log_node.track("active_day",context)
		changed = true
	for key in ["moves","fusions","novas","fever"]:
		if event.get(key,0) > 0 and not config.has_section_key("first",key):
			config.set_value("first",key,true)
			log_node.track({"moves":"first_placement","fusions":"first_fusion","novas":"first_nova","fever":"first_fever"}[key],context)
			changed = true
	if changed:
		config.save(path)

static func query(daily: bool, score: int, token: String) -> String:
	var campaign := "daily" if daily else "classic"
	var value := "utm_source=player&utm_medium=share&utm_campaign=%s&ref=%s&score=%d" % [campaign,token,score]
	return value+"&day="+GameData.get_today_key() if daily else value

func share(g, daily: bool) -> void:
	if busy:
		return
	busy = true
	var token := Crypto.new().generate_random_bytes(8).hex_encode()
	var stage: int = g.stage_clear_num if g.state == g.State.STAGE_CLEAR else g.stage
	var run := {"score":g.score,"stage":stage,"daily":daily,"combo":maxi(1,g.best_combo),"fusions":g.total_fuses,"novas":g.total_novas}
	var link := BASE+"?"+query(daily,run.score,token)
	var text := "I scored %s in FuseBlock%s. Can you beat it?\n%s" % [g.Ui.number(run.score)," Daily" if daily else "",link]
	var data := {"invite":token,"mode":"daily" if daily else "classic"}
	log_node.track("share_requested",data)
	var png := PackedByteArray()
	if DisplayServer.get_name() != "headless":
		png = await preload("res://scripts/score_card.gd").capture(g,run)
	var sent: bool = bridge != null and bridge.shareCard(png,text)
	if not sent and bridge != null and not png.is_empty():
		sent = bridge.shareCard(PackedByteArray(),text)
	if sent:
		log_node.track("share_sheet_open",data)
	else:
		DisplayServer.clipboard_set(text)
		if not png.is_empty():
			var file := FileAccess.open("user://FuseBlock-score.png",FileAccess.WRITE)
			if file:
				file.store_buffer(png)
				file.close()
		g._show_shop_toast("Score link copied")
		log_node.track("share_link_copied",data)
	busy = false

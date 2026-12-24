class_name Analytics
extends Node

# Anonymous Gameplay Funnel Telemetry & Error Monitoring (Local JSONL + Sentry v2 Envelope API).
# Zero PII — uses a random local anonymous install ID; tracks only gameplay KPIs & errors.
# Safe for Android/Desktop with zero native GDExtension binary bloat!

const LOG_PATH: String = "user://analytics_log.jsonl"
const ANON_ID_PATH: String = "user://anon_id.txt"
const MAX_RECENT_EVENTS: int = 200
const MAX_BREADCRUMBS: int = 30
const FLUSH_BATCH_SIZE: int = 6
const FLUSH_INTERVAL_SEC: float = 12.0

# Public Sentry Client DSN for Veltro Games -> FuseBlock (EU/DE ingest)
const SENTRY_DSN: String = "https://b5f4bd371b43db248413c48c6ee1e365@o4512646419775488.ingest.de.sentry.io/4512646453067856"
const SENTRY_RELEASE: String = "fuseblock@1.1.1"
const SENTRY_SDK_NAME: String = "fuseblock.godot"
const SENTRY_SDK_VERSION: String = "1.1.0"

const IMMEDIATE_FLUSH_EVENTS: PackedStringArray = [
	"session_ready",
	"stage_complete",
	"daily_complete",
	"game_over",
	"iap_bought",
	"ad_watched",
	"ad_exit_signal",
]

signal sentry_request_completed(status_code: int, kind: String)

var log_path: String = LOG_PATH
var session_id: String = ""
var anon_id: String = ""
var session_trace_id: String = ""
var event_count: int = 0
var recent_events: Array[Dictionary] = []

var remote_enabled: bool = false
var sentry_env: String = "production"
var _dsn_cfg: Dictionary = {}
var _pending_logs: Array[Dictionary] = []
var _breadcrumbs: Array[Dictionary] = []
var _flush_timer: float = 0.0
var _http: HTTPRequest = null
var _http_busy: bool = false
var _send_queue: Array[Dictionary] = [] # { "body": String, "kind": String }

func _ready() -> void:
	session_id = "%d_%d" % [Time.get_unix_time_from_system(), randi() % 99999]
	session_trace_id = _gen_hex_id(32)
	anon_id = _load_or_create_anon_id()
	sentry_env = "debug" if OS.is_debug_build() else "production"
	_dsn_cfg = parse_dsn(SENTRY_DSN)
	# Never send live network traffic during automated headless CI/unit tests
	remote_enabled = (DisplayServer.get_name() != "headless") and not _dsn_cfg.is_empty()

	_http = HTTPRequest.new()
	_http.timeout = 8.0
	_http.request_completed.connect(_on_http_completed)
	add_child(_http)

	track("session_start", { "os": OS.get_name(), "version": "1.1.1" })

func _process(delta: float) -> void:
	if not remote_enabled or _pending_logs.is_empty():
		return
	_flush_timer += delta
	if _flush_timer >= FLUSH_INTERVAL_SEC:
		_flush_timer = 0.0
		flush()

static func parse_dsn(dsn: String) -> Dictionary:
	# Format: https://<public_key>@<host>/<project_id>
	var clean: String = dsn.strip_edges()
	var scheme_sep: int = clean.find("://")
	if scheme_sep == -1:
		return {}
	var scheme: String = clean.substr(0, scheme_sep)
	var rest: String = clean.substr(scheme_sep + 3)
	var at_idx: int = rest.find("@")
	if at_idx == -1:
		return {}
	var pub_key: String = rest.substr(0, at_idx)
	var host_path: String = rest.substr(at_idx + 1)
	var slash_idx: int = host_path.rfind("/")
	if slash_idx == -1:
		return {}
	var host: String = host_path.substr(0, slash_idx)
	var project_id: String = host_path.substr(slash_idx + 1)
	if pub_key == "" or host == "" or project_id == "":
		return {}
	return {
		"dsn": clean,
		"key": pub_key,
		"host": host,
		"project_id": project_id,
		"envelope_url": "%s://%s/api/%s/envelope/" % [scheme, host, project_id],
		"auth_header": "Sentry sentry_version=7, sentry_client=%s/%s, sentry_key=%s" % [SENTRY_SDK_NAME, SENTRY_SDK_VERSION, pub_key],
	}

func _gen_hex_id(length: int = 32) -> String:
	const HEX: String = "0123456789abcdef"
	var out: String = ""
	for _i in range(length):
		out += HEX[randi() % 16]
	return out

func _iso_utc_now() -> String:
	var dt: Dictionary = Time.get_datetime_dict_from_system(true)
	return "%04d-%02d-%02dT%02d:%02d:%02dZ" % [
		int(dt["year"]), int(dt["month"]), int(dt["day"]),
		int(dt["hour"]), int(dt["minute"]), int(dt["second"]),
	]

func _load_or_create_anon_id() -> String:
	if FileAccess.file_exists(ANON_ID_PATH):
		var rf := FileAccess.open(ANON_ID_PATH, FileAccess.READ)
		if rf != null:
			var existing: String = rf.get_as_text().strip_edges()
			rf.close()
			if existing.length() >= 12:
				return existing
	var fresh: String = "anon_" + _gen_hex_id(16)
	var wf := FileAccess.open(ANON_ID_PATH, FileAccess.WRITE)
	if wf != null:
		wf.store_string(fresh)
		wf.close()
	return fresh

func _sanitize_params(params: Dictionary) -> Dictionary:
	# Keep parameters strictly to primitives (int, float, String).
	var clean: Dictionary = {}
	for k in params.keys():
		var key: String = str(k)
		var v = params[k]
		match typeof(v):
			TYPE_INT, TYPE_FLOAT, TYPE_STRING:
				clean[key] = v
			TYPE_BOOL:
				clean[key] = 1 if v else 0
			_:
				clean[key] = str(v)
	return clean

func _to_sentry_log_attributes(event_name: String, clean_params: Dictionary) -> Dictionary:
	var attrs: Dictionary = {
		"event": { "value": event_name, "type": "string" },
		"session_id": { "value": session_id, "type": "string" },
		"anon_id": { "value": anon_id, "type": "string" },
		"os": { "value": OS.get_name(), "type": "string" },
		"sentry.release": { "value": SENTRY_RELEASE, "type": "string" },
		"sentry.environment": { "value": sentry_env, "type": "string" },
	}
	for k in clean_params.keys():
		var key: String = str(k)
		var v = clean_params[k]
		match typeof(v):
			TYPE_INT:
				attrs[key] = { "value": v, "type": "integer" }
			TYPE_FLOAT:
				attrs[key] = { "value": v, "type": "double" }
			TYPE_BOOL:
				attrs[key] = { "value": v, "type": "boolean" }
			_:
				attrs[key] = { "value": str(v), "type": "string" }
	return attrs

func track(event_name: String, params: Dictionary = {}) -> void:
	event_count += 1
	var now_ts: float = Time.get_unix_time_from_system()
	var clean_params: Dictionary = _sanitize_params(params)
	var payload: Dictionary = {
		"ts": now_ts,
		"sid": session_id,
		"event": event_name,
		"data": clean_params,
	}
	recent_events.append(payload)
	if recent_events.size() > MAX_RECENT_EVENTS:
		recent_events.pop_front()

	# Record breadcrumb so any subsequent error report includes the full gameplay trail
	_breadcrumbs.append({
		"timestamp": now_ts,
		"category": "gameplay",
		"message": event_name,
		"data": clean_params,
		"level": "info",
	})
	if _breadcrumbs.size() > MAX_BREADCRUMBS:
		_breadcrumbs.pop_front()

	# Local JSONL append (instant offline debug log)
	if log_path != "":
		var line: String = JSON.stringify(payload)
		var f: FileAccess
		if FileAccess.file_exists(log_path):
			f = FileAccess.open(log_path, FileAccess.READ_WRITE)
			if f != null:
				f.seek_end()
				f.store_line(line)
				f.close()
		else:
			f = FileAccess.open(log_path, FileAccess.WRITE)
			if f != null:
				f.store_line(line)
				f.close()

	# Queue Sentry v2 Structured Log item
	_pending_logs.append({
		"timestamp": now_ts,
		"level": "info",
		"severity_number": 9,
		"trace_id": session_trace_id,
		"body": event_name,
		"attributes": _to_sentry_log_attributes(event_name, clean_params),
	})

	if remote_enabled and (_pending_logs.size() >= FLUSH_BATCH_SIZE or IMMEDIATE_FLUSH_EVENTS.has(event_name)):
		flush()

func capture_error(message: String, extra: Dictionary = {}, level: String = "error") -> void:
	var clean_extra: Dictionary = _sanitize_params(extra)
	var env_body: String = build_error_envelope(message, clean_extra, level)
	if remote_enabled and env_body != "":
		_enqueue_envelope(env_body, "event")

func build_logs_envelope(items: Array) -> String:
	if items.is_empty() or _dsn_cfg.is_empty():
		return ""
	var env_hdr: String = JSON.stringify({
		"dsn": _dsn_cfg["dsn"],
		"sent_at": _iso_utc_now(),
		"sdk": { "name": SENTRY_SDK_NAME, "version": SENTRY_SDK_VERSION },
	})
	var payload_str: String = JSON.stringify({ "items": items })
	var item_hdr: String = JSON.stringify({
		"type": "log",
		"item_count": items.size(),
		"content_type": "application/vnd.sentry.items.log+json",
		"length": payload_str.to_utf8_buffer().size(),
	})
	return "%s\n%s\n%s\n" % [env_hdr, item_hdr, payload_str]

func build_error_envelope(message: String, extra: Dictionary = {}, level: String = "error") -> String:
	if _dsn_cfg.is_empty():
		return ""
	var event_id: String = _gen_hex_id(32)
	var env_hdr: String = JSON.stringify({
		"event_id": event_id,
		"dsn": _dsn_cfg["dsn"],
		"sent_at": _iso_utc_now(),
		"sdk": { "name": SENTRY_SDK_NAME, "version": SENTRY_SDK_VERSION },
	})
	var event_payload: Dictionary = {
		"event_id": event_id,
		"timestamp": Time.get_unix_time_from_system(),
		"platform": "other",
		"level": level,
		"release": SENTRY_RELEASE,
		"environment": sentry_env,
		"message": { "formatted": message },
		"tags": {
			"os": OS.get_name(),
			"session_id": session_id,
		},
		"extra": extra,
		"user": { "id": anon_id },
		"breadcrumbs": { "values": _breadcrumbs.duplicate(true) },
		"sdk": { "name": SENTRY_SDK_NAME, "version": SENTRY_SDK_VERSION },
	}
	var payload_str: String = JSON.stringify(event_payload)
	var item_hdr: String = JSON.stringify({
		"type": "event",
		"content_type": "application/json",
		"length": payload_str.to_utf8_buffer().size(),
	})
	return "%s\n%s\n%s\n" % [env_hdr, item_hdr, payload_str]

func flush() -> void:
	_flush_timer = 0.0
	if _pending_logs.is_empty():
		return
	var batch: Array[Dictionary] = _pending_logs.duplicate(true)
	_pending_logs.clear()
	if not remote_enabled:
		return
	var env_body: String = build_logs_envelope(batch)
	if env_body != "":
		_enqueue_envelope(env_body, "log")

func _enqueue_envelope(body: String, kind: String) -> void:
	if _send_queue.size() >= 12:
		_send_queue.pop_front()
	_send_queue.append({ "body": body, "kind": kind })
	_pump_http_queue()

func _pump_http_queue() -> void:
	if _http_busy or _send_queue.is_empty() or _http == null or not is_inside_tree() or _dsn_cfg.is_empty():
		return
	var next_item: Dictionary = _send_queue.pop_front()
	_http_busy = true
	_http.set_meta("kind", next_item["kind"])
	var headers := PackedStringArray([
		"Content-Type: application/x-sentry-envelope",
		"X-Sentry-Auth: " + str(_dsn_cfg["auth_header"]),
	])
	var err: Error = _http.request(str(_dsn_cfg["envelope_url"]), headers, HTTPClient.METHOD_POST, str(next_item["body"]))
	if err != OK:
		_http_busy = false
		sentry_request_completed.emit(-1, str(next_item["kind"]))
		_pump_http_queue()

func _on_http_completed(_result: int, response_code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	var kind: String = str(_http.get_meta("kind", "log")) if _http != null else "log"
	_http_busy = false
	sentry_request_completed.emit(response_code, kind)
	_pump_http_queue()

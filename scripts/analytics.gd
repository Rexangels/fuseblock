class_name Analytics
extends Node

# Lightweight anonymous funnel telemetry (stores JSONL locally; ready for GameAnalytics / Firebase SDK hook).
# Zero PII — tracks only gameplay KPIs: D1/D7 retention sessions, stage drop-off, ad opt-in, and IAP funnel.

const LOG_PATH: String = "user://analytics_log.jsonl"
const MAX_RECENT_EVENTS: int = 200

var log_path: String = LOG_PATH
var session_id: String = ""
var event_count: int = 0
var recent_events: Array[Dictionary] = []

func _ready() -> void:
	session_id = "%d_%d" % [Time.get_unix_time_from_system(), randi() % 99999]
	track("session_start", { "os": OS.get_name(), "version": "1.0.0" })

func _sanitize_params(params: Dictionary) -> Dictionary:
	# Keep parameters strictly to Firebase-compatible primitives (int, float, String).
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

func track(event_name: String, params: Dictionary = {}) -> void:
	event_count += 1
	var clean_params: Dictionary = _sanitize_params(params)
	var payload: Dictionary = {
		"ts": Time.get_unix_time_from_system(),
		"sid": session_id,
		"event": event_name,
		"data": clean_params,
	}
	recent_events.append(payload)
	if recent_events.size() > MAX_RECENT_EVENTS:
		recent_events.pop_front()
	if log_path == "":
		return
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

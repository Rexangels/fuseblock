class_name Analytics
extends Node

# Lightweight anonymous funnel telemetry (stores JSONL locally; ready for GameAnalytics / Firebase SDK hook).
# Zero PII — tracks only gameplay KPIs: D1/D7 retention sessions, stage drop-off, ad opt-in, and IAP funnel.

const LOG_PATH: String = "user://analytics_log.jsonl"
var session_id: String = ""
var event_count: int = 0

func _ready() -> void:
	session_id = "%d_%d" % [Time.get_unix_time_from_system(), randi() % 99999]
	track("session_start", { "os": OS.get_name(), "version": "1.0.0" })

func track(event_name: String, params: Dictionary = {}) -> void:
	event_count += 1
	var payload: Dictionary = {
		"ts": Time.get_unix_time_from_system(),
		"sid": session_id,
		"event": event_name,
		"data": params,
	}
	var line: String = JSON.stringify(payload)
	var f: FileAccess
	if FileAccess.file_exists(LOG_PATH):
		f = FileAccess.open(LOG_PATH, FileAccess.READ_WRITE)
		if f != null:
			f.seek_end()
			f.store_line(line)
			f.close()
	else:
		f = FileAccess.open(LOG_PATH, FileAccess.WRITE)
		if f != null:
			f.store_line(line)
			f.close()

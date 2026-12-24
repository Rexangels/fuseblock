class_name SaveManager
extends RefCounted

# Dedicated atomic persistence manager separating:
#   1. Profile & meta-progression ([stats], [economy], [retention], [monet], [settings], [tips])
#   2. Classic active run ([run]) — NEVER touched by Shop, Title, or Daily Challenge!
#   3. Daily Challenge active run ([daily_run]) — keyed by calendar date so phone calls never lose progress.

static func load_config(save_path: String) -> ConfigFile:
	var cfg := ConfigFile.new()
	cfg.load(save_path)
	return cfg

static func write_atomic(cfg: ConfigFile, save_path: String, tmp_path: String) -> int:
	var tmp_err: int = cfg.save(tmp_path)
	if tmp_err == OK:
		var ren_err: int = DirAccess.rename_absolute(
			ProjectSettings.globalize_path(tmp_path),
			ProjectSettings.globalize_path(save_path)
		)
		if ren_err == OK:
			return OK
	return cfg.save(save_path)

static func apply_profile_to_cfg(cfg: ConfigFile, profile: Dictionary) -> void:
	for key in ["stage_ratings","tried_worlds","trial_world","trial_left"]:
		if profile.has(key):
			cfg.set_value("economy",key,profile[key])
	if profile.has("progression"):
		cfg.set_value("progression", "data", profile.progression)
	cfg.set_value("stats", "best_score", int(profile.get("best_score", 0)))
	cfg.set_value("stats", "best_stage", int(profile.get("best_stage", 1)))
	cfg.set_value("stats", "session_count", int(profile.get("session_count", 0)))
	cfg.set_value("stats", "has_fired_first_nova", bool(profile.get("has_fired_first_nova", false)))
	cfg.set_value("economy", "coins", int(profile.get("coins", 25)))
	cfg.set_value("economy", "smash_count", int(profile.get("smash_count", 2)))
	cfg.set_value("economy", "bomb_count", int(profile.get("bomb_count", 2)))
	cfg.set_value("economy", "shuffle_count", int(profile.get("shuffle_count", 2)))
	cfg.set_value("economy", "theme_id", str(profile.get("theme_id", "midnight")))
	cfg.set_value("economy", "unlocked_themes", profile.get("unlocked_themes", ["midnight"]))
	cfg.set_value("retention", "last_login_date", str(profile.get("last_login_date", "")))
	cfg.set_value("retention", "login_streak", int(profile.get("login_streak", 0)))
	cfg.set_value("retention", "daily_completed_date", str(profile.get("daily_completed_date", "")))
	cfg.set_value("retention", "daily_streak", int(profile.get("daily_streak", 0)))
	cfg.set_value("retention", "streak_freezes", int(profile.get("streak_freezes", 1)))
	cfg.set_value("retention", "days_toward_freeze", int(profile.get("days_toward_freeze", 0)))
	cfg.set_value("monet", "remove_ads", bool(profile.get("remove_ads", false)))
	cfg.set_value("monet", "starter_pack_owned", bool(profile.get("starter_pack_owned", false)))
	cfg.set_value("settings", "tutorial_done", bool(profile.get("tutorial_done", false)))
	cfg.set_value("settings","graphics",int(profile.get("graphics",0)))
	cfg.set_value("settings", "reduced_motion", bool(profile.get("reduced_motion", false)))
	cfg.set_value("settings", "muted", bool(profile.get("muted", false)))
	cfg.set_value("settings", "music", bool(profile.get("music", true)))
	cfg.set_value("settings", "haptics", bool(profile.get("haptics", true)))
	cfg.set_value("settings", "colorblind_mode", bool(profile.get("colorblind_mode", false)))
	cfg.set_value("tips", "seen", profile.get("seen_tips", {}))

static func _apply_run_dict(cfg: ConfigFile, section: String, run_data: Dictionary) -> void:
	if cfg.has_section(section):
		cfg.erase_section(section)
	for k in run_data.keys():
		cfg.set_value(section, str(k), run_data[k])

static func save_profile_only(save_path: String, tmp_path: String, profile: Dictionary) -> void:
	# Preserves both [run] and [daily_run] untouched!
	var cfg: ConfigFile = load_config(save_path)
	apply_profile_to_cfg(cfg, profile)
	write_atomic(cfg, save_path, tmp_path)

static func save_classic_run(save_path: String, tmp_path: String, profile: Dictionary, run_data: Dictionary) -> void:
	# Updates profile + [run], preserves [daily_run] untouched!
	var cfg: ConfigFile = load_config(save_path)
	apply_profile_to_cfg(cfg, profile)
	_apply_run_dict(cfg, "run", run_data)
	write_atomic(cfg, save_path, tmp_path)

static func clear_classic_run(save_path: String, tmp_path: String, profile: Dictionary) -> void:
	# Clears [run] ONLY, preserves [daily_run] untouched!
	var cfg: ConfigFile = load_config(save_path)
	apply_profile_to_cfg(cfg, profile)
	if cfg.has_section("run"):
		cfg.erase_section("run")
	cfg.set_value("run", "active", false)
	write_atomic(cfg, save_path, tmp_path)

static func save_daily_run(save_path: String, tmp_path: String, profile: Dictionary, daily_data: Dictionary) -> void:
	# Updates profile + [daily_run], preserves [run] untouched!
	var cfg: ConfigFile = load_config(save_path)
	apply_profile_to_cfg(cfg, profile)
	_apply_run_dict(cfg, "daily_run", daily_data)
	write_atomic(cfg, save_path, tmp_path)

static func clear_daily_run(save_path: String, tmp_path: String, profile: Dictionary) -> void:
	# Clears [daily_run] ONLY, preserves [run] untouched!
	var cfg: ConfigFile = load_config(save_path)
	apply_profile_to_cfg(cfg, profile)
	if cfg.has_section("daily_run"):
		cfg.erase_section("daily_run")
	cfg.set_value("daily_run", "active", false)
	write_atomic(cfg, save_path, tmp_path)

static func has_active_classic_run(cfg: ConfigFile) -> bool:
	return bool(cfg.get_value("run", "active", false))

static func has_active_daily_run(cfg: ConfigFile, today_key: String) -> bool:
	if not bool(cfg.get_value("daily_run", "active", false)):
		return false
	return str(cfg.get_value("daily_run", "date", "")) == today_key

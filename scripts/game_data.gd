class_name GameData
extends RefCounted

const GRID_SIZE: int = 8

# Default palette (also backed by THEMES[0] for backward compatibility)
const COLORS: Array[Color] = [
	Color("FF5D73"), # 0 Coral
	Color("FFB02E"), # 1 Amber
	Color("2ED8A3"), # 2 Mint
	Color("3DA5FF"), # 3 Sky
	Color("A76BFF"), # 4 Violet
]

const COLOR_HIGHLIGHTS: Array[Color] = [
	Color("FF9AB0"),
	Color("FFD887"),
	Color("8AF5D2"),
	Color("94CCFF"),
	Color("D0B0FF"),
]

const COLOR_SHADOWS: Array[Color] = [
	Color("B32B45"),
	Color("B86E08"),
	Color("118762"),
	Color("1B60B0"),
	Color("6430B8"),
]

# 4 unlockable Board Themes (Midnight Jewel is free; others unlock with earned Coins or Starter Pack!)
const THEMES: Array = [
	{
		"id": "midnight",
		"name": "Midnight Jewel",
		"price": 0,
		"bg": Color("111526"),
		"bg_bottom": Color("191F38"),
		"frame_bg": Color("181C2E"),
		"frame_border": Color("2D3554"),
		"well_bg": Color("21263D"),
		"card_bg": Color("1A2036"),
		"card_border": Color("2D3554"),
		"colors": [Color("FF5D73"), Color("FFB02E"), Color("2ED8A3"), Color("3DA5FF"), Color("A76BFF")],
		"highlights": [Color("FF9AB0"), Color("FFD887"), Color("8AF5D2"), Color("94CCFF"), Color("D0B0FF")],
		"shadows": [Color("B32B45"), Color("B86E08"), Color("118762"), Color("1B60B0"), Color("6430B8")],
		"orbs": [Color(0.24, 0.36, 0.95, 0.08), Color(0.95, 0.30, 0.50, 0.06), Color(0.18, 0.85, 0.62, 0.06)],
	},
	{
		"id": "sunset",
		"name": "Sunset Arcade",
		"price": 1000,
		"bg": Color("1E1028"),
		"bg_bottom": Color("381434"),
		"frame_bg": Color("281633"),
		"frame_border": Color("6B3670"),
		"well_bg": Color("361F45"),
		"card_bg": Color("2D183B"),
		"card_border": Color("66356B"),
		"colors": [Color("FF4566"), Color("FF9F1C"), Color("2CEAA3"), Color("38B6FF"), Color("E55CFF")],
		"highlights": [Color("FF9AB0"), Color("FFD887"), Color("99FFE0"), Color("99DAFF"), Color("F5B3FF")],
		"shadows": [Color("A81736"), Color("B05800"), Color("0F8A5B"), Color("1166B3"), Color("8C1AB3")],
		"orbs": [Color(1.0, 0.42, 0.22, 0.14), Color(0.96, 0.22, 0.62, 0.11), Color(1.0, 0.72, 0.25, 0.09)],
	},
	{
		"id": "sakura",
		"name": "Sakura Cozy",
		"price": 2500,
		"bg": Color("261B2E"),
		"bg_bottom": Color("3C243D"),
		"frame_bg": Color("30213A"),
		"frame_border": Color("7A4C73"),
		"well_bg": Color("3D2B4A"),
		"card_bg": Color("33233E"),
		"card_border": Color("734A6D"),
		"colors": [Color("FF75A0"), Color("FFC45C"), Color("55E0B5"), Color("6EB8FF"), Color("C98FFF")],
		"highlights": [Color("FFC2D6"), Color("FFE7B3"), Color("B0F7E0"), Color("BEDFFF"), Color("E8CCFF")],
		"shadows": [Color("B83562"), Color("BA7A18"), Color("1D916D"), Color("2D6EB8"), Color("7D42B8")],
		"orbs": [Color(1.0, 0.58, 0.76, 0.14), Color(1.0, 0.80, 0.88, 0.10), Color(0.68, 0.50, 1.0, 0.09)],
	},
	{
		"id": "cyber",
		"name": "Cyber Neon",
		"price": 5000,
		"bg": Color("070B14"),
		"bg_bottom": Color("0B1829"),
		"frame_bg": Color("0B1222"),
		"frame_border": Color("00D4FF"),
		"well_bg": Color("111C33"),
		"card_bg": Color("0D1528"),
		"card_border": Color("00A8D6"),
		"colors": [Color("FF1F8F"), Color("FFE600"), Color("00FF9D"), Color("00E1FF"), Color("B845FF")],
		"highlights": [Color("FF8AC4"), Color("FFF599"), Color("8FFFCE"), Color("8FF2FF"), Color("DF9EFF")],
		"shadows": [Color("9E0852"), Color("AD9800"), Color("00995E"), Color("0084A3"), Color("6512A8")],
		"orbs": [Color(0.0, 0.90, 1.0, 0.14), Color(1.0, 0.12, 0.56, 0.12), Color(0.0, 1.0, 0.62, 0.10)],
	},
]

# Balanced polyomino shapes (Array of Vector2i) with spawn weights
const SHAPES: Array = [
	{ "cells": [Vector2i(0, 0)], "weight": 8 },
	{ "cells": [Vector2i(0, 0), Vector2i(1, 0)], "weight": 12 },
	{ "cells": [Vector2i(0, 0), Vector2i(0, 1)], "weight": 12 },
	{ "cells": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)], "weight": 12 },
	{ "cells": [Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2)], "weight": 12 },
	{ "cells": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1)], "weight": 13 },
	{ "cells": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1)], "weight": 13 },
	{ "cells": [Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 0)], "weight": 10 },
	{ "cells": [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1)], "weight": 10 },
	{ "cells": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)], "weight": 14 },
	{ "cells": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)], "weight": 6 },
	{ "cells": [Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2), Vector2i(0, 3)], "weight": 6 },
	{ "cells": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(1, 1)], "weight": 8 },
	{ "cells": [Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2), Vector2i(1, 2)], "weight": 7 },
	{ "cells": [Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 2), Vector2i(0, 2)], "weight": 7 },
	{ "cells": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, 1)], "weight": 5 },
	{ "cells": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1)], "weight": 5 },
]

# Chunky high-tension pieces unlocked progressively from Stage 3+ (creates real Block Blast spatial drama!)
const HEAVY_SHAPES: Array = [
	# 3x3 Solid Square (classic high-stakes puzzle piece!)
	{ "cells": [Vector2i(0,0), Vector2i(1,0), Vector2i(2,0), Vector2i(0,1), Vector2i(1,1), Vector2i(2,1), Vector2i(0,2), Vector2i(1,2), Vector2i(2,2)], "weight": 6 },
	# 5x1 Horizontal & 1x5 Vertical Bars
	{ "cells": [Vector2i(0,0), Vector2i(1,0), Vector2i(2,0), Vector2i(3,0), Vector2i(4,0)], "weight": 9 },
	{ "cells": [Vector2i(0,0), Vector2i(0,1), Vector2i(0,2), Vector2i(0,3), Vector2i(0,4)], "weight": 9 },
	# Big 3x3 Corner L-Shapes (4 orientations)
	{ "cells": [Vector2i(0,0), Vector2i(1,0), Vector2i(2,0), Vector2i(0,1), Vector2i(0,2)], "weight": 8 },
	{ "cells": [Vector2i(0,0), Vector2i(1,0), Vector2i(2,0), Vector2i(2,1), Vector2i(2,2)], "weight": 8 },
	{ "cells": [Vector2i(0,0), Vector2i(0,1), Vector2i(0,2), Vector2i(1,2), Vector2i(2,2)], "weight": 8 },
	{ "cells": [Vector2i(2,0), Vector2i(2,1), Vector2i(0,2), Vector2i(1,2), Vector2i(2,2)], "weight": 8 },
	# Chunky 3x2 and 2x3 Rectangles
	{ "cells": [Vector2i(0,0), Vector2i(1,0), Vector2i(2,0), Vector2i(0,1), Vector2i(1,1), Vector2i(2,1)], "weight": 7 },
	{ "cells": [Vector2i(0,0), Vector2i(1,0), Vector2i(0,1), Vector2i(1,1), Vector2i(0,2), Vector2i(1,2)], "weight": 7 },
]

# 7-Day Daily Login Streak Rewards (Day-7 retention loop!)
const DAILY_REWARDS: Array = [
	{ "day": 1, "label": "+25 COINS", "coins": 25, "smash": 0, "bomb": 0, "shuffle": 0 },
	{ "day": 2, "label": "+1 SMASH", "coins": 10, "smash": 1, "bomb": 0, "shuffle": 0 },
	{ "day": 3, "label": "+40 COINS", "coins": 40, "smash": 0, "bomb": 0, "shuffle": 0 },
	{ "day": 4, "label": "+1 BOMB", "coins": 15, "smash": 0, "bomb": 1, "shuffle": 0 },
	{ "day": 5, "label": "+60 COINS", "coins": 60, "smash": 0, "bomb": 0, "shuffle": 0 },
	{ "day": 6, "label": "+1 SHUFFLE", "coins": 20, "smash": 0, "bomb": 0, "shuffle": 1 },
	{ "day": 7, "label": "MEGA +150C & ALL!", "coins": 150, "smash": 1, "bomb": 1, "shuffle": 1 },
]

# 12 Handcrafted Symmetrical Layouts (used by Challenge Stages & Rotating Daily Challenges!)
const CHALLENGE_PATTERNS: Array = [
	# 1. Diamond Ice Ring
	[Vector2i(3, 1), Vector2i(4, 1), Vector2i(1, 3), Vector2i(6, 3), Vector2i(1, 4), Vector2i(6, 4), Vector2i(3, 6), Vector2i(4, 6)],
	# 2. Four Corners Frost
	[Vector2i(1, 1), Vector2i(6, 1), Vector2i(2, 2), Vector2i(5, 2), Vector2i(2, 5), Vector2i(5, 5), Vector2i(1, 6), Vector2i(6, 6)],
	# 3. Cross Fortress
	[Vector2i(3, 2), Vector2i(4, 2), Vector2i(2, 3), Vector2i(5, 3), Vector2i(2, 4), Vector2i(5, 4), Vector2i(3, 5), Vector2i(4, 5)],
	# 4. Twin Pillars
	[Vector2i(2, 1), Vector2i(2, 2), Vector2i(2, 5), Vector2i(2, 6), Vector2i(5, 1), Vector2i(5, 2), Vector2i(5, 5), Vector2i(5, 6)],
	# 5. Hourglass Vault
	[Vector2i(1, 1), Vector2i(3, 1), Vector2i(4, 1), Vector2i(6, 1), Vector2i(1, 6), Vector2i(3, 6), Vector2i(4, 6), Vector2i(6, 6)],
	# 6. Outer Brackets
	[Vector2i(0, 2), Vector2i(0, 5), Vector2i(2, 0), Vector2i(5, 0), Vector2i(7, 2), Vector2i(7, 5), Vector2i(2, 7), Vector2i(5, 7)],
	# 7. Diagonal Blades
	[Vector2i(1, 1), Vector2i(2, 2), Vector2i(5, 5), Vector2i(6, 6), Vector2i(6, 1), Vector2i(5, 2), Vector2i(2, 5), Vector2i(1, 6)],
	# 8. Checker Vault
	[Vector2i(1, 2), Vector2i(3, 2), Vector2i(5, 2), Vector2i(2, 4), Vector2i(4, 4), Vector2i(6, 4), Vector2i(2, 6), Vector2i(5, 6)],
	# 9. Royal Crown
	[Vector2i(1, 2), Vector2i(3, 1), Vector2i(4, 1), Vector2i(6, 2), Vector2i(1, 5), Vector2i(2, 6), Vector2i(5, 6), Vector2i(6, 5)],
	# 10. Spiral Gate
	[Vector2i(2, 1), Vector2i(5, 1), Vector2i(6, 2), Vector2i(6, 5), Vector2i(5, 6), Vector2i(2, 6), Vector2i(1, 5), Vector2i(1, 2)],
	# 11. Center Shield
	[Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2), Vector2i(5, 2), Vector2i(2, 5), Vector2i(3, 5), Vector2i(4, 5), Vector2i(5, 5)],
	# 12. Starburst Grid
	[Vector2i(3, 0), Vector2i(4, 7), Vector2i(0, 4), Vector2i(7, 3), Vector2i(2, 2), Vector2i(5, 2), Vector2i(2, 5), Vector2i(5, 5)],
]

# Rotating Daily Challenge objectives (deterministic per calendar date!)
const DAILY_GOALS: Array = [
	{ "kind": "ice", "target": 6, "title": "FROST BREAKER" },
	{ "kind": "defuse", "target": 4, "title": "BOMB SQUAD" },
	{ "kind": "fuse", "target": 6, "title": "CRYSTAL FUSION" },
	{ "kind": "lines", "target": 4, "title": "LINE MASTER" },
	{ "kind": "nova", "target": 2, "title": "NOVA STORM" },
]

static func _pick_from_pool(pool: Array, rng: RandomNumberGenerator = null) -> Array[Vector2i]:
	var total: int = 0
	for s in pool:
		total += s["weight"]
	var r: int = (rng.randi() % total) if rng != null else (randi() % total)
	var acc: int = 0
	for s in pool:
		acc += s["weight"]
		if r < acc:
			var arr: Array[Vector2i] = []
			for c in s["cells"]:
				arr.append(c)
			return normalize_cells(arr)
	return [Vector2i(0, 0)]

static func pick_stage_shape(stage_num: int, rng: RandomNumberGenerator = null) -> Array[Vector2i]:
	# Stages 1-2: friendly pieces only. Stage 3+: progressively introduces chunky 3x3 & 5-tile tension pieces!
	var heavy_chance: float = 0.0
	if stage_num >= 3:
		heavy_chance = clampf(0.14 + float(stage_num - 3) * 0.032, 0.14, 0.36)
	var roll: float = rng.randf() if rng != null else randf()
	if heavy_chance > 0.0 and roll < heavy_chance:
		return _pick_from_pool(HEAVY_SHAPES, rng)
	return _pick_from_pool(SHAPES, rng)

static func pick_seeded_shape(rng: RandomNumberGenerator) -> Array[Vector2i]:
	return pick_stage_shape(4, rng)

static func get_today_key() -> String:
	var d: Dictionary = Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [int(d["year"]), int(d["month"]), int(d["day"])]

static func get_today_seed() -> int:
	var d: Dictionary = Time.get_date_dict_from_system()
	return int(d["year"]) * 10000 + int(d["month"]) * 100 + int(d["day"])

static func get_today_pretty() -> String:
	var months: Array[String] = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
	var d: Dictionary = Time.get_date_dict_from_system()
	var m: int = clampi(int(d["month"]) - 1, 0, 11)
	return "%s %d" % [months[m], int(d["day"])]

static func date_key_delta_days(prev_key: String, cur_key: String) -> int:
	if prev_key == "" or cur_key == "":
		return 999
	var p_parts: PackedStringArray = prev_key.split("-")
	var c_parts: PackedStringArray = cur_key.split("-")
	if p_parts.size() != 3 or c_parts.size() != 3:
		return 999
	# Anchor at local noon (12:00) to avoid 23h/25h DST boundary drift.
	var t0: int = Time.get_unix_time_from_datetime_dict({
		"year": int(p_parts[0]), "month": int(p_parts[1]), "day": int(p_parts[2]),
		"hour": 12, "minute": 0, "second": 0,
	})
	var t1: int = Time.get_unix_time_from_datetime_dict({
		"year": int(c_parts[0]), "month": int(c_parts[1]), "day": int(c_parts[2]),
		"hour": 12, "minute": 0, "second": 0,
	})
	return int(round(float(t1 - t0) / 86400.0))

static func evaluate_daily_streak_completion(
	prev_date: String,
	today_date: String,
	cur_streak: int,
	freezes: int,
	days_toward_freeze: int,
	max_freezes: int = 2
) -> Dictionary:
	if prev_date == today_date and prev_date != "":
		return {
			"status": "already_done",
			"daily_streak": maxi(1, cur_streak),
			"streak_freezes": clampi(freezes, 0, max_freezes),
			"freezes_consumed": 0,
			"days_toward_freeze": clampi(days_toward_freeze, 0, 4),
			"freeze_earned": false,
		}

	var gap: int = date_key_delta_days(prev_date, today_date)
	var new_streak: int = 1
	var new_freezes: int = clampi(freezes, 0, max_freezes)
	var consumed: int = 0
	var status: String = "continued"

	if prev_date == "" or cur_streak <= 0:
		new_streak = 1
		status = "continued"
	elif gap == 1:
		new_streak = cur_streak + 1
		status = "continued"
	elif gap > 1 and (gap - 1) <= new_freezes:
		consumed = gap - 1
		new_freezes -= consumed
		new_streak = cur_streak + 1
		status = "freeze_used"
	else:
		new_streak = 1
		status = "reset"

	var new_days_toward: int = (maxi(0, days_toward_freeze) + 1) % 5
	var earned: bool = false
	if new_days_toward == 0 and new_freezes < max_freezes:
		new_freezes += 1
		earned = true

	return {
		"status": status,
		"daily_streak": new_streak,
		"streak_freezes": new_freezes,
		"freezes_consumed": consumed,
		"days_toward_freeze": new_days_toward,
		"freeze_earned": earned,
	}

static func evaluate_login_streak(prev_date: String, today_date: String, cur_streak: int) -> Dictionary:
	# Real calendar login streak: increments only on consecutive days (delta == 1), resets to Day 1 if a day is missed!
	if prev_date == today_date and prev_date != "":
		return {
			"claimable": false,
			"login_streak": clampi(cur_streak, 1, 7),
			"was_reset": false,
		}
	var gap: int = date_key_delta_days(prev_date, today_date)
	if prev_date == "" or cur_streak <= 0:
		return { "claimable": true, "login_streak": 1, "was_reset": false }
	if gap == 1:
		return { "claimable": true, "login_streak": (cur_streak % 7) + 1, "was_reset": false }
	return { "claimable": true, "login_streak": 1, "was_reset": true }

static func build_unfinished_goal_prompt(
	score: int,
	best_score: int,
	new_best: bool,
	is_daily_mode: bool,
	daily_done_today: bool,
	daily_streak: int,
	streak_freezes: int,
	days_toward_freeze: int,
	stage_goal_prog: int,
	stage_goal_target: int
) -> String:
	var rem_goal: int = stage_goal_target - stage_goal_prog
	if not is_daily_mode and stage_goal_target > 0 and rem_goal > 0 and rem_goal <= 2:
		return "SO CLOSE! Only %d more to clear Stage goal!" % rem_goal
	if not new_best and score > 0 and best_score > score and (best_score - score) <= 300:
		return "Only %d pts away from your Best!" % (best_score - score)
	if not daily_done_today:
		if daily_streak > 0:
			return "Daily Puzzle ready — keep your %d-day streak!" % daily_streak
		return "Daily Puzzle ready — win +45 Coins today!"
	if streak_freezes < 2:
		var left: int = maxi(1, 5 - clampi(days_toward_freeze, 0, 4))
		return "%d more Daily win%s to earn a Streak Freeze!" % [left, "" if left == 1 else "s"]
	return "Streak shielded (%d Freezes) — chase a new Best!" % streak_freezes

static func get_theme(theme_id: String) -> Dictionary:
	for t in THEMES:
		if t["id"] == theme_id:
			return t
	return THEMES[0]

static func normalize_cells(cells: Array) -> Array[Vector2i]:
	var min_x: int = 999
	var min_y: int = 999
	for c in cells:
		if c.x < min_x:
			min_x = c.x
		if c.y < min_y:
			min_y = c.y
	var out: Array[Vector2i] = []
	for c in cells:
		out.append(Vector2i(c.x - min_x, c.y - min_y))
	return out

static func get_bounds(cells: Array[Vector2i]) -> Vector2i:
	var max_x: int = 0
	var max_y: int = 0
	for c in cells:
		if c.x > max_x:
			max_x = c.x
		if c.y > max_y:
			max_y = c.y
	return Vector2i(max_x + 1, max_y + 1)

static func pick_random_shape() -> Array[Vector2i]:
	var total: int = 0
	for s in SHAPES:
		total += s["weight"]
	var r: int = randi() % total
	var acc: int = 0
	for s in SHAPES:
		acc += s["weight"]
		if r < acc:
			var arr: Array[Vector2i] = []
			for c in s["cells"]:
				arr.append(c)
			return normalize_cells(arr)
	return [Vector2i(0, 0)]

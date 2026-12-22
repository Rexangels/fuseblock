extends SceneTree

var passed: int = 0
var failed: int = 0

func assert_true(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
		print("  [PASS] %s" % msg)
	else:
		failed += 1
		printerr("  [FAIL] %s" % msg)

func assert_eq(actual, expected, msg: String) -> void:
	if actual == expected:
		passed += 1
		print("  [PASS] %s" % msg)
	else:
		failed += 1
		printerr("  [FAIL] %s (expected=%s, actual=%s)" % [msg, str(expected), str(actual)])

var _ran: bool = false
var _main: Node = null

func _initialize() -> void:
	print("=== FuseBlock Pre-Beta & AdMob Automated Test Suite ===")

	# 1. Project settings check
	print("\n[1] Project Settings & Scene Load")
	assert_eq(ProjectSettings.get_setting("application/config/quit_on_go_back", true), false, "quit_on_go_back is false")
	assert_eq(ProjectSettings.get_setting("rendering/renderer/rendering_method.mobile", ""), "gl_compatibility", "mobile renderer is gl_compatibility")

	var main_scene: PackedScene = load("res://scenes/Main.tscn")
	assert_true(main_scene != null, "Main.tscn loads cleanly")
	if main_scene == null:
		quit(1)
		return

	_main = main_scene.instantiate()
	# Clean test save before adding to tree
	if FileAccess.file_exists(_main.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_main.SAVE_PATH))
	if FileAccess.file_exists(_main.SAVE_TMP_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_main.SAVE_TMP_PATH))

	root.add_child(_main)

func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	_run_tests(_main)
	return true

func _run_tests(main: Node) -> void:
	assert_true(main.analytics != null, "main._ready() initialized analytics")
	if main.analytics == null:
		quit(1)
		return
	main.analytics.log_path = "" # keep test run from polluting user analytics file
	assert_eq(main.session_count, 1, "first launch increments session_count to 1")
	assert_eq(main.streak_freezes, 1, "new player starts with 1 courtesy Streak Freeze")

	# 1b. Custom Veltro boot splash & 7 new Nano Banana assets
	print("\n[1b] Veltro Brand Splash & Nano Banana 3D Assets")
	assert_eq(ProjectSettings.get_setting("application/boot_splash/image", ""), "res://assets/store/veltro_logo_512.png", "boot_splash uses Veltro logo (replaces Godot logo)")
	for nm in ["freeze", "noads", "coins_pile", "flame", "revive", "logo_wordmark", "veltro_mark"]:
		assert_true(main.ui_icons.has(nm) and main.ui_icons[nm] != null, "loaded 3D asset: %s.png" % nm)
	assert_eq(main.splash_active, true, "animated Veltro studio splash active on launch")
	main._process(0.40)
	assert_eq(main.splash_chime_played, true, "studio chime triggered at >=0.30s")
	main._on_press(Vector2(270, 480)) # tap-to-skip after 0.35s
	assert_true(main.splash_t >= main.SPLASH_DUR - 0.35, "tap after 0.35s smoothly fast-forwards splash dissolve")
	main._process(0.50)
	assert_eq(main.splash_active, false, "splash completes cleanly into Title")

	# 1c. Smooth Exit & Main Menu Navigation
	print("\n[1c] Smooth Exit Flow (Title / Pause / Game Over / Exit Confirm)")
	main.state = main.State.TITLE
	main._on_press(main.BTN_TITLE_EXIT_RECT.get_center())
	assert_eq(main.state, main.State.EXIT_CONFIRM, "Title EXIT button opens EXIT_CONFIRM modal")
	main._on_press(main.BTN_EXIT_STAY_RECT.get_center())
	assert_eq(main.state, main.State.TITLE, "STAY & PLAY returns cleanly to TITLE")
	assert_eq(main._handle_go_back_request(500), true, "Back on TITLE opens EXIT_CONFIRM instead of abrupt exit")
	assert_eq(main.state, main.State.EXIT_CONFIRM, "state is EXIT_CONFIRM after Back on TITLE")
	main._on_press(main.BTN_EXIT_STAY_RECT.get_center())

	# 2. Android 16 Back-Gesture Debounce & Modal Navigation
	print("\n[2] Android 16 Back-Gesture Debounce & Modal Stack")
	main._start_new_game()
	assert_eq(main.state, main.State.PLAYING, "started new classic game")
	assert_eq(main._handle_go_back_request(1000), true, "first back press accepted")
	assert_eq(main.state, main.State.PAUSED, "back press pauses active game")
	assert_eq(main._handle_go_back_request(1120), false, "second back press at +120ms debounced (GH-123454 guard)")
	assert_eq(main.state, main.State.PAUSED, "state stays PAUSED during debounce window")
	# Test Pause -> EXIT GAME -> STAY & PLAY -> MAIN MENU (preserving saved run)
	main._on_press(main.BTN_PAUSE_EXIT_RECT.get_center())
	assert_eq(main.state, main.State.EXIT_CONFIRM, "Pause EXIT GAME opens EXIT_CONFIRM")
	main._on_press(main.BTN_EXIT_STAY_RECT.get_center())
	assert_eq(main.state, main.State.PAUSED, "STAY & PLAY from Pause returns cleanly to PAUSED")
	main._on_press(main.BTN_PAUSE_MENU_RECT.get_center())
	assert_eq(main.state, main.State.TITLE, "Pause MAIN MENU returns cleanly to TITLE")
	assert_eq(main.has_saved_run, true, "Pause MAIN MENU preserves active run for CONTINUE")
	main._resume_saved_run()
	assert_eq(main._handle_go_back_request(1400), true, "pause again after debounce")
	assert_eq(main.state, main.State.PAUSED, "paused cleanly")
	assert_eq(main._handle_go_back_request(1750), true, "back press at +350ms accepted")
	assert_eq(main.state, main.State.PLAYING, "resumed PLAYING cleanly")
	main.state = main.State.GAME_OVER
	main._on_press(main.BTN_GAMEOVER_MENU_RECT.get_center())
	assert_eq(main.state, main.State.TITLE, "Game Over MAIN MENU returns cleanly to TITLE")
	main.state = main.State.IAP_CONFIRM
	assert_eq(main._handle_go_back_request(2100), true, "back from IAP_CONFIRM accepted")
	assert_eq(main.state, main.State.SHOP, "IAP_CONFIRM returns to SHOP")
	main.return_state = main.State.PAUSED
	assert_eq(main._handle_go_back_request(2500), true, "back from SHOP accepted")
	assert_eq(main.state, main.State.PAUSED, "SHOP returns to return_state (PAUSED)")

	# 3. Atomic Save & Saved-Run Preservation from Title
	print("\n[3] Atomic Save & Run Preservation")
	main.state = main.State.PLAYING
	main.score = 420
	main.run_turns = 7
	main._save_game(true)
	assert_true(FileAccess.file_exists(main.SAVE_PATH), "SAVE_PATH created atomically")
	assert_true(not FileAccess.file_exists(main.SAVE_TMP_PATH), "SAVE_TMP_PATH cleaned up after rename")

	# Switch to TITLE with demo board and save settings — must NOT overwrite saved run!
	main.state = main.State.TITLE
	main._init_demo_board()
	main._save_game(main.has_saved_run)
	assert_eq(main._resume_saved_run(), true, "saved run resumes intact after Title-screen save")
	assert_eq(main.score, 420, "saved run score preserved (not overwritten by demo board)")
	assert_eq(main.run_turns, 7, "saved run_turns persisted and restored")

	# 4. Retention-Safe Ad Pacing & Authoritative remove_ads
	print("\n[4] Retention-Safe Ad Pacing & Entitlement Suppression")
	var m := Monetization.new()
	m.session_start_ms = 0
	var gated_actions: Array[String] = []
	var exit_signals: Array[Dictionary] = []
	m.ad_impression_gated.connect(func(action: String, _sec: int, _run: int): gated_actions.append(action))
	m.ad_exit_detected.connect(func(ad_type: String, placement: String, elapsed_ms: int): exit_signals.append({"type": ad_type, "pl": placement, "dt": elapsed_ms}))

	# Session 1: grace session blocks all interstitials
	m.set_session_count(1)
	assert_eq(m.maybe_show_interstitial(true, 200000), false, "Session 1 Run 1 blocked")
	assert_eq(m.maybe_show_interstitial(true, 300000), false, "Session 1 Run 2 blocked")
	assert_eq(gated_actions[-1], "blocked_grace_session", "Session 1 emits blocked_grace_session")

	# Session 2: Run 1 blocked by grace_runs; Run 2 at 30s blocked by first_delay
	m.set_session_count(2)
	m.runs_completed_this_session = 0
	assert_eq(m.maybe_show_interstitial(true, 100000), false, "Session 2 Run 1 blocked by grace_runs")
	assert_eq(gated_actions[-1], "blocked_grace_runs", "emits blocked_grace_runs")
	assert_eq(m.maybe_show_interstitial(true, 30000), false, "Session 2 Run 2 at 30s blocked by 90s delay")
	assert_eq(gated_actions[-1], "blocked_first_delay", "emits blocked_first_delay")

	# Session 2: Run 3 at 100s allowed!
	assert_eq(m.maybe_show_interstitial(true, 100000), true, "Session 2 Run 3 at 100s allowed")
	assert_eq(gated_actions[-1], "shown", "emits shown")
	m.finish_active_ad(102000)

	# Ad exit signal within 15s of close
	m.on_app_paused(107000) # +5s after close
	assert_eq(exit_signals.size(), 1, "ad_exit_signal fires when paused 5s after ad close")
	assert_eq(exit_signals[0]["dt"], 5000, "ad_exit_signal records exact 5000ms delta")
	m.on_app_paused(108000)
	assert_eq(exit_signals.size(), 1, "ad_exit_signal does not double-fire for same ad")

	# Cooldown check (only 80s since 100s)
	assert_eq(m.maybe_show_interstitial(true, 180000), false, "Run 4 at +80s blocked by 150s cooldown")
	assert_eq(gated_actions[-1], "blocked_cooldown", "emits blocked_cooldown")

	# Second interstitial allowed at 260s (+160s since 100s)
	assert_eq(m.maybe_show_interstitial(true, 260000), true, "Run 5 at +160s allowed (2nd interstitial)")
	m.finish_active_ad(262000)
	# No ad_exit_signal when paused 20s after close
	m.on_app_paused(282000)
	assert_eq(exit_signals.size(), 1, "no ad_exit_signal when paused 20s after close")

	# 3rd interstitial in same session blocked by 2/session cap
	assert_eq(m.maybe_show_interstitial(true, 500000), false, "Run 6 blocked by 2-ad/session cap")
	assert_eq(gated_actions[-1], "blocked_session_cap", "emits blocked_session_cap")

	# Authoritative remove_ads cancels active interstitial immediately and blocks forever
	m.interstitials_shown_this_session = 0
	m.last_interstitial_ms = -9999999
	assert_eq(m.maybe_show_interstitial(true, 600000), true, "interstitial starts before remove_ads")
	assert_eq(m.mock_ad_active, true, "mock interstitial is active")
	m.set_entitlement_remove_ads(true, "purchase")
	assert_eq(m.mock_ad_active, false, "remove_ads cancels active interstitial immediately")
	assert_eq(m.maybe_show_interstitial(true, 900000), false, "remove_ads blocks future interstitials")
	assert_eq(gated_actions[-1], "blocked_iap", "emits blocked_iap after remove_ads")
	m.free()

	# 5. Colorblind-Safe Gem Symbols & Live Toggle
	print("\n[5] Colorblind-Safe Gem Symbols & Zero-Restart Toggle")
	var art := GemArt.new()
	var th: Dictionary = GameData.THEMES[0]
	art.bake_for_theme(th, false)
	var plain_imgs: Array[Image] = []
	for tex in art.gem_textures:
		plain_imgs.append(tex.get_image())

	art.rebake_gems(th, true)
	assert_eq(art.gem_textures.size(), 5, "5 colorblind gem textures baked")
	var cb_masks: Array[PackedByteArray] = []
	for i in range(5):
		var cb_img: Image = art.gem_textures[i].get_image()
		var diff_pixels: int = 0
		var mask := PackedByteArray()
		for y in range(20, 76, 2):
			for x in range(20, 76, 2):
				var p0: Color = plain_imgs[i].get_pixel(x, y)
				var p1: Color = cb_img.get_pixel(x, y)
				var d: float = absf(p1.r - p0.r) + absf(p1.g - p0.g) + absf(p1.b - p0.b)
				if d > 0.15:
					diff_pixels += 1
					mask.append(1)
				else:
					mask.append(0)
		assert_true(diff_pixels > 50, "color %d colorblind gem has clear engraved symbol (%d diff samples)" % [i, diff_pixels])
		cb_masks.append(mask)

	# Verify all 5 symbol masks are pairwise distinct!
	var all_distinct: bool = true
	for a in range(5):
		for b in range(a + 1, 5):
			var xor_cnt: int = 0
			for k in range(cb_masks[a].size()):
				if cb_masks[a][k] != cb_masks[b][k]:
					xor_cnt += 1
			if xor_cnt < 25:
				all_distinct = false
				printerr("  symbol %d vs %d too similar (xor=%d)" % [a, b, xor_cnt])
	assert_true(all_distinct, "all 5 colorblind gem symbols have pairwise distinct silhouettes")

	# Live toggle in Main persists across reload
	assert_eq(main.colorblind_mode, false, "colorblind_mode defaults to false")
	main._toggle_colorblind_mode()
	assert_eq(main.colorblind_mode, true, "toggle enables colorblind_mode live")
	assert_eq(main.gem_art.colorblind_symbols, true, "gem_art immediately rebaked with symbols")
	main.colorblind_mode = false
	main._load_save()
	assert_eq(main.colorblind_mode, true, "colorblind_mode persisted in save file")

	# 6. Streak Freeze & Unfinished-Goal Exit Prompts
	print("\n[6] Streak Freeze & Unfinished-Goal Nudge")
	assert_eq(GameData.date_key_delta_days("2026-12-21", "2026-12-22"), 1, "consecutive day delta = 1")
	assert_eq(GameData.date_key_delta_days("2026-12-31", "2027-01-01"), 1, "year-boundary delta = 1")
	assert_eq(GameData.date_key_delta_days("2026-03-07", "2026-03-08"), 1, "DST spring-forward delta = 1")
	assert_eq(GameData.date_key_delta_days("2026-12-20", "2026-12-22"), 2, "1 missed day delta = 2")

	var r1: Dictionary = GameData.evaluate_daily_streak_completion("", "2026-12-20", 0, 1, 0, 2)
	assert_eq(r1["daily_streak"], 1, "first daily completion sets streak=1")
	assert_eq(r1["status"], "continued", "first daily status=continued")

	var r_dup: Dictionary = GameData.evaluate_daily_streak_completion("2026-12-20", "2026-12-20", 1, 1, 1, 2)
	assert_eq(r_dup["status"], "already_done", "same-day replay does not increment streak")
	assert_eq(r_dup["daily_streak"], 1, "same-day replay preserves streak=1")

	var r2: Dictionary = GameData.evaluate_daily_streak_completion("2026-12-20", "2026-12-21", 1, 1, 1, 2)
	assert_eq(r2["daily_streak"], 2, "next-day completion increments streak=2")

	var r_freeze: Dictionary = GameData.evaluate_daily_streak_completion("2026-12-21", "2026-12-23", 2, 1, 2, 2)
	assert_eq(r_freeze["status"], "freeze_used", "1 missed day consumes Streak Freeze")
	assert_eq(r_freeze["freezes_consumed"], 1, "consumed exactly 1 freeze")
	assert_eq(r_freeze["streak_freezes"], 0, "remaining freezes decremented to 0")
	assert_eq(r_freeze["daily_streak"], 3, "streak preserved and incremented to 3")

	var r_reset: Dictionary = GameData.evaluate_daily_streak_completion("2026-12-23", "2026-12-25", 3, 0, 3, 2)
	assert_eq(r_reset["status"], "reset", "missed day with 0 freezes resets streak")
	assert_eq(r_reset["daily_streak"], 1, "reset streak starts at 1")

	var r_earn: Dictionary = GameData.evaluate_daily_streak_completion("2026-12-25", "2026-12-26", 1, 0, 4, 2)
	assert_eq(r_earn["freeze_earned"], true, "5th daily win earns a new Streak Freeze")
	assert_eq(r_earn["streak_freezes"], 1, "freeze count increments to 1")

	var r_cap: Dictionary = GameData.evaluate_daily_streak_completion("2026-12-25", "2026-12-26", 5, 2, 4, 2)
	assert_eq(r_cap["freeze_earned"], false, "freeze does not exceed MAX_STREAK_FREEZES=2")
	assert_eq(r_cap["streak_freezes"], 2, "freeze count stays capped at 2")

	var p_goal: String = GameData.build_unfinished_goal_prompt(400, 1000, false, false, true, 3, 1, 2, 4, 5)
	assert_true(p_goal.contains("Only 1 more"), "unfinished-goal prompt highlights near stage clear")
	var p_best: String = GameData.build_unfinished_goal_prompt(850, 1000, false, false, true, 3, 1, 2, 0, 5)
	assert_true(p_best.contains("150 pts away"), "unfinished-goal prompt highlights near best score")
	var p_daily: String = GameData.build_unfinished_goal_prompt(200, 1000, false, false, false, 4, 1, 2, 0, 5)
	assert_true(p_daily.contains("4-day streak"), "unfinished-goal prompt highlights unplayed Daily")

	# 7. Diagnostic Telemetry Events & Board Fragmentation Metrics
	print("\n[7] Diagnostic Analytics & Board Metrics")
	main._start_new_game()
	main.analytics.recent_events.clear()
	main.has_fired_first_nova = false
	main._record_first_nova_if_needed()
	main._record_first_nova_if_needed() # should not fire twice
	var nova_evts: Array = main.analytics.recent_events.filter(func(e): return e["event"] == "first_nova_fired")
	assert_eq(nova_evts.size(), 1, "first_nova_fired fires exactly once per lifetime")

	# Board fragmentation metrics check: fill row 4 completely to split 8x8 into 4x8 (32) and 3x8 (24)
	main.grid = main._create_empty_grid()
	for x in range(8):
		main._set_cell(x, 4, 0, 1)
	var bm: Dictionary = main._compute_board_metrics()
	assert_eq(bm["fill_pct"], 13, "8/64 filled rounds to 13%")
	assert_eq(bm["max_zone"], 32, "largest connected empty zone above wall is 32 cells")

	# Simulate drag cancel over board
	main.dragging_slot = 0
	main._drag_start_pos = main._slot_rect(0).get_center()
	main._on_release(main._cell_center(4, 4)) # occupied by wall -> invalid drop over board
	var cancel_evts: Array = main.analytics.recent_events.filter(func(e): return e["event"] == "piece_drag_cancel")
	assert_eq(cancel_evts.size(), 1, "piece_drag_cancel tracked on invalid board drop")

	# Simulate game over -> run_end event with primitives only
	for y in range(8):
		for x in range(8):
			main._set_cell(x, y, (x + y) % 5, 1)
	main.smash_count = 0
	main.bomb_count = 0
	main.shuffle_count = 0
	main._update_tray_fit()
	main._check_game_over()
	var run_end_evts: Array = main.analytics.recent_events.filter(func(e): return e["event"] == "run_end")
	assert_eq(run_end_evts.size(), 1, "run_end event tracked on game over")
	assert_eq(run_end_evts[0]["data"]["fill_pct"], 100, "run_end records fill_pct=100 on full board")
	assert_eq(run_end_evts[0]["data"]["max_zone"], 0, "run_end records max_zone=0 on full board")

	# Verify all logged event params are strictly Firebase-compatible primitives
	var all_primitives: bool = true
	for ev in main.analytics.recent_events:
		for v in ev["data"].values():
			var vt := typeof(v)
			if vt != TYPE_INT and vt != TYPE_FLOAT and vt != TYPE_STRING:
				all_primitives = false
				printerr("  non-primitive param in %s: %s" % [ev["event"], str(v)])
	assert_true(all_primitives, "all analytics parameters are strictly int/float/String")

	# 8. Real Poing AdMob v5.1.0 Plugin, Fallback, No-Fill, Audio Ducking & Privacy Options
	print("\n[8] Poing AdMob v5.1.0 Integration, Audio Ducking & No-Fill Handling")
	assert_true(FileAccess.file_exists("res://addons/admob/plugin.cfg"), "Poing AdMob plugin.cfg installed")
	assert_true(FileAccess.file_exists("res://addons/admob/android/bin/package.gd"), "AdMob Android template package.gd installed")
	assert_true(FileAccess.file_exists("res://addons/admob/android/bin/ads/libs/poing-godot-admob-ads-release.aar"), "AdMob Android release AAR installed")
	assert_true(FileAccess.file_exists("res://addons/admob/android/bin/ads/libs/poing-godot-admob-core-release.aar"), "AdMob Android core release AAR installed")
	var enabled_plugins: PackedStringArray = ProjectSettings.get_setting("editor_plugins/enabled", PackedStringArray())
	assert_true(enabled_plugins.has("res://addons/admob/plugin.cfg"), "AdMob plugin enabled in project.godot")
	assert_true(enabled_plugins.has("res://addons/GodotGooglePlayBilling/plugin.cfg"), "Google Play Billing plugin enabled in project.godot")
	assert_eq(ProjectSettings.get_setting("admob/general/ios/enabled", true), false, "AdMob iOS disabled for Android-only project")

	# Desktop / headless runtime cleanly uses mock ad mode without errors
	assert_eq(main.monet.admob_available, false, "admob_available is false on non-Android runtime")
	assert_eq(main.monet.is_ad_mock_mode(), true, "is_ad_mock_mode() is true when native singleton absent")
	assert_eq(main.monet.is_ad_showing(), false, "no ad showing initially")
	assert_eq(main.sfx.ad_ducking, false, "BGM ad_ducking starts false")

	# Showing a rewarded preview ducks BGM and restores on completion
	main.monet.show_rewarded("double_stage_coins", "TEST REWARD")
	assert_eq(main.monet.is_ad_showing(), true, "is_ad_showing() true while ad active")
	assert_eq(main.sfx.ad_ducking, true, "BGM automatically ducked/paused while ad is playing")
	main.monet.finish_active_ad()
	assert_eq(main.monet.is_ad_showing(), false, "is_ad_showing() false after ad closes")
	assert_eq(main.sfx.ad_ducking, false, "BGM automatically restored after ad closes")

	# Simulated native Android AdMob no-fill & privacy options behavior
	main.monet.admob_available = true
	main.monet.set_session_count(3)
	main.monet.runs_completed_this_session = 3
	main.monet.session_start_ms = 0
	main.monet.last_interstitial_ms = -9999999
	main.monet.interstitials_shown_this_session = 0
	main.monet.remove_ads = false
	assert_eq(main.monet.can_show_interstitial(true, 200000), "blocked_no_fill", "native AdMob returns blocked_no_fill when interstitial not yet loaded")

	main.shop_toast = ""
	main.monet.show_rewarded("revive", "SECOND CHANCE REVIVE")
	assert_eq(main.monet.is_ad_showing(), false, "no-fill rewarded ad does not freeze input state")
	assert_true(main.shop_toast.contains("AD LOADING"), "no-fill rewarded ad shows player-friendly toast")

	assert_eq(main.monet.can_show_privacy_options(), false, "privacy options hidden unless UMP requires it")
	main.monet.privacy_options_required = true
	assert_eq(main.monet.can_show_privacy_options(), true, "privacy options exposed when UMP requires it on Android")
	main.monet.privacy_options_required = false
	main.monet.admob_available = false

	# Clean up test save file
	if FileAccess.file_exists(main.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(main.SAVE_PATH))

	print("\n=== Test Summary: %d passed, %d failed ===" % [passed, failed])
	quit(0 if failed == 0 else 1)

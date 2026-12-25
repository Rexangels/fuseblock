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

	# 9. Regression Tests for All 5 QA Bugs (Save Isolation, Daily Replay, Restart & Next-Stage Stuck)
	print("\n[9] QA Bug Regression Suite (Bugs 1-5)")
	# Bug 1: Buying power-up & equipping theme from Main-Menu Shop must NOT delete saved classic run
	main._start_new_game()
	main.score = 777
	main.stage = 3
	main.coins = 300
	main._save_classic_run()
	main._return_to_title(false)
	assert_eq(main.has_saved_run, true, "classic run saved before opening Main-Menu Shop")
	main.return_state = main.State.TITLE
	main.state = main.State.SHOP
	main.shop_tab = 0
	var smashes_before: int = main.smash_count
	main._on_shop_press(main._shop_powerup_btn1_rect(0).get_center()) # Buy +1 Smash from Main-Menu Shop
	assert_eq(main.smash_count, smashes_before + 1, "Main-Menu Shop power-up buy succeeded")
	main._on_shop_press(main._shop_theme_rect(0).get_center()) # Equip Midnight theme from Main-Menu Shop
	assert_eq(main.has_saved_run, true, "Bug 1: Main-Menu Shop buy/equip did not clear has_saved_run")
	assert_eq(main._resume_saved_run(), true, "Bug 1: saved classic run resumes intact after Main-Menu Shop")
	assert_eq(main.score, 777, "Bug 1: saved classic score=777 intact after Shop")
	assert_eq(main.stage, 3, "Bug 1: saved classic stage=3 intact after Shop")

	# Bug 2 & 3: Finishing & losing Daily Challenge must NOT delete classic run; replaying finished Daily pays 0 coins / 0 Smash
	main._return_to_title(true)
	main.daily_completed_date = ""
	main.daily_streak = 0
	main._start_daily_challenge(true)
	var coins_before_d1: int = main.coins
	var smash_before_d1: int = main.smash_count
	main._complete_stage()
	assert_eq(main.coins, coins_before_d1 + 45, "first Daily completion today grants +45 coins")
	assert_eq(main.smash_count, smash_before_d1 + 1, "first Daily completion today grants +1 Smash")
	assert_eq(main.has_saved_run, true, "Bug 2a: finishing Daily did not delete saved classic run")
	assert_eq(SaveManager.has_active_classic_run(SaveManager.load_config(main.SAVE_PATH)), true, "Bug 2a: [run] still active on disk after Daily finish")

	# Replay same-day Daily -> 0 coins, 0 Smash!
	main._start_daily_challenge(true)
	var coins_before_d2: int = main.coins
	var smash_before_d2: int = main.smash_count
	main._complete_stage()
	assert_eq(main.coins, coins_before_d2, "Bug 3: replaying finished Daily grants 0 repeat coins")
	assert_eq(main.smash_count, smash_before_d2, "Bug 3: replaying finished Daily grants 0 repeat Smash")
	assert_eq(main.last_daily_replay, true, "Bug 3: marks replay state cleanly")

	# Losing a Daily must NOT delete saved classic run!
	main._start_daily_challenge(true)
	for y in range(8):
		for x in range(8):
			main._set_cell(x, y, (x + y) % 5, 1)
	main.smash_count = 0
	main.bomb_count = 0
	main.shuffle_count = 0
	main._update_tray_fit()
	main._check_game_over()
	assert_eq(main.state, main.State.GAME_OVER, "Daily loss reaches GAME_OVER")
	assert_eq(SaveManager.has_active_classic_run(SaveManager.load_config(main.SAVE_PATH)), true, "Bug 2b: losing Daily did not delete saved classic [run]")

	# Bug 4: Restart during Daily restarts Daily (after confirmation) & keeps classic [run] intact
	main._start_daily_challenge(true)
	main.state = main.State.PAUSED
	main._on_press(main.BTN_PAUSE_RESTART_RECT.get_center())
	assert_eq(main.state, main.State.CONFIRM_RESET, "Restart opens CONFIRM_RESET modal")
	assert_eq(main.pending_reset_kind, "restart_daily", "Bug 4: Pause Restart in Daily targets restart_daily")
	main._on_press(main.BTN_RESET_CONFIRM_RECT.get_center())
	assert_eq(main.is_daily_mode, true, "Bug 4: confirming Restart in Daily keeps Daily mode")
	assert_eq(main.state, main.State.PLAYING, "Bug 4: Daily restarted cleanly into PLAYING")
	assert_eq(main._resume_saved_run(), true, "Bug 4: saved classic run still resumes intact")
	assert_eq(main.score, 777, "Bug 4: saved classic score still 777")

	# Bug 5: Clicking PLAY STAGE N on STAGE_CLEAR with no valid moves & 0 power-ups triggers GAME_OVER instead of soft-locking
	main._start_new_game()
	main.smash_count = 0
	main.bomb_count = 0
	main.shuffle_count = 0
	main._complete_stage()
	assert_eq(main.state, main.State.STAGE_CLEAR, "entered STAGE_CLEAR")
	for y in range(8):
		for x in range(8):
			main._set_cell(x, y, (x + y) % 5, 1)
	main._on_press(main.BTN_NEXT_STAGE_RECT.get_center())
	assert_eq(main.state, main.State.GAME_OVER, "Bug 5: Next Stage on blocked board with 0 power-ups triggers GAME_OVER")

	# 10. Mechanics, Playability & Usability Upgrades
	print("\n[10] Deterministic Daily, Stage 5, Login Streak, Undo, Snap & UI")
	# Deterministic Daily Challenge: two fresh runs produce identical board & tray
	main._start_daily_challenge(true)
	var d_snap1_grid: String = str(main._serialize_grid())
	var d_snap1_tray: String = str(main._serialize_tray())
	var d_snap1_goal: String = main.stage_goal_kind
	main._start_daily_challenge(true)
	assert_eq(str(main._serialize_grid()), d_snap1_grid, "Daily board is 100% deterministic across runs")
	assert_eq(str(main._serialize_tray()), d_snap1_tray, "Daily tray pieces & colors are 100% deterministic")
	assert_eq(main.stage_goal_kind, d_snap1_goal, "Daily goal is 100% deterministic")

	# Daily mid-run auto-save persists across return to Title / resume
	main.score = 333
	main.run_turns = 4
	main._save_daily_run()
	main._return_to_title(false)
	assert_eq(main.has_saved_daily, true, "has_saved_daily active after Daily auto-save")
	main._start_daily_challenge(false)
	assert_eq(main.score, 333, "Daily resume restores saved score=333")
	assert_eq(main.run_turns, 4, "Daily resume restores saved turns=4")

	# Stage 5 eased (first Nova is NOT a Challenge Stage; Stage 10 is first Challenge Stage)
	main._start_new_game()
	main._setup_stage(5, false)
	assert_eq(main.stage_goal_kind, "nova", "Stage 5 introduces first Nova goal")
	assert_eq(main.is_challenge_stage, false, "Stage 5 is NOT stacked with Challenge Stage ice storm")
	main._setup_stage(10, false)
	assert_eq(main.is_challenge_stage, true, "Stage 10 starts 2x Challenge Stages")

	# Real Login Streak resets after missed day
	var ls_next: Dictionary = GameData.evaluate_login_streak("2026-12-21", "2026-12-22", 3)
	assert_eq(ls_next["login_streak"], 4, "consecutive daily login increments 3 -> 4")
	assert_eq(ls_next["was_reset"], false, "consecutive login not reset")
	var ls_same: Dictionary = GameData.evaluate_login_streak("2026-12-22", "2026-12-22", 4)
	assert_eq(ls_same["claimable"], false, "same-day login not claimable twice")
	var ls_miss: Dictionary = GameData.evaluate_login_streak("2026-12-19", "2026-12-22", 5)
	assert_eq(ls_miss["login_streak"], 1, "missed login days reset login_streak to Day 1")
	assert_eq(ls_miss["was_reset"], true, "missed login sets was_reset=true")

	# First move teaches the fuse goal and confirms the result in plain language.
	main._start_new_game()
	assert_eq(main._stage_goal_title(), "FUSE GEMS  0 / 3", "new run goal names the action and progress")
	assert_eq(main._stage_goal_hint(), "Join 3+ gems of the same color", "new run goal explains how to fuse")
	assert_eq(main.first_move_guide, true, "starter piece is guided to the matching pair")
	main._commit_move(0, main.guide_anchor)
	assert_eq(main.first_move_guide, false, "guided placement ends the move guide")
	assert_true(main.total_fuses > 0, "guided first move creates a fuse")
	assert_true(main.tip_text.contains("DIAMOND"), "first fuse explains its Diamond payoff")
	main.stage_goal_kind = "lines"
	assert_eq(main._stage_goal_hint(), "Fill a row or column to clear it", "line goal explains its next action")

	# 1 Undo per run via rewarded ad
	main._start_new_game()
	var pre_score: int = main.score
	var pre_grid_str: String = str(main._serialize_grid())
	main._commit_move(0, Vector2i(4, 2))
	assert_eq(main.can_undo(), true, "can_undo() is true after first move")
	assert_true(main.score > pre_score, "move increased score before undo")
	main.monet.show_rewarded("undo_move", "UNDO LAST MOVE")
	main.monet.finish_active_ad()
	assert_eq(main.score, pre_score, "Undo restored pre-move score")
	assert_eq(str(main._serialize_grid()), pre_grid_str, "Undo restored pre-move grid")
	assert_eq(main.undo_used_this_run, true, "Undo marked used for this run")
	assert_eq(main.can_undo(), false, "only 1 Undo allowed per run")

	# Dynamic drag lift & forgiving magnetic snap
	assert_true(main.compute_drag_lift(5, true) < main.compute_drag_lift(1, true), "taller 5-row piece lifts higher than 1-row piece on touch")
	assert_eq(main.compute_drag_lift(3, false), 0.0, "mouse drag uses 0 lift")
	var g_snap: Array = main._create_empty_grid()
	g_snap[3][4] = main._make_tile_dict(0, 1) # block (4,3)
	var snap_res: Dictionary = main.find_best_snap_anchor(g_snap, [Vector2i(0, 0)], 3.6, 3.05) # rounds to occupied (4,3), 0.6 cells from valid (3,3)
	assert_eq(snap_res["valid"], true, "magnetic snap rescues drop slightly off from valid adjacent cell")
	assert_eq(snap_res["anchor"], Vector2i(3, 3), "magnetic snap locks onto nearest valid cell (3,3)")

	# Progressive HUD, 48px+ targets, New Run confirmation & How To Play screen
	main._start_new_game()
	assert_eq(main._is_bounty_unlocked(), false, "Stage 1 hides Bounty for cleaner onboarding HUD")
	assert_eq(main._is_charge_unlocked(), false, "Stage 1 hides Coin Charge for cleaner onboarding HUD")
	main.stage = 2
	assert_eq(main._is_bounty_unlocked(), true, "Stage 2 unlocks Bounty HUD")
	assert_eq(main._is_charge_unlocked(), false, "Stage 2 still keeps Coin Charge tucked away")
	main.stage = 3
	assert_eq(main._is_charge_unlocked(), true, "Stage 3 unlocks Coin Charge HUD")
	assert_true(main.BTN_TITLE_EXIT_RECT.size.y >= 48.0, "Title EXIT button meets >=48px touch height")
	assert_true(main.BTN_PRIVACY_RECT.size.y >= 48.0, "Privacy Policy button meets >=48px touch height")
	main._return_to_title(true)
	main._on_press(main.BTN_NEW_FROM_TITLE_RECT.get_center())
	assert_eq(main.state, main.State.CONFIRM_RESET, "Title NEW RUN requires confirmation before wiping saved run")
	main._on_press(main.BTN_RESET_CANCEL_RECT.get_center())
	assert_eq(main.state, main.State.TITLE, "cancelling NEW RUN returns to TITLE with saved run intact")
	main._on_press(main.BTN_TITLE_HELP_RECT.get_center())
	assert_eq(main.state, main.State.HOW_TO_PLAY, "HOW TO PLAY button opens visual guide")
	main._on_press(main.BTN_HOWTO_CLOSE_RECT.get_center())
	assert_eq(main.state, main.State.TITLE, "GOT IT closes HOW TO PLAY cleanly")

	# Sculpted 3D T2/T3 Star Cores + Cinematic Bomb & Nova VFX Assets
	for asset_nm in ["core_t2", "core_t3", "fx_bomb_blast", "fx_nova_burst"]:
		assert_true(main.ui_icons.has(asset_nm) and main.ui_icons[asset_nm] != null, "VFX/star asset '%s' loaded cleanly" % asset_nm)
	main._start_new_game()
	main._spawn_bomb_blast(Vector2(270, 400), false)
	assert_true(main.vfx_bursts.size() >= 2, "Bomb blast spawns multi-layer fireball sprites")
	main._spawn_nova_burst(Vector2(270, 400), [Vector2(100, 300), Vector2(400, 500)], 2)
	assert_true(main.lightning_arcs.size() == 2, "Color Nova spawns forked plasma lightning arcs to targets")
	assert_true(main.vfx_bursts.size() >= 6, "Color Nova spawns supernova + counter-prism + target flares")
	for _step in range(30):
		main._process(0.05)
	assert_eq(main.vfx_bursts.size(), 0, "All VFX burst sprites expire cleanly after animation")
	assert_eq(main.lightning_arcs.size(), 0, "All Nova lightning arcs expire cleanly after animation")

	# GPU Shaders (Ice Crystal, Additive VFX Energy, Screen-Space Shockwave, Living Backdrop)
	assert_true(main._bg_shader_mat != null and main._bg_shader_mat.shader != null, "living_backdrop.gdshader loaded & compiled")
	assert_true(main._ice_shader_mat != null and main._ice_shader_mat.shader != null, "ice_crystal.gdshader loaded & compiled")
	assert_true(main._vfx_shader_mat != null and main._vfx_shader_mat.shader != null, "vfx_energy.gdshader loaded & compiled")
	assert_true(main._shockwave_shader_mat != null and main._shockwave_shader_mat.shader != null, "shockwave_refract.gdshader loaded & compiled")
	main._start_new_game()
	main.splash_active = false
	main._spawn_nova_burst(Vector2(270, 400), [Vector2(120, 320)], 1)
	assert_true(main.refract_waves.size() >= 1, "Color Nova spawns screen-space refractive shockwave lens")
	main._process(0.05)
	assert_eq(main._ice_shader_layer.visible, true, "Ice shader layer active during gameplay")
	assert_eq(main._shockwave_shader_layer.visible, true, "Shockwave refraction layer active during detonation")
	for _s2 in range(20):
		main._process(0.05)
	assert_eq(main.refract_waves.size(), 0, "Refractive shockwaves expire cleanly")
	assert_eq(main._shockwave_shader_layer.visible, false, "Shockwave layer auto-hides when idle (0% idle GPU cost)")
	main._return_to_title(true)
	main._process(0.05)
	assert_eq(main._ice_shader_layer.visible, false, "Board shader layers hide cleanly behind modals")

	# Sentry Remote Analytics & Error Monitoring Envelope Verification
	var parsed_dsn: Dictionary = Analytics.parse_dsn(Analytics.SENTRY_DSN)
	assert_eq(parsed_dsn.get("project_id", ""), "4512646453067856", "Sentry DSN parses FuseBlock project_id")
	assert_true(str(parsed_dsn.get("envelope_url", "")).ends_with("/api/4512646453067856/envelope/"), "Sentry envelope_url targets EU ingest endpoint")
	assert_eq(main.analytics.remote_enabled, false, "Sentry remote network calls auto-disabled in headless CI/tests")
	assert_true(main.analytics.anon_id.begins_with("anon_"), "Sentry uses zero-PII anonymous install ID")
	var log_env: String = main.analytics.build_logs_envelope([{ "timestamp": 1766424600.0, "level": "info", "severity_number": 9, "trace_id": main.analytics.session_trace_id, "body": "stage_complete", "attributes": { "stage": { "value": 3, "type": "integer" } } }])
	assert_true(log_env.contains("application/vnd.sentry.items.log+json"), "Sentry logs envelope uses v2 structured log content_type")
	assert_true(log_env.contains("\"stage_complete\""), "Sentry logs envelope carries gameplay event body")
	var err_env: String = main.analytics.build_error_envelope("test diagnostic error", { "stage": 5 })
	assert_true(err_env.contains("\"type\":\"event\""), "Sentry error envelope builds valid event item")
	assert_true(err_env.contains("\"breadcrumbs\""), "Sentry error envelope attaches gameplay breadcrumb trail")

	# Clean up test save file
	if FileAccess.file_exists(main.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(main.SAVE_PATH))

	print("\n=== Test Summary: %d passed, %d failed ===" % [passed, failed])
	quit(0 if failed == 0 else 1)

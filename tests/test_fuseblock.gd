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

	_test_phase_one(main)
	_test_phase_two(main)
	_test_phase_three(main)
	_test_phase_four(main)
	_test_phase_five(main)
	_test_phase_six(main)

	# Clean up test save file
	if FileAccess.file_exists(main.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(main.SAVE_PATH))

	print("\n=== Test Summary: %d passed, %d failed ===" % [passed, failed])
	quit(0 if failed == 0 else 1)

func _test_phase_one(main) -> void:
	print("\n[11] Placement, fair deals, Shuffle and first line")
	main._start_new_game()
	var shape: Array[Vector2i] = [Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1), Vector2i(4, 1), Vector2i(5, 1)]
	main.grid = main._create_empty_grid()
	main._set_cell(0, 0, 2)
	main._set_cell(0, 1, 1)
	assert_true(main._evaluate_move(shape, 2, false).fuses.is_empty(), "Diagonal matches and different neighbors do not fuse")
	assert_true(main._evaluate_move(shape, 2, true).fuses.is_empty(), "A five-cell piece cannot make its own Star")
	assert_true(main.grid[1][1] != null and main.grid[1][5] != null, "Standalone shape stays on board")
	var join := [Vector2i(6, 1)]
	var preview: Dictionary = main._evaluate_move(join, 2, false)
	assert_true(main.grid[1][6] == null, "Preview leaves board intact")
	assert_eq(preview.fuses.size(), 1, "One matching drop joins the existing shape")
	assert_eq(main._evaluate_move(join, 2, true).fuses, preview.fuses, "Preview matches committed fusion")
	assert_eq(preview.fuses[0].new_tier, 3, "Connected mega fusion gives a Star")
	main.grid = main._create_empty_grid()
	main._set_cell(0, 0, 2)
	var pair := [Vector2i(1, 0), Vector2i(2, 0)]
	assert_eq(main._evaluate_move(pair, 2, false).fuses[0].new_tier, 2, "One existing gem and a pair give a Diamond")
	var domino: Array[Vector2i] = [Vector2i.ZERO, Vector2i.RIGHT]

	main.stage = 25
	for y in range(8):
		for x in range(8):
			main._set_cell(x, y, (x + y) % 5)
	main.grid[7][7] = null
	for slot in range(3):
		main.tray = [null, null, null]
		main.tray[slot] = {"cells": domino, "bounds": Vector2i(2, 1), "color": 2, "can_fit": false, "scale": 1.0}
		main._ensure_playable_deal()
		assert_eq(main.tray[slot].cells, [Vector2i.ZERO], "Fallback uses the sole available slot %d" % slot)
		main.shuffle_count = 2
		main._use_shuffle()
		assert_true(main.tray.count(null) == 2 and main.tray[slot] != null, "Shuffle preserves spent slots %d" % slot)
		assert_true(main._has_any_playable_move() and main.tray[slot].bounds == Vector2i.ONE, "Shuffle fits a single hole %d" % slot)
		assert_eq(main.shuffle_count, 1, "Shuffle consumes exactly one charge")
	main._set_cell(7, 7, 0)
	main._update_tray_fit()
	main.smash_count = 0
	main.bomb_count = 0
	main._use_shuffle()
	assert_eq(main.shuffle_count, 1, "Full board does not spend Shuffle")
	assert_true(not main._has_any_powerup(), "Shuffle alone cannot rescue a completely full board")
	main.grid[7][7] = null
	main.is_daily_mode = true
	main.daily_rng.seed = 123
	main._refill_tray()
	var daily: Array = main._serialize_tray()
	main.daily_rng.seed = 123
	main._refill_tray()
	assert_eq(main._serialize_tray(), daily, "Tight Daily deals reproduce with the same seed")
	assert_true(main._has_any_playable_move(), "Fresh deal fits a single remaining hole")
	main.tray[1] = null
	main.shuffle_count = 1
	var before_shuffle: Array = main._serialize_tray()
	var before_rng: int = main.daily_rng.state
	main._use_shuffle()
	assert_true(main.tray[1] == null and main._has_any_playable_move(), "Two-slot Shuffle keeps its playable replacement")
	assert_true(main._perform_undo(), "Daily Shuffle can be undone")
	assert_eq(main.daily_rng.state, before_rng, "Undo restores Daily piece sequence")
	assert_eq(main._serialize_tray(), before_shuffle, "Undo restores partial tray")
	assert_eq(main.shuffle_count, 1, "Undo restores Shuffle charge")

	main._start_new_game()
	main.grid = main._create_empty_grid()
	main._set_cell(0, 0, 1, 2)
	main.tray = [null, {"cells": domino, "bounds": Vector2i(2, 1), "color": 2, "can_fit": true, "scale": 1.0}, null]
	main._setup_stage(4, false)
	assert_eq(main.stage_goal_target, 1, "First line stage has a single goal")
	assert_eq(main.grid[0][0].tier, 2, "Line setup preserves existing special gems")
	assert_eq(main.tray.count(null), 2, "Line setup preserves partial tray")
	var solution := Vector2i(-1, -1)
	for y in range(8):
		for x in range(8):
			if main._can_place(main.grid, domino, x, y):
				var cells := [Vector2i(x, y), Vector2i(x + 1, y)]
				if main._evaluate_move(cells, 2, false).lines_count > 0:
					solution = Vector2i(x, y)
	assert_true(solution.x >= 0, "Stage 4 offers a real line clear")
	if solution.x >= 0:
		main._commit_move(1, solution)
		assert_eq(main.stage, 5, "Completing the line advances to Stage 5")
		var saved: Array = main._serialize_tray()
		assert_true(main._resume_saved_run(), "Stage transition is resumable")
		assert_eq(main._serialize_tray(), saved, "Last-piece stage clear saves the next deal")
	main._setup_stage(9, false)
	assert_eq(main.stage_goal_target, 3, "Later line targets stay unchanged")
	main.stage = 4
	main.stage_goal_target = 2
	main.stage_goal_prog = 0
	main._save_classic_run()
	main._resume_saved_run()
	assert_eq(main.stage_goal_target, 1, "Legacy Stage 4 saves get the new first line goal")
	main.stage_goal_target = 2
	main.stage_goal_prog = 1
	main._save_classic_run()
	main._resume_saved_run()
	assert_eq(main.stage_goal_target - main.stage_goal_prog, 1, "Legacy partial progress has one remaining line")

func _test_phase_two(main) -> void:
	print("\n[12] Chains, pairs, Fever and Hold")
	main._start_new_game()
	main.grid = main._create_empty_grid()
	var drop := [Vector2i(3, 3)]
	for pair in [[2, 2, "CROSS BLAST"], [2, 3, "PRISM BURST"], [3, 3, "RAINBOW NOVA"]]:
		main.grid = main._create_empty_grid()
		main._set_cell(2, 3, 1, pair[0])
		main._set_cell(4, 3, 1, pair[1])
		main._set_cell(3, 7, 2)
		main._set_cell(0, 0, 1)
		main._set_cell(1, 0, 4)
		main._set_cell(7, 7, 3)
		var board: Array = main._serialize_grid()
		var preview: Dictionary = main._evaluate_move(drop, 1, false)
		assert_eq(main._serialize_grid(), board, "Special pair preview leaves board intact")
		assert_eq(preview.chain.pairs.get(drop[0]), pair[2], "Fusion activates " + pair[2])
		assert_eq(preview.cleared_cells.has(Vector2i(3, 7)), pair[2] != "PRISM BURST", "Cross and rainbow reach far column")
		assert_eq(preview.cleared_cells.has(Vector2i(1, 0)), pair[2] != "CROSS BLAST", "Prism blasts distant same-color neighbors")
		assert_eq(preview.cleared_cells.has(Vector2i(7, 7)), pair[2] == "RAINBOW NOVA", "Only rainbow reaches isolated other colors")
		assert_eq(main._evaluate_move(drop, 1, true).cleared_cells, preview.cleared_cells, "Pair preview matches actual clear")
	main.grid = main._create_empty_grid()
	for i in range(4):
		main._set_cell(i, i, i, 2)
	var wave = main.Reaction.new()
	wave.resolve(main.grid, [Vector2i.ZERO, Vector2i.ZERO], false)
	assert_eq(wave.depth, 4, "Diagonal blasts propagate four waves")
	assert_eq(wave.diamonds.size(), 4, "Overlapping hits do not double count")
	assert_eq(main._reaction_score(100, wave), 175, "Four waves grant a 1.75x multiplier")
	main.fever_charge = 5
	main._advance_fever(1, wave)
	assert_eq(main.fever_moves, 5, "Six charge starts five Fever placements")
	assert_eq(main._reaction_score(100, wave), 350, "Fever doubles chain score")
	main.grid = main._create_empty_grid()
	main._set_cell(2, 3, 3, 2)
	main._set_cell(1, 3, 3)
	var wild: Dictionary = main._evaluate_move(drop, 0, false)
	assert_eq(wild.color, 3, "First Fever drop adopts neighboring color")
	assert_eq(wild.fuses.size(), 1, "Wildcard can trigger a fusion")
	for i in range(3):
		main._advance_fever(1, wave)
	assert_eq(main.fever_moves, 4, "Only two Fever extensions per activation")
	assert_eq(main._evaluate_move(drop, 0, false).color, 0, "Extending Fever cannot repeat wildcard")
	for i in range(4):
		main._advance_fever(0, main.Reaction.new())
	assert_true(not main.fever_active and main.fever_charge == 0, "Quiet placements expire Fever cleanly")
	main._set_cell(2, 5, 4)
	var pulse = main.Reaction.new()
	pulse.resolve(main.grid, [Vector2i(2, 3)], true)
	assert_true(pulse.hits.has(Vector2i(2, 5)), "Fever Diamonds gain extra reach")
	main._set_cell(2, 4, 4, 3)
	main._set_cell(7, 7, 4)
	main._set_cell(6, 7, 0)
	main.power_mode = main.PowerMode.SMASH
	main.smash_count = 1
	main._use_powerup_at(2, 3)
	assert_true(main.grid[7][6] == null and main.total_novas == 1, "Smash triggers mixed-color neighboring pair")

	main._start_new_game()
	main.splash_active = false
	main.fever_moves = 3
	main.fever_extensions = 1
	var original: Array = main._serialize_tray()
	main._on_press(main._slot_rect(3).get_center())
	assert_true(main.hold_selecting, "Tap Hold enters selection")
	main._on_press(main._slot_rect(0).get_center())
	assert_eq(main._serialize_piece(main.held_piece), original[0], "Tap stores selected piece")
	assert_true(not main._hold(1), "Second swap blocked on same tray")
	assert_true(main.run_turns == 0 and main.fever_moves == 3, "Hold consumes neither turn nor Fever")
	main._use_shuffle()
	assert_true(main.hold_used, "Shuffle cannot refresh Hold")
	main._resume_saved_run()
	assert_true(main.hold_used and main.fever_moves == 3 and main.fever_extensions == 1, "Classic restores Hold lock and Fever")
	assert_eq(main._serialize_piece(main.held_piece), original[0], "Classic preserves held piece")
	main.tray = [null, null, null]
	main._refill_tray()
	assert_true(not main.hold_used, "New tray unlocks Hold")
	var before: Array = main._serialize_tray()
	main._on_press(main._slot_rect(2).get_center())
	main._on_release(main._slot_rect(3).get_center())
	assert_eq(main._serialize_tray()[2], original[0], "Drag swaps the reserve back")
	assert_eq(main._serialize_piece(main.held_piece), before[2], "Drag stores outgoing piece")
	assert_true(main._perform_undo(), "Reserve swap supports Undo")
	assert_true(not main.hold_used and main._serialize_tray() == before, "Undo restores tray and unlock")
	main._start_daily_challenge(true)
	assert_true(main.held_piece == null and not main.fever_active, "Daily starts with separate reserve and Fever")
	var rng_before: int = main.daily_rng.state
	main._hold(1)
	var daily_tray: Array = main._serialize_tray()
	assert_true(main._perform_undo(), "Undo first Daily deposit")
	assert_eq(main.daily_rng.state, rng_before, "Daily Hold undo restores generator")
	main._hold(1)
	assert_eq(main._serialize_tray(), daily_tray, "Daily replacement is deterministic")
	main._resume_saved_daily()
	assert_true(main.held_piece != null and main.hold_used, "Daily restores reserve and lock")
	main._start_new_game()
	main.grid = main._create_empty_grid()
	for y in range(8):
		for x in range(8):
			main._set_cell(x, y, 1)
	main.grid[0][0] = null
	main.tray = [main.tray[0], main.tray[0].duplicate(true), null]
	main._update_tray_fit()
	var untouched = main._serialize_tray()[1]
	main.smash_count = 0
	main.bomb_count = 0
	main.shuffle_count = 0
	main._check_game_over()
	assert_eq(main.state, main.State.PLAYING, "Available Hold prevents premature game over")
	assert_true(main._hold(0) and main._has_any_playable_move(), "Hold rescues a blocked tray")
	assert_eq(main._serialize_tray()[1], untouched, "Emergency replacement stays in the selected slot")
	main.hold_used = false
	assert_true(not main._hold(0), "Cannot swap away last live move for blocked reserve")

	main._start_new_game()
	main.grid = main._create_empty_grid()
	main._set_cell(3, 3, 1, 2)
	main._set_cell(3, 4, 2, 3, 0, true)
	main._set_cell(0, 0, 2)
	main.smash_count = 1
	main.power_mode = main.PowerMode.SMASH
	main._use_powerup_at(3, 3)
	assert_true(main.grid[4][3] != null and not main.grid[4][3].ice, "Secondary Smash wave only cracks ice")
	assert_true(main.grid[0][0] != null and main.total_novas == 0, "Shielded Star cannot detonate")
	main.grid = main._create_empty_grid()
	for x in range(7):
		main._set_cell(x, 0, x % 5)
	main._set_cell(2, 0, 1, 3)
	main._set_cell(2, 1, 0, 3)
	main._set_cell(5, 5, 4, 1, 3)
	var clear: Dictionary = main._evaluate_move([Vector2i(7, 0)], 3, false)
	assert_eq(clear.chain.pairs.size(), 1, "Line activates adjacent Stars once")
	assert_eq(clear.nova_sources.size(), 2, "Each detonated Star counts once")
	assert_eq(clear.defused_count, 1, "Preview counts remote timer")
	assert_eq(main._evaluate_move([Vector2i(7, 0)], 3, true).defused_count, 1, "Remote timer credited once")
	main._restore_extras({"fever_active": true})
	assert_eq(main.fever_moves, 5, "Legacy active Fever resumes with five moves")
	main._restore_extras({})
	assert_true(not main.fever_active and main.held_piece == null, "Legacy saves without extras start clean")

func _test_phase_three(main) -> void:
	print("\n[13] Practice, accessibility, previews and safe touch mapping")
	main._return_to_title(false)
	main.last_login_date = ""
	main.login_streak = 0
	main._check_daily_login_bonus()
	assert_eq(main.state, main.State.TITLE, "Login gift never blocks Play")
	var balance: int = main.coins
	main._on_press(main.HOME_REWARD.get_center())
	main._on_press(main.HOME_REWARD.get_center())
	assert_eq(main.coins, balance + 25, "Home gift can be claimed only once")
	main.has_saved_run = false
	main.tutorial_done = false
	main._on_press(main.BTN_PLAY_RECT.get_center())
	assert_eq(main.state, main.State.PRACTICE, "New Classic players get interactive lessons")
	var previous: Array = main._serialize_grid()
	var saved_score: int = main.score
	main._on_press(main.practice.SOURCE.get_center())
	main._on_release(Vector2(55, 300))
	assert_true(main.practice.wrong and not main.practice.solved, "Incorrect drop allows another try")
	main._on_press(main.practice.target_box(main).get_center())
	assert_eq(main.practice.result.fuses[0].new_tier, 2, "Tap alternative creates Diamond")
	main._on_press(main.practice.NEXT.get_center())
	for idx in [1, 2]:
		main._on_press(main.practice.SOURCE.get_center())
		main._on_move(main.practice.target_box(main).get_center())
		main._on_release(main.practice.target_box(main).get_center())
		assert_true(main.practice.solved, "Practice drag solves lesson %d" % (idx + 1))
		if idx == 1:
			assert_eq(main.practice.result.lines_count, 1, "Practice row clears")
			assert_eq(main.practice.result.zap_sources.size(), 1, "Practice row detonates Diamond")
			main._on_press(main.practice.NEXT.get_center())
	assert_eq(main.practice.result.nova_sources.size(), 1, "Last practice lesson triggers Nova")
	assert_eq(main._serialize_grid(), previous, "Practice leaves live board untouched")
	assert_eq(main.score, saved_score, "Practice has no score side effects")
	main._on_press(main.practice.NEXT.get_center())
	assert_true(main.state == main.State.PLAYING and main.tutorial_done and not main.first_move_guide, "Practice opens Classic without a repeated guide")
	assert_eq(main.panel7,"brief","Campaign opens on objective card")
	main._on_press(main.Lab.CLOSE.get_center())
	var grid: Array = main._serialize_grid()
	var tray: Array = main._serialize_tray()
	main._on_press(main.BTN_PAUSE_RECT.get_center() - Vector2(0, main._hud_lift()))
	main._on_press(main.BTN_PAUSE_HOWTO_RECT.get_center())
	main._on_press(main.REPLAY.get_center())
	main._on_press(main.practice.SKIP.get_center())
	assert_eq(main.state, main.State.PAUSED, "Practice from Pause returns safely")
	assert_true(main._serialize_grid() == grid and main._serialize_tray() == tray, "Replay preserves run and tray")
	main._on_press(main.BTN_PAUSE_MENU_RECT.get_center())
	main._on_press(main.HOME_SETTINGS.get_center())
	assert_eq(main.state, main.State.SETTINGS, "Settings accessible from home")
	main.reduced_motion = false
	main._on_press(main.REDUCE_MOTION.get_center())
	var cfg := SaveManager.load_config(main.SAVE_PATH)
	assert_true(cfg.get_value("settings", "reduced_motion", false) and cfg.get_value("settings", "tutorial_done", false), "Motion and lesson preferences persist")
	main.shake_mag = 10.0
	main._process(0.01)
	assert_eq(main.current_shake, Vector2.ZERO, "Reduced motion suppresses screen shake")
	main._on_press(main.BTN_RESUME_RECT.get_center())
	main._on_press(main.BTN_PLAY_RECT.get_center())
	assert_true(main.state == main.State.PLAYING and main._serialize_grid() == grid, "Settings and Continue keep Classic progress")
	main._on_press(main.Lab.CLOSE.get_center())
	var safe := Rect2(16, 72, 508, 840)
	main._fit_safe_area(safe)
	for local in [Vector2.ZERO, Vector2(539,959), main._cell_center(0, 0), main._slot_rect(3).get_center()]:
		var screen: Vector2 = main.layout_offset + local * main.layout_scale
		assert_true(safe.has_point(screen) and main._to_game_pos(screen).is_equal_approx(local), "Inset layout round trip " + str(local))
	main._fit_safe_area(Rect2(0, 0, 540, 1200))
	assert_true(main._slot_rect(3).end.y + main.layout_offset.y <= 1200, "Tall screen keeps reserve in bounds")
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.index = 2
	touch.position = main.layout_offset + main._slot_rect(0).get_center()
	main._input(touch)
	assert_eq(main.dragging_slot, 0, "Native touch starts a drag")
	touch.index = 3
	touch.position = main.layout_offset + main._slot_rect(1).get_center()
	main._input(touch)
	assert_eq(main.dragging_slot, 0, "Second finger cannot steal drag")
	touch.index = 2
	touch.pressed = false
	touch.canceled = true
	main._input(touch)
	assert_true(main.dragging_slot == -1 and main.run_turns == 0, "Interrupted touch cancels without spending a turn")
	main._update_layout_offset(true)
	main._on_press(main._slot_rect(0).get_center())
	var target: Vector2 = main._cell_center(4, 2) + Vector2(29.5, -main.compute_drag_lift(1, DisplayServer.is_touchscreen_available()))
	main._on_move(target)
	var points: int = main.preview.points
	assert_true(main.drag_valid and points > 0 and main._serialize_grid() == grid, "Score preview leaves the board intact")
	var before: int = main.score
	main._on_release(target)
	assert_eq(main.score - before, points, "Actual move matches displayed score")
	for i in range(3):
		assert_true(main._shop_powerup_btn1_rect(i).size.y >= 48 and not main._shop_powerup_btn1_rect(i).intersects(main._shop_powerup_btn3_rect(i)), "Shop touch targets are separated")

func _test_phase_four(main) -> void:
	print("[14] Player progression")
	var p = main.Progression.new()
	var sunday := "2023-12-31"
	var monday := "2024-01-01"
	p.restore(null,sunday)
	assert_eq(p.level(),1,"Older profiles start at level one")
	assert_eq(p.record({"moves":1,"fusions":1,"lines":1},sunday),23,"First fusion awards badge plus move XP")
	assert_eq(p.record({"fusions":1},sunday),2,"No duplicate badge XP")
	assert_true(p.claim(0,0,sunday).is_empty(),"Incomplete mission cannot pay")
	p.record({"moves":200,"tiles":800},sunday)
	var old: Dictionary = p.snapshot()
	assert_true(not p.claim(0,0,sunday).is_empty(),"Daily mission pays")
	assert_true(p.claim(0,0,sunday).is_empty(),"Duplicate claim blocked")
	assert_true(not p.claim(1,0,sunday).is_empty(),"Weekly challenge pays separately")
	p.restore(old,sunday)
	assert_eq(p.ready_count(),2,"Deep snapshot restores unclaimed objectives")
	p.refresh(monday)
	assert_eq(p.ready_count(),0,"Monday at year boundary resets both periods")
	p.record({"moves":200,"tiles":800},monday)
	p.claim(1,0,monday)
	p.refresh("2024-01-02")
	assert_true(p.mission(1,0).claimed and p.mission(0,0).count == 0,"Tuesday preserves weekly claims only")
	for lv in [2,5,10,20,30,50,101]:
		p.xp = p.threshold(lv)-1
		assert_eq(p.level(),lv-1,"XP below mastery boundary")
		p.xp += 1
		assert_eq(p.level(),lv,"XP at mastery boundary")
	var day := GameData.get_today_key()
	main.progress.restore({},day)
	main._start_new_game()
	main._commit_move(0,Vector2i(0,0))
	assert_eq(main.progress.totals.moves,1,"Placement tracked")
	assert_true(main.run_xp > 0,"Placement grants run XP")
	assert_true(main._perform_undo(),"Undo progression move")
	assert_eq(main.progress.xp,0,"Undo restores XP")
	assert_true(main.progress.totals.is_empty(),"Undo restores lifetime stats")
	main._record_progress({"moves":100,"tiles":400})
	var earned: int = main.run_xp
	main._return_to_title(true)
	main._on_press(main.ProgressUI.HOME.get_center())
	assert_eq(main.state,main.State.PROGRESS,"Home opens progress")
	var coins_before: int = main.coins
	main._on_press(Vector2(430,506))
	main._on_press(Vector2(430,506))
	assert_eq(main.coins,coins_before+3,"Claim adds coins only once")
	main.progress.restore({},day)
	main._load_save()
	assert_eq(main.progress.xp,earned+20,"Claim XP persists")
	assert_true(main.progress.mission(0,0).claimed,"Claim flag persists")
	assert_true(main._resume_saved_run(),"Claim preserves Classic")
	assert_eq(main.run_xp,earned,"Run XP persists separately")
	main._complete_stage()
	assert_eq(main.progress.totals.stages,1,"Classic completion tracked")
	main.daily_completed_date = ""
	main._start_daily_challenge()
	main._complete_stage()
	var first: int = main.progress.xp
	main._start_daily_challenge()
	main._complete_stage()
	assert_eq(main.progress.xp,first,"Daily replay cannot repeat win XP")
	assert_eq(main.progress.totals.daily_wins,1,"Daily wins count once per date")

func _test_phase_five(g) -> void:
	print("[15] Animation scheduling, quality and playback")
	g._start_new_game()
	g.reduced_motion = false
	g.motion.configure(3,false)
	g._process(0.016)
	assert_true(g.motion.glints.material != null,"Board surface shader ready")
	var calls := []
	g.motion.later(0.2,calls.append.bind(2))
	g.motion.later(0.1,calls.append.bind(1))
	g.motion.later(0.2,calls.append.bind(3))
	g._process(0.09)
	assert_true(calls.is_empty(),"No early reaction impacts")
	g._process(0.13)
	assert_eq(calls,[1,2,3],"Order survives missed frames")
	g.motion.later(0.04,calls.append.bind(4))
	g._reset_visuals()
	g._process(0.12)
	assert_eq(calls,[1,2,3],"Cleared events cannot leak into new runs")
	g.motion.configure(1,false)
	g._spawn_nova_burst(Vector2(260,340),[Vector2(10,10),Vector2(20,20),Vector2(30,30),Vector2(40,40),Vector2(50,50)],2)
	assert_eq(g.lightning_arcs.size(),4,"Low mode caps simultaneous arcs")
	assert_true(g.refract_waves.is_empty(),"Low mode skips screen reads")
	g._spawn_burst(Vector2.ZERO,Color.WHITE,999)
	assert_eq(g.particles.size(),52,"Low mode enforces particle cap")
	for i in 15:
		g._process(0.08)
	assert_eq(g.particles.size(),0,"Particles return to pool")
	assert_true(g.motion.pool.size() >= 52,"Pool retains recycled particles")
	var available: int = g.motion.pool.size()
	g._spawn_burst(Vector2.ZERO,Color.WHITE,2)
	assert_true(g.motion.pool.size() < available,"Burst reuses particles")
	g._reset_visuals()
	g.reduced_motion = true
	g._process(0.016)
	g._spawn_bomb_blast(Vector2.ZERO)
	g._spawn_burst(Vector2.ZERO,Color.WHITE,16)
	assert_true(g.vfx_bursts.is_empty() and g.particles.is_empty(),"Quiet mode skips effect allocation")
	assert_true(not g.motion.glints.visible,"Quiet mode disables moving reflections")
	g.reduced_motion = false
	g.motion.configure(0,false)
	for i in 65:
		g.motion.sample(0.034)
	assert_true(g.motion.quality < 2,"Auto scales down at sustained low FPS")
	for i in 610:
		g.motion.sample(1.0/60.0)
	assert_eq(g.motion.quality,2,"Auto recovers after stable play")
	g.state = g.State.SETTINGS
	g._on_press(g.motion.SETTING.get_center())
	var config := ConfigFile.new()
	config.load(g.SAVE_PATH)
	assert_eq(config.get_value("settings","graphics",0),1,"Graphics choice persists")

func _test_phase_six(g) -> void:
	var path := "user://test-growth-only.cfg"
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var tracker = preload("res://scripts/growth.gd").new()
	var logger = g.analytics
	tracker.setup(logger,false,path)
	var query: String = tracker.query(true,48650,"0123456789abcdef")
	tracker.accept(query,true)
	assert_eq(tracker.pending.score,48650,"Daily target transferred from referrer")
	assert_eq(tracker.pending.day,GameData.get_today_key(),"Daily date transferred")
	assert_eq(tracker.pending.invite,"0123456789abcdef","Share token preserved")
	tracker.accept("utm_source=instagram&utm_campaign=video4",true)
	assert_eq(tracker.config.get_value("install","source"),"player","First-touch install source is immutable")
	tracker.pending = {}
	tracker.accept("utm_source=tiktok&utm_campaign=launch",false)
	assert_true(tracker.pending.is_empty(),"Social campaign cannot force daily play")
	var invalid: Dictionary = tracker.parse("ref=unknown&score=-1&day=fake&utm_source=unknown&utm_campaign=%3Cscript%3E")
	assert_true(invalid.invite == "" and invalid.score == 0 and invalid.day == "" and invalid.campaign == "" and invalid.source == "other","Reject invalid link fields")
	tracker.config.set_value("install","day","2026-02-28")
	tracker.played({"moves":1,"fusions":1},false,"2026-02-28")
	var before: int = logger.event_count
	tracker.setup(logger,true,path)
	tracker.played({"moves":1,"fusions":1},true,"2026-02-28")
	assert_eq(logger.event_count,before,"First actions and active day survive relaunch")
	for age in [1,7,30]:
		var day := Time.get_date_string_from_unix_time(Time.get_unix_time_from_datetime_string("2026-02-28T00:00:00")+age*86400)
		tracker.played({"moves":1},false,day)
		var metric: Dictionary = logger.recent_events.back()
		assert_true(metric.event == "active_day" and metric.data.age_days == age,"Exact cohort return day %d" % age)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

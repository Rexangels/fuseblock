extends Node2D

const Reaction = preload("res://scripts/chain_reaction.gd")

const Practice = preload("res://scripts/practice.gd")
const Ui = preload("res://scripts/game_ui.gd")
const HOME_SETTINGS := Rect2(382, 26, 60, 56)
const HOME_REWARD := Rect2(42, 732, 456, 116)
const REDUCE_MOTION := Rect2(82, 342, 376, 52)
const REPLAY := Rect2(58, 706, 186, 48)
var practice: Practice
var tutorial_done := false
var reduced_motion := false
var motion := preload("res://scripts/animation_director.gd").new()
var menu_delta := 0.0
var layout_scale := 1.0
var vertical_room := 0.0
var active_touch := -1
var pending_day := 0

const VIEW_W: float = 540.0
const VIEW_H: float = 960.0

const GRID_SIZE: int = GameData.GRID_SIZE
const CELL_SIZE: float = 55.0
const CELL_GAP: float = 4.0
const STEP: float = CELL_SIZE + CELL_GAP # 59.0
const BOARD_W: float = GRID_SIZE * CELL_SIZE + (GRID_SIZE - 1) * CELL_GAP # 468.0
const BOARD_PAD: float = 12.0
const BOARD_POS: Vector2 = Vector2((VIEW_W - BOARD_W) * 0.5, 198.0) # (36, 198)
const BOARD_FRAME_RECT: Rect2 = Rect2(
	BOARD_POS.x - BOARD_PAD,
	BOARD_POS.y - BOARD_PAD,
	BOARD_W + BOARD_PAD * 2.0,
	BOARD_W + BOARD_PAD * 2.0
)

# Three playable slots and a reserve.
const TRAY_Y: float = 804.0
const TRAY_H: float = 132.0
const TRAY_GAP: float = 12.0
const TRAY_SLOT_W: float = 114.0
const TRAY_START_X: float = (VIEW_W - (TRAY_SLOT_W * 4.0 + TRAY_GAP * 3.0)) * 0.5
const TRAY_PREVIEW_SCALE: float = 0.42

# Top HUD & Gameplay buttons
const BTN_SHOP_RECT: Rect2 = Rect2(334, 18, 112, 60)
const BTN_PAUSE_RECT: Rect2 = Rect2(456, 18, 60, 60)
const BTN_UNDO_RECT: Rect2 = Rect2(386, 681, 130, 46)
const BTN_SMASH_RECT: Rect2 = Rect2(24, 733, 156, 58)
const BTN_BOMB_RECT: Rect2 = Rect2(192, 733, 156, 58)
const BTN_SHUFFLE_RECT: Rect2 = Rect2(360, 733, 156, 58)
const GOAL_CARD_RECT: Rect2 = Rect2(24, 114, 354, 64)
const GOAL_CARD_FULL_RECT: Rect2 = Rect2(24, 114, 492, 64)
const BOUNTY_CARD_RECT: Rect2 = Rect2(388, 114, 128, 64)

# Overlay buttons (sized >= 48px tall for comfortable Android 48dp touch targets)
const BTN_TITLE_HELP_RECT: Rect2 = Rect2(26, 26, 106, 56)
const BTN_TITLE_EXIT_RECT: Rect2 = Rect2(454, 26, 60, 56)
const BTN_PLAY_RECT: Rect2 = Rect2(42, 410, 456, 92)
const BTN_DAILY_RECT: Rect2 = Rect2(42, 524, 456, 90)
const BTN_NEW_FROM_TITLE_RECT: Rect2 = Rect2(42, 635, 220, 70)
const BTN_SHOP_FROM_TITLE_RECT: Rect2 = Rect2(278, 635, 220, 70)
const BTN_SHOP_WIDE_TITLE_RECT: Rect2 = Rect2(42, 635, 456, 70)

const BTN_NEXT_STAGE_RECT: Rect2 = Rect2(82, 520, 376, 76)
const BTN_DOUBLE_COINS_RECT: Rect2 = Rect2(82, 614, 376, 56)
const BTN_SHARE_CLEAR_RECT: Rect2 = Rect2(82, 686, 376, 52)

const BTN_REVIVE_RECT: Rect2 = Rect2(82, 566, 376, 56)
const BTN_RETRY_RECT: Rect2 = Rect2(82, 478, 376, 72)
const BTN_GAMEOVER_MENU_RECT: Rect2 = Rect2(82, 706, 180, 56)
const BTN_SHARE_GAMEOVER_RECT: Rect2 = Rect2(278, 706, 180, 56)
const BTN_GAMEOVER_UNDO_RECT: Rect2 = Rect2(82, 636, 376, 52)

# Pause modal buttons (all >= 48px tall)
const BTN_SFX_TOGGLE_RECT: Rect2 = Rect2(82, 208, 118, 56)
const BTN_MUSIC_TOGGLE_RECT: Rect2 = Rect2(211, 208, 118, 56)
const BTN_HAP_TOGGLE_RECT: Rect2 = Rect2(340, 208, 118, 56)
const BTN_CB_TOGGLE_RECT: Rect2 = Rect2(82, 278, 376, 52)
const BTN_PAUSE_SHOP_RECT: Rect2 = Rect2(82, 410, 186, 52)
const BTN_PAUSE_HOWTO_RECT: Rect2 = Rect2(280, 410, 178, 52)
const BTN_RESUME_RECT: Rect2 = Rect2(82, 482, 376, 70)
const BTN_PAUSE_RESTART_RECT: Rect2 = Rect2(82, 568, 182, 56)
const BTN_PAUSE_MENU_RECT: Rect2 = Rect2(276, 568, 182, 56)
const BTN_PAUSE_EXIT_RECT: Rect2 = Rect2(82, 640, 376, 50)
const BTN_PRIVACY_RECT: Rect2 = Rect2(82, 706, 376, 48)

# Exit & Reset confirmation modal buttons + How-To-Play close
const BTN_EXIT_STAY_RECT: Rect2 = Rect2(115, 476, 310, 52)
const BTN_EXIT_QUIT_RECT: Rect2 = Rect2(115, 540, 310, 50)
const BTN_RESET_CANCEL_RECT: Rect2 = Rect2(115, 476, 310, 52)
const BTN_RESET_CONFIRM_RECT: Rect2 = Rect2(115, 540, 310, 50)
const BTN_HOWTO_CLOSE_RECT: Rect2 = Rect2(115, 760, 310, 54)

# Refill mini-modal buttons
const BTN_REFILL_AD_RECT: Rect2 = Rect2(94, 434, 352, 52)
const BTN_REFILL_COIN_RECT: Rect2 = Rect2(94, 498, 170, 62)
const BTN_REFILL_PACK3_RECT: Rect2 = Rect2(276, 498, 170, 62)
const BTN_REFILL_SHOP_RECT: Rect2 = Rect2(115, 568, 310, 44)
const BTN_REFILL_CLOSE_RECT: Rect2 = Rect2(130, 620, 280, 50)

# Shop modal buttons
const BTN_SHOP_CLOSE_RECT: Rect2 = Rect2(442, 110, 50, 50)
const BTN_SHOP_TAB_ITEMS: Rect2 = Rect2(54, 168, 210, 46)
const BTN_SHOP_TAB_PACKS: Rect2 = Rect2(276, 168, 210, 46)
const BTN_SHOP_GOTO_PACKS: Rect2 = Rect2(297, 726, 189, 54)
const BTN_TOOLKIT := Rect2(54,726,233,54)
const BTN_RESTORE_RECT: Rect2 = Rect2(140, 662, 260, 48)
const BTN_IAP_CONFIRM_RECT: Rect2 = Rect2(115, 496, 310, 52)
const BTN_IAP_CANCEL_RECT: Rect2 = Rect2(115, 560, 310, 50)

const SAVE_PATH: String = "user://fuseblock_save.cfg"
const SAVE_TMP_PATH: String = "user://fuseblock_save.tmp"
const BACK_DEBOUNCE_MS: int = 320
const MAX_STREAK_FREEZES: int = 2
const SPLASH_DUR: float = 1.95
const FUSE_CHARGE_GOAL: int = 15
const MAX_SMASH: int = 99
const MAX_BOMB: int = 99
const MAX_SHUFFLE: int = 99
const FEVER_THRESHOLD: int = 6
const REFILL_COIN_COST: int = 45
const REFILL_PACK3_COST: int = 120
const SNAP_MAX_DIST_CELLS: float = 0.72

enum State { TITLE, PLAYING, STAGE_CLEAR, GAME_OVER, PAUSED, SHOP, REFILL, IAP_CONFIRM, EXIT_CONFIRM, CONFIRM_RESET, HOW_TO_PLAY, SETTINGS, PRACTICE, PROGRESS }
const Progression = preload("res://scripts/progression.gd")
const ProgressUI = preload("res://scripts/progress_ui.gd")
var progress := Progression.new()
var progress_ui := ProgressUI.new()
var progress_clock := 0.0
var run_xp := 0
enum PowerMode { NONE, SMASH, BOMB }

var state: int = State.TITLE
var return_state: int = State.PLAYING
var sfx: SoundFX
var monet: Monetization
var analytics: Analytics
var gem_art: GemArt
var pending_iap_product: Dictionary = {}
var ambient_particles: Array = []

# Animated Veltro Games Studio Splash (replaces Godot logo with seamless dissolve into Title)
var splash_active: bool = true
var splash_t: float = 0.0
var splash_chime_played: bool = false
var splash_motes: Array = []

# Responsive tall-phone / notch layout offset (cached on resize — zero per-frame Android JNI stalls!)
var layout_offset: Vector2 = Vector2.ZERO
var viewport_sz: Vector2 = Vector2(VIEW_W, VIEW_H)
var _last_vp_sz: Vector2 = Vector2.ZERO

# Active Theme + Persistent Studio Economy & Retention
var theme_id: String = "midnight"
var theme: Dictionary = GameData.THEMES[0]
var unlocked_themes: Array = ["midnight"]
var coins: int = 25
var has_saved_run: bool = false
var saved_run_stage: int = 1
var has_saved_daily: bool = false
var pending_reset_kind: String = "" # "new_classic", "restart_classic", "restart_daily"
var undo_used_this_run: bool = false
var undo_snapshot: Dictionary = {}
var last_daily_replay: bool = false

# Persistent Power-Up Inventory (carries across runs — gives Coins, Chests & Ads real value!)
var smash_count: int = 2
var bomb_count: int = 2
var shuffle_count: int = 2

# Daily Login Streak + Daily Challenge Mode + Streak Freeze Forgiveness
var last_login_date: String = ""
var login_streak: int = 1
var pending_login_reward: Dictionary = {}
var daily_completed_date: String = ""
var daily_streak: int = 0
var streak_freezes: int = 1
var days_toward_freeze: int = 0
var last_daily_freeze_used: int = 0
var last_daily_freeze_earned: bool = false
var is_daily_mode: bool = false
var daily_rng: RandomNumberGenerator = RandomNumberGenerator.new()

# Accessibility, Session Diagnostics & Android 16 Back Debounce
var colorblind_mode: bool = false
var session_count: int = 0
var has_fired_first_nova: bool = false
var run_turns: int = 0
var run_start_ms: int = 0
var _last_back_ms: int = -1000
var _drag_start_pos: Vector2 = Vector2.ZERO

# Grid & Tray
var grid: Array = []
var tray: Array = [null, null, null]

# Progression & stats
var score: int = 0
var display_score: float = 0.0
var best_score: int = 0
var best_stage: int = 1
var new_best_flag: bool = false
var combo: int = 0
var combo_grace: int = 0
const FEVER_LENGTH := 5
var fever_charge := 0
var fever_moves := 0
var fever_extensions := 0
var fever_active: bool:
	get: return fever_moves > 0
var held_piece = null
var hold_used := false
var hold_selecting := false
var advanced_help := false
const HELP_TOGGLE := Rect2(254, 706, 228, 48)
var fever_embers: Array = []
var board_flash_col: Color = Color(1, 1, 1, 0)
var board_flash_alpha: float = 0.0
var best_combo: int = 0
var total_fuses: int = 0
var total_novas: int = 0
var total_defused: int = 0
var total_ice_cracked: int = 0
var fuse_charge: int = 0
var power_mode: int = PowerMode.NONE
var revived_this_run: bool = false
var score_pop: float = 0.0
var first_move_guide: bool = true
var guide_anchor: Vector2i = Vector2i(4, 2)
var guide_slot: int = 0

# Stage / Level Objective + Star Chests + Challenge Stages + Rotating Color Bounty
var stage: int = 1
var stage_goal_kind: String = "fuse"
var stage_goal_target: int = 3
var stage_goal_prog: int = 0
var is_challenge_stage: bool = false
var last_stage_chest: bool = false
var display_goal_prog: float = 0.0
var goal_pulse: float = 0.0
var stage_intro_timer: float = 0.0
var last_stage_reward_text: String = ""
var last_stage_bonus: int = 0
var last_stage_coins: int = 0
var last_stage_coins_doubled: bool = false
var last_stage_stones: int = 0
var stage_clear_num: int = 1
var goal_orbs: Array = []
var bounty_color: int = 0
var quiet_streak: int = 0

# Refill modal target ("smash", "bomb", "shuffle"), Shop tab, Contextual Tips & Share toast
var refill_target: String = ""
var shop_tab: int = 0 # 0 = Power-Ups & Themes, 1 = Coin Packs & VIP
var shop_toast: String = ""
var shop_toast_timer: float = 0.0
var seen_tips: Dictionary = {}
var tip_text: String = ""
var tip_timer: float = 0.0
var daily_goal_title: String = "FROST BREAKER"
var ui_icons: Dictionary = {}

# Drag + Smooth Snap-Back state
var dragging_slot: int = -1
var drag_pos: Vector2 = Vector2.ZERO
var drag_anchor: Vector2i = Vector2i(-1, -1)
var drag_valid: bool = false
var preview: Dictionary = {}
var hover_hammer_cell: Vector2i = Vector2i(-1, -1)
var snap_back: Dictionary = {} # { slot, from, to, t, dur }

# Effects & zero-churn style rendering
var time_elapsed: float = 0.0
var shake_mag: float = 0.0
var hitstop_timer: float = 0.0
var particles: Array = []
var shockwaves: Array = []
var fly_tiles: Array = []
var float_texts: Array = []
var beams: Array = []
var vfx_bursts: Array = []
var lightning_arcs: Array = []
var refract_waves: Array = []
var bg_orbs: Array = []
var static_box_cache: Dictionary = {}
var _dyn_sb: StyleBoxFlat
var _cur_draw_origin: Vector2 = Vector2.ZERO
var current_shake: Vector2 = Vector2.ZERO
var _fever_blend: float = 0.0

# GPU Shader Layers (mobile GL Compatibility 60 FPS)
var _white_px_tex: ImageTexture
var _soft_glow_tex: ImageTexture
var _bg_shader_layer: Node2D
var _bg_shader_mat: ShaderMaterial
var _ice_shader_layer: Node2D
var _ice_shader_mat: ShaderMaterial
var _vfx_shader_layer: Node2D
var _vfx_shader_mat: ShaderMaterial
var _shockwave_shader_layer: Node2D
var _shockwave_shader_mat: ShaderMaterial
var _top_fx_layer: Node2D

# Bundled Fredoka bold & medium fonts
var font_bold: Font
var font_med: Font

var growth := preload("res://scripts/growth.gd").new()

func _ready() -> void:
	randomize()
	get_tree().set_auto_accept_quit(false)
	_init_fonts()
	_load_ui_icons()
	_dyn_sb = StyleBoxFlat.new()
	gem_art = GemArt.new()
	_init_shader_layers()
	sfx = SoundFX.new()
	add_child(sfx)
	monet = Monetization.new()
	add_child(monet)
	analytics = Analytics.new()
	add_child(analytics)
	monet.rewarded_completed.connect(_on_rewarded_completed)
	monet.purchase_completed.connect(_on_purchase_completed)
	monet.restore_completed.connect(_on_restore_completed)
	monet.ad_impression_gated.connect(_on_ad_impression_gated)
	monet.ad_exit_detected.connect(_on_ad_exit_detected)
	monet.rv_funnel_event.connect(_on_rv_funnel_event)
	monet.iap_entitlement_event.connect(_on_iap_entitlement_event)
	monet.ad_playback_state_changed.connect(_on_ad_playback_state_changed)
	monet.ad_unavailable.connect(_on_ad_unavailable)
	_init_bg_orbs()
	_init_ambient_particles()
	_init_splash_motes()
	_load_save()
	growth.setup(analytics,session_count > 0)
	session_count += 1
	monet.set_session_count(session_count)
	analytics.track("session_ready", {
		"session_num": session_count,
		"colorblind": 1 if colorblind_mode else 0,
		"remove_ads": 1 if monet.remove_ads else 0,
	})
	_save_profile_only()
	_apply_theme(theme_id if trial_world.is_empty() else trial_world, not trial_world.is_empty())
	_init_demo_board()
	_update_layout_offset()
	_check_daily_login_bonus()
	queue_redraw()

func _load_ttf(res_path: String) -> Font:
	if ResourceLoader.exists(res_path):
		var res = load(res_path)
		if res is Font:
			return res
	var ff := FontFile.new()
	if ff.load_dynamic_font(res_path) == OK:
		return ff
	return ThemeDB.fallback_font

func _init_fonts() -> void:
	font_bold = _load_ttf("res://assets/fonts/GameBold.ttf")
	font_med = _load_ttf("res://assets/fonts/GameMed.ttf")
	if font_med == ThemeDB.fallback_font:
		font_med = font_bold

func _load_ui_icons() -> void:
	var names: Array[String] = [
		"smash", "bomb", "shuffle", "coin", "crown", "gear", "chest", "daily",
		"freeze", "noads", "coins_pile", "flame", "revive", "logo_wordmark", "veltro_mark",
		"core_t2", "core_t3", "fx_bomb_blast", "fx_nova_burst",
	]
	for nm in names:
		var path: String = "res://assets/icons/%s.png" % nm
		if ResourceLoader.exists(path):
			var tex = load(path)
			if tex is Texture2D:
				ui_icons[nm] = tex
				continue
		var abs_img := Image.new()
		if abs_img.load(path) == OK:
			ui_icons[nm] = ImageTexture.create_from_image(abs_img)

func _draw_ui_icon(name: String, center: Vector2, size: float, tint: Color = Color.WHITE) -> bool:
	if not ui_icons.has(name):
		return false
	var tex: Texture2D = ui_icons[name]
	if tex == null:
		return false
	var r := Rect2(center - Vector2(size * 0.5, size * 0.5), Vector2(size, size))
	draw_texture_rect(tex, r, false, tint)
	return true

func _draw_ui_icon_rotated(name: String, center: Vector2, size: float, rot: float, tint: Color = Color.WHITE) -> bool:
	if not ui_icons.has(name):
		return false
	var tex: Texture2D = ui_icons[name]
	if tex == null:
		return false
	draw_set_transform(_cur_draw_origin + center * layout_scale, rot, Vector2.ONE * layout_scale)
	draw_texture_rect(tex, Rect2(-Vector2(size * 0.5, size * 0.5), Vector2(size, size)), false, tint)
	draw_set_transform(_cur_draw_origin, 0.0, Vector2.ONE * layout_scale)
	return true

func _draw_ui_icon_rect(name: String, rect: Rect2, tint: Color = Color.WHITE) -> bool:
	if not ui_icons.has(name):
		return false
	var tex: Texture2D = ui_icons[name]
	if tex == null:
		return false
	draw_texture_rect(tex, rect, false, tint)
	return true

func _init_splash_motes() -> void:
	splash_motes.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261222
	for i in range(14):
		var is_gold: bool = (i % 2 == 1)
		var angle: float = rng.randf_range(-PI * 0.92, -PI * 0.08)
		var speed: float = rng.randf_range(28.0, 74.0)
		splash_motes.append({
			"ox": rng.randf_range(-34.0, 34.0),
			"oy": rng.randf_range(-24.0, 18.0),
			"vx": cos(angle) * speed * 0.55,
			"vy": sin(angle) * speed,
			"sz": rng.randf_range(2.2, 4.4),
			"delay": rng.randf_range(0.32, 0.72),
			"col": Color("FFD56B") if is_gold else Color("6EEBFF"),
		})

func _init_shader_layers() -> void:
	# 4x4 pure white texture guarantees normalized 0..1 UVs on CanvasItem shader quads
	var w_img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	w_img.fill(Color.WHITE)
	_white_px_tex = ImageTexture.create_from_image(w_img)

	# 64x64 smooth radial soft glow texture for additive T3 Prism Aura & Urgent Hazard glow
	var g_sz: int = 64
	var g_img := Image.create(g_sz, g_sz, false, Image.FORMAT_RGBA8)
	var half: float = float(g_sz) * 0.5
	for gy in range(g_sz):
		for gx in range(g_sz):
			var d: float = Vector2(float(gx) + 0.5 - half, float(gy) + 0.5 - half).length() / half
			var falloff: float = pow(clampf(1.0 - d, 0.0, 1.0), 2.1)
			g_img.set_pixel(gx, gy, Color(1.0, 1.0, 1.0, falloff))
	_soft_glow_tex = ImageTexture.create_from_image(g_img)

	_bg_shader_mat = _load_shader_mat("res://shaders/living_backdrop.gdshader")
	_ice_shader_mat = _load_shader_mat("res://shaders/ice_crystal.gdshader")
	_vfx_shader_mat = _load_shader_mat("res://shaders/vfx_energy.gdshader")
	_shockwave_shader_mat = _load_shader_mat("res://shaders/shockwave_refract.gdshader")

	_bg_shader_layer = Node2D.new()
	_bg_shader_layer.name = "BgShaderLayer"
	_bg_shader_layer.z_index = -2
	if _bg_shader_mat != null:
		_bg_shader_layer.material = _bg_shader_mat
	_bg_shader_layer.draw.connect(_on_draw_bg_shader)
	add_child(_bg_shader_layer)

	_ice_shader_layer = Node2D.new()
	_ice_shader_layer.name = "IceShaderLayer"
	_ice_shader_layer.z_index = 1
	if _ice_shader_mat != null:
		_ice_shader_layer.material = _ice_shader_mat
	_ice_shader_layer.draw.connect(_on_draw_ice_shader)
	add_child(_ice_shader_layer)

	_vfx_shader_layer = Node2D.new()
	_vfx_shader_layer.name = "VfxShaderLayer"
	_vfx_shader_layer.z_index = 2
	if _vfx_shader_mat != null:
		_vfx_shader_layer.material = _vfx_shader_mat
	_vfx_shader_layer.draw.connect(_on_draw_vfx_shader)
	add_child(_vfx_shader_layer)

	_shockwave_shader_layer = Node2D.new()
	_shockwave_shader_layer.name = "ShockwaveShaderLayer"
	_shockwave_shader_layer.z_index = 3
	if _shockwave_shader_mat != null:
		_shockwave_shader_layer.material = _shockwave_shader_mat
	_shockwave_shader_layer.draw.connect(_on_draw_shockwave_shader)
	add_child(_shockwave_shader_layer)

	motion.glints = Node2D.new()
	motion.glints.name = "SurfaceLight"
	motion.glints.z_index = 1
	motion.glints.material = _load_shader_mat("res://shaders/surface_light.gdshader")
	motion.glints.draw.connect(motion.surfaces.bind(self))
	add_child(motion.glints)

	_top_fx_layer = Node2D.new()
	_top_fx_layer.name = "TopFxLayer"
	_top_fx_layer.z_index = 4
	_top_fx_layer.draw.connect(_on_draw_top_fx)
	add_child(_top_fx_layer)

func _load_shader_mat(path: String) -> ShaderMaterial:
	if not ResourceLoader.exists(path):
		return null
	var sh = load(path)
	if sh is Shader:
		var mat := ShaderMaterial.new()
		mat.shader = sh
		return mat
	return null

func _shaders_active_for_board() -> bool:
	return panel7.is_empty() and (state == State.PLAYING or (state in [State.STAGE_CLEAR,State.GAME_OVER] and motion.finish_time > 0)) and not splash_active and (monet == null or not monet.mock_ad_active) and _ice_shader_mat != null

func _sync_backdrop_shader_theme() -> void:
	if _bg_shader_mat == null or theme.is_empty():
		return
	var top_c: Color = theme["bg"]
	var bot_c: Color = theme.get("bg_bottom", top_c.lightened(0.08))
	var orbs: Array = theme.get("orbs", [])
	var oa: Color = orbs[0] if orbs.size() > 0 else Color(0.45, 0.36, 0.95, 0.22)
	var ob: Color = orbs[1] if orbs.size() > 1 else Color(0.16, 0.72, 0.88, 0.18)
	_bg_shader_mat.set_shader_parameter("u_top_col", top_c)
	_bg_shader_mat.set_shader_parameter("u_bot_col", bot_c)
	_bg_shader_mat.set_shader_parameter("u_orb_a", oa)
	_bg_shader_mat.set_shader_parameter("u_orb_b", ob)

func _apply_theme(id: String, trial := false) -> void:
	if not trial:
		trial_world = ""
		trial_left = 0
		theme_id = id
	if sfx != null:
		sfx.set_world(id)
	if not reduced_motion:
		motion.theme_time = 0.3
	theme = GameData.get_theme(id)
	static_box_cache.clear()
	if gem_art != null:
		gem_art.bake_for_theme(theme, colorblind_mode)
	_sync_backdrop_shader_theme()
	RenderingServer.set_default_clear_color(theme["bg"])
	for i in range(mini(bg_orbs.size(), theme["orbs"].size())):
		bg_orbs[i]["col"] = theme["orbs"][i]
	board_flash_col = _theme_color(3)
	board_flash_alpha = 0.45

func _toggle_colorblind_mode() -> void:
	colorblind_mode = not colorblind_mode
	if gem_art != null:
		gem_art.rebake_gems(theme, colorblind_mode)
	if analytics != null:
		analytics.track("colorblind_toggle", { "enabled": 1 if colorblind_mode else 0 })
	_save_profile_only()
	sfx.button()
	queue_redraw()

func _init_ambient_particles() -> void:
	ambient_particles.clear()
	for i in range(16):
		ambient_particles.append({
			"x": motion.rng.randf_range(0.0, VIEW_W),
			"y": motion.rng.randf_range(0.0, VIEW_H),
			"sz": motion.rng.randf_range(2.2, 5.5),
			"spd": motion.rng.randf_range(16.0, 44.0),
			"ph": motion.rng.randf_range(0.0, TAU),
			"rot": motion.rng.randf_range(0.0, TAU),
		})

func _theme_color(idx: int) -> Color:
	return theme["colors"][clampi(idx, 0, 4)]

func _theme_hi(idx: int) -> Color:
	return theme["highlights"][clampi(idx, 0, 4)]

func _theme_sh(idx: int) -> Color:
	return theme["shadows"][clampi(idx, 0, 4)]

func _update_layout_offset(force: bool = false) -> void:
	if not is_inside_tree():
		return
	var cur_vp: Vector2 = get_viewport_rect().size
	if not force and cur_vp == _last_vp_sz:
		return
	_last_vp_sz = cur_vp
	viewport_sz = cur_vp
	if viewport_sz.x <= 1.0 or viewport_sz.y <= 1.0:
		viewport_sz = Vector2(VIEW_W, VIEW_H)
	var area := Rect2(Vector2.ZERO, viewport_sz)
	if OS.has_feature("mobile"):
		var win := Vector2(DisplayServer.window_get_size())
		var safe := Rect2(DisplayServer.get_display_safe_area())
		if win.x > 0 and win.y > 0 and safe.has_area():
			var factor := viewport_sz / win
			var inset := area.intersection(Rect2((safe.position - Vector2(DisplayServer.window_get_position())) * factor, safe.size * factor))
			if inset.has_area():
				area = inset
	_fit_safe_area(area)

func _fit_safe_area(area: Rect2) -> void:
	layout_scale = minf(area.size.x / VIEW_W, area.size.y / VIEW_H)
	vertical_room = clampf((area.size.y / layout_scale - VIEW_H) * 0.5, 0, 100)
	layout_offset = area.get_center() - Vector2(VIEW_W, VIEW_H) * layout_scale * 0.5

func _to_game_pos(screen_pos: Vector2) -> Vector2:
	return (screen_pos - layout_offset) / layout_scale

func _is_live_run_state(st: int = -1) -> bool:
	var s: int = state if st < 0 else st
	return s == State.PLAYING or s == State.PAUSED or s == State.STAGE_CLEAR or s == State.REFILL or s == State.CONFIRM_RESET

func _persist_current_state() -> void:
	var active_st: int = return_state if (state == State.EXIT_CONFIRM or state == State.SHOP or state == State.HOW_TO_PLAY or state == State.PRACTICE or state == State.IAP_CONFIRM or state == State.CONFIRM_RESET) else state
	if _is_live_run_state(active_st) and grid.size() == GRID_SIZE:
		if is_daily_mode:
			_save_daily_run()
		else:
			_save_classic_run()
	else:
		_save_profile_only()

func _return_to_title(save_current_run: bool = false) -> void:
	_reset_visuals()
	_cancel_pointer()
	_check_daily_login_bonus()
	if save_current_run:
		if is_daily_mode:
			_save_daily_run()
		else:
			_save_classic_run()
	endless = false
	is_daily_mode = false
	power_mode = PowerMode.NONE
	dragging_slot = -1
	state = State.TITLE
	_init_demo_board()
	sfx.button()

func _request_exit_confirm() -> void:
	if state == State.EXIT_CONFIRM:
		return
	_persist_current_state()
	return_state = state
	state = State.EXIT_CONFIRM
	sfx.button()

func _quit_app() -> void:
	_persist_current_state()
	if analytics != null:
		analytics.flush()
	# Stop BGM players cleanly so audio never lingers during Android Activity exit
	if sfx != null:
		sfx.set_music_enabled(false)
	if is_inside_tree():
		get_tree().quit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_WM_WINDOW_FOCUS_IN:
		_update_layout_offset(true)
		if is_node_ready():
			_check_daily_login_bonus()
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_cancel_pointer()
		_persist_current_state()
		if analytics != null:
			analytics.flush()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		_quit_app()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_handle_go_back_request()

func _handle_go_back_request(now_ms: int = -1) -> bool:
	var now: int = Time.get_ticks_msec() if now_ms < 0 else now_ms
	# Guard GH-123454 double back emission on Android 16 (targetSdk 36)
	if (now - _last_back_ms) < BACK_DEBOUNCE_MS:
		return false
	_last_back_ms = now
	_handle_back_action()
	return true

func _finish_practice(start_game: bool = true) -> void:
	analytics.track("tutorial_complete" if practice.solved and practice.index == 2 else "tutorial_exit",{"step":practice.index+1})
	var play := practice.auto_start and start_game
	practice = null
	if start_game:
		tutorial_done = true
		_save_profile_only()
	state = return_state
	if play:
		_start_new_game()
		_brief()

func _begin_practice(auto_start: bool) -> void:
	analytics.track("tutorial_start",{"auto":auto_start})
	practice = Practice.new(self, auto_start)
	state = State.PRACTICE

func _handle_back_action() -> void:
	if panel7=="retry":
		_return_to_title(true)
		return
	if not panel7.is_empty():
		if panel7 == "brief":
			_track7("stage_begin",{"attempt":stage_stats.get("attempt",1),"limit":stage_stats.get("limit",0)})
		_reset_choices()
		return
	if replaying:
		_end_replay(false)
		return
	if splash_active:
		splash_t = maxf(splash_t, SPLASH_DUR - 0.35)
		return
	if monet != null and monet.is_ad_showing():
		return
	if state == State.PROGRESS:
		progress_ui.back(self)
	elif state == State.PRACTICE:
		_finish_practice(false)
	elif state == State.SETTINGS:
		state = State.TITLE
	elif state == State.EXIT_CONFIRM:
		# Pressing Back a second time while Exit dialog is shown exits cleanly right away!
		_quit_app()
	elif state == State.PLAYING:
		power_mode = PowerMode.NONE
		dragging_slot = -1
		state = State.PAUSED
		sfx.button()
	elif state == State.PAUSED:
		state = State.PLAYING
		sfx.button()
	elif state == State.SHOP or state == State.REFILL or state == State.CONFIRM_RESET or state == State.HOW_TO_PLAY:
		state = return_state
		sfx.button()
	elif state == State.IAP_CONFIRM:
		pending_iap_product = {}
		state = State.SHOP
		sfx.button()
	elif state == State.GAME_OVER or state == State.STAGE_CLEAR:
		_return_to_title(false)
	elif state == State.TITLE:
		_request_exit_confirm()

func _init_bg_orbs() -> void:
	bg_orbs = [
		{ "pos": Vector2(100, 200), "r": 180.0, "col": Color(0.24, 0.36, 0.95, 0.08), "spd": 0.45, "ph": 0.0 },
		{ "pos": Vector2(440, 520), "r": 210.0, "col": Color(0.95, 0.30, 0.50, 0.06), "spd": 0.35, "ph": 2.1 },
		{ "pos": Vector2(260, 840), "r": 190.0, "col": Color(0.18, 0.85, 0.62, 0.06), "spd": 0.40, "ph": 4.2 },
	]

func _load_save() -> void:
	var cfg: ConfigFile = SaveManager.load_config(SAVE_PATH)
	progress.restore(cfg.get_value("progression","data",{}), GameData.get_today_key())
	tutorial_done = cfg.get_value("settings", "tutorial_done", cfg.get_value("stats", "session_count", 0) > 0)
	reduced_motion = cfg.get_value("settings", "reduced_motion", false)
	motion.configure(int(cfg.get_value("settings","graphics",0)), reduced_motion)
	best_score = int(cfg.get_value("stats", "best_score", 0))
	best_stage = int(cfg.get_value("stats", "best_stage", 1))
	session_count = int(cfg.get_value("stats", "session_count", 0))
	has_fired_first_nova = bool(cfg.get_value("stats", "has_fired_first_nova", false))
	coins = int(cfg.get_value("economy", "coins", 25))
	smash_count = int(cfg.get_value("economy", "smash_count", 2))
	bomb_count = int(cfg.get_value("economy", "bomb_count", 2))
	shuffle_count = int(cfg.get_value("economy", "shuffle_count", 2))
	theme_id = str(cfg.get_value("economy", "theme_id", "midnight"))
	has_endless = cfg.get_value("endless","active",false)
	stage_ratings = cfg.get_value("economy","stage_ratings",{})
	tried_worlds = cfg.get_value("economy","tried_worlds",[])
	trial_world = str(cfg.get_value("economy","trial_world",""))
	trial_left = clampi(int(cfg.get_value("economy","trial_left",0)),0,3)
	if trial_left == 0 or GameData.get_theme(trial_world).id=="midnight":
		trial_world = ""
		trial_left = 0
	var ut = cfg.get_value("economy", "unlocked_themes", ["midnight"])
	unlocked_themes = ut if ut is Array else ["midnight"]
	if not unlocked_themes.has("midnight"):
		unlocked_themes.append("midnight")
	last_login_date = str(cfg.get_value("retention", "last_login_date", ""))
	login_streak = int(cfg.get_value("retention", "login_streak", 0))
	daily_completed_date = str(cfg.get_value("retention", "daily_completed_date", ""))
	daily_streak = int(cfg.get_value("retention", "daily_streak", 0))
	streak_freezes = clampi(int(cfg.get_value("retention", "streak_freezes", 1)), 0, MAX_STREAK_FREEZES)
	days_toward_freeze = clampi(int(cfg.get_value("retention", "days_toward_freeze", 0)), 0, 4)
	monet.remove_ads = bool(cfg.get_value("monet", "remove_ads", false))
	monet.starter_pack_owned = bool(cfg.get_value("monet", "starter_pack_owned", false))
	sfx.muted = bool(cfg.get_value("settings", "muted", false))
	sfx.set_music_enabled(bool(cfg.get_value("settings", "music", true)))
	sfx.haptics_enabled = bool(cfg.get_value("settings", "haptics", true))
	colorblind_mode = bool(cfg.get_value("settings", "colorblind_mode", false))
	var st_tips = cfg.get_value("tips", "seen", {})
	seen_tips = st_tips if st_tips is Dictionary else {}
	has_saved_run = SaveManager.has_active_classic_run(cfg)
	saved_run_stage = int(cfg.get_value("run", "stage", 1))
	has_saved_daily = SaveManager.has_active_daily_run(cfg, GameData.get_today_key())

func _check_daily_login_bonus() -> void:
	if replaying:
		return
	var today: String = GameData.get_today_key()
	var res: Dictionary = GameData.evaluate_login_streak(last_login_date, today, login_streak)
	if not bool(res["claimable"]):
		pending_login_reward = {}
		return
	pending_day = int(res["login_streak"])
	pending_login_reward = GameData.DAILY_REWARDS[clampi(pending_day - 1, 0, 6)]

func _claim_daily_login_bonus() -> void:
	_check_daily_login_bonus()
	if pending_login_reward.is_empty():
		state = State.TITLE
		return
	login_streak = pending_day
	coins += int(pending_login_reward["coins"])
	smash_count = mini(MAX_SMASH, smash_count + int(pending_login_reward["smash"]))
	bomb_count = mini(MAX_BOMB, bomb_count + int(pending_login_reward["bomb"]))
	shuffle_count = mini(MAX_SHUFFLE, shuffle_count + int(pending_login_reward["shuffle"]))
	last_login_date = GameData.get_today_key()
	pending_login_reward = {}
	state = State.TITLE
	sfx.chest_open()
	_save_profile_only()

func _serialize_grid() -> Array:
	var out: Array = []
	for y in range(GRID_SIZE):
		var row: Array = []
		for x in range(GRID_SIZE):
			if grid[y][x] == null:
				row.append(null)
			else:
				var c: Dictionary = grid[y][x]
				row.append({
					"color": int(c["color"]),
					"tier": int(c["tier"]),
					"hazard": int(c.get("hazard", 0)),
					"hazard_max": int(c.get("hazard_max", maxi(1, int(c.get("hazard", 0))))),
					"stone": bool(c.get("stone", false)),
					"ice": bool(c.get("ice", false)),
				})
		out.append(row)
	return out

func _deserialize_grid(raw_grid: Array) -> Array:
	var g: Array = _create_empty_grid()
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			var c = raw_grid[y][x]
			if c is Dictionary:
				var tile: Dictionary = _make_tile_dict(
					int(c.get("color", 0)),
					int(c.get("tier", 1)),
					int(c.get("hazard", 0)),
					bool(c.get("ice", false)),
					bool(c.get("stone", false))
				)
				tile["hazard_max"] = int(c.get("hazard_max", tile["hazard_max"]))
				g[y][x] = tile
	return g

func _serialize_piece(piece):
	if piece == null:
		return null
	var pts := []
	for c in piece.cells:
		pts.append([c.x, c.y])
	return {"cells": pts, "color": int(piece.color)}

func _serialize_tray() -> Array:
	return tray.map(_serialize_piece)

func _restore_extras(data: Dictionary) -> void:
	stage_stats = data.get("stage_stats",{}).duplicate()
	_reset_choices()
	held_piece = _deserialize_tray([data.get("held_piece")])[0]
	hold_used = data.get("hold_used", false)
	hold_selecting = false
	fever_charge = int(data.get("fever_charge", 0))
	fever_moves = int(data.get("fever_moves", FEVER_LENGTH if data.get("fever_active", false) else 0))
	fever_extensions = int(data.get("fever_extensions", 0))
	motion.fever_score = int(data.get("fever_score",0))
	motion.fever_chains = int(data.get("fever_chains",0))
	motion.fever_novas = int(data.get("fever_novas",0))
	fever_embers.clear()

func _deserialize_tray(raw_tray: Array) -> Array:
	var out: Array = [null, null, null]
	for i in range(mini(3, raw_tray.size())):
		var t = raw_tray[i]
		if t is Dictionary:
			var cells: Array[Vector2i] = []
			for pt in t.get("cells", []):
				cells.append(Vector2i(int(pt[0]), int(pt[1])))
			if cells.size() > 0:
				out[i] = {
					"cells": cells,
					"color": int(t.get("color", 0)),
					"bounds": GameData.get_bounds(cells),
					"can_fit": true,
					"scale": 1.0,
				}
	return out

func _build_profile_dict() -> Dictionary:
	return {
		"progression": progress.snapshot(),
		"best_score": best_score,
		"best_stage": best_stage,
		"session_count": session_count,
		"tutorial_done": tutorial_done,
		"reduced_motion": reduced_motion,
		"graphics": motion.mode,
		"has_fired_first_nova": has_fired_first_nova,
		"coins": coins,
		"smash_count": smash_count,
		"bomb_count": bomb_count,
		"shuffle_count": shuffle_count,
		"theme_id": theme_id,
		"stage_ratings":stage_ratings, "trial_world":trial_world,
		"tried_worlds":tried_worlds, "trial_left":trial_left,
		"unlocked_themes": unlocked_themes,
		"last_login_date": last_login_date,
		"login_streak": login_streak,
		"daily_completed_date": daily_completed_date,
		"daily_streak": daily_streak,
		"streak_freezes": streak_freezes,
		"days_toward_freeze": days_toward_freeze,
		"remove_ads": monet.remove_ads,
		"starter_pack_owned": monet.starter_pack_owned,
		"muted": sfx.muted,
		"music": sfx.music_enabled,
		"haptics": sfx.haptics_enabled,
		"colorblind_mode": colorblind_mode,
		"seen_tips": seen_tips,
	}

func _build_run_dict() -> Dictionary:
	return {
		"active": true,
		"grid": _serialize_grid(),
		"tray": _serialize_tray(),
		"score": score,
		"stage": stage,
		"stage_goal_kind": stage_goal_kind,
		"stage_goal_target": stage_goal_target,
		"stage_goal_prog": stage_goal_prog,
		"stage_stats": stage_stats.duplicate(),
		"is_challenge_stage": is_challenge_stage,
		"bounty_color": bounty_color,
		"combo": combo,
		"combo_grace": combo_grace,
		"fever_moves": fever_moves,
		"fever_charge": fever_charge,
		"fever_extensions": fever_extensions,
		"fever_score": motion.fever_score,
		"fever_chains": motion.fever_chains,
		"fever_novas": motion.fever_novas,
		"held_piece": _serialize_piece(held_piece),
		"hold_used": hold_used,
		"best_combo": best_combo,
		"total_fuses": total_fuses,
		"total_novas": total_novas,
		"total_defused": total_defused,
		"total_ice_cracked": total_ice_cracked,
		"fuse_charge": fuse_charge,
		"revived_this_run": revived_this_run,
		"undo_used_this_run": undo_used_this_run,
		"quiet_streak": quiet_streak,
		"turns": run_turns,
		"run_xp": run_xp,
	}

func _save_profile_only() -> void:
	if replaying:
		return
	SaveManager.save_profile_only(SAVE_PATH, SAVE_TMP_PATH, _build_profile_dict())

func _save_classic_run() -> void:
	if endless:
		_save_endless(true)
		return
	if replaying:
		return
	if is_daily_mode or grid.size() != GRID_SIZE:
		_save_profile_only()
		return
	has_saved_run = true
	saved_run_stage = stage
	SaveManager.save_classic_run(SAVE_PATH, SAVE_TMP_PATH, _build_profile_dict(), _build_run_dict())

func _clear_classic_run() -> void:
	if endless:
		_save_endless(false)
		return
	if replaying:
		return
	has_saved_run = false
	SaveManager.clear_classic_run(SAVE_PATH, SAVE_TMP_PATH, _build_profile_dict())

func _save_daily_run() -> void:
	if not is_daily_mode or grid.size() != GRID_SIZE:
		_save_profile_only()
		return
	has_saved_daily = true
	var d_data: Dictionary = _build_run_dict()
	d_data["date"] = GameData.get_today_key()
	d_data["daily_goal_title"] = daily_goal_title
	d_data["rng_state"] = daily_rng.state
	SaveManager.save_daily_run(SAVE_PATH, SAVE_TMP_PATH, _build_profile_dict(), d_data)

func _clear_daily_run() -> void:
	has_saved_daily = false
	SaveManager.clear_daily_run(SAVE_PATH, SAVE_TMP_PATH, _build_profile_dict())

func _save_game(save_active_run: bool = false) -> void:
	# Backwards-compatible entry point backed by SaveManager.
	# NEVER wipes a saved classic run from Title, Shop, or Daily Challenge!
	if is_daily_mode:
		if save_active_run and _is_live_run_state():
			_save_daily_run()
		else:
			_save_profile_only()
		return
	if save_active_run and _is_live_run_state() and grid.size() == GRID_SIZE:
		_save_classic_run()
	elif not save_active_run and state == State.GAME_OVER:
		_clear_classic_run()
	else:
		_save_profile_only()

func _apply_loaded_run_section(cfg: ConfigFile, section: String) -> bool:
	var raw_grid = cfg.get_value(section, "grid", [])
	var raw_tray = cfg.get_value(section, "tray", [])
	if not (raw_grid is Array) or raw_grid.size() != GRID_SIZE:
		return false
	grid = _deserialize_grid(raw_grid)
	tray = _deserialize_tray(raw_tray)
	score = int(cfg.get_value(section, "score", 0))
	display_score = float(score)
	stage = int(cfg.get_value(section, "stage", 1))
	stage_goal_kind = str(cfg.get_value(section, "stage_goal_kind", "fuse"))
	stage_goal_target = int(cfg.get_value(section, "stage_goal_target", 3))
	stage_goal_prog = int(cfg.get_value(section, "stage_goal_prog", 0))
	is_challenge_stage = bool(cfg.get_value(section, "is_challenge_stage", false))
	display_goal_prog = float(stage_goal_prog)
	bounty_color = int(cfg.get_value(section, "bounty_color", 0))
	combo = int(cfg.get_value(section, "combo", 0))
	combo_grace = int(cfg.get_value(section, "combo_grace", 0))
	var extras := {}
	for key in ["stage_stats","held_piece", "hold_used", "fever_charge", "fever_moves", "fever_extensions", "fever_active","fever_score","fever_chains","fever_novas"]:
		if cfg.has_section_key(section, key):
			extras[key] = cfg.get_value(section, key)
	_restore_extras(extras)
	best_combo = int(cfg.get_value(section, "best_combo", 0))
	total_fuses = int(cfg.get_value(section, "total_fuses", 0))
	total_novas = int(cfg.get_value(section, "total_novas", 0))
	total_defused = int(cfg.get_value(section, "total_defused", 0))
	total_ice_cracked = int(cfg.get_value(section, "total_ice_cracked", 0))
	fuse_charge = int(cfg.get_value(section, "fuse_charge", 0))
	revived_this_run = bool(cfg.get_value(section, "revived_this_run", false))
	undo_used_this_run = bool(cfg.get_value(section, "undo_used_this_run", false))
	undo_snapshot = {}
	quiet_streak = int(cfg.get_value(section, "quiet_streak", 0))
	run_turns = int(cfg.get_value(section, "turns", 0))
	run_xp = int(cfg.get_value(section, "run_xp", 0))
	run_start_ms = Time.get_ticks_msec()
	first_move_guide = false
	power_mode = PowerMode.NONE
	dragging_slot = -1
	snap_back = {}
	return true

func _resume_saved_run() -> bool:
	endless = false
	var cfg: ConfigFile = SaveManager.load_config(SAVE_PATH)
	if not SaveManager.has_active_classic_run(cfg):
		return false
	is_daily_mode = false
	if not _apply_loaded_run_section(cfg, "run"):
		return false
	if stage == 4 and stage_goal_kind == "lines" and stage_goal_target == 2 and stage_goal_prog == 0:
		stage_goal_target = 1
		_prepare_first_line()
		_save_classic_run()
	if tray[0] == null and tray[1] == null and tray[2] == null:
		_refill_tray()
	state = State.PLAYING
	stage_intro_timer = 1.4
	_update_tray_fit()
	sfx.pickup()
	return true

func _resume_saved_daily() -> bool:
	var cfg: ConfigFile = SaveManager.load_config(SAVE_PATH)
	if not SaveManager.has_active_daily_run(cfg, GameData.get_today_key()):
		has_saved_daily = false
		return false
	is_daily_mode = true
	daily_rng.seed = GameData.get_today_seed()
	var saved_rng_state = cfg.get_value("daily_run", "rng_state", 0)
	if int(saved_rng_state) != 0:
		daily_rng.state = int(saved_rng_state)
	daily_goal_title = str(cfg.get_value("daily_run", "daily_goal_title", "DAILY CHALLENGE"))
	if not _apply_loaded_run_section(cfg, "daily_run"):
		is_daily_mode = false
		return false
	if tray[0] == null and tray[1] == null and tray[2] == null:
		_refill_tray()
	state = State.PLAYING
	stage_intro_timer = 1.4
	_update_tray_fit()
	sfx.pickup()
	return true

func _create_empty_grid() -> Array:
	var g: Array = []
	for y in range(GRID_SIZE):
		var row: Array = []
		row.resize(GRID_SIZE)
		for x in range(GRID_SIZE):
			row[x] = null
		g.append(row)
	return g

func _init_demo_board() -> void:
	grid = _create_empty_grid()
	var pattern: Array = [
		Vector3i(1, 1, 0), Vector3i(2, 1, 0), Vector3i(2, 2, 0),
		Vector3i(5, 1, 3), Vector3i(6, 1, 3), Vector3i(5, 2, 3),
		Vector3i(1, 5, 2), Vector3i(2, 5, 2), Vector3i(1, 6, 2),
		Vector3i(4, 4, 1), Vector3i(3, 3, 4), Vector3i(5, 5, 4),
		Vector3i(6, 5, 4), Vector3i(5, 6, 1), Vector3i(6, 6, 1),
		Vector3i(3, 5, 0), Vector3i(4, 6, 3),
	]
	for p in pattern:
		var tier: int = 1
		if (p.x == 4 and p.y == 4):
			tier = 3
		elif (p.x == 2 and p.y == 1) or (p.x == 5 and p.y == 2) or (p.x == 1 and p.y == 6):
			tier = 2
		grid[p.y][p.x] = _make_tile_dict(p.z, tier)
	tray = [null, null, null]
	_refill_tray()

func _start_new_game(free_play := false, opening := 1, attempt := 1, bank := 0) -> void:
	endless = free_play
	is_daily_mode = false
	state = State.PLAYING
	grid = _create_empty_grid()
	score = 0
	display_score = 0.0
	new_best_flag = false
	combo = 0
	combo_grace = 0
	_restore_extras({})
	board_flash_alpha = 0.0
	best_combo = 0
	total_fuses = 0
	total_novas = 0
	total_defused = 0
	total_ice_cracked = 0
	fuse_charge = 0
	power_mode = PowerMode.NONE
	revived_this_run = false
	undo_used_this_run = false
	undo_snapshot = {}
	last_daily_replay = false
	first_move_guide = not tutorial_done
	guide_slot = 0
	guide_anchor = Vector2i(4, 2)
	stage = 1
	is_challenge_stage = false
	last_stage_chest = false
	quiet_streak = 0
	run_turns = 0
	run_xp = 0
	_reset_visuals()
	run_start_ms = Time.get_ticks_msec()
	score = bank
	display_score = float(bank)
	if opening == 1:
		_setup_stage(1, false)
	display_goal_prog = 0.0
	dragging_slot = -1
	drag_valid = false
	preview = {}
	snap_back = {}
	particles.clear()
	shockwaves.clear()
	fly_tiles.clear()
	float_texts.clear()
	beams.clear()
	vfx_bursts.clear()
	lightning_arcs.clear()
	refract_waves.clear()
	goal_orbs.clear()
	goal_pulse = 0.0
	shake_mag = 0.0
	hitstop_timer = 0.0

	var c1: int = randi() % GameData.COLORS.size()
	var c2: int = (c1 + 1 + randi() % (GameData.COLORS.size() - 1)) % GameData.COLORS.size()
	var c3: int = (c2 + 1 + randi() % (GameData.COLORS.size() - 1)) % GameData.COLORS.size()
	_set_cell(2, 2, c1, 1)
	_set_cell(3, 2, c1, 1)
	_set_cell(5, 4, c2, 1)
	_set_cell(5, 5, c2, 1)
	_set_cell(2, 5, c3, 2)
	bounty_color = c1

	tray = [null, null, null]
	_refill_tray()
	var starter_cells: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0)]
	tray[0] = {
		"cells": starter_cells,
		"color": c1,
		"bounds": GameData.get_bounds(starter_cells),
		"can_fit": true,
		"scale": 0.05,
	}
	if opening > 1:
		_setup_stage(opening,false)
		stage_stats.attempt = attempt
		if attempt>1 and stage_goal_kind=="lines":
			_prepare_first_line()
		stage_stats.limit += mini(9,(attempt-1)*3)
		first_move_guide = false
	if endless:
		stage_goal_kind = "endless"
		first_move_guide = false
	if state == State.PLAYING:
		_ensure_stage_targets_exist()
		_update_tray_fit()
	_save_classic_run()
	sfx.pickup()
	queue_redraw()

func _r_int(n: int) -> int:
	if n <= 1:
		return 0
	return (daily_rng.randi() % n) if is_daily_mode else (randi() % n)

func _r_float() -> float:
	return daily_rng.randf() if is_daily_mode else randf()

func _r_shuffle(arr: Array) -> void:
	if not is_daily_mode:
		arr.shuffle()
		return
	var i: int = arr.size() - 1
	while i > 0:
		var j: int = daily_rng.randi() % (i + 1)
		var tmp = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp
		i -= 1

func _is_bounty_unlocked() -> bool:
	return is_daily_mode or stage >= 2

func _is_charge_unlocked() -> bool:
	return is_daily_mode or stage >= 3

func _start_daily_challenge(force_fresh: bool = false) -> void:
	endless = false
	if not force_fresh and _resume_saved_daily():
		return
	is_daily_mode = true
	daily_rng.seed = GameData.get_today_seed()
	state = State.PLAYING
	grid = _create_empty_grid()
	score = 0
	display_score = 0.0
	new_best_flag = false
	combo = 0
	combo_grace = 0
	_restore_extras({})
	board_flash_alpha = 0.0
	best_combo = 0
	total_fuses = 0
	total_novas = 0
	total_defused = 0
	total_ice_cracked = 0
	fuse_charge = 0
	power_mode = PowerMode.NONE
	revived_this_run = false
	undo_used_this_run = false
	undo_snapshot = {}
	last_daily_replay = false
	first_move_guide = false
	stage = 1
	is_challenge_stage = true
	last_stage_chest = false
	# Deterministic daily goal & 12-layout puzzle seeded by calendar date!
	var d_goal: Dictionary = GameData.DAILY_GOALS[daily_rng.randi() % GameData.DAILY_GOALS.size()]
	stage_goal_kind = str(d_goal["kind"])
	stage_goal_target = int(d_goal["target"])
	daily_goal_title = str(d_goal["title"])
	stage_goal_prog = 0
	display_goal_prog = 0.0
	quiet_streak = 0
	run_turns = 0
	run_xp = 0
	_reset_visuals()
	run_start_ms = Time.get_ticks_msec()
	dragging_slot = -1
	drag_valid = false
	preview = {}
	snap_back = {}
	particles.clear()
	shockwaves.clear()
	fly_tiles.clear()
	float_texts.clear()
	beams.clear()
	vfx_bursts.clear()
	lightning_arcs.clear()
	refract_waves.clear()
	goal_orbs.clear()
	goal_pulse = 0.0
	shake_mag = 0.0
	hitstop_timer = 0.0

	var pat: Array = GameData.CHALLENGE_PATTERNS[daily_rng.randi() % GameData.CHALLENGE_PATTERNS.size()]
	var placed_ice: int = 0
	var placed_haz: int = 0
	for p in pat:
		var col_i: int = daily_rng.randi() % GameData.COLORS.size()
		if stage_goal_kind == "ice":
			var make_ice: bool = placed_ice < stage_goal_target
			if make_ice:
				placed_ice += 1
			_set_cell(p.x, p.y, col_i, 1, 0, make_ice)
		elif stage_goal_kind == "defuse":
			var haz_v: int = 8 if placed_haz < 3 else 0
			if haz_v > 0:
				placed_haz += 1
			_set_cell(p.x, p.y, col_i, 1, haz_v, false)
		else:
			var make_ice_m: bool = placed_ice < 3
			if make_ice_m:
				placed_ice += 1
			_set_cell(p.x, p.y, col_i, 1, 0, make_ice_m)

	# Seed 2 tactical starter pairs (plus a T2 gem on Nova days!) so Daily puzzles start exciting
	var h1_col: int = daily_rng.randi() % GameData.COLORS.size()
	var h2_col: int = (h1_col + 2) % GameData.COLORS.size()
	_set_cell(3, 3, h1_col, 2 if stage_goal_kind == "nova" else 1, 8 if stage_goal_kind != "defuse" else 0, false)
	_set_cell(4, 3, h1_col, 1, 0, false)
	_set_cell(3, 4, h2_col, 1, 0, false)
	_set_cell(4, 4, h2_col, 2, 0, false)
	bounty_color = h1_col

	tray = [null, null, null]
	_refill_tray()
	_update_tray_fit()
	_save_daily_run()
	stage_intro_timer = 2.0
	sfx.pickup()
	queue_redraw()

func _make_tile_dict(color: int, tier: int = 1, hazard: int = 0, ice: bool = false, stone: bool = false, sx: float = 1.0, sy: float = 1.0, flash: float = 0.0) -> Dictionary:
	return {
		"color": color,
		"tier": tier,
		"sx": sx,
		"sy": sy,
		"vx": 0.0,
		"vy": 0.0,
		"ox": 0.0,
		"oy": 0.0,
		"flash": flash,
		"hazard": hazard,
		"hazard_max": maxi(hazard, 1),
		"stone": stone,
		"ice": ice,
	}

func _trigger_board_ripple(epicenter: Vector2, strength: float = 3.2) -> void:
	if reduced_motion:
		return
	# Subtle crisp micro-nudge + gentle pop so blocks stay seated neatly inside their sockets!
	var capped: float = minf(strength * 0.35, 3.2)
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			if grid[y][x] != null:
				var c: Dictionary = grid[y][x]
				var pos: Vector2 = _cell_center(x, y)
				var delta_v: Vector2 = pos - epicenter
				var dist: float = delta_v.length()
				if dist > 4.0 and dist < 190.0:
					var falloff: float = 1.0 - (dist / 190.0)
					var push: Vector2 = delta_v.normalized() * capped * falloff
					c["ox"] = clampf(float(c.get("ox", 0.0)) + push.x, -3.2, 3.2)
					c["oy"] = clampf(float(c.get("oy", 0.0)) + push.y, -3.2, 3.2)
					c["sx"] = 1.0 + 0.05 * falloff
					c["sy"] = 1.0 + 0.05 * falloff

func _set_cell(x: int, y: int, color: int, tier: int = 1, hazard: int = 0, ice: bool = false) -> void:
	grid[y][x] = _make_tile_dict(color, tier, hazard, ice, false, 1.08, 0.93, 0.35)

# Classic mastery is independent of the daily seed and the active save slot.
# Phase 8. Attempt metadata travels with the board through save, resume and Undo.
const WORLDS := ["Emerald Valley","Frozen Kingdom","Ember Caverns","Sakura Gardens","Crystal Nova"]
const WORLD_COLORS := ["63EBC3","76DBFF","FF9468","FF9DC7","C39BFF"]
var endless := false
var has_endless := false

func _world_index(s: int) -> int:
	return mini(4,maxi(0,(s-1)/10))

func _world_name(s: int) -> String:
	return WORLDS[_world_index(s)]

func _turn_budget(s: int) -> int:
	if is_daily_mode or endless or s < 5 or stage_goal_kind == "survive":
		return 0
	if s == 9:
		return 32
	if s % 10 == 0:
		return 26 + mini(8,s/10*2)
	if s % 10 in [5,6,8,9] or s >= 12:
		var allowance: int = {"stone":24,"chain":26,"nova":23,"lines":24,"ice":19,"defuse":20}.get(stage_goal_kind,17)
		return allowance + mini(10,s/10*2)
	return 0

func _left() -> int:
	return maxi(0,int(stage_stats.get("limit",0))-int(stage_stats.get("moves",0)))

func _boss_left() -> int:
	return maxi(0,int(stage_stats.get("boss",0))-int(stage_stats.get("fusions",0)))

func _brief() -> void:
	if is_daily_mode or endless or state != State.PLAYING:
		return
	stage_intro_timer = 0
	panel7 = "retry" if stage_stats.get("failed",false) else "brief"
	_track7("briefing_view",{"limit":stage_stats.get("limit",0),"attempt":stage_stats.get("attempt",1)})

func _retry_stage() -> void:
	var s := stage
	var attempt := int(stage_stats.get("attempt",1))+1
	var bank := int(stage_stats.get("bank",0))
	var turns := run_turns
	var xp := run_xp
	_track7("stage_retry",{"attempt":attempt})
	_start_new_game(false,s,attempt,bank)
	run_turns = turns
	run_xp = xp
	_save_classic_run()
	_brief()

func _open_endless() -> void:
	_reset_visuals()
	var cfg := SaveManager.load_config(SAVE_PATH)
	if cfg.get_value("endless","active",false) and _apply_loaded_run_section(cfg,"endless"):
		endless = true
		is_daily_mode = false
		state = State.PLAYING
		_update_tray_fit()
	else:
		_start_new_game(true)
	panel7 = "freeplay"
	stage_intro_timer = 0
	_track7("endless_start",{"turns":run_turns})

func _save_endless(active: bool) -> void:
	var cfg := SaveManager.load_config(SAVE_PATH)
	SaveManager.apply_profile_to_cfg(cfg,_build_profile_dict())
	SaveManager._apply_run_dict(cfg,"endless",_build_run_dict() if active else {"active":false})
	SaveManager.write_atomic(cfg,SAVE_PATH,SAVE_TMP_PATH)
	has_endless = active

func _lesson_bomb() -> bool:
	return stage_goal_kind=="stone" and stage==6 and not is_daily_mode and not replaying and not endless and not stage_stats.get("bomb_demo",false)

func _line_lesson() -> bool:
	if endless or is_daily_mode or stage_goal_kind!="lines" or not stage_stats.has("lesson") or stage_stats.get("moves",0)>0:
		return false
	var a: Array = stage_stats.lesson
	return tray[a[0]]!=null and tray[a[0]].cells==a[2] and _can_place(grid,a[2],a[1].x,a[1].y)

func _coach() -> String:
	if stage_goal_kind=="lines" and stage>4 and _left()>4:
		return "Fill one row at a time. Colors can differ."
	if _lesson_bomb():
		return "Free Bomb • Tap Bomb, then preview on stone"
	if _line_lesson():
		return "Drag the outlined piece to the gold spaces"
	if endless:
		return "Keep space open. Match 3 or fill a line."
	if _boss_left() > 0:
		return "Also fuse %d more groups of 3+" % _boss_left()
	if stage_stats.get("limit",0) and _left() <= 4:
		if stage_goal_kind in ["ice","stone","defuse"] and smash_count > 0:
			return "Smash a target without using a move"
		if shuffle_count > 0:
			return "Shuffle offers three trays for one use"
	if stage_goal_kind == "stone" and stage_goal_prog == 0:
		return "Tap Bomb, then a stone to preview the blast" if bomb_count else "Clear a line through the stone"
	return _stage_goal_hint()

var stage_ratings := {}
var stage_stats := {}
var last_rating := 0
var last_rating_detail := ""
var replaying := false
var replay_inventory := []
var trial_world := ""
var trial_left := 0
var tried_worlds := []
var panel7 := ""
var map_page := 0
var shop_world := ""
var plans := []
var aimed := Vector2i(-1,-1)

func _track7(event: String, extra := {}) -> void:
	if analytics == null or (replaying and event != "stage_rating"):
		return
	var info := {"world":_world_index(stage)+1,"endless":int(endless),"stage":stage, "daily":int(is_daily_mode),"replay":int(replaying)}
	info.merge(extra)
	analytics.track(event,info)

func _star_limit() -> int:
	return 8 + stage_goal_target * (3 if stage_goal_kind in ["nova","lines","chain","stone"] else 1)

func _mastery_goal() -> String:
	if stage == 1 or stage_goal_kind == "lines":
		return "Use no tools"
	if stage <= 3:
		return "Fuse twice"
	if stage % 5 == 0:
		return "Chain 2+ waves"
	if stage % 2 == 0:
		return "Clear 1 line"
	return "Trigger Fever"

func _mastered() -> bool:
	match _mastery_goal():
		"Use no tools": return stage_stats.get("tools",0)==0
		"Fuse twice": return stage_stats.get("fusions",0) >= 2
		"Chain 2+ waves": return stage_stats.get("chain",0) >= 2
		"Clear 1 line": return stage_stats.get("lines",0) > 0
	return stage_stats.get("fever",0) > 0

func _rate_stage() -> int:
	var quick: bool = stage_stats.get("moves",0) <= _star_limit()
	var skilled := _mastered()
	last_rating = 1 + int(quick) + int(skilled)
	last_rating_detail = "%s %d/%d moves    •    %s %s" % ["+" if quick else "-",stage_stats.get("moves",0),_star_limit(),"+" if skilled else "-",_mastery_goal()]
	var old := int(stage_ratings.get(stage,0))
	stage_ratings[stage] = maxi(old,last_rating)
	_track7("stage_rating",{"stars":last_rating,"moves":stage_stats.get("moves",0),"boosters":stage_stats.get("tools",0)})
	return 5 * maxi(0,last_rating - maxi(1,old))

func _stone_count() -> int:
	var total := 0
	for row in grid:
		for tile in row:
			if tile != null and tile.stone:
				total += 1
	return total

func _free_spaces() -> int:
	var total := 0
	for row in grid:
		total += row.count(null)
	return total

func _formation(count: int, armored: bool) -> void:
	# Leave room for a playable deal, even on a crowded carry-over board.
	var spaces := _free_spaces()
	var budget := mini(count,mini(spaces - 10, 9 - _stone_count()))
	var pattern: Array = GameData.CHALLENGE_PATTERNS[(stage-6) % GameData.CHALLENGE_PATTERNS.size()]
	for p in pattern:
		if budget <= 0:
			break
		if grid[p.y][p.x] == null:
			_set_cell(p.x,p.y,(p.x+p.y)%5,1,0,armored and budget%2==0)
			grid[p.y][p.x].stone = true
			budget -= 1

func _stage_variant(s: int) -> void:
	if is_daily_mode or s < 6:
		return
	_formation(4 if s == 6 or s%10 == 0 else (2 if s < 10 else 3),s>=11)
	if s%10 == 6 and _stone_count() > 0:
		stage_goal_kind = "stone"
		stage_goal_target = mini(_stone_count(),2 + mini(3,s/10))
	elif s%10 == 1:
		stage_goal_kind = "survive"
		stage_goal_target = mini(18,9+s/10)
	elif s%10 == 4:
		stage_goal_kind = "chain"
		stage_goal_target = mini(3,1+s/20)
	elif s%10 == 0:
		# Boss layouts seed an ice ring and a star the player can activate.
		for row in grid:
			for tile in row:
				if tile != null and not tile.stone and not tile.ice and tile.tier == 1 and tile.hazard==0:
					tile.tier = 3
					return

func _record_tool(kind: String) -> void:
	stage_stats.tools = int(stage_stats.get("tools",0))+1
	_track7("booster_used",{"kind":kind,"left":_powerup_count(kind),"coins":coins})

func _finish_world_trial() -> void:
	if trial_world.is_empty():
		return
	trial_left -= 1
	if trial_left <= 0:
		trial_world = ""
		_apply_theme(theme_id)
		motion.notify_reward("World trial finished","Find it in the shop")

func _setup_stage(s: int, show_intro: bool) -> void:
	stage = s
	stage_stats = {}
	if stage > best_stage:
		best_stage = stage
	stage_goal_prog = 0
	display_goal_prog = 0.0
	# Stage 5 is the player's clean first Nova showcase; 2x Challenge Stages begin at Stage 10, 15, 20...
	is_challenge_stage = (s >= 10 and s % 5 == 0)
	match (s - 1) % 5:
		0:
			stage_goal_kind = "fuse"
			stage_goal_target = 3 + int(s / 5)
		1:
			stage_goal_kind = "defuse"
			stage_goal_target = 2 + int(s / 5)
		2:
			stage_goal_kind = "ice"
			stage_goal_target = 3 + int(s / 4)
		3:
			stage_goal_kind = "lines"
			stage_goal_target = 1 if s == 4 else 2 + int(s / 5)
		4:
			stage_goal_kind = "nova"
			stage_goal_target = 1 + int(s / 8)
	_stage_variant(s)
	stage_stats = {"limit":_turn_budget(s),"attempt":1,"bank":score}
	if s % 10 == 0 and not is_daily_mode:
		stage_stats.boss = mini(8,2+s/10)
	if s > 10:
		stage_goal_target = mini(stage_goal_target,{"nova":4,"lines":5,"ice":9,"defuse":7,"fuse":9}.get(stage_goal_kind,18))
	if show_intro:
		stage_intro_timer = 1.9
	# Seed Ice blocks for Ice stages or Challenge Stages!
	if stage_goal_kind == "ice":
		_spawn_ice_tiles(mini(12,stage_goal_target + 1))
		_trigger_tip("ice", "Fuse next to ice to crack it.")
	if not is_daily_mode and _world_index(s) in [1,4] and stage_goal_kind!="ice" and _free_spaces()>15:
		_spawn_ice_tiles(2 if s<=20 else 1)
	if _world_index(s)==3 and stage_stats.limit>0:
		stage_stats.limit -= 2
	if is_challenge_stage:
		var pat: Array = GameData.CHALLENGE_PATTERNS[(int(s / 5) - 1) % GameData.CHALLENGE_PATTERNS.size()]
		var spawned: int = 0
		for p in pat:
			if grid[p.y][p.x] == null and spawned < 5 and _free_spaces() > 8:
				_set_cell(p.x, p.y, randi() % GameData.COLORS.size(), 1, 0, true)
				spawned += 1
	# Give the first line lesson room to breathe without another countdown.
	if s == 4 and not is_daily_mode:
		_prepare_first_line()
	elif s >= 2:
		var count: int = 2 if (stage_goal_kind == "defuse" or is_challenge_stage) else 1
		if not is_daily_mode and _world_index(s) in [2,4]:
			count += 1
		var timer_val: int = maxi(5, 9 - int(s / 2))
		if _tag_random_hazards(count, timer_val, stage_goal_kind == "defuse") > 0:
			_trigger_tip("hazard", "Clear numbered gems before zero.")

func _prepare_first_line() -> void:
	if tray.count(null) == tray.size():
		_refill_tray()
	_update_tray_fit()
	_ensure_playable_deal()
	# Reserve a legal footprint. Complete the rest of its row with as few
	# extra gems as possible, preserving every existing tile and tray slot.
	var best: Array[Vector2i] = []
	var best_size := GRID_SIZE
	var slot := -1
	var column_free: Array[int] = []
	for x in range(GRID_SIZE):
		var free := 0
		for row in grid:
			if row[x] == null:
				free += 1
		column_free.append(free)
	for piece in tray:
		slot += 1
		if piece == null or not piece["can_fit"]:
			continue
		for y in range(GRID_SIZE):
			for x in range(GRID_SIZE):
				if not _can_place(grid, piece["cells"], x, y):
					continue
				for dy in range(piece["bounds"].y):
					var gaps: Array[Vector2i] = []
					var valid := true
					for col in range(GRID_SIZE):
						if grid[y + dy][col] != null or piece["cells"].has(Vector2i(col - x, dy)):
							continue
						if column_free[col] == 1:
							valid = false # Never complete a column for free.
							break
						gaps.append(Vector2i(col, y + dy))
					if valid and gaps.size() < best_size:
						best = gaps
						stage_stats.lesson = [slot,Vector2i(x,y),piece.cells.duplicate()]
						best_size = gaps.size()
						if best_size == 0:
							return
	for p in best:
		_set_cell(p.x, p.y, (p.x + p.y) % GameData.COLORS.size())
	_update_tray_fit()

func _spawn_ice_tiles(needed: int) -> void:
	# First freeze existing unfrozen non-stone tiles; if fewer than needed, spawn fresh iced gems in empty wells
	var existing: Array[Vector2i] = []
	var empties: Array[Vector2i] = []
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			var c = grid[y][x]
			if c == null:
				empties.append(Vector2i(x, y))
			elif not bool(c.get("stone", false)) and not bool(c.get("ice", false)) and int(c.get("hazard", 0)) == 0:
				existing.append(Vector2i(x, y))
	_r_shuffle(existing)
	var added: int = 0
	for p in existing:
		if added >= needed:
			break
		grid[p.y][p.x]["ice"] = true
		grid[p.y][p.x]["flash"] = 0.6
		_spawn_shockwave(_cell_center(p.x, p.y), Color("8CEBFF"), 46.0, 0.34)
		added += 1
	_r_shuffle(empties)
	for p in empties:
		if added >= needed:
			break
		_set_cell(p.x, p.y, _r_int(GameData.COLORS.size()), 1, 0, true)
		_spawn_shockwave(_cell_center(p.x, p.y), Color("8CEBFF"), 46.0, 0.34)
		added += 1

func _stage_goal_title() -> String:
	match stage_goal_kind:
		"stone","survive","chain": return "%s  %d / %d" % [stage_goal_kind.to_upper(),stage_goal_prog,stage_goal_target]
		"fuse": return "FUSE  %d / %d" % [stage_goal_prog, stage_goal_target]
		"defuse": return "DEFUSE  %d / %d" % [stage_goal_prog, stage_goal_target]
		"ice": return "CRACK ICE  %d / %d" % [stage_goal_prog, stage_goal_target]
		"lines": return "LINES  %d / %d" % [stage_goal_prog, stage_goal_target]
		"nova": return "NOVA  %d / %d" % [stage_goal_prog, stage_goal_target]
	return "FUSE"

func _stage_goal_hint() -> String:
	match stage_goal_kind:
		"stone": return "Break stone with lines, blasts or Smash"
		"survive": return "Keep playing to finish the countdown"
		"chain": return "Link special gems in one reaction"
		"fuse": return "Join 3 of one color. Each group counts once."
		"defuse": return "Clear or fuse tiles with # timers"
		"ice": return "Fuse next to Ice or clear its line!"
		"lines": return "Complete full rows or columns"
		"nova": return "Match a Star with its color or clear its line"
	return ""

func _stage_goal_banner_verb() -> String:
	match stage_goal_kind:
		"stone": return "BREAK %d STONES" % stage_goal_target
		"survive": return "SURVIVE %d MOVES" % stage_goal_target
		"chain": return "START %d CHAINS" % stage_goal_target
		"fuse": return "FUSE %d CLUSTERS" % stage_goal_target
		"defuse": return "DEFUSE %d TIMERS" % stage_goal_target
		"ice": return "CRACK %d ICE GEMS" % stage_goal_target
		"lines": return "CLEAR 1 LINE" if stage_goal_target == 1 else "CLEAR %d LINES" % stage_goal_target
		"nova": return "TRIGGER %d NOVA%s" % [stage_goal_target, "" if stage_goal_target == 1 else "S"]
	return ""

func _stage_goal_color() -> Color:
	match stage_goal_kind:
		"stone","chain","survive": return Color("FFCD77")
		"fuse": return Color("FFB02E")
		"defuse": return Color("FF785A")
		"ice": return Color("70E8FF")
		"lines": return Color("2ED8A3")
		"nova": return Color("C59CFF")
	return Color("2ED8A3")

func _spawn_goal_orb(from_pos: Vector2) -> void:
	if reduced_motion:
		return
	goal_orbs.append({
		"from": from_pos,
		"to": Vector2(GOAL_CARD_RECT.position.x + 170.0, GOAL_CARD_RECT.get_center().y - _hud_lift()),
		"col": _stage_goal_color(),
		"t": 0.0,
		"dur": 0.42,
	})

func _tag_random_hazards(count: int, moves_left: int, allow_spawn_empty: bool = false) -> int:
	var candidates: Array[Vector2i] = []
	var empties: Array[Vector2i] = []
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			var c = grid[y][x]
			if c == null:
				empties.append(Vector2i(x, y))
			elif not bool(c.get("stone", false)) and not bool(c.get("ice", false)) and int(c.get("hazard", 0)) == 0:
				candidates.append(Vector2i(x, y))
	_r_shuffle(candidates)
	var added: int = 0
	for i in range(mini(count, candidates.size())):
		var p: Vector2i = candidates[i]
		grid[p.y][p.x]["hazard"] = moves_left
		grid[p.y][p.x]["hazard_max"] = moves_left
		grid[p.y][p.x]["flash"] = 0.65
		grid[p.y][p.x]["sx"] = 1.12
		grid[p.y][p.x]["sy"] = 1.12
		_spawn_shockwave(_cell_center(p.x, p.y), Color("FF785A"), 48.0, 0.35)
		added += 1
	if allow_spawn_empty and added < count:
		_r_shuffle(empties)
		for p in empties:
			if added >= count:
				break
			var col_i: int = _r_int(GameData.COLORS.size())
			_set_cell(p.x, p.y, col_i, 1, moves_left, false)
			_spawn_shockwave(_cell_center(p.x, p.y), Color("FF785A"), 54.0, 0.38)
			added += 1
	return added

func _ensure_stage_targets_exist() -> void:
	# Prevents soft-locks on DEFUSE or ICE stages if all remaining targets petrified or cleared!
	if state != State.PLAYING:
		return
	var remaining: int = maxi(0, stage_goal_target - stage_goal_prog)
	if remaining <= 0:
		return
	if stage_goal_kind == "defuse":
		var active_h: int = 0
		for y in range(GRID_SIZE):
			for x in range(GRID_SIZE):
				if grid[y][x] != null and not bool(grid[y][x].get("stone", false)) and int(grid[y][x].get("hazard", 0)) > 0:
					active_h += 1
		var want: int = mini(2, remaining)
		if active_h < want:
			var timer_val: int = maxi(6, 9 - int(stage / 2))
			if _tag_random_hazards(want - active_h, timer_val, true) > 0:
				_spawn_float_text(Vector2(VIEW_W * 0.5, BOARD_POS.y + 32.0), "NEW TIMER SPAWNED!", Color("FF9A76"), 16)
	elif stage_goal_kind == "ice":
		remaining = mini(remaining,12)
		var active_ice: int = 0
		for y in range(GRID_SIZE):
			for x in range(GRID_SIZE):
				if grid[y][x] != null and bool(grid[y][x].get("ice", false)):
					active_ice += 1
		if active_ice < remaining:
			_spawn_ice_tiles(remaining - active_ice)

func _advance_stage_progress(kind: String, amount: int, origin_pos: Vector2 = Vector2.ZERO) -> void:
	if state != State.PLAYING or amount <= 0 or stage_goal_kind != kind:
		return
	stage_goal_prog = mini(stage_goal_target, stage_goal_prog + amount)
	goal_pulse = 1.0
	var src: Vector2 = origin_pos if origin_pos != Vector2.ZERO else Vector2(VIEW_W * 0.5, BOARD_POS.y + BOARD_W * 0.5)
	for i in range(mini(amount, 3)):
		_spawn_goal_orb(src + Vector2(motion.rng.randf_range(-18, 18), motion.rng.randf_range(-12, 12)))
	_spawn_float_text(Vector2(GOAL_CARD_RECT.position.x + 305.0, GOAL_CARD_RECT.position.y + 10.0 - _hud_lift()), "+%d GOAL" % amount, _stage_goal_color(), 16)
	if stage_goal_prog >= stage_goal_target and _boss_left()==0:
		_complete_stage()

func _complete_stage() -> void:
	# Gameplay prepares and saves the next board now. Keep only the completed
	# board's visuals until the last reaction has finished.
	if not reduced_motion:
		motion.finished_grid = grid.duplicate(true)
		motion.finished_goal = [stage_goal_kind,stage_goal_target]
	stage_clear_num = stage
	if is_daily_mode:
		var today: String = GameData.get_today_key()
		var sr: Dictionary = GameData.evaluate_daily_streak_completion(
			daily_completed_date, today, daily_streak, streak_freezes, days_toward_freeze, MAX_STREAK_FREEZES
		)
		var sr_status: String = str(sr["status"])
		var already_claimed: bool = (sr_status == "already_done")
		if growth.target_date == today and growth.target >= 0:
			analytics.track("challenge_finished",{"beat_target":score+500 > growth.target})
		last_daily_replay = already_claimed
		daily_completed_date = today
		daily_streak = int(sr["daily_streak"])
		streak_freezes = int(sr["streak_freezes"])
		days_toward_freeze = int(sr["days_toward_freeze"])
		last_daily_freeze_used = int(sr["freezes_consumed"])
		last_daily_freeze_earned = bool(sr["freeze_earned"])

		if not already_claimed:
			_record_progress({"daily_wins":1})
		last_stage_bonus = 500
		last_stage_stones = 0
		score += last_stage_bonus
		if not replaying and score > best_score:
			best_score = score
			new_best_flag = true
		if already_claimed:
			last_stage_coins = 0
			last_stage_coins_doubled = true
			last_stage_chest = false
			last_stage_reward_text = "REPLAY COMPLETE • Reward already claimed today"
		else:
			last_stage_coins = 45
			last_stage_coins_doubled = false
			last_stage_chest = true
			if last_daily_freeze_earned:
				last_stage_reward_text = "STREAK %d  •  +1 FREEZE & SMASH!" % daily_streak
			elif last_daily_freeze_used > 0:
				last_stage_reward_text = "FREEZE SAVED STREAK (%d)  •  +1 SMASH" % daily_streak
			else:
				last_stage_reward_text = "DAILY STREAK: %d  •  +1 SMASH" % daily_streak
			smash_count = mini(MAX_SMASH, smash_count + 1)
			coins += last_stage_coins
			if monet != null:
				monet.track_rv_offer("double_stage_coins")
		if analytics != null:
			analytics.track("daily_complete", { "streak": daily_streak, "score": score, "replay": 1 if already_claimed else 0 })
			analytics.track("daily_streak", {
				"action": sr_status,
				"streak_days": daily_streak,
				"freezes": streak_freezes,
				"freeze_earned": 1 if last_daily_freeze_earned else 0,
			})
		sfx.chest_open()
		board_flash_col = Color("FFD86B")
		board_flash_alpha = 0.85
		for ci in range(5):
			_spawn_burst(Vector2(motion.rng.randf_range(90.0, VIEW_W - 90.0), motion.rng.randf_range(260.0, 560.0)), _theme_color(ci), 14)
		dragging_slot = -1
		power_mode = PowerMode.NONE
		undo_snapshot = {}
		state = State.STAGE_CLEAR
		# Clear daily_run ONLY — NEVER touch saved classic [run]!
		_clear_daily_run()
		return

	var extra := _rate_stage()
	if replaying:
		_end_replay(true)
		return
	_finish_world_trial()
	var bonus: int = (250 + stage * 50) * (2 if is_challenge_stage else 1)
	_record_progress({"stages":1})
	last_stage_bonus = bonus
	last_stage_coins = mini(34,10 + stage * 2) * (2 if is_challenge_stage else 1) + extra
	last_stage_coins_doubled = false
	last_stage_chest = (stage % 3 == 0)
	score += bonus
	coins += last_stage_coins
	if not replaying and score > best_score:
		best_score = score
		new_best_flag = true

	if last_stage_chest:
		coins += 30
		last_stage_coins += 30
		# Grant +1 of whichever power-up is lowest so Bombs & Shuffles stay valuable!
		var p_txt: String = "+1 SMASH"
		if mini(smash_count,mini(bomb_count,shuffle_count)) >= 3:
			p_txt = "+10 COINS"
			coins += 10
			last_stage_coins += 10
		elif smash_count <= bomb_count and smash_count <= shuffle_count and smash_count < MAX_SMASH:
			smash_count += 1
			p_txt = "+1 SMASH"
		elif bomb_count <= shuffle_count and bomb_count < MAX_BOMB:
			bomb_count += 1
			p_txt = "+1 BOMB"
		elif shuffle_count < MAX_SHUFFLE:
			shuffle_count += 1
			p_txt = "+1 SHUFFLE"
		else:
			coins += 20
			last_stage_coins += 20
			p_txt = "+20 BONUS COINS"
		last_stage_reward_text = "STAR CHEST! " + p_txt
		sfx.chest_open()
		board_flash_col = Color("FFD86B")
	else:
		last_stage_reward_text = "CHEST IN %d STAGE%s" % [3 - (stage % 3), "" if (3 - (stage % 3)) == 1 else "S"]
		sfx.stage_clear()
		board_flash_col = Color("2ED8A3")
	if analytics != null:
		analytics.track("stage_complete", { "stage": stage, "score": score, "chest": last_stage_chest })

	board_flash_alpha = 0.80
	_spawn_shockwave(Vector2(VIEW_W * 0.5, BOARD_POS.y + BOARD_W * 0.5), board_flash_col, 290.0, 0.58)
	for ci in range(5):
		_spawn_burst(Vector2(motion.rng.randf_range(90.0, VIEW_W - 90.0), motion.rng.randf_range(260.0, 560.0)), _theme_color(ci), 12)

	var cracked: int = 0
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			if cracked >= (2 if stage < 10 else 1):
				break
			if grid[y][x] != null and bool(grid[y][x].get("stone", false)):
				_spawn_burst(_cell_center(x, y), Color("8E98B5"), 10)
				grid[y][x] = null
				cracked += 1
	last_stage_stones = cracked

	dragging_slot = -1
	power_mode = PowerMode.NONE
	undo_snapshot = {}
	_setup_stage(stage + 1, false)
	if tray.count(null) == tray.size():
		_refill_tray()
	_update_tray_fit()
	_ensure_playable_deal()
	state = State.STAGE_CLEAR
	if monet != null:
		monet.track_rv_offer("double_stage_coins")
	_save_classic_run()

func _grant_charge_coin_bonus() -> void:
	if replaying:
		return
	coins += 5
	sfx.coin()
	_spawn_float_text(Vector2(VIEW_W * 0.5, 682.0), "CHARGE FULL! +5 COINS", Color("FFD86B"), 18)

func _rotate_bounty_color() -> void:
	bounty_color = (bounty_color + 1 + _r_int(GameData.COLORS.size() - 1)) % GameData.COLORS.size()

func _tick_hazards(exclude_cells: Dictionary) -> void:
	var locked_any: bool = false
	var urgent_any: bool = false
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			var p := Vector2i(x, y)
			if exclude_cells.has(p) or grid[y][x] == null:
				continue
			var tile: Dictionary = grid[y][x]
			if bool(tile.get("stone", false)):
				continue
			var h: int = int(tile.get("hazard", 0))
			if h > 0:
				h -= 1
				if h <= 0:
					tile["hazard"] = 0
					tile["stone"] = true
					tile["flash"] = 0.85
					tile["sx"] = 1.12
					tile["sy"] = 0.90
					_spawn_burst(_cell_center(x, y), Color("6B7490"), 14)
					_spawn_shockwave(_cell_center(x, y), Color("96A1BF"), 68.0, 0.38)
					_trigger_board_ripple(_cell_center(x, y), 7.5)
					_spawn_float_text(_cell_center(x, y) + Vector2(0, -10), "PETRIFIED!", Color("CFD8F0"), 17)
					locked_any = true
				else:
					tile["hazard"] = h
					if h <= 2:
						urgent_any = true
						tile["sx"] = 1.08
						tile["sy"] = 1.08
	if locked_any:
		sfx.stone_lock()
		shake_mag = maxf(shake_mag, 6.5)
	elif urgent_any:
		sfx.tick()

func _in_bounds(x: int, y: int) -> bool:
	return x >= 0 and x < GRID_SIZE and y >= 0 and y < GRID_SIZE

func _cell_rect(x: int, y: int) -> Rect2:
	return Rect2(BOARD_POS.x + x * STEP, BOARD_POS.y + y * STEP, CELL_SIZE, CELL_SIZE)

func _cell_center(x: int, y: int) -> Vector2:
	return Vector2(BOARD_POS.x + x * STEP + CELL_SIZE * 0.5, BOARD_POS.y + y * STEP + CELL_SIZE * 0.5)

func _slot_rect(slot: int) -> Rect2:
	return Rect2(TRAY_START_X + slot * (TRAY_SLOT_W + TRAY_GAP), TRAY_Y + vertical_room * 0.2, TRAY_SLOT_W, TRAY_H + vertical_room * 0.5)

func _can_place(g: Array, cells: Array, ax: int, ay: int) -> bool:
	for c in cells:
		var gx: int = ax + c.x
		var gy: int = ay + c.y
		if not _in_bounds(gx, gy) or g[gy][gx] != null:
			return false
	return true

func _can_piece_fit_anywhere(g: Array, cells: Array) -> bool:
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			if _can_place(g, cells, x, y):
				return true
	return false

func _update_tray_fit() -> void:
	for i in range(3):
		if tray[i] != null:
			tray[i]["can_fit"] = _can_piece_fit_anywhere(grid, tray[i]["cells"])

func _pick_smart_color() -> int:
	var counts: Array[int] = [0, 0, 0, 0, 0]
	var total: int = 0
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			if grid[y][x] != null and not bool(grid[y][x].get("stone", false)):
				counts[grid[y][x]["color"]] += 1
				total += 1
	if total >= 4 and _r_float() < (0.62 if stage < 6 or is_daily_mode else 0.52):
		var pick: int = _r_int(total)
		var acc: int = 0
		for c in range(GameData.COLORS.size()):
			acc += counts[c]
			if pick < acc:
				return c
	return _r_int(GameData.COLORS.size())

func _can_hold() -> bool:
	if hold_used or tray.count(null) == tray.size():
		return false
	return _can_piece_fit_anywhere(grid, [Vector2i.ZERO] if held_piece == null else held_piece.cells) or _has_any_playable_move()

func _hold(slot: int) -> bool:
	hold_selecting = false
	if state != State.PLAYING or slot < 0 or slot >= tray.size() or tray[slot] == null or not _can_hold():
		return false
	# Do not trade away the only live move for a blocked reserve.
	if held_piece != null and not _can_piece_fit_anywhere(grid, held_piece.cells):
		var other_fits := false
		for i in range(3):
			if i != slot and tray[i] != null and tray[i].can_fit:
				other_fits = true
		if not other_fits:
			_spawn_float_text(_slot_rect(slot).get_center(), "NO FIT", Color("FFD86B"), 16)
			return false
	_capture_undo_snapshot()
	motion.hold_slot = slot
	motion.hold_time = 0.26 if not reduced_motion else 0.0
	var outgoing: Dictionary = tray[slot]
	if held_piece == null:
		_refill_tray([slot])
	else:
		tray[slot] = held_piece
		tray[slot].scale = 0.15
	held_piece = outgoing
	hold_used = true
	first_move_guide = false
	dragging_slot = -1
	power_mode = PowerMode.NONE
	snap_back.clear()
	preview.clear()
	_update_tray_fit()
	sfx.pickup()
	_save_game(true)
	return true

func _refill_tray(slots: Array = [0, 1, 2]) -> void:
	if slots.size() == 3 and not reduced_motion:
		motion.tray_time = 0.31
	if tray.count(null) == tray.size():
		hold_used = false
		hold_selecting = false
	for i in slots:
		var shape: Array[Vector2i] = GameData.pick_seeded_shape(daily_rng) if is_daily_mode else GameData.pick_stage_shape(stage)
		var color: int = _r_int(GameData.COLORS.size()) if is_daily_mode else _pick_smart_color()
		var bounds: Vector2i = GameData.get_bounds(shape)
		var fit: bool = _can_piece_fit_anywhere(grid, shape)
		tray[i] = {
			"cells": shape,
			"color": color,
			"bounds": bounds,
			"can_fit": fit,
			"scale": 0.05,
		}
	_ensure_playable_deal(slots)

func _ensure_playable_deal(slots: Array = [0, 1, 2]) -> void:
	if _has_any_playable_move():
		return
	var slot := -1
	for i in [1, 0, 2]:
		if slots.has(i) and tray[i] != null:
			slot = i
			break
	if slot < 0:
		return
	for offset in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ZERO]:
		var cells: Array[Vector2i] = [Vector2i.ZERO]
		if offset != Vector2i.ZERO:
			cells.append(offset)
		if _can_piece_fit_anywhere(grid, cells):
			tray[slot]["cells"] = cells
			tray[slot]["bounds"] = GameData.get_bounds(cells)
			tray[slot]["can_fit"] = true
			return

func _copy_grid(src: Array) -> Array:
	var out: Array = []
	for y in range(GRID_SIZE):
		var row: Array = []
		row.resize(GRID_SIZE)
		for x in range(GRID_SIZE):
			if src[y][x] != null:
				row[x] = {
					"color": src[y][x]["color"],
					"tier": src[y][x]["tier"],
					"hazard": int(src[y][x].get("hazard", 0)),
					"stone": bool(src[y][x].get("stone", false)),
					"ice": bool(src[y][x].get("ice", false)),
				}
			else:
				row[x] = null
		out.append(row)
	return out

# The opening Fever drop matches the most adjacent gems, favoring specials.
func _wild_color(placed: Array, original: int) -> int:
	var weights := {}
	var best := original
	for p in placed:
		for dir in Reaction.DIRS:
			var n: Vector2i = p + dir
			if not _in_bounds(n.x, n.y):
				continue
			var t = grid[n.y][n.x]
			if t == null or t.stone or t.ice:
				continue
			weights[t.color] = weights.get(t.color, 0) + t.tier
			if weights[t.color] > weights.get(best, 0):
				best = t.color
	return best

func _evaluate_move(placed_cells: Array, color: int, mutate_real: bool, lesson: Array = []) -> Dictionary:
	if lesson.is_empty() and fever_moves == FEVER_LENGTH and fever_extensions == 0:
		color = _wild_color(placed_cells, color)
	var g: Array = lesson if not lesson.is_empty() else (grid if mutate_real else _copy_grid(grid))
	var result: Dictionary = {
		"color": color,
		"fuses": [],
		"completed_rows": [],
		"completed_cols": [],
		"cleared_cells": [],
		"zap_sources": [],
		"nova_sources": [],
		"nova_colors": [],
		"lines_count": 0,
		"defused_count": 0,
		"ice_cracked_cells": [],
	}

	for p in placed_cells:
		if mutate_real:
			g[p.y][p.x] = _make_tile_dict(color, 1, 0, false, false, 1.08, 0.93, 0.40)
		else:
			g[p.y][p.x] = { "color": color, "tier": 1, "hazard": 0, "stone": false, "ice": false }

	var full_rows: Array[int] = []
	var full_cols: Array[int] = []
	for y in range(GRID_SIZE):
		var full: bool = true
		for x in range(GRID_SIZE):
			if g[y][x] == null:
				full = false
				break
		if full:
			full_rows.append(y)
	for x in range(GRID_SIZE):
		var full: bool = true
		for y in range(GRID_SIZE):
			if g[y][x] == null:
				full = false
				break
		if full:
			full_cols.append(x)
	result["completed_rows"] = full_rows
	result["completed_cols"] = full_cols
	result["lines_count"] = full_rows.size() + full_cols.size()

	var center := Vector2.ZERO
	for p in placed_cells:
		center += Vector2(p.x, p.y)
	center /= float(maxi(1, placed_cells.size()))

	var frontier: Array[Vector2i] = []
	for p in placed_cells:
		frontier.append(p)

	var overload_queue: Array[Vector2i] = []
	var fused_pairs := {}
	var fuse_guard: int = 0
	var dirs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

	while frontier.size() > 0 and fuse_guard < 24:
		fuse_guard += 1
		var seed_pos: Vector2i = frontier.pop_front()
		if not _in_bounds(seed_pos.x, seed_pos.y) or g[seed_pos.y][seed_pos.x] == null or bool(g[seed_pos.y][seed_pos.x].get("stone", false)) or bool(g[seed_pos.y][seed_pos.x].get("ice", false)):
			continue
		var target_color: int = g[seed_pos.y][seed_pos.x]["color"]

		var visited: Dictionary = {}
		var comp: Array[Vector2i] = []
		var q: Array[Vector2i] = [seed_pos]
		visited[seed_pos] = true
		while q.size() > 0:
			var cur: Vector2i = q.pop_front()
			comp.append(cur)
			for d in dirs:
				var nb: Vector2i = cur + d
				if _in_bounds(nb.x, nb.y) and not visited.has(nb) and g[nb.y][nb.x] != null and not bool(g[nb.y][nb.x].get("stone", false)) and not bool(g[nb.y][nb.x].get("ice", false)):
					if g[nb.y][nb.x]["color"] == target_color:
						visited[nb] = true
						q.append(nb)

		# A drop must connect to a gem already on the board. All current
		# pieces are connected and monochrome, so their whole footprint
		# belongs to this component before its first collapse.
		if comp.size() >= 3 and comp.size() > placed_cells.size():
			# Fusing next to any ICE tile melts its frost!
			for cp in comp:
				for d in dirs:
					var ice_nb: Vector2i = cp + d
					if _in_bounds(ice_nb.x, ice_nb.y) and g[ice_nb.y][ice_nb.x] != null and bool(g[ice_nb.y][ice_nb.x].get("ice", false)):
						g[ice_nb.y][ice_nb.x]["ice"] = false
						if mutate_real:
							g[ice_nb.y][ice_nb.x]["flash"] = 0.85
							g[ice_nb.y][ice_nb.x]["sx"] = 1.12
							g[ice_nb.y][ice_nb.x]["sy"] = 1.12
						if not result["ice_cracked_cells"].has(ice_nb):
							result["ice_cracked_cells"].append(ice_nb)
			var max_tier: int = 1
			var second_tier := 1
			var defused_here: int = 0
			for cp in comp:
				var ct: int = int(g[cp.y][cp.x]["tier"])
				second_tier = maxi(second_tier, mini(max_tier, ct))
				max_tier = maxi(ct, max_tier)
				if int(g[cp.y][cp.x].get("hazard", 0)) > 0:
					defused_here += 1

			var anchor: Vector2i = seed_pos
			var best_rank: float = -10000.0
			for cp in comp:
				var rank: float = -Vector2(cp.x, cp.y).distance_to(center)
				if placed_cells.has(cp):
					rank += 100.0
				if full_rows.has(cp.y) or full_cols.has(cp.x):
					rank += 50.0
				if rank > best_rank:
					best_rank = rank
					anchor = cp

			var absorbed: Array[Vector2i] = []
			for cp in comp:
				if cp != anchor:
					absorbed.append(cp)
					g[cp.y][cp.x] = null

			g[anchor.y][anchor.x]["hazard"] = 0
			result["defused_count"] += defused_here

			var is_mega: bool = comp.size() >= 5 and max_tier == 1
			var new_tier: int = 3 if is_mega else (max_tier + 1)
			var pair := Reaction.pair_name(max_tier, second_tier)
			var is_overload: bool = new_tier > 3
			if pair != "":
				fused_pairs[anchor] = pair
				new_tier = max_tier
				g[anchor.y][anchor.x]["tier"] = new_tier
				overload_queue.append(anchor)
			elif is_overload:
				new_tier = 3
				g[anchor.y][anchor.x]["tier"] = 3
				overload_queue.append(anchor)
			else:
				g[anchor.y][anchor.x]["tier"] = new_tier
				if mutate_real:
					g[anchor.y][anchor.x]["sx"] = 1.18
					g[anchor.y][anchor.x]["sy"] = 1.18
					g[anchor.y][anchor.x]["flash"] = 0.95
				frontier.append(anchor)

			result["fuses"].append({
				"anchor": anchor,
				"absorbed": absorbed,
				"new_tier": new_tier,
				"color": target_color,
				"overload": is_overload,
				"mega": is_mega,
			})

	var initial := overload_queue
	for ry in full_rows:
		for x in range(GRID_SIZE):
			initial.append(Vector2i(x, ry))
	for cx in full_cols:
		for y in range(GRID_SIZE):
			initial.append(Vector2i(cx, y))
	var chain := Reaction.new()
	chain.resolve(g, initial, fever_active and lesson.is_empty(), fused_pairs)
	result["chain"] = chain
	result["zap_sources"] = chain.diamonds
	result["nova_sources"] = chain.stars
	result["nova_colors"] = chain.colors
	var to_clear := chain.hits
	for pos in to_clear.keys():
		if g[pos.y][pos.x] != null and bool(g[pos.y][pos.x].get("ice", false)):
			# 2-hit ICE absorbs the line/blast hit by melting its crystal shield!
			g[pos.y][pos.x]["ice"] = false
			if mutate_real:
				g[pos.y][pos.x]["flash"] = 0.85
				g[pos.y][pos.x]["sx"] = 1.12
				g[pos.y][pos.x]["sy"] = 1.12
			if not result["ice_cracked_cells"].has(pos):
				result["ice_cracked_cells"].append(pos)
		else:
			result["cleared_cells"].append(pos)
			if g[pos.y][pos.x].get("stone",false):
				result["broken_stones"] = result.get("broken_stones",0)+1
			if int(g[pos.y][pos.x].get("hazard", 0)) > 0:
				result["defused_count"] += 1

	if mutate_real:
		result["cleared_info"] = []
		for pos in result["cleared_cells"]:
			if g[pos.y][pos.x] != null:
				result["cleared_info"].append({
					"pos": pos,
					"color": g[pos.y][pos.x]["color"],
					"tier": g[pos.y][pos.x]["tier"],
					"stone": bool(g[pos.y][pos.x].get("stone", false)),
				})
				g[pos.y][pos.x] = null

	result["points"] = _placement_points(result, placed_cells.size())
	return result

# Preview and commit use the same pre-move combo, bounty and Fever state.
func _placement_points(move: Dictionary, size: int) -> int:
	var points: int = size * 5 + move.defused_count * 90 + move.ice_cracked_cells.size() * 45
	for i in range(move.fuses.size()):
		var fuse: Dictionary = move.fuses[i]
		var mult: int = 2 if _is_bounty_unlocked() and fuse.color == bounty_color else 1
		points += fuse.absorbed.size() * 35 * fuse.new_tier * (i + 1) * mult
	if not move.cleared_cells.is_empty():
		var superfuse: bool = not move.fuses.is_empty()
		var next_combo := combo + (2 if superfuse else 1)
		var mult := (1.0 + (next_combo - 1) * 0.35) * (1.5 if superfuse else 1.0)
		points += roundi((move.lines_count * move.lines_count * 100 + move.cleared_cells.size() * 20) * mult)
		points += move.nova_sources.size() * 250
	return _reaction_score(points, move.chain)

func _reaction_score(base: int, chain: Reaction) -> int:
	return int(round(base * chain.multiplier() * (2 if fever_active else 1)))

func _record_progress(event: Dictionary) -> void:
	if not is_daily_mode:
		for k in ["moves","fusions","lines","fever"]:
			stage_stats[k] = int(stage_stats.get(k,0))+int(event.get(k,0))
		stage_stats.chain = maxi(stage_stats.get("chain",0),event.get("chain",0))
		if replaying:
			return
	if event.has("moves"):
		growth.played(event,is_daily_mode)
	var level := progress.level()
	var badges := progress.unlocked.size()
	run_xp += progress.record(event, GameData.get_today_key())
	if progress.level() > level:
		motion.notify_reward("Level %d" % progress.level(),progress.title(),true)
		sfx.chest_open()
	if badges < progress.unlocked.size():
		var keys := progress.unlocked.keys()
		for b in progress.BADGES:
			if keys.find(b[0]) >= badges:
				motion.notify_reward(b[1],"Achievement   +%d XP" % b[4])
		sfx.coin()

func _advance_fever(charge: int, chain: Reaction) -> void:
	if fever_active:
		fever_moves -= 1
		if (chain.depth >= 3 or not chain.pairs.is_empty()) and fever_extensions < 2:
			fever_extensions += 1
			sfx.fever_extension()
			fever_moves += 1
			_spawn_float_text(Vector2(270, 118), "FEVER +1 MOVE", Color("FFD86B"), 16)
		return
	fever_charge += charge + mini(2, maxi(0, chain.depth - 1))
	if fever_charge >= FEVER_THRESHOLD:
		fever_charge = 0
		fever_moves = FEVER_LENGTH
		fever_extensions = 0
		sfx.fever()
		board_flash_col = Color("FFD86B")
		board_flash_alpha = 0.72
		_spawn_float_text(BOARD_FRAME_RECT.get_center(), "FEVER! 5 MOVES AT x2", Color("FFE68A"), 26)
		_spawn_shockwave(BOARD_FRAME_RECT.get_center(), Color("FFD86B"), 270.0, 0.55)
		shake_mag = maxf(shake_mag, 8.0)

func _reset_visuals() -> void:
	_reset_choices()
	motion.cancel()
	for group in [particles,lightning_arcs,refract_waves,shockwaves,fly_tiles,vfx_bursts,beams,goal_orbs,float_texts,fever_embers]:
		group.clear()
	board_flash_alpha = 0
	hitstop_timer = 0
	shake_mag = 0
	current_shake = Vector2.ZERO

func _line_impact(combo_value: int, rows: Array, cols: Array) -> void:
	sfx.line_clear(combo_value)
	for ry in rows:
		_spawn_line_beam(
			Vector2(BOARD_POS.x, BOARD_POS.y + ry * STEP + CELL_SIZE * 0.5),
			Vector2(BOARD_POS.x + BOARD_W, BOARD_POS.y + ry * STEP + CELL_SIZE * 0.5),
			Color(1, 1, 1, 0.9), 26.0
		)
	for cx in cols:
		_spawn_line_beam(
			Vector2(BOARD_POS.x + cx * STEP + CELL_SIZE * 0.5, BOARD_POS.y),
			Vector2(BOARD_POS.x + cx * STEP + CELL_SIZE * 0.5, BOARD_POS.y + BOARD_W),
			Color(1, 1, 1, 0.9), 26.0
		)

func _fusion_impact(pos: Vector2, tint: Color, tier: int) -> void:
	sfx.fuse(tier)
	_spawn_shockwave(pos,tint,78+18*tier,0.36)
	if tier >= 2:
		_spawn_refract_wave(pos,96+24*tier,0.34,0.44,0.55)
	_spawn_burst(pos,tint,14+4*tier)
	_trigger_board_ripple(pos,6.5+2*tier)

func _wave_impact(pos: Vector2, targets: Array, color: int, sound: bool) -> void:
	if color < 0:
		if sound:
			sfx.zap()
		_spawn_bomb_blast(pos,true)
	else:
		if sound:
			sfx.nova()
			if not reduced_motion:
				board_flash_col = Color("E8F4FF")
				board_flash_alpha = 0.66
				shake_mag = maxf(shake_mag,7.5)
				hitstop_timer = 0.016
		_spawn_nova_burst(pos,targets,color)

func _pair_impact(p: Vector2i, kind: String) -> void:
	var center := _cell_center(p.x,p.y)
	if kind == Reaction.CROSS:
		_spawn_line_beam(_cell_center(0,p.y),_cell_center(GRID_SIZE-1,p.y),Color("FFDA65"),25)
		_spawn_line_beam(_cell_center(p.x,0),_cell_center(p.x,GRID_SIZE-1),Color("FFDA65"),25)
	elif kind == Reaction.BURST:
		for i in 6:
			var dir := Vector2.from_angle(i*TAU/6)
			_spawn_lightning_arc(center,center+dir*115,Color("D8ACFF"),0.3,4)
	else:
		for i in 5:
			_spawn_shockwave(center,_theme_color(i),170+i*53,0.35+i*0.065)

func _play_reaction(chain: Reaction, lead := 0.0) -> void:
	var sounds := {}
	# Sound follows the same capped delays as the visual impacts.
	var waves := {}
	for cell in chain.hits:
		var wave := mini(5, int(chain.hits[cell]))
		if wave > 1 and not waves.has(wave):
			waves[wave] = true
			motion.later(lead + chain.delay(cell), sfx.chain_wave.bind(wave))
	if not chain.stars.is_empty():
		total_novas += chain.stars.size()
		_record_first_nova_if_needed()
	for p in chain.diamonds + chain.stars:
		var delay: float = lead+chain.delay(p)
		var targets := []
		var color: int = chain.star_colors.get(p,-1)
		if color >= 0:
			for t in chain.hits:
				if t != p and (chain.hits[t] > chain.hits[p] or chain.stars.size() == 1):
					targets.append(_cell_center(t.x,t.y))
		var key := Vector2i(chain.hits[p],int(color>=0))
		motion.later(delay,_wave_impact.bind(_cell_center(p.x,p.y),targets,color,not sounds.has(key)))
		sounds[key] = true
	for p in chain.pairs:
		motion.later(lead+chain.delay(p),_pair_impact.bind(p,chain.pairs[p]))
	if chain.depth > 0:
		motion.later(lead+0.16,_spawn_float_text.bind(BOARD_FRAME_RECT.get_center()-Vector2(0,178),chain.label(),Color("FFE68A"),23))

func _clear_visual(chain: Reaction, pos: Vector2i, color: int, tier: int, lead: float, ice := false, stone := false) -> void:
	if reduced_motion:
		return
	var delay := lead + chain.delay(pos)
	if not stone:
		motion.ghosts.append({"pos":pos,"color":color,"tier":tier,"end":motion.clock+delay+0.135,"ice":ice})
	var cp := _cell_center(pos.x,pos.y)
	if ice:
		motion.later(delay+0.055,_spawn_ice_shatter.bind(cp))
		motion.later(delay+0.055,_spawn_shockwave.bind(cp,Color("80E8FF"),62,0.34))
	else:
		motion.later(delay+0.055,_spawn_burst.bind(cp,Color("7F89A8") if stone else _theme_color(color),7+tier*3))

func _commit_move(slot: int, anchor: Vector2i) -> void:
	if stage_stats.get("failed",false):
		return
	_capture_undo_snapshot()
	var piece: Dictionary = tray[slot]
	var placed_cells: Array[Vector2i] = []
	for c in piece["cells"]:
		placed_cells.append(Vector2i(anchor.x + c.x, anchor.y + c.y))
	var color: int = piece["color"]
	motion.last_move = []
	motion.ghosts.clear()
	motion.pulse = 0.24
	motion.landing = placed_cells
	for c in placed_cells:
		motion.last_move.append([_cell_center(c.x,c.y),_slot_rect(slot).get_center()+Vector2(c-anchor)*17,color])

	tray[slot] = null
	first_move_guide = false
	run_turns += 1
	sfx.drop(placed_cells.size(), fever_active)

	var res: Dictionary = _evaluate_move(placed_cells, color, true)
	var fuses: Array = res["fuses"]
	var cleared_info: Array = res["cleared_info"]
	var lines_count: int = res["lines_count"]
	var zap_sources: Array = res["zap_sources"]
	var nova_sources: Array = res["nova_sources"]
	var defused_now: int = int(res.get("defused_count", 0))
	var ice_cracked: Array = res.get("ice_cracked_cells", [])

	var is_superfuse: bool = fuses.size() > 0 and cleared_info.size() > 0
	var did_action: bool = fuses.size() > 0 or cleared_info.size() > 0 or ice_cracked.size() > 0
	if did_action:
		quiet_streak = 0
		var boost: int = 2 if is_superfuse else 1
		combo += boost
		combo_grace = 1
		if combo > best_combo:
			best_combo = combo

	else:
		quiet_streak += 1
		if combo > 0 and combo_grace > 0:
			combo_grace -= 1
			_spawn_float_text(Vector2(VIEW_W * 0.5, 110.0), "COMBO HELD!", Color("96B5FF"), 14)
		else:
			combo = 0
			combo_grace = 0

	var chain: Reaction = res.chain
	var gained: int = res.points
	var center_pos: Vector2 = _cell_center(anchor.x, anchor.y)

	if fuses.size() > 0:
		var chain_idx: int = 0
		for f in fuses:
			chain_idx += 1
			total_fuses += 1
			var anc: Vector2i = f["anchor"]
			var anc_pos: Vector2 = _cell_center(anc.x, anc.y)
			var f_col: Color = _theme_color(f["color"])
			var absorbed_list: Array = f["absorbed"]
			for ab in absorbed_list:
				if reduced_motion:
					break
				fly_tiles.append({
					"from": _cell_center(ab.x, ab.y),
					"to": anc_pos,
					"color": f["color"],
					"tier": maxi(1, int(f["new_tier"]) - 1),
					"t": 0.0,
					"dur": 0.19,
				})
			motion.later(0.19,_fusion_impact.bind(anc_pos,f_col,int(f.new_tier)))
			var is_bounty: bool = _is_bounty_unlocked() and (int(f["color"]) == bounty_color)
			if _is_charge_unlocked():
				_grant_fuse_charge(absorbed_list.size() + (2 if is_bounty else 0))

			if is_bounty:
				_spawn_float_text(anc_pos + Vector2(0, -34), "BOUNTY x2!", _theme_color(bounty_color).lightened(0.45), 18)
				_rotate_bounty_color()

			if chain.pairs.has(anc):
				continue
			elif f["overload"]:
				_record_first_nova_if_needed()
				board_flash_col = Color.WHITE
				board_flash_alpha = 0.80
				_spawn_float_text(anc_pos + Vector2(0, -16), "OVERLOAD NOVA!", Color.WHITE, 25)
			elif bool(f.get("mega", false)):
				_spawn_float_text(anc_pos + Vector2(0, -16), "Prism Star!", Color("FFE68A"), 24)
				_trigger_tip("t3", "Fuse a Star to clear its color.")
			elif chain_idx >= 2:
				_spawn_float_text(anc_pos + Vector2(0, -14), "CHAIN x%d!" % chain_idx, Color("FFE48A"), 24)
			else:
				motion.later(0.19,_spawn_float_text.bind(anc_pos+Vector2(0,-25),"Diamond!" if f.new_tier == 2 else "Prism Star!",f_col.lightened(0.35),21))
				if int(f["new_tier"]) == 2:
					_trigger_tip("t2", "Clear a Diamond for a 3x3 blast.")
				elif int(f["new_tier"]) >= 3:
					_trigger_tip("t3", "Fuse a Star to clear its color.")
		shake_mag = maxf(shake_mag, 4.0 + float(fuses.size()) * 1.8)

	if cleared_info.size() > 0:
		if is_superfuse:
			if _is_charge_unlocked():
				_grant_fuse_charge(2)
			board_flash_col = Color("FFE68A")
			board_flash_alpha = maxf(board_flash_alpha, 0.55)
			_spawn_float_text(Vector2(VIEW_W * 0.5, BOARD_POS.y + BOARD_W * 0.24), "SUPERFUSE! x1.5", Color("FFE68A"), 28)

		for ci in cleared_info:
			_clear_visual(chain,ci.pos,ci.color,ci.tier,0.20 if is_superfuse else 0.0,false,ci.stone)

		if lines_count > 0:
			motion.later(0.2 if is_superfuse else 0.0,_line_impact.bind(combo,res.completed_rows,res.completed_cols))

		_play_reaction(chain,0.20 if is_superfuse else 0.0)
		shake_mag = maxf(shake_mag, 3.8 + float(lines_count) * 1.8 + float(zap_sources.size()) * 2.2)

		if lines_count >= 4:
			_spawn_float_text(center_pos + Vector2(0, -56), "QUAD CLEAR!", Color("FF9CE6"), 27)
		elif lines_count == 3:
			_spawn_float_text(center_pos + Vector2(0, -50), "TRIPLE CLEAR!", Color("FFE48A"), 26)
		elif lines_count == 2:
			_spawn_float_text(center_pos + Vector2(0, -42), "DOUBLE CLEAR!", Color("A8FFCF"), 24)

		if combo >= 2:
			var hype: String = _combo_hype_word(combo)
			var h_col: Color = Color("FFD86B") if fever_active else Color("7CF5FF")
			_spawn_float_text(center_pos + Vector2(0, -28), "%s  x%d!" % [hype, combo], h_col, 24 if combo < 5 else 27)
	elif fuses.size() > 0 and combo >= 2:
		var hype_f: String = _combo_hype_word(combo)
		_spawn_float_text(center_pos + Vector2(0, -34), "%s  x%d!" % [hype_f, combo], Color("FFE48A") if fever_active else Color("7CF5FF"), 22)

	if defused_now > 0:
		total_defused += defused_now
		sfx.defuse()
		_spawn_float_text(center_pos + Vector2(0, -48), "DEFUSED +%d!" % (defused_now * 90), Color("7CFFCD"), 20)

	if ice_cracked.size() > 0:
		total_ice_cracked += ice_cracked.size()
		motion.later(0.255 if is_superfuse else 0.055,sfx.ice_crack)
		for ic in ice_cracked:
			if chain.hits.has(ic):
				_clear_visual(chain,ic,0,1,0.20 if is_superfuse else 0.0,true)
			else:
				_spawn_ice_shatter(_cell_center(ic.x,ic.y))
		_spawn_float_text(center_pos + Vector2(0, -30), "ICE SHATTERED x%d!" % ice_cracked.size(), Color("99F2FF"), 19)

	_add_score(gained, center_pos + Vector2(0, 4))
	var was_fever := fever_active
	if was_fever:
		motion.fever_score += gained
		motion.fever_chains += int(chain.depth > 1)
		motion.fever_novas += nova_sources.size()
	_advance_fever(2 if is_superfuse else (1 if did_action else 0), chain)
	if was_fever and fever_moves == 1:
		sfx.tick()
		_spawn_float_text(Vector2(270,180),"FINAL FEVER MOVE",Ui.GOLD,19)
	if was_fever and not fever_active:
		motion.notify_reward("Fever  +%s" % Ui.number(motion.fever_score),"%d chains   •   %d Novas" % [motion.fever_chains,motion.fever_novas])
	if not was_fever and fever_active:
		motion.fever_score = 0
		motion.fever_chains = 0
		motion.fever_novas = 0
		motion.fever_time = 0.7
	_record_progress({"moves":1, "runs":int(run_turns == 1), "tiles":placed_cells.size(),
		"fusions":fuses.size(), "lines":lines_count, "combo":combo,
		"fever":int(fever_active and not was_fever), "chain":chain.depth, "pairs":chain.pairs.size(),
		"novas":nova_sources.size(), "defused":defused_now, "ice":ice_cracked.size()})

	var exclude_tick: Dictionary = {}
	for p in placed_cells:
		exclude_tick[p] = true
	for f in fuses:
		exclude_tick[f["anchor"]] = true
	_tick_hazards(exclude_tick)

	if (stage >= 2 or is_daily_mode) and quiet_streak >= 2:
		quiet_streak = 0
		if _tag_random_hazards(1, maxi(5, 8 - int(stage / 3))) > 0:
			_spawn_float_text(Vector2(VIEW_W * 0.5, 110.0), "HAZARD ADDED!", Color("FF8C6B"), 15)

	if stage_goal_kind == "stone":
		var broken := 0
		for tile in cleared_info:
			broken += int(tile.stone)
		_advance_stage_progress("stone",broken,center_pos)
	elif stage_goal_kind == "survive":
		_advance_stage_progress("survive",1,center_pos)
	elif stage_goal_kind == "chain" and chain.depth >= 2:
		_advance_stage_progress("chain",1,center_pos)
	if fuses.size() > 0:
		_advance_stage_progress("fuse", fuses.size(), center_pos)
	if defused_now > 0:
		_advance_stage_progress("defuse", defused_now, center_pos)
	if ice_cracked.size() > 0:
		_advance_stage_progress("ice", ice_cracked.size(), center_pos)
	if lines_count > 0:
		_advance_stage_progress("lines", lines_count, center_pos)
	if nova_sources.size() > 0:
		_advance_stage_progress("nova", nova_sources.size(), center_pos)
	# A boss can lose its last shield after its Novas are already done.
	if state == State.PLAYING and stage_stats.has("boss") and stage_goal_prog >= stage_goal_target and not _boss_left():
		_complete_stage()

	if state == State.PLAYING:
		_ensure_stage_targets_exist()
		if tray.count(null) == tray.size():
			_refill_tray()
		else:
			_update_tray_fit()
		_check_game_over()
		if state == State.PLAYING:
			if is_daily_mode:
				_save_daily_run()
			else:
				_save_classic_run()

func can_undo() -> bool:
	return not undo_used_this_run and not undo_snapshot.is_empty()

func _capture_undo_snapshot() -> void:
	if undo_used_this_run or grid.size() != GRID_SIZE:
		return
	motion.last_move.clear()
	undo_snapshot = {
		"progress": progress.snapshot(),
		"run_xp": run_xp,
		"grid": _serialize_grid(),
		"tray": _serialize_tray(),
		"score": score,
		"stage": stage,
		"stage_goal_kind": stage_goal_kind,
		"stage_goal_target": stage_goal_target,
		"stage_goal_prog": stage_goal_prog,
		"stage_stats": stage_stats.duplicate(),
		"is_challenge_stage": is_challenge_stage,
		"bounty_color": bounty_color,
		"combo": combo,
		"combo_grace": combo_grace,
		"fever_moves": fever_moves,
		"fever_charge": fever_charge,
		"fever_extensions": fever_extensions,
		"fever_score": motion.fever_score,
		"fever_chains": motion.fever_chains,
		"fever_novas": motion.fever_novas,
		"held_piece": _serialize_piece(held_piece),
		"hold_used": hold_used,
		"best_combo": best_combo,
		"total_fuses": total_fuses,
		"total_novas": total_novas,
		"total_defused": total_defused,
		"total_ice_cracked": total_ice_cracked,
		"fuse_charge": fuse_charge,
		"quiet_streak": quiet_streak,
		"run_turns": run_turns,
		"smash_count": smash_count,
		"bomb_count": bomb_count,
		"shuffle_count": shuffle_count,
		"rng_state": daily_rng.state,
	}

func _perform_undo() -> bool:
	if not can_undo():
		return false
	motion.undo_cells = motion.last_move.duplicate()
	_reset_visuals()
	motion.undo_time = 0.29
	motion.rewards.clear()
	var snap: Dictionary = undo_snapshot
	undo_snapshot = {}
	undo_used_this_run = true
	grid = _deserialize_grid(snap["grid"])
	tray = _deserialize_tray(snap["tray"])
	score = int(snap["score"])
	display_score = float(score)
	stage = int(snap["stage"])
	stage_goal_kind = str(snap["stage_goal_kind"])
	stage_goal_target = int(snap["stage_goal_target"])
	stage_goal_prog = int(snap["stage_goal_prog"])
	display_goal_prog = float(stage_goal_prog)
	is_challenge_stage = bool(snap["is_challenge_stage"])
	bounty_color = int(snap["bounty_color"])
	combo = int(snap["combo"])
	combo_grace = int(snap["combo_grace"])
	_restore_extras(snap)
	best_combo = int(snap["best_combo"])
	total_fuses = int(snap["total_fuses"])
	total_novas = int(snap["total_novas"])
	total_defused = int(snap["total_defused"])
	total_ice_cracked = int(snap["total_ice_cracked"])
	fuse_charge = int(snap["fuse_charge"])
	quiet_streak = int(snap["quiet_streak"])
	run_turns = int(snap["run_turns"])
	run_xp = snap.run_xp
	progress.restore(snap.progress, GameData.get_today_key())
	smash_count = int(snap["smash_count"])
	bomb_count = int(snap["bomb_count"])
	shuffle_count = int(snap["shuffle_count"])
	if is_daily_mode:
		daily_rng.state = int(snap.get("rng_state", daily_rng.state))
	power_mode = PowerMode.NONE
	dragging_slot = -1
	snap_back = {}
	state = State.PLAYING
	_update_tray_fit()
	sfx.stage_clear()
	_spawn_shockwave(Vector2(VIEW_W * 0.5, BOARD_POS.y + BOARD_W * 0.5), Color("7CF5FF"), 240.0, 0.45)
	_spawn_float_text(Vector2(VIEW_W * 0.5, BOARD_POS.y + BOARD_W * 0.45), "MOVE UNDONE!", Color("7CF5FF"), 26)
	if is_daily_mode:
		_save_daily_run()
	else:
		_save_classic_run()
	return true

func _combo_hype_word(c: int) -> String:
	if c >= 10: return "LEGENDARY"
	if c >= 8: return "UNSTOPPABLE"
	if c >= 6: return "INSANE"
	if c >= 4: return "AWESOME"
	if c >= 3: return "GREAT"
	return "COMBO"

func _grant_fuse_charge(amount: int) -> void:
	fuse_charge += amount
	while fuse_charge >= FUSE_CHARGE_GOAL:
		fuse_charge -= FUSE_CHARGE_GOAL
		_grant_charge_coin_bonus()

func _use_powerup_at(gx: int, gy: int) -> void:
	if power_mode == PowerMode.NONE or not _in_bounds(gx, gy):
		return
	var is_bomb: bool = (power_mode == PowerMode.BOMB)
	if is_bomb and bomb_count <= 0 and not _lesson_bomb():
		return
	if not is_bomb and (smash_count <= 0 or grid[gy][gx] == null):
		return

	var q: Array[Vector2i] = []
	if is_bomb:
		var any_hit: bool = false
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var nb := Vector2i(gx + dx, gy + dy)
				if _in_bounds(nb.x, nb.y) and grid[nb.y][nb.x] != null:
					q.append(nb)
					any_hit = true
		if not any_hit:
			sfx.invalid()
			return
		_capture_undo_snapshot()
		if _lesson_bomb():
			stage_stats.bomb_demo = true
			_track7("practice_bomb",{"attempt":stage_stats.get("attempt",1)})
		else:
			bomb_count -= 1
		sfx.zap()
		_spawn_bomb_blast(_cell_center(gx, gy), false)
		board_flash_col = Color("FFB35C")
		board_flash_alpha = maxf(board_flash_alpha, 0.42)
		hitstop_timer = maxf(hitstop_timer, 0.014)
	else:
		_capture_undo_snapshot()
		smash_count -= 1
		var s_pos := Vector2i(gx, gy)
		q.append(s_pos)
		sfx.hammer()
		_spawn_shockwave(_cell_center(gx, gy), _theme_color(grid[gy][gx]["color"]), 86.0, 0.34)

	power_mode = PowerMode.NONE
	hover_hammer_cell = Vector2i(-1, -1)

	var chain := Reaction.new()
	chain.resolve(grid, q, fever_active)
	_play_reaction(chain)
	var nova_hit := not chain.stars.is_empty()
	var defused_pw := 0
	var count: int = 0
	var ice_pw: int = 0
	var stones_pw := 0
	_record_tool("bomb" if is_bomb else "smash")
	for pos in chain.hits:
		if grid[pos.y][pos.x] != null:
			var tile_c: Dictionary = grid[pos.y][pos.x]
			if bool(tile_c.get("ice", false)):
				ice_pw += 1
				if is_bomb or pos != Vector2i(gx, gy):
					# Only a direct Smash breaks through the shield.
					tile_c["ice"] = false
					tile_c["flash"] = 0.85
					_clear_visual(chain,pos,tile_c.color,tile_c.tier,0.0,true)
					continue
			if int(tile_c.get("hazard", 0)) > 0:
				defused_pw += 1
			_clear_visual(chain,pos,tile_c.color,tile_c.tier,0.0,false,tile_c.get("stone",false))
			stones_pw += int(tile_c.get("stone",false))
			grid[pos.y][pos.x] = null
			count += 1
	shake_mag = maxf(shake_mag, 10.0 if nova_hit else (8.0 if is_bomb else 5.5))
	var booster_score := _reaction_score(count * 25 + defused_pw * 90 + ice_pw * 45, chain)
	if fever_active:
		motion.fever_score += booster_score
		motion.fever_chains += int(chain.depth > 1)
		motion.fever_novas += chain.stars.size()
	_add_score(booster_score, _cell_center(gx, gy))
	_record_progress({"defused":defused_pw, "ice":ice_pw, "novas":chain.stars.size(),
		"chain":chain.depth, "pairs":chain.pairs.size()})
	if stones_pw:
		_advance_stage_progress("stone",stones_pw,_cell_center(gx,gy))
	if chain.depth >= 2:
		_advance_stage_progress("chain",1,_cell_center(gx,gy))
	if defused_pw > 0:
		total_defused += defused_pw
		_advance_stage_progress("defuse", defused_pw, _cell_center(gx, gy))
	if ice_pw > 0:
		total_ice_cracked += ice_pw
		sfx.ice_crack()
		_advance_stage_progress("ice", ice_pw, _cell_center(gx, gy))
	if nova_hit:
		_advance_stage_progress("nova", chain.stars.size(), _cell_center(gx, gy))
	_update_tray_fit()
	if state == State.PLAYING:
		_ensure_stage_targets_exist()
		_update_tray_fit()
		_check_game_over()
		if state == State.PLAYING:
			if is_daily_mode:
				_save_daily_run()
			else:
				_save_classic_run()

const Lab = preload("res://scripts/stage_lab.gd")
var impact_preview := {}

func _reset_choices() -> void:
	panel7 = ""
	plans.clear()
	aimed = Vector2i(-1,-1)
	hover_hammer_cell = aimed
	impact_preview = {}

func _open_shuffle() -> void:
	if shuffle_count <= 0:
		_open_refill_modal("shuffle")
		return
	plans = Lab.choices(self)
	if plans.is_empty():
		sfx.invalid()
		return
	panel7 = "shuffle"
	power_mode = PowerMode.NONE
	_track7("shuffle_preview")

func _use_shuffle() -> void:
	# The balance harness uses the small tray. Player input opens the chooser.
	_open_shuffle()
	if not plans.is_empty():
		_choose_plan(0)

func _choose_plan(index: int) -> void:
	if shuffle_count <= 0 or panel7 != "shuffle" or index < 0 or index >= plans.size():
		return
	_capture_undo_snapshot()
	tray = plans[index]
	_reset_choices()
	shuffle_count -= 1
	_record_tool("shuffle")
	_track7("shuffle_choice",{"option":index})
	_update_tray_fit()
	motion.shuffle_time = 0.34 if not reduced_motion else 0.0
	first_move_guide = false
	sfx.pickup()
	_save_game(true)

func _star_total() -> int:
	var total := 0
	for count in stage_ratings.values():
		total += int(count)
	return total

func _world_price(id: String) -> int:
	var percent := 10 * mini(2,_star_total()/15)
	return int(GameData.get_theme(id).price)*(100-percent)/100

func _world_action(trial: bool) -> void:
	var id := shop_world
	var cost := _world_price(id)
	if unlocked_themes.has(id):
		return
	if trial:
		if not trial_world.is_empty() or tried_worlds.has(id):
			return
		trial_world = id
		tried_worlds.append(id)
		trial_left = 3
		_track7("world_trial",{"world":id})
	elif coins < cost:
		_reset_choices()
		_show_shop_toast("Need %d more coins"%(cost-coins))
		return
	else:
		coins -= cost
		unlocked_themes.append(id)
		_track7("world_unlock",{"world":id,"cost":cost})
	_apply_theme(id,trial)
	_reset_choices()
	_save_profile_only()
	sfx.stage_clear()

func _start_replay(s: int) -> void:
	if state != State.TITLE or s < 1 or s >= best_stage:
		return
	replay_inventory = [smash_count,bomb_count,shuffle_count,coins]
	replaying = true
	_start_new_game()
	smash_count = 1
	bomb_count = 1
	shuffle_count = 1
	first_move_guide = false
	if s != 1:
		_setup_stage(s,true)
		_update_tray_fit()
		_ensure_playable_deal()
	_brief()
	_trigger_tip("replay","Tap Exit replay or Back to leave")

func _end_replay(win: bool) -> void:
	smash_count = replay_inventory[0]
	bomb_count = replay_inventory[1]
	shuffle_count = replay_inventory[2]
	coins = replay_inventory[3]
	replaying = false
	_return_to_title(false)
	_save_profile_only()
	motion.notify_reward("Replay   •   %d / 3 stars"%last_rating if win else "Replay ended","Campaign preserved")

func _lab_press(pos: Vector2) -> bool:
	if not panel7.is_empty():
		Lab.press(self,pos)
		return true
	if state == State.TITLE and Lab.ENDLESS.has_point(pos):
		_open_endless()
		return true
	if state == State.TITLE and Lab.MAP.has_point(pos):
		map_page = maxi(0,(best_stage-1)/10)
		panel7 = "map"
		return true
	if state != State.PLAYING:
		return false
	if replaying:
		if BTN_PAUSE_RECT.has_point(pos+Vector2(0,_hud_lift())) or BTN_SHOP_RECT.has_point(pos+Vector2(0,_hud_lift())):
			_end_replay(false)
			return true
		if BTN_UNDO_RECT.has_point(pos) or (BTN_BOMB_RECT.has_point(pos) and not bomb_count) or (BTN_SMASH_RECT.has_point(pos) and not smash_count) or (BTN_SHUFFLE_RECT.has_point(pos) and not shuffle_count):
			return true
	if not is_daily_mode and (GOAL_CARD_RECT if _is_bounty_unlocked() else GOAL_CARD_FULL_RECT).has_point(pos+Vector2(0,_hud_lift())):
		dragging_slot = -1
		power_mode = PowerMode.NONE
		panel7 = "freeplay" if endless else "goals"
		_track7("goal_open")
		return true
	if power_mode != PowerMode.NONE:
		var cell := _screen_to_cell(pos)
		if _in_bounds(cell.x,cell.y):
			if cell == aimed and not impact_preview.is_empty():
				_use_powerup_at(cell.x,cell.y)
				_reset_choices()
			else:
				aimed = cell
				hover_hammer_cell = cell
				impact_preview = Lab.impact(self,cell)
				if impact_preview.hits.is_empty():
					_reset_choices()
					sfx.invalid()
				else:
					_track7("booster_preview",{"hits":impact_preview.hits.size(),"goals":impact_preview.goal})
			return true
	_reset_choices()
	return false

func _open_refill_modal(kind: String) -> void:
	_track7("booster_refill_view",{"kind":kind,"coins":coins})
	refill_target = kind
	return_state = state
	state = State.REFILL
	if monet != null:
		monet.track_rv_offer("refill_" + kind)
	sfx.button()

func _perform_revive() -> void:
	revived_this_run = true
	state = State.PLAYING
	# Clear a generous 4x4 center zone + grant +1 Shuffle so the revive feels AWESOME!
	for y in range(2, 6):
		for x in range(2, 6):
			if grid[y][x] != null:
				var pcol: Color = Color("8E98B5") if bool(grid[y][x].get("stone", false)) else _theme_color(grid[y][x]["color"])
				_spawn_burst(_cell_center(x, y), pcol, 10)
				grid[y][x] = null
	shuffle_count = mini(MAX_SHUFFLE, shuffle_count + 1)
	_update_tray_fit()
	sfx.stage_clear()
	_spawn_shockwave(Vector2(VIEW_W * 0.5, BOARD_POS.y + BOARD_W * 0.5), Color("2ED8A3"), 260.0, 0.52)
	_spawn_float_text(Vector2(VIEW_W * 0.5, BOARD_POS.y + BOARD_W * 0.45), "REVIVED! +1 SHUFFLE", Color("7CFFCD"), 26)
	if is_daily_mode:
		_save_daily_run()
	else:
		_save_classic_run()

func _on_ad_impression_gated(action: String, session_sec: int, run_num: int) -> void:
	if analytics != null:
		analytics.track("ad_impression_gated", {
			"action": action,
			"session_sec": session_sec,
			"run_num": run_num,
		})

func _on_ad_exit_detected(ad_type: String, placement: String, elapsed_ms: int) -> void:
	if analytics != null:
		analytics.track("ad_exit_signal", {
			"ad_type": ad_type,
			"placement": placement,
			"elapsed_ms": elapsed_ms,
		})

func _on_rv_funnel_event(stage_name: String, placement: String) -> void:
	if analytics != null:
		analytics.track("rv_funnel", {
			"stage": stage_name,
			"placement": placement,
		})

func _on_iap_entitlement_event(sku: String, state_str: String, ads_suppressed: int) -> void:
	if analytics != null:
		analytics.track("iap_entitlement", {
			"sku": sku,
			"state": state_str,
			"ads_suppressed": ads_suppressed,
		})

func _record_first_nova_if_needed() -> void:
	if replaying:
		return
	if has_fired_first_nova:
		return
	has_fired_first_nova = true
	if analytics != null:
		var elapsed_sec: float = maxf(0.0, float(Time.get_ticks_msec() - run_start_ms) / 1000.0)
		analytics.track("first_nova_fired", {
			"elapsed_sec": snappedf(elapsed_sec, 0.01),
			"moves_taken": run_turns,
			"mode": "daily" if is_daily_mode else ("endless" if endless else "classic"),
		})

func _compute_board_metrics() -> Dictionary:
	if grid.size() != GRID_SIZE:
		return { "fill_pct": 0, "max_zone": 64 }
	var filled: int = 0
	var visited: Dictionary = {}
	var max_zone: int = 0
	var dirs: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			if grid[y][x] != null:
				filled += 1
				continue
			var start := Vector2i(x, y)
			if visited.has(start):
				continue
			var q: Array[Vector2i] = [start]
			visited[start] = true
			var zone_sz: int = 0
			while q.size() > 0:
				var cur: Vector2i = q.pop_back()
				zone_sz += 1
				for d in dirs:
					var nxt: Vector2i = cur + d
					if _in_bounds(nxt.x, nxt.y) and grid[nxt.y][nxt.x] == null and not visited.has(nxt):
						visited[nxt] = true
						q.append(nxt)
			if zone_sz > max_zone:
				max_zone = zone_sz
	var fill_pct: int = int(round(float(filled) * 100.0 / float(GRID_SIZE * GRID_SIZE)))
	return { "fill_pct": fill_pct, "max_zone": max_zone }

func _on_ad_playback_state_changed(is_playing: bool) -> void:
	if sfx != null:
		sfx.set_ad_ducking(is_playing)

func _on_ad_unavailable(_placement: String) -> void:
	_show_shop_toast("AD LOADING — TRY AGAIN SOON")
	if sfx != null:
		sfx.invalid()

func _on_rewarded_completed(placement: String) -> void:
	if analytics != null:
		analytics.track("ad_watched", { "placement": placement, "stage": stage })
	match placement:
		"revive":
			_perform_revive()
		"undo_move":
			_perform_undo()
		"double_stage_coins":
			if not last_stage_coins_doubled and last_stage_coins > 0:
				last_stage_coins_doubled = true
				coins += last_stage_coins
				sfx.coin()
				_spawn_float_text(Vector2(VIEW_W * 0.5, 460), "+%d BONUS COINS!" % last_stage_coins, Color("FFD86B"), 24)
				_save_profile_only()
		"refill_smash":
			_grant_stock("smash",1)
			state = return_state
			sfx.coin()
			_spawn_float_text(BTN_SMASH_RECT.get_center() + Vector2(0, -18), "+1 SMASH!", Color("FFD86B"), 20)
			_save_profile_only()
		"refill_bomb":
			_grant_stock("bomb",1)
			state = return_state
			sfx.coin()
			_spawn_float_text(BTN_BOMB_RECT.get_center() + Vector2(0, -18), "+1 BOMB!", Color("FF9C70"), 20)
			_save_profile_only()
		"refill_shuffle":
			_grant_stock("shuffle",1)
			state = return_state
			sfx.coin()
			_spawn_float_text(BTN_SHUFFLE_RECT.get_center() + Vector2(0, -18), "+1 SHUFFLE!", Color("7CF5FF"), 20)
			_save_profile_only()

func _on_purchase_completed(product_id: String) -> void:
	if analytics != null:
		analytics.track("iap_bought", { "product_id": product_id })
	match product_id:
		"remove_ads":
			_show_shop_toast("ADS REMOVED FOREVER!")
		"starter_pack":
			_grant_stock("smash",3)
			_grant_stock("bomb",3)
			_grant_stock("shuffle",3)
			coins += 500
			if not unlocked_themes.has("sunset"):
				unlocked_themes.append("sunset")
			_apply_theme("sunset")
			_show_shop_toast("STARTER PACK UNLOCKED!")
		"coins_small":
			coins += 600
			_show_shop_toast("+600 COINS ADDED!")
		"coins_mega":
			coins += 2500
			_show_shop_toast("+2,500 COINS ADDED!")
	sfx.stage_clear()
	_save_profile_only()

func _on_restore_completed(restored_ids: Array) -> void:
	if restored_ids.has("starter_pack") and not unlocked_themes.has("sunset"):
		unlocked_themes.append("sunset")
	if restored_ids.is_empty():
		_show_shop_toast("NO PREVIOUS PURCHASES FOUND")
	else:
		_show_shop_toast("PURCHASES RESTORED!")
		sfx.coin()
	_save_profile_only()

func _powerup_count(kind: String) -> int:
	match kind:
		"smash": return smash_count
		"bomb": return bomb_count
		"shuffle": return shuffle_count
	return 0

# Apply out-of-turn grants to the pending snapshot too, so an undo
# refunds a used tool without taking back a later purchase or ad refill.
func _grant_stock(kind: String, amount: int) -> void:
	var key := kind+"_count"
	var added := mini(amount,MAX_SMASH-_powerup_count(kind))
	set(key,_powerup_count(kind)+added)
	if undo_snapshot.has(key):
		undo_snapshot[key] = mini(MAX_SMASH,int(undo_snapshot[key])+added)

func _buy_toolkit() -> void:
	if maxi(smash_count,maxi(bomb_count,shuffle_count)) >= MAX_SMASH:
		_show_shop_toast("One of your tools is full")
		return
	if coins < REFILL_PACK3_COST:
		_show_shop_toast("Need %d more coins"%(REFILL_PACK3_COST-coins))
		return
	coins -= REFILL_PACK3_COST
	for kind in ["smash","bomb","shuffle"]:
		_grant_stock(kind,1)
	_track7("booster_purchase",{"kind":"mixed","quantity":3,"cost":REFILL_PACK3_COST})
	_save_profile_only()
	_show_shop_toast("+1 Smash, Bomb and Shuffle")
	sfx.coin()

func _buy_powerup_with_coins(kind: String, qty: int, cost: int, from_shop: bool = false) -> bool:
	if kind not in ["smash","bomb","shuffle"]:
		return false
	var cur: int = _powerup_count(kind)
	if qty <= 0 or cost < 0 or cur + qty > MAX_SMASH:
		sfx.invalid()
		_show_shop_toast("ROOM FOR %d MORE" % (MAX_SMASH-cur))
		return false
	if coins < cost:
		sfx.invalid()
		if from_shop:
			_show_shop_toast("NEED %d MORE COINS!" % (cost - coins))
		else:
			return_state = State.PLAYING
			shop_tab = 1
			state = State.SHOP
			_show_shop_toast("NEED %d COINS — GET COIN PACKS!" % cost)
		return false
	coins -= cost
	_track7("booster_purchase",{"kind":kind,"quantity":qty,"cost":cost})
	_grant_stock(kind,qty)
	sfx.coin()
	_show_shop_toast("+%d %s ADDED! (NOW %d)" % [qty, kind.to_upper(), _powerup_count(kind)])
	# Save profile ONLY — never overwrite or wipe saved classic [run]!
	_save_profile_only()
	return true

func _trigger_tip(tip_id: String, msg: String) -> void:
	if seen_tips.has(tip_id):
		return
	seen_tips[tip_id] = true
	tip_text = msg
	tip_timer = 4.6

func _share_result(is_daily_win: bool = false) -> void:
	sfx.coin()
	growth.share(self,is_daily_mode or is_daily_win)

func _show_shop_toast(msg: String) -> void:
	shop_toast = msg
	shop_toast_timer = 2.2

func _has_any_powerup() -> bool:
	return _lesson_bomb() or smash_count > 0 or bomb_count > 0 or (shuffle_count > 0 and _can_piece_fit_anywhere(grid, [Vector2i.ZERO]))

func _add_score(amount: int, pos: Vector2) -> void:
	score += amount
	score_pop = 1.0
	if amount >= 30:
		_spawn_float_text(pos, "+%d" % amount, Color(1, 1, 1, 0.95), 18 if amount < 150 else 23)
	if not replaying and score > best_score:
		best_score = score
		new_best_flag = true

func _has_any_playable_move() -> bool:
	for i in range(3):
		if tray[i] != null and tray[i]["can_fit"]:
			return true
	return false

func _check_game_over() -> void:
	if state != State.PLAYING:
		return
	if not is_daily_mode and not endless and stage_stats.get("limit",0)>0 and _left()==0:
		if replaying:
			_end_replay(false)
			return
		if not stage_stats.get("failed",false):
			_track7("stage_out_of_moves",{"attempt":stage_stats.attempt,"progress":stage_goal_prog,"target":stage_goal_target,"missing_fusions":_boss_left()})
		stage_stats.failed = true
		panel7 = "retry"
		power_mode = PowerMode.NONE
		dragging_slot = -1
		return
	if _has_any_playable_move():
		return
	if _can_hold():
		_spawn_float_text(Vector2(VIEW_W * 0.5, BOARD_POS.y + BOARD_W * 0.5), "TRY HOLD TO KEEP PLAYING", Color("7CF5FF"), 20)
		return
	if _has_any_powerup():
		_track7("booster_rescue",{"coins":coins,"bombs":bomb_count,"smashes":smash_count,"shuffles":shuffle_count})
		_spawn_float_text(Vector2(VIEW_W * 0.5, BOARD_POS.y + BOARD_W * 0.5), "USE A POWER-UP TO SAVE!", Color("FFD86B"), 22)
		return
	if replaying:
		_end_replay(false)
		return
	state = State.GAME_OVER
	dragging_slot = -1
	power_mode = PowerMode.NONE
	var metrics: Dictionary = _compute_board_metrics()
	if analytics != null:
		analytics.track("game_over", { "stage": stage, "score": score, "daily": 1 if is_daily_mode else 0 })
		analytics.track("run_end", {
			"mode": "daily" if is_daily_mode else ("endless" if endless else "classic"),
			"stage": stage,
			"score": score,
			"turns": run_turns,
			"novas": total_novas,
			"fill_pct": int(metrics["fill_pct"]),
			"max_zone": int(metrics["max_zone"]),
			"revive_offered": 1 if not revived_this_run else 0,
		})
	if not revived_this_run and monet != null:
		monet.track_rv_offer("revive")
	if can_undo() and monet != null:
		monet.track_rv_offer("undo_move")
	sfx.game_over()
	if is_daily_mode:
		# Losing a Daily clears ONLY [daily_run] — saved classic [run] stays 100% intact!
		_clear_daily_run()
	else:
		_clear_classic_run()
	monet.maybe_show_interstitial()

func _spawn_burst(pos: Vector2, col: Color, count: int) -> void:
	for i in range(motion.count(count,particles.size())):
		var ang: float = motion.rng.randf() * TAU
		var spd: float = motion.rng.randf_range(100.0, 330.0)
		var spark := motion.acquire()
		spark.pos = pos
		spark.vel = Vector2(cos(ang), sin(ang)) * spd
		spark.size = motion.rng.randf_range(4.0, 9.5)
		spark.col = col.lightened(motion.rng.randf_range(0.0, 0.38))
		spark.life = motion.rng.randf_range(0.36, 0.68)
		spark.rot = motion.rng.randf_range(0.0, TAU)
		spark.vrot = motion.rng.randf_range(-10.0, 10.0)
		spark.kind = "shard" if (i % 2 == 0) else "dot"
		particles.append(spark)

func _spawn_ice_shatter(pos: Vector2) -> void:
	for i in range(motion.count(14,particles.size())):
		var ang: float = motion.rng.randf() * TAU
		var spd: float = motion.rng.randf_range(85.0, 290.0)
		var spark := motion.acquire()
		spark.pos = pos + Vector2(motion.rng.randf_range(-14, 14), motion.rng.randf_range(-14, 14))
		spark.vel = Vector2(cos(ang), sin(ang)) * spd + Vector2(0, -55)
		spark.size = motion.rng.randf_range(5.5, 11.0)
		spark.col = Color("D8FAFF") if (i % 2 == 0) else Color("7AE6FF")
		spark.life = motion.rng.randf_range(0.42, 0.76)
		spark.rot = motion.rng.randf_range(0.0, TAU)
		spark.vrot = motion.rng.randf_range(-14.0, 14.0)
		spark.kind = "ice_shard"
		particles.append(spark)

func _spawn_shockwave(pos: Vector2, col: Color, max_r: float, dur: float) -> void:
	if reduced_motion or shockwaves.size() >= [6,16,32][motion.quality]:
		return
	shockwaves.append({ "pos": pos, "col": col, "r": 10.0, "max_r": max_r, "t": 0.0, "dur": dur })

func _spawn_vfx_burst(pos: Vector2, tex_name: String, max_size: float, dur: float, tint: Color = Color.WHITE, rot_spd: float = 0.0, delay: float = 0.0, start_scale: float = 0.22, end_scale: float = 1.25) -> void:
	if reduced_motion or vfx_bursts.size() >= [8,20,40][motion.quality]:
		return
	vfx_bursts.append({
		"pos": pos,
		"tex": tex_name,
		"size": max_size,
		"t": -delay,
		"dur": dur,
		"tint": tint,
		"rot": motion.rng.randf() * TAU,
		"rot_spd": rot_spd,
		"s0": start_scale,
		"s1": end_scale,
	})

func _spawn_lightning_arc(from_pos: Vector2, to_pos: Vector2, col: Color, dur: float = 0.42, width: float = 5.5) -> void:
	if reduced_motion or lightning_arcs.size() >= [4,8,16][motion.quality]:
		return
	lightning_arcs.append({
		"a": from_pos,
		"b": to_pos,
		"col": col,
		"t": 0.0,
		"dur": dur,
		"w": width,
		"seed": motion.rng.randi(),
	})

func _spawn_refract_wave(pos: Vector2, max_r: float, dur: float, strength: float = 0.75, chroma: float = 0.5) -> void:
	if reduced_motion or refract_waves.size() >= [0,1,3][motion.quality]:
		return
	refract_waves.append({
		"pos": pos,
		"max_r": max_r,
		"t": 0.0,
		"dur": dur,
		"strength": strength,
		"chroma": chroma,
	})

func _spawn_bomb_blast(center: Vector2, is_zap: bool = false, delay: float = 0.0) -> void:
	if reduced_motion:
		return
	# Multi-layered studio Bomb / T2 3x3 blast: fiery Nano Banana shockwave + hot flash + refractive lens + ember sparks!
	var main_tint: Color = Color(0.28, 0.78, 1.0, 1.0) if is_zap else Color(1.0, 0.96, 0.88, 1.0)
	_spawn_vfx_burst(center, "fx_bomb_blast", 232.0, 0.48, main_tint, 1.55, delay, 0.24, 1.28)
	_spawn_vfx_burst(center, "fx_bomb_blast", 136.0, 0.20, Color(1.0, 1.0, 0.92, 0.95), -3.2, delay, 0.35, 1.05)
	_spawn_shockwave(center, Color("FF8C3B") if not is_zap else Color("56DFFF"), 165.0, 0.44)
	_spawn_shockwave(center, Color("FFF2A6"), 112.0, 0.28)
	_spawn_refract_wave(center, 158.0 if is_zap else 188.0, 0.38 if is_zap else 0.44, 0.66 if is_zap else 0.82, 0.38)
	_trigger_board_ripple(center, 11.5)
	for i in range(motion.count(22,particles.size())):
		var ang: float = motion.rng.randf() * TAU
		var spd: float = motion.rng.randf_range(135.0, 410.0)
		var p_col: Color = Color("FFF4B8") if (i % 3 == 0) else (Color("FFAA3B") if (i % 3 == 1) else Color("FF5436"))
		var spark := motion.acquire()
		spark.pos = center + Vector2(cos(ang), sin(ang)) * motion.rng.randf_range(4.0, 18.0)
		spark.vel = Vector2(cos(ang), sin(ang)) * spd
		spark.size = motion.rng.randf_range(4.2, 10.5)
		spark.col = p_col
		spark.life = motion.rng.randf_range(0.32, 0.62)
		spark.rot = motion.rng.randf_range(0.0, TAU)
		spark.vrot = motion.rng.randf_range(-14.0, 14.0)
		spark.kind = "sparkle" if (i % 4 == 0) else ("shard" if (i % 2 == 0) else "dot")
		particles.append(spark)

func _spawn_nova_burst(origin_pos: Vector2, target_positions: Array, col_idx: int, delay: float = 0.0) -> void:
	if reduced_motion:
		return
	# Cinematic Color Nova Fuse: prismatic supernova + counter-rotating prism star + forked plasma lightning + target flares!
	var base_col: Color = _theme_color(col_idx)
	var bright_col: Color = base_col.lightened(0.35)
	_spawn_vfx_burst(origin_pos, "fx_nova_burst", 350.0, 0.72, Color.WHITE, 1.10, delay, 0.18, 1.42)
	_spawn_vfx_burst(origin_pos, "fx_nova_burst", 215.0, 0.46, Color(bright_col.r, bright_col.g, bright_col.b, 0.92), -2.25, delay, 0.28, 1.18)
	_spawn_shockwave(origin_pos, Color.WHITE, 310.0, 0.56)
	_spawn_shockwave(origin_pos, bright_col, 245.0, 0.46)
	_spawn_shockwave(origin_pos, Color("A8F5FF"), 172.0, 0.34)
	_spawn_refract_wave(origin_pos, 265.0, 0.60, 0.92, 0.90)
	_trigger_board_ripple(origin_pos, 14.0)

	var arc_limit: int = mini(target_positions.size(), [4,8,16][motion.quality])
	for idx in range(arc_limit):
		var tp: Vector2 = target_positions[idx]
		if origin_pos.distance_to(tp) > 10.0:
			_spawn_lightning_arc(origin_pos, tp, bright_col, 0.42, 5.8)
			if idx < 14:
				var stagger: float = 0.03 + float(idx % 5) * 0.022
				_spawn_vfx_burst(tp, "fx_nova_burst", 96.0, 0.36, bright_col, 2.4, delay + stagger, 0.25, 1.15)
				_spawn_shockwave(tp, Color.WHITE, 52.0, 0.30)

	for i in range(motion.count(28,particles.size())):
		var ang: float = motion.rng.randf() * TAU
		var spd: float = motion.rng.randf_range(90.0, 370.0)
		var sp_col: Color = Color.WHITE if (i % 3 == 0) else (bright_col if (i % 3 == 1) else Color("A8F7FF"))
		var spark := motion.acquire()
		spark.pos = origin_pos + Vector2(cos(ang), sin(ang)) * motion.rng.randf_range(6.0, 24.0)
		spark.vel = Vector2(cos(ang), sin(ang)) * spd
		spark.size = motion.rng.randf_range(5.5, 11.5)
		spark.col = sp_col
		spark.life = motion.rng.randf_range(0.45, 0.85)
		spark.rot = motion.rng.randf_range(0.0, TAU)
		spark.vrot = motion.rng.randf_range(-10.0, 10.0)
		spark.kind = "sparkle" if (i % 2 == 0) else "shard"
		particles.append(spark)

func _spawn_line_beam(a: Vector2, b: Vector2, col: Color, width: float) -> void:
	if reduced_motion or beams.size() >= 12:
		return
	beams.append({ "a": a, "b": b, "col": col, "w": width, "t": 0.0, "dur": 0.28 })

func _spawn_float_text(pos: Vector2, text: String, col: Color, size: int) -> void:
	# Keep callouts inside the board width and separate simultaneous awards.
	while size > 13 and font_bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x > VIEW_W-52:
		size -= 1
	var half := font_bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*0.5+20
	pos.x = clampf(pos.x,half,VIEW_W-half)
	for attempt in 5:
		var clash := false
		for label in float_texts:
			if label.t < 0.45 and absf(label.pos.x-pos.x) < half+label.half and absf(label.pos.y-pos.y) < size+5:
				clash = true
				break
		if not clash:
			break
		pos.y += size+7
	float_texts.append({ "half":half,"pos": pos, "text": text, "col": col, "size": size, "t": 0.0, "dur": 0.92 })

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_handle_go_back_request()
		return
	if monet.is_ad_showing():
		return
	if event is InputEventScreenTouch:
		if event.pressed and active_touch < 0:
			active_touch = event.index
			_on_press(_to_game_pos(event.position))
		elif not event.pressed and active_touch == event.index:
			active_touch = -1
			if event.canceled:
				_cancel_pointer()
			else:
				_on_release(_to_game_pos(event.position))
	elif event is InputEventScreenDrag and event.index == active_touch:
		_on_move(_to_game_pos(event.position))
	elif event is InputEventMouse and event.device != InputEvent.DEVICE_ID_EMULATION and active_touch < 0:
		var pos := _to_game_pos(event.position)
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_on_press(pos)
			else:
				_on_release(pos)
		elif event is InputEventMouseMotion:
			_on_move(pos)

func _cancel_pointer() -> void:
	active_touch = -1
	dragging_slot = -1
	hold_selecting = false
	drag_valid = false
	preview = {}
	if practice != null:
		practice.dragging = false

func _on_press(pos: Vector2) -> void:
	motion.tap = pos
	motion.press_time = 0.16
	queue_redraw()
	if splash_active:
		if splash_t >= 0.35:
			splash_t = maxf(splash_t, SPLASH_DUR - 0.32)
		return

	if _lab_press(pos):
		return
	if state in [State.STAGE_CLEAR,State.GAME_OVER] and motion.finish_time > 0:
		motion.finish_time = 0
		motion.enter = 0.2
		return
	if state == State.PROGRESS:
		progress_ui.press(self, pos)
		return
	if (state == State.TITLE and ProgressUI.HOME.has_point(pos)) or (state in [State.STAGE_CLEAR,State.GAME_OVER] and ProgressUI.RESULT.has_point(pos)):
		progress_ui.open(self)
		return
	if state == State.EXIT_CONFIRM:
		if BTN_EXIT_STAY_RECT.has_point(pos):
			state = return_state
			sfx.button()
		elif BTN_EXIT_QUIT_RECT.has_point(pos):
			_quit_app()
		return

	if state == State.CONFIRM_RESET:
		if BTN_RESET_CANCEL_RECT.has_point(pos):
			pending_reset_kind = ""
			state = return_state
			sfx.button()
		elif BTN_RESET_CONFIRM_RECT.has_point(pos):
			var kind: String = pending_reset_kind
			pending_reset_kind = ""
			if kind == "restart_daily":
				_start_daily_challenge(true)
			else:
				_start_new_game(endless)
				_brief()
		return

	if state == State.PRACTICE:
		practice.press(self, pos)
		return
	if state == State.HOW_TO_PLAY:
		if REPLAY.has_point(pos):
			_begin_practice(false)
			return
		if HELP_TOGGLE.has_point(pos):
			advanced_help = not advanced_help
			sfx.button()
			return
		if BTN_HOWTO_CLOSE_RECT.has_point(pos):
			state = return_state
			sfx.button()
		return

	if state == State.TITLE:
		if HOME_SETTINGS.has_point(pos):
			state = State.SETTINGS
			return
		if HOME_REWARD.has_point(pos) and not pending_login_reward.is_empty():
			_claim_daily_login_bonus()
			return
		if BTN_TITLE_EXIT_RECT.has_point(pos):
			_request_exit_confirm()
			return
		if BTN_TITLE_HELP_RECT.has_point(pos):
			return_state = State.TITLE
			advanced_help = false
			state = State.HOW_TO_PLAY
			sfx.button()
			return
		if BTN_PLAY_RECT.has_point(pos):
			if has_saved_run and _resume_saved_run():
				_brief()
				return
			if not tutorial_done:
				return_state = State.TITLE
				_begin_practice(true)
				return
			_start_new_game()
			_brief()
		elif BTN_DAILY_RECT.has_point(pos):
			_start_daily_challenge(false)
		elif has_saved_run and BTN_NEW_FROM_TITLE_RECT.has_point(pos):
			pending_reset_kind = "new_classic"
			return_state = State.TITLE
			state = State.CONFIRM_RESET
			sfx.button()
		elif (has_saved_run and BTN_SHOP_FROM_TITLE_RECT.has_point(pos)) or (not has_saved_run and BTN_SHOP_WIDE_TITLE_RECT.has_point(pos)):
			return_state = State.TITLE
			state = State.SHOP
			sfx.button()
		return

	if state == State.STAGE_CLEAR:
		if not last_stage_coins_doubled and last_stage_coins > 0 and BTN_DOUBLE_COINS_RECT.has_point(pos):
			monet.show_rewarded("double_stage_coins", "2x STAGE COINS REWARD")
			return
		if BTN_SHARE_CLEAR_RECT.has_point(pos):
			_share_result(is_daily_mode)
			return
		if BTN_NEXT_STAGE_RECT.has_point(pos):
			if is_daily_mode:
				_return_to_title(false)
			else:
				state = State.PLAYING
				stage_intro_timer = 1.8
				sfx.pickup()
				_ensure_stage_targets_exist()
				_update_tray_fit()
				_ensure_playable_deal()
				_check_game_over()
				_brief()
		return

	if state == State.GAME_OVER:
		if not revived_this_run and BTN_REVIVE_RECT.has_point(pos):
			monet.show_rewarded("revive", "SECOND CHANCE REVIVE")
			return
		if can_undo() and BTN_GAMEOVER_UNDO_RECT.has_point(pos):
			monet.show_rewarded("undo_move", "UNDO LAST MOVE")
			return
		if BTN_RETRY_RECT.has_point(pos):
			analytics.track("play_again",{"daily":is_daily_mode})
			if is_daily_mode:
				_start_daily_challenge(true)
			else:
				_start_new_game(endless)
				_brief()
			return
		if BTN_GAMEOVER_MENU_RECT.has_point(pos):
			_return_to_title(false)
			return
		if BTN_SHARE_GAMEOVER_RECT.has_point(pos):
			_share_result(false)
			return
		return

	if state == State.PAUSED or state == State.SETTINGS:
		if BTN_RESUME_RECT.has_point(pos):
			state = State.TITLE if state == State.SETTINGS else State.PLAYING
			sfx.button()
		elif BTN_SFX_TOGGLE_RECT.has_point(pos):
			sfx.muted = not sfx.muted
			_save_profile_only()
			if not sfx.muted:
				sfx.button()
		elif BTN_MUSIC_TOGGLE_RECT.has_point(pos):
			sfx.set_music_enabled(not sfx.music_enabled)
			_save_profile_only()
			sfx.button()
		elif BTN_HAP_TOGGLE_RECT.has_point(pos):
			sfx.haptics_enabled = not sfx.haptics_enabled
			_save_profile_only()
			sfx.button()
		elif BTN_CB_TOGGLE_RECT.has_point(pos):
			_toggle_colorblind_mode()
		elif state == State.SETTINGS and motion.SETTING.has_point(pos):
			motion.configure((motion.mode+1)%4,reduced_motion)
			_save_profile_only()
			sfx.button()
		elif REDUCE_MOTION.has_point(pos):
			reduced_motion = not reduced_motion
			motion.configure(motion.mode,reduced_motion)
			_save_profile_only()
		elif BTN_PAUSE_SHOP_RECT.has_point(pos):
			return_state = state
			state = State.SHOP
			sfx.button()
		elif BTN_PAUSE_HOWTO_RECT.has_point(pos):
			return_state = state
			advanced_help = false
			state = State.HOW_TO_PLAY
			sfx.button()
		elif state == State.PAUSED and BTN_PAUSE_RESTART_RECT.has_point(pos):
			pending_reset_kind = "restart_daily" if is_daily_mode else "restart_classic"
			return_state = State.PAUSED
			state = State.CONFIRM_RESET
			sfx.button()
		elif state == State.PAUSED and BTN_PAUSE_MENU_RECT.has_point(pos):
			_return_to_title(true)
		elif state == State.PAUSED and BTN_PAUSE_EXIT_RECT.has_point(pos):
			_request_exit_confirm()
		elif BTN_PRIVACY_RECT.has_point(pos):
			if monet.can_show_privacy_options() and pos.x < BTN_PRIVACY_RECT.get_center().x:
				monet.show_privacy_options()
			else:
				OS.shell_open(Monetization.PRIVACY_POLICY_URL)
			sfx.button()
		return

	if state == State.REFILL:
		if BTN_REFILL_AD_RECT.has_point(pos):
			if _powerup_count(refill_target) >= MAX_SMASH:
				_show_shop_toast("Tool already full")
				return
			monet.show_rewarded("refill_" + refill_target, "FREE +1 " + refill_target.to_upper())
		elif BTN_REFILL_COIN_RECT.has_point(pos):
			_buy_powerup_with_coins(refill_target, 1, REFILL_COIN_COST, false)
		elif BTN_REFILL_PACK3_RECT.has_point(pos):
			_buy_powerup_with_coins(refill_target, 3, REFILL_PACK3_COST, false)
		elif BTN_REFILL_SHOP_RECT.has_point(pos):
			return_state = State.PLAYING
			shop_tab = 1
			state = State.SHOP
			sfx.button()
		elif BTN_REFILL_CLOSE_RECT.has_point(pos):
			state = return_state
			sfx.button()
		return

	if state == State.IAP_CONFIRM:
		if BTN_IAP_CONFIRM_RECT.has_point(pos):
			var pid: String = str(pending_iap_product.get("id", ""))
			pending_iap_product = {}
			state = State.SHOP
			if pid != "":
				monet.purchase_product(pid)
		elif BTN_IAP_CANCEL_RECT.has_point(pos):
			pending_iap_product = {}
			state = State.SHOP
			sfx.button()
		return

	if state == State.SHOP:
		_on_shop_press(pos)
		return

	if _slot_rect(3).has_point(pos):
		if dragging_slot == -1 and _can_hold():
			hold_selecting = not hold_selecting
			stage_intro_timer = 0.0
			power_mode = PowerMode.NONE
			sfx.button()
		return
	if hold_selecting:
		hold_selecting = false
		for slot in range(3):
			if _slot_rect(slot).has_point(pos):
				_hold(slot)
				return

	# Playing HUD buttons
	if BTN_SHOP_RECT.has_point(pos + Vector2(0, _hud_lift())):
		return_state = State.PLAYING
		power_mode = PowerMode.NONE
		dragging_slot = -1
		state = State.SHOP
		sfx.button()
		return

	if BTN_PAUSE_RECT.has_point(pos + Vector2(0, _hud_lift())):
		power_mode = PowerMode.NONE
		dragging_slot = -1
		state = State.PAUSED
		sfx.button()
		return

	if BTN_SMASH_RECT.has_point(pos):
		if smash_count > 0:
			power_mode = PowerMode.NONE if power_mode == PowerMode.SMASH else PowerMode.SMASH
			dragging_slot = -1
			sfx.pickup()
		else:
			_open_refill_modal("smash")
		return

	if BTN_BOMB_RECT.has_point(pos):
		if bomb_count > 0 or _lesson_bomb():
			power_mode = PowerMode.NONE if power_mode == PowerMode.BOMB else PowerMode.BOMB
			dragging_slot = -1
			sfx.pickup()
		else:
			_open_refill_modal("bomb")
		return

	if BTN_SHUFFLE_RECT.has_point(pos):
		_cancel_pointer()
		_open_shuffle()
		return

	if can_undo() and BTN_UNDO_RECT.has_point(pos):
		power_mode = PowerMode.NONE
		dragging_slot = -1
		if monet != null:
			monet.track_rv_offer("undo_move")
		monet.show_rewarded("undo_move", "UNDO LAST MOVE")
		return

	if power_mode != PowerMode.NONE:
		power_mode = PowerMode.NONE
		return

	for i in range(3):
		if tray[i] != null and _slot_rect(i).has_point(pos):
			motion.lift = 0.0
			motion.tilt = 0.0
			dragging_slot = i
			drag_valid = false
			preview = {}
			_drag_start_pos = pos
			snap_back = {}
			stage_intro_timer = 0.0
			_update_drag(pos)
			sfx.pickup()
			return

func _on_shop_press(pos: Vector2) -> void:
	if BTN_SHOP_CLOSE_RECT.has_point(pos):
		state = return_state
		sfx.button()
		return
	if BTN_SHOP_TAB_ITEMS.has_point(pos):
		if shop_tab != 0:
			shop_tab = 0
			sfx.button()
		return
	if BTN_SHOP_TAB_PACKS.has_point(pos):
		if shop_tab != 1:
			shop_tab = 1
			sfx.button()
		return

	if shop_tab == 0:
		# Power-Up cards: +1 (45C) and +3 (120C) repeatable purchase buttons!
		var p_kinds: Array[String] = ["smash", "bomb", "shuffle"]
		for i in range(3):
			var r1: Rect2 = _shop_powerup_btn1_rect(i)
			var r3: Rect2 = _shop_powerup_btn3_rect(i)
			if r1.has_point(pos):
				_buy_powerup_with_coins(p_kinds[i], 1, REFILL_COIN_COST, true)
				return
			if r3.has_point(pos):
				_buy_powerup_with_coins(p_kinds[i], 3, REFILL_PACK3_COST, true)
				return
		# Board Themes (2x2 grid)
		for i in range(GameData.THEMES.size()):
			var tr: Rect2 = _shop_theme_rect(i)
			if tr.has_point(pos):
				var t: Dictionary = GameData.THEMES[i]
				var tid: String = t["id"]
				if unlocked_themes.has(tid):
					_apply_theme(tid)
					sfx.button()
					_show_shop_toast("EQUIPPED: " + t["name"].to_upper())
					_save_profile_only()
				else:
					shop_world = tid
					_track7("world_preview",{"world":tid})
					panel7 = "world"
				return
		if BTN_TOOLKIT.has_point(pos):
			_buy_toolkit()
			return
		if BTN_SHOP_GOTO_PACKS.has_point(pos):
			shop_tab = 1
			sfx.button()
			return
	else:
		if BTN_RESTORE_RECT.has_point(pos):
			monet.restore_purchases()
			sfx.button()
			return
		# IAP Store packs (4 rows)
		for i in range(Monetization.PRODUCTS.size()):
			var pr: Rect2 = _shop_product_rect(i)
			if pr.has_point(pos):
				var prod: Dictionary = Monetization.PRODUCTS[i]
				var is_owned: bool = (prod["id"] == "remove_ads" and monet.remove_ads) or (prod["id"] == "starter_pack" and monet.starter_pack_owned)
				if is_owned:
					sfx.invalid()
					return
				if monet.is_mock_mode:
					pending_iap_product = prod
					state = State.IAP_CONFIRM
					sfx.button()
				else:
					monet.purchase_product(prod["id"])
				return

func _shop_powerup_card_rect(i: int) -> Rect2:
	return Rect2(54.0 + i * 147.0, 236.0, 138.0, 244.0)

func _shop_powerup_btn1_rect(i: int) -> Rect2:
	var cr: Rect2 = _shop_powerup_card_rect(i)
	return Rect2(cr.position.x + 10.0, cr.position.y + 124.0, cr.size.x - 20.0, 50.0)

func _shop_powerup_btn3_rect(i: int) -> Rect2:
	var cr: Rect2 = _shop_powerup_card_rect(i)
	return Rect2(cr.position.x + 10.0, cr.position.y + 182.0, cr.size.x - 20.0, 50.0)

func _shop_theme_rect(i: int) -> Rect2:
	var col_i: int = i % 2
	var row_i: int = int(i / 2)
	return Rect2(54.0 + col_i * 222.0, 528.0 + row_i * 94.0, 210.0, 82.0)

func _shop_product_rect(i: int) -> Rect2:
	return Rect2(54.0, 258.0 + i * 96.0, 432.0, 82.0)

func _on_move(pos: Vector2) -> void:
	if state == State.PRACTICE and practice.dragging:
		practice.pointer = pos
		return
	if state != State.PLAYING:
		return
	if power_mode != PowerMode.NONE:
		if impact_preview.is_empty():
			hover_hammer_cell = _screen_to_cell(pos)
		return
	if dragging_slot != -1:
		_update_drag(pos)

func _on_release(pos: Vector2) -> void:
	if state == State.PRACTICE and practice.dragging:
		practice.drop(self, pos)
		return
	if state != State.PLAYING or dragging_slot == -1:
		return
	_update_drag(pos)
	var slot: int = dragging_slot
	dragging_slot = -1
	if _slot_rect(3).has_point(pos) and _hold(slot):
		return
	if drag_valid:
		_commit_move(slot, drag_anchor)
	else:
		# Smooth snap-back spring animation to tray slot!
		snap_back = {
			"slot": slot,
			"from": drag_pos,
			"to": _slot_rect(slot).get_center(),
			"t": 0.0,
			"dur": 0.16,
		}
		var dropped_over_board: bool = BOARD_FRAME_RECT.has_point(drag_pos)
		if dropped_over_board:
			sfx.invalid()
			if not reduced_motion:
				_spawn_shockwave(drag_pos, Color("FF647F"), 65, 0.19)
		if analytics != null and (dropped_over_board or pos.distance_to(_drag_start_pos) >= 28.0):
			var piece_sz: int = tray[slot]["cells"].size() if tray[slot] != null else 0
			var metrics: Dictionary = _compute_board_metrics()
			analytics.track("piece_drag_cancel", {
				"piece_size": piece_sz,
				"board_fill_pct": int(metrics["fill_pct"]),
				"is_ftue": 1 if first_move_guide else 0,
			})
	drag_valid = false
	preview = {}

func _screen_to_cell(pos: Vector2) -> Vector2i:
	var local: Vector2 = pos - BOARD_POS
	return Vector2i(int(floor(local.x / STEP)), int(floor(local.y / STEP)))

func compute_drag_lift(piece_rows: int, is_touch: bool) -> float:
	if not is_touch:
		return 0.0
	# Scale lift with piece height so tall pieces (3x3, 1x5) sit cleanly above your finger!
	return -(54.0 + float(maxi(1, piece_rows)) * 26.0)

func find_best_snap_anchor(g: Array, cells: Array, fx: float, fy: float) -> Dictionary:
	var rx: int = int(round(fx))
	var ry: int = int(round(fy))
	if _can_place(g, cells, rx, ry):
		return { "valid": true, "anchor": Vector2i(rx, ry) }
	var best_dist: float = SNAP_MAX_DIST_CELLS + 0.001
	var best_anchor := Vector2i(rx, ry)
	var found: bool = false
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if dx == 0 and dy == 0:
				continue
			var cx: int = rx + dx
			var cy: int = ry + dy
			var dist: float = Vector2(float(cx) - fx, float(cy) - fy).length()
			if dist <= SNAP_MAX_DIST_CELLS and dist < best_dist and _can_place(g, cells, cx, cy):
				best_dist = dist
				best_anchor = Vector2i(cx, cy)
				found = true
	return { "valid": found, "anchor": best_anchor }

func _update_drag(pointer_pos: Vector2) -> void:
	var piece: Dictionary = tray[dragging_slot]
	var bounds: Vector2i = piece["bounds"]
	var lift: float = compute_drag_lift(bounds.y, DisplayServer.is_touchscreen_available())
	if motion.lift > 0 and not reduced_motion:
		motion.tilt = clampf((pointer_pos.x-drag_pos.x)*0.003,-0.09,0.09)
	drag_pos = pointer_pos + Vector2(0.0, lift)
	var piece_px: Vector2 = Vector2(bounds.x * CELL_SIZE + (bounds.x - 1) * CELL_GAP, bounds.y * CELL_SIZE + (bounds.y - 1) * CELL_GAP)
	var top_left: Vector2 = drag_pos - piece_px * 0.5
	var fx: float = (top_left.x - BOARD_POS.x) / STEP
	var fy: float = (top_left.y - BOARD_POS.y) / STEP
	var snap: Dictionary = find_best_snap_anchor(grid, piece["cells"], fx, fy)
	if drag_valid and snap.valid and drag_anchor == snap.anchor and not preview.is_empty() and not _slot_rect(3).has_point(pointer_pos):
		return
	drag_anchor = snap["anchor"]
	drag_valid = bool(snap["valid"]) and not _slot_rect(3).has_point(pointer_pos)
	if drag_valid:
		var placed: Array[Vector2i] = []
		for c in piece["cells"]:
			placed.append(Vector2i(drag_anchor.x + c.x, drag_anchor.y + c.y))
		preview = _evaluate_move(placed, piece["color"], false)
	else:
		preview = {}

func _process(delta: float) -> void:
	growth.poll(self,delta)
	menu_delta += delta
	if not motion.advance(self, delta):
		return
	delta = menu_delta
	menu_delta = 0.0
	progress_clock -= delta
	if progress_clock <= 0 and state in [State.TITLE,State.PROGRESS,State.STAGE_CLEAR,State.GAME_OVER]:
		progress_clock = 1.0
		progress.refresh(GameData.get_today_key())
	_update_layout_offset()
	if not reduced_motion:
		time_elapsed += delta
	else:
		shake_mag = 0.0
		current_shake = Vector2.ZERO
		hitstop_timer = 0.0
		board_flash_alpha = 0.0
		score_pop = 0.0
		particles.clear()
		goal_orbs.clear()
		snap_back.clear()
		lightning_arcs.clear()
		shockwaves.clear()
		vfx_bursts.clear()
		refract_waves.clear()
		fever_embers.clear()
		fly_tiles.clear()
		beams.clear()
	if splash_active:
		splash_t += delta
		if not splash_chime_played and splash_t >= 0.30:
			splash_chime_played = true
			if sfx != null:
				sfx.studio_chime()
		if splash_t >= SPLASH_DUR:
			splash_active = false
	if shop_toast_timer > 0.0:
		shop_toast_timer = maxf(0.0, shop_toast_timer - delta)
	if state == State.PLAYING and stage_intro_timer <= 0 and tip_timer > 0.0 and dragging_slot < 0:
		tip_timer = maxf(0.0, tip_timer - delta)
	if sfx != null:
		sfx.set_music_mood(state == State.PLAYING, fever_active, is_daily_mode or is_challenge_stage)
	if hitstop_timer > 0.0:
		hitstop_timer = maxf(0.0, hitstop_timer - delta)
		queue_redraw()
		return

	display_score = lerpf(display_score, float(score), minf(1.0, delta * 12.0))
	if absf(display_score - float(score)) < 0.5:
		display_score = float(score)
	display_goal_prog = lerpf(display_goal_prog, float(stage_goal_prog), minf(1.0, delta * 10.0))
	score_pop = maxf(0.0, score_pop - delta * 4.5)
	goal_pulse = maxf(0.0, goal_pulse - delta * 2.8)
	stage_intro_timer = maxf(0.0, stage_intro_timer - delta)
	shake_mag = maxf(0.0, shake_mag - delta * 36.0)
	board_flash_alpha = maxf(0.0, board_flash_alpha - delta * 2.4)

	if not snap_back.is_empty():
		snap_back["t"] += delta
		if snap_back["t"] >= snap_back["dur"]:
			snap_back = {}

	var i_o: int = goal_orbs.size() - 1
	while i_o >= 0:
		var ob: Dictionary = goal_orbs[i_o]
		ob["t"] += delta
		if ob["t"] >= ob["dur"]:
			goal_pulse = 1.0
			goal_orbs.remove_at(i_o)
		i_o -= 1

	if not reduced_motion and fever_active and state == State.PLAYING and fever_embers.size() < [6,14,26][motion.quality] and motion.rng.randf() < delta * 18.0:
		fever_embers.append({
			"pos": Vector2(motion.rng.randf_range(BOARD_POS.x, BOARD_POS.x + BOARD_W), BOARD_POS.y + BOARD_W + 6.0),
			"spd": motion.rng.randf_range(45.0, 110.0),
			"r": motion.rng.randf_range(2.5, 5.5),
			"life": motion.rng.randf_range(1.2, 2.2),
			"col": Color("FFD86B") if motion.rng.randf() < 0.6 else Color("FF78A8"),
		})
	var i_e: int = fever_embers.size() - 1
	while i_e >= 0:
		var em: Dictionary = fever_embers[i_e]
		em["life"] -= delta
		em["pos"].y -= em["spd"] * delta
		em["pos"].x += sin(time_elapsed * 3.0 + float(i_e)) * 18.0 * delta
		if em["life"] <= 0.0:
			fever_embers.remove_at(i_e)
		i_e -= 1

	# Animate living theme backdrop particles (stars, sunset bokeh, Sakura petals, Cyber sparks)
	for ap in ambient_particles:
		if reduced_motion or motion.quality == 0:
			break
		if theme.id == "sakura":
			ap["x"] = fmod(float(ap["x"]) + delta * 18.0 + VIEW_W, VIEW_W)
			ap["y"] = fmod(float(ap["y"]) + delta * float(ap["spd"]) * 0.75 + VIEW_H, VIEW_H)
			ap["rot"] = float(ap["rot"]) + delta * 1.4
		elif theme.id == "sunset" or theme.id == "cyber":
			ap["y"] = fmod(float(ap["y"]) - delta * float(ap["spd"]) * 0.8 + VIEW_H, VIEW_H)
		else:
			ap["ph"] = float(ap["ph"]) + delta * 2.4

	# Tight, critically-damped elastic pop (snappy settle in ~0.18s — zero wide sideways wobble!)
	if state == State.PLAYING:
		var dt_c: float = minf(delta, 0.033)
		var damp: float = exp(-24.0 * dt_c)
		for y in range(GRID_SIZE):
			for x in range(GRID_SIZE):
				if grid[y][x] != null:
					var cell: Dictionary = grid[y][x]
					if cell.get("sx",1.0) == 1.0 and cell.get("sy",1.0) == 1.0 and cell.get("vx",0.0) == 0.0 and cell.get("vy",0.0) == 0.0 and cell.get("ox",0.0) == 0.0 and cell.get("oy",0.0) == 0.0 and cell.get("flash",0) <= 0:
						continue
					if reduced_motion:
						cell.sx = 1.0
						cell.sy = 1.0
						cell.vx = 0.0
						cell.vy = 0.0
						cell.ox = 0.0
						cell.oy = 0.0
						cell.flash = 0.0
						continue
					var sx: float = float(cell.get("sx", 1.0))
					var sy: float = float(cell.get("sy", 1.0))
					var vx: float = float(cell.get("vx", 0.0))
					var vy: float = float(cell.get("vy", 0.0))
					if absf(sx - 1.0) > 0.002 or absf(vx) > 0.01:
						vx = (vx + (1.0 - sx) * 220.0 * dt_c) * damp
						sx = clampf(sx + vx * dt_c, 0.85, 1.24)
						cell["sx"] = sx
						cell["vx"] = vx
					else:
						cell["sx"] = 1.0
						cell["vx"] = 0.0
					if absf(sy - 1.0) > 0.002 or absf(vy) > 0.01:
						vy = (vy + (1.0 - sy) * 220.0 * dt_c) * damp
						sy = clampf(sy + vy * dt_c, 0.85, 1.24)
						cell["sy"] = sy
						cell["vy"] = vy
					else:
						cell["sy"] = 1.0
						cell["vy"] = 0.0
					var ox: float = float(cell.get("ox", 0.0))
					var oy: float = float(cell.get("oy", 0.0))
					if absf(ox) > 0.05 or absf(oy) > 0.05:
						var k_o: float = minf(1.0, delta * 18.0)
						cell["ox"] = lerpf(ox, 0.0, k_o)
						cell["oy"] = lerpf(oy, 0.0, k_o)
					else:
						cell["ox"] = 0.0
						cell["oy"] = 0.0
					if float(cell.get("flash", 0.0)) > 0.0:
						cell["flash"] = maxf(0.0, float(cell["flash"]) - delta * 3.2)

		for i in range(3):
			if tray[i] != null:
				tray[i]["scale"] = lerpf(tray[i]["scale"], 1.0, minf(1.0, delta * 12.0))

	var i_p: int = particles.size() - 1
	while i_p >= 0:
		var p: Dictionary = particles[i_p]
		p["life"] -= delta
		if p["life"] <= 0.0:
			motion.recycle(p)
			particles[i_p] = particles.back()
			particles.pop_back()
		else:
			var kind_p: String = str(p.get("kind", "dot"))
			p["vel"].y += (160.0 if kind_p == "sparkle" else 460.0) * delta
			p["vel"] *= (1.0 - minf(0.8, delta * (3.2 if kind_p == "sparkle" else 2.4)))
			p["pos"] += p["vel"] * delta
			p["rot"] = float(p.get("rot", 0.0)) + float(p.get("vrot", 0.0)) * delta
		i_p -= 1

	var i_v: int = vfx_bursts.size() - 1
	while i_v >= 0:
		var vb: Dictionary = vfx_bursts[i_v]
		vb["t"] += delta
		vb["rot"] = float(vb["rot"]) + float(vb["rot_spd"]) * delta
		if vb["t"] >= vb["dur"]:
			vfx_bursts.remove_at(i_v)
		i_v -= 1

	var i_la: int = lightning_arcs.size() - 1
	while i_la >= 0:
		var la: Dictionary = lightning_arcs[i_la]
		la["t"] += delta
		if la["t"] >= la["dur"]:
			lightning_arcs.remove_at(i_la)
		i_la -= 1

	var i_rw: int = refract_waves.size() - 1
	while i_rw >= 0:
		var rw: Dictionary = refract_waves[i_rw]
		rw["t"] += delta
		if rw["t"] >= rw["dur"]:
			refract_waves.remove_at(i_rw)
		i_rw -= 1

	# Compute one shared shake vector per frame so base gems & shader layers stay 100% locked together!
	if shake_mag > 0.2:
		current_shake = Vector2(motion.rng.randf_range(-shake_mag, shake_mag), motion.rng.randf_range(-shake_mag, shake_mag))
	else:
		current_shake = Vector2.ZERO

	_fever_blend = lerpf(_fever_blend, 1.0 if (fever_active and state == State.PLAYING) else 0.0, minf(1.0, delta * 3.5))
	if _bg_shader_mat != null:
		_bg_shader_mat.set_shader_parameter("u_time", time_elapsed)
		_bg_shader_mat.set_shader_parameter("u_fever", _fever_blend)
		_bg_shader_mat.set_shader_parameter("u_impact",0.0 if reduced_motion else board_flash_alpha)
	if _ice_shader_mat != null:
		_ice_shader_mat.set_shader_parameter("u_time", time_elapsed)
		_ice_shader_mat.set_shader_parameter("fine_crystals",motion.quality==2)
	if _vfx_shader_mat != null:
		_vfx_shader_mat.set_shader_parameter("u_time", time_elapsed)

	var board_fx_on: bool = _shaders_active_for_board()
	if motion.glints != null:
		motion.glints.visible = board_fx_on and not reduced_motion and motion.glints.material != null
		if motion.glints.visible:
			motion.glints.queue_redraw()
	if _bg_shader_layer != null:
		_bg_shader_layer.visible = _bg_shader_mat != null and motion.quality > 0
		if _bg_shader_layer.visible:
			_bg_shader_layer.queue_redraw()
	if _ice_shader_layer != null:
		_ice_shader_layer.visible = board_fx_on and motion.quality > 0
		if _ice_shader_layer.visible:
			_ice_shader_layer.queue_redraw()
	if _vfx_shader_layer != null:
		_vfx_shader_layer.visible = board_fx_on and motion.quality > 0
		if _vfx_shader_layer.visible:
			_vfx_shader_layer.queue_redraw()
	if _shockwave_shader_layer != null:
		_shockwave_shader_layer.visible = board_fx_on and not refract_waves.is_empty() and _shockwave_shader_mat != null
		if _shockwave_shader_layer.visible:
			_shockwave_shader_layer.queue_redraw()
	if _top_fx_layer != null:
		_top_fx_layer.visible = board_fx_on
		if board_fx_on:
			_top_fx_layer.queue_redraw()

	var i_s: int = shockwaves.size() - 1
	while i_s >= 0:
		var sw: Dictionary = shockwaves[i_s]
		sw["t"] += delta
		if sw["t"] >= sw["dur"]:
			shockwaves.remove_at(i_s)
		else:
			var k: float = sw["t"] / sw["dur"]
			sw["r"] = lerpf(12.0, sw["max_r"], 1.0 - pow(1.0 - k, 3.0))
		i_s -= 1

	var i_b: int = beams.size() - 1
	while i_b >= 0:
		var bm: Dictionary = beams[i_b]
		bm["t"] += delta
		if bm["t"] >= bm["dur"]:
			beams.remove_at(i_b)
		i_b -= 1

	var i_f: int = fly_tiles.size() - 1
	while i_f >= 0:
		var ft: Dictionary = fly_tiles[i_f]
		ft["t"] += delta
		if ft["t"] >= ft["dur"]:
			fly_tiles.remove_at(i_f)
		i_f -= 1

	var i_t: int = float_texts.size() - 1
	while i_t >= 0:
		var txt: Dictionary = float_texts[i_t]
		txt["t"] += delta
		if txt["t"] >= txt["dur"]:
			float_texts.remove_at(i_t)
		else:
			txt["pos"].y -= (0.0 if reduced_motion else 42.0) * delta
		i_t -= 1

	queue_redraw()

# --- Zero-churn StyleBox helpers (P0 performance fix!) ---
func _get_static_box(bg: Color, radius: int, border_col: Color = Color(0, 0, 0, 0), border_w: int = 0) -> StyleBoxFlat:
	var key: String = "%d_%d_%d_%d" % [bg.to_rgba32(), radius, border_col.to_rgba32(), border_w]
	if static_box_cache.has(key):
		return static_box_cache[key]
	if static_box_cache.size() > 140:
		# Never thrash: fall back to dynamic reusable StyleBoxFlat if a caller passes an animated color
		return _set_dyn_box(bg, radius, border_col, border_w)
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	if border_w > 0:
		sb.border_color = border_col
		sb.border_width_left = border_w
		sb.border_width_right = border_w
		sb.border_width_top = border_w
		sb.border_width_bottom = border_w
	static_box_cache[key] = sb
	return sb

func _set_dyn_box(bg: Color, radius: int, border_col: Color = Color(0, 0, 0, 0), border_w: int = 0) -> StyleBoxFlat:
	_dyn_sb.bg_color = bg
	_dyn_sb.corner_radius_top_left = radius
	_dyn_sb.corner_radius_top_right = radius
	_dyn_sb.corner_radius_bottom_left = radius
	_dyn_sb.corner_radius_bottom_right = radius
	_dyn_sb.border_color = border_col
	_dyn_sb.border_width_left = border_w
	_dyn_sb.border_width_right = border_w
	_dyn_sb.border_width_top = border_w
	_dyn_sb.border_width_bottom = border_w
	return _dyn_sb

func _draw_box(rect: Rect2, bg: Color, radius: int, border_col: Color = Color(0, 0, 0, 0), border_w: int = 0) -> void:
	draw_style_box(_get_static_box(bg, radius, border_col, border_w), rect)

func _draw_dyn_box(rect: Rect2, bg: Color, radius: int, border_col: Color = Color(0, 0, 0, 0), border_w: int = 0) -> void:
	draw_style_box(_set_dyn_box(bg, radius, border_col, border_w), rect)

func _draw_text_centered(center: Vector2, text: String, size: int, col: Color, bold: bool = true) -> void:
	var f: Font = font_bold if bold else font_med
	var s: Vector2 = f.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, size)
	draw_string(f, Vector2(center.x - s.x * 0.5, center.y + s.y * 0.28), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)

func _draw_text_shadow(center: Vector2, text: String, size: int, col: Color, bold: bool = true, sh_off: float = 2.0) -> void:
	_draw_text_centered(center + Vector2(0.0, sh_off), text, size, Color(0.02, 0.03, 0.08, 0.72 * col.a), bold)
	_draw_text_centered(center, text, size, col, bold)

func _draw_glossy_btn(rect: Rect2, base: Color, radius: int, lip_h: float = 4.5, border_col: Color = Color(0, 0, 0, 0), border_w: int = 0) -> void:
	# Studio 3D tactile button: soft drop shadow + deep bottom bevel lip + glossy top shine!
	_draw_box(Rect2(rect.position.x, rect.position.y + 3.0, rect.size.x, rect.size.y), Color(0.01, 0.02, 0.05, 0.42), radius)
	_draw_box(rect, base.darkened(0.42), radius)
	var face := Rect2(rect.position.x, rect.position.y, rect.size.x, rect.size.y - lip_h)
	_draw_box(face, base, radius, border_col, border_w)
	_draw_box(Rect2(face.position.x + radius, face.position.y + 2, face.size.x - 2 * radius, 2), Color(1, 1, 1, 0.12), 1)

func _ui_button(rect: Rect2, label: String, size: int, primary := false) -> void:
	if not reduced_motion and motion.press_time > 0 and rect.has_point(motion.tap):
		rect = rect.grow(-3.0*sin(PI*motion.press_time/0.16))
	if primary:
		_draw_glossy_btn(rect, Ui.MINT, 22, 5, Color("BEFFEF"), 2)
	else:
		_draw_box(rect, Ui.PANEL, 17, Ui.EDGE, 1)
	if not label.is_empty():
		Ui.fit(self, rect.get_center() - Vector2(0, 2 if primary else 0), label, size, rect.size.x - 16, Ui.INK if primary else Ui.WHITE)

func _draw_crown_icon(center: Vector2, col: Color, sz: float = 28.0) -> void:
	if _draw_ui_icon("crown", center, sz):
		return
	var pts := PackedVector2Array([
		center + Vector2(-8, 5),
		center + Vector2(-9, -4),
		center + Vector2(-4, 0),
		center + Vector2(0, -6),
		center + Vector2(4, 0),
		center + Vector2(9, -4),
		center + Vector2(8, 5),
	])
	draw_colored_polygon(pts, col)

func _draw_hammer_icon(center: Vector2, col: Color, sz: float = 34.0, dim: bool = false) -> void:
	var tint := Color(0.55, 0.58, 0.68, 0.72) if dim else Color.WHITE
	if _draw_ui_icon("smash", center, sz, tint):
		return
	draw_line(center + Vector2(-6, 7), center + Vector2(3, -2), col.darkened(0.2), 3.5)
	var head := PackedVector2Array([
		center + Vector2(-3, -7),
		center + Vector2(7, 1),
		center + Vector2(3, 5),
		center + Vector2(-7, -3),
	])
	draw_colored_polygon(head, col)

func _draw_bomb_icon(center: Vector2, col: Color, sz: float = 34.0, dim: bool = false) -> void:
	var tint := Color(0.55, 0.58, 0.68, 0.72) if dim else Color.WHITE
	if _draw_ui_icon("bomb", center, sz, tint):
		return
	draw_circle(center + Vector2(-1, 2), 7.0, col)
	draw_circle(center + Vector2(-3, 0), 2.2, Color(1, 1, 1, 0.55))
	draw_line(center + Vector2(2, -4), center + Vector2(7, -8), Color("FFD86B"), 2.2)
	draw_circle(center + Vector2(8, -8), 2.5, Color("FFF4B8"))

func _draw_shuffle_icon(center: Vector2, col: Color, sz: float = 34.0, dim: bool = false) -> void:
	var tint := Color(0.55, 0.58, 0.68, 0.72) if dim else Color.WHITE
	if _draw_ui_icon("shuffle", center, sz, tint):
		return
	draw_arc(center, 6.5, 0.3, PI * 0.92, 12, col, 2.4)
	draw_arc(center, 6.5, PI + 0.3, TAU - 0.25, 12, col, 2.4)
	draw_circle(center + Vector2(6.5, 0.5), 2.0, col)
	draw_circle(center + Vector2(-6.5, -0.5), 2.0, col)

func _draw_powerup_icon_by_kind(kind: String, center: Vector2, sz: float, dim: bool = false) -> void:
	match kind:
		"smash": _draw_hammer_icon(center, Color("FFE68A"), sz, dim)
		"bomb": _draw_bomb_icon(center, Color("FFB899"), sz, dim)
		"shuffle": _draw_shuffle_icon(center, Color("9DF8FF"), sz, dim)

func _draw_text_left(pos: Vector2, text: String, size: int, col: Color, bold: bool = true) -> void:
	var f: Font = font_bold if bold else font_med
	draw_string(f, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)

func _draw_star(center: Vector2, r_outer: float, r_inner: float, points: int, rot: float, col: Color) -> void:
	if r_outer < 0.75 or r_inner < 0.22 or col.a <= 0.01:
		return
	var pts := PackedVector2Array()
	for i in range(points * 2):
		var a: float = rot + float(i) * PI / float(points)
		var r: float = r_outer if (i % 2 == 0) else r_inner
		pts.append(center + Vector2(cos(a), sin(a)) * r)
	draw_colored_polygon(pts, col)

func _draw_coin_icon(center: Vector2, r: float) -> void:
	if _draw_ui_icon("coin", center, r * 2.5):
		return
	draw_circle(center, r, Color("F5A623"))
	draw_circle(center, r * 0.78, Color("FFD86B"))
	draw_circle(center + Vector2(-r * 0.22, -r * 0.22), r * 0.22, Color("FFF4C2"))

func _draw_gear_icon(center: Vector2, col: Color, sz: float = 28.0) -> void:
	if _draw_ui_icon("gear", center, sz):
		return
	draw_arc(center, 7.5, 0.0, TAU, 18, col, 2.5)
	for i in range(6):
		var a: float = float(i) * TAU / 6.0
		var p1: Vector2 = center + Vector2(cos(a), sin(a)) * 8.0
		var p2: Vector2 = center + Vector2(cos(a), sin(a)) * 11.5
		draw_line(p1, p2, col, 3.0)

func _draw_stone_tile(rect: Rect2, flash: float = 0.0, sx: float = 1.0, sy: float = 1.0, offset: Vector2 = Vector2.ZERO) -> void:
	var c: Vector2 = rect.get_center() + offset
	var sz := Vector2(rect.size.x * sx, rect.size.y * sy)
	var r := Rect2(c - sz * 0.5, sz)
	if gem_art != null and gem_art.stone_texture != null:
		draw_texture_rect(gem_art.stone_texture, r, false)
	else:
		_draw_box(r, Color("49506B"), 10, Color("667091"), 2)
	if flash > 0.01:
		_draw_dyn_box(r, Color(1, 1, 1, clampf(flash, 0.0, 0.7)), 10)

func _draw_cb_symbol(center: Vector2, r: float, color_idx: int, col: Color) -> void:
	match color_idx % 5:
		0:
			var pts := PackedVector2Array([
				center + Vector2(0.0, -r),
				center + Vector2(r, 0.0),
				center + Vector2(0.0, r),
				center + Vector2(-r, 0.0),
			])
			draw_colored_polygon(pts, col)
		1:
			_draw_star(center, r * 1.08, r * 0.42, 4, 0.0, col)
		2:
			var hex := PackedVector2Array()
			for i in range(6):
				var a: float = float(i) * TAU / 6.0
				hex.append(center + Vector2(cos(a), sin(a)) * r)
			draw_colored_polygon(hex, col)
		3:
			var tri := PackedVector2Array([
				center + Vector2(0.0, -r),
				center + Vector2(r * 0.92, r * 0.78),
				center + Vector2(-r * 0.92, r * 0.78),
			])
			draw_colored_polygon(tri, col)
		_:
			draw_arc(center, r * 0.74, 0.0, TAU, 16, col, maxf(1.8, r * 0.36))

func _draw_tile(rect: Rect2, color_idx: int, tier: int, alpha: float = 1.0, flash: float = 0.0, sx: float = 1.0, sy: float = 1.0, hazard: int = 0, hazard_max: int = 8, ice: bool = false, offset: Vector2 = Vector2.ZERO) -> void:
	# Subtle nervous vibration when a countdown hazard is at <= 2 (gentle 1px tremor, no wide shaking!)
	var tremor := Vector2.ZERO
	if hazard > 0 and hazard <= 2 and alpha > 0.8:
		var amp: float = 1.1 if hazard == 1 else 0.6
		tremor = Vector2(sin(time_elapsed * 32.0 + rect.position.x) * amp, cos(time_elapsed * 36.0 + rect.position.y) * amp)

	var c: Vector2 = rect.get_center() + offset + tremor
	var sz := Vector2(rect.size.x * sx, rect.size.y * sy)
	var r := Rect2(c - sz * 0.5, sz)
	var rad: int = maxi(4, int(round(sz.x * 0.20)))
	var base: Color = _theme_color(color_idx)

	# 3D-lit beveled crystal gem sprite (true Phong specular + facets — zero flat SVG look!)
	if gem_art != null and color_idx < gem_art.gem_textures.size():
		draw_texture_rect(gem_art.gem_textures[color_idx], r, false, Color(1, 1, 1, alpha))
	else:
		_draw_box(r, Color(base.r, base.g, base.b, alpha), rad)

	var body := r.grow(-2.0)
	if theme.id == "cyber":
		_draw_dyn_box(body,Color.TRANSPARENT,6,Color(_theme_hi(color_idx),0.8*alpha),2)
	elif theme.id == "sunset":
		draw_rect(Rect2(body.position+sz*0.12,sz*Vector2(0.33,0.07)),Color(1,1,1,0.58*alpha))
	elif theme.id == "sakura":
		draw_circle(body.position+sz*0.18,sz.x*0.075,Color(1,0.94,0.98,0.58*alpha))

	# Tier 2 (3D Faceted Diamond Core) & Tier 3 (3D Prismatic Star Core) strictly inside gem face!
	if tier == 2:
		var pulse: float = 0.5 + 0.5 * sin(time_elapsed * 5.4)
		var border_col := Color(1.0, 0.94, 0.65, alpha * (0.65 + 0.30 * pulse))
		_draw_dyn_box(body.grow(-2.0), Color(0, 0, 0, 0), maxi(2, rad - 2), border_col, 2)
		var core2_sz: float = body.size.x * (0.70 + 0.045 * pulse)
		draw_circle(body.get_center() + Vector2(0.0, 1.5), body.size.x * 0.21, Color(0.03, 0.05, 0.12, alpha * 0.24))
		if not _draw_ui_icon("core_t2", body.get_center(), core2_sz, Color(1, 1, 1, alpha)):
			_draw_star(body.get_center(), body.size.x * 0.26, body.size.x * 0.10, 4, 0.0, Color(1, 1, 1, alpha * 0.95))
	elif tier >= 3:
		var pulse3: float = 0.5 + 0.5 * sin(time_elapsed * 6.5)
		_draw_dyn_box(body.grow(-3.0), Color(1.0, 1.0, 1.0, alpha * (0.14 + 0.10 * pulse3)), maxi(2, rad - 3))
		_draw_dyn_box(body.grow(-2.0), Color(0, 0, 0, 0), maxi(2, rad - 2), Color(1, 1, 1, alpha * (0.85 + 0.15 * pulse3)), 2)
		var core3_sz: float = body.size.x * (0.77 + 0.05 * pulse3)
		draw_circle(body.get_center(), body.size.x * 0.27, Color(1.0, 1.0, 1.0, alpha * (0.18 + 0.14 * pulse3)))
		draw_circle(body.get_center() + Vector2(0.0, 1.5), body.size.x * 0.23, Color(0.04, 0.05, 0.14, alpha * 0.26))
		if not _draw_ui_icon_rotated("core_t3", body.get_center(), core3_sz, time_elapsed * 0.65, Color(1, 1, 1, alpha)):
			_draw_star(body.get_center(), body.size.x * 0.31, body.size.x * 0.13, 8, time_elapsed * 1.15, Color(1, 1, 1, alpha))
			draw_circle(body.get_center(), body.size.x * 0.09, Color(base.r, base.g, base.b, alpha))
		if alpha > 0.8 and body.size.x >= 32.0:
			var orb_a: float = time_elapsed * 2.4 + rect.position.x * 0.05
			var orb_r: float = body.size.x * 0.32
			var sp_p: Vector2 = body.get_center() + Vector2(cos(orb_a), sin(orb_a)) * orb_r
			_draw_star(sp_p, 4.2, 1.4, 4, orb_a, Color(1.0, 0.98, 0.85, alpha * 0.92))

	# Keep color identity readable on Tier 2/3 gems when Colorblind Symbols are enabled
	if colorblind_mode and tier >= 2 and alpha > 0.5 and body.size.x >= 28.0:
		var badge_c := Vector2(body.position.x + 11.0, body.position.y + 11.0)
		draw_circle(badge_c, 7.5, Color(0.06, 0.08, 0.15, alpha * 0.88))
		_draw_cb_symbol(badge_c, 5.2, color_idx, Color(1.0, 1.0, 1.0, alpha * 0.96))

	# Sweeping diagonal crystal glint on T2/T3 gems
	if tier >= 2 and alpha > 0.8:
		var sweep: float = fmod(time_elapsed * 0.75 + rect.position.x * 0.004 + rect.position.y * 0.003, 2.2)
		if sweep < 0.45:
			var k_s: float = sweep / 0.45
			var gx_s: float = lerpf(body.position.x + 6.0, body.position.x + body.size.x - 6.0, k_s)
			var gy_s: float = lerpf(body.position.y + 6.0, body.position.y + body.size.y - 6.0, k_s)
			draw_circle(Vector2(gx_s, gy_s), 5.0 * sin(k_s * PI), Color(1, 1, 1, 0.55))

	if flash > 0.01:
		_draw_dyn_box(r, Color(1, 1, 1, clampf(flash * alpha, 0.0, 0.85)), rad)

	# Realistic Frosted Ice Crystal Overlay (handled by GPU Voronoi Ice Shader during active gameplay; baked fallback behind modals/How-To!)
	if ice and alpha > 0.8 and (motion.quality == 0 or not _shaders_active_for_board()):
		if gem_art != null and gem_art.ice_overlay_texture != null:
			draw_texture_rect(gem_art.ice_low_texture, r, false)
		var glint_t: float = fmod(time_elapsed * 1.4 + rect.position.x * 0.02 + rect.position.y * 0.015, 3.0)
		if glint_t < 0.55:
			var gs: float = sin((glint_t / 0.55) * PI) * 5.5
			_draw_star(r.position + Vector2(12.0, 12.0), gs, gs * 0.35, 4, 0.0, Color(1, 1, 1, 0.92))

	# Realistic Countdown Fuse-Bomb Ring + Sputtering Spark!
	if hazard > 0 and alpha > 0.8:
		var urgent: bool = hazard <= 2
		var hp: float = 0.5 + 0.5 * sin(time_elapsed * (12.0 if urgent else 5.0))
		if urgent:
			_draw_dyn_box(body.grow(-1.0), Color(1.0, 0.15, 0.25, 0.16 + 0.16 * hp), rad, Color(1.0, 0.30, 0.38, 0.75 + 0.25 * hp), 2)
		var bc: Vector2 = Vector2(body.position.x + body.size.x - 13.0, body.position.y + body.size.y - 13.0)
		var br: float = 12.0
		draw_circle(bc, br + 1.5, Color(0.06, 0.07, 0.12, 0.94))
		var frac: float = clampf(float(hazard) / float(maxi(hazard_max, hazard)), 0.1, 1.0)
		var ring_col: Color = Color("FF3B5C") if urgent else Color("FFB02E")
		draw_arc(bc, br, -PI * 0.5, -PI * 0.5 + TAU * frac, 22, ring_col, 2.8)
		# Sputtering animated spark at tip of fuse arc!
		var tip_a: float = -PI * 0.5 + TAU * frac
		var tip_p: Vector2 = bc + Vector2(cos(tip_a), sin(tip_a)) * br
		draw_circle(tip_p, 2.5 + 1.2 * hp, Color("FFF4B8"))
		_draw_text_centered(bc, str(hazard), 12, Color.WHITE)

func _draw_living_backdrop() -> void:
	# When GPU living_backdrop.gdshader is active on _bg_shader_layer (z = -2), let it render the animated nebula/aurora!
	if _bg_shader_mat == null or motion.quality == 0:
		if gem_art != null and gem_art.backdrop_texture != null:
			draw_texture_rect(gem_art.backdrop_texture, Rect2(Vector2.ZERO, viewport_sz), false)
		else:
			draw_rect(Rect2(Vector2.ZERO, viewport_sz), theme["bg"], true)

	if theme.id == "cyber":
		var gc := Color(0.0, 0.88, 1.0, 0.07)
		var step_g: float = 64.0
		var shift_y: float = fmod(time_elapsed * 14.0, step_g)
		var gx: float = 0.0
		while gx < viewport_sz.x:
			draw_line(Vector2(gx, 0.0), Vector2(gx, viewport_sz.y), gc, 1.0)
			gx += step_g
		var gy: float = shift_y
		while gy < viewport_sz.y:
			draw_line(Vector2(0.0, gy), Vector2(viewport_sz.x, gy), gc, 1.0)
			gy += step_g
		for ap in ambient_particles:
			var p: Vector2 = layout_offset + Vector2(ap["x"], ap["y"])
			draw_rect(Rect2(p, Vector2(3.0, 8.0)), Color(0.0, 0.95, 1.0, 0.30), true)
	elif theme.id == "sakura":
		for ap in ambient_particles:
			var p: Vector2 = layout_offset + Vector2(ap["x"] + sin(time_elapsed * 1.6 + float(ap["ph"])) * 12.0, ap["y"])
			var rot: float = float(ap["rot"])
			var sz: float = float(ap["sz"]) * 1.3
			var pts := PackedVector2Array([
				p + Vector2(cos(rot), sin(rot)) * sz,
				p + Vector2(cos(rot + 1.4), sin(rot + 1.4)) * sz * 0.55,
				p + Vector2(cos(rot + PI), sin(rot + PI)) * sz * 0.85,
				p + Vector2(cos(rot - 1.4), sin(rot - 1.4)) * sz * 0.55,
			])
			draw_colored_polygon(pts, Color(1.0, 0.72, 0.84, 0.40))
	elif theme.id == "sunset":
		var hy: float = layout_offset.y + 620.0
		for si in range(4):
			draw_line(Vector2(0.0, hy + si * 30.0), Vector2(viewport_sz.x, hy + si * 30.0), Color(1.0, 0.55, 0.25, 0.08 - si * 0.014), 2.0)
		for ap in ambient_particles:
			var p: Vector2 = layout_offset + Vector2(ap["x"], ap["y"])
			draw_circle(p, float(ap["sz"]) * 1.2, Color(1.0, 0.74, 0.32, 0.16))
	else:
		for ap in ambient_particles:
			var tw: float = 0.22 + 0.50 * (0.5 + 0.5 * sin(float(ap["ph"])))
			var p: Vector2 = layout_offset + Vector2(ap["x"], ap["y"])
			draw_circle(p, float(ap["sz"]) * 0.48, Color(0.85, 0.92, 1.0, tw))

func _draw() -> void:
	_draw_living_backdrop()

	_cur_draw_origin = layout_offset
	draw_set_transform(layout_offset, 0.0, Vector2.ONE * layout_scale)
	var overlay_from_run := state in [State.SHOP, State.IAP_CONFIRM, State.EXIT_CONFIRM, State.CONFIRM_RESET, State.HOW_TO_PLAY] and return_state in [State.PLAYING, State.PAUSED]
	if state in [State.PLAYING, State.PAUSED, State.STAGE_CLEAR, State.GAME_OVER, State.REFILL] or overlay_from_run:
		_draw_hud()
		_cur_draw_origin = layout_offset + current_shake
		draw_set_transform(_cur_draw_origin, 0.0, Vector2.ONE * layout_scale)
		_draw_board()
		motion.board(self)
		_draw_effects()
		_cur_draw_origin = layout_offset
		draw_set_transform(layout_offset, 0.0, Vector2.ONE * layout_scale)
		_draw_charge_bar()
		_draw_tray()
		if state==State.PLAYING and _line_lesson() and power_mode==PowerMode.NONE:
			var guide: Array = stage_stats.lesson
			if dragging_slot<0:
				_draw_box(_slot_rect(guide[0]).grow(-2),Color.TRANSPARENT,14,Color("FFDC72"),3)
			for c in guide[2]:
				var pos: Vector2i = c + guide[1]
				_draw_box(_cell_rect(pos.x,pos.y).grow(-4),Color(1,0.8,0.2,0.18),10,Color("FFDC72"),3)
		_draw_goal_orbs()
		if state == State.PLAYING:
			motion.reward_overlay(self)
		_draw_drag_guide()
		if not _shaders_active_for_board():
			_draw_dragged_piece()
			if state == State.PLAYING and stage_intro_timer > 0.01:
				_draw_stage_intro_banner()
	elif state in [State.SHOP, State.IAP_CONFIRM]:
		Ui.sky(self)

	var entrance := motion.enter/0.20 if not reduced_motion and state != State.PLAYING and motion.finish_time <= 0 else 0.0
	if entrance > 0:
		var z := 1.0-0.032*entrance*entrance
		_cur_draw_origin = layout_offset + Vector2(270*(1-z),24*entrance*entrance)*layout_scale
		draw_set_transform(_cur_draw_origin,0,Vector2.ONE*z*layout_scale)
	match state:
		State.TITLE: _draw_title_overlay()
		State.PROGRESS: progress_ui.draw(self)
		State.SETTINGS: _draw_pause_overlay()
		State.PRACTICE: practice.draw(self)
		State.STAGE_CLEAR:
			if motion.finish_time <= 0:
				_draw_stage_clear_overlay()
		State.GAME_OVER:
			if motion.finish_time <= 0:
				_draw_game_over_overlay()
		State.PAUSED: _draw_pause_overlay()
		State.REFILL: _draw_refill_overlay()
		State.SHOP: _draw_shop_overlay()
		State.IAP_CONFIRM:
			_draw_shop_overlay()
			_draw_iap_confirm_overlay()
		State.EXIT_CONFIRM:
			if return_state == State.PAUSED:
				_draw_pause_overlay()
			else:
				_draw_title_overlay()
			_draw_exit_confirm_overlay()
		State.CONFIRM_RESET:
			if return_state == State.PAUSED:
				_draw_pause_overlay()
			else:
				_draw_title_overlay()
			_draw_confirm_reset_overlay()
		State.HOW_TO_PLAY:
			if return_state == State.PAUSED:
				_draw_pause_overlay()
			else:
				Ui.sky(self)
			_draw_how_to_play_overlay()

	_cur_draw_origin = layout_offset
	draw_set_transform(layout_offset,0,Vector2.ONE*layout_scale)
	if entrance > 0 or motion.theme_time > 0:
		draw_rect(Rect2(-layout_offset/layout_scale,viewport_sz/layout_scale),Color(0.04,0.06,0.16,0.48*entrance+motion.theme_time))
	if not splash_active and not monet.mock_ad_active and state != State.PLAYING and motion.finish_time <= 0:
		motion.reward_overlay(self)
	Lab.draw(self)
	if monet.mock_ad_active:
		_draw_mock_ad_overlay()

	if splash_active:
		_draw_studio_splash()

	_cur_draw_origin = Vector2.ZERO
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _hud_lift() -> float:
	return 50.0 if vertical_room >= 55.0 else 0.0

func _draw_hud() -> void:
	var lift := _hud_lift()
	draw_set_transform(layout_offset - Vector2(0, lift * layout_scale), 0.0, Vector2.ONE * layout_scale)
	Ui.hud(self)
	draw_set_transform(layout_offset, 0.0, Vector2.ONE * layout_scale)
	if lift > 0:
		var hint := tip_text if tip_timer > 0.0 else _stage_goal_hint()
		if not is_daily_mode and not endless and tip_timer<=0:
			hint = "%s   •   %d / 3 best stars"%[_world_name(stage),stage_ratings.get(stage,0)]
		if motion.finish_time > 0:
			hint = ""
		Ui.fit(self, Vector2(270, 157), hint, 18, 478, Ui.GOLD if tip_timer > 0.0 else Ui.SUB)

func _visible_grid() -> Array:
	if state == State.STAGE_CLEAR and motion.finish_time > 0 and not motion.finished_grid.is_empty():
		return motion.finished_grid
	return grid

func _draw_board() -> void:
	var visible_grid := _visible_grid()
	# Tactile 3D beveled board housing with outer drop shadow + carved recessed sockets!
	_draw_box(Rect2(BOARD_FRAME_RECT.position.x, BOARD_FRAME_RECT.position.y + 6.0, BOARD_FRAME_RECT.size.x, BOARD_FRAME_RECT.size.y), Color(0.01, 0.02, 0.05, 0.48), 22)
	if power_mode != PowerMode.NONE:
		var p: float = 0.5 + 0.5 * sin(time_elapsed * 9.0)
		var mode_col: Color = Color("FF9C70") if power_mode == PowerMode.BOMB else Color("FFD86B")
		_draw_dyn_box(BOARD_FRAME_RECT, theme["frame_bg"], 22, Color(mode_col.r, mode_col.g, mode_col.b, 0.7 + 0.3 * p), 4)
	elif fever_active:
		var pf: float = 0.5 + 0.5 * sin(time_elapsed * 7.0)
		_draw_dyn_box(BOARD_FRAME_RECT, theme["frame_bg"], 22, Color("FFD86B").lerp(Color("FF6BA9"), pf), 4)
	else:
		var rim: Color = theme["frame_border"].lightened(0.18)
		if not is_daily_mode and not endless:
			rim = rim.lerp(Color(WORLD_COLORS[_world_index(stage)]),0.38)
		_draw_box(BOARD_FRAME_RECT, theme["frame_bg"], 22, rim, 3)

	for em in fever_embers:
		var ec: Color = em["col"]
		ec.a = clampf(em["life"] * 0.45, 0.0, 0.45)
		draw_circle(em["pos"], em["r"], ec)

	# 1 draw-call baked 8x8 sculpted socket grid (replaces 64 per-frame draw calls!)
	if gem_art != null and gem_art.board_texture != null:
		draw_texture_rect(gem_art.board_texture, Rect2(BOARD_POS, Vector2(BOARD_W, BOARD_W)), false)
	else:
		for y in range(GRID_SIZE):
			for x in range(GRID_SIZE):
				_draw_box(_cell_rect(x, y), theme["well_bg"], 9)

	if drag_valid and preview.size() > 0:
		var p_pulse: float = 0.22 + 0.12 * sin(time_elapsed * 10.0)
		for ry in preview["completed_rows"]:
			_draw_dyn_box(Rect2(BOARD_POS.x - 3, BOARD_POS.y + ry * STEP - 2, BOARD_W + 6, CELL_SIZE + 4), Color(1.0, 1.0, 1.0, p_pulse), 10)
		for cx in preview["completed_cols"]:
			_draw_dyn_box(Rect2(BOARD_POS.x + cx * STEP - 2, BOARD_POS.y - 3, CELL_SIZE + 4, BOARD_W + 6), Color(1.0, 1.0, 1.0, p_pulse), 10)

	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			if visible_grid[y][x] != null:
				var cell: Dictionary = visible_grid[y][x]
				var sx: float = float(cell.get("sx", 1.0))
				var sy: float = float(cell.get("sy", 1.0))
				var off := Vector2(float(cell.get("ox", 0.0)), float(cell.get("oy", 0.0)))
				if bool(cell.get("stone", false)):
					_draw_stone_tile(_cell_rect(x, y), cell["flash"], sx, sy, off)
					if cell.ice:
						_draw_dyn_box(_cell_rect(x,y),Color("84DBFF55"),10,Color("B2E9FF"),3)
				else:
					_draw_tile(_cell_rect(x, y), cell["color"], cell["tier"], 1.0, cell["flash"], sx, sy, int(cell.get("hazard", 0)), int(cell.get("hazard_max", 8)), bool(cell.get("ice", false)), off)

	if not drag_valid and dragging_slot >= 0 and BOARD_FRAME_RECT.has_point(drag_pos):
		var b: Vector2i = tray[dragging_slot].bounds
		var point := drag_pos - Vector2(b - Vector2i.ONE) * STEP * 0.5
		var cell := _screen_to_cell(point)
		for c in tray[dragging_slot].cells:
			var blocked: Vector2i = cell + c
			if _in_bounds(blocked.x, blocked.y) and grid[blocked.y][blocked.x] != null:
				_draw_box(_cell_rect(blocked.x, blocked.y).grow(2), Color("FF617B55"), 12, Color("FF8294"), 3)
	if drag_valid and dragging_slot != -1:
		var piece: Dictionary = tray[dragging_slot]
		for c in piece["cells"]:
			_draw_tile(_cell_rect(drag_anchor.x + c.x, drag_anchor.y + c.y), preview["color"], 1, 0.82, 0.10, 0.96, 0.96)

		var pulse2: float = 0.8 + 0.18 * sin(time_elapsed * 7.0)
		for f in preview["fuses"]:
			var f_col: Color = _theme_color(f["color"]).lightened(0.45)
			f_col.a = pulse2
			var anc_c: Vector2 = _cell_center(f["anchor"].x, f["anchor"].y)
			for ab in f["absorbed"]:
				var ab_r: Rect2 = _cell_rect(ab.x, ab.y)
				_draw_dyn_box(ab_r.grow(1.0), Color(0, 0, 0, 0), 10, f_col, 3)
				draw_line(ab_r.get_center(), anc_c, Color(1, 1, 1, 0.45 * pulse2), 3.0)
			_draw_dyn_box(_cell_rect(f["anchor"].x, f["anchor"].y).grow(2.0), Color(0, 0, 0, 0), 11, Color(1, 1, 1, pulse2), 3)

		for cl in preview["cleared_cells"]:
			_draw_dyn_box(_cell_rect(cl.x, cl.y), Color(1, 1, 1, 0.18 * pulse2), 9, Color(1, 1, 1, 0.72 * pulse2), 2)

		for p in preview.ice_cracked_cells:
			_draw_dyn_box(_cell_rect(p.x, p.y), Color("82F4FF38"), 10, Color("95FAFF"), 3)
		for f in preview.fuses:
			if not preview.cleared_cells.has(f.anchor):
				_draw_tile(_cell_rect(f.anchor.x, f.anchor.y), f.color, f.new_tier, 0.95)
		for c in piece.cells:
			var p: Vector2i = drag_anchor + c
			_draw_dyn_box(_cell_rect(p.x, p.y), Color.TRANSPARENT, 11, Ui.MINT, 3)

	if board_flash_alpha > 0.01:
		var bf: Color = board_flash_col
		bf.a = clampf(board_flash_alpha * 0.35, 0.0, 0.4)
		_draw_dyn_box(BOARD_FRAME_RECT, bf, 20)

	if power_mode != PowerMode.NONE and not impact_preview.is_empty():
		for cell in impact_preview.hits:
			_draw_dyn_box(_cell_rect(cell.x,cell.y),Color("57FFBF33"),11,Ui.MINT,2)
	if power_mode == PowerMode.BOMB and _in_bounds(hover_hammer_cell.x, hover_hammer_cell.y):
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var bx: int = hover_hammer_cell.x + dx
				var by: int = hover_hammer_cell.y + dy
				if _in_bounds(bx, by):
					_draw_box(_cell_rect(bx, by), Color(1.0, 0.55, 0.35, 0.24), 9, Color("FF9C70"), 2)
	elif power_mode == PowerMode.SMASH and _in_bounds(hover_hammer_cell.x, hover_hammer_cell.y) and grid[hover_hammer_cell.y][hover_hammer_cell.x] != null:
		_draw_box(_cell_rect(hover_hammer_cell.x, hover_hammer_cell.y).grow(2.0), Color(1.0, 0.85, 0.3, 0.25), 11, Color("FFD86B"), 3)
		var ht: int = grid[hover_hammer_cell.y][hover_hammer_cell.x]["tier"]
		if ht == 2 and not bool(grid[hover_hammer_cell.y][hover_hammer_cell.x].get("stone", false)):
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					if _in_bounds(hover_hammer_cell.x + dx, hover_hammer_cell.y + dy):
						_draw_box(_cell_rect(hover_hammer_cell.x + dx, hover_hammer_cell.y + dy), Color(1.0, 0.88, 0.4, 0.18), 9)
		elif ht == 3 and not bool(grid[hover_hammer_cell.y][hover_hammer_cell.x].get("stone", false)):
			var hc_col: int = grid[hover_hammer_cell.y][hover_hammer_cell.x]["color"]
			for yy in range(GRID_SIZE):
				for xx in range(GRID_SIZE):
					if grid[yy][xx] != null and not bool(grid[yy][xx].get("stone", false)) and grid[yy][xx]["color"] == hc_col:
						_draw_box(_cell_rect(xx, yy), Color(1.0, 1.0, 1.0, 0.24), 9, Color.WHITE, 2)

func _draw_charge_bar() -> void:
	Ui.controls(self)

func _draw_count_badge(center: Vector2, count: int, col: Color) -> void:
	draw_circle(center, 11.5, Color("0E1221"))
	draw_circle(center, 9.5, col if count > 0 else Color("2ED8A3"))
	_draw_text_centered(center, str(count) if count > 0 else "+", 11, Color("0F1624"))

func _draw_hold() -> void:
	var r := _slot_rect(3)
	var accent := Color("9B92BF") if hold_used else Color("D5AEFF")
	var active := hold_selecting or (dragging_slot >= 0 and not hold_used)
	_draw_box(r, Color("362455") if active else Color("201C36"), 18, accent, 3 if active else 2)
	var center := r.get_center()
	_draw_text_centered(center - Vector2(0, 50), "HOLD", 15, accent)
	if held_piece == null:
		draw_circle(center, 24.0, Color("382D55"))
		draw_line(center - Vector2(11, 0), center + Vector2(11, 0), accent, 3.0)
		draw_line(center - Vector2(0, 11), center + Vector2(0, 11), accent, 3.0)
	else:
		var bounds: Vector2i = held_piece.bounds
		var step := minf(23.0, 74.0 / maxi(bounds.x, bounds.y))
		var k := motion.hold_time/0.26
		var start := center.lerp(_slot_rect(motion.hold_slot).get_center(),k*k)-Vector2(0,47*sin(k*PI))-Vector2(bounds)*step*0.5
		for c in held_piece.cells:
			_draw_tile(Rect2(start + Vector2(c) * step, Vector2.ONE * (step - 2)), held_piece.color, 1, 0.62 if hold_used else 1.0)
	var hint := "Tap to store" if held_piece == null else "Tap to swap"
	if hold_selecting:
		hint = "Pick a piece"
	elif hold_used:
		hint = "Next tray"
	_draw_text_centered(center + Vector2(0, 50), hint, 14, accent)

func _draw_tray() -> void:
	_draw_hold()
	for i in range(3):
		var sr: Rect2 = _slot_rect(i)
		var is_bounty_slot: bool = (_is_bounty_unlocked() and tray[i] != null and int(tray[i]["color"]) == bounty_color and state == State.PLAYING)
		# Recessed 3D tray dock with inner shadow feel
		_draw_box(Rect2(sr.position.x, sr.position.y + 3.0, sr.size.x, sr.size.y), Color(0.01, 0.02, 0.05, 0.35), 18)
		if is_bounty_slot:
			var bp: float = 0.55 + 0.35 * sin(time_elapsed * 5.0)
			var bc: Color = _theme_color(bounty_color)
			_draw_dyn_box(sr, theme["frame_bg"].darkened(0.10), 18, Color(bc.r, bc.g, bc.b, bp), 2)
		else:
			_draw_box(sr, theme["frame_bg"].darkened(0.12), 18, theme["frame_border"].lightened(0.08), 2)

		if hold_selecting and tray[i] != null:
			_draw_dyn_box(sr, Color(0.65, 0.42, 1.0, 0.14), 18, Color("D5AEFF"), 3)
		if tray[i] == null or i == dragging_slot:
			continue
		if not snap_back.is_empty() and int(snap_back["slot"]) == i:
			continue

		var piece: Dictionary = tray[i]
		var b: Vector2i = piece["bounds"]
		var raw_w: float = b.x * CELL_SIZE + (b.x - 1) * CELL_GAP
		var raw_h: float = b.y * CELL_SIZE + (b.y - 1) * CELL_GAP
		var room_y := sr.size.y - (48.0 if is_bounty_slot else 16.0)
		var fit_s := minf(TRAY_PREVIEW_SCALE, minf((TRAY_SLOT_W - 14) / raw_w, room_y / raw_h))
		var reveal := clampf((0.31-motion.tray_time-i*0.045)/0.21,0,1)
		var s: float = fit_s if reduced_motion else fit_s*float(piece["scale"])*(1-pow(1-reveal,3))
		var cell_s: float = CELL_SIZE * s
		var gap_s: float = CELL_GAP * s
		var step_s: float = cell_s + gap_s
		var total_w: float = b.x * cell_s + (b.x - 1) * gap_s
		var total_h: float = b.y * cell_s + (b.y - 1) * gap_s
		var origin: Vector2 = sr.get_center() - Vector2(total_w, total_h) * 0.5 + Vector2(0, 10 if is_bounty_slot else 0)
		var alpha: float = 1.0 if piece["can_fit"] else 0.35
		if cell_s < 1.0:
			continue
		if motion.shuffle_time > 0:
			var k := motion.shuffle_time/0.34
			draw_set_transform(_cur_draw_origin+sr.get_center()*layout_scale,(-1 if i%2 else 1)*TAU*k*k,Vector2.ONE*layout_scale)
			origin -= sr.get_center()
		for c in piece["cells"]:
			_draw_tile(Rect2(origin.x + c.x * step_s, origin.y + c.y * step_s, cell_s, cell_s), piece["color"], 1, alpha, 0.0, 1.0)
		if motion.shuffle_time > 0:
			draw_set_transform(_cur_draw_origin,0,Vector2.ONE*layout_scale)

		if is_bounty_slot:
			_draw_text_centered(Vector2(sr.get_center().x, sr.position.y + 16.0), "x2 BOUNTY", 12, _theme_color(bounty_color).lightened(0.35))

func _draw_dragged_piece() -> void:
	# Smooth snap-back spring piece
	if not snap_back.is_empty():
		var sb_slot: int = int(snap_back["slot"])
		if tray[sb_slot] != null:
			var k: float = clampf(float(snap_back["t"]) / float(snap_back["dur"]), 0.0, 1.0)
			var ease_k: float = 1.0 - pow(1.0 - k, 3.0)
			var cur_pos: Vector2 = snap_back["from"].lerp(snap_back["to"], ease_k)
			var sc: float = lerpf(1.0, TRAY_PREVIEW_SCALE, ease_k)
			var piece: Dictionary = tray[sb_slot]
			var b: Vector2i = piece["bounds"]
			var cs: float = CELL_SIZE * sc
			var gs: float = CELL_GAP * sc
			var st: float = cs + gs
			var origin: Vector2 = cur_pos - Vector2(b.x * cs + (b.x - 1) * gs, b.y * cs + (b.y - 1) * gs) * 0.5
			for c in piece["cells"]:
				_draw_tile(Rect2(origin.x + c.x * st, origin.y + c.y * st, cs, cs), piece["color"], 1, 0.92, 0.0, 1.0)

	if drag_valid or dragging_slot == -1 or tray[dragging_slot] == null:
		return
	var piece: Dictionary = tray[dragging_slot]
	var b: Vector2i = piece["bounds"]
	var total_w: float = b.x * CELL_SIZE + (b.x - 1) * CELL_GAP
	var total_h: float = b.y * CELL_SIZE + (b.y - 1) * CELL_GAP
	var origin: Vector2 = drag_pos - Vector2(total_w, total_h) * 0.5
	# Soft lifted drop shadow underneath dragged piece!
	for c in piece["cells"]:
		var sh_r := Rect2(origin.x + c.x * STEP + 5.0, origin.y + c.y * STEP + 11.0, CELL_SIZE, CELL_SIZE)
		_draw_box(sh_r, Color(0.0, 0.0, 0.0, 0.34), 12)
	for c in piece["cells"]:
		_draw_tile(Rect2(origin.x + c.x * STEP, origin.y + c.y * STEP, CELL_SIZE, CELL_SIZE), piece["color"], 1, 0.96, 0.05, 1.05, 1.05)

func _draw_effects() -> void:
	for bm in beams:
		var k: float = 1.0 - (bm["t"] / bm["dur"])
		var col: Color = bm["col"]
		col.a = k * 0.85
		draw_line(bm["a"], bm["b"], col, bm["w"] * k)

	# Crackling forked plasma lightning arcs for Color Nova Fuse!
	for la in lightning_arcs:
		var p_t: float = clampf(la["t"] / la["dur"], 0.0, 1.0)
		var fade: float = 1.0 - pow(p_t, 1.7)
		var a_pt: Vector2 = la["a"]
		var b_pt: Vector2 = la["b"]
		var diff: Vector2 = b_pt - a_pt
		var dist: float = diff.length()
		if dist < 2.0:
			continue
		var perp: Vector2 = Vector2(-diff.y, diff.x) / dist
		var segs: int = 6
		var flicker_step: int = int(floor(la["t"] * 24.0))
		var pts := PackedVector2Array()
		pts.append(a_pt)
		for si in range(1, segs):
			var u: float = float(si) / float(segs)
			var env: float = sin(u * PI)
			var h_val: float = sin(float(la["seed"] + si * 73 + flicker_step * 31) * 1.61803)
			var jag: float = h_val * minf(24.0, dist * 0.14) * env
			pts.append(a_pt.lerp(b_pt, u) + perp * jag)
		pts.append(b_pt)
		var c_glow: Color = la["col"]
		c_glow.a = fade * 0.38
		var c_mid: Color = la["col"].lightened(0.32)
		c_mid.a = fade * 0.92
		var c_core := Color(1.0, 1.0, 1.0, fade)
		var bw: float = float(la["w"]) * (0.55 + 0.45 * fade)
		draw_polyline(pts, c_glow, bw * 2.5, true)
		draw_polyline(pts, c_mid, bw * 1.15, true)
		draw_polyline(pts, c_core, maxf(1.5, bw * 0.46), true)
		draw_circle(b_pt, 10.0 * fade, Color(1.0, 1.0, 1.0, fade * 0.85))

	for sw in shockwaves:
		var k: float = 1.0 - (sw["t"] / sw["dur"])
		var col: Color = sw["col"]
		col.a = k * 0.8
		draw_arc(sw["pos"], sw["r"], 0.0, TAU, 36, col, maxf(1.5, 6.0 * k))

	# Studio Nano Banana Bomb Fireball & Color Nova Supernova sprite bursts (rendered via additive GPU shader layer during gameplay!)
	if not _shaders_active_for_board() or _vfx_shader_mat == null or motion.quality == 0:
		for vb in vfx_bursts:
			if vb["t"] < 0.0:
				continue
			var k: float = clampf(vb["t"] / vb["dur"], 0.0, 1.0)
			var ease_out: float = 1.0 - pow(1.0 - k, 3.0)
			var sc: float = lerpf(float(vb["s0"]), float(vb["s1"]), ease_out)
			var a_v: float = clampf(k / 0.12, 0.0, 1.0) * (1.0 - pow(k, 2.2))
			var tint_v: Color = vb["tint"]
			tint_v.a = tint_v.a * a_v
			_draw_ui_icon_rotated(str(vb["tex"]), vb["pos"], float(vb["size"]) * sc, float(vb["rot"]), tint_v)

	for ft in fly_tiles:
		var k: float = ft["t"] / ft["dur"]
		var ease_k: float = k * k
		var pos: Vector2 = ft["from"].lerp(ft["to"], ease_k)
		if motion.quality > 0:
			draw_line(ft["from"].lerp(ft["to"],maxf(0,ease_k-0.28)),pos,Color(0.72,1,1,0.46),6,true)
		var sz: float = CELL_SIZE * lerpf(1.0, 0.35, ease_k)
		_draw_tile(Rect2(pos - Vector2(sz, sz) * 0.5, Vector2(sz, sz)), ft["color"], ft["tier"], 1.0 - k * 0.4, 0.35, 1.0)

	for p in particles:
		var a: float = clampf(p["life"] / 0.35, 0.0, 1.0)
		var col: Color = p["col"]
		col.a = a
		var kind: String = str(p.get("kind", "dot"))
		var sz: float = float(p["size"]) * (0.45 + 0.55 * a)
		if theme.id == "sakura" and kind != "ice_shard":
			draw_circle(p.pos,sz*0.85,Color(1,0.67,0.87,a))
			draw_circle(p.pos+Vector2(sz*0.8,-sz*0.8),sz*0.64,Color(1,0.83,0.93,a))
		elif theme.id == "cyber":
			draw_line(p.pos,p.pos+Vector2(sz,-sz*1.4),col,2)
		elif theme.id == "sunset":
			draw_rect(Rect2(p.pos,Vector2.ONE*sz*1.6),col)
		elif kind == "sparkle":
			_draw_star(p["pos"], sz * 1.25, sz * 0.34, 4, float(p.get("rot", 0.0)), col)
		elif kind == "ice_shard" or kind == "shard":
			var rot: float = float(p.get("rot", 0.0))
			var pos: Vector2 = p["pos"]
			var pts := PackedVector2Array([
				pos + Vector2(cos(rot), sin(rot)) * sz,
				pos + Vector2(cos(rot + 2.1), sin(rot + 2.1)) * sz * 0.65,
				pos + Vector2(cos(rot + 4.3), sin(rot + 4.3)) * sz * 0.85,
			])
			draw_colored_polygon(pts, col)
		else:
			draw_circle(p["pos"], sz, col)

	if not _shaders_active_for_board():
		for txt in float_texts:
			var k: float = txt["t"] / txt["dur"]
			var a: float = 1.0 - pow(k, 2.2)
			var col: Color = txt["col"]
			col.a = a
			_draw_text_centered(txt["pos"] + Vector2(0, 2), txt["text"], txt["size"], Color(0, 0, 0, a * 0.65))
			_draw_text_centered(txt["pos"], txt["text"], txt["size"], col)

func _on_draw_bg_shader() -> void:
	if _white_px_tex == null or _bg_shader_layer == null:
		return
	_bg_shader_layer.draw_texture_rect(_white_px_tex, Rect2(Vector2.ZERO, viewport_sz), false, Color.WHITE)

func _on_draw_ice_shader() -> void:
	var visible_grid := _visible_grid()
	if motion.quality == 0:
		return
	if _ice_shader_layer == null or not _shaders_active_for_board():
		return
	var tex: Texture2D = gem_art.ice_overlay_texture if (gem_art != null and gem_art.ice_overlay_texture != null) else _white_px_tex
	if tex == null:
		return
	var origin: Vector2 = layout_offset + current_shake
	_ice_shader_layer.draw_set_transform(origin, 0.0, Vector2.ONE * layout_scale)
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			if visible_grid[y][x] == null:
				continue
			var cell: Dictionary = visible_grid[y][x]
			if bool(cell.get("stone", false)) or not bool(cell.get("ice", false)):
				continue
			var base_rect: Rect2 = _cell_rect(x, y)
			var hazard: int = int(cell.get("hazard", 0))
			var tremor := Vector2.ZERO
			if hazard > 0 and hazard <= 2:
				var amp: float = 1.1 if hazard == 1 else 0.6
				tremor = Vector2(sin(time_elapsed * 32.0 + base_rect.position.x) * amp, cos(time_elapsed * 36.0 + base_rect.position.y) * amp)
			var sx: float = float(cell.get("sx", 1.0))
			var sy: float = float(cell.get("sy", 1.0))
			var off := Vector2(float(cell.get("ox", 0.0)), float(cell.get("oy", 0.0)))
			var c: Vector2 = base_rect.get_center() + off + tremor
			var sz := Vector2(base_rect.size.x * sx, base_rect.size.y * sy)
			var r := Rect2(c - sz * 0.5, sz)
			var seed_v: float = fmod(float(x * 17 + y * 31) * 0.037, 1.0)
			var flash_v: float = clampf(float(cell.get("flash", 0.0)), 0.0, 1.0)
			_ice_shader_layer.draw_texture_rect(tex, r, false, Color(seed_v, flash_v, 1.0, 1.0))
	_ice_shader_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _on_draw_vfx_shader() -> void:
	var visible_grid := _visible_grid()
	if _vfx_shader_layer == null or not _shaders_active_for_board():
		return
	var origin: Vector2 = layout_offset + current_shake
	_vfx_shader_layer.draw_set_transform(origin, 0.0, Vector2.ONE * layout_scale)

	# 1. Subtle GPU Additive T3 Prism Star inner aura & Urgent Hazard heat glow!
	if _soft_glow_tex != null:
		for y in range(GRID_SIZE):
			for x in range(GRID_SIZE):
				if visible_grid[y][x] == null:
					continue
				var cell: Dictionary = visible_grid[y][x]
				if bool(cell.get("stone", false)):
					continue
				var tier_v: int = int(cell.get("tier", 1))
				var haz_v: int = int(cell.get("hazard", 0))
				if tier_v >= 3:
					var base_r: Rect2 = _cell_rect(x, y)
					var off := Vector2(float(cell.get("ox", 0.0)), float(cell.get("oy", 0.0)))
					var c: Vector2 = base_r.get_center() + off
					var pulse: float = 0.5 + 0.5 * sin(time_elapsed * 5.8 + float(x + y))
					var g_sz: float = CELL_SIZE * (0.86 + 0.08 * pulse)
					var tc: Color = _theme_color(int(cell["color"])).lightened(0.45)
					tc.a = 0.24 + 0.14 * pulse
					_vfx_shader_layer.draw_texture_rect(_soft_glow_tex, Rect2(c - Vector2(g_sz, g_sz) * 0.5, Vector2(g_sz, g_sz)), false, tc)
				if haz_v > 0 and haz_v <= 2:
					var base_r2: Rect2 = _cell_rect(x, y)
					var off2 := Vector2(float(cell.get("ox", 0.0)), float(cell.get("oy", 0.0)))
					var c2: Vector2 = base_r2.get_center() + off2
					var hp: float = 0.5 + 0.5 * sin(time_elapsed * 12.0)
					var g_sz2: float = CELL_SIZE * (0.94 + 0.12 * hp)
					_vfx_shader_layer.draw_texture_rect(_soft_glow_tex, Rect2(c2 - Vector2(g_sz2, g_sz2) * 0.5, Vector2(g_sz2, g_sz2)), false, Color(1.0, 0.28, 0.22, 0.22 + 0.24 * hp))

	# 2. Additive GPU Bomb Fireball & Color Nova Supernova bursts (with heat turbulence + prism edge dispersion!)
	for vb in vfx_bursts:
		if vb["t"] < 0.0:
			continue
		var tex_nm: String = str(vb["tex"])
		if not ui_icons.has(tex_nm) or ui_icons[tex_nm] == null:
			continue
		var tex_v: Texture2D = ui_icons[tex_nm]
		var k: float = clampf(vb["t"] / vb["dur"], 0.0, 1.0)
		var ease_out: float = 1.0 - pow(1.0 - k, 3.0)
		var sc: float = lerpf(float(vb["s0"]), float(vb["s1"]), ease_out)
		var a_v: float = clampf(k / 0.12, 0.0, 1.0) * (1.0 - pow(k, 2.2))
		var tint_v: Color = vb["tint"]
		# Avoid white clipping from simultaneous additive fireballs.
		tint_v.a *= a_v*clampf(2.0/sqrt(maxi(1,vfx_bursts.size())),0.36,0.88)
		var draw_sz: float = float(vb["size"]) * sc
		_vfx_shader_layer.draw_set_transform(origin + vb["pos"] * layout_scale, float(vb["rot"]), Vector2.ONE * layout_scale)
		_vfx_shader_layer.draw_texture_rect(tex_v, Rect2(-Vector2(draw_sz, draw_sz) * 0.5, Vector2(draw_sz, draw_sz)), false, tint_v)

	_vfx_shader_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _on_draw_shockwave_shader() -> void:
	if _shockwave_shader_layer == null or _white_px_tex == null or not _shaders_active_for_board() or refract_waves.is_empty():
		return
	var origin: Vector2 = layout_offset + current_shake
	_shockwave_shader_layer.draw_set_transform(origin, 0.0, Vector2.ONE * layout_scale)
	for rw in refract_waves:
		var k: float = clampf(rw["t"] / rw["dur"], 0.0, 1.0)
		var ease_k: float = 1.0 - pow(1.0 - k, 2.4)
		var fade: float = 1.0 - pow(k, 1.65)
		var quad_sz: float = float(rw["max_r"]) * 2.2
		var qr := Rect2(rw["pos"] - Vector2(quad_sz, quad_sz) * 0.5, Vector2(quad_sz, quad_sz))
		_shockwave_shader_layer.draw_texture_rect(_white_px_tex, qr, false, Color(ease_k, float(rw["strength"]), float(rw["chroma"]), fade))
	_shockwave_shader_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _on_draw_top_fx() -> void:
	if _top_fx_layer == null or not _shaders_active_for_board():
		return
	# 1. Crisp floating combat callouts above shockwaves & fireballs!
	_top_fx_layer.draw_set_transform(layout_offset + current_shake, 0.0, Vector2.ONE * layout_scale)
	for txt in float_texts:
		var k: float = txt["t"] / txt["dur"]
		var a: float = 1.0 - pow(k, 2.2)
		var col: Color = txt["col"]
		col.a = a
		var f: Font = font_bold
		var sz_f: int = int(txt["size"])
		var s: Vector2 = f.get_string_size(txt["text"], HORIZONTAL_ALIGNMENT_CENTER, -1, sz_f)
		var p_txt: Vector2 = txt["pos"]
		_top_fx_layer.draw_string(f, Vector2(p_txt.x - s.x * 0.5, p_txt.y + 2.0 + s.y * 0.28), txt["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, sz_f, Color(0, 0, 0, a * 0.65))
		_top_fx_layer.draw_string(f, Vector2(p_txt.x - s.x * 0.5, p_txt.y + s.y * 0.28), txt["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, sz_f, col)

	# 2. Dragged piece cleanly above Ice tiles & VFX!
	_top_fx_layer.draw_set_transform(layout_offset, 0.0, Vector2.ONE * layout_scale)
	if not drag_valid and dragging_slot != -1 and tray[dragging_slot] != null:
		var piece: Dictionary = tray[dragging_slot]
		var bounds: Vector2i = piece["bounds"]
		var total_w: float = float(bounds.x) * CELL_SIZE + float(maxi(0, bounds.x - 1)) * CELL_GAP
		var total_h: float = float(bounds.y) * CELL_SIZE + float(maxi(0, bounds.y - 1)) * CELL_GAP
		if not reduced_motion:
			_top_fx_layer.draw_set_transform(layout_offset+drag_pos*layout_scale,motion.tilt,Vector2.ONE*layout_scale*(0.90+0.1*motion.lift))
		var origin_p: Vector2 = (drag_pos if reduced_motion else Vector2.ZERO) - Vector2(total_w, total_h) * 0.5
		for c in piece["cells"]:
			var sh_r := Rect2(origin_p.x + c.x * STEP + 5.0, origin_p.y + c.y * STEP + 11.0, CELL_SIZE, CELL_SIZE)
			_top_fx_layer.draw_style_box(_get_static_box(Color(0.0, 0.0, 0.0, 0.34), 12), sh_r)
		var c_idx: int = int(piece["color"])
		var gem_tex: Texture2D = gem_art.gem_textures[c_idx] if (gem_art != null and c_idx < gem_art.gem_textures.size()) else null
		for c in piece["cells"]:
			var tr := Rect2(origin_p.x + c.x * STEP, origin_p.y + c.y * STEP, CELL_SIZE, CELL_SIZE)
			var ctr: Vector2 = tr.get_center()
			var s_v := Vector2(CELL_SIZE * 1.05, CELL_SIZE * 1.05)
			var rr := Rect2(ctr - s_v * 0.5, s_v)
			if gem_tex != null:
				_top_fx_layer.draw_texture_rect(gem_tex, rr, false, Color(1.0, 1.0, 1.0, 0.96))
			else:
				_top_fx_layer.draw_style_box(_get_static_box(_theme_color(c_idx), 10), rr)

	_top_fx_layer.draw_set_transform(layout_offset,0,Vector2.ONE*layout_scale)
	# 3. Stage intro & contextual tip banners cleanly on top!
	if stage_intro_timer > 0.01:
		var a_i: float = clampf(stage_intro_timer / 0.45, 0.0, 1.0) if stage_intro_timer < 0.45 else 1.0
		var g_col: Color = Color("FFD86B") if (is_daily_mode or is_challenge_stage) else _stage_goal_color()
		var card := Rect2(74, 366, 392, 134)
		_top_fx_layer.draw_style_box(_set_dyn_box(Color(0.08, 0.10, 0.18, 0.94 * a_i), 24, Color(g_col.r, g_col.g, g_col.b, a_i), 3), card)
		var header: String = ("DAILY: %s • %s" % [daily_goal_title, GameData.get_today_pretty()]) if is_daily_mode else ("CHALLENGE STAGE %d • 2x COINS!" % stage if is_challenge_stage else ("STAGE %d • STAR CHEST!" % stage if stage % 3 == 0 else "STAGE %d GOAL" % stage))
		var s1: Vector2 = font_bold.get_string_size(header, HORIZONTAL_ALIGNMENT_CENTER, -1, 14)
		_top_fx_layer.draw_string(font_bold, Vector2(VIEW_W * 0.5 - s1.x * 0.5, card.position.y + 28.0 + s1.y * 0.28), header, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(g_col.r, g_col.g, g_col.b, a_i))
		var verb: String = _stage_goal_banner_verb()
		var s2: Vector2 = font_bold.get_string_size(verb, HORIZONTAL_ALIGNMENT_CENTER, -1, 26)
		_top_fx_layer.draw_string(font_bold, Vector2(VIEW_W * 0.5 - s2.x * 0.5, card.position.y + 66.0 + s2.y * 0.28), verb, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(1, 1, 1, a_i))
		var hint: String = _stage_goal_hint()
		var s3: Vector2 = font_med.get_string_size(hint, HORIZONTAL_ALIGNMENT_CENTER, -1, 12)
		_top_fx_layer.draw_string(font_med, Vector2(VIEW_W * 0.5 - s3.x * 0.5, card.position.y + 102.0 + s3.y * 0.28), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.75, 0.82, 0.96, a_i))
	_top_fx_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_drag_guide() -> void:
	if hold_selecting or state != State.PLAYING or not first_move_guide or dragging_slot != -1 or tray[guide_slot] == null:
		return
	var piece: Dictionary = tray[guide_slot]
	var slot_c: Vector2 = _slot_rect(guide_slot).get_center()
	var target_mid: Vector2 = (_cell_center(guide_anchor.x, guide_anchor.y) + _cell_center(guide_anchor.x + 1, guide_anchor.y)) * 0.5
	var p_col: Color = _theme_color(piece["color"]).lightened(0.3)
	var pulse: float = 0.55 + 0.45 * sin(time_elapsed * 6.5)

	var tgt_rect := Rect2(BOARD_POS.x + guide_anchor.x * STEP - 2.0, BOARD_POS.y + guide_anchor.y * STEP - 2.0, CELL_SIZE * 2.0 + CELL_GAP + 4.0, CELL_SIZE + 4.0)
	_draw_dyn_box(tgt_rect, Color(p_col.r, p_col.g, p_col.b, 0.22 * pulse), 12, Color(1, 1, 1, 0.78 * pulse), 3)
	_draw_dyn_box(_cell_rect(2, 2).grow(1.0), Color(0, 0, 0, 0), 10, Color(p_col.r, p_col.g, p_col.b, 0.7 * pulse), 2)
	_draw_dyn_box(_cell_rect(3, 2).grow(1.0), Color(0, 0, 0, 0), 10, Color(p_col.r, p_col.g, p_col.b, 0.7 * pulse), 2)
	_draw_dyn_box(_slot_rect(guide_slot), Color(0, 0, 0, 0), 16, Color(1, 1, 1, 0.65 * pulse), 2)

	var cycle: float = fmod(time_elapsed * 0.68, 1.0)
	var travel: float = clampf(cycle / 0.72, 0.0, 1.0)
	var ease_t: float = travel * travel * (3.0 - 2.0 * travel)
	var ctrl: Vector2 = Vector2((slot_c.x + target_mid.x) * 0.5 - 38.0, (slot_c.y + target_mid.y) * 0.5)
	var pointer_pos: Vector2 = slot_c.lerp(ctrl, ease_t).lerp(ctrl.lerp(target_mid, ease_t), ease_t)

	for step_i in range(1, 10):
		var u: float = float(step_i) / 10.0
		var pt: Vector2 = slot_c.lerp(ctrl, u).lerp(ctrl.lerp(target_mid, u), u)
		draw_circle(pt, 3.0, Color(1, 1, 1, 0.25 + 0.35 * (1.0 - absf(u - ease_t))))

	var alpha_pt: float = 1.0 if cycle < 0.80 else (1.0 - (cycle - 0.80) / 0.20)
	draw_circle(pointer_pos, 22.0, Color(1, 1, 1, 0.22 * alpha_pt))
	draw_circle(pointer_pos, 13.0, Color(1, 1, 1, 0.92 * alpha_pt))
	draw_circle(pointer_pos, 6.0, Color(p_col.r, p_col.g, p_col.b, alpha_pt))

	var hint_pos := Vector2(118, 704)
	_draw_box(Rect2(hint_pos.x - 68.0, hint_pos.y - 13.0, 136.0, 26.0), Color(0.08, 0.10, 0.18, 0.92), 12, p_col, 1)
	_draw_text_centered(hint_pos, "DRAG UP TO FUSE", 12, Color.WHITE)

func _draw_goal_orbs() -> void:
	for ob in goal_orbs:
		var k: float = clampf(ob["t"] / ob["dur"], 0.0, 1.0)
		var ease_k: float = k * k * (3.0 - 2.0 * k)
		var mid: Vector2 = ob["from"].lerp(ob["to"], 0.5) + Vector2(-45.0, -30.0)
		var pos: Vector2 = ob["from"].lerp(mid, ease_k).lerp(mid.lerp(ob["to"], ease_k), ease_k)
		var col: Color = ob["col"]
		draw_circle(pos, 11.0 * (1.0 - k * 0.3), Color(col.r, col.g, col.b, 0.35))
		draw_circle(pos, 6.0, Color.WHITE)

func _draw_stage_intro_banner() -> void:
	var a: float = clampf(stage_intro_timer / 0.45, 0.0, 1.0) if stage_intro_timer < 0.45 else 1.0
	var g_col: Color = Color("FFD86B") if (is_daily_mode or is_challenge_stage) else _stage_goal_color()
	var card := Rect2(74, 366, 392, 134)
	_draw_dyn_box(card, Color(0.08, 0.10, 0.18, 0.94 * a), 24, Color(g_col.r, g_col.g, g_col.b, a), 3)
	var header: String = ("DAILY: %s • %s" % [daily_goal_title, GameData.get_today_pretty()]) if is_daily_mode else ("CHALLENGE STAGE %d • 2x COINS!" % stage if is_challenge_stage else ("STAGE %d • STAR CHEST!" % stage if stage % 3 == 0 else "STAGE %d GOAL" % stage))
	if replaying:
		header = "REPLAY   •   STAGE %d"%stage
	elif stage%10==0 and not is_daily_mode:
		header = "BOSS   •   STAGE %d   •   DOUBLE COINS"%stage
	_draw_text_centered(Vector2(VIEW_W * 0.5, card.position.y + 28.0), header, 14, Color(g_col.r, g_col.g, g_col.b, a))
	_draw_text_centered(Vector2(VIEW_W * 0.5, card.position.y + 66.0), _stage_goal_banner_verb(), 26, Color(1, 1, 1, a))
	_draw_text_centered(Vector2(VIEW_W * 0.5, card.position.y + 102.0), _stage_goal_hint(), 12, Color(0.75, 0.82, 0.96, a), false)

func _draw_modal_scrim() -> void:
	draw_rect(Rect2(-layout_offset / layout_scale, viewport_sz / layout_scale), Color(0.04, 0.05, 0.10, 0.78), true)

func _draw_title_overlay() -> void:
	Ui.home(self)

func _draw_stage_clear_overlay() -> void:
	Ui.results(self, true)

func _draw_game_over_overlay() -> void:
	Ui.results(self, false)

func _draw_pause_overlay() -> void:
	Ui.settings(self)

func _draw_refill_overlay() -> void:
	_draw_modal_scrim()
	var card := Rect2(64, 286, 412, 404)
	_draw_box(card, Color(0.10, 0.13, 0.22, 0.98), 28, Color("FFB02E"), 2)

	# Big 3D Nano Banana Power-Up Icon + Live Stock Counter!
	_draw_powerup_icon_by_kind(refill_target, Vector2(VIEW_W * 0.5, 336), 62.0)
	var cur_stock: int = _powerup_count(refill_target)
	var title_txt: String = ("OUT OF %s!" % refill_target.to_upper()) if cur_stock == 0 else ("%s STOCK: %d" % [refill_target.to_upper(), cur_stock])
	_draw_text_shadow(Vector2(VIEW_W * 0.5, 384), title_txt, 24, Color("FFE68A") if cur_stock == 0 else Color("7CFFCD"), true, 2.0)
	_draw_text_centered(Vector2(VIEW_W * 0.5, 412), {"smash":"Break one tile through ice","bomb":"Blast a 3 by 3 area and trigger specials","shuffle":"Choose a small, matching or line tray"}[refill_target], 13, Color("C2CEEE"), false)

	_draw_glossy_btn(BTN_REFILL_AD_RECT, Color("24C992"), 16, 4.5, Color("A4FFE1"), 2)
	_draw_text_shadow(BTN_REFILL_AD_RECT.get_center() + Vector2(0, -2.0), "+1 FREE  •  WATCH AD", 16, Color.WHITE, true, 1.5)

	# +1 Single Buy Button
	var can_1: bool = coins >= REFILL_COIN_COST and cur_stock < MAX_SMASH
	_draw_glossy_btn(BTN_REFILL_COIN_RECT, Color("3A335C") if can_1 else Color("212538"), 16, 4.5, Color("FFD86B") if can_1 else Color("4A5478"), 2 if can_1 else 1)
	_draw_text_shadow(Vector2(BTN_REFILL_COIN_RECT.get_center().x, BTN_REFILL_COIN_RECT.position.y + 20.0), "BUY  +1", 16, Color.WHITE if can_1 else Color("7D88AA"), true, 1.5)
	_draw_coin_icon(Vector2(BTN_REFILL_COIN_RECT.get_center().x - 24.0, BTN_REFILL_COIN_RECT.position.y + 42.0), 8.0)
	_draw_text_centered(Vector2(BTN_REFILL_COIN_RECT.get_center().x + 10.0, BTN_REFILL_COIN_RECT.position.y + 42.0), "%d C" % REFILL_COIN_COST, 13, Color("FFE68A") if can_1 else Color("7D88AA"))

	# +3 Bundle Buy Button (SAVE 15!)
	var can_3: bool = coins >= REFILL_PACK3_COST and cur_stock <= MAX_SMASH-3
	_draw_glossy_btn(BTN_REFILL_PACK3_RECT, Color("995814") if can_3 else Color("212538"), 16, 4.5, Color("FFE07D") if can_3 else Color("4A5478"), 2 if can_3 else 1)
	_draw_text_shadow(Vector2(BTN_REFILL_PACK3_RECT.get_center().x, BTN_REFILL_PACK3_RECT.position.y + 20.0), "BUY  +3", 16, Color.WHITE if can_3 else Color("7D88AA"), true, 1.5)
	_draw_coin_icon(Vector2(BTN_REFILL_PACK3_RECT.get_center().x - 26.0, BTN_REFILL_PACK3_RECT.position.y + 42.0), 8.0)
	_draw_text_centered(Vector2(BTN_REFILL_PACK3_RECT.get_center().x + 12.0, BTN_REFILL_PACK3_RECT.position.y + 42.0), "%d C" % REFILL_PACK3_COST, 13, Color("FFE68A") if can_3 else Color("7D88AA"))
	var sv_r := Rect2(BTN_REFILL_PACK3_RECT.position.x + BTN_REFILL_PACK3_RECT.size.x - 74.0, BTN_REFILL_PACK3_RECT.position.y - 11.0, 70.0, 22.0)
	_draw_box(sv_r, Color("FF5A79"), 10, Color("FFE07D"), 1)
	_draw_text_centered(sv_r.get_center(), "SAVE 15", 11, Color.WHITE)

	# Coin balance + quick link to Store Packs
	_draw_coin_icon(Vector2(174.0, BTN_REFILL_SHOP_RECT.get_center().y), 9.0)
	var bal_lbl: String = "YOU HAVE %d COINS" % coins if can_1 else "COINS: %d  •  GET MORE →" % coins
	_draw_text_centered(Vector2(VIEW_W * 0.5 + 14.0, BTN_REFILL_SHOP_RECT.get_center().y), bal_lbl, 13, Color("FFE68A") if can_1 else Color("7CF5FF"), not can_1)

	# Back / Done button
	var done_col: Color = Color("2385E6") if cur_stock > 0 else Color("2A3150")
	_draw_glossy_btn(BTN_REFILL_CLOSE_RECT, done_col, 15, 4.0, Color("A8D6FF") if cur_stock > 0 else Color("4A5785"), 2 if cur_stock > 0 else 1)
	_draw_text_shadow(BTN_REFILL_CLOSE_RECT.get_center() + Vector2(0, -2.0), "BACK TO GAME" if cur_stock > 0 else "NOT NOW", 15, Color.WHITE if cur_stock > 0 else Color("B8C4E8"), true, 1.5)

	if shop_toast_timer > 0.01:
		var tw: float = font_bold.get_string_size(shop_toast, HORIZONTAL_ALIGNMENT_CENTER, -1, 13).x + 28.0
		_draw_box(Rect2(VIEW_W * 0.5 - tw * 0.5, 704, tw, 32), Color("163B31"), 16, Color("2ED8A3"), 2)
		_draw_text_centered(Vector2(VIEW_W * 0.5, 720), shop_toast, 13, Color("7CFFCD"))

func _draw_shop_overlay() -> void:
	_draw_modal_scrim()
	_draw_box(Rect2(30, 86, 480, 788), Ui.INK, 30, Ui.EDGE, 2)
	_draw_text_left(Vector2(56, 145), "Shop", 32, Color.WHITE)
	_draw_coin_icon(Vector2(301, 135), 15.0)
	Ui.fit(self, Vector2(373, 135), Ui.number(coins), 21, 104, Ui.GOLD)
	_ui_button(BTN_SHOP_CLOSE_RECT, "×", 26)
	for i in range(2):
		var tab: Rect2 = [BTN_SHOP_TAB_ITEMS, BTN_SHOP_TAB_PACKS][i]
		_draw_box(tab, Ui.MINT if shop_tab == i else Ui.PANEL, 15)
		_draw_text_centered(tab.get_center(), ["Tools & worlds","Packs & ad removal"][i], 16, Ui.INK if shop_tab == i else Ui.SUB)
	if shop_tab == 0:
		var p_defs: Array = [
			{ "id": "smash", "name": "SMASH", "count": smash_count, "accent": Color("FFD86B") },
			{ "id": "bomb", "name": "BOMB 3x3", "count": bomb_count, "accent": Color("FF9C70") },
			{ "id": "shuffle", "name": "SMART SHUFFLE", "count": shuffle_count, "accent": Color("7CF5FF") },
		]
		for i in range(3):
			var pd: Dictionary = p_defs[i]
			var cr: Rect2 = _shop_powerup_card_rect(i)
			var acc: Color = pd["accent"]
			_draw_box(cr, Color("151B2E"), 18, Color(acc.r, acc.g, acc.b, 0.65), 2)
			_draw_powerup_icon_by_kind(pd["id"], Vector2(cr.get_center().x, cr.position.y + 42.0), 54.0)
			_draw_text_shadow(Vector2(cr.get_center().x, cr.position.y + 84.0), pd["name"], 14, Color.WHITE, true, 1.5)
			_draw_text_centered(Vector2(cr.get_center().x, cr.position.y + 106.0), "%d owned" % int(pd["count"]), 14, acc)

			var b1: Rect2 = _shop_powerup_btn1_rect(i)
			var can1: bool = coins >= REFILL_COIN_COST and pd.count < MAX_SMASH
			_draw_glossy_btn(b1, Color("2E3B66") if can1 else Color("1F2438"), 10, 3.0, acc if can1 else Color("3A4362"), 1)
			_draw_text_centered(b1.get_center() + Vector2(0, -1.0), "+1  •  %d C" % REFILL_COIN_COST, 15, Color.WHITE if can1 else Color("7782A6"))

			var b3: Rect2 = _shop_powerup_btn3_rect(i)
			var can3: bool = coins >= REFILL_PACK3_COST and pd.count <= MAX_SMASH-3
			_draw_glossy_btn(b3, Color("995814") if can3 else Color("1F2438"), 10, 3.5, Color("FFE07D") if can3 else Color("3A4362"), 2 if can3 else 1)
			_draw_text_shadow(b3.get_center() + Vector2(0, -1.5), "+3  •  %d C" % REFILL_PACK3_COST, 15, Color("FFF4C2") if can3 else Color("7782A6"), true, 1.0)

		_draw_text_left(Vector2(56, 512), "Worlds", 19, Color.WHITE)
		Ui.fit(self,Vector2(318,506),"Trial • %d Campaign clears left"%trial_left if trial_left else "Tap a world to preview or try",15,312,Ui.MINT)
		for i in range(GameData.THEMES.size()):
			var t: Dictionary = GameData.THEMES[i]
			var tr: Rect2 = _shop_theme_rect(i)
			var owned: bool = unlocked_themes.has(t["id"])
			var equipped: bool = (theme.id == t["id"])
			var bd: Color = Color("2ED8A3") if equipped else (Color("566699") if owned else Color("333D60"))
			_draw_box(tr, t["frame_bg"], 16, bd, 3 if equipped else 1)
			_draw_text_left(Vector2(tr.position.x + 14, tr.position.y + 26), t["name"], 15, Color.WHITE)
			for ci in range(5):
				draw_circle(Vector2(tr.position.x + 22 + ci * 20, tr.position.y + 52), 7.5, t["colors"][ci])
			var st_lbl: String = "TRIAL" if equipped and not owned else "EQUIPPED" if equipped else ("USE" if owned else ("%d C" % _world_price(t.id)))
			var st_col: Color = Color("7CFFCD") if equipped else (Color("96C8FF") if owned else Color("FFD86B"))
			_draw_text_centered(Vector2(tr.position.x + tr.size.x - 42, tr.position.y + 52), st_lbl, 12, st_col)

		_ui_button(BTN_TOOLKIT, "1 of each   •   %d C"%REFILL_PACK3_COST, 16)
		_ui_button(BTN_SHOP_GOTO_PACKS, "Coin packs", 16)
		if shop_toast_timer <= 0:
			Ui.fit(self,Vector2(270,815),"%d stars   •   15 / 30 stars save 10%% / 20%% on worlds"%_star_total(),15,420,Ui.GOLD)
	else:
		_draw_text_left(Vector2(56, 244), "Google Play purchases", 16, Ui.SUB, false)
		var pack_icons: Array[String] = ["noads", "chest", "coin", "coins_pile"]
		for i in range(Monetization.PRODUCTS.size()):
			var prod: Dictionary = Monetization.PRODUCTS[i]
			var pr: Rect2 = _shop_product_rect(i)
			var is_owned: bool = (prod["id"] == "remove_ads" and monet.remove_ads) or (prod["id"] == "starter_pack" and monet.starter_pack_owned)
			var acc: Color = prod["accent"]
			_draw_box(pr, Color("171D32"), 18, Color("2ED8A3") if is_owned else acc, 2)
			_draw_ui_icon(pack_icons[mini(i, pack_icons.size() - 1)], Vector2(pr.position.x + 34.0, pr.get_center().y), 46.0)
			_draw_text_left(Vector2(pr.position.x + 64, pr.position.y + 33), prod["title"], 17, Color.WHITE)
			_draw_text_left(Vector2(pr.position.x + 64, pr.position.y + 57), prod["subtitle"], 12, Color("B5C4EB"), false)
			var p_btn := Rect2(pr.position.x + pr.size.x - 98, pr.position.y + 20, 84, 44)
			_draw_glossy_btn(p_btn, Color("1B3830") if is_owned else acc, 12, 3.5)
			var disp_price: String = monet.get_display_price(prod["id"], prod["price"])
			_draw_text_centered(p_btn.get_center() + Vector2(0, -1.5), "OWNED" if is_owned else disp_price, 14, Color("7CFFCD") if is_owned else Color("0E1824"))

		_draw_box(BTN_RESTORE_RECT, Color("1D233A"), 14, Color("3A466E"), 1)
		_draw_text_centered(BTN_RESTORE_RECT.get_center(), "RESTORE PURCHASES", 14, Color("C8D4F5"))

	if shop_toast_timer > 0.01:
		var tw: float = font_bold.get_string_size(shop_toast, HORIZONTAL_ALIGNMENT_CENTER, -1, 14).x + 32.0
		_draw_box(Rect2(VIEW_W * 0.5 - tw * 0.5, 792, tw, 36), Color("163B31"), 18, Color("2ED8A3"), 2)
		_draw_text_centered(Vector2(VIEW_W * 0.5, 810), shop_toast, 14, Color("7CFFCD"))

func _draw_iap_confirm_overlay() -> void:
	_draw_modal_scrim()
	_draw_box(Rect2(64, 330, 412, 304), Color("13182A"), 26, Color("FFB02E"), 3)
	_draw_text_centered(Vector2(VIEW_W * 0.5, 372), "GOOGLE PLAY BILLING PREVIEW", 15, Color("FFD86B"))
	_draw_text_centered(Vector2(VIEW_W * 0.5, 410), "%s  (%s)" % [str(pending_iap_product.get("title", "")), str(pending_iap_product.get("price", ""))], 24, Color.WHITE)
	_draw_text_centered(Vector2(VIEW_W * 0.5, 446), "Real payments activate on Android Play Store.", 12, Color("A5B4DD"), false)
	_draw_text_centered(Vector2(VIEW_W * 0.5, 466), "Confirm only if you want to test granting this pack now.", 12, Color("8C99C2"), false)

	_draw_box(BTN_IAP_CONFIRM_RECT, Color("2ED8A3"), 16, Color("A4FFE1"), 2)
	_draw_text_centered(BTN_IAP_CONFIRM_RECT.get_center(), "CONFIRM TEST PURCHASE", 16, Color("0F241D"))

	_draw_box(BTN_IAP_CANCEL_RECT, Color("2A3150"), 16, Color("4A5785"), 1)
	_draw_text_centered(BTN_IAP_CANCEL_RECT.get_center(), "CANCEL", 16, Color("D2DCFF"))

func _draw_exit_confirm_overlay() -> void:
	_draw_modal_scrim()
	_draw_box(Rect2(72, 308, 396, 306), Color(0.10, 0.12, 0.21, 0.99), 28, Color("5A6BA3"), 2)
	_draw_ui_icon("veltro_mark", Vector2(VIEW_W * 0.5, 358), 52.0)
	_draw_text_centered(Vector2(VIEW_W * 0.5, 408), "LEAVE FUSEBLOCK?", 24, Color.WHITE)
	_draw_text_centered(Vector2(VIEW_W * 0.5, 440), "Your run and progress are safely saved.", 13, Color("A5B4DD"), false)

	_draw_glossy_btn(BTN_EXIT_STAY_RECT, Color("24C992"), 16, 4.5, Color("A4FFE1"), 2)
	_draw_text_shadow(BTN_EXIT_STAY_RECT.get_center() + Vector2(0, -1.5), "STAY & PLAY", 18, Color.WHITE, true, 1.5)

	_draw_glossy_btn(BTN_EXIT_QUIT_RECT, Color("8C2F47"), 16, 4.0, Color("FF8CA3"), 1)
	_draw_text_shadow(BTN_EXIT_QUIT_RECT.get_center() + Vector2(0, -1.5), "EXIT GAME", 16, Color("FFE4EA"), true, 1.2)

func _draw_confirm_reset_overlay() -> void:
	_draw_modal_scrim()
	_draw_box(Rect2(64, 304, 412, 314), Color(0.10, 0.12, 0.21, 0.99), 28, Color("FFB02E"), 2)
	var is_daily_rst: bool = (pending_reset_kind == "restart_daily")
	var hdr: String = "RESTART DAILY?" if is_daily_rst else ("START NEW RUN?" if pending_reset_kind == "new_classic" else "RESTART RUN?")
	var sub: String = "Your Endless board will restart. Campaign is safe." if endless else "Today's Daily puzzle will restart from move 1." if is_daily_rst else ("Current Stage %d progress will be wiped." % (saved_run_stage if pending_reset_kind == "new_classic" else stage))
	_draw_text_centered(Vector2(VIEW_W * 0.5, 368), hdr, 26, Color("FFE68A"))
	_draw_text_centered(Vector2(VIEW_W * 0.5, 414), sub, 14, Color("C2CEEE"), false)
	_draw_text_centered(Vector2(VIEW_W * 0.5, 440), "Your coins, themes & power-ups stay safe.", 13, Color("93A3CE"), false)

	_draw_glossy_btn(BTN_RESET_CANCEL_RECT, Color("24C992"), 16, 4.5, Color("A4FFE1"), 2)
	_draw_text_shadow(BTN_RESET_CANCEL_RECT.get_center() + Vector2(0, -1.5), "CANCEL", 18, Color.WHITE, true, 1.5)

	_draw_glossy_btn(BTN_RESET_CONFIRM_RECT, Color("B53B4E"), 16, 4.0, Color("FF9AA8"), 1)
	_draw_text_shadow(BTN_RESET_CONFIRM_RECT.get_center() + Vector2(0, -1.5), "YES, RESTART" if pending_reset_kind != "new_classic" else "YES, START NEW RUN", 16, Color.WHITE, true, 1.2)

func _draw_how_to_play_overlay() -> void:
	_draw_modal_scrim()
	_draw_box(Rect2(36, 126, 468, 710), Color(0.10, 0.13, 0.22, 0.99), 28, Color("5C7AC4"), 2)
	_draw_text_centered(Vector2(VIEW_W * 0.5, 174), "How to play", 28, Color.WHITE)
	_draw_text_centered(Vector2(VIEW_W * 0.5, 206), "Take your time. Timers count moves.", 13, Color("A8B7E0"), false)

	var cards: Array = [
		{ "y": 236.0, "col": Color("FFB02E"), "title": "1. Match colors", "line1": "Touch a matching gem already on the board.", "line2": "3+ create a Diamond. 5+ can create a Star.", "kind": "fuse" },
		{ "y": 362.0, "col": Color("2ED8A3"), "title": "2. Clear lines", "line1": "Fill a row or column to clear it.", "line2": "Clearing a T2 Diamond triggers a 3x3 BLAST!", "kind": "t2" },
		{ "y": 488.0, "col": Color("C59CFF"), "title": "3. Trigger a Color Nova", "line1": "Fuse a Prism Star or clear it in a line.", "line2": "All gems of that color light up and clear.", "kind": "t3" },
		{ "y": 614.0, "col": Color("70E8FF"), "title": "4. Ice and timers", "line1": "Fuse next to Ice to shatter its frost shield.", "line2": "Clear timers before zero to avoid stone.", "kind": "ice" },
	]
	if advanced_help:
		var details := [
			["HOLD • ONCE PER TRAY", "Tap Hold, then a piece to store or swap.", "The first deposit draws a replacement."],
			["FEVER • 5 MOVES AT x2", "Charge with fusions, clears and ice hits.", "First drop matches a nearby color."],
			["PAIR SPECIALS", "Fuse or detonate neighbors. Two Diamonds", "clear a cross. Two Stars clear all colors."],
			["CHAIN REACTIONS", "Star + Diamond blasts the Star's color.", "Pairs or 3 waves extend Fever up to twice."],
		]
		for i in range(cards.size()):
			cards[i].title = details[i][0]
			cards[i].line1 = details[i][1]
			cards[i].line2 = details[i][2]
			cards[i].kind = ["fuse", "flame", "t2", "t3"][i]
	_ui_button(REPLAY, "Practice", 16)
	_draw_box(HELP_TOGGLE, Color("243052"), 14, Color("6E90DD"), 1)
	_draw_text_centered(HELP_TOGGLE.get_center(), "Basics" if advanced_help else "Advanced tips", 14, Color("B8DEFF"))
	for cd in cards:
		var cr := Rect2(58.0, 231.0 + (float(cd["y"]) - 236.0) * 0.93, 424.0, 110.0)
		var acc: Color = cd["col"]
		_draw_box(cr, Color("161D33"), 18, Color(acc.r, acc.g, acc.b, 0.72), 2)
		var icon_r := Rect2(cr.position.x + 16.0, cr.position.y + 27.0, 56.0, 56.0)
		match str(cd["kind"]):
			"flame": _draw_ui_icon("flame", icon_r.get_center(), 52)
			"fuse":
				_draw_tile(Rect2(icon_r.position.x, icon_r.position.y + 12.0, 34, 34), 1, 1)
				_draw_tile(Rect2(icon_r.position.x + 22.0, icon_r.position.y + 6.0, 36, 36), 1, 2)
			"t2":
				_draw_tile(icon_r, 2, 2)
			"t3":
				_draw_tile(icon_r, 4, 3)
			"ice":
				_draw_tile(icon_r, 3, 1, 1.0, 0.0, 1.0, 1.0, 3, 8, true)
		_draw_text_left(Vector2(cr.position.x + 88.0, cr.position.y + 34.0), str(cd["title"]), 17, acc)
		_draw_text_left(Vector2(cr.position.x + 88.0, cr.position.y + 62.0), str(cd["line1"]), 14, Color.WHITE, false)
		_draw_text_left(Vector2(cr.position.x + 88.0, cr.position.y + 84.0), str(cd["line2"]), 14, Color("B5C4EB"), false)

	_ui_button(BTN_HOWTO_CLOSE_RECT, "Got it", 19, true)

func _draw_mock_ad_overlay() -> void:
	_draw_modal_scrim()
	var card := Rect2(76, 360, 388, 200)
	_draw_box(card, Color("13182A"), 24, Color("FFD86B"), 3)
	_draw_text_centered(Vector2(VIEW_W * 0.5, 406), monet.mock_ad_label, 17, Color("FFE68A"))
	_draw_text_centered(Vector2(VIEW_W * 0.5, 442), "AdMob Test Preview (live ads on Android build)", 12, Color("96A6D2"), false)
	var ratio: float = clampf(monet.mock_ad_timer / monet.mock_ad_duration, 0.0, 1.0)
	_draw_box(Rect2(114, 476, 312, 16), Color("0B0E1A"), 8)
	_draw_box(Rect2(116, 478, maxf(12.0, 308.0 * ratio), 12), Color("2ED8A3"), 6)
	_draw_text_centered(Vector2(VIEW_W * 0.5, 522), "Granting reward...", 13, Color("7CFFCD"), false)

func _ease_out_cubic(x: float) -> float:
	var c: float = clampf(x, 0.0, 1.0)
	var inv: float = 1.0 - c
	return 1.0 - inv * inv * inv

func _ease_out_back(x: float) -> float:
	var c: float = clampf(x, 0.0, 1.0)
	var c1: float = 1.15
	var c3: float = c1 + 1.0
	return 1.0 + c3 * pow(c - 1.0, 3.0) + c1 * pow(c - 1.0, 2.0)

func _ease_in_out_cubic(x: float) -> float:
	var c: float = clampf(x, 0.0, 1.0)
	return 4.0 * c * c * c if c < 0.5 else 1.0 - pow(-2.0 * c + 2.0, 3.0) * 0.5

func _draw_studio_splash() -> void:
	# Seamless handoff from project.godot's #0F131F boot_splash into a refined prismatic studio reveal.
	var fade_out_k: float = _ease_in_out_cubic((splash_t - 1.45) / 0.50)
	var master_a: float = clampf(1.0 - fade_out_k, 0.0, 1.0)
	if master_a <= 0.005:
		return

	# Full-viewport obsidian backdrop matching veltro_logo_512.png corner pixel exactly
	var bg_col := Color(0.0588, 0.0745, 0.1216, master_a)
	draw_rect(Rect2(-layout_offset / layout_scale, viewport_sz / layout_scale), bg_col, true)

	var center := Vector2(VIEW_W * 0.5, VIEW_H * 0.44)
	var emerge_k: float = _ease_out_cubic(splash_t / 0.46)
	var spring_k: float = _ease_out_back(splash_t / 0.62)
	var exit_push: float = 1.0 + fade_out_k * 0.045
	var float_y: float = (1.0 - emerge_k) * 16.0 + sin(splash_t * 2.5) * 2.4

	# Twin signature cyan (left) & warm amber-gold (right) ambient breathing halos
	var halo_k: float = _ease_out_cubic((splash_t - 0.04) / 0.65)
	var orbit_x: float = sin(splash_t * 1.8) * 6.0
	var cyan_c: Vector2 = center + Vector2(-46.0 + orbit_x, -6.0)
	var gold_c: Vector2 = center + Vector2(46.0 - orbit_x, -6.0)
	for step_i in range(4):
		var frac: float = float(step_i + 1) / 4.0
		var r_h: float = lerpf(42.0, 148.0, frac) * (0.85 + 0.15 * halo_k)
		var a_h: float = (1.0 - frac * 0.78) * 0.085 * halo_k * master_a
		draw_circle(cyan_c, r_h, Color(0.28, 0.88, 0.98, a_h))
		draw_circle(gold_c, r_h, Color(1.0, 0.72, 0.28, a_h))

	# Expanding crystalline halo ring synced with emblem emergence
	if splash_t >= 0.16 and splash_t <= 1.20:
		var rk: float = _ease_out_cubic((splash_t - 0.16) / 0.95)
		var ring_r: float = lerpf(36.0, 168.0, rk)
		var ring_a: float = sin(rk * PI) * 0.34 * master_a
		draw_arc(center, ring_r, PI * 0.5, PI * 1.5, 28, Color(0.45, 0.92, 1.0, ring_a), 2.0)
		draw_arc(center, ring_r, -PI * 0.5, PI * 0.5, 28, Color(1.0, 0.80, 0.38, ring_a), 2.0)

	# Crystal V Studio Emblem with organic spring settle + soft glow
	var logo_sz: float = 190.0 * lerpf(0.82, 1.0, spring_k) * exit_push
	var logo_c: Vector2 = center + Vector2(0.0, float_y)
	_draw_ui_icon("veltro_mark", logo_c, logo_sz, Color(1.0, 1.0, 1.0, emerge_k * master_a))

	# Star-apex ignition flare on the white 4-point star nested in the V (t = 0.32..1.35)
	if splash_t >= 0.30:
		var star_c: Vector2 = logo_c + Vector2(0.0, -logo_sz * 0.18)
		var sk: float = clampf((splash_t - 0.30) / 0.85, 0.0, 1.0)
		var flare_env: float = sin(sk * PI)
		var glint_r: float = lerpf(8.0, 34.0, flare_env) * exit_push
		var glint_rot: float = sk * 0.42
		if flare_env > 0.02:
			draw_circle(star_c, glint_r * 0.75, Color(0.88, 0.97, 1.0, flare_env * 0.24 * master_a))
			_draw_star(star_c, glint_r, glint_r * 0.20, 4, glint_rot, Color(1.0, 1.0, 1.0, flare_env * 0.88 * master_a))

		# Delicate cyan & gold crystalline motes rising gently from the V
		for m in splash_motes:
			var mt: float = splash_t - float(m["delay"])
			if mt <= 0.0 or mt > 1.15:
				continue
			var mk: float = mt / 1.15
			var drag_k: float = _ease_out_cubic(mk)
			var mp := star_c + Vector2(float(m["ox"]), float(m["oy"])) + Vector2(float(m["vx"]), float(m["vy"])) * drag_k
			var ma: float = sin(mk * PI) * 0.82 * master_a
			var mc: Color = m["col"]
			draw_circle(mp, float(m["sz"]) * (1.0 - mk * 0.35), Color(mc.r, mc.g, mc.b, ma))

	# Expanding cyan-to-gold hairline rule + tracked "VELTRO GAMES" typography
	if splash_t >= 0.36:
		var tk: float = _ease_out_cubic((splash_t - 0.36) / 0.56)
		var half_line: float = 68.0 * tk
		var rule_y: float = center.y + 114.0
		if half_line > 1.0:
			draw_line(Vector2(VIEW_W * 0.5 - half_line, rule_y), Vector2(VIEW_W * 0.5, rule_y), Color(0.42, 0.90, 1.0, 0.72 * tk * master_a), 2.0)
			draw_line(Vector2(VIEW_W * 0.5, rule_y), Vector2(VIEW_W * 0.5 + half_line, rule_y), Color(1.0, 0.78, 0.36, 0.72 * tk * master_a), 2.0)

		var title_str: String = "VELTRO GAMES"
		var tracking: float = lerpf(1.0, 5.2, tk)
		var f_sz: int = 20
		var total_w: float = 0.0
		var char_ws: Array[float] = []
		for i in range(title_str.length()):
			var ch: String = title_str.substr(i, 1)
			var cw: float = font_bold.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, f_sz).x
			char_ws.append(cw)
			total_w += cw + (tracking if i < title_str.length() - 1 else 0.0)
		var cur_x: float = VIEW_W * 0.5 - total_w * 0.5
		var text_y: float = rule_y + 34.0 + (1.0 - tk) * 9.0
		var txt_col := Color(0.95, 0.97, 1.0, tk * master_a)
		for i in range(title_str.length()):
			var ch: String = title_str.substr(i, 1)
			draw_string(font_bold, Vector2(cur_x, text_y), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, f_sz, txt_col)
			cur_x += char_ws[i] + tracking

		var sub_k: float = _ease_out_cubic((splash_t - 0.62) / 0.42)
		if sub_k > 0.01:
			_draw_text_centered(Vector2(VIEW_W * 0.5, rule_y + 58.0), "P R E S E N T S", 10, Color(0.62, 0.70, 0.88, sub_k * 0.85 * master_a), false)


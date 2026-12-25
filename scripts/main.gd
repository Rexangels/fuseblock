extends Node2D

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

# Tray layout (aligned on a crisp 3-column grid with the power-up belt)
const TRAY_Y: float = 768.0
const TRAY_H: float = 158.0
const TRAY_GAP: float = 12.0
const TRAY_SLOT_W: float = 156.0
const TRAY_START_X: float = (VIEW_W - (TRAY_SLOT_W * 3.0 + TRAY_GAP * 2.0)) * 0.5
const TRAY_PREVIEW_SCALE: float = 0.50

# Top HUD & Gameplay buttons
const BTN_SHOP_RECT: Rect2 = Rect2(350, 28, 114, 48)
const BTN_PAUSE_RECT: Rect2 = Rect2(470, 28, 48, 48)
const BTN_UNDO_RECT: Rect2 = Rect2(408, 678, 108, 36)
const BTN_SMASH_RECT: Rect2 = Rect2(24, 718, 156, 46)
const BTN_BOMB_RECT: Rect2 = Rect2(192, 718, 156, 46)
const BTN_SHUFFLE_RECT: Rect2 = Rect2(360, 718, 156, 46)
const GOAL_CARD_RECT: Rect2 = Rect2(24, 114, 354, 64)
const GOAL_CARD_FULL_RECT: Rect2 = Rect2(24, 114, 492, 64)
const BOUNTY_CARD_RECT: Rect2 = Rect2(388, 114, 128, 64)

# Overlay buttons (sized >= 48px tall for comfortable Android 48dp touch targets)
const BTN_TITLE_HELP_RECT: Rect2 = Rect2(56, 194, 126, 48)
const BTN_TITLE_EXIT_RECT: Rect2 = Rect2(394, 194, 90, 48)
const BTN_PLAY_RECT: Rect2 = Rect2(95, 434, 350, 62)
const BTN_DAILY_RECT: Rect2 = Rect2(95, 508, 350, 58)
const BTN_NEW_FROM_TITLE_RECT: Rect2 = Rect2(95, 578, 170, 52)
const BTN_SHOP_FROM_TITLE_RECT: Rect2 = Rect2(275, 578, 170, 52)
const BTN_SHOP_WIDE_TITLE_RECT: Rect2 = Rect2(95, 578, 350, 52)

const BTN_NEXT_STAGE_RECT: Rect2 = Rect2(115, 594, 310, 56)
const BTN_DOUBLE_COINS_RECT: Rect2 = Rect2(115, 530, 310, 52)
const BTN_SHARE_CLEAR_RECT: Rect2 = Rect2(130, 662, 280, 48)
const BTN_CLAIM_LOGIN_RECT: Rect2 = Rect2(115, 586, 310, 58)

const BTN_REVIVE_RECT: Rect2 = Rect2(95, 504, 350, 52)
const BTN_RETRY_RECT: Rect2 = Rect2(95, 568, 350, 52)
const BTN_GAMEOVER_MENU_RECT: Rect2 = Rect2(95, 632, 168, 50)
const BTN_SHARE_GAMEOVER_RECT: Rect2 = Rect2(277, 632, 168, 50)
const BTN_GAMEOVER_UNDO_RECT: Rect2 = Rect2(95, 692, 350, 48)

# Pause modal buttons (all >= 48px tall)
const BTN_SFX_TOGGLE_RECT: Rect2 = Rect2(82, 224, 118, 48)
const BTN_MUSIC_TOGGLE_RECT: Rect2 = Rect2(211, 224, 118, 48)
const BTN_HAP_TOGGLE_RECT: Rect2 = Rect2(340, 224, 118, 48)
const BTN_CB_TOGGLE_RECT: Rect2 = Rect2(82, 282, 376, 48)
const BTN_PAUSE_SHOP_RECT: Rect2 = Rect2(82, 340, 214, 50)
const BTN_PAUSE_HOWTO_RECT: Rect2 = Rect2(306, 340, 152, 50)
const BTN_RESUME_RECT: Rect2 = Rect2(82, 402, 376, 54)
const BTN_PAUSE_RESTART_RECT: Rect2 = Rect2(82, 468, 182, 50)
const BTN_PAUSE_MENU_RECT: Rect2 = Rect2(276, 468, 182, 50)
const BTN_PAUSE_EXIT_RECT: Rect2 = Rect2(82, 530, 376, 50)
const BTN_PRIVACY_RECT: Rect2 = Rect2(82, 592, 376, 48)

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
const BTN_SHOP_GOTO_PACKS: Rect2 = Rect2(84, 712, 372, 50)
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

enum State { TITLE, PLAYING, STAGE_CLEAR, GAME_OVER, PAUSED, SHOP, REFILL, DAILY_LOGIN, IAP_CONFIRM, EXIT_CONFIRM, CONFIRM_RESET, HOW_TO_PLAY }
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
var fever_active: bool = false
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
	session_count += 1
	monet.set_session_count(session_count)
	analytics.track("session_ready", {
		"session_num": session_count,
		"colorblind": 1 if colorblind_mode else 0,
		"remove_ads": 1 if monet.remove_ads else 0,
	})
	_save_profile_only()
	_apply_theme(theme_id)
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
	draw_set_transform(_cur_draw_origin + center, rot, Vector2.ONE)
	draw_texture_rect(tex, Rect2(-Vector2(size * 0.5, size * 0.5), Vector2(size, size)), false, tint)
	draw_set_transform(_cur_draw_origin, 0.0, Vector2.ONE)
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
	return state == State.PLAYING and not splash_active and (monet == null or not monet.mock_ad_active) and _ice_shader_mat != null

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

func _apply_theme(id: String) -> void:
	theme_id = id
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
			"x": randf_range(0.0, VIEW_W),
			"y": randf_range(0.0, VIEW_H),
			"sz": randf_range(2.2, 5.5),
			"spd": randf_range(16.0, 44.0),
			"ph": randf_range(0.0, TAU),
			"rot": randf_range(0.0, TAU),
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
	var ox: float = (viewport_sz.x - VIEW_W) * 0.5
	var safe_top_vp: float = 0.0
	var win_sz: Vector2i = DisplayServer.window_get_size()
	if win_sz.y > 0:
		var safe: Rect2i = DisplayServer.get_display_safe_area()
		safe_top_vp = float(safe.position.y) * (viewport_sz.y / float(win_sz.y))
	var oy: float = maxf(safe_top_vp, (viewport_sz.y - VIEW_H) * 0.5)
	layout_offset = Vector2(ox, oy)

func _to_game_pos(screen_pos: Vector2) -> Vector2:
	return screen_pos - layout_offset

func _is_live_run_state(st: int = -1) -> bool:
	var s: int = state if st < 0 else st
	return s == State.PLAYING or s == State.PAUSED or s == State.STAGE_CLEAR or s == State.REFILL or s == State.CONFIRM_RESET

func _persist_current_state() -> void:
	var active_st: int = return_state if (state == State.EXIT_CONFIRM or state == State.SHOP or state == State.HOW_TO_PLAY or state == State.IAP_CONFIRM or state == State.CONFIRM_RESET) else state
	if _is_live_run_state(active_st) and grid.size() == GRID_SIZE:
		if is_daily_mode:
			_save_daily_run()
		else:
			_save_classic_run()
	else:
		_save_profile_only()

func _return_to_title(save_current_run: bool = false) -> void:
	if save_current_run:
		if is_daily_mode:
			_save_daily_run()
		else:
			_save_classic_run()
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
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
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

func _handle_back_action() -> void:
	if splash_active:
		splash_t = maxf(splash_t, SPLASH_DUR - 0.35)
		return
	if monet != null and monet.is_ad_showing():
		return
	if state == State.EXIT_CONFIRM:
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
	elif state == State.TITLE or state == State.DAILY_LOGIN:
		_request_exit_confirm()

func _init_bg_orbs() -> void:
	bg_orbs = [
		{ "pos": Vector2(100, 200), "r": 180.0, "col": Color(0.24, 0.36, 0.95, 0.08), "spd": 0.45, "ph": 0.0 },
		{ "pos": Vector2(440, 520), "r": 210.0, "col": Color(0.95, 0.30, 0.50, 0.06), "spd": 0.35, "ph": 2.1 },
		{ "pos": Vector2(260, 840), "r": 190.0, "col": Color(0.18, 0.85, 0.62, 0.06), "spd": 0.40, "ph": 4.2 },
	]

func _load_save() -> void:
	var cfg: ConfigFile = SaveManager.load_config(SAVE_PATH)
	best_score = int(cfg.get_value("stats", "best_score", 0))
	best_stage = int(cfg.get_value("stats", "best_stage", 1))
	session_count = int(cfg.get_value("stats", "session_count", 0))
	has_fired_first_nova = bool(cfg.get_value("stats", "has_fired_first_nova", false))
	coins = int(cfg.get_value("economy", "coins", 25))
	smash_count = int(cfg.get_value("economy", "smash_count", 2))
	bomb_count = int(cfg.get_value("economy", "bomb_count", 2))
	shuffle_count = int(cfg.get_value("economy", "shuffle_count", 2))
	theme_id = str(cfg.get_value("economy", "theme_id", "midnight"))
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
	var today: String = GameData.get_today_key()
	var res: Dictionary = GameData.evaluate_login_streak(last_login_date, today, login_streak)
	if not bool(res["claimable"]):
		return
	login_streak = int(res["login_streak"])
	pending_login_reward = GameData.DAILY_REWARDS[clampi(login_streak - 1, 0, 6)]
	state = State.DAILY_LOGIN

func _claim_daily_login_bonus() -> void:
	if pending_login_reward.is_empty():
		state = State.TITLE
		return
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

func _serialize_tray() -> Array:
	var out: Array = []
	for i in range(3):
		if tray[i] == null:
			out.append(null)
		else:
			var pts: Array = []
			for c in tray[i]["cells"]:
				pts.append([c.x, c.y])
			out.append({ "cells": pts, "color": int(tray[i]["color"]) })
	return out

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
		"best_score": best_score,
		"best_stage": best_stage,
		"session_count": session_count,
		"has_fired_first_nova": has_fired_first_nova,
		"coins": coins,
		"smash_count": smash_count,
		"bomb_count": bomb_count,
		"shuffle_count": shuffle_count,
		"theme_id": theme_id,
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
		"is_challenge_stage": is_challenge_stage,
		"bounty_color": bounty_color,
		"combo": combo,
		"combo_grace": combo_grace,
		"fever_active": fever_active,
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
	}

func _save_profile_only() -> void:
	SaveManager.save_profile_only(SAVE_PATH, SAVE_TMP_PATH, _build_profile_dict())

func _save_classic_run() -> void:
	if is_daily_mode or grid.size() != GRID_SIZE:
		_save_profile_only()
		return
	has_saved_run = true
	saved_run_stage = stage
	SaveManager.save_classic_run(SAVE_PATH, SAVE_TMP_PATH, _build_profile_dict(), _build_run_dict())

func _clear_classic_run() -> void:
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
	fever_active = bool(cfg.get_value(section, "fever_active", false))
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
	run_start_ms = Time.get_ticks_msec()
	first_move_guide = false
	power_mode = PowerMode.NONE
	dragging_slot = -1
	snap_back = {}
	return true

func _resume_saved_run() -> bool:
	var cfg: ConfigFile = SaveManager.load_config(SAVE_PATH)
	if not SaveManager.has_active_classic_run(cfg):
		return false
	is_daily_mode = false
	if not _apply_loaded_run_section(cfg, "run"):
		return false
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

func _start_new_game() -> void:
	is_daily_mode = false
	state = State.PLAYING
	grid = _create_empty_grid()
	score = 0
	display_score = 0.0
	new_best_flag = false
	combo = 0
	combo_grace = 0
	fever_active = false
	fever_embers.clear()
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
	first_move_guide = true
	guide_slot = 0
	guide_anchor = Vector2i(4, 2)
	stage = 1
	is_challenge_stage = false
	last_stage_chest = false
	quiet_streak = 0
	run_turns = 0
	run_start_ms = Time.get_ticks_msec()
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
	fever_active = false
	fever_embers.clear()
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

func _setup_stage(s: int, show_intro: bool) -> void:
	stage = s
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
			stage_goal_target = 2 + int(s / 5)
		4:
			stage_goal_kind = "nova"
			stage_goal_target = 1 + int(s / 8)
	if show_intro:
		stage_intro_timer = 1.9
	# Seed Ice blocks for Ice stages or Challenge Stages!
	if stage_goal_kind == "ice":
		_spawn_ice_tiles(stage_goal_target + 1)
		_trigger_tip("ice", "FROZEN ICE! Fuse next to Ice or clear its line to shatter it!")
	if is_challenge_stage:
		var pat: Array = GameData.CHALLENGE_PATTERNS[(int(s / 5) - 1) % GameData.CHALLENGE_PATTERNS.size()]
		var spawned: int = 0
		for p in pat:
			if grid[p.y][p.x] == null and spawned < 5:
				_set_cell(p.x, p.y, randi() % GameData.COLORS.size(), 1, 0, true)
				spawned += 1
	# Seed countdown hazards starting on Stage 2+ (spawn on empty if board is sparse!)
	if s >= 2:
		var count: int = 2 if (stage_goal_kind == "defuse" or is_challenge_stage) else 1
		var timer_val: int = maxi(5, 9 - int(s / 2))
		if _tag_random_hazards(count, timer_val, stage_goal_kind == "defuse") > 0:
			_trigger_tip("hazard", "TIMER GEM! Clear or fuse # gems before 0 or they turn to Stone!")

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
		"fuse": return "FUSE GEMS  %d / %d" % [stage_goal_prog, stage_goal_target]
		"defuse": return "CLEAR TIMERS  %d / %d" % [stage_goal_prog, stage_goal_target]
		"ice": return "BREAK ICE  %d / %d" % [stage_goal_prog, stage_goal_target]
		"lines": return "CLEAR LINES  %d / %d" % [stage_goal_prog, stage_goal_target]
		"nova": return "MAKE NOVAS  %d / %d" % [stage_goal_prog, stage_goal_target]
	return "FUSE"

func _stage_goal_hint() -> String:
	match stage_goal_kind:
		"fuse": return "Join 3+ gems of the same color"
		"defuse": return "Clear timer gems before they turn to stone"
		"ice": return "Fuse beside ice or clear its line"
		"lines": return "Fill a row or column to clear it"
		"nova": return "Feed a Prism Star or clear its line"
	return ""

func _stage_goal_banner_verb() -> String:
	match stage_goal_kind:
		"fuse": return "MAKE %d COLOR FUSES" % stage_goal_target
		"defuse": return "CLEAR %d TIMER GEMS" % stage_goal_target
		"ice": return "CRACK %d ICE GEMS" % stage_goal_target
		"lines": return "CLEAR %d LINES" % stage_goal_target
		"nova": return "TRIGGER %d NOVA%s" % [stage_goal_target, "" if stage_goal_target == 1 else "S"]
	return ""

func _stage_goal_color() -> Color:
	match stage_goal_kind:
		"fuse": return Color("FFB02E")
		"defuse": return Color("FF785A")
		"ice": return Color("70E8FF")
		"lines": return Color("2ED8A3")
		"nova": return Color("C59CFF")
	return Color("2ED8A3")

func _spawn_goal_orb(from_pos: Vector2) -> void:
	goal_orbs.append({
		"from": from_pos,
		"to": Vector2(GOAL_CARD_RECT.position.x + 170.0, GOAL_CARD_RECT.get_center().y),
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
		var active_ice: int = 0
		for y in range(GRID_SIZE):
			for x in range(GRID_SIZE):
				if grid[y][x] != null and bool(grid[y][x].get("ice", false)):
					active_ice += 1
		if active_ice < remaining:
			_spawn_ice_tiles(remaining - active_ice)

func _advance_stage_progress(kind: String, amount: int, origin_pos: Vector2 = Vector2.ZERO) -> void:
	if amount <= 0 or stage_goal_kind != kind or state == State.STAGE_CLEAR:
		return
	stage_goal_prog = mini(stage_goal_target, stage_goal_prog + amount)
	goal_pulse = 1.0
	var src: Vector2 = origin_pos if origin_pos != Vector2.ZERO else Vector2(VIEW_W * 0.5, BOARD_POS.y + BOARD_W * 0.5)
	for i in range(mini(amount, 3)):
		_spawn_goal_orb(src + Vector2(randf_range(-18, 18), randf_range(-12, 12)))
	_spawn_float_text(Vector2(GOAL_CARD_RECT.position.x + 305.0, GOAL_CARD_RECT.position.y + 10.0), "+%d GOAL" % amount, _stage_goal_color(), 16)
	if stage_goal_prog >= stage_goal_target:
		_complete_stage()

func _complete_stage() -> void:
	stage_clear_num = stage
	if is_daily_mode:
		var today: String = GameData.get_today_key()
		var sr: Dictionary = GameData.evaluate_daily_streak_completion(
			daily_completed_date, today, daily_streak, streak_freezes, days_toward_freeze, MAX_STREAK_FREEZES
		)
		var sr_status: String = str(sr["status"])
		var already_claimed: bool = (sr_status == "already_done")
		last_daily_replay = already_claimed
		daily_completed_date = today
		daily_streak = int(sr["daily_streak"])
		streak_freezes = int(sr["streak_freezes"])
		days_toward_freeze = int(sr["days_toward_freeze"])
		last_daily_freeze_used = int(sr["freezes_consumed"])
		last_daily_freeze_earned = bool(sr["freeze_earned"])

		last_stage_bonus = 500
		last_stage_stones = 0
		score += last_stage_bonus
		if score > best_score:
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
			_spawn_burst(Vector2(randf_range(90.0, VIEW_W - 90.0), randf_range(260.0, 560.0)), _theme_color(ci), 14)
		dragging_slot = -1
		power_mode = PowerMode.NONE
		undo_snapshot = {}
		state = State.STAGE_CLEAR
		# Clear daily_run ONLY — NEVER touch saved classic [run]!
		_clear_daily_run()
		return

	var bonus: int = (250 + stage * 50) * (2 if is_challenge_stage else 1)
	last_stage_bonus = bonus
	last_stage_coins = (10 + stage * 2) * (2 if is_challenge_stage else 1)
	last_stage_coins_doubled = false
	last_stage_chest = (stage % 3 == 0)
	score += bonus
	coins += last_stage_coins
	if score > best_score:
		best_score = score
		new_best_flag = true

	if last_stage_chest:
		coins += 30
		last_stage_coins += 30
		# Grant +1 of whichever power-up is lowest so Bombs & Shuffles stay valuable!
		var p_txt: String = "+1 SMASH"
		if smash_count <= bomb_count and smash_count <= shuffle_count and smash_count < MAX_SMASH:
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
		_spawn_burst(Vector2(randf_range(90.0, VIEW_W - 90.0), randf_range(260.0, 560.0)), _theme_color(ci), 12)

	var cracked: int = 0
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			if cracked >= 2:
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
	_update_tray_fit()
	state = State.STAGE_CLEAR
	if monet != null:
		monet.track_rv_offer("double_stage_coins")
	_save_classic_run()

func _grant_charge_coin_bonus() -> void:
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
	return Rect2(TRAY_START_X + slot * (TRAY_SLOT_W + TRAY_GAP), TRAY_Y, TRAY_SLOT_W, TRAY_H)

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
	if total >= 4 and _r_float() < 0.62:
		var pick: int = _r_int(total)
		var acc: int = 0
		for c in range(GameData.COLORS.size()):
			acc += counts[c]
			if pick < acc:
				return c
	return _r_int(GameData.COLORS.size())

func _refill_tray() -> void:
	var any_fit: bool = false
	for i in range(3):
		var shape: Array[Vector2i] = GameData.pick_seeded_shape(daily_rng) if is_daily_mode else GameData.pick_stage_shape(stage)
		var color: int = _r_int(GameData.COLORS.size()) if is_daily_mode else _pick_smart_color()
		var bounds: Vector2i = GameData.get_bounds(shape)
		var fit: bool = _can_piece_fit_anywhere(grid, shape)
		if fit:
			any_fit = true
		tray[i] = {
			"cells": shape,
			"color": color,
			"bounds": bounds,
			"can_fit": fit,
			"scale": 0.05,
		}
	# Escalating tension curve (100% deterministic in Daily Mode via _r_float / _pick_smart_color!)
	var rescue_chance: float = 1.0 if stage <= 2 else (0.55 if stage <= 5 else 0.25)
	if not any_fit and _r_float() < rescue_chance:
		var fallbacks: Array = [
			[Vector2i(0, 0), Vector2i(1, 0)],
			[Vector2i(0, 0), Vector2i(0, 1)],
			[Vector2i(0, 0)],
		]
		for fb in fallbacks:
			if _can_piece_fit_anywhere(grid, fb):
				var arr: Array[Vector2i] = []
				for c in fb:
					arr.append(c)
				tray[1] = {
					"cells": arr,
					"color": _pick_smart_color(),
					"bounds": GameData.get_bounds(arr),
					"can_fit": true,
					"scale": 0.05,
				}
				break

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

func _evaluate_move(placed_cells: Array, color: int, mutate_real: bool) -> Dictionary:
	var g: Array = grid if mutate_real else _copy_grid(grid)
	var result: Dictionary = {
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

		if comp.size() >= 3:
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
			var defused_here: int = 0
			for cp in comp:
				var ct: int = int(g[cp.y][cp.x]["tier"])
				if ct > max_tier:
					max_tier = ct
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
			var is_overload: bool = new_tier > 3
			if is_overload:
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

	var to_clear: Dictionary = {}
	var clear_q: Array[Vector2i] = []
	for ry in full_rows:
		for x in range(GRID_SIZE):
			var pos := Vector2i(x, ry)
			if g[pos.y][pos.x] != null and not to_clear.has(pos):
				to_clear[pos] = true
				clear_q.append(pos)
	for cx in full_cols:
		for y in range(GRID_SIZE):
			var pos := Vector2i(cx, y)
			if g[pos.y][pos.x] != null and not to_clear.has(pos):
				to_clear[pos] = true
				clear_q.append(pos)
	for ov in overload_queue:
		if g[ov.y][ov.x] != null and not to_clear.has(ov):
			to_clear[ov] = true
			clear_q.append(ov)

	var processed_triggers: Dictionary = {}
	while clear_q.size() > 0:
		var pos: Vector2i = clear_q.pop_front()
		if g[pos.y][pos.x] == null:
			continue
		var tile: Dictionary = g[pos.y][pos.x]
		if bool(tile.get("stone", false)):
			continue
		var t_tier: int = tile["tier"]
		var t_color: int = tile["color"]

		if t_tier == 2 and not processed_triggers.has(pos):
			processed_triggers[pos] = true
			result["zap_sources"].append(pos)
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var nb := Vector2i(pos.x + dx, pos.y + dy)
					if _in_bounds(nb.x, nb.y) and g[nb.y][nb.x] != null and not to_clear.has(nb):
						to_clear[nb] = true
						clear_q.append(nb)
		elif t_tier == 3 and not processed_triggers.has(pos):
			processed_triggers[pos] = true
			result["nova_sources"].append(pos)
			if not result["nova_colors"].has(t_color):
				result["nova_colors"].append(t_color)
			for yy in range(GRID_SIZE):
				for xx in range(GRID_SIZE):
					var nb := Vector2i(xx, yy)
					if g[yy][xx] != null and not bool(g[yy][xx].get("stone", false)) and g[yy][xx]["color"] == t_color and not to_clear.has(nb):
						to_clear[nb] = true
						clear_q.append(nb)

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

	if mutate_real:
		result["cleared_info"] = []
		for pos in result["cleared_cells"]:
			if g[pos.y][pos.x] != null:
				if int(g[pos.y][pos.x].get("hazard", 0)) > 0:
					result["defused_count"] += 1
				result["cleared_info"].append({
					"pos": pos,
					"color": g[pos.y][pos.x]["color"],
					"tier": g[pos.y][pos.x]["tier"],
					"stone": bool(g[pos.y][pos.x].get("stone", false)),
				})
				g[pos.y][pos.x] = null

	return result

func _commit_move(slot: int, anchor: Vector2i) -> void:
	_capture_undo_snapshot()
	var piece: Dictionary = tray[slot]
	var placed_cells: Array[Vector2i] = []
	for c in piece["cells"]:
		placed_cells.append(Vector2i(anchor.x + c.x, anchor.y + c.y))
	var color: int = piece["color"]

	tray[slot] = null
	first_move_guide = false
	run_turns += 1
	sfx.drop()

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
		if combo >= FEVER_THRESHOLD and not fever_active:
			fever_active = true
			sfx.fever()
			board_flash_col = Color("FFD86B")
			board_flash_alpha = 0.72
			_spawn_float_text(Vector2(VIEW_W * 0.5, BOARD_POS.y + BOARD_W * 0.34), "FEVER MODE! x2 SCORE", Color("FFE68A"), 27)
			_spawn_shockwave(Vector2(VIEW_W * 0.5, BOARD_POS.y + BOARD_W * 0.5), Color("FFD86B"), 270.0, 0.55)
			shake_mag = maxf(shake_mag, 8.0)
	else:
		quiet_streak += 1
		if combo > 0 and combo_grace > 0:
			combo_grace -= 1
			_spawn_float_text(Vector2(VIEW_W * 0.5, 110.0), "COMBO HELD!", Color("96B5FF"), 14)
		else:
			combo = 0
			combo_grace = 0
			fever_active = false

	var fever_mult: float = 2.0 if fever_active else 1.0
	var charge_mult: int = 1 # Fever doubles score, not free coin inflation!
	var gained: int = placed_cells.size() * 5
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
				fly_tiles.append({
					"from": _cell_center(ab.x, ab.y),
					"to": anc_pos,
					"color": f["color"],
					"tier": maxi(1, int(f["new_tier"]) - 1),
					"t": 0.0,
					"dur": 0.19,
				})
			_spawn_shockwave(anc_pos, f_col, 78.0 + f["new_tier"] * 18.0, 0.36)
			if int(f["new_tier"]) >= 2:
				_spawn_refract_wave(anc_pos, 96.0 + float(f["new_tier"]) * 24.0, 0.34, 0.44, 0.55)
			_spawn_burst(anc_pos, f_col, 14 + f["new_tier"] * 4)
			_trigger_board_ripple(anc_pos, 6.5 + float(f["new_tier"]) * 2.0)
			var is_bounty: bool = _is_bounty_unlocked() and (int(f["color"]) == bounty_color)
			var bounty_mult: float = 2.0 if is_bounty else 1.0
			gained += int(round(absorbed_list.size() * 35 * int(f["new_tier"]) * chain_idx * fever_mult * bounty_mult))
			if _is_charge_unlocked():
				_grant_fuse_charge(absorbed_list.size() * charge_mult + (2 if is_bounty else 0))

			if is_bounty:
				_spawn_float_text(anc_pos + Vector2(0, -34), "BOUNTY x2!", _theme_color(bounty_color).lightened(0.45), 18)
				_rotate_bounty_color()

			if f["overload"]:
				_record_first_nova_if_needed()
				sfx.fuse(4)
				board_flash_col = Color.WHITE
				board_flash_alpha = 0.80
				_spawn_float_text(anc_pos + Vector2(0, -16), "OVERLOAD NOVA!", Color.WHITE, 25)
			elif bool(f.get("mega", false)):
				sfx.fuse(3)
				_spawn_float_text(anc_pos + Vector2(0, -16), "MEGA 5+ -> T3!", Color("FFE68A"), 24)
				_trigger_tip("t3", "PRISM STAR! Feed it or clear its line for a color Nova.")
			elif chain_idx >= 2:
				sfx.fuse(int(f["new_tier"]))
				_spawn_float_text(anc_pos + Vector2(0, -14), "CHAIN x%d!" % chain_idx, Color("FFE48A"), 24)
			else:
				sfx.fuse(int(f["new_tier"]))
				var gem_name: String = "DIAMOND FORMED!" if int(f["new_tier"]) == 2 else "PRISM STAR!"
				_spawn_float_text(anc_pos + Vector2(0, -12), gem_name, f_col.lightened(0.35), 21)
				if int(f["new_tier"]) == 2:
					_trigger_tip("t2", "DIAMOND! Clear its row or column for a 3x3 blast.")
				elif int(f["new_tier"]) >= 3:
					_trigger_tip("t3", "PRISM STAR! Feed it or clear its line for a color Nova.")
		shake_mag = maxf(shake_mag, 4.0 + float(fuses.size()) * 1.8)

	if cleared_info.size() > 0:
		var line_bonus: int = lines_count * lines_count * 100
		var cell_bonus: int = cleared_info.size() * 20
		var combo_mult: float = (1.0 + float(maxi(0, combo - 1)) * 0.35) * fever_mult
		if is_superfuse:
			combo_mult *= 1.5
			if _is_charge_unlocked():
				_grant_fuse_charge(2)
			board_flash_col = Color("FFE68A")
			board_flash_alpha = maxf(board_flash_alpha, 0.55)
			_spawn_float_text(Vector2(VIEW_W * 0.5, BOARD_POS.y + BOARD_W * 0.24), "SUPERFUSE! x1.5", Color("FFE68A"), 28)
		gained += int(round((line_bonus + cell_bonus) * combo_mult))

		for ci in cleared_info:
			var cp: Vector2 = _cell_center(ci["pos"].x, ci["pos"].y)
			var pcol: Color = Color("7F89A8") if bool(ci.get("stone", false)) else _theme_color(ci["color"])
			_spawn_burst(cp, pcol, 7 + ci["tier"] * 3)

		if lines_count > 0:
			sfx.line_clear(combo)
			for ry in res["completed_rows"]:
				_spawn_line_beam(
					Vector2(BOARD_POS.x, BOARD_POS.y + ry * STEP + CELL_SIZE * 0.5),
					Vector2(BOARD_POS.x + BOARD_W, BOARD_POS.y + ry * STEP + CELL_SIZE * 0.5),
					Color(1, 1, 1, 0.9), 26.0
				)
			for cx in res["completed_cols"]:
				_spawn_line_beam(
					Vector2(BOARD_POS.x + cx * STEP + CELL_SIZE * 0.5, BOARD_POS.y),
					Vector2(BOARD_POS.x + cx * STEP + CELL_SIZE * 0.5, BOARD_POS.y + BOARD_W),
					Color(1, 1, 1, 0.9), 26.0
				)

		for zs in zap_sources:
			var zp: Vector2 = _cell_center(zs.x, zs.y)
			_spawn_bomb_blast(zp, true)
			sfx.zap()
			_spawn_float_text(zp + Vector2(0, -22), "3x3 BLAST!", Color("FFE070"), 23)

		if nova_sources.size() > 0:
			total_novas += nova_sources.size()
			_record_first_nova_if_needed()
			sfx.nova()
			board_flash_col = Color("E8F4FF")
			board_flash_alpha = 0.78
			var fallback_col: int = int(res["nova_colors"][0]) if res["nova_colors"].size() > 0 else 0
			for ns in nova_sources:
				var np: Vector2 = _cell_center(ns.x, ns.y)
				var n_col: int = fallback_col
				for ci in cleared_info:
					if ci["pos"] == ns:
						n_col = int(ci["color"])
						break
				var nova_targets: Array[Vector2] = []
				for ci in cleared_info:
					var tp: Vector2 = _cell_center(ci["pos"].x, ci["pos"].y)
					if np.distance_to(tp) > 10.0 and (int(ci["color"]) == n_col or nova_sources.size() == 1):
						nova_targets.append(tp)
				_spawn_nova_burst(np, nova_targets, n_col)
			_spawn_float_text(Vector2(VIEW_W * 0.5, BOARD_POS.y + BOARD_W * 0.44), "COLOR NOVA!", Color.WHITE, 33)
			gained += int(round(nova_sources.size() * 250 * fever_mult))
			shake_mag = maxf(shake_mag, 10.5)
			hitstop_timer = maxf(hitstop_timer, 0.022)
		else:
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
		gained += defused_now * 90
		sfx.defuse()
		_spawn_float_text(center_pos + Vector2(0, -48), "DEFUSED +%d!" % (defused_now * 90), Color("7CFFCD"), 20)

	if ice_cracked.size() > 0:
		total_ice_cracked += ice_cracked.size()
		gained += ice_cracked.size() * 45
		sfx.ice_crack()
		for ic in ice_cracked:
			var ip: Vector2 = _cell_center(ic.x, ic.y)
			_spawn_ice_shatter(ip)
			_spawn_shockwave(ip, Color("80E8FF"), 62.0, 0.34)
		_spawn_float_text(center_pos + Vector2(0, -30), "ICE SHATTERED x%d!" % ice_cracked.size(), Color("99F2FF"), 19)

	_add_score(gained, center_pos + Vector2(0, 4))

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

	if run_turns == 1 and fuses.is_empty() and not is_daily_mode:
		_trigger_tip("first_move", "Try joining 3 matching gems to make a Diamond!")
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

	if tray[0] == null and tray[1] == null and tray[2] == null:
		_refill_tray()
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

func can_undo() -> bool:
	return not undo_used_this_run and not undo_snapshot.is_empty()

func _capture_undo_snapshot() -> void:
	if undo_used_this_run or grid.size() != GRID_SIZE:
		return
	undo_snapshot = {
		"grid": _serialize_grid(),
		"tray": _serialize_tray(),
		"score": score,
		"stage": stage,
		"stage_goal_kind": stage_goal_kind,
		"stage_goal_target": stage_goal_target,
		"stage_goal_prog": stage_goal_prog,
		"is_challenge_stage": is_challenge_stage,
		"bounty_color": bounty_color,
		"combo": combo,
		"combo_grace": combo_grace,
		"fever_active": fever_active,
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
	fever_active = bool(snap["fever_active"])
	best_combo = int(snap["best_combo"])
	total_fuses = int(snap["total_fuses"])
	total_novas = int(snap["total_novas"])
	total_defused = int(snap["total_defused"])
	total_ice_cracked = int(snap["total_ice_cracked"])
	fuse_charge = int(snap["fuse_charge"])
	quiet_streak = int(snap["quiet_streak"])
	run_turns = int(snap["run_turns"])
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
	if not _in_bounds(gx, gy):
		return
	var is_bomb: bool = (power_mode == PowerMode.BOMB)
	if is_bomb and bomb_count <= 0:
		return
	if not is_bomb and (smash_count <= 0 or grid[gy][gx] == null):
		return

	var to_clear: Dictionary = {}
	var q: Array[Vector2i] = []
	if is_bomb:
		var any_hit: bool = false
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var nb := Vector2i(gx + dx, gy + dy)
				if _in_bounds(nb.x, nb.y) and grid[nb.y][nb.x] != null:
					to_clear[nb] = true
					q.append(nb)
					any_hit = true
		if not any_hit:
			sfx.invalid()
			return
		_capture_undo_snapshot()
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
		to_clear[s_pos] = true
		q.append(s_pos)
		sfx.hammer()
		_spawn_shockwave(_cell_center(gx, gy), _theme_color(grid[gy][gx]["color"]), 86.0, 0.34)

	power_mode = PowerMode.NONE
	hover_hammer_cell = Vector2i(-1, -1)

	var done: Dictionary = {}
	var nova_hit: bool = false
	var defused_pw: int = 0
	while q.size() > 0:
		var pos: Vector2i = q.pop_front()
		if grid[pos.y][pos.x] == null or bool(grid[pos.y][pos.x].get("stone", false)):
			continue
		var t_tier: int = grid[pos.y][pos.x]["tier"]
		var t_color: int = grid[pos.y][pos.x]["color"]
		if t_tier == 2 and not done.has(pos):
			done[pos] = true
			_spawn_bomb_blast(_cell_center(pos.x, pos.y), true)
			sfx.zap()
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var nb := Vector2i(pos.x + dx, pos.y + dy)
					if _in_bounds(nb.x, nb.y) and grid[nb.y][nb.x] != null and not to_clear.has(nb):
						to_clear[nb] = true
						q.append(nb)
		elif t_tier == 3 and not done.has(pos):
			done[pos] = true
			nova_hit = true
			total_novas += 1
			sfx.nova()
			board_flash_col = Color("E8F4FF")
			board_flash_alpha = maxf(board_flash_alpha, 0.72)
			var nova_targets: Array[Vector2] = []
			for yy in range(GRID_SIZE):
				for xx in range(GRID_SIZE):
					var nb := Vector2i(xx, yy)
					if grid[yy][xx] != null and not bool(grid[yy][xx].get("stone", false)) and grid[yy][xx]["color"] == t_color:
						if nb != pos:
							nova_targets.append(_cell_center(xx, yy))
						if not to_clear.has(nb):
							to_clear[nb] = true
							q.append(nb)
			_spawn_nova_burst(_cell_center(pos.x, pos.y), nova_targets, t_color)
			_spawn_float_text(Vector2(VIEW_W * 0.5, BOARD_POS.y + BOARD_W * 0.44), "COLOR NOVA!", Color.WHITE, 33)
			hitstop_timer = maxf(hitstop_timer, 0.020)

	var count: int = 0
	var ice_pw: int = 0
	for pos in to_clear.keys():
		if grid[pos.y][pos.x] != null:
			var tile_c: Dictionary = grid[pos.y][pos.x]
			if bool(tile_c.get("ice", false)):
				ice_pw += 1
				if is_bomb:
					# Bomb melts Ice shield cleanly into a freed gem!
					tile_c["ice"] = false
					tile_c["flash"] = 0.85
					_spawn_burst(_cell_center(pos.x, pos.y), Color("99F0FF"), 10)
					continue
			if int(tile_c.get("hazard", 0)) > 0:
				defused_pw += 1
			var pcol: Color = Color("7F89A8") if bool(tile_c.get("stone", false)) else _theme_color(tile_c["color"])
			_spawn_burst(_cell_center(pos.x, pos.y), pcol, 10)
			grid[pos.y][pos.x] = null
			count += 1
	shake_mag = maxf(shake_mag, 10.0 if nova_hit else (8.0 if is_bomb else 5.5))
	_add_score(count * 25 + defused_pw * 90 + ice_pw * 45, _cell_center(gx, gy))
	if defused_pw > 0:
		total_defused += defused_pw
		_advance_stage_progress("defuse", defused_pw, _cell_center(gx, gy))
	if ice_pw > 0:
		total_ice_cracked += ice_pw
		sfx.ice_crack()
		_advance_stage_progress("ice", ice_pw, _cell_center(gx, gy))
	if nova_hit:
		_advance_stage_progress("nova", 1, _cell_center(gx, gy))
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

func _use_shuffle() -> void:
	if shuffle_count <= 0:
		_open_refill_modal("shuffle")
		return
	var had: Array[int] = []
	for i in range(3):
		if tray[i] != null:
			had.append(i)
	if had.is_empty():
		return
	_capture_undo_snapshot()
	shuffle_count -= 1
	power_mode = PowerMode.NONE
	_refill_tray()
	for i in range(3):
		if not had.has(i):
			tray[i] = null
	_update_tray_fit()
	sfx.pickup()
	_spawn_float_text(Vector2(VIEW_W * 0.5, TRAY_Y - 10.0), "SHUFFLED!", Color("7CF5FF"), 20)
	_check_game_over()
	if state == State.PLAYING:
		if is_daily_mode:
			_save_daily_run()
		else:
			_save_classic_run()

func _open_refill_modal(kind: String) -> void:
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
	if has_fired_first_nova:
		return
	has_fired_first_nova = true
	if analytics != null:
		var elapsed_sec: float = maxf(0.0, float(Time.get_ticks_msec() - run_start_ms) / 1000.0)
		analytics.track("first_nova_fired", {
			"elapsed_sec": snappedf(elapsed_sec, 0.01),
			"moves_taken": run_turns,
			"mode": "daily" if is_daily_mode else "classic",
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
			smash_count = mini(MAX_SMASH, smash_count + 1)
			state = return_state
			sfx.coin()
			_spawn_float_text(BTN_SMASH_RECT.get_center() + Vector2(0, -18), "+1 SMASH!", Color("FFD86B"), 20)
			_save_profile_only()
		"refill_bomb":
			bomb_count = mini(MAX_BOMB, bomb_count + 1)
			state = return_state
			sfx.coin()
			_spawn_float_text(BTN_BOMB_RECT.get_center() + Vector2(0, -18), "+1 BOMB!", Color("FF9C70"), 20)
			_save_profile_only()
		"refill_shuffle":
			shuffle_count = mini(MAX_SHUFFLE, shuffle_count + 1)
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
			smash_count = mini(MAX_SMASH, smash_count + 3)
			bomb_count = mini(MAX_BOMB, bomb_count + 3)
			shuffle_count = mini(MAX_SHUFFLE, shuffle_count + 3)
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

func _buy_powerup_with_coins(kind: String, qty: int, cost: int, from_shop: bool = false) -> bool:
	var cur: int = _powerup_count(kind)
	if cur >= MAX_SMASH:
		sfx.invalid()
		_show_shop_toast("%s AT MAX (%d)!" % [kind.to_upper(), MAX_SMASH])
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
	if kind == "smash":
		smash_count = mini(MAX_SMASH, smash_count + qty)
	elif kind == "bomb":
		bomb_count = mini(MAX_BOMB, bomb_count + qty)
	elif kind == "shuffle":
		shuffle_count = mini(MAX_SHUFFLE, shuffle_count + qty)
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
	var header: String = ("FUSEBLOCK • DAILY %s (%s)" % [GameData.get_today_pretty(), daily_goal_title]) if (is_daily_mode or is_daily_win) else ("FUSEBLOCK • STAGE %d" % stage)
	var line2: String = "Score: %d | Best Combo: x%d | Fuses: %d | Novas: %d" % [score, maxi(1, best_combo), total_fuses, total_novas]
	var streak_line: String = ("Daily Streak: %d day%s!\n" % [daily_streak, "" if daily_streak == 1 else "s"]) if daily_streak > 0 else ""
	var share_txt: String = "%s\n%s\n%sCan you beat my score? https://fuseblock.support-veltrogames.workers.dev/" % [header, line2, streak_line]
	DisplayServer.clipboard_set(share_txt)
	sfx.coin()
	_show_shop_toast("RESULT COPIED — READY TO SHARE!")

func _show_shop_toast(msg: String) -> void:
	shop_toast = msg
	shop_toast_timer = 2.2

func _has_any_powerup() -> bool:
	return smash_count > 0 or bomb_count > 0 or shuffle_count > 0

func _add_score(amount: int, pos: Vector2) -> void:
	score += amount
	score_pop = 1.0
	if amount >= 30:
		_spawn_float_text(pos, "+%d" % amount, Color(1, 1, 1, 0.95), 18 if amount < 150 else 23)
	if score > best_score:
		best_score = score
		new_best_flag = true

func _has_any_playable_move() -> bool:
	for i in range(3):
		if tray[i] != null and tray[i]["can_fit"]:
			return true
	return false

func _check_game_over() -> void:
	if _has_any_playable_move():
		return
	if _has_any_powerup():
		_spawn_float_text(Vector2(VIEW_W * 0.5, BOARD_POS.y + BOARD_W * 0.5), "USE A POWER-UP TO SAVE!", Color("FFD86B"), 22)
		return
	state = State.GAME_OVER
	dragging_slot = -1
	power_mode = PowerMode.NONE
	var metrics: Dictionary = _compute_board_metrics()
	if analytics != null:
		analytics.track("game_over", { "stage": stage, "score": score, "daily": 1 if is_daily_mode else 0 })
		analytics.track("run_end", {
			"mode": "daily" if is_daily_mode else "classic",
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
	for i in range(count):
		var ang: float = randf() * TAU
		var spd: float = randf_range(100.0, 330.0)
		particles.append({
			"pos": pos,
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"size": randf_range(4.0, 9.5),
			"col": col.lightened(randf_range(0.0, 0.38)),
			"life": randf_range(0.36, 0.68),
			"rot": randf_range(0.0, TAU),
			"vrot": randf_range(-10.0, 10.0),
			"kind": "shard" if (i % 2 == 0) else "dot",
		})

func _spawn_ice_shatter(pos: Vector2) -> void:
	for i in range(14):
		var ang: float = randf() * TAU
		var spd: float = randf_range(85.0, 290.0)
		particles.append({
			"pos": pos + Vector2(randf_range(-14, 14), randf_range(-14, 14)),
			"vel": Vector2(cos(ang), sin(ang)) * spd + Vector2(0, -55),
			"size": randf_range(5.5, 11.0),
			"col": Color("D8FAFF") if (i % 2 == 0) else Color("7AE6FF"),
			"life": randf_range(0.42, 0.76),
			"rot": randf_range(0.0, TAU),
			"vrot": randf_range(-14.0, 14.0),
			"kind": "ice_shard",
		})

func _spawn_shockwave(pos: Vector2, col: Color, max_r: float, dur: float) -> void:
	shockwaves.append({ "pos": pos, "col": col, "r": 10.0, "max_r": max_r, "t": 0.0, "dur": dur })

func _spawn_vfx_burst(pos: Vector2, tex_name: String, max_size: float, dur: float, tint: Color = Color.WHITE, rot_spd: float = 0.0, delay: float = 0.0, start_scale: float = 0.22, end_scale: float = 1.25) -> void:
	vfx_bursts.append({
		"pos": pos,
		"tex": tex_name,
		"size": max_size,
		"t": -delay,
		"dur": dur,
		"tint": tint,
		"rot": randf() * TAU,
		"rot_spd": rot_spd,
		"s0": start_scale,
		"s1": end_scale,
	})

func _spawn_lightning_arc(from_pos: Vector2, to_pos: Vector2, col: Color, dur: float = 0.42, width: float = 5.5) -> void:
	lightning_arcs.append({
		"a": from_pos,
		"b": to_pos,
		"col": col,
		"t": 0.0,
		"dur": dur,
		"w": width,
		"seed": randi(),
	})

func _spawn_refract_wave(pos: Vector2, max_r: float, dur: float, strength: float = 0.75, chroma: float = 0.5) -> void:
	refract_waves.append({
		"pos": pos,
		"max_r": max_r,
		"t": 0.0,
		"dur": dur,
		"strength": strength,
		"chroma": chroma,
	})

func _spawn_bomb_blast(center: Vector2, is_zap: bool = false) -> void:
	# Multi-layered studio Bomb / T2 3x3 blast: fiery Nano Banana shockwave + hot flash + refractive lens + ember sparks!
	var main_tint: Color = Color(1.0, 1.0, 0.80, 1.0) if is_zap else Color(1.0, 0.96, 0.88, 1.0)
	_spawn_vfx_burst(center, "fx_bomb_blast", 232.0, 0.48, main_tint, 1.55, 0.0, 0.24, 1.28)
	_spawn_vfx_burst(center, "fx_bomb_blast", 136.0, 0.20, Color(1.0, 1.0, 0.92, 0.95), -3.2, 0.0, 0.35, 1.05)
	_spawn_shockwave(center, Color("FF8C3B") if not is_zap else Color("FFE070"), 165.0, 0.44)
	_spawn_shockwave(center, Color("FFF2A6"), 112.0, 0.28)
	_spawn_refract_wave(center, 158.0 if is_zap else 188.0, 0.38 if is_zap else 0.44, 0.66 if is_zap else 0.82, 0.38)
	_trigger_board_ripple(center, 11.5)
	for i in range(22):
		var ang: float = randf() * TAU
		var spd: float = randf_range(135.0, 410.0)
		var p_col: Color = Color("FFF4B8") if (i % 3 == 0) else (Color("FFAA3B") if (i % 3 == 1) else Color("FF5436"))
		particles.append({
			"pos": center + Vector2(cos(ang), sin(ang)) * randf_range(4.0, 18.0),
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"size": randf_range(4.2, 10.5),
			"col": p_col,
			"life": randf_range(0.32, 0.62),
			"rot": randf_range(0.0, TAU),
			"vrot": randf_range(-14.0, 14.0),
			"kind": "sparkle" if (i % 4 == 0) else ("shard" if (i % 2 == 0) else "dot"),
		})

func _spawn_nova_burst(origin_pos: Vector2, target_positions: Array, col_idx: int) -> void:
	# Cinematic Color Nova Fuse: prismatic supernova + counter-rotating prism star + forked plasma lightning + target flares!
	var base_col: Color = _theme_color(col_idx)
	var bright_col: Color = base_col.lightened(0.35)
	_spawn_vfx_burst(origin_pos, "fx_nova_burst", 350.0, 0.72, Color.WHITE, 1.10, 0.0, 0.18, 1.42)
	_spawn_vfx_burst(origin_pos, "fx_nova_burst", 215.0, 0.46, Color(bright_col.r, bright_col.g, bright_col.b, 0.92), -2.25, 0.0, 0.28, 1.18)
	_spawn_shockwave(origin_pos, Color.WHITE, 310.0, 0.56)
	_spawn_shockwave(origin_pos, bright_col, 245.0, 0.46)
	_spawn_shockwave(origin_pos, Color("A8F5FF"), 172.0, 0.34)
	_spawn_refract_wave(origin_pos, 265.0, 0.60, 0.92, 0.90)
	_trigger_board_ripple(origin_pos, 14.0)

	var arc_limit: int = mini(target_positions.size(), 16)
	for idx in range(arc_limit):
		var tp: Vector2 = target_positions[idx]
		if origin_pos.distance_to(tp) > 10.0:
			_spawn_lightning_arc(origin_pos, tp, bright_col, 0.42, 5.8)
			if idx < 14:
				var stagger: float = 0.03 + float(idx % 5) * 0.022
				_spawn_vfx_burst(tp, "fx_nova_burst", 96.0, 0.36, bright_col, 2.4, stagger, 0.25, 1.15)
				_spawn_shockwave(tp, Color.WHITE, 52.0, 0.30)

	for i in range(28):
		var ang: float = randf() * TAU
		var spd: float = randf_range(90.0, 370.0)
		var sp_col: Color = Color.WHITE if (i % 3 == 0) else (bright_col if (i % 3 == 1) else Color("A8F7FF"))
		particles.append({
			"pos": origin_pos + Vector2(cos(ang), sin(ang)) * randf_range(6.0, 24.0),
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"size": randf_range(5.5, 11.5),
			"col": sp_col,
			"life": randf_range(0.45, 0.85),
			"rot": randf_range(0.0, TAU),
			"vrot": randf_range(-10.0, 10.0),
			"kind": "sparkle" if (i % 2 == 0) else "shard",
		})

func _spawn_line_beam(a: Vector2, b: Vector2, col: Color, width: float) -> void:
	beams.append({ "a": a, "b": b, "col": col, "w": width, "t": 0.0, "dur": 0.28 })

func _spawn_float_text(pos: Vector2, text: String, col: Color, size: int) -> void:
	float_texts.append({ "pos": pos, "text": text, "col": col, "size": size, "t": 0.0, "dur": 0.92 })

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_handle_go_back_request()
		return
	if monet.is_ad_showing():
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var pos: Vector2 = _to_game_pos(get_local_mouse_position())
		if event.pressed:
			_on_press(pos)
		else:
			_on_release(pos)
	elif event is InputEventMouseMotion:
		var pos: Vector2 = _to_game_pos(get_local_mouse_position())
		_on_move(pos)

func _on_press(pos: Vector2) -> void:
	if splash_active:
		if splash_t >= 0.35:
			splash_t = maxf(splash_t, SPLASH_DUR - 0.32)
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
				_start_new_game()
				stage_intro_timer = 1.9
		return

	if state == State.HOW_TO_PLAY:
		if BTN_HOWTO_CLOSE_RECT.has_point(pos):
			state = return_state
			sfx.button()
		return

	if state == State.DAILY_LOGIN:
		if BTN_CLAIM_LOGIN_RECT.has_point(pos):
			_claim_daily_login_bonus()
		return

	if state == State.TITLE:
		if BTN_TITLE_EXIT_RECT.has_point(pos):
			_request_exit_confirm()
			return
		if BTN_TITLE_HELP_RECT.has_point(pos):
			return_state = State.TITLE
			state = State.HOW_TO_PLAY
			sfx.button()
			return
		if BTN_PLAY_RECT.has_point(pos):
			if has_saved_run and _resume_saved_run():
				return
			_start_new_game()
			stage_intro_timer = 1.9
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
		if (is_daily_mode or last_stage_chest) and BTN_SHARE_CLEAR_RECT.has_point(pos):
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
				_check_game_over()
		return

	if state == State.GAME_OVER:
		if not revived_this_run and BTN_REVIVE_RECT.has_point(pos):
			monet.show_rewarded("revive", "SECOND CHANCE REVIVE")
			return
		if can_undo() and BTN_GAMEOVER_UNDO_RECT.has_point(pos):
			monet.show_rewarded("undo_move", "UNDO LAST MOVE")
			return
		if BTN_RETRY_RECT.has_point(pos):
			if is_daily_mode:
				_start_daily_challenge(true)
			else:
				_start_new_game()
				stage_intro_timer = 1.9
			return
		if BTN_GAMEOVER_MENU_RECT.has_point(pos):
			_return_to_title(false)
			return
		if BTN_SHARE_GAMEOVER_RECT.has_point(pos):
			_share_result(false)
			return
		return

	if state == State.PAUSED:
		if BTN_RESUME_RECT.has_point(pos):
			state = State.PLAYING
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
		elif BTN_PAUSE_SHOP_RECT.has_point(pos):
			return_state = State.PAUSED
			state = State.SHOP
			sfx.button()
		elif BTN_PAUSE_HOWTO_RECT.has_point(pos):
			return_state = State.PAUSED
			state = State.HOW_TO_PLAY
			sfx.button()
		elif BTN_PAUSE_RESTART_RECT.has_point(pos):
			pending_reset_kind = "restart_daily" if is_daily_mode else "restart_classic"
			return_state = State.PAUSED
			state = State.CONFIRM_RESET
			sfx.button()
		elif BTN_PAUSE_MENU_RECT.has_point(pos):
			_return_to_title(true)
		elif BTN_PAUSE_EXIT_RECT.has_point(pos):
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

	# Playing HUD buttons
	if BTN_SHOP_RECT.has_point(pos):
		return_state = State.PLAYING
		power_mode = PowerMode.NONE
		dragging_slot = -1
		state = State.SHOP
		sfx.button()
		return

	if BTN_PAUSE_RECT.has_point(pos):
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
		if bomb_count > 0:
			power_mode = PowerMode.NONE if power_mode == PowerMode.BOMB else PowerMode.BOMB
			dragging_slot = -1
			sfx.pickup()
		else:
			_open_refill_modal("bomb")
		return

	if BTN_SHUFFLE_RECT.has_point(pos):
		_use_shuffle()
		return

	if can_undo() and BTN_UNDO_RECT.has_point(pos):
		power_mode = PowerMode.NONE
		dragging_slot = -1
		if monet != null:
			monet.track_rv_offer("undo_move")
		monet.show_rewarded("undo_move", "UNDO LAST MOVE")
		return

	if power_mode != PowerMode.NONE:
		var hc: Vector2i = _screen_to_cell(pos)
		if _in_bounds(hc.x, hc.y):
			_use_powerup_at(hc.x, hc.y)
			return
		power_mode = PowerMode.NONE
		return

	for i in range(3):
		if tray[i] != null and _slot_rect(i).has_point(pos):
			dragging_slot = i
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
				elif coins >= int(t["price"]):
					coins -= int(t["price"])
					unlocked_themes.append(tid)
					_apply_theme(tid)
					sfx.stage_clear()
					_show_shop_toast("UNLOCKED: " + t["name"].to_upper())
					_save_profile_only()
				else:
					sfx.invalid()
					_show_shop_toast("NEED %d MORE COINS" % (int(t["price"]) - coins))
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
	return Rect2(54.0 + i * 147.0, 244.0, 138.0, 214.0)

func _shop_powerup_btn1_rect(i: int) -> Rect2:
	var cr: Rect2 = _shop_powerup_card_rect(i)
	return Rect2(cr.position.x + 10.0, cr.position.y + 126.0, cr.size.x - 20.0, 34.0)

func _shop_powerup_btn3_rect(i: int) -> Rect2:
	var cr: Rect2 = _shop_powerup_card_rect(i)
	return Rect2(cr.position.x + 10.0, cr.position.y + 166.0, cr.size.x - 20.0, 38.0)

func _shop_theme_rect(i: int) -> Rect2:
	var col_i: int = i % 2
	var row_i: int = int(i / 2)
	return Rect2(54.0 + col_i * 222.0, 502.0 + row_i * 94.0, 210.0, 82.0)

func _shop_product_rect(i: int) -> Rect2:
	return Rect2(54.0, 258.0 + i * 96.0, 432.0, 82.0)

func _on_move(pos: Vector2) -> void:
	if state != State.PLAYING:
		return
	if power_mode != PowerMode.NONE:
		hover_hammer_cell = _screen_to_cell(pos)
		return
	if dragging_slot != -1:
		_update_drag(pos)

func _on_release(pos: Vector2) -> void:
	if state != State.PLAYING or dragging_slot == -1:
		return
	_update_drag(pos)
	var slot: int = dragging_slot
	dragging_slot = -1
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
	drag_pos = pointer_pos + Vector2(0.0, lift)
	var piece_px: Vector2 = Vector2(bounds.x * CELL_SIZE + (bounds.x - 1) * CELL_GAP, bounds.y * CELL_SIZE + (bounds.y - 1) * CELL_GAP)
	var top_left: Vector2 = drag_pos - piece_px * 0.5
	var fx: float = (top_left.x - BOARD_POS.x) / STEP
	var fy: float = (top_left.y - BOARD_POS.y) / STEP
	var snap: Dictionary = find_best_snap_anchor(grid, piece["cells"], fx, fy)
	drag_anchor = snap["anchor"]
	drag_valid = bool(snap["valid"])
	if drag_valid:
		var placed: Array[Vector2i] = []
		for c in piece["cells"]:
			placed.append(Vector2i(drag_anchor.x + c.x, drag_anchor.y + c.y))
		preview = _evaluate_move(placed, piece["color"], false)
	else:
		preview = {}

func _process(delta: float) -> void:
	_update_layout_offset()
	time_elapsed += delta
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
	if tip_timer > 0.0:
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

	if fever_active and state == State.PLAYING and fever_embers.size() < 26 and randf() < delta * 18.0:
		fever_embers.append({
			"pos": Vector2(randf_range(BOARD_POS.x, BOARD_POS.x + BOARD_W), BOARD_POS.y + BOARD_W + 6.0),
			"spd": randf_range(45.0, 110.0),
			"r": randf_range(2.5, 5.5),
			"life": randf_range(1.2, 2.2),
			"col": Color("FFD86B") if randf() < 0.6 else Color("FF78A8"),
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
		if theme_id == "sakura":
			ap["x"] = fmod(float(ap["x"]) + delta * 18.0 + VIEW_W, VIEW_W)
			ap["y"] = fmod(float(ap["y"]) + delta * float(ap["spd"]) * 0.75 + VIEW_H, VIEW_H)
			ap["rot"] = float(ap["rot"]) + delta * 1.4
		elif theme_id == "sunset" or theme_id == "cyber":
			ap["y"] = fmod(float(ap["y"]) - delta * float(ap["spd"]) * 0.8 + VIEW_H, VIEW_H)
		else:
			ap["ph"] = float(ap["ph"]) + delta * 2.4

	# Tight, critically-damped elastic pop (snappy settle in ~0.18s — zero wide sideways wobble!)
	var dt_c: float = minf(delta, 0.033)
	var damp: float = exp(-24.0 * dt_c)
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			if grid[y][x] != null:
				var cell: Dictionary = grid[y][x]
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
			particles.remove_at(i_p)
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
		current_shake = Vector2(randf_range(-shake_mag, shake_mag), randf_range(-shake_mag, shake_mag))
	else:
		current_shake = Vector2.ZERO

	_fever_blend = lerpf(_fever_blend, 1.0 if (fever_active and state == State.PLAYING) else 0.0, minf(1.0, delta * 3.5))
	if _bg_shader_mat != null:
		_bg_shader_mat.set_shader_parameter("u_time", time_elapsed)
		_bg_shader_mat.set_shader_parameter("u_fever", _fever_blend)
	if _ice_shader_mat != null:
		_ice_shader_mat.set_shader_parameter("u_time", time_elapsed)
	if _vfx_shader_mat != null:
		_vfx_shader_mat.set_shader_parameter("u_time", time_elapsed)

	var board_fx_on: bool = _shaders_active_for_board()
	if _bg_shader_layer != null:
		_bg_shader_layer.visible = _bg_shader_mat != null
		if _bg_shader_layer.visible:
			_bg_shader_layer.queue_redraw()
	if _ice_shader_layer != null:
		_ice_shader_layer.visible = board_fx_on
		if board_fx_on:
			_ice_shader_layer.queue_redraw()
	if _vfx_shader_layer != null:
		_vfx_shader_layer.visible = board_fx_on
		if board_fx_on:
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
			txt["pos"].y -= 52.0 * delta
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
	var gloss := Rect2(face.position.x + 6.0, face.position.y + 3.0, face.size.x - 12.0, maxf(5.0, face.size.y * 0.36))
	_draw_box(gloss, Color(1.0, 1.0, 1.0, 0.20), maxi(3, radius - 4))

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
	if ice and alpha > 0.8 and not _shaders_active_for_board():
		if gem_art != null and gem_art.ice_overlay_texture != null:
			draw_texture_rect(gem_art.ice_overlay_texture, r, false)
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
	if _bg_shader_mat == null:
		if gem_art != null and gem_art.backdrop_texture != null:
			draw_texture_rect(gem_art.backdrop_texture, Rect2(Vector2.ZERO, viewport_sz), false)
		else:
			draw_rect(Rect2(Vector2.ZERO, viewport_sz), theme["bg"], true)

	if theme_id == "cyber":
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
	elif theme_id == "sakura":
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
	elif theme_id == "sunset":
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

	var shake: Vector2 = current_shake

	_cur_draw_origin = layout_offset
	draw_set_transform(_cur_draw_origin, 0.0, Vector2.ONE)
	_draw_hud()

	_cur_draw_origin = layout_offset + shake
	draw_set_transform(_cur_draw_origin, 0.0, Vector2.ONE)
	_draw_board()
	_draw_effects()

	_cur_draw_origin = layout_offset
	draw_set_transform(_cur_draw_origin, 0.0, Vector2.ONE)
	_draw_charge_bar()
	_draw_tray()
	_draw_goal_orbs()
	_draw_drag_guide()
	if not _shaders_active_for_board():
		_draw_dragged_piece()
		if state == State.PLAYING and stage_intro_timer > 0.01:
			_draw_stage_intro_banner()
		elif state == State.PLAYING and tip_timer > 0.01:
			_draw_contextual_tip_banner()

	match state:
		State.TITLE: _draw_title_overlay()
		State.DAILY_LOGIN: _draw_daily_login_overlay()
		State.STAGE_CLEAR: _draw_stage_clear_overlay()
		State.GAME_OVER: _draw_game_over_overlay()
		State.PAUSED: _draw_pause_overlay()
		State.REFILL: _draw_refill_overlay()
		State.SHOP: _draw_shop_overlay()
		State.IAP_CONFIRM:
			_draw_shop_overlay()
			_draw_iap_confirm_overlay()
		State.EXIT_CONFIRM:
			if return_state == State.PAUSED:
				_draw_pause_overlay()
			elif return_state == State.DAILY_LOGIN:
				_draw_daily_login_overlay()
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
				_draw_title_overlay()
			_draw_how_to_play_overlay()

	if monet.mock_ad_active:
		_draw_mock_ad_overlay()

	if splash_active:
		_draw_studio_splash()

	_cur_draw_origin = Vector2.ZERO
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_hud() -> void:
	# Best score card (left) with glossy bevel + golden Crown!
	var best_r := Rect2(24, 28, 128, 54)
	_draw_glossy_btn(best_r, theme["card_bg"].lightened(0.08), 16, 4.0, theme["card_border"].lightened(0.12), 1)
	_draw_crown_icon(Vector2(best_r.position.x + 24.0, best_r.position.y + 25.0), Color("FFD86B"))
	_draw_text_centered(Vector2(best_r.position.x + 78.0, best_r.position.y + 15.0), "BEST", 12, Color("A5B4DE"), false)
	_draw_text_shadow(Vector2(best_r.position.x + 78.0, best_r.position.y + 36.0), str(best_score), 18, Color("FFE48A"))

	# Main score (center) — chunky ExtraBold with soft drop shadow!
	var s_scale: float = 1.0 + score_pop * 0.16
	var s_txt: String = str(int(round(display_score)))
	var s_size: int = int(round(42.0 * s_scale))
	_draw_text_shadow(Vector2(VIEW_W * 0.5, 50), s_txt, s_size, Color.WHITE, true, 3.0)
	if combo >= 1 and state == State.PLAYING:
		var pill_col: Color = Color("FFD86B") if fever_active else (Color("7CF5FF") if combo >= 2 else Color("9EB0DC"))
		var grace_txt: String = "  • HOLD" if (combo_grace > 0 and combo >= 2) else ""
		var lbl: String = ("FEVER x2 • COMBO x%d" % combo) if fever_active else ("COMBO x%d%s" % [combo, grace_txt])
		var extra_w: float = 20.0 if fever_active else 0.0
		var pw: float = font_bold.get_string_size(lbl, HORIZONTAL_ALIGNMENT_CENTER, -1, 13).x + 26.0 + extra_w
		var pr := Rect2(VIEW_W * 0.5 - pw * 0.5, 81.0, pw, 25.0)
		_draw_box(pr, Color("3A280A") if fever_active else Color("141B30"), 12, pill_col, 2 if fever_active else 1)
		if fever_active:
			_draw_ui_icon("flame", Vector2(pr.position.x + 15.0, pr.get_center().y - 1.0), 20.0)
			_draw_text_shadow(pr.get_center() + Vector2(8.0, 0.0), lbl, 13, pill_col, true, 1.5)
		else:
			_draw_text_shadow(pr.get_center(), lbl, 13, pill_col, true, 1.5)

	# Glossy Coin + Shop pill (top-right) with bright emerald '+' badge!
	_draw_glossy_btn(BTN_SHOP_RECT, theme["card_bg"].lightened(0.08), 16, 4.0, Color("F5A623"), 1)
	_draw_coin_icon(Vector2(BTN_SHOP_RECT.position.x + 20.0, BTN_SHOP_RECT.get_center().y - 1.0), 10.0)
	_draw_text_shadow(Vector2(BTN_SHOP_RECT.position.x + 60.0, BTN_SHOP_RECT.get_center().y - 1.0), str(coins), 16, Color("FFE68A"))
	var plus_c := Vector2(BTN_SHOP_RECT.position.x + BTN_SHOP_RECT.size.x - 15.0, BTN_SHOP_RECT.get_center().y - 1.0)
	draw_circle(plus_c, 10.0, Color("2ED8A3"))
	_draw_text_centered(plus_c, "+", 15, Color("0D241C"))

	# Glossy 3D Settings / Pause Gear button (48x48)
	_draw_glossy_btn(BTN_PAUSE_RECT, theme["card_bg"].lightened(0.12), 14, 4.0, theme["card_border"].lightened(0.18), 1)
	_draw_gear_icon(BTN_PAUSE_RECT.get_center() + Vector2(0, -1.5), Color("E0E8FF"))

	# BIG 3D Glossy Goal Card (expands full-width on Stage 1 before Bounty unlocks on Stage 2!)
	var show_bounty: bool = _is_bounty_unlocked()
	var g_rect: Rect2 = GOAL_CARD_RECT if show_bounty else GOAL_CARD_FULL_RECT
	var g_col: Color = _stage_goal_color()
	var g_base: Color = theme["card_bg"].lightened(0.08)
	var g_bd: Color = g_col.lightened(0.25) if goal_pulse > 0.05 else Color(g_col.r, g_col.g, g_col.b, 0.85)
	if goal_pulse > 0.05:
		_draw_dyn_box(g_rect, g_base.lerp(g_col.darkened(0.45), goal_pulse * 0.55), 18, g_bd, 2)
	else:
		_draw_glossy_btn(g_rect, g_base, 18, 4.0, g_bd, 2)

	var sb_rect := Rect2(g_rect.position.x + 9.0, g_rect.position.y + 7.0, 68.0, 46.0)
	var is_chest_stg: bool = (not is_daily_mode and stage % 3 == 0)
	_draw_glossy_btn(sb_rect, Color("6B4D14") if is_chest_stg else Color("2E3E78"), 12, 3.0, Color("FFD86B") if is_chest_stg else Color("5C76CC"), 1)
	var stg_top_lbl: String = "DAILY" if is_daily_mode else ("CHEST" if is_chest_stg else ("2x STG" if is_challenge_stage else "STAGE"))
	_draw_text_centered(Vector2(sb_rect.get_center().x, sb_rect.position.y + 12.0), stg_top_lbl, 11, Color("FFE68A") if (is_chest_stg or is_challenge_stage or is_daily_mode) else Color("C4D4FF"), false)
	_draw_text_shadow(Vector2(sb_rect.get_center().x, sb_rect.position.y + 30.0), "!" if is_daily_mode else str(stage), 20, Color.WHITE, true, 1.5)

	var tx: float = g_rect.position.x + 88.0
	var tw: float = g_rect.size.x - 102.0
	_draw_text_shadow(Vector2(tx + tw * 0.5, g_rect.position.y + 15.0), _stage_goal_title(), 16, Color.WHITE, true, 1.5)
	var gp_ratio: float = clampf(display_goal_prog / float(maxi(1, stage_goal_target)), 0.0, 1.0)
	var gp_bg := Rect2(tx, g_rect.position.y + 27.0, tw, 14.0)
	_draw_box(gp_bg, Color("0D1120"), 7, Color("293252"), 1)
	if gp_ratio > 0.01:
		var fill_w: float = maxf(16.0, (gp_bg.size.x - 4.0) * gp_ratio)
		var fill_r := Rect2(gp_bg.position.x + 2.0, gp_bg.position.y + 2.0, fill_w, 10.0)
		_draw_box(fill_r, g_col, 5)
		_draw_box(Rect2(fill_r.position.x + 3.0, fill_r.position.y + 1.5, maxf(6.0, fill_r.size.x - 6.0), 3.5), Color(1, 1, 1, 0.35), 2)
	_draw_text_centered(Vector2(tx + tw * 0.5, g_rect.position.y + 51.0), _stage_goal_hint(), 12, Color("C2D0F5"), false)

	# 3D Glossy Rotating Color Bounty Card (introduced cleanly from Stage 2+ / Daily Mode)
	if show_bounty:
		var b_col: Color = _theme_color(bounty_color)
		_draw_glossy_btn(BOUNTY_CARD_RECT, theme["card_bg"].lightened(0.08), 18, 4.0, b_col, 2)
		_draw_text_centered(Vector2(BOUNTY_CARD_RECT.get_center().x, BOUNTY_CARD_RECT.position.y + 14.0), "BOUNTY", 12, Color("C8D4F5"), false)
		var gem_r := Rect2(BOUNTY_CARD_RECT.get_center().x - 38.0, BOUNTY_CARD_RECT.position.y + 25.0, 28.0, 28.0)
		if gem_art != null and bounty_color < gem_art.gem_textures.size():
			draw_texture_rect(gem_art.gem_textures[bounty_color], gem_r, false)
		else:
			draw_circle(gem_r.get_center(), 11.0, b_col)
		_draw_text_shadow(Vector2(BOUNTY_CARD_RECT.get_center().x + 17.0, BOUNTY_CARD_RECT.position.y + 38.0), "x2", 21, b_col.lightened(0.40), true, 1.5)

func _draw_board() -> void:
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
		_draw_box(BOARD_FRAME_RECT, theme["frame_bg"], 22, theme["frame_border"].lightened(0.18), 3)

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
			if grid[y][x] != null:
				var cell: Dictionary = grid[y][x]
				var sx: float = float(cell.get("sx", 1.0))
				var sy: float = float(cell.get("sy", 1.0))
				var off := Vector2(float(cell.get("ox", 0.0)), float(cell.get("oy", 0.0)))
				if bool(cell.get("stone", false)):
					_draw_stone_tile(_cell_rect(x, y), cell["flash"], sx, sy, off)
				else:
					_draw_tile(_cell_rect(x, y), cell["color"], cell["tier"], 1.0, cell["flash"], sx, sy, int(cell.get("hazard", 0)), int(cell.get("hazard_max", 8)), bool(cell.get("ice", false)), off)

	if drag_valid and dragging_slot != -1:
		var piece: Dictionary = tray[dragging_slot]
		for c in piece["cells"]:
			_draw_tile(_cell_rect(drag_anchor.x + c.x, drag_anchor.y + c.y), piece["color"], 1, 0.48, 0.10, 0.96, 0.96)

		var pulse2: float = 0.55 + 0.45 * sin(time_elapsed * 12.0)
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

		var badge: String = ""
		var b_col: Color = Color.WHITE
		if preview["nova_sources"].size() > 0:
			badge = "COLOR NOVA!"
		elif preview["fuses"].size() > 0 and preview["fuses"][0]["overload"]:
			badge = "OVERLOAD NOVA!"
		elif preview["fuses"].size() > 0 and preview["cleared_cells"].size() > 0:
			badge = "SUPERFUSE! x1.5"
			b_col = Color("FFE68A")
		elif preview["zap_sources"].size() > 0:
			badge = "3x3 BLAST!"
			b_col = Color("FFE070")
		elif preview["lines_count"] >= 4:
			badge = "QUAD CLEAR!"
			b_col = Color("FF9CE6")
		elif preview["lines_count"] == 3:
			badge = "TRIPLE CLEAR!"
			b_col = Color("FFE48A")
		elif preview["lines_count"] == 2:
			badge = "DOUBLE CLEAR!"
			b_col = Color("A8FFCF")
		elif preview["fuses"].size() >= 1 and bool(preview["fuses"][0].get("mega", false)):
			badge = "MEGA 5+ -> T3!"
			b_col = Color("FFE68A")
		elif preview["fuses"].size() >= 2:
			badge = "CHAIN FUSE!"
			b_col = Color("FFE48A")
		elif preview["fuses"].size() == 1:
			badge = "FUSE -> T%d!" % int(preview["fuses"][0]["new_tier"])
			b_col = _theme_color(preview["fuses"][0]["color"]).lightened(0.4)
		elif preview["lines_count"] == 1:
			badge = "CLEAR!"
			b_col = Color("A8FFCF")

		var goal_hits: int = 0
		if stage_goal_kind == "fuse": goal_hits = preview["fuses"].size()
		elif stage_goal_kind == "defuse": goal_hits = int(preview.get("defused_count", 0))
		elif stage_goal_kind == "ice": goal_hits = preview.get("ice_cracked_cells", []).size()
		elif stage_goal_kind == "lines": goal_hits = int(preview["lines_count"])
		elif stage_goal_kind == "nova": goal_hits = preview["nova_sources"].size()

		if badge != "":
			var top_c: Vector2 = _cell_center(drag_anchor.x, drag_anchor.y) + Vector2(CELL_SIZE * 0.4, -CELL_SIZE * 0.92)
			top_c.x = clampf(top_c.x, 108.0, VIEW_W - 108.0)
			top_c.y = maxf(BOARD_POS.y + 16.0, top_c.y)
			if goal_hits > 0:
				badge = "%s  •  GOAL +%d!" % [badge, goal_hits]
			var bw: float = font_bold.get_string_size(badge, HORIZONTAL_ALIGNMENT_CENTER, -1, 14).x + 24.0
			_draw_dyn_box(Rect2(top_c.x - bw * 0.5, top_c.y - 13.0, bw, 26.0), Color(0.06, 0.08, 0.14, 0.94), 13, b_col, 2)
			_draw_text_centered(top_c, badge, 14, b_col)

	if board_flash_alpha > 0.01:
		var bf: Color = board_flash_col
		bf.a = clampf(board_flash_alpha * 0.35, 0.0, 0.4)
		_draw_dyn_box(BOARD_FRAME_RECT, bf, 20)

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
	# Progressive HUD disclosure: Coin Charge appears from Stage 3+ (or Daily); 1-per-run UNDO pill appears when available!
	var show_charge: bool = _is_charge_unlocked()
	var show_undo: bool = state == State.PLAYING and can_undo()
	if show_charge:
		var bar_x: float = 24.0
		var bar_y: float = 682.0
		var bar_w: float = 374.0 if show_undo else 492.0
		var bar_h: float = 28.0
		_draw_box(Rect2(bar_x, bar_y, bar_w, bar_h), Color("0F1324"), 12, theme["frame_border"].lightened(0.12), 1)
		var ratio: float = clampf(float(fuse_charge) / float(FUSE_CHARGE_GOAL), 0.0, 1.0)
		if ratio > 0.01:
			var fw: float = maxf(18.0, (bar_w - 6.0) * ratio)
			var fr := Rect2(bar_x + 3.0, bar_y + 3.0, fw, bar_h - 6.0)
			_draw_box(fr, Color("FFB82E"), 9)
			_draw_box(Rect2(fr.position.x + 4.0, fr.position.y + 1.5, maxf(8.0, fr.size.x - 8.0), 6.0), Color(1, 1, 1, 0.35), 3)
		_draw_text_shadow(Vector2(bar_x + bar_w * 0.5, bar_y + bar_h * 0.5), "COIN CHARGE %d/%d (+5C)" % [fuse_charge, FUSE_CHARGE_GOAL], 12, Color.WHITE, true, 1.5)

	if show_undo:
		_draw_glossy_btn(BTN_UNDO_RECT, Color("1F4A73"), 12, 3.0, Color("7CF5FF"), 2)
		_draw_text_shadow(BTN_UNDO_RECT.get_center() + Vector2(0, -1.5), "UNDO • AD", 12, Color("E8FBFF"), true, 1.2)

	var stuck_save: bool = state == State.PLAYING and not _has_any_playable_move() and _has_any_powerup()

	# 1. SMASH — Glossy 3D Amber Pill with 3D Hammer Icon & Corner Count Badge!
	var s_active: bool = (power_mode == PowerMode.SMASH)
	var s_base: Color = Color("D98C16") if s_active else (Color("5E4316") if smash_count > 0 else Color("232638"))
	_draw_glossy_btn(BTN_SMASH_RECT, s_base, 14, 4.5, Color("FFD86B") if (s_active or (stuck_save and smash_count > 0)) else Color("A87A2A"), 2 if s_active else 1)
	_draw_hammer_icon(Vector2(BTN_SMASH_RECT.position.x + 25.0, BTN_SMASH_RECT.get_center().y - 2.0), Color("FFE68A") if smash_count > 0 else Color("6B7394"), 34.0, smash_count <= 0)
	_draw_text_shadow(Vector2(BTN_SMASH_RECT.get_center().x + 9.0, BTN_SMASH_RECT.get_center().y - 2.0), "CANCEL" if s_active else "SMASH", 13, Color.WHITE if smash_count > 0 else Color("8C96B8"), true, 1.5)
	_draw_count_badge(Vector2(BTN_SMASH_RECT.position.x + BTN_SMASH_RECT.size.x - 14.0, BTN_SMASH_RECT.position.y + 11.0), smash_count, Color("FFD86B"))

	# 2. BOMB 3x3 — Glossy 3D Coral-Orange Pill with 3D Bomb Icon & Corner Count Badge!
	var b_active: bool = (power_mode == PowerMode.BOMB)
	var b_base: Color = Color("D94A2B") if b_active else (Color("63271D") if bomb_count > 0 else Color("232638"))
	_draw_glossy_btn(BTN_BOMB_RECT, b_base, 14, 4.5, Color("FF9C70") if (b_active or (stuck_save and bomb_count > 0)) else Color("B55440"), 2 if b_active else 1)
	_draw_bomb_icon(Vector2(BTN_BOMB_RECT.position.x + 25.0, BTN_BOMB_RECT.get_center().y - 2.0), Color("FFB899") if bomb_count > 0 else Color("6B7394"), 34.0, bomb_count <= 0)
	_draw_text_shadow(Vector2(BTN_BOMB_RECT.get_center().x + 9.0, BTN_BOMB_RECT.get_center().y - 2.0), "CANCEL" if b_active else "BOMB", 13, Color.WHITE if bomb_count > 0 else Color("8C96B8"), true, 1.5)
	_draw_count_badge(Vector2(BTN_BOMB_RECT.position.x + BTN_BOMB_RECT.size.x - 14.0, BTN_BOMB_RECT.position.y + 11.0), bomb_count, Color("FF9C70"))

	# 3. SHUFFLE — Glossy 3D Cyan Pill with 3D Arrows Icon & Corner Count Badge!
	var r_base: Color = Color("1A5C75") if (stuck_save and shuffle_count > 0) else (Color("184863") if shuffle_count > 0 else Color("232638"))
	_draw_glossy_btn(BTN_SHUFFLE_RECT, r_base, 14, 4.5, Color("7CF5FF") if (stuck_save and shuffle_count > 0) else Color("3B8AA8"), 2 if (stuck_save and shuffle_count > 0) else 1)
	_draw_shuffle_icon(Vector2(BTN_SHUFFLE_RECT.position.x + 24.0, BTN_SHUFFLE_RECT.get_center().y - 2.0), Color("9DF8FF") if shuffle_count > 0 else Color("6B7394"), 32.0, shuffle_count <= 0)
	_draw_text_shadow(Vector2(BTN_SHUFFLE_RECT.get_center().x + 11.0, BTN_SHUFFLE_RECT.get_center().y - 2.0), "SHUFFLE", 12, Color.WHITE if shuffle_count > 0 else Color("8C96B8"), true, 1.5)
	_draw_count_badge(Vector2(BTN_SHUFFLE_RECT.position.x + BTN_SHUFFLE_RECT.size.x - 14.0, BTN_SHUFFLE_RECT.position.y + 11.0), shuffle_count, Color("7CF5FF"))

func _draw_count_badge(center: Vector2, count: int, col: Color) -> void:
	draw_circle(center, 11.5, Color("0E1221"))
	draw_circle(center, 9.5, col if count > 0 else Color("2ED8A3"))
	_draw_text_centered(center, str(count) if count > 0 else "+", 11, Color("0F1624"))

func _draw_tray() -> void:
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

		if tray[i] == null or i == dragging_slot:
			continue
		if not snap_back.is_empty() and int(snap_back["slot"]) == i:
			continue

		var piece: Dictionary = tray[i]
		var b: Vector2i = piece["bounds"]
		var raw_w: float = b.x * CELL_SIZE + (b.x - 1) * CELL_GAP
		var raw_h: float = b.y * CELL_SIZE + (b.y - 1) * CELL_GAP
		var fit_s: float = minf(TRAY_PREVIEW_SCALE, 128.0 / maxf(1.0, maxf(raw_w, raw_h)))
		var s: float = fit_s * float(piece["scale"])
		var cell_s: float = CELL_SIZE * s
		var gap_s: float = CELL_GAP * s
		var step_s: float = cell_s + gap_s
		var total_w: float = b.x * cell_s + (b.x - 1) * gap_s
		var total_h: float = b.y * cell_s + (b.y - 1) * gap_s
		var origin: Vector2 = sr.get_center() - Vector2(total_w, total_h) * 0.5
		var alpha: float = 1.0 if piece["can_fit"] else 0.35
		for c in piece["cells"]:
			_draw_tile(Rect2(origin.x + c.x * step_s, origin.y + c.y * step_s, cell_s, cell_s), piece["color"], 1, alpha, 0.0, 1.0)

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

	if dragging_slot == -1 or tray[dragging_slot] == null:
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
	if not _shaders_active_for_board() or _vfx_shader_mat == null:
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
		var ease_k: float = k * k * (3.0 - 2.0 * k)
		var pos: Vector2 = ft["from"].lerp(ft["to"], ease_k)
		var sz: float = CELL_SIZE * lerpf(1.0, 0.35, ease_k)
		_draw_tile(Rect2(pos - Vector2(sz, sz) * 0.5, Vector2(sz, sz)), ft["color"], ft["tier"], 1.0 - k * 0.4, 0.35, 1.0)

	for p in particles:
		var a: float = clampf(p["life"] / 0.35, 0.0, 1.0)
		var col: Color = p["col"]
		col.a = a
		var kind: String = str(p.get("kind", "dot"))
		var sz: float = float(p["size"]) * (0.45 + 0.55 * a)
		if kind == "sparkle":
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
	if _ice_shader_layer == null or not _shaders_active_for_board():
		return
	var tex: Texture2D = gem_art.ice_overlay_texture if (gem_art != null and gem_art.ice_overlay_texture != null) else _white_px_tex
	if tex == null:
		return
	var origin: Vector2 = layout_offset + current_shake
	_ice_shader_layer.draw_set_transform(origin, 0.0, Vector2.ONE)
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			if grid[y][x] == null:
				continue
			var cell: Dictionary = grid[y][x]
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
	if _vfx_shader_layer == null or not _shaders_active_for_board():
		return
	var origin: Vector2 = layout_offset + current_shake
	_vfx_shader_layer.draw_set_transform(origin, 0.0, Vector2.ONE)

	# 1. Subtle GPU Additive T3 Prism Star inner aura & Urgent Hazard heat glow!
	if _soft_glow_tex != null:
		for y in range(GRID_SIZE):
			for x in range(GRID_SIZE):
				if grid[y][x] == null:
					continue
				var cell: Dictionary = grid[y][x]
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
		tint_v.a = tint_v.a * a_v
		var draw_sz: float = float(vb["size"]) * sc
		_vfx_shader_layer.draw_set_transform(origin + vb["pos"], float(vb["rot"]), Vector2.ONE)
		_vfx_shader_layer.draw_texture_rect(tex_v, Rect2(-Vector2(draw_sz, draw_sz) * 0.5, Vector2(draw_sz, draw_sz)), false, tint_v)

	_vfx_shader_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _on_draw_shockwave_shader() -> void:
	if _shockwave_shader_layer == null or _white_px_tex == null or not _shaders_active_for_board() or refract_waves.is_empty():
		return
	var origin: Vector2 = layout_offset + current_shake
	_shockwave_shader_layer.draw_set_transform(origin, 0.0, Vector2.ONE)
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
	_top_fx_layer.draw_set_transform(layout_offset + current_shake, 0.0, Vector2.ONE)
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
	_top_fx_layer.draw_set_transform(layout_offset, 0.0, Vector2.ONE)
	if dragging_slot != -1 and tray[dragging_slot] != null:
		var piece: Dictionary = tray[dragging_slot]
		var bounds: Vector2i = piece["bounds"]
		var total_w: float = float(bounds.x) * CELL_SIZE + float(maxi(0, bounds.x - 1)) * CELL_GAP
		var total_h: float = float(bounds.y) * CELL_SIZE + float(maxi(0, bounds.y - 1)) * CELL_GAP
		var origin_p: Vector2 = drag_pos - Vector2(total_w, total_h) * 0.5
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
	elif tip_timer > 0.01:
		var a_t: float = clampf(tip_timer / 0.55, 0.0, 1.0) if tip_timer < 0.55 else 1.0
		var slide: float = (1.0 - minf(1.0, (4.6 - tip_timer) * 4.5)) * -14.0
		var tw: float = minf(488.0, font_bold.get_string_size(tip_text, HORIZONTAL_ALIGNMENT_CENTER, -1, 12).x + 36.0)
		var r_tip := Rect2(VIEW_W * 0.5 - tw * 0.5, 194.0 + slide, tw, 36.0)
		_top_fx_layer.draw_style_box(_set_dyn_box(Color(0.07, 0.10, 0.20, 0.94 * a_t), 18, Color(1.0, 0.85, 0.42, a_t), 2), r_tip)
		var st: Vector2 = font_bold.get_string_size(tip_text, HORIZONTAL_ALIGNMENT_CENTER, -1, 12)
		_top_fx_layer.draw_string(font_bold, Vector2(r_tip.get_center().x - st.x * 0.5, r_tip.get_center().y + st.y * 0.28), tip_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1.0, 0.95, 0.78, a_t))

	_top_fx_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_drag_guide() -> void:
	if state != State.PLAYING or not first_move_guide or dragging_slot != -1 or tray[guide_slot] == null:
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

	var hint_pos := Vector2(slot_c.x, TRAY_Y - 18.0)
	_draw_box(Rect2(hint_pos.x - 68.0, hint_pos.y - 13.0, 136.0, 26.0), Color(0.08, 0.10, 0.18, 0.92), 12, p_col, 1)
	_draw_text_centered(hint_pos, "MATCH 3 GEMS", 12, Color.WHITE)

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
	_draw_text_centered(Vector2(VIEW_W * 0.5, card.position.y + 28.0), header, 14, Color(g_col.r, g_col.g, g_col.b, a))
	_draw_text_centered(Vector2(VIEW_W * 0.5, card.position.y + 66.0), _stage_goal_banner_verb(), 26, Color(1, 1, 1, a))
	_draw_text_centered(Vector2(VIEW_W * 0.5, card.position.y + 102.0), _stage_goal_hint(), 12, Color(0.75, 0.82, 0.96, a), false)

func _draw_contextual_tip_banner() -> void:
	var a: float = clampf(tip_timer / 0.55, 0.0, 1.0) if tip_timer < 0.55 else 1.0
	var slide: float = (1.0 - minf(1.0, (4.6 - tip_timer) * 4.5)) * -14.0
	var tw: float = minf(488.0, font_bold.get_string_size(tip_text, HORIZONTAL_ALIGNMENT_CENTER, -1, 12).x + 36.0)
	var r := Rect2(VIEW_W * 0.5 - tw * 0.5, 194.0 + slide, tw, 36.0)
	_draw_dyn_box(r, Color(0.07, 0.10, 0.20, 0.94 * a), 18, Color(1.0, 0.85, 0.42, a), 2)
	_draw_text_centered(r.get_center(), tip_text, 12, Color(1.0, 0.95, 0.78, a))

func _draw_modal_scrim() -> void:
	draw_rect(Rect2(-layout_offset, viewport_sz), Color(0.04, 0.05, 0.10, 0.78), true)

func _draw_title_overlay() -> void:
	_draw_modal_scrim()
	_draw_box(Rect2(44, 182, 452, 558), Color(0.11, 0.13, 0.22, 0.97), 28, Color("3A4570"), 2)

	# Mobile-friendly >= 48px top-left HOW TO PLAY & top-right EXIT pills
	_draw_box(BTN_TITLE_HELP_RECT, Color("1F2C4C"), 14, Color("5C7AC4"), 1)
	_draw_text_centered(BTN_TITLE_HELP_RECT.get_center(), "? HOW TO PLAY", 13, Color("D2E4FF"))

	_draw_box(BTN_TITLE_EXIT_RECT, Color("2B243A"), 14, Color("7B526A"), 1)
	_draw_text_centered(BTN_TITLE_EXIT_RECT.get_center(), "EXIT", 14, Color("FFD4DF"))

	# 3D Nano Banana FUSEBLOCK wordmark with subtle idle levitation
	var bob_y: float = sin(time_elapsed * 2.1) * 2.2
	var wm_rect := Rect2(VIEW_W * 0.5 - 180.0, 248.0 + bob_y, 360.0, 90.0)
	if not _draw_ui_icon_rect("logo_wordmark", wm_rect):
		_draw_text_centered(Vector2(VIEW_W * 0.5, 294), "FUSEBLOCK", 44, Color.WHITE)

	var first_visit: bool = best_score == 0 and not has_saved_run and daily_streak == 0
	if first_visit:
		_draw_text_centered(Vector2(VIEW_W * 0.5, 354), "Place blocks to join 3 matching gems.", 16, Color("E1EBFF"), false)
		_draw_text_centered(Vector2(VIEW_W * 0.5, 397), "They fuse into a stronger Diamond!", 16, Color("FFE48A"), false)
	else:
		_draw_text_centered(Vector2(VIEW_W * 0.5, 354), "Fuse gems  •  Clear lines  •  Make Novas", 13, Color("A8B6DE"), false)
		var stat_bar := Rect2(66, 376, 408, 44)
		_draw_box(stat_bar, Color("161B30"), 14, Color("323D66"), 1)
		_draw_ui_icon("crown", Vector2(92, 398), 26.0)
		_draw_text_left(Vector2(110, 404), "%d (S%d)" % [best_score, best_stage], 13, Color("FFE48A"))
		_draw_ui_icon("flame", Vector2(262, 398), 26.0)
		_draw_text_left(Vector2(278, 404), "%d DAY%s" % [daily_streak, "" if daily_streak == 1 else "S"], 13, Color("FFB870"))
		_draw_ui_icon("freeze", Vector2(394, 398), 26.0)
		_draw_text_left(Vector2(412, 404), "%d/%d" % [streak_freezes, MAX_STREAK_FREEZES], 13, Color("8CEBFF"))

	_draw_glossy_btn(BTN_PLAY_RECT, Color("24C992"), 18, 5.0, Color("A4FFE1"), 2)
	var play_lbl: String = ("CONTINUE  (STAGE %d)" % saved_run_stage) if has_saved_run else "PLAY"
	_draw_text_shadow(BTN_PLAY_RECT.get_center() + Vector2(0, -2.0), play_lbl, 21 if has_saved_run else 26, Color.WHITE, true, 2.0)

	# Daily Challenge button with 3D Daily Medal icon + Resume support!
	var daily_done: bool = (daily_completed_date == GameData.get_today_key())
	_draw_glossy_btn(BTN_DAILY_RECT, Color("1A5E7A") if not daily_done else Color("1F5C43"), 16, 4.5, Color("70E8FF") if not daily_done else Color("7CFFCD"), 2)
	_draw_ui_icon("daily", Vector2(BTN_DAILY_RECT.position.x + 28.0, BTN_DAILY_RECT.get_center().y - 2.0), 34.0)
	var d_lbl: String = "CONTINUE DAILY" if has_saved_daily else ("DAILY CHALLENGE  •  +45 COINS" if not daily_done else "DAILY COMPLETE  •  PLAY AGAIN")
	_draw_text_shadow(BTN_DAILY_RECT.get_center() + Vector2(14.0, -2.0), d_lbl, 14, Color.WHITE, true, 1.5)

	if has_saved_run:
		_draw_glossy_btn(BTN_NEW_FROM_TITLE_RECT, Color("2E3960"), 14, 4.0, Color("5C6EA8"), 1)
		_draw_text_shadow(BTN_NEW_FROM_TITLE_RECT.get_center() + Vector2(0, -2.0), "NEW RUN", 15, Color.WHITE, true, 1.5)
		_draw_glossy_btn(BTN_SHOP_FROM_TITLE_RECT, Color("7A4A12"), 14, 4.0, Color("FFD86B"), 1)
		_draw_text_shadow(BTN_SHOP_FROM_TITLE_RECT.get_center() + Vector2(0, -2.0), "SHOP & THEMES", 14, Color("FFF2B8"), true, 1.5)
	else:
		_draw_box(BTN_SHOP_WIDE_TITLE_RECT, Color("252D48"), 14, Color("536184"), 1)
		_draw_text_centered(BTN_SHOP_WIDE_TITLE_RECT.get_center(), "SHOP & THEMES", 15, Color("D4DDF7"))

	if first_visit:
		_draw_text_centered(Vector2(VIEW_W * 0.5, 677), "No rush. Build combos at your own pace.", 14, Color("A8B6DE"), false)
	else:
		_draw_text_centered(Vector2(VIEW_W * 0.5, 654), "7-DAY LOGIN STREAK  (DAY %d / 7)" % maxi(1, login_streak), 13, Color("9DAAD4"), false)
		for di in range(7):
			var dx: float = 102.0 + di * 56.0
			var claimed: bool = (di + 1) <= login_streak
			_draw_box(Rect2(dx - 21, 672, 42, 38), Color("283B33") if claimed else Color("1B2036"), 10, Color("2ED8A3") if claimed else Color("333D60"), 2 if claimed else 1)
			_draw_text_centered(Vector2(dx, 691), "D%d" % (di + 1), 13, Color("7CFFCD") if claimed else Color("8290B5"))

func _draw_daily_login_overlay() -> void:
	_draw_modal_scrim()
	_draw_box(Rect2(54, 244, 432, 424), Color(0.11, 0.13, 0.22, 0.98), 28, Color("FFD86B"), 3)
	_draw_text_centered(Vector2(VIEW_W * 0.5, 294), "DAILY LOGIN BONUS!", 28, Color("FFE68A"))
	_draw_text_centered(Vector2(VIEW_W * 0.5, 328), "DAY %d OF 7  •  Come back daily for bigger rewards" % login_streak, 12, Color("A8B7E0"), false)

	for di in range(7):
		var dx: float = 96.0 + di * 58.0
		var is_today: bool = (di + 1) == login_streak
		var done: bool = (di + 1) < login_streak
		var bg: Color = Color("4A3916") if is_today else (Color("1F362C") if done else Color("181D30"))
		var bd: Color = Color("FFD86B") if is_today else (Color("2ED8A3") if done else Color("303958"))
		_draw_box(Rect2(dx - 23, 360, 46, 56), bg, 12, bd, 2 if is_today else 1)
		_draw_text_centered(Vector2(dx, 378), "D%d" % (di + 1), 11, Color("FFE68A") if is_today else Color("8C99C2"))
		_draw_text_centered(Vector2(dx, 400), "OK" if done else ("!" if is_today else "•"), 14 if done else 16, Color("7CFFCD") if done else Color.WHITE)

	var r_lbl: String = str(pending_login_reward.get("label", "+40 COINS"))
	_draw_box(Rect2(106, 444, 328, 114), Color("191F36"), 20, Color("FFD86B"), 2)
	_draw_coin_icon(Vector2(VIEW_W * 0.5, 482), 18.0)
	_draw_text_centered(Vector2(VIEW_W * 0.5, 526), r_lbl, 24, Color("FFE68A"))

	_draw_glossy_btn(BTN_CLAIM_LOGIN_RECT, Color("24C992"), 18, 5.0, Color("A4FFE1"), 2)
	_draw_text_shadow(BTN_CLAIM_LOGIN_RECT.get_center() + Vector2(0, -2.0), "CLAIM REWARD", 20, Color.WHITE, true, 2.0)

func _draw_stage_clear_overlay() -> void:
	_draw_modal_scrim()
	var bd_col: Color = Color("FFD86B") if last_stage_chest else Color("2ED8A3")
	var clear_h: float = 504.0 if (is_daily_mode or last_stage_chest) else 464.0
	_draw_box(Rect2(56, 218, 428, clear_h), Color(0.10, 0.14, 0.23, 0.98), 28, bd_col, 3)

	if last_stage_chest:
		if not _draw_ui_icon("chest", Vector2(VIEW_W * 0.5, 270), 68.0):
			draw_circle(Vector2(VIEW_W * 0.5, 272), 28.0, bd_col)
			_draw_star(Vector2(VIEW_W * 0.5, 272), 16.0, 7.0, 5, -PI * 0.5, Color("1A1405"))
	else:
		if not _draw_ui_icon("daily" if is_daily_mode else "crown", Vector2(VIEW_W * 0.5, 270), 60.0):
			draw_circle(Vector2(VIEW_W * 0.5, 272), 28.0, bd_col)
			draw_line(Vector2(VIEW_W * 0.5 - 11, 272), Vector2(VIEW_W * 0.5 - 3, 281), Color("0D241C"), 5.0)
			draw_line(Vector2(VIEW_W * 0.5 - 3, 281), Vector2(VIEW_W * 0.5 + 13, 263), Color("0D241C"), 5.0)

	var win_title: String = "DAILY COMPLETE!" if is_daily_mode else ("STAR CHEST UNLOCKED!" if last_stage_chest else "STAGE %d COMPLETE!" % stage_clear_num)
	_draw_text_centered(Vector2(VIEW_W * 0.5, 330), win_title, 27, Color("FFE68A") if last_stage_chest else Color("7CFFCD"))
	var stone_txt: String = ("  •  %d STONE CRACKED" % last_stage_stones) if last_stage_stones > 0 else ""
	_draw_text_centered(Vector2(VIEW_W * 0.5, 368), "+%d SCORE  •  %s%s" % [last_stage_bonus, last_stage_reward_text, stone_txt], 13, Color("D6E2FF"), false)

	var total_c: int = last_stage_coins * (2 if last_stage_coins_doubled and last_stage_coins > 0 else 1)
	if total_c > 0:
		_draw_coin_icon(Vector2(VIEW_W * 0.5 - 52, 404), 11.0)
		_draw_text_centered(Vector2(VIEW_W * 0.5 + 14, 404), "+%d COINS" % total_c, 20, Color("FFD86B"))
	else:
		_draw_text_centered(Vector2(VIEW_W * 0.5, 404), "DAILY REWARD ALREADY CLAIMED", 14, Color("A5B8E6"))

	var np := Rect2(86, 434, 368, 76)
	_draw_box(np, Color("171D30"), 16, Color("FFD86B") if is_daily_mode else _stage_goal_color(), 2)
	if is_daily_mode:
		_draw_ui_icon("flame", Vector2(np.position.x + 26.0, 458.0), 26.0)
		_draw_ui_icon("freeze", Vector2(np.end.x - 26.0, 458.0), 26.0)
		_draw_text_centered(Vector2(VIEW_W * 0.5, 458), "STREAK: %d DAY%s  •  FREEZES: %d/%d" % [daily_streak, "" if daily_streak == 1 else "S", streak_freezes, MAX_STREAK_FREEZES], 13, Color("FFE68A"))
		var freeze_sub: String = "Streak Freeze saved your run!" if last_daily_freeze_used > 0 else ("New Streak Freeze earned!" if last_daily_freeze_earned else ("%d more daily win%s for next Freeze" % [maxi(1, 5 - days_toward_freeze), "" if (5 - days_toward_freeze) == 1 else "s"] if streak_freezes < MAX_STREAK_FREEZES else "Max Freezes ready — come back tomorrow!"))
		_draw_text_centered(Vector2(VIEW_W * 0.5, 486), freeze_sub, 13, Color("A8D8FF") if (last_daily_freeze_used > 0 or last_daily_freeze_earned) else Color("C2CEEE"), false)
	else:
		_draw_text_centered(Vector2(VIEW_W * 0.5, 456), "NEXT: STAGE %d%s" % [stage, "  (2x CHALLENGE!)" if is_challenge_stage else ("  (STAR CHEST!)" if stage % 3 == 0 else "")], 13, Color("99B2FF"), false)
		_draw_text_centered(Vector2(VIEW_W * 0.5, 484), _stage_goal_banner_verb(), 19, Color.WHITE)

	if not last_stage_coins_doubled and last_stage_coins > 0:
		_draw_glossy_btn(BTN_DOUBLE_COINS_RECT, Color("B57214"), 18, 4.5, Color("FFD86B"), 2)
		_draw_text_shadow(BTN_DOUBLE_COINS_RECT.get_center() + Vector2(0, -2.0), "DOUBLE COINS (+%d)  •  WATCH AD" % last_stage_coins, 14, Color.WHITE, true, 1.5)
	elif last_daily_replay:
		_draw_box(BTN_DOUBLE_COINS_RECT, Color("1B2A26"), 18, Color("2ED8A3"), 1)
		_draw_text_centered(BTN_DOUBLE_COINS_RECT.get_center(), "COME BACK TOMORROW FOR NEW REWARDS!", 13, Color("7CFFCD"))
	else:
		_draw_box(BTN_DOUBLE_COINS_RECT, Color("1B2A26"), 18, Color("2ED8A3"), 1)
		_draw_text_centered(BTN_DOUBLE_COINS_RECT.get_center(), "2x COINS CLAIMED!", 15, Color("7CFFCD"))

	_draw_glossy_btn(BTN_NEXT_STAGE_RECT, Color("24C992"), 18, 5.0, Color("A4FFE1"), 2)
	_draw_text_shadow(BTN_NEXT_STAGE_RECT.get_center() + Vector2(0, -2.0), "BACK TO MENU" if is_daily_mode else ("PLAY STAGE %d" % stage), 20, Color.WHITE, true, 2.0)

	if is_daily_mode or last_stage_chest:
		_draw_glossy_btn(BTN_SHARE_CLEAR_RECT, Color("2C3963"), 14, 3.5, Color("7CF5FF"), 1)
		_draw_text_shadow(BTN_SHARE_CLEAR_RECT.get_center() + Vector2(0, -1.5), "SHARE RESULT", 15, Color("A8F7FF"), true, 1.0)

	if shop_toast_timer > 0.01:
		var tw: float = font_bold.get_string_size(shop_toast, HORIZONTAL_ALIGNMENT_CENTER, -1, 13).x + 28.0
		_draw_box(Rect2(VIEW_W * 0.5 - tw * 0.5, 736, tw, 32), Color("163B31"), 16, Color("2ED8A3"), 2)
		_draw_text_centered(Vector2(VIEW_W * 0.5, 752), shop_toast, 13, Color("7CFFCD"))

func _draw_game_over_overlay() -> void:
	_draw_modal_scrim()
	var go_h: float = 576.0 if can_undo() else 522.0
	_draw_box(Rect2(56, 184, 428, go_h), Color(0.11, 0.13, 0.22, 0.98), 28, Color("3A4570"), 2)

	_draw_text_centered(Vector2(VIEW_W * 0.5, 228), "GAME OVER", 36, Color("FF788B"))
	if new_best_flag:
		_draw_text_centered(Vector2(VIEW_W * 0.5, 260), "NEW BEST SCORE!", 15, Color("FFD86B"))
	_draw_text_centered(Vector2(VIEW_W * 0.5, 308), str(score), 52, Color.WHITE)
	_draw_text_centered(Vector2(VIEW_W * 0.5, 348), "STAGE %d  •  BEST: %d  (STG %d)" % [stage, best_score, best_stage], 14, Color("A4B0D6"), false)

	var stat_y: float = 388.0
	var stats: Array = [
		{ "x": 124.0, "lbl": "BEST COMBO", "val": "x%d" % maxi(1, best_combo), "col": Color("7CF5FF") },
		{ "x": 270.0, "lbl": "FUSES", "val": str(total_fuses), "col": Color("FFB02E") },
		{ "x": 416.0, "lbl": "DEFUSED", "val": str(total_defused), "col": Color("7CFFCD") },
	]
	for st in stats:
		_draw_text_centered(Vector2(st["x"], stat_y), st["lbl"], 12, Color("99A6CC"), false)
		_draw_text_centered(Vector2(st["x"], stat_y + 28), st["val"], 24, st["col"])

	# Concrete unfinished-goal retention nudge with matching 3D icon
	var daily_done: bool = (daily_completed_date == GameData.get_today_key())
	var nudge_txt: String = GameData.build_unfinished_goal_prompt(
		score, best_score, new_best_flag, is_daily_mode, daily_done,
		daily_streak, streak_freezes, days_toward_freeze, stage_goal_prog, stage_goal_target
	)
	var nudge_rect := Rect2(74, 448, 392, 42)
	_draw_box(nudge_rect, Color("19233D"), 14, Color("5B79C9"), 1)
	var nudge_icon: String = "freeze" if nudge_txt.contains("Freeze") or nudge_txt.contains("shielded") else ("flame" if nudge_txt.contains("Daily") else "crown")
	_draw_ui_icon(nudge_icon, Vector2(nudge_rect.position.x + 22.0, nudge_rect.get_center().y), 24.0)
	_draw_text_centered(nudge_rect.get_center() + Vector2(12.0, 0.0), nudge_txt, 13, Color("FFE68A"))

	if not revived_this_run:
		_draw_glossy_btn(BTN_REVIVE_RECT, Color("24C992"), 18, 5.0, Color("A4FFE1"), 2)
		_draw_ui_icon("revive", Vector2(BTN_REVIVE_RECT.position.x + 28.0, BTN_REVIVE_RECT.get_center().y - 1.0), 34.0)
		_draw_text_shadow(BTN_REVIVE_RECT.get_center() + Vector2(14.0, -2.0), "REVIVE (CLEAR CENTER) • AD", 14, Color.WHITE, true, 1.5)
	else:
		_draw_box(BTN_REVIVE_RECT, Color("1C2135"), 18, Color("2E3654"), 1)
		_draw_text_centered(BTN_REVIVE_RECT.get_center(), "REVIVE USED THIS RUN", 14, Color("7B87AB"))

	_draw_glossy_btn(BTN_RETRY_RECT, Color("2385E6"), 18, 5.0, Color("A8D6FF"), 2)
	_draw_text_shadow(BTN_RETRY_RECT.get_center() + Vector2(0, -2.0), "PLAY AGAIN", 20, Color.WHITE, true, 2.0)

	_draw_glossy_btn(BTN_GAMEOVER_MENU_RECT, Color("283150"), 14, 3.5, Color("5C6EA8"), 1)
	_draw_text_shadow(BTN_GAMEOVER_MENU_RECT.get_center() + Vector2(0, -1.5), "MAIN MENU", 14, Color("D8E2FF"), true, 1.2)

	_draw_glossy_btn(BTN_SHARE_GAMEOVER_RECT, Color("2C3963"), 14, 3.5, Color("7CF5FF"), 1)
	_draw_text_shadow(BTN_SHARE_GAMEOVER_RECT.get_center() + Vector2(0, -1.5), "SHARE SCORE", 14, Color("A8F7FF"), true, 1.2)

	if can_undo():
		_draw_glossy_btn(BTN_GAMEOVER_UNDO_RECT, Color("1F4A73"), 14, 3.5, Color("7CF5FF"), 2)
		_draw_text_shadow(BTN_GAMEOVER_UNDO_RECT.get_center() + Vector2(0, -1.5), "UNDO LAST MOVE (1x) • AD", 14, Color("E8FBFF"), true, 1.2)

	if shop_toast_timer > 0.01:
		var tw: float = font_bold.get_string_size(shop_toast, HORIZONTAL_ALIGNMENT_CENTER, -1, 13).x + 28.0
		_draw_box(Rect2(VIEW_W * 0.5 - tw * 0.5, 768, tw, 34), Color("163B31"), 16, Color("2ED8A3"), 2)
		_draw_text_centered(Vector2(VIEW_W * 0.5, 785), shop_toast, 13, Color("7CFFCD"))

func _draw_pause_overlay() -> void:
	_draw_modal_scrim()
	_draw_box(Rect2(56, 156, 428, 536), Color(0.11, 0.13, 0.22, 0.98), 28, Color("3A4570"), 2)
	_draw_text_centered(Vector2(VIEW_W * 0.5, 194), "PAUSED", 30, Color.WHITE)

	_draw_box(BTN_SFX_TOGGLE_RECT, Color("24383B") if not sfx.muted else Color("3B2330"), 14, Color("2ED8A3") if not sfx.muted else Color("FF788B"), 1)
	_draw_text_centered(BTN_SFX_TOGGLE_RECT.get_center(), "SFX: ON" if not sfx.muted else "SFX: OFF", 13, Color.WHITE)

	_draw_box(BTN_MUSIC_TOGGLE_RECT, Color("24383B") if sfx.music_enabled else Color("3B2330"), 14, Color("2ED8A3") if sfx.music_enabled else Color("FF788B"), 1)
	_draw_text_centered(BTN_MUSIC_TOGGLE_RECT.get_center(), "MUSIC: ON" if sfx.music_enabled else "MUSIC: OFF", 13, Color.WHITE)

	_draw_box(BTN_HAP_TOGGLE_RECT, Color("24383B") if sfx.haptics_enabled else Color("3B2330"), 14, Color("2ED8A3") if sfx.haptics_enabled else Color("FF788B"), 1)
	_draw_text_centered(BTN_HAP_TOGGLE_RECT.get_center(), "VIBR: ON" if sfx.haptics_enabled else "VIBR: OFF", 13, Color.WHITE)

	# Zero-restart Colorblind Symbols toggle with live 5-gem mini symbol preview
	_draw_box(BTN_CB_TOGGLE_RECT, Color("1E3545") if colorblind_mode else Color("232A45"), 14, Color("70E8FF") if colorblind_mode else Color("4A5785"), 2 if colorblind_mode else 1)
	var cb_lbl: String = "COLORBLIND: ON" if colorblind_mode else "COLORBLIND: OFF"
	_draw_text_left(Vector2(BTN_CB_TOGGLE_RECT.position.x + 14.0, BTN_CB_TOGGLE_RECT.get_center().y + 5.0), cb_lbl, 14, Color("A8F7FF") if colorblind_mode else Color("D2DCFF"))
	for ci in range(5):
		var sc := Vector2(BTN_CB_TOGGLE_RECT.end.x - 102.0 + float(ci) * 21.0, BTN_CB_TOGGLE_RECT.get_center().y)
		draw_circle(sc, 8.5, _theme_color(ci))
		if colorblind_mode:
			_draw_cb_symbol(sc, 4.8, ci, Color.WHITE)

	_draw_box(BTN_PAUSE_SHOP_RECT, Color("2F2544"), 15, Color("FFB02E"), 2)
	_draw_text_centered(BTN_PAUSE_SHOP_RECT.get_center(), "SHOP & THEMES", 15, Color("FFE68A"))

	_draw_box(BTN_PAUSE_HOWTO_RECT, Color("1E2D4F"), 15, Color("70B8FF"), 1)
	_draw_text_centered(BTN_PAUSE_HOWTO_RECT.get_center(), "HOW TO PLAY", 14, Color("D2E8FF"))

	_draw_glossy_btn(BTN_RESUME_RECT, Color("24C992"), 16, 4.5, Color("A4FFE1"), 2)
	_draw_text_shadow(BTN_RESUME_RECT.get_center() + Vector2(0, -1.5), "RESUME", 20, Color.WHITE, true, 1.5)

	_draw_box(BTN_PAUSE_RESTART_RECT, Color("2A3150"), 14, Color("4A5785"), 1)
	_draw_text_centered(BTN_PAUSE_RESTART_RECT.get_center(), "RESTART", 15, Color("D2DCFF"))

	_draw_box(BTN_PAUSE_MENU_RECT, Color("233052"), 14, Color("5D78BF"), 1)
	_draw_text_centered(BTN_PAUSE_MENU_RECT.get_center(), "MAIN MENU", 15, Color("B5D2FF"))

	_draw_box(BTN_PAUSE_EXIT_RECT, Color("3A2230"), 14, Color("8C485B"), 1)
	_draw_text_centered(BTN_PAUSE_EXIT_RECT.get_center(), "EXIT GAME", 15, Color("FFB5C2"))

	# Enlarged 48px tall Privacy Policy / Ad Options pill button!
	_draw_box(BTN_PRIVACY_RECT, Color("1A2138"), 14, Color("3E4C78"), 1)
	var privacy_lbl: String = "AD PRIVACY OPTIONS  •  PRIVACY POLICY" if (monet != null and monet.can_show_privacy_options()) else "PRIVACY POLICY  •  VELTRO GAMES"
	_draw_text_centered(BTN_PRIVACY_RECT.get_center(), privacy_lbl, 13, Color("B8C6EC"), false)

	_draw_text_centered(Vector2(VIEW_W * 0.5, 666), "FuseBlock v1.0.0", 12, Color("7E8CB5"), false)

func _draw_refill_overlay() -> void:
	_draw_modal_scrim()
	var card := Rect2(64, 286, 412, 404)
	_draw_box(card, Color(0.10, 0.13, 0.22, 0.98), 28, Color("FFB02E"), 2)

	# Big 3D Nano Banana Power-Up Icon + Live Stock Counter!
	_draw_powerup_icon_by_kind(refill_target, Vector2(VIEW_W * 0.5, 336), 62.0)
	var cur_stock: int = _powerup_count(refill_target)
	var title_txt: String = ("OUT OF %s!" % refill_target.to_upper()) if cur_stock == 0 else ("%s STOCK: %d" % [refill_target.to_upper(), cur_stock])
	_draw_text_shadow(Vector2(VIEW_W * 0.5, 384), title_txt, 24, Color("FFE68A") if cur_stock == 0 else Color("7CFFCD"), true, 2.0)
	_draw_text_centered(Vector2(VIEW_W * 0.5, 412), "Buy +1 or +3 as many times as you like!", 13, Color("C2CEEE"), false)

	_draw_glossy_btn(BTN_REFILL_AD_RECT, Color("24C992"), 16, 4.5, Color("A4FFE1"), 2)
	_draw_text_shadow(BTN_REFILL_AD_RECT.get_center() + Vector2(0, -2.0), "+1 FREE  •  WATCH AD", 16, Color.WHITE, true, 1.5)

	# +1 Single Buy Button
	var can_1: bool = coins >= REFILL_COIN_COST
	_draw_glossy_btn(BTN_REFILL_COIN_RECT, Color("3A335C") if can_1 else Color("212538"), 16, 4.5, Color("FFD86B") if can_1 else Color("4A5478"), 2 if can_1 else 1)
	_draw_text_shadow(Vector2(BTN_REFILL_COIN_RECT.get_center().x, BTN_REFILL_COIN_RECT.position.y + 20.0), "BUY  +1", 16, Color.WHITE if can_1 else Color("7D88AA"), true, 1.5)
	_draw_coin_icon(Vector2(BTN_REFILL_COIN_RECT.get_center().x - 24.0, BTN_REFILL_COIN_RECT.position.y + 42.0), 8.0)
	_draw_text_centered(Vector2(BTN_REFILL_COIN_RECT.get_center().x + 10.0, BTN_REFILL_COIN_RECT.position.y + 42.0), "%d C" % REFILL_COIN_COST, 13, Color("FFE68A") if can_1 else Color("7D88AA"))

	# +3 Bundle Buy Button (SAVE 15!)
	var can_3: bool = coins >= REFILL_PACK3_COST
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
	# Semi-transparent scrim so you immediately SEE the living board & theme transform behind the Shop!
	draw_rect(Rect2(-layout_offset, viewport_sz), Color(0.03, 0.04, 0.08, 0.56), true)
	_draw_box(Rect2(34, 96, 472, 784), Color(theme["card_bg"].r, theme["card_bg"].g, theme["card_bg"].b, 0.95), 28, theme["frame_border"], 2)
	_draw_text_left(Vector2(56, 146), "SHOP", 28, Color.WHITE)
	_draw_coin_icon(Vector2(346, 136), 11.0)
	_draw_text_left(Vector2(366, 143), str(coins), 20, Color("FFD86B"))

	_draw_box(BTN_SHOP_CLOSE_RECT, Color("2A3150"), 12, Color("485685"), 1)
	_draw_text_centered(BTN_SHOP_CLOSE_RECT.get_center(), "X", 18, Color.WHITE)

	# Clean 2-Tab Navigation Pill Bar (46px tall)
	_draw_glossy_btn(BTN_SHOP_TAB_ITEMS, Color("2385E6") if shop_tab == 0 else Color("1C233B"), 13, 3.5, Color("A8D6FF") if shop_tab == 0 else Color("384570"), 2 if shop_tab == 0 else 1)
	_draw_text_shadow(BTN_SHOP_TAB_ITEMS.get_center() + Vector2(0, -1.5), "POWER-UPS & THEMES", 13, Color.WHITE if shop_tab == 0 else Color("A8B6DE"), true, 1.5)
	_draw_glossy_btn(BTN_SHOP_TAB_PACKS, Color("B57214") if shop_tab == 1 else Color("1C233B"), 13, 3.5, Color("FFE07D") if shop_tab == 1 else Color("384570"), 2 if shop_tab == 1 else 1)
	_draw_text_shadow(BTN_SHOP_TAB_PACKS.get_center() + Vector2(0, -1.5), "COIN PACKS & VIP", 13, Color.WHITE if shop_tab == 1 else Color("A8B6DE"), true, 1.5)

	if shop_tab == 0:
		_draw_text_left(Vector2(56, 234), "POWER-UPS  (TAP +1 OR +3)", 13, Color("A5B4DD"), false)
		var p_defs: Array = [
			{ "id": "smash", "name": "SMASH", "count": smash_count, "accent": Color("FFD86B") },
			{ "id": "bomb", "name": "BOMB 3x3", "count": bomb_count, "accent": Color("FF9C70") },
			{ "id": "shuffle", "name": "SHUFFLE", "count": shuffle_count, "accent": Color("7CF5FF") },
		]
		for i in range(3):
			var pd: Dictionary = p_defs[i]
			var cr: Rect2 = _shop_powerup_card_rect(i)
			var acc: Color = pd["accent"]
			_draw_box(cr, Color("151B2E"), 18, Color(acc.r, acc.g, acc.b, 0.65), 2)
			_draw_powerup_icon_by_kind(pd["id"], Vector2(cr.get_center().x, cr.position.y + 42.0), 54.0)
			_draw_text_shadow(Vector2(cr.get_center().x, cr.position.y + 84.0), pd["name"], 14, Color.WHITE, true, 1.5)
			_draw_text_centered(Vector2(cr.get_center().x, cr.position.y + 106.0), "OWNED: %d" % int(pd["count"]), 12, acc)

			var b1: Rect2 = _shop_powerup_btn1_rect(i)
			var can1: bool = coins >= REFILL_COIN_COST
			_draw_glossy_btn(b1, Color("2E3B66") if can1 else Color("1F2438"), 10, 3.0, acc if can1 else Color("3A4362"), 1)
			_draw_text_centered(b1.get_center() + Vector2(0, -1.0), "+1  •  %d C" % REFILL_COIN_COST, 12, Color.WHITE if can1 else Color("7782A6"))

			var b3: Rect2 = _shop_powerup_btn3_rect(i)
			var can3: bool = coins >= REFILL_PACK3_COST
			_draw_glossy_btn(b3, Color("995814") if can3 else Color("1F2438"), 10, 3.5, Color("FFE07D") if can3 else Color("3A4362"), 2 if can3 else 1)
			_draw_text_shadow(b3.get_center() + Vector2(0, -1.5), "+3  •  %d C" % REFILL_PACK3_COST, 12, Color("FFF4C2") if can3 else Color("7782A6"), true, 1.0)

		_draw_text_left(Vector2(56, 488), "BOARD THEMES  (LIVE PREVIEW)", 13, Color("A5B4DD"), false)
		for i in range(GameData.THEMES.size()):
			var t: Dictionary = GameData.THEMES[i]
			var tr: Rect2 = _shop_theme_rect(i)
			var owned: bool = unlocked_themes.has(t["id"])
			var equipped: bool = (theme_id == t["id"])
			var bd: Color = Color("2ED8A3") if equipped else (Color("566699") if owned else Color("333D60"))
			_draw_box(tr, t["frame_bg"], 16, bd, 3 if equipped else 1)
			_draw_text_left(Vector2(tr.position.x + 14, tr.position.y + 26), t["name"], 15, Color.WHITE)
			for ci in range(5):
				draw_circle(Vector2(tr.position.x + 22 + ci * 20, tr.position.y + 52), 7.5, t["colors"][ci])
			var st_lbl: String = "EQUIPPED" if equipped else ("USE" if owned else ("%d C" % int(t["price"])))
			var st_col: Color = Color("7CFFCD") if equipped else (Color("96C8FF") if owned else Color("FFD86B"))
			_draw_text_centered(Vector2(tr.position.x + tr.size.x - 42, tr.position.y + 52), st_lbl, 12, st_col)

		_draw_glossy_btn(BTN_SHOP_GOTO_PACKS, Color("7A4A12"), 15, 4.0, Color("FFD86B"), 2)
		_draw_coin_icon(Vector2(BTN_SHOP_GOTO_PACKS.position.x + 32.0, BTN_SHOP_GOTO_PACKS.get_center().y - 2.0), 11.0)
		_draw_text_shadow(BTN_SHOP_GOTO_PACKS.get_center() + Vector2(10.0, -2.0), "NEED MORE COINS?  →  COIN PACKS", 13, Color("FFF4C2"), true, 1.5)
	else:
		_draw_text_left(Vector2(56, 244), "STORE PACKS  (GOOGLE PLAY BILLING)", 13, Color("A5B4DD"), false)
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
	var sub: String = "Today's Daily puzzle will restart from move 1." if is_daily_rst else ("Current Stage %d progress will be wiped." % (saved_run_stage if pending_reset_kind == "new_classic" else stage))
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
	_draw_text_centered(Vector2(VIEW_W * 0.5, 174), "HOW TO PLAY", 28, Color.WHITE)
	_draw_text_centered(Vector2(VIEW_W * 0.5, 206), "No timer stress — think ahead & chain combos!", 13, Color("A8B7E0"), false)

	var cards: Array = [
		{ "y": 236.0, "col": Color("FFB02E"), "title": "1. FUSE 3+ SAME COLOR", "line1": "Drop matching gems touching each other.", "line2": "3+ fuse into a T2 Diamond (5+ jumps to T3 Star)!", "kind": "fuse" },
		{ "y": 362.0, "col": Color("2ED8A3"), "title": "2. CLEAR LINES & 3x3 BLAST", "line1": "Fill any full row or column to clear it.", "line2": "Clearing a T2 Diamond triggers a 3x3 BLAST!", "kind": "t2" },
		{ "y": 488.0, "col": Color("C59CFF"), "title": "3. UNLEASH COLOR NOVA", "line1": "Feed a T3 Prism Star or clear it in a line.", "line2": "Wipes EVERY gem of that color on the board!", "kind": "t3" },
		{ "y": 614.0, "col": Color("70E8FF"), "title": "4. ICE, TIMERS & POWER-UPS", "line1": "Fuse next to Ice to shatter its frost shield.", "line2": "Clear # Timers before 0 or they turn to Stone!", "kind": "ice" },
	]
	for cd in cards:
		var cr := Rect2(58.0, float(cd["y"]), 424.0, 110.0)
		var acc: Color = cd["col"]
		_draw_box(cr, Color("161D33"), 18, Color(acc.r, acc.g, acc.b, 0.72), 2)
		var icon_r := Rect2(cr.position.x + 16.0, cr.position.y + 27.0, 56.0, 56.0)
		match str(cd["kind"]):
			"fuse":
				_draw_tile(Rect2(icon_r.position.x, icon_r.position.y + 12.0, 34, 34), 1, 1)
				_draw_tile(Rect2(icon_r.position.x + 22.0, icon_r.position.y + 6.0, 36, 36), 1, 2)
			"t2":
				_draw_tile(icon_r, 2, 2)
			"t3":
				_draw_tile(icon_r, 4, 3)
			"ice":
				_draw_tile(icon_r, 3, 1, 1.0, 0.0, 1.0, 1.0, 3, 8, true)
		_draw_text_left(Vector2(cr.position.x + 88.0, cr.position.y + 34.0), str(cd["title"]), 15, acc)
		_draw_text_left(Vector2(cr.position.x + 88.0, cr.position.y + 62.0), str(cd["line1"]), 13, Color.WHITE, false)
		_draw_text_left(Vector2(cr.position.x + 88.0, cr.position.y + 84.0), str(cd["line2"]), 13, Color("B5C4EB"), false)

	_draw_glossy_btn(BTN_HOWTO_CLOSE_RECT, Color("24C992"), 16, 4.5, Color("A4FFE1"), 2)
	_draw_text_shadow(BTN_HOWTO_CLOSE_RECT.get_center() + Vector2(0, -1.5), "GOT IT!", 19, Color.WHITE, true, 1.5)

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
	draw_rect(Rect2(-layout_offset, viewport_sz), bg_col, true)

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


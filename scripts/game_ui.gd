extends RefCounted

const INK := Color("111833")
const PANEL := Color("202A50")
const EDGE := Color("445483")
const SUB := Color("B6C6ED")
const MINT := Color("71F6D4")
const GOLD := Color("FFDA79")
const LILAC := Color("CFB5FF")
const WHITE := Color("F6F8FF")

static func number(value: int) -> String:
	var s := str(value)
	for i in range(s.length() - 3, 0, -3):
		s = s.insert(i, ",")
	return s

static func fit(g, center: Vector2, label: String, size: int, width: float, tint := WHITE) -> void:
	while size > 11 and g.font_bold.get_string_size(label, HORIZONTAL_ALIGNMENT_CENTER, -1, size).x > width:
		size -= 1
	g._draw_text_centered(center, label, size, tint)

static func sky(g) -> void:
	g.draw_rect(Rect2(-g.layout_offset / g.layout_scale, g.viewport_sz / g.layout_scale), Color("0B1032AB"))
	var center := Vector2(270, 242)
	if g._soft_glow_tex != null:
		g.draw_texture_rect(g._soft_glow_tex, Rect2(-122, -155, 784, 784), false, Color("6048FFC9"))
	for i in range(64):
		var point := Vector2((i * 137 + 28) % 540, (i * i * 67 + i * 21 + 74) % 960)
		var alpha := 0.43 + 0.28 * sin(g.time_elapsed * 1.7 + i)
		if i % 6 == 0:
			g._draw_star(point, 5 + i % 4, 1.8, 4, 0, Color(0.8, 0.91, 1, alpha))
		else:
			g.draw_circle(point, 1.4, Color(0.83, 0.89, 1, alpha))
	for i in range(3):
		g.draw_arc(center, 161 + i * 40, 0, TAU, 112, Color("ACA5FF1A"), 1.5, true)

static func home(g) -> void:
	sky(g)
	g._ui_button(g.BTN_TITLE_HELP_RECT, "Help", 18)
	g._ui_button(g.HOME_SETTINGS, "", 16)
	g._draw_gear_icon(g.HOME_SETTINGS.get_center(), WHITE, 33)
	g._ui_button(g.BTN_TITLE_EXIT_RECT, "", 16)
	var exit: Vector2 = g.BTN_TITLE_EXIT_RECT.get_center()
	g.draw_arc(exit, 11, -1, PI + 1, 28, SUB, 3, true)
	g.draw_line(exit + Vector2(0, -14), exit + Vector2(0, -2), SUB, 3, true)
	g._draw_coin_icon(Vector2(206, 54), 16)
	fit(g, Vector2(273, 54), number(g.coins), 21, 94, GOLD)
	# Floating pieces orbit the original wordmark.
	var bob := 5.0 * sin(g.time_elapsed * 1.8)
	for item in [[58, 158, 49, 3, 1], [132, 120, 42, 2, 1], [394, 112, 44, 0, 1], [469, 153, 55, 4, 2], [90, 296, 42, 1, 1], [438, 295, 38, 3, 1]]:
		var sz := float(item[2])
		var pos := Vector2(item[0], item[1] + bob * (1 if item[0] < 270 else -1))
		g._draw_tile(Rect2(pos - Vector2.ONE * sz / 2, Vector2.ONE * sz), item[3], item[4])
	g._draw_ui_icon_rotated("core_t3", Vector2(270, 134 + bob), 87, sin(g.time_elapsed) * 0.12)
	g._draw_ui_icon_rect("logo_wordmark", Rect2(42, 176 + bob * 0.4, 456, 114))
	g._draw_text_centered(Vector2(270, 317), "PERSONAL BEST", 15, SUB)
	g._draw_ui_icon("crown", Vector2(270 - minf(148, g.font_bold.get_string_size(number(g.best_score), 1, -1, 40).x * 0.5 + 30), 359), 40)
	fit(g, Vector2(270, 358), number(g.best_score), 40, 204, GOLD)
	g._ui_button(g.Lab.MAP,"Worlds",17)
	g._ui_button(g.Lab.ENDLESS,"Endless",16)
	if g.has_endless:
		g.draw_circle(g.Lab.ENDLESS.position+Vector2(111,13),4,MINT)
	var play: Rect2 = g.BTN_PLAY_RECT
	g._ui_button(play, "", 26, true)
	g.draw_colored_polygon(PackedVector2Array([Vector2(77, 438), Vector2(77, 469), Vector2(103, 453)]), Color("103C42"))
	g._draw_text_left(Vector2(125, 453), "Continue" if g.has_saved_run else "Campaign", 29, Color("10313E"))
	var detail := "%s   •   Stage %d" % [g._world_name(g.saved_run_stage),g.saved_run_stage] if g.has_saved_run else ("Stage 1   •   Emerald Valley" if g.tutorial_done else "Learn with three quick moves")
	g._draw_text_left(Vector2(126, 479), detail, 16, Color("155451"), false)
	chevron(g, Vector2(459, 454), Color("135250"))
	var done: bool = g.daily_completed_date == GameData.get_today_key()
	g._draw_glossy_btn(g.BTN_DAILY_RECT, Color("39316C"), 23, 5, Color("8872D3"), 2)
	g._draw_ui_icon("daily", Vector2(89, 566), 53)
	g._draw_text_left(Vector2(126, 562), "Daily challenge", 23, WHITE)
	var desc := "Continue today's puzzle" if g.has_saved_daily else ("Completed • Replay" if done else "Win 45 coins today")
	g._draw_text_left(Vector2(126, 587), desc, 16, Color("DBD6FF"), false)
	g._draw_ui_icon("flame", Vector2(409, 566), 32)
	fit(g, Vector2(448, 566), str(g.daily_streak), 20, 44, GOLD)
	if g.has_saved_run:
		g._ui_button(g.BTN_NEW_FROM_TITLE_RECT, "New run", 19)
	var shop: Rect2 = g.BTN_SHOP_FROM_TITLE_RECT if g.has_saved_run else g.BTN_SHOP_WIDE_TITLE_RECT
	g._ui_button(shop, "", 19)
	g._draw_ui_icon("chest", shop.get_center() - Vector2(72, 0), 40)
	g._draw_text_centered(shop.get_center() + Vector2(22, 0), "Shop & themes", 17, WHITE)
	var available: bool = not g.pending_login_reward.is_empty()
	var day: int = g.pending_day if available else g.login_streak
	g._draw_box(g.HOME_REWARD, Color("171E3E"), 22, Color("756141") if available else EDGE, 1)
	g._draw_text_left(Vector2(64, 768), "Daily gift  •  Day %d" % day, 18, GOLD)
	for i in range(7):
		var r := Rect2(64 + i * 36, 791, 30, 32)
		g._draw_box(r, GOLD if i < day else PANEL, 10)
		g._draw_text_centered(r.get_center(), str(i + 1), 15, INK if i < day else SUB)
	if available:
		g._draw_box(Rect2(331, 756, 146, 68), GOLD, 16)
		g._draw_text_centered(Vector2(404, 777), "Claim", 19, INK)
		fit(g, Vector2(404, 802), g.pending_login_reward.label, 13, 136, INK)
	else:
		g._draw_text_centered(Vector2(402, 789), "Collected", 17, MINT)
	g.progress_ui.strip(g, false)

static func chevron(g, center: Vector2, color: Color) -> void:
	g.draw_polyline(PackedVector2Array([center + Vector2(-5,-10), center + Vector2(5,0), center + Vector2(-5,10)]), color, 4, true)

static func hud(g) -> void:
	g._draw_ui_icon("crown", Vector2(40, 35), 27)
	g._draw_text_left(Vector2(59, 40), "BEST", 14, GOLD)
	fit(g, Vector2(72, 62), number(g.best_score), 19, 99)
	fit(g, Vector2(227, 47), number(roundi(g.display_score)), 39+roundi(g.score_pop*5), 193, GOLD if g.fever_active else WHITE)
	g._ui_button(g.BTN_SHOP_RECT, "", 14)
	if g.replaying:
		fit(g,g.BTN_SHOP_RECT.get_center(),"Exit replay",15,102,GOLD)
	else:
		g._draw_coin_icon(Vector2(355, 48), 13)
		fit(g, Vector2(403, 48), number(g.coins), 17, 68, GOLD)
	g._ui_button(g.BTN_PAUSE_RECT, "", 14)
	for x in [477, 490]:
		g._draw_box(Rect2(x, 36, 6, 24), WHITE, 3)
	g._draw_ui_icon("flame", Vector2(37, 96), 27)
	var hot: bool = g.fever_active
	if hot and g.fever_moves == 1:
		g._draw_dyn_box(Rect2(136,83,370,26),Color(1,0.25,0.32,0.24+0.09*sin(g.time_elapsed*10)),12)
	g._draw_text_left(Vector2(55, 101), "FEVER x2" if hot else "FEVER", 14, GOLD if hot else SUB)
	var count: int = g.FEVER_LENGTH if hot else g.FEVER_THRESHOLD
	var filled: int = g.fever_moves if hot else g.fever_charge
	var unit := 218.0 / count
	for i in range(count):
		g._draw_box(Rect2(145 + i * unit, 91, unit - 4, 10), (GOLD if hot else Color("FF9066")) if i < filled else Color("3D466C"), 5)
	var detail := "Combo x%d" % g.combo if g.combo > 1 else "%d / %d" % [filled, count]
	if hot:
		detail = "%d move%s" % [filled, "" if filled == 1 else "s"]
		if g.fever_moves == g.FEVER_LENGTH and g.fever_extensions == 0:
			detail += " • Wild"
	fit(g, Vector2(442, 96), detail, 16, 143, GOLD if hot else WHITE)
	if g.endless:
		g._draw_box(g.GOAL_CARD_FULL_RECT,INK,18,EDGE,1)
		fit(g,Vector2(118,146),"ENDLESS",20,151,MINT)
		fit(g,Vector2(351,146),"No limit   •   %d moves"%g.run_turns,18,276,WHITE)
		return
	var finished: bool = g.motion.finish_time > 0 and g.state == g.State.STAGE_CLEAR and not g.motion.finished_goal.is_empty()
	var kind: String = g.motion.finished_goal[0] if finished else g.stage_goal_kind
	var target: int = g.motion.finished_goal[1] if finished else g.stage_goal_target
	var amount: int = target if finished else g.stage_goal_prog
	var limited: bool = not finished and not g.is_daily_mode and g.stage_stats.get("limit",0)>0
	var bounty: bool = limited or g._is_bounty_unlocked()
	var goal: Rect2 = g.GOAL_CARD_RECT if bounty else g.GOAL_CARD_FULL_RECT
	var tint: Color = g._stage_goal_color().lightened(0.22)
	g._draw_box(goal, INK, 18, EDGE, 1)
	g._draw_box(Rect2(32, 121, 78, 50), PANEL, 13)
	if g.is_daily_mode:
		g._draw_text_centered(Vector2(71, 146), "Daily", 16, LILAC)
	else:
		g._draw_text_centered(Vector2(71, 134), "REPLAY" if g.replaying else ("BOSS" if (g.stage_clear_num if finished else g.stage)%10==0 else "STAGE"), 12, SUB)
		g._draw_text_centered(Vector2(71, 155), str(g.stage_clear_num if finished else g.stage), 21, WHITE)
	var name: String = {"lines":"Clear lines", "fuse":"Fuse gems", "nova":"Fire Novas", "ice":"Crack ice", "defuse":"Defuse timers","stone":"Break stones","chain":"2+ waves","survive":"Survive moves"}.get(kind,"Goal")
	fit(g,Vector2(190,138),name,18,132,WHITE)
	if not g.is_daily_mode:
		g._draw_star(Vector2(goal.end.x-108,137),10,5,5,-PI/2,GOLD)
	fit(g, Vector2(goal.end.x - 52, 138), "%d / %d" % [amount, target], 16, 87, tint)
	var w := goal.end.x - 142.0
	g._draw_box(Rect2(125, 155, w, 9), Color("343E62"), 5)
	var progress := clampf(float(amount if g.reduced_motion or finished else g.display_goal_prog) / maxi(1, target),0,1)
	if not g.reduced_motion:
		tint = tint.lerp(WHITE,g.goal_pulse*0.6)
	if progress > 0:
		g._draw_dyn_box(Rect2(125, 155, maxf(9, w * progress), 9), tint, 5)
	if bounty:
		g._draw_box(g.BOUNTY_CARD_RECT, INK, 18, EDGE, 1)
		if limited:
			var left: int = g._left()
			fit(g,Vector2(452,134),"MOVES LEFT",13,109,SUB)
			fit(g,Vector2(452,155),str(left),22,105,Color("FF8A79") if left<=4 else GOLD)
			return
		g._draw_tile(Rect2(399, 128, 36, 36), g.bounty_color, 1)
		g._draw_text_centered(Vector2(474, 135), "BOUNTY", 12, SUB)
		g._draw_text_centered(Vector2(474, 155), "x2", 21, GOLD)

static func controls(g) -> void:
	var undo: bool = g.can_undo() and g.state == g.State.PLAYING and not g.replaying
	if g.power_mode != g.PowerMode.NONE:
		var line := "Tap a target to preview • Tap the tool to cancel"
		if not g.impact_preview.is_empty():
			var h: Dictionary = g.impact_preview
			line = "Clear %d   •   Specials %d   •   Goal +%d   •   Tap again"%[h.clear,h.special,h.goal]
		fit(g,Vector2(270,705),line,17,474,GOLD)
	elif g.dragging_slot >= 0:
		var r := Rect2(24, 685, 492, 42)
		g._draw_box(r, INK, 14, MINT if g.drag_valid else EDGE, 1)
		if g.drag_valid:
			var p: Dictionary = g.preview
			var outcome := "Place"
			if p.chain.depth > 0:
				outcome = p.chain.label()
			elif p.lines_count and not p.fuses.is_empty():
				outcome = "Superfuse x1.5"
			elif p.lines_count:
				outcome = "Clear %d line%s" % [p.lines_count, "" if p.lines_count == 1 else "s"]
			elif not p.fuses.is_empty():
				outcome = "Prism Star" if p.fuses[0].new_tier == 3 else "Diamond"
			elif p.ice_cracked_cells.size():
				outcome = "Crack ice"
			var hits: int = {"lines":p.lines_count, "fuse":p.fuses.size(), "nova":p.nova_sources.size(), "defuse":p.defused_count, "ice":p.ice_cracked_cells.size(),"survive":1,"chain":int(p.chain.depth>=2),"stone":p.get("broken_stones",0)}.get(g.stage_goal_kind,0)
			if hits > 0:
				outcome += "   •   Goal +%d" % mini(hits, g.stage_goal_target - g.stage_goal_prog)
			fit(g, Vector2(206, 706), outcome, 17, 345, MINT)
			fit(g, Vector2(448, 706), "+%s" % number(p.points), 18, 120, GOLD)
		else:
			g._draw_text_centered(r.get_center(), "Move over empty spaces", 16, SUB)
	else:
		if undo:
			g._ui_button(g.BTN_UNDO_RECT, "Undo • Ad", 15)
		if not g.is_daily_mode and not g.first_move_guide:
			var coaching: String = g._coach()
			if g.tip_timer>0 and g.stage>1 and g._hud_lift()==0 and not g._line_lesson() and g._boss_left()==0 and not g.endless and g.stage!=6 and not (g.stage_stats.get("limit",0) and g._left()<=4):
				coaching = g.tip_text
			if g.stage>=3 and not g.endless and not g._line_lesson() and not g._lesson_bomb() and g._boss_left()==0 and not (g.stage_stats.get("limit",0) and g._left()<=4):
				fit(g,Vector2(157 if undo else 214,705),coaching,15,256 if undo else 368,GOLD)
				fit(g,Vector2(337 if undo else 457,705),"%d/15 +5"%g.fuse_charge,13,83,MINT)
			else:
				fit(g,Vector2(199 if undo else 270,705),coaching,16,338 if undo else 478,GOLD)
		elif g.is_daily_mode and g.growth.target_date == GameData.get_today_key() and g.growth.target >= 0:
			fit(g,Vector2(199 if undo else 270,705),"Score to beat   "+number(g.growth.target),17,335,GOLD)
		elif g.tip_timer > 0 and g._hud_lift() == 0 and not g.first_move_guide:
			fit(g, Vector2(199 if undo else 270, 705), g.tip_text, 16, 348 if undo else 476, GOLD)
		elif g._is_charge_unlocked():
			g._draw_coin_icon(Vector2(42, 705), 13)
			g._draw_text_left(Vector2(63, 710), "Charge %d/15" % g.fuse_charge, 15, GOLD)
			var w := 147.0 if undo else 265.0
			g._draw_box(Rect2(183, 701, w, 9), EDGE, 5)
			if g.fuse_charge:
				g._draw_box(Rect2(183, 701, w * g.fuse_charge / 15.0, 9), GOLD, 5)
			g._draw_text_centered(Vector2(183 + w + 24, 705), "+5", 15, GOLD)
		elif not g.first_move_guide:
			g._draw_text_centered(Vector2(196 if undo else 270, 705), g._stage_goal_hint(), 16, SUB, false)
	var stuck: bool = g.state == g.State.PLAYING and not g._has_any_playable_move()
	for i in range(3):
		var r: Rect2 = [g.BTN_SMASH_RECT, g.BTN_BOMB_RECT, g.BTN_SHUFFLE_RECT][i]
		var count: int = [g.smash_count,g.bomb_count,g.shuffle_count][i]
		var active: bool = [g.power_mode == g.PowerMode.SMASH, g.power_mode == g.PowerMode.BOMB, false][i]
		var tint: Color = [GOLD, Color("FF9999"),Color("79DDFE")][i]
		g._draw_box(r, PANEL if not active else Color("394568"), 18, tint if active or (stuck and count > 0) else EDGE, 2 if active else 1)
		g._draw_ui_icon(["smash","bomb","shuffle"][i], r.get_center() - Vector2(53,0), 35)
		g._draw_text_centered(r.get_center() + Vector2(5,0), "Cancel" if active else ["Smash","Bomb","Shuffle"][i], 16, WHITE)
		if i==1 and g._lesson_bomb():
			fit(g,r.get_center()+Vector2(53,0),"Free",13,38,MINT)
		else:
			g._draw_count_badge(r.get_center() + Vector2(57,0), count, tint)

static func panel(g, rect: Rect2, decorate := true) -> void:
	g._draw_modal_scrim()
	g._draw_box(Rect2(rect.position + Vector2(0, 8), rect.size), Color("090E22"), 34)
	g._draw_box(rect, Color("161E3D"), 34, EDGE, 2)
	if not decorate:
		return
	for side in [-1,1]:
		for i in range(3):
			g._draw_star(Vector2(270 + side * (79 + 26 * i), rect.position.y + 57 + (i % 2) * 15), 8 - i * 2, 2, 4, 0, GOLD if i == 0 else LILAC)

static func settings(g) -> void:
	var home_settings: bool = g.state == g.State.SETTINGS
	if home_settings:
		sky(g)
	panel(g, Rect2(48, 98, 444, 695))
	g._draw_text_centered(Vector2(270, 158), "Settings" if home_settings else "Paused", 29, WHITE)
	for i in range(3):
		var active: bool = [not g.sfx.muted,g.sfx.music_enabled,g.sfx.haptics_enabled][i]
		var r: Rect2 = [g.BTN_SFX_TOGGLE_RECT,g.BTN_MUSIC_TOGGLE_RECT,g.BTN_HAP_TOGGLE_RECT][i]
		g._draw_box(r, Color("183D43") if active else PANEL, 16, MINT if active else EDGE, 1)
		g._draw_text_centered(r.get_center() - Vector2(0,10), ["Sound","Music","Haptics"][i], 16, WHITE)
		g._draw_text_centered(r.get_center() + Vector2(0,11), "ON" if active else "OFF", 13, MINT if active else SUB)
	for i in range(2):
		var r: Rect2 = [g.BTN_CB_TOGGLE_RECT,g.REDUCE_MOTION][i]
		var active: bool = [g.colorblind_mode,g.reduced_motion][i]
		g._draw_box(r, PANEL, 16)
		g._draw_text_left(r.position + Vector2(17,32), ["Colorblind symbols","Reduce motion"][i], 17, WHITE)
		g._draw_box(Rect2(r.end.x - 70,r.position.y + 12,54,28), MINT if active else EDGE,14)
		g.draw_circle(Vector2(r.end.x - (31 if active else 55),r.get_center().y),10, INK if active else WHITE)
	g._ui_button(g.BTN_PAUSE_SHOP_RECT, "Shop & themes", 17)
	g._ui_button(g.BTN_PAUSE_HOWTO_RECT, "How to play", 17)
	g._ui_button(g.BTN_RESUME_RECT, "Done" if home_settings else "Resume", 23, true)
	if not home_settings:
		g._ui_button(g.BTN_PAUSE_RESTART_RECT, "Restart", 17)
		g._ui_button(g.BTN_PAUSE_MENU_RECT, "Home", 17)
		g._ui_button(g.BTN_PAUSE_EXIT_RECT, "Exit game", 16)
	else:
		g._ui_button(g.motion.SETTING,"Graphics    •    "+g.motion.MODES[g.motion.mode]+"    ›",19)
		g._draw_text_centered(Vector2(270,666),"Tap to cycle graphics quality",15,SUB,false)
	g._ui_button(g.BTN_PRIVACY_RECT, "Ad options       •       Privacy policy" if g.monet.can_show_privacy_options() else "Privacy policy", 15)

static func results(g, win: bool) -> void:
	var daily: bool = g.is_daily_mode
	panel(g, Rect2(44,120,452, 642 if win else 682))
	if win and not daily:
		for i in 3:
			g._draw_star(Vector2(196+74*i,181),31 if i==1 else 25,13,5,-PI/2,GOLD if i < g.last_rating else EDGE)
		fit(g,Vector2(270,228),g.last_rating_detail,16,392,SUB)
	else:
		g._draw_ui_icon("daily" if win else ("crown" if g.new_best_flag else "core_t3"), Vector2(270,192), 100)
	var title := "Daily complete" if daily else "Stage %d complete" % g.stage_clear_num
	if not win:
		title = "New personal best!" if g.new_best_flag else "Game over"
	fit(g, Vector2(270,272), title, 32, 402, MINT if win else WHITE)
	fit(g, Vector2(270,333), number(g.score), 56, 390)
	if win:
		var coins: int = g.last_stage_coins * (2 if g.last_stage_coins_doubled else 1)
		var prize := "+%s points    •    +%d coins" % [number(g.last_stage_bonus), coins]
		if g.last_stage_stones > 0 and not daily:
			prize += "    •    %d stone cleared" % g.last_stage_stones
		fit(g, Vector2(270,387), prize, 18, 388, GOLD)
		g._draw_box(Rect2(82,415,376,84), PANEL, 19)
		fit(g, Vector2(270,440), g.last_stage_reward_text, 16, 354, LILAC)
		var upcoming: String = ("%s   •   "%g._world_name(g.stage)) + g._stage_goal_banner_verb()
		if daily:
			upcoming = "%d-day streak   •   %d freezes" % [g.daily_streak,g.streak_freezes]
		fit(g, Vector2(270,472), upcoming, 18, 352)
		g._ui_button(g.BTN_NEXT_STAGE_RECT, "Home" if daily else "Play stage %d" % g.stage, 24, true)
		if coins > 0 and not g.last_stage_coins_doubled:
			g._ui_button(g.BTN_DOUBLE_COINS_RECT, "Double coins   •   Watch ad", 17)
		else:
			g._draw_text_centered(g.BTN_DOUBLE_COINS_RECT.get_center(), "Coins doubled" if coins > 0 else "Reward already claimed", 17, GOLD)
		g._ui_button(g.BTN_SHARE_CLEAR_RECT, "Challenge friends" if daily else "Share score", 17)
	else:
		fit(g, Vector2(270,382), ("Endless   •   %d moves"%g.run_turns) if g.endless else "Stage %d   •   %d moves   •   Best %s" % [g.stage,g.run_turns,number(g.best_score)], 16, 380, SUB)
		for i in range(3):
			var x := 143 + i * 127
			g._draw_text_centered(Vector2(x,418), ["Best combo","Fusions","Novas"][i], 14, SUB)
			g._draw_text_centered(Vector2(x,444), ["x%d" % g.best_combo,str(g.total_fuses),str(g.total_novas)][i], 24, [GOLD,MINT,LILAC][i])
		g._ui_button(g.BTN_RETRY_RECT, "Play again", 23, true)
		if not g.revived_this_run:
			g._ui_button(g.BTN_REVIVE_RECT, "Revive   •   Watch ad", 18)
		else:
			g._draw_text_centered(g.BTN_REVIVE_RECT.get_center(), "Revive used", 16, SUB)
		if g.can_undo():
			g._ui_button(g.BTN_GAMEOVER_UNDO_RECT, "Undo last move   •   Watch ad", 16)
		g._ui_button(g.BTN_GAMEOVER_MENU_RECT, "Home", 17)
		g._ui_button(g.BTN_SHARE_GAMEOVER_RECT, "Share score", 17)
	if g.shop_toast_timer > 0:
		fit(g, Vector2(270,923),g.shop_toast,16,440,MINT)
	g.progress_ui.strip(g, true)

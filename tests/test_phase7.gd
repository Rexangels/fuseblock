extends SceneTree

var checked := 0
var failed := 0

func verify(ok: bool,label: String) -> void:
	checked += 1
	if not ok:
		printerr("FAIL ",label)
		failed += 1

func _initialize() -> void:
	if DisplayServer.get_name() != "headless" or ProjectSettings.get_setting("application/config/name") == "FuseBlock":
		printerr("Use an isolated renamed project.")
		quit(1)
		return
	call_deferred("_play")

func _play() -> void:
	var g = preload("res://scripts/main.gd").new()
	root.add_child(g)
	g.splash_active = false
	g.tutorial_done = true
	g.reduced_motion = true
	g._start_new_game()
	g.stage_ratings = {}
	g.smash_count = 2
	g.shuffle_count = 2
	g.bomb_count = 2
	g._on_press(g.BTN_SHUFFLE_RECT.get_center())
	verify(g.plans.size()==3 and g.shuffle_count==2,"open is free")
	var trays = g.plans.duplicate(true)
	for option in g.plans:
		for piece in option:
			verify(g._can_piece_fit_anywhere(g.grid,piece.cells),"offered piece fits")
	await process_frame
	g._handle_back_action()
	verify(g.plans.is_empty() and g.shuffle_count==2,"cancel is free")
	g._open_shuffle()
	verify(trays==g.plans,"cancel and reopen deterministic")
	g._on_press(g.Lab.card(2).get_center())
	verify(g.shuffle_count==1 and g.tray==trays[2],"chosen tray installed")
	verify(g._perform_undo() and g.shuffle_count==2,"undo restores inventory")
	g._start_new_game()
	g._set_cell(0,0,1,1,0,true)
	g.grid[0][0].stone = true
	g._on_press(g.BTN_SMASH_RECT.get_center())
	g._on_press(g._cell_center(0,0))
	verify(g.smash_count==2 and g.impact_preview.clear==1,"preview armored stone")
	await process_frame
	g._on_press(g._cell_center(0,0))
	verify(g.smash_count==1 and g.grid[0][0]==null,"confirmed smash bypasses ice")
	g._set_cell(5,4,1,2)
	g._set_cell(6,4,2,1,0,true)
	g._on_press(g.BTN_BOMB_RECT.get_center())
	g._on_press(g._cell_center(5,4))
	var removed: int = g.impact_preview.clear
	var before: int = g._free_spaces()
	verify(g.bomb_count==2 and removed>0,"bomb previews special")
	g._on_press(g._cell_center(5,4))
	verify(g.bomb_count==1 and g._free_spaces()-before==removed,"predicted blast")
	verify(not g.grid[4][6].ice,"bomb strips first layer")
	g._start_new_game()
	g._on_press(g.GOAL_CARD_RECT.get_center())
	verify(g.panel7=="goals","star details")
	await process_frame
	g._handle_back_action()
	g.stage_stats = {"moves":6,"fusions":3}
	g._save_classic_run()
	g.stage_stats.clear()
	verify(g._resume_saved_run() and g.stage_stats.moves==6,"resume stats")
	g._complete_stage()
	verify(g.stage_ratings[1]==3 and g.stage==2,"first perfect clear")
	var saved = g._build_run_dict()
	g._return_to_title(false)
	g._on_press(g.Lab.MAP.get_center())
	verify(g.panel7=="map","stage selection")
	await process_frame
	g.map_page = 0
	g._on_press(g.Lab.stage_rect(0).get_center())
	verify(g.replaying and g.stage==1,"replay start")
	var inv = g.replay_inventory.duplicate()
	var xp = g.progress.xp
	g._commit_move(0,g.guide_anchor)
	g._persist_current_state()
	g.stage_stats = {"moves":99}
	g._complete_stage()
	verify(g.state==g.State.TITLE and not g.replaying,"replay ends")
	verify(g.stage_ratings[1]==3 and g.progress.xp==xp,"no rating loss or replay XP")
	verify(inv==[g.smash_count,g.bomb_count,g.shuffle_count,g.coins],"wallet intact")
	g._load_save()
	verify(g.stage_ratings[1]==3,"persistent rating")
	verify(g._resume_saved_run() and g.stage==2 and g._serialize_grid()==saved.grid,"classic preserved")
	for pair in [[6,"stone"],[11,"survive"],[14,"chain"],[20,"nova"]]:
		g.grid = g._create_empty_grid()
		g._setup_stage(pair[0],false)
		verify(g.stage_goal_kind==pair[1] and g._free_spaces()>=8,"stage variant")
	g._start_new_game()
	g.state = g.State.SHOP
	g.coins = 3000
	g.shop_tab = 0
	g.unlocked_themes = ["midnight"]
	g.tried_worlds = []
	g._apply_theme("midnight")
	g._on_shop_press(g._shop_theme_rect(2).get_center())
	verify(g.panel7=="world" and g.coins==3000,"preview without spending")
	await process_frame
	g._on_press(g.Lab.TRY.get_center())
	verify(g.theme.id=="sakura" and g.trial_left==3 and g.coins==3000,"world trial")
	g._load_save()
	verify(g.trial_left==3 and g.tried_worlds.has("sakura"),"trial persistence")
	for i in 3:
		g.state = g.State.PLAYING
		g._complete_stage()
	verify(g.theme.id=="midnight" and g.trial_left==0,"trial expires")
	g.state = g.State.SHOP
	g._on_shop_press(g._shop_theme_rect(2).get_center())
	g._on_press(g.Lab.TRY.get_center())
	verify(g.trial_left==0,"no repeat trial")
	var balance = g.coins
	g._on_press(g.Lab.ACTION.get_center())
	verify(g.coins==balance-2500 and g.theme_id=="sakura","permanent unlock")
	g.smash_count = 98
	balance = g.coins
	verify(not g._buy_powerup_with_coins("smash",3,120,true) and g.coins==balance,"no clipped pack purchase")
	g.smash_count = 1
	g.shuffle_count = 1
	g.bomb_count = 1
	g.coins = 300
	g._start_new_game()
	g._capture_undo_snapshot()
	g._buy_toolkit()
	verify(g.coins==180 and g.smash_count==2 and g.shuffle_count==2 and g.bomb_count==2,"complete toolkit")
	g._buy_powerup_with_coins("bomb",1,45,true)
	g._perform_undo()
	verify(g.coins==135 and g.smash_count==2 and g.bomb_count==3 and g.shuffle_count==2,"paid stock survives undo")
	g.stage_ratings = {1:3,2:3,3:3,4:3,5:3}
	verify(g._world_price("cyber")==4500,"silver discount")
	for stage in range(6,11):
		g.stage_ratings[stage] = 3
	verify(g._world_price("cyber")==4000,"gold discount")
	g._start_new_game()
	g._setup_stage(6,false)
	var p := Vector2i(-1,-1)
	for y in 8:
		for x in 8:
			if g.grid[y][x]!=null and g.grid[y][x].stone:
				p = Vector2i(x,y)
	g.power_mode = g.PowerMode.SMASH
	g._use_powerup_at(p.x,p.y)
	verify(g.stage_goal_prog==1,"smash counts for fortress")
	g._start_new_game()
	g._setup_stage(11,false)
	g._commit_move(0,g.guide_anchor)
	verify(g.stage_goal_prog==1,"survival tracks real placements")
	g._start_new_game()
	g._setup_stage(14,false)
	g.grid = g._create_empty_grid()
	g._set_cell(3,3,1,2)
	g._set_cell(4,3,1,2)
	g.power_mode = g.PowerMode.SMASH
	g._use_powerup_at(3,3)
	verify(g.stage==15,"special pair advances chain goal")
	g._start_daily_challenge()
	var rng_before = g.daily_rng.state
	var held = g._serialize_piece(g.held_piece)
	g._open_shuffle()
	g._handle_back_action()
	verify(g.daily_rng.state==rng_before and held==g._serialize_piece(g.held_piece),"daily browsing is neutral")
	var old_stars = g.stage_ratings.duplicate()
	g._complete_stage()
	verify(g.stage_ratings==old_stars,"daily does not award classic stars")
	print("Phase 7 checks ",checked," failed ",failed)
	quit(int(failed>0))

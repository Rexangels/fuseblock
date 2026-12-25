extends SceneTree

var passed := 0
var failed := 0

func check(ok: bool, name: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		printerr("FAIL ",name)

func _initialize() -> void:
	if DisplayServer.get_name() != "headless" or ProjectSettings.get_setting("application/config/name") == "FuseBlock":
		quit(1)
		return
	call_deferred("play")

func play() -> void:
	var g = preload("res://scripts/main.gd").new()
	root.add_child(g)
	g.splash_active = false
	g.tutorial_done = true
	g.reduced_motion = true
	g.best_stage=1
	g._start_new_game()
	g._brief()
	check(g.panel7=="brief","start briefing")
	g._on_press(g._slot_rect(0).get_center())
	check(g.dragging_slot==-1,"briefing blocks moves")
	g._on_press(g.Lab.CLOSE.get_center())
	check(g.panel7.is_empty(),"start")
	g._setup_stage(4,false)
	check(g._line_lesson(),"line guide")
	g._save_classic_run()
	check(g._resume_saved_run() and g._line_lesson(),"guide restored")
	var hint: Array = g.stage_stats.lesson
	g._commit_move(hint[0],hint[1])
	check(g.stage==5,"guided move clears line")
	g._on_press(g.BTN_NEXT_STAGE_RECT.get_center())
	check(g.panel7=="brief" and g._left()>0,"move budget")
	g._on_press(g.Lab.CLOSE.get_center())
	g._start_new_game(false,6,1,123)
	g.bomb_count = 0
	g._on_press(g.BTN_BOMB_RECT.get_center())
	check(g.power_mode==g.PowerMode.BOMB and g._lesson_bomb(),"practice without stock")
	g._on_press(g._cell_center(5,5))
	check(g._lesson_bomb(),"preview costs nothing")
	g._on_press(g._cell_center(5,5))
	check(g.bomb_count==0 and not g._lesson_bomb(),"demo consumed once")
	check(g._perform_undo() and g._lesson_bomb(),"undo restores demo")
	g.stage_stats.moves = g.stage_stats.limit
	g._check_game_over()
	check(g.panel7=="retry","out of placements")
	g._handle_back_action()
	check(g.state==g.State.TITLE and g.has_saved_run,"exit preserves retry")
	g._on_press(g.BTN_PLAY_RECT.get_center())
	check(g.panel7=="retry","resume does not bypass failure")
	var limit: int = g.stage_stats.limit
	g._on_press(g.Lab.ACTION.get_center())
	check(g.stage==6 and g.score==123 and g.stage_goal_prog==0,"retry same stage")
	check(g._left()==limit+3 and g.bomb_count==0,"assist and wallet")
	for i in 4:
		g.stage_stats.moves=g.stage_stats.limit
		g._check_game_over()
		g._on_press(g.Lab.ACTION.get_center())
	check(g._left()==limit+9,"bounded assistance")
	g._start_new_game(false,9,2)
	check(g._line_lesson() and g._left()==35,"line retry has concrete hint")
	var assist: Array = g.stage_stats.lesson
	g._commit_move(assist[0],assist[1])
	check(g.stage_goal_prog>=1 and g.stage==9 and g._left()==34,"assisted line still costs a move")
	g._start_new_game(false,10)
	g._advance_stage_progress("nova",g.stage_goal_target)
	check(g.stage==10 and g._boss_left()>0,"boss needs both goals")
	g.stage_stats.fusions=g.stage_stats.boss-1
	g.stage_stats.moves=g.stage_stats.limit-1
	g.grid=g._create_empty_grid()
	g._set_cell(3,2,g.tray[0].color)
	g._commit_move(0,g.guide_anchor)
	check(g.stage==11 and g.state==g.State.STAGE_CLEAR,"last move boss win")
	g._return_to_title(false)
	g._on_press(g.Lab.MAP.get_center())
	g._on_press(g.Lab.stage_rect(0).get_center())
	check(g.stage==11 and g.panel7=="brief","resume from world map")
	g._return_to_title(true)
	g._on_press(g.Lab.ENDLESS.get_center())
	check(g.endless and g.panel7=="freeplay","endless intro")
	g._on_press(g.Lab.CLOSE.get_center())
	g._advance_stage_progress("fuse",50)
	check(g.state==g.State.PLAYING and g.stage_goal_kind=="endless","no campaign goals")
	g._commit_move(0,g.guide_anchor)
	var free: Array = g._serialize_grid()
	g._return_to_title(true)
	check(g.has_endless and g.saved_run_stage==11,"parallel slots")
	check(g._resume_saved_run() and g.stage==11 and not g.endless,"original campaign")
	g._return_to_title(true)
	g._open_endless()
	check(g.endless and g.run_turns==1 and g._serialize_grid()==free,"endless resume")
	g._clear_classic_run()
	check(g.has_saved_run and not g.has_endless,"endless clear isolated")
	g._return_to_title(false)
	g._start_daily_challenge(true)
	check(not g.endless and not g.stage_stats.has("limit"),"daily isolated")
	check(g._world_name(11)=="Frozen Kingdom" and g._world_name(51)=="Crystal Nova","regions")
	check(g.gem_art.ice_low_texture!=null and g.gem_art.ice_low_texture!=g.gem_art.ice_overlay_texture,"baked frost")
	print("Phase 8 ",passed," passed, ",failed," failed")
	quit(int(failed>0))

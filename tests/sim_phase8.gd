extends "res://tests/simulate_balance.gd"

# Same board policy on both builds. A cautious player uses at most one item
# per placement at 36 occupied cells, after trying Hold if already blocked.
func _play() -> void:
	var g := SimGame.new()
	root.add_child(g)
	g.splash_active = false
	g.sfx.muted = true
	g.reduced_motion = true
	g.tutorial_done = true
	var n := int(OS.get_cmdline_user_args()[0]) if OS.get_cmdline_user_args().size() else 100
	for policy in [0,1,2]:
		for trial in n:
			seed(7000+trial)
			g.smash_count = 2
			g.bomb_count = 2
			g.shuffle_count = 2
			g.coins = 25
			if "stage_ratings" in g:
				g.set("stage_ratings",{})
			g._start_new_game()
			g._commit_move(0,g.guide_anchor)
			var failed_stage := 0
			var pressure := 0
			var spent := 0
			var uses := [0,0,0]
			var occupied := 0
			var samples := 0
			var first := 0
			for step in 160:
				if g.panel7 == "retry":
					failed_stage = g.stage
					break
				if g.panel7=="brief":
					g._on_press(g.Lab.CLOSE.get_center())
				if g.run_turns >= 120:
					break
				if g.state == g.State.STAGE_CLEAR:
					g._on_press(g.BTN_NEXT_STAGE_RECT.get_center())
				if g.state != g.State.PLAYING:
					break
				g._reset_visuals()
				if policy==2 and g._line_lesson():
					var lesson: Array = g.stage_stats.lesson
					g._commit_move(lesson[0],lesson[1])
					continue
				if policy==2 and g._lesson_bomb():
					var best := -1
					var aim := Vector2i.ZERO
					for y in 8:
						for x in 8:
							var hits := 0
							for row in range(maxi(0,y-1),mini(8,y+2)):
								for col in range(maxi(0,x-1),mini(8,x+2)):
									if g.grid[row][col]!=null and g.grid[row][col].stone:
										hits += 1
							if hits>best:
								best=hits
								aim=Vector2i(x,y)
					g.power_mode = g.PowerMode.BOMB
					g._use_powerup_at(aim.x,aim.y)
					continue
				if not g._has_any_playable_move() and g._can_hold():
					for slot in 3:
						if g.tray[slot] != null and g._hold(slot):
							break
				var cells := 0
				var target := Vector2i.ZERO
				var rank := -1
				for y in 8:
					for x in 8:
						var tile = g.grid[y][x]
						if tile == null:
							continue
						cells += 1
						var weight := int(tile.get("ice",false))*3 + int(tile.get("stone",false))*2 + int(tile.get("hazard",0)>0)*4 + int(x>0 and x<7 and y>0 and y<7)
						if weight > rank:
							target = Vector2i(x,y)
							rank = weight
				occupied += cells
				samples += 1
				var stuck := not g._has_any_playable_move()
				if cells >= 36 or stuck:
					pressure += 1
					if policy:
						var item := 2 if stuck and cells < 64 else (0 if rank >= 4 else 1)
						var kind: String = ["smash","bomb","shuffle"][item]
						if g._powerup_count(kind) == 0 and g.coins >= g.REFILL_COIN_COST:
							if g._buy_powerup_with_coins(kind,1,g.REFILL_COIN_COST,true):
								spent += g.REFILL_COIN_COST
						var before := g._powerup_count(kind)
						if before > 0:
							if item == 2:
								g._use_shuffle()
							else:
								g.power_mode = g.PowerMode.SMASH if item == 0 else g.PowerMode.BOMB
								g._use_powerup_at(target.x,target.y)
							uses[item] += before - g._powerup_count(kind)
							if first == 0:
								first = g.stage
							if g.state == g.State.STAGE_CLEAR:
								continue
				if not g._has_any_playable_move():
					break
				var move := _choose_move(g,g.stage_goal_kind=="lines" and trial%2==0)
				g._commit_move(move[0],move[1])
			var stars := 0
			if "stage_ratings" in g:
				for score in g.get("stage_ratings").values():
					stars += int(score)
			print("P8 ",JSON.stringify([policy,trial,g.run_turns,g.stage-1,occupied,samples,pressure,uses[0],uses[1],uses[2],spent,g.coins,g.smash_count+g.bomb_count+g.shuffle_count,first,stars,failed_stage]))
			await process_frame
	quit()

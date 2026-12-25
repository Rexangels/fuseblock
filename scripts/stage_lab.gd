extends RefCounted

# A bounded scan of straight shapes. No gameplay RNG is consumed by browsing.
static func choices(g) -> Array:
	var safe := [null,null,null]
	var fusion := [null,null,null]
	var lines := [null,null,null]
	var best := [-1,-1,-1]
	for length in range(1,5):
		for axis in [Vector2i.RIGHT,Vector2i.DOWN]:
			if length == 1 and axis == Vector2i.DOWN:
				continue
			var shape: Array[Vector2i] = []
			for j in length:
				shape.append(axis*j)
			for y in 8:
				for x in 8:
					if not g._can_place(g.grid,shape,x,y):
						continue
					var density := 0
					var neighbors := [0,0,0,0,0]
					var seen := {}
					for k in 8:
						var other = g.grid[y][k] if axis.x else g.grid[k][x]
						density += int(other != null)
					for cell in shape:
						for dir in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
							var p: Vector2i = Vector2i(x,y)+cell+dir
							if not g._in_bounds(p.x,p.y) or seen.has(p):
								continue
							seen[p] = true
							var tile = g.grid[p.y][p.x]
							if tile != null and not tile.stone and not tile.ice:
								neighbors[tile.color] += 1
					var matches: int = neighbors.max()
					var color := neighbors.find(matches)
					var ranks := [10-abs(2-length),matches*5-abs(2-length),density+length]
					for option in 3:
						if ranks[option] <= best[option]:
							continue
						best[option] = ranks[option]
						var dest: Array = [safe,fusion,lines][option]
						var idx := 0
						for slot in 3:
							if g.tray[slot] == null:
								continue
							var pieces: Array[Vector2i] = shape.duplicate()
							if option == 0 and idx == 0:
								pieces = [Vector2i.ZERO]
							elif option == 1 and idx == 1 and pieces.size()>1:
								pieces.pop_back()
							elif option == 2 and idx > 0:
								pieces.resize(maxi(1,pieces.size()-idx))
							dest[slot] = {"color":(color+[2,0,1][option]+idx)%5,"cells":pieces,
								"bounds":GameData.get_bounds(pieces),"can_fit":true,"scale":1.0}
							idx += 1
	return [] if safe.count(null)==3 else [safe,fusion,lines]

static func impact(g, center: Vector2i) -> Dictionary:
	var cells: Array[Vector2i] = []
	var radius := int(g.power_mode == g.PowerMode.BOMB)
	for dy in range(-radius,radius+1):
		for dx in range(-radius,radius+1):
			var p := center+Vector2i(dx,dy)
			if g._in_bounds(p.x,p.y) and g.grid[p.y][p.x] != null:
				cells.append(p)
	var chain = g.Reaction.new()
	chain.resolve(g.grid,cells,g.fever_active)
	var cleared := 0
	var goals := 0
	for p in chain.hits:
		var tile = g.grid[p.y][p.x]
		var removed: bool = not tile.ice or (radius == 0 and p == center)
		cleared += int(removed)
		match g.stage_goal_kind:
			"stone": goals += int(removed and tile.stone)
			"ice": goals += int(tile.ice)
			"defuse": goals += int(removed and tile.hazard > 0)
	if g.stage_goal_kind == "nova":
		goals = chain.stars.size()
	if g.stage_goal_kind == "chain":
		goals = int(chain.depth >= 2)
	return {"hits":chain.hits,"clear":cleared,"goal":mini(goals,g.stage_goal_target-g.stage_goal_prog),
		"special":chain.diamonds.size()+chain.stars.size()}

const ENDLESS := Rect2(35,329,126,55)
const MAP := Rect2(379,329,126,55)
const CLOSE := Rect2(86,747,368,57)
const ACTION := Rect2(86,650,368,64)
const TRY := Rect2(86,565,368,63)
const Ui = preload("res://scripts/game_ui.gd")

static func card(i: int) -> Rect2:
	return Rect2(61,270+119*i,418,105)

static func stage_rect(i: int) -> Rect2:
	return Rect2(62+213*(i%2),251+76*(i/2),202,66)

static func press(g,pos: Vector2) -> void:
	if g.panel7=="retry" and ACTION.has_point(pos):
		g._retry_stage()
		return
	if CLOSE.has_point(pos):
		if g.panel7=="retry":
			g._return_to_title(true)
			return
		if g.panel7=="brief":
			g._track7("stage_begin",{"attempt":g.stage_stats.get("attempt",1),"limit":g.stage_stats.get("limit",0)})
		g._reset_choices()
		return
	match g.panel7:
		"shuffle":
			for i in 3:
				if card(i).has_point(pos):
					g._choose_plan(i)
					return
		"world":
			if ACTION.has_point(pos):
				g._world_action(false)
			elif TRY.has_point(pos):
				g._world_action(true)
		"map":
			for i in 10:
				var s: int = g.map_page*10+i+1
				if stage_rect(i).has_point(pos) and g.has_saved_run and s == g.saved_run_stage and s == g.best_stage:
					g._reset_choices()
					if g._resume_saved_run():
						g._brief()
					return
				if stage_rect(i).has_point(pos) and s < g.best_stage:
					g._start_replay(s)
					return
			if Rect2(60,642,420,68).has_point(pos):
				g.map_page = clampi(g.map_page+(-1 if pos.x < 270 else 1),0,maxi(4,(g.best_stage-1)/10))

static func draw(g) -> void:
	if g.panel7.is_empty():
		return
	Ui.panel(g,Rect2(34,123,472,714),false)
	var title := ""
	var description := ""
	match g.panel7:
		"shuffle":
			title = "Smart Shuffle"
			description = "Tap a tray to spend 1 Shuffle"
			for i in 3:
				var r := card(i)
				g._draw_box(r,Ui.PANEL,17,Ui.EDGE,1)
				Ui.fit(g,r.position+Vector2(72,50),["Small","Match","Lines"][i],19,118,Ui.MINT)
				for j in 3:
					var piece = g.plans[i][j]
					var center := r.position+Vector2(174+j*91,52)
					if piece == null:
						Ui.fit(g,center,"Used",14,78,Ui.SUB)
						continue
					var size := minf(29,76.0/maxi(piece.bounds.x,piece.bounds.y))
					for c in piece.cells:
						g._draw_tile(Rect2(center+(Vector2(c)-Vector2(piece.bounds)*0.5)*size,Vector2.ONE*(size-1)),piece.color,1)
			Ui.fit(g,Vector2(270,677),"All pieces fit individually. Hold is unchanged.",16,404,Ui.SUB)
		"map":
			var start: int = g.map_page*10+1
			var color := Color(g.WORLD_COLORS[g._world_index(start)])
			title = g._world_name(start)
			var focus: String = ["Core skills","Extra ice","More timers","Tighter limits","Ice + timers"][g._world_index(start)]
			description = "%s   •   %d stars earned"%[focus,g._star_total()]
			for i in 10:
				var s := start+i
				var r := stage_rect(i)
				var done: bool = s < g.best_stage
				var current: bool = s == g.best_stage
				g._draw_box(r,Ui.PANEL,14,color if current else Ui.EDGE,2 if current else 1)
				Ui.fit(g,r.get_center()-Vector2(0,12),("Boss %d" if i==9 else "Stage %d")%s,18,168,color if done or current else Ui.SUB)
				var count: int = g.stage_ratings.get(s,0)
				Ui.fit(g,r.get_center()+Vector2(0,13),("%d / 3 stars"%count) if done else (("Resume" if g.has_saved_run and s==g.saved_run_stage else "Reached") if current else "Locked"),14,165,Ui.GOLD if count else Ui.SUB)
			if g.map_page > 0:
				g._ui_button(Rect2(62,642,196,62),"Previous",17)
			if g.map_page < maxi(4,(g.best_stage-1)/10):
				g._ui_button(Rect2(282,642,196,62),"Next",17)
			Ui.fit(g,Vector2(270,724),"Tap a cleared stage to replay for stars.",16,423,Ui.SUB)
		"world":
			var t := GameData.get_theme(g.shop_world)
			title = t.name
			description = {"sunset":"Arcade sparks   /   Top Score Streak","sakura":"Petal trails   /   Midnight Geometry","cyber":"Neon arcs   /   Summit of the Stars"}[g.shop_world]
			g._draw_box(Rect2(71,279,398,204),t.bg,20,t.frame_border,3)
			for j in 2:
				for i in 5:
					var p := Vector2(126+i*72,342+79*j)
					g._draw_box(Rect2(p-Vector2(29,29),Vector2(58,58)),t.shadows[i],14)
					g._draw_box(Rect2(p-Vector2(29,31),Vector2(58,54)),t.colors[i],13)
					g.draw_circle(p-Vector2(11,14),6,t.highlights[i])
					if j:
						g._draw_ui_icon("core_t3",p,37)
			Ui.fit(g,Vector2(270,521),"Cosmetic only   •   Balance %d coins"%g.coins,17,401,Ui.SUB)
			if not g.tried_worlds.has(t.id) and g.trial_world.is_empty():
				g._ui_button(TRY,"Try for 3 Campaign stages",18)
			else:
				Ui.fit(g,TRY.get_center(),"Trial active • %d clears left"%g.trial_left if g.trial_left else "Trial used",17,356,Ui.SUB)
			g._ui_button(ACTION,"Unlock for %d coins"%g._world_price(t.id),19,true)
		"freeplay":
			title = "Endless"
			description = "Build your score at your own pace"
			for i in 3:
				var r := card(i)
				g._draw_box(r,Ui.PANEL,18)
				Ui.fit(g,r.get_center()-Vector2(0,16),["No move limit","Make space","Separate save"][i],22,374,Ui.MINT)
				Ui.fit(g,r.get_center()+Vector2(0,19),["Keep placing pieces until the board fills.","Match 3 or fill a row or column.","Campaign stays safe. Tools are shared."][i],16,388,Ui.WHITE)
		"retry":
			title = "Out of moves"
			description = "%s   /   Stage %d" % [g._world_name(g.stage),g.stage]
			g._draw_box(Rect2(62,274,416,181),Ui.PANEL,20)
			Ui.fit(g,Vector2(270,315),g._stage_goal_title(),24,390,Ui.GOLD)
			Ui.fit(g,Vector2(270,362),g._coach() if g._boss_left()>0 else g._stage_goal_hint(),18,388,Ui.WHITE)
			Ui.fit(g,Vector2(270,410),"Attempt %d   •   %d moves used"%[g.stage_stats.attempt,g.stage_stats.moves],17,382,Ui.SUB)
			var bonus := 3 if g.stage_stats.attempt<=3 else 0
			Ui.fit(g,Vector2(270,516),"Try again with %d moves"%(g.stage_stats.limit+bonus),24,412,Ui.MINT)
			Ui.fit(g,Vector2(270,566),"Fresh board. Spent tools stay spent.",17,400,Ui.SUB)
			Ui.fit(g,Vector2(270,600),"Score returns to %d."%g.stage_stats.bank,17,400,Ui.SUB)
			g._ui_button(ACTION,"Retry stage   •   Free",21,true)
		"brief","goals":
			title = "%s %d"%["Boss" if g.stage%10==0 else "Stage",g.stage]
			var limit: int = g.stage_stats.get("limit",0)
			description = "%s   /   %s"%[g._world_name(g.stage),("%d moves left"%g._left()) if limit else "No move limit"]
			var accent := Color(g.WORLD_COLORS[g._world_index(g.stage)])
			g._draw_box(Rect2(60,264,420,177),Ui.PANEL,20,accent,2)
			Ui.fit(g,Vector2(270,300),g._stage_goal_banner_verb(),25,388,accent)
			Ui.fit(g,Vector2(270,346),g._stage_goal_hint(),17,394,Ui.WHITE)
			var note := "Progress   %d / %d"%[g.stage_goal_prog,g.stage_goal_target]
			if g.stage_stats.has("boss"):
				note += "   +   Fusions %d / %d"%[mini(g.stage_stats.get("fusions",0),g.stage_stats.boss),g.stage_stats.boss]
			Ui.fit(g,Vector2(270,396),note,18,386,Ui.GOLD)
			Ui.fit(g,Vector2(270,477),"EXTRA STARS   •   OPTIONAL",15,398,Ui.SUB)
			for i in 2:
				var y := 526+i*59
				g._draw_star(Vector2(94,y),14,7,5,-PI/2,Ui.GOLD)
				var msg: String = ("Finish in %d moves  •  %d used"%[g._star_limit(),g.stage_stats.get("moves",0)]) if i==0 else g._mastery_goal()+("    •   Done" if g._mastered() and g._mastery_goal()!="Use no tools" else "")
				Ui.fit(g,Vector2(282,y),msg,19,330,Ui.WHITE)
			var tip: String = "Clear the goal to reach Stage %d."%(g.stage+1)
			if g.replaying:
				tip = "Replay for stars. Your campaign is safe."
			elif g._line_lesson():
				tip = "Place the outlined piece on the gold marks."
			elif g._lesson_bomb():
				tip = "Try a free Bomb. Tap twice to confirm."
			elif g.stage_goal_kind=="lines":
				tip = "Build a full row. Mixed colors count."
			elif limit:
				tip = "Only placing a piece costs a move."
			Ui.fit(g,Vector2(270,658),tip,17,417,accent)
			Ui.fit(g,Vector2(270,704),"Tap the goal during play to review this card.",15,418,Ui.SUB)
	Ui.fit(g,Vector2(270,178),title,30,412)
	Ui.fit(g,Vector2(270,222),description,16,430,Ui.SUB)
	var label: String = {"retry":"Save & home","brief":"Let's play","goals":"Resume","freeplay":"Play Endless"}.get(g.panel7,"Back")
	g._ui_button(CLOSE,label,20,g.panel7 in ["brief","freeplay"])

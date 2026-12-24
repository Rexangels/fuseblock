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

const MAP := Rect2(379,329,126,55)
const CLOSE := Rect2(86,747,368,57)
const ACTION := Rect2(86,650,368,64)
const TRY := Rect2(86,565,368,63)
const Ui = preload("res://scripts/game_ui.gd")

static func card(i: int) -> Rect2:
	return Rect2(61,270+119*i,418,105)

static func stage_rect(i: int) -> Rect2:
	return Rect2(62+142*(i%3),255+92*(i/3),131,80)

static func press(g,pos: Vector2) -> void:
	if CLOSE.has_point(pos):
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
			for i in 12:
				var s: int = g.map_page*12+i+1
				if stage_rect(i).has_point(pos) and s < g.best_stage:
					g._start_replay(s)
					return
			if Rect2(60,642,420,68).has_point(pos):
				g.map_page = clampi(g.map_page+(-1 if pos.x < 270 else 1),0,maxi(0,(g.best_stage-2)/12))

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
			title = "Mastery   •   %d stars"%g._star_total()
			description = "Replay cleared stages on a fresh board"
			for i in 12:
				var s: int = g.map_page*12+i+1
				var r := stage_rect(i)
				g._draw_box(r,Ui.PANEL,14)
				Ui.fit(g,r.get_center()-Vector2(0,12),"Stage %d"%s,17,124,Ui.WHITE if s<g.best_stage else Ui.SUB)
				var count: int = g.stage_ratings.get(s,0)
				Ui.fit(g,r.get_center()+Vector2(0,15),("%d / 3 stars"%count) if s<g.best_stage else "Locked",14,114,Ui.GOLD if count else Ui.SUB)
			if g.map_page > 0:
				g._ui_button(Rect2(62,642,196,62),"Previous",17)
			if (g.map_page+1)*12 < g.best_stage-1:
				g._ui_button(Rect2(282,642,196,62),"Next",17)
			if g.best_stage <= 13:
				Ui.fit(g,Vector2(270,676),"Clear Stage 1 to unlock replays" if g.best_stage==1 else "Tap a stage to improve your rating",17,405,Ui.MINT)
			Ui.fit(g,Vector2(270,724),"Stars only   •   No coins, XP or inventory spent",15,423,Ui.SUB)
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
				g._ui_button(TRY,"Try for 3 Classic stages",18)
			else:
				Ui.fit(g,TRY.get_center(),"Trial active • %d clears left"%g.trial_left if g.trial_left else "Trial used",17,356,Ui.SUB)
			g._ui_button(ACTION,"Unlock for %d coins"%g._world_price(t.id),19,true)
		"goals":
			title = "Stage %d   •   Stars"%g.stage
			description = "Clear the goal to advance. Extra stars are optional."
			var texts := [g._stage_goal_banner_verb(),"Finish in %d moves"%g._star_limit(),g._mastery_goal()]
			for i in 3:
				var r := card(i)
				g._draw_box(r,Ui.PANEL,18)
				g._draw_star(r.position+Vector2(27,52),14,7,5,-PI/2,Ui.GOLD)
				Ui.fit(g,r.get_center()-Vector2(0,15),texts[i],21,324,Ui.WHITE)
				var note: String = [g._stage_goal_hint(),"%d moves used"%g.stage_stats.get("moves",0),"Achieved" if g._mastered() else "Bonus objective"][i]
				Ui.fit(g,r.get_center()+Vector2(0,20),note,16,324,Ui.MINT)
	Ui.fit(g,Vector2(270,178),title,30,412)
	Ui.fit(g,Vector2(270,222),description,16,430,Ui.SUB)
	g._ui_button(CLOSE,"Back",18)

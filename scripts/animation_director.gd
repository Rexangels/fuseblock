extends RefCounted

# Gameplay commits immediately. Only presentation is allowed on this clock.
const MODES := ["Auto","Low","Balanced","High"]
const SETTING := Rect2(82,574,376,70)
var rng := RandomNumberGenerator.new()
var mode := 0
var quality := 2
var auto_quality := 2
var sample_time := 0.0
var frames := 0
var fast_windows := 0
var reduced := false
var queue: Array[Dictionary] = []
var pool: Array[Dictionary] = []
var clock := 0.0
var tap := Vector2(-999,-999)
var press_time := 0.0
var screen := -1
var enter := 0.0
var finish_time := 0.0
var finished_grid := []
var finished_goal := []
var tab_x := 0.0
var tilt := 0.0
var lift := 0.0
var tray_time := 0.0
var shuffle_time := 0.0
var hold_time := 0.0
var hold_slot := 0
var undo_time := 0.0
var undo_cells := []
var ghosts := []
var landing := []
var pulse := 0.0
var fever_time := 0.0
var fever_score := 0
var fever_chains := 0
var fever_novas := 0
var rewards := []
var reward_time := 0.0
var claim_time := 0.0
var claim_pos := Vector2.ZERO
var old_xp := 0
var theme_time := 0.0
var idle := 0.0
var glints: Node2D
var last_move := []

func configure(setting: int, quiet: bool) -> void:
	if setting != mode:
		sample_time = 0
		frames = 0
		fast_windows = 0
		auto_quality = 2
	mode = clampi(setting,0,3)
	quality = auto_quality if mode == 0 else mode-1
	reduced = quiet

func sample(dt: float) -> void:
	if mode != 0 or dt > 0.25:
		return
	sample_time += dt
	frames += 1
	if sample_time >= 2.0:
		var fps := frames/sample_time
		fast_windows = fast_windows+1 if fps > 57 else 0
		if fps < 46:
			auto_quality = maxi(0,auto_quality-1)
		elif fast_windows >= 4:
			auto_quality = mini(2,auto_quality+1)
			fast_windows = 0
		quality = auto_quality
		frames = 0
		sample_time = 0

func count(requested: int, active: int) -> int:
	if reduced:
		return 0
	return maxi(0,mini([52,124,212][quality]-active,ceili(requested*[0.3,0.65,1.0][quality])))

func acquire() -> Dictionary:
	if not pool.is_empty():
		return pool.pop_back()
	return {}

func recycle(p: Dictionary) -> void:
	if pool.size() < 212:
		pool.append(p)

func later(delay: float, action: Callable) -> void:
	if reduced or delay <= 0:
		action.call()
	else:
		# Descending time with stable order for ties. Pop from the back on impact.
		var due := clock+delay
		var event := {"due":due,"action":action}
		var index := queue.bsearch_custom(event,func(a,b): return a.due > b.due)
		queue.insert(index,event)

func cancel() -> void:
	queue.clear()
	finish_time = 0
	finished_grid.clear()
	finished_goal.clear()
	ghosts.clear()
	landing.clear()
	last_move.clear()
	pulse = 0
	hold_time = 0
	undo_time = 0
	shuffle_time = 0
	fever_time = 0
	fever_score = 0
	fever_chains = 0
	fever_novas = 0

func notify_reward(title: String, subtitle: String, major := false) -> void:
	rewards.append([title,subtitle,major])
	if rewards.size() == 1:
		reward_time = 1.55

func claim(g, origin: Vector2, before: int, level: int) -> void:
	claim_time = 0.82
	claim_pos = origin
	old_xp = before
	g.sfx.coin()
	if g.progress.level() > level:
		# The prize is already saved. Wait for XP to reach the threshold visually.
		later(0.48,celebrate.bind(g,g.progress.level(),g.progress.title()))

func celebrate(g, lv: int, title: String) -> void:
	notify_reward("Level %d" % lv,title,true)
	g.sfx.chest_open()

func advance(g, dt: float) -> bool:
	configure(mode,g.reduced_motion)
	if screen != g.state:
		if g.state != g.State.STAGE_CLEAR:
			finished_grid.clear()
			finished_goal.clear()
		if screen == g.State.PROGRESS:
			claim_time = 0
		finish_time = 0
		if not reduced and screen == g.State.PLAYING and g.state in [g.State.STAGE_CLEAR,g.State.GAME_OVER] and (not queue.is_empty() or pulse > 0):
			finish_time = 0.64 if not queue.is_empty() else 0.24
		screen = g.state
		enter = 0.2
		press_time = 0.0
		tab_x = g.progress_ui.tab
		idle = 0
	var playing: bool = screen == g.State.PLAYING
	if playing:
		sample(dt)
	# Keep menus inexpensive without delaying touch input or running animations.
	if not playing and finish_time <= 0 and not g.splash_active and enter <= 0 and press_time <= 0 and claim_time <= 0 and rewards.is_empty() and theme_time <= 0 and not g.monet.mock_ad_active and screen != g.State.PRACTICE:
		idle += dt
		if idle < (0.12 if reduced else 0.032):
			return false
	idle = 0
	clock += dt
	if finish_time > 0:
		finish_time = maxf(0,finish_time-dt)
	else:
		enter = maxf(0,enter-dt)
	press_time = maxf(0,press_time-dt)
	lift = minf(1,lift+dt*10)
	tilt *= exp(-14*dt)
	tab_x = lerpf(tab_x,g.progress_ui.tab,1-exp(-25*dt)) if not reduced else float(g.progress_ui.tab)
	tray_time = maxf(0,tray_time-dt)
	shuffle_time = maxf(0,shuffle_time-dt)
	hold_time = maxf(0,hold_time-dt)
	undo_time = maxf(0,undo_time-dt)
	pulse = maxf(0,pulse-dt)
	fever_time = maxf(0,fever_time-dt)
	claim_time = maxf(0,claim_time-dt)
	theme_time = maxf(0,theme_time-dt)
	if finish_time <= 0 and not rewards.is_empty() and screen in [g.State.TITLE,g.State.PLAYING,g.State.PROGRESS,g.State.STAGE_CLEAR,g.State.GAME_OVER]:
		reward_time -= dt
		if reward_time <= 0:
			rewards.pop_front()
			reward_time = 1.55
	while not queue.is_empty():
		if queue.back().due > clock:
			break
		var event: Dictionary = queue.pop_back()
		if playing or screen in [g.State.STAGE_CLEAR,g.State.GAME_OVER] or event.action.get_method() == &"celebrate":
			event.action.call()
	for i in range(ghosts.size()-1,-1,-1):
		if ghosts[i].end <= clock:
			ghosts.remove_at(i)
	return true

func board(g) -> void:
	if reduced:
		return
	if fever_time > 0:
		var progress := 1-fever_time/0.7
		for i in 9:
			var a := clampf(progress*1.45-i*0.045,0,1)
			for side in [-1,1]:
				var from := Vector2(255,96)
				var dest := Vector2(270+238*side,190+480*a)
				var point := from.lerp(dest,minf(1,a*4))
				g._draw_star(point,(11-i*0.8)*(1-a*a),3,4,progress*PI,g.Ui.GOLD)
	if pulse > 0:
		var f := pulse/0.24
		for pos in landing:
			g._draw_dyn_box(g._cell_rect(pos.x,pos.y).grow(5*(1-f)),Color(1,1,1,0.09*f),12,Color(0.6,1,1,f*0.8),2)
	for item in ghosts:
		var f := clampf((item.end-clock)/0.135,0,1)
		var r: Rect2 = g._cell_rect(item.pos.x,item.pos.y)
		if item.ice:
			g._draw_dyn_box(r,Color(0.65,0.91,1,0.38*f),10,Color(0.75,1,1,f),2)
			for i in 5:
				var dir := Vector2.from_angle(i*1.257+0.3)
				g.draw_polyline(PackedVector2Array([r.get_center(),r.get_center()+dir*11+dir.orthogonal()*4,r.get_center()+dir*23]),Color(1,1,1,f),2,true)
		else:
			g._draw_tile(r,item.color,item.tier,f,1-f,0.8+0.2*f,0.25+0.75*f)
	if undo_time > 0:
		var k := undo_time/0.29
		for cell in undo_cells:
			var pt: Vector2 = cell[0].lerp(cell[1],1-k*k)-Vector2(0,65*sin(k*PI))
			var size := 22+29*k
			g._draw_tile(Rect2(pt-Vector2.ONE*size/2,Vector2.ONE*size),cell[2],1,k)

func reward_overlay(g) -> void:
	if rewards.is_empty():
		return
	var info: Array = rewards[0]
	var k := 1-reward_time/1.55
	var f := 1.0 if reduced else clampf(minf(k*8,(1-k)*7),0,1)
	var center := Vector2(270,146 if g.state == g.State.PLAYING else 62)
	center.y -= 85*(1-f)
	var gold := Color("FFE186")
	if info[2] and not reduced:
		for i in 14:
			var dir := Vector2.from_angle(i*TAU/14)
			g._draw_star(center+dir*Vector2(180,53)*(0.7+0.6*k),7*f,2*f,4,k*PI,gold)
	g._draw_box(Rect2(center-Vector2(170,36),Vector2(340,72)),Color("241F48"),22,gold,2)
	g._draw_ui_icon("crown" if info[2] else "daily",center-Vector2(128,0),54+8*sin(f*PI))
	g.Ui.fit(g,center+Vector2(24,-12),info[0],21,245,gold)
	g.Ui.fit(g,center+Vector2(24,13),info[1],15,246,g.Ui.WHITE)

func claim_trail(g) -> void:
	if reduced or claim_time <= 0 or g.progress_ui.tab > 1:
		return
	for i in 9:
		var k := clampf((0.82-claim_time-i*0.034)/0.53,0,1)
		if k <= 0 or k >= 1:
			continue
		var coin := i%2 == 0
		var dest := Vector2(445,400) if coin else Vector2(195,208)
		var pt: Vector2 = claim_pos.lerp(dest,k)+Vector2(-120-i*14,-90)*sin(k*PI)
		if coin:
			g._draw_ui_icon("coin",pt,29)
		else:
			g._draw_star(pt,13,5,4,k*PI,g.Ui.MINT)

func surfaces(g) -> void:
	if not g._shaders_active_for_board() or reduced:
		return
	glints.draw_set_transform(g.layout_offset+g.current_shake,0,Vector2.ONE*g.layout_scale)
	var tex = g._white_px_tex
	var grid: Array = g._visible_grid()
	if quality > 0:
		for y in g.GRID_SIZE:
			var t: float = fposmod(clock*0.86-y*0.09,5.5)
			if t > 2.0:
				continue
			for x in g.GRID_SIZE:
				var c = grid[y][x]
				var local: float = t-x*0.115
				if c == null or c.get("stone",false) or c.get("ice",false) or local < 0 or local > 1:
					continue
				if quality == 1 and c.tier == 1 and (x+y)%2 == 1:
					continue
				glints.draw_texture_rect(tex,g._cell_rect(x,y),false,Color(0,local,0.58 if c.tier==1 else 1.0,0.5 if c.tier>=2 else 1.0))
	if g.drag_valid and g.dragging_slot >= 0 and g.tray[g.dragging_slot] != null:
		for p in g.tray[g.dragging_slot].cells:
			var at: Vector2i = p+g.drag_anchor
			glints.draw_texture_rect(tex,g._cell_rect(at.x,at.y).grow(3),false,Color(0.25,0,0.77+sin(clock*7)*0.18))
	for ft in g.fly_tiles:
		glints.draw_texture_rect(tex,Rect2(ft.to-Vector2(50,50),Vector2(100,100)),false,Color(0.5,1-ft.t/ft.dur,0.42))
	for item in ghosts:
		var k: float = 1-(item.end-clock)/0.135
		if k >= 0:
			glints.draw_texture_rect(tex,g._cell_rect(item.pos.x,item.pos.y),false,Color(1,k,1))
	if g.fever_active:
		glints.draw_texture_rect(tex,g.BOARD_FRAME_RECT.grow(4),false,Color(0.7,fposmod(clock*1.4,1),1,0.15 if g.fever_moves==1 else 1))
	glints.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)

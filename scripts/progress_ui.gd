extends RefCounted

const U = preload("res://scripts/game_ui.gd")
const HOME := Rect2(42,862,456,76)
const RESULT := Rect2(56,818,428,76)
const HERO := Rect2(26,108,488,170)
const BACK := Rect2(24,29,66,62)
const PREV := Rect2(30,858,104,68)
const NEXT := Rect2(406,858,104,68)
const COLORS := [U.MINT,U.LILAC,U.GOLD]
var tab := 0
var page := 0
var roadmap := false
var message := ""

func open(g) -> void:
	g.progress.refresh(GameData.get_today_key())
	tab = 1 if g.progress.periods[0].claimed.size() == 3 else 0
	page = 0
	roadmap = false
	message = ""
	g.return_state = g.state
	g.state = g.State.PROGRESS
	g.sfx.button()

func back(g) -> void:
	if roadmap:
		roadmap = false
	else:
		g.state = g.return_state
	g.sfx.button()

func _claim_rect(i: int) -> Rect2:
	return Rect2(383,473 + i*137,112,66)

func _locked(g) -> bool:
	return g.return_state == g.State.GAME_OVER and g.can_undo()

func press(g, pos: Vector2) -> void:
	if BACK.has_point(pos):
		back(g)
		return
	if HERO.has_point(pos):
		roadmap = not roadmap
		g.sfx.button()
		return
	if roadmap:
		return
	if Rect2(26,296,488,64).has_point(pos):
		tab = clampi(int((pos.x-26)/122),0,3)
		page = 0
		message = ""
		g.sfx.button()
	elif tab == 2:
		if PREV.has_point(pos) or NEXT.has_point(pos):
			page = posmod(page + (1 if NEXT.has_point(pos) else -1),3)
			g.sfx.button()
	elif tab < 2 and not _locked(g):
		for slot in 3:
			if _claim_rect(slot).has_point(pos):
				var before: int = g.progress.xp
				var level: int = g.progress.level()
				var reward: Dictionary = g.progress.claim(tab,slot,GameData.get_today_key())
				if not reward.is_empty():
					g.coins += reward.coins
					g.analytics.track("mission_claim",{"period":tab,"slot":slot})
					g._save_profile_only()
					g.motion.claim(g,pos,before,level)
					message = "Collected   +%d XP   •   +%d coins" % [reward.xp,reward.coins]
				return

func _meter(g, r: Rect2, value: float, tint: Color) -> void:
	g._draw_box(r,Color("0B112B"),6)
	if value > 0:
		r.size.x = maxf(r.size.y,r.size.x*minf(1,value))
		g._draw_box(r,tint,6)

func _medal(g, c: Vector2, radius: float, lv := 0) -> void:
	g.draw_circle(c,radius,Color("433672"))
	g.draw_arc(c,radius-2,0,TAU,64,U.LILAC,3,true)
	g.draw_arc(c,radius-8,0,TAU,64,Color("9080D3"),1,true)
	g._draw_ui_icon("crown",c-Vector2(0,radius*0.39),radius*0.95)
	U.fit(g,c+Vector2(0,radius*0.29),str(lv if lv else g.progress.level()),int(radius*0.7),radius*1.44,U.GOLD)

func strip(g, result: bool) -> void:
	var r := RESULT if result else HOME
	var c := r.get_center()
	var ready: int = g.progress.ready_count()
	g._draw_box(r,Color("26244D"),22,Color("7467B8"),2)
	_medal(g,Vector2(r.position.x+44,c.y),29)
	var x := r.position.x+88
	g._draw_text_left(Vector2(x,c.y-4),"Player progress",19,U.WHITE)
	var sub: String = "+%d XP this run" % g.run_xp if result else g.progress.title()
	g._draw_text_left(Vector2(x,c.y+20),sub,15,U.LILAC)
	U.fit(g,Vector2(r.end.x-95,c.y),"%d ready" % ready if ready else U.number(g.progress.xp)+" XP",17,124,U.GOLD if ready else U.MINT)
	U.chevron(g,Vector2(r.end.x-24,c.y),U.WHITE)

func draw(g) -> void:
	U.sky(g)
	var p = g.progress
	g._draw_box(BACK,U.PANEL,18,U.EDGE,1)
	var c := BACK.get_center()
	g.draw_polyline(PackedVector2Array([c+Vector2(6,-11),c-Vector2(6,0),c+Vector2(6,11)]),U.WHITE,4,true)
	g._draw_text_centered(Vector2(270,59),"Mastery" if roadmap else "Player progress",29,U.WHITE)
	g._draw_box(HERO,Color("27254F"),26,Color("7668BD"),2)
	var showing: int = p.xp
	if g.motion.claim_time > 0 and not g.reduced_motion:
		showing = roundi(lerpf(g.motion.old_xp,p.xp,smoothstep(0.10,0.76,0.82-g.motion.claim_time)))
	var lv: int = p.level_for(showing)
	_medal(g,Vector2(101,193),54,lv)
	var current: int = showing-p.threshold(lv)
	var needed: int = p.threshold(lv+1)-p.threshold(lv)
	g._draw_text_left(Vector2(177,147),"LEVEL %d    •    %s XP" % [lv,U.number(showing)],16,U.LILAC)
	g._draw_text_left(Vector2(177,186),p.title_for(lv),29,U.WHITE)
	U.chevron(g,Vector2(478,169),U.LILAC)
	_meter(g,Rect2(178,204,301,12),float(current)/needed,U.MINT)
	g._draw_text_left(Vector2(178,249),"%d XP to level %d" % [needed-current,lv+1],16,U.SUB)
	if roadmap:
		_ranks(g)
		return
	g._draw_box(Rect2(26,296,488,64),U.INK,19)
	g._draw_box(Rect2(30+g.motion.tab_x*122,300,114,56),U.MINT,16)
	for i in 4:
		var r := Rect2(30+i*122,300,114,56)
		U.fit(g,r.get_center(),["Daily","Weekly","Badges","Stats"][i],18,105,U.INK if absf(g.motion.tab_x-i)<0.5 else U.SUB)
		if i < 2 and tab != i:
			for j in 3:
				if p.mission(i,j).ready:
					g.draw_circle(r.end-Vector2(13,45),5,U.GOLD)
					break
	match tab:
		0,1: _missions(g)
		2: _badges(g)
		3: _stats(g)
	g.motion.claim_trail(g)

func _missions(g) -> void:
	var p = g.progress
	g._draw_text_left(Vector2(31,408),"Daily missions" if tab == 0 else "Weekly challenges",23,U.WHITE)
	if g.motion.claim_time > 0:
		g._draw_ui_icon("coin",Vector2(409,401),28)
		U.fit(g,Vector2(467,401),U.number(g.coins),17,78,U.GOLD)
	else:
		g._draw_text_centered(Vector2(440,401),"%d / 3 claimed" % p.periods[tab].claimed.size(),16,U.MINT)
	for i in 3:
		var m: Dictionary = p.mission(tab,i)
		var y: int = 506+i*137
		if not g.reduced_motion:
			y += roundi(95*maxf(0,g.motion.enter-(2-i)*0.04))
		var tint: Color = COLORS[i]
		g._draw_box(Rect2(26,y-62,488,124),U.PANEL,22,tint if m.ready else U.EDGE,2 if m.ready else 1)
		g._draw_ui_icon(m.icon,Vector2(76,y),68)
		g._draw_text_left(Vector2(124,y-20),m.title,19,U.WHITE)
		_meter(g,Rect2(124,y,144,10),float(m.count)/m.target,tint)
		U.fit(g,Vector2(319,y+5),"%d / %d" % [m.count,m.target],15,88,U.SUB)
		g._draw_text_left(Vector2(124,y+42),"+%d XP   •   %d coins" % [m.xp,m.coins],16,tint)
		var btn := _claim_rect(i)
		btn.position.y = y-33
		if m.ready and not _locked(g):
			g._ui_button(btn,"Claim",18,true)
			if not g.reduced_motion:
				var k := fposmod(g.time_elapsed*0.7,2.5)
				if k < 1:
					g._draw_star(btn.position+Vector2(10+k*90,9),7*sin(k*PI),1.7,4,k*PI,U.WHITE)
		else:
			U.fit(g,btn.get_center(),"Claimed" if m.claimed else ("On home" if m.ready else "In play"),16,109,U.MINT if m.claimed else U.SUB)
	var hint := "Play Classic or Daily to make progress"
	if _locked(g):
		hint = "Return home to claim rewards after Undo expires"
	elif message != "":
		hint = message
	U.fit(g,Vector2(270,882),hint,17,478,U.GOLD if message != "" else U.WHITE)
	U.fit(g,Vector2(270,918),"Claim before local midnight" if tab == 0 else "Claim before Monday at local midnight",16,478,U.SUB)

func _badges(g) -> void:
	var p = g.progress
	g._draw_text_left(Vector2(31,408),"Achievements",23,U.WHITE)
	g._draw_text_centered(Vector2(431,401),"%d / %d earned" % [p.unlocked.size(),p.BADGES.size()],16,U.GOLD)
	for i in 4:
		var b: Array = p.BADGES[page*4+i]
		var done: bool = p.unlocked.has(b[0])
		var y: int = 484+i*103
		g._draw_box(Rect2(26,y-47,488,94),Color("352E46") if done else U.PANEL,20,U.GOLD if done else U.EDGE,1)
		g._draw_ui_icon(b[5],Vector2(74,y),64,Color.WHITE if done else Color("94A2CA"))
		g._draw_text_left(Vector2(120,y-12),b[1],19,U.GOLD if done else U.WHITE)
		g._draw_text_left(Vector2(120,y+14),b[2],15,U.SUB)
		var amount := mini(b[3],p.totals.get(b[0],0))
		_meter(g,Rect2(120,y+26,242,6),float(amount)/b[3],U.GOLD if done else U.LILAC)
		U.fit(g,Vector2(439,y-12),"+%d XP" % b[4],17,100,U.GOLD)
		U.fit(g,Vector2(439,y+16),"Earned" if done else "%d / %d" % [amount,b[3]],15,117,U.MINT if done else U.SUB)
	g._ui_button(PREV,"Prev",17)
	g._ui_button(NEXT,"Next",17)
	U.fit(g,Vector2(270,878),"Page %d of 3" % (page+1),17,240,U.WHITE)
	U.fit(g,Vector2(270,906),"XP added automatically",15,250,U.SUB)

func _stats(g) -> void:
	var p = g.progress
	g._draw_text_left(Vector2(31,408),"Lifetime statistics",23,U.WHITE)
	var rows := [["Best score",g.best_score],["Best stage",g.best_stage],["Runs started","runs"],["Pieces placed","moves"],["Blocks placed","tiles"],["Fusions","fusions"],["Lines cleared","lines"],["Novas","novas"],["Top combo","combo"],["Chain waves • best","chain"],["Special pairs","pairs"],["Fever starts","fever"],["Timers defused","defused"],["Ice broken","ice"],["Classic stages","stages"],["Daily wins","daily_wins"],["Daily claims","daily"],["Weekly claims","weekly"]]
	for i in rows.size():
		var x := 26+(i%2)*249
		var y: int = 431+floori(i/2.0)*54
		var metric = rows[i][1]
		var value: int = metric if metric is int else p.totals.get(metric,0)
		g._draw_box(Rect2(x,y,239,48),U.PANEL if i>=2 else Color("39304D"),13)
		g._draw_text_left(Vector2(x+12,y+30),rows[i][0],15,U.SUB)
		U.fit(g,Vector2(x+193,y+24),U.number(value),18,83,U.GOLD if i<2 else U.WHITE)

func _ranks(g) -> void:
	var p = g.progress
	g._draw_text_left(Vector2(31,331),"Mastery titles",23,U.WHITE)
	for i in p.RANKS.size():
		var entry: Array = p.RANKS[i]
		var y: int = 390+i*78
		var current: bool = entry[1] == p.title()
		var tint := U.MINT if current else (U.GOLD if entry[0]<=p.level() else U.SUB)
		g._draw_box(Rect2(26,y-34,488,68),U.PANEL,17,tint if current else U.EDGE,2 if current else 1)
		g._draw_text_left(Vector2(46,y+6),"Lv. %d" % entry[0],17,tint)
		g._draw_text_left(Vector2(122,y+6),entry[1],19,U.WHITE)
		U.fit(g,Vector2(432,y),"Current" if current else U.number(p.threshold(entry[0]))+" XP",16,140,tint)
	U.fit(g,Vector2(270,858),"1 XP per piece   •   2 per fusion   •   5 per line or Nova",16,485,U.MINT)
	U.fit(g,Vector2(270,892),"20 per Classic stage   •   40 for the first Daily win",16,480,U.SUB)
	U.fit(g,Vector2(270,924),"Complete missions and achievements for extra XP",15,480,U.SUB)

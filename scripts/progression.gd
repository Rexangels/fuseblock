extends RefCounted

# All time periods use local calendar dates. A week starts on Monday.
const RANKS := [[1,"Rookie"],[5,"Gem Scout"],[10,"Fusion Expert"],[20,"Crystal Master"],[30,"Nova Architect"],[50,"Fusion Legend"]]
# Metric, objective, daily target, weekly target, icon
const GOALS := [
	["moves","Place pieces",20,160,"core_t2"],
	["tiles","Place blocks",90,620,"core_t3"],
	["fusions","Fuse groups",8,55,"fx_nova_burst"],
	["lines","Clear lines",4,28,"shuffle"],
	["fever","Start Fever Mode",1,9,"flame"],
	["stages","Clear Classic stages",2,12,"crown"]
]
# Metric, name, description, target, XP, emblem
const BADGES := [
	["fusions","First spark","Fuse a group",1,15,"core_t2"],
	["lines","Clean sweep","Clear 10 lines",10,25,"shuffle"],
	["fever","Heating up","Start Fever Mode 5 times",5,30,"flame"],
	["combo","In rhythm","Reach a ×5 combo",5,35,"crown"],
	["daily_wins","Daybreak","Win on 3 different days in Daily",3,40,"daily"],
	["novas","Stargazer","Trigger 10 Novas",10,50,"core_t3"],
	["chain","Domino effect","Reach a 3-wave chain",3,60,"fx_bomb_blast"],
	["pairs","Power couple","Combine 10 special pairs",10,60,"fx_nova_burst"],
	["ice","Icebreaker","Break 100 ice blocks",100,80,"freeze"],
	["defused","Cool under pressure","Defuse 100 timers",100,80,"bomb"],
	["stages","Trailblazer","Clear 100 Classic stages",100,100,"crown"],
	["moves","Marathon","Place 5,000 pieces",5000,150,"chest"]
]

var xp := 0
var totals := {}
var unlocked := {}
var periods := [{},{}]

func snapshot() -> Dictionary:
	return {"xp":xp,"totals":totals,"unlocked":unlocked,"periods":periods}.duplicate(true)

func restore(data, day: String) -> void:
	if not data is Dictionary:
		data = {}
	xp = clampi(data.get("xp",0) if data.get("xp") is int else 0,0,2147483647)
	totals = _numbers(data.get("totals"))
	unlocked = data.unlocked.duplicate() if data.get("unlocked") is Dictionary else {}
	periods = [{},{}]
	if data.get("periods") is Array and data.periods.size() == 2:
		for i in 2:
			var item = data.periods[i]
			if item is Dictionary and item.get("key") is int:
				periods[i] = {"key":item.key,"counts":_numbers(item.get("counts")),"claimed":_numbers(item.get("claimed"))}
	refresh(day)

func _numbers(values) -> Dictionary:
	var result := {}
	if values is Dictionary:
		for key in values:
			if values[key] is int:
				result[key] = maxi(0,values[key])
	return result

func refresh(day: String) -> bool:
	var ordinal := GameData.date_key_delta_days("1970-01-05",day)
	var keys := [ordinal,floori(ordinal / 7.0)]
	var changed := false
	for i in 2:
		if periods[i].get("key") != keys[i]:
			periods[i] = {"key":keys[i],"counts":{},"claimed":{}}
			changed = true
	return changed

func mission(period: int, slot: int) -> Dictionary:
	var p: Dictionary = periods[period]
	var index: int = slot * 2 + ((p.key >> slot) & 1)
	var goal: Array = GOALS[index]
	var target: int = goal[2 + period]
	var count := mini(target,p.counts.get(goal[0],0))
	return {"title":goal[1],"target":target,"count":count,"icon":goal[4],
		"xp":(20 + 10 * slot) * (5 if period else 1),"coins":(3 + slot) * (4 if period else 1),
		"claimed":p.claimed.has(goal[0]),"ready":count == target and not p.claimed.has(goal[0])}

func ready_count() -> int:
	var count := 0
	for i in 2:
		for slot in 3:
			count += int(mission(i,slot).ready)
	return count

func claim(period: int, slot: int, day: String) -> Dictionary:
	if refresh(day) or period < 0 or period > 1 or slot < 0 or slot >= 3:
		return {}
	var reward := mission(period,slot)
	if not reward.ready:
		return {}
	var p: Dictionary = periods[period]
	p.claimed[GOALS[slot * 2 + ((p.key >> slot) & 1)][0]] = 1
	xp += reward.xp
	var metric := "weekly" if period else "daily"
	totals[metric] = totals.get(metric,0) + 1
	return reward

func record(event: Dictionary, day: String) -> int:
	refresh(day)
	var before := xp
	for metric in event:
		var value: int = event[metric]
		if metric in ["combo","chain"]:
			totals[metric] = maxi(totals.get(metric,0),value)
		else:
			totals[metric] = totals.get(metric,0) + value
			for p in periods:
				p.counts[metric] = p.counts.get(metric,0) + value
	xp += event.get("moves",0) + 2 * event.get("fusions",0) + 5 * (event.get("lines",0) + event.get("novas",0))
	xp += 20 * event.get("stages",0) + 40 * event.get("daily_wins",0)
	for badge in BADGES:
		if not unlocked.has(badge[0]) and totals.get(badge[0],0) >= badge[3]:
			unlocked[badge[0]] = day
			xp += badge[4]
	return xp - before

func threshold(lv: int) -> int:
	return (lv - 1) * (100 + 12.5 * (lv - 2)) as int

func level() -> int:
	return level_for(xp)

func level_for(amount: int) -> int:
	return 1 + floori((sqrt(87.5 * 87.5 + 50.0 * amount) - 87.5) / 25.0)

func title() -> String:
	return title_for(level())

func title_for(lv: int) -> String:
	var rank := "Rookie"
	for entry in RANKS:
		if lv >= entry[0]:
			rank = entry[1]
	return rank

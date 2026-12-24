extends SceneTree

# Run in a disposable copy with a separate user data directory. Pass -- --lines
# for a player who looks for line clears and builds dense rows on line stages.
# Add --hold for blocked-tray rescues or --long to raise the cap to 300 moves.
const RUNS := 40
const DEFAULT_LIMIT := 120
const SAMPLE := 12

# Avoid thousands of disk writes during balance sweeps. Gameplay, scoring,
# effects, random draws and input handlers still run in the real controller.
class SimGame extends "res://scripts/main.gd":
	var chains := 0
	var specials := 0
	var fever_turns := 0

	func _save_classic_run() -> void:
		pass

	func _advance_fever(charge: int, chain: Reaction) -> void:
		chains += int(chain.depth > 1)
		specials += chain.pairs.size()
		fever_turns += int(fever_active)
		super._advance_fever(charge, chain)

func _initialize() -> void:
	if DisplayServer.get_name() != "headless" or ProjectSettings.get_setting("application/config/name") == "FuseBlock":
		printerr("Use a renamed, disposable headless project to protect player saves.")
		quit(1)
		return
	call_deferred("_play")

func _play() -> void:
	var game := SimGame.new()
	root.add_child(game)
	game.splash_active = false
	game.sfx.muted = true
	var lines := OS.get_cmdline_user_args().has("--lines")
	var limit := 300 if OS.get_cmdline_user_args().has("--long") else DEFAULT_LIMIT
	var use_hold := OS.get_cmdline_user_args().has("--hold")
	for trial in range(RUNS):
		game.chains = 0
		game.specials = 0
		game.fever_turns = 0
		var swaps := 0
		var milestone := false
		seed(900 + trial)
		game._start_new_game()
		game._commit_move(0, game.guide_anchor)
		var times := []
		while game.run_turns < limit:
			if game.run_turns == DEFAULT_LIMIT and not milestone:
				milestone = true
				print("CAP ", game.stage, " ", game.run_turns, " ", game.tray.count(null), " ", game.total_novas, " ", times)
				print("ATCAP ", game.chains, " ", game.specials, " ", game.fever_turns, " ", swaps)
			if game.state == game.State.STAGE_CLEAR:
				times.append(game.run_turns)
				game._on_press(game.BTN_NEXT_STAGE_RECT.get_center())
			# Use the reserve only to rescue blocked trays. This keeps both
			# strategies identical up to the first otherwise terminal move.
			if not game._has_any_playable_move() and use_hold and game._can_hold():
				for slot in range(3):
					if game.tray[slot] != null and game._hold(slot):
						swaps += 1
						break
			if not game._has_any_playable_move():
				break
			var move := _choose_move(game, lines and game.stage_goal_kind == "lines")
			game._commit_move(move[0], move[1])
		print("SIM ", game.stage, " ", game.run_turns, " ", game.tray.count(null), " ", game.total_novas, " ", times)
		print("EXTRA ", game.chains, " ", game.specials, " ", game.fever_turns, " ", swaps)
		await process_frame
	quit()

func _choose_move(game, build_lines: bool) -> Array:
	var moves := []
	var rows := []
	var cols := []
	rows.resize(game.GRID_SIZE)
	cols.resize(game.GRID_SIZE)
	rows.fill(0)
	cols.fill(0)
	if build_lines:
		for y in range(game.GRID_SIZE):
			for x in range(game.GRID_SIZE):
				if game.grid[y][x] != null:
					rows[y] += 1
					cols[x] += 1
	for slot in range(3):
		if game.tray[slot] == null:
			continue
		for x in range(game.GRID_SIZE):
			for y in range(game.GRID_SIZE):
				if game._can_place(game.grid, game.tray[slot].cells, x, y):
					moves.append([slot, Vector2i(x, y)])
	moves.shuffle()
	var best: Array = moves[0]
	var high := -INF
	for i in range(moves.size() if build_lines else mini(SAMPLE, moves.size())):
		var move: Array = moves[i]
		var piece: Dictionary = game.tray[move[0]]
		var cells := []
		var density := 0
		for c in piece.cells:
			var p: Vector2i = c + move[1]
			cells.append(p)
			if build_lines:
				rows[p.y] += 1
				cols[p.x] += 1
				density = maxi(density, maxi(rows[p.y], cols[p.x]))
		if build_lines:
			for p in cells:
				rows[p.y] -= 1
				cols[p.x] -= 1
			if density == game.GRID_SIZE:
				return move
			if i >= SAMPLE:
				continue
		var r: Dictionary = game._evaluate_move(cells, piece.color, false)
		var value: int = r.fuses.size() * 3 + r.cleared_cells.size() + r.ice_cracked_cells.size() * 2 + r.defused_count * 4
		if build_lines:
			value = density * 3 - r.fuses.size() * 8
		if value > high:
			high = value
			best = move
	return best

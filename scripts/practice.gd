extends RefCounted

# Each lesson owns its board. Preview and resolution go through Classic's rules.
const SOURCE := Rect2(164, 742, 212, 118)
const NEXT := Rect2(72, 756, 396, 78)
const SKIP := Rect2(404, 24, 112, 56)
const GOALS := ["Make a Diamond", "Clear a row", "Trigger a Nova"]
const INSTRUCTIONS := [
	"Join 3 of one color to fuse them.",
	"Fill a row to clear it and fire the Diamond.",
	"Match the Star to clear its color.",
]
const WINS := ["Three gems became a Diamond!", "The Diamond cleared its neighbors!", "The Star cleared every matching gem!"]
var index := 0
var board: Array
var cells: Array[Vector2i]
var color: int
var target: Vector2i
var solved := false
var dragging := false
var selected := false
var pointer := Vector2.ZERO
var wrong := false
var auto_start: bool
var result := {}

func _init(game, start_classic: bool) -> void:
	auto_start = start_classic
	setup(game)

func setup(game) -> void:
	board = game._create_empty_grid()
	selected = false
	dragging = false
	solved = false
	wrong = false
	result = {}
	cells = [Vector2i.ZERO, Vector2i.RIGHT]
	color = [3, 2, 4][index]
	target = Vector2i(4, 3)
	match index:
		0:
			board[3][3] = game._make_tile_dict(color)
		1:
			for x in [0, 1, 2, 3, 6, 7]:
				board[3][x] = game._make_tile_dict(x % 5, 2 if x == 2 else 1)
			for p in [Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 4), Vector2i(5, 5)]:
				board[p.y][p.x] = game._make_tile_dict(1)
		2:
			board[3][3] = game._make_tile_dict(color, 3)
			for p in [Vector2i(1, 1), Vector2i(6, 1), Vector2i(2, 5), Vector2i(6, 6)]:
				board[p.y][p.x] = game._make_tile_dict(color)
			board[2][2] = game._make_tile_dict(3)
			board[5][4] = game._make_tile_dict(0)

func target_box(game) -> Rect2:
	return game._cell_rect(target.x, target.y).merge(game._cell_rect(target.x + 1, target.y))

func press(game, pos: Vector2) -> void:
	if SKIP.has_point(pos):
		game._finish_practice()
	elif solved:
		if NEXT.has_point(pos):
			if index == 2:
				game._finish_practice()
			else:
				index += 1
				setup(game)
	elif SOURCE.has_point(pos):
		dragging = true
		selected = true
		pointer = pos
		wrong = false
	elif selected:
		drop(game, pos)

func drop(game, pos: Vector2) -> void:
	dragging = false
	if SOURCE.has_point(pos):
		return
	if not target_box(game).grow(20).has_point(pos):
		if not wrong:
			game._track7("lesson_miss",{"lesson":index+1})
		wrong = true
		return
	var placed: Array[Vector2i] = []
	for c in cells:
		placed.append(target + c)
	result = game._evaluate_move(placed, color, true, board)
	solved = true
	game._track7("lesson_solved",{"lesson":index+1,"needed_help":int(wrong)})
	selected = false
	if index == 0:
		game.sfx.fuse(2)
	elif index == 1:
		game.sfx.zap()
	else:
		game.sfx.nova()

func draw(game) -> void:
	var mint := Color("7CFFDC")
	game._draw_text_left(Vector2(30, 59), "PRACTICE    %d / 3" % (index + 1), 17, mint)
	game._ui_button(SKIP, "Done" if solved and index == 2 else "Skip", 18)
	game._draw_text_centered(Vector2(270, 112), GOALS[index], 34, Color.WHITE)
	game._draw_text_centered(Vector2(270, 156), INSTRUCTIONS[index], 19, Color("D1DDFF"), false)
	game._draw_box(game.BOARD_FRAME_RECT, Color("141932"), 24, Color("525F9E"), 2)
	game.draw_texture_rect(game.gem_art.board_texture, Rect2(game.BOARD_POS, Vector2.ONE * game.BOARD_W), false)
	for y in range(8):
		for x in range(8):
			var t = board[y][x]
			if t != null:
				game._draw_tile(game._cell_rect(x, y), t.color, t.tier)
	if solved:
		for p in result.cleared_cells:
			game._draw_star(game._cell_center(p.x, p.y), 12, 4, 4, 0, mint)
		game._draw_text_centered(Vector2(270, 718), WINS[index], 19, mint)
		game._draw_text_centered(Vector2(270,889),["Each stage has a different goal.","Fill the goal bar to unlock the next stage.","Tap your goal to check progress."][index],17,mint)
		game._ui_button(NEXT, "Next lesson" if index < 2 else ("Stage 1   •   Fuse 3 groups" if auto_start else "Finish"), 24, true)
		return
	var dest := target_box(game)
	for c in cells:
		game._draw_tile(game._cell_rect(target.x + c.x, target.y), color, 1, 0.35)
	game._draw_box(dest.grow(4), Color.TRANSPARENT, 14, mint, 3)
	var source := SOURCE.get_center()
	var goal := dest.get_center()
	for i in range(1, 15):
		var k := i / 15.0
		var dot := source.lerp(goal, k) + Vector2(54 * sin(k * PI), 0)
		game.draw_circle(dot, 2.6, Color("B2FFE9"))
	game._draw_box(SOURCE, Color("222D53"), 24, mint if selected else Color("657BC2"), 2)
	var center := pointer if dragging else source
	if dragging and dest.grow(20).has_point(pointer):
		center = goal
	for i in range(2):
		game._draw_tile(Rect2(center + Vector2(i * 59 - 57, -27), Vector2(55, 55)), color, 1)
	var hint := "Drag the pair to the outline" if not selected else "Tap the outlined spaces"
	if wrong:
		hint = "Try the two highlighted spaces"
	game._draw_text_centered(Vector2(270, 902), hint, 20, Color("FFDB86") if wrong else Color.WHITE)

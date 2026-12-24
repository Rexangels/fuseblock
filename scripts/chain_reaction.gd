extends RefCounted

# Breadth-first waves. Each occupied position enters the queue at most once.
# The board is read-only so drag previews and booster hits use the same rules.
const SIZE := GameData.GRID_SIZE
const CROSS := "CROSS BLAST"
const BURST := "PRISM BURST"
const RAINBOW := "RAINBOW NOVA"
const DIRS := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]

static func pair_name(a: int, b: int) -> String:
	if mini(a, b) < 2:
		return ""
	return CROSS if a + b == 4 else (BURST if a + b == 5 else RAINBOW)

var board: Array
var hits := {}
var queue: Array[Vector2i] = []
var diamonds: Array[Vector2i] = []
var stars: Array[Vector2i] = []
var star_colors := {}
var colors: Array[int] = []
var pairs := {}
var depth := 0
var wave := 1

func _hit(p: Vector2i) -> void:
	if p.x < 0 or p.y < 0 or p.x >= SIZE or p.y >= SIZE or board[p.y][p.x] == null or hits.has(p):
		return
	hits[p] = wave
	queue.append(p)

func _pulse(p: Vector2i) -> void:
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			_hit(p + Vector2i(dx, dy))

func _combine(p: Vector2i, kind: String, color: int) -> void:
	pairs[p] = kind
	if kind == CROSS:
		for i in range(SIZE):
			_hit(Vector2i(i, p.y))
			_hit(Vector2i(p.x, i))
		return
	for y in range(SIZE):
		for x in range(SIZE):
			var tile = board[y][x]
			if tile == null or tile.get("stone", false):
				continue
			if kind == RAINBOW:
				_hit(Vector2i(x, y))
			elif tile.color == color:
				_pulse(Vector2i(x, y))

func resolve(grid: Array, initial: Array, fever: bool, fused: Dictionary = {}) -> void:
	board = grid
	for p in initial:
		_hit(p)
	var paired := {}
	for p in fused:
		paired[p] = true
	var index := 0
	while index < queue.size():
		var p := queue[index]
		index += 1
		var tile: Dictionary = board[p.y][p.x]
		if tile.tier < 2 or tile.get("stone", false) or tile.get("ice", false):
			continue
		wave = hits[p] + 1
		depth = maxi(depth, wave - 1)
		if fused.has(p):
			_combine(p, fused[p], tile.color)
			depth = maxi(depth, 2)
		elif not paired.has(p):
			for dir in DIRS:
				var n: Vector2i = p + dir
				if n.x < 0 or n.y < 0 or n.x >= SIZE or n.y >= SIZE or paired.has(n):
					continue
				var other = board[n.y][n.x]
				if other == null or other.tier < 2 or other.get("ice", false) or other.get("stone", false):
					continue
				paired[p] = true
				paired[n] = true
				_hit(n)
				_combine(p, pair_name(tile.tier, other.tier), tile.color if tile.tier == 3 else other.color)
				break
		if tile.tier == 2:
			diamonds.append(p)
			_pulse(p)
			if fever:
				for dir in DIRS:
					_hit(p + dir * 2)
		else:
			stars.append(p)
			star_colors[p] = tile.color
			if fever:
				_pulse(p)
			if colors.has(tile.color):
				continue
			colors.append(tile.color)
			for y in range(SIZE):
				for x in range(SIZE):
					var target = board[y][x]
					if target != null and not target.get("stone", false) and target.color == tile.color:
						_hit(Vector2i(x, y))

	board = []

func delay(p: Vector2i) -> float:
	return minf(0.32, 0.08 * (hits[p] - 1))

func multiplier() -> float:
	return 1.0 + 0.25 * clampi(depth - 1, 0, 4)

func label() -> String:
	var name := "COLOR NOVA" if not stars.is_empty() else "PULSE BLAST"
	if not pairs.is_empty():
		name = pairs.values()[0]
	if depth > 1:
		return "%s  x%.2f" % [name if not pairs.is_empty() else "CHAIN %d" % depth, multiplier()]
	return name

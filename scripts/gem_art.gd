class_name GemArt
extends RefCounted

# Procedural 3D-lit beveled crystal gem, granite stone, and frosted ice texture baker.
# Generates crisp 96x96 ImageTextures with real Phong specular highlights, beveled facets,
# inner glowing caustics, and soft shadows — zero flat-SVG look and faster 1-draw-call rendering!

const TEX_SIZE: int = 96

var gem_textures: Array[ImageTexture] = []
var stone_texture: ImageTexture
var ice_low_texture: ImageTexture
var ice_overlay_texture: ImageTexture
var well_texture: ImageTexture
var board_texture: ImageTexture
var backdrop_texture: ImageTexture
var colorblind_symbols: bool = false

func bake_for_theme(theme: Dictionary, include_symbols: bool = false) -> void:
	colorblind_symbols = include_symbols
	rebake_gems(theme, include_symbols)
	well_texture = _bake_well(theme["well_bg"], theme["frame_bg"])
	board_texture = _bake_full_board_sockets(theme["frame_bg"], theme["well_bg"])
	backdrop_texture = _bake_backdrop(theme)
	if stone_texture == null:
		stone_texture = _bake_stone()
	if ice_overlay_texture == null:
		ice_overlay_texture = _bake_ice_overlay()
		ice_low_texture = _bake_frost()

func rebake_gems(theme: Dictionary, include_symbols: bool) -> void:
	colorblind_symbols = include_symbols
	gem_textures.clear()
	var colors: Array = theme["colors"]
	var highlights: Array = theme["highlights"]
	var shadows: Array = theme["shadows"]
	var style_mode: String = str(theme.get("id", "midnight"))
	for i in range(colors.size()):
		gem_textures.append(_bake_gem(colors[i], highlights[i], shadows[i], style_mode, i, include_symbols))

func _bake_backdrop(theme: Dictionary) -> ImageTexture:
	# Low-res GPU-filtered backdrop texture (135x240) = 1 draw call, zero mobile overdraw!
	var w: int = 135
	var h: int = 240
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var top_c: Color = theme["bg"]
	var bot_c: Color = theme.get("bg_bottom", top_c.lightened(0.08))
	var orbs: Array = theme.get("orbs", [])
	var o_pos: Array[Vector2] = [Vector2(25, 50), Vector2(110, 130), Vector2(65, 210)]
	var o_rad: Array[float] = [52.0, 58.0, 54.0]
	for y in range(h):
		var k: float = float(y) / float(h - 1)
		var row_c: Color = top_c.lerp(bot_c, k)
		for x in range(w):
			var c: Color = row_c
			for oi in range(mini(orbs.size(), 3)):
				var d: float = Vector2(float(x), float(y)).distance_to(o_pos[oi])
				if d < o_rad[oi]:
					var f: float = 1.0 - (d / o_rad[oi])
					var oc: Color = orbs[oi]
					c = c.lerp(Color(oc.r, oc.g, oc.b, 1.0), f * f * oc.a * 1.45)
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)

func _bake_full_board_sockets(frame_bg: Color, well_bg: Color) -> ImageTexture:
	# Bakes all 64 sculpted recessed 3D sockets into ONE crisp 468x468 texture (replaces 64 draw calls with 1!)
	var cell: int = 55
	var gap: int = 4
	var step: int = cell + gap
	var total: int = 8 * cell + 7 * gap # 468
	var img := Image.create(total, total, false, Image.FORMAT_RGBA8)
	img.fill(Color(frame_bg.r, frame_bg.g, frame_bg.b, 0.0))
	var well_img: Image = well_texture.get_image()
	well_img.resize(cell, cell, Image.INTERPOLATE_BILINEAR)
	var src_r := Rect2i(0, 0, cell, cell)
	for gy in range(8):
		for gx in range(8):
			img.blit_rect(well_img, src_r, Vector2i(gx * step, gy * step))
	return ImageTexture.create_from_image(img)

func _bake_well(well_bg: Color, frame_bg: Color) -> ImageTexture:
	# Tactile recessed 3D board socket: soft dark inner shadow at top-left, subtle glossy rim catch at bottom-right
	var img := Image.create(TEX_SIZE, TEX_SIZE, false, Image.FORMAT_RGBA8)
	var half: float = TEX_SIZE * 0.5
	var box_half: float = half - 2.0
	var rad: float = 16.0
	var deep: Color = frame_bg.darkened(0.42)
	var rim_hi: Color = well_bg.lightened(0.18)

	for y in range(TEX_SIZE):
		var dy: float = (float(y) + 0.5) - half
		var ny: float = dy / box_half
		for x in range(TEX_SIZE):
			var dx: float = (float(x) + 0.5) - half
			var nx: float = dx / box_half
			var d: float = _rounded_box_sdf(dx, dy, box_half, box_half, rad)
			if d > 1.2:
				continue
			var aa: float = clampf(1.0 - (d + 0.5) * 0.7, 0.0, 1.0)
			var col: Color = well_bg.lerp(well_bg.darkened(0.16), clampf((1.0 - ny) * 0.5, 0.0, 1.0))
			var edge: float = clampf(1.0 - (-d / 11.0), 0.0, 1.0)
			if edge > 0.0:
				var top_shadow: float = clampf((-ny * 0.78 - nx * 0.45), 0.0, 1.0)
				var bot_catch: float = clampf((ny * 0.85 + nx * 0.35), 0.0, 1.0)
				col = col.lerp(deep, edge * top_shadow * 0.78)
				col = col.lerp(rim_hi, edge * bot_catch * 0.32)
			col.a = aa
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)

func _rounded_box_sdf(px: float, py: float, half_w: float, half_h: float, rad: float) -> float:
	var qx: float = absf(px) - half_w + rad
	var qy: float = absf(py) - half_h + rad
	var ox: float = maxf(qx, 0.0)
	var oy: float = maxf(qy, 0.0)
	return sqrt(ox * ox + oy * oy) + minf(maxf(qx, qy), 0.0) - rad

func _symbol_sdf(nx: float, ny: float, color_idx: int) -> float:
	# Normalized SDFs for 5 unmistakable WCAG 1.4.1 colorblind-safe gem symbols:
	# 0=Diamond, 1=4-Point Star, 2=Hexagon, 3=Upward Triangle, 4=Bold Ring
	match color_idx % 5:
		0:
			return (absf(nx) + absf(ny)) - 0.43
		1:
			var ax: float = absf(nx)
			var ay: float = absf(ny)
			var px: float = maxf(ax, ay)
			var py: float = minf(ax, ay)
			return (px - 0.48) * 0.4808 + py * 0.8768
		2:
			var hx: float = absf(nx)
			var hy: float = absf(ny)
			return maxf(hx * 0.866025 + hy * 0.5, hy) - 0.38
		3:
			var tx: float = absf(nx)
			var ty: float = ny - 0.06
			var d1: float = ty - 0.30
			var d2: float = tx * 0.8654 - (ty + 0.44) * 0.5010
			return maxf(d1, d2)
		_:
			var r_len: float = sqrt(nx * nx + ny * ny)
			return absf(r_len - 0.29) - 0.10

func _bake_gem(base: Color, hi: Color, sh: Color, style_mode: String, color_idx: int = 0, include_symbols: bool = false) -> ImageTexture:
	var img := Image.create(TEX_SIZE, TEX_SIZE, false, Image.FORMAT_RGBA8)
	var half: float = TEX_SIZE * 0.5
	var box_half: float = half - 3.5
	var rad: float = 17.0
	var is_cyber: bool = (style_mode == "cyber")
	var is_sakura: bool = (style_mode == "sakura")

	for y in range(TEX_SIZE):
		var dy: float = (float(y) + 0.5) - half
		var ny: float = dy / box_half # -1..1
		for x in range(TEX_SIZE):
			var dx: float = (float(x) + 0.5) - half
			var nx: float = dx / box_half
			var d: float = _rounded_box_sdf(dx, dy, box_half, box_half, rad)
			if d > 1.5:
				# Soft bottom ambient shadow outside tile
				var sd: float = _rounded_box_sdf(dx, dy - 2.5, box_half - 1.0, box_half - 1.0, rad)
				if sd < 3.0:
					var sa: float = clampf((1.0 - sd / 3.0) * 0.36, 0.0, 0.36)
					img.set_pixel(x, y, Color(0.02, 0.03, 0.07, sa))
				continue

			var edge_aa: float = clampf(1.0 - (d + 0.5) * 0.65, 0.0, 1.0)
			var bevel_depth: float = clampf(-d / 11.0, 0.0, 1.0) # 0 at rim, 1 in interior

			# 3D beveled facet shading (light from top-left)
			var grad_v: float = clampf((ny + 1.0) * 0.5, 0.0, 1.0)
			var col: Color = base.lerp(sh, pow(grad_v, 1.45) * 0.58)

			# Subtle diagonal crystal facet plane across the gem face
			var facet: float = clampf(0.5 - (nx * 0.55 + ny * 0.72) * 0.45, 0.0, 1.0)
			col = col.lerp(hi, facet * (0.22 if is_sakura else 0.16))

			# Outer 3D bevel rim (bright top-left lip, deep shadowed bottom-right lip)
			if bevel_depth < 1.0:
				var rim_k: float = 1.0 - bevel_depth
				var light_dir: float = clampf((-nx * 0.62 - ny * 0.78), -1.0, 1.0)
				if light_dir > 0.0:
					col = col.lerp(hi.lightened(0.35), rim_k * light_dir * 0.78)
				else:
					col = col.lerp(sh.darkened(0.38), rim_k * (-light_dir) * 0.85)
				# Cyber Neon glowing inner edge
				if is_cyber and bevel_depth > 0.35 and bevel_depth < 0.75:
					col = col.lerp(hi.lightened(0.45), 0.38)

			# Inner glowing crystal caustic pool (bottom-right internal refraction!)
			var caust_d: float = Vector2(nx - 0.18, ny - 0.34).length()
			var caust: float = clampf(1.0 - caust_d / 0.68, 0.0, 1.0)
			col = col.lerp(hi.lightened(0.25), caust * caust * (0.34 if not is_cyber else 0.42))

			# Glossy curved top specular pill (gives juicy 3D glass candy illusion)
			var spec_sdf: float = _rounded_box_sdf(dx + 2.0, dy + 22.0, 26.0, 8.5, 7.5)
			if spec_sdf < 3.0 and bevel_depth > 0.25:
				var sp: float = clampf((1.0 - spec_sdf / 3.0) * 0.52, 0.0, 0.52)
				col = col.lerp(Color.WHITE, sp * clampf(1.0 - grad_v * 1.4, 0.0, 1.0))

			# Crisp tiny specular glint dot at top-left
			var glint_d: float = Vector2(dx + 23.0, dy + 23.0).length()
			if glint_d < 6.5:
				var gk: float = pow(1.0 - glint_d / 6.5, 2.0) * 0.72
				col = col.lerp(Color.WHITE, gk)

			# Subtle center diamond refraction in Cyber theme
			if is_cyber:
				var dia: float = absf(nx) + absf(ny)
				if dia > 0.42 and dia < 0.50:
					col = col.lerp(Color.WHITE, 0.16)

			# Engraved high-contrast colorblind symbol (WCAG 1.4.1 non-color cue)
			if include_symbols and bevel_depth > 0.45:
				var sym_d: float = _symbol_sdf(nx, ny, color_idx)
				if sym_d < 0.075:
					if sym_d < 0.0:
						var sym_aa: float = clampf((-sym_d) / 0.045, 0.0, 1.0)
						var emboss: float = clampf(0.86 - ny * 0.12, 0.72, 0.94)
						col = col.lerp(Color.WHITE, sym_aa * emboss)
					else:
						var outline_k: float = clampf(1.0 - sym_d / 0.075, 0.0, 1.0)
						col = col.lerp(sh.darkened(0.68), outline_k * 0.74)

			col.a = edge_aa
			img.set_pixel(x, y, col)

	return ImageTexture.create_from_image(img)

func _bake_stone() -> ImageTexture:
	var img := Image.create(TEX_SIZE, TEX_SIZE, false, Image.FORMAT_RGBA8)
	var half: float = TEX_SIZE * 0.5
	var box_half: float = half - 3.5
	var rad: float = 15.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 42077

	# Precompute fine granite grain
	var grain: PackedFloat32Array = PackedFloat32Array()
	grain.resize(TEX_SIZE * TEX_SIZE)
	for i in range(grain.size()):
		grain[i] = rng.randf_range(-0.08, 0.08)

	for y in range(TEX_SIZE):
		var dy: float = (float(y) + 0.5) - half
		var ny: float = dy / box_half
		for x in range(TEX_SIZE):
			var dx: float = (float(x) + 0.5) - half
			var nx: float = dx / box_half
			var d: float = _rounded_box_sdf(dx, dy, box_half, box_half, rad)
			if d > 1.2:
				continue
			var aa: float = clampf(1.0 - (d + 0.5) * 0.7, 0.0, 1.0)
			var bevel: float = clampf(-d / 12.0, 0.0, 1.0)
			var g_val: float = grain[y * TEX_SIZE + x]
			var col := Color("4C536B").lerp(Color("31364A"), clampf((ny + 1.0) * 0.5, 0.0, 1.0) * 0.65)
			col = Color(clampf(col.r + g_val, 0.0, 1.0), clampf(col.g + g_val, 0.0, 1.0), clampf(col.b + g_val * 1.1, 0.0, 1.0), 1.0)

			# Chiseled bevel lighting
			if bevel < 1.0:
				var rim: float = 1.0 - bevel
				var ld: float = clampf(-nx * 0.6 - ny * 0.8, -1.0, 1.0)
				if ld > 0.0:
					col = col.lerp(Color("7B85A6"), rim * ld * 0.75)
				else:
					col = col.lerp(Color("1B1E2B"), rim * (-ld) * 0.85)

			# Deep sculpted crack crevices
			var crack_d1: float = _dist_to_seg(Vector2(dx, dy), Vector2(-24, -18), Vector2(-2, -1))
			var crack_d2: float = _dist_to_seg(Vector2(dx, dy), Vector2(-2, -1), Vector2(20, -14))
			var crack_d3: float = _dist_to_seg(Vector2(dx, dy), Vector2(-2, -1), Vector2(8, 24))
			var cd: float = minf(crack_d1, minf(crack_d2, crack_d3))
			if cd < 2.6:
				col = col.lerp(Color("141724"), clampf(1.0 - cd / 2.6, 0.0, 1.0) * 0.92)
			elif cd < 4.2:
				# Crisp lighter fracture rim beside crack
				col = col.lerp(Color("828CAD"), 0.28)

			col.a = aa
			img.set_pixel(x, y, col)

	return ImageTexture.create_from_image(img)

func _bake_ice_overlay() -> ImageTexture:
	var img := Image.create(TEX_SIZE, TEX_SIZE, false, Image.FORMAT_RGBA8)
	var half: float = TEX_SIZE * 0.5
	var box_half: float = half - 2.5
	var rad: float = 17.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 99123

	for y in range(TEX_SIZE):
		var dy: float = (float(y) + 0.5) - half
		var ny: float = dy / box_half
		for x in range(TEX_SIZE):
			var dx: float = (float(x) + 0.5) - half
			var nx: float = dx / box_half
			var d: float = _rounded_box_sdf(dx, dy, box_half, box_half, rad)
			if d > 1.0:
				continue
			var aa: float = clampf(1.0 - (d + 0.5) * 0.7, 0.0, 1.0)
			var edge: float = clampf(1.0 - (-d / 16.0), 0.0, 1.0) # thick frost near border, clearer crystal center
			var noise: float = rng.randf_range(-0.05, 0.06)

			# Translucent glacial glass body (lets gem color glow beautifully underneath!)
			var frost_alpha: float = clampf(0.18 + edge * edge * 0.62 + noise, 0.14, 0.86)
			var col := Color(0.72, 0.95, 1.0, frost_alpha)

			# Diagonal crystal glass refraction bands
			var diag1: float = absf((nx + ny) - 0.15)
			var diag2: float = absf((nx + ny) + 0.55)
			if diag1 < 0.13:
				var band: float = (1.0 - diag1 / 0.13) * 0.52
				col = col.lerp(Color(1.0, 1.0, 1.0, minf(0.92, frost_alpha + 0.35)), band)
			elif diag2 < 0.07:
				var band2: float = (1.0 - diag2 / 0.07) * 0.42
				col = col.lerp(Color(1.0, 1.0, 1.0, minf(0.88, frost_alpha + 0.25)), band2)

			# Crisp frosty rim highlight
			if -d < 4.5:
				col = col.lerp(Color(0.95, 0.99, 1.0, 0.92), 0.78)

			# Internal crystalline fracture hairlines
			var fc1: float = _dist_to_seg(Vector2(dx, dy), Vector2(-28, 14), Vector2(-8, 4))
			var fc2: float = _dist_to_seg(Vector2(dx, dy), Vector2(26, -16), Vector2(10, -4))
			if minf(fc1, fc2) < 1.8:
				col = Color(1.0, 1.0, 1.0, 0.78)

			col.a *= aa
			img.set_pixel(x, y, col)

	return ImageTexture.create_from_image(img)

func _bake_frost() -> ImageTexture:
	var img := Image.create(TEX_SIZE, TEX_SIZE, false, Image.FORMAT_RGBA8)
	var half: float = TEX_SIZE * 0.5
	var box_half: float = half - 2.5
	var rad: float = 17.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 99123

	var points: Array[Vector2] = []
	for yy in range(-1,6):
		for xx in range(-1,6):
			var id := xx*137+yy*59
			points.append(Vector2(xx,yy)+Vector2(0.18+0.64*fposmod(sin(id*1.37)*113.5,1.0),0.18+0.64*fposmod(cos(id*3.72)*55.1,1.0)))
	for y in range(TEX_SIZE):
		var dy: float = (float(y) + 0.5) - half
		for x in range(TEX_SIZE):
			var dx: float = (float(x) + 0.5) - half
			var d: float = _rounded_box_sdf(dx, dy, box_half, box_half, rad)
			if d > 1.0:
				continue
			var aa: float = clampf(1.0 - (d + 0.5) * 0.7, 0.0, 1.0)
			var edge: float = clampf(1.0 - (-d / 16.0), 0.0, 1.0) # thick frost near border, clearer crystal center
			var noise: float = rng.randf_range(-0.05, 0.06)

			# Bake the cellular ice pattern once for phones on Low.
			var uv := Vector2(x,y) * (4.4/TEX_SIZE)
			var base := int(uv.x)+1+(int(uv.y)+1)*7
			var near := 9.0
			var second := 9.0
			for j in range(-1,2):
				for i in range(-1,2):
					var point := points[base+i+j*7]
					var dist := point.distance_squared_to(uv)
					second = minf(second,maxf(near,dist))
					near = minf(near,dist)
			var vein := 1.0-smoothstep(0.015,0.095,sqrt(second)-sqrt(near))
			var frost_alpha := clampf(0.32+edge*edge*0.59+noise+vein*0.56,0.24,0.96)
			var col := Color(0.46,0.84,1.0).lerp(Color.WHITE,clampf(vein+edge*0.55+sqrt(near)*0.43,0,1))
			col.a = frost_alpha

			# Crisp frosty rim highlight
			if -d < 4.5:
				col = col.lerp(Color(0.95, 0.99, 1.0, 0.92), 0.78)

			# Internal crystalline fracture hairlines
			var fc1: float = _dist_to_seg(Vector2(dx, dy), Vector2(-28, 14), Vector2(-8, 4))
			var fc2: float = _dist_to_seg(Vector2(dx, dy), Vector2(26, -16), Vector2(10, -4))
			if minf(fc1, fc2) < 1.8:
				col = Color(1.0, 1.0, 1.0, 0.78)

			col.a *= aa
			img.set_pixel(x, y, col)

	return ImageTexture.create_from_image(img)

func _dist_to_seg(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab: Vector2 = b - a
	var len_sq: float = ab.length_squared()
	if len_sq < 0.0001:
		return p.distance_to(a)
	var t: float = clampf((p - a).dot(ab) / len_sq, 0.0, 1.0)
	return p.distance_to(a + ab * t)

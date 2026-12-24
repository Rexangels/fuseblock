extends Node2D
const U = preload("res://scripts/game_ui.gd")
var font: Font
var icons: Dictionary
var gems: Array
var result: Dictionary

static func capture(g, data: Dictionary) -> PackedByteArray:
	var view := SubViewport.new()
	view.size = Vector2i(1080,1350)
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	var card := new()
	card.result = data
	card.font = g.font_bold
	card.icons = g.ui_icons
	card.gems = g.gem_art.gem_textures
	view.add_child(card)
	g.add_child(view)
	await RenderingServer.frame_post_draw
	var image := view.get_texture().get_image()
	view.queue_free()
	return image.save_png_to_buffer() if image != null else PackedByteArray()

func label(y: float, value: String, size: int, color: Color, x := 540.0, width := 940.0) -> void:
	while font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x > width:
		size -= 2
	draw_string(font,Vector2(x-width/2,y),value,HORIZONTAL_ALIGNMENT_CENTER,width,size,color)

func icon(key: String, x: float, y: float, size: float) -> void:
	if icons.has(key):
		draw_texture_rect(icons[key],Rect2(x-size/2,y-size/2,size,size),false)

func _draw() -> void:
	draw_rect(Rect2(0,0,1080,1350),Color("0D1230"))
	for i in range(48,0,-1):
		draw_circle(Vector2(540,440),i*17,Color("45368B").lerp(Color("0D1230"),i/48.0))
	for i in 75:
		draw_circle(Vector2(i*157%1080,i*i*41%1350),2+i%4,Color("9387EE88"))
	for i in 4:
		draw_arc(Vector2(540,530),330+i*92,0,TAU,120,Color("D5D1FF24"),3,true)
	for a in [[64,270,3],[933,310,4],[54,710,2],[929,660,0],[142,108,1],[830,110,2]]:
		draw_texture_rect(gems[a[2]],Rect2(a[0],a[1],85,85),false)
	icon("core_t3",540,117,180)
	draw_texture_rect(icons.logo_wordmark,Rect2(172,182,736,202),false)
	label(457,"DAILY   /   "+GameData.get_today_key() if result.daily else "CLASSIC   /   STAGE %d" % result.stage,40,U.MINT)
	icon("crown",540,555,142)
	label(770,U.number(result.score),169,U.WHITE,540,784)
	label(845,"P O I N T S",35,U.GOLD)
	for i in 3:
		var x := 230+i*310
		label(997,["×%d" % result.combo,str(result.fusions),str(result.novas)][i],72,[U.GOLD,U.MINT,U.LILAC][i],x,260)
		label(1056,["Best combo","Fusions","Novas"][i],34,U.SUB,x,280)
	draw_line(Vector2(110,1115),Vector2(970,1115),U.EDGE,3)
	label(1220,"Can you beat my score?",61,U.WHITE)
	label(1294,"FUSEBLOCK    /    VELTRO GAMES",29,U.MINT)

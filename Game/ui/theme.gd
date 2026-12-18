extends RefCounted
## Thin two-tone frames derived from the atlas' warm metal and dark enamel.
const GOLD := Color("f8d889")
const LIGHT := Color("fff2cd")
const OCEAN := Color("89e4e4")
const GREY := Color("aec6d4")
const INK := Color("091529")
const CORAL := Color("ffac86")
const EDGE := Color("9d7644")
static var face: SystemFont
static var heading: SystemFont
static func init() -> void:
	if face != null:
		return
	face=SystemFont.new()
	face.font_names=PackedStringArray(["Microsoft YaHei UI","Microsoft YaHei","Noto Sans CJK SC","SimHei"])
	face.font_weight=500
	heading=SystemFont.new()
	heading.font_names=PackedStringArray(["STZhongsong","STSong","SimSun","Noto Serif CJK SC","Microsoft YaHei"])
	heading.font_weight=650

static func txt(c: CanvasItem, text: String, x: float, y: float, size:=14, color:=LIGHT, title:=false, shadow:=true) -> void:
	var f: Font = heading if title else face
	var span:=f.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size)
	var pos:=Vector2(x-span.x/2,y+f.get_ascent(size)-span.y/2).round()
	if shadow:
		c.draw_string(f,pos+Vector2(0,1),text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("040b17d9"))
	c.draw_string(f,pos,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

static func jewel(c:CanvasItem,x:float,y:float,r:float,color:Color) -> void:
	c.draw_colored_polygon(PackedVector2Array([Vector2(x-r,y),Vector2(x,y-r),Vector2(x+r,y),Vector2(x,y+r)]),color)
	if r>=4:
		c.draw_line(Vector2(x-r*.5,y),Vector2(x,y-r*.5),Color.WHITE.lightened(.15),1)

static func rule(c:CanvasItem,x:float,y:float,w:float) -> void:
	for i in [-1,1]:
		c.draw_line(Vector2(x+i*9,y),Vector2(x+i*w*.5,y),EDGE,1)
		c.draw_line(Vector2(x+i*9,y-1),Vector2(x+i*w*.27,y-1),GOLD,1)
		jewel(c,x+i*w*.5,y,2.5,GOLD)
	jewel(c,x,y,4,GOLD)

static func plate(c:CanvasItem,r:Rect2,fill:=Color("0d2035f7"),rim:=EDGE,corners:=true) -> void:
	c.draw_rect(r.grow(2),Color("050e1cdb"))
	c.draw_rect(r,fill)
	c.draw_rect(r,rim,false,1)
	c.draw_line(r.position+Vector2(3,2),Vector2(r.end.x-3,r.position.y+2),Color("ffffff28"),1)
	if corners:
		for x in [r.position.x,r.end.x]:
			for y in [r.position.y,r.end.y]:
				jewel(c,x,y,3.0,GOLD)

static func theme() -> Theme:
	init()
	var t:=Theme.new()
	t.default_font=face
	t.default_font_size=14
	for key in ["normal","hover","pressed","disabled","focus","hover_pressed"]:
		t.set_stylebox(key,"Button",StyleBoxEmpty.new())
	for key in ["font_color","font_focus_color","font_hover_color","font_pressed_color"]:
		t.set_color(key,"Button",LIGHT)
	var bar:=StyleBoxFlat.new()
	bar.bg_color=Color("394758")
	bar.content_margin_top=2
	bar.content_margin_bottom=2
	t.set_stylebox("slider","HSlider",bar)
	var filled:=bar.duplicate() as StyleBoxFlat
	filled.bg_color=OCEAN
	t.set_stylebox("grabber_area","HSlider",filled)
	t.set_stylebox("grabber_area_highlight","HSlider",filled)
	return t

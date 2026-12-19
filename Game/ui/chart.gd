extends RefCounted
## Route markers are presentation state. The world owns the only copy of the quest and combat state.
const Paint=preload("res://ui/theme.gd")
const Art=preload("res://world/atlas.gd")
const Island=preload("res://world/island.gd")
const Patrol=preload("res://systems/patrol.gd")
const MINI:=Rect2(266,411,332,57)
const MINI_ANCHOR:=Vector2(432,486)
const MINI_LEFT:=284.
const MINI_WIDTH:=296.
const SEA:=Rect2(60,103,744,204)
const GOLD=Paint.GOLD
const CYAN=Paint.OCEAN
const TEXT=Paint.LIGHT
const GREY=Paint.GREY
const CORAL=Paint.CORAL

static func point(x:float) -> float:
	return roundf(SEA.position.x+Island.ratio(x)*SEA.size.x)

static func mini_point(x:float) -> float:
	return roundf(MINI_LEFT+Island.ratio(x)*MINI_WIDTH)

static func mini_rect(scale:float) -> Rect2:
	return Rect2((MINI_ANCHOR+(MINI.position-MINI_ANCHOR)*scale).round(),(MINI.size*scale).round())

static func draw_mini(c:Control,session,goal:Dictionary,hovered:bool) -> void:
	var s=session.sim
	var p:Dictionary=s.player
	Paint.plate(c,MINI,Color("071726ed"),GOLD if hovered else Paint.EDGE)
	var key:String=session.control_name("map")
	var legend:="[%s]  海图" % key if session.options.hints else "海图"
	Paint.txt(c,legend,331,424,12,GOLD)
	Paint.txt(c,Island.district(p.x),432,424,13,TEXT,true)
	Paint.txt(c,"航灯  %d / 2"%s.patrol.count_lit(),538,424,12,CYAN)
	var y:=451
	c.draw_line(Vector2(MINI_LEFT,y),Vector2(MINI_LEFT+MINI_WIDTH,y),Color("8f927d"),1)
	c.draw_line(Vector2(mini_point(Island.rift(-1)),y),Vector2(mini_point(Island.rift(1)),y),Color("e6bf7c"),2)
	for side in [-1,1]:
		var x:=mini_point(Island.site("beacon",side).x)
		var lit:bool=s.patrol.stages[side]==Patrol.Stage.LIT
		c.draw_rect(Rect2(x-3,y-3,6,8),Color("7998a1"))
		Paint.jewel(c,x,y-6,5,GOLD if lit else GREY)
		if not lit: Paint.jewel(c,x,y-6,3,Paint.INK)
		var rest:=mini_point(Island.site("rest",side).x)
		c.draw_line(Vector2(rest-3,y-5),Vector2(rest+3,y+1),GREY,1.5)
		c.draw_line(Vector2(rest-3,y+1),Vector2(rest+3,y-5),GREY,1.5)
		if s.patrol.stages[side]==Patrol.Stage.SEEK:
			Paint.jewel(c,mini_point(Island.site("gather",side).x),y,3,GOLD if side<0 else CYAN)
		if s.phase in ["night","dusk"]:
			Paint.jewel(c,mini_point(Island.rift(side)),y,4,CORAL)
	for wall in s.walls:
		var wx:=mini_point(wall.x)
		var col:=CYAN if wall.hp>0 else Color("b69575")
		c.draw_rect(Rect2(wx-3,y-8,6,13),col,false,1)
		if wall.hp>0:
			var height:float=11.0*wall.hp/s.cfg.wall_hp
			c.draw_rect(Rect2(wx-2,y+4-height,4,height),col)
		if wall.busy: Paint.jewel(c,wx,y-11,3,GOLD)
	Paint.jewel(c,mini_point(s.home),y,4,GOLD)
	for foe in s.mobs:
		if not foe.dead: Paint.jewel(c,mini_point(foe.x),y,3,CORAL)
	var marker:=mini_point(p.x)
	c.draw_texture(Art.frame("Crowns","Sun" if p.hero=="King" else "Moon",s.time),Vector2(marker-16,y-26))
	Paint.jewel(c,marker,y,3,TEXT)
	Paint.jewel(c,mini_point(goal.x),y+10,3,CORAL if p.lost else CYAN)

static func _label(c:Control,x:float,y:float,text:String,tone:Color) -> void:
	var w:=Paint.face.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+12.
	x=clampf(x,SEA.position.x+w*.5+3,SEA.end.x-w*.5-3)
	c.draw_rect(Rect2(x-w*.5,y-10,w,20),Color("0b2132ea"))
	Paint.txt(c,text,x,y,12,tone)

static func _mark(c:Control,pos:float,tag:String,title:String,top:bool,col:Color=TEXT) -> void:
	var x:=point(pos)
	var row:=139 if top else 246
	c.draw_line(Vector2(x,150 if top else 212),Vector2(x,175 if top else 235),Color(col,.68),1.)
	c.draw_texture(Art.frame("Chart_Marks",tag),Vector2(x-22,166))
	_label(c,x,row,title,col)

static func _route(c:Control,session,side:int) -> void:
	var s=session.sim
	var state:int=s.patrol.stages[side]
	var west:=side<0
	var lamp:=Island.site("beacon",side)
	var mill:=Island.site("rest",side)
	var gather:=Island.site("gather",side)
	var wall:Dictionary=s.walls[0 if west else 1]
	var lit:=state==Patrol.Stage.LIT
	var danger:bool=s.phase in ["dusk","night"]
	_mark(c,lamp.x,"Light" if lit else ("Cape" if west else "Port"),lamp.name,true,GOLD if lit else TEXT)
	_mark(c,mill.x,"Mill" if west else "Windmill",mill.name,false)
	_mark(c,gather.x,"Resin" if west else "Salt",gather.name,true)
	_mark(c,Island.rift(side),"Danger" if danger else "Rift","潮隙",false,CORAL if danger else GREY)
	var wall_name:="西墙" if west else "东墙"
	_mark(c,wall.x,"Whole" if wall.hp>0 else "Wall",wall_name+" %d"%wall.hp,true,CYAN if wall.hp>0 else GREY)
	var x:=236 if west else 628
	var tracked:bool=session.route==side
	var accent:=GOLD if lit or tracked else CYAN
	var title:="西岸" if west else "东岸"
	if tracked: title+="  ·  指引中"
	if lit: title+="  ·  已点亮"
	Paint.txt(c,title,x,329,14,accent,true)
	var note:String=s.patrol.hint(side).text
	if danger: note="已点亮" if lit else "夜袭期间暂停采集和点灯"
	Paint.txt(c,note,x,352,13,TEXT)

static func draw(c:Control,session) -> void:
	var s=session.sim
	Paint.plate(c,Rect2(38,26,788,434),Color("0b2033fb"),Color("ceaa64"))
	c.draw_rect(Rect2(44,32,776,422),Color("594e42"),false,1)
	Paint.txt(c,"高 水 岛 海 图",432,60,23,GOLD,true)
	Paint.txt(c,"第 %d 日   ·   已暂停"%s.day,148,60,14,GREY)
	Paint.txt(c,"航灯   %d / 2"%s.patrol.count_lit(),716,60,14,CYAN)
	Paint.rule(c,432,86,356)
	c.draw_texture(Art.at("Highwater_Chart"),SEA.position)
	c.draw_rect(SEA,Paint.EDGE,false,1)
	for side in [-1,1]:
		_route(c,session,side)
	_mark(c,s.home,"Keep","高水城",false,GOLD)
	for monster in s.mobs:
		if not monster.dead:
			Paint.jewel(c,point(monster.x),208,5,CORAL)
	var player_x:=point(s.player.x)
	var title:="你在"+Island.district(s.player.x)
	c.draw_line(Vector2(player_x,210),Vector2(player_x,230),TEXT,1.)
	c.draw_texture(Art.frame("Crowns","Moon" if s.player.hero=="Queen" else "Sun",s.time),Vector2(player_x-16,206))
	_label(c,player_x,282,title,GOLD)
	if session.route!=0:
		var target:Dictionary=s.patrol.hint(session.route)
		Paint.jewel(c,point(target.x),156,6,CYAN)
	c.draw_line(Vector2(432,318),Vector2(432,362),Color("584f43"),1.)
	var help:="白昼采集并点灯，每岸奖励 2 金。磨坊可喂食坐骑。"
	if s.phase in ["dusk","night"]: help="夜袭从潮隙开始。在外岸可直接借潮回城。"
	if s.player.lost: help="先拾回王冠，才能回城。"
	Paint.txt(c,help,432,380,13,GREY)

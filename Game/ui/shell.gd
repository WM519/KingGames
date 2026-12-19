extends Control
## One fixed 16:9 logical canvas. Only enabled entries participate in focus traversal.
const Art = preload("res://world/atlas.gd")
const Chart = preload("res://ui/chart.gd")
const Paint = preload("res://ui/theme.gd")
const WATER = preload("res://effects/inlet.gdshader")
const GOLD = Paint.GOLD
const WHITE = Paint.LIGHT
const PALE = Paint.GREY
const CYAN = Paint.OCEAN
const ROSE = Paint.CORAL
const SLIDERS := {"Master":"总音量","Music":"配乐","Combat":"战斗","Ambience":"环境","Building":"建筑","UI":"界面"}
const KEY_NAMES := {"west":"向西","east":"向东","run":"疾驰","act":"交互","pulse":"潮音","drop":"丢币","map":"海图"}
const PHASES := {"day":"白昼","dusk":"黄昏","night":"深夜","dawn":"黎明","victory":"黎明","defeat":"深夜"}
var session
var purse := preload("res://ui/purse.gd").new()
var _coin_slider:HSlider
var _hud_slider:HSlider
var _map_button:Button
var screen := "title"
var clock := 0.0
var buttons: Array[Control] = []
var water := ShaderMaterial.new()
var _bay: ColorRect
var _focus := ""
var _main_count := 0
var _main_y := 0
var _fog: GradientTexture2D
var _menu_controls: Control
var _volume_text: Array = []
var _pressed := false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme=Paint.theme()
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	water.shader=WATER
	water.set_shader_parameter("night",1.0)
	_bay=ColorRect.new()
	_bay.position=Vector2(0,389)
	_bay.size=Vector2(864,97)
	_bay.material=water
	_bay.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(_bay)
	_menu_controls=Control.new()
	_menu_controls.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(_menu_controls)
	_menu_controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fog=GradientTexture2D.new()
	var g:=Gradient.new()
	g.colors=PackedColorArray([Color("041023d9"),Color("05142700")])
	_fog.gradient=g
	_fog.fill=GradientTexture2D.FILL_RADIAL
	_fog.fill_from=Vector2(.5,.5)
	_fog.fill_to=Vector2(1,.5)
	_fog.width=512
	_fog.height=384

func _process(dt:float) -> void:
	if not session:
		return
	clock+=dt
	if screen=="title":
		water.set_shader_parameter("seconds",clock)
		water.set_shader_parameter("motion",0.0 if session.options.reduced else 1.0)
	queue_redraw()

func _activate(id:String) -> void:
	if _pressed:
		return
	_pressed=true
	session.action.call_deferred(id)

func _claim(id:String) -> void:
	_focus=id
	queue_redraw()

func _button(id:String,caption:String,x:float,y:float,w:float,h:float,kind:="row") -> Button:
	var b:=Button.new()
	b.name=id
	b.position=Vector2(x-w/2,y-h/2).round()
	b.size=Vector2(w,h)
	b.focus_mode=Control.FOCUS_ALL
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size",14)
	b.accessibility_name=caption
	_menu_controls.add_child(b)
	buttons.append(b)
	b.draw.connect(_draw_button.bind(b,caption,kind))
	b.pressed.connect(_activate.bind(id))
	b.focus_entered.connect(_claim.bind(id))
	b.focus_exited.connect(b.queue_redraw)
	b.mouse_entered.connect(func():
		if b.is_visible_in_tree() and screen!="playing" and not session.gamepad:
			b.grab_focus()
	)
	return b

func _draw_button(b:Button,caption:String,kind:String) -> void:
	if kind=="mini": return
	var hot:=b.has_focus() or b.is_hovered()
	var center:=b.size/2
	var r:=Rect2(Vector2.ZERO,b.size)
	var tint:=CYAN if b.name=="Queen" else GOLD
	var bg:=Color("244d5a") if hot else Color("102338ef")
	var edge:=tint if hot else Color("8f754e")
	if b.button_pressed:
		bg=Color("12283c")
	if kind=="hero":
		Paint.plate(b,r,bg,edge)
		var portrait:=Art.frame("01_Dawn_King" if b.name=="King" else "02_Tide_Queen","Idle",clock)
		b.draw_texture_rect(portrait,Rect2(27,19,168,132),false)
		Paint.rule(b,center.x,157,152)
		Paint.txt(b,caption,center.x,181,21,tint,true)
		var king:=b.name=="King"
		Paint.txt(b,"烈日潮音   ·   范围击退" if king else "寒霜潮音   ·   范围减速",center.x,211,13,WHITE)
		Paint.txt(b,"战马   /   冷却 4.8 秒" if king else "白鹿   /   冷却 4.4 秒",center.x,236,12,PALE)
		if hot:
			b.draw_rect(r.grow(-4),Color(tint,0.43),false,1)
		return
	if kind=="pause":
		Paint.plate(b,r,bg,edge,false)
		for off in [-4,2]:
			b.draw_rect(Rect2(center.x+off,center.y-6,3,12),tint)
		return
	if kind=="main":
		var points:=PackedVector2Array([Vector2(0,center.y),Vector2(14,0),Vector2(b.size.x-14,0),Vector2(b.size.x,center.y),Vector2(b.size.x-14,b.size.y),Vector2(14,b.size.y)])
		b.draw_colored_polygon(points,bg)
		points.append(points[0])
		b.draw_polyline(points,edge,1.5)
		if hot:
			for side in [-1,1]:
				Paint.jewel(b,center.x+side*(center.x-20),center.y,4,GOLD)
			b.draw_line(Vector2(14,2),Vector2(b.size.x-14,2),Color("b1dbcc82"),1)
	else:
		Paint.plate(b,r,bg,edge,false)
	var color:Color=GOLD if hot else WHITE
	if kind=="danger": color=ROSE
	Paint.txt(b,caption,center.x,center.y+(1 if b.button_pressed else 0),16 if kind=="main" else 14,color,kind=="main")

func _value_changed(value:float,bus:String) -> void:
	session.volume(bus,value)

func _slider(bus:String,y:float) -> void:
	var s:=HSlider.new()
	s.name="mix_"+bus
	s.position=Vector2(200,y-12)
	s.size=Vector2(159,24)
	s.focus_mode=Control.FOCUS_ALL
	s.min_value=0
	s.max_value=100
	s.step=5
	s.value=roundf(session.options.mix[bus]*100)
	s.value_changed.connect(_value_changed.bind(bus))
	s.focus_entered.connect(_claim.bind(s.name))
	s.accessibility_name=SLIDERS[bus]
	_menu_controls.add_child(s)
	buttons.append(s)
	_volume_text.append([s,bus,y])

func _size_slider(y:float,hud:bool) -> HSlider:
	var s:=HSlider.new()
	s.name="hud_scale" if hud else "coin_scale"
	s.position=Vector2(539,y-12)
	s.size=Vector2(129,24)
	s.focus_mode=Control.FOCUS_ALL
	s.min_value=85 if hud else 75
	s.max_value=115 if hud else 250
	s.step=5 if hud else 25
	s.value=session.options[s.name]
	s.value_changed.connect(session.set_hud_scale if hud else session.set_coin_scale)
	s.focus_entered.connect(_claim.bind(s.name))
	s.accessibility_name="界面大小" if hud else "金币大小"
	_menu_controls.add_child(s)
	buttons.append(s)
	return s

func _active_controls() -> void:
	var factor:float=session.options.hud_scale*.01
	var b:=_button("pause","暂停",829,33,32,30,"pause")
	b.pivot_offset=Vector2(864,0)-b.position
	b.scale=Vector2.ONE*factor
	b.focus_mode=Control.FOCUS_NONE
	var area:=Chart.mini_rect(factor)
	_map_button=_button("chart","打开高水岛海图",area.get_center().x,area.get_center().y,area.size.x,area.size.y,"mini")
	_map_button.focus_mode=Control.FOCUS_NONE
	buttons.clear()

func show_page(id:String,focus_id:="") -> void:
	screen=id
	_pressed=false
	_bay.visible=id=="title"
	buttons.clear()
	_volume_text.clear()
	_coin_slider=null
	_hud_slider=null
	_map_button=null
	_focus=""
	for child in _menu_controls.get_children():
		_menu_controls.remove_child(child)
		child.queue_free()
	match id:
		"title":
			var entries: Array = session.extensions.menu(session.has_save())
			_main_count=entries.size()
			_main_y=226-(_main_count-1)*21
			for i in _main_count:
				_button(entries[i][0],entries[i][1],633,_main_y+42*i,164,33,"main")
		"heroes":
			_button("King","曙光国王",310,239,222,266,"hero")
			_button("Queen","潮汐女王",554,239,222,266,"hero")
			_button("back","返回",432,409,138,33)
		"save","load":
			for i in 3:
				var data: Dictionary=session.slots[i]
				var title := "空位"
				if not data.is_empty():
					title=("%s　 第 %d 日　 %d 金" % ["曙光国王" if data.hero=="King" else "潮汐女王",data.day,data.gold])
				var b:=_button("slot"+str(i+1),"卷宗 %d　　 %s" % [i+1,title],432,177+60*i,340,45)
				if id=="load" and data.is_empty():
					b.disabled=true
					b.modulate.a=0.45
					b.focus_mode=Control.FOCUS_NONE
					buttons.erase(b)
			_button("back","返回",432,365,144,33)
		"overwrite":
			_button("back","取消",349,286,142,35)
			_button("allow","确认覆盖",515,286,142,35,"danger")
		"playing":
			_active_controls()
		"chart":
			var s=session.sim
			if s.phase=="day" and not s.player.lost:
				for side in [-1,1]:
					if s.patrol.stages[side]==s.Patrol.Stage.LIT: continue
					var id_name:="west_route" if side<0 else "east_route"
					var caption:="指引西岸" if side<0 else "指引东岸"
					if session.route==side: caption="取消指引"
					_button(id_name,caption,432+196*side,418,148,32)
			_button("return","返回游戏",432,418,148,32)
			buttons.sort_custom(func(a:Control,b:Control): return a.position.x<b.position.x)
		"pause":
			for i in 4:
				_button(["return","options","retry","leave"][i],["继续游戏","游戏设置","从黎明重试","回到主菜单"][i],432,186+i*48,206,36)
		"leave","retry":
			_button("back","取消",349,286,142,35)
			_button("confirm","确认",515,286,142,35,"danger")
		"options":
			for i in SLIDERS.size():
				_slider(SLIDERS.keys()[i],155+i*35)
			_coin_slider=_size_slider(155,false)
			_hud_slider=_size_slider(198,true)
			_button("hints","操作提示　开" if session.options.hints else "操作提示　关",595,324,268,32)
			_button("display","切换窗口" if session.options.fullscreen else "切换全屏",209,394,133,34)
			_button("reduced","低闪光　开" if session.options.reduced else "低闪光　关",358,394,133,34)
			_button("keys","操作与改键",507,394,133,34)
			_button("back","完成",656,394,133,34)
		"keys":
			for i in KEY_NAMES.size():
				var key: String=KEY_NAMES.keys()[i]
				_button(key,session.keyname(key),437,122+31*i,158,28)
			_button("reset_keys","恢复默认",341,378,144,31)
			_button("back","完成",523,378,144,31)
		"victory","defeat":
			if id=="defeat":
				_button("restart","从黎明重试",432,323,194,35)
			_button("title","回到主菜单",432,368 if id=="defeat" else 329,194,35)
		"error": _button("title","回到主菜单",432,286,190,35)
	if buttons.is_empty():
		return
	var focus:Control=buttons[0]
	for i in buttons.size():
		var b:=buttons[i]
		if b.name==focus_id: focus=b
		b.focus_neighbor_top=b.get_path_to(buttons[posmod(i-1,buttons.size())])
		b.focus_neighbor_bottom=b.get_path_to(buttons[(i+1)%buttons.size()])
		b.focus_previous=b.focus_neighbor_top
		b.focus_next=b.focus_neighbor_bottom
		if not b is HSlider:
			b.focus_neighbor_left=b.focus_neighbor_top
			b.focus_neighbor_right=b.focus_neighbor_bottom
	focus.grab_focus()


func _title() -> void:
	draw_texture(Art.at("First_Watch",2),Vector2.ZERO)
	draw_texture_rect(_fog,Rect2(367,-79,549,510),false,Color(1,1,1,0.96))
	for i in 31:
		var a:=fposmod(i*18.8-clock*(2+i%4),259)
		var p:=Vector2(14+fposmod(i*131+sin(clock*.5+i)*5,824),376-a)
		draw_rect(Rect2(p.round(),Vector2(2 if i%4==0 else 1,1)),Color(1,.82,.46,sin(a/259*PI)*.84))
	Paint.txt(self,"暮  潮  王  国",633,38,17,GOLD,true)
	Paint.rule(self,633,55,206)
	draw_texture_rect(Art.frame("Night_Title","Sheen",clock*.63),Rect2(474,56,318,87),false)
	Paint.rule(self,633,141,256)

func _panel(heading:String,w:float,h:float) -> void:
	var r:=Rect2((864-w)/2,(486-h)/2,w,h)
	Paint.plate(self,r,Color("0c1f32f9"),Color("b98b4f"))
	draw_rect(r.grow(-5),Color("574c41"),false,1)
	for dx in [-1,1]:
		for dy in [-1,1]:
			var p:=Vector2(432+(w/2-14)*dx,243+(h/2-14)*dy)
			draw_line(p-Vector2(dx*22,0),p,Paint.EDGE,1)
			draw_line(p-Vector2(0,dy*22),p,Paint.EDGE,1)
			Paint.jewel(self,p.x,p.y,3,CYAN)
	Paint.txt(self,heading,432,r.position.y+34,23,GOLD,true)
	Paint.rule(self,432,r.position.y+61,w*.54)

func _settings() -> void:
	_panel("游戏设置",666,406)
	Paint.txt(self,"声音",266,121,16,GOLD,true)
	Paint.txt(self,"显示与提示",595,121,16,GOLD,true)
	draw_line(Vector2(429,115),Vector2(429,343),Color("455662"),1)
	for z in _volume_text:
		var col: Color=GOLD if z[0].has_focus() else WHITE
		Paint.txt(self,SLIDERS[z[1]],159,z[2],14,col)
		Paint.txt(self,str(int(z[0].value)),388,z[2],13,col)
		if z[0].has_focus(): Paint.jewel(self,123,z[2],3,GOLD)
	for z in [[_coin_slider,155],[_hud_slider,198]]:
		var col:=GOLD if z[0].has_focus() else WHITE
		Paint.txt(self,z[0].accessibility_name,492,z[1],14,col)
		Paint.txt(self,"%d%%"%z[0].value,707,z[1],13,col)
		if z[0].has_focus(): Paint.jewel(self,451,z[1],3,GOLD)
	var side:float=16*session.world.coin_scale
	draw_rect(Rect2(462,224,266,76),Color("0a1728"))
	draw_texture_rect(Art.frame("Gold","Rest",clock),Rect2(498-side*.5,262-side*.5,side,side),false)
	var factor:float=session.options.hud_scale*.01
	var anchor:=Vector2(623,262)
	draw_set_transform(anchor*(1.-factor),0,Vector2.ONE*factor)
	Paint.plate(self,Rect2(545,244,156,36),Color("0d2137ea"),Paint.EDGE,false)
	Paint.txt(self,"坐骑体力",623,257,13,WHITE)
	draw_rect(Rect2(554,269,138,4),Color("37465c"))
	draw_rect(Rect2(554,269,93,4),CYAN)
	draw_set_transform(Vector2.ZERO)
	draw_line(Vector2(138,360),Vector2(726,360),Color("455662"),1)

func _menu() -> void:
	if not session.world.visible:
		draw_texture(Art.at("First_Watch",2),Vector2.ZERO)
	draw_rect(Rect2(0,0,864,486),Color("060f22ab"))
	match screen:
		"heroes":
			Paint.txt(self,"选择君主",432,47,28,GOLD,true)
			Paint.txt(self,"亲临两岸，守住潮钟三夜",432,78,14,WHITE)
			for b in buttons:
				if b.name in ["King","Queen"]: b.queue_redraw()
		"save","load":
			_panel("选择卷宗" if screen=="save" else "继续游戏",436,344)
			Paint.txt(self,"每次黎明自动保存",432,136,13,PALE)
		"overwrite","leave","retry","error":
			var heading: String={"overwrite":"覆盖卷宗","leave":"返回主菜单","retry":"从黎明重试","error":"无法打开存档"}[screen]
			_panel(heading,454,188)
			var note:String="将返回当日清晨，清晨之后的进度会丢失。"
			if screen=="overwrite":
				note="将在选定新君主后覆盖卷宗 %d。" % session.slot
			if screen=="error": note=session.message
			Paint.txt(self,note,432,237,14,WHITE)
		"pause":
			_panel("潮声暂歇",342,321)
			Paint.txt(self,"第 %d 日   ·   进度保存在最近的黎明" % session.sim.day,432,372,12,PALE)
		"chart": Chart.draw(self,session)
		"options": _settings()
		"keys":
			_panel("操作与改键",454,408)
			var controls:=["左摇杆向左","左摇杆向右","RT","A","X","Y","View"]
			for i in KEY_NAMES.size():
				Paint.txt(self,KEY_NAMES.values()[i],290,122+i*31,14,WHITE)
				Paint.txt(self,controls[i],573,122+i*31,13,PALE)
			Paint.txt(self,"按新键，Esc 取消" if session.rebind!="" else "选择按键进行修改　 · 　Esc / Menu 暂停",432,342,13,CYAN)
		"victory","defeat":
			var won:=screen=="victory"
			_panel("三夜守成" if won else "防线失守",428,356)
			draw_texture(Art.frame("Outcome","Dawn" if won else "Broken",clock),Vector2(380,137))
			Paint.txt(self,session.sim.reason,432,238,16,WHITE)
			Paint.txt(self,"守备 %d 夜　　 击退 %d 名敌人　　 花费 %d 金" % [session.sim.day,session.sim.kills,session.sim.spent],432,268,13,PALE)
			Paint.txt(self,"两岸航灯    %d / 2"%session.sim.patrol.count_lit(),432,293,13,CYAN)
	if screen=="options":
		Paint.txt(self,"↑ ↓  选择     ← →  调整     A  确认     B  返回" if session.gamepad else "↑ ↓  选择     ← →  调整     Enter  确认     Esc  返回",432,465,12,PALE)
	elif screen not in ["victory","defeat","error","chart"]:
		Paint.txt(self,"A  确认       B  返回" if session.gamepad else "方向键  选择      Enter  确认      Esc  返回",432,460,12,PALE)

func _hud_transform(anchor:Vector2) -> void:
	var factor:float=session.options.hud_scale*.01
	draw_set_transform(anchor*(1.-factor),0,Vector2.ONE*factor)

func _prompt(s,info:Dictionary) -> void:
	var payment:Dictionary=s.payment()
	var active:=not payment.is_empty()
	if active: info=payment.info
	if info.is_empty() or s.player.lost or (info.kind=="bell" and s.phase!="day"): return
	if session.route!=0 and info.kind=="bell" and info.block!="": return
	var x:=roundf(session.world.screen_x(info.x))
	var can:bool=info.block==""
	var count:int=info.cost
	var insufficient:bool=info.block=="金币不足"
	var slots:bool=count>0 and (can or insufficient)
	var prompt:String=info.block
	if active:
		prompt=info.text+("  ·  已付款" if payment.time>=.84 else "  ·  投币中")
	elif can:
		prompt=("[%s]  "%session.control_name("act") if session.options.hints else "")+info.text
		if slots: prompt+="  ·  %d 金"%count
	elif insufficient:
		prompt="%s  ·  缺 %d 金"%[info.text,count-s.player.gold]
	var w:=maxf(104,Paint.face.get_string_size(prompt,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+23)
	var y:=172 if slots else 252
	var text_x:=clampf(x,w/2+14,850-w/2)
	var tint:=GOLD if can else (ROSE if insufficient else WHITE)
	Paint.plate(self,Rect2(text_x-w/2,y-15,w,31),Color("0d1d2bf5"),GOLD if can else Paint.EDGE,false)
	Paint.txt(self,prompt,text_x,y,14,tint)
	if slots:
		for i in count:
			var pos:=x+(i+.5-count*.5)*22.
			var tag:="Open"
			var arrive:=.54-(count-1-i)*(.48/count)+.30
			if active and payment.time>=arrive:
				tag="Paid"
			elif active and i<payment.count:
				tag="Next"
			elif insufficient and i>=s.player.gold:
				tag="Short"
			draw_texture(Art.frame("Cost",tag),Vector2(pos-11,200))
	else:
		Paint.jewel(self,x,y+19,4,GOLD)

func _bottom(s,p:Dictionary,target:Dictionary) -> void:
	_hud_transform(Chart.MINI_ANCHOR)
	Chart.draw_mini(self,session,target,is_instance_valid(_map_button) and _map_button.is_hovered())
	_hud_transform(Vector2(0,486))
	Paint.plate(self,Rect2(19,427,164,37),Color("0d2137ea"),Paint.EDGE,false)
	var move:String="左摇杆" if session.gamepad else session.keyname("west")+" / "+session.keyname("east")
	var message:String=move+" 移动    "+session.control_name("run")+" 疾驰"
	if not session.options.hints or Paint.face.get_string_size(message,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x>154:
		message="坐骑体力"
	if p.tired: message="坐骑疲惫  ·  放慢脚步"
	Paint.txt(self,message,101,441,12,ROSE if p.tired else WHITE)
	draw_rect(Rect2(29,453,144,4),Color("37465c"))
	draw_rect(Rect2(29,453,144*p.stamina,4),ROSE if p.tired else CYAN)
	_hud_transform(Vector2(864,486))
	var skill:String="烈日潮音" if p.hero=="King" else "寒霜潮音"
	var cool:float=p.ward/s.cfg.heroes[p.hero].cooldown
	var text:String="[ %s ]   %s" % [session.control_name("pulse"),skill]
	if not session.options.hints or Paint.face.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x>154: text=skill
	if cool>0: text="潮音冷却    %.1f 秒" % p.ward
	if p.lost: text="失冠  ·  技能封锁"
	Paint.plate(self,Rect2(681,427,164,37),Color("0d2137ea"),Paint.EDGE,false)
	Paint.txt(self,text,763,441,13,GOLD if cool<=0 else PALE)
	draw_rect(Rect2(691,453,144,4),Color("37465c"))
	draw_rect(Rect2(691,453,144*(1-cool),4),GOLD if p.hero=="King" else CYAN)
	draw_set_transform(Vector2.ZERO)

func _hud() -> void:
	var s=session.sim
	var p:Dictionary=s.player
	var target:Dictionary=session.guidance()
	var t:float=s.time
	var label:String="第 %d 日    ·    %s" % [s.day,PHASES[s.phase]]
	if s.day>1 and s.phase=="day":
		label+="    %d 秒" % maxi(0,ceili(s.cfg.day_seconds-s.phase_time))
	if s.phase=="dusk":
		label+="    %d 秒" % maxi(0,ceili(s.cfg.dusk_seconds-s.phase_time))
	_hud_transform(Vector2(432,0))
	Paint.plate(self,Rect2(294,12,276,55),Color("0b1b31ed"))
	Paint.txt(self,label,432,28,15,GOLD,true)
	var hint:String=target.text
	if absf(target.x-p.x)>76:
		hint = ("←   "+hint) if target.x<p.x else (hint+"   →")
	Paint.txt(self,hint,432,51,13,ROSE if p.lost else WHITE)
	_hud_transform(Vector2(864,0))
	Paint.plate(self,Rect2(670,17,130,32))
	Paint.txt(self,"潮钟",699,33,14,WHITE)
	for i in 3:
		Paint.jewel(self,735+21*i,33,8,Color("061322"))
		Paint.jewel(self,735+21*i,33,6,GOLD if s.bell>i else Color("53606c"))
	draw_set_transform(Vector2.ZERO)
	for side in s.alerts():
		var ax:=43 if side==-1 else 821
		draw_texture(Art.frame("Alarm","Left" if side<0 else "Right",t),Vector2(ax-20,182))
		Paint.plate(self,Rect2(ax-26,219,52,24),Color("311b26f2"),Color("ba6d4d"),false)
		Paint.txt(self,"西岸" if side<0 else "东岸",ax,231,13,ROSE)
	_prompt(s,s.nearby())
	if s.notice!="" or session.toast!="":
		var notice:String=s.notice if s.notice!="" else session.toast
		var w:=maxf(150,Paint.face.get_string_size(notice,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+30)
		Paint.plate(self,Rect2(432-w/2,88,w,28),Color("102436eb"),Paint.EDGE,false)
		Paint.txt(self,notice,432,102,14,WHITE)
	_bottom(s,p,target)
	_hud_transform(Vector2.ZERO)
	purse.draw(self,p.gold,int(s.cfg.capacity),session.control_name("drop") if session.options.hints else "",session.world.coin_scale,session.options.reduced,not p.lost and s.phase!="dawn",session.options.hud_scale*.01)
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	if not session: return
	if screen=="title": _title()
	elif screen=="playing": _hud()
	else: _menu()

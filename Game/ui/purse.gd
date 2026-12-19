extends RefCounted
## Presentation only. The simulation has already credited each incoming coin.
const Art = preload("res://world/atlas.gd")
const Paint = preload("res://ui/theme.gd")
const ORIGIN := Vector2(7,2)
const PIVOT := Vector2(40,38)
const SLOTS := [
	Vector2(40,40), Vector2(29,39), Vector2(51,39), Vector2(19,36), Vector2(61,36),
	Vector2(35,33), Vector2(46,33), Vector2(24,31), Vector2(56,31),
	Vector2(40,26), Vector2(29,25), Vector2(51,25), Vector2(18,24), Vector2(62,24),
	Vector2(35,19), Vector2(47,19), Vector2(24,18), Vector2(56,18),
	Vector2(40,12), Vector2(30,12)]
const DIES := [0,1,2,1,2,2,0,3,1,0,2,1,1,2,3,0,1,2,2,1]
const GAP := 0.095
const FLIGHT_TIME := 0.64
var settled := 0
var flights: Array[Dictionary] = []
var _impact := 0.0
var _spent := 0.0
var _balance := 0
var _departures:Array[Dictionary]=[]

func reset(gold: int) -> void:
	_balance=gold
	settled=gold
	flights.clear()
	_departures.clear()
	_impact=0
	_spent=0

func collect(amount:int, origin:Vector2, local:bool) -> void:
	for i in amount:
		var duration := 0.29 if local else FLIGHT_TIME
		var delay := 0.0
		if not flights.is_empty():
			var last:Dictionary=flights.back()
			delay=maxf(0,last.duration-last.age+GAP-duration)
		flights.append({"age":-delay,"start":origin,"duration":duration,"local":local})

func advance(dt:float,gold:int) -> int:
	_impact=maxf(0,_impact-dt)
	_spent=maxf(0,_spent-dt)
	for j in range(_departures.size()-1,-1,-1):
		_departures[j].age+=dt
		if _departures[j].age>=.26: _departures.remove_at(j)
	if gold<_balance:
		_spent=0.22
		for i in mini(settled,_balance-gold):
			var slot:=mini(SLOTS.size()-1,settled-i-1)
			_departures.append({"at":SLOTS[slot],"age":-i*.045,"index":i})
	_balance=gold
	# Spending, hits and theft may remove coins still in flight.
	while flights.size()>gold:
		flights.pop_back()
	for f in flights:
		f.age+=dt
	var hits := 0
	while not flights.is_empty() and flights[0].age>=flights[0].duration:
		flights.pop_front()
		hits+=1
		_impact=0.32
	settled=gold-flights.size()
	return hits

func _point(f:Dictionary,end:Vector2,u:float,hud:float) -> Vector2:
	var high:=Vector2(end.x+3,14)
	if f.local:
		return Vector2(90,16).lerp(high,1.0-pow(1.0-minf(1,u/.46),2.0)).lerp(end,pow(maxf(0,(u-.46)/.54),2.0))
	# The rising arc clears the rider, then the coin tips over the cuff.
	if u<0.72:
		var a:Vector2=f.start/hud
		var b:=Vector2(lerpf(a.x,end.x,.35),a.y*.34)
		return a.bezier_interpolate(b,high+Vector2(77,0),high,u/.72)
	return high.lerp(end,pow((u-.72)/.28,1.7))

func _spark(c:CanvasItem,where:Vector2,size:int,shade:Color) -> void:
	var p:=where.round()
	c.draw_rect(Rect2(p-Vector2(size,0),Vector2(size*2+1,1)),shade)
	c.draw_rect(Rect2(p-Vector2(0,size),Vector2(1,size*2+1)),shade)

func _fly(c:CanvasItem,f:Dictionary,end:Vector2,scale:float,reduced:bool,hud:float) -> void:
	if f.age<0: return
	var u:=clampf(f.age/f.duration,0.0,1.0)
	var at:=_point(f,end,u,hud).round()
	if not reduced and not f.local:
		for i in range(1,6):
			var q:=u-0.023*i
			if q<0: break
			var point:=_point(f,end,q,hud)+Vector2(0,sin(42*q)*i*.72)
			_spark(c,point,1 if i<3 else 0,Color(1,.82,.33,(6-i)*.15))
	var side:=roundf(16*lerpf(scale/hud,1.0,smoothstep(.28,.78,u)))
	var tex:=Art.frame("Gold","Turn",u*1.36)
	c.draw_texture_rect(tex,Rect2(at-Vector2.ONE*side/2,Vector2.ONE*side),false)

func draw(c:CanvasItem, gold:int, capacity:int, key:String, scale:float, reduced:bool, enabled:bool, hud:=1.) -> void:
	var hint:=key+"  丢币" if key!="" else "钱袋"
	if gold>=capacity: hint="钱袋已满" if key=="" else key+" 丢币 · 满"
	if Paint.face.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x>123: hint="钱袋已满" if gold>=capacity else "钱袋"
	var w:=maxf(79,Paint.face.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+18)
	var center:=78+w/2
	var full:=gold>=capacity
	var glow:=_impact>0.18 and not reduced
	Paint.plate(c,Rect2(50,17,w+28,48),Color("0b1b31f0"),Paint.GOLD if glow or full else Paint.EDGE)
	Paint.txt(c,"%d / %d" % [gold,capacity],center,31,16,Paint.LIGHT if glow else Paint.GOLD)
	c.draw_line(Vector2(84,43),Vector2(72+w,43),Color("64503a"),1)
	Paint.txt(c,hint,center,53,12,Paint.LIGHT if enabled and gold>0 else Paint.GREY)
	var p:=ORIGIN
	if not reduced:
		p.y+=roundf(3.0*sin((.32-_impact)*30.0)*_impact/.32-2.0*sin(PI*_spent/.22))
	var count:=mini(settled,SLOTS.size())
	var tier:=2 if count>=15 else (1 if count>=6 else 0)
	c.draw_texture(Art.at("Tide_Pouch",tier),p)
	for i in count:
		var at:Vector2=p+SLOTS[i]
		if i==count-1 and _impact>0.16 and not reduced:
			at.y-=roundf(3.0*sin(PI*(_impact-.16)/.16))
		c.draw_texture(Art.at("Tide_Pouch",6+DIES[i]),at-PIVOT)
	for i in flights.size():
		var end:Vector2=p+SLOTS[mini(count+i,SLOTS.size()-1)]
		_fly(c,flights[i],end,scale,reduced,hud)
	c.draw_texture(Art.at("Tide_Pouch",3+tier),p)
	if not reduced:
		for item in _departures:
			if item.age<0: continue
			var u:float=item.age/.26
			var point:Vector2=p+item.at.lerp(Vector2(68+item.index*11,78),u)-Vector2(0,sin(PI*u)*26)
			c.draw_texture(Art.frame("Gold","Turn",u*.56),point.round()-Vector2(8,8),Color(1.,1.,1.,1.-smoothstep(.5,1.,u)))
	if count>0 and _impact>0 and not reduced:
		var u:=1.0-_impact/.32
		var at:Vector2=p+SLOTS[count-1]
		for side in [-1,1]:
			_spark(c,at+Vector2(side*(6+u*8),-4-u*8),roundi(2*sin(PI*u)),Color(1,.96,.71,1.0-u))

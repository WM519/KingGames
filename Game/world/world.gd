extends Node2D
## World art is drawn behind the UI layer. Every simulation coordinate is a ground pivot.
const Atlas = preload("res://world/atlas.gd")
const G := 370
const INLET = preload("res://effects/inlet.gdshader")
const DIM := Color("8298be")
const TREES := [[20,1],[121,2],[174,4],[218,1],[268,3],[349,5],[389,2],[473,0],[560,1],[767,3],[875,5],[970,1],[1576,2],[1698,0],[1808,1],[2000,2],[2106,0],[2223,3],[2320,2],[2396,5],[2520,1]]
const Island = preload("res://world/island.gd")
var sites: Array = Island.data.sites
var _coast:=preload("res://world/coast.gd").new()
var camera_left := 848.0
var coin_scale := 1.5
# (rider, camera), sampled together at each physics tick.
var _previous := Vector2(1280,848)
var _current := Vector2(1280,848)
var _rider_x := 1280.0
var _rider_time := 0.0
var _pixel_scale := 1.0
var _sim
var reduced_fx := false
var _t := 0.0
var _night := 0.0
var _water := ShaderMaterial.new()
var _decor: Array = []
var _end_time := 0.0
var _previous_bell := 3
var _mend := 0.0
var _theme := Color.WHITE

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_water.shader=INLET
	var bay := ColorRect.new()
	bay.position=Vector2(0,389)
	bay.size=Vector2(864,97)
	bay.material=_water
	bay.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(bay)
	for p in sites:
		if p.kind in ["reserve","plot"]:
			_decor.append([int(p.x),p.fallback,int(p.index)])
	for i in 55:
		_decor.append([int((i*161+floori(i/2.0)*16)%2560),"Verge",(i*7+2)%10])

func track(x:float,dt:float) -> void:
	_previous=_current
	var target := Island.camera(x)
	if absf(x-_current.x)>864.:
		_current=Vector2(x,target)
		_previous=_current
		return
	_current=Vector2(x,lerpf(_current.y,target,1.0-exp(-14.0*dt)))

func present(sim,delta:float,alpha:=1.0) -> void:
	if delta<=0 or _sim!=sim or sim.time<_t-_end_time-0.0001:
		_current=Vector2(sim.player.x,Island.camera(sim.player.x))
		_previous=_current
		_previous_bell=sim.bell
		_mend=0
		_end_time=0
	_sim=sim
	if _previous_bell<sim.bell:
		_mend=0.72
	_previous_bell=sim.bell
	_mend=maxf(_mend-delta,0)
	# Interpolate the pair before subtracting. Rounding them separately
	# makes the rider oscillate even during a constant-speed gallop.
	var frame := _previous.lerp(_current,alpha)
	camera_left=frame.y
	_rider_x=frame.x
	_coast.advance(_rider_x,delta,reduced_fx)
	_rider_time=maxf(0.0,sim.player.t-(1.0-alpha)*sim.STEP)
	_pixel_scale=maxf(.01,get_viewport_transform().get_scale().x)
	if sim.phase in ["defeat","victory"]:
		_end_time+=delta
	else:
		_end_time=0
	_t=sim.time+_end_time
	match sim.phase:
		"dusk": _night=smoothstep(0.25,1.0,sim.phase_time/sim.cfg.dusk_seconds)
		"night","defeat": _night=1.0
		"dawn": _night=1.0-smoothstep(0.0,0.85,sim.phase_time/sim.cfg.dawn_seconds)
		_: _night=0
	_theme=Color.WHITE.lerp(DIM,_night)
	_water.set_shader_parameter("seconds",_t)
	_water.set_shader_parameter("night",_night)
	_water.set_shader_parameter("motion",0.0 if reduced_fx else 1.0)
	queue_redraw()

func screen_x(x:float) -> float:
	# Align to output pixels even at 1.5x and non-integer full-screen scales.
	return roundf((x-camera_left)*_pixel_scale)/_pixel_scale

func _picture(id:String,tex:Texture2D,x:float,y:float,d:=1,col:=Color.WHITE,scale_factor:=1.0) -> void:
	var px := screen_x(x)
	if px < -210 or px > 1074:
		return
	draw_set_transform(Vector2(px,roundf(y)),0,Vector2(d*scale_factor,scale_factor))
	draw_texture(tex,-Atlas.pivot(id),col)
	draw_set_transform(Vector2.ZERO)

func _sprite(id:String,tag:String,x:float,y:float,t:float,d:=1,col:=Color.WHITE,loop:=true) -> void:
	_picture(id,Atlas.frame(id,tag,t,loop),x,y,d,col)

func _band(id:String,index:int,y:int,offset:float,opacity:float) -> void:
	var tile:=Atlas.at(id,index)
	var x:=-int(fposmod(offset,tile.get_width()))
	while x<864:
		draw_texture(tile,Vector2(x,y),Color(1,1,1,opacity))
		x+=tile.get_width()

func _landscape(index:int,amount:float) -> void:
	if amount<=0.001:
		return
	draw_texture(Atlas.at("Firmament",index),Vector2.ZERO,Color(1,1,1,amount))
	var sun := Vector2(604-roundf((camera_left-848)*0.047),[110,176,105,165][index])
	draw_texture(Atlas.at("Celestial",index),sun-Vector2(120,120),Color(1,1,1,amount))
	_band("Cloudbank",index,0,camera_left*0.08+_t*1.65+190,amount)
	_coast.background(self,index,amount)

func _sky() -> void:
	var u: float = _sim.phase_time
	if _sim.phase=="dusk":
		u/=_sim.cfg.dusk_seconds
		if u<0.5:
			_landscape(0,1)
			_landscape(1,smoothstep(0,0.5,u))
		else:
			_landscape(1,1)
			_landscape(2,smoothstep(0.5,1.0,u))
	elif _sim.phase=="dawn":
		u/=_sim.cfg.dawn_seconds
		if u<0.5:
			_landscape(2,1)
			_landscape(3,smoothstep(0,0.5,u))
		else:
			_landscape(3,1)
			_landscape(0,smoothstep(0.5,1.0,u))
	else:
		_landscape(2 if _sim.phase in ["night","defeat"] else 0,1)
	if _night<0.6:
		for i in 3:
			var x := fposmod(_t*32+296+i*32,1280)-120
			_picture("Tern",Atlas.frame("Tern","Fly",_t+i*0.29),x+camera_left,126+sin(_t+i)*8+i*9,1,Color(1,1,1,0.82),0.55)
	for tree in TREES:
		if absf(tree[0]-camera_left-432)<540:
			_picture("Trees",Atlas.at("Trees",tree[1]),tree[0],364,1,_theme.darkened(0.14))
	_coast.trees(self)

func _town() -> void:
	_coast.causeway(self)
	_coast.landmarks(self)
	_sprite("B10_Highwater_Keep","Open",_sim.home,362,_t,1,_theme.darkened(0.065))
	_sprite("B06_Smithy","Loop",_sim.forge,365,_t,1,_theme)
	_sprite("B05_Bowyer","Loop",_sim.bowyer,365,_t,1,_theme)
	for x in [325,779,1781,2235]:
		_sprite("Breakwater","Beacon",x,365,_t+x,1,_theme)
	for p in _decor:
		if p[0]-camera_left > -45 and p[0]-camera_left < 909:
			_picture(p[1],Atlas.at(p[1],p[2]),p[0],367,1,_theme)
	if _sim.bell==0:
		_sprite("Bell_Events","Break",_sim.home,366,_end_time,1,Color.WHITE,false)
	elif _sim.bell_ring>0:
		_sprite("Tidebell","Ring",_sim.home,366,0.72-_sim.bell_ring)
	elif _mend>0:
		_sprite("Bell_Events","Mend",_sim.home,366,0.72-_mend)
	elif _sim.bell<3:
		_sprite("Bell_Events","Critical" if _sim.bell==1 else "Damaged",_sim.home,366,_t)
	else:
		_sprite("Tidebell","Ready",_sim.home,366,_t)
	for w in _sim.walls:
		_sprite("Palisade",w.anim,w.x,368,_t,w.dir,_theme)
		if w.hp>0 and (w.hp<_sim.cfg.wall_hp or _sim.phase=="night"):
			var x:float=w.x-camera_left
			draw_rect(Rect2(x-23,275,46,5),Color("161224"))
			draw_rect(Rect2(x-22,276,44.0*w.hp/_sim.cfg.wall_hp,3),Color("ed9a63") if w.hp<4 else Color("a5d5a5"))
	if _night>0.01:
		for p in [[_sim.home,314],[_sim.home,183],[_sim.forge-2,272],[_sim.forge+54,324],[_sim.bowyer-15,311],[325,314],[779,314],[1781,314],[2235,314]]:
			_sprite("Halo","Amber",p[0],p[1],_t,1,Color(1,1,1,_night*0.58))
		if not reduced_fx:
			for i in 5:
				draw_texture(Atlas.frame("Petals","Firefly",_t+i), Vector2(i*256-180,163),Color(1,1,1,_night*0.65))

func _actor(a:Dictionary,hero:=false) -> void:
	var x:float=_rider_x if hero else a.x
	if absf(x-camera_left-432)>560:
		return
	_sprite("Shadows","Hoof" if hero else "Foot",x,370,0)
	var tint := Color.WHITE
	if a.get("slow",0)>0:
		tint=Color("88deff")
	if a.get("dead",false):
		tint.a=clampf(1.2-float(a.t)*1.5,0.0,1.0)
	var sheet:String=a.sprite
	if hero and a.anim in ["Gallop","BareRun"]:
		sheet=a.hero+"_Ride"
	var facing:int=-a.dir if hero and a.anim=="Turn" else a.dir
	_sprite(sheet,a.anim,x,G,_rider_time if hero else a.t,facing,tint,not a.get("dead",false) and a.anim not in ["Turn","Stop","Graze"])
	if hero and a.toss>0 and a.anim in ["Idle","Walk","Gallop"]:
		_sprite(a.hero+"_Ride","Toss",x,G,0.30-a.toss,a.dir,Color.WHITE,false)
	if a.get("dead",false) or not a.has("hp"):
		return
	var pos := Vector2(roundf(a.x-camera_left),G-Atlas.pivot(a.sprite).y-8)
	if a.hp<a.max_hp:
		draw_rect(Rect2(pos-Vector2(14,1),Vector2(28,4)),Color("191326"))
		draw_rect(Rect2(pos-Vector2(13,0),Vector2(26.0*a.hp/a.max_hp,2)),Color("f7806b"))
	if a.attack and not a.strike.hit:
		pos.y-=14
		draw_colored_polygon(PackedVector2Array([pos+Vector2(-6,-6),pos+Vector2(6,-6),pos+Vector2(0,4)]),Color("ffab64"))
		draw_line(pos+Vector2(0,-7),pos+Vector2(0,-11),Color("ffe092"),2.0)

func _wave(e:Dictionary) -> void:
	var f:float=clampf(e.age/0.55,0,1)
	var r:float=e.radius*(1.0-pow(1.0-f,3.0))
	var color:=Color("ffe28e") if e.anim=="King" else Color("86edff")
	for side in [-1,1]:
		var x:=roundf(e.x+side*r-camera_left)
		var p:=Vector2(x,365)
		color.a=(1-f)*0.92
		for j in 3:
			var points:=PackedVector2Array()
			for k in 12:
				points.append(p+Vector2(-side*(j*7+k*k*.15),-k*(6.-j)))
			draw_polyline(points,color,2)
		color.a=(1-f)*0.22
		draw_line(Vector2(e.x-camera_left,366),p,color,4)

func _gold(c:Dictionary,pile_index:=0) -> void:
	var tag:="Turn" if c.air else "Rest"
	var age:float=c.age*1.7 if c.air else _t+c.x*.13
	# The resting sprite stays on the road as its diameter changes.
	var y:float=c.y-1.0
	if c.has("target"):
		y=c.y
	elif c.air and c.has("land_x"):
		y-=6.0*(coin_scale-1.0)*smoothstep(0.12,0.60,c.age)
	else:
		y-=6.0*(coin_scale-1.0)
	var x:float=c.x
	if not c.air:
		if pile_index==0:
			var radius:=roundf(6*coin_scale)
			draw_rect(Rect2(screen_x(x)-radius,368,radius*2,2),Color("23101ba0"))
		else:
			# Repeated drops can land on exactly the same spot, especially on the shore.
			y-=mini(4,pile_index)*3*coin_scale+maxi(0,pile_index-4)
			x+=coin_scale*(1 if pile_index%2 else -1)
	_picture("Gold",Atlas.frame("Gold",tag,age),x,y,1,Color.WHITE,coin_scale)

func _coins(foreground:bool) -> void:
	var heaps:={}
	for c in _sim.loot:
		if (c.air or c.get("locked",false))!=foreground: continue
		if c.air:
			_gold(c)
		else:
			var spot:=roundi(c.x)
			var count:int=heaps.get(spot,0)
			_gold(c,count)
			heaps[spot]=count+1

func _draw() -> void:
	if _sim==null:
		return
	_sky()
	_town()
	_coins(false)
	for a in _sim.people:
		_actor(a)
	for a in _sim.mobs:
		_actor(a)
	_actor(_sim.player,true)
	_coast.return_spray(self)
	_coins(true)
	if not _sim.crown.is_empty():
		var c: Dictionary = _sim.crown
		_sprite("Halo","Amber",c.x,c.y-10,_t)
		_sprite("Crowns","Sun" if _sim.player.hero=="King" else "Moon",c.x,c.y,_t)
	for b in _sim.arrows:
		draw_set_transform(Vector2(b.x-camera_left,b.y).round(),b.angle)
		draw_texture(Atlas.at("Arrow"),-Atlas.pivot("Arrow"))
		draw_set_transform(Vector2.ZERO)
	for e in _sim.fx:
		if e.sprite=="Wave":
			_wave(e)
		elif not reduced_fx or e.sprite!="Burst":
			_sprite(e.sprite,e.anim,e.x,e.y,e.age,e.dir,Color.WHITE,false)

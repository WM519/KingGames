extends RefCounted
## Outer shores use the same road, lighting clock and ground pivots as the keep.
const Art=preload("res://world/atlas.gd")
const Island=preload("res://world/island.gd")
const Patrol=preload("res://systems/patrol.gd")
const GROVES := [
	[-1882,1],[-1814,3],[-1728,0],[-1683,5],[-1370,5],[-1294,1],[-1245,2],
	[-1194,0],[-1080,3],[-1035,2],[-921,1],[-894,2],[-797,5],[-682,2],[-607,1],
	[-539,3],[-377,1],[-326,2],[-263,0],[-151,1],[-120,0],[-57,5],
	[2597,5],[2708,4],[3375,4],[3655,0],[3720,3],[3885,5],[4208,3],[4350,0]
]
const SHORE_DECOR := [
	[-2493,"Verge","Bollards"],[-2376,"Verge","Heather"],[-2211,"Verge","Stone"],[-2021,"Verge","Sedge"],
	[-1833,"Verge","Bracken"],[-1634,"Supplies","Sheaf"],[-1351,"Supplies","Flour"],[-1087,"Verge","Stump"],
	[-994,"Supplies","Logs"],[-839,"Verge","Amanita"],[-733,"Verge","Myrtle"],[-568,"Verge","Bracken"],
	[-318,"Verge","Amanita"],[-56,"Verge","Myrtle"],[2640,"Verge","Bracken"],[2790,"Verge","Sedge"],
	[3122,"Verge","Stone"],[3330,"Supplies","Basket"],[3556,"Supplies","Block"],[3926,"Supplies","Sheaf"],
	[4159,"Supplies","Flour"],[4284,"Verge","Heather"],[4381,"Supplies","Crate"],[4711,"Supplies","Planks"]
]
const HERBS := [-2408,-2274,-2118,-1983,-1892,-1785,-1699,-1316,-1276,-1135,-945,-811,-655,-565,-428,-213,-117,
	2551,2655,2743,2848,2944,3164,3264,3433,3491,3621,3715,3837,3979,4151,4254,4312,4401]
var _routes:Array[Dictionary]=[]
var _animals:=[
	{"x":-785.,"type":"Copper_Hart","side":-1,"distance":0.,"walking":false,"facing":-1},
	{"x":-245.,"type":"Hare","side":1,"distance":0.,"walking":false,"facing":1},
	{"x":3747.,"type":"Hare","side":-1,"distance":0.,"walking":false,"facing":-1}
]

func _init() -> void:
	for side in [-1,1]:
		_routes.append({"side":side,"rift":Island.rift(side),"gather":Island.site("gather",side).x,
			"rest":Island.site("rest",side).x,"beacon":Island.site("beacon",side).x})

func background(w,index:int,amount:float) -> void:
	var middle:float=w.camera_left+432.
	var ocean:=maxf(1.-smoothstep(-1960,-1070,middle),smoothstep(2480,2990,middle))
	var fields:=smoothstep(3360,3790,middle)*(1.-smoothstep(4150,4520,middle))
	var marsh:=smoothstep(2490,2940,middle)*(1.-smoothstep(3380,3780,middle))
	var woods:=1.-ocean
	w._band("Pinnacles",index,90,w.camera_left*.16+250,amount*(1.-ocean*.82))
	if ocean>.001:
		w._band("Outer_Sea",index,150,(w.camera_left-Island.left)*.134,amount*ocean)
	if woods>.001:
		w._band("Firwood",index,152,w.camera_left*.32+188,amount*woods)
		w._band("Orchard",index,203,w.camera_left*.59,amount*woods)
	if marsh>.001:
		w._band("Salt_Marsh",index,209,w.camera_left*.54,amount*marsh)
	if fields>.001:
		w._band("Amber_Fields",index,216,w.camera_left*.52,amount*fields)

func _boat(w,x:float,y:float,d:int) -> void:
	var pole:=Vector2(w.screen_x(x+d*49),y-44)
	w.draw_line(pole,pole+Vector2(0,16),Color("512c32"),2.)
	w.draw_line(pole,pole+Vector2(0,16),Color("c59359"),1.)
	if not w.reduced_fx:
		var pos:=Vector2(w.screen_x(x)-96.,y-25)
		w.draw_texture(Art.frame("Ripples","Foam",w._t),pos,Color(1,1,1,.48))
	w._sprite("Skiff","Drift" if d>0 else "Cast",x,y,w._t,d,w._theme.darkened(.12))

func trees(w) -> void:
	var middle:float=w.camera_left+432.
	for tree in GROVES:
		if absf(tree[0]-middle)<540:
			w._picture("Trees",Art.at("Trees",tree[1]),tree[0],364,1,w._theme.darkened(.1))
	if middle< -1600:
		_boat(w,-2100,328,1)
	if middle>3920:
		_boat(w,4749,308,-1)

func causeway(w) -> void:
	# Compute a single snap for the strip, including across x=0.
	var offset:float=w.screen_x(0)
	var first:=maxi(floori(Island.left/128.),floori(w.camera_left/128.)-1)
	var end:=mini(ceili(Island.right/128.),ceili((w.camera_left+864.)/128.)+1)
	for i in range(first,end):
		var x:=i*128
		var id:="Causeway"
		var frame:int=[0,2,3,4,0,5][posmod(i,6)]
		var y:=357
		if x>=4352:
			id="Quayside"
			frame=[2,0,3,0,1,5][posmod(i-34,6)]
			y=313
		elif x>=3584:
			id="Season_Path"
			frame=1 if i%3 else 2
		elif x>=2560:
			id="Salt_Path"
			frame=[5,1,0,2,0,1,3,4][posmod(i-20,8)]
		elif x>=1024 and x<1536:
			frame=1
		elif x< -1792:
			frame=[2,0,2,0,2,5][posmod(i,6)]
		elif x<0:
			frame=3 if i%2 else 4
		w.draw_texture(Art.at(id,frame),Vector2(x+offset,y),w._theme)

func _lamp(w,route:Dictionary) -> void:
	var x:float=route.beacon
	if absf(x-w.camera_left-432)>640: return
	var t:float=w._t
	var west:bool=route.side<0
	var is_lit:bool=w._sim.patrol.stages[route.side]==Patrol.Stage.LIT
	var lens:=Vector2(x+14,151) if west else Vector2(x,222)
	var night:float=w._night
	var bright:=Color.WHITE.lerp(Color("aab9de"),night)
	if is_lit:
		# A distant fan sweeps away from the shore. The lamp itself stays legible
		# with reduced effects enabled.
		if not w.reduced_fx:
			var origin:=Vector2(w.screen_x(lens.x),lens.y)
			var axis:=Vector2(-route.side*850.,-100.+98.*sin(t*.95))
			var strength:float=.09+night*.15
			for height in [70.,108.]:
				w.draw_colored_polygon(PackedVector2Array([origin,origin+axis+Vector2(0,height),origin+axis-Vector2(0,height)]),Color(1.,.87,.47,strength*.6))
	if west:
		w._sprite("B12_Lighthouse","Beacon",x,366,t,1,bright)
		if not is_lit:
			w._sprite("Harbour_Light","Shutter",lens.x,lens.y+15,0,1,w._theme)
	else:
		w._sprite("Harbour_Light","Burning" if is_lit else "Cold",x,366,t,1,bright)
	w._sprite("10_Lantern_Keeper","Kindle" if w._sim.patrol.light_fx>0 and w._sim.patrol.lit_side==route.side else "Idle",x-96*route.side,366,t,route.side,w._theme)
	if is_lit:
		w._picture("Halo",Art.frame("Halo","Amber",t),lens.x,lens.y,1,Color(1,1,1,.82),1.6)
		if not w.reduced_fx and w._sim.patrol.lit_side==route.side and w._sim.patrol.light_fx>0:
			var u:float=1.-w._sim.patrol.light_fx/1.2
			for i in 14:
				var a:=i*TAU/14.
				var radius:=12.+u*80.
				var pos:=Vector2(w.screen_x(lens.x),lens.y)+Vector2.from_angle(a)*radius+Vector2(0,48.*u*u)
				w.draw_rect(Rect2(pos.round(),Vector2(3,3)),Color(1,.85,.44,1.-u))
				w.draw_line(pos,pos-Vector2.from_angle(a)*9.,Color(1.,.76,.3,.5*(1.-u)),1.)

func advance(rider_x:float,dt:float,reduced:bool) -> void:
	for a in _animals:
		var range_to_rider:=absf(a.x-rider_x)
		if dt<=0. or range_to_rider>650. or reduced:
			a.distance=0.
			a.facing=a.side
			a.walking=false
			continue
		# A little hysteresis keeps an animal from changing its mind at the edge
		# of a clearing. It returns at its own pace, even when the rider stops.
		var destination:=0.
		if range_to_rider<128. or (a.distance>0. and range_to_rider<225.): destination=96.
		a.walking=not is_equal_approx(destination,a.distance)
		if a.walking:
			a.facing=a.side if destination>0. else -a.side
			a.distance=move_toward(a.distance,destination,dt*(165. if destination>0. else 96.))

func _wildlife(w) -> void:
	for a in _animals:
		if absf(a.x-w.camera_left-432.)>615.: continue
		var tag:="Graze"
		if a.walking: tag="Bound"
		elif absf(w._rider_x-a.x)<195.: tag="Watch" if a.type=="Copper_Hart" else "Listen"
		w._sprite(a.type,tag,a.x+a.side*a.distance,364,w._t+a.x*.021,a.facing,w._theme)

func landmarks(w) -> void:
	var m:float=w.camera_left+432.
	if m>740 and m<1820: return
	var t:float=w._t
	var active:bool=w._sim.phase in ["dusk","night","defeat"]
	for line in _routes:
		if absf(m-line.rift)<535:
			w._sprite("Tide_Cleft","Surge" if active else "Slack",line.rift,366,t,1,Color.WHITE if active else w._theme)
		if absf(m-line.gather)<550:
			var full:bool=w._sim.patrol.stages[line.side]==Patrol.Stage.SEEK
			var tag:="Resin" if line.side<0 else "Salt"
			if not full: tag="Tapped" if line.side<0 else "Quarried"
			w._sprite("Shore_Find",tag,line.gather,366,t,1,w._theme)
			if full:
				w._sprite("Halo","Amber" if line.side<0 else "Frost",line.gather,308,t)
		if absf(m-line.rest)<590:
			if line.side<0:
				w._sprite("B07_Watermill_Farm","Loop",line.rest,365,t,1,w._theme)
				w._sprite("Halo","Amber",line.rest-43,306,t,1,Color(1,1,1,w._night*.7))
			else:
				w._sprite("B08_Windmill","Turn",line.rest,365,t,1,w._theme)
				w._sprite("Halo","Amber",line.rest,320,t,1,Color(1,1,1,w._night*.7))
		_lamp(w,line)
	if m>3790: w._sprite("B11_Shipyard","Loop",4576,363,t,1,w._theme)
	for v in SHORE_DECOR:
		if absf(v[0]-m)<480: w._sprite(v[1],v[2],v[0],366,t,1,w._theme)
	for x in [3728,3852,4235,4356]:
		if absf(x-m)<510: w._sprite("Wheat","Ripe",x,365,t+x,1,w._theme)
	for x in HERBS:
		if absf(x-m)<490:
			var reeds:bool=x< -1710 or (x>2560 and x<3590)
			w._sprite("Sea_Grass","Reeds" if reeds else "Poppies",x,368,t+x*.055,1 if x%2 else -1,w._theme)
	if not active:
		_wildlife(w)
	if w.reduced_fx: return
	if m< -100 or m>3490 and m<4400:
		for i in 4:
			var px:=i*256-int(fposmod(w.camera_left*.25,256))
			w.draw_texture(Art.frame("Petals","Fall" if m< -100 else "Petal",t+i*.31),Vector2(px,174),Color(1,1,1,.6))
	if m< -1600 or m>2510:
		for i in 3:
			var px:=fposmod(t*57.+i*318.,1200.)-174.
			w.draw_texture(Art.frame("Wind","Gust",t+i*.33),Vector2(roundf(px),170+i*60),Color(1,1,1,.32))

func return_spray(w) -> void:
	if w._sim.patrol.return_fx<=0 or w.reduced_fx: return
	var u:float=1.-w._sim.patrol.return_fx/.52
	var pos:=Vector2(w.screen_x(w._sim.home),348)
	for i in range(16):
		var a:=i*TAU/16.+u*.55
		var at:=pos+Vector2(cos(a)*96.,sin(a)*33.)*sqrt(u)
		w.draw_line(at,at-Vector2(0,16.+24.*u),Color(.61,.97,1.,.7*(1.-u)),2.)
	w._picture("Halo",Art.frame("Halo","Frost",w._t),w._sim.home,333,1,Color(1,1,1,1.-u),2.)

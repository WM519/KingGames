extends RefCounted
## Authoritative simulation, in unscaled island pixels and seconds. No scene or input dependencies.
signal gold_received(amount: int, origin: Vector2, dawn: bool)

const Patrol = preload("res://systems/patrol.gd")
const Island = preload("res://world/island.gd")
var home := Island.x("tidebell")
const G := 370.0
var forge := Island.x("forge")
var bowyer := Island.x("archery")
const INTERACT := 76.0
const STEP := 1.0 / 60.0
const PICKUP_RADIUS := 26.0
const TOSS_TIME := 0.60
const BOUNCE_TIME := 0.20
const RIDER := {"King":"01_Dawn_King", "Queen":"02_Tide_Queen"}
var cfg: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance.json"))
var phase: String
var phase_time: float
var day: int
var time: float
var bell: int
var bell_ring: float
var kills: int
var spent: int
var notice := ""
var reason := ""
var player: Dictionary
var walls: Array
var people: Array
var mobs: Array
var arrows: Array
var loot: Array
var crown: Dictionary
var fx: Array
var sounds: Array

var patrol:Patrol
var _over_coin := false
var _notice_timer: float
var _footstep: float
var _next_enemy: int
var _cast: Dictionary
var _jobs: Array
var _arrivals: int

func _init() -> void:
	reset("King")

func reset(hero: String) -> void:
	phase = "day"
	patrol=Patrol.new()
	_over_coin=false
	day = 1
	time = 0
	phase_time = 0
	bell = int(cfg.bell_hp)
	bell_ring = 0
	kills = 0
	spent = 0
	notice = ""
	reason = ""
	_notice_timer = 0
	_footstep = 0
	_arrivals = 0
	_next_enemy = 1
	_cast = {}
	_jobs = []
	player = {"hero":hero, "x":home, "dir":-1, "gold":int(cfg.starting_gold), "ward":0.0,
		"lost":false, "crown_timer":0.0, "toss":0.0, "rest":0., "turn":0., "idle":0., "brake":0., "stamina":1.0, "tired":false,
		"sprite":RIDER[hero], "anim":"Idle", "t":0.0, "immune":0.0, "hurt":0.0}
	walls = []
	people = []
	mobs = []
	arrows = []
	fx = []
	sounds = []
	loot = []
	crown = {}
	for side in [-1, 1]:
		walls.append({"x":Island.wall(side), "dir":side, "hp":0, "anim":"Survey", "busy":false})
	for x in cfg.road_coins:
		_coin(x)

func _sound(key: String, x: float) -> void:
	sounds.append([key, x])

func _say(message: String, length := 1.85) -> void:
	notice = message
	_notice_timer = length

func _effect(sprite: String, tag: String, x: float, y: float, dir := 1, radius := 0.0) -> void:
	fx.append({"sprite":sprite, "anim":tag, "x":x, "y":y, "dir":dir, "age":0.0, "radius":radius})

func _coin(x: float, y := G - 6, dx := 0.0, gate := 0.0) -> Dictionary:
	var c := {"x":x, "y":y, "dx":dx, "vy":-64.0, "air":y < G - 6, "age":0.0, "gate":gate}
	loot.append(c)
	return c

func _drop_site() -> float:
	# A small fan of landing spots keeps several coins tossed from one place legible.
	var best := 0.0
	var least := loot.size()+1
	for distance in [76,94,58,112,40]:
		var spot := clampf(player.x+player.dir*distance,Island.coin_west,Island.coin_east)
		var overlap := 0
		for c in loot:
			if not c.has("target") and absf(c.get("land_x",c.x)-spot)<16.0:
				overlap+=1
		if overlap<least:
			least=overlap
			best=spot
		if least==0: break
	return best

func _drop_coin() -> void:
	if not _cast.is_empty() or player.lost or player.hurt>0 or phase=="dawn":
		return
	if player.gold<=0:
		_say("钱袋空了",0.85)
		_sound("deny",player.x)
		return
	var site := _drop_site()
	player.gold-=1
	player.toss=0.30
	var c := _coin(player.x+player.dir*18.0,G-60)
	c.start_x=c.x
	c.land_x=site
	c.locked=true
	_sound("toss",player.x)

func _toss_flight(c:Dictionary) -> void:
	# The short second arc ends on the same coordinate used by a checkpoint.
	var base := G-6
	var bounce := lerpf(c.start_x,c.land_x,0.88)
	if c.age<TOSS_TIME:
		var u:float=c.age/TOSS_TIME
		c.x=lerpf(c.start_x,bounce,u)
		c.y=lerpf(G-60,base,u)-125.0*u*(1.0-u)
		return
	if not c.has("bounced"):
		c.bounced=true
		_sound("clink",bounce)
	var u:=clampf((c.age-TOSS_TIME)/BOUNCE_TIME,0.0,1.0)
	c.x=lerpf(bounce,c.land_x,u)
	c.y=base-24.0*u*(1.0-u)
	if u>=1.0:
		c.air=false
		c.erase("start_x")
		c.erase("bounced")
		c.erase("land_x")

func _count(kind: String) -> int:
	var n := 0
	for a in people:
		if a.kind == kind:
			n += 1
	return n

func _secure() -> int:
	return int(walls[0].hp > 0) + int(walls[1].hp > 0)

func _info(kind: String, x: float, wall_index := -1) -> Dictionary:
	var verb := ""
	var block := ""
	var cost := int(cfg.price.get(kind, 0))
	match kind:
		"builder":
			verb = "招募工匠"
			if _count("builder") > 0:
				block = "工匠已到岗"
		"archer":
			verb = "招募弓手" if _count("archer") == 0 else "增援西岸"
			if _count("archer") >= 2:
				block = "两岸弓手已到岗"
		"bell":
			verb = "敲钟迎战"
			if phase != "day":
				block = "守住潮钟"
			elif _count("builder") < 1:
				block = "先到西侧招募工匠"
			elif _count("archer") < 1:
				block = "先到东侧招募弓手"
			elif not _jobs.is_empty():
				block = "等待工匠完工"
			elif _secure() < 1:
				block = "先建一道木墙"
		"wall":
			var w: Dictionary = walls[wall_index]
			kind = "repair" if w.hp > 0 else "build"
			cost = int(cfg.price[kind])
			verb = "修补木墙" if w.hp else ("重建木墙" if w.anim == "Ruin" else "修筑木墙")
			if w.busy:
				block = "工匠施工中"
			elif w.hp >= cfg.wall_hp:
				block = "木墙完好"
			elif _count("builder") == 0:
				block = "需要一名工匠"
	if player.lost:
		block = "先拾回王冠"
	elif block == "" and cost > player.gold+_on_deposit():
		block = "金币不足"
	return {"kind":kind, "x":x, "cost":cost, "text":verb, "block":block, "index":wall_index}

func nearby() -> Dictionary:
	if phase in ["victory", "defeat", "dawn"]:
		return {}
	var stop:=patrol.action_at(player,phase,INTERACT)
	if not stop.is_empty(): return stop
	for station in [["builder",forge], ["archer",bowyer], ["bell",home]]:
		if absf(player.x - station[1]) <= INTERACT:
			return _info(station[0], station[1])
	for i in walls.size():
		if absf(walls[i].x - player.x) <= INTERACT:
			return _info("wall", walls[i].x, i)
	return {}

func alerts() -> Array:
	var sides := []
	if phase in ["dusk","night"]:
		for e in mobs:
			if not e.dead and not sides.has(e.side):
				sides.append(e.side)
		var events: Array = cfg.nights[day - 1]
		for i in range(_arrivals, events.size()):
			if events[i][0] <= phase_time + 4 and not sides.has(int(events[i][1])):
				sides.append(int(events[i][1]))
	return sides

func _goal(text: String, x: float) -> Dictionary:
	return {"text":text, "x":x}

func objective() -> Dictionary:
	if phase in ["victory","defeat"]:
		return _goal(reason, home)
	if player.lost:
		return _goal("拾回王冠 · %d 秒" % ceili(player.crown_timer), crown.x)
	if phase == "dawn":
		return _goal("守住了！潮水正在退去", home)
	var side:=patrol.outside(player.x)
	if side!=0:
		if phase!="day": return _goal("夜袭将至 · 借潮回城",home)
		if patrol.stages[side]==Patrol.Stage.LIT and absf(player.x-Island.site("beacon",side).x)>INTERACT:
			return _goal("回到王城准备迎战",home)
		return patrol.hint(side)
	if phase == "day":
		if _count("builder") == 0:
			return _goal("西侧铁匠铺 · 招募工匠", forge)
		if _count("archer") == 0:
			return _goal("东侧弓铺 · 招募弓手", bowyer)
		if player.gold < cfg.price.build and (_secure() < 2 or _count("archer") < 2):
			var nearest := {}
			for c in loot:
				if not c.has("target") and (nearest.is_empty() or absf(c.x-player.x) < absf(nearest.x-player.x)):
					nearest = c
			if not nearest.is_empty():
				return _goal("沿岸拾取金币", nearest.x)
		if _count("archer") < 2 and player.gold >= cfg.price.archer:
			return _goal("建议再招一名弓手", bowyer)
		var near_i := 0 if player.x < home else 1
		for i in [near_i, 1-near_i]:
			if not walls[i].busy and walls[i].hp < cfg.wall_hp:
				var o := _info("wall", walls[i].x, i)
				if o.block == "":
					return _goal(("西岸 · " if i == 0 else "东岸 · ") + o.text, o.x)
		if not _jobs.is_empty():
			return _goal("回城等待工匠完工", home)
		return _goal("回到王城 · 敲钟迎战", home)
	var threat := {}
	for e in mobs:
		if not e.dead and not e.flee and (threat.is_empty() or absf(e.x-home)<absf(threat.x-home)):
			threat = e
	if not threat.is_empty():
		return _goal(("西岸" if threat.x < home else "东岸") + " · 靠近敌群施放潮音", threat.x)
	var events: Array = cfg.nights[day-1]
	if _arrivals < events.size():
		var d := int(events[_arrivals][1])
		return _goal("赶往西侧防线" if d < 0 else "赶往东侧防线", Island.wall(d))
	return _goal("守住潮钟，等待退潮", home)

func _dusk() -> void:
	phase = "dusk"
	phase_time = 0
	_arrivals = 0
	bell_ring = 0.72
	_sound("bell", home)
	_effect("Burst", "Ward", home, G-44)
	_say("潮水将至 · 第 %d 夜" % day, 2.4)

func _interact() -> void:
	if phase == "dawn" or not _cast.is_empty() or player.hurt > 0.35:
		return
	var o := nearby()
	if o.is_empty() or o.block != "":
		_say(objective().text if o.is_empty() else o.block)
		_sound("deny", player.x)
		return
	if o.kind in ["gather","beacon","rest","return"]:
		patrol.apply(self,o)
		return
	if o.kind == "bell":
		_dusk()
		return
	if o.x != player.x:
		player.dir = signi(roundi(o.x - player.x)) if absf(o.x-player.x) >= 1.0 else player.dir
	_cast = {"info":o, "t":0.0, "deposited":0, "paid":false}

func _recruit(kind: String) -> void:
	var builder := kind == "builder"
	var side := -1 if builder or _count("archer") > 0 else 1
	var x := forge if builder else bowyer
	people.append({"kind":kind, "x":x, "dir":side, "side":side, "t":0.0, "hurt":0.0,
		"sprite":"Settler" if builder else "Settler_Bow", "anim":"Take",
		"take":0.92 if builder else 0.72, "reload":0.0, "shoot":{}, "panic":0.0})
	_effect("Burst", "Recruit", x, G-48)
	_sound("hire", x)

func _on_deposit() -> int:
	return 0 if _cast.is_empty() or _cast.paid else int(_cast.deposited)

func payment() -> Dictionary:
	if _cast.is_empty(): return {}
	return {"info":_cast.info,"count":_cast.deposited,"paid":_cast.paid,"time":_cast.t}

func _cancel_offer() -> void:
	if _on_deposit()>0:
		player.gold+=_on_deposit()
		for i in range(loot.size()-1,-1,-1):
			if loot[i].has("target"): loot.remove_at(i)
		_sound("refund",player.x)
		gold_received.emit(_on_deposit(),Vector2(player.x,G-65),false)
	_cast={}

func _pay(dt: float) -> void:
	_cast.t+=dt
	var amount:int=_cast.info.cost
	var interval:=.48/maxi(1,amount)
	var due:float=.54-(amount-1-_cast.deposited)*interval
	if not _cast.paid and _cast.t>=due:
		# Each coin stays on deposit until the last one. Revalidate the same
		# quote before every transfer, and restore unspent coins on interruption.
		var o:=nearby()
		if o.is_empty() or o.block!="" or o.kind!=_cast.info.kind or o.x!=_cast.info.x or o.cost!=amount or player.gold<=0:
			_cancel_offer()
			return
		player.gold-=1
		_cast.deposited+=1
		_sound("pay",player.x)
		var from:float=player.x+18*player.dir
		loot.append({"x":from,"y":G-62,"air":true,"age":0.0,"from":from,
			"target":o.x+(float(_cast.deposited)-.5-float(amount)/2)*22})
		if _cast.deposited==amount:
			_cast.paid=true
			spent+=amount
			if o.index<0:
				_recruit(o.kind)
			else:
				var w:Dictionary=walls[o.index]
				w.busy=true
				if w.hp==0: w.anim="Frame"
				_jobs.append({"index":o.index,"repair":o.kind=="repair","hits":2 if w.hp else 3,"elapsed":0.0})
	if _cast.t>=1.05:
		_cast={}

func _pose(a: Dictionary, sprite: String, tag: String, dt: float) -> void:
	if a.sprite != sprite or a.anim != tag:
		a.sprite = sprite
		a.anim = tag
		a.t = 0.0
	else:
		a.t += dt

func _move_player(dt: float, axis: float, run: bool, interact: bool, skill: bool, drop: bool) -> void:
	var p := player
	p.hurt = maxf(0,p.hurt-dt)
	p.immune = maxf(0,p.immune-dt)
	p.ward = maxf(0,p.ward-dt)
	p.toss = maxf(0,p.toss-dt)
	p.turn=maxf(0,p.turn-dt)
	p.brake=maxf(0,p.brake-dt)
	p.rest=maxf(0,p.rest-dt)
	if interact:
		_interact()
	if skill and _cast.is_empty() and not p.lost and phase != "dawn":
		if p.ward <= 0:
			_pulse()
		else:
			_say("潮音冷却 · %.1f 秒" % p.ward,0.75)
	var moving: bool = absf(axis) > 0.15 and _cast.is_empty() and p.hurt < 0.42
	if moving:
		if signf(axis)!=p.dir and not p.lost and p.hurt<=0:
			p.turn=.19
		p.dir = int(signf(axis))
		moving = (axis>0 and p.x<Island.east) or (axis<0 and p.x>Island.west)
	var sprint: bool = moving and run and not p.tired
	p.stamina = clampf(p.stamina + dt * (-1.0/cfg.run_seconds if sprint else (0.13 if moving else 0.25)), 0, 1)
	if p.stamina <= 0:
		p.tired = true
	elif p.stamina >= 0.35:
		p.tired = false
	if moving:
		var prev := float(p.x)
		p.x = clampf(p.x + (cfg.run_speed if sprint else cfg.walk_speed)*clampf(axis,-1,1)*dt, Island.west, Island.east)
		_footstep += absf(p.x - prev)
		if _footstep >= 42:
			_footstep -= 42
			_sound("gallop" if sprint else "hoof", p.x)
			if sprint:
				_effect("Footfall", "Dust", p.x-16*p.dir, G, p.dir)
	if drop and not interact:
		_drop_coin()
	if moving or p.hurt>0 or p.lost or not _cast.is_empty() or p.toss>0:
		p.idle=0.
		p.rest=0.
		p.brake=0.
		if not moving or p.toss>0: p.turn=0.
	else:
		p.idle+=dt
		if p.anim=="Gallop" and absf(axis)<=.15:
			p.brake=.54
			_effect("Footfall","Dust",p.x+10*p.dir,G,p.dir)
		if phase=="day" and p.idle>=2.6 and not p.tired:
			p.rest=2.005
			p.idle=-4.5
	var reaction := str(p.hero) + "_Reaction"
	if not _cast.is_empty():
		_pose(p, reaction, "Offer", dt)
		_pay(dt)
	elif p.hurt > 0:
		_pose(p, reaction, "Stripped" if p.lost else "Hurt", dt)
	elif p.lost:
		_pose(p, reaction, ("BareRun" if sprint else "BareWalk") if moving else "Bare", dt)
	else:
		var mount:="Mare_Rest" if p.hero=="King" else "Stag_Rest"
		if p.turn>0:
			_pose(p,mount,"Turn",dt)
			p.t=(.19-p.turn)*3.5
		elif moving:
			_pose(p,RIDER[p.hero],"Gallop" if sprint else "Walk",dt)
		elif p.brake>0:
			_pose(p,mount,"Stop",dt)
			p.t=(.54-p.brake)*1.26
		elif p.tired and p.toss<=0:
			_pose(p,mount,"Spent",dt)
		elif p.rest>0 and phase=="day":
			_pose(p,mount,"Graze",dt)
		else:
			_pose(p,RIDER[p.hero],"Idle",dt)

func _pulse() -> void:
	var spec: Dictionary = cfg.heroes[player.hero]
	player.ward = spec.cooldown
	_sound("wave" if player.hero == "King" else "frost", player.x)
	_effect("Wave", player.hero, player.x, G-24, player.dir, spec.radius)
	for e in mobs:
		if not e.dead and absf(player.x-e.x) <= spec.radius:
			e.slow = spec.slow
			e.x = clampf(e.x + spec.push*e.side, Island.west-25, Island.east+25)
			_hit(e, int(spec.damage), true)

func _settle(c:Dictionary) -> void:
	# Short roll against resting coins. All distances are in world units, so
	# the coin-size slider never changes collision, pickup or save positions.
	for other in loot:
		if is_same(other,c) or other.air or absf(other.x-c.x)>=10: continue
		var sign_x:=signf(c.x-other.x)
		if sign_x==0: sign_x=signf(c.dx)
		if sign_x==0: sign_x=1. if c.x<home else -1.
		var next:=clampf(other.x+sign_x*11.,Island.coin_west,Island.coin_east)
		if absf(next-other.x)<10: next=other.x-sign_x*11.
		if absf(next-c.x)<=12.:
			c.x=next
			_sound("clink",c.x)
		break

func _items(dt: float) -> void:
	var overflow:=false
	for j in range(loot.size()-1, -1, -1):
		var c: Dictionary = loot[j]
		c.age += dt
		if c.has("target"):
			var u := minf(c.age / 0.30, 1)
			c.x = lerpf(c.from,c.target,smoothstep(0,1,u))
			c.y = lerpf(G-62,211,u)-sin(PI*u)*16
			if u >= 1:
				loot.remove_at(j)
			continue
		var was_air:bool=c.air
		if c.has("land_x"):
			_toss_flight(c)
		elif c.air:
			c.x = clampf(c.x + c.dx*dt, Island.coin_west, Island.coin_east)
			c.y = minf(G-6, c.y+c.vy*dt)
			c.vy += dt*415
			c.air = c.y < G-6
		if c.air: continue
		if was_air: _settle(c)
		var distance := absf(player.x-c.x)
		# Only the rider must leave and return if standing over a fresh drop.
		if c.get("locked",false):
			if distance >= PICKUP_RADIUS:
				c.erase("locked")
			continue
		if c.age >= c.gate and distance < PICKUP_RADIUS:
			if player.gold+_on_deposit()>=cfg.capacity:
				overflow=true
				continue
			player.gold += 1
			gold_received.emit(1,Vector2(c.x,c.y),false)
			_sound("coin", c.x)
			_effect("Burst", "Coin", c.x, c.y-10)
			loot.remove_at(j)
	if overflow and not _over_coin and not player.lost:
		_say("钱袋已满 · 金币留在原地",1.35)
		_sound("full",player.x)
	_over_coin=overflow
	if not player.lost:
		return
	player.crown_timer -= dt
	if crown.y < G:
		crown.x = clampf(crown.x + crown.dx*dt, Island.coin_west, Island.coin_east)
		crown.y = minf(G, crown.y+crown.vy*dt)
		crown.vy += 460*dt
	elif absf(crown.x-player.x) < 24:
		player.lost = false
		player.immune = 2.5
		player.crown_timer = 0.0
		_effect("Burst", "Coin", crown.x, G-54)
		_sound("recover", crown.x)
		_say("已拾回王冠")
		crown = {}
	if player.lost and player.crown_timer <= 0:
		_end(false, "未能及时拾回王冠")

func _walk(a: Dictionary, dest: float, speed: float, dt: float) -> bool:
	if absf(a.x-dest) < 1:
		return false
	a.dir = int(signf(dest - a.x))
	a.x = move_toward(a.x, dest, speed*dt)
	return true

func _builder(a: Dictionary, dt: float) -> void:
	var sprite := "04_Builder"
	if a.panic > 0:
		a.panic -= dt
		if a.panic > 1.3:
			_pose(a, "Builder_Fallback", "Hurt", dt)
		elif _walk(a, home, 171, dt):
			_pose(a, "Builder_Fallback", "Retreat", dt)
		else:
			_pose(a, sprite, "Idle", dt)
		return
	if _jobs.is_empty():
		_pose(a, sprite, "Walk" if _walk(a, forge-48, 142, dt) else "Idle", dt)
		return
	var job: Dictionary = _jobs[0]
	var w: Dictionary = walls[job.index]
	if _walk(a, w.x - 58*w.dir, 142, dt):
		_pose(a, sprite, "Walk", dt)
		return
	a.dir = w.dir
	var elapsed := float(job.elapsed)
	job.elapsed += dt
	if elapsed < 0.55 and job.elapsed >= 0.55:
		_sound("hammer", a.x)
		_effect("Debris", "Wood", a.x+26*a.dir, G-24, a.dir)
		job.hits -= 1
		if job.repair:
			w.hp = mini(cfg.wall_hp, w.hp+3)
			w.anim = "Whole" if w.hp > 3 else "Cracked"
	if job.elapsed >= 0.89:
		job.elapsed = 0.0
		if job.hits == 0:
			w.hp = int(cfg.wall_hp)
			w.busy = false
			w.anim = "Whole"
			_jobs.pop_front()
			_sound("build",w.x)
			_effect("Burst","Recruit",w.x,G-54)
			_say(("西墙" if w.dir < 0 else "东墙") + "已完工")
	_pose(a,sprite,"Strike",dt)
	a.t = job.elapsed

func _archer(a: Dictionary, dt: float) -> void:
	var sprite := "03_Archer"
	var post: float = Island.wall(a.side)-a.side*99
	a.reload = maxf(0, a.reload-dt)
	if not a.shoot.is_empty():
		var s: Dictionary = a.shoot
		s.time += dt
		if s.time >= 0.8 and not s.sent:
			s.sent = true
			var x: float = a.x + a.dir*26
			var length := maxf(0.1, absf(x-s.target.x) / cfg.bow.speed)
			arrows.append({"x":x,"y":G-33,"dir":a.dir, "angle":0.0 if a.dir > 0 else PI,
				"origin":x, "target":s.target, "end":s.target.x, "age":0.0, "length":length})
			_sound("shoot",x)
		_pose(a,sprite,"Shoot",dt)
		a.t = s.time
		if s.time >= 1.015:
			a.shoot = {}
			a.reload = cfg.bow.reload
		return
	var target := {}
	for e in mobs:
		if e.dead or absf(e.x-a.x) > cfg.bow.range:
			continue
		if target.is_empty() or absf(e.x-home) < absf(target.x-home):
			target = e
	if not target.is_empty() and a.reload <= 0.0:
		a.dir = 1 if target.x > a.x else -1
		a.shoot = {"target":target,"time":0.0,"sent":false}
		_pose(a,sprite,"Shoot",dt)
	elif _walk(a,post,125,dt):
		_pose(a,sprite,"Walk",dt)
	else:
		a.dir = a.side
		_pose(a,sprite,"Idle",dt)

func _defenders(dt: float) -> void:
	for a in people:
		if a.take > 0:
			a.take -= dt
			a.t += dt
		elif a.kind == "builder":
			_builder(a,dt)
		else:
			_archer(a,dt)
	for i in range(arrows.size()-1, -1, -1):
		var b: Dictionary = arrows[i]
		b.age += dt
		var u := minf(b.age/b.length,1)
		if not b.target.dead:
			b.end = b.target.x
		var height := minf(46.0,absf(b.origin-b.end)*0.15)
		b.x = lerpf(b.origin,b.end,u)
		b.y = G - 33 + 6*u - 4*height*u*(1-u)
		b.angle = atan2(6 - 4*height*(1-2*u), b.end-b.origin)
		if u >= 1:
			if not b.target.dead:
				_hit(b.target,1)
			arrows.remove_at(i)

func _spawn(kind: String, side: int) -> void:
	var spec: Dictionary = cfg.foes[kind]
	var x := Island.rift(side)
	mobs.append({"kind":kind, "id":_next_enemy, "sprite":spec.sprite, "anim":spec.move, "dir":-side,
		"side":side, "x":x, "t":0.0, "hp":int(spec.hp), "max_hp":int(spec.hp), "dead":false,
		"slow":0.0,"hurt":0.0,"attack":false,"strike":{},"reload":0.0,"flee":false})
	_next_enemy += 1
	_effect("Burst","Ward",x,G-28)
	_sound("warning",x)

func _hit(e: Dictionary, damage: int, pulse := false) -> void:
	if e.dead:
		return
	e.hp = maxi(0,e.hp - damage)
	_effect("Burst", "Ward" if pulse else "Impact", e.x, G-28)
	_sound("hit",e.x)
	var sprite: String = "Hook_Reaction" if e.kind == "hook" else cfg.foes[e.kind].sprite
	if e.hp == 0:
		e.dead = true
		e.attack = false
		e.strike = {}
		kills += 1
		_pose(e,sprite,cfg.foes[e.kind].fall,0)
		_effect("Debris","Shell",e.x,G-18)
		_sound("death",e.x)
		_coin(e.x,G-22,32*e.side,0.05)
	elif pulse or not e.attack:
		e.attack = false
		e.strike = {}
		e.hurt = 0.39 if pulse else 0.14
		_pose(e,sprite,"Hurt",0)
		e.t = 0.0

func _wound(side: int) -> void:
	if player.lost or player.immune > 0:
		return
	player.hurt = 0.615
	player.immune = 2.2
	_cancel_offer()
	_sound("ouch", player.x)
	_effect("Burst", "Impact", player.x, G-48)
	if player.gold > 0:
		var loss := mini(2,player.gold)
		player.gold -= loss
		for i in loss:
			_coin(player.x,G-45,(i*2-1)*88,0.90)
	else:
		player.lost = true
		player.crown_timer = float(cfg.crown_seconds)
		crown = {"x":player.x,"y":G-72,"dx":-side*135.0,"vy":-55.0}
		_sound("crown", player.x)
		_say("失冠 · 快追上王冠！")
	player.x = clampf(player.x - side*20,Island.west+7,Island.east-7)

func _damage_wall(i: int, damage: int) -> void:
	var w: Dictionary = walls[i]
	if w.hp <= 0:
		return
	w.hp = maxi(0,w.hp-damage)
	_effect("Debris", "Wood", w.x+w.dir*28, G-43)
	if w.hp > 0:
		w.anim = "Whole" if w.hp > 3 else "Cracked"
		_sound("impact",w.x)
		return
	w.anim = "Ruin"
	w.busy = false
	for j in range(_jobs.size()-1, -1, -1):
		if _jobs[j].index == i:
			_jobs.remove_at(j)
	for a in people:
		if a.kind == "builder" and absf(a.x-w.x)<140:
			a.panic = 1.69
	_sound("break",w.x)
	_say(("西墙" if i==0 else "东墙") + "已破 · 回防潮钟")

func _strike(e: Dictionary, choice: String) -> void:
	var spec: Dictionary = cfg.foes[e.kind]
	if choice == "wall":
		_damage_wall(0 if e.side < 0 else 1, int(spec.damage))
	elif choice == "bell":
		bell = maxi(0,bell-1)
		_effect("Debris","Stone",home+14*e.side,G-33)
		_sound("break",home)
		_say("潮钟受损！",1.1)
		if bell == 0:
			_end(false,"潮钟被击碎")
	elif choice == "player" and absf(player.x-e.x) < 54:
		if e.kind == "thief" and player.gold > 0 and player.immune <= 0 and not player.lost:
			_cancel_offer()
			player.gold -= 1
			e.flee = true
			e.dir = e.side
			_sound("coin",e.x)
			_say("螺盗窃走了金币")
		else:
			_wound(e.side)

func _enemy(e: Dictionary, dt: float) -> void:
	var spec: Dictionary = cfg.foes[e.kind]
	e.reload = maxf(0,e.reload-dt)
	e.slow = maxf(0,e.slow-dt)
	if e.hurt > 0:
		e.hurt -= dt
		e.t += dt
		return
	if e.attack:
		var strike: Dictionary = e.strike
		strike.time += dt
		e.t = strike.time
		if strike.time >= spec.hit_at and not strike.hit:
			strike.hit = true
			_strike(e,strike.target)
		if strike.time >= spec.swing:
			e.attack = false
			e.strike = {}
			e.reload = 0.65
		return
	if e.kind=="thief" and not e.flee:
		for j in loot.size():
			var c: Dictionary = loot[j]
			if not c.air and absf(c.x-e.x)<24:
				loot.remove_at(j)
				e.flee = true
				e.dir = e.side
				_sound("coin",e.x)
				break
	var speed: float = spec.speed*(0.40 if e.slow > 0 else 1.0)
	if e.flee:
		_pose(e,spec.sprite,"Haul",dt)
		e.x += e.side*speed*dt
		return
	var wall: Dictionary = walls[0 if e.side < 0 else 1]
	var offset: float = (e.x-wall.x)*e.side
	var choice := ""
	if wall.hp > 0 and offset >= 0 and offset <= 65:
		choice = "wall"
	elif absf(e.x-home) < 49:
		choice = "bell"
	elif absf(e.x-player.x) < 42 and not player.lost and player.immune <= 0:
		choice = "player"
	if choice != "" and e.reload <= 0:
		e.attack = true
		e.strike = {"target":choice,"time":0.0,"hit":false}
		_pose(e,spec.sprite,spec.strike,dt)
		e.t = 0.0
		_sound("hook",e.x)
	elif choice == "wall" or choice == "bell":
		_pose(e,spec.sprite,"Idle",dt)
	else:
		_pose(e,spec.sprite,spec.move,dt)
		e.x -= e.side*speed*dt

func _end(won: bool, why: String) -> void:
	_cancel_offer()
	phase = "victory" if won else "defeat"
	phase_time = 0
	reason = why
	notice = ""
	_sound(phase, home)

func _sunrise() -> void:
	_cancel_offer()
	if day == cfg.nights.size():
		_end(true,"守潮成功，王冠与潮钟安然无恙")
		return
	day += 1
	phase = "day"
	phase_time = 0
	_arrivals = 0
	var before := int(player.gold)
	player.gold = mini(cfg.capacity, player.gold+cfg.income)
	if player.gold>before:
		gold_received.emit(player.gold-before,Vector2.ZERO,true)
	player.ward = 0.0
	player.stamina = 1.0
	player.tired = false
	player.immune = 0.0
	player.hurt = 0.0
	bell = mini(cfg.bell_hp,bell+1)
	_say("第 %d 日 · 黎明补给 +%d 金" % [day,player.gold-before],2.5)

func step(dt: float, axis := 0.0, run := false, interact := false, skill := false, drop := false) -> void:
	# Split slow render frames. A button edge is consumed at most once per call.
	while dt > 0.0000001 and phase not in ["victory","defeat"]:
		var h := minf(dt, STEP)
		_tick(h,axis,run,interact,skill,drop)
		drop = false
		interact = false
		skill = false
		dt -= h

func _tick(dt: float, axis: float, run: bool, interact: bool, skill: bool, drop: bool) -> void:
	time += dt
	patrol.advance(dt)
	phase_time += dt
	bell_ring = maxf(0,bell_ring-dt)
	_notice_timer -= dt
	if _notice_timer <= 0:
		notice = ""
	for i in range(fx.size()-1,-1,-1):
		fx[i].age += dt
		if fx[i].age >= (0.55 if fx[i].sprite == "Wave" else 0.64):
			fx.remove_at(i)
	if phase == "day" and day > 1 and phase_time >= cfg.day_seconds:
		_dusk()
	if phase == "dusk" and phase_time >= cfg.dusk_seconds:
		phase = "night"
		phase_time = 0
	var schedule: Array = cfg.nights[day-1]
	if phase == "night":
		while _arrivals < schedule.size() and schedule[_arrivals][0] <= phase_time:
			var event: Array = schedule[_arrivals]
			_spawn(event[2], int(event[1]))
			_arrivals += 1
	_move_player(dt,axis,run,interact,skill,drop)
	_items(dt)
	if phase == "defeat":
		return
	_defenders(dt)
	for i in range(mobs.size()-1,-1,-1):
		var e: Dictionary = mobs[i]
		if e.dead:
			e.t += dt
			if e.t >= (0.84 if e.kind == "warden" else 0.72):
				mobs.remove_at(i)
		else:
			_enemy(e,dt)
			if e.flee and (e.x-Island.rift(e.side))*e.side>85:
				mobs.remove_at(i)
			if phase == "defeat":
				return
	if phase == "night" and mobs.is_empty() and _arrivals == schedule.size() and not player.lost:
		phase = "dawn"
		phase_time = 0
		bell_ring = 0.72
		_sound("bell",home)
	elif phase == "dawn" and phase_time >= cfg.dawn_seconds:
		_sunrise()

func snapshot() -> Dictionary:
	# Dawn checkpoints contain no enemy references, flight effects or active input.
	var coins: Array = []
	var locked: Array = []
	for item in loot:
		if not item.has("target"):
			if item.get("locked",false):
				locked.append(coins.size())
			coins.append(item.get("land_x",item.x))
	var residents: Array = []
	for a in people:
		residents.append({"kind":a.kind,"x":a.x,"side":a.side})
	return {"version":1, "hero":player.hero,"day":day, "x":player.x,"gold":player.gold+_on_deposit(),
		"bell":bell,"kills":kills,"spent":spent,"time":time,"phase_time":phase_time,
		"walls":walls.duplicate(true),"people":residents,"jobs":_jobs.duplicate(true),"coins":coins,"locked_coins":locked,"patrol":patrol.snapshot()}

func _num(n: Variant, lo: float, hi: float, whole := false) -> bool:
	return (n is int or n is float) and n>=lo and n<=hi and (not whole or float(n)==floorf(n))

func _valid(data: Dictionary) -> bool:
	if not Patrol.valid(data.get("patrol",{})):
		return false
	if data.get("version",1) != 1 or not RIDER.has(data.get("hero")):
		return false
	if not _num(data.get("day"),1,cfg.nights.size(),true) or not _num(data.get("bell"),1,cfg.bell_hp,true):
		return false
	if not _num(data.get("gold"),0,cfg.capacity,true) or not _num(data.get("x"),Island.west,Island.east):
		return false
	for key in ["time","phase_time","kills","spent"]:
		if not _num(data.get(key,0),0,1000000000):
			return false
	for key in ["walls","jobs","people","coins"]:
		if not data.get(key) is Array:
			return false
	if data.walls.size()!=2 or data.people.size()>3 or data.jobs.size()>2:
		return false
	for x in data.coins:
		if not _num(x,Island.left,Island.right):
			return false
	var locked: Variant=data.get("locked_coins",[])
	if not locked is Array or locked.size()>data.coins.size():
		return false
	for index in locked:
		if not _num(index,0,data.coins.size()-1,true):
			return false
	var roles := []
	for a in data.people:
		if not a is Dictionary or a.get("kind") not in ["builder","archer"] or not _num(a.get("side"),-1,1,true) or a.side==0:
			return false
		var role: String = "builder" if a.kind=="builder" else "archer%d" % int(a.side)
		if role in roles or not _num(a.get("x"),Island.left,Island.right):
			return false
		roles.append(role)
	var pending := []
	for j in data.jobs:
		if not j is Dictionary or not _num(j.get("index"),0,1,true) or not j.get("repair") is bool:
			return false
		if int(j.index) in pending or "builder" not in roles or not _num(j.get("hits"),0,3,true) or not _num(j.get("elapsed"),0,0.89):
			return false
		pending.append(int(j.index))
	for i in 2:
		var w: Variant = data.walls[i]
		if not w is Dictionary or not _num(w.get("hp"),0,cfg.wall_hp,true):
			return false
		if w.get("anim") not in ["Survey","Frame","Whole","Cracked","Ruin"] or w.get("busy") != (i in pending):
			return false
	return true

func restore(data: Dictionary) -> bool:
	if not _valid(data):
		return false
	reset(data.hero)
	patrol.restore(data.get("patrol",{}))
	day = int(data.day)
	player.x = float(data.x)
	player.gold = int(data.gold)
	bell = int(data.bell)
	kills = int(data.get("kills",0))
	spent = int(data.get("spent",0))
	time = float(data.get("time",0))
	phase_time = float(data.get("phase_time",0))
	loot.clear()
	for x in data.coins:
		_coin(float(x))
	for index in data.get("locked_coins",[]):
		loot[int(index)].locked=true
	for i in 2:
		walls[i].hp = int(data.walls[i].hp)
		walls[i].anim = data.walls[i].anim
		walls[i].busy = data.walls[i].busy
	for a in data.people:
		_recruit(a.kind)
		var unit: Dictionary = people.back()
		unit.x = float(a.x)
		unit.dir = int(a.side)
		unit.side = unit.dir
		unit.take = 0.0
		unit.sprite = "04_Builder" if a.kind=="builder" else "03_Archer"
		unit.anim = "Idle"
	_jobs = data.jobs.duplicate(true)
	for job in _jobs:
		job.index = int(job.index)
		job.hits = int(job.hits)
	fx.clear()
	sounds.clear()
	return true

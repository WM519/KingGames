extends RefCounted
## Each optional coastal errand is independent of the town and the other shore.
const Island=preload("res://world/island.gd")
enum Stage { SEEK, CARRY, LIT }
var stages:Dictionary={-1:Stage.SEEK,1:Stage.SEEK}
var _lines:Dictionary={}
var return_fx:=0.0
var light_fx:=0.0
var lit_side:=0

func _init() -> void:
	for side in [-1,1]:
		_lines[side]={"gather":Island.site("gather",side),"rest":Island.site("rest",side),
			"beacon":Island.site("beacon",side),"rift":Island.rift(side)}

func advance(dt:float) -> void:
	return_fx=maxf(0,return_fx-dt)
	light_fx=maxf(0,light_fx-dt)

func count_lit() -> int:
	return int(stages[-1]==Stage.LIT)+int(stages[1]==Stage.LIT)

func outside(x:float) -> int:
	if x<_lines[-1].rift: return -1
	if x>_lines[1].rift: return 1
	return 0

func hint(side:int) -> Dictionary:
	var route:Dictionary=_lines[side]
	match stages[side]:
		Stage.SEEK:
			return {"text":"到%s采集%s" % [route.gather.name,route.gather.item],"x":route.gather.x}
		Stage.CARRY:
			return {"text":"带%s点亮%s的航灯" % [route.gather.item,route.beacon.name],"x":route.beacon.x}
		_:
			return {"text":"%s航灯已亮 · 可回城" % route.beacon.name,"x":route.beacon.x}

func action_at(p:Dictionary,phase:String,radius:float) -> Dictionary:
	var side:=outside(p.x)
	if side==0 or p.lost: return {}
	var route:Dictionary=_lines[side]
	var info:={"kind":"return","x":p.x,"index":side,"text":"借潮回城","cost":0,"block":""}
	if phase in ["night","dusk"]:
		return info
	if phase!="day": return {}
	for key in ["gather","rest","beacon"]:
		var stop:Dictionary=route[key]
		if absf(stop.x-p.x)>radius: continue
		info.x=stop.x
		info.kind=key
		match key:
			"gather":
				if stages[side]!=Stage.SEEK: return {}
				info.text="采集"+stop.item
			"rest":
				info.text="喂食坐骑"
				if p.stamina>=.99: info.block="坐骑体力充沛"
			"beacon":
				match stages[side]:
					Stage.SEEK: info.block="需要%s · 前往%s" % [route.gather.item,route.gather.name]
					Stage.CARRY: info.text="点亮航灯  +2 金"
					Stage.LIT: info.kind="return"
		return info
	return {}

func apply(sim,info:Dictionary) -> void:
	var p:Dictionary=sim.player
	var side:int=info.index
	var route:Dictionary=_lines[side]
	match info.kind:
		"gather":
			stages[side]=Stage.CARRY
			sim._sound("gather",p.x)
			sim._say("取得%s · 前往%s" % [route.gather.item,route.beacon.name])
		"beacon":
			stages[side]=Stage.LIT
			lit_side=side
			light_fx=1.2
			sim._sound("lantern",info.x)
			var amount:=mini(2,int(sim.cfg.capacity)-p.gold)
			if amount>0:
				p.gold+=amount
				sim.gold_received.emit(amount,Vector2(info.x,sim.G-68),false)
			for i in range(2-amount):
				sim._coin(info.x,sim.G-60,(1-2*i)*58.,0.32)
			var message:String="双岸灯火相连" if count_lit()==2 else route.beacon.name+"航灯已亮"
			sim._say(message+(" · 获得 2 金" if amount==2 else " · 余币落在灯下"),2.4)
		"rest":
			p.stamina=1.
			p.tired=false
			p.rest=2.005
			p.idle=-4.5
			p.brake=0.
			p.turn=0.
			sim._sound("graze",p.x)
			sim._say("坐骑已恢复体力",1.25)
		"return":
			# No elapsed game time is skipped and no coin can be collected en route.
			p.x=sim.home
			p.dir=-side
			p.turn=0.
			p.rest=0.
			p.toss=0.
			return_fx=.52
			sim._sound("return_tide",sim.home)
			sim._say("潮音引路 · 已回到高水城",1.5)
	sim._effect("Burst","Ward",p.x,sim.G-40)

func snapshot() -> Dictionary:
	return {"west":stages[-1],"east":stages[1]}

static func valid(data:Variant) -> bool:
	if not data is Dictionary: return false
	for key in ["west","east"]:
		var stage:Variant=data.get(key,0)
		if typeof(stage) not in [TYPE_INT,TYPE_FLOAT] or stage<0 or stage>Stage.LIT or float(stage)!=floorf(stage): return false
	return true

func restore(data:Dictionary) -> void:
	stages[-1]=int(data.get("west",0))
	stages[1]=int(data.get("east",0))

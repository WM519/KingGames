extends SceneTree
const Sim=preload("res://systems/sim.gd")
const Island=preload("res://world/island.gd")
const Vault=preload("res://core/storage.gd")
const DT:=1./60.
var vault:=Vault.new("user://qa/lanterns/"+str(Time.get_unix_time_from_system()))
var failed:=0
var checked:=0

func check(ok:bool,label:String) -> void:
	checked+=1
	if not ok:
		print("FAIL ",label)
		failed+=1

func go(s:Sim,stop:float) -> void:
	for i in 3500:
		if absf(stop-s.player.x)<2: return
		s.step(DT,signf(stop-s.player.x),true)
	check(false,"cannot reach "+str(stop))

func use(s:Sim,id:String) -> void:
	var target:=s.nearby()
	check(target.get("kind","")==id and target.get("block","")=="",id+" "+str(target))
	s.step(DT,0,false,true)

func circuit() -> bool:
	var s:=Sim.new()
	var old:=s.snapshot()
	old.erase("patrol")
	check(s.restore(old) and s.patrol.count_lit()==0,"legacy load")
	for side in [-1,1]:
		var start:=s.time
		var pick:=Island.site("gather",side)
		var mill:=Island.site("rest",side)
		var light:=Island.site("beacon",side)
		var edge:float=Island.west if side<0 else Island.east
		s.step(1.,side,true)
		check(absf(s.player.x-s.home-side*s.cfg.run_speed)<.01,"real gallop speed")
		go(s,pick.x)
		check(s.objective().x==pick.x,"seek ingredient")
		use(s,"gather")
		check(s.nearby().is_empty() and s.objective().x==light.x,"resource collected once")
		go(s,mill.x)
		s.step(.8)
		use(s,"rest")
		check(s.player.stamina==1 and not s.player.tired and s.player.anim=="Graze","mount refresh")
		go(s,light.x)
		var before:int=s.player.gold
		use(s,"beacon")
		check(s.patrol.stages[side]==2 and s.player.gold==before+2 and s.spent==0,"reward exactly once")
		go(s,edge)
		s.step(.05,side,true)
		check(s.player.x==edge and absf(Island.camera(edge)-(Island.left if side<0 else Island.right-864))<.0001,"true edge")
		check(vault.save_slot(1,s.snapshot()),"valid outer save")
		var copy:=Sim.new()
		check(copy.restore(vault.read_slot(1)) and copy.player.x==edge and copy.nearby().is_empty() and copy.patrol.stages[side]==2,"outer save reload")
		s=copy
		go(s,light.x)
		use(s,"return")
		check(s.player.x==s.home and s.player.gold==before+2 and s.patrol.return_fx>0,"return direct")
		print("Shore ",side," full route %.2f seconds" % (s.time-start))
	check(s.patrol.count_lit()==2 and s.player.gold==14 and s.nearby().kind=="bell","center after both routes")
	s.phase="dawn"
	s.step(3.1)
	check(s.day==2 and s.patrol.count_lit()==2 and s.player.gold==18,"dawn retains completed errands")
	var bad:=s.snapshot()
	bad.patrol.west=3
	check(not s.restore(bad) and s.day==2,"bad state rejected before reset")
	return true

func emergency() -> bool:
	var s:=Sim.new()
	s.player.x=Island.x("east_light")
	check(s.nearby().block.contains("盐晶"),"unlit lamp requires supply")
	s.day=2
	s.phase_time=s.cfg.day_seconds-.01
	s.step(.03)
	check(s.phase=="dusk","outside at dusk")
	s.player.lost=true
	check(s.nearby().is_empty(),"cannot escape without crown")
	s.player.lost=false
	use(s,"return")
	check(s.nearby().kind=="bell" and s.player.x==s.home,"dusk return without a lit lamp")
	s.step(s.cfg.dusk_seconds+.1)
	check(s.phase=="night" and not s.mobs.is_empty() and absf(s.mobs[0].x-Island.rift(-1))<12,"attacks still arrive at inner rifts")
	s.reset("Queen")
	s.loot.clear()
	s.player.x=Island.x("resin")
	use(s,"gather")
	s.player.gold=20
	s.player.x=Island.x("west_light")
	use(s,"beacon")
	s.step(1.)
	check(s.player.gold==20 and s.loot.size()==2,"overflow is still playable")
	return true

func payment() -> bool:
	var s:=Sim.new()
	s.loot.clear()
	s.player.x=s.forge
	s.player.gold=2
	use(s,"builder")
	s.step(.34)
	check(s.player.gold==1 and s.payment().count==1 and s.spent==0 and s.people.is_empty(),"escrow first coin")
	check(s.snapshot().gold==2 and s.snapshot().coins.is_empty(),"pending payment cannot leak through a checkpoint")
	s._recruit("builder")
	s.step(.45)
	check(s.payment().is_empty() and s.spent==0 and s.player.gold==2 and s.loot.is_empty(),"refund stale quote")
	s.reset("Queen")
	s.loot.clear()
	s.player.x=s.forge
	use(s,"builder")
	s.step(.34)
	s._wound(1)
	check(s.player.gold==2 and s.loot.size()==2 and s.people.is_empty() and s.spent==0,"refund before injury")
	s.reset("King")
	s.player.x=s.forge
	s.player.gold=2
	use(s,"builder")
	s.step(.54)
	check(s.player.gold==0 and s.payment().paid and s.spent==2 and s.people.size()==1,"commit at last coin")
	s.step(.60)
	check(s.payment().is_empty() and s.spent==2,"complete once")
	return true

func motion() -> bool:
	var s:=Sim.new()
	for hero in ["King","Queen"]:
		s.reset(hero)
		s.step(.4,-1.,true)
		s.step(.1,1.,true)
		check(s.player.anim=="Turn" and s.player.dir==1,"turn and move")
		s.step(.5,1.,true)
		check(s.player.anim=="Gallop","gallop resumes")
		s.step(.12)
		check(s.player.anim=="Stop","braking")
		s.step(2.7)
		check(s.player.anim=="Graze","graze after idle")
		s.step(DT,-1.,true)
		check(s.player.anim=="Turn","interrupt grazing")
	return true

func _initialize() -> void:
	if OS.get_cmdline_user_args().has("--negative-control"):
		check(false,"intentional negative control")
	else:
		for scenario in ["circuit","emergency","payment","motion"]:
			if OS.get_cmdline_user_args().size()>0 and not OS.get_cmdline_user_args().has(scenario): continue
			check(call(scenario)==true,"finished "+scenario)
	print("Patrol ",checked," checks, ",failed," failed")
	quit(1 if failed>0 or checked<1 else 0)

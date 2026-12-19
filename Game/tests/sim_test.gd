extends SceneTree
## Headless regression. Only the edge-case tests place units directly.
const Sim=preload("res://systems/sim.gd")
const Storage=preload("res://core/storage.gd")
const Atlas=preload("res://world/atlas.gd")
const Extensions=preload("res://core/extensions.gd")
var failed:=0
var passed:=0
var store:=Storage.new("user://qa/sim/"+str(Time.get_unix_time_from_system()))
var done:=0

func expect(condition:bool,desc:String) -> void:
	if condition:
		passed+=1
	else:
		failed+=1
		print("FAIL ",desc)

func travel(s,x:float) -> void:
	for n in 1200:
		if absf(s.player.x-x)<3:
			return
		s.step(1.0/60,signf(x-s.player.x),true)
	expect(false,"unreachable %d" % int(x))

func use(s,verb:String) -> void:
	var item: Dictionary=s.nearby()
	expect(item.get("kind","")==verb and item.get("block","")=="","expected %s at %.1f, got %s" % [verb,s.player.x,item])
	s.step(1.10,0,false,true)

func prepare(s) -> void:
	travel(s,1096)
	use(s,"builder")
	travel(s,640)
	use(s,"build")
	travel(s,1464)
	use(s,"archer")
	use(s,"archer")
	travel(s,1920)
	use(s,"build")
	travel(s,1280)
	s.step(9)
	expect(s.spent==10 and s.player.gold==0,"accounting")
	expect(s.walls[0].hp==7 and s.walls[1].hp==7 and s.people.size()==3,"prepared")
	expect(s.mobs.is_empty() and s.phase=="day","safe first day")

func campaign(hero:String,help:bool,extra:=false) -> bool:
	var s:=Sim.new()
	s.reset(hero)
	if extra: s.cfg.nights.append([[0,-1,"hook"]])
	prepare(s)
	for d in s.cfg.nights.size():
		if d>0:
			for wall in s.walls:
				if wall.hp<s.cfg.wall_hp:
					travel(s,wall.x)
					if s.nearby().block=="": use(s,"build" if wall.hp==0 else "repair")
			travel(s,1280)
			s.step(14.0)
		use(s,"bell")
		expect(s.phase=="dusk","dusk after interaction")
		for f in 6000:
			if s.phase in ["victory","defeat","day"]: break
			var axis:=0.0
			var skill:=false
			if help:
				var target:float=1850 if d!=1 else 700
				if s.player.lost:
					target=s.crown.x
				elif s.phase=="night":
					var closest:=10000.
					for enemy in s.mobs:
						if enemy.dead or enemy.flee: continue
						var dist:=absf(enemy.x-1280.)
						var priority:=dist+absf(enemy.x-s.player.x)*.36
						if priority<closest:
							closest=priority
							target=enemy.x-100.*enemy.side
						if absf(enemy.x-s.player.x)<198 and s.player.ward<=0: skill=true
				if absf(target-s.player.x)>10.:axis=signf(target-s.player.x)
			s.step(1./60,axis,true,false,skill)
			s.sounds.clear()
		print(hero," active=",help," night ",d+1," ",s.phase," kills ",s.kills," gold ",s.player.gold," bell ",s.bell," walls ",s.walls[0].hp,"/",s.walls[1].hp," ",s.reason)
		if s.phase=="defeat":return false
		if s.phase=="day" and not extra:
			expect(s.day==d+2,"day counter")
			var old_gold:int=s.player.gold
			expect(store.save_slot(1,s.snapshot()),"dawn write")
			var copy:=Sim.new()
			expect(copy.restore(store.read_slot(1)),"dawn import")
			expect(copy.restore(store.read_slot(1)) and copy.player.gold==old_gold and copy.day==s.day,"no repeated allowance")
			s=copy
	return s.phase=="victory"

func edges() -> void:
	var s:=Sim.new()
	s.step(100.0)
	expect(s.phase=="day","no tutorial timer")
	s.step(.2,0,false,true)
	expect(s.phase=="day","cannot ring too early")
	travel(s,1096)
	var balance:int=s.player.gold
	s.step(.53,0,false,true)
	expect(s.player.gold==balance-1 and s.spent==0 and s.snapshot().gold==balance,"first coin refundable until handoff")
	s._wound(-1)
	s.step(.4)
	expect(s.spent==0 and s.people.is_empty(),"purchase interrupt")
	s.reset("Queen")
	travel(s,1096)
	s.step(.4,0,false,true)
	s._recruit("builder")
	s.step(.7)
	expect(s.spent==0 and s.people.size()==1,"revalidate purchase")
	s.reset("King")
	travel(s,1096)
	s.step(.53,0,false,true)
	s.step(.011)
	expect(s.spent==2 and s.people.size()==1,"pay exactly at 540 ms")
	s.step(1.5,0,false,true)
	expect(s.spent==2 and s.people.size()==1,"no second withdrawal")
	travel(s,640)
	use(s,"build")
	s.step(6.0)
	s._damage_wall(0,3)
	use(s,"repair")
	s._damage_wall(0,7)
	s.step(10.0)
	expect(s.walls[0].hp==0 and s.walls[0].anim=="Ruin" and not s.walls[0].busy and s._jobs.is_empty(),"destruction during repair")
	s.reset("Queen")
	s.player.gold=0
	s._wound(-1)
	s.step(7.1)
	expect(s.phase=="defeat" and s.reason.contains("王冠"),"crown timeout")
	s.reset("King")
	s.player.gold=0
	s._wound(1)
	s.step(1.0)
	travel(s,s.crown.x)
	s.step(.1)
	expect(not s.player.lost and s.crown.is_empty(),"recover crown")
	s.reset("Queen")
	s._dusk()
	s.step(75)
	expect(s.phase=="defeat" and s.bell==0,"undefended bell")
	s.reset("King")
	s._spawn("hook",1)
	s.mobs[0].x=1390
	s.step(.01,0,false,false,true)
	var hp:int=s.mobs[0].hp
	s.step(.1,0,false,false,true)
	expect(hp==1 and s.mobs[0].hp==hp and s.player.ward>4,"knockback cooldown")
	s.reset("Queen")
	s._spawn("warden",1)
	s.mobs[0].x=1420
	s.step(.01,0,false,false,true)
	expect(s.mobs[0].slow>4 and s.mobs[0].hp==6,"frost")
	s.reset("King")
	s._recruit("archer")
	s.people[0].take=0.
	s.people[0].x=1821
	s._spawn("hook",1)
	s.mobs[0].x=2110
	s.step(.795)
	expect(s.arrows.is_empty(),"arrow not early")
	s.step(.085)
	expect(s.arrows.size()==1 and s.mobs[0].hp==3,"release before impact")
	s.step(.55)
	expect(s.arrows.is_empty() and s.mobs[0].hp==2,"one impact")
	s.reset("King")
	s.day=2
	s.step(90.2)
	expect(s.phase=="dusk","auto start at day 2")
	s.reset("Queen")
	s.player.gold=20
	s._coin(s.player.x)
	s.step(.11)
	expect(s.player.gold==20 and s.loot.size()==7,"overflow preserved")
	done+=1

func compatibility() -> void:
	var s:=Sim.new()
	var mod:=Extensions.new()
	expect(mod.menu(false).size()==3 and mod.menu(true).size()==4,"no hidden menu gaps")
	for key in mod.flags:
		expect(mod.flags[key]==(key=="classic"),"default toggles "+key)
	for k in mod.flags: mod.flags[k]=true
	expect(mod.menu(false).size()==3,"missing provider")
	mod.register_handler("academy",func(): pass)
	expect(mod.menu(false).size()==4,"provider opt-in")
	mod.flags.learning=false
	expect(mod.menu(false).size()==3,"provider disabled")
	for sig in ["request_quiz","quiz_started","quiz_completed","quiz_cancelled","learning_progress_updated","reward_requested","reward_granted"]:
		expect(mod.has_signal(sig),"contract "+sig)
	var sites:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/sites.json"))
	var reserved:=0
	for p in sites.sites:
		if p.kind=="reserve":
			s.player.x=p.x
			expect(s.nearby().is_empty() and Atlas.SHEETS.has(p.fallback),"decoration "+p.id)
			reserved+=1
	expect(reserved==2,"site count")
	s.reset("King")
	var old:=s.snapshot()
	old.erase("version")
	expect(store._store(store._slot(2),old),"write legacy format")
	expect(s.restore(store.read_slot(2)),"older no-learning data")
	expect(store.save_slot(2,s.snapshot()),"rewrite old")
	s.reset("Queen")
	expect(store.save_slot(2,s.snapshot()),"second save")
	var path:String=store._path(store._slot(2))
	var file:=FileAccess.open(path,FileAccess.WRITE)
	file.store_string("{")
	file.close()
	expect(store.read_slot(2).get("hero")=="King","damaged current -> backup")
	var dummy:={"schema":99}
	store._store(store._slot(3),dummy)
	expect(not store.save_slot(3,old) and store._read(store._path(store._slot(3))).get("schema")==99,"newer schema protected")
	expect(store.save_settings({"mix":{"UI":0.25}}) and store.load_settings().mix.UI==0.25,"settings roundtrip")
	expect(not DirAccess.dir_exists_absolute(store.root.path_join("learning")),"no learning storage dependency")
	done+=1

func _initialize() -> void:
	edges()
	compatibility()
	if not OS.get_cmdline_user_args().has("--core-only"):
		for hero in ["King","Queen"]:
			expect(campaign(hero,true),"three nights with "+hero)
		expect(campaign("King",true,true),"fourth night from data")
		print("Passive trial won: ",campaign("King",false))
	expect(done==2,"all edge scenarios ran")
	if OS.get_cmdline_user_args().has("--negative-control"):
		expect(false,"deliberate test-runner failure")
	print("Simulation checks: ",passed," passed, ",failed," failed")
	quit(1 if failed>0 else 0)

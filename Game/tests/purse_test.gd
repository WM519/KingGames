extends SceneTree
## All persisted tests use a disposable profile, never the player's slots or options.
const Island=preload("res://world/island.gd")
const Sim=preload("res://systems/sim.gd")
const Session=preload("res://core/session.gd")
const Storage=preload("res://core/storage.gd")
const Purse=preload("res://ui/purse.gd")
const Atlas=preload("res://world/atlas.gd")
const DT:=1./60
var vault:=Storage.new("user://qa/purse/"+str(Time.get_unix_time_from_system()))
var passed:=0
var failed:=0
var game
var total_received:=0

func check(ok:bool,label:String) -> void:
	if ok: passed+=1
	else:
		failed+=1
		print("FAIL ",label)

func _initialize() -> void:
	_run.call_deferred()

func _credited(amount:int,_pos:Vector2,_dawn:bool) -> void:
	total_received+=amount

func coins() -> void:
	var s:=Sim.new()
	s.gold_received.connect(_credited)
	var bag:=Purse.new()
	check(bag.SLOTS.size()==s.cfg.capacity and bag.DIES.size()==s.cfg.capacity,"20 individually placed coins")
	for hero in ["King","Queen"]:
		for dir in [-1,1]:
			s.reset(hero)
			s.loot.clear()
			s.player.dir=dir
			var balance:=int(s.player.gold)
			var initial:=total_received
			s.step(.14,0,false,false,false,true)
			check(s.player.gold==balance-1 and s.spent==0 and s.loot.size()==1,"single edge despite slow frame")
			var coin:Dictionary=s.loot[0]
			var site:float=coin.land_x
			check(coin.air and (coin.x-s.player.x)*dir>18 and coin.y<Sim.G-60,"arc faces "+str(dir))
			var airborne:=Sim.new()
			check(airborne.restore(s.snapshot()) and airborne.loot.size()==1 and airborne.loot[0].x==site,"one landing across serialized flight")
			s.step(.54)
			check(coin.air and coin.y<Sim.G-6 and coin.bounced,"short bounce")
			s.step(50.0)
			check(s.player.gold==balance-1 and not coin.air and coin.x==site and is_equal_approx(coin.y,Sim.G-6),"persistent coin")
			check(vault.save_slot(1,s.snapshot()),"store dropped coin")
			s.reset("King")
			check(s.restore(vault.read_slot(1)) and s.player.hero==hero and s.loot.size()==1 and s.loot[0].x==site,"visible after reload")
			s.step(.47,dir)
			s.step(1.0)
			check(s.loot.is_empty() and s.player.gold==balance and total_received==initial+1,"one pickup after walking over")
			check(s.spent==0 and s.people.is_empty(),"free drop does not purchase")
			s.reset(hero)
			s.loot.clear()
			s.player.x=Island.west if dir==-1 else Island.east
			s.player.dir=dir
			s.step(2.,dir,true,false,false,true)
			check(s.player.gold==balance-1 and s.loot.size()==1 and s.loot[0].locked,"edge no immediate pickup")
			check(s.loot[0].x>=Island.coin_west and s.loot[0].x<=Island.coin_east and s.player.anim=="Idle","edge within bounds")
			var edge_save:=s.snapshot()
			check(vault.save_slot(1,edge_save) and s.restore(vault.read_slot(1)),"edge save roundtrip")
			s.step(1.)
			check(s.loot.size()==1 and s.player.gold==balance-1,"lock survives reload")
			s.step(.40,-dir)
			s.step(.40,dir)
			check(s.loot.is_empty() and s.player.gold==balance,"leave and return")
			edge_save.locked_coins=[1]
			check(not s.restore(edge_save),"invalid lock rejected")
			edge_save.erase("locked_coins")
			check(s.restore(edge_save),"0.1.0 coin array")
			s.reset(hero)
			s.loot.clear()
			s.step(.94,dir,true,false,false,true)
			check(s.loot.size()==1 and s.player.gold==balance-1 and s.player.anim=="Gallop","throw at speed")
			s.step(.55,-dir,true)
			check(s.loot.is_empty() and s.player.gold==balance,"recover after galloping back")
	s.reset("King")
	s.loot.clear()
	for n in 6:
		s.step(.1,0,false,false,false,true)
	s.step(1.)
	var sites:={}
	for c in s.loot:
		sites[c.x]=true
	check(s.player.gold==0 and s.loot.size()==4 and sites.size()==4,"rapid tosses spread and stop at zero")
	s.step(.65,-1,true)
	check(s.player.gold==4 and s.loot.is_empty(),"all active drops collectible")
	s.reset("King")
	s.loot.clear()
	s.player.x=s.forge
	var start:=total_received
	s.step(.21,0,false,true,false,true)
	s.step(.45,0,false,false,false,true)
	check(s.spent==2 and s.player.gold==2 and s.loot.size()==1 and s.loot[0].has("target"),"only payment during interaction")
	s.step(.78)
	check(s.loot.is_empty() and total_received==start,"offer is not loot")
	s.reset("Queen")
	s.loot.clear()
	s.player.gold=20
	s._coin(s.player.x)
	s.step(.2)
	check(s.loot.size()==1 and total_received==start,"over-capacity stays on road")
	s.player.gold=19
	s.step(.02)
	check(s.player.gold==20 and total_received==start+1,"newly available capacity")
	s._wound(-1)
	s.step(.10,0,false,false,false,true)
	check(s.player.gold==18 and s.loot.size()==2,"injury has priority")
	s.reset("Queen")
	s.loot.clear()
	s.step(1.,0,false,false,false,true)
	s._spawn("thief",-1)
	s.mobs[0].x=s.loot[0].x
	s.step(.03)
	check(s.mobs[0].flee and s.loot.is_empty() and s.player.gold==3 and total_received==start+1,"thief takes drop without credit")
	s.reset("Queen")
	s.loot.clear()
	s.player.gold=0
	s._wound(1)
	s.step(1.)
	s.player.x=s.crown.x
	s.step(.04)
	check(not s.player.lost and total_received==start+1,"crown recovery does not produce coin")
	s.reset("King")
	s.loot.clear()
	s.step(.1,0,false,false,false,true)
	s.phase="dawn"
	s.step(3.1,0,false,false,false,true)
	check(s.day==2 and s.player.gold==7 and s.loot.size()==1 and total_received==start+5,"dawn keeps dropped gold and awards income once")
	s.player.gold=19
	s._sunrise()
	check(s.player.gold==20 and total_received==start+6,"dawn only animates available room")
	s._end(true,"done")
	s.step(.6,0,false,false,false,true)
	check(s.player.gold==20,"outcome takes no drop input")

func purse() -> void:
	var p:=Purse.new()
	p.reset(0)
	p.collect(20,Vector2(430,354),false)
	var number:=0
	var visible:=0
	var distinct:=true
	for i in range(180):
		var arrived:=p.advance(DT,20)
		if arrived>1 or p.settled<visible or p.settled+p.flights.size()!=20:
			distinct=false
		number+=arrived
		visible=p.settled
	check(distinct and number==20 and visible==20 and p.flights.is_empty(),"burst of 20 has 20 spaced landings")
	p.advance(DT,9)
	check(p.settled==9,"spending immediately lowers level")
	p.collect(2,Vector2(438,356),false)
	p.advance(.15,11)
	check(p.settled==9 and p.flights.size()==2,"flying coins not double drawn")
	p.advance(DT,1)
	check(p.settled==0 and p.flights.size()==1,"spending unlanded money never creates negative stack")
	p.advance(1.,1)
	check(p.settled==1 and p.flights.is_empty(),"cancelled coins never reappear")
	p.collect(4,Vector2.ZERO,true)
	p.advance(.61,5)
	check(p.settled==5,"local arrival for dawn and reduced effects")
	p.collect(2,Vector2.ZERO,true)
	p.reset(12)
	check(p.settled==12 and p.flights.is_empty() and p._impact==0,"new game never inherits previous animations")
	for hero in ["King","Queen"]:
		for tag in ["Gallop","BareRun","Toss"]:
			var id:String=hero+"_Ride"
			check(Atlas.SHEETS[id][5][tag][1].size()==(6 if tag=="Toss" else 16) and Atlas.pivot(id)==Vector2(56,84),"ride and hand artwork "+hero+tag)

func open_game() -> void:
	game=Session.new()
	game.store=vault
	root.add_child(game)
	game._validation=true

func send_press(code:int,pad:=false,down:=true,echo:=false) -> void:
	var e:InputEvent
	if pad:
		e=InputEventJoypadButton.new()
		e.button_index=code
	else:
		e=InputEventKey.new()
		e.keycode=code
		e.physical_keycode=code
		e.echo=echo
	e.pressed=down
	Input.parse_input_event(e)
	await physics_frame
	await process_frame

func tap(code:int,pad:=false) -> void:
	await send_press(code,pad)
	await send_press(code,pad,false)

func controls() -> void:
	open_game()
	await process_frame
	game.slot=2
	game._start("King")
	game.sim.loot.clear()
	check(game.options.coin_scale==150 and game.world.coin_scale==1.5,"initial scale")
	await send_press(KEY_Q)
	await send_press(KEY_Q,false,true,true)
	for n in 6: await physics_frame
	await send_press(KEY_Q,false,false)
	check(game.sim.player.gold==3 and game.sim.loot.size()==1,"Q hold and echo toss only once")
	await tap(JOY_BUTTON_Y,true)
	check(game.sim.player.gold==2 and game.gamepad and game.control_name("drop")=="Y","controller Y")
	await tap(KEY_ESCAPE)
	var elapsed:float=game.sim.time
	await tap(KEY_Q)
	await tap(JOY_BUTTON_Y,true)
	check(game.sim.time==elapsed and game.sim.player.gold==2,"paused drop ignored")
	game.action("options")
	var slider:HSlider=game.ui._coin_slider
	slider.grab_focus()
	await tap(KEY_HOME)
	check(game.options.coin_scale==75 and game.world.coin_scale==.75,"keyboard slider at minimum")
	var pos:=slider.get_global_rect().end-Vector2(3,12)
	for down in [true,false]:
		var e:=InputEventMouseButton.new()
		e.position=pos
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=down
		root.push_input(e,true)
		await process_frame
	check(game.options.coin_scale==250,"mouse slider at upper limit")
	slider.value=150
	check(game.options.coin_scale==150 and game.world.coin_scale==1.5,"one middle size")
	game.action("keys")
	game.action("drop")
	await tap(KEY_C)
	check(game.options.keys.drop==KEY_C,"drop rebind")
	game.action("back")
	game.action("back")
	game.action("return")
	await tap(KEY_Q)
	check(game.sim.player.gold==2,"old drop key disabled")
	await tap(KEY_C)
	check(game.sim.player.gold==1,"custom binding active")
	game.sim._coin(game.sim.player.x)
	await physics_frame
	await physics_frame
	var p=game.ui.purse
	check(game.sim.player.gold==2 and p.flights.size()==1 and p.settled==1,"credit from physics")
	game.action("pause")
	var age:float=p.flights[0].age
	for i in 6: await physics_frame
	check(p.flights[0].age==age and p.settled==1,"pause freezes flight")
	game.action("return")
	game.tick(.92,0,false,false,false)
	check(p.settled==2 and p.flights.is_empty() and game.audio.missing.is_empty(),"settle and SFX")
	game.sim._coin(game.sim.player.x)
	game.tick(DT,0,false,false,false)
	game.action("pause")
	game.action("retry")
	game.action("confirm")
	check(game.ui.purse.settled==4 and game.ui.purse.flights.is_empty() and game.sim.loot.size()==6,"restart resets both presentations")
	game.queue_free()
	await process_frame
	await process_frame
	open_game()
	check(game.options.coin_scale==150 and game.world.coin_scale==1.5 and game.options.keys.drop==KEY_C,"restart restores settings")
	game.queue_free()
	await process_frame
	await process_frame
	var old:=Session.KEYS.duplicate()
	old.erase("drop")
	old.erase("map")
	old.east=KEY_M
	old.west=KEY_Q
	old.pulse=KEY_G
	check(vault.save_settings({"keys":old,"coin_scale":250}),"old preferences saved")
	open_game()
	check(game.options.keys.west==KEY_Q and game.options.keys.pulse==KEY_G and game.options.keys.drop==KEY_R,"legacy Q and G remain assigned")
	check(game.world.coin_scale==2.50 and game.options.keys.east==KEY_M and game.options.keys.map==KEY_F,"legacy M preserved with unique fallback")
	game.queue_free()
	await process_frame
	await process_frame

func _run() -> void:
	coins()
	purse()
	await controls()
	print("Purse and drop checks: ",passed," passed, ",failed," failed")
	quit(1 if failed>0 else 0)

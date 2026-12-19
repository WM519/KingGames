extends SceneTree
## A continuous 60 Hz play session. No forced positions, income, clock jumps or state edits.
## Use --write-movie <directory>/shores.png --fixed-fps 60 -s res://tests/coast_demo.gd
const Session=preload("res://core/session.gd")
const Vault=preload("res://core/storage.gd")
const Island=preload("res://world/island.gd")
const DT:=1./60.
var game:Session
var frames:=0
var failures:=0
var recording:=false

func _initialize() -> void:
	recording=OS.has_feature("movie") or OS.get_cmdline_user_args().has("--record")
	_run.call_deferred()

func check(ok:bool,title:String) -> void:
	if not ok:
		failures+=1
		print("FAIL ",title," frame ",frames," at ",game.sim.player.x)
	else:
		print("Pass ",title," frame ",frames)

func frame(axis:=0.,act:=false,drop:=false) -> void:
	if game.ui.screen=="playing": game.tick(DT,axis,true,act,false,drop)
	frames+=1
	if recording or frames%32==0: await process_frame

func hold(seconds:float) -> void:
	for i in roundi(60*seconds):
		await frame()

func ride(x:float) -> void:
	var s:=game.sim
	var side:=signf(x-s.player.x)
	for i in 1800:
		if (x-s.player.x)*side<2.: return
		await frame(side)
	check(false,"destination "+str(x))

func use(kind:String,rest:float) -> void:
	var target:=game.sim.nearby()
	check(target.get("kind","")==kind and target.get("block","?")=="",kind)
	await frame(0.,true)
	await hold(rest)

func route(side:int) -> void:
	var s:=game.sim
	var key:="west_route" if side<0 else "east_route"
	game.action("chart")
	await hold(1.3)
	for item in game.ui.buttons:
		if item.name==key: item.grab_focus()
	await hold(.48)
	game.action(key)
	await hold(.25)
	await ride(s.forge+36 if side<0 else s.bowyer-36)
	await use("builder" if side<0 else "archer",1.23)
	if side>0: await use("archer",1.23)
	await ride(Island.wall(side)-side*34)
	await use("build",1.4)
	await ride(Island.site("gather",side).x-side*58)
	await hold(.43)
	await use("gather",.94)
	await ride(Island.site("rest",side).x-side*39)
	await hold(.28)
	await use("rest",1.52)
	check(s.player.stamina==1. and s.player.anim=="Graze","feeding restores stamina")
	await ride(Island.site("beacon",side).x-side*44)
	await hold(.43)
	var before:int=s.player.gold
	await use("beacon",2.25)
	check(s.player.gold==before+2 and game.ui.purse.settled==s.player.gold and game.route==0,"lamp income")
	await use("return",.1)
	check(s.player.x==s.home and game.world._current.y==Island.camera(s.home),"instant return")
	await hold(1.28)

func _run() -> void:
	game=Session.new()
	game.store=Vault.new("user://qa/coast_demo/"+str(Time.get_unix_time_from_system()))
	root.add_child(game)
	game._validation=true
	game.set_physics_process(false)
	game.action("new")
	game.action("slot1")
	game.action("Queen")
	await hold(1.9)
	await route(-1)
	await route(1)
	var s:=game.sim
	check(s.patrol.count_lit()==2 and s.spent==10 and s.player.gold==4 and s._secure()==2,"both shores and defences")
	check(s.time<90. and game.audio.missing.is_empty(),"within a single day, every cue bound")
	game.action("chart")
	await hold(2.12)
	game.action("return")
	await hold(.48)
	await use("bell",2.8)
	check(s.phase=="dusk","ring to defend")
	print("Coast demo success=",failures==0," frames ",frames," viewport ",root.size)
	game.audio.shutdown()
	await create_timer(.2).timeout
	quit(0 if failures==0 else 1)

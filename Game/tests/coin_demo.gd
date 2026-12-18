extends SceneTree
## A playable route for a fixed 60 fps movie. All coins come from the initial wallet or road.
const Session=preload("res://core/session.gd")
const Vault=preload("res://core/storage.gd")
var game
var frames:=0
var valid:=true
const DT:=1./60

func _initialize() -> void:
	_run.call_deferred()

func wait_for(count:int) -> void:
	for n in count:
		if game.ui.screen=="playing":
			game.tick(DT,0,false,false,false)
		frames+=1
		await process_frame

func toss() -> void:
	game.tick(DT,0,false,false,false,true)
	frames+=1
	await process_frame

func ride(to:float,fast:bool,throw_at:=0.0) -> void:
	var dir:=signf(to-game.sim.player.x)
	var throw_once:=throw_at!=0
	for i in 850:
		if dir*(to-game.sim.player.x)<=1: return
		var drop:bool=throw_once and dir*(game.sim.player.x-throw_at)>=0
		if drop: throw_once=false
		game.tick(DT,dir,fast,false,false,drop)
		frames+=1
		await process_frame
	valid=false
	print("FAIL destination ",to)

func check(amount:int) -> void:
	var ok:bool=game.sim.player.gold==amount and game.ui.purse.settled==amount and game.sim.loot.size()==10-amount and game.sim.spent==0
	valid=valid and ok
	print("frame ",frames," expected ",amount," purse ",game.ui.purse.settled," on road ",game.sim.loot.size()," ok ",ok)

func _run() -> void:
	game=Session.new()
	game.store=Vault.new("user://qa/coin_movie/"+str(Time.get_unix_time_from_system()))
	root.add_child(game)
	game._validation=true
	game.set_physics_process(false)
	game._start("King")
	await wait_for(40)
	for n in 4:
		await toss()
		await wait_for(32)
	await wait_for(55)
	check(0)
	await ride(1128,false)
	await wait_for(39)
	check(5)
	await ride(550,true)
	await wait_for(55)
	check(7)
	game.action("pause")
	await wait_for(22)
	game.action("options")
	var slider:HSlider=game.ui._coin_slider
	slider.grab_focus()
	await wait_for(41)
	for v in [125,100,75,100,125,150,175,200,225,250,225,200]:
		slider.value=v
		await wait_for(30 if v in [75,250] else 6)
	await wait_for(33)
	game.action("back")
	await wait_for(15)
	game.action("return")
	await wait_for(30)
	await ride(2010,true)
	await wait_for(45)
	check(10)
	await ride(2300,true,2050)
	await wait_for(46)
	check(9)
	await ride(2050,false)
	await wait_for(90)
	check(10)
	valid=valid and game.audio.missing.is_empty()
	print("Coin demo success=",valid," frames ",frames," viewport ",root.size)
	game.audio.clear_voices()
	game.audio.shutdown()
	await create_timer(.2).timeout
	quit(0 if valid else 1)

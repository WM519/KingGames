extends SceneTree
## Reproducible player route for an engine capture or a no-window integration test.
## The world, music, normal saves and HUD are the same as in the menu-started run.
const Session=preload("res://core/session.gd")
const Vault=preload("res://core/storage.gd")
var game
var result:=true
var hero:="Queen"
var recording:=false
var visit_light:=false
var frames:=0
var worst:=0
var start_msec:=0
var hits:=0
var events:Dictionary={}
var route_error:=false
var screenshot_count:=0

func _initialize() -> void:
	recording=OS.get_cmdline_user_args().has("--record")
	if OS.get_cmdline_user_args().has("--king"):hero="King"
	visit_light=OS.get_cmdline_user_args().has("--coast")
	_run.call_deferred()

func uncover() -> void:
	frames+=1
	if not recording and frames%12!=0:
		return
	await process_frame

func wait_frames(n:int) -> void:
	for i in n:
		await process_frame

func _drive(dir:float,fire:=false,use:=false) -> void:
	game.tick(1./30,dir,true,use,fire)
	var s=game.sim
	for unit in s.mobs:
		if unit.attack:events[unit.kind]=true
	for fx in s.fx:
		events[fx.sprite]=true
	if not s.arrows.is_empty(): events["arrow"]=true
	if s.player.lost: events["lost"]=true
	await uncover()

func coast(dest:float) -> void:
	for i in 720:
		if absf(game.sim.player.x-dest)<4: return
		await _drive(signf(dest-game.sim.player.x))
	route_error=true
	print("FAIL route ",dest)

func hold(seconds:float) -> void:
	for i in roundi(seconds*30):
		await _drive(0)

func act() -> void:
	var o:Dictionary=game.sim.nearby()
	if o.get("block","absent")!="":
		print("FAIL purchase ",o)
		route_error=true
	await _drive(0,false,true)
	await hold(1.1)

func excursion() -> void:
	var s=game.sim
	game.action("chart")
	game.action("east_route")
	for spot in ["gather","rest","beacon"]:
		await coast(s.Island.site(spot,1).x)
		await act()
	if s.patrol.count_lit()!=1 or s.player.gold!=9 or game.route!=0:
		route_error=true
		print("FAIL east lamp ",s.patrol.snapshot()," gold ",s.player.gold)
	await act()
	if s.player.x!=s.home or game.world._current.y!=s.Island.camera(s.home):
		route_error=true
		print("FAIL return camera")
	print("Returned from White Sail Harbour, gold=",s.player.gold)

func prepare() -> void:
	await coast(1096)
	await act()
	await coast(640)
	await act()
	await hold(3.35 if recording else .35)
	await coast(1464)
	await act()
	await act()
	await coast(1920)
	await act()
	await coast(1280)
	await hold(1.4)

func night(d:int) -> void:
	var s=game.sim
	while not s._jobs.is_empty() and s.phase=="day" and s.phase_time<120:
		await _drive(0)
	await act()
	for i in 2700:
		if s.phase in ["day","defeat","victory"]:break
		var dest:float=1850 if d!=2 else 700
		var skill:=false
		if s.player.lost:dest=s.crown.x
		elif s.phase=="night":
			var closest:=10000.
			for e in s.mobs:
				if e.dead or e.flee:continue
				var v:=absf(e.x-1280.)+absf(e.x-s.player.x)*0.36
				if v<closest:
					closest=v
					dest=e.x-e.side*100.
				if absf(e.x-s.player.x)<198 and s.player.ward<=0:skill=true
		var axis:=0.0 if absf(dest-s.player.x)<10 else signf(dest-s.player.x)
		await _drive(axis,skill)

func _run() -> void:
	start_msec=Time.get_ticks_msec()
	game=Session.new()
	game.store=Vault.new("user://qa/ride/"+str(Time.get_unix_time_from_system()))
	root.add_child(game)
	game._validation=true
	game.set_physics_process(false)
	if recording:await wait_frames(64)
	game.action("new")
	if recording:await wait_frames(21)
	game.action("slot1")
	if hero=="Queen":game.ui.buttons[1].grab_focus()
	if recording:await wait_frames(50)
	game.action(hero)
	await hold(.72)
	if visit_light:
		var old:Dictionary=game.store.read_slot(1)
		old.erase("patrol")
		if not game.store.save_slot(1,old):
			result=false
		game._home()
		game.action("continue")
		game.action("slot1")
		if game.sim.patrol.count_lit()!=0: result=false
		await excursion()
	await prepare()
	for d in [1,2,3]:
		if d>1:
			var s=game.sim
			for wall in s.walls:
				if wall.hp<s.cfg.wall_hp:
					await coast(wall.x)
					if s.nearby().block=="": await act()
			await coast(1280)
		await night(d)
		var s=game.sim
		print("Completed night ",d," phase=",s.phase," kills=",s.kills," coins=",s.player.gold," bell=",s.bell)
		if d<3:
			if s.phase!="day" or s.day!=d+1 or game.store.read_slot(1).get("day")!=s.day:
				result=false
				break
			if not recording:
				var balance:int=s.player.gold
				game.action("pause")
				game.action("retry")
				game.action("confirm")
				if game.sim.player.gold!=balance or game.sim.patrol.count_lit()!=int(visit_light):
					result=false
			else:
				await hold(1.7)
		else:
			result=result and s.phase=="victory"
			for i in 30:
				game._physics_process(1./30)
				await uncover()
			if recording:await wait_frames(72)
			result=result and game.ui.screen=="victory"
	result=result and not route_error and game.audio.missing.is_empty() and events.has("Wave") and events.has("arrow")
	print("Playthrough ",hero," success=",result," frames=",frames," real ms=",Time.get_ticks_msec()-start_msec," events=",events)
	game.audio.shutdown()
	await wait_frames(7)
	quit(0 if result else 1)

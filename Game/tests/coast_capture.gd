extends SceneTree
## Capture the actual viewport, with distinct minimum / maximum / midpoint checks.
const Session=preload("res://core/session.gd")
const Storage=preload("res://core/storage.gd")
const Island=preload("res://world/island.gd")
var game:Session
var out:=ProjectSettings.globalize_path("res://../Builds/QA/v012/")
var failures:=0
var selected:=OS.get_cmdline_user_args()

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	_capture.call_deferred()

func need(group:String) -> bool:
	return selected.is_empty() or group in selected

func snap(id:String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	if im==null or im.save_png(out+id+".png")!=OK:
		print("FAIL snapshot ",id)
		failures+=1
	for item in game.ui._menu_controls.get_children():
		if not Rect2(0,0,864,486).encloses(item.get_global_rect()):
			print("FAIL clipped ",item.name)
			failures+=1
	print(id," ",im.get_size())

func place(x:float,dir:int) -> void:
	var s:=game.sim
	s.player.x=x
	s.player.dir=dir
	game.toast=""
	s.notice=""
	game.world.present(s,0)

func settings(coin:int,hud:int) -> void:
	game._pause()
	game.action("options")
	game.ui._coin_slider.value=coin
	game.ui._hud_slider.value=hud
	game.ui._coin_slider.grab_focus()
	if need("options"):
		await snap("options_"+str(coin))
	game.action("back")
	game.action("return")

func _capture() -> void:
	game=Session.new()
	game.store=Storage.new("user://qa/shore_capture/"+str(Time.get_unix_time_from_system()))
	root.add_child(game)
	game._validation=true
	game.set_physics_process(false)
	game.set_process(false)
	game.audio.silent=true
	var s
	if need("west") or need("options"):
		game._start("King")
		s=game.sim
		await settings(75,85)
		if need("west"):
			place(Island.west,1)
			s._coin(Island.west+77)
			await snap("cape")
	if need("east") or need("options"):
		game._start("Queen")
		s=game.sim
		await settings(250,115)
		if need("east"):
			place(Island.east,-1)
			s._coin(Island.east-77)
			await snap("port")
	if need("center") or need("options"):
		game._start("King")
		s=game.sim
		await settings(150,100)
		if need("center"):
			place(s.home,-1)
			await snap("day")
	if need("chart"):
		game._start("Queen")
		game.action("chart")
		await snap("chart")
		game.action("east_route")
		game.sim.patrol.stages[-1]=2
		game.sim.patrol.stages[1]=1
		place(Island.site("rest",1).x,1)
		game.action("chart")
		await snap("chart_route")
		game.action("return")
	if need("payment"):
		game._start("King")
		s=game.sim
		place(s.forge,-1)
		game.tick(.67,0,false,true,false)
		game.world.present(s,0)
		await snap("payment")
	if need("detail"):
		game._start("Queen")
		s=game.sim
		for side in [-1,1]:
			place(Island.site("gather",side).x-side*63,side)
			await snap("resin" if side<0 else "crystal")
			place(Island.site("rest",side).x,side)
			s.player.stamina=.6
			await snap("mill" if side<0 else "windmill")
		s.phase="night"
		place(Island.rift(-1)+136,-1)
		await snap("rift")
	if need("keys"):
		game._pause()
		game.action("options")
		game.action("keys")
		await snap("keys")
	if not game.audio.missing.is_empty():
		print("FAIL audio ",game.audio.missing)
		failures+=1
	game.audio.shutdown()
	game.queue_free()
	await create_timer(.3).timeout
	print("Capture failures ",failures)
	quit(int(failures!=0))

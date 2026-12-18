extends SceneTree
## Capture actual viewport renders. No inputs or writes to a player's regular progress.
const Session = preload("res://core/session.gd")
var game
var output: String = ProjectSettings.globalize_path("res://../Builds/QA/")
var prefix: String
var failures:=0

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(output)
	_run.call_deferred()

func snap(label:String) -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	var place:=output+prefix+label+".png"
	if img==null or img.save_png(place)!=OK:
		failures+=1
		return
	print(label," ",img.get_size())
	for button in game.ui.buttons:
		if not Rect2(0,0,864,486).encloses(button.get_global_rect()):
			failures+=1
			print("Outside canvas: ", button.name)

func go(x:float) -> void:
	var s=game.sim
	for j in 900:
		if absf(s.player.x-x)<3: break
		game.tick(1./60,signf(x-s.player.x),true,false,false)
	s.sounds.clear()
	game.world.present(s,0)

func pay() -> void:
	game.tick(1.16,0,false,true,false)

func _run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--size="):
			var parts:=arg.trim_prefix("--size=").split("x")
			root.size=Vector2i(int(parts[0]),int(parts[1]))
			await process_frame
			await process_frame
			if root.size!=Vector2i(int(parts[0]),int(parts[1])):
				print("FAIL unexpected viewport ",root.size)
				failures+=1
	game=Session.new()
	game.store=preload("res://core/storage.gd").new("user://qa/preview/"+str(Time.get_ticks_usec()))
	root.add_child(game)
	game.set_physics_process(false)
	game._validation=true
	prefix=str(root.size.x)+"_"
	await snap("title")
	game.action("options")
	await snap("options")
	game.action("keys")
	await snap("keys")
	game.action("back")
	game.action("back")
	game.action("new")
	await snap("save")
	game.action("slot1")
	await snap("heroes")
	game.action("King")
	await snap("game")
	game.toast=""
	go(1096)
	await snap("recruit")
	pay()
	go(640)
	pay()
	game.tick(3.35,0,false,false,false)
	await snap("build")
	go(1464)
	pay()
	pay()
	go(1920)
	pay()
	game.tick(8.,0,false,false,false)
	go(1280)
	game.tick(3.,0,false,false,false)
	await snap("ready")
	pay()
	game.tick(1.5,0,false,false,false)
	await snap("dusk")
	go(1875)
	game.tick(5.9,0,false,false,false)
	await snap("night")
	game.tick(.08,0,false,false,true)
	await snap("spell")
	game.action("pause")
	await snap("pause")
	game.action("return")
	game.sim._end(true,"守潮成功，王冠与潮钟安然无恙")
	game.ui.show_page("victory")
	await snap("win_panel")
	game._home()
	await snap("resume")
	game.audio.clear_voices()
	game.audio.shutdown()
	game.queue_free()
	await create_timer(.35).timeout
	print("Render checks failed ",failures)
	quit(1 if failures else 0)

extends SceneTree
## Native renderer checks. Supply -- --size=1920x1080, or run headless for motion math.
const Island=preload("res://world/island.gd")
const Session=preload("res://core/session.gd")
const Vault=preload("res://core/storage.gd")
const DT:=1./60
var game
var target:=ProjectSettings.globalize_path("res://../Builds/QA/riding/")
var images:=DisplayServer.get_name()!="headless"
var failed:=0
var checked:=0
var captures:=0
var scale_factor:=1.0

func _initialize() -> void:
	_run.call_deferred()

func check(ok:bool,title:String) -> void:
	checked+=1
	if not ok:
		failed+=1
		print("FAIL ",title)

func still(title:String,area:=Rect2i()) -> void:
	if not images: return
	await process_frame
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	if area.has_area():
		im=im.get_region(Rect2i(Vector2(area.position)*scale_factor,Vector2(area.size)*scale_factor))
	check(im!=null and im.save_png(target+title+".png")==OK,"captured "+title)
	captures+=1

func frame(dir:=0.,fast:=false,drop:=false) -> void:
	game.tick(DT,dir,fast,false,false,drop)
	game.world.present(game.sim,DT,1.)

func motion() -> void:
	var w=game.world
	for hero in ["King","Queen"]:
		game._start(hero)
		for direction in [-1,1]:
			for fps in [30,165,60]:
				var s=game.sim
				s.reset(hero)
				s.loot.clear()
				w.present(s,0)
				var clock:=0.0
				var first:=INF
				var last:=-INF
				var smooth:=true
				var alignment:=true
				var previous:float=w.camera_left
				for n in 3*fps:
					clock+=1.0/fps
					while clock>=DT-1.e-9:
						s.step(DT,direction,true)
						w.track(s.player.x,DT)
						clock-=DT
					w.present(s,1.0/fps,clampf(clock/DT,0,1))
					var distance:float=(w.camera_left-previous)*direction
					previous=w.camera_left
					if n<fps: continue
					var x:float=w.screen_x(w._rider_x)*w._pixel_scale
					first=minf(first,x)
					last=maxf(last,x)
					alignment=alignment and absf(x-roundf(x))<0.001
					smooth=smooth and absf(distance-s.cfg.run_speed/fps)<0.002
				var label:="%s direction %d %d fps" % [hero,direction,fps]
				check(last-first<0.01,"steady anchor "+label+" span="+str(last-first))
				check(alignment and smooth,"integer screen pixel and even camera "+label)
			var edge:=Island.west if direction<0 else Island.east
			game.sim.player.x=edge-12.*direction
			w.present(game.sim,0.)
			for i in 10: frame(direction,true)
			check(game.sim.player.anim=="Idle" and absf(w.camera_left-Island.camera(edge))<.001,"shore camera clamp")
			for i in 115: frame(-direction,true)
			check(game.sim.player.anim=="Gallop" and signf(w.camera_left-Island.camera(edge))==-direction,"leave shore")

func levels() -> void:
	game._start("King")
	game.toast=""
	var s=game.sim
	s.loot.clear()
	var last:=PackedByteArray()
	var distinct:=true
	for count in 21:
		s.player.gold=count
		game.ui.purse.reset(count)
		await process_frame
		await RenderingServer.frame_post_draw
		var im:=root.get_texture().get_image()
		var region:=im.get_region(Rect2i(Vector2(6,3)*scale_factor,Vector2(74,74)*scale_factor))
		var pixels:=region.get_data()
		if pixels==last: distinct=false
		last=pixels
		if count in [0,1,4,5,8,10,13,15,18,20]:
			check(region.save_png(target+"stack_"+str(count)+".png")==OK,"stack image")
	check(distinct,"each adjacent level changes purse pixels without the number")

func route() -> void:
	for hero in ["King","Queen"]:
		game._start(hero)
		game.toast=""
		var direction:float=-1 if hero=="King" else 1
		var s=game.sim
		game.set_coin_scale(150)
		for i in 125:
			frame(direction,true)
			if i in [24,32,44,55,72,86,101]:
				await still(hero+"_run_"+str(i))
		# Keep throwing in the same direction, away from the last road coin.
		for i in 3:
			frame(0,false,true)
			for j in 25:
				frame()
				if i==0 and j==8: await still(hero+"_release")
		for i in 55: frame()
		await still(hero+"_ground")
		var old:int=s.player.gold
		for i in 115:
			frame(direction if i<51 else 0)
			if i in [19,23,32,41,50,58,65,78,105]:
				await still(hero+"_pickup_"+str(i))
		check(s.player.gold>=old+3 and game.ui.purse.settled==s.player.gold,"collected spread "+hero)
		if hero=="Queen":
			game._pause()
			game.action("options")
			game.ui._coin_slider.grab_focus()
			for v in [75,250]:
				game.ui._coin_slider.value=v
				await still("options_"+str(v))
				game.action("back")
				game.action("return")
				frame()
				await still("size_"+str(v))
				game._pause()
				game.action("options")
				game.ui._coin_slider.grab_focus()
			game.action("back")
			game.action("return")
			game.options.reduced=true
			s._coin(s.player.x)
			frame()
			for i in 8: frame()
			await still("reduced")
			game.options.reduced=false

func _run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--size="):
			var size:=arg.trim_prefix("--size=").split("x")
			root.size=Vector2i(int(size[0]),int(size[1]))
	await process_frame
	await process_frame
	game=Session.new()
	game.store=Vault.new("user://qa/record/"+str(Time.get_unix_time_from_system()))
	root.add_child(game)
	game._validation=true
	game.set_physics_process(false)
	game.set_process(false)
	game._start("King")
	await process_frame
	DirAccess.make_dir_recursive_absolute(target)
	target+=str(root.size.x)+"_"
	scale_factor=minf(root.size.x/864.,root.size.y/486.)
	print("viewport ",root.size," scale ",scale_factor," measured ",game.world._pixel_scale)
	if images: check(absf(scale_factor-game.world._pixel_scale)<.002,"display transform")
	motion()
	if images:
		await levels()
		await route()
	game.audio.clear_voices()
	game.audio.shutdown()
	game.queue_free()
	await create_timer(.35).timeout
	print("Motion and render checks ",checked,"; failures ",failed,"; frames ",captures)
	quit(1 if failed else 0)

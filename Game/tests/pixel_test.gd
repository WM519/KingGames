extends SceneTree
## Check the real nearest-neighbor GPU output when the sprite crosses the screen
## near each end of the map. Compare the same pose after whole device-pixel shifts.
const Island=preload("res://world/island.gd")
const Sim=preload("res://systems/sim.gd")

class Portrait extends "res://world/world.gd":
	func _draw() -> void:
		if _sim:
			_actor(_sim.player,true)

var world:=Portrait.new()
var sim:=Sim.new()
var checks:=0
var failed:=0

func _initialize() -> void:
	_run.call_deferred()

func sample_pose(x:float,frame:int,face_only:bool) -> PackedByteArray:
	sim.player.x=x
	sim.player.t=frame*.025
	world.present(sim,0)
	await process_frame
	await RenderingServer.frame_post_draw
	var transform:=world.get_viewport_transform()
	var pos:=transform*Vector2(world.screen_x(x),Sim.G)
	var scale_factor:=transform.get_scale()
	var origin:=Vector2i(pos.round())
	var area:=Rect2i(Vector2i(Vector2(-54,-83)*scale_factor),Vector2i(Vector2(108,84)*scale_factor))
	if face_only:
		area=Rect2i(Vector2i(Vector2(-5,-75)*scale_factor),Vector2i(Vector2(10,10)*scale_factor))
	var im:=root.get_texture().get_image()
	var region:=im.get_region(Rect2i(origin+area.position,area.size))
	return region.get_data()

func compare(a:PackedByteArray,b:PackedByteArray,description:String) -> void:
	checks+=1
	if a==b and not a.is_empty(): return
	var differences:=0
	for i in mini(a.size(),b.size()):
		if a[i]!=b[i]: differences+=1
	if failed<6: print("FAIL ",description,": ",differences,"/",a.size()," color bytes changed")
	failed+=1

func _run() -> void:
	if DisplayServer.get_name()=="headless":
		world.free()
		print("A rendered viewport is required")
		quit(2)
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--size="):
			var parts:=arg.trim_prefix("--size=").split("x")
			root.size=Vector2i(int(parts[0]),int(parts[1]))
	root.add_child(world)
	await process_frame
	await process_frame
	for hero in ["King","Queen"]:
		sim.reset(hero)
		sim.player.anim="Gallop"
		for dir in [-1,1]:
			sim.player.dir=dir
			var east:=Island.camera(Island.east if dir==1 else Island.west)
			var anchor:=east+(580. if dir==1 else 125.)
			var base:=await sample_pose(anchor,0,false)
			for delta in [3.77,11.3,91.52,129.3]:
				var moved:=await sample_pose(anchor+delta,0,false)
				compare(base,moved,hero+" edge shift "+str(delta))
			# These cels have the same crown position and no gem twinkle.
			var face:=await sample_pose(1280.,0,true)
			for f in [1,2,3,12,13,14,15]:
				compare(face,await sample_pose(1280.,f,true),hero+" face frame "+str(f))
	print("GPU sprite checks ",root.size," ",checks,"; failures ",failed)
	quit(1 if failed else 0)

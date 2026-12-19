extends SceneTree
## Inject Godot input events into a real scene. Saves are segregated from the regular profile.
const Session = preload("res://core/session.gd")
const Storage = preload("res://core/storage.gd")
var game
var failed:=0
var passed:=0
var sandbox:="user://qa/ui/"+str(Time.get_unix_time_from_system())

func _initialize() -> void:
	_run.call_deferred()

func expect(ok:bool,label:String) -> void:
	if ok: passed+=1
	else:
		failed+=1
		print("FAIL ",label," page=",game.ui.screen, " focus=",game.ui._focus)
func page(name:String) -> void:
	expect(game.ui.screen==name,"expected "+name)
	if name!="playing":
		expect(root.gui_get_focus_owner()!=null and root.gui_get_focus_owner() in game.ui.buttons,"reachable focus")
	for b in game.ui.buttons:
		expect(Rect2(0,0,864,486).encloses(b.get_global_rect()),"on screen "+b.name)

func press(code:int,pad:=false) -> void:
	for down in [true,false]:
		var e:InputEvent
		if pad:
			e=InputEventJoypadButton.new()
			e.button_index=code
		else:
			e=InputEventKey.new()
			e.keycode=code
			e.physical_keycode=code
		e.pressed=down
		Input.parse_input_event(e)
		await physics_frame
		await process_frame
	await process_frame

func chart() -> void:
	var s=game.sim
	await press(KEY_M)
	page("chart")
	var frozen:float=s.time
	var camera:float=game.world.camera_left
	await press(KEY_RIGHT)
	expect(game.ui._focus=="east_route","map focus follows the eastern route")
	await press(KEY_Q)
	expect(s.time==frozen and game.world.camera_left==camera and s.player.gold==4,"chart freezes time, camera and gameplay input")
	await press(KEY_ENTER)
	page("playing")
	expect(game.route==1 and game.guidance().x==s.Island.x("crystal") and not game.audio._paused,"route sends rider to salt")
	await press(JOY_BUTTON_BACK,true)
	page("chart")
	await press(JOY_BUTTON_DPAD_LEFT,true)
	await press(JOY_BUTTON_A,true)
	expect(game.route==-1 and game.ui.screen=="playing" and game.guidance().x==s.Island.x("resin"),"controller west route")
	var rect:Rect2=game.ui._map_button.get_global_rect()
	for down in [true,false]:
		var event:=InputEventMouseButton.new()
		event.position=rect.get_center()
		event.button_index=MOUSE_BUTTON_LEFT
		event.pressed=down
		root.push_input(event,true)
		await process_frame
	await process_frame
	page("chart")
	await press(KEY_ESCAPE)
	page("playing")
	expect(not game.audio._paused and game.route==-1,"dismiss without changing route")
	game.action("chart")
	game.action("west_route")
	expect(game.route==0 and game.guidance().x==s.forge,"cancel and restore town objective")

func _create() -> void:
	game=Session.new()
	game.store=Storage.new(sandbox)
	root.add_child(game)
	game._validation=true

func _run() -> void:
	_create()
	await process_frame
	page("title")
	expect(game.ui.buttons.size()==3 and game.ui.buttons[0].name=="new","no locked slots on title")
	await press(KEY_ENTER)
	page("save")
	await press(KEY_ENTER)
	page("heroes")
	await press(KEY_RIGHT)
	await press(KEY_ENTER)
	page("playing")
	expect(game.sim.player.hero=="Queen","keyboard hero select")
	await chart()
	await press(KEY_SPACE)
	expect(game.sim.player.ward>0,"keyboard skill")
	await press(KEY_ESCAPE)
	page("pause")
	var paused:float=game.sim.time
	await press(KEY_DOWN)
	await press(KEY_ENTER)
	page("options")
	game.ui.buttons[0].value=50
	expect(game.options.mix.Master==.5,"volume slider")
	game.ui._hud_slider.value=115
	game.action("hints")
	expect(not game.options.hints and game.ui._focus=="hints","toggle hints with focus")
	var target:Rect2=game.ui.Chart.mini_rect(1.15)
	expect(Rect2(0,0,864,486).encloses(target),"scaled click target")
	game.action("keys")
	page("keys")
	await press(KEY_ENTER)
	await press(KEY_Q)
	expect(game.options.keys.west==KEY_Q,"rebind")
	await press(KEY_ESCAPE)
	await press(KEY_ESCAPE)
	page("pause")
	expect(game.sim.time==paused,"nested pause")
	await press(KEY_ESCAPE)
	page("playing")
	expect(game.ui._map_button.get_global_rect()==target,"HUD click area tracks scale")
	var x:float=game.sim.player.x
	var k:=InputEventKey.new()
	k.keycode=KEY_Q
	k.pressed=true
	Input.parse_input_event(k)
	for i in 12: await physics_frame
	k.pressed=false
	Input.parse_input_event(k)
	await physics_frame
	expect(game.sim.player.x<x,"movement rebound")
	await press(JOY_BUTTON_START,true)
	page("pause")
	await press(JOY_BUTTON_B,true)
	page("playing")
	await press(KEY_ESCAPE)
	game.action("leave")
	page("leave")
	await press(KEY_ESCAPE)
	page("pause")
	game.action("leave")
	game.action("confirm")
	page("title")
	expect(game.ui.buttons.size()==4,"resume offered")
	await press(JOY_BUTTON_A,true)
	page("load")
	await press(JOY_BUTTON_A,true)
	page("playing")
	expect(game.sim.player.x==1280 and game.sim.player.hero=="Queen","loaded dawn")
	game._home()
	game.action("new")
	game.action("slot1")
	page("overwrite")
	game.action("back")
	page("save")
	game.action("slot2")
	await press(JOY_BUTTON_A,true)
	page("playing")
	expect(game.sim.player.hero=="King","gamepad selection")
	game.sim._dusk()
	game.tick(54.,0,false,false,false)
	game._physics_process(1.)
	page("defeat")
	await press(KEY_ENTER)
	page("playing")
	expect(game.sim.bell==3 and game.sim.phase=="day","retry dawn")
	game.sim._end(true,"胜利")
	game.tick(.01,0,false,false,false)
	game._physics_process(1.)
	page("victory")
	await press(KEY_ENTER)
	page("title")
	expect(game.audio.missing.is_empty(),"audio bindings")
	game.queue_free()
	await process_frame
	await process_frame
	_create()
	await process_frame
	expect(game.options.keys.west==KEY_Q and game.options.mix.Master==.5 and not game.options.hints and game.options.hud_scale==115,"restart preferences")
	expect(game.slots[0].hero=="Queen" and game.slots[1].hero=="King","slot isolation")
	var e:=InputEventMouseButton.new()
	e.position=game.ui.buttons[0].get_global_rect().get_center()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	root.push_input(e,true)
	await process_frame
	e.pressed=false
	root.push_input(e,true)
	await process_frame
	await process_frame
	page("load")
	print("Interface checks: ",passed," passed, ",failed," failed")
	quit(1 if failed>0 else 0)

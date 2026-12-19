extends Node
const Simulation = preload("res://systems/sim.gd")
const Storage = preload("res://core/storage.gd")
const Extensions = preload("res://core/extensions.gd")
const Scene = preload("res://world/world.gd")
const Audio = preload("res://audio/director.gd")
const Interface = preload("res://ui/shell.gd")
const KEYS := {"west":KEY_A, "east":KEY_D, "run":KEY_SHIFT, "act":KEY_E, "pulse":KEY_SPACE, "drop":KEY_Q, "map":KEY_M}
const PAD_LABELS := {"west":"←","east":"→","run":"RT","act":"A","pulse":"X","drop":"Y","map":"View"}
const BINDINGS := {"west":JOY_BUTTON_DPAD_LEFT,"east":JOY_BUTTON_DPAD_RIGHT,"act":JOY_BUTTON_A,"pulse":JOY_BUTTON_X,"drop":JOY_BUTTON_Y,"map":JOY_BUTTON_BACK}
var sim := Simulation.new()
var store := Storage.new()
var extensions := Extensions.new()
var world := Scene.new()
var audio := Audio.new()
var ui := Interface.new()
var options := {"fullscreen":false, "reduced":false, "coin_scale":150, "hud_scale":100, "hints":true, "keys":KEYS.duplicate(), "mix":{"Master":0.85,"Music":0.8,"Ambience":0.85,"Building":0.9,"Combat":0.9,"UI":0.8}}
var slots := [{},{},{}]
var slot := 1
var toast := ""
var message := ""
var gamepad := false
var rebind := ""
var route:=0
var _toast_t := 0.0
var _options_back := "title"
var _last_phase := ""
var _pressed := {}
var _outro := 0.0
var _validation := false

func _ready() -> void:
	DisplayServer.window_set_title("暮潮王国 · 守潮之夜")
	add_child(world)
	world.hide()
	add_child(audio)
	var layer:=CanvasLayer.new()
	layer.name="Interface"
	add_child(layer)
	ui.session=self
	layer.add_child(ui)
	_validation=OS.get_cmdline_user_args().has("--check-game")
	if _validation:
		store=Storage.new("user://validation/"+str(Time.get_unix_time_from_system()))
	_read_options()
	_apply_keys()
	if options.fullscreen:
		_display()
	_home()
	if _validation:
		_smoke.call_deferred()

func _read_options() -> void:
	var saved:=store.load_settings()
	for key in ["fullscreen","reduced","hints"]:
		if saved.get(key) is bool: options[key]=saved[key]
	if typeof(saved.get("coin_scale")) in [TYPE_FLOAT,TYPE_INT]:
		set_coin_scale(saved.coin_scale)
	else:
		set_coin_scale(options.coin_scale)
	if typeof(saved.get("hud_scale")) in [TYPE_INT,TYPE_FLOAT]:
		set_hud_scale(saved.hud_scale)
	if saved.get("keys") is Dictionary:
		var checked: Dictionary={}
		for key in KEYS:
			var code: Variant=saved.keys.get(key)
			if not (code is float or code is int) or code<=0 or code>0x1ffffff or int(code) in checked.values() or code==KEY_ESCAPE:
				continue
			checked[key]=int(code)
		# Preserve existing assignments if a 0.1.0/0.1.1 player has already taken Q or M.
		for key in KEYS:
			if checked.has(key): continue
			for code in [KEYS[key],KEY_Q,KEY_G,KEY_R,KEY_F,KEY_C,KEY_V,KEY_TAB,KEY_M]:
				if code not in checked.values():
					checked[key]=code
					break
		options.keys=checked
	for bus in options.mix:
		if saved.get("mix") is Dictionary and typeof(saved.mix.get(bus)) in [TYPE_FLOAT,TYPE_INT]:
			options.mix[bus]=clampf(saved.mix[bus],0,1)
		audio.set_volume(bus,options.mix[bus])
	world.reduced_fx=options.reduced

func set_coin_scale(percent:float) -> void:
	options.coin_scale=roundi(snappedf(clampf(percent,75,250),25))
	world.coin_scale=options.coin_scale/100.0

func set_hud_scale(percent:float) -> void:
	options.hud_scale=roundi(snappedf(clampf(percent,85,115),5))

func guidance() -> Dictionary:
	if route!=0 and sim.phase=="day" and not sim.player.lost and sim.patrol.stages[route]!=sim.Patrol.Stage.LIT:
		return sim.patrol.hint(route)
	return sim.objective()

func _apply_keys() -> void:
	for key in KEYS:
		var id: StringName="shore_"+key
		if not InputMap.has_action(id):
			InputMap.add_action(id,0.19)
		InputMap.action_erase_events(id)
		var e:=InputEventKey.new()
		e.keycode=int(options.keys[key])
		InputMap.action_add_event(id,e)
		if BINDINGS.has(key):
			var b:=InputEventJoypadButton.new()
			b.button_index=BINDINGS[key]
			InputMap.action_add_event(id,b)
		if key in ["west","east","run"]:
			var axis:=InputEventJoypadMotion.new()
			axis.axis=JOY_AXIS_TRIGGER_RIGHT if key=="run" else JOY_AXIS_LEFT_X
			axis.axis_value=-1 if key=="west" else 1
			InputMap.action_add_event(id,axis)

func keyname(key:String) -> String:
	return OS.get_keycode_string(int(options.keys[key]))

func control_name(key:String) -> String:
	return PAD_LABELS[key] if gamepad else keyname(key)

func has_save() -> bool:
	for data in slots:
		if not data.is_empty(): return true
	return false

func _display() -> void:
	if DisplayServer.get_name()!="headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if options.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)

func volume(bus:String,v:float) -> void:
	options.mix[bus]=v/100.0
	audio.set_volume(bus,v/100.0)

func _home() -> void:
	audio.clear_voices()
	for i in 3:
		slots[i]=store.read_slot(i+1)
	world.hide()
	audio.set_shore(0)
	audio.pause_world(false)
	audio.set_phase("menu")
	_last_phase="menu"
	ui.show_page("title")

func _save() -> bool:
	var state:=sim.snapshot()
	if not store.save_slot(slot,state):
		message=store.error_text
		toast=message
		_toast_t=5
		return false
	slots[slot-1]=state
	toast="卷宗 %d  ·  黎明进度已保存" % slot
	_toast_t=1.8
	return true

func _start(hero: String="") -> void:
	audio.clear_voices()
	sim=Simulation.new()
	if hero!="":
		sim.reset(hero)
		if not _save():
			ui.show_page("error")
			return
	else:
		if not sim.restore(slots[slot-1]):
			message="找不到可用的黎明存档。"
			ui.show_page("error")
			return
		toast="卷宗 %d  ·  已返回第 %d 日" % [slot,sim.day]
		_toast_t=2.0
	_outro=0
	route=0
	audio.set_shore(sim.patrol.outside(sim.player.x))
	ui.purse.reset(sim.player.gold)
	sim.gold_received.connect(_collect)
	world.show()
	world.present(sim,0)
	_last_phase=sim.phase
	audio.set_phase(sim.phase)
	_resume()

func _collect(amount:int,origin:Vector2,dawn:bool) -> void:
	# The return is instantaneous. A coin at the keep can be collected before
	# the camera has sampled the new location.
	var view_left:float=sim.Island.camera(sim.player.x) if absf(sim.player.x-world.camera_left-432.)>864. else world.camera_left
	origin.x-=view_left
	origin.y-=6.0*world.coin_scale
	ui.purse.collect(amount,origin,dawn or options.reduced)

func _resume() -> void:
	_pressed.clear()
	ui.show_page("playing")
	audio.pause_world(false)

func _pause() -> void:
	_pressed.clear()
	audio.pause_world(true)
	ui.show_page("pause")

func _chart() -> void:
	if ui.screen!="playing" or _outro>0: return
	_pressed.clear()
	audio.pause_world(true)
	ui.show_page("chart","return")

func _back() -> void:
	match ui.screen:
		"playing": _pause()
		"pause","chart": _resume()
		"keys":
			rebind=""
			_apply_keys()
			store.save_settings(options)
			ui.show_page("options","keys")
		"options":
			store.save_settings(options)
			ui.show_page(_options_back,"options")
		"heroes","overwrite": ui.show_page("save","slot"+str(slot))
		"leave","retry": ui.show_page("pause",ui.screen)
		"save","load","error","defeat","victory": _home()

func action(id:String) -> void:
	ui._pressed=false
	if _outro>0 and ui.screen=="playing": return
	if rebind!="":
		rebind=""
	audio.play_cue("ui")
	match id:
		"quit": get_tree().quit()
		"new": ui.show_page("save")
		"continue": ui.show_page("load")
		"slot1","slot2","slot3":
			slot=int(id.right(1))
			if ui.screen=="load": _start()
			elif store.has_record(slot): ui.show_page("overwrite")
			else: ui.show_page("heroes")
		"allow": ui.show_page("heroes")
		"King","Queen": _start(id)
		"back": _back()
		"pause": _pause()
		"chart": _chart()
		"west_route","east_route":
			var side:=-1 if id=="west_route" else 1
			route=0 if route==side else side
			_resume()
		"return": _resume()
		"options":
			_options_back=ui.screen
			ui.show_page("options")
		"keys": ui.show_page("keys")
		"reset_keys":
			options.keys=KEYS.duplicate()
			_apply_keys()
			ui.show_page("keys",id)
		"display","reduced","hints":
			if id=="display":
				options.fullscreen=not options.fullscreen
				_display()
			elif id=="hints":
				options.hints=not options.hints
			else:
				options.reduced=not options.reduced
				world.reduced_fx=options.reduced
			ui.show_page("options",id)
		"west","east","run","act","pulse","drop","map": rebind=id
		"retry","leave": ui.show_page(id)
		"confirm":
			if ui.screen=="retry": _start()
			else: _home()
		"restart": _start()
		"title": _home()
		_: extensions.invoke(id)

func _input(event:InputEvent) -> void:
	if not ui.is_node_ready() or _outro>0:
		return
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value)>0.45):
		gamepad=true
	if event is InputEventKey or event is InputEventMouseButton or event is InputEventMouseMotion:
		gamepad=false
	if not event.is_pressed() or event.is_echo():
		return
	var cancel:bool=(event is InputEventKey and event.keycode==KEY_ESCAPE) or (event is InputEventJoypadButton and event.button_index in [JOY_BUTTON_B,JOY_BUTTON_START])
	if rebind!="" and (event is InputEventKey or cancel):
		get_viewport().set_input_as_handled()
		var last:=rebind
		rebind=""
		if not cancel and event.keycode!=KEY_NONE:
			for id in options.keys:
				if options.keys[id]==event.keycode:
					options.keys[id]=options.keys[last]
			options.keys[last]=int(event.keycode)
			_apply_keys()
		ui.show_page("keys",last)
		return
	if cancel:
		get_viewport().set_input_as_handled()
		_back()
		return
	if ui.screen in ["playing","chart"] and event.is_action_pressed("shore_map"):
		get_viewport().set_input_as_handled()
		action("return" if ui.screen=="chart" else "chart")
		return
	# Map the south face button explicitly. This also works on platforms that
	# switch the confirm and cancel face buttons in their built-in UI map.
	if ui.screen!="playing" and event is InputEventJoypadButton:
		var control:=get_viewport().gui_get_focus_owner()
		if control and event.button_index==JOY_BUTTON_A:
			get_viewport().set_input_as_handled()
			if control is Button and not control.disabled:
				control.pressed.emit()
			return
		if control and event.button_index in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN]:
			get_viewport().set_input_as_handled()
			var step:=1 if event.button_index in [JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_RIGHT] else -1
			if control is HSlider and event.button_index in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]:
				control.value+=step*control.step
			elif control in ui.buttons:
				ui.buttons[posmod(ui.buttons.find(control)+step,ui.buttons.size())].grab_focus()
			return
	if ui.screen=="playing":
		for id in ["act","pulse","drop"]:
			if event.is_action_pressed("shore_"+id):
				_pressed[id]=true
				get_viewport().set_input_as_handled()

func _notification(what:int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and not _validation and ui.screen=="playing" and _outro<=0:
		_pause()

func _physics_process(dt:float) -> void:
	if ui.screen!="playing":
		return
	if _outro>0:
		if ui.purse.advance(dt,sim.player.gold)>0:
			audio.play_cue("pouch")
		_outro-=dt
		if _outro<=0: ui.show_page(sim.phase)
		return
	var axis:=Input.get_axis("shore_west","shore_east")
	tick(dt,axis,Input.is_action_pressed("shore_run"),_pressed.has("act"),_pressed.has("pulse"),_pressed.has("drop"))
	_pressed.clear()

func tick(dt:float,axis:float,run:bool,act:bool,pulse:bool,drop:=false) -> void:
	var day:=sim.day
	sim.step(dt,axis,run,act,pulse,drop)
	if route!=0 and (sim.phase!="day" or sim.patrol.stages[route]==sim.Patrol.Stage.LIT):
		route=0
	audio.set_shore(sim.patrol.outside(sim.player.x))
	world.track(sim.player.x,dt)
	if ui.purse.advance(dt,sim.player.gold)>0:
		audio.play_cue("pouch")
	if _last_phase!=sim.phase:
		audio.set_phase(sim.phase)
		_last_phase=sim.phase
		if sim.phase in ["defeat","victory"]:
			_outro=0.88
	for event in sim.sounds:
		if event[0] not in ["defeat","victory"]:
			audio.play_cue(event[0],clampf((event[1]-sim.player.x)/440.0,-1,1))
	sim.sounds.clear()
	_toast_t-=dt
	if _toast_t<=0: toast=""
	if sim.day!=day:
		_save()

func _process(dt:float) -> void:
	if ui.screen=="playing":
		var alpha:=Engine.get_physics_interpolation_fraction() if is_physics_processing() and _outro<=0 else 1.0
		world.present(sim,dt,alpha)

func _smoke() -> void:
	await get_tree().process_frame
	action("new")
	action("slot1")
	action("Queen")
	await get_tree().process_frame
	var valid:bool=ui.screen=="playing" and sim.player.hero=="Queen" and not store.read_slot(1).is_empty()
	# Check the packaged action map, new sprites and payout path in an isolated slot.
	set_physics_process(false)
	var initial:int=sim.player.gold
	tick(0.90,0,false,false,false,true)
	valid=valid and sim.player.gold==initial-1 and sim.spent==0 and InputMap.has_action("shore_drop")
	tick(.30,-1,true,false,false)
	await get_tree().process_frame
	tick(.8,0,false,false,false)
	valid=valid and sim.player.gold==initial and ui.purse.settled==initial and audio.missing.is_empty()
	action("chart")
	await get_tree().process_frame
	valid=valid and ui.screen=="chart" and audio._paused and InputMap.has_action("shore_map")
	action("west_route")
	valid=valid and route==-1 and not audio._paused
	action("pause")
	action("options")
	valid=valid and ui._coin_slider!=null and ui._hud_slider!=null and audio.missing.is_empty()
	await get_tree().process_frame
	print("Export smoke: ",valid)
	audio.clear_voices()
	audio.shutdown()
	await get_tree().create_timer(.35).timeout
	get_tree().quit(0 if valid else 1)

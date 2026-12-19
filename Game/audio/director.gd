extends Node
const BEDS := ["surf","grove","harbour"]
const COAST := ["gather","lantern","graze","return_tide","full","refund"]
const GROUPS := ["Master","Music","Combat","Ambience","Building","UI"]
const REPEATED := ["hoof","gallop","hammer","impact","break","hook","shoot","hit","death","coin","pay"]
const GAINS := {"Music":-7.0,"Ambience":-13.0,"Combat":-4.0,"UI":-5.0,"Building":-4.0}
var silent := DisplayServer.get_name()=="headless"
var missing: Array[String] = []
var _pools := {}
var _recent := {}
var _paused := false
var _phase := ""
var _songs := {}
var _used := {}
var _channels := {}
var _shore := 0

func _ready() -> void:
	for id in ["day","dusk","menu","night"] + BEDS:
		var a := AudioStreamPlayer.new()
		a.name = id
		a.bus = "Ambience" if id in BEDS else "Music"
		var stream: AudioStreamOggVorbis = load("res://audio/music/%s.ogg" % id)
		stream.loop = true
		a.stream = stream
		a.volume_db = -80
		add_child(a)
		_songs[id] = a
	for key in REPEATED + COAST + ["toss","clink","pouch","wave","frost","ouch","crown","recover","warning","build","hire","bell","ui","deny","victory","defeat"]:
		var pool: Array = []
		for n in (3 if key in REPEATED else 1):
			pool.append(load("res://audio/sfx/%s_%d.wav" % [key,n+1]))
		_pools[key] = pool
	# Use four independent stereo strips for spatial cues. All still respect the parent bus.
	for group in ["Combat","Building"]:
		for side in [-1,1]:
			var bus: String = group+str(side)
			if AudioServer.get_bus_index(bus) >= 0:
				continue
			AudioServer.add_bus()
			var index := AudioServer.bus_count-1
			AudioServer.set_bus_name(index,bus)
			AudioServer.set_bus_send(index,group)
			var p := AudioEffectPanner.new()
			p.pan = side*0.58
			AudioServer.add_bus_effect(index,p)

func set_volume(group_name: String, value: float) -> void:
	var i := AudioServer.get_bus_index(group_name)
	if i >= 0:
		AudioServer.set_bus_mute(i, value <= 0.001)
		AudioServer.set_bus_volume_db(i,linear_to_db(maxf(0.0001,value*value))+float(GAINS.get(group_name,0)))

func set_shore(side:int) -> void:
	_shore=side

func set_phase(phase: String) -> void:
	if phase == _phase:
		return
	_phase = phase
	if phase in ["victory","defeat"]:
		play_cue(phase)

func clear_voices() -> void:
	for voice in _channels.keys():
		voice.stop()
		_done(voice)

func pause_world(toggle: bool) -> void:
	_paused = toggle
	for voice in _channels:
		if is_instance_valid(voice) and voice.bus != "UI":
			voice.stream_paused = toggle

func _process(dt: float) -> void:
	if silent:
		return
	var main := "day" if _phase=="dawn" else _phase
	for key in _songs:
		var a: AudioStreamPlayer = _songs[key]
		var target := 1. if key==main else 0.
		if key=="surf":
			target=.48 if main=="menu" else (1. if _shore==0 else .78)
		elif main in ["day","dusk","night"]:
			if key=="grove" and _shore<0 and main=="day": target=.82
			if key=="harbour" and _shore>0: target=.85
		var active:=target>0.
		if active:
			if _paused: target*=.34
			if not a.playing:
				a.play()
		var v := move_toward(db_to_linear(a.volume_db),target,dt*0.92)
		a.volume_db = linear_to_db(maxf(0.0001,v))
		if not active and v < 0.0002:
			a.stop()

func _done(a: AudioStreamPlayer) -> void:
	_channels.erase(a)
	a.queue_free()

func play_cue(key: String, pan: float = 0.0) -> void:
	if not _pools.has(key):
		missing.append(key)
		return
	if silent:
		return
	var now := Time.get_ticks_msec()
	if now-int(_recent.get(key,-500)) < 45:
		return
	_recent[key]=now
	var bus := "Combat"
	if key in ["ui","deny","pay","toss","clink","pouch","coin","victory","defeat","hire","recover","crown","gather","full","refund"]:
		bus="UI"
	elif key in ["hammer","build","impact","break","bell","lantern","return_tide","graze"]:
		bus="Building"
	var a := AudioStreamPlayer.new()
	var pool: Array = _pools[key]
	var i := (int(_used.get(key,0))+randi_range(1,maxi(1,pool.size()-1))) % pool.size()
	_used[key] = i
	a.stream=pool[i]
	a.bus = bus + str(signi(roundi(pan))) if absf(pan)>0.5 and bus!="UI" else bus
	a.volume_db = -7.0 if key in ["hoof","gallop","ui","warning"] else -2.5
	if pool.size()>1:
		a.pitch_scale=randf_range(0.965,1.035)
	if _channels.size()>=24:
		_done(_channels.keys()[0])
	add_child(a)
	_channels[a] = true
	a.finished.connect(_done.bind(a))
	a.play()

func shutdown() -> void:
	silent=true
	for a in get_children():
		if a is AudioStreamPlayer:
			a.stop()
			a.stream=null

func _exit_tree() -> void:
	shutdown()

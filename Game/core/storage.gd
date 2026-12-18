extends RefCounted
## Only kingdom and settings are owned by the demo. Other profile data is never cleared.
const Sim = preload("res://systems/sim.gd")
const SCHEMA := 1
const PROFILE := "local-1"
var root: String
var error_text := ""

func _init(base: String = "user://") -> void:
	root = base

func _path(name: String) -> String:
	return root.path_join(name + ".json")

func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var doc := JSON.new()
	if doc.parse(FileAccess.get_file_as_string(path)) != OK or not doc.data is Dictionary:
		return {}
	return doc.data

func _store(name: String, data: Dictionary, rotate := true) -> bool:
	error_text = ""
	var current := _path(name)
	var backup := _path("backups/" + name)
	var scratch := current + ".writing"
	for path in [current, backup]:
		if DirAccess.make_dir_recursive_absolute(path.get_base_dir()) != OK:
			error_text = "没有权限创建存档文件夹"
			return false
	var file := FileAccess.open(scratch, FileAccess.WRITE)
	if not file:
		error_text = "无法写入存档，请检查磁盘空间"
		return false
	var raw := JSON.stringify(data, "", true, true)
	file.store_string(raw)
	file.flush()
	file.close()
	if FileAccess.get_file_as_string(scratch) != raw:
		error_text = "存档校验失败，已保留原存档"
		return false
	if rotate and FileAccess.file_exists(current):
		if DirAccess.copy_absolute(current, backup) != OK:
			error_text = "备份失败，已保留原存档"
			return false
	if DirAccess.rename_absolute(scratch, current) != OK:
		error_text = "保存失败，已保留上一次记录"
		return false
	return true

func save_settings(data: Dictionary) -> bool:
	return _store("settings/options", data, not _read(_path("settings/options")).is_empty())

func load_settings() -> Dictionary:
	var s := _read(_path("settings/options"))
	return _read(_path("backups/settings/options")) if s.is_empty() else s

func _slot(slot: int) -> String:
	return "kingdom/" + PROFILE + "/shore_" + str(slot)

func _decode(path: String) -> Dictionary:
	var envelope := _read(path)
	if envelope.is_empty():
		return {}
	# Prototype v0 snapshots were stored directly, without an envelope or a learning section.
	if envelope.has("schema"):
		if typeof(envelope.schema) not in [TYPE_INT,TYPE_FLOAT] or envelope.schema != SCHEMA:
			return {}
		if envelope.get("profile","") != PROFILE or envelope.get("island","") != "highwater":
			return {}
		envelope = envelope.get("state",{}) if envelope.get("state") is Dictionary else {}
	if envelope.is_empty() or not Sim.new().restore(envelope):
		return {}
	return envelope

func read_slot(slot: int) -> Dictionary:
	var state := _decode(_path(_slot(slot)))
	if state.is_empty():
		state = _decode(_path("backups/" + _slot(slot)))
	return state

func save_slot(slot: int, state: Dictionary) -> bool:
	if slot < 1 or slot > 3 or not Sim.new().restore(state):
		error_text = "存档数据不完整"
		return false
	var path := _path(_slot(slot))
	var previous := _read(path)
	if previous.has("schema") and typeof(previous.schema) in [TYPE_FLOAT,TYPE_INT] and previous.schema > SCHEMA:
		error_text = "此进度来自较新版本，请换一个存档位"
		return false
	var wrap := {"schema": SCHEMA, "profile": PROFILE, "island": "highwater", "state": state}
	return _store(_slot(slot), wrap, not _decode(path).is_empty())


func has_record(slot:int) -> bool:
	return FileAccess.file_exists(_path(_slot(slot))) or FileAccess.file_exists(_path("backups/"+_slot(slot)))


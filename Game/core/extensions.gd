extends RefCounted
## Optional capabilities. No on-disk discovery, network access or dependency on a provider.
signal request_quiz(task_id: String, profile_id: String, source: String)
signal quiz_started(task_id: String)
signal quiz_completed(task_id: String, result: Dictionary)
signal quiz_cancelled(task_id: String)
signal learning_progress_updated(profile_id: String)
signal reward_requested(profile_id: String, task_id: String, reward_id: String)
signal reward_granted(profile_id: String, task_id: String, reward_id: String)

var flags: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/features.json"))
var _handlers: Dictionary = {}
const MENU := [
	["continue", "继续游戏", "classic"], ["new", "开始游戏", "classic"],
	["coop", "双人合作", "local_coop"], ["academy", "皇家学院", "quiz_entry"],
	["records", "学习记录", "quiz_entry"], ["options", "游戏设置", "classic"],
	["quit", "退出游戏", "classic"]
]

func register_handler(id: String, callback: Callable) -> void:
	if callback.is_valid():
		_handlers[id] = callback

func available(id: String, capability: String) -> bool:
	if capability == "classic":
		return true
	if capability in ["quiz_entry", "quiz_rewards", "mandatory_quiz", "online_bank"] and not flags.get("learning",false):
		return false
	return flags.get(capability, false) and _handlers.has(id) and _handlers[id].is_valid()

func menu(has_save: bool) -> Array:
	var result: Array = []
	for item in MENU:
		if item[0] == "continue" and not has_save:
			continue
		if available(item[0], item[2]):
			result.append(item)
	return result

func invoke(id: String) -> void:
	for item in MENU:
		if item[0] == id and item[2] != "classic" and available(id, item[2]):
			_handlers[id].call()
			return

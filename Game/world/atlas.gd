extends RefCounted
## Native Aseprite frame access. All dimensions are in logical pixels.
const SHEETS = preload("res://assets/sheets.gd").SHEETS
static var _textures: Dictionary = {}
static var _tiles: Dictionary = {}

static func pivot(id: String) -> Vector2:
	var data: Array = SHEETS[id]
	return Vector2(data[3], data[4])

static func at(id: String, index: int = 0) -> Texture2D:
	if not _textures.has(id):
		_textures[id] = load("res://assets/sheets/%s.png" % id)
		_tiles[id] = {}
	var frames: Dictionary = _tiles[id]
	if not frames.has(index):
		var data: Array = SHEETS[id]
		var cols: int = data[2]
		var w: int = data[0]
		var h: int = data[1]
		var tex := AtlasTexture.new()
		tex.atlas = _textures[id]
		@warning_ignore("integer_division")
		tex.region = Rect2(index % cols * w, index / cols * h, w, h)
		tex.filter_clip = true
		frames[index] = tex
	return frames[index]

static func frame(id: String, tag: String = "", time: float = 0.0, loop: bool = true) -> Texture2D:
	if tag.is_empty():
		return at(id)
	var action: Array = SHEETS[id][5][tag]
	var ends: Array = action[1]
	var ms: int = maxi(0, floori(time * 1000.0 + 0.0001))
	if loop:
		ms %= int(ends.back())
	return at(id, int(action[0]) + mini(ends.size() - 1, ends.bsearch(ms, false)))

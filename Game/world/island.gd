extends RefCounted
## Shared coordinates. A reserve only supplies scenery unless a future content module binds it.
static var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/sites.json"))
static func x(id:String) -> float:
	for p in data.sites:
		if id==p.id:
			return p.x
	push_error("Missing island site "+id)
	return 0.0

static func wall(side:int) -> float:
	return x("west_palisade" if side<0 else "east_palisade")


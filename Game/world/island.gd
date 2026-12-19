extends RefCounted
## Origin and the inner town stay fixed for 0.1.0/0.1.1 saves.
static var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/sites.json"))
static var left:float=data.left
static var right:float=left+data.width
static var west:float=left+data.inset
static var east:float=right-data.inset
static var coin_west:float=west+10
static var coin_east:float=east-10

static func x(id:String) -> float:
	for p in data.sites:
		if id==p.id:
			return p.x
	push_error("Missing island site "+id)
	return 0.0

static func wall(side:int) -> float:
	return x("west_palisade" if side<0 else "east_palisade")

static func rift(side:int) -> float:
	return x("west_rift" if side<0 else "east_rift")

static func camera(x_pos:float) -> float:
	return clampf(x_pos-432.0,left,right-864.0)

static func ratio(x_pos:float) -> float:
	return clampf((x_pos-left)/(right-left),0.,1.)

static func district(x_pos:float) -> String:
	var label: String=data.zones[0][1]
	for zone in data.zones:
		if x_pos<zone[0]: break
		label=zone[1]
	return label

static func site(kind:String,side:int) -> Dictionary:
	for p in data.sites:
		if p.kind==kind and p.get("side",0)==side:
			return p
	push_error("Missing island site %s %s" % [kind,side])
	return {}

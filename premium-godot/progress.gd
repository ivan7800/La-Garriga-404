extends RefCounted

# Alternate slots so an interrupted write leaves the last valid checkpoint intact.
const REWARDS := {3:450, 4:550, 6:1200, 7:2100, 8:3500, 9:4000, 10:4700, 11:5800}
var prefix: String
var generation := 0
var checkpoint := 0
var active := -1

func _init(path: String = "user://progress") -> void:
	prefix = path

func slot(i:int) -> String:
	return prefix + str(i) + ".json"

# Replace only the inactive slot, after closing and verifying a sibling file.
# If the process stops here, restore() still sees the previous committed pair.
static func write_snapshot(path:String, content:String) -> bool:
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if not file: return false
	var ok := file.store_string(content)
	file.flush()
	ok = ok and file.get_error() == OK
	file.close()
	if not ok or FileAccess.get_file_as_string(temp) != content: return false
	return DirAccess.rename_absolute(temp, path) == OK

static func digest(revision:int, step:int, balance:int) -> String:
	return ("%d/%d/%d" % [revision, step, balance]).sha256_text()

func read_slot(i:int) -> Dictionary:
	if not FileAccess.file_exists(slot(i)): return {}
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(slot(i))) != OK: return {}
	var d: Variant = parser.data
	if not d is Dictionary: return {}
	for key in ["schema","generation","stage","credits"]:
		if typeof(d.get(key)) not in [TYPE_INT, TYPE_FLOAT]: return {}
		if not is_finite(d[key]) or d[key] != floor(d[key]): return {}
	if d.schema != 1 or d.generation < 1 or d.generation > 9007199254740991: return {}
	var step := int(d.stage)
	if not REWARDS.has(step) or d.credits != REWARDS[step]: return {}
	# Older schema 1 saves have no checksum.
	if d.has("sha256"):
		if d.sha256 is not String or d.sha256 != digest(int(d.generation),step,int(d.credits)): return {}
	return d

func restore() -> Dictionary:
	var best := {}
	active = -1
	generation = 0
	checkpoint = 0
	for i in 2:
		var d := read_slot(i)
		if not d.is_empty() and d.generation > generation:
			generation = int(d.generation)
			checkpoint = int(d.stage)
			active = i
			best = d
	return best

func save(step:int, balance:int) -> bool:
	if not REWARDS.has(step) or balance != REWARDS[step] or step <= checkpoint: return false
	var i := 1 if active == 0 else 0
	if generation >= 9007199254740991: return false
	var content := JSON.stringify({"schema":1,"generation":generation+1,"stage":step,"credits":balance,
		"sha256":digest(generation+1,step,balance)})
	if not write_snapshot(slot(i),content): return false
	var check := read_slot(i)
	if check.get("generation",0) != generation+1 or check.stage != step: return false
	active = i
	generation += 1
	checkpoint = step
	return true

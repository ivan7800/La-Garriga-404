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
	var file := FileAccess.open(slot(i), FileAccess.WRITE)
	if not file: return false
	file.store_string(JSON.stringify({"schema":1,"generation":generation+1,"stage":step,"credits":balance}))
	file.close()
	var check := read_slot(i)
	if check.get("generation",0) != generation+1 or check.stage != step: return false
	active = i
	generation += 1
	checkpoint = step
	return true

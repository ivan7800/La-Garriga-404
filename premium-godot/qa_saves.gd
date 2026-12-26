extends SceneTree
# Isolated snapshots. Never use a player profile or advance the campaign here.
var passed := 0
var checks := 0

func _initialize() -> void:
	call_deferred("exercise")

func check(ok:bool, label:String) -> void:
	checks += 1
	if ok: passed += 1
	print("PASS: " if ok else "FAIL: ", label)

func write(path:String, content:String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(content)
	file.close()

func exercise() -> void:
	Engine.set_meta("lg_profile", -OS.get_process_id())
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_physics_process(false)
	var c = game.campaign
	var p = game.progress
	check(c.prefix.begins_with("user://slot-") and c.serial == 0, "private fixture profile")
	if passed == 0:
		quit(1)
		return

	write(p.slot(1), '{"schema":1,"generation":1,"stage":3,"credits":450}')
	check(p.restore().get("stage") == 3 and p.save(4,550), "legacy JSON upgrade")
	var text := FileAccess.get_file_as_string(p.slot(0))
	write(p.slot(0),text.replace('"generation":2','"generation":5'))
	check(p.restore().get("stage") == 3, "changed JSON generation discards damaged snapshot")
	write(p.slot(0),'{"schema":1,"generation":2,"stage":4,"credits":550,"sha256":[]}')
	check(p.restore().get("stage") == 3, "invalid checksum type ignored without script error")
	write(p.slot(0),text)
	p.restore()
	var blocked:String = p.slot(1)+".tmp"
	DirAccess.make_dir_absolute(blocked)
	var old := FileAccess.get_file_as_string(p.slot(1))
	check(not p.save(6,1200) and FileAccess.get_file_as_string(p.slot(1)) == old, "failed JSON write preserves both slots")
	DirAccess.remove_absolute(blocked)

	c.chapter = 4
	c.errands = 16
	c.mode = 2
	c.phase = 1
	c.timer = 120.5
	c.truth = 1
	c.bag = (1 << 32) | (1 << 3)
	c.bank = 5000
	c.cash = 90
	game.condition.garage[32] = {"condition":39,"parts":Vector4i(3,8,7,9)}
	check(c.save(), "first campaign snapshot")
	c.cash = 99
	check(c.save(), "second campaign snapshot")
	var path:String = c.prefix+str(c.last_slot)+".cfg"
	var snapshot := FileAccess.get_file_as_string(path)
	var cfg := ConfigFile.new()
	check(cfg.load(path) == OK and cfg.get_value("life","cash",0) == 99, "ConfigFile compatibility")
	c.serial = 0
	c.bag = 0
	c.bank = 0
	c.phase = 0
	c.timer = 0
	game.condition.garage.clear()
	c.restore()
	check(c.owned(32) and c.owned(3) and c.truth == 1 and c.bank == 5000 and game.condition.garage.get(32,{}).get("condition") == 39, "ownership, choices, bank and garage")
	check(c.phase == 1 and c.errands == 16 and c.timer == 120.5, "contract 17 route and timer")
	write(path,snapshot.replace("cash=99","cash=98"))
	c.serial = 0
	c.restore()
	check(c.cash == 90 and c.serial == 1, "parseable damage falls back to previous balance")
	write(path,snapshot.left(snapshot.find("touch=")))
	c.serial = 0
	c.restore()
	check(c.serial == 1, "interrupted campaign write falls back")
	for item in [["chapter",46],["mode",8],["fuel",NAN],["hour",INF],["weather",8],["health",-5],["truth",8],["ammo",-1],["n",9223372036854775807]]:
		var test := ConfigFile.new()
		test.parse(cfg.encode_to_text())
		test.set_value("life",item[0],item[1])
		test.save(path)
		c.serial = 0
		c.restore()
		check(c.cash == 90 and c.serial == 1,"invalid legacy field "+item[0]+" falls back")
	cfg.set_value("route","mode",[])
	cfg.save(path)
	c.serial = 0
	c.restore()
	check(c.serial == 2 and c.phase == 0 and c.owned(32), "malformed legacy route keeps valid inventory without resuming")
	cfg.set_value("route","mode",2)
	for key in ["garage","prefs","known","resolved","printed","seconds"]:
		cfg.erase_section_key("life",key)
	cfg.save(path)
	c.serial = 0
	c.restore()
	check(c.serial == 2 and c.cash == 99 and c.owned(32) and game.condition.garage.is_empty(), "legacy campaign migration")
	var previous:String = c.prefix+"1.cfg"
	old = FileAccess.get_file_as_string(previous)
	DirAccess.make_dir_absolute(previous+".tmp")
	check(not c.save() and c.serial == 2 and FileAccess.get_file_as_string(previous) == old, "failed campaign write preserves both slots")
	DirAccess.remove_absolute(previous+".tmp")
	check(c.save() and c.serial == 3, "successful retry after interruption")
	for i in 2:
		DirAccess.remove_absolute(p.slot(i))
		DirAccess.remove_absolute(c.prefix+str(i)+".cfg")
	await game.drain_audio()
	print("LG404_SAVE_QA ",passed,"/",checks)
	quit(0 if passed == checks else 1)

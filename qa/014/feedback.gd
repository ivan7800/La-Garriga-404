extends SceneTree
var failed:=false

func check(ok:bool,what:String):
	if not ok:failed=true
	print("PASS: " if ok else "FAIL: ",what)

func _initialize():
	if not OS.get_environment("XDG_DATA_HOME").is_absolute_path() or not DirAccess.get_files_at("user://").is_empty():
		quit(2)
		return
	call_deferred("run")

func run():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	var c=g.campaign
	c.switch(1)
	c.chapter=4
	c.phase=1
	c.sync()
	g.character.position=c.location()+Vector3.RIGHT*1.6
	c.combat_clock=c.ATTACK_PERIOD[c.faction]-0.3
	c.tick(0.05)
	check(c.warning,"attack telegraphed before damage")
	var health:int=c.health
	Input.action_press("cover")
	c.tick(0.30)
	Input.action_release("cover")
	check(not c.warning and c.health==health-3,"cover mitigates incoming strike")
	check(c.hit(false) and g.ambience.impact_player.playing,"melee sound")
	var side:float=c.punch_side
	c.tick(0.28)
	Input.action_press("strike")
	c.tick(0.02)
	Input.action_release("strike")
	check(c.pending_strike and c.enemy_hp==65,"queue tap without premature damage")
	c.tick(0.07)
	check(not c.pending_strike and c.enemy_hp==30 and c.punch_side!=side,"consume once with opposite arm")
	await g.drain_audio()
	g.queue_free()
	await process_frame
	var pilot=load("res://overdrive/pilot.tscn").instantiate()
	root.add_child(pilot)
	await physics_frame
	pilot.hit("front",18)
	check(pilot.kick>0 and pilot.sparks.visible and pilot.audio.impact_player.playing,"impact feedback")
	pilot.command("V")
	pilot.command("M")
	pilot.hit("left",20)
	pilot.update_view(0.05)
	check(pilot.kick==0 and not pilot.sparks.visible and not pilot.audio.impact_player.playing and pilot.cam.fov==65,"comfort and mute")
	pilot.reset(false)
	check(not pilot.sparks.visible and pilot.kick==0,"reset clears impulse")
	await pilot.drain_audio()
	print("LG404_FEEDBACK ",not failed)
	quit(1 if failed else 0)

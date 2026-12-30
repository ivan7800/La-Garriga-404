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
	g.driving=false
	g.character.position=g.city.avenue.post(0)
	check(not g.near_signal(),"campaign isolated")
	c.switch(3)
	var before=c.cash
	for i in 3:
		g.character.position=g.city.avenue.post(i)
		check(g.near_signal() and g.interact(),"post %d"%i)
		check(not g.near_signal(),"no repeat")
		c.serial=-1
		c.signal_step=0
		c.restore()
		check(c.signal_step==i+1,"restore")
		if i<2:check(g.target_position()==g.city.avenue.post(i+1),"GPS")
	check(c.cash==before+250 and not g.signal_route(),"payout")
	# The audio mixer runs on wall time even with --fixed-fps.
	var deadline:=Time.get_ticks_msec()+1200
	while Time.get_ticks_msec()<deadline:
		OS.delay_msec(8)
		await process_frame
	await g.drain_audio()
	quit(1 if failed else 0)

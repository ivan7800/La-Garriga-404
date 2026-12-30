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
	var f=g.feedback
	var dt:=1.0/60
	for car in [g.blue,g.red]:
		f.update_car(car,dt,10,true,false,0)
		check(f.brake!=null and f.brake.emission_enabled,"brake lens")
		if not f.brake:continue
		f.update_car(car,dt,-3,false,false,0)
		check(f.reverse.visible and not f.brake.emission_enabled,"reverse only")
		f.update_car(car,dt,9,true,false,1)
		check(f.brake.emission_energy_multiplier<2 and not f.reverse.visible,"damaged rear")
		f.release_car()
		check(not car.get_node("Coachwork/Reverse").visible,"parked")
	check(f.bump(Vector3(0,0,16))>0.05 and f.bump(Vector3(8,0,16))==0,"cushion width")
	g.blue.rotation.y=0
	g.blue.position=Vector3(0,0,17.385)
	for i in 12:f.update_car(g.blue,dt,0,false,false,0)
	check(f.lift>0.01,"front axle reacts")
	g.blue.position=Vector3(0,0,0)
	for i in 200:
		g.blue.position.z-=0.31
		f.update_car(g.blue,dt,17,true,true,0)
	check(f.count==160 and f.strips.visible_instance_count==160,"bounded tyre marks")
	var last:int=f.cursor
	g.blue.position.z=220
	f.update_car(g.blue,dt,17,true,true,0)
	check(f.cursor==last,"no teleport streaks")
	f.reset()
	check(f.count==0 and f.lift==0 and f.strips.visible_instance_count==0,"clear")
	await g.drain_audio()
	g.queue_free()
	await process_frame
	var pilot=load("res://overdrive/pilot.tscn").instantiate()
	root.add_child(pilot)
	await physics_frame
	pilot.set_physics_process(false)
	pilot.advance(dt,[1.0,0.0,true,false])
	check(pilot.feedback.braking,"OVERDRIVE brakes")
	pilot.reset(true)
	check(not pilot.feedback.braking and pilot.feedback.active==null,"chase reset")
	await pilot.drain_audio()
	quit(1 if failed else 0)

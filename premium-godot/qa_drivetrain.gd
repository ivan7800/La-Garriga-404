extends SceneTree
var failed:=false
func check(ok:bool,what:String)->void:
	print("PASS: " if ok else "FAIL: ",what)
	failed=failed or not ok
func _initialize()->void:call_deferred("run")
func run()->void:
	var t=preload("res://drivetrain.gd").new()
	var gears:Dictionary={}
	for i in 600:
		var speed:=minf(32.0,i*0.075)
		t.update(1.0/60,speed,1.0,32,0,false,false,8,1)
		gears[t.gear]=true
		check_rpm(t)
	check(gears.size()==5 and t.shifts>=4 and t.gear==5,"automatic gear changes 1–5")
	check(t.rpm<=t.REDLINE and t.rpm>3500,"high-speed RPM bounded")
	for i in 600:
		t.update(1.0/60,maxf(0.0,32.0-i*0.08),0.0,32,0,false,false,8,1)
		check_rpm(t)
	check(t.gear==1 and t.label=="N","downshift and idle")
	for i in 40:t.update(1.0/60,-3,-1,32,0,false,false,8,1)
	check(t.label=="R" and t.rpm>t.IDLE,"reverse tachometer")
	for i in 60:t.update(1.0/60,4,0.7,32,2,false,false,8,1)
	check(t.label=="M2" and t.gear==2,"manual mode preserved")
	t.update(1.0/60,4,0.7,32,2,true,false,8,1)
	check(t.label=="N","clutch neutral")
	for i in 60:t.update(1.0/60,0,0,32,3,false,true,8,1)
	check(t.rpm==0 and not t.powered,"stall silences engine")
	t.update(1.0/60,5,0.2,12,0,false,false,6,2)
	check(t.label=="BICI" and t.rpm==0 and not t.powered,"bicycle is unpowered")
	t.reset()
	check(t.gear==1 and t.label=="N","vehicle exchange reset")
	var g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.sim.choose(1,true)
	g.menu.close()
	g.toggle_landscape()
	var live=g.landscape
	var p:=Vector3(200,0,384)
	var transform:=Transform3D(Basis.looking_at(Vector3.RIGHT),p)
	var pose:=preload("res://terrain_axles.gd").sample(live,transform,2.77,1.52)
	check(pose.is_finite() and pose.x>0.035,"four-wheel uphill chassis pitch")
	var inverse:=preload("res://terrain_axles.gd").sample(live,Transform3D(Basis.looking_at(Vector3.LEFT),p),2.77,1.52)
	check(absf(pose.x+inverse.x)<0.005 and absf(pose.y+inverse.y)<0.005,"reverse heading flips pitch and cross slope")
	g.driving=true
	g.car.position=p
	g.car.rotation.y=-PI/2
	g.car_speed=8
	g.drive(1.0/60)
	live.sync_view()
	g.ambience.muted=false
	g.ambience.mix(g,1.0)
	check(g.transmission.rpm>0 and is_equal_approx(g.ambience.engine.pitch_scale,g.transmission.sound_pitch()),"game audio follows tachometer")
	check(live.axle_pose.is_finite(),"projected vehicle uses DEM axle pose")
	await g.drain_audio()
	g.queue_free()
	await process_frame
	print("LG404_DRIVETRAIN ",not failed)
	quit(1 if failed else 0)
func check_rpm(t:RefCounted)->void:
	if not is_finite(t.rpm) or t.rpm<0 or t.rpm>t.REDLINE+0.01 or t.drive_factor()<0.66 or t.drive_factor()>1.01:
		failed=true

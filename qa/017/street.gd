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
	var a=g.city.avenue
	check(a.cafes.size()==3,"three forecourts")
	for cafe in a.cafes:
		for i in 3:check(cafe.position.distance_to(a.post(i))>5,"clear of Radio 404")
		for actor in g.population.actors:
			if actor.motor:continue
			var foot=Geometry3D.get_closest_point_to_segment(cafe.position,actor.a,actor.b)
			if cafe.position.distance_to(foot)<2.1:check(false,"walkway clearance")
	for time in [7.9,8.0,13.0,16.0,19.0,22.0]:
		a.trading(time,false)
		check(a.cafes[0].visible==(time>=8 and time<22),"opening hours "+str(time))
	a.trading(14,true)
	check(a.menus[0].text=="MENÚ DEL DIA","Catalan lunch menu")
	g.driving=false
	g.character.position=a.cafes[0].position+Vector3.RIGHT
	g.ambience.cafe_sound(g,3.0)
	check(g.ambience.cups.playing,"crockery event")
	g.ambience.muted=true
	g.ambience.cafe_sound(g,0.1)
	check(not g.ambience.cups.playing,"mute")
	g.ambience.muted=false
	g.character.position=Vector3(80,0,80)
	g.ambience.cafe_sound(g,30)
	check(not g.ambience.cups.playing,"out of range")
	var pop=g.population
	pop.traffic_positions=PackedVector3Array([Vector3(0,0,-7)])
	check(pop.following_speed(Vector3.ZERO,Vector3.FORWARD,7.2,1.0)<pop.following_speed(Vector3.ZERO,Vector3.FORWARD,7.2),"larger wet gap")
	g.climate.hour=14
	g.climate.wetness=0
	var walker=pop.actors.filter(func(item):return not item.motor)[0]
	walker.body.position=a.cafes[0].position+Vector3.RIGHT*2.7
	walker.wait=0
	pop.advance(0.016)
	check(walker.cafe_seen and walker.wait>3,"lunch pause")
	g.patrol.level=1
	g.character.position=walker.body.position+Vector3.RIGHT*6
	pop.advance(0.016)
	check(walker.wait==0,"panic overrides pause")
	await g.drain_audio()
	quit(1 if failed else 0)

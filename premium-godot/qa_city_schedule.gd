extends SceneTree
var failed:=false
func check(ok:bool,what:String)->void:
	print("PASS: " if ok else "FAIL: ",what)
	failed=failed or not ok
func _initialize()->void:call_deferred("run")
func run()->void:
	var g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.sim.choose(1,true)
	g.menu.close()
	g.climate.hour=10.0
	var pop=g.population
	var s=g.sim
	var expected:int=s.N
	var identities:Dictionary={}
	var routes:=0
	var max_requests:=0
	for step in 60:
		var old:=0
		for a in pop.actors:
			if not a.motor and a.get("stamp",-1)==s.d.day*24+10:old+=1
		pop.advance(0.016)
		var fresh:=0
		for a in pop.actors:
			if not a.motor and a.get("stamp",-1)==s.d.day*24+10:fresh+=1
		max_requests=maxi(max_requests,fresh-old)
	for a in pop.actors:
		if a.motor:continue
		if a.has("resident_id"):
			identities[a.resident_id]=true
			if not a.journey.is_empty():routes+=1
	check(identities.size()==expected,"46 unique named residents")
	check(max_requests==1,"one route request per simulation update")
	check(routes>=expected/2,"majority of named residents have navigable routes")
	print("LG404_CITY_ROUTES ",routes,"/",expected)
	var arrival:Dictionary={}
	for a in pop.actors:
		if a.motor or a.journey.is_empty():continue
		var place:int=a.resident_place
		var end:Vector3=a.journey[-1]
		if end.distance_squared_to(g.venues.SITES[place])<=100 and (place in [12,13,14] or g.venues.is_open(place)):
			arrival=a
			break
	check(not arrival.is_empty(),"real route ends near open venue")
	if not arrival.is_empty():
		arrival.body.position=arrival.journey[-1]
		arrival.cursor=arrival.journey.size()-1
		pop.resident_goal(arrival)
		check(arrival.has("arrived_stamp") and not arrival.body.visible and arrival.body.collision_layer==0 and not arrival.tag.visible,"arrived resident removed from street collision")
		var old_place:int=arrival.resident_place
		var changed:=false
		for h in range(11,24):
			g.climate.hour=float(h)
			if s.destination(arrival.resident_id)!=old_place:
				changed=true
				break
		for step in 60:pop.advance(0.016)
		check(changed and not arrival.has("arrived_stamp") and arrival.body.visible and arrival.body.collision_layer==2,"resident leaves venue when destination changes")
	s.d.day+=1
	g.climate.hour=23.0
	for i in 60:pop.advance(0.016)
	var stable:=true
	var home:=true
	for a in pop.actors:
		if a.motor:continue
		stable=stable and a.get("resident_id",-1)==a.slot and a.stamp==s.d.day*24+23
		home=home and a.resident_place in [12,13,14]
	check(stable,"resident identity persists after midnight and day increment")
	check(home,"night schedule targets residences")
	s.choose(2,true)
	g.menu.close()
	pop.advance(0.016)
	var cleared:=true
	for a in pop.actors:
		if a.motor:continue
		cleared=cleared and not a.has("journey") and not a.has("arrived_stamp") and not a.tag.visible
	check(cleared,"non-life modes restore classic street behavior")
	await g.drain_audio()
	g.queue_free()
	await process_frame
	print("LG404_CITY_SCHEDULE ",not failed)
	quit(1 if failed else 0)

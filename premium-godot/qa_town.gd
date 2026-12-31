extends SceneTree
var failed:=false
func check(ok:bool,what:String)->void:
	print("PASS: " if ok else "FAIL: ",what)
	if not ok:failed=true
func _initialize()->void:
	if not OS.get_environment("XDG_DATA_HOME").is_absolute_path() or not DirAccess.get_files_at("user://").is_empty():
		quit(2)
		return
	call_deferred("run")
func run()->void:
	Engine.set_meta("lg_profile",-OS.get_process_id())
	var g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	var c=g.campaign
	var w=g.town
	c.mode=3
	c.cash=10000
	g.menu.open("town")
	w.manage(0)
	w.manage(0)
	w.manage(1)
	check(w.home and w.decor==1 and w.garage and c.cash==5740,"buy home, decorate, buy workshop")
	g.character.position=g.venues.SITES[11]
	g.venues.visit()
	check(g.venues.inside==11,"studio entrance")
	g.venues.leave()
	for i in 3:
		g.driving=true
		var funds:int=c.cash
		w.start(i)
		for j in 3:
			g.car.position=g.venues.SITES[w.RUNS[i][j]]
			g.car_speed=4
			w.tick(2.1)
			check(w.leg==j,"moving car cannot settle a stop")
			g.car_speed=0
			w.tick(2.1)
		check(w.job==-1 and c.cash==funds+w.PAY[i] and w.rep[i]==1,"complete shift "+str(i))
	var earned:int=w.till
	w.manage(2)
	var after:int=c.cash
	w.manage(2)
	check(earned>0 and w.till==0 and c.cash==after,"till collected once")
	var snap:Array=w.snapshot()
	w.restore([0,0,0,0,0,0,0,0])
	c.serial=0
	c.restore()
	check(w.snapshot()==snap,"reload town progress")
	w.start(0)
	w.tick(301)
	check(w.job==-1,"expire shift")
	g.driving=false
	g.character.position=g.venues.SITES[0]
	g.menu.open("transit")
	w.travel(3)
	check(g.character.position.distance_to(g.venues.SITES[3])<1 and c.cash==after-12,"bus destination and fare")
	g.character.position=g.venues.SITES[0]
	for k in 2:
		w.board()
		w.ride(6)
		check(w.rail_time>0 and not g.character.visible,"in transit")
		w.ride(6)
		check(g.character.visible and g.character.position.distance_to(w.NORTH if k==0 else g.venues.SITES[0])<1,"train destination")
	var l=w.life
	w.load_job([1,4,50])
	check(w.job==-1,"reject invalid job stage")
	w.start(1)
	g.driving=true
	g.car.position=g.venues.SITES[11]
	w.tick(2.1)
	g.menu.pinned=28
	w.tick(50)
	check(w.job==1 and w.leg==1 and w.timeout>297,"detour pauses work")
	c.serial=0
	c.restore()
	check(w.job==1 and w.leg==1 and w.vehicle==null and w.tracking(),"durable shift checkpoint")
	w.abandon()
	g.driving=false
	c.serial=0
	c.restore()
	check(w.job<0,"cancel persists")
	g.menu.open("living")
	for id in ["neighbour","garage40","walk40","sell_shop","sell_flat","estate","transit","town","living"]:
		g.menu.open(id)
		check(g.menu.row<=8 and g.menu.first!=null,id+" buttons fit")
	g.menu.close()
	var funds:int=c.cash
	l.guide()
	for i in l.STOPS.size():
		var p:Vector3=g.target_position()
		var net:AStar3D=g.patrol.foot
		check(net.get_closest_point(p)>=0 and l.stamps==i and g.menu.pinned==100,"heritage stop "+str(i))
		g.character.position=p
		l.tick(0.1)
	l.tick(1)
	check(l.stamps==13 and c.cash==funds+720 and g.menu.pinned<0,"passport paid once")
	g.driving=true
	g.scenery.red=true
	g.car.position=g.scenery.CROSSINGS[0]
	g.car_speed=10
	l.tick(1)
	l.tick(11)
	check(l.fines==60,"single ticket at crossing")
	l.action("pay")
	check(l.fines==0 and c.cash==funds+660,"ticket paid")
	g.driving=false
	g.car_speed=0
	g.climate.hour=11
	g.character.position=g.venues.SITES[37]
	g.venues.visit()
	l.action("tyres")
	check(l.tyres and c.cash==funds+210,"wet tyres at workshop")
	g.venues.leave()
	g.character.position=g.venues.SITES[0]
	g.venues.visit()
	l.play()
	for n in range(3,10):
		l.begin_input()
		for key in l.sequence.duplicate():l.press(key)
	check(l.phase=="win" and l.best==9,"memory game victory")
	l.play()
	l.begin_input()
	l.press((l.sequence[0]+1)%4)
	check(l.phase=="lost" and l.best==9,"record survives mistake")
	g.venues.leave()
	l.express=false
	var routes:=0
	for a in w.STOPS:
		for b in w.STOPS:
			if a!=b and l.road_route(a,b).size()>1:routes+=1
	check(routes==30,"panoramic connections "+str(routes))
	funds=c.cash
	w.travel(3)
	check(l.bus!=null and not g.character.visible,"panoramic board")
	if l.bus!=null:
		l.advance_bus(1)
		l.advance_bus(25)
	check(l.bus==null and g.character.visible and c.cash==funds-12,"panoramic arrival charged once")
	var old:Array=l.snapshot()
	l.restore([0,0,0,0,1])
	c.serial=0
	c.restore()
	check(l.snapshot()==old,"restore city progress")
	funds=c.cash
	l.action("sell_shop")
	l.action("sell_shop")
	l.action("sell_flat")
	check(not w.home and not w.garage and c.cash==funds+3150,"sale cannot repeat")
	check(g.city.hands.size()==8,"clock hands")
	for k in 3:
		for attempt in 20:
			g.scenery.dispatch(g)
			if g.scenery.incident.visible:break
		check(g.scenery.dispatch_kind==k and g.scenery.responder.visible,"response "+str(k))
		g.scenery.urban_tick(g,33)
		check(not g.scenery.responder.visible,"incident cleared")
	await g.drain_audio()
	g.queue_free()
	await process_frame
	print("LG404_TOWN ",not failed)
	quit(1 if failed else 0)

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
	await g.drain_audio()
	g.queue_free()
	await process_frame
	print("LG404_TOWN ",not failed)
	quit(1 if failed else 0)

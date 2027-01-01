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
	var s=g.sim
	var c=g.campaign
	var m=g.menu
	var v=g.venues
	c.cash=5000
	s.choose(1,true)
	g.climate.hour=10
	s.finance("rent")
	m.close()
	g.character.position=v.SITES[11]
	v.visit()
	check(v.inside==11 and s.d.rent==1,"room rented")
	v.service(11)
	check(g.climate.hour==16,"rest advances clock")
	s.depart(35)
	check(v.inside==-1 and m.pinned==55,"home to market")
	g.toggle_landscape()
	g.update_landscape()
	check(g.landscape.visible and g.landscape.copies.has(g.blue) and not g.paused,"live view and car")
	g.character.position=g.blue.position+Vector3.RIGHT*2.3
	g.interact()
	check(g.driving,"enter running vehicle")
	var start:Vector3=g.car.position
	Input.action_press("forward")
	for k in 45:
		await physics_frame
		g.drive(1.0/60)
		g.update_camera(0.016)
		g.update_landscape()
	Input.action_release("forward")
	check(g.car.position.distance_to(start)>0.5 and g.landscape.cam.position.y>200,"drive on live projection")
	g.car_speed=0
	g.interact()
	check(not g.driving,"park and walk")
	g.character.position=v.SITES[35]
	v.visit()
	g.update_landscape()
	check(v.inside==35 and not g.landscape.visible and g.cam.cull_mask!=0,"market interior")
	for i in 3:
		var old:int=c.cash
		g.character.position=v.address(35)+s.shelf_pos(v.sets[35],i)+Vector3.RIGHT*0.8
		g.interact()
		check(s.d.stock[i]==2 and c.cash==old-s.price(i) and not g.paused,"shelf "+str(i))
	v.leave()
	g.update_landscape()
	check(g.landscape.visible,"return to district")
	var old_cash:int=c.cash
	s.counter(1)
	check(c.cash==old_cash,"remote purchase refused")
	g.character.position=g.START
	g.population.advance(0.016)
	var a=g.population.actors[24]
	a.body.position=g.START+Vector3.RIGHT*1.5
	a.tag.show()
	var id:int=s.street_person()
	check(id>=0,"street conversation")
	if id>=0:
		s.social(id,0)
		s.social(id,0)
		check(s.d.bond[id]==1,"one encounter")
	m.close()
	g.character.position=v.SITES[11]
	v.visit()
	check(c.save(),"home saved")
	await g.drain_audio()
	g.queue_free()
	await process_frame
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	v=g.venues
	s=g.sim
	check(v.inside==11 and s.d.stock==[2,2,2] and s.d.bond[id]==1,"return home with groceries and friendship")
	v.leave()
	var last:Vector3=g.character.position
	s.resume_stop({"point":Vector3(9000,0,0),"yaw":0.0})
	check(g.character.position==last,"invalid stop ignored")
	g.toggle_landscape()
	await g.drain_audio()
	g.queue_free()
	await process_frame
	print("LG404_WORLD ",not failed)
	quit(1 if failed else 0)

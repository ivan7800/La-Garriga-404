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
	var m=g.menu
	var v=g.venues
	m.close()
	g.driving=false
	c.switch(3)
	var funds:int=c.money()
	var old:=ConfigFile.new()
	check(c.read_int(old,"pont_step",4)==0,"legacy default")
	for step in 4:
		var site:int=m.PONT_STOPS[step]
		c.ca=step%2==1
		m.open("map")
		m.first.pressed.emit()
		check(m.page=="pont","journal")
		m.first.pressed.emit()
		check(m.pinned==site+20 and g.target_position()==v.SITES[site],"GPS")
		g.character.position=v.SITES[site]
		v.visit()
		m.open("phone")
		await process_frame
		for child in m.layer.get_children():
			if child is Button and child.get_rect().end.y>646:check(false,"phone overflow "+child.text)
		m.first.pressed.emit()
		check(m.page=="pont" and v.inside==site,"venue")
		if step==3:
			m.first.pressed.emit()
			check(c.pont_step==3 and c.money()==funds,"wrong answer")
			var hp:int=c.health
			c.health=101 # Invalid snapshot forces a failed save without touching disk.
			m.pont_advance(step,17)
			check(c.pont_step==3 and c.money()==funds,"failed save rolls back reward")
			c.health=hp
			m.pont_advance(step,17)
		else:m.first.pressed.emit()
		check(c.pont_step==step+1,"step")
		c.serial=-1
		c.pont_step=0
		c.restore()
		check(c.pont_step==step+1,"restored")
		if step<3:
			m.close()
			v.leave()
	check(c.money()==funds+350,"payout")
	m.pont_advance(3,17)
	check(c.money()==funds+350,"no second payout")
	m.first.pressed.emit()
	check(v.at_home and v.inside==14 and not g.paused,"private room")
	await physics_frame
	var p:Vector3=v.address(14)
	var ray:=PhysicsRayQueryParameters3D.create(p+Vector3.UP,p-Vector3.UP,1,[g.character.get_rid()])
	check(g.get_world_3d().direct_space_state.intersect_ray(ray).get("collider")==v.sets[14].furniture,"apartment floor")
	g.climate.hour=21
	c.health=36
	g.interact()
	m.flat_service(true)
	check(c.health==100 and g.climate.hour==3 and c.money()==funds+350,"free sleep")
	var coat:int=v.coat
	g.interact()
	m.flat_service(false)
	check(v.coat!=coat,"wardrobe")
	var paid_coat:int=v.coat
	c.serial=-1
	c.pont_step=0
	v.coat=coat
	c.restore()
	check(c.pont_step==4 and v.coat==paid_coat and g.climate.hour==3 and c.money()==funds+350,"home progress survives reload")
	v.visit()
	check(not v.at_home and v.inside==-1 and g.character.position==v.SITES[14],"street return")
	await g.drain_audio()
	quit(1 if failed else 0)

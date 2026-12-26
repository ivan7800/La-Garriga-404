extends SceneTree
# Contact fixtures only. Does not certify a journey or mission completion.
func _initialize():
	if not OS.get_environment("XDG_DATA_HOME").is_absolute_path() or not DirAccess.get_files_at("user://").is_empty():
		push_error("Use an empty, temporary XDG_DATA_HOME")
		quit(2)
		return
	call_deferred("run")

func run():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.menu.close()
	var c=g.campaign
	var checked:=0
	var failed:=0
	for mode in [1,2]:
		c.switch(mode)
		for index in (45 if mode==1 else 80):
			if mode==1:c.chapter=index
			else:c.errands=index
			g.reset_position()
			if c.task()[3] not in ["drive","escape","timed"]:continue
			checked+=1
			var contact:Vector3=c.location()
			g.venues.fuel=0.0
			g.blue.set_meta("damage",100)
			g.blue.set_meta("parts",Vector4i(100,100,100,100))
			g.character.position=contact+Vector3.RIGHT*9
			var remote:bool=g.dispatch()
			g.character.position=contact+Vector3.RIGHT*6
			var delivered:bool=g.dispatch()
			# Delivery must refuse occupied lanes. Wait for moving traffic.
			var waits:=0
			while not delivered and waits<20:
				waits+=1
				for tick in Engine.physics_ticks_per_second:await physics_frame
				delivered=g.dispatch()
			if waits:print("WAIT contact ",mode,".",index+1," seconds ",waits," delivered ",delivered)
			var serviced:bool=g.venues.fuel>=55 and g.car.get_meta("damage")==0 and g.condition.parts(g.car)==Vector4i.ZERO
			if remote or not delivered or not serviced or not g.parked(contact) or c.phase!=0:
				print("FAIL contact ",mode,".",index+1," at ",contact," remote ",remote," delivered ",delivered," serviced ",serviced)
				failed+=1
	print("LG404_CONTACT_FIXTURES checked ",checked," failed ",failed)
	await g.drain_audio()
	quit(0 if checked==63 and failed==0 else 1)

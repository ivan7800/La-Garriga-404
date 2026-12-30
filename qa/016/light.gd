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
	var h=g.climate.hour
	var w=g.climate.wetness
	var pos=g.cam.transform
	check(a.halos.multimesh.instance_count==32 and g.city.lamps.size()==32,"32 lanterns in one batch")
	g.menu.open("pause")
	g.menu.open_tour()
	check(g.menu.tour_buttons.size()==8,"five presets and three controls")
	for level in 4:
		g.quality=level
		g.apply_quality()
		for i in 5:
			g.menu.tour_buttons[i].pressed.emit()
			check(g.tour.index==i and g.climate.hour==g.tour.HOURS[i],"preview %d tier %d"%[i,level])
			check(a.rain.visible==(level>0 and i in [2,4]),"rain")
			check(a.halos.visible==(level>0 and i in [1,3,4]),"halos")
		g.menu.select_view(5)
		check(g.tour.index==4 and g.climate.wetness==1.0,"night rain across cameras")
		a.view(g.cam,1.0,true)
		check(not a.halos.visible and not a.rain.visible,"interior")
	g.menu.select_view(7)
	check(g.cam.transform==pos and g.climate.hour==h and g.climate.wetness==w,"restore")
	g.menu.open_tour()
	g.menu.select_view(4)
	g.menu.select_view(6)
	check(g.climate.hour==22.0 and g.climate.weather==1 and g.climate.wetness==1.0,"apply")
	await g.drain_audio()
	quit(1 if failed else 0)

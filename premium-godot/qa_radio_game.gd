extends SceneTree
var failed:=false
func check(ok:bool,what:String)->void:
	print("PASS: " if ok else "FAIL: ",what)
	failed=failed or not ok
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
	var m=g.menu
	var c=g.campaign
	var fm=g.ambience.fm
	m.open("services")
	m.open_radio("services")
	await process_frame
	check(m.page=="radio" and m.first!=null and m.radio_back=="services","radio accessible from services")
	var buttons:Array[Button]=[]
	for child in m.layer.get_children():
		if child is Button:buttons.append(child)
	check(buttons.size()==20,"all 12 frequencies and eight controls available")
	for b in buttons:
		check(b.position.x>=0 and b.position.y>=150 and b.position.x+b.size.x<=1280 and b.position.y+b.size.y<=720,"button fits viewport: "+b.text)
	m.radio_select(11)
	g.ambience.radio_mix(g,1.0,true)
	check(c.station==11 and c.radio and fm.station==11 and fm.primary.playing,"local station plays in tuner")
	m.radio_volume(-1)
	check(g.prefs.levels[0]==3,"radio volume independent")
	check(c.save(),"radio selection saved")
	c.station=0
	g.ambience.select_station(0)
	g.prefs.levels[0]=4
	c.serial=0
	c.restore()
	check(c.station==11 and fm.station==11 and g.prefs.levels[0]==3,"restore station above legacy range")
	m.close()
	g.ambience.muted=false
	g.driving=true
	g.ambience.radio_mix(g,1.0)
	check(absf(fm.primary.volume_db-(-11+g.prefs.gain(0)))<0.2,"driving mix")
	g.driving=false
	g.venues.inside=-1
	g.character.position=g.car.position+Vector3.RIGHT*2
	g.ambience.radio_mix(g,1.0)
	check(fm.primary.volume_db<-20 and fm.primary.volume_db>-40,"parked car has attenuated near field")
	g.character.position=g.car.position+Vector3.RIGHT*40
	g.ambience.radio_mix(g,1.0)
	check(fm.primary.volume_db<=-79,"radio inaudible away from car")
	g.venues.at_home=true
	g.ambience.radio_mix(g,1.0)
	check(fm.primary.volume_db>-25 and not fm.primary.stream_paused,"home radio")
	g.venues.at_home=false
	m.open_radio("settings")
	m.radio_toggle()
	g.ambience.radio_mix(g,1.0,true)
	check(not c.radio and fm.primary.volume_db<=-79,"power switch")
	m.radio_toggle()
	g.ambience.radio_mix(g,1.0,true)
	check(c.radio and fm.primary.volume_db>-25,"radio enabled again")
	await g.drain_audio()
	g.queue_free()
	await process_frame
	print("LG404_RADIO_GAME ",not failed)
	quit(1 if failed else 0)

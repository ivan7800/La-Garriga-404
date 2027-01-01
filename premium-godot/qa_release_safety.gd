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
	var c=g.campaign
	var m=g.menu
	var slot:int=0 if c.last_slot==1 else 1
	var blocked:String=c.prefix+str(slot)+".cfg.tmp"
	DirAccess.make_dir_absolute(blocked)
	var serial:int=c.serial
	var profile:int=g.profile
	m.open("pause")
	m.save_and_continue()
	check(m.page=="pause" and g.paused and c.serial==serial,"failed explicit save keeps game paused")
	m.open("slots")
	m.slot(2 if profile!=2 else 1)
	check(m.page=="slots" and g.profile==profile and c.serial==serial,"failed save prevents profile switch")
	var preferences:Dictionary=g.prefs.snapshot()
	m.change_option("contrast")
	check(preferences==g.prefs.snapshot(),"failed accessibility change rolled back")
	m.change_option("0")
	check(preferences==g.prefs.snapshot(),"failed volume change rolled back")
	var lang:bool=c.ca
	m.toggle("ca")
	check(c.ca==lang,"failed language change rolled back")
	var quality:int=g.quality
	m.toggle("quality")
	check(g.quality==quality and preferences==g.prefs.snapshot(),"failed graphic preset rolled back")
	var station:int=c.station
	var radio:bool=c.radio
	m.radio_select((station+1)%12)
	check(c.station==station and c.radio==radio and g.ambience.fm.station==station,"failed station change rolled back")
	m.radio_volume(-1)
	check(preferences==g.prefs.snapshot(),"failed FM volume restored")
	m.radio_toggle()
	check(c.radio==radio,"failed radio power change restored")
	g._notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	check(not g.closing and m.page=="pause" and c.serial==serial,"failed exit save keeps application open")
	DirAccess.remove_absolute(blocked)
	m.open("pause")
	m.save_and_continue()
	check(not g.paused and m.page=="" and c.serial==serial+1,"successful save resumes play")
	for ca in [false,true]:
		c.ca=ca
		for page in ["home","pause","phone","settings","access","bindings","radio","slots","echoes","case_archive","modes"]:
			m.open(page)
			var fit:=true
			var count:=0
			for child in m.layer.get_children():
				if child is Button:
					count+=1
					fit=fit and child.position.x>=0 and child.position.y>=0 and child.position.x+child.size.x<=1280 and child.position.y+child.size.y<=720
			check(fit and count>0,"visible button bounds "+page+" "+str(ca))
	await g.drain_audio()
	g.queue_free()
	await process_frame
	print("LG404_RELEASE_SAFETY ",not failed)
	quit(1 if failed else 0)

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
	var s=g.sim
	var c=g.campaign
	var v=g.venues
	s.choose(1,true)
	c.cash=500
	g.menu.close()
	var events=s.Events
	check(events.plan(6)[2]==35 and events.plan(7)[2]==15 and events.plan(5)[2]==5 and events.plan(1)[2]==17,"four distinct recurring events")
	check(events.active(6,7) and not events.active(6,15),"market hours bounded")
	var old:Dictionary=s.d.duplicate(true)
	old.erase("event_day")
	old.erase("event_count")
	s.restore(old)
	check(s.d.event_day==0 and s.d.event_count==0,"old save migration")
	s.d.day=6
	g.climate.hour=10
	var attendees:=0
	for i in s.N:
		s.valley.savings[i]=400
		s.valley.mood[i]=60
		if s.destination(i)==35:attendees+=1
	check(attendees>=8 and attendees<=10,"some residents schedule market attendance")
	s.d.vitals[4]=50
	s.attend_event()
	check(s.d.event_count==0,"remote attendance rejected")
	g.character.position=v.SITES[35]
	v.visit()
	g.menu.close()
	s.attend_event()
	check(s.d.event_count==1 and s.d.event_day==6 and s.d.vitals[4]==68,"local event registered")
	s.attend_event()
	check(s.d.event_count==1,"repeat attendance refused")
	c.restore()
	check(s.d.event_count==1 and s.d.event_day==6,"event participation saved")
	if v.inside>=0:v.leave()
	s.d.day=5
	g.climate.hour=12
	g.character.position=v.SITES[5]
	v.visit()
	var cash:int=c.cash
	s.attend_event()
	check(c.cash==cash-9 and s.d.event_count==2,"gastronomy event charges once")
	c.station=11
	for ca in [false,true]:
		c.ca=ca
		g.menu.open("weekend")
		check(g.menu.row<=8 and g.menu.first!=null,"event agenda bilingual layout "+str(ca))
		check(g.menu.radio_status().contains(events.name_for(5,ca)),"local radio reflects event "+str(ca))
	await g.drain_audio()
	g.queue_free()
	await process_frame
	print("LG404_EVENTS ",not failed)
	quit(1 if failed else 0)

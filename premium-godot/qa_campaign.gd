extends RefCounted
# Structural, state-transition and integration tests. Fixtures place actors at sites.
static func run(g:Node3D)->void:
	var c=g.campaign
	var s=preload("res://story.gd")
	g.reset_position()
	g.stage=11
	g.credits=5800
	g.require(c.prefix.contains("qa-"),"profile QA isolation")
	g.require(s.CHAPTERS.size()==30 and s.PEOPLE.size()==12,"scripted chapters and contacts")
	var graph:AStar3D=g.patrol.network
	var connected:=true
	for i in 20:
		var path:=graph.get_point_path(graph.get_closest_point(Vector3.ZERO),graph.get_closest_point(s.point(i)))
		if path.is_empty() or path[-1].distance_to(s.point(i))>5:connected=false;print("Isolated point ",i)
	g.require(connected,"all campaign sites connected to driving network")
	g.require(c.buy(1) and not c.buy(1) and c.ammo==12,"sidearm inventory and unique purchase")
	g.require(c.buy(4) and not c.buy(4) and c.money()==2900,"cafe purchase and balance")
	c.switch(1)
	c.chapter=3
	c.phase=1
	c.timer=0.1
	c.tick(0.2)
	g.require(c.phase==0 and c.chapter==3,"timeout retries without credit")
	c.chapter=0
	c.sync()
	var endings:={}
	for votes in 3:
		c.truth=votes
		endings[c.ending()]=true
	g.require(endings.size()==3,"three distinct story outcomes")
	c.truth=0
	for mode in [1,2]:
		c.switch(mode)
		var total:=30 if mode==1 else 40
		var verified:=0
		for i in total:
			var job:Array=c.task()
			if job.is_empty():break
			var motor:bool=job[3] in ["drive","escape","timed"]
			g.driving=motor
			g.car_speed=0
			g.car.position=c.location() if motor else Vector3(15,0,9)
			g.character.position=c.location()
			if not c.interact() or c.phase!=1:break
			if job[3]=="escape":
				if not g.patrol.level:break
				g.patrol.stop()
			g.character.position=c.location()+Vector3(0,0,0.5)
			if motor:g.car.position=c.location()
			if job[3]=="fight":
				if c.interact():break
				c.energy=100
				for count in 3:
					c.reload_time=0
					c.hit(false)
				if c.enemy_hp>0:break
			var before:int=c.money()
			if not c.interact():break
			if job[3]=="choice":c.decide(true)
			if c.phase!=0 or c.money()<=before:break
			verified+=1
		print("Campaign fixtures ",mode," ",verified,"/",total)
		g.require(verified==total,"all scripted objective transitions" if mode==1 else "all contract transitions")
	g.require(c.truth==3 and c.kills==12,"branch votes and encounters retained")
	g.require(not c.interact(),"no repeated final payout")
	g.reset_position()
	for id in [5,6,7]:
		g.character.position=g.GARAGE+Vector3.RIGHT*2
		g.require(c.buy(id) and g.request_vehicle(id)=="" and g.car==g.hired and g.driving,"garage delivery "+str(id))
		g.reset_position()
	c.save()
	var saved:int=c.money()
	c.chapter=0
	c.errands=0
	c.cash=0
	c.serial=0
	c.restore()
	g.require(c.chapter==30 and c.errands==40 and c.money()==saved,"story and bank restore")
	var slot:=FileAccess.open(c.prefix+str(c.last_slot)+".cfg",FileAccess.WRITE)
	slot.store_string("[life]\nn=0\n")
	slot.close()
	c.serial=0
	c.restore()
	g.require(c.serial>0 and c.chapter==30,"secondary profile checkpoint recovery")
	for page in ["home","settings","help","phone","map","store","slots","pause"]:
		g.menu.open(page)
		await g.get_tree().process_frame
		g.require(g.paused and g.menu.first.is_visible_in_tree(),"menu "+page)
	g.menu.close()
	g.require(not g.paused and g.hud.visible,"menu resumes gameplay")
	for i in 2:DirAccess.remove_absolute(ProjectSettings.globalize_path(c.prefix+str(i)+".cfg"))

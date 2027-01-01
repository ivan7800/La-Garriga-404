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
	var r=s.road
	var z=s.mystery
	c.cash=5000
	c.chapter=12
	c.mode=1
	c.phase=1
	s.choose(1)
	check(m.page=="mode_check" and c.mode==1 and c.phase==1,"confirmation protects active mission")
	s.choose(1,true)
	check(s.active(1) and m.page=="daily" and c.chapter==12,"life from story")
	var origin:Dictionary=s.d.duplicate(true)
	var bad:Dictionary=origin.duplicate(true)
	bad.bond=[0]
	s.restore(bad)
	check(s.d.kind==0 and s.d.bond.size()==46,"malformed social state rejected")
	var legacy:=origin.duplicate(true)
	for key in s.STALL_LIMITS:legacy.erase(key)
	s.restore(legacy)
	check(s.d==origin,"migrate pre-stall saves")
	s.restore(origin)
	for ca in [false,true]:
		c.ca=ca
		for id in ["modes","daily","friends","jobs50","offer50","bag50","stall80","bills","driving","beyond"]:
			m.open(id)
			check(m.row>0 and m.row<=8 and m.first!=null,id+" buttons "+str(ca))
	c.ca=false
	g.climate.hour=23
	s.finance("rent")
	s.finance("desk")
	s.finance("loan")
	s.pass_time(2)
	check(s.d.day==2 and s.d.debt==225 and s.d.loan==900 and c.cash==5690,"midnight rent and loan")
	s.finance("pay")
	check(s.d.debt==0 and c.cash==5465,"pay bill")
	g.character.position=v.SITES[11]
	v.visit()
	v.service(11)
	check(v.inside==11 and g.climate.hour==7 and s.d.vitals[2]==100,"sleep at rented studio")
	v.leave()
	s.finance("rent")
	s.d.day=6
	s.environment()
	check(s.street_market.visible and s.price(1)==4,"Saturday market")
	g.character.position=v.SITES[35]
	v.visit()
	var funds:int=c.cash
	s.buy(1)
	s.consume(1)
	check(s.d.stock[1]==1 and c.cash==funds-4 and s.d.vitals[1]==100,"groceries")
	var capital:int=c.cash
	var wallet_start:int=c.cash
	c.cash=-g.credits
	s.trade_stall(0)
	check(not s.d.permit and c.money()==0,"licence rollback on insufficient funds")
	c.cash=wallet_start
	s.trade_stall(0)
	s.trade_stall(0)
	check(s.d.permit==1 and c.cash==capital-180,"single market licence")
	s.trade_stall(1)
	check(v.sets[35].has_node("FruitStand"),"stall visible indoors")
	var clients:Array=s.buyers(9)
	var wallet:int=s.valley.savings[clients[0]]
	s.trade_stall(9)
	var receipts:int=c.cash
	check(s.d.sold==12 and s.d.crates==0 and receipts==capital-180-72+108,"stall settlement")
	check(s.valley.savings[clients[0]]==wallet-9,"buyers pay from savings")
	s.trade_stall(1)
	s.trade_stall(15)
	check(c.cash==receipts-72 and s.d.crates==12,"no duplicate daily sales")
	v.leave()
	s.trade_stall(1)
	check(s.d.crates==12,"remote purchase denied")
	funds=c.cash
	g.climate.hour=13
	g.character.position=v.SITES[3]
	v.visit()
	s.refresh_room()
	var person:int=s.present()
	check(person>=0 and is_instance_valid(s.resident),"resident present in venue")
	s.social(person,1)
	s.social(person,1)
	check(s.d.bond[person]==2 and c.cash==funds-20,"one meeting per day")
	var client:int=s.present()
	var product:int=s.request_item(client)
	var bid:int=s.offer_price(client)
	var saved_funds:int=c.cash
	var prev_budget:int=s.valley.savings[client]
	var quantity:int=s.d.stock[product]
	s.help_resident(client,product,bid+1)
	check(s.d.stock[product]==quantity,"reject stale price")
	s.help_resident(client,product,bid)
	s.help_resident(client,product,bid)
	check(bid>0 and s.d.stock[product]==quantity-1 and s.valley.savings[client]==prev_budget-bid and c.cash==saved_funds+bid,"neighbour sale exactly once")
	var friend:int=s.present()
	var gift:int=s.request_item(friend)
	s.valley.savings[friend]=5
	s.d.stock[gift]=1
	s.help_resident(friend,gift,0)
	check(s.d.bond[friend]==3 and s.valley.savings[friend]==5 and s.d.stock[gift]==0,"gift protects household savings")
	v.leave()
	g.character.position=v.SITES[36]
	v.visit()
	m.open("weekend")
	m.open("darts")
	var screen=m.layer.get_child(-1)
	for child in m.layer.get_children():
		if child.has_method("aim"):screen=child
	screen.cursor=Vector2.ZERO
	screen.aim()
	screen.aim()
	check(screen.score==50 and screen.shots.size()==1,"darts bullseye")
	await process_frame
	s.d.vitals[0]=10.0
	s.eat(0)
	check(s.d.vitals[0]==40,"restaurant")
	v.leave()
	g.climate.hour=18
	g.character.position=v.SITES[17]
	v.visit()
	m.open("weekend")
	m.open("film50")
	for child in m.layer.get_children():
		if child.has_method("aim"):screen=child
	check(m.row==1 and screen.movie,"cinema")
	await process_frame
	v.leave()
	s.d.day=7
	s.environment()
	check(not s.street_market.visible,"market closes")
	for i in 20:
		c.ca=i%2==1
		s.d.day+=1
		s.d.debt=0
		s.hiring(i)
		g.climate.hour=s.Work.ROLES[i][4]
		var start:int=s.office()
		g.character.position=v.SITES[start]
		m.pinned=20+start
		var prompted:bool=s.work_action() and m.page=="shift50"
		s.punch()
		var end:int=s.office()
		m.pinned=20+end
		g.character.position=v.SITES[end]
		var delivery:bool=s.work_action() and m.page=="task50"
		funds=c.cash
		var test=s.practice
		test.start()
		match test.KIND[i]:
			0:
				for n in 4:
					if (n==test.answer_key if i!=0 else test.options[n]!=test.target[n]):test.action(n)
			1:
				for mask in 8:
					var result:int=test.value
					for n in 3:
						if mask&(1<<n):result=result^test.switches[n]
					if result==test.target[0]:
						for n in 3:
							if mask&(1<<n):test.action(n)
						break
			2:
				for n in test.target:test.action(n)
			3:
				for n in test.target:
					test.start_ms=Time.get_ticks_msec()-roundi((200-n if i==17 else n)/0.072)
					test.action(0)
			4:
				var paths:={test.value:[]}
				var todo:=[test.value]
				while not todo.is_empty() and not paths.has(test.target[0]):
					var pos:int=todo.pop_front()
					for n in 3:
						var next:int=pos+test.options[n]
						if next<mini(test.value,test.target[0]) or next>maxi(test.value,test.target[0]) or paths.has(next):continue
						paths[next]=paths[pos]+[n]
						todo.append(next)
				for n in paths.get(test.target[0],[]):test.action(n)
		check(test.solved,"practical "+str(i))
		test.collect()
		test.collect()
		check(prompted and delivery and start!=end and s.d.xp[i]==1 and c.cash==funds+s.Work.ROLES[i][5]+90,"career "+str(i))
	for k in 2:
		s.d.day+=1
		g.climate.hour=14
		g.character.position=v.SITES[s.office()]
		s.punch()
		g.character.position=v.SITES[s.office()]
		s.answer(false)
	check(not s.d.career,"two mistakes end contract")
	s.d.needs=0
	var old:Array=s.d.vitals.duplicate()
	s.age(1,false)
	check(old==s.d.vitals,"needs optional")
	c.save()
	var snap:Dictionary=s.d.duplicate(true)
	s.reset()
	c.serial=0
	c.restore()
	check(snap==s.d and c.chapter==12,"simulation save reload")
	var valley=s.valley
	valley.simulate()
	var economy:Array=valley.snapshot().duplicate(true)
	valley.simulate()
	check(economy==valley.snapshot(),"single economy tick")
	var named:=0
	var moving:=0
	g.climate.hour=10
	for step in 18:g.population.advance(0.05)
	for actor in g.population.actors:
		if actor.has("journey") and not actor.journey.is_empty():
			named+=1
			var before_pos:Vector3=actor.body.position
			g.population.advance(0.05)
			if before_pos.distance_to(actor.body.position)>0.01:moving+=1
	check(named>0 and moving>0,"visible residents follow scheduled routes")
	var saved_hour:float=g.climate.hour
	var saved_day:int=s.d.day
	s.d.day=6
	g.climate.hour=16
	valley.savings[0]=10
	check(s.destination(0)==15,"free activity")
	valley.savings[0]=400
	valley.mood[0]=5
	check(s.destination(0)==19,"exercise")
	valley.mood[0]=90
	check(s.destination(0)==33,"creative activity")
	var accessible:=true
	for day in range(1,8):
		s.d.day=day
		for hour in 24:
			g.climate.hour=hour
			for i in 46:
				if not v.is_open(s.destination(i)):accessible=false
	check(accessible,"7728 open destinations")
	s.d.day=saved_day
	g.climate.hour=saved_hour
	valley.restore(economy)
	var visitor:int=valley.invitation()
	g.character.position=v.SITES[s.destination(visitor)]
	v.visit()
	m.open("neighbours60")
	valley.meet()
	check(valley.accepted==s.d.day,"meeting recorded")
	v.leave()
	s.choose(2)
	g.population.advance(0.05)
	check(not g.population.actors.any(func(a):return a.has("journey") or (a.has("tag") and a.tag.visible)),"detach resident routes on mode change")
	g.driving=true
	var road=s.road
	check(road.slope_rate(7.5,0.1,10)<7.5 and road.slope_rate(7.5,-0.1,10)>7.5,"slope acceleration")
	check(road.slope_rate(12.0,-0.1,-5)<12.0 and road.slope_rate(12.0,0.1,-5)>12.0,"grade braking and reverse")
	check(road.slope_rate(4.2,0.0,8)==4.2 and road.slope_rate(4.2,0.12,0)==4.2,"level and stopped")
	check(not road.elevation_text().is_empty(),"altimeter")
	var slope:float=road.Terrain.grade(g.car.position,Vector3.FORWARD)
	check(is_equal_approx(slope,-road.Terrain.grade(g.car.position,Vector3.BACK)),"reversed road grade")
	m.open("course60")
	valley.start()
	g.car_speed=12
	valley.tick(2)
	g.car_speed=0
	for point in valley.TOUR:
		g.car.position=v.SITES[point]
		valley.tick(2.1)
	check(valley.checkpoint<0 and valley.record==97,"seven stops and speed penalty")
	valley.record=0
	c.serial=0
	c.restore()
	check(valley.record==97 and valley.accepted==s.d.day,"persistent record and meeting")
	g.car.position=g.CAR_START
	g.touch=false
	r.option("manual")
	r.tick(0.1)
	r.select_gear(3,false)
	check(r.gear==1,"clutch guard")
	r.select_gear(3,true)
	check(r.adjust(10,0,false)==0 and r.stalled,"stall")
	r.reset()
	check(is_equal_approx(r.adjust(20,0,false),5.4),"gear ceiling")
	r.blink(1)
	r.option("mirror")
	r.tick(0.1)
	check(r.indicators.visible and r.signals[0].visible and r.mirror!=null,"turn signal and mirror")
	g.venues.fuel=0
	g.sim.d.mud=50
	v.service(2)
	check(g.venues.fuel==100 and not g.sim.d.mud,"fuel and wash")
	g.venues.fuel=0
	r.tow()
	check(g.venues.fuel>=15 and not g.driving,"recovery")
	g.driving=false
	r.tick(0.1)
	for end in [1,2,3]:
		s.choose(3)
		z.tick(0.1)
		check(s.active(3) and not g.population.visible and m.pinned==101,"case start")
		for i in 6:
			g.character.position=z.target()
			check(g.interact() and m.page=="beyond" and s.d["case"]==i+1,"clue "+str(i))
			m.close()
			z.tick(0.1)
		if end==3:
			m.open("diary60")
			z.decide(3)
			check(s.active(3),"locked frequency")
			for k in [4,3,2,1,0]:z.dial(k)
			check(z.tune=="29417","reverse signal")
		z.decide(end)
		check(s.d.ending==end and g.population.visible and not s.active(3) and m.pinned<0,"case ending "+str(end))
	c.switch(1)
	check(c.mode==1 and c.chapter==12 and not s.d.kind,"campaign retained")
	m.open("relief")
	var survey=m.layer.get_child(0)
	check(survey.track.point_count>500 and survey.stops.size()==7,"terrain route")
	var low:=INF
	var high:=-INF
	for i in survey.track.point_count:
		var y:float=survey.track.get_point_position(i).y
		low=minf(low,y)
		high=maxf(high,y)
	print("LG404_PROFILE ",low," ",high)
	check(high-low>5 and high<700 and low>50,"nonflat local profile")
	survey.toggle_free()
	for k in 50:await physics_frame
	check(survey.frontage.mesh!=null,"nearby facades built")
	check(survey.explorer.is_on_floor(),"terrain capsule grounded")
	var foot_start:Vector3=survey.explorer.position
	Input.action_press("forward")
	for k in 35:await physics_frame
	Input.action_release("forward")
	check(survey.walker_distance>0.4 and survey.explorer.position.distance_to(foot_start)>0.4,"physical walk")
	survey.switch_vehicle()
	Input.action_press("forward")
	for k in 42:await physics_frame
	Input.action_release("forward")
	check(survey.motor and survey.walker_distance>1.0 and survey.explorer.is_on_floor(),"drive on relief")
	survey.toggle_free()
	check(not survey.free_mode and survey.nav[0].visible,"return panorama")
	g.character.position=g.START
	g.yaw=0.06
	c.phase=1
	check(not survey.can_link(),"cannot bypass active mission")
	c.phase=0
	survey.walk_from_player()
	for k in 50:await physics_frame
	check(survey.linked and not survey.vehicle_btn.visible and survey.confirmed_point.distance_to(g.START)<0.2,"linked walk starts at player")
	survey.switch_vehicle()
	check(not survey.motor,"no vehicle shortcut on campaign walk")
	var obstacle:=StaticBody3D.new()
	g.add_child(obstacle)
	g.city.attach_shape(obstacle,BoxShape3D.new(),g.START+Vector3.UP)
	for k in 2:await physics_frame
	survey.walk_from_player()
	for k in 3:await physics_frame
	check(survey.linked and g.paused and g.character.position==g.START,"reject occupied arrival")
	obstacle.queue_free()
	await physics_frame
	check(not survey.safe_step(Vector3.ZERO,Vector3(5000,0,5000)),"linked walk bounded")
	survey.toggle_free()
	check(g.character.position==g.START and not survey.linked,"cancel walk preserves campaign")
	survey.walk_from_player()
	for k in 48:await physics_frame
	Input.action_press("forward")
	for k in 32:await physics_frame
	Input.action_release("forward")
	for k in 18:await physics_frame
	var arrival:Vector3=survey.confirmed_point
	survey.walk_from_player()
	for k in 3:await physics_frame
	check(not g.paused and c.chapter==12 and g.character.position.distance_to(arrival)<0.1 and arrival.distance_to(g.START)>0.5,"resume campaign at walked position")
	await process_frame
	m.open("map")
	await g.drain_audio()
	g.queue_free()
	await process_frame
	print("LG404_DAILY ",not failed)
	quit(1 if failed else 0)

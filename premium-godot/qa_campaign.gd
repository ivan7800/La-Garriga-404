extends RefCounted
# Structural, state-transition and integration tests. Fixtures place actors at sites.
static func run(g:Node3D)->void:
	var c=g.campaign
	g.require(g.city.avenue.END-g.city.avenue.START==300 and g.city.avenue.displays>=4,"300 m El Passeig and glazed shopfronts")
	g.require(g.city.lamps.size()>=26,"avenue lighting")
	var saved_camera:Transform3D=g.cam.transform
	var saved_hour:float=g.climate.hour
	var saved_weather:int=g.climate.weather
	var saved_position:Vector3=g.active_position()
	var profile_quality:int=g.quality
	g.menu.open("pause")
	g.menu.open_tour()
	g.require(g.menu.page=="passeig" and g.menu.tour_buttons.size()==8,"showcase controls")
	for scene in g.tour.HOURS.size():
		g.menu.select_view(scene)
		g.require(is_equal_approx(g.climate.hour,g.tour.HOURS[scene]) and g.climate.weather==(1 if scene in [2,4] else 0),"preview weather "+str(scene))
		if scene==3:g.require(g.city.lamps[0].visible,"night promenade lamps")
		g.menu.select_view(5)
		g.require(g.cam.position==g.tour.PLACES[(scene+1)%4],"preview camera "+str(scene))
	g.menu.select_view(7)
	g.require(g.climate.hour==saved_hour and g.climate.weather==saved_weather and g.cam.transform==saved_camera and g.active_position()==saved_position,"preview restores camera weather and player")
	for preset in 4:
		g.quality=preset
		g.apply_quality()
		g.city.avenue.view(g.cam,1.0,false)
		g.require(g.city.avenue.rain.visible==(preset>0) and g.city.avenue.level==preset,"quality rain "+str(preset))
	var original_preset:int=g.prefs.render_profile
	for index in g.scaling.NAMES.size():
		g.prefs.render_profile=index
		g.quality=g.scaling.TIER[index]
		g.apply_quality()
		g.require(g.render_profile()==index and is_equal_approx(g.get_viewport().scaling_3d_scale,g.scaling.SCALE[index]),"render scale "+g.scaling.NAMES[index])
	g.prefs.render_profile=original_preset
	var regulator=g.scaling
	regulator.reset()
	var scale:=0.6
	for i in 8:scale=regulator.sample(1,21,scale,0.6)
	g.require(is_equal_approx(scale,0.55),"sustained slow frames lower scale")
	for i in 20:scale=regulator.sample(1,30,scale,0.6)
	g.require(is_equal_approx(scale,0.55),"stable band avoids oscillation")
	for i in 15:scale=regulator.sample(1,52,scale,0.6)
	g.require(is_equal_approx(scale,0.6),"recovery capped at profile scale")
	g.quality=profile_quality
	g.apply_quality()
	g.city.avenue.view(g.cam,g.climate.wetness,false)
	g.menu.close()
	g.require(g.shops>0,"additional named storefronts "+str(g.shops))
	g.require(g.city.surfaces.get_shader_parameter("atlas") is Texture2D,"Carrers atlas")
	var prev_mode:int=c.mode
	var prev_drive:bool=g.driving
	c.mode=3
	g.driving=false
	g.menu.pinned=1
	g.route()
	g.require(g.guide.size()>1,"free walking route to station")
	g.menu.pinned=-1
	g.driving=prev_drive
	c.mode=prev_mode
	g.route()
	g.require(g.city.shops>0,"commercial facades "+str(g.city.shops))
	for texture in ["aggregate","bricks","lawn"]:
		g.require(g.city.surfaces.get_shader_parameter(texture).get_width()==512,"surface photo "+texture)
	g.require(g.population.actors.any(func(a):return not a.motor and a.parts[0].has_node("Hinge")),"pedestrian knee joint")
	g.require(g.rig.get_bone_count()==15 and g.rig.get_bone_parent(g.rig.find_bone("KneeL"))==g.rig.find_bone("HipL"),"skeleton joint chain")
	g.require(g.jacket.skin.get_bind_count()==15 and g.jacket.get_node(g.jacket.skeleton)==g.rig,"jacket bound to rest pose")
	g.require(g.jacket.mesh.surface_get_arrays(0)[Mesh.ARRAY_WEIGHTS].size()==32*9*4,"tailored jacket skin weights")
	for model in 5:
		var fixture:=Node3D.new()
		var pivots:=preload("res://coach.gd").install(g.city,fixture,model,1.86,1.49,4.38,2.7,Color.RED,true)
		var shell:=fixture.get_node("Coachwork") as MeshInstance3D
		g.require(shell.mesh.get_surface_count()==6 and shell.has_meta("finish") and pivots.size()==4,"imported body "+str(model))
		g.require(shell.get_surface_override_material(shell.get_meta("finish")).metallic>0.3,"metallic paint "+str(model))
		fixture.free()
	g.rig.animate(0.05,1,6)
	g.require(g.rig.get_bone_pose_rotation(g.rig.find_bone("HipL"))!=Quaternion.IDENTITY,"stride drives skeleton")
	g.require(g.city.ornaments>0 and g.scenery.park.crowns>600,"modernista portals and clustered foliage")
	var s=preload("res://story.gd")
	g.reset_position()
	g.stage=11
	g.credits=5800
	g.require(c.prefix.contains("qa-"),"profile QA isolation")
	g.require(s.CHAPTERS.size()==45 and s.PEOPLE.size()==15,"scripted chapters and contacts")
	var graph:AStar3D=g.patrol.network
	var connected:=true
	for i in 20:
		var path:=graph.get_point_path(graph.get_closest_point(Vector3.ZERO),graph.get_closest_point(s.point(i)))
		if path.is_empty() or path[-1].distance_to(s.point(i))>5:connected=false;print("Isolated point ",i)
	g.require(connected,"all campaign sites connected to driving network")
	g.require(c.buy(1) and not c.buy(1) and c.ammo==12,"sidearm inventory and unique purchase")
	g.require(c.buy(4) and not c.buy(4) and c.money()==2900,"cafe purchase and balance")
	c.switch(1)
	for sample in 3000:g.hud.record(20.0)
	g.require(g.hud.report.contains("50.0 FPS") and g.hud.report.contains("20.0 ms"),"synthetic frame time aggregation")
	g.hud.reset_metrics()
	g.require(g.city.landmarks==5 and g.city.setbacks>0,"landmark meshes and lane setbacks")
	g.require(g.patrol.foot.get_point_count()>graph.get_point_count(),"pedestrian shortcuts on separate graph")
	var foot:AStar3D=g.patrol.foot
	var short_path:=foot.get_point_path(foot.get_closest_point(s.point(1)),foot.get_closest_point(s.point(16)))
	g.require(short_path.size()>1 and short_path.size()<100,"station crossing on foot")
	var film=g.film
	g.require(film.DIALOGUE.size()==45 and film.DIALOGUE.all(func(lines):return lines.size()==4 and not lines.has("")),"bilingual exchanges for all chapters")
	var pose:Transform3D=g.cam.transform
	film.begin(g)
	film.advance(g,4.2)
	g.require(film.shot()==1 and g.cam.transform!=pose,"second shot frames protagonist")
	film.advance(g,4.2)
	g.require(film.shot()==2,"reverse shot")
	film.skip=true
	film.advance(g,0.02)
	g.require(film.remaining==0 and g.cam.transform==pose and g.cam.fov==75,"skip restores camera")
	c.chapter=2
	c.sync()
	g.require(not g.dispatch(),"remote delivery blocked")
	g.character.position=c.location()
	g.venues.fuel=0
	g.blue.set_meta("damage",100)
	g.require(g.dispatch() and g.driving and g.parked(c.location()),"dispatch at driving contact")
	g.require(g.venues.fuel>=55 and g.car.get_meta("damage")==0,"contact supplies roadworthy vehicle")
	g.reset_position()
	c.chapter=4
	c.phase=1
	c.sync()
	g.require(c.rival.visible and c.wing.visible,"rival group deployed")
	g.character.position=c.location()+Vector3.RIGHT*1.6
	var before_wing:Vector3=c.wing.position
	c.tick(0.1)
	g.require(c.wing.position!=before_wing,"second enemy flanks")
	c.cancel()
	g.require(not c.wing.visible,"cancellation clears opponents")
	g.reset_position()
	var predict:Vector3=g.patrol.forecast(g.START,Vector3.FORWARD*12)
	g.require(predict.distance_to(g.START)>6 and predict.distance_to(g.START)<28,"support unit predicts street intercept")
	c.play_seconds=188.4
	c.save()
	c.play_seconds=0
	c.serial=0
	c.restore()
	g.require(absf(c.play_seconds-188.4)<0.01,"story clock persists")
	c.chapter=3
	c.phase=1
	c.timer=0.1
	c.tick(0.2)
	g.require(c.phase==0 and c.chapter==3,"timeout retries without credit")
	c.chapter=0
	c.sync()
	var reachable:=true
	for side in [false,true]:
		var distance:=0.0
		for i in (80 if side else 45):
			var job:Array=s.job(i,side)
			var a:Vector3=s.point(job[1])
			var roads:AStar3D=graph if job[3] in ["drive","timed","escape"] else foot
			for n in ([job[8],job[2]] if job.size()>8 else [job[2]]):
				var b:Vector3=s.point(n)
				var track:=roads.get_point_path(roads.get_closest_point(a),roads.get_closest_point(b))
				if track.is_empty():track=graph.get_point_path(graph.get_closest_point(a),graph.get_closest_point(b))
				if track.size()<2 or track[0].distance_to(a)>4.5 or track[-1].distance_to(b)>4.5:
					reachable=false
					print("Unreachable ",job[4]," ",n)
				for j in range(1,track.size()):distance+=track[j-1].distance_to(track[j])
				a=b
		print("LG404_ROUTE ", "contracts " if side else "story ", snappedf(distance/1000,0.01)," km")
	g.require(reachable,"177 route legs within interaction radius")
	var endings:={}
	for votes in 6:
		c.truth=votes
		endings[c.ending()]=true
	g.require(endings.size()==5,"five distinct story outcomes")
	c.truth=0
	for mode in [1,2]:
		c.switch(mode)
		var total:=45 if mode==1 else 80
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
				if not g.patrol.level or g.patrol.response!=3.0:break
				g.patrol.stop()
			if job.size()>8:
				if motor:g.car.position=c.location()
				else:g.character.position=c.location()
				if not c.interact() or not c.midway or c.phase!=1:break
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
	g.require(c.truth==5 and c.kills==13,"branch votes and encounters retained")
	g.require(not c.interact(),"no repeated final payout")
	g.reset_position()
	var fleet_cash:int=c.cash
	c.cash+=100000
	for id in range(5,33):
		g.character.position=g.GARAGE+Vector3.RIGHT*2
		g.require(c.buy(id) and g.request_vehicle(id)=="" and g.car==g.hired and g.driving,"garage delivery "+str(id))
		if id>=8:
			Input.action_press("forward")
			for tick in 6:g.drive(1.0/60)
			Input.action_release("forward")
			var speed:float=g.car_speed
			Input.action_press("jump_brake")
			for tick in 6:g.drive(1.0/60)
			Input.action_release("jump_brake")
			g.require(speed>0.1 and absf(g.car_speed)<0.01,"power and braking "+str(id))
			g.require((g.wheels.size()==4 and is_equal_approx(g.car.get_child(1).shape.size.z,g.Fleet.MODELS[id-8][2]) and not c.buy(id)),"wheel set, collider and repeat purchase "+str(id))
		g.reset_position()
	c.cash=fleet_cash
	c.save()
	c.bag=0
	var saved:int=c.money()
	c.chapter=0
	c.errands=0
	c.cash=0
	c.serial=0
	c.restore()
	g.require(c.owned(32) and c.owned(8),"vehicle ownership over bit 31 survives restart")
	g.require(c.chapter==45 and c.errands==80 and c.money()==saved,"story and bank restore")
	var slot:=FileAccess.open(c.prefix+str(c.last_slot)+".cfg",FileAccess.WRITE)
	slot.store_string("[life]\nn=0\n")
	slot.close()
	c.serial=0
	c.restore()
	g.require(c.serial>0 and c.chapter==45,"secondary profile checkpoint recovery")
	g.climate.hour=3
	g.require(not g.venues.is_open(0) and g.venues.is_open(2),"night hours and 24h service")
	g.climate.hour=12
	g.require(g.venues.is_open(0) and g.venues.is_open(1),"daytime shopping")
	g.require(g.city.chunks.size()>10 and g.city.chunks.any(func(cell):return cell.node==null),"distance-based facade groups")
	g.scenery.cycle=0
	g.scenery.advance(12)
	g.require(g.scenery.red,"traffic signal cycle")
	g.scenery.advance(6)
	g.require(not g.scenery.red,"green phase")
	var prev:Vector3=g.scenery.train[0].position
	g.scenery.advance(1)
	g.require(prev.distance_to(g.scenery.train[0].position)>1,"rail motion")
	for attempt in 8:
		g.scenery.dispatch(g)
		if g.scenery.incident.visible:break
	g.require(g.scenery.ambulance.visible and g.scenery.aid_path.size()>1,"emergency vehicle route")
	g.scenery.urban_tick(g,33)
	g.require(not g.scenery.incident.visible,"temporary incident clears")
	var incident_mode:int=c.mode
	var incident_cash:int=c.cash
	c.mode=0
	g.scenery.incident.position=g.active_position()+Vector3.RIGHT*2.0
	g.scenery.event_time=12.0
	g.scenery.incident.show()
	g.scenery.ambulance.show()
	g.ambience.mix(g)
	g.require(g.ambience.siren.volume_db>-80,"nearby emergency activates the original siren")
	var emergency_prompt:String=g.prompt()
	g.require(g.scenery.incident_help_available(g) and (emergency_prompt.contains("emergencias") or emergency_prompt.contains("emergències")),"nearby emergency offers a clear response")
	g.require(g.interact() and c.cash==incident_cash+125 and not g.scenery.incident.visible,"helping emergency resolves the event and pays once")
	g.require(not g.scenery.resolve_incident(g) and c.cash==incident_cash+125,"resolved emergency cannot pay twice")
	g.ambience.mix(g)
	g.require(g.ambience.siren.volume_db==-80,"resolved emergency silences its siren")
	c.cash=incident_cash
	c.mode=incident_mode
	c.save()
	g.require(g.ambience.fm.tracks(0).size()>0,"original offline radio track")
	g.require(g.profile_path(1)=="user://progress" and g.profile_path(2)!=g.profile_path(3),"three distinct profiles preserve original root")
	g.require(g.menu.pad.get_child_count()>=16,"multi-touch actions")
	c.mode=1
	c.chapter=6
	c.phase=1
	c.choice=true
	g.menu.open("choice")
	await g.get_tree().process_frame
	g.require(g.menu.first.is_visible_in_tree(),"story decision screen")
	var old_cash:int=c.cash
	c.decide(false)
	g.require(c.chapter==7 and c.cash>old_cash+500,"silence branch rewards and advances")
	g.menu.close()
	g.quality=0
	g.apply_quality()
	g.require(not g.climate.sun.shadow_enabled,"low detail preset")
	g.require(g.population.motors.size()==24,"traffic index contains exactly the motor vehicles")
	g.city.refresh_detail(Vector3.ZERO,0)
	g.require(g.city.chunks.any(func(cell):return cell.node!=null and cell.lite),"light cells active")
	if g.city.cached:
		var normal:=0
		var lite:=0
		for cell in g.city.chunks:
			if cell.node!=null:
				normal+=g.city.facade(cell,false).surface_get_array_index_len(0)
				lite+=cell.node.mesh.surface_get_array_index_len(0)
		print("LG404_FACADES ",normal/3," -> ",lite/3)
		g.require(lite>0 and lite<normal,"lighter facade triangle count")
	g.quality=2
	g.apply_quality()
	g.require(g.climate.sun.shadow_enabled,"high detail preset")
	g.reset_position()
	c.switch(3)
	var before_bank:int=c.money()
	g.require(c.exchange(500) and c.bank==500 and c.money()==before_bank-500 and not c.exchange(-501),"bank enforces funds")
	g.require(c.exchange(-500) and c.money()==before_bank and c.bank==0,"bank withdrawal conserves balance")
	g.car.position=g.SHOP
	g.driving=true
	c.upgrade(0)
	c.upgrade(1)
	c.upgrade(2)
	g.require(c.paint==1 and c.engine_level==1 and c.brake_level==1 and c.money()==before_bank-1220,"garage upgrade price and stats")
	for view in 6:
		g.camera_mode=view
		g.update_camera(0.1)
		g.require(g.cockpit.visible==(view==2),"driver interior mode "+str(view))
		g.require(g.cam.transform.is_finite(),"camera "+str(view))
	g.camera_mode=0
	g.reset_position()
	g.patrol.start(g.START,3)
	for level in [4,5,5]:
		g.cooldown=0
		g.impact(6)
		g.require(g.patrol.level==level,"pressure capped at five")
	g.patrol.advance(g.START,0.1)
	g.require(g.patrol.roadblock.visible and g.patrol.backup.visible and g.patrol.closure.is_finite(),"three-unit road response")
	g.patrol.stop()
	g.require(not g.patrol.roadblock.visible and g.patrol.blocking_path.is_empty(),"perimeter stands down")
	g.reset_position()
	var rooms:={}
	var locals_ok:=true
	g.climate.hour=3
	g.require(not g.venues.is_open(35) and not g.venues.is_open(38),"commercial hours")
	for i in g.venues.SITES.size():
		g.climate.hour=12
		g.character.position=g.venues.SITES[i]
		g.venues.visit()
		if g.venues.inside!=i or not g.venues.sets[i].visible:locals_ok=false
		var interior=g.venues.sets[i]
		rooms[interior.position]=true
		g.require(interior.solids>=9 and interior.furniture.get_child_count()==interior.solids and g.character.position.distance_to(interior.position)<2,"room collision shell "+str(i))
		await g.get_tree().physics_frame
		var point:Vector3=interior.position
		var check:=PhysicsRayQueryParameters3D.create(point+Vector3.UP,point-Vector3.UP,1,[g.character.get_rid()])
		var floor_hit:Dictionary=g.get_world_3d().direct_space_state.intersect_ray(check)
		g.require(floor_hit.get("collider")==interior.furniture,"room owns floor "+str(i))
		if i==15:
			var funds:int=c.money()
			for repeat in 2:
				g.menu.start_activity()
				for step in range(6,-1,-1):
					for count in 3:g.menu.dial_lock((15+step*step)%3)
			g.require(c.money()==funds+220 and c.medals==1,"archive puzzle pays once")
		if i==19:
			g.menu.start_activity()
			for hit in 3:
				g.menu.beat_start=Time.get_ticks_msec()-roundi(500.0/(0.68+0.12*hit))
				g.menu.punch()
			g.require(not g.paused and c.medals==17,"training three correct beats")
		if i>=3:
			var previous_kits:int=c.kits
			var previous_balance:int=c.money()
			g.venues.service(i)
			if i==35:g.require(c.kits==previous_kits+1 and c.money()==previous_balance-90,"market purchase")
			if i==36:g.require(g.venues.boost==180 and c.money()==previous_balance-20,"bar purchase")
			if i==37:g.require(g.menu.page=="services","workshop menu")
			if i==38:g.require(g.menu.page=="collection","showroom menu")
			if g.paused:g.menu.close()
		g.venues.leave()
		if is_instance_valid(interior) or g.venues.inside!=-1 or g.character.position.distance_to(g.venues.SITES[i])>0.1:locals_ok=false
		await g.get_tree().process_frame
	g.require(rooms.size()==39,"independent addresses")
	g.require(locals_ok and c.negatives==15,"39 venue entrances, service interactions, return and mystery")
	var previous_mode:int=c.mode
	c.mode=3
	g.menu.pinned=55
	g.venues.circuit=35
	var start_money:int=c.money()
	g.venues.stamp(38)
	g.require(c.money()==start_money and g.venues.circuit==35,"out of order stamp rejected")
	for site in range(35,39):
		g.character.position=g.venues.SITES[site]
		g.require(g.target_position()==g.venues.SITES[site],"commercial GPS "+str(site))
		g.venues.visit()
		g.venues.leave()
	g.venues.stamp(38)
	g.require(c.money()==start_money+180 and g.menu.pinned==-1 and g.venues.circuit==-1,"commercial route pays once")
	c.mode=previous_mode
	var unique:={}
	for j in 12:
		g.ambience.select_station(j)
		var tracks:Array=g.ambience.fm.tracks(j)
		if not tracks.is_empty():unique[tracks[0].path]=true
	g.require(unique.size()==12,"twelve distinct offline radio stations")
	c.exchange(500)
	c.serial=0
	c.bank=0
	c.engine_level=0
	c.negatives=0
	c.medals=0
	c.restore()
	g.require(c.medals==17,"medal rewards persist")
	g.require(c.bank==500 and c.engine_level==1 and c.negatives==15,"new fields survive reload")
	# Verify damage direction in vehicle coordinates and independent garage slots.
	var damage=g.condition
	damage.repair(g.blue)
	damage.repair(g.red)
	var panel:=g.blue.get_node("Coachwork") as MeshInstance3D
	var pristine:=panel.mesh
	var finish:=panel.get_surface_override_material(panel.get_meta("finish"))
	damage.hit(g.blue,g.blue.global_basis.z,15)
	g.require(panel.mesh!=pristine and panel.mesh.get_aabb().size.z<pristine.get_aabb().size.z,"front crumple")
	g.require(panel.get_surface_override_material(panel.get_meta("finish"))==finish,"retain custom finish")
	g.require(damage.parts(g.blue)==Vector4i(30,0,0,5),"frontal collision loads engine and wheels")
	damage.hit(g.red,-g.red.global_basis.z,12)
	g.require(damage.parts(g.red)==Vector4i(0,0,24,4),"rear collision isolates brake damage")
	damage.hit(g.blue,g.blue.global_basis.x,14)
	g.require(damage.parts(g.blue).y==28 and damage.parts(g.blue).w==27,"lateral impact damages steering and grip")
	g.require(c.save(),"component snapshot")
	damage.repair(g.blue)
	c.serial=0
	c.restore()
	g.require(damage.parts(g.blue).x==30 and damage.parts(g.red).z==24,"separate car records restore")
	damage.repair(g.blue)
	g.require(panel.mesh==pristine,"original body after repair")
	g.require(damage.parts(g.blue)==Vector4i.ZERO and damage.parts(g.red).z==24,"workshop isolates repairs")
	damage.repair(g.red)
	g.require(g.city.bays>0,"projecting stone window assemblies")
	g.require(c.echoes.known==31 and c.echoes.printed==31,"all five decisions have a saved route")
	var destinations:={}
	for side in [0,31]:
		c.echoes.restore(31,side,0)
		for index in 5:
			var record:Array=c.echoes.route(index)
			var site:int=record[0]
			destinations[site]=true
			g.require(not c.echoes.claim(c,index),"no remote envelope "+str(site))
			g.character.position=g.venues.SITES[site]
			g.venues.visit()
			g.menu.read_letter(index)
			var funds:int=c.money()
			var count:int=c.kits
			g.menu.collect_letter()
			g.require(not g.paused and not c.echoes.claim(c,index) and c.money()==funds+(0 if side else 320) and c.kits==count+(2 if side else 0),"one reward per letter "+str(site))
			g.venues.leave()
		g.require(g.venues.fee(2)==(65 if side else 49),"route dependent accommodation price "+str(side))
	g.require(destinations.size()==10,"ten different story destinations")
	c.echoes.restore(0,0,0)
	c.serial=0
	c.restore()
	g.require(c.echoes.resolved==31 and c.echoes.printed==31,"collected envelopes survive reload")
	for site in [23,24,25,26,31,32,33,34]:
		g.character.position=g.venues.SITES[site]
		g.venues.visit()
		var funds:int=c.money()
		for trial in 2:
			g.menu.start_activity()
			if site<27:
				g.menu.press_key(0)
				g.require(g.menu.note_cursor==0,"playback blocks taps "+str(site))
				g.menu.advance_tune(10000)
				g.menu.press_key((g.menu.score_notes[0]+1)%4)
				g.require(g.menu.replay_index==-1,"incorrect note restarts cue "+str(site))
				g.menu.advance_tune(10000)
				for key in g.menu.score_notes:g.menu.press_key(key)
			else:
				g.menu.submit_photo()
				g.require(g.paused and g.menu.page=="photo","unbalanced photo rejected "+str(site))
				g.menu.adjust_photo((g.menu.light_goal+g.menu.shade_goal)/2,(g.menu.light_goal-g.menu.shade_goal)/2)
				g.menu.submit_photo()
			g.require(not g.paused and c.money()==funds+220,"single award "+str(site)+" run "+str(trial))
		g.venues.leave()
		await g.get_tree().process_frame
	c.serial=0
	c.medals=0
	c.restore()
	g.require(c.medals==65297,"sixteen-bit award ledger")
	var snapshot:=ConfigFile.new()
	var path:String=c.prefix+str(c.last_slot)+".cfg"
	var migrated:bool=snapshot.load(path)==OK
	for field in ["garage","known","printed","resolved"]:snapshot.erase_section_key("life",field)
	var chapter_before:int=c.chapter
	var total_before:int=c.truth
	c.serial=0
	if snapshot.save(path)!=OK:migrated=false
	c.restore()
	g.require(migrated and c.truth==total_before and c.chapter==chapter_before and c.echoes.known==0 and g.condition.garage.is_empty(),"old slot keeps vote count without fabricating routes")
	g.driving=true
	g.menu.open("phone")
	g.menu.close()
	g.driving=false
	for page in ["echoes","collection","directory","services","home","settings","help","phone","map","store","slots","pause"]:
		g.menu.open(page)
		await g.get_tree().process_frame
		g.require(g.paused and g.menu.first.is_visible_in_tree(),"menu "+page)
	g.menu.close()
	g.require(not g.paused and g.hud.visible,"menu resumes gameplay")
	c.switch(2)
	c.errands=40
	g.character.position=c.location()
	g.require(c.interact(),"accept contract 41")
	g.character.position=c.location()
	var stop:Vector3=g.character.position
	g.require(c.interact() and c.midway and c.save(),"save contract 41 at intermediate stop")
	g.menu.choose_mode(1)
	g.require(g.menu.page=="confirm_mode" and c.mode==2 and c.midway,"confirm before discarding active route")
	g.menu.close()
	c.cancel()
	g.character.position=g.START
	c.serial=0
	c.restore()
	g.require(c.errands==40 and c.midway and c.phase==1 and g.character.position==stop,"resume contract 41 after stop")
	g.character.position=c.location()
	g.require(c.interact() and c.errands==41 and not c.interact(),"pay contract 41 once")
	var prefs=g.prefs
	g.require(prefs.bind_key(4,KEY_W) and prefs.letters[0]=="E" and prefs.letters[4]=="W","keyboard conflict swaps both actions")
	g.require(not prefs.bind_key(0,KEY_P) and not prefs.bind_key(1,KEY_M) and not prefs.bind_key(2,KEY_J),"system keys protected")
	var pad_event:=InputEventJoypadButton.new()
	pad_event.pressed=true
	for pair in [[JOY_BUTTON_Y,"interact"],[JOY_BUTTON_A,"jump_brake"],[JOY_BUTTON_START,"pause_game"],[JOY_BUTTON_X,"camera"],[JOY_BUTTON_LEFT_SHOULDER,"run"]]:
		pad_event.button_index=pair[0]
		g.require(InputMap.event_is_action(pad_event,pair[1]),"pad mapping "+pair[1])
	var shortcut:=InputEventKey.new()
	shortcut.physical_keycode=KEY_ENTER
	g.require(InputMap.event_is_action(shortcut,"interact"),"secondary keyboard interaction")
	prefs.contrast=true
	prefs.levels=[2,0,3]
	g.require(c.save(),"save controls and audio")
	prefs.restore({"levels":[99,-1,"bad"],"letters":"AAAAAAAAAAAAAA"})
	g.require(prefs.letters==prefs.DEFAULT and prefs.levels==[4,0,4],"invalid preferences fall back")
	c.serial=0
	c.restore()
	g.require(prefs.letters[4]=="W" and prefs.contrast and prefs.levels==[2,0,3],"load profile controls and sound")
	g.driving=true
	g.ambience.muted=false
	c.radio=true
	g.ambience.mix(g,1.0)
	g.require(g.ambience.engine.volume_db<=-80 and absf(g.ambience.music.volume_db+17.02)<0.1,"independent engine and music gain")
	g.ambience.muted=true
	g.ambience.mix(g,1.0)
	for channel in [g.ambience.engine,g.ambience.siren,g.ambience.rain,g.ambience.music]:
		g.require(channel.volume_db<=-80,"mute continuous audio")
	g.driving=false
	prefs.restore({})
	for page in ["access","bindings","capture","help"]:
		g.menu.open(page)
		g.require(g.menu.first!=null and g.menu.page==page,"accessible menu "+page)
	g.menu.close()
	for i in 20:
		var probe:Vector3=g.segments[i*37][0]
		var nearby:Array=g.blocks[g.street_cell(probe)]
		g.require(nearby.size()<g.segments.size() and g.nearest_street(probe,nearby,INF)==g.nearest_street(probe,g.segments,INF),"indexed street lookup "+str(i))
	for i in 2:DirAccess.remove_absolute(ProjectSettings.globalize_path(c.prefix+str(i)+".cfg"))

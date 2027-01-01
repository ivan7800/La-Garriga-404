extends SceneTree
var failed:=false
func check(ok:bool,label:String)->void:
	print("PASS: " if ok else "FAIL: ",label)
	failed=failed or not ok
func _initialize()->void:call_deferred("run")
func run()->void:
	var g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.sim.choose(1,true)
	g.menu.close()
	var best:Array=[]
	var best_grade:=0.0
	for r in g.city.data.roads:
		var a:=Vector3(r[0][0],0,r[0][1])
		var b:=Vector3(r[1][0],0,r[1][1])
		if a.distance_to(b)<65 or r[2]<5 or a.x< -850 or b.x< -850 or a.x>350 or b.x>350 or a.z< -600 or b.z< -600 or a.z>750 or b.z>750:continue
		var grade:float=g.sim.road.Terrain.grade(a.lerp(b,0.5),a.direction_to(b))
		if absf(grade)>best_grade and absf(grade)<0.15:
			best_grade=absf(grade)
			best=[a,b] if grade>0 else [b,a]
	check(not best.is_empty(),"usable uphill public road")
	var a:Vector3=best[0]
	var b:Vector3=best[1]
	var direction:=a.direction_to(b)
	var p:=a.lerp(b,0.25)
	g.character.position=p
	g.yaw=atan2(-direction.x,-direction.z)
	g.character.rotation.y=g.yaw
	g.toggle_landscape()
	var live=g.landscape
	check(is_instance_valid(live.support) and live.physical_sectors.triangles>40000,"live mode actual DEM body")
	# Let the capsule settle on the physics shell before moving.
	for i in 45:
		await physics_frame
		g.walk(1.0/60)
		live.sync_view()
	var start:=Vector3(g.character.position)
	var initial:float=live.support.position.y
	check(live.support.is_on_floor(),"walker rests on DEM collision")
	Input.action_press("forward")
	for i in 280:
		await physics_frame
		g.walk(1.0/60)
		if i%12==0:live.sync_view()
	Input.action_release("forward")
	var travelled:float=g.character.position.distance_to(start)
	var risen:float=live.support.position.y-initial
	print("LG404_TERRAIN_WALK ",travelled," m, height ",risen," m")
	check(travelled>8 and risen>0.15,"uphill walking changes real elevation")
	check(live.support_matches(g.character) and live.support.is_on_floor(),"physical support matches campaign position")
	var height:float=live.support.position.y
	var predicted:float=live.point(g.character.position.x,g.character.position.z).y
	check(absf(height-predicted)<0.75,"character stands at DEM surface")
	# A controlled jump impulse is applied using the same body velocity the
	# walking controller sends; verify the physical support rises and lands.
	var launch:Vector3=g.character.position
	g.character.position.y=0.08
	g.character.velocity.y=5.0
	live.step_support(g.character,launch,1.0/60)
	var peak:float=live.support.position.y
	for i in 65:
		await physics_frame
		g.walk(1.0/60)
		peak=maxf(peak,live.support.position.y)
	check(peak>height+0.3 and live.support.is_on_floor(),"DEM jump and landing")
	g.car.position=g.character.position
	g.car.rotation.y=g.yaw
	g.driving=true
	g.character.hide()
	g.character.collision_layer=0
	g.character.collision_mask=0
	g.car_speed=0
	for i in 45:
		await physics_frame
		g.drive(1.0/60)
	var car_start:Vector3=g.car.position
	var car_height:float=live.support.position.y
	Input.action_press("forward")
	for i in 100:
		await physics_frame
		g.drive(1.0/60)
		if i%12==0:live.sync_view()
	Input.action_release("forward")
	print("LG404_TERRAIN_DRIVE ",g.car.position.distance_to(car_start)," m, height ",live.support.position.y-car_height," m")
	check(live.support_matches(g.car) and g.car.position.distance_to(car_start)>5,"vehicle travels with physical support")
	check(live.support.position.y>car_height+0.1,"vehicle climbs actual terrain")
	check(absf(g.car.position.y)<0.01,"planar canonical save remains compatible")
	# Probe a real wall from the outside; drive the physical support toward it
	# through the same reconciliation method. No flat-world collision assist.
	g.driving=false
	g.character.show()
	# Verify actor collision projections in the same physics world without
	# affecting authoritative traffic state or canonical save positions.
	var actor:AnimatableBody3D=g.population.actors[0].body
	var original:=actor.transform
	var original_layer:=actor.collision_layer
	var original_visible:=actor.visible
	actor.position=p+direction*3.0
	actor.look_at(actor.position+direction)
	actor.collision_layer=2
	actor.show()
	g.character.position=p
	live.anchor_support(g.character,p)
	live.sync_actor_collisions(g.character,p)
	check(live.actor_colliders.has(actor),"nearby traffic has a DEM collision projection")
	var proxy:StaticBody3D=live.actor_colliders[actor][0]
	check(proxy.get_child(0).shape==live.actor_colliders[actor][1][0][0].shape and absf(proxy.position.y-live.point(actor.position.x,actor.position.z).y)<0.001,"actor shape reused at DEM elevation")
	await physics_frame
	var actor_mid:=proxy.position+Vector3.UP*0.8
	var query:=PhysicsRayQueryParameters3D.create(actor_mid-direction*5.0,actor_mid+direction*5.0,live.ACTOR_LAYER)
	var hit:Dictionary=live.support.get_world_3d().direct_space_state.intersect_ray(query)
	check(hit.get("collider")==proxy,"DEM physics ray contacts traffic collider")
	# Reconcile deliberate forward motion against a traffic collider, with
	# no flat-world contact or traffic mutation in this test.
	for k in 45:
		await physics_frame
		live.step_support(g.character,g.character.position,1.0/60)
	var before_actor:=Vector3(g.character.position)
	var actor_hits:int=live.support_wall_hits
	for k in 45:
		await physics_frame
		var old:=Vector3(g.character.position)
		g.character.position+=direction*0.08
		live.step_support(g.character,old,1.0/60)
	check(live.support_wall_hits>actor_hits and g.character.position.distance_to(before_actor)<2.0,"active DEM capsule stops at traffic")
	actor.hide()
	live.sync_actor_collisions(g.character,p)
	check(not live.actor_colliders.has(actor) and proxy.collision_layer==0,"hidden actor collision disabled immediately")
	actor.show()
	actor.position=p+Vector3(100,0,100)
	live.sync_actor_collisions(g.character,p)
	check(not live.actor_colliders.has(actor),"far actor consumes no active collision body")
	actor.transform=original
	actor.collision_layer=original_layer
	actor.visible=original_visible
	var pedestrian:AnimatableBody3D=g.population.actors[24].body
	var pedestrian_start:=pedestrian.transform
	var pedestrian_layer:=pedestrian.collision_layer
	var pedestrian_visible:=pedestrian.visible
	pedestrian.position=p+direction*2.0
	pedestrian.collision_layer=2
	pedestrian.show()
	live.sync_actor_collisions(g.character,p)
	check(live.actor_colliders.has(pedestrian),"nearby pedestrian has a DEM collision projection")
	var ped_proxy:StaticBody3D=live.actor_colliders[pedestrian][0]
	check(ped_proxy.get_child(0).shape is CapsuleShape3D,"pedestrian preserves original capsule")
	pedestrian.collision_layer=0
	live.sync_actor_collisions(g.character,p)
	check(not live.actor_colliders.has(pedestrian),"collision-disabled pedestrian is not projected")
	pedestrian.transform=pedestrian_start
	pedestrian.collision_layer=pedestrian_layer
	pedestrian.visible=pedestrian_visible
	live.sync_actor_collisions(g.car,g.car.position)
	check(not live.actor_colliders.has(g.car),"active vehicle never collides with its own projection")
	var wall_found:=false
	for building in g.city.data.buildings:
		if wall_found:break
		var poly:=PackedVector2Array()
		for q in building.p:poly.append(Vector2(q[0],q[1]))
		if poly.size()<3:continue
		for i in poly.size():
			var first:=poly[i]
			var second:=poly[(i+1)%poly.size()]
			if first.distance_to(second)<8:continue
			var mid:=(first+second)*0.5
			var normal:=(second-first).normalized().orthogonal()
			if Geometry2D.is_point_in_polygon(mid+normal,poly):normal=-normal
			var start2:=mid+normal*2.0
			var end2:=mid-normal
			if Geometry2D.is_point_in_polygon(start2,poly) or not Geometry2D.is_point_in_polygon(end2,poly):continue
			g.character.position=Vector3(start2.x,0,start2.y)
			live.anchor_support(g.character,g.character.position)
			for k in 45:
				await physics_frame
				var old:Vector3=g.character.position
				live.step_support(g.character,old,1.0/60)
			if not live.support.is_on_floor():continue
			var hits:int=live.support_wall_hits
			for k in 45:
				await physics_frame
				var old:Vector3=g.character.position
				g.character.position+=Vector3(-normal.x,0,-normal.y)*0.08
				live.step_support(g.character,old,1.0/60)
			var stop:=Vector2(g.character.position.x,g.character.position.z)
			if live.support_wall_hits>hits and not Geometry2D.is_point_in_polygon(stop,poly):
				wall_found=true
				break
		# A valid probe ought to succeed quickly; limit work if data is unusual.
		if live.support_steps>2500:break
	check(wall_found,"physical elevated building shell stops the capsule")
	g.toggle_landscape()
	check(not g.use_landscape and g.landscape==null and not root.disable_3d,"restoring normal simulation")
	await g.drain_audio()
	g.queue_free()
	await process_frame
	print("LG404_TERRAIN_LIVE ",not failed)
	quit(1 if failed else 0)

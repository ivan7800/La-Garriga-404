extends SceneTree
# Automated player. Run in a clean user directory. No position or objective edits.
var walk:=AStarGrid2D.new()
func prepare_paths():
	walk.region=Rect2i(-870,-630,1220,1470)
	walk.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	walk.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	walk.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	walk.update()
	for b in g.city.data.buildings:
		var x:Vector3=g.city.point(b.p[-1])
		for v in b.p:
			var y:Vector3=g.city.point(v)
			var n:=ceili(x.distance_to(y)*3)
			for i in n:
				var a:=x.lerp(y,float(i)/n)
				var key:=Vector2i(roundi(a.x),roundi(a.z))
				if walk.is_in_boundsv(key):walk.set_point_solid(key)
			x=y
func trail(p:Vector3,dest:Vector3)->PackedVector3Array:
	var pts:=PackedVector3Array()
	var a:=Vector2i(roundi(p.x),roundi(p.z))
	var b:=Vector2i(roundi(dest.x),roundi(dest.z))
	for v in walk.get_id_path(a,b,true):pts.append(Vector3(v.x,0,v.y))
	return pts
# Replan around nearby cars only after sustained contact. Keep the static grid intact.
var traffic_until:=0.0
func around_traffic(p:Vector3,dest:Vector3)->bool:
	var start:=Vector2i(roundi(p.x),roundi(p.z))
	var temporary:Array[Vector2i]=[]
	for car in g.population.motors:
		if not car.visible or not car.collision_layer or car.position.distance_squared_to(p)>225:continue
		var centre:=Vector2i(roundi(car.position.x),roundi(car.position.z))
		for x in range(-4,5):
			for z in range(-4,5):
				var cell:=centre+Vector2i(x,z)
				if cell==start or not walk.is_in_boundsv(cell) or walk.is_point_solid(cell):continue
				var local:Vector3=car.to_local(Vector3(cell.x,0,cell.y))
				if absf(local.x)>1.65 or absf(local.z)>2.95:continue
				temporary.append(cell)
				walk.set_point_solid(cell)
	var alt:=trail(p,dest)
	# Grid rounding can enclose the start between adjacent vehicles. Connect
	# the real capsule to a reachable free cell before following the grid.
	if alt.size()<2 or alt[-1].distance_to(dest)>3.5:
		var pose:Transform3D=g.character.global_transform
		pose.origin+=Vector3.UP*0.06
		var best:=INF
		for x in range(-4,5):
			for z in range(-4,5):
				var cell:=start+Vector2i(x,z)
				if not walk.is_in_boundsv(cell) or walk.is_point_solid(cell):continue
				var entry:=Vector3(cell.x,0,cell.y)
				var offset:=entry-p
				offset.y=0
				if offset.length()<1.25 or g.character.test_move(pose,offset):continue
				var route:=trail(entry,dest)
				if route.is_empty() or route[-1].distance_to(dest)>3.5:continue
				var cost:=offset.length()+route.size()
				if cost>=best:continue
				best=cost
				alt=route
				alt.insert(0,p)
	for cell in temporary:walk.set_point_solid(cell,false)
	if alt.size()<2 or alt[-1].distance_to(dest)>3.5:return false
	path=alt
	path.append(dest)
	idx=1
	checkpoint=0
	progress_time=elapsed
	avoidance=0
	traffic_until=elapsed+12.0
	print("Foot replan ",done_count()+1," cells ",temporary.size())
	return true
var g
var c
var path:=PackedVector3Array()
var idx:=0
var goal:=Vector3.INF
var elapsed:=0.0
var prev:=Vector3.ZERO
var idle:=0.0
var attempts:=0
var incident:=Vector3.INF
var straight_reverse:=0.0
var escape_turn:=0.0
var escape_steer:="left"
var reverse_lane:=false

# Exclude the blocked junction from this one query, never from police or GPS.
# The resulting detour is driven with normal inputs, including the U-turn.
func bypass(p:Vector3,target:Vector3)->bool:
	var roads:AStar3D=g.patrol.network
	var here:=roads.get_closest_point(p)
	var end:=roads.get_closest_point(goal)
	var blocked:=roads.get_closest_point(target)
	if blocked in [here,end] or roads.is_point_disabled(blocked):return false
	roads.set_point_disabled(blocked,true)
	var alt:=roads.get_point_path(here,end)
	roads.set_point_disabled(blocked,false)
	if alt.size()<2:return false
	path=alt
	path.append(goal)
	idx=0
	checkpoint=0
	progress_time=elapsed
	print("DETOUR job ",done_count()+1," blocked ",target," next ",alt[1]," points ",alt.size())
	return true

var seek_loan:=false
var detour:=Vector3.ZERO
var retry_service:=0.0
var checkpoint:=0
var progress_time:=0.0
var last_leg:=0.0
var avoidance:=0.0
var step:=0
var retries:=0
var step_chapter:=-1
var recoveries:=0
var keys:=["reset","left","right","forward","back","jump_brake","run","interact","strike","heal"]
func _initialize():
	if not OS.get_environment("XDG_DATA_HOME").is_absolute_path() or DirAccess.get_files_at("user://").size()>0:
		push_error("Use an empty, temporary XDG_DATA_HOME")
		quit(2)
		return
	call_deferred("run")
var contracts:=false
var first:=0
var last:=45
var previous_drive:=false
var previous_phase:=-1
var previous_stop:=false
func done_count()->int:
	return c.errands if contracts else c.chapter
func steer(time:float):
	var p:Vector3=g.active_position()
	p.y=0
	var dest:Vector3=c.location()
	var motor:bool=c.task()[3] in ["drive","escape","timed"]
	var collect:bool=motor and not g.driving
	# Walk to the contact after abandoning a stuck or depleted car. The regular
	# phone service validates the parking space and applies the loan conditions.
	var distance:=p.distance_to(dest)
	var worn:bool=g.driving and (g.venues.fuel<20 or g.condition.parts(g.car).x>=80)
	var service:bool=motor and worn and distance<14 and distance>4.5 and elapsed>=retry_service
	# Stop before entering a jam on reserve for an on-foot destination.
	var park_early:bool=not motor and worn and distance>10 and distance<120 and elapsed>=retry_service
	if g.driving and c.phase==0 and not g.patrol.level and (service or park_early or (attempts>=5 and distance>10)):
		Input.action_press("jump_brake")
		if absf(g.car_speed)<0.5:
			if g.interact():seek_loan=motor and not g.driving
			else:
				attempts=0
				retry_service=elapsed+5
		return
	if collect and distance<7.8:
		if g.dispatch():
			print("LOAN job ",done_count()+1," t ",snappedf(elapsed,0.1))
			seek_loan=false
			return
		# A blocked road can prevent delivery. Fall back to the parked car.
		seek_loan=false
		retry_service=elapsed+5
		dest=g.car.position
	if dest!=goal or previous_drive!=g.driving or previous_phase!=c.phase or previous_stop!=c.midway or done_count()!=step_chapter:
		previous_drive=g.driving
		previous_stop=c.midway
		previous_phase=c.phase
		if done_count()==step_chapter and c.phase==0 and dest!=goal:retries+=1
		if done_count()!=step_chapter:retries=0
		step_chapter=done_count()
		goal=dest
		last_leg=elapsed
		attempts=0
		var graph:AStar3D=g.patrol.network if g.driving else g.patrol.foot
		path=graph.get_point_path(graph.get_closest_point(p),graph.get_closest_point(goal))
		if not g.driving:
			var alt:=trail(p,goal)
			if alt.size()>1 and alt[-1].distance_to(goal)<4:path=alt
		if path.is_empty():
			graph=g.patrol.network
			path=graph.get_point_path(graph.get_closest_point(p),graph.get_closest_point(goal))
		path.append(goal)
		idx=0
		checkpoint=0
		progress_time=elapsed
		idle=0.0
		avoidance=0.0
		straight_reverse=0
		reverse_lane=false
		prev=p
		print("Leg ",done_count()+1,".",c.phase," ",c.task()[3]," car ",collect," t ",snappedf(elapsed,0.1)," from ",p," to ",dest)
	var d:=p.distance_to(dest)
	var radius:=3.0 if g.driving else 0.65
	while idx<path.size()-1 and p.distance_to(path[idx])<radius:idx+=1
	if g.driving:
		for i in range(idx+1,mini(path.size(),idx+10)):
			if p.distance_to(path[i])<p.distance_to(path[idx]):idx=i
		while idx+1<path.size() and p.distance_to(path[idx])<4.2 and p.distance_to(path[idx+1])<8.5:
			idx+=1
	if idx>checkpoint:
		checkpoint=idx
		progress_time=elapsed
	if not g.driving and elapsed-progress_time>7 and idx+3<path.size() and p.distance_to(path[idx])<2.1:
		idx+=1
		avoidance=0
	var target:=path[idx] if d>5 else dest
	if g.driving and c.phase==1 and idx+3<path.size() and d>10:
		var upcoming:=path[idx+3]
		var bend:=p.direction_to(target).angle_to(p.direction_to(upcoming))
		# Anticipate sharp turns instead of targeting the end of the current lane.
		if bend>0.42 and bend<1.6:
			target=target.lerp(upcoming,0.28)
	if not g.driving and step%4==0:
		var space=g.get_world_3d().direct_space_state
		for i in range(mini(idx+18,path.size()-1),idx,-1):
			var q:=PhysicsRayQueryParameters3D.create(p+Vector3.UP,path[i]+Vector3.UP,3 if elapsed<traffic_until else 1,[g.character.get_rid()])
			var side:=p.direction_to(path[i]).cross(Vector3.UP)*0.46
			if not space.intersect_ray(q).is_empty():continue
			q.from+=side
			q.to+=side
			if not space.intersect_ray(q).is_empty():continue
			q.from-=side*2
			q.to-=side*2
			if space.intersect_ray(q).is_empty():
				idx=i
				target=path[idx]
				break
	var dir:=p.direction_to(target).rotated(Vector3.UP,-g.yaw)
	if g.driving and not motor and d<6.0:
		Input.action_press("jump_brake")
		if absf(g.car_speed)<0.5 and not g.interact():Input.action_press("back")
		return
	if d<4.05 and g.driving:
		Input.action_press("jump_brake")
		if absf(g.car_speed)<0.5 and not g.patrol.level:g.interact()
		return
	if collect and not seek_loan and p.distance_to(g.car.position)<3.45:
		g.interact()
		return
	if not g.driving and not collect and d< (2.65 if c.rival.visible else 4.2):
		if c.rival.visible:
			if c.health<40 and c.kits>0:Input.action_press("heal")
			if c.reload_time<=0:c.hit(false)
		else:g.interact()
		return
	if p.distance_to(prev)>1.0:
		prev=p
		idle=0
	idle+=time
	if idle>1.8:
		idle=0
		# Repeated attempts belong to the same obstruction, not the entire city.
		if g.driving and incident.distance_to(p)>10:
			incident=p
			attempts=0
		attempts+=1
		# Use the same R action as a player. It cancels the current leg, so
		# each recovery requires earning the contract again from its start.
		if contracts and g.driving and attempts>=16 and recoveries<2:
			recoveries+=1
			print("RECOVER vehicle via R job ",done_count()+1," retry ",recoveries)
			Input.action_press("reset")
			attempts=0
			return
		avoidance=0.78+(attempts%4)*0.36
		var body:CharacterBody3D=g.car if g.driving else g.character
		var contact:="none"
		var contact_body:Object=null
		for k in body.get_slide_collision_count():
			var collision:=body.get_slide_collision(k)
			if absf(collision.get_normal().y)<0.75:
				contact_body=collision.get_collider()
				contact=contact_body.get_class()
		if not g.driving and attempts>=2 and contact=="AnimatableBody3D" and g.population.motors.has(contact_body):
			if around_traffic(p,dest):return
		# A damaged car may keep hitting the corner of the same building.
		# Back clear before turning onto an alternative street.
		if g.driving and c.phase==1 and attempts>=4 and attempts%4==0 and contact=="StaticBody3D":
			bypass(p,target)
			straight_reverse=2.8
			avoidance=0.0
		if g.driving and attempts>=3 and contact=="AnimatableBody3D":
			var behind:bool=contact_body is AnimatableBody3D and g.population.motors.has(contact_body) and (contact_body.global_position-p).dot(-g.car.basis.z)<-1.0
			if behind:
				# A reversing pilot can pin a following car. Turn forwards to make
				# room, then let the usual route steering acquire the target again.
				escape_turn=3.2
				escape_steer="left" if (contact_body.global_position-p).dot(g.car.basis.x)>0 else "right"
				straight_reverse=0.0
				avoidance=0.0
			elif attempts%3==0:
				if attempts>=6:bypass(p,target)
				straight_reverse=2.8
				avoidance=0
		detour=Vector3.ZERO
		if not g.driving and attempts>=3 and contact in ["AnimatableBody3D","CharacterBody3D"]:
			# A stationary vehicle can also be blocking the sidewalk. Probe with
			# the actual capsule, including behind us, before trying another side.
			var pose:=body.global_transform
			pose.origin+=Vector3.UP*0.06
			var desired:=p.direction_to(target)
			var best:=-INF
			for i in 16:
				var candidate:=desired.rotated(Vector3.UP,i*TAU/16)
				var collision:=KinematicCollision3D.new()
				var free:=5.0
				if body.test_move(pose,candidate*free,collision):
					free=collision.get_travel().length()
				var score:=free+desired.dot(candidate)
				if free>1.0 and score>best:
					detour=candidate.rotated(Vector3.UP,-g.yaw)
					best=score
					avoidance=minf(1.0,free/5.0)
			print("Foot detour ",detour)
		if g.driving:print("State ",g.condition.parts(g.car)," fuel ",snappedf(g.venues.fuel,0.1)," timer ",snappedf(c.timer,0.1)," attempt ",attempts)
		print("Contact ",contact," at ",idx," driving ",g.driving," job ",done_count()+1)
		print("Obstacle ",p," aim ",target," t ",elapsed)
		if contact_body!=null and is_instance_valid(contact_body):
			var source:="world"
			if contact_body is AnimatableBody3D:
				if g.population.motors.has(contact_body):source="traffic"
				elif contact_body.has_meta("street_pedestrian"):source="pedestrian"
			print("Collider ",source," id ",contact_body.get_instance_id()," pos ",contact_body.global_position)
			if source=="traffic":
				for actor in g.population.actors:
					if actor.body==contact_body:
						print("Traffic pace ",actor.pace," offset ",actor.offset," heading ",-contact_body.basis.z," red ",g.scenery.red," player ",g.car.position," player_heading ",-g.car.basis.z)
						break
	if avoidance>0:avoidance-=time
	if g.driving:
		if escape_turn>0:
			escape_turn-=time
			Input.action_press("forward")
			Input.action_press(escape_steer)
			return
		if straight_reverse>0:
			straight_reverse-=time
			Input.action_press("back")
			return
		var angle:=atan2(dir.x,-dir.z)
		# Follow the lane backwards if it reverses along the street we just used.
		# Hold the gear until a bend, then return to the regular driver.
		if c.midway and not reverse_lane and idx<5 and absf(angle)>2.7 and absf(g.car_speed)<1.0:
			reverse_lane=true
		if reverse_lane:
			if absf(angle)<2.05 or avoidance>0:
				reverse_lane=false
			else:
				Input.action_press("back")
				if absf(dir.x)>0.035:Input.action_press("right" if dir.x>0 else "left",minf(1,absf(dir.x)*2.0))
				return
		var reverse:=avoidance>0 or absf(angle)>1.83
		if reverse:
			Input.action_press("back")
			# Start by counter-steering in reverse. Switch lock only after a
			# failed manoeuvre, otherwise the first attempt repeats the impact.
			var alternate:=avoidance>0 and attempts%2==0
			Input.action_press("left" if (angle>0)!=alternate else "right")
		else:
			if absf(angle)>0.04:Input.action_press("right" if angle>0 else "left",minf(1,absf(angle)*2))
			var ahead:=path[mini(idx+3,path.size()-1)]
			var turn:=absf(dir.angle_to(p.direction_to(ahead).rotated(Vector3.UP,-g.yaw)))
			var vmax:=minf(sqrt(21*d),16.0 if absf(angle)<0.23 and turn<0.24 else 5.0)
			# On repeat captures, accelerate earlier as the steering unwinds.
			if g.patrol.level and absf(angle)<(0.48 if retries>0 else 0.3):vmax=18.0
			if g.car_speed>vmax+1:Input.action_press("jump_brake")
			elif g.car_speed<vmax:Input.action_press("forward")
	else:
		if avoidance>0:dir=detour if not detour.is_zero_approx() else dir.rotated(Vector3.UP,1.36 if attempts%2 else -1.36)
		if absf(dir.x)>0.01:Input.action_press("right" if dir.x>0 else "left",absf(dir.x))
		if absf(dir.z)>0.01:Input.action_press("back" if dir.z>0 else "forward",absf(dir.z))
		Input.action_press("run")
func run():
	Engine.physics_ticks_per_second=20
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.menu.close()
	prepare_paths()
	c=g.campaign
	var args:=OS.get_cmdline_user_args()
	var publish:=5
	if "--publish-count" in args:
		if args.size()!=2 or args[0]!="--publish-count" or args[1] not in ["0","1","2","3","4","5"]:
			quit(2)
			return
		publish=int(args[1])
	contracts="--contracts" in args
	if contracts:
		last=80
		if args.size()==3:
			first=clampi(int(args[1])-1,0,79)
			last=clampi(int(args[2]),first+1,80)
		if first>0:
			print("FIXTURE initial errands ",first)
			c.errands=first
	c.switch(2 if contracts else 1)
	print("START ",first+1," to ",last," at ",g.character.position)
	var progress:=first
	while done_count()<last and retries<8 and elapsed<36000 and elapsed-last_leg<550:
		await process_frame
		step+=1
		elapsed+=1.0/Engine.physics_ticks_per_second
		for k in keys:Input.action_release(k)
		if g.film.remaining>0:continue
		if c.health<50 and c.kits<=0 and c.money()>=90:c.buy(0)
		if c.health<50 and c.kits>0 and step%4==0:Input.action_press("heal")
		if c.choice:
			if g.menu.page=="choice":
				var options:Array=g.menu.layer.find_children("*","Button",false,false)
				if options.size()!=2:
					push_error("Missing story choice")
					break
				var option:int=0 if c.truth<publish else 1
				print("CHOICE chapter ",c.chapter+1," publish ",option==0)
				options[option].pressed.emit()
		elif not g.paused:steer(1.0/Engine.physics_ticks_per_second)
		if done_count()>progress:
			progress=done_count()
			recoveries=0
			print("COMPLETE ",progress," t ",snappedf(elapsed,0.1))
		if step%600==0:print("Location ",g.active_position()," idx ",idx," / ",path.size()," t ",elapsed," health ",c.health)
	print("CONTRACTS " if contracts else "JOURNEY ",done_count(),"/",last," in ",snappedf(elapsed,0.1)," seconds ",c.ending() if not contracts else "")
	await g.drain_audio()
	quit(0 if done_count()==last and (contracts or c.truth==publish) else 1)

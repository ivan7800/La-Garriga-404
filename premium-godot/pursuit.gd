extends Node3D
# Patrols use a two-way emergency road graph. Capture is proximity based.
var level:=0
var clear_time:=0.0
var close_time:=0.0
var trail:Array[Vector3]=[]
var lights:Array[Node3D]=[]
var elapsed:=0.0
var gap:=0.0

var foot:=AStar3D.new()
var network:=AStar3D.new()
var roadblock:Node3D
var blocking_path:Array[Vector3]=[]
var closure:=Vector3.ZERO
var backup:Node3D
var refresh:=0.0
var support_path:Array[Vector3]=[]
var deployments:=0
var last_seen:=Vector3.ZERO
var intercept:=Vector3.ZERO
var response:=0.0
var lost:=0.0
var sight:=true
func sees(unit:Node3D,target:Vector3)->bool:
	if unit.position.distance_to(target)>42:return false
	var g=get_parent()
	var ray:=PhysicsRayQueryParameters3D.create(unit.position+Vector3.UP*1.6,target+Vector3.UP*1.45,1,[g.car.get_rid(),g.character.get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
func forecast(target:Vector3,speed:Vector3)->Vector3:
	var guess:=network.get_closest_point(target+speed.limit_length(19)*1.3)
	var origin:=network.get_closest_point(target)
	var probe:=network.get_point_path(origin,guess)
	if probe.is_empty() or probe.size()>15:return target
	return probe[-1]

func roads(city:Node3D)->void:
	var nodes:={}
	for street in city.data.roads+city.data.paths:
		var driveable:bool=street[4] not in ["footway","steps","pedestrian","cycleway","path","bridleway"]
		var a:Vector3=city.point(street[0])
		var b:Vector3=city.point(street[1])
		if a.distance_to(b)<0.1:continue
		var steps:=ceili(a.distance_to(b)/3.0)
		var prev:=-1
		for i in range(steps+1):
			var p:=a.lerp(b,float(i)/steps).snapped(Vector3(0.01,0.01,0.01))
			if not nodes.has(p):
				nodes[p]=nodes.size()
				foot.add_point(nodes[p],p)
			var id:int=nodes[p]
			if driveable and not network.has_point(id):network.add_point(id,p)
			if prev>=0 and prev!=id:
				if not foot.are_points_connected(prev,id):foot.connect_points(prev,id)
				if driveable and not network.are_points_connected(prev,id):network.connect_points(prev,id)
			prev=id
	backup=Node3D.new()
	get_parent().add_child(backup)
	for part in get_children():backup.add_child(part.duplicate())
	backup.hide()
	roadblock=Node3D.new()
	get_parent().add_child(roadblock)
	for part in get_children():roadblock.add_child(part.duplicate())
	roadblock.hide()

func junction(target:Vector3,velocity:Vector3)->Vector3:
	var future:=target+velocity.limit_length(15)*2.8
	var anchor:=network.get_closest_point(target)
	var dest:=network.get_closest_point(future)
	var route:=network.get_id_path(anchor,dest)
	for i in range(route.size()-1,0,-1):
		if network.get_point_connections(route[i]).size()>=3:return network.get_point_position(route[i])
	return network.get_point_position(route[-1]) if not route.is_empty() else target

func plan(unit:Node3D,target:Vector3,path:Array[Vector3])->void:
	var from_id:=network.get_closest_point(unit.position)
	var to_id:=network.get_closest_point(target)
	var points:=network.get_point_path(from_id,to_id,true)
	path.clear()
	for p in points:
		if p.distance_to(unit.position)>0.4:path.append(p)

func chase(unit:Node3D,path:Array[Vector3],budget:float)->void:
	while not path.is_empty() and budget>0:
		var point:=path[0]
		var distance:=unit.position.distance_to(point)
		if distance>0.01:unit.look_at(point)
		unit.position=unit.position.move_toward(point,budget)
		budget-=distance
		if budget>=0:path.pop_front()

func build(city:Node3D)->void:
	hide()
	city.box(self,Vector3(1.86,0.65,4.2),Vector3.UP*0.68,Color("e6e8df"))
	city.box(self,Vector3(1.58,0.58,2.18),Vector3.UP*1.25,Color("182736"))
	for side in [-1,1]:
		city.box(self,Vector3(0.05,0.24,4.1),Vector3(side*0.94,0.77,0),Color("1845ad"))
		for axle in [-1,1]:
			var wheel:Node3D=city.cylinder(self,0.36,0.36,0.22,Vector3(side*0.88,0.38,1.32*axle),Color("151a25"))
			wheel.rotation.z=PI/2
		var tint:=Color("228bff") if side==1 else Color("ff304b")
		var lamp:MeshInstance3D=city.box(self,Vector3(0.6,0.17,0.26),Vector3(side*0.32,1.65,0),tint)
		lamp.material_override.emission_enabled=true
		lamp.material_override.emission=tint
		lights.append(lamp)
	roads(city)

func stop()->void:
	level=0
	response=0
	roadblock.hide()
	blocking_path.clear()
	backup.hide()
	support_path.clear()
	refresh=0
	trail.clear()
	clear_time=0
	close_time=0
	hide()

func start(target:Vector3,severity:int,exit:Vector3=Vector3.INF)->void:
	stop()
	level=severity
	last_seen=target
	intercept=target
	closure=target
	sight=true
	lost=0
	var origin:=network.get_closest_point(target)
	var candidate:=network.get_closest_point(target+Vector3(0.84,0,14))
	if network.get_point_position(candidate).distance_to(target)<10 or network.get_id_path(candidate,origin).is_empty():
		for i in range(8):
			var trial:=network.get_closest_point(target+Vector3(0,0,16).rotated(Vector3.UP,i*PI/4))
			if network.get_point_position(trial).distance_to(target)>=10 and not network.get_id_path(trial,origin).is_empty():
				candidate=trial
				break
	# Keep the first junction of a scripted escape free of spawning patrols.
	if exit.is_finite():
		var route:=network.get_point_path(origin,network.get_closest_point(exit))
		if route.size()>1:
			var heading:=target.direction_to(route[mini(5,route.size()-1)])
			var best:=-INF
			for i in 12:
				var point:=network.get_closest_point(target+Vector3(0,0,17).rotated(Vector3.UP,i*TAU/12))
				var delta:=network.get_point_position(point)-target
				if delta.length()<11 or delta.length()>24:continue
				var score:=-delta.normalized().dot(heading)-absf(delta.length()-16)*0.03
				if score>best and not network.get_id_path(point,origin).is_empty():
					best=score
					candidate=point
	position=network.get_point_position(candidate)
	gap=position.distance_to(target)
	plan(self,target,trail)
	if position.distance_to(target)>0.01:look_at(target)
	show()

func advance(target:Vector3,dt:float)->String:
	if not level:return ""
	target.y=0
	elapsed+=dt
	lights[0].visible=fmod(elapsed,0.42)<0.21
	lights[1].visible=not lights[0].visible
	if response>0:
		response=maxf(0,response-dt)
		gap=position.distance_to(target)
		return ""
	if level>=2 and not backup.visible:
		backup.position=network.get_point_position(network.get_closest_point(position+(position-target).normalized()*12))
		backup.show()
		deployments+=1
		refresh=0
	if level>=4 and not roadblock.visible:
		roadblock.position=network.get_point_position(network.get_closest_point(target+Vector3(26,0,20)))
		if roadblock.position.distance_to(target)<14:roadblock.position=backup.position
		roadblock.show()
		refresh=0
	refresh-=dt
	if refresh<=0:
		sight=sees(self,target) or (backup.visible and sees(backup,target)) or (roadblock.visible and sees(roadblock,target))
		if sight:
			var g=get_parent()
			var speed:Vector3=-g.car.basis.z*g.car_speed if g.driving else g.character.velocity
			intercept=forecast(target,speed)
			if roadblock.visible:closure=junction(target,speed)
			last_seen=target
		var sweep:=last_seen
		if level>=3 and not sight and lost>2.5 and position.distance_to(last_seen)<14:
			# Check side streets around the last sighting, without tracking the hidden player.
			var angle:=floorf(lost/3.0)*2.39996
			var street:=network.get_closest_point(last_seen+Vector3(cos(angle),0,sin(angle))*14)
			if street>=0:sweep=network.get_point_position(street)
		plan(self,sweep,trail)
		# On losing sight, cover the predicted exit instead of stacking all units.
		if roadblock.visible:plan(roadblock,closure if sight or (lost<2.0 and closure!=Vector3.ZERO) else last_seen,blocking_path)
		if backup.visible:plan(backup,intercept if sight or (lost<1.2 and intercept!=Vector3.ZERO) else last_seen,support_path)
		refresh=0.32 if level>=2 else 0.45
	lost=0.0 if sight else lost+dt
	chase(self,trail,(6+2*level)*dt)
	gap=position.distance_to(target)
	if backup.visible:
		chase(backup,support_path,(5+2*level)*dt)
		gap=minf(gap,backup.position.distance_to(target))
	if roadblock.visible:
		chase(roadblock,blocking_path,(6+2*level)*dt)
		gap=minf(gap,roadblock.position.distance_to(target))
	# Sharing a last known position cannot authorize capture through a wall.
	var contact:=false
	if gap<5 and sight:
		for unit in [self,backup,roadblock]:
			if unit.visible and unit.position.distance_squared_to(target)<25 and sees(unit,target):
				contact=true
				break
	close_time=close_time+dt if contact else 0
	clear_time=clear_time+dt if gap>16 else 0
	if close_time>=1.8:
		stop()
		return "caught"
	if clear_time>=1.5+0.36*(level-1) or lost>=4.5:
		stop()
		return "escaped"
	return ""

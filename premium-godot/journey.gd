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
var g
var c
var path:=PackedVector3Array()
var idx:=0
var goal:=Vector3.INF
var elapsed:=0.0
var prev:=Vector3.ZERO
var idle:=0.0
var attempts:=0
var checkpoint:=0
var progress_time:=0.0
var last_leg:=0.0
var avoidance:=0.0
var step:=0
var retries:=0
var step_chapter:=-1
var keys:=["left","right","forward","back","jump_brake","run","interact","strike","heal"]
func _initialize():
	if not OS.get_environment("XDG_DATA_HOME").is_absolute_path() or DirAccess.get_files_at("user://").size()>0:
		push_error("Use an empty, temporary XDG_DATA_HOME")
		quit(2)
		return
	call_deferred("run")
func steer(time:float):
	var p:Vector3=g.active_position()
	p.y=0
	var dest:Vector3=c.location()
	var motor:bool=c.task()[3] in ["drive","escape","timed"]
	var collect:bool=motor and not g.driving
	if collect and p.distance_to(dest)<7.8 and g.dispatch():return
	if collect and p.distance_to(dest)<7.8:dest=g.car.position
	if dest!=goal or (g.driving and path.size()<2):
		if c.chapter==step_chapter and c.phase==0:retries+=1
		if c.chapter!=step_chapter:retries=0
		step_chapter=c.chapter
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
		prev=p
		print("Leg ",c.chapter+1,".",c.phase," ",c.task()[3]," car ",collect," t ",snappedf(elapsed,0.1)," from ",p," to ",dest)
	var d:=p.distance_to(dest)
	var radius:=3.0 if g.driving else 0.65
	while idx<path.size()-1 and p.distance_to(path[idx])<radius:idx+=1
	if g.driving:
		for i in range(idx+1,mini(path.size(),idx+10)):
			if p.distance_to(path[i])<p.distance_to(path[idx]):idx=i
	if idx>checkpoint:
		checkpoint=idx
		progress_time=elapsed
	if not g.driving and elapsed-progress_time>7 and idx+3<path.size():
		idx+=1
		avoidance=0
	var target:=path[idx] if d>5 else dest
	if not g.driving and step%4==0:
		var space=g.get_world_3d().direct_space_state
		for i in range(mini(idx+18,path.size()-1),idx,-1):
			var q:=PhysicsRayQueryParameters3D.create(p+Vector3.UP,path[i]+Vector3.UP,1,[g.character.get_rid()])
			var side:=p.direction_to(path[i]).cross(Vector3.UP)*0.46
			if not space.intersect_ray(q).is_empty():continue
			q.from+=side
			q.to+=side
			if not space.intersect_ray(q).is_empty():continue
			q.from-=side*2
			q.to-=side*2
			if space.intersect_ray(q).is_empty():
				idx=i
				break
	var dir:=p.direction_to(target).rotated(Vector3.UP,-g.yaw)
	if d<4.05 and g.driving:
		Input.action_press("jump_brake")
		if absf(g.car_speed)<0.5 and not g.patrol.level:g.interact()
		return
	if collect and p.distance_to(g.car.position)<3.45:
		g.interact()
		return
	if not g.driving and not collect and d< (2.65 if c.rival.visible else 4.2):
		if c.rival.visible:
			if c.health<40 and c.kits>0:Input.action_press("heal")
			elif c.reload_time<=0:c.hit(false)
		else:g.interact()
		return
	if p.distance_to(prev)>1.0:
		prev=p
		idle=0
	idle+=time
	if idle>1.8:
		idle=0
		attempts+=1
		avoidance=1.15+(attempts%4)*0.43
		if g.driving and g.car.get_slide_collision_count()>0:print("Contact ",g.car.get_slide_collision(0).get_collider()," at ",idx)
		print("Obstacle ",p," aim ",target," t ",elapsed)
	if avoidance>0:avoidance-=time
	if g.driving:
		var angle:=atan2(dir.x,-dir.z)
		var reverse:=avoidance>0 or absf(angle)>1.65
		if reverse:
			Input.action_press("back")
			Input.action_press("left" if (angle>0)!=(attempts%2==1 and avoidance>0) else "right")
		else:
			if absf(angle)>0.04:Input.action_press("right" if angle>0 else "left",minf(1,absf(angle)*2))
			var ahead:=path[mini(idx+3,path.size()-1)]
			var turn:=absf(dir.angle_to(p.direction_to(ahead).rotated(Vector3.UP,-g.yaw)))
			var vmax:=minf(sqrt(21*d),16.0 if absf(angle)<0.23 and turn<0.24 else 5.0)
			if g.car_speed>vmax+1:Input.action_press("jump_brake")
			elif g.car_speed<vmax:Input.action_press("forward")
	else:
		if avoidance>0:dir=dir.rotated(Vector3.UP,1.36 if attempts%2 else -1.36)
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
	c.switch(1)
	while c.chapter<30 and retries<5 and elapsed<7200 and elapsed-last_leg<390:
		await process_frame
		step+=1
		elapsed+=1.0/Engine.physics_ticks_per_second
		for k in keys:Input.action_release(k)
		if g.film.remaining>0:continue
		if c.health<50 and c.kits<=0 and c.money()>=90:c.buy(0)
		if c.health<50 and c.kits>0 and step%4==0:Input.action_press("heal")
		if c.choice:
			if g.menu.page=="choice":g.menu.first.pressed.emit()
		elif not g.paused:steer(1.0/Engine.physics_ticks_per_second)
		if step%600==0:print("Location ",g.active_position()," idx ",idx," / ",path.size()," t ",elapsed," health ",c.health)
	print("JOURNEY ",c.chapter,"/30 in ",snappedf(elapsed,0.1)," seconds, ending ",c.ending())
	await g.drain_audio()
	quit(0 if c.chapter==30 else 1)

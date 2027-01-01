extends Node3D
# Traffic follows closed OSM routes. Pedestrians follow local paths.
var actors: Array[Dictionary] = []
var motors:Array[AnimatableBody3D]=[]
var traffic_positions := PackedVector3Array()
var obstacles := PackedVector3Array()
var game: Node3D
var city: Node3D
const PALETTE = ["a23f36","49677b","d1b894","526557","ded9cc","c5893a"]

func populate(owner_game: Node3D) -> void:
	game = owner_game
	city = game.city
	var circuits: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/routes.json"))
	for motor in [true,false]:
		var routes: Array = (circuits if motor else city.data.paths).duplicate()
		if not motor: routes.sort_custom(func(a,b): return Vector2(a[0][0],a[0][1]).length_squared() < Vector2(b[0][0],b[0][1]).length_squared())
		var count := 0
		for road in routes:
			var a := Vector3.ZERO
			var b := Vector3.ZERO
			if not motor:
				a = city.point(road[0])
				b = city.point(road[1])
				if a.distance_to(b)<32: continue
				if count<22:
					if maxf(absf(a.x),absf(b.x))>207 or maxf(absf(a.z),absf(b.z))>206:continue
				else:
					if a.x< -825 or a.z< -600 or a.x>310 or a.z>805:continue
					if actors.any(func(o):return not o.motor and o.a.distance_to(a)<125):continue
				var axis := a.direction_to(b)
				a += axis*1.5
				b -= axis*1.5
			var body := AnimatableBody3D.new()
			body.sync_to_physics = false
			body.collision_layer = 2
			body.collision_mask = 0
			if not motor: body.set_meta("street_pedestrian", true)
			add_child(body)
			var parts: Array[Node3D] = []
			var hinges: Array[Node3D] = []
			var color := Color(PALETTE[count%PALETTE.size()])
			if motor:
				preload("res://fleet.gd").build(city,body,count,false)
			else:
				var capsule := CapsuleShape3D.new()
				capsule.height = 1.8
				capsule.radius = 0.30
				city.attach_shape(body,capsule,Vector3.UP*0.91)
				city.cylinder(body,0.224,0.162,0.56,Vector3.UP*1.207,color).scale.z=0.7
				limb_shape(body,Vector3.UP*1.405,Vector3(0.253,0.101,0.149),color)
				limb_shape(body,Vector3.UP*0.942,Vector3(0.183,0.112,0.137),Color("263344"))
				var skin:=Color(["cb8e63","99624a","e3b18d","bd8668"][count%4])
				city.cylinder(body,0.074,0.089,0.189,Vector3.UP*1.519,skin)
				limb_shape(body,Vector3.UP*1.678,Vector3(0.113,0.149,0.125),skin)
				limb_shape(body,Vector3(0,1.754,0.025),Vector3(0.121,0.096,0.126),Color("352622"))
				for s in [-1,1]:
					limb_shape(body,Vector3(s*0.049,1.681,-0.115),Vector3(0.014,0.009,0.006),Color("2a2621"))
				for side in [-1,1]:
					for leg in [true,false]:
						var pivot := Node3D.new()
						body.add_child(pivot)
						pivot.position = Vector3(side*(0.11 if leg else 0.26),0.93 if leg else 1.42,0)
						parts.append(pivot)
						var joint:=Node3D.new()
						pivot.add_child(joint)
						hinges.append(joint)
						joint.name="Hinge"
						joint.position.y=-0.414 if leg else -0.286
						var fabric:=Color("263344") if leg else color
						city.cylinder(pivot,0.1 if leg else 0.078,0.073,-joint.position.y,0.5*joint.position,fabric,8)
						limb_shape(joint,Vector3.ZERO,Vector3.ONE*0.074,fabric)
						city.cylinder(joint,0.073,0.049,0.399 if leg else 0.229,Vector3.DOWN*(0.195 if leg else 0.112),fabric if leg else skin,8)
						if leg:limb_shape(joint,Vector3(0,-0.39,-0.049),Vector3(0.086,0.073,0.148),Color("302e31"))
						else:limb_shape(joint,Vector3.DOWN*0.261,Vector3(0.044,0.062,0.052),skin)
						city.bake_parts(joint,100)
				city.bake_parts(body,100)
				for limb in parts:city.bake_parts(limb,100)
			var actor := {"slot":count,"wait":0.0,"routine":count%3,"body":body,"a":a,"b":b,"motor":motor,"parts":parts,"hinges":hinges,"phase":count*2.4,"speed":5.2+count%3 if motor else 1.1+count%3*0.15,"stun":0.0,"stun_total":0.0,"stun_start":Vector3.ZERO,"stun_dir":Vector3.ZERO,"bonk_cooldown":0.0}
			if motor:
				var curve := make_loop(road.points)
				actor.curve = curve
				actor.length = curve.get_baked_length()
				actor.distance = 0.0
				actor.travelled = 0.0
				actor.pace = 0.0
				actor.offset = 0.0
				for attempt in 30:
					actor.distance = fposmod((count+1)*0.382+attempt*0.071,1.0)*actor.length
					body.position = curve.sample_baked(actor.distance)
					if actors.all(func(other): return other.body.position.distance_to(body.position)>10.0): break
				body.look_at(curve.sample_baked(fposmod(actor.distance+1.0,actor.length)))
			else:
				actor.cafe_seen=false
				body.position = a.lerp(b,0.18+0.12*(count%5))
				body.look_at(b)
			actors.append(actor)
			if motor:motors.append(body)
			count += 1
			if count >= (24 if motor else 46): break

func make_loop(points:Array) -> Curve3D:
	var curve := Curve3D.new()
	curve.bake_interval = 0.35
	for i in points.size():
		var a:Vector3 = city.point(points[i-1])
		var b:Vector3 = city.point(points[i])
		var c:Vector3 = city.point(points[(i+1)%points.size()])
		var incoming := a.direction_to(b)
		var outgoing := b.direction_to(c)
		var entry := b-incoming*minf(4,a.distance_to(b)*0.4)+incoming.cross(Vector3.UP)*1.15
		var exit := b+outgoing*minf(4,b.distance_to(c)*0.4)+outgoing.cross(Vector3.UP)*1.15
		var middle := b+(incoming+outgoing).normalized().cross(Vector3.UP)*1.15
		for k in 6:
			var t := k/5.0
			curve.add_point(entry.lerp(middle,t).lerp(middle.lerp(exit,t),t))
	curve.add_point(curve.get_point_position(0))
	return curve

# Compare every car against the same snapshot. Hidden, borrowed cars are
# excluded. Only brake behind traffic in this lane, with a progressive gap.
func following_speed(pos:Vector3, heading:Vector3, speed:float, wetness:=0.0) -> float:
	for other in traffic_positions:
		var gap := other-pos
		if gap.length_squared()>100.0:continue
		var forward := gap.dot(heading)
		if forward>0 and absf(gap.cross(heading).y)<1.9:
			speed=minf(speed,maxf(0.0,(forward-4.9-wetness*1.25)*1.6))
	return speed

func obstacle_ahead(pos:Vector3,heading:Vector3,other:Vector3,motor:bool)->bool:
	var gap:=other-pos
	var forward:=gap.dot(heading)
	if forward<=0.0 or forward>=(7.5 if motor else 3.2):return false
	var lateral:=gap-heading*forward
	return lateral.length_squared()<(2.8*2.8 if motor else 1.15*1.15)

func advance(dt:float) -> void:
	var player:Vector3=game.active_position()
	var eye:Vector3=game.cam.global_position if game.cam else player
	var animate_sq:=1600.0 if game.quality==0 else 10000.0
	var hour:float=game.climate.hour
	var shift:bool=(hour>=7 and hour<9) or (hour>=17 and hour<19)
	var lunch:bool=hour>=13 and hour<15
	var wet:bool=game.climate.wetness>0.5
	var paces := Vector3(1.72 if shift else 1.12,1.52 if lunch else 1.26,1.66 if hour<10 else 1.38)
	var local_life:bool=game.campaign.mode==3 and game.sim.active(1)
	if was_local and not local_life:
		for actor in actors:
			if actor.has("journey"):
				actor.erase("journey")
				actor.tag.hide()
				if actor.has("arrived_stamp"):
					actor.erase("arrived_stamp")
					actor.body.show()
					actor.body.collision_layer=2
				if actor.has("previous"):
					actor.a=actor.body.position
					actor.b=actor.previous
	was_local=local_life
	if local_life:
		route_budget=1
		hour_stamp=game.sim.d.day*24+int(hour)
	traffic_positions.clear()
	for car in motors:
		if car.visible:traffic_positions.append(car.position)
	var crossing_peds:=PackedVector3Array()
	if game.campaign.mode==3:
		var zones:Array=game.scenery.CROSSINGS
		for walker in actors:
			if walker.motor or not walker.body.visible:continue
			var location:Vector3=walker.body.position
			for zone in zones:
				if location.distance_squared_to(zone)<42:
					crossing_peds.append(location)
					break
	obstacles.clear()
	if game.car.visible:obstacles.append(game.car.position)
	if game.red!=game.car and game.red.visible:obstacles.append(game.red.position)
	if not game.driving and game.character.visible:obstacles.append(game.character.position)
	if local_life and game.patrol.level:
		for unit in [game.patrol,game.patrol.backup,game.patrol.roadblock]:
			if is_instance_valid(unit) and unit.visible:obstacles.append(unit.position)
	for actor in actors:
		var body: AnimatableBody3D = actor.body
		if not actor.motor:
			actor.bonk_cooldown=maxf(0.0,actor.bonk_cooldown-dt)
			if actor.get("indoors",0.0)>0:
				actor.indoors=maxf(0,actor.indoors-dt)
				if actor.indoors>0:continue
				body.position=actor.doorstep
			if local_life and actor.has("arrived_stamp"):
				if actor.arrived_stamp==hour_stamp:continue
				var next_place:int=game.sim.destination(actor.resident_id)
				if next_place==actor.resident_place and (next_place in [12,13,14] or game.venues.is_open(next_place)):
					actor.arrived_stamp=hour_stamp
					actor.stamp=hour_stamp
					continue
				# Wait indoors until the bounded path planner can service departure.
				if not route_budget:continue
				actor.erase("arrived_stamp")
				body.show()
				body.collision_layer=2
			if actor.stun>0.0:
				actor.stun=maxf(0.0,actor.stun-dt)
				var progress:float=1.0-float(actor.stun)/float(actor.stun_total)
				body.position=actor.stun_start+actor.stun_dir*(sin(progress*PI)*2.1)+Vector3.UP*(sin(progress*PI)*0.82)
				body.rotation.z=sin(progress*PI*2.0)*1.15
				if actor.stun<=0.0:
					var safe:Vector3=actor.a if actor.a.distance_to(game.car.position)>actor.b.distance_to(game.car.position) else actor.b
					var other:Vector3=actor.b if safe==actor.a else actor.a
					body.position=safe
					body.rotation.z=0.0
					actor.a=safe
					actor.b=other
					actor.wait=1.1
					body.collision_layer=2
				continue
		if not body.visible:
			if actor.motor or (not local_life and hour<6 and actor.routine!=2):continue
			body.show()
			body.collision_layer=2
		if not local_life and not actor.motor and hour<6 and actor.routine!=2:
			body.visible=false
			body.collision_layer=0
			continue
		var goal: Vector3 = actor.b
		var panic:bool=not actor.motor and ((game.patrol.level>0 and body.position.distance_squared_to(player)<484) or (game.campaign.mode==3 and game.driving and absf(game.car_speed)>9 and body.position.distance_squared_to(player)<49))
		if panic and goal.distance_squared_to(player)<actor.a.distance_squared_to(player):
			actor.b=actor.a
			actor.a=goal
			goal=actor.b
		var scheduled:=false
		if local_life and not actor.motor and not panic:
			goal=resident_goal(actor)
			scheduled=actor.has("journey") and not actor.journey.is_empty()
			if actor.has("arrived_stamp"):continue
		var heading := -body.basis.z if actor.motor else body.position.direction_to(goal)
		var blocked:bool=actor.motor and game.scenery.must_stop(body.position,heading)
		for obstacle in obstacles:
			if obstacle_ahead(body.position,heading,obstacle,actor.motor):
				blocked = true
				break
		if actor.motor:
			for pedestrian in crossing_peds:
				if obstacle_ahead(body.position,heading,pedestrian,true):
					blocked=true
					break
			var rush_factor:=0.86 if local_life and shift else 1.0
			var target := 0.0 if blocked else following_speed(body.position,heading,actor.speed*rush_factor*(1.0-0.16*game.climate.wetness),game.climate.wetness)
			actor.pace=move_toward(actor.pace,target,dt*(12 if target<actor.pace else 3))
			var amount:float=actor.pace*dt
			actor.travelled+=amount
			actor.distance=fposmod(actor.distance+amount,actor.length)
			var centre:Vector3=actor.curve.sample_baked(actor.distance)
			var tangent:Vector3=centre.direction_to(actor.curve.sample_baked(fposmod(actor.distance+1.6,actor.length)))
			var to_player:Vector3=game.car.position-centre
			var yield_space:bool=game.driving and absf(to_player.dot(tangent))<13.0 and absf(to_player.cross(tangent).y)<3.5 and tangent.dot(-game.car.basis.z)<-0.25
			actor.offset=move_toward(actor.offset,2.22 if yield_space else 0.74,dt*1.8)
			body.position=centre+tangent.cross(Vector3.UP)*actor.offset
			# The body is offset from the curve. Aiming back at its centre makes
			# a car slide sideways even on a straight road.
			if tangent.length_squared()>0.001:body.look_at(body.position+tangent)
			continue
		var animate:=body.position.distance_squared_to(eye)<animate_sq
		if panic:actor.wait=0.0
		if not scheduled and not actor.cafe_seen and not panic and not wet and not blocked and actor.wait<=0 and not shift and city.avenue.service>0 and absf(body.position.z)<40:
			var cafe:int=city.avenue.nearest_cafe(body.position,3.8)
			if cafe>=0:
				var point:Vector3=city.avenue.cafes[cafe].position
				point.y=body.position.y
				if body.position.distance_squared_to(point)>0.1:
					body.look_at(point)
					actor.wait=3.6 if lunch else 1.8
					actor.cafe_seen=true
		if animate and not scheduled and not panic and not wet and not blocked and not actor.cafe_seen and actor.wait<=0:
			for site in range(35,game.venues.SITES.size()):
				var door:Vector3=game.venues.SITES[site]
				door.y=body.position.y
				var distance2:=body.position.distance_squared_to(door)
				if distance2>0.25 and distance2<8 and game.venues.is_open(site):
					body.look_at(door)
					actor.wait=4.5 if lunch else 2.2
					actor.cafe_seen=true
					break
		if actor.wait>0 or blocked:
			actor.wait=maxf(0,actor.wait-dt)
			if not animate:continue
			var ease:=minf(1,dt*6)
			for i in actor.parts.size():
				var part:Node3D=actor.parts[i]
				var joint:Node3D=actor.hinges[i]
				var gesture:bool=not blocked and actor.routine==1 and i==1
				part.rotation.x=lerpf(part.rotation.x,0.64 if gesture else 0.0,ease)
				joint.rotation.x=lerpf(joint.rotation.x,1.18 if gesture else 0.0,ease)
			continue
		if scheduled and body.position.distance_squared_to(goal)<0.0144:continue
		if body.position.distance_squared_to(goal)<0.0144:
			actor.cafe_seen=false
			if not panic:
				var work:bool=hour>=8 and hour<18
				actor.wait=[0.6,3.8,6.0][actor.routine] if work else [4.0,1.2,2.0][actor.routine]
				if lunch and actor.routine==1:actor.wait=14.0
				if wet:actor.wait*=0.2
				# A short visit at the end of a route, never through an obstacle.
				if game.campaign.mode==3 and (lunch or wet or shift) and player.distance_squared_to(goal)>36:
					for k in game.venues.SITES.size():
						if goal.distance_squared_to(game.venues.SITES[k])>36 or not game.venues.is_open(k):continue
						actor.doorstep=goal
						actor.indoors=18.0 if lunch else 9.0
						body.hide()
						body.collision_layer=0
						break
			actor.b=actor.a
			actor.a=goal
			continue
		if (-body.basis.z).dot(heading)<0.99999:body.look_at(goal)
		actor.speed=paces[actor.routine]
		if game.campaign.mode==3 and not panic and game.scenery.red:
			for crossing in game.scenery.CROSSINGS:
				if body.position.distance_squared_to(crossing)<36:actor.speed*=1.24
		var brisk:bool=wet or (actor.routine==0 and hour<9)
		var distance:float=actor.speed*dt*(2.5 if panic else (1.45 if brisk else 1.0))
		var from:=body.position
		body.position=from.move_toward(goal,distance)
		# Phase follows actual distance, including shortened steps at endpoints.
		var stride:=1.84 if panic else (1.46 if brisk else 1.24)
		actor.phase+=from.distance_to(body.position)*TAU/stride
		if not animate:continue
		var swing:=sin(actor.phase)*(0.65 if panic else (0.46 if brisk else 0.39))
		var lift:=cos(actor.phase)
		for leg in [0,2]:
			var bend:=maxf(0,lift)*(1.14 if panic else 0.63)
			actor.parts[leg].rotation.x=swing+0.46*bend
			actor.hinges[leg].rotation.x=-bend
			actor.parts[leg+1].rotation.x=-swing
			actor.hinges[leg+1].rotation.x=1.08 if panic else 0.28+0.12*lift
			swing=-swing
			lift=-lift

func bonk_pedestrian(body: Object, force: float, away: Vector3) -> bool:
	if force<4.2 or not is_instance_valid(body) or not body.has_meta("street_pedestrian"):
		return false
	for actor in actors:
		if actor.motor or actor.body!=body or actor.bonk_cooldown>0.0 or actor.stun>0.0:
			continue
		actor.bonk_cooldown=5.0
		actor.stun=1.15
		actor.stun_total=1.15
		actor.stun_start=body.position
		actor.stun_dir=Vector3(away.x,0.0,away.z).normalized()
		if actor.stun_dir.length_squared()<0.01:actor.stun_dir=Vector3.FORWARD
		actor.wait=0.0
		body.collision_layer=0
		return true
	return false

# Low-poly ellipsoids baked into the actor's rigid segments on spawn.
func limb_shape(parent:Node3D,p:Vector3,r:Vector3,tint:Color)->void:
	var part:MeshInstance3D=city.oval(parent,p,r,tint)
	part.mesh.radial_segments=8
	part.mesh.rings=3

# One A* request per update. All 46 pedestrians keep the same resident
# identity across in-game days; the daily schedule determines their destination.
var was_local:=false
var hour_stamp:=0
var route_budget:=1
func resident_goal(actor:Dictionary)->Vector3:
	var body:AnimatableBody3D=actor.body
	if actor.get("stamp",-1)!=hour_stamp or not actor.has("journey"):
		if not route_budget:
			if actor.has("journey") and not actor.journey.is_empty():
				return actor.journey[mini(actor.cursor,actor.journey.size()-1)]
			return actor.b
		route_budget-=1
		var sim=game.sim
		var id:int=posmod(actor.slot,sim.N)
		var place:int=sim.destination(id)
		var walk:AStar3D=game.patrol.foot
		var route:=walk.get_point_path(walk.get_closest_point(body.position),walk.get_closest_point(game.venues.SITES[place]))
		actor.resident_id=id
		actor.resident_place=place
		actor.stamp=hour_stamp
		actor.journey=route
		actor.cursor=0
		if not actor.has("tag"):
			var tag:=Label3D.new()
			body.add_child(tag)
			tag.position.y=2.1
			tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			tag.visibility_range_end=16
			tag.pixel_size=0.006
			actor.tag=tag
		actor.tag.text=sim.name_of(id)+"  ·  "+game.venues.NAMES[place]
		actor.tag.visible=not route.is_empty()
		actor.wait=0.0
	var path:PackedVector3Array=actor.journey
	if path.is_empty():return actor.b
	while actor.cursor<path.size() and body.position.distance_squared_to(path[actor.cursor])<0.08:
		actor.cursor+=1
	if actor.cursor==path.size():
		# A disconnected route, or a distant street anchor, is not arrival.
		# Keep the resident on the street rather than disappearing in mid-block.
		var place:int=actor.resident_place
		var door:Vector3=game.venues.SITES[place]
		var home:bool=place>=12 and place<=14
		if body.position.distance_squared_to(door)<=100 and (home or game.venues.is_open(place)):
			actor.arrived_stamp=hour_stamp
			actor.tag.hide()
			body.hide()
			body.collision_layer=0
		actor.wait=1.0
		return body.position
	if actor.cursor>0 and actor.b!=path[actor.cursor]:
		actor.previous=path[actor.cursor-1]
		actor.a=actor.previous
		actor.b=path[actor.cursor]
	return path[actor.cursor]

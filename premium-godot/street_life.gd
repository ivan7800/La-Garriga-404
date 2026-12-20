extends Node3D
# Traffic follows closed OSM routes. Pedestrians follow local paths.
var actors: Array[Dictionary] = []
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
			add_child(body)
			var parts := []
			var color := Color(PALETTE[count%PALETTE.size()])
			if motor:
				var shape := BoxShape3D.new()
				shape.size = Vector3(1.76,1.35,3.98)
				city.attach_shape(body,shape,Vector3.UP*0.8)
				city.box(body,Vector3(1.76,0.64,3.98),Vector3.UP*0.68,color)
				city.box(body,Vector3(1.55,0.55,2.1),Vector3(0,1.23,0.24),Color("233642"))
				city.box(body,Vector3(1.58,0.10,2.12),Vector3(0,1.54,0.24),color)
				for side in [-1,1]:
					for axle in [-1.25,1.25]:
						var tire: Node3D = city.cylinder(body,0.34,0.34,0.24,Vector3(side*0.82,0.38,axle),Color("20242a"))
						tire.rotation.z = PI/2
					for sign_z in [-1,1]:
						city.box(body,Vector3(0.42,0.16,0.06),Vector3(side*0.58,0.80,sign_z*2.0),Color("ffefb5" if sign_z<0 else "bc3031"))
			else:
				var capsule := CapsuleShape3D.new()
				capsule.height = 1.8
				capsule.radius = 0.30
				city.attach_shape(body,capsule,Vector3.UP*0.91)
				city.cylinder(body,0.22,0.19,0.63,Vector3.UP*1.21,color)
				city.cylinder(body,0.13,0.14,0.29,Vector3.UP*1.66,Color("be8b6a"))
				city.cylinder(body,0.13,0.15,0.10,Vector3.UP*1.80,Color("392f2a"))
				for side in [-1,1]:
					for leg in [true,false]:
						var pivot := Node3D.new()
						body.add_child(pivot)
						pivot.position = Vector3(side*(0.11 if leg else 0.26),0.93 if leg else 1.42,0)
						parts.append(pivot)
						city.box(pivot,Vector3(0.15,0.80,0.18) if leg else Vector3(0.12,0.56,0.14),Vector3.DOWN*(0.40 if leg else 0.28),Color("263344") if leg else color)
						if leg: city.box(pivot,Vector3(0.17,0.12,0.26),Vector3(0,-0.81,-0.04),Color("302e31"))
			var actor := {"wait":0.0,"routine":count%3,"body":body,"a":a,"b":b,"motor":motor,"parts":parts,"phase":0.0,"speed":5.2+count%3 if motor else 1.1+count%3*0.15}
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
				body.position = a.lerp(b,0.18+0.12*(count%5))
				body.look_at(b)
			actors.append(actor)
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

func advance(dt:float) -> void:
	for actor in actors:
		var body: AnimatableBody3D = actor.body
		if not body.visible:
			if actor.motor or game.climate.hour<6:continue
			body.show()
			body.collision_layer=2
		if not actor.motor and game.climate.hour<6 and actor.speed<1.3:
			body.visible=false
			body.collision_layer=0
			continue
		var goal: Vector3 = actor.b
		var panic:bool=not actor.motor and game.patrol.level>0 and body.position.distance_to(game.active_position())<22
		if panic and goal.distance_to(game.active_position())<actor.a.distance_to(game.active_position()):
			actor.b=actor.a
			actor.a=goal
			goal=actor.b
		if actor.motor:
			goal = actor.curve.sample_baked(fposmod(actor.distance+2.6,actor.length))
		var heading := body.position.direction_to(goal)
		var blocked:bool=actor.motor and game.scenery.must_stop(body.position,heading)
		for obstacle in [game.car,game.red,game.character]:
			if not obstacle.visible: continue
			if obstacle == game.character and game.driving: continue
			var delta:Vector3 = obstacle.position-body.position
			if delta.dot(heading)>0 and delta.length() < (7.5 if actor.motor else 3.2):
				blocked = true
		if actor.motor:
			for other in actors:
				if not other.motor or not other.body.visible or other.body==body: continue
				var gap:Vector3 = other.body.position-body.position
				if gap.dot(heading)>0 and gap.length()<7.5 and absf(gap.cross(heading).y)<1.9:
					blocked=true
			actor.pace=move_toward(actor.pace,0.0 if blocked else actor.speed,dt*(12 if blocked else 3))
			var amount:float=actor.pace*dt
			actor.travelled+=amount
			actor.distance=fposmod(actor.distance+amount,actor.length)
			var centre:Vector3=actor.curve.sample_baked(actor.distance)
			var tangent:Vector3=centre.direction_to(actor.curve.sample_baked(fposmod(actor.distance+1.6,actor.length)))
			var yield_space:bool=game.driving and game.car.position.distance_to(centre)<13 and tangent.dot(-game.car.basis.z)<-0.25
			actor.offset=move_toward(actor.offset,2.22 if yield_space else 0.74,dt*1.8)
			body.position=centre+tangent.cross(Vector3.UP)*actor.offset
			if body.position.distance_squared_to(goal)>0.001: body.look_at(goal)
			continue
		if panic:actor.wait=0.0
		if actor.wait>0 or blocked:
			actor.wait=maxf(0,actor.wait-dt)
			for part in actor.parts:part.rotation.x=lerpf(part.rotation.x,0,dt*6)
			if not blocked and actor.routine==1:actor.parts[1].rotation.x=1.1
			continue
		if body.position.distance_to(goal)<0.12:
			if not panic:
				var work:bool=game.climate.hour>=8 and game.climate.hour<18
				actor.wait=[0.6,3.8,6.0][actor.routine] if work else [4.0,1.2,2.0][actor.routine]
			actor.b=actor.a
			actor.a=goal
			continue
		body.look_at(goal)
		body.position=body.position.move_toward(goal,actor.speed*dt*(2.5 if panic else (1.45 if game.climate.wetness>0.5 or (actor.routine==0 and game.climate.hour<9) else 1.0)))
		actor.phase+=dt*actor.speed*5
		for i in actor.parts.size():
			actor.parts[i].rotation.x=sin(actor.phase)*0.45*(1 if i in [0,3] else -1)

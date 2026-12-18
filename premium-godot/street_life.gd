extends Node3D
# Short local routes. Vehicles keep right, pedestrians follow mapped paths.
var actors: Array[Dictionary] = []
var game: Node3D
var city: Node3D
const PALETTE = ["a23f36","49677b","d1b894","526557","ded9cc","c5893a"]

func populate(owner_game: Node3D) -> void:
	game = owner_game
	city = game.city
	for motor in [true,false]:
		var routes: Array = (city.data.roads if motor else city.data.paths).duplicate()
		routes.sort_custom(func(a,b): return Vector2(a[0][0],a[0][1]).length_squared() < Vector2(b[0][0],b[0][1]).length_squared())
		var count := 0
		for road in routes:
			var a: Vector3 = city.point(road[0])
			var b: Vector3 = city.point(road[1])
			if a.distance_to(b) < 32 or (motor and road[2] < 6): continue
			if maxf(absf(a.x),absf(b.x)) > 207 or maxf(absf(a.z),absf(b.z)) > 206: continue
			if motor and road[3] == "El Passeig": continue
			var axis := a.direction_to(b)
			var margin := 6.0 if motor else 1.5
			a += axis*margin
			b -= axis*margin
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
			var lane := Vector3(-axis.z,0,axis.x)*1.48 if motor else Vector3.ZERO
			body.position = a.lerp(b,0.18+0.12*(count%5))+lane
			body.look_at(b+lane)
			actors.append({"turn":0.0,"body":body,"a":a,"b":b,"lane":lane,"motor":motor,"parts":parts,"phase":0.0,"speed":5.2+count%3 if motor else 1.1+count%3*0.15})
			count += 1
			if count >= (12 if motor else 22): break

func advance(dt: float) -> void:
	for actor in actors:
		var body: AnimatableBody3D = actor.body
		var goal: Vector3 = actor.b+actor.lane
		var heading := body.position.direction_to(goal)
		var blocked := false
		for obstacle in [game.car,game.character]:
			if obstacle == game.character and game.driving: continue
			var delta: Vector3 = obstacle.position-body.position
			if delta.dot(heading)>0 and delta.length() < (6.2 if actor.motor else 3.2):
				blocked = true
		if blocked: continue
		if actor.turn>0.0:
			# Semicircle joins the two lanes without crossing diagonally down the street.
			var forward:Vector3=actor.a.direction_to(actor.b)
			var theta:float=minf(PI,actor.turn+dt*1.35)
			body.position=actor.b+actor.lane*cos(theta)+forward*actor.lane.length()*sin(theta)
			body.look_at(body.position+forward*cos(theta)-actor.lane.normalized()*sin(theta))
			actor.turn=theta
			if theta<PI: continue
			actor.turn=0.0
		elif actor.motor and body.position.distance_to(goal)<0.12:
			actor.turn=0.001
			continue
		var next := body.position.move_toward(goal,actor.speed*dt)
		if body.position.distance_to(goal)<0.12 or (actor.motor and body.position.distance_to(actor.b-actor.lane)<0.01):
			var start: Vector3 = actor.a
			actor.a = actor.b
			actor.b = start
			actor.lane = -actor.lane
			continue
		body.look_at(goal)
		body.position = next
		actor.phase += dt*actor.speed*5
		for i in actor.parts.size():
			actor.parts[i].rotation.x = sin(actor.phase)*0.45*(1 if i in [0,3] else -1)

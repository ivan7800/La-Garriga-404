extends Node3D
var city:Node3D
var park=preload("res://park.gd").new()
var rail:=Curve3D.new()
var train:Array[Node3D]=[]
var lights:Array[MeshInstance3D]=[]
var cycle:=0.0
var red:=false
const CROSSINGS:=[Vector3(2.32,0,39.04),Vector3(-422.28,0,-183.7),Vector3(-545.47,0,647.7)]
func setup(district:Node3D)->void:
	city=district
	services()
	car_parks()
	var rng:=RandomNumberGenerator.new()
	rng.seed=177
	var mountain:=SurfaceTool.new()
	mountain.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 2:
		var prev:=Vector3.ZERO
		for i in 145:
			var a:=TAU*i/144
			var h:=125+60*sin(a*5+row)+25*sin(a*11)+rng.randf_range(-18,20)
			var p:=Vector3(-245,0,100)+Vector3(cos(a),0,sin(a))*(1260-row*150)+Vector3.UP*(h-row*62)
			if i:
				var col:=Color("61778a") if row==0 else Color("476452")
				city.quad(mountain,Vector3(prev.x,-8,prev.z),prev,p,Vector3(p.x,-8,p.z),col.lightened(rng.randf()*0.09),Vector3.UP)
			prev=p
	city.finish(mountain,false)
	add_child(park)
	park.build(city)
	for p in CROSSINGS:
		for i in 7:city.box(self,Vector3(0.46,0.02,2.5),p+Vector3(i-3,0.068,-4),Color("e1dac6"))
		var pole:Vector3=p+Vector3(4,0,-4)
		city.cylinder(self,0.06,0.1,3.2,pole+Vector3.UP*1.6,Color("343937"))
		city.box(self,Vector3(0.45,0.9,0.42),pole+Vector3.UP*3.3,Color("18282e"))
		lights.append(city.box(self,Vector3(0.32,0.38,0.46),pole+Vector3.UP*3.33,Color.GREEN))
	for i in [6,5,4,3,2,1,0,10,9]:
		var edge:Array=city.data.rails[i]
		if rail.point_count==0:rail.add_point(city.point(edge[1]))
		rail.add_point(city.point(edge[0]))
	rail.add_point(Vector3(75.93,0,-141.3))
	rail.add_point(Vector3(81.5,0,-54.49))
	for i in 3:
		var coach:=Node3D.new()
		add_child(coach)
		train.append(coach)
		city.box(coach,Vector3(2.8,2.8,14),Vector3.UP*1.95,Color("efe7d6"))
		city.box(coach,Vector3(2.86,0.35,14.05),Vector3.UP*1.2,Color("db5c2d"))
		for j in 7:city.box(coach,Vector3(2.84,0.9,1.58),Vector3(0,2.34,j*1.94-5.8),Color("253948"))
		city.box(coach,Vector3(2.25,1.1,14.05),Vector3.UP*2.45,Color("273b49"))
		city.box(coach,Vector3(2.3,0.56,13),Vector3.UP*0.39,Color("353435"))
	advance(0)
func advance(dt:float)->void:
	cycle=fmod(cycle+dt,96.0)
	var was_red:=red
	red=fmod(cycle,16.0)>10
	if was_red!=red or dt==0:
		for lamp in lights:
			lamp.material_override.emission_enabled=true
			lamp.material_override.emission=Color("ff361c") if red else Color("4dff8d")
			lamp.material_override.albedo_color=lamp.material_override.emission
	var time:=cycle if cycle<48 else 96-cycle
	var length:=rail.get_baked_length()
	var lead:=minf(1,time/38.0)*(length-70)+33
	for i in 3:
		var offset:=lead-i*14.45
		train[i].position=rail.sample_baked(offset)
		train[i].look_at(rail.sample_baked(offset+1))
func must_stop(pos:Vector3,heading:Vector3)->bool:
	if incident.visible and incident.position.distance_to(pos)<7 and (incident.position-pos).dot(heading)>0:return true
	if red:
		for point in CROSSINGS:
			var delta:Vector3=point-pos
			if delta.length()<11 and delta.dot(heading)>4:return true
	return false
var ambulance:=Node3D.new()
var incident:=Node3D.new()
var beacon:MeshInstance3D
var event_time:=0.0
var next_event:=55.0
var aid_path:=PackedVector3Array()
var aid_target:=0

var rng_events:=RandomNumberGenerator.new()
var event_count:=0
var service_signs:Array[Label3D]=[]
func services()->void:
	rng_events.seed=6439
	add_child(ambulance)
	add_child(incident)
	ambulance.hide()
	incident.hide()
	city.box(ambulance,Vector3(2,2.1,4.35),Vector3.UP*1.38,Color("eedf72"))
	city.box(ambulance,Vector3(2.07,0.82,1.3),Vector3(0,1.85,-1.58),Color("223451"))
	for i in [-1,1]:
		for z in [-1.4,1.4]:city.cylinder(ambulance,0.38,0.38,0.32,Vector3(0.94*i,0.4,z),Color("161821")).rotation.z=PI/2
		for dims in [Vector3(2.04,0.25,1.05),Vector3(2.04,1.05,0.25)]:
			if i==1:city.box(ambulance,dims,Vector3(0,1.6,0.55),Color("ce392c"))
	beacon=city.box(ambulance,Vector3(1.4,0.22,0.35),Vector3(0,2.54,-1.28),Color("3588ff"))
	var wreck:=Node3D.new()
	incident.add_child(wreck)
	wreck.rotation=Vector3(0.04,0.72,-0.16)
	city.box(wreck,Vector3(1.78,0.8,3.8),Vector3.UP*0.68,Color("924534"))
	city.box(wreck,Vector3(1.42,0.58,2.1),Vector3.UP*1.25,Color("233b46"))
	for i in 4:
		city.cylinder(incident,0.045,0.28,0.7,Vector3(i-1.5,0.36,3.2),Color("ec7127"))
	for pair in [[Vector3(-65,0,198),"URGÈNCIES"],[Vector3(-129,0,-199),"POLICIA LOCAL"]]:
		var signpost:=Label3D.new()
		add_child(signpost)
		signpost.text=pair[1]
		signpost.position=pair[0]+Vector3(2.5,3.3,0)
		signpost.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		signpost.visibility_range_end=72
		signpost.pixel_size=0.024
		service_signs.append(signpost)
	for point in [Vector3(61,0,-118),Vector3(-422,0,-180),Vector3(-143,0,46)]:
		for i in 3:
			var seat:Vector3=point+Vector3(4.5,0,3*i)
			city.cylinder(self,0.52,0.52,0.095,seat+Vector3.UP*0.8,Color("f7dbad"))
			city.cylinder(self,0.05,0.1,2.6,seat+Vector3.UP*1.3,Color("795940"))
			city.cylinder(self,0.1,1.23,0.48,seat+Vector3.UP*2.7,Color("bf6741") if i%2 else Color("367872"))
			for j in [-1,1]:city.box(self,Vector3(0.47,0.5,0.44),seat+Vector3(0.82*j,0.25,0),Color("694634"))
func dispatch(game:Node3D)->void:
	var network:AStar3D=game.patrol.network
	var index:=rng_events.randi_range(0,19)
	var site:Vector3=game.campaign.Story.point(index)
	if site.distance_to(game.active_position())<20:return
	incident.position=site+Vector3.RIGHT*2.2
	var start:=network.get_closest_point(site+Vector3(60,0,80))
	aid_path=network.get_point_path(start,network.get_closest_point(site))
	if aid_path.size()<2:return
	ambulance.position=aid_path[0]
	aid_target=1
	event_time=32
	event_count+=1
	incident.show()
	ambulance.show()
	game.note("112  ·  "+game.campaign.Story.SITES[index])

func incident_help_available(game:Node3D)->bool:
	return incident.visible and event_time>0.0 and game.patrol.level==0 and not game.campaign.active() and game.active_position().distance_to(incident.position)<=8.0

func resolve_incident(game:Node3D)->bool:
	if not incident_help_available(game):return false
	var previous_cash:int=game.campaign.cash
	game.campaign.cash+=125
	if not game.campaign.save():
		game.campaign.cash=previous_cash
		game.note(game.campaign.tr2("No se pudo guardar la recompensa","No s'ha pogut desar la recompensa"))
		return false
	event_time=0.0
	ambulance.hide()
	incident.hide()
	beacon.hide()
	game.note(game.campaign.tr2("Emergencias asistidas · +125 CR","Emergències assistides · +125 CR"))
	return true

func urban_tick(game:Node3D,dt:float)->void:
	next_event-=dt
	if next_event<0:
		next_event=rng_events.randf_range(70,135)
		if not game.patrol.level:dispatch(game)
	if event_time>0:
		event_time-=dt
		beacon.visible=fmod(event_time,0.44)<0.22
		if aid_target<aid_path.size():
			var goal:=aid_path[aid_target]
			if ambulance.position.distance_to(goal)>0.01:ambulance.look_at(goal)
			ambulance.position=ambulance.position.move_toward(goal,11*dt)
			if ambulance.position.distance_to(goal)<0.08:aid_target+=1
		if event_time<=0:
			ambulance.hide()
			incident.hide()

const LOTS:=[Vector3(85,0,-108),Vector3(-542,0,660),Vector3(-172,0,39),Vector3(-78,0,180)]
func car_parks()->void:
	for i in LOTS.size():
		var lot:=Node3D.new()
		add_child(lot)
		lot.position=LOTS[i]
		city.box(lot,Vector3(8.35,0.03,5.5),Vector3.UP*0.024,Color("696b67"))
		for k in 4:
			city.box(lot,Vector3(0.08,0.012,5.15),Vector3(-4.05+k*2.7,0.046,0),Color("eae4c8"))
		city.box(lot,Vector3(0.09,2.4,0.09),Vector3(-3.95,1.2,-2.62),Color("586467"))
		city.box(lot,Vector3(0.74,0.74,0.09),Vector3(-3.95,2.4,-2.62),Color("245892"))
		city.bake_parts(lot,125)
		var signpost:=Label3D.new()
		lot.add_child(signpost)
		signpost.text="P"
		signpost.position=Vector3(-3.95,2.4,-2.55)
		signpost.pixel_size=0.018
		signpost.visibility_range_end=80
		var parked:=StaticBody3D.new()
		lot.add_child(parked)
		parked.position=Vector3(2.7,0.045,0)
		preload("res://fleet.gd").build(city,parked,i,false)
		for part in parked.find_children("*","GeometryInstance3D",true,false):
			part.visibility_range_end=110

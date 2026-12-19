extends Node3D
# Arcade pursuit along the player's trail. The patrol is a visual proximity sensor.
var level:=0
var clear_time:=0.0
var close_time:=0.0
var trail:Array[Vector3]=[]
var lights:Array[Node3D]=[]
var elapsed:=0.0
var gap:=0.0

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

func stop()->void:
	level=0
	trail.clear()
	clear_time=0
	close_time=0
	hide()

func start(target:Vector3,severity:int)->void:
	stop()
	level=severity
	position=target+Vector3(0.84,0,14)
	gap=14
	trail.append(target)
	look_at(target)
	show()

func advance(target:Vector3,dt:float)->String:
	if not level:return ""
	target.y=0
	elapsed+=dt
	lights[0].visible=fmod(elapsed,0.42)<0.21
	lights[1].visible=not lights[0].visible
	if trail.is_empty() or trail.back().distance_to(target)>1:trail.append(target)
	var budget:float=(6+2*level)*dt
	while not trail.is_empty() and budget>0:
		var point:=trail[0]
		var distance:=position.distance_to(point)
		if distance>0.01:look_at(point)
		position=position.move_toward(point,budget)
		budget-=distance
		if budget>=0:trail.pop_front()
	gap=position.distance_to(target)
	close_time=close_time+dt if gap<5 else 0
	clear_time=clear_time+dt if gap>16 else 0
	if close_time>=1.8:
		stop()
		return "caught"
	if clear_time>=1.5:
		stop()
		return "escaped"
	return ""

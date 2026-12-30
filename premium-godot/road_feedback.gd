extends Node3D
# A bounded pool shared by the two driving modes. No physics bodies.
const CAPACITY:=160
var strips:=MultiMesh.new()
var cursor:=0
var count:=0
var previous:=Vector3.INF
var active:Node3D
var brake:StandardMaterial3D
var reverse:Node3D
var braking:=false
var lift:=0.0
var spring_rate:=0.0

func _ready()->void:
	var draw:=MultiMeshInstance3D.new()
	var rubber:=StandardMaterial3D.new()
	rubber.albedo_color=Color(0.055,0.049,0.043,0.58)
	rubber.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	var mesh:=BoxMesh.new()
	mesh.material=rubber
	strips.transform_format=MultiMesh.TRANSFORM_3D
	strips.mesh=mesh
	strips.instance_count=CAPACITY
	strips.visible_instance_count=0
	draw.multimesh=strips
	draw.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(draw)

func reset()->void:
	release_car()
	cursor=0
	count=0
	strips.visible_instance_count=0

func release_car()->void:
	if is_instance_valid(active):
		if reverse:reverse.hide()
		if brake:brake.emission_enabled=false
		var panel:=active.get_node_or_null("Coachwork") as Node3D
		if panel:panel.position.y=0
	active=null
	brake=null
	reverse=null
	braking=false
	previous=Vector3.INF
	lift=0
	spring_rate=0

func bind_car(body:Node3D)->void:
	release_car()
	active=body
	var panel:=body.get_node_or_null("Coachwork") as MeshInstance3D
	if not panel:return
	reverse=panel.get_node_or_null("Reverse")
	if reverse:
		brake=reverse.get_meta("brake")
		return
	for i in panel.mesh.get_surface_count():
		var mat:=panel.mesh.surface_get_material(i) as StandardMaterial3D
		if not mat or not mat.resource_name.begins_with("Ruby"):continue
		brake=mat.duplicate()
		brake.emission=Color("ff1405")
		panel.set_surface_override_material(i,brake)
		reverse=Node3D.new()
		reverse.name="Reverse"
		panel.add_child(reverse)
		reverse.set_meta("brake",brake)
		var white:=StandardMaterial3D.new()
		white.emission_enabled=true
		white.emission=Color("eaffff")
		for side in [-1,1]:
			var lamp:=MeshInstance3D.new()
			var lens:=BoxMesh.new()
			lens.size=Vector3(0.12,0.074,0.018)
			lens.material=white
			lamp.mesh=lens
			lamp.position=Vector3(side*0.43,0.66,2.222)
			reverse.add_child(lamp)
		reverse.hide()
		break

func update_car(body:Node3D,dt:float,speed:float,stop:bool,sliding:bool,rear_damage:float)->void:
	if active!=body:bind_car(body)
	if not reverse:return
	braking=stop
	brake.emission_enabled=stop
	brake.emission_energy_multiplier=3.0-1.6*rear_damage
	reverse.visible=speed< -0.15
	reverse.position=Vector3(0,0.14,-0.293)*rear_damage
	var panel:=reverse.get_parent() as Node3D
	var axle:=body.global_transform*Vector3(0,0,1.385*panel.scale.z)
	var front:=body.global_transform*Vector3(0,0,-1.385*panel.scale.z)
	var load:float=(bump(front)+bump(axle))*0.5
	var step:=minf(dt,0.033)
	spring_rate+=((load-lift)*195-spring_rate*14)*step
	lift=clampf(lift+spring_rate*step,-0.025,0.07)
	panel.position.y=lift
	if not sliding or absf(speed)<4 or bump(axle)>0:
		previous=Vector3.INF
		return
	axle.y=0.065
	if not previous.is_finite() or previous.distance_to(axle)>2:
		previous=axle
		return
	var length:=previous.distance_to(axle)
	if length<0.24:return
	var basis:=Basis.looking_at(axle-previous,Vector3.UP)
	for side in [-1,1]:
		var origin:Vector3=(axle+previous)*0.5+basis.x*side*0.86*panel.scale.x
		strips.set_instance_transform(cursor,Transform3D(basis.scaled_local(Vector3(0.17,0.005,length)),origin))
		cursor=(cursor+1)%CAPACITY
		count=mini(CAPACITY,count+1)
	strips.visible_instance_count=count
	previous=axle

static func bump(p:Vector3)->float:
	if absf(p.x-p.z*0.059)>3.15:return 0
	var distance:=minf(absf(p.z+22),absf(p.z-16))
	return 0.06*(1.0-smoothstep(0.15,0.84,distance))

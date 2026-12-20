extends RefCounted
# Per-car values in order: engine, steering, brakes, tire grip.
const ZERO:=Vector4i(0,0,0,0)
var garage:Dictionary={}

func parts(body:Node3D)->Vector4i:
	return body.get_meta("parts",ZERO)

func register(body:Node3D,id:int)->void:
	body.set_meta("garage_id",id)
	var record:Dictionary=garage.get(id,{})
	if record.has("condition"):
		body.set_meta("damage",record.condition)
	body.set_meta("parts",record.get("parts",ZERO))
	reshape(body)

func record_car(body:Node3D)->void:
	var id:int=body.get_meta("garage_id",-1)
	if id>=0:garage[id]={"condition":body.get_meta("damage"),"parts":parts(body)}

func restore(raw:Variant)->void:
	garage.clear()
	if typeof(raw)!=TYPE_DICTIONARY:return
	for id in raw:
		if typeof(id)!=TYPE_INT or id<0 or id>32:continue
		var item:Variant=raw[id]
		if typeof(item)!=TYPE_DICTIONARY or typeof(item.get("parts"))!=TYPE_VECTOR4I or typeof(item.get("condition"))!=TYPE_INT:continue
		garage[id]={"condition":clampi(item.condition,0,100),"parts":item.parts.clampi(0,100)}

func repair(body:Node3D)->void:
	body.set_meta("damage",0)
	body.set_meta("parts",ZERO)
	reshape(body)
	record_car(body)

func hit(body:Node3D,normal:Vector3,speed:float)->void:
	var local:=body.global_basis.inverse()*normal
	var power:=roundi(speed*2.0)
	var wear:=parts(body)
	# Outward surface normal points back at the nose on a head-on impact.
	if absf(local.z)>=absf(local.x):
		if local.z>=0:wear.x+=power
		else:wear.z+=power
		wear.w+=roundi(power*0.18)
	else:
		wear.y+=power
		wear.w+=roundi(power*0.78)
	body.set_meta("parts",wear.clampi(0,100))
	reshape(body)
	body.set_meta("damage",mini(100,int(body.get_meta("damage"))+power))
	record_car(body)

# Only rebuild on a change in condition. Never mutate the shared imported GLB.
func reshape(body:Node3D)->void:
	var shell:=body.find_child("Coachwork",true,false) as MeshInstance3D
	if shell==null:return
	if not shell.has_meta("factory"):shell.set_meta("factory",shell.mesh)
	var factory:Mesh=shell.get_meta("factory")
	var coat:int=shell.get_meta("finish")
	var paint:=shell.get_surface_override_material(coat)
	var wear:=parts(body)
	if wear==ZERO:
		shell.mesh=factory
	else:
		var bent:=ArrayMesh.new()
		for i in factory.get_surface_count():
			var data:=factory.surface_get_arrays(i)
			var points:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
			for j in points.size():
				var p:=points[j]
				var nose:=smoothstep(1.09,2.2,-p.z)*wear.x*0.01
				var rear:=smoothstep(1.27,2.2,p.z)*wear.z*0.01
				var side:=smoothstep(0.64,0.91,absf(p.x))*(1-smoothstep(0.2,1.34,absf(p.z)))*wear.y*0.01
				p.x-=signf(p.x)*side*0.186
				p.y+=(nose+rear)*(0.092+0.059*cos(8*p.x))
				p.z+=0.345*nose-0.293*rear
				points[j]=p
			data[Mesh.ARRAY_VERTEX]=points
			bent.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
			bent.surface_set_material(i,factory.surface_get_material(i))
		shell.mesh=bent
	shell.set_surface_override_material(coat,paint)

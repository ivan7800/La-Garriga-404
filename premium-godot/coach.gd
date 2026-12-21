extends RefCounted
const BODIES:=[
	preload("res://art/urbana.glb"),preload("res://art/berlina.glb"),
	preload("res://art/gt.glb"),preload("res://art/suv.glb"),preload("res://art/pickup.glb")
]
static var shells:Dictionary={}
static var rims:Dictionary={}

static func install(city:Node3D,parent:Node3D,style:int,w:float,h:float,l:float,axles:float,color:Color,moving:bool)->Array[Node3D]:
	if not shells.has(style):
		var source:Node=BODIES[style].instantiate()
		var part:MeshInstance3D=source.find_children("*","MeshInstance3D",true,false)[0]
		shells[style]=part.mesh
		source.free()
	var panel:=MeshInstance3D.new()
	panel.name="Coachwork"
	panel.mesh=shells[style]
	parent.add_child(panel)
	panel.scale=Vector3(w/1.86,h/1.49,l/4.38)
	panel.visibility_range_end=260
	for j in panel.mesh.get_surface_count():
		var mat:StandardMaterial3D=panel.mesh.surface_get_material(j)
		if mat.resource_name.begins_with("Paint"):
			var lacquer:StandardMaterial3D=mat.duplicate()
			lacquer.albedo_color=color
			lacquer.metallic=0.38
			lacquer.roughness=0.235
			lacquer.clearcoat_enabled=true
			lacquer.clearcoat=0.74
			lacquer.clearcoat_roughness=0.17
			panel.set_surface_override_material(j,lacquer)
			panel.set_meta("finish",j)
	var wheels:Array[Node3D]=[]
	for side in [-1,1]:
		for axle in [-1,1]:
			var pivot:=MeshInstance3D.new()
			parent.add_child(pivot)
			pivot.position=Vector3(side*w*0.478,0.36,axle*axles*0.5)
			if not rims.has(side):
				var holder:=Node3D.new()
				var rubber:=Color("14171c")
				city.cylinder(holder,0.36,0.36,0.241,Vector3.ZERO,rubber,24).rotation.z=PI/2
				city.cylinder(holder,0.245,0.245,0.249,Vector3.ZERO,Color("98a5ac"),24).rotation.z=PI/2
				city.cylinder(holder,0.222,0.222,0.255,Vector3.ZERO,Color("222833"),24).rotation.z=PI/2
				for i in 5:
					city.box(holder,Vector3(0.016,0.451,0.029),Vector3(side*0.134,0,0),Color("d3d5d4")).rotation.x=i*PI/5
				city.cylinder(holder,0.068,0.068,0.293,Vector3.ZERO,Color("516071")).rotation.z=PI/2
				city.bake_parts(holder,170)
				rims[side]=[holder.get_child(0).mesh,holder.get_child(0).material_override]
				holder.free()
			pivot.mesh=rims[side][0]
			pivot.material_override=rims[side][1]
			pivot.visibility_range_end=260
			if moving:wheels.append(pivot)
	return wheels

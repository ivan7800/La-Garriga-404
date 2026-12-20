extends Node3D
var rng:=RandomNumberGenerator.new()
var leaf_mat:=ShaderMaterial.new()
var batches:Array[MultiMeshInstance3D]=[]
var crowns:=0
var city:Node3D
var meshes:Array[Mesh]=[]
func foliage()->Mesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 145:
		var y:=rng.randf_range(-1,1)
		var az:=rng.randf()*TAU
		var n:=Vector3(sqrt(1-y*y)*cos(az),y,sqrt(1-y*y)*sin(az))
		var p:=n*rng.randf_range(0.52,1.0)
		var x:=Vector3(-sin(az),0,cos(az))*rng.randf_range(0.14,0.31)
		var z:=x.cross(n)*rng.randf_range(0.63,1.24)
		var col:=Color("2e4a32").lerp(Color("acc35c"),clampf(0.33+0.38*y+rng.randf_range(-0.2,0.26),0,1))
		city.quad(st,p-x,p+z,p+x,p-z,col,n)
	return st.commit()
func build(c:Node3D)->void:
	city=c
	rng.seed=804
	leaf_mat.shader=preload("res://leaves.gdshader")
	var bark:=CylinderMesh.new()
	bark.top_radius=0.59
	bark.bottom_radius=1
	bark.radial_segments=9
	bark.height=1
	bark.material=c.material(Color("795944"))
	var leaf:=foliage()
	var core:=SphereMesh.new()
	core.radial_segments=10
	core.rings=5
	core.material=c.material(Color("436231"))
	meshes=[bark,core,leaf]
	var sections:={}
	var sites:Array=c.data.trees.duplicate()
	for z in range(-92,116,13):
		for side in [-1,1]:sites.append([z*0.058+side*5.45,z,7.9])
	for t in sites:
		var p:=Vector3(t[0],0,t[1])
		var key:=Vector2i(floori(p.x/90),floori(p.z/90))
		if not sections.has(key):sections[key]=[[],[],[]]
		var list:Array=sections[key]
		var h:=float(t[2])
		var is_pine:=h>8
		var trunk:=h*0.48
		list[0].append(Transform3D(Basis.IDENTITY.scaled(Vector3(0.24,trunk,0.24)),p+Vector3.UP*trunk/2))
		for k in 6:
			var a:=k*2.4+rng.randf_range(-0.35,0.35)
			var bottom:=p+Vector3.UP*trunk*rng.randf_range(0.55,0.88)
			var tip:=p+Vector3(cos(a)*(0.26-k*0.035),0.56+0.058*k,sin(a)*(0.26-k*0.035))*h
			if is_pine:tip=tip.lerp(p+Vector3.UP*h*0.81,0.42)
			var rot:=Basis(Quaternion(Vector3.UP,bottom.direction_to(tip)))
			list[0].append(Transform3D(rot*Basis.IDENTITY.scaled(Vector3(0.106,bottom.distance_to(tip),0.106)),bottom.lerp(tip,0.5)))
			var r:=h*rng.randf_range(0.17,0.24)
			var stretch:=Vector3(r,r*0.79,r)
			list[1].append(Transform3D(Basis.IDENTITY.scaled(stretch*Vector3(1.48,0.74,1.48)),tip))
			list[2].append(Transform3D(Basis(Vector3.UP,a).scaled(stretch),tip))
			crowns+=1
	for z in range(-85,99,26):
		for sign_x in [-1,1]:
			var base:=Node3D.new()
			add_child(base)
			base.position=Vector3(z*0.058+sign_x*5.1,0.07,z)
			base.rotation.y=sign_x*1.57
			for i in 4:
				c.box(base,Vector3(1.9,0.055,0.105),Vector3(0,0.44,i*0.123-0.18),Color("99572c"))
			for i in 3:
				c.box(base,Vector3(1.9,0.104,0.07),Vector3(0,0.59+0.14*i,0.23+i*0.026),Color("a16130"))
			for side in [-1,1]:
				c.box(base,Vector3(0.08,0.45,0.34),Vector3(side*0.71,0.2,0),Color("223431"))
				c.box(base,Vector3(0.074,0.55,0.064),Vector3(side*0.71,0.66,0.31),Color("223431"))
			for part in base.get_children():part.visibility_range_end=66
	for parts in sections.values():
		for i in 3:
			var layer:=MultiMeshInstance3D.new()
			var multi:=MultiMesh.new()
			multi.transform_format=MultiMesh.TRANSFORM_3D
			multi.mesh=meshes[i]
			multi.instance_count=parts[i].size()
			for k in parts[i].size():multi.set_instance_transform(k,parts[i][k])
			layer.multimesh=multi
			if i==2:
				layer.material_override=leaf_mat
				layer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				batches.append(layer)
			layer.visibility_range_end=300 if i!=2 else 115
			add_child(layer)
func quality(value:int)->void:
	for layer in batches:layer.visibility_range_end=[40,95,160][value]

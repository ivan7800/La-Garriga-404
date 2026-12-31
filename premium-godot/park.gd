extends Node3D
var rng:=RandomNumberGenerator.new()
var leaf_mat:=ShaderMaterial.new()
var batches:Array[MultiMeshInstance3D]=[]
var trees:Array[MultiMeshInstance3D]=[]
var crowns:=0
var city:Node3D
var meshes:Array[Mesh]=[]
func foliage()->Mesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 64:
		var y:=rng.randf_range(-1,1)
		var az:=rng.randf()*TAU
		var n:=Vector3(sqrt(1-y*y)*cos(az),y,sqrt(1-y*y)*sin(az))
		var p:=n*rng.randf_range(0.52,1.0)
		var x:=Vector3(-sin(az),0,cos(az))*rng.randf_range(0.094,0.201)
		var z:=x.cross(n)*rng.randf_range(0.98,1.83)
		var col:=Color("304a37").lerp(Color("a2b66a"),clampf(0.33+0.38*y+rng.randf_range(-0.2,0.26),0,1))
		city.quad(st,p-x,p+z,p+x,p-z,col,n)
		if i%3==0:city.triangle(st,p-x*0.43,p+x*0.43,p+z*0.67+0.14*n,col.lightened(0.064),n)
	st.index()
	return st.commit()
func build(c:Node3D)->void:
	city=c
	rng.seed=804
	leaf_mat.shader=preload("res://leaves.gdshader")
	var bark:=CylinderMesh.new()
	bark.top_radius=0.59
	bark.bottom_radius=1
	bark.radial_segments=8
	bark.rings=0
	bark.height=1
	bark.material=c.material(Color("795944"))
	var leaf:=foliage()
	var core:=SphereMesh.new()
	core.radial_segments=8
	core.rings=4
	var model:=core.surface_get_arrays(0)
	var vertices:PackedVector3Array=model[Mesh.ARRAY_VERTEX]
	for idx in vertices.size():
		var v:=vertices[idx]
		vertices[idx]=v*(1.0+0.19*sin(v.x*12+v.y*7)*cos(v.z*17))
	model[Mesh.ARRAY_VERTEX]=vertices
	var canopy:=ArrayMesh.new()
	canopy.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,model)
	canopy.surface_set_material(0,c.material(Color("49643e")))
	meshes=[bark,canopy,leaf]
	var sections:={}
	var sites:Array=c.data.trees.duplicate()
	for z in range(-36,260,11):
		for side in [-1,1]:sites.append([c.avenue.centre(z)+side*(5.45 if z<50 else 2.45),z,8.0])
	for t in sites:
		var p:=Vector3(t[0],0,t[1])
		var key:=Vector2i(floori(p.x/54),floori(p.z/54))
		if not sections.has(key):sections[key]=[[],[],[]]
		var list:Array=sections[key]
		var h:=float(t[2])
		var is_pine:=h>8
		var trunk:=h*0.48
		list[0].append(Transform3D(Basis.IDENTITY.scaled(Vector3(0.19,trunk,0.19)),p+Vector3.UP*trunk/2))
		for k in 6:
			var a:=k*2.4+rng.randf_range(-0.35,0.35)
			var bottom:=p+Vector3.UP*trunk*rng.randf_range(0.55,0.88)
			var tip:=p+Vector3(cos(a)*(0.26-k*0.035),0.56+0.058*k,sin(a)*(0.26-k*0.035))*h
			if is_pine:tip=tip.lerp(p+Vector3.UP*h*0.81,0.42)
			var rot:=Basis(Quaternion(Vector3.UP,bottom.direction_to(tip)))
			list[0].append(Transform3D(rot*Basis.IDENTITY.scaled(Vector3(0.106,bottom.distance_to(tip),0.106)),bottom.lerp(tip,0.5)))
			var r:=h*rng.randf_range(0.17,0.24)
			var stretch:=Vector3(r*0.90,r*1.07,r*0.90) if is_pine else Vector3(r*1.10,r*0.72,r)
			list[1].append(Transform3D(Basis(Vector3.UP,a).scaled(stretch*Vector3(1.51,0.77,1.51)),tip))
			list[2].append(Transform3D(Basis(Vector3.UP,a).scaled(stretch),tip))
			crowns+=1
	for z in range(-24,256,36):
		for sign_x in [-1,1]:
			var base:=Node3D.new()
			add_child(base)
			base.position=Vector3(c.avenue.centre(z)+sign_x*(5.1 if z<50 else 2.0),0.07,z)
			base.rotation.y=sign_x*1.57
			for i in 4:
				c.box(base,Vector3(1.9,0.055,0.105),Vector3(0,0.44,i*0.123-0.18),Color("99572c"))
			for i in 3:
				c.box(base,Vector3(1.9,0.104,0.07),Vector3(0,0.59+0.14*i,0.23+i*0.026),Color("a16130"))
			for side in [-1,1]:
				c.box(base,Vector3(0.08,0.45,0.34),Vector3(side*0.71,0.2,0),Color("223431"))
				c.box(base,Vector3(0.074,0.55,0.064),Vector3(side*0.71,0.66,0.31),Color("223431"))
			for side in [-1,1]:
				var pot:=Vector3(side*1.41,0.22,0)
				c.cylinder(base,0.328,0.219,0.44,pot,Color("b65838"))
				c.cylinder(base,0.351,0.351,0.086,pot+Vector3.UP*0.187,Color("e09667"))
				for k in 9:
					var v:=pot+Vector3(0.211*sin(2.4*k),0.286+0.052*sin(k),0.202*cos(2.4*k))
					c.cylinder(base,0.033,0.11,0.29,v,Color("507938"),5).rotation.z=sin(k)*0.82
					c.cylinder(base,0.072,0.021,0.154,v+Vector3.UP*0.154,Color("9d79a5"),5)
			c.bake_parts(base,80)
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
			else:trees.append(layer)
			layer.visibility_range_end=245 if i!=2 else 115
			add_child(layer)
func quality(value:int)->void:
	for layer in trees:layer.visibility_range_end=[125,190,245,310][value]
	for layer in batches:layer.visibility_range_end=[30,58,115,152][value]

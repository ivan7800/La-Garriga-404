extends RefCounted
## Deterministic decorative vegetation on mapped green polygons.
## No claim of individual real trees; no new collision on roads or sidewalks.
const CELL:=120.0
const LIMIT:=350
const VegetationMaterial=preload("res://relief_plant.gdshader")
var grove:Dictionary={}
var road_cells:Dictionary={}
var building_cells:Dictionary={}
var plants:Array[Vector3]=[]
var instances:Array[MultiMeshInstance3D]=[]
var leaf_material:=ShaderMaterial.new()
func key(p:Vector2)->Vector2i:return Vector2i(floori(p.x/CELL),floori(p.y/CELL))
func register(box:Rect2,row:Variant,table:Dictionary)->void:
	var lo:=key(box.position)
	var hi:=key(box.end)
	for x in range(lo.x,hi.x+1):
		for z in range(lo.y,hi.y+1):
			var k:=Vector2i(x,z)
			if not table.has(k):table[k]=[]
			table[k].append(row)
func clear_place(p:Vector2)->bool:
	for r in road_cells.get(key(p),[]):
		var a:=Vector2(r[0][0],r[0][1])
		var b:=Vector2(r[1][0],r[1][1])
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))<float(r[2])*0.5+3.5:return false
	for poly in building_cells.get(key(p),[]):
		if Geometry2D.is_point_in_polygon(p,poly):return false
		for i in poly.size():
			if p.distance_to(Geometry2D.get_closest_point_to_segment(p,poly[i],poly[(i+1)%poly.size()]))<3:return false
	return true
func bounds(poly:PackedVector2Array)->Rect2:
	var b:=Rect2(poly[0],Vector2.ZERO)
	for p in poly:b=b.expand(p)
	return b
func polygon(row:Array)->PackedVector2Array:
	var p:=PackedVector2Array()
	for q in row:p.append(Vector2(q[0],q[1]))
	return p
func generate(data:Dictionary,landscape:Control,parent:Node3D,quality:int)->void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=404092
	for r in data.roads:
		var a:=Vector2(r[0][0],r[0][1])
		var b:=Vector2(r[1][0],r[1][1])
		register(Rect2(a,Vector2.ZERO).expand(b).grow(float(r[2])*0.5+4),r,road_cells)
	for b in data.buildings:
		var poly:=polygon(b.p)
		if poly.size()<3:continue
		register(bounds(poly).grow(4),poly,building_cells)
	var spacing:=20.0 if quality<=0 else 15.0
	for patch in data.areas:
		if patch.kind not in ["park","grass","garden"]:continue
		var poly:=polygon(patch.p)
		if poly.size()<3:continue
		var area:=bounds(poly)
		for x in range(floori(area.position.x/spacing),ceili(area.end.x/spacing)):
			for z in range(floori(area.position.y/spacing),ceili(area.end.y/spacing)):
				if plants.size()>=LIMIT:break
				var p:=Vector2((x+0.5)*spacing+rng.randf_range(-4,4),(z+0.5)*spacing+rng.randf_range(-4,4))
				if not Geometry2D.is_point_in_polygon(p,poly) or not clear_place(p):continue
				var ground:Vector3=landscape.point(p.x,p.y)
				var k:=key(p)
				if not grove.has(k):grove[k]=[]
				var tall:=rng.randf()<0.72
				grove[k].append([ground,tall,rng.randf_range(0.72,1.25),rng.randf()])
				plants.append(ground)
	var trunk:=CylinderMesh.new()
	trunk.top_radius=0.1
	trunk.bottom_radius=0.15
	trunk.height=2.7
	trunk.radial_segments=6
	trunk.rings=1
	var crown:=SphereMesh.new()
	crown.radius=1.0
	crown.height=2.0
	crown.radial_segments=8
	crown.rings=4
	var bark:=StandardMaterial3D.new()
	bark.albedo_color=Color("635747")
	bark.roughness=0.93
	leaf_material.shader=VegetationMaterial
	leaf_material.set_shader_parameter("breeze",0.35)
	for k in grove:
		var branches:Array[Transform3D]=[]
		var canopy:Array[Transform3D]=[]
		var colors:Array[Color]=[]
		for entry in grove[k]:
			var p:Vector3=entry[0]
			var scale:float=entry[2]
			var tall:bool=entry[1]
			var variant:float=entry[3]
			if tall:
				branches.append(Transform3D(Basis.from_scale(Vector3(scale,scale,scale)),p+Vector3.UP*1.35*scale))
				var wide:=Vector3(1.9,1.05,1.65) if variant>0.45 else Vector3(1.2,1.7,1.2)
				canopy.append(Transform3D(Basis.from_scale(wide*scale),p+Vector3.UP*2.9*scale))
			else:
				canopy.append(Transform3D(Basis.from_scale(Vector3(0.9,0.45,0.85)*scale),p+Vector3.UP*0.46*scale))
			colors.append(Color("687954").lerp(Color("445e42"),variant))
		add_mesh(parent,trunk,branches,[],bark,k,"trunks")
		add_mesh(parent,crown,canopy,colors,leaf_material,k,"crowns")
func add_mesh(parent:Node3D,mesh:Mesh,transforms:Array[Transform3D],colors:Array[Color],material:Material,k:Vector2i,label:String)->void:
	if transforms.is_empty():return
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=not colors.is_empty()
	mm.mesh=mesh
	mm.instance_count=transforms.size()
	for i in transforms.size():
		mm.set_instance_transform(i,transforms[i])
		if not colors.is_empty():mm.set_instance_color(i,colors[i])
	var node:=MultiMeshInstance3D.new()
	node.name="Grove_%d_%d_%s"%[k.x,k.y,label]
	node.multimesh=mm
	node.material_override=material
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	instances.append(node)
func weather(wet:float)->void:
	leaf_material.set_shader_parameter("breeze",0.35+0.75*wet)

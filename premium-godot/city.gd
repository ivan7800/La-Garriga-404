extends Node3D
## Native geometry from the existing OSM snapshot. All architecture details are original approximations.
var data: Dictionary
var geo := SurfaceTool.new()
var solid := SurfaceTool.new()
var windows := SurfaceTool.new()
var bounds: Array
var building_polygons := 0
var rng := RandomNumberGenerator.new()

func build() -> void:
	data = JSON.parse_string(FileAccess.get_file_as_string("res://data/city.json"))
	bounds = data.bounds
	rng.seed = 404
	geo.begin(Mesh.PRIMITIVE_TRIANGLES)
	solid.begin(Mesh.PRIMITIVE_TRIANGLES)
	windows.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Flat terrain is deliberate in this first playable district.
	quad(geo, Vector3(-300,0,-330),Vector3(-300,0,290),Vector3(300,0,290),Vector3(300,0,-330),Color("a5a18a"),Vector3.UP)
	for a in data.areas:
		polygon(geo,a.p,0.008,Color("718466") if a.kind in ["park","grass","garden"] else Color("bcb09a"))
	for r in data.paths:
		road(r,0.015,Color("b8aa96"),0.0)
	for r in data.roads:
		road(r,0.025,Color("c7bca9"),2.0)
	for r in data.roads:
		road(r,0.045,Color("4b5155"),0.0)
		if float(r[2]) >= 6.0 and str(r[4]) not in ["service","track"]:
			markings(r)
	for b in data.buildings:
		building(b)
	finish(geo, false)
	finish(solid, true)
	finish(windows, false)
	var floor_body := StaticBody3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(600,1,620)
	attach_shape(floor_body,floor_shape,Vector3(0,-0.5,-20))
	add_child(floor_body)
	# Physical district edges, clearly visible by low barriers.
	for edge in [[Vector3(bounds[0],0,(bounds[2]+bounds[3])/2),Vector3(0.7,2.4,bounds[3]-bounds[2])],[Vector3(bounds[1],0,(bounds[2]+bounds[3])/2),Vector3(0.7,2.4,bounds[3]-bounds[2])],[Vector3(0,0,bounds[2]),Vector3(bounds[1]-bounds[0],2.4,0.7)],[Vector3(0,0,bounds[3]),Vector3(bounds[1]-bounds[0],2.4,0.7)]]:
		var wall := StaticBody3D.new()
		add_child(wall)
		wall.position = edge[0]+Vector3.UP*1.2
		var shape := BoxShape3D.new()
		shape.size = edge[1]
		attach_shape(wall,shape,Vector3.ZERO)
		box(wall,edge[1],Vector3.ZERO,Color("7a776d"))
	for t in data.trees:
		var pos := Vector3(t[0],0,t[1]); var h := float(t[2])
		var tree := Node3D.new(); add_child(tree); tree.position=pos
		cylinder(tree,0.19,0.28,h*0.68,Vector3.UP*h*0.34,Color("77604b"))
		cylinder(tree,0.7,1.9,h*0.63,Vector3.UP*h*0.72,Color("506846"),9)
		cylinder(tree,0.15,1.4,h*0.48,Vector3.UP*h,Color("617d4c"),9)
	# Planted avenue lamps along the initial playable street, offset from its centerline.
	for i in range(-30,34,13):
		for side in [-1,1]:
			var lamp := Node3D.new(); add_child(lamp); lamp.position=Vector3(side*4.1-0.059*i,0,i)
			cylinder(lamp,0.055,0.12,3.8,Vector3.UP*1.9,Color("424b49"))
			box(lamp,Vector3(0.45,0.25,0.45),Vector3.UP*3.86,Color("e9cf91"))

func point(p: Array,y:float=0.0) -> Vector3:
	return Vector3(p[0],y,p[1])
func triangle(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,col:Color,n:Vector3) -> void:
	for v in [a,b,c]:
		st.set_color(col); st.set_normal(n); st.add_vertex(v)
func quad(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color,n:Vector3) -> void:
	triangle(st,a,b,c,col,n);triangle(st,a,c,d,col,n)
func polygon(st:SurfaceTool,p:Array,y:float,col:Color) -> void:
	var poly := PackedVector2Array()
	for q in p: poly.append(Vector2(q[0],q[1]))
	var ids := Geometry2D.triangulate_polygon(poly)
	for i in range(0,ids.size(),3):
		triangle(st,point(p[ids[i]],y),point(p[ids[i+1]],y),point(p[ids[i+2]],y),col,Vector3.UP)
func road(r:Array,y:float,col:Color,extra:float) -> void:
	var a := point(r[0],y); var b := point(r[1],y)
	var delta := b-a
	if delta.length_squared()<0.01:return
	var width := (float(r[2])+extra)*0.5
	var side := Vector3(-delta.z,0,delta.x).normalized()*width
	quad(geo,a-side,b-side,b+side,a+side,col,Vector3.UP)
	# Rounded joints avoid visible gaps between OSM segments.
	for i in range(8):
		var t := TAU*i/8.0; var u := TAU*(i+1)/8.0
		triangle(geo,a,a+Vector3(cos(t),0,sin(t))*width,a+Vector3(cos(u),0,sin(u))*width,col,Vector3.UP)
		triangle(geo,b,b+Vector3(cos(t),0,sin(t))*width,b+Vector3(cos(u),0,sin(u))*width,col,Vector3.UP)
func markings(r:Array) -> void:
	var a := point(r[0],0.057); var b := point(r[1],0.057); var d := b-a
	if d.length()<13:return
	var axis := d.normalized(); var side := Vector3(-axis.z,0,axis.x)*0.055
	for t in range(5,int(d.length())-4,9):
		var s := a+axis*t; var e := s+axis*2.7
		quad(geo,s-side,e-side,e+side,s+side,Color("bdbbad"),Vector3.UP)
func building(b:Dictionary) -> void:
	var p: Array=b.p; var h:=clampf(float(b.h),3.0,28.0); var col:=Color(str(b.c))
	var poly := PackedVector2Array()
	for q in p:poly.append(Vector2(q[0],q[1]))
	var ids:=Geometry2D.triangulate_polygon(poly)
	if ids.is_empty():return
	building_polygons+=1
	polygon(solid,p,h,Color("97735e") if b.roof else Color("a39b8d"))
	var cw:=Geometry2D.is_polygon_clockwise(poly)
	for i in range(p.size()):
		var a:=point(p[i]);var end:=point(p[(i+1)%p.size()]);var d:=end-a
		if d.length()<0.10:continue
		var axis:=d.normalized();var normal:=Vector3(-axis.z,0,axis.x)*(-1 if cw else 1)
		var shade:=col.darkened(rng.randf_range(0.0,0.07))
		quad(solid,a,end,end+Vector3.UP*h,a+Vector3.UP*h,shade,normal)
		# Architectural cornice, stone plinth and shuttered windows on each usable facade.
		var offset:=normal*0.025
		quad(windows,a+offset,end+offset,end+offset+Vector3.UP*0.45,a+offset+Vector3.UP*0.45,shade.darkened(0.22),normal)
		quad(windows,a+offset+Vector3.UP*(h-0.25),end+offset+Vector3.UP*(h-0.25),end+offset+Vector3.UP*h,a+offset+Vector3.UP*h,shade.lightened(0.12),normal)
		if d.length()<2.4:continue
		for floor_i in range(maxi(1,int(h/3.0))):
			var y:=1.0+floor_i*2.9
			if y+1.4>h-0.3:continue
			for k in range(1,maxi(2,int(d.length()/2.8)+1)):
				var u:=d.length()*k/float(maxi(2,int(d.length()/2.8)+1))
				var c:=a+axis*u+Vector3.UP*y+normal*0.035
				var half:=axis*0.53
				quad(windows,c-half,c+half,c+half+Vector3.UP*1.45,c-half+Vector3.UP*1.45,Color("74695b"),normal)
				var glass:=c+normal*0.025+Vector3.UP*0.12; var inner:=axis*0.39
				quad(windows,glass-inner,glass+inner,glass+inner+Vector3.UP*1.15,glass-inner+Vector3.UP*1.15,Color("35494c"),normal)
func finish(st:SurfaceTool,collision:bool) -> void:
	var mesh:=st.commit();var mi:=MeshInstance3D.new();mi.mesh=mesh
	var mat:=StandardMaterial3D.new();mat.vertex_color_use_as_albedo=true;mat.cull_mode=BaseMaterial3D.CULL_DISABLED;mat.roughness=0.88;mi.material_override=mat;add_child(mi)
	if collision:
		var body:=StaticBody3D.new();add_child(body)
		var shape:=mesh.create_trimesh_shape();shape.backface_collision=true;attach_shape(body,shape,Vector3.ZERO)
func attach_shape(parent:Node3D,shape:Shape3D,pos:Vector3)->CollisionShape3D:
	var cs:=CollisionShape3D.new();cs.shape=shape;parent.add_child(cs);cs.position=pos;return cs
func material(col:Color)->StandardMaterial3D:
	var m:=StandardMaterial3D.new();m.albedo_color=col;m.roughness=0.72;return m
func box(parent:Node3D,size:Vector3,pos:Vector3,col:Color)->MeshInstance3D:
	var node:=MeshInstance3D.new();var mesh:=BoxMesh.new();mesh.size=size;node.mesh=mesh;node.material_override=material(col);parent.add_child(node);node.position=pos;return node
func cylinder(parent:Node3D,top:float,bottom:float,height:float,pos:Vector3,col:Color,segments:int=12)->MeshInstance3D:
	var node:=MeshInstance3D.new();var mesh:=CylinderMesh.new();mesh.top_radius=top;mesh.bottom_radius=bottom;mesh.height=height;mesh.radial_segments=segments;node.mesh=mesh;node.material_override=material(col);parent.add_child(node);node.position=pos;return node

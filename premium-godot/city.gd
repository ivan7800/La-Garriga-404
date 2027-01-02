extends Node3D
## Native geometry from the existing OSM snapshot. All architecture details are original approximations.
var data: Dictionary
var lamps:Array[OmniLight3D]=[]
var surfaces:=ShaderMaterial.new()
var geo := SurfaceTool.new()
var ground_sectors=preload("res://geometry_sectors.gd").new()
var ground_meshes:Array[MeshInstance3D]=[]
# The benchmark flag reproduces the previous monolithic ground surface.
var partition_ground:=not "--benchmark-unbatched" in OS.get_cmdline_user_args()
var solid := SurfaceTool.new()
var windows := SurfaceTool.new()
var bounds: Array
var building_polygons := 0
var pitched_roofs:=0
const ROOF_PROFILE=preload("res://roof_profile.gd")
var rng := RandomNumberGenerator.new()

var avenue=preload("res://rambla.gd").new()
var chunks:Array[Dictionary]=[]
const CACHE:="res://sectors/"
var baking:=false
var light_mesh:=false
var shop_frames:=[]
var cached:=false
var last_detail:=Vector3.INF
var last_quality:=-1

# Keep only the most recently detached light meshes. A U-turn through the
# 40 m hysteresis band should not repeatedly decompress the same arrays.
const RETURN_LIMIT:=6
var returns:Dictionary={}

func detach_detail(cell:Dictionary)->void:
	if cached and cell.lite:
		if returns.size()>=RETURN_LIMIT:returns.erase(returns.keys()[0])
		returns[cell.id]=cell.node.mesh
	cell.node.queue_free()
	cell.node=null

func facade(cell:Dictionary,lite:bool)->ArrayMesh:
	if not cached:return cell.mesh
	if lite and returns.has(cell.id):
		var recent:ArrayMesh=returns[cell.id]
		returns.erase(cell.id)
		return recent
	var path:String=CACHE+cell.id+("_lite.bin" if lite and cell.variant else ".bin")
	var file:=FileAccess.open_compressed(path,FileAccess.READ,FileAccess.COMPRESSION_ZSTD)
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,file.get_var())
	return mesh

var pending_detail:Array[Dictionary]=[]
var pending_lite:=false
var pending_radius:=0.0

func advance_detail(budget:=1)->void:
	# A bounded number of decompressions per frame; nearest cells first.
	for i in mini(budget,pending_detail.size()):
		var cell:Dictionary=pending_detail.pop_front()
		if cell.node!=null:continue
		var mi:=MeshInstance3D.new()
		mi.mesh=facade(cell,pending_lite)
		cell.lite=pending_lite
		mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.material_override=surfaces
		mi.visibility_range_end=pending_radius+40
		add_child(mi)
		cell.node=mi

# Share the nearest-first queue with startup. Collision shells stay resident.
func refresh_movement(pos:Vector3,quality:int)->void:
	refresh_detail(pos,quality,0)

func refresh_detail(pos:Vector3,quality:int,budget:=-1)->void:
	if quality==last_quality and pos.distance_squared_to(last_detail)<9.0:
		advance_detail(pending_detail.size() if budget<0 else budget)
		return
	last_detail=pos
	last_quality=quality
	pending_lite=quality==0
	pending_radius=[110,166,330,450][quality]
	pending_detail.clear()
	for cell in chunks:
		var distance:=pos.distance_to(cell.centre)
		if cell.node!=null and cell.lite!=pending_lite:
			detach_detail(cell)
		if distance<pending_radius and cell.node==null:
			pending_detail.append(cell)
		elif cell.node!=null and distance<=pending_radius+40:
			cell.node.visibility_range_end=pending_radius+40
		elif distance>pending_radius+40 and cell.node!=null:
			detach_detail(cell)
	pending_detail.sort_custom(func(a,b):return pos.distance_squared_to(a.centre)<pos.distance_squared_to(b.centre))
	advance_detail(pending_detail.size() if budget<0 else budget)

# Derived measurements only replace generic shells, never coordinates or IDs.
var measured_buildings:=0
var height_signature:=""
func apply_measured_heights()->void:
	var path:="res://data/building-heights.json"
	if not FileAccess.file_exists(path):return
	var survey=JSON.parse_string(FileAccess.get_file_as_string(path))
	if survey is not Dictionary or survey.get("version")!=1 or survey.get("canonical_offset")!=data.origin:return
	if survey.get("source_hashes",{}).get("city")!=FileAccess.get_sha256("res://data/city.json"):return
	var values=survey.get("heights")
	if values is not Dictionary or values.size()!=survey.get("count") or survey.get("total_buildings")!=data.buildings.size():return
	for b in data.buildings:
		if b.name!="" or HERITAGE.has(str(b.id)) or CIVIC.has(str(b.id)) or b.h!=6.2 or b.style not in ["urban","industrial"]:continue
		var m=values.get(str(b.id))
		if m is not Dictionary:continue
		var h=float(m.get("height",0))
		if not is_finite(h) or h<3.0 or h>25.0 or m.get("samples",0)<6 or m.get("coverage",0)<0.6:continue
		b.h=h
		measured_buildings+=1
	if measured_buildings>0:height_signature=FileAccess.get_sha256(path)

func build(initial_quality:=1, progressive:=false) -> void:
	data = JSON.parse_string(FileAccess.get_file_as_string("res://data/city.json"))
	apply_measured_heights()
	bounds = data.bounds
	clear_lanes()
	avenue.begin(self)
	ridge()
	rng.seed = 404
	surfaces.shader=preload("res://district.gdshader")
	surfaces.set_shader_parameter("atlas",preload("res://art/materials.png"))
	surfaces.set_shader_parameter("bricks",preload("res://art/brick.png"))
	surfaces.set_shader_parameter("aggregate",preload("res://art/gravel.png"))
	surfaces.set_shader_parameter("lawn",preload("res://art/grass.png"))
	surfaces.set_shader_parameter("orthophoto",preload("res://art/garriga-ortho-2025.jpg"))
	surfaces.set_shader_parameter("roof_atlas",preload("res://art/nature_materials.jpg"))
	geo.begin(Mesh.PRIMITIVE_TRIANGLES)
	solid.begin(Mesh.PRIMITIVE_TRIANGLES)
	windows.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Flat terrain is deliberate in this first playable district.
	quad(geo, Vector3(-920,0,-690),Vector3(-920,0,900),Vector3(400,0,900),Vector3(400,0,-690),Color(Color("a5a18a"),0.1),Vector3.UP)
	for a in data.areas:
		if a.kind=="garden":courtyard(a.p)
		polygon(geo,a.p,0.008,Color(Color("718466"),0.1) if a.kind in ["park","grass","garden"] else Color("bcb09a"))
	for patch in data.water:
		# The generated Congost strips follow the existing OSM centreline.
		# Their two longitudinal edges receive a narrow mineral/reed bank;
		# keep the original water and physical layout untouched.
		if patch.size()==4:
			for i in [0,2]:
				var a:=point(patch[i],0.011)
				var b:=point(patch[i+1],0.011)
				var across:=(a-point(patch[(i+3)%4],0.011)).normalized()
				quad(geo,a,b,b+across*1.65,a+across*1.65,Color("a7a48a"),Vector3.UP)
		polygon(geo,patch,0.013,Color("477e7c"))
	for rail in data.rails:
		for line in rail_lines(rail):
			var a:Vector3=line[0]+Vector3.UP*0.038
			var b:Vector3=line[1]+Vector3.UP*0.038
			var side:=Vector3(-b.z+a.z,0,b.x-a.x).normalized()*0.074
			quad(geo,a-side,b-side,b+side,a+side,Color("6d5951"),Vector3.UP)
	for r in data.paths:
		road(r,0.015,Color("b8aa96"),0.0)
	# OSM way 794902638, existing map snapshot, pedestrian paving. This
	# surface is cosmetic only and sits under the existing roadway.
	polygon(geo,CHURCH_PLAZA,0.019,Color("b5ab94"))
	data.places.append({"name":"Plaça de l'Església","p":[-165.0,-218.0]})
	for r in data.roads:
		road(r,0.025,Color("c7bca9"),2.0)
	for r in data.roads:
		road(r,0.045,Color("4b5155"),0.0)
		if float(r[2]) >= 6.0 and str(r[4]) not in ["service","track"]:
			markings(r)
	if partition_ground:ground_meshes=ground_sectors.attach(self,surfaces)
	else:finish(geo,false)
	# Keep physical shells loaded. Attach detailed facades only in neighbouring cells.
	var cells:={}
	for b in data.buildings:
		var key:=Vector2i(floori(b.p[0][0]/120.0),floori(b.p[0][1]/120.0))
		if not cells.has(key):cells[key]=[]
		cells[key].append(b)
	var meta:=CACHE+"index.bin"
	cached=not baking and FileAccess.file_exists(meta)
	var index:={}
	if cached:
		index=FileAccess.open(meta,FileAccess.READ).get_var()
		# Never mix cached old-height window meshes with new measured shells.
		cached=index is Dictionary and index.get("height_signature","")==height_signature
		if cached:
			ornaments=index.ornaments
			bays=index.bays
	for key in cells:
		var id:="%d_%d"%[key.x,key.y]
		solid=SurfaceTool.new()
		windows=SurfaceTool.new()
		solid.begin(Mesh.PRIMITIVE_TRIANGLES)
		windows.begin(Mesh.PRIMITIVE_TRIANGLES)
		for b in cells[key]:building(b)
		finish(solid,true)
		var detail:ArrayMesh
		if not cached:
			windows.index()
			detail=windows.commit()
			if not detail or not detail.get_surface_count():continue
		elif not index.cells.has(id):continue
		chunks.append({"centre":Vector3((key.x+0.5)*120,0,(key.y+0.5)*120),"mesh":detail,"node":null,"id":id,"lite":false,"variant":cached and index.cells[id]})
	if cached:
		# Rebuild only interactive signs and lit shop panes. The frames are already baked.
		windows=SurfaceTool.new()
		windows.begin(Mesh.PRIMITIVE_TRIANGLES)
		for frame in index.shops:storefront(frame[0],frame[1],frame[2])
	if not baking:refresh_detail(Vector3.ZERO,initial_quality,2 if progressive else -1)
	var floor_body := StaticBody3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(1320,1,1590)
	attach_shape(floor_body,floor_shape,Vector3(-260,-0.5,105))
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
	avenue.finish()
	for site in data.places:
		var label:=Label3D.new()
		label.text=site.name
		label.position=point(site.p,5.5)
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.visibility_range_end=100
		label.pixel_size=0.016
		label.outline_size=8
		label.outline_modulate=Color("142026")
		add_child(label)
	bridge_edges()
	river_gardens()
	station_platform()
	silenci_furniture()
	if not baking:civic_arcade()

var station_assembly:Node3D
func station_platform()->void:
	var platform:=Node3D.new()
	station_assembly=platform
	platform.name="heritage_station"
	add_child(platform)
	platform.position=Vector3(79,0,-141)
	for z in range(-175,-105,10):
		var x:=(z+141)*0.058
		var local_z:=float(z+141)
		for side in [-1,1]:
			box(platform,Vector3(0.10,0.17,10),Vector3(x+side*2.12,3.57,local_z),Color("ebcc90"))
			box(platform,Vector3(2.46,0.12,0.1),Vector3(x+side*1.05,3.14,local_z),Color("244e49")).rotation.z=side*0.43
			for j in 9:box(platform,Vector3(0.06,0.035,0.36),Vector3(x+side*1.39,0.215,local_z+j-4),Color("efdbad"))
		box(platform,Vector3(4,0.2,10),Vector3(x,0.1,local_z),Color("cab998"))
		box(platform,Vector3(4.4,0.24,10),Vector3(x,3.8,local_z),Color("34746e"))
		cylinder(platform,0.09,0.12,3.8,Vector3(x,1.9,local_z),Color("304249"))
		box(platform,Vector3(0.13,0.025,10),Vector3(x-1.72,0.21,local_z),Color("d8c575"))
		if z in [-165,-135,-115]:
			street_bench(platform,Vector3(x+1.05,0.2,local_z))
	bake_parts(platform,200)
	var sign_panel:=Label3D.new()
	sign_panel.text="LA GARRIGA"
	sign_panel.pixel_size=0.012
	sign_panel.font_size=64
	sign_panel.outline_size=8
	sign_panel.outline_modulate=Color("213a39")
	sign_panel.modulate=Color("fff0d7")
	sign_panel.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
	sign_panel.visibility_range_end=65
	sign_panel.position=Vector3(0,3.1,-1)
	platform.add_child(sign_panel)

func street_bench(parent:Node3D,p:Vector3)->void:
	for i in 4:
		box(parent,Vector3(1.7,0.07,0.10),p+Vector3(0,0.46,i*0.12-0.18),Color("986747"))
	for i in 3:
		box(parent,Vector3(1.7,0.11,0.065),p+Vector3(0,0.61+i*0.13,0.26),Color("a37451"))
	for side in [-1,1]:
		box(parent,Vector3(0.08,0.46,0.34),p+Vector3(side*0.65,0.22,0),Color("33413e"))
		box(parent,Vector3(0.08,0.55,0.07),p+Vector3(side*0.65,0.65,0.26),Color("33413e"))

func silenci_furniture()->void:
	# Two original benches inside the existing OSM park polygon, clear
	# of the mission marker and surrounding streets. Cosmetic only.
	var furniture:=Node3D.new()
	furniture.name="heritage_silenci"
	add_child(furniture)
	furniture.position=Vector3(-24,0,-72)
	for offset in [-9,9]:
		street_bench(furniture,Vector3(offset,0.018,0))
	bake_parts(furniture,95)

func point(p: Array,y:float=0.0) -> Vector3:
	return Vector3(p[0],y,p[1])
func triangle(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,col:Color,n:Vector3) -> void:
	# Godot takes clockwise triangles as front faces.
	var flip:bool=(b-a).cross(c-a).dot(n)>0
	if st==geo and partition_ground:
		ground_sectors.triangle(a,c if flip else b,b if flip else c,col,n)
		return
	for v in ([a,c,b] if flip else [a,b,c]):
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
# Shared original plan: the relief renderer drapes the same paint and rails.
static func marking_lines(r:Array)->Array[Array]:
	var lines:Array[Array]=[]
	if float(r[2])<6.0 or str(r[4]) in ["service","track"]:return lines
	var a:=Vector3(r[0][0],0,r[0][1])
	var b:=Vector3(r[1][0],0,r[1][1])
	var d:=b-a
	if d.length()<13:return lines
	var axis:=d.normalized()
	for t in range(5,int(d.length())-4,9):
		var start:=a+axis*t
		lines.append([start,start+axis*2.7])
	return lines

static func rail_lines(r:Array)->Array[Array]:
	var a:=Vector3(r[0][0],0,r[0][1])
	var b:=Vector3(r[1][0],0,r[1][1])
	if a.distance_squared_to(b)<0.0001:return []
	var side:=a.direction_to(b).cross(Vector3.UP)*0.74
	return [[a-side,b-side],[a+side,b+side]]

func markings(r:Array) -> void:
	for line in marking_lines(r):
		var a:Vector3=line[0]+Vector3.UP*0.057
		var b:Vector3=line[1]+Vector3.UP*0.057
		var side:=Vector3(-b.z+a.z,0,b.x-a.x).normalized()*0.055
		quad(geo,a-side,b-side,b+side,a+side,Color("bdbbad"),Vector3.UP)
# x,z footprints use Godot 2D winding. Offset panels away from the interior.
func exterior(axis:Vector3,cw:bool)->Vector3:
	return Vector3(-axis.z,0,axis.x)*(1.0 if cw else -1.0)

func building(b:Dictionary) -> void:
	var p: Array=b.p; var h:=clampf(float(b.h),3.0,28.0); var col:=Color(str(b.c))
	var designated:Dictionary=HERITAGE.get(str(b.id),{})
	if not designated.is_empty():col=Color(designated.wall)
	elif str(b.name)=="":
		var lime:=Color(["ba8667","d6b879","a1b7a5","cda9a0","d9d2bc"][absi(int(b.id))%5])
		col=col.lerp(lime,0.27)
	var poly := PackedVector2Array()
	for q in p:poly.append(Vector2(q[0],q[1]))
	var ids:=Geometry2D.triangulate_polygon(poly)
	if ids.is_empty():return
	building_polygons+=1
	landmark(b)
	var roof_faces:Array=ROOF_PROFILE.plan(b) if designated.is_empty() and not CIVIC.has(str(b.id)) else []
	if roof_faces.is_empty():
		polygon(solid,p,h,Color(Color("97735e"),0.65) if b.roof else Color("a39b8d"))
	else:
		pitched_roofs+=1
		for face in roof_faces:
			var a:Vector3=face[0]+Vector3.UP*h
			var q:Vector3=face[1]+Vector3.UP*h
			var c:Vector3=face[2]+Vector3.UP*h
			var n:Vector3=(q-a).cross(c-a).normalized()
			if n.y<0:n=-n
			triangle(solid,a,q,c,Color(Color("97735e"),0.65),n)
	var cw:=Geometry2D.is_polygon_clockwise(poly)
	if CIVIC.has(str(b.id)) and not baking:civic_front(b,cw)
	for i in range(p.size()):
		var a:=point(p[i]);var end:=point(p[(i+1)%p.size()]);var d:=end-a
		if d.length()<0.10:continue
		var axis:=d.normalized();var normal:=exterior(axis,cw)
		var shade:=col.darkened(rng.randf_range(0.04,0.13))
		quad(solid,a,end,end+Vector3.UP*h,a+Vector3.UP*h,shade,normal)
		if cached:continue
		# Architectural cornice, stone plinth and shuttered windows on each usable facade.
		var offset:=normal*0.025
		if not designated.is_empty():
			var lo:=Vector3.UP*0.48+normal*0.036
			var hi:=Vector3.UP*0.67+normal*0.036
			quad(windows,a+lo,end+lo,end+hi,a+hi,Color(designated.accent),normal)
		quad(windows,a+offset,end+offset,end+offset+Vector3.UP*0.45,a+offset+Vector3.UP*0.45,shade.darkened(0.22),normal)
		quad(windows,a+offset+Vector3.UP*(h-0.25),end+offset+Vector3.UP*(h-0.25),end+offset+Vector3.UP*h,a+offset+Vector3.UP*h,shade.lightened(0.12),normal)
		var close_view:bool=(absf(a.x)<52 and absf(a.z)<165) or avenue.inside(a)
		if close_view:
			if d.length()>3 and b.style!="industrial":
				passeig_eaves(a+d*0.5+Vector3.UP*h,axis,normal,d.length())
			ledge(a+d*0.5+Vector3.UP*(h-0.18),axis,normal,d.length()*0.5,0.32,0.18,Color("c69f73"))
			for f in range(1,int(h/3.0)):
				ledge(a+d*0.5+Vector3.UP*(f*2.9+0.31),axis,normal,d.length()*0.5,0.11,0.075,Color("e9cf9f"))
		if d.length()<2.4:continue
		if b.style=="industrial":
			var gate:=a+d*0.5+normal*0.055
			var span:=axis*minf(2.6,d.length()*0.43)
			for j in 10:
				var base:=gate+Vector3.UP*j*0.28
				quad(windows,base-span,base+span,base+span+Vector3.UP*0.26,base-span+Vector3.UP*0.26,Color("516575"),normal)
			continue
		if b.style=="villa":
			var mid:=a+d*0.5+Vector3.UP*h+normal*0.05
			for j in 16:
				var left:=float(j)/16
				var right:=float(j+1)/16
				var l:=mid+d*(left-0.5)
				var r:=mid+d*(right-0.5)
				quad(windows,l,r,r+Vector3.UP*(0.5+sin(PI*right)*1.3),l+Vector3.UP*(0.5+sin(PI*left)*1.3),Color("f7dfb4") if j%2 else Color("4c9e90"),normal)
		for floor_i in range(maxi(1,int(h/3.0))):
			var y:=1.0+floor_i*2.9
			if y+1.4>h-0.3:continue
			for k in range(1,maxi(2,int(d.length()/2.8)+1)):
				var u:=d.length()*k/float(maxi(2,int(d.length()/2.8)+1))
				var c:=a+axis*u+Vector3.UP*y+normal*0.035
				if floor_i==0 and k==1:
					var door:=c-Vector3.UP*y
					if close_view and d.length()>=5.6 and normal.dot(Vector3(avenue.centre(door.z)-door.x,0,0))>0.0 and b.style!="villa":
						storefront(door,axis,normal)
					elif b.style=="villa" or (absf(door.x)<78 and absf(door.z)<155):
						modernisme(door,axis,normal)
					var span:=axis*0.68
					quad(windows,door-span,door+span,door+span+Vector3.UP*2.35,door-span+Vector3.UP*2.35,Color("524031"),normal)
					var pane:=door+Vector3.UP*1.12+normal*0.02
					quad(windows,pane-axis*0.46,pane+axis*0.46,pane+axis*0.46+Vector3.UP*0.96,pane-axis*0.46+Vector3.UP*0.96,Color("26434b"),normal)
					continue
				if close_view and not light_mesh:bay(c,axis,normal,floor_i>0)
				var half:=axis*0.53
				quad(windows,c-half,c+half,c+half+Vector3.UP*1.45,c-half+Vector3.UP*1.45,Color("74695b"),normal)
				var glass:=c+normal*0.025+Vector3.UP*0.12; var inner:=axis*0.39
				quad(windows,glass-inner,glass+inner,glass+inner+Vector3.UP*1.15,glass-inner+Vector3.UP*1.15,Color("35494c"),normal)
				if floor_i==0 or b.style=="villa":
					for side in [-1,1]:
						var slat:Vector3=c+axis*side*0.6+normal*0.045
						var strip:=axis*0.13
						quad(windows,slat-strip,slat+strip,slat+strip+Vector3.UP*1.45,slat-strip+Vector3.UP*1.45,Color("28665f"),normal)
				if not light_mesh and (b.style=="villa" or (absf(c.x)<42 and absf(c.z)<145)) and floor_i>0:
					var centre:=c+normal*0.10+Vector3.UP*1.44
					for voussoir in 8:
						var t:=PI*voussoir/8.0
						var arc_end:=PI*(voussoir+1)/8.0
						var v:=axis*cos(t)+Vector3.UP*sin(t)
						var w:=axis*cos(arc_end)+Vector3.UP*sin(arc_end)
						quad(windows,centre+v*0.51,centre+w*0.51,centre+w*0.66,centre+v*0.66,Color("eac58c") if voussoir%2 else Color("49887a"),normal)
					if close_view and int(floor(c.x+c.z))%3==0:ironwork(c,axis,normal)
					var foot:=c+normal*0.38
					for j in 9:
						var rail:=foot+axis*(j-4)*0.16
						quad(windows,rail,rail+axis*0.04,rail+axis*0.04+Vector3.UP*0.66,rail+Vector3.UP*0.66,Color("233734"),normal)
					for lift in [0.0,0.63]:
						var line:Vector3=foot+Vector3.UP*lift
						quad(windows,line-axis*0.68,line+axis*0.68,line+axis*0.68+Vector3.UP*0.07,line-axis*0.68+Vector3.UP*0.07,Color("265c52"),normal)
func finish(st:SurfaceTool,collision:bool) -> void:
	st.index()
	var mesh:=st.commit()
	if not mesh or mesh.get_surface_count()==0:return
	var mi:=MeshInstance3D.new();mi.mesh=mesh
	if not collision:mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.material_override=surfaces
	add_child(mi)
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

# Illa Raspall: original stylised geometry. Existing OSM footprints are
# unchanged; palette/roof details are derived from public heritage references.
const HERITAGE:={
	"920965566":{"name":"Casa Barbey","wall":"dfb8ad","accent":"b55f73","tile":"995344","tower":4.3,"roof":2.4},
	"920965567":{"name":"Torre Iris","wall":"f4e3b2","accent":"d9a83b","tile":"b17a47","tower":2.8,"roof":1.8},
	"920965563":{"name":"La Bombonera","wall":"dce4c5","accent":"4b946f","tile":"915945","tower":2.4,"roof":1.2},
	"920965564":{"name":"Casa Barraquer","wall":"d3d9d7","accent":"477aa9","tile":"9e6748","tower":3.4,"roof":1.9}
}
var heritage_points:Dictionary={}
# Register only already-authored decorative models, not building shells or
# interactive objects. The relief renderer shares their mesh resources.
var relief_landmarks:Array[Dictionary]=[]
func register_landmark(node:Node3D,b:Dictionary,roof:bool)->void:
	relief_landmarks.append({"node":node,"id":str(b.id),"roof":roof,"p":b.p,"h":float(b.h)})
func modernist_roof(b:Dictionary)->void:
	var id:=str(b.id)
	var spec:Dictionary=HERITAGE[id]
	var centre:=Vector3.ZERO
	var axis:=Vector3.RIGHT
	var longest:=0.0
	for i in b.p.size():
		var a:=point(b.p[i])
		centre+=a
		var edge:=point(b.p[(i+1)%b.p.size()])-a
		if edge.length_squared()>longest:
			longest=edge.length_squared()
			axis=edge.normalized()
	centre/=float(b.p.size())
	var lateral:=Vector3(-axis.z,0,axis.x)
	var extent:=Vector2.ZERO
	for v in b.p:
		var q:=point(v)-centre
		extent.x=maxf(extent.x,absf(q.dot(axis)))
		extent.y=maxf(extent.y,absf(q.dot(lateral)))
	var roof:=Node3D.new()
	roof.name="heritage_"+id
	add_child(roof)
	roof.position=centre+Vector3.UP*maxf(3,b.h)
	roof.rotation.y=atan2(-axis.z,axis.x)
	heritage_points[id]=centre
	# Add missing points of interest using centre of the known footprint.
	if not data.places.any(func(site):return site.name==spec.name):
		data.places.append({"name":spec.name,"p":[centre.x,centre.z]})
	var colour:=Color(spec.tile)
	var stone:=Color(spec.wall)
	var trim:=Color(spec.accent)
	var length:=clampf(extent.x*1.55,5.0,12.0)
	var span:=clampf(extent.y*0.68,1.35,3.8)
	var rise:=float(spec.roof)
	var slope_angle:=atan2(rise,span)
	var slope_width:=sqrt(span*span+rise*rise)
	for side in [-1,1]:
		var slope:=box(roof,Vector3(length,0.17,slope_width),Vector3(0,rise*0.5,side*span*0.5),colour)
		slope.rotation.x=side*slope_angle
		box(roof,Vector3(length,0.18,0.24),Vector3(0,0.05,side*span),trim)
	var tower:=Vector3(-length*0.28,0,0.0) if id!="920965563" else Vector3(length*0.26,0,0)
	var height:=float(spec.tower)
	var width:=minf(span*0.95,2.4)
	box(roof,Vector3(width,height,width),tower+Vector3.UP*height/2,stone)
	box(roof,Vector3(width+0.3,0.22,width+0.3),tower+Vector3.UP*height,trim)
	# Barraquer and Iris: compact four-sided tower; Barbey taller; Bombonera lower.
	var crown:=1.3 if id=="920965563" else 2.0
	cylinder(roof,0.05,width*0.80,crown,tower+Vector3.UP*(height+crown*0.5),colour,4).rotation.y=PI/4
	for side in [-1,1]:
		box(roof,Vector3(width*0.27,0.85,0.08),tower+Vector3(0,height-0.65,side*(width*0.5+0.02)),Color("334f52"))
		box(roof,Vector3(width*0.32,0.11,0.12),tower+Vector3(0,height-1.11,side*(width*0.5+0.03)),trim)
	# The coloured course represents glazed ceramic rather than photographic detail.
	for side in [-1,1]:
		for i in range(-3,4):
			box(roof,Vector3(length/8.0,0.1,0.035),Vector3(i*length/8.0,0.22,side*span),trim if i%2 else stone)
	bake_parts(roof,180)
	register_landmark(roof,b,true)

# Polygon from data/OSM-LaGarriga-2026-12-18.zip, way 794902638,
# projected with the same origin as prepare_map.py (ODbL).
const CHURCH_PLAZA:=[[-191.41,-233.32],[-191.0,-227.13],[-189.02,-197.22],[-188.83,-194.27],[-184.74,-194.26],[-151.64,-196.25],[-136.68,-196.85],[-134.98,-196.94],[-133.59,-196.97],[-132.18,-199.0],[-136.56,-201.38],[-136.94,-202.54],[-137.08,-204.07],[-137.16,-204.99],[-137.14,-205.91],[-137.04,-208.98],[-143.03,-209.83],[-141.5,-230.6],[-137.02,-233.76],[-136.12,-236.31],[-135.84,-237.11],[-140.02,-237.39],[-140.36,-239.68],[-140.97,-243.76],[-146.33,-243.61],[-152.65,-242.41],[-159.71,-234.78],[-165.66,-234.63],[-172.71,-234.46],[-179.44,-234.25],[-184.8,-234.18],[-187.9,-234.07]]

# Original approximation to the church's documented Baroque west portal.
# No collision changes; facade is batched, with shallow decorative depth.
func church_portal(b:Dictionary)->void:
	var west:=Vector3.ZERO
	var edge_axis:=Vector3.FORWARD
	var score:=INF
	for i in b.p.size():
		var a:=point(b.p[i])
		var end:=point(b.p[(i+1)%b.p.size()])
		var edge:=end-a
		if edge.length()<8 or absf(edge.z)<absf(edge.x):continue
		var mid:Vector3=(a+end)*0.5
		if mid.x<score:
			score=mid.x
			west=mid
			edge_axis=edge.normalized()
	if score==INF:return
	var normal:=Vector3(-absf(edge_axis.z),0,edge_axis.x*signf(edge_axis.z))
	var front:=Node3D.new()
	front.name="heritage_sant_esteve"
	add_child(front)
	front.position=west+normal*0.08
	front.rotation.y=atan2(normal.x,normal.z)
	var stone:=Color("c9c4b8")
	var mould:=Color("e2d9c8")
	var timber:=Color("4b3b34")
	box(front,Vector3(2.6,3.8,0.07),Vector3(0,1.9,0.06),timber)
	for side in [-1,1]:
		box(front,Vector3(0.52,4.35,0.24),Vector3(side*1.65,2.18,0.12),stone)
		box(front,Vector3(0.78,0.22,0.34),Vector3(side*1.65,4.35,0.15),mould)
		box(front,Vector3(0.7,0.2,0.35),Vector3(side*1.65,0.18,0.15),mould)
		box(front,Vector3(0.46,0.85,0.17),Vector3(side*0.68,5.02,0.12),stone)
	box(front,Vector3(4.2,0.28,0.3),Vector3(0,4.55,0.12),mould)
	box(front,Vector3(1.0,1.0,0.09),Vector3(0,5.12,0.06),Color("766f61"))
	for i in range(-4,5):
		var angle:=float(i)*PI/9.0
		box(front,Vector3(0.33,0.22,0.16),Vector3(sin(angle)*1.48,3.38+cos(angle)*0.7,0.12),mould).rotation.z=-angle
	for side in [-1,1]:
		box(front,Vector3(2.6,0.19,0.20),Vector3(side*1.12,5.76,0.12),mould).rotation.z=-side*0.26
	bake_parts(front,175)
	register_landmark(front,b,false)

var landmarks:=0
func landmark(b:Dictionary)->void:
	var name_tag:=str(b.name)
	if HERITAGE.has(str(b.id)):
		modernist_roof(b)
		return
	if name_tag not in ["Església de Sant Esteve","Església de la Doma","Ajuntament de la Garriga","la Garriga","Biblioteca Núria Albó"]:return
	var centre:=Vector3.ZERO
	for v in b.p:centre+=point(v)
	centre/=float(b.p.size())
	var roof:=Node3D.new()
	add_child(roof)
	roof.position=centre+Vector3.UP*maxf(3,b.h)
	landmarks+=1
	var stone:=Color("d4ae83")
	var trim:=Color("fae3b2")
	var dark:=Color("343639")
	if name_tag.begins_with("Església"):
		if name_tag=="Església de Sant Esteve":church_portal(b)
		var h:=12.5 if name_tag.ends_with("Esteve") else 6.5
		box(roof,Vector3(4.4,h,4.4),Vector3.UP*h/2,stone)
		for y in [0.2,h-4,h]:box(roof,Vector3(4.9,0.28,4.9),Vector3.UP*y,trim)
		for i in 4:
			var face:=Node3D.new()
			roof.add_child(face)
			face.rotation.y=i*PI/2
			box(face,Vector3(1.42,2.18,0.1),Vector3(0,h-2,2.23),dark)
			cylinder(face,0.23,0.56,0.86,Vector3(0,h-2.25,2.36),Color("ad8245"))
			for side in [-1,1]:
				box(face,Vector3(0.28,h,0.24),Vector3(side*1.93,h/2,2.2),trim)
				box(face,Vector3(0.18,2.22,0.18),Vector3(side*0.81,h-2,2.28),trim)
			for j in 13:
				var a:=PI*j/12
				box(face,Vector3(0.24,0.25,0.23),Vector3(cos(a)*0.81,h-0.91+sin(a)*0.81,2.28),trim).rotation.z=a
			if h>10:
				for j in 12:
					var a:=TAU*j/12
					box(face,Vector3(0.066,0.16,0.04),Vector3(-sin(a)*0.85,h-6+cos(a)*0.85,2.32),dark).rotation.z=a
				cylinder(face,1,1,0.1,Vector3(0,h-6,2.23),trim,24).rotation.x=PI/2
				for k in 2:
					var pivot:=Node3D.new()
					face.add_child(pivot)
					pivot.position=Vector3(0,h-6,2.35+k*0.04)
					var length:=0.72 if k==0 else 0.51
					box(pivot,Vector3(0.068+k*0.025,length,0.03),Vector3.UP*length/2,dark).visibility_range_end=120
					hands.append(pivot)
		cylinder(roof,0.14,3.55,3.6,Vector3.UP*(h+1.94),Color("51665c") if h>10 else Color("b45734"),8 if h>10 else 4)
		box(roof,Vector3(0.12,1.6,0.12),Vector3.UP*(h+4),dark)
		box(roof,Vector3(0.9,0.12,0.12),Vector3.UP*(h+4.25),dark)
	else:
		var tint:=Color("a55139") if name_tag=="la Garriga" else Color("36776d")
		for side in [-1,1]:
			box(roof,Vector3(10,0.22,3.5),Vector3(0,0.61,side*1.5),tint).rotation.x=side*0.34
			if name_tag=="la Garriga":
				for i in range(-4,5,2):
					box(roof,Vector3(0.108,1.86,0.11),Vector3(i,0.72,side*2.85),Color("266357"))
					box(roof,Vector3(0.12,0.13,2.49),Vector3(i,1,side*2.12),trim).rotation.x=side*0.31
				cylinder(roof,0.69,0.69,0.14,Vector3(0,2.09,side*3.13),trim,24).rotation.x=PI/2
				box(roof,Vector3(0.064,0.51,0.22),Vector3(0,2.33,side*3.13),dark)
				box(roof,Vector3(0.39,0.061,0.22),Vector3(0.17,2.09,side*3.13),dark)
			elif name_tag.begins_with("Biblioteca"):
				box(roof,Vector3(8.9,1.65,0.2),Vector3(0,1.86,side*1.6),Color("325566"))
				for j in range(-10,11):
					box(roof,Vector3(0.104,1.83,0.51),Vector3(j*0.43,1.94,side*1.75),Color("c58750")).rotation.y=0.46
				box(roof,Vector3(9.6,0.17,4.55),Vector3(0,2.92,0),trim)
			else:
				for j in range(-4,5):
					cylinder(roof,0.11,0.16,0.94,Vector3(j,1.62,side*3),stone)
				box(roof,Vector3(9.45,0.21,0.42),Vector3(0,2.12,side*3),trim)
			var board:=box(roof,Vector3(9,1.25,0.16),Vector3(0,0.77,side*3.19),dark)
			var signpost:=Label3D.new()
			board.add_child(signpost)
			signpost.position.z=side*0.11
			signpost.rotation.y=PI if side<0 else 0
			signpost.text=name_tag.to_upper()
			signpost.pixel_size=0.019
			signpost.visibility_range_end=120
		if name_tag.begins_with("Ajuntament"):
			cylinder(roof,0.05,0.06,5.5,Vector3.UP*2.75,dark)
			for i in 9:box(roof,Vector3(2.4,0.14,0.04),Vector3(1.2,5.42-i*0.14,0),Color("ffcc49") if i%2==0 else Color("c23b31"))


	for child in roof.get_children():
		if child is MeshInstance3D:
			for tag in child.get_children():tag.reparent(roof)
		elif child.get_child_count()>0:bake_parts(child,410)
	bake_parts(roof,510)
	register_landmark(roof,b,true)

# Keep the simplified footprints out of the playable carriageway.
var setbacks:=0
func clear_lanes()->void:
	var grid:={}
	for r in data.roads:
		var a:=Vector2(r[0][0],r[0][1])
		var b:=Vector2(r[1][0],r[1][1])
		var span:=Rect2(a,b-a).abs().grow(3.0)
		var width:=minf(2.65,float(r[2])*0.47)
		for x in range(floori(span.position.x/16),floori(span.end.x/16)+1):
			for y in range(floori(span.position.y/16),floori(span.end.y/16)+1):
				var key:=Vector2i(x,y)
				if not grid.has(key):grid[key]=[]
				grid[key].append([a,b,width])
	for b in data.buildings:
		for v in b.p:
			var p:=Vector2(v[0],v[1])
			var key:=Vector2i((p/16).floor())
			if not grid.has(key):continue
			for road in grid[key]:
				var q:=Geometry2D.get_closest_point_to_segment(p,road[0],road[1])
				if p.distance_to(q)<road[2] and p.distance_to(q)>0.001:
					p=q+q.direction_to(p)*float(road[2])
					v[0]=p.x
					v[1]=p.y
					setbacks+=1

var ornaments:=0
func modernisme(door:Vector3,x:Vector3,n:Vector3)->void:
	ornaments+=1
	var y:=Vector3.UP
	var apex:=door+y*2.35+n*0.08
	var ivory:=Color("eed49a")
	var teal:=Color("196557")
	var tile:=Color("d77146")
	for i in 12:
		var theta:=i*PI/12
		var u:=x*cos(theta)+y*sin(theta)*0.68
		var v:=x*cos(theta+PI/12)+y*sin(theta+PI/12)*0.68
		triangle(windows,apex,apex+u*0.68,apex+v*0.68,teal if i%2 else Color("60a5a0"),n)
		quad(windows,apex+u*0.68,apex+v*0.68,apex+v*0.88,apex+u*0.88,ivory if i%2 else tile,n)
	for sign_x in [-1,1]:
		var edge:Vector3=door+x*sign_x*0.78+n*0.075
		quad(windows,edge-x*0.1,edge+x*0.1,edge+x*0.1+y*2.35,edge-x*0.1+y*2.35,ivory,n)
		for j in 10:
			var p:=edge+y*(0.14+j*0.226)+n*0.01
			quad(windows,p-y*0.107,p+x*0.092,p+y*0.107,p-x*0.092,teal if j%2 else tile,n)
	var rim:=apex+n*0.8-y*0.19
	quad(windows,apex-x,apex+x,rim+x,rim-x,teal,y)
	quad(windows,rim-x,rim+x,rim+x-y*0.08,rim-x-y*0.08,ivory,n)

# Only for rigid, opaque parts without an independent animation or material.
func bake_parts(parent:Node3D,cutoff:float)->void:
	# Transform each source vertex once. Keep its indices instead of rebuilding a
	# triangle soup and hashing every corner back into an indexed surface.
	var vertices:=PackedVector3Array()
	var normals:=PackedVector3Array()
	var colors:=PackedColorArray()
	var indices:=PackedInt32Array()
	for part in parent.get_children():
		if not part is MeshInstance3D:continue
		var tint:Color=part.material_override.albedo_color
		var src:Array=part.mesh.surface_get_arrays(0)
		var transform_part:Transform3D=part.transform
		var normal_matrix:=transform_part.basis.inverse().transposed()
		var offset:=vertices.size()
		vertices.append_array(transform_part*PackedVector3Array(src[Mesh.ARRAY_VERTEX]))
		for v in src[Mesh.ARRAY_NORMAL]:
			normals.append((normal_matrix*v).normalized())
			colors.append(tint)
		for idx in src[Mesh.ARRAY_INDEX]:indices.append(offset+idx)
		part.free()
	if indices.is_empty():return
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_COLOR]=colors
	arrays[Mesh.ARRAY_INDEX]=indices
	var result:=MeshInstance3D.new()
	var paint:=StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo=true
	paint.vertex_color_is_srgb=true
	var merged:=ArrayMesh.new()
	merged.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	result.mesh=merged
	result.material_override=paint
	result.visibility_range_end=cutoff
	parent.add_child(result)

func oval(parent:Node3D,p:Vector3,r:Vector3,tint:Color)->MeshInstance3D:
	var mesh:=SphereMesh.new()
	mesh.radial_segments=18
	mesh.rings=11
	var m:=MeshInstance3D.new()
	m.mesh=mesh
	parent.add_child(m)
	m.position=p
	m.scale=Vector3(2*r.x,r.y,2*r.z)
	m.material_override=material(tint)
	return m

# Model deep returns, a balcony with corbels and a projecting band without adding nodes.
var bays:=0
func ledge(p:Vector3,x:Vector3,n:Vector3,half:float,depth:float,rise:float,tint:Color)->void:
	var a:=p-x*half
	var b:=p+x*half
	var c:=b+n*depth
	var d:=a+n*depth
	var h:=Vector3.UP*rise
	quad(windows,a+h,b+h,c+h,d+h,tint.lightened(0.13),Vector3.UP)
	quad(windows,d,c,c+h,d+h,tint,n)
	quad(windows,a,d,d+h,a+h,tint.darkened(0.07),-x)
	quad(windows,c,b,b+h,c+h,tint.darkened(0.07),x)
	quad(windows,a,b,c,d,tint.darkened(0.34),Vector3.DOWN)

func bay(p:Vector3,x:Vector3,n:Vector3,balcony:bool)->void:
	bays+=1
	var y:=Vector3.UP
	var stone:=Color("d4b989")
	var metal:=Color("293e38")
	var glass:=p+n*0.058+y*0.12
	ledge(p-y*0.078,x,n,0.82 if balcony else 0.63,0.57 if balcony else 0.22,0.115,stone)
	ledge(glass,x,n,0.018,0.042,1.15,metal)
	ledge(glass+y*0.79,x,n,0.395,0.042,0.034,metal)
	for side in [-1,1]:
		var edge:Vector3=p+x*(side*0.477)
		ledge(edge,x,n,0.057,0.112,1.46,stone)
		if balcony:
			var anchor:=edge-y*0.077
			triangle(windows,anchor,anchor+n*0.41,anchor-y*0.31,stone.darkened(0.21),x*side)
			var rail:Vector3=p+x*(side*0.68)
			ledge(rail+y*0.642,x,n,0.025,0.42,0.044,metal)
			for k in range(1,4):
				var r:=rail+n*(k*0.1)
				quad(windows,r,r+n*0.02,r+n*0.02+y*0.66,r+y*0.66,metal,x*side)
	if not balcony:
		ledge(p+y*1.45,x,n,0.68,0.19,0.09,stone)
		for s in [-1,1]:
			for j in 9:
				ledge(p+x*(s*0.637)+y*(0.1+j*0.145)+n*0.047,x,n,0.10,0.038,0.033,Color("3a7d6a"))

# Non-colliding details are merged once into the existing facade cells.
func passeig_eaves(p:Vector3,x:Vector3,n:Vector3,width:float)->void:
	var y:=Vector3.UP
	var brick:=Color("ad5937")
	var ochre:=Color("db9059")
	var count:=ceili(width/0.28)
	for i in count:
		var a:=p+x*(width*i/count-width*0.5)
		var b:=a+x*width/count
		var m:=a.lerp(b,0.5)+y*0.066
		var drop:=n*0.42-y*0.166
		quad(windows,a,m,m+drop,a+drop,brick,y)
		quad(windows,m,b,b+drop,m+drop,ochre,y)
		triangle(windows,a+drop,m+drop,b+drop,brick,n)
		if i%4==0:
			triangle(windows,a-y*0.62,a+drop-y*0.06,a-y*0.1,Color("764733"),x)
	var band:=p-y*0.51+n*0.04
	ledge(band,x,n,width*0.5,0.058,0.13,Color("276961"))
	for i in range(1,count,2):
		var mid:=band+x*(width*i/count-width*0.5)+n*0.09
		quad(windows,mid-x*0.11,mid+y*0.076,mid+x*0.11,mid-y*0.076,Color("ffcc78"),n)

func ironwork(p:Vector3,x:Vector3,n:Vector3)->void:
	var y:=Vector3.UP
	var front:=p+n*0.43+y*0.48
	ledge(front,x,n,0.48,0.16,0.16,Color("ac4b2d"))
	for i in 12:
		var root:=front+x*(i-5.5)*0.073
		var bud:=root+y*(0.19+0.07*sin(i*7))+n*(0.08*cos(4*i))
		triangle(windows,root-x*0.093,bud,root+x*0.091,Color("42612e"),n)
		quad(windows,bud-x*0.053,bud+y*0.06,bud+x*0.053,bud-y*0.054,Color("c73043") if i%3 else Color("fff0af"),n)

func ridge()->void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for layer in 2:
		var edge:Array[Vector3]=[]
		for i in 257:
			var a:=TAU*i/256
			var h:=0.137-0.049*layer+0.045*sin(a*5+layer)+0.021*sin(a*13)+0.009*cos(a*31+layer)+0.004*sin(a*99)
			edge.append(Vector3(cos(a),h,sin(a))*(219-25*layer))
		for i in 256:
			var tint:=Color("889cac") if layer==0 else Color("637f82")
			quad(st,edge[i],edge[i+1],edge[i+1]-Vector3.UP*70,edge[i]-Vector3.UP*70,tint,Vector3.UP)
	var hills:=MeshInstance3D.new()
	hills.mesh=st.commit()
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://ridge.gdshader")
	hills.material_override=mat
	hills.extra_cull_margin=1800
	hills.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(hills)

const SIGNS:=["FORN DEL PASSEIG","FLORS DEL VALLÈS","CAFÈ DEL NORD","LLIBRERIA FONT","CELLER DEL RIU","MERCAT FRESC"]
var decorated:Array[Vector3]=[]
var shops:=0
func storefront(p:Vector3,x:Vector3,n:Vector3)->void:
	var y:=Vector3.UP
	var seed_id:=absi(roundi(p.z*3+p.x*11))
	var ink:=Color(["873d32","225747","2f465b","935330","66384a","305843"][seed_id%6])
	var ivory:=Color("ffe5b6")
	decorated.append(p)
	if baking:shop_frames.append([p,x,n])
	var front:=p+n*0.19
	var canopy:=front+y*2.83
	var edge:=canopy+n*1.05-y*0.34
	for i in 12:
		var a:=x*(i-6)*0.245
		var b:=a+x*0.245
		var fabric:=ink if i%2 else ivory
		quad(windows,canopy+a,canopy+b,edge+b,edge+a,fabric,y)
		quad(windows,edge+a,edge+b,edge+b-y*0.128,edge+a-y*0.128,fabric,n)
		triangle(windows,edge+a-y*0.128,edge+b-y*0.128,edge+(a+b)*0.5-y*0.187,fabric,n)
	ledge(front+y*2.198,x,n,1.43,0.102,0.343,ink)
	var signboard:=Label3D.new()
	add_child(signboard)
	signboard.position=front+y*2.198+n*0.145
	signboard.rotation.y=atan2(n.x,n.z)
	signboard.text=SIGNS[seed_id%6]
	signboard.font_size=50
	signboard.pixel_size=0.0044
	signboard.modulate=ivory
	signboard.outline_size=4
	signboard.visibility_range_end=63
	if avenue.inside(p):
		avenue.shop(front,x,n,signboard)
		shops+=1
		return
	for side in [-1,1]:
		var reveal:Vector3=front+x*side*1.045
		var span:=x*0.31
		quad(windows,reveal-span,reveal+span,reveal+span+y*2.02,reveal-span+y*2.02,ink,n)
		var pane:=reveal+n*0.019+y*0.42
		quad(windows,pane-span*0.88,pane+span*0.88,pane+span*0.88+y*1.48,pane-span*0.88+y*1.48,Color("20394a"),n)
		for j in 3:
			var shelf:=pane+y*(0.1+j*0.468)+n*0.033
			ledge(shelf,x,n,0.286,0.042,0.038,ivory)
			for k in 4:
				var base:=shelf+x*(k-1.5)*0.125
				ledge(base+y*0.145,x,n,0.049,0.031,0.192+0.07*sin(k*7+j),Color(["ce8051","ab4a32","47877b","e7c370"][(j+k)%4]))
	shops+=1

func river_gardens()->void:
	# Two banks per map strip. Keep the existing road crossings clear.
	for strip in data.water:
		if strip.size()!=4:continue
		for i in [0,2]:
			var a:=point(strip[i])
			var b:=point(strip[i+1])
			var out:=(a-point(strip[(i+3)%4])).normalized()
			if a.distance_to(b)<24:continue
			var patch:=Node3D.new()
			add_child(patch)
			patch.position=a.lerp(b,0.5)
			for k in range(6,int(a.distance_to(b)),11):
				var pos:=a+a.direction_to(b)*k+out*1.1
				if absf(pos.z+183)<12 or absf(pos.z-647)<12:continue
				var local:=pos-patch.position
				for j in 3:
					var height:=0.6+0.38*sin(k+j)
					cylinder(patch,0.12,0.63,height,local+Vector3(j*0.25,height/2,j*0.45),Color(["526e49","829054","678166"][j]),5)
			bake_parts(patch,165)

func bridge_edges()->void:
	for r in data.roads:
		if r[0] not in [[-248.27,-580.24],[-442.3,-90.01],[-433.7,-129.2],[-764.33,650.6]]:continue
		var a:=point(r[0])
		var b:=point(r[1])
		if absf(a.x-b.x)<12:continue
		var deck:=Node3D.new()
		add_child(deck)
		deck.position=a.lerp(b,0.5)
		deck.rotation.y=-atan2(b.z-a.z,b.x-a.x)
		var length:=a.distance_to(b)
		for side in [-1,1]:
			var z:float=side*(r[2]*0.5+0.93)
			for y in [0.18,0.94]:
				box(deck,Vector3(length,0.14,0.16),Vector3(0,y,z),Color("675d50"))
			for k in range(0,int(length),2):
				box(deck,Vector3(0.13,0.87,0.13),Vector3(k-length*0.5,0.49,z),Color("455c55"))
		bake_parts(deck,195)

func courtyard(p:Array)->void:
	if p.size()!=4:return
	var centre:=(point(p[0])+point(p[1])+point(p[2])+point(p[3]))*0.25
	var width:=point(p[0]).distance_to(point(p[1]))
	var depth:=point(p[0]).distance_to(point(p[3]))
	if minf(width,depth)<6:return
	var pool:=Node3D.new()
	add_child(pool)
	pool.position=centre
	var edge:=point(p[1])-point(p[0])
	pool.rotation.y=-atan2(edge.z,edge.x)
	box(pool,Vector3(width*0.62,0.07,depth*0.43),Vector3.UP*0.05,Color("e8dac0"))
	box(pool,Vector3(width*0.62-0.42,0.02,depth*0.43-0.42),Vector3.UP*0.10,Color("479d9f"))
	for i in 6:
		cylinder(pool,0.32,0.56,0.94,Vector3((i-2.5)*width*0.13,0.47,-depth*0.36),Color("436544"),6)
	bake_parts(pool,128)

# Original street-front interpretations near the POIs of the local map.
const CIVIC:={"966287500":["ALHAMBRA","8a3340"],"1134078953":["CAN RASPALL","25665c"],"1134103719":["BANYS","36617c"],"87706018":["AJUNTAMENT","714837"]}
var hands:Array[Node3D]=[]
var minute:=-1
func clock_faces(hour:float)->void:
	var stamp:=int(hour*60)
	if stamp==minute:return
	minute=stamp
	for i in hands.size():hands[i].rotation.z=-TAU*minute/(60.0 if i%2==0 else 720.0)

func civic_front(b:Dictionary,cw:bool)->void:
	var spec:Array=CIVIC[str(b.id)]
	var a:=point(b.p[0])
	var edge:=point(b.p[1])-a
	var width:=minf(8.6,edge.length()*0.9)
	var normal:=exterior(edge.normalized(),cw)
	var front:=Node3D.new()
	add_child(front)
	front.position=a+edge*0.5+normal*0.24
	front.rotation.y=atan2(normal.x,normal.z)
	var trim:=Color(spec[1])
	var cream:=Color("ffe2aa")
	var brass:=Color("c29154")
	box(front,Vector3(width,0.78,0.26),Vector3(0,3.55,0.09),trim)
	for sign_side in [-1,1]:
		box(front,Vector3(width,0.075,0.34),Vector3(0,3.55+sign_side*0.37,0.13),brass)
		for j in 3:
			box(front,Vector3(0.14,0.14,0.07),Vector3(sign_side*(width*0.48-j*0.23),3.55,0.26),cream).rotation.z=PI/4
		box(front,Vector3(0.12,2.9,0.27),Vector3(sign_side*1.26,1.48,0.09),trim)
		box(front,Vector3(1.17,2.68,0.12),Vector3(sign_side*0.62,1.4,0.07),Color("223d45"))
		box(front,Vector3(0.055,0.63,0.1),Vector3(sign_side*0.15,1.22,0.17),brass)
	if spec[0]=="ALHAMBRA":
		box(front,Vector3(width,0.18,1.44),Vector3(0,3.04,0.63),trim)
		for i in 19:box(front,Vector3(0.11,0.11,0.11),Vector3(width*(i/19.0-0.47),3.04,1.37),cream)
	else:
		for i in 15:
			box(front,Vector3(width/15,0.06,0.8),Vector3(width*(i-7)/15,3.01,0.43),cream if i%2 else trim).rotation.x=0.29
	bake_parts(front,112)
	var badge:=Label3D.new()
	front.add_child(badge)
	badge.text=spec[0]
	badge.position=Vector3(0,3.55,0.27)
	badge.font_size=44
	badge.pixel_size=0.012
	badge.modulate=cream
	badge.visibility_range_end=80
	register_landmark(front,b,false)

# Removable plaza layer, keeping the original OSM shells and walkable routes.
func civic_arcade()->void:
	var square:=Node3D.new()
	add_child(square)
	square.position=Vector3(-165,0,-218)
	for side in [-1,1]:
		for i in 3:
			var p:=Vector3(-9+i*8,0,side*11)
			street_bench(square,p)
			var planter:=p+Vector3.RIGHT*2.35
			cylinder(square,0.82,0.57,0.61,planter+Vector3.UP*0.31,Color("995b41"))
			cylinder(square,0.86,0.86,0.09,planter+Vector3.UP*0.62,Color("e7bc87"))
			for j in 9:
				var pos:=planter+Vector3(cos(j*2.4),0,sin(j*2.4))*sqrt(j)*0.22
				cylinder(square,0.22,0.24,0.26,pos+Vector3.UP*0.75,Color("42684a"),7)
				cylinder(square,0.075,0.04,0.12,pos+Vector3.UP*0.92,Color("f6df99") if j%2 else Color("b84968"),6)
		for j in 3:
			var p:=Vector3(side*12.7,0,-9+j*9)
			cylinder(square,0.066,0.13,3.54,p+Vector3.UP*1.77,Color("27403b"))
			cylinder(square,0.23,0.32,0.56,p+Vector3.UP*0.28,Color("283d38"))
			cylinder(square,0.49,0.26,0.65,p+Vector3.UP*3.77,Color("ffe6af"),6)
			cylinder(square,0.04,0.55,0.37,p+Vector3.UP*4.29,Color("2d4640"),6)
	for i in 3:
		for j in 24:
			var p:=Vector3(j-11.5,4.13-0.64*sin(PI*j/23),-9+i*9)
			box(square,Vector3(1.05,0.03,0.03),p,Color("483f34")).rotation.z=-0.087*cos(PI*j/23)
			cylinder(square,0.22,0.02,0.46,p-Vector3.UP*0.23,Color(["b63c47","f6c446","317878"][j%3]),3)
	bake_parts(square,140)

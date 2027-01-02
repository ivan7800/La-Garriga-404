extends Control
# A separate 3D world uses ground metres for both OSM geometry and camera rails.
const CELLS:=28.54
const SCALE:=1.0
var faces:=PackedVector3Array()
var physical_sectors=preload("res://terrain_collision_sectors.gd").new()
var live:=false
var collidable:=true
var surface_kind:=0
var pitched_roofs:=0
var pedestrian_strips:=0
var lane_marks:=0
var rail_tracks:=0
const ROOF_PROFILE=preload("res://roof_profile.gd")
const ROUTE:=[0,3,15,1,2,27,11,0]
static var dem:Array
static var real_dem:Dictionary={}
const COARSE_MIN:=Vector2i(-75,-47)
const COARSE_MAX:=Vector2i(55,60)
const DETAIL_MIN:=Vector2i(-31,-23)
const DETAIL_MAX:=Vector2i(13,30)
static var checked:=false
static func valid_grid(rows:Variant,w:int,h:int)->bool:
	if rows is not Array or rows.size()!=h:return false
	for row in rows:
		if row is not Array or row.size()!=w:return false
		for sample in row:
			if (sample is not float and sample is not int) or not is_finite(float(sample)) or sample<=0 or sample>18000:return false
	return true
static func load_real()->bool:
	var path:="res://data/terrain-real.json"
	if not FileAccess.file_exists(path):return false
	var data=JSON.parse_string(FileAccess.get_file_as_string(path))
	if data is not Dictionary or data.get("version")!=1 or not is_equal_approx(float(data.get("cell",0)),CELLS):return false
	if data.get("canonical_offset")!=[95.23,189.0]:return false
	if data.get("coarse_bounds")!=[-75.0,-47.0,55.0,60.0] or data.get("detail_bounds")!=[-31.0,-23.0,13.0,30.0]:return false
	if not valid_grid(data.get("coarse"),131,108) or not valid_grid(data.get("detail"),89,107):return false
	real_dem=data
	return true
static func detailed_cell(x:int,z:int)->bool:
	return not real_dem.is_empty() and x>=DETAIL_MIN.x and x<DETAIL_MAX.x and z>=DETAIL_MIN.y and z<DETAIL_MAX.y
static func uses_real_data()->bool:return not real_dem.is_empty()
static func available()->bool:
	if not checked:
		checked=true
		if load_real():return true
		var file:="res://data/terrain.json"
		if FileAccess.file_exists(file):
			var grid=JSON.parse_string(FileAccess.get_file_as_string(file))
			if grid is Array and grid.size()==120:
				for row in grid:
					if row is not Array or row.size()!=144:return false
				dem=grid
	return not real_dem.is_empty() or not dem.is_empty()

static func grade(pos:Vector3,forward:Vector3)->float:
	if not available():return 0.0
	var a:=pos-forward*15.0
	var b:=pos+forward*15.0
	return clampf((height(b.x,b.z)-height(a.x,a.z))/30.0,-0.18,0.18)

var g:Node3D
var cam:Camera3D
var track:=Curve3D.new()
var distance:=0.0
var speed:=0.0
var auto:=true
var orbit:=false
var angle:=0.0
var buttons:=[]
var stops:=[]
var label:Label
var status:Label
var surface:=SurfaceTool.new()
var sectors=preload("res://geometry_sectors.gd").new()
var sector_mode:=false
var ground_meshes:Array[MeshInstance3D]=[]
var green=preload("res://relief_vegetation.gd").new()
static func sample_triangle(grid:Array,px:float,pz:float)->float:
	# Same a-b-c/a-c-d diagonal as quad(); clamp outer samples safely.
	px=clampf(px,0.0,float(grid[0].size()-1))
	pz=clampf(pz,0.0,float(grid.size()-1))
	var i:=mini(floori(px),grid[0].size()-2)
	var j:=mini(floori(pz),grid.size()-2)
	var dx:=px-i
	var dz:=pz-j
	var a:float=grid[j][i]
	var b:float=grid[j][i+1]
	var c:float=grid[j+1][i+1]
	var d:float=grid[j+1][i]
	return (a*(1-maxf(dx,dz))+c*minf(dx,dz)+absf(dx-dz)*(b if dx>dz else d))*0.1
static func height(x:float,z:float)->float:
	if not real_dem.is_empty():
		var gx:=x/CELLS
		var gz:=z/CELLS
		if detailed_cell(floori(gx),floori(gz)):
			return sample_triangle(real_dem.detail,(gx-DETAIL_MIN.x)*2.0,(gz-DETAIL_MIN.y)*2.0)
		return sample_triangle(real_dem.coarse,gx-COARSE_MIN.x,gz-COARSE_MIN.y)
	var px:=clampf(87.043+x/CELLS,0,142.99)
	var py:=clampf(54.98+z/CELLS,0,118.99)
	var i:=int(px)
	var j:=int(py)
	return lerpf(lerpf(dem[j][i],dem[j][i+1],px-i),lerpf(dem[j+1][i],dem[j+1][i+1],px-i),py-j)*0.1
func point(x:float,z:float,add:=0.0)->Vector3:
	if uses_real_data():return Vector3(x,height(x,z)+add,z)
	# Barycentric height on the same diagonal used by the collision mesh.
	var u:=floorf(x/CELLS)*CELLS
	var v:=floorf(z/CELLS)*CELLS
	var dx:=(x-u)/CELLS
	var dz:=(z-v)/CELLS
	var y:=height(u,v)*(1-maxf(dx,dz))+height(u+CELLS,v+CELLS)*minf(dx,dz)
	y+=absf(dx-dz)*(height(u+CELLS,v) if dx>dz else height(u,v+CELLS))
	return Vector3(x,y+add,z)
func pair(a:Array,add:=0.0)->Vector3:return point(a[0],a[1],add)
func tri(a:Vector3,b:Vector3,c:Vector3,color:Color)->void:
	var tagged:=Color(color.r,color.g,color.b,float(surface_kind)/8.0)
	var n:=(c-a).cross(b-a).normalized()
	if n.y<0:n=-n
	if collidable:
		faces.append(a)
		faces.append(b)
		faces.append(c)
	if sector_mode:
		sectors.triangle(a*SCALE,b*SCALE,c*SCALE,tagged,n)
		return
	surface.set_color(tagged)
	surface.set_normal(n)
	for p in [a,b,c]:surface.add_vertex(p*SCALE)
func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color)->void:
	tri(a,b,c,col)
	tri(a,c,d,col)
# Clip overlays to the exact terrain triangles instead of sampling a coarse
# longitudinal strip (which could intersect slopes and create broken paving).
static func clip_edge(poly:PackedVector2Array,a:Vector2,b:Vector2)->PackedVector2Array:
	var out:=PackedVector2Array()
	if poly.is_empty():return out
	var edge:=b-a
	var last:=poly[-1]
	var last_d:=edge.cross(last-a)
	for p in poly:
		var d:=edge.cross(p-a)
		if (d>=0.0)!=(last_d>=0.0):
			var t:=last_d/(last_d-d)
			out.append(last.lerp(p,t))
		if d>=0.0:out.append(p)
		last=p
		last_d=d
	return out

func draped_strip(a:Vector3,b:Vector3,width:float,lift:float)->PackedVector3Array:
	var result:=PackedVector3Array()
	var p:=Vector2(a.x,a.z)
	var q:=Vector2(b.x,b.z)
	if p.distance_squared_to(q)<0.0001 or width<=0:return result
	var side:=p.direction_to(q).orthogonal()*width*0.5
	var poly:=PackedVector2Array([p-side,q-side,q+side,p+side])
	var low:Vector2=poly[0]
	var high:Vector2=poly[0]
	for v in poly:
		low=low.min(v)
		high=high.max(v)
	for i in range(maxi(COARSE_MIN.x,floori(low.x/CELLS)),mini(COARSE_MAX.x,ceili(high.x/CELLS))):
		for j in range(maxi(COARSE_MIN.y,floori(low.y/CELLS)),mini(COARSE_MAX.y,ceili(high.y/CELLS))):
			var n:=2 if detailed_cell(i,j) else 1
			var step_m:=CELLS/n
			for u in n:
				for v in n:
					var x:=i*CELLS+u*step_m
					var z:=j*CELLS+v*step_m
					var aa:=Vector2(x,z)
					var bb:=Vector2(x+step_m,z)
					var cc:=Vector2(x+step_m,z+step_m)
					var dd:=Vector2(x,z+step_m)
					for face in [[aa,bb,cc],[aa,cc,dd]]:
						var clipped:=clip_edge(poly,face[0],face[1])
						clipped=clip_edge(clipped,face[1],face[2])
						clipped=clip_edge(clipped,face[2],face[0])
						if clipped.size()<3:continue
						for k in range(1,clipped.size()-1):
							var m:=clipped[0]
							var e:=clipped[k]
							var f:=clipped[k+1]
							if absf((e-m).cross(f-m))<0.0001:continue
							result.append(point(m.x,m.y,lift))
							result.append(point(e.x,e.y,lift))
							result.append(point(f.x,f.y,lift))
	return result

var draped_triangles:=0
func strip(a:Vector3,b:Vector3,width:float,col:Color,lift:float)->void:
	var verts:=draped_strip(a,b,width,lift*0.14)
	for k in range(0,verts.size(),3):
		tri(verts[k],verts[k+1],verts[k+2],col)
		draped_triangles+=1
func geometry(data:Dictionary)->ArrayMesh:
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface_kind=1
	for i in range(-75,55):
		for j in range(-47,60):
			var subdivisions:=2 if detailed_cell(i,j) else 1
			var step_m:=CELLS/subdivisions
			for u in subdivisions:
				for v in subdivisions:
					var x:=i*CELLS+u*step_m
					var z:=j*CELLS+v*step_m
					var a:=point(x,z)
					var b:=point(x+step_m,z)
					var c:=point(x+step_m,z+step_m)
					var d:=point(x,z+step_m)
					var green:=Color("8baf75").lerp(Color("38645d"),smoothstep(220,390,a.y))
					quad(a,b,c,d,green)
	collidable=false
	surface_kind=3
	for river in data.water:
		if river.size()==4:
			strip(pair(river[0]).lerp(pair(river[3]),0.5),pair(river[1]).lerp(pair(river[2]),0.5),15,Color("3babc6"),0.6)
	# Reuse OSM paths and road centre lines. Pavement widths are illustrative,
	# not surveyed; no new barriers or road graph edges are introduced.
	surface_kind=8
	for path in data.paths:
		strip(pair(path[0]),pair(path[1]),clampf(float(path[2]),1.2,3.8),Color("b8aa96"),0.27)
		pedestrian_strips+=1
	for road in data.roads:
		if road[4] in ["residential","tertiary","living_street"] and float(road[2])>=5.0:
			strip(pair(road[0]),pair(road[1]),float(road[2])+1.8,Color("b7ae9d"),0.57)
			pedestrian_strips+=1
	surface_kind=2
	for road in data.roads:strip(pair(road[0]),pair(road[1]),maxf(3,road[2]),Color("51565a"),0.76)
	surface_kind=4
	for rail in data.rails:strip(pair(rail[0]),pair(rail[1]),4,Color("302e35"),0.9)
	# Reuse the flat world's exact dash pattern and double-rail plan. No
	# paint is added to paths or short alleys, and no new physical faces.
	surface_kind=0
	for road in data.roads:
		for line in g.city.marking_lines(road):
			strip(line[0],line[1],0.11,Color("bdbbad"),0.98)
			lane_marks+=1
	for rail in data.rails:
		for line in g.city.rail_lines(rail):
			strip(line[0],line[1],0.148,Color("8c817b"),1.08)
			rail_tracks+=1
	collidable=true
	for house in data.buildings:
		var zone:=district(pair(house.p[0]))
		if not buildings_by_cell.has(zone):buildings_by_cell[zone]=[]
		buildings_by_cell[zone].append(house)
		var outline:=PackedVector2Array()
		var roof:=-INF
		for p in house.p:
			outline.append(Vector2(p[0],p[1]))
			roof=maxf(roof,height(p[0],p[1])+house.h)
		var ids:=Geometry2D.triangulate_polygon(outline)
		var top:=PackedVector3Array()
		for p in outline:top.append(Vector3(p.x,roof,p.y))
		surface_kind=7 if house.style=="church" else 5
		for k in top.size():
			var a:=top[k]
			var b:=top[k-1]
			quad(a,b,point(b.x,b.z,-2),point(a.x,a.z,-2),Color(g.city.HERITAGE.get(str(house.id),{}).get("wall",house.c)).lerp(Color("c5b7a5"),0.12))
		surface_kind=6 if house.roof else 0
		var roof_faces:Array=ROOF_PROFILE.plan(house) if not g.city.HERITAGE.has(str(house.id)) and not g.city.CIVIC.has(str(house.id)) else []
		if roof_faces.is_empty():
			for k in range(0,ids.size(),3):
				tri(top[ids[k]],top[ids[k+1]],top[ids[k+2]],Color("b67856") if house.roof else Color("a7a194"))
		else:
			pitched_roofs+=1
			for face in roof_faces:
				tri(face[0]+Vector3.UP*roof,face[1]+Vector3.UP*roof,face[2]+Vector3.UP*roof,Color("b67856"))
	collidable=false
	surface_kind=0
	if live:
		if sector_mode:return null
		surface.index()
		return surface.commit()
	var graph:AStar3D=g.patrol.network
	for k in ROUTE.size()-1:
		stops.append(track.get_baked_length())
		var from_id:=graph.get_closest_point(g.venues.SITES[ROUTE[k]])
		var to_id:=graph.get_closest_point(g.venues.SITES[ROUTE[k+1]])
		for p in graph.get_point_path(from_id,to_id):
			var pos:=point(p.x,p.z,1.3)
			if track.point_count>0:
				var previous:=track.get_point_position(track.point_count-1)
				if previous.distance_to(pos)<0.2:continue
				if not live:strip(previous,pos,2.1,Color("ffd33f"),1.35)
			track.add_point(pos)
	surface.index()
	return surface.commit()
func button(text:String,x:int,w:int,act:Callable)->Button:
	var b:=Button.new()
	add_child(b)
	b.position=Vector2(x,638)
	b.size=Vector2(w,60)
	b.text=text
	b.add_theme_font_size_override("font_size",19)
	b.pressed.connect(act)
	return b
func caption(x:int,y:int,size_px:int)->Label:
	var l:=Label.new()
	add_child(l)
	l.position=Vector2(x,y)
	l.add_theme_font_size_override("font_size",size_px)
	l.add_theme_constant_override("outline_size",7)
	l.add_theme_color_override("font_outline_color",Color("112639"))
	return l
func setup(game:Node3D)->void:
	g=game
	size=Vector2(1280,720)
	if not available():
		caption(70,80,24).text="Relieve sin preparar · Consulta README"
		button("Volver",20,160,g.menu.open.bind("map"))
		return
	vp=SubViewport.new()
	vp.size=Vector2i(1280,720) if g.quality>=2 else Vector2i(960,540)
	vp.own_world_3d=true
	add_child(vp)
	var screen:=TextureRect.new()
	screen.texture=vp.get_texture()
	screen.size=size
	screen.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(screen)
	ground=MeshInstance3D.new()
	sector_mode=live and not "--benchmark-unbatched" in OS.get_cmdline_user_args()
	ground.mesh=geometry(g.city.data)
	sector_mode=false
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://relief_material.gdshader")
	mat.set_shader_parameter("urban_atlas",preload("res://art/materials.png"))
	mat.set_shader_parameter("nature_atlas",preload("res://art/nature_materials.jpg"))
	mat.set_shader_parameter("orthophoto",preload("res://art/garriga-ortho-2025.jpg"))
	mat.set_shader_parameter("real_terrain",uses_real_data())
	mat.set_shader_parameter("detail_strength",0.9 if g.quality>=2 else 0.6)
	mat.set_shader_parameter("texture_distance",120.0 if g.quality>=2 else 64.0)
	mat.set_shader_parameter("wetness",g.climate.wetness)
	mat.set_shader_parameter("dusk",1.0-g.climate.intensity)
	ground.material_override=mat
	vp.add_child(ground)
	if live and ground.mesh==null:ground_meshes=sectors.attach(ground,mat)
	green.generate(g.city.data,self,ground,g.quality)
	project_landmarks()
	project_street_lamps()
	project_station()
	var sun:=DirectionalLight3D.new()
	night=g.climate.hour<6 or g.climate.hour>=21
	sun.rotation_degrees=Vector3(-39,-38,0)
	sun.light_energy=0.22 if night else 1.0
	sun.shadow_enabled=g.quality>=2
	sun.directional_shadow_max_distance=90
	vp.add_child(sun)
	cam=Camera3D.new()
	cam.near=3.5
	cam.far=4500
	cam.environment=Environment.new()
	cam.environment.background_mode=Environment.BG_SKY if g.quality>=2 else Environment.BG_COLOR
	cam.environment.sky=g.climate.env.sky
	cam.environment.background_color=Color("accdda")
	cam.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	cam.environment.ambient_light_color=Color("f7f0dc")
	cam.environment.ambient_light_energy=0.58
	cam.environment.fog_enabled=true
	cam.environment.fog_density=0.00038
	cam.environment.fog_light_color=Color("b1ccdb")
	if night:
		cam.environment.background_color=Color("172742")
		cam.environment.ambient_light_color=Color("97b3cd")
		cam.environment.fog_light_color=Color("273751")
	vp.add_child(cam)
	if live:
		print("LG404_LIVE_GEOMETRY sectors=",ground_meshes.size()," triangles=",sectors.triangles)
		return
	label=caption(34,24,30)
	status=caption(34,72,21)
	caption(34,596,16).text="© OpenStreetMap contributors   ·   Mapzen / EU-DEM · Copernicus / European Union   ·   DEM ≈ 29 m"
	button("Mapa",25,135,g.menu.open.bind("map"))
	nav.append(button("Auto / Manual",170,190,func():auto=not auto))
	nav.append(button("360°",370,110,func():orbit=not orbit))
	nav.append(button("− 100 m",490,145,func():distance=maxf(0,distance-100)))
	nav.append(button("+ 100 m",645,145,func():distance=minf(track.get_baked_length(),distance+100)))
	buttons=[button("Freno / S",810,195,func():auto=false),button("Gas / W",1015,232,func():auto=false)]
	prepare_free()
	print("LG404_RELIEF ",track.point_count," ",track.get_baked_length()," m")
func _process(dt:float)->void:
	if free_mode or not cam or track.point_count<2:return
	var gas:bool=buttons[1].button_pressed or Input.is_action_pressed("forward")
	var brake:bool=buttons[0].button_pressed or Input.is_action_pressed("back")
	if gas or brake:auto=false
	var length:=track.get_baked_length()
	var p:=track.sample_baked(distance)
	var front:=track.sample_baked(minf(length,distance+12))
	var rear:=track.sample_baked(maxf(0,distance-12))
	var slope:=(front.y-rear.y)/maxf(1,front.distance_to(rear))
	speed=move_toward(speed,14 if auto else (27 if gas else 0),dt*(15 if brake else (4 if gas or auto else 1.8)))
	speed=clampf(speed-slope*dt*9.81,0,30) if gas or auto else speed
	if not orbit:distance=minf(length,distance+speed*dt)
	if distance>=length:speed=0
	if orbit:angle+=dt*0.25
	var offset:=Vector3(sin(angle)*430,380,cos(angle)*430) if orbit else Vector3(88,135,118)
	cam.position=(p+offset)*SCALE
	cam.look_at(p*SCALE)
	var leg:=0
	for k in stops.size():
		if stops[k]<=distance:leg=k
	label.text="VALLÈS  /  "+g.venues.NAMES[ROUTE[leg+1]]
	status.text="%s   ·   %.0f m   ·   %+.1f %%   ·   %.0f km/h   ·   %.2f / %.2f km"%["360°" if orbit else ("AUTO" if auto else "MANUAL"),p.y-1.3,slope*100,0 if orbit else speed*3.6,distance/1000,length/1000]

# Local traversal uses the same metre-scale mesh, isolated from campaign physics.
var vp:SubViewport
var ground:MeshInstance3D
var explorer:CharacterBody3D
var free_mode:=false
var motor:=false
var hood:Node3D
var suspension:=0.0
var roll:=0.0
var yaw:=0.0
var explore_btn:Button
var nav:Array[Button]=[]
var turn_keys:Array[Button]=[]
var vehicle_btn:Button
var walker_distance:=0.0
var last_safe:Vector3
var spawn_delay:=0

func tr2(es:String,ca:String)->String:return g.campaign.tr2(es,ca)
func prepare_free()->void:
	explore_btn=button(tr2("Explorar libremente","Explora lliurement"),956,290,toggle_free)
	explore_btn.position.y=22
	link_button=button(tr2("Caminar desde mi posición","Camina des d’aquí"),956,290,walk_from_player)
	link_button.position.y=92
	link_button.visible=can_link()
	direction_hint=caption(34,112,23)
	direction_hint.hide()
	for i in 2:
		var b:=button(["◀  A","D  ▶"][i],175+i*145,135,func():pass)
		turn_keys.append(b)
		b.hide()
	vehicle_btn=button(tr2("Conducir","Condueix"),465,165,switch_vehicle)
	vehicle_btn.hide()
	var home:=button(tr2("Reubicar","Reubica"),640,157,respawn)
	home.hide()
	turn_keys.append(home)

func switch_vehicle()->void:
	if linked and not motor:return
	motor=not motor
	if motor:
		var shape:=PhysicsShapeQueryParameters3D.new()
		var clearance:=BoxShape3D.new()
		clearance.size=Vector3(1.7,1.1,3.8)
		shape.shape=clearance
		shape.transform=Transform3D(Basis(Vector3.UP,yaw),explorer.position+Vector3.UP*1.03)
		shape.exclude=[explorer.get_rid()]
		if not explorer.get_world_3d().direct_space_state.intersect_shape(shape,1).is_empty():
			motor=false
			vehicle_btn.text=tr2("Busca espacio","Busca espai")
			return
	explorer.get_child(0).shape.radius=0.81 if motor else 0.38
	hood.visible=motor
	roll=0
	suspension=0
	speed=0
	vehicle_btn.text=tr2("Caminar","Camina") if motor else tr2("Conducir","Condueix")
	buttons[1].text=tr2("Gas / W","Gas / W") if motor else tr2("Avanzar / W","Avança / W")
	buttons[0].text=tr2("Freno / S","Fre / S") if motor else tr2("Atrás / S","Enrere / S")

func respawn()->void:
	var p:=track.sample_baked(distance)
	var q:=track.sample_baked(minf(distance+6,track.get_baked_length()))-track.sample_baked(maxf(distance-6,0))
	yaw=atan2(-q.x,-q.z)
	if linked:
		p=point(entry_point.x,entry_point.z,0.12)
		yaw=g.yaw
	explorer.position=p+Vector3.UP*1.5
	explorer.velocity=Vector3.ZERO
	speed=0
	spawn_delay=2
	last_safe=explorer.position
	physical_sectors.update(explorer.position,true)

func toggle_free()->void:
	free_mode=not free_mode
	speed=0
	auto=false
	orbit=false
	if not free_mode:
		linked=false
		arrival_pending=false
		direction_hint.hide()
		link_button.text=tr2("Caminar desde mi posición","Camina des d’aquí")
	link_button.visible=linked or (not free_mode and can_link())
	for b in nav:b.visible=not free_mode
	for b in turn_keys:b.visible=free_mode
	vehicle_btn.visible=free_mode
	if frontage:frontage.visible=free_mode
	if places:places.visible=free_mode
	if not free_mode:
		hood.hide()
		explore_btn.text=tr2("Explorar libremente","Explora lliurement")
		cam.near=3.5
		cam.far=4500
		cam.environment.fog_density=0.00038
		buttons[0].text=tr2("Freno / S","Fre / S")
		buttons[1].text="Gas / W"
		return
	if not explorer:
		physical_sectors.parent=vp
		if not physical_sectors.build(faces):
			free_mode=false
			push_error("Invalid DEM collision faces")
			return
		faces.clear()
		explorer=CharacterBody3D.new()
		vp.add_child(explorer)
		var capsule:=CollisionShape3D.new()
		var shape:=CapsuleShape3D.new()
		shape.radius=0.38
		shape.height=1.72
		capsule.shape=shape
		capsule.position.y=0.86
		explorer.add_child(capsule)
		hood=Node3D.new()
		cam.add_child(hood)
		g.city.box(hood,Vector3(1.68,0.12,1.25),Vector3(0,-0.75,-1.23),Color("285260"))
		for side in [-1,1]:
			g.city.box(hood,Vector3(0.055,0.035,1.2),Vector3(0.52*side,-0.68,-1.23),Color("c49f57"))
			if night:
				var beam:=SpotLight3D.new()
				hood.add_child(beam)
				beam.position=Vector3(0.62*side,-0.55,-1.9)
				beam.spot_range=36
				beam.spot_angle=28
				beam.light_energy=3
		explorer.floor_snap_length=0.5
		explorer.floor_max_angle=deg_to_rad(48)
	explore_btn.text=tr2("Volver al recorrido","Torna al recorregut")
	cam.near=0.08
	cam.far=1300
	cam.environment.fog_density=0.0016
	motor=true
	switch_vehicle()
	respawn()
	update_view()
	print("LG404_EXPLORE_80")

func update_view()->void:
	var p:=explorer.position
	detail_near(p)
	var forward:=Vector3.FORWARD.rotated(Vector3.UP,yaw)
	var slope:=grade(p,forward)
	cam.position=p+Vector3.UP*(1.38 if motor else 1.66)
	cam.rotation=Vector3(atan(slope)-0.07+suspension,yaw,roll)
	label.text=tr2("VALLÈS   /   ","VALLÈS   /   ")+(tr2("COCHE","COTXE") if motor else tr2("A PIE","A PEU"))
	status.text="%.0f m   ·   %+.1f %%   ·   %.1f km/h   ·   %.2f km"%[p.y,slope*100,absf(speed)*3.6,walker_distance/1000]

func _physics_process(dt:float)->void:
	if not free_mode or not explorer:return
	if arrival_pending:
		finish_walk()
		return
	physical_sectors.update(explorer.position)
	if spawn_delay>0:
		spawn_delay-=1
		return
	var throttle:=Input.get_axis("back","forward")
	if buttons[1].button_pressed:throttle=1
	if buttons[0].button_pressed:throttle=-1
	var steer:=Input.get_axis("left","right")
	if turn_keys[0].button_pressed:steer=-1
	if turn_keys[1].button_pressed:steer=1
	var grip:float=1.0-g.climate.wetness*0.24
	yaw-=steer*dt*(clampf(speed*0.32,-1.05,1.05)*grip if motor else 1.85)
	var forward:=Vector3.FORWARD.rotated(Vector3.UP,yaw)
	var dest:=throttle*(17.0 if throttle>0 else 4.0) if motor else throttle*4.2
	var accel:=5.0 if motor else 14.0
	if motor:
		if Input.is_action_pressed("jump_brake"):dest=0.0
		if absf(dest)<absf(speed) or dest*speed<0:accel=10.0*grip
		accel=g.sim.road.slope_rate(accel,grade(explorer.position,forward),dest-speed)
	var previous_speed:=speed
	speed=move_toward(speed,dest,accel*dt)
	if motor:
		var acceleration:float=(speed-previous_speed)/maxf(0.001,dt)
		suspension=lerpf(suspension,acceleration*0.003,1.0-exp(-6*dt))
		roll=lerpf(roll,steer*speed*0.002,1.0-exp(-5*dt))
	var start:=explorer.position
	explorer.velocity=forward*speed+Vector3.UP*maxf(-30,explorer.velocity.y-18*dt)
	explorer.move_and_slide()
	var p:=explorer.position
	if linked:
		var candidate:=Vector3(p.x,0,p.z)
		if not safe_step(confirmed_point,candidate):
			explorer.position=start
			explorer.velocity=Vector3.ZERO
			speed=0
			p=start
		elif explorer.is_on_floor():
			if candidate.distance_squared_to(confirmed_point)>0.00001:link_button.text=tr2("Continuar aquí","Continua aquí")
			confirmed_point=candidate
		show_target()
	if p.y<height(p.x,p.z)-5 or p.x< -2100 or p.x>1500 or p.z< -1280 or p.z>1650:
		explorer.position=last_safe
		explorer.velocity=Vector3.ZERO
		speed=0
	elif explorer.is_on_floor():
		if explorer.is_on_wall():speed=0
		walker_distance+=Vector2(p.x-start.x,p.z-start.z).length()
		if last_safe.distance_to(p)>5:last_safe=p
	update_view()

# Static heritage: reuse the existing flat-world meshes and materials on DEM.
# Roof decorations anchor to the elevated shell eave; portals anchor to the
# local sidewalk elevation. No physics, scripts, AI or mission state copied.
var landmark_visuals:Array[Dictionary]=[]
var landmark_groups:=0
var landmark_clocks:Array[Dictionary]=[]
func project_landmarks()->void:
	for entry in g.city.relief_landmarks:
		var source:Node3D=entry.node
		if not is_instance_valid(source):continue
		var delta:float=height(source.global_position.x,source.global_position.z)
		if entry.roof:
			var eave:float=-INF
			for p in entry.p:eave=maxf(eave,height(p[0],p[1])+float(entry.h))
			delta=eave-source.global_position.y
		var before:=landmark_visuals.size()
		copy_visual_meshes(source,delta,str(entry.id),landmark_visuals,true)
		if landmark_visuals.size()>before:landmark_groups+=1

func copy_visual_meshes(source:Node3D,delta:float,id:String,records:Array[Dictionary],clock_tracking:bool=false)->void:
	var visual:Node3D
	if source is MeshInstance3D and source.mesh:
		var mesh:=MeshInstance3D.new()
		mesh.mesh=source.mesh
		mesh.material_override=source.material_override
		mesh.cast_shadow=source.cast_shadow
		mesh.visibility_range_begin=source.visibility_range_begin
		mesh.visibility_range_end=source.visibility_range_end
		for i in source.get_surface_override_material_count():
			mesh.set_surface_override_material(i,source.get_surface_override_material(i))
		visual=mesh
	elif source is Label3D:
		# Labels alone are copied: no child gameplay nodes, scripts or signals.
		visual=source.duplicate(0)
	if visual:
		ground.add_child(visual)
		var pose:=source.global_transform
		pose.origin.y+=delta
		visual.global_transform=pose
		var record:Dictionary={"source":source,"visual":visual,"delta":delta,"id":id}
		records.append(record)
		if clock_tracking and source.get_parent() in g.city.hands:landmark_clocks.append(record)
	for child in source.get_children():
		if child is Node3D:copy_visual_meshes(child,delta,id,records,clock_tracking)

func sync_landmark_clocks()->void:
	for record in landmark_clocks:
		if not is_instance_valid(record.source) or not is_instance_valid(record.visual):continue
		var pose:Transform3D=record.source.global_transform
		pose.origin.y+=float(record.delta)
		record.visual.global_transform=pose

# El Passeig keeps its original authored furniture, plaques and climate logic.
# Only visual nodes cross into this viewport; the light pool is bounded.
const STREET_LIGHT_LIMIT:=4
var street_visuals:Array[Dictionary]=[]
var street_sources:Array[Dictionary]=[]
var street_pool:Array[OmniLight3D]=[]
var street_halos:MultiMeshInstance3D
var street_halo_transforms:Array[Transform3D]=[]
func project_street_lamps()->void:
	var avenue:Node3D=g.city.avenue
	for base in avenue.lamp_bases:
		var at:Vector3=base.global_position
		var delta:=height(at.x,at.z)
		copy_visual_meshes(base,delta,str(street_sources.size()),street_visuals)
		for child in base.get_children():
			if child is OmniLight3D:
				street_sources.append({"source":child,"delta":delta})
	var original:MultiMesh=avenue.halos.multimesh
	if original==null:return
	street_halos=MultiMeshInstance3D.new()
	var batch:=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.mesh=original.mesh
	batch.instance_count=original.instance_count
	for i in batch.instance_count:
		var pose:=Transform3D(Basis.IDENTITY,avenue.lanterns[i])
		pose.origin+=Vector3.UP*height(pose.origin.x,pose.origin.z)
		street_halo_transforms.append(pose)
		batch.set_instance_transform(i,pose)
	street_halos.multimesh=batch
	street_halos.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	street_halos.extra_cull_margin=2
	street_halos.hide()
	ground.add_child(street_halos)
	if live:
		for i in STREET_LIGHT_LIMIT:
			var lamp:=OmniLight3D.new()
			lamp.shadow_enabled=false
			lamp.hide()
			ground.add_child(lamp)
			street_pool.append(lamp)

func sync_street_lamps(at:Vector3,indoors:bool)->void:
	var avenue:Node3D=g.city.avenue
	if street_halos:
		street_halos.visible=g.quality>0 and avenue.halo_visible(at,indoors)
		if street_halos.visible:avenue.tint_halos(g.climate.wetness)
	var nearby:Array[Dictionary]=[]
	var cap:=2 if g.quality==0 else STREET_LIGHT_LIMIT
	if not indoors:
		for record in street_sources:
			var source:OmniLight3D=record.source
			if not source.visible:continue
			var distance:=Vector2(at.x-source.global_position.x,at.z-source.global_position.z).length_squared()
			if distance>pow(source.distance_fade_begin+source.distance_fade_length+source.omni_range,2):continue
			nearby.append({"record":record,"distance":distance})
		nearby.sort_custom(func(a,b):return a.distance<b.distance)
	for i in street_pool.size():
		var lamp:=street_pool[i]
		lamp.visible=i<mini(cap,nearby.size())
		if not lamp.visible:continue
		var record:Dictionary=nearby[i].record
		var source:OmniLight3D=record.source
		lamp.global_position=source.global_position+Vector3.UP*float(record.delta)
		lamp.light_color=source.light_color
		lamp.light_energy=source.light_energy
		lamp.omni_range=source.omni_range
		lamp.omni_attenuation=source.omni_attenuation
		lamp.distance_fade_enabled=source.distance_fade_enabled
		lamp.distance_fade_begin=source.distance_fade_begin
		lamp.distance_fade_length=source.distance_fade_length

# The long platform cannot use one rigid altitude offset. Keep the existing
# authored vertex colours, triangle indices and sign, but drape each corner.
var station_source:MeshInstance3D
var station_visual:MeshInstance3D
var station_signs:Array[Dictionary]=[]
func project_station()->void:
	var assembly:Node3D=g.city.station_assembly
	if not is_instance_valid(assembly):return
	for source in assembly.get_children():
		if source is MeshInstance3D and source.mesh is ArrayMesh:
			station_source=source
			var mesh:=ArrayMesh.new()
			for i in source.mesh.get_surface_count():
				var arrays:Array=source.mesh.surface_get_arrays(i)
				var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
				var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
				for j in vertices.size():
					var at:Vector3=source.global_transform*vertices[j]
					var dx:float=(height(at.x+0.12,at.z)-height(at.x-0.12,at.z))/0.24
					var dz:float=(height(at.x,at.z+0.12)-height(at.x,at.z-0.12))/0.24
					var direction:Vector3=(source.global_basis.inverse().transposed()*normals[j]).normalized()
					normals[j]=Vector3(direction.x-dx*direction.y,direction.y,direction.z-dz*direction.y).normalized()
					vertices[j]=at+Vector3.UP*height(at.x,at.z)
				arrays[Mesh.ARRAY_VERTEX]=vertices
				arrays[Mesh.ARRAY_NORMAL]=normals
				mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
				mesh.surface_set_material(i,source.mesh.surface_get_material(i))
			station_visual=MeshInstance3D.new()
			station_visual.mesh=mesh
			station_visual.material_override=source.material_override
			station_visual.cast_shadow=source.cast_shadow
			station_visual.visibility_range_end=source.visibility_range_end
			ground.add_child(station_visual)
		elif source is Label3D:
			var at:Vector3=source.global_position
			copy_visual_meshes(source,height(at.x,at.z),"station",station_signs)

# Nearby detailing shares one mesh. Distant blocks retain their OSM silhouettes.
var buildings_by_cell:Dictionary={}
var rendered_cell:=Vector2i(999,999)
var rendered_quality:=-1
var rendered_night:=false
var frontage:MeshInstance3D
var places:Node3D
var night:=false
func district(p:Vector3)->Vector2i:return Vector2i(floori(p.x/75.0),floori(p.z/75.0))
func detail_near(p:Vector3)->void:
	var cell:=district(p)
	if cell==rendered_cell and rendered_quality==g.quality and rendered_night==night:return
	rendered_cell=cell
	rendered_quality=g.quality
	rendered_night=night
	if frontage==null:
		frontage=MeshInstance3D.new()
		frontage.material_override=ground.material_override
		vp.add_child(frontage)
	if places:places.queue_free()
	places=Node3D.new()
	vp.add_child(places)
	surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var radius:=1 if g.quality<2 else 2
	var total:=0
	for x in range(-radius,radius+1):
		for z in range(-radius,radius+1):
			for house in buildings_by_cell.get(cell+Vector2i(x,z),[]):
				total+=decorate(house)
	frontage.mesh=surface.commit() if total else null

func decorate(house:Dictionary)->int:
	var key:=str(house.id)
	var spec:Dictionary=g.city.HERITAGE.get(key,{})
	var civic:Array=g.city.CIVIC.get(key,[])
	var title:String=spec.get("name",civic[0] if not civic.is_empty() else "")
	var trim:=Color(spec.get("accent",civic[1] if not civic.is_empty() else ["45736a","6e4536","43546b","7c4837"][absi(int(key))%4]))
	var cream:=Color("f7dfb4")
	var outline:=PackedVector2Array()
	var roof:=-INF
	for a in house.p:
		outline.append(Vector2(a[0],a[1]))
		roof=maxf(roof,height(a[0],a[1])+house.h)
	var cw:=Geometry2D.is_polygon_clockwise(outline)
	var longest:=0.0
	var count:=0
	var sign_position:=Vector3.ZERO
	for i in outline.size():
		var a:=pair(house.p[i-1])
		var b:=pair(house.p[i])
		var edge:=(b-a)*Vector3(1,0,1)
		var width:=edge.length()
		if width<2.8:continue
		count+=1
		var axis:=edge.normalized()
		var normal:Vector3=g.city.exterior(axis,cw)
		var left:=Vector3(a.x,roof-0.42,a.z)+normal*0.08
		var u:=Vector3.UP
		quad(left,left+edge,left+edge+u*0.22,left+u*0.22,trim)
		var columns:=clampi(floori(width/3.2),1,10)
		if width>longest:
			longest=width
			sign_position=(a+b)*0.5+u*3.1+normal*0.45
		for j in columns:
			var base:=a.lerp(b,(j+0.5)/columns)+normal*0.06
			var levels:=clampi(floori((roof-base.y)/3.2),1,5 if g.quality>=2 else 2)
			for k in levels:
				var entry:=k==0 and j==columns/2
				var lo:=base+u*(k*3.2+(0.0 if entry else 0.88))
				var hi:=base+u*(k*3.2+2.42)
				if hi.y>roof-0.45:continue
				var side:=axis*(0.78 if entry else 0.59)
				quad(lo-side,lo+side,hi+side,hi-side,trim if entry else Color("203640"))
				var shade:=Color("ffc468") if night and (j+k+int(key))%3!=0 else Color("678797")
				if not entry:
					var v:=side*0.82
					var sill:=lo+u*0.13+normal*0.03
					var top:=hi-u*0.12+normal*0.03
					quad(sill-v,sill+v,top+v,top-v,shade)
					if g.quality>0:
						quad(sill-axis*0.03+normal*0.02,sill+axis*0.03+normal*0.02,top+axis*0.03+normal*0.02,top-axis*0.03+normal*0.02,cream)
						# Two restrained Mediterranean shutters and a projecting stone sill.
						for sign_i in [-1,1]:
							var frame:Vector3=lo+side*sign_i*1.12+normal*0.055
							var shutter:=axis*0.14
							quad(frame-shutter,frame+shutter,frame+shutter+u*1.42,frame-shutter+u*1.42,trim)
						var sill_edge:=axis*0.78
						var slab:=lo+normal*0.15-u*0.055
						quad(slab-sill_edge,slab+sill_edge,slab+sill_edge+normal*0.15,slab-sill_edge+normal*0.15,cream)
				if not title.is_empty() or entry:
					quad(hi-side*1.22,hi+side*1.22,hi+u*0.19+side*1.22,hi+u*0.19-side*1.22,cream)
					for side_sign in [-1,1]:
						var centre:Vector3=hi+side*side_sign+u*0.4
						quad(centre-axis*0.17,centre+u*0.17,centre+axis*0.17,centre-u*0.17,trim)
	if title!="" and longest>0:
		var sign:=Label3D.new()
		places.add_child(sign)
		sign.text=title
		sign.position=sign_position
		sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		sign.pixel_size=0.009
		sign.visibility_range_end=65
	return count

# A linked walk starts at the player, never at the panorama cursor. Test each
# step against both worlds before allowing a return to the flat campaign.
var linked:=false
var link_button:Button
var entry_point:=Vector3.ZERO
var confirmed_point:=Vector3.ZERO
var direction_hint:Label
var arrival_pending:=false

func can_link()->bool:
	if g.driving or g.venues.inside>=0 or g.patrol.level or g.cargo or g.stolen:return false
	if g.campaign.choice or g.campaign.phase!=0 or g.town.job>=0:return false
	return g.campaign.active() or g.sim.active(1)

func walk_from_player()->void:
	if linked:
		arrival_pending=true
		return
	if free_mode or not can_link():return
	entry_point=g.character.position
	entry_point.y=0
	confirmed_point=entry_point
	linked=true
	toggle_free()
	vehicle_btn.hide()
	turn_keys[2].hide()
	direction_hint.show()
	link_button.text=tr2("Continuar aquí","Continua aquí")
	explore_btn.text=tr2("Cancelar paseo","Cancel·la el passeig")

func safe_step(origin:Vector3,target:Vector3)->bool:
	var limits:Array=g.city.bounds
	if target.x<limits[0]+0.7 or target.x>limits[1]-0.7 or target.z<limits[2]+0.7 or target.z>limits[3]-0.7:return false
	var pose:Transform3D=g.character.global_transform
	pose.origin=origin+Vector3.UP*0.015
	return not g.character.test_move(pose,target-origin)

func finish_walk()->void:
	arrival_pending=false
	if not linked or not can_link() or not explorer.is_on_floor():return
	var query:=PhysicsShapeQueryParameters3D.new()
	query.shape=g.character.get_child(0).shape
	query.transform=Transform3D(Basis.IDENTITY,confirmed_point+Vector3.UP*0.91)
	query.collision_mask=3
	query.exclude=[g.character.get_rid()]
	if not g.get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():
		link_button.text=tr2("Lugar ocupado","Lloc ocupat")
		return
	g.character.position=confirmed_point
	g.character.velocity=Vector3.ZERO
	g.yaw=yaw
	g.character.rotation.y=yaw
	g.update_street()
	g.route()
	g.update_camera(1)
	linked=false
	free_mode=false
	g.menu.close()

func show_target()->void:
	if not g.has_target():
		direction_hint.text=tr2("Paseo libre · Continúa aquí para regresar","Passeig lliure · Continua aquí per tornar")
		return
	var diff:Vector3=g.target_position()-confirmed_point
	var local:=diff.rotated(Vector3.UP,-yaw)
	var angle:=atan2(local.x,-local.z)
	var arrow:String=["↑","↗","→","↘","↓","↙","←","↖"][posmod(roundi(angle*4/PI),8)]
	direction_hint.text=tr2("Destino","Destí")+"   %s   %.0f m"%[arrow,diff.length()]

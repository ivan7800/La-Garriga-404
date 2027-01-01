extends Control
# A separate 3D world uses ground metres for both OSM geometry and camera rails.
const CELLS:=28.54
const SCALE:=0.01
const ROUTE:=[0,3,15,1,2,27,11,0]
static var dem:Array
static var checked:=false
static func available()->bool:
	if not checked:
		checked=true
		var file:="res://data/terrain.json"
		if FileAccess.file_exists(file):
			var grid=JSON.parse_string(FileAccess.get_file_as_string(file))
			if grid is Array and grid.size()==120:
				for row in grid:
					if row is not Array or row.size()!=144:return false
				dem=grid
	return not dem.is_empty()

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
static func height(x:float,z:float)->float:
	var px:=clampf(87.043+x/CELLS,0,142.99)
	var py:=clampf(54.98+z/CELLS,0,118.99)
	var i:=int(px)
	var j:=int(py)
	return lerpf(lerpf(dem[j][i],dem[j][i+1],px-i),lerpf(dem[j+1][i],dem[j+1][i+1],px-i),py-j)*0.1
func point(x:float,z:float,add:=0.0)->Vector3:return Vector3(x,height(x,z)+add,z)
func pair(a:Array,add:=0.0)->Vector3:return point(a[0],a[1],add)
func tri(a:Vector3,b:Vector3,c:Vector3,color:Color)->void:
	var n:=(c-a).cross(b-a).normalized()
	if n.y<0:n=-n
	surface.set_color(color)
	surface.set_normal(n)
	for p in [a,b,c]:surface.add_vertex(p*SCALE)
func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color)->void:
	tri(a,b,c,col)
	tri(a,c,d,col)
func strip(a:Vector3,b:Vector3,width:float,col:Color,lift:float)->void:
	var side:=a.direction_to(b).cross(Vector3.UP).normalized()*width*0.5
	var steps:=maxi(1,ceili(a.distance_to(b)/9))
	for i in steps:
		var p:=a.lerp(b,float(i)/steps)
		var q:=a.lerp(b,float(i+1)/steps)
		quad(point(p.x-side.x,p.z-side.z,lift),point(q.x-side.x,q.z-side.z,lift),point(q.x+side.x,q.z+side.z,lift),point(p.x+side.x,p.z+side.z,lift),col)
func geometry(data:Dictionary)->ArrayMesh:
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(-75,55):
		for j in range(-47,60):
			var x:=i*CELLS
			var z:=j*CELLS
			var a:=point(x,z)
			var b:=point(x+CELLS,z)
			var c:=point(x+CELLS,z+CELLS)
			var d:=point(x,z+CELLS)
			var green:=Color("8baf75").lerp(Color("38645d"),smoothstep(220,390,a.y))
			quad(a,b,c,d,green)
	for river in data.water:
		if river.size()==4:
			strip(pair(river[0]).lerp(pair(river[3]),0.5),pair(river[1]).lerp(pair(river[2]),0.5),15,Color("3babc6"),0.6)
	for road in data.roads:strip(pair(road[0]),pair(road[1]),maxf(3,road[2]),Color("56656b"),0.76)
	for rail in data.rails:strip(pair(rail[0]),pair(rail[1]),4,Color("302e35"),0.9)
	for house in data.buildings:
		var outline:=PackedVector2Array()
		var roof:=-INF
		for p in house.p:
			outline.append(Vector2(p[0],p[1]))
			roof=maxf(roof,height(p[0],p[1])+house.h)
		var ids:=Geometry2D.triangulate_polygon(outline)
		var top:=PackedVector3Array()
		for p in outline:top.append(Vector3(p.x,roof,p.y))
		for k in top.size():
			var a:=top[k]
			var b:=top[k-1]
			quad(a,b,point(b.x,b.z,-2),point(a.x,a.z,-2),Color(house.c).lerp(Color("ffe7c0"),0.55))
		for k in range(0,ids.size(),3):
			tri(top[ids[k]],top[ids[k+1]],top[ids[k+2]],Color("ca7751") if house.roof else Color("cca789"))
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
				strip(previous,pos,2.1,Color("ffd33f"),1.35)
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
	var vp:=SubViewport.new()
	vp.size=Vector2i(1280,720) if g.quality>=2 else Vector2i(960,540)
	vp.own_world_3d=true
	add_child(vp)
	var screen:=TextureRect.new()
	screen.texture=vp.get_texture()
	screen.size=size
	screen.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(screen)
	var ground:=MeshInstance3D.new()
	ground.mesh=geometry(g.city.data)
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	ground.material_override=mat
	vp.add_child(ground)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-39,-38,0)
	vp.add_child(sun)
	cam=Camera3D.new()
	cam.near=0.035
	cam.far=45
	cam.environment=Environment.new()
	cam.environment.background_mode=Environment.BG_COLOR
	cam.environment.background_color=Color("accdda")
	cam.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	cam.environment.ambient_light_color=Color("f7f0dc")
	cam.environment.ambient_light_energy=0.58
	cam.environment.fog_enabled=true
	cam.environment.fog_density=0.038
	cam.environment.fog_light_color=Color("b1ccdb")
	vp.add_child(cam)
	label=caption(34,24,30)
	status=caption(34,72,21)
	caption(34,596,16).text="© OpenStreetMap contributors   ·   Mapzen / EU-DEM · Copernicus / European Union   ·   DEM ≈ 29 m"
	button("Mapa",25,135,g.menu.open.bind("map"))
	button("Auto / Manual",170,190,func():auto=not auto)
	button("360°",370,110,func():orbit=not orbit)
	button("− 100 m",490,145,func():distance=maxf(0,distance-100))
	button("+ 100 m",645,145,func():distance=minf(track.get_baked_length(),distance+100))
	buttons=[button("Freno / S",810,195,func():auto=false),button("Gas / W",1015,232,func():auto=false)]
	print("LG404_RELIEF ",track.point_count," ",track.get_baked_length()," m")
func _process(dt:float)->void:
	if not cam or track.point_count<2:return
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

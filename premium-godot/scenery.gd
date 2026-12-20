extends Node3D
var city:Node3D
var rail:=Curve3D.new()
var train:Array[Node3D]=[]
var lights:Array[MeshInstance3D]=[]
var cycle:=0.0
var red:=false
const CROSSINGS:=[Vector3(2.32,0,39.04),Vector3(-422.28,0,-183.7),Vector3(-545.47,0,647.7)]
func setup(district:Node3D)->void:
	city=district
	var rng:=RandomNumberGenerator.new()
	rng.seed=177
	var mountain:=SurfaceTool.new()
	mountain.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 2:
		var prev:=Vector3.ZERO
		for i in 145:
			var a:=TAU*i/144
			var h:=125+60*sin(a*5+row)+25*sin(a*11)+rng.randf_range(-18,20)
			var p:=Vector3(-245,0,100)+Vector3(cos(a),0,sin(a))*(1260-row*150)+Vector3.UP*(h-row*62)
			if i:
				var col:=Color("61778a") if row==0 else Color("476452")
				city.quad(mountain,Vector3(prev.x,-8,prev.z),prev,p,Vector3(p.x,-8,p.z),col.lightened(rng.randf()*0.09),Vector3.UP)
			prev=p
	city.finish(mountain,false)
	for z in range(-92,116,13):
		for side in [-1,1]:
			var base:=Vector3(z*0.058+side*5.45,0,z)
			city.cylinder(self,0.15,0.24,4.6,base+Vector3.UP*2.3,Color("71553b"),8)
			for i in 4:
				var crown:=MeshInstance3D.new()
				var mesh:=SphereMesh.new()
				mesh.radial_segments=9
				mesh.rings=5
				crown.mesh=mesh
				crown.position=base+Vector3(cos(i*2.1),4.4+i*0.5,sin(i*2.1))
				crown.scale=Vector3(4.0,3.8,4.1)
				crown.material_override=city.material(Color("476539").lightened(rng.randf()*0.21))
				crown.visibility_range_end=230
				add_child(crown)
	for p in CROSSINGS:
		for i in 7:city.box(self,Vector3(0.46,0.02,2.5),p+Vector3(i-3,0.068,-4),Color("e1dac6"))
		var pole:Vector3=p+Vector3(4,0,-4)
		city.cylinder(self,0.06,0.1,3.2,pole+Vector3.UP*1.6,Color("343937"))
		city.box(self,Vector3(0.45,0.9,0.42),pole+Vector3.UP*3.3,Color("18282e"))
		lights.append(city.box(self,Vector3(0.32,0.38,0.46),pole+Vector3.UP*3.33,Color.GREEN))
	for i in [6,5,4,3,2,1,0,10,9]:
		var edge:Array=city.data.rails[i]
		if rail.point_count==0:rail.add_point(city.point(edge[1]))
		rail.add_point(city.point(edge[0]))
	rail.add_point(Vector3(75.93,0,-141.3))
	rail.add_point(Vector3(81.5,0,-54.49))
	for i in 3:
		var coach:=Node3D.new()
		add_child(coach)
		train.append(coach)
		city.box(coach,Vector3(2.8,2.8,14),Vector3.UP*1.95,Color("efe7d6"))
		city.box(coach,Vector3(2.86,0.35,14.05),Vector3.UP*1.2,Color("db5c2d"))
		for j in 7:city.box(coach,Vector3(2.84,0.9,1.58),Vector3(0,2.34,j*1.94-5.8),Color("253948"))
		city.box(coach,Vector3(2.25,1.1,14.05),Vector3.UP*2.45,Color("273b49"))
		city.box(coach,Vector3(2.3,0.56,13),Vector3.UP*0.39,Color("353435"))
	advance(0)
func advance(dt:float)->void:
	cycle=fmod(cycle+dt,96.0)
	var was_red:=red
	red=fmod(cycle,16.0)>10
	if was_red!=red or dt==0:
		for lamp in lights:
			lamp.material_override.emission_enabled=true
			lamp.material_override.emission=Color("ff361c") if red else Color("4dff8d")
			lamp.material_override.albedo_color=lamp.material_override.emission
	var time:=cycle if cycle<48 else 96-cycle
	var length:=rail.get_baked_length()
	var lead:=minf(1,time/38.0)*(length-70)+33
	for i in 3:
		var offset:=lead-i*14.45
		train[i].position=rail.sample_baked(offset)
		train[i].look_at(rail.sample_baked(offset+1))
func must_stop(pos:Vector3,heading:Vector3)->bool:
	if red:
		for point in CROSSINGS:
			var delta:Vector3=point-pos
			if delta.length()<11 and delta.dot(heading)>4:return true
	return false

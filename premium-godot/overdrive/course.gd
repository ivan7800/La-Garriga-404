extends RefCounted

# Northbound branch of the OSM road in city.json, then the turn at the fork.
const ROAD:=[Vector2(-2.32,-39.03),Vector2(2.68,45.15),Vector2(6.45,45.87),
	Vector2(8.45,47.48),Vector2(10.2,50.12),Vector2(11.6,54.91),
	Vector2(13.45,98.42),Vector2(19,193.92),Vector2(25.77,302.63)]
const GATES:=[204,152,94,58,32,-26]

static func point(z:float,lane:=0.0)->Vector3:
	for i in range(1,ROAD.size()):
		var end:Vector2=ROAD[i]
		if z<=end.y:
			var start:Vector2=ROAD[i-1]
			var x:=remap(z,start.y,end.y,start.x,end.x)
			return Vector3(x+lane,0,z)
	return Vector3(ROAD[-1].x+lane,0,z)

static func build(city:Node3D)->Array:
	var gates:=[]
	for z in GATES:
		var pair:=Node3D.new()
		city.add_child(pair)
		pair.position=point(z)
		for edge in [-1,1]:
			var p:=Vector3(3.55*edge,0,0)
			city.cylinder(pair,0.06,0.09,3.8,p+Vector3.UP*1.9,Color("263942"))
			var flag:MeshInstance3D=city.box(pair,Vector3(0.55,2,0.06),p+Vector3.UP*2.7,Color("ffb64b") if z!=GATES[-1] else Color("58f8bf"))
			flag.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
			for i in 3:
				city.box(pair,Vector3(0.51,0.16,0.08),p+Vector3.UP*(2.1+i*0.52),Color("153038")).rotation.z=edge*0.35
		city.box(pair,Vector3(7.25,0.65,0.12),Vector3.UP*4,Color("112935"))
		var sign:=Label3D.new()
		pair.add_child(sign)
		sign.text="E L   P A S S E I G     /     %02d"%[gates.size()+1] if z!=GATES[-1] else "M E T A    /    4 0 4"
		sign.position=Vector3(0,4,0.08)
		sign.pixel_size=0.012
		sign.font_size=36
		sign.modulate=Color("ffcc78")
		sign.outline_size=0
		gates.append(pair)
	for z in [181,129,76,15]:
		var post:=StaticBody3D.new()
		city.add_child(post)
		post.position=point(z,2.95 if z in [181,76] else -2.95)
		var shape:=CylinderShape3D.new()
		shape.radius=0.25
		shape.height=0.92
		city.attach_shape(post,shape,Vector3.UP*0.46)
		city.cylinder(post,0.18,0.25,0.92,Vector3.UP*0.46,Color("e85927"))
		city.cylinder(post,0.218,0.23,0.2,Vector3.UP*0.61,Color.WHITE)
	return gates

# Predict a look-ahead point along the bend instead of aiming through the median.
static func steering(body:Node3D,speed:float,lane:float)->float:
	var z:=body.position.z
	var reach:=clampf(3.0+speed*0.32,4,11)
	var aim:=point(z-reach,lane)
	if z>45 and z<66:
		aim=point(maxf(z-reach,45.15),lane)
		if body.position.x<6.2:aim=point(40,lane)
	var local:=body.to_local(aim)
	return clampf(atan2(local.x,-local.z)*1.6,-1,1)

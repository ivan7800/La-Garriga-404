extends Node3D
# A continuous section mesh from jaw to crown. Front of the face is -Z.
var eyes:Node3D
var mouth:Node3D
var identity:=-1
const RINGS:=[
[-0.148,0.026,0.039,-0.057],[-0.137,0.057,0.072,-0.037],[-0.114,0.086,0.089,-0.025],
[-0.082,0.103,0.109,-0.009],[-0.043,0.118,0.121,0.001],[-0.013,0.122,0.127,0.005],
[0.006,0.122,0.123,0.007],[0.033,0.125,0.131,0.006],[0.068,0.125,0.133,0.009],
[0.105,0.117,0.127,0.014],[0.138,0.091,0.104,0.018],[0.16,0.052,0.062,0.014],[0.168,0.001,0.001,0.012]]
func vertex(row:int,i:int)->Vector3:
	var band:Array=RINGS[row]
	var t:=TAU*i/32
	var x:float=band[1]*sin(t)
	if row in [2,3]:x*=0.95
	if row==4:x*=0.97
	if row<5:x*=1.0+0.052*sin(identity*2.7)*(5-row)/5.0
	var z:float=band[3]-band[2]*cos(t)
	if cos(t)>0:
		z-=0.011*sin(t)*sin(t)*cos(t)
		if row==5 or row==4:z-=0.008*exp(-pow((absf(x)-0.055)/0.029,2))
		if row==6:z+=0.004*exp(-pow((absf(x)-0.048)/0.022,2))
	return Vector3(x,band[0],z)

static func complexion(who:int)->Color:
	return Color(["d69972","b57651","cb8664","a26648","c3805b","deaa81"][who%6])

func design(c:Node3D,who:int)->void:
	if who==identity:return
	identity=who
	for child in get_children():child.free()
	eyes=Node3D.new()
	mouth=Node3D.new()
	add_child(eyes)
	add_child(mouth)
	var details:=Node3D.new()
	add_child(details)
	var skin:=complexion(who)
	var hair:=Color(["3b241d","251f21","69412a","383033","786457","9b502d","322624"][who%7])
	var lips:=skin.lerp(Color("832f30"),0.57)
	var ink:=Color("221c20")
	var s:=SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in RINGS.size()-1:
		for i in 32:
			var a:=vertex(row,i)
			var b:=vertex(row,i+1)
			var d:=vertex(row+1,i)
			var e:=vertex(row+1,i+1)
			for v in [a,b,e,a,e,d]:
				var flank:float=absf(v.x)*1.25
				var shade:float=0.065 if row in [0,1,6,9] else 0.0
				var warm:float=0.17 if row in [3,4] and v.z<0 else 0.0
				s.set_color(skin.lerp(Color("bd6256"),warm).darkened(flank+shade))
				s.add_vertex(v)
	s.generate_normals()
	s.index()
	var face:=MeshInstance3D.new()
	face.mesh=s.commit()
	face.material_override=c.material(Color.WHITE)
	face.material_override.vertex_color_use_as_albedo=true
	face.material_override.vertex_color_is_srgb=true
	add_child(face)
	var iris:=Color(["604632","395453","603c28","434843"][who%4])
	for side in [-1,1]:
		var x:float=side*0.047
		c.oval(details,Vector3(side*0.119,-0.024,0.011),Vector3(0.021,0.037,0.022),skin)
		c.oval(details,Vector3(side*0.125,-0.021,-0.004),Vector3(0.011,0.023,0.007),skin.darkened(0.22))
		c.oval(eyes,Vector3(x,0,-0.113),Vector3(0.026,0.0105,0.008),Color("e5d6c3")).rotation.y=-side*0.28
		c.oval(eyes,Vector3(x,0,-0.121),Vector3(0.009,0.0105,0.0045),iris)
		c.oval(eyes,Vector3(x,0,-0.125),Vector3(0.0047,0.006,0.002),ink)
		c.oval(eyes,Vector3(x-0.002,0.003,-0.127),Vector3.ONE*0.0019,Color.WHITE)
		c.oval(eyes,Vector3(x,0.008,-0.117),Vector3(0.027,0.0026,0.003),ink).rotation.y=-side*0.28
		c.oval(details,Vector3(x,-0.012,-0.113),Vector3(0.026,0.003,0.005),skin.darkened(0.105)).rotation.y=-side*0.28
		for strand in 4:
			var hairline:Node3D=c.oval(details,Vector3(x+side*(strand-1.5)*0.012,0.031+0.003*sin(strand),-0.123+0.002*strand),Vector3(0.011,0.003,0.003),hair.lightened(0.02*strand))
			hairline.rotation.z=side*(0.2-0.14*strand)
		var brow:Node3D=c.oval(details,Vector3(x,0.032,-0.12),Vector3(0.031,0.0038,0.004),hair)
		brow.rotation=Vector3(0,-side*0.26,side*(0.095-who%3*0.07))
		c.oval(details,Vector3(side*0.013,-0.048,-0.133),Vector3(0.011,0.008,0.012),skin)
		c.oval(details,Vector3(side*0.012,-0.053,-0.143),Vector3(0.005,0.0025,0.003),skin.darkened(0.58))
		c.oval(details,Vector3(side*0.016,-0.079,-0.12),Vector3(0.019,0.005,0.006),lips).rotation.z=side*0.07
	c.oval(details,Vector3(0,-0.017,-0.125),Vector3(0.013,0.038,0.015),skin.lightened(0.07)).rotation.x=0.28
	c.oval(details,Vector3(0,-0.043,-0.143),Vector3(0.015,0.012,0.014),skin.lightened(0.095))
	mouth.position=Vector3(0,-0.083,-0.12)
	c.oval(mouth,Vector3.ZERO,Vector3(0.034,0.0025,0.005),Color("4c2221"))
	c.oval(mouth,Vector3(0,-0.005,0),Vector3(0.029,0.0045,0.006),lips.lightened(0.11))
	var long_hair:=who in [0,2,5,7,10,12,14]
	c.oval(details,Vector3(0,0.112,0.035),Vector3(0.136,0.081,0.15),hair)
	c.oval(details,Vector3(0,0.041,0.083),Vector3(0.135,0.12,0.109),hair)
	for j in 17:
		var az:float=0.16*(j-8)
		var wisp:Node3D=c.oval(details,Vector3(0.119*sin(az),0.092+0.016*cos(az*3),-0.118*cos(az)),Vector3(0.017,0.064,0.029),hair.lightened(0.024*(j%4)))
		wisp.rotation.z=0.55*sin(az+0.75)
	for i in 14:
		var t:float=(i-6.5)*0.198
		var strand:Node3D=c.oval(details,Vector3(0.112*sin(t),0.112+0.013*cos(3*t+who),-0.101*cos(t)),Vector3(0.044,0.055,0.049),hair.lightened(0.018*(i%3)))
		strand.rotation.z=0.33
	for side in [-1,1]:
		c.oval(details,Vector3(side*0.111,0.052,-0.013),Vector3(0.034,0.078,0.071),hair)
		if long_hair:
			for i in 4:
				var lock:Node3D=c.oval(details,Vector3(side*(0.121-i*0.012),-0.047,0.033+0.033*i),Vector3(0.041,0.207+0.022*sin(who+i),0.057),hair.lightened(0.031*i))
				lock.rotation.x=-0.16
			c.oval(details,Vector3(side*0.123,-0.06,-0.009),Vector3(0.008,0.017,0.008),Color("e6af55"))
		if who in [1,3,7,8,11]:
			var frame:=TorusMesh.new()
			frame.inner_radius=0.035
			frame.outer_radius=0.039
			frame.rings=24
			frame.ring_segments=6
			var glasses:=MeshInstance3D.new()
			glasses.mesh=frame
			glasses.material_override=c.material(ink)
			details.add_child(glasses)
			glasses.position=Vector3(0.048*side,0,-0.148)
			glasses.rotation.x=PI/2
			c.box(details,Vector3(0.025,0.004,0.005),Vector3(0,0.008,-0.148),ink)
	for layer in [details,eyes,mouth]:c.bake_parts(layer,95)
	scale=Vector3(0.97+0.033*(who%4),0.96+0.025*(who%5),1)
func animate(clock:float,talking:bool)->void:
	var blink:=fmod(clock+identity*0.57,3.34+0.13*(identity%5))
	eyes.scale.y=1.0-0.95*smoothstep(0.0,0.07,blink)*(1.0-smoothstep(0.075,0.19,blink))
	eyes.position.x=0.0016*tanh(4.0*sin(clock*1.52+identity))
	mouth.scale.y=1.0+1.68*absf(sin(clock*13))*absf(sin(clock*4.7)) if talking else 1.0
	mouth.position.y=-0.083-0.002*(mouth.scale.y-1.0)
	rotation.z=0.018*sin(clock*1.23+identity)
	rotation.y=sin(clock*1.65)*0.053
	rotation.x=sin(clock*3.48)*0.024

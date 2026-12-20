extends RefCounted
# Family, name, length, width, roof height, wheelbase, mass kg, power kW, top m/s, paint
const MODELS:=[
[0,"Rieral",3.42,1.61,1.49,2.2,850,52,22,"d88855"],
[0,"Guspira",3.58,1.68,1.42,2.28,945,87,27,"50a482"],
[0,"Muga",3.69,1.65,1.55,2.39,1090,78,24,"ac4040"],
[0,"Cingle",3.74,1.7,1.52,2.46,1020,98,28,"efcf67"],
[0,"Duna",3.95,1.78,1.48,2.51,1180,120,30,"6585ae"],
[1,"Serralada",4.32,1.79,1.45,2.62,1280,117,30,"773c44"],
[1,"Llevant",4.51,1.83,1.51,2.71,1390,148,32,"436277"],
[1,"Tàber",4.64,1.87,1.48,2.79,1510,166,35,"ccad72"],
[1,"Cendra",4.72,1.85,1.46,2.86,1550,178,36,"343f54"],
[1,"Serè",4.86,1.91,1.53,2.97,1810,193,35,"ded7c3"],
[2,"Vora",3.99,1.8,1.27,2.4,1120,147,34,"bb473b"],
[2,"Llampec",4.12,1.86,1.23,2.44,1230,172,36,"e0a527"],
[2,"Falcó",4.24,1.89,1.29,2.55,1355,221,39,"4e949c"],
[2,"Corb",4.31,1.92,1.19,2.61,1310,258,41,"292d37"],
[2,"Rauxa",4.49,1.96,1.25,2.66,1480,289,42,"d3532a"],
[3,"Bosc",4.03,1.79,1.73,2.51,1340,95,24,"5a7353"],
[3,"Roc",4.21,1.84,1.82,2.58,1540,111,25,"bc914f"],
[3,"Matagalls",4.46,1.88,1.77,2.73,1690,140,27,"537d85"],
[3,"Vall",4.65,1.93,1.81,2.81,1830,169,30,"792e33"],
[3,"Guaita",4.84,1.98,1.94,2.94,2100,182,29,"c7c9b9"],
[4,"Masia",4.29,1.81,1.69,2.65,1430,105,24,"a05232"],
[4,"Traginera",4.49,1.85,1.74,2.75,1590,133,26,"547a5d"],
[4,"Pedrera",4.67,1.89,1.8,2.88,1725,139,25,"ddaa53"],
[4,"Farga",4.85,1.93,1.92,3.05,1920,163,28,"546a85"],
[4,"Carena",5.04,1.97,1.88,3.17,2140,178,27,"b6b5a6"]]

static func price(i:int)->int:
	var m:Array=MODELS[i-8]
	return 450+int(m[7])*11+int(m[6]/10)

static func acceleration(m:Array,speed:float,wet:float)->float:
	var power:float=m[7]*1000.0/m[6]
	var traction:float=(9.0 if m[0]==3 else 8.3)*(1.0-wet*0.26)
	return minf(traction,power/maxf(12,absf(speed))) - 0.00072*speed*speed

static func build(city:Node3D,body:Node3D,index:int,moving:bool)->Array[Node3D]:
	var model:Array=MODELS[index]
	var style:int=model[0]
	var l:float=model[2]
	var w:float=model[3]
	var h:float=model[4]
	var belt:=h*0.42+0.29
	var color:=Color(model[9])
	var dark:=Color("1a2330")
	var metal:=Color("c9c6ba")
	var glass:=Color("314d59")
	var shell:=Node3D.new()
	body.add_child(shell)
	var collision:=BoxShape3D.new()
	collision.size=Vector3(w,h-0.18,l)
	city.attach_shape(body,collision,Vector3.UP*(h*0.5+0.09))
	city.box(shell,Vector3(w, belt-0.38,l),Vector3.UP*(belt+0.38)*0.5,color)
	city.box(shell,Vector3(w*0.97,0.11,l*1.01),Vector3.UP*0.365,dark)
	var cabin:float=l*[0.61,0.49,0.41,0.67,0.36][style]
	var z:float=l*[0.143,0.033,0.089,0.112,-0.099][style]
	city.box(shell,Vector3(w*0.87,h-belt,cabin),Vector3(0,(h+belt)*0.5,z),glass)
	city.box(shell,Vector3(w*0.91,0.08,cabin+0.04),Vector3(0,h-0.04,z),color)
	var slope:float=[0.49,0.62,0.78,0.31,0.38][style]
	city.box(shell,Vector3(w*0.86,(h-belt)/cos(slope),0.065),Vector3(0,(belt+h)*0.5,z-cabin*0.5-(h-belt)*tan(slope)*0.5),glass).rotation.x=slope
	city.box(shell,Vector3(w*0.46,0.19,0.045),Vector3(0,0.55,-l*0.5),dark)
	if style==4:
		city.box(shell,Vector3(w*0.89,0.03,l*0.38),Vector3(0,belt+0.01,l*0.28),dark)
		city.box(shell,Vector3(w,0.22,0.09),Vector3(0,belt+0.09,l*0.48),color)
	if style==2:city.box(shell,Vector3(w,0.06,0.27),Vector3(0,belt+0.16,l*0.44),dark)
	var wheels:Array[Node3D]=[]
	for side in [-1,1]:
		var x:float=side*w*0.46
		if style==4:city.box(shell,Vector3(0.1,0.2,l*0.4),Vector3(x,belt+0.09,l*0.28),color)
		if style==3:city.box(shell,Vector3(0.08,0.11,cabin),Vector3(x*0.76,h+0.045,z),dark)
		if style==2:city.box(shell,Vector3(0.055,0.17,0.13),Vector3(x*0.72,belt+0.08,l*0.44),dark)
		for pillar in [-1,0,1]:
			city.box(shell,Vector3(0.08,h-belt,0.085),Vector3(x*0.94,(h+belt)*0.5,z+pillar*cabin*0.48),color if pillar else dark)
		city.box(shell,Vector3(0.21,0.104,0.16),Vector3(x*1.1,belt+0.088,z-cabin*0.43),color)
		for axle in [-1,1]:
			city.box(shell,Vector3(w*0.207,0.135,0.04),Vector3(x*0.78,belt-0.132,axle*l*0.5),Color("fff3bf") if axle<0 else Color("be2028"))
			var pivot:=Node3D.new()
			body.add_child(pivot)
			pivot.position=Vector3(x,0.38,axle*model[5]*0.5)
			wheels.append(pivot)
			city.cylinder(pivot,0.36,0.36,0.24,Vector3.ZERO,dark).rotation.z=PI/2
			city.cylinder(pivot,0.209,0.209,0.25,Vector3.ZERO,metal,8).rotation.z=PI/2
			if moving:city.bake_parts(pivot,160)
			else:
				for p in pivot.get_children():
					p.position+=pivot.position
					p.reparent(shell,false)
				pivot.free()
	city.bake_parts(shell,240)
	return wheels if moving else []

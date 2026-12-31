extends Node3D
# A room owns its lighting, static bodies and furniture. Only the occupied address is loaded.
var city:Node3D
var trim:=Color("77462f")
var brass:=Color("c89b56")
var linen:=Color("f2ddad")
var ink:=Color("19262b")
var accent:Color
var span:float
var depth:float
var layout:int
var group:int
var furniture:StaticBody3D
var signboard:Label3D
var solids:=0

func piece(p:Vector3,d:Vector3,col:Color,solid:=false)->void:
	city.box(self,d,p,col)
	if solid:
		var shape:=BoxShape3D.new()
		shape.size=d
		city.attach_shape(furniture,shape,p)
		solids+=1

func install(c:Node3D,i:int,private_flat:=false)->void:
	city=c
	furniture=StaticBody3D.new()
	add_child(furniture)
	group=[4,3,2,2][i-35] if i>=35 else (i if i<3 else 3+(i-3)/4)
	layout=i if i<3 else (i-3)%4
	span=5.1+0.46*layout+0.17*(group%3)
	depth=6.4+0.41*(group%4)+0.23*layout
	accent=Color(["235e5b","84465b","37536b","9e5632","397574","674452","295344","843e31","463d70","29536b","773338"][group])
	var plaster:=Color("ecdbbf").lerp(accent,layout*0.085)
	if group==10:plaster=Color("4e4143")
	if group==6:plaster=Color("9e9975")
	var floor_color:=Color("275456") if group in [0,3] else (Color("34333c") if group==10 else Color("99694a"))
	piece(Vector3(0,-0.1,0),Vector3(span*2,0.2,depth*2),floor_color,true)
	piece(Vector3(0,4.55,0),Vector3(span*2,0.2,depth*2),plaster,true)
	for j in 17:
		piece(Vector3(0,0.002,depth*(j-8)/9.0),Vector3(span*2,0.003,0.014),trim)
	for s in [-1,1]:
		piece(Vector3(span*s,2.2,0),Vector3(0.2,4.6,depth*2),plaster,true)
		piece(Vector3(0,2.2,depth*s),Vector3(span*2,4.6,0.2),plaster,true)
		piece(Vector3((span-0.13)*s,0.62,0),Vector3(0.1,1.24,2*depth),accent)
		piece(Vector3((span-0.19)*s,1.24,0),Vector3(0.12,0.07,2*depth),brass)
		for j in 4:
			if group==10:continue
			var x:float=s*(span-0.22)
			var z:=depth*(j-1.5)*0.46
			piece(Vector3(x,2.53,z),Vector3(0.12,2.05,1.62),trim)
			for k in [-1,1]:
				piece(Vector3(x-s*0.07,2.53,z+k*0.371),Vector3(0.07,1.87,0.67),Color("a3c8bf") if group!=10 else Color("4a1f21"))
		if group not in [0,3,10]:piece(Vector3(s*1.35,0.012,0.9),Vector3(0.075,0.012,depth*1.56),brass)
	if group not in [0,3,10]:piece(Vector3(0,0.007,0.9),Vector3(2.84,0.009,depth*1.56),accent)
	for j in range(-4,5):
		if group not in [0,3,10]:piece(Vector3(0,0.016,0.65+j*0.95),Vector3(0.23,0.009,0.23),linen)
	for j in 5:
		piece(Vector3(0,4.32,(j-2)*depth*0.41),Vector3(2*span,0.24,0.18),trim)
	# Partition the rear into a counter, an open workshop, a gallery or two booths.
	var z_back:=-depth+2.55
	var off:float=[0,-1.28,1.28,0][layout]
	if group in [2,7]:off=0
	if group in [2,7] or layout==3:
		for s in [-1,1]:
			piece(Vector3(3*s,1.5,z_back),Vector3(0.24,3,3.8),accent,true)
			piece(Vector3(s*1.7,0.35,z_back-1),Vector3(2.1,0.7,1),ink,true)
	else:
		piece(Vector3(off,0.54,z_back),Vector3(5,1.08,1.12),trim,true)
		piece(Vector3(off,1.12,z_back),Vector3(5.18,0.12,1.25),linen)
		for j in 9:piece(Vector3(off+0.53*(j-4),0.56,z_back+0.57),Vector3(0.42,0.79,0.04),accent)
	if i>=35:
		trade_display(i)
	elif private_flat:
		apartment(z_back)
	else:
		for s in [-1,1]:
			for j in range(2+layout%2):
				var p:=Vector3(s*(span-1.72-0.34*((j+layout)%2)),0,(-1.6+j*(3.25 if layout%2 else 4.5)))
				station(p,s,i+j)
	for j in [-1,0,1]:
		var p:=Vector3(j*2.85,3.54,-1.9 if group!=10 else 2.4)
		city.cylinder(self,0.021,0.021,0.89,p+Vector3.UP*0.44,brass)
		city.cylinder(self,0.12,0.44,0.36,p,accent)
		city.oval(self,p-Vector3.UP*0.16,Vector3(0.26,0.13,0.26),linen)
	if i<35:signature_space(z_back)
	city.bake_parts(self,65)
	for s in [-1,1]:
		var light:=OmniLight3D.new()
		add_child(light)
		light.position=Vector3(s*1.2,3.2,s*2.8)
		light.omni_range=10
		light.light_energy=2.4
		light.light_color=Color("ff6a50") if group==10 else (Color("ffe2b3") if s<0 else Color("ecebff"))
	signboard=Label3D.new()
	add_child(signboard)
	signboard.position=Vector3(0,2.28,z_back)
	signboard.pixel_size=0.0105
	signboard.modulate=Color("ffdf94")
	signboard.outline_size=8
	signboard.font_size=28

func station(p:Vector3,s:int,seed_id:int)->void:
	match group:
		0,3:
			if group==0:
				for side in [-1,1]:
					var seat:=p+Vector3(0,0,side*0.98)
					piece(seat+Vector3.UP*0.25,Vector3(0.76,0.5,0.61),accent,true)
					piece(seat+Vector3(0,0.77,side*0.27),Vector3(0.76,0.65,0.105),trim)
			piece(p+Vector3.UP*0.43,Vector3(1.02,0.86,0.87),trim,true)
			piece(p+Vector3.UP*0.9,Vector3(1.55,0.09,1.47),linen)
			for j in 3:
				var food:=p+Vector3(0.35*(j-1),1.04,0.22*(j%2))
				if group==0:
					city.cylinder(self,0.115,0.085,0.205,food,accent)
					city.cylinder(self,0.093,0.093,0.015,food+Vector3.UP*0.106,Color("3d231b"))
				else:city.oval(self,food,Vector3(0.154,0.122,0.46),Color("d29c50"))
		1,4,6:
			piece(p+Vector3.UP*1.23,Vector3(0.86,2.46,2.38),trim,true)
			for shelf in 4:
				for j in 9:
					var item:=p+Vector3(-s*0.52,0.32+shelf*0.59,(j-4)*0.24)
					var tint:=Color.from_hsv(fmod((j*5+shelf*3+seed_id)*0.137,1),0.52,0.81)
					if group==6:
						tint=Color(["774434","2f554a","b18045","33465a","732930"][(shelf+j*3+seed_id)%5])
						piece(item+Vector3(-s*0.19,0.055,0),Vector3(0.018,0.029,0.196),brass)
					if group==4:city.cylinder(self,0.081,0.091,0.34,item,linen if j%2 else accent)
					else:piece(item,Vector3(0.36,0.31+0.16*absf(sin(j+seed_id)),0.21),tint)
		2,7:
			piece(p+Vector3.UP*0.38,Vector3(1.25,0.76,1.16),ink,true)
			if group==2:
				for j in 3:city.cylinder(self,0.59,0.59,0.27,p+Vector3.UP*(0.9+j*0.28),ink)
			else:
				city.cylinder(self,0.34,0.36,2.06,p+Vector3.UP*1.9,accent)
				for j in 2:city.cylinder(self,0.37,0.37,0.075,p+Vector3.UP*(1.16+j*1.48),linen)
		5:
			piece(p+Vector3.UP*0.29,Vector3(2.18,0.58,2.5),trim,true)
			piece(p+Vector3.UP*0.65,Vector3(2.13,0.19,2.45),linen)
			piece(p+Vector3.UP*0.77,Vector3(2.18,0.08,1.47),accent)
			city.oval(self,p+Vector3(0,0.83,-0.88),Vector3(0.75,0.17,0.32),linen)
		8:
			piece(p+Vector3.UP,Vector3(1.12,2,1.33),ink,true)
			for y in [0.61,1.47]:
				for r in [0.47,0.37,0.15]:
					city.cylinder(self,r,r,0.061,p+Vector3(-s*(0.72-r*0.3),y,0),brass if r!=0.37 else ink).rotation.z=PI/2
		9,10:
			piece(p+Vector3.UP*0.48,Vector3(1.31,0.96,2.11),trim,true)
			if group==9:
				piece(p+Vector3.UP*1.46,Vector3(0.22,0.92,1.36),ink)
				piece(p+Vector3(-s*0.13,1.5,0),Vector3(0.05,0.72,1.15),Color("65a2a3"))
			else:
				for j in 3:
					piece(p+Vector3(0,1,(j-1)*0.65),Vector3(1,0.12,0.54),ink)
					piece(p+Vector3(0,1.07,(j-1)*0.65),Vector3(0.68,0.01,0.43),linen)

func signature_space(back:float)->void:
	match group:
		0,3:
			# Hydraulic tiles, service arch and a real espresso counter.
			for i in range(-7,8):
				for j in range(-9,10):
					if (i+j)%2==0:
						piece(Vector3(i*0.68,0.023,j*0.68),Vector3(0.674,0.008,0.674),linen)
			for side in [-1,1]:
				city.cylinder(self,0.18,0.21,2.4,Vector3(2.62*side,1.2,back),accent)
				city.cylinder(self,0.28,0.2,0.22,Vector3(2.62*side,2.4,back),brass)
			for j in 25:
				var a:float=PI*j/24
				city.box(self,Vector3(0.36,0.31,0.38),Vector3(2.62*cos(a),2.48+1.62*sin(a),back),accent if j%2 else brass).rotation.z=atan2(-1.62*cos(a),2.62*sin(a))
			if layout!=3:
				var base:=Vector3(0,1.2,back)
				piece(base+Vector3(0,0.37,-0.23),Vector3(1.7,0.76,0.4),ink)
				piece(base+Vector3(0,0.69,0.035),Vector3(1.77,0.25,0.7),Color("ab3821"))
				for k in [-1,0,1]:
					city.cylinder(self,0.107,0.067,0.24,base+Vector3(0.48*k,0.46,0.26),brass)
					city.cylinder(self,0.114,0.08,0.18,base+Vector3(0.48*k,0.09,0.26),linen)
		6:
			# Rolling ladder against a wall of labelled catalogue drawers.
			piece(Vector3(0,1.84,-depth+0.32),Vector3(8.7,3.68,0.44),trim,true)
			for i in range(-5,6):
				for j in 9:
					var centre:=Vector3(i*0.765,0.37+j*0.38,-depth+0.58)
					piece(centre,Vector3(0.72,0.34,0.085),Color("94613e").darkened((j+i+6)%3*0.073))
					piece(centre+Vector3(0,0.034,0.05),Vector3(0.34,0.115,0.025),linen)
					piece(centre+Vector3(0,-0.081,0.09),Vector3(0.17,0.034,0.1),brass)
			for i in [-1,1]:
				city.box(self,Vector3(0.09,3.71,0.09),Vector3(1.71+0.39*i,1.85,-depth+1.12),ink).rotation.x=-0.2
			for i in 11:
				piece(Vector3(1.71,0.21+i*0.31,-depth+1.45-0.063*i),Vector3(0.78,0.055,0.12),brass)
		10:
			# Contact prints clipped to the drying wires.
			for j in 2:
				var anchor:=Vector3(0,3.28+0.38*j,0.6-3.1*j)
				piece(anchor,Vector3(span*2,0.018,0.026),ink)
				for k in range(-5,6):
					var p:=anchor+Vector3(k*0.87,0,0)
					var print_h:=0.68 if (k+j)%2==0 else 0.94
					var card:=p-Vector3.UP*print_h*0.5
					piece(card,Vector3(0.68,print_h,0.015),linen)
					piece(card+Vector3(0,0,0.014),Vector3(0.57,print_h-0.14,0.013),Color("564750"))
					for tower in 4:
						var ht:=0.13+0.23*absf(sin(tower+k*j))
						piece(p+Vector3(tower*0.13-0.2,-print_h+0.08+ht*0.5,0.027),Vector3(0.13,ht,0.012),ink)
					piece(p+Vector3(0,0,0.039),Vector3(0.068,0.18,0.064),brass)

func apartment(back:float)->void:
	station(Vector3(-4.3,0,-0.6),-1,14)
	# Writing desk, drawer and three framed prints.
	piece(Vector3(0,0.42,back+0.65),Vector3(2.5,0.84,0.85),trim,true)
	piece(Vector3(0,0.88,back+0.65),Vector3(2.62,0.09,0.94),ink)
	piece(Vector3(0,0.63,back+1.09),Vector3(1.34,0.29,0.04),accent)
	piece(Vector3(0,0.64,back+1.13),Vector3(0.25,0.04,0.07),brass)
	for i in [-1,0,1]:
		var p:=Vector3(i*0.52,1.18,back+0.53)
		piece(p,Vector3(0.43,0.52,0.06),brass)
		piece(p+Vector3.BACK*0.04,Vector3(0.37,0.46,0.02),linen)
		piece(p+Vector3.BACK*0.06,Vector3(0.29,0.33,0.02),Color("385464"))
		city.cylinder(self,0.07,0.07,0.02,p+Vector3(0,0.06,0.08),linen).rotation.x=PI/2
	# Wardrobe and reading sofa leave the central aisle free.
	piece(Vector3(5,1.21,-1.7),Vector3(1.18,2.42,2.45),trim,true)
	for side in [-1,1]:
		piece(Vector3(4.38,1.22,-1.7+side*0.58),Vector3(0.09,2.18,1.1),accent)
		piece(Vector3(4.29,1.24,-1.7+side*0.17),Vector3(0.09,0.29,0.045),brass)
		piece(Vector3(4.2,0.47,2.35+side*0.65),Vector3(1.3,0.32,1.26),Color("34655d"))
	piece(Vector3(4.2,0.2,2.35),Vector3(1.36,0.4,2.7),trim,true)
	piece(Vector3(4.78,0.82,2.35),Vector3(0.27,0.8,2.7),Color("214d4a"))

func trade_display(i:int)->void:
	# Leave the centre aisle and entrance free. Static props join the room mesh.
	for side in [-1,1]:
		var x:float=side*(span-1.08)
		if i==35:
			piece(Vector3(x,0.84,0),Vector3(1,1.68,5),trim,true)
			for row in 4:
				var y:=0.42+row*0.43
				piece(Vector3(x-side*0.63,y,0),Vector3(0.52,0.06,5),linen)
				for k in 13:
					var item:=Vector3(x-side*0.68,y+0.17,k*0.37-2.22)
					piece(item,Vector3(0.23,0.28,0.24),Color(["bf513a","d7a540","578268","40708a"][(row+k)%4]))
					piece(item,Vector3(0.24,0.078,0.25),linen)
		elif i==36:
			for z in [-1.6,2.1]:
				var p:=Vector3(x-side*0.85,0,z)
				piece(p+Vector3.UP*0.4,Vector3(0.25,0.8,0.25),ink,true)
				city.cylinder(self,0.8,0.8,0.09,p+Vector3.UP*0.82,trim)
				for d in [-1,1]:
					piece(p+Vector3(0,0.25,d*0.91),Vector3(0.5,0.5,0.5),accent,true)
					city.cylinder(self,0.09,0.06,0.16,p+Vector3(0,0.95,d*0.41),linen)
		elif i==37:
			piece(Vector3(x,0.55,0),Vector3(1.3,1.1,4),Color("ad4130"),true)
			for j in 6:
				piece(Vector3(x-side*0.67,0.16+j*0.16,0),Vector3(0.06,0.035,3.8),brass)
			for j in 4:city.cylinder(self,0.42,0.42,0.23,Vector3(x,1.24+j*0.25,-1),ink)
		else:
			var car:=StaticBody3D.new()
			add_child(car)
			car.position=Vector3(side*3.1,0.05,0.8)
			preload("res://fleet.gd").build(city,car,0 if side<0 else 10,false)
			piece(car.position-Vector3.UP*0.025,Vector3(2.7,0.08,5.6),ink)

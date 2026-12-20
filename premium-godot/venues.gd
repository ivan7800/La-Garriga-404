extends Node3D
# Small instanced rooms outside the district, accessed through marked street entrances.
const SITES:=[Vector3(57,0,-120),Vector3(-420,0,-183),Vector3(-546,0,644)]
const NAMES:=["Cafè de l'Estació","Botiga del Congost","Servei del Polígon"]
const SERVICES:=["Café · Esprint mejorado durante 2 min","Cambiar chaqueta","Repostar y reparar"]
const ROOM:=Vector3(500,0,500)
var game:Node3D
var inside:=-1
var last:=Vector3.ZERO
var heading:=0.0
var boost:=0.0
var coat:=0
var panels:Array[Label3D]=[]
var title:Label3D
var fuel:=100.0
var sets:Array[Node3D]=[]
const HOURS:=[[6,23],[9,21],[0,24]]
func is_open(i:int)->bool:
	return game.climate.hour>=HOURS[i][0] and game.climate.hour<HOURS[i][1]
func furnish()->void:
	for i in 3:
		var set_root:=Node3D.new()
		add_child(set_root)
		set_root.position=ROOM
		sets.append(set_root)
		set_root.hide()
		for side in [-1,1]:
			for j in 3:
				var p:=Vector3(3.35*side,0,2.4*j-1.6)
				if i==0:
					game.city.cylinder(set_root,0.64,0.64,0.12,p+Vector3.UP*0.86,Color("d69357"))
					game.city.cylinder(set_root,0.09,0.14,0.85,p+Vector3.UP*0.42,Color("312733"))
					game.city.cylinder(set_root,0.09,0.07,0.19,p+Vector3.UP*1.03,Color("ffefdd"))
				elif i==1:
					game.city.cylinder(set_root,0.22,0.26,1.05,p+Vector3.UP*0.52,Color("312937"))
					game.city.box(set_root,Vector3(0.65,0.85,0.33),p+Vector3.UP*1.37,Color(["355770","b75c39","758345"][j]))
				else:
					for k in range(j+1):game.city.cylinder(set_root,0.48,0.48,0.27,p+Vector3.UP*(0.14+k*0.3),Color("202226"))


func label(where:Vector3,message:String)->Label3D:
	var text:=Label3D.new()
	add_child(text)
	text.text=message
	text.position=where
	text.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	text.pixel_size=0.018
	text.visibility_range_end=45
	text.modulate=Color("f9dc89")
	return text

func block(where:Vector3,dimensions:Vector3,tint:Color)->void:
	var body:=StaticBody3D.new()
	add_child(body)
	body.position=ROOM+where
	var shape:=BoxShape3D.new()
	shape.size=dimensions
	game.city.attach_shape(body,shape,Vector3.ZERO)
	game.city.box(body,dimensions,Vector3.ZERO,tint)

func setup(owner_game:Node3D)->void:
	game=owner_game
	furnish()
	for i in 3:
		panels.append(label(SITES[i]+Vector3.UP*2.7,NAMES[i]+"  /  H"))
		game.city.cylinder(self,0.65,0.65,0.04,SITES[i]+Vector3.UP*0.09,Color("53dfcb"))
	var pump:Vector3=SITES[2]+Vector3.RIGHT*2
	game.city.box(self,Vector3(0.9,1.9,0.75),pump+Vector3.UP,Color("ca4c35"))
	game.city.box(self,Vector3(0.72,0.55,0.79),pump+Vector3.UP*1.35,Color("192739"))
	game.city.box(self,Vector3(5,0.25,4),pump+Vector3.UP*3.4,Color("cd5336"))
	block(Vector3(0,-0.1,0),Vector3(12,0.2,14),Color("ad8765"))
	for side in [-1,1]:
		block(Vector3(side*6,2.4,0),Vector3(0.2,4.8,14),Color("42736b"))
		block(Vector3(0,2.4,side*7),Vector3(12,4.8,0.2),Color("e9cfab"))
		for shelf in 4:
			game.city.box(self,Vector3(0.8,0.12,8),ROOM+Vector3(side*5.45,0.65+shelf*0.8,-1),Color("55382e"))
			for j in 10:
				game.city.box(self,Vector3(0.48,0.4,0.5),ROOM+Vector3(side*5.45,0.92+shelf*0.8,-4.5+j*0.76),Color("e0a547") if j%2 else Color("af5140"))
	block(Vector3(0,0.62,-3),Vector3(7,1.24,1.2),Color("64483d"))
	game.city.box(self,Vector3(7.2,0.15,1.4),ROOM+Vector3(0,1.29,-3),Color("e9bb80"))
	title=label(ROOM+Vector3(0,2.35,-3),"")
	var light:=OmniLight3D.new()
	add_child(light)
	light.position=ROOM+Vector3.UP*3.6
	light.omni_range=13
	light.light_energy=2.2
	light.light_color=Color("ffe3bc")

func nearby()->int:
	for i in 3:
		if game.active_position().distance_to(SITES[i])<6:return i
	return -1

func leave()->void:
	if inside<0:return
	sets[inside].hide()
	inside=-1
	game.character.position=last
	game.character.velocity=Vector3.ZERO
	game.yaw=heading
	game.update_camera(1)

func visit()->void:
	if inside>=0:
		leave()
		return
	var i:=nearby()
	if i<0 or game.patrol.level:return
	if not is_open(i):
		game.note(game.campaign.tr2("Cerrado","Tancat")+"  ·  %02d–%02d"%HOURS[i])
		return
	if game.driving:
		if i==2 and absf(game.car_speed)<0.6:service(i)
		else:game.note("Baja del coche para entrar")
		return
	inside=i
	sets[i].show()
	last=game.character.position
	heading=game.yaw
	game.character.position=ROOM+Vector3(0,0,1)
	game.character.velocity=Vector3.ZERO
	game.yaw=0
	title.text=NAMES[i]+"\n"+SERVICES[i]
	game.update_camera(1)

func service(i:int)->void:
	if i==0:boost=120
	elif i==1:
		coat=(coat+1)%3
		game.jacket.material_override.albedo_color=Color(["384f54","b73c2a","264177"][coat])
	else:
		fuel=100
		game.car.set_meta("damage",0)
	game.note(SERVICES[i]+" · Gratis")

func tick(dt:float)->void:
	boost=maxf(0,boost-dt)
	if game.driving and game.vehicle_kind!=6:fuel=maxf(0,fuel-absf(game.car_speed)*dt/80)

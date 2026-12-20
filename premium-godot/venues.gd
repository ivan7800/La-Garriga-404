extends Node3D
# Small instanced rooms outside the district, accessed through marked street entrances.
const SITES:=[Vector3(57,0,-120),Vector3(-420,0,-183),Vector3(-546,0,644),Vector3(-9.55,0,-62.19),Vector3(-140.19,0,47.53),Vector3(-293.86,0,396.51),Vector3(19.5,0,-51.12),Vector3(-113.11,0,-314.18),Vector3(-60.63,0,-146.05),Vector3(-221.28,0,-9.2),Vector3(-90.25,0,172.86),Vector3(-3.91,0,39.01),Vector3(-47.82,0,-237.1),Vector3(-270.64,0,169.66),Vector3(-372.08,0,403.09),Vector3(-128.9,0,-198.97),Vector3(-211.89,0,-400.24),Vector3(-388.35,0,-168.92),Vector3(-56.65,0,306.58),Vector3(-68.8,0,43.49),Vector3(-191.5,0,-234.71),Vector3(-161.24,0,402.32),Vector3(-400.75,0,124.35),Vector3(-70.59,0,-28.95),Vector3(-126.92,0,-263.12),Vector3(-260.57,0,-188.24),Vector3(-279.62,0,272.77),Vector3(-51.85,0,156.73),Vector3(-188.55,0,-270.71),Vector3(-235.52,0,118.06),Vector3(-51.39,0,398.41),Vector3(-131.54,0,112.95),Vector3(-218.71,0,-428.49),Vector3(-432.28,0,394.4),Vector3(-102.34,0,-351.56)]
const NAMES:=["Cafè de l'Estació","Botiga del Congost","Servei del Polígon","Forn del Silenci", "Can Mel", "La Figuera", "La Tassa Blava", "Farmàcia del Nord", "La Creu Verda", "Dispensari del Riu", "Consultori Sud", "Hostal dels Pins", "Pensió Marina", "Les Voltes", "Casa del Pont", "Sala de Lectura", "Arxiu del Nord", "Ateneu", "Llibreria de la Riera", "Gimnàs Roca", "Club Atlètic", "Centre Esportiu", "Sala Cims", "Discos de Vinil", "Estudi del Vallès", "Ràdio Riu", "El Tocadiscos", "Caixa de la Plaça", "Caixa Calàbria", "Caixa del Centre", "Caixa Sud", "Estudi de Banys", "Taller del Vidre", "Obrador de Paper", "Sala Fosca"]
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
	return i>=3 or (game.climate.hour>=HOURS[i][0] and game.climate.hour<HOURS[i][1])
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
	sets.resize(SITES.size())
	for i in SITES.size():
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
	for i in SITES.size():
		if game.active_position().distance_to(SITES[i])<6:return i
	return -1

func leave()->void:
	if inside<0:return
	sets[inside].hide()
	if inside>=3:
		sets[inside].queue_free()
		sets[inside]=null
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
	if i>=3:decorate(i)
	sets[i].show()
	last=game.character.position
	heading=game.yaw
	game.character.position=ROOM+Vector3(0,0,1)
	game.character.velocity=Vector3.ZERO
	game.yaw=0
	title.text=NAMES[i]+"\n"+description(i)
	if i in range(15,23):title.text+=game.campaign.tr2("  ·  J Reto","  ·  J Repte")
	game.update_camera(1)

func service(i:int)->void:
	if i>=3:
		use_extra(i)
		return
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

const EXTRA:=["Merienda · 15 CR","Curas · 45 CR","Dormir 6 horas · 65 CR","Leer el archivo","Entrenar · 25 CR","Escuchar emisora","Cuenta bancaria","Buscar negativo"]
const EXTRA_CA:=["Berenar · 15 CR","Cures · 45 CR","Dormir 6 hores · 65 CR","Llegir l’arxiu","Entrenar · 25 CR","Escoltar emissora","Compte bancari","Buscar negatiu"]
const FILES:=["Las campanas sonaron bajo el agua. La foto está en Banys.","El reflejo carece de torre. Mira el cristal de Calàbria.","En la orilla faltan cuatro sombras. Busca en el obrador.","La última copia se revela a oscuras. Ve a Sala Fosca."]
const FILES_CA:=["Les campanes van sonar sota l’aigua. La foto és a Banys.","Al reflex hi falta la torre. Mira el vidre de Calàbria.","A la riba falten quatre ombres. Busca a l’obrador.","La darrera còpia es revela a les fosques. Ves a Sala Fosca."]
func description(i:int)->String:
	if i<3:return SERVICES[i]
	return (EXTRA_CA if game.campaign.ca else EXTRA)[(i-3)/4]
func decorate(i:int)->void:
	var root:=Node3D.new()
	add_child(root)
	sets[i]=root
	root.position=ROOM
	var kind:=(i-3)/4
	var color:=Color.from_hsv(fmod(i*0.19,1),0.49,0.77)
	var wood:=Color("614634")
	var cream:=Color("f7e7c7")
	var dark:=Color("222837")
	var c:Node3D=game.city
	c.box(root,Vector3(10,0.016,10),Vector3.UP*0.01,color.darkened(0.52))
	for side in [-1,1]:
		var p:=Vector3(side*(3.25+0.28*(kind%3)),0,0.2+0.52*((i+side+2)%4))
		if kind in [0,2,5,7] and side==1:p.z=3.55
		var rack:=StaticBody3D.new()
		root.add_child(rack)
		rack.position=p
		if kind in [0,2,5,7] and side==1:rack.rotation.y=PI/2
		elif kind in [1,6]:rack.rotation.y=side*0.22
		var backing:=Vector3(side*3.95,2.4,-5.7)
		c.box(root,Vector3(3.65,4.7,0.12),backing,color.darkened(0.35))
		for q in 5:
			var slat:=backing+Vector3((q-2)*0.62,0,0.16)
			if kind in [2,3,7]:c.box(root,Vector3(0.13,4.55,0.17),slat,wood)
			else:c.box(root,Vector3(0.46,0.94+0.54*sin(q+kind),0.17),slat,cream)
		if kind==4:
			c.cylinder(root,0.35,0.35,1.68,Vector3(side*2.35,1.55,4.1),Color("8b3229"))
			c.cylinder(root,0.035,0.035,2.12,Vector3(side*2.35,3.43,4.1),dark)
		if kind==2:
			c.box(root,Vector3(2.15,0.48,2.9),Vector3(side*3.2,0.25,-0.98 if side==1 else 4.9),cream)
		var shape:=BoxShape3D.new()
		shape.size=Vector3(1.5,1.3,4)
		c.attach_shape(rack,shape,Vector3.UP*0.65)
		match kind:
			0,3:
				c.box(root,Vector3(1.5,0.85,4),p+Vector3.UP*0.45,wood)
				for k in 6:
					var item:=p+Vector3(0,0.95,k*0.6-1.45)
					if kind==0:c.cylinder(root,0.23,0.29,0.16,item,Color("d89b55"))
					else:c.box(root,Vector3(0.56,0.13,0.39),item,color.lightened(k*0.08))
			1,2:
				c.box(root,Vector3(1.6,0.58,3.8),p+Vector3.UP*0.31,cream)
				c.box(root,Vector3(1.62,0.14,2.4),p+Vector3(0,0.66,0.6),color)
				c.box(root,Vector3(1.12,0.24,0.65),p+Vector3(0,0.71,-1.34),cream)
				if kind==1:
					for size in [Vector3(1.2,0.32,0.22),Vector3(0.32,1.2,0.22)]:c.box(root,size,p+Vector3(0,1.55,-1.92),Color("cc4d4a"))
			4,5:
				for k in [-1,1]:
					var item:=p+Vector3(0,0.77,k*1.17)
					c.box(root,Vector3(1.1,1.55,1.08),item,dark)
					for h in [-0.29,0.29]:
						var disc:Node3D=c.cylinder(root,0.27,0.27,0.14,item+Vector3(-side*0.56,h,0),color)
						disc.rotation.z=PI/2
					if kind==4:c.cylinder(root,0.05,0.05,1.5,item+Vector3.UP*0.89,cream).rotation.z=PI/2
			6,7:
				c.box(root,Vector3(1.5,1.03,4),p+Vector3.UP*0.52,wood)
				for k in [-1,1]:
					var desk:=p+Vector3(0,1.59,k)
					c.box(root,Vector3(0.15,0.96,1.45),desk,dark)
					c.box(root,Vector3(0.18,0.79,1.32),desk,color if kind==6 else Color("8c3433"))
func use_extra(i:int)->void:
	var c=game.campaign
	var kind:=(i-3)/4
	var price:int=[15,45,65,0,25,0,0,0][kind]
	if c.money()<price:
		game.note(c.tr2("Saldo insuficiente","Saldo insuficient"))
		return
	c.cash-=price
	match kind:
		0:boost=175
		1:c.health=100
		2:
			game.climate.hour=fposmod(game.climate.hour+6,24)
			c.health=100
			c.energy=100
		3:
			c.tell((FILES_CA if c.ca else FILES)[i-15])
			return
		4:
			c.energy=100
			boost=250
		5:
			c.station=(c.station+1)%6
			c.radio=true
			game.ambience.select_station(c.station)
		6:
			game.menu.open("services")
			return
		7:
			var bit:=1<<(i-31)
			if c.negatives & bit:
				c.tell(c.tr2("Ya tienes este negativo.","Ja tens aquest negatiu."))
				return
			c.negatives|=bit
			c.cash+=800 if c.negatives==15 else 80
			c.tell(c.tr2("El quinto reflejo era el tuyo. +800 CR","El cinquè reflex era el teu. +800 CR") if c.negatives==15 else c.tr2("Negativo recuperado · +80 CR","Negatiu recuperat · +80 CR"))
	c.save()
	game.note(description(i))

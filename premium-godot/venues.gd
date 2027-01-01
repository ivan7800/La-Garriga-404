extends Node3D
# Small instanced rooms outside the district, accessed through marked street entrances.
const SITES:=[Vector3(57,0,-120),Vector3(-420,0,-183),Vector3(-546,0,644),Vector3(-9.55,0,-62.19),Vector3(-140.19,0,47.53),Vector3(-293.86,0,396.51),Vector3(19.5,0,-51.12),Vector3(-113.11,0,-314.18),Vector3(-60.63,0,-146.05),Vector3(-221.28,0,-9.2),Vector3(-90.25,0,172.86),Vector3(-3.91,0,39.01),Vector3(-47.82,0,-237.1),Vector3(-270.64,0,169.66),Vector3(-372.08,0,403.09),Vector3(-128.9,0,-198.97),Vector3(-211.89,0,-400.24),Vector3(-388.35,0,-168.92),Vector3(-56.65,0,306.58),Vector3(-68.8,0,43.49),Vector3(-191.5,0,-234.71),Vector3(-161.24,0,402.32),Vector3(-400.75,0,124.35),Vector3(-70.59,0,-28.95),Vector3(-126.92,0,-263.12),Vector3(-260.57,0,-188.24),Vector3(-279.62,0,272.77),Vector3(-51.85,0,156.73),Vector3(-188.55,0,-270.71),Vector3(-235.52,0,118.06),Vector3(-51.39,0,398.41),Vector3(-131.54,0,112.95),Vector3(-218.71,0,-428.49),Vector3(-432.28,0,394.4),Vector3(-102.34,0,-351.56),Vector3(-36,0,38),Vector3(-58,0,-35),Vector3(40,0,-58),Vector3(40,0,34)]
const NAMES:=["Cafè de l'Estació","Botiga del Congost","Servei del Polígon","Forn del Silenci", "Can Mel", "La Figuera", "La Tassa Blava", "Farmàcia del Nord", "La Creu Verda", "Dispensari del Riu", "Consultori Sud", "Hostal dels Pins", "Pensió Marina", "Les Voltes", "Casa del Pont", "Sala de Lectura", "Arxiu del Nord", "Ateneu", "Llibreria de la Riera", "Gimnàs Roca", "Club Atlètic", "Centre Esportiu", "Sala Cims", "Discos de Vinil", "Estudi del Vallès", "Ràdio Riu", "El Tocadiscos", "Caixa de la Plaça", "Caixa Calàbria", "Caixa del Centre", "Caixa Sud", "Estudi de Banys", "Taller del Vidre", "Obrador de Paper", "Sala Fosca","Mercat de Caselles","Bar del Silenci","Taller del Vallès","Motors del Passeig"]
const TRADE_HOURS:=[[7,22],[6,24],[8,21],[9,21]]
var circuit:=-1
var last_hour:=-1

func hours_text(i:int)->String:
	if i<35:return ""
	return "  ·  %02d–%02d h"%TRADE_HOURS[i-35]

func stamp(i:int)->void:
	if circuit!=i or game.campaign.mode!=3 or game.menu.pinned!=20+i:return
	circuit+=1
	if circuit==39:
		circuit=-1
		game.menu.pinned=-1
		game.campaign.cash+=180
		game.campaign.save()
		game.note(game.campaign.tr2("Ruta completada · +180 CR","Ruta completada · +180 CR"))
	else:
		game.menu.pinned=20+circuit
		game.note("%d / 4   ·   "%(i-34)+NAMES[circuit])

func trade(i:int)->void:
	var c=game.campaign
	match i:
		35:
			game.note(c.tr2("Botiquín comprado","Farmaciola comprada") if c.buy(0) else c.tr2("Saldo insuficiente","Saldo insuficient"))
		36:
			if c.money()<20:
				game.note(c.tr2("Saldo insuficiente","Saldo insuficient"))
				return
			c.cash-=20
			game.sim.recover(36)
			c.energy=100
			boost=180
			c.save()
			game.note(c.tr2("Energía recuperada · 3 min","Energia recuperada · 3 min"))
		37:game.menu.open("services")
		38:game.menu.garage_page(0)

const SERVICES:=["Café · Esprint mejorado durante 2 min","Cambiar chaqueta","Repostar y reparar"]
const Atelier=preload("res://atelier.gd")
func address(index:int)->Vector3:
	return Vector3(700+(index%7)*36,0,500+(index/7)*38)
var game:Node3D
var inside:=-1
var at_home:=false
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
	if i>=35:
		var times:Array=TRADE_HOURS[i-35]
		return game.climate.hour>=times[0] and game.climate.hour<times[1]
	return i>=3 or (game.climate.hour>=HOURS[i][0] and game.climate.hour<HOURS[i][1])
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

func setup(owner_game:Node3D)->void:
	game=owner_game
	label(game.town.NORTH+Vector3.UP*2.7,"Tren · Nord / J")
	sets.resize(SITES.size())
	for i in SITES.size():
		panels.append(label(SITES[i]+Vector3.UP*2.7,NAMES[i]+(" · Bus" if i in game.town.STOPS else "")+(" · Tren" if i==0 else "")+"  /  H"))
		game.city.cylinder(self,0.65,0.65,0.04,SITES[i]+Vector3.UP*0.09,Color("53dfcb"))
	var pump:Vector3=SITES[2]+Vector3.RIGHT*2
	game.city.box(self,Vector3(0.9,1.9,0.75),pump+Vector3.UP,Color("ca4c35"))
	game.city.box(self,Vector3(0.72,0.55,0.79),pump+Vector3.UP*1.35,Color("192739"))
	game.city.box(self,Vector3(5,0.25,4),pump+Vector3.UP*3.4,Color("cd5336"))
func nearby()->int:
	for i in SITES.size():
		if game.active_position().distance_to(SITES[i])<6:return i
	return -1

func leave()->void:
	if inside<0:return
	sets[inside].free()
	sets[inside]=null
	title=null
	inside=-1
	at_home=false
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
		game.note(game.campaign.tr2("Cerrado","Tancat")+(hours_text(i) if i>=35 else "  ·  %02d–%02d"%HOURS[i]))
		return
	if game.driving:
		if i==2 and absf(game.car_speed)<0.6:service(i)
		else:game.note("Baja del coche para entrar")
		return
	inside=i
	var room:=Atelier.new()
	room.position=address(i)
	add_child(room)
	if i==11 and (game.town.home or (game.sim.active(1) and game.sim.d.rent==1)):
		room.trim=Color(["77462f","284957","364d38"][game.town.decor])
		room.linen=Color(["f2ddad","b9dbe1","dae4ad"][game.town.decor])
	room.install(game.city,i,i==11 and (game.town.home or (game.sim.active(1) and game.sim.d.rent==1)))
	if i==11 and (game.town.home or game.sim.d.rent):game.sim.furnish(room)
	sets[i]=room
	if i==35:
		game.sim.display_stall(room)
		if game.sim.active(1):game.sim.shelves(room)
	if i>=35:
		stamp(i)
		var clerk:Node3D=game.campaign.actor(room.accent)
		clerk.reparent(room,false)
		clerk.position=Vector3(0,0,-room.depth+1.6)
		clerk.rotation.y=PI
		clerk.show()
		if game.climate.hour>=10 and game.climate.hour<20:
			var guest:Node3D=game.campaign.actor(Color("795345"))
			guest.reparent(room,false)
			guest.position=Vector3(-1.35,0,-1.7)
			guest.rotation.y=0.36
			guest.show()
			var idle:=guest.create_tween().set_loops()
			idle.tween_property(guest,"rotation:y",-0.5,2.4)
			idle.tween_property(guest,"rotation:y",0.36,3.2)
	title=room.signboard
	last=game.character.position
	heading=game.yaw
	game.character.position=address(i)+Vector3(0,0,1)
	game.character.velocity=Vector3.ZERO
	game.yaw=0
	title.text=NAMES[i]+"\n"+description(i)
	if i in [0,36]:title.text+=game.campaign.tr2("  ·  J Recreativa","  ·  J Recreativa")
	if game.campaign.echoes.at(i)>=0:title.text+="  ·  J Ecos"
	if i in range(15,27) or i in range(31,35):title.text+=game.campaign.tr2("  ·  J Reto","  ·  J Repte")
	game.update_camera(1)

func enter_flat()->void:
	if inside!=14 or at_home or game.campaign.pont_step!=4:return
	sets[14].free()
	var room:=Atelier.new()
	room.position=address(14)
	add_child(room)
	room.install(game.city,14,true)
	sets[14]=room
	title=room.signboard
	title.text=game.campaign.tr2("Mi casa · El cuarto del puente","Casa meva · La cambra del pont")
	at_home=true
	game.character.position=room.position+Vector3(0,0,1)
	game.character.velocity=Vector3.ZERO
	game.yaw=0
	game.update_camera(1)

func service(i:int)->void:
	if at_home:
		game.menu.open("pont")
		return
	if i==11 and (game.town.home or (game.sim.active(1) and game.sim.d.rent==1)):
		var old:Array=game.sim.before()
		var energy:float=game.campaign.energy
		var health:int=game.campaign.health
		game.sim.pass_time(6)
		game.sim.recover(i)
		game.campaign.energy=100
		game.campaign.health=100
		if game.campaign.save():game.note(description(i))
		else:
			game.sim.rollback(old)
			game.campaign.energy=energy
			game.campaign.health=health
			game.note(game.campaign.tr2("No se pudo guardar el descanso.","No s’ha pogut desar el descans."))
		return
	if i>=35:
		trade(i)
		return
	if i>=3:
		use_extra(i)
		return
	if i==0:
		boost=120
		game.sim.recover(0)
	elif i==1:
		coat=(coat+1)%3
		game.jacket.material_override.albedo_color=Color(["384f54","b73c2a","264177"][coat])
	else:
		fuel=100
		game.condition.repair(game.car)
		if game.sim.active(2):
			game.sim.road.wash()
			game.campaign.save()
	game.note(SERVICES[i]+" · Gratis")

func tick(dt:float)->void:
	if last_hour!=int(game.climate.hour):
		last_hour=int(game.climate.hour)
		for i in range(35,SITES.size()):
			panels[i].text=NAMES[i]+hours_text(i)
			panels[i].modulate=Color("82ebc3") if is_open(i) else Color("e49d84")
	boost=maxf(0,boost-dt)
	if game.driving and game.vehicle_kind!=6:fuel=maxf(0,fuel-(game.sim.road.fuel_cost(dt) if game.sim.active(2) else absf(game.car_speed)*dt/80))

const EXTRA:=["Merienda · 15 CR","Curas · 45 CR","Dormir 6 horas · 65 CR","Leer el archivo","Entrenar · 25 CR","Escuchar emisora","Cuenta bancaria","Buscar negativo"]
const EXTRA_CA:=["Berenar · 15 CR","Cures · 45 CR","Dormir 6 hores · 65 CR","Llegir l’arxiu","Entrenar · 25 CR","Escoltar emissora","Compte bancari","Buscar negatiu"]
const FILES:=["Las campanas sonaron bajo el agua. La foto está en Banys.","El reflejo carece de torre. Mira el cristal de Calàbria.","En la orilla faltan cuatro sombras. Busca en el obrador.","La última copia se revela a oscuras. Ve a Sala Fosca."]
const FILES_CA:=["Les campanes van sonar sota l’aigua. La foto és a Banys.","Al reflex hi falta la torre. Mira el vidre de Calàbria.","A la riba falten quatre ombres. Busca a l’obrador.","La darrera còpia es revela a les fosques. Ves a Sala Fosca."]
func description(i:int)->String:
	if i==11 and (game.town.home or (game.sim.active(1) and game.sim.d.rent==1)):return game.campaign.tr2("Mi estudio · Dormir gratis","El meu estudi · Dormir gratis")
	if i>=35:
		return game.campaign.tr2(["Botiquín · 90 CR","Energía y esprint · 20 CR","Mejoras del vehículo","Catálogo · 25 vehículos"][i-35],["Farmaciola · 90 CR","Energia i esprint · 20 CR","Millores del vehicle","Catàleg · 25 vehicles"][i-35])
	if i<3:return SERVICES[i]
	var kind:=(i-3)/4
	var text:String=(EXTRA_CA if game.campaign.ca else EXTRA)[kind]
	if kind in [0,1,2,4] and game.campaign.echoes.resolved & ~game.campaign.echoes.printed:
		text=text.split(" · ")[0]+" · %d CR"%fee(kind)
	return text
func fee(kind:int)->int:
	var price:int=[15,45,65,0,25,0,0,0][kind]
	if game.campaign.echoes.resolved & ~game.campaign.echoes.printed:price=roundi(price*0.75)
	return price
func use_extra(i:int)->void:
	var c=game.campaign
	var kind:=(i-3)/4
	var price:=fee(kind)
	if c.money()<price:
		game.note(c.tr2("Saldo insuficiente","Saldo insuficient"))
		return
	var previous:Array=game.sim.before()
	var old_energy:float=c.energy
	var old_health:int=c.health
	var old_negatives:int=c.negatives
	var old_boost:float=boost
	c.cash-=price
	match kind:
		0:
			boost=175
			c.energy=100
		1:c.health=100
		2:
			game.sim.pass_time(6)
			c.health=100
			c.energy=100
		3:
			c.tell((FILES_CA if c.ca else FILES)[i-15])
			return
		4:
			c.energy=100
			boost=250
		5:
			game.menu.open_radio("phone")
			return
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
	game.sim.recover(i)
	if c.save():game.note(description(i))
	else:
		game.sim.rollback(previous)
		c.energy=old_energy
		c.health=old_health
		c.negatives=old_negatives
		boost=old_boost
		game.note(c.tr2("No se pudo guardar el servicio.","No s’ha pogut desar el servei."))

extends RefCounted
# Optional activities use the same validated two-slot save as the campaign.
var g:Node3D
var tyres:=false
var stamps:=0
var fines:=0
var best:=0
var contact:=0
var express:=true
var crossing:=-1
var warning:=0.0
const STOPS:=[10,4,5,0,1,3,8,7,6,2,11,9,12]
const GOLD:=Color("eac47a")
const MINT:=Color("99dccc")
func t(es:String,ca:String)->String:return g.campaign.tr2(es,ca)
func snapshot()->Array:return [int(tyres),stamps,fines,best,int(express)]
func restore(data:Variant)->void:
	if data is not Array or data.size()!=5:return
	for i in 5:
		if data[i] is not int or data[i]<0 or data[i]>[1,STOPS.size(),600,9,1][i]:return
	tyres=data[0]==1
	stamps=data[1]
	fines=data[2]
	best=data[3]
	express=data[4]==1

func walk_site()->Dictionary:
	return g.city.data.places[STOPS[mini(stamps,STOPS.size()-1)]]
func walk_point()->Vector3:
	var road:AStar3D=g.patrol.foot
	return road.get_point_position(road.get_closest_point(g.city.point(walk_site().p)))
func walk_goal()->String:
	return "%d/%d · %s · "%[mini(stamps+1,STOPS.size()),STOPS.size(),walk_site().name]+t("A pie","A peu")
func guide()->void:
	if not g.town.available() or stamps>=STOPS.size():return
	g.menu.pinned=100
	g.menu.close()
	g.route()

func tick(dt:float)->void:
	if g.campaign.mode!=3:return
	if g.menu.pinned==100 and stamps<STOPS.size() and not g.driving and g.town.available() and g.character.position.distance_to(walk_point())<7:
		var price:=300 if stamps+1==STOPS.size() else 35
		var place:String=walk_site().name
		stamps+=1
		g.campaign.cash+=price
		if not g.campaign.save():
			g.campaign.cash-=price
			stamps-=1
			g.menu.pinned=-1
			return
		if stamps==STOPS.size():g.menu.pinned=-1
		g.note(place+"  ·  +%d CR"%price)
		g.route()
	warning=maxf(0,warning-dt)
	if not g.driving:
		crossing=-1
		return
	var current:=-1
	for i in g.scenery.CROSSINGS.size():
		if g.car.position.distance_squared_to(g.scenery.CROSSINGS[i])<13:
			current=i
			break
	if current>=0 and crossing!=current and g.scenery.red and absf(g.car_speed)>7 and warning<=0:
		warning=10
		fine(60)
	crossing=current
func fine(amount:int)->void:
	var old:=fines
	fines=mini(600,fines+amount)
	if not g.campaign.save():
		fines=old
		return
	g.note(t("Policía local · Multas","Policia local · Multes")+" %d CR · J"%fines)
func witness(victim:Object)->void:
	for actor in g.population.actors:
		if actor.motor or actor.body==victim or actor.stun>0 or not actor.body.visible:continue
		if actor.body.position.distance_squared_to(victim.position)<225:
			if not g.patrol.level:g.patrol.start(g.car.position,1)
			fine(120)
			return

# Signed costs are applied atomically, including a workshop's uncollected till.
func action(which:String)->void:
	var w=g.town
	var c=g.campaign
	var m=g.menu
	var before:Array=snapshot()
	var property:Array=w.snapshot()
	var cost:=0
	match which:
		"tyres":
			if tyres or g.venues.inside!=37:return
			cost=450
			tyres=true
		"pay":
			cost=fines
			fines=0
		"sell_flat":
			if not w.home or g.venues.inside==11:return
			w.home=false
			w.decor=0
			cost=-1350
		"sell_shop":
			if not w.garage:return
			cost=-1800-w.till
			w.garage=false
			w.till=0
			w.shift=0
		_:return
	if c.money()<cost:
		m.message=t("Saldo insuficiente","Saldo insuficient")
	else:
		c.cash-=cost
		if c.save():
			m.message="%+d CR"%(-cost)
			m.open("estate" if which.begins_with("sell") else "living")
			return
		c.cash+=cost
		m.message=t("Error al guardar","Error en desar")
	w.restore(property)
	restore(before)
	m.open("living")

func page(id:String)->void:
	var m=g.menu
	var w=g.town
	var h:int=int(g.climate.hour)
	var heading:=""
	var body:=""
	var footer:=""
	var back:="living"
	match id:
		"living":
			back="town"
			heading=t("Agenda local","Agenda local")+"  /  %02d h"%h
			m.btn(t("Pasaporte del Vallès","Passaport del Vallès"),m.open.bind("walk40"))
			m.btn(t("Neumáticos de lluvia","Pneumàtics de pluja"),m.open.bind("garage40"))
			if fines:m.btn(t("Pagar multas","Paga multes")+" · %d CR"%fines,action.bind("pay"))
			if g.venues.inside in [0,36]:m.btn(t("Jugar a Señal","Juga a Senyal"),play)
			elif w.available():m.btn(t("Recreativa · GPS","Recreativa · GPS"),m.venue_pin.bind(36))
			if w.available():
				m.btn(t("Centro médico · GPS","Centre mèdic · GPS"),m.venue_pin.bind(10))
				m.btn(t("Banco · GPS","Banc · GPS"),m.venue_pin.bind(27))
				m.btn(t("Gimnasio · GPS","Gimnàs · GPS"),m.venue_pin.bind(19))
			body=t("Café y bar · J para jugar a Señal. Récord %d/9.\n\nEn exploración libre, cruzar en rojo a más de 25 km/h en los tres cruces señalizados cuesta 60 CR. Los testigos pueden avisar a la patrulla.","Cafè i bar · J per jugar a Senyal. Rècord %d/9.\n\nEn exploració lliure, passar en vermell a més de 25 km/h als tres encreuaments senyalitzats costa 60 CR. Els testimonis poden avisar la patrulla.")%best
			footer=t("Activa exploración libre para usar las rutas.","Activa exploració lliure per usar les rutes.") if not w.available() else t("Emergencias · E junto al incidente","Emergències · E al costat de l’incident")
		"walk40":
			heading=t("Pasaporte del Vallès","Passaport del Vallès")+" · %d/%d"%[stamps,STOPS.size()]
			body=t("Consigue un sello al acercarte a pie a cada marca. Cada visita paga 35 CR y la última, 300 CR. El progreso se guarda tras cada visita.","Aconsegueix un segell en acostar-te a peu a cada marca. Cada visita paga 35 CR i l’última, 300 CR. El progrés es desa després de cada visita.")
			if stamps<STOPS.size():
				footer=walk_goal()
				if w.available():m.btn(t("Seguir ruta","Segueix la ruta"),guide)
				else:body+="\n"+t("Sal al exterior en exploración libre.","Surt a l’exterior en exploració lliure.")
			else:footer=t("Colección completa","Col·lecció completa")
		"garage40":
			heading=t("Taller · Lluvia","Taller · Pluja")
			body=t("Mejora el agarre del coche azul en asfalto mojado en exploración libre. Entra a pie en Taller del Vallès y vuelve a esta pantalla.","Millora l’adherència del cotxe blau en asfalt mullat en exploració lliure. Entra a peu a Taller del Vallès i torna a aquesta pantalla.")
			if tyres:footer=t("Instalados","Instal·lats")
			elif g.venues.inside==37:m.btn(t("Instalar · 450 CR","Instal·la · 450 CR"),action.bind("tyres"))
			elif w.available():m.btn("Taller del Vallès · GPS",m.venue_pin.bind(37))
		"neighbour":
			back="town"
			heading=["Núria","Oriol","Mar"][contact]+"  /  "+w.CREWS[contact]
			body=t("¡Otra vez por aquí! ","Un altre cop per aquí! ") if w.rep[contact]>0 else t("¿Buscas trabajo? ","Busques feina? ")
			body+=[t("Al salir del tren siempre hay alguien buscando un taxi.","Quan surt el tren sempre hi ha algú buscant un taxi."),t("Los paquetes salen del hostal. No cambies de coche hasta entregarlos.","Els paquets surten de l’hostal. No canviïs de cotxe fins a lliurar-los."),t("Acaba la asistencia con tu coche y lo dejaré como nuevo.","Acaba l’assistència amb el cotxe i te’l deixaré com nou.")][contact]
			footer=t("Llueve. Pásate por el taller.","Plou. Passa pel taller.") if g.climate.weather==1 else (t("El mercado está abierto.","El mercat és obert.") if g.venues.is_open(35) else t("El mercado abre a las siete.","El mercat obre a les set."))
			m.btn(w.names()[contact]+" · %d CR"%(w.PAY[contact]+mini(100,w.rep[contact]*10)),w.start.bind(contact))
			m.btn("GPS · "+g.venues.NAMES[37 if g.climate.weather==1 else 35],m.venue_pin.bind(37 if g.climate.weather==1 else 35))
			m.btn(t("Preguntar por la zona","Pregunta per la zona"),m.open.bind("walk40"))
		"sell_flat","sell_shop":
			back="estate"
			heading=t("Confirmar venta","Confirma la venda")
			body=t("Se perderán las mejoras. El precio incluye el saldo pendiente del taller si lo vendes.","Es perdran les millores. El preu inclou el saldo pendent del taller si el vens.")
			if id=="sell_flat" and g.venues.inside==11:footer=t("Sal del estudio antes de vender.","Surt de l’estudi abans de vendre.")
			else:m.btn(t("Vender","Ven")+" · %d CR"%(1350 if id=="sell_flat" else 1800+w.till),action.bind(id))
		"arcade40":
			arcade_page()
			return
	m.btn(t("Volver","Torna"),m.open.bind(back))
	m.text_at(heading,470,166,725,72,30,GOLD)
	m.text_at(body,470,245,700,245,22)
	m.text_at(footer,470,493,704,112,21,MINT)

# Short memory game with a fresh sequence each round and no cash farming.
var sequence:Array[int]=[]
var cursor:=0
var phase:="show"
const KEYS:=["A / AMBRE","B / BLAU","C / CORALL","D / DAURAT"]
func play()->void:
	if g.venues.inside not in [0,36]:return
	sequence.clear()
	for i in 3:sequence.append(randi_range(0,3))
	phase="show"
	g.menu.open("arcade40")
func arcade_page()->void:
	var m=g.menu
	var line:=""
	if phase=="show":
		for key in sequence:line+=KEYS[key][0]+"   "
		m.btn(t("Ocultar y repetir","Amaga i repeteix"),begin_input)
	elif phase=="repeat":
		line=t("Pulsa la tecla %d de %d","Prem la tecla %d de %d")%[cursor+1,sequence.size()]
		for i in 4:m.btn(KEYS[i],press.bind(i))
	else:
		line=t("Señal completa","Senyal complet") if phase=="win" else t("Señal perdida","Senyal perdut")
		m.btn(t("Otra partida","Una altra partida"),play)
	m.btn(t("Salir","Surt"),m.close)
	m.text_at(t("Señal","Senyal")+"  /  %d    ·    Rècord %d"%[sequence.size(),best],470,180,725,80,30,GOLD)
	m.text_at(line,470,300,715,164,28,MINT)
func begin_input()->void:
	phase="repeat"
	cursor=0
	g.menu.open("arcade40")
func press(i:int)->void:
	if phase!="repeat":return
	if sequence[cursor]!=i:phase="lost"
	else:
		cursor+=1
		if cursor==sequence.size():
			if best<cursor:
				best=cursor
				g.campaign.save()
			if cursor==9:phase="win"
			else:
				sequence.append(randi_range(0,3))
				phase="show"
	g.menu.open("arcade40")

var bus:Node3D
var path:Curve3D
var destination:int
var time:=0.0
var duration:=0.0
func toggle_bus()->void:
	express=not express
	g.menu.open("transit")
func road_route(origin:int,target:int)->PackedVector3Array:
	var roads:AStar3D=g.patrol.network
	return roads.get_point_path(roads.get_closest_point(g.venues.SITES[origin]),roads.get_closest_point(g.venues.SITES[target]))
func bus_route(origin:int,target:int)->bool:
	var points:=road_route(origin,target)
	if points.size()<2:return false
	path=Curve3D.new()
	for point in points:path.add_point(point)
	destination=target
	time=0.0
	duration=clampf(path.get_baked_length()/26,4,22)
	bus=Node3D.new()
	g.add_child(bus)
	g.city.box(bus,Vector3(2.28,2.52,6.6),Vector3.UP*1.65,Color("f6dcaa"))
	g.city.box(bus,Vector3(2.31,1.12,6.65),Vector3.UP*2.08,Color("19394b"))
	g.city.box(bus,Vector3(2.34,0.42,6.68),Vector3.UP*1.14,Color("168677"))
	for side in [-1,1]:
		for z in [-2.1,2.1]:
			g.city.cylinder(bus,0.46,0.46,0.26,Vector3(side*1.07,0.47,z),Color("242730")).rotation.z=PI/2
		for i in 6:g.city.box(bus,Vector3(0.06,1.18,0.08),Vector3(side*1.15,2.08,i*1.1-2.7),Color("f6dcaa"))
		g.city.box(bus,Vector3(0.38,0.15,0.12),Vector3(side*0.86,0.92,-3.35),Color("fff1bd"))
	g.menu.close()
	g.character.hide()
	g.hud.hide()
	g.menu.pad.hide()
	advance_bus(0)
	return true
func advance_bus(dt:float)->void:
	time+=dt
	if time>=duration or Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("pause_game"):
		bus.queue_free()
		bus=null
		path=null
		g.character.show()
		g.hud.show()
		g.menu.pad.visible=g.touch
		g.input_guard=2
		g.town.arrive(destination)
		return
	var distance:=path.get_baked_length()*smoothstep(0,1,time/duration)
	bus.position=path.sample_baked(distance)
	var forward:=path.sample_baked(distance+3)-path.sample_baked(distance-3)
	if forward.length_squared()>0.01:bus.look_at(bus.position+forward)
	g.cam.position=bus.position+Vector3(6,22,10)
	g.cam.look_at(bus.position)
	g.city.refresh_movement(bus.position,g.quality)
	g.city.advance_detail()

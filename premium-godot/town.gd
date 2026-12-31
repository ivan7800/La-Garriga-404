extends RefCounted
# Optional free-roam shifts. Stops are durable checkpoints. Object references and partial holds never cross sessions.
const STOPS:=[0,3,15,27,1,2]
const RUNS:=[[0,15,27],[11,3,1],[6,2,0]]
const PAY:=[240,175,300]
const CREWS:=["Roda Nord","La Ribera","Ferro Sud"]
var g:Node3D
var job:=-1
var leg:=0
var hold:=0.0
var timeout:=0.0
var vehicle:Node3D
var rep:=[0,0,0]
var decor:=0
var till:=0
var shift:=0
var garage:=false
var home:=false
var life=preload("res://living.gd").new()
func progress()->Array:
	return [job,leg,clampi(ceili(timeout),0,300)] if job>=0 else []
func load_job(data:Variant)->void:
	cancel()
	if data is not Array or data.size()!=3 or g.campaign.mode!=3:return
	for value in data:
		if value is not int:return
	if data[0] not in range(3) or data[1] not in range(3) or data[2]<1 or data[2]>300:return
	job=data[0]
	leg=data[1]
	timeout=data[2]
	g.menu.pinned=20+site()
func resume()->void:
	if job<0 or not available():return
	g.menu.pinned=20+site()
	g.menu.close()
	g.route()
func abandon()->void:
	cancel()
	g.campaign.save()
	g.menu.close()
	g.route()
func tracking()->bool:
	return job>=0 and g.menu.pinned==20+site() and available()

func t(es:String,ca:String)->String:return g.campaign.tr2(es,ca)
func names()->Array:return ["Taxi",t("Reparto","Repartiment"),t("Asistencia","Assistència")]
func snapshot()->Array:return [rep[0],rep[1],rep[2],decor,till,shift,int(garage),int(home)]
func restore(data:Variant)->void:
	if data is not Array or data.size()!=8:return
	for i in 8:
		if data[i] is not int or data[i]<0 or data[i]>[99,99,99,2,5000,2,1,1][i]:return
	rep=[data[0],data[1],data[2]]
	decor=data[3]
	till=data[4]
	shift=data[5]
	garage=data[6]==1
	home=data[7]==1

func available()->bool:
	return g.campaign.mode==3 and not g.campaign.choice and g.campaign.phase==0 and not g.patrol.level and not g.stolen and not g.cargo and g.venues.inside<0 and g.venues.circuit<0
func site()->int:return RUNS[job][leg]
func start(i:int)->void:
	if not available() or job>=0 or i not in range(3):return
	job=i
	leg=0
	hold=0
	timeout=300
	g.campaign.save()
	g.menu.pinned=20+site()
	g.menu.close()
	g.route()
func cancel()->void:
	if job>=0 and g.menu.pinned==20+site():g.menu.pinned=-1
	job=-1
	vehicle=null
	hold=0
func goal()->String:
	return "%s %d/3 · %s · %ds"%[names()[job],leg+1,g.venues.NAMES[site()],ceili(timeout)]
func tick(dt:float)->void:
	if job<0:return
	if g.campaign.mode==3 and not g.patrol.level and not g.stolen and not g.cargo and not tracking():
		hold=0
		return
	timeout-=dt
	if not available() or timeout<=0:
		cancel()
		g.campaign.save()
		g.note(t("Turno cancelado","Torn cancel·lat"))
		return
	var near:bool=g.active_position().distance_to(g.venues.SITES[site()])<11
	if not near or not g.driving or g.vehicle_kind in [6,7] or absf(g.car_speed)>0.6 or (vehicle!=null and vehicle!=g.car):
		hold=0
		return
	hold+=dt
	if hold<2:return
	hold=0
	vehicle=g.car
	if leg<2:
		leg+=1
		g.campaign.save()
		g.menu.pinned=20+site()
		g.route()
		g.note([t("Pasajero a bordo","Passatger a bord"),t("Paquete recogido","Paquet recollit"),t("Piezas cargadas","Peces carregades")][job] if leg==1 else t("Última parada","Última parada"))
		return
	var reward:int=PAY[job]+mini(100,rep[job]*10)
	rep[job]=mini(99,rep[job]+1)
	if garage:
		var period:=int(fposmod(g.climate.hour-6,24)/8)
		till=mini(5000,till+(135 if period==shift else 40))
	if job==2:g.condition.repair(g.car)
	g.campaign.cash+=reward
	var receipt:String=CREWS[job]+"  +%d CR"%reward
	cancel()
	g.route()
	g.note(receipt if g.campaign.save() else t("Error al guardar","Error en desar"))

func manage(i:int)->void:
	var c=g.campaign
	var prior:=snapshot()
	var funds:int=c.cash
	var cost:int=[1800 if not home else 60,2400 if not garage else 0,0][i]
	if i==0 and not home and g.sim.d.rent:
		g.menu.message=t("Deja el alquiler antes de comprar.","Deixa el lloguer abans de comprar.")
	elif c.money()<cost:
		g.menu.message=t("Saldo insuficiente","Saldo insuficient")
	elif i==2 and garage:
		c.cash+=till
		till=0
	elif i==0:
		c.cash-=cost
		if home:decor=(decor+1)%3
		home=true
	elif i==1:
		c.cash-=cost
		if garage:shift=(shift+1)%3
		garage=true
	if not c.save():
		restore(prior)
		c.cash=funds
		g.menu.message=t("Error al guardar","Error en desar")
	g.menu.open("estate")

func travel(i:int)->void:
	var origin:int=g.venues.nearby()
	if not available() or job>=0 or g.driving or i not in STOPS or origin not in STOPS or origin==i:return
	if g.campaign.money()<12:
		g.menu.message=t("Saldo insuficiente","Saldo insuficient")
		g.menu.open("transit")
		return
	if not life.express and life.bus_route(origin,i):return
	arrive(i)
func arrive(i:int)->void:
	g.campaign.cash-=12
	g.sim.pass_time(0.25)
	g.character.position=g.venues.SITES[i]+Vector3.UP*0.15
	g.character.velocity=Vector3.ZERO
	g.menu.pinned=-1
	g.city.refresh_detail(g.character.position,g.quality,2)
	g.update_camera(1)
	g.menu.close()
	g.route()
	g.note(g.venues.NAMES[i] if g.campaign.save() else t("Error al guardar","Error en desar"))

func page(menu:Node,page_id:String)->void:
	var gold:=Color("eac47a")
	var mint:=Color("99dccc")
	if page_id=="town":
		menu.text_at(t("Turnos de barrio","Torns de barri"),480,175,700,60,32,gold)
		for i in 3:
			menu.text_at("%s   /   %s    +%d CR    ·    %d"%[CREWS[i],names()[i],PAY[i]+mini(100,rep[i]*10),rep[i]],480,250+54*i,700,46,22,mint)
		if job>=0:
			if not tracking() and available():menu.btn(t("Retomar GPS","Reprèn GPS"),resume)
			menu.btn(t("Cancelar turno","Cancel·la el torn"),abandon)
		elif available():
			for i in 3:menu.btn(names()[i],start.bind(i))
		else:menu.btn(t("Exploración libre","Exploració lliure"),menu.choose_mode.bind(3))
		if rail_near():menu.btn("Tren · Nord ↔ Estació",board)
		if not g.driving and available() and job<0 and not rail_near():menu.btn(t("Hablar con peatón","Parla amb vianant"),talk)
		menu.btn(t("Ciudad viva · Agenda","Ciutat viva · Agenda"),menu.open.bind("living"))
		menu.btn(t("Vivienda y taller","Habitatge i taller"),menu.open.bind("estate"))
		menu.btn("Bus · 12 CR",menu.open.bind("transit"))
		menu.text_at(t("En exploración libre, sin alerta, carga ni ruta comercial. Para dos segundos con el mismo coche en cada destino. Tienes cinco minutos. Cada turno mejora tu reputación y el pago.","En exploració lliure, sense alerta, càrrega ni ruta comercial. Atura el mateix cotxe dos segons a cada destí. Tens cinc minuts. Cada torn millora la reputació i el pagament."),480,432,670,178,21)
	elif page_id=="estate":
		menu.btn(t("Cambiar decoración · 60 CR","Canvia decoració · 60 CR") if home else t("Comprar estudio · 1800 CR","Compra estudi · 1800 CR"),manage.bind(0))
		menu.btn(t("Cambiar turno","Canvia torn") if garage else t("Comprar taller · 2400 CR","Compra taller · 2400 CR"),manage.bind(1))
		if garage:menu.btn(t("Cobrar","Cobra")+" · %d CR"%till,manage.bind(2))
		if garage:menu.btn(t("Traspasar taller","Traspassa taller"),menu.open.bind("sell_shop"))
		if home:menu.btn(t("Vender estudio","Ven estudi"),menu.open.bind("sell_flat"))
		if home:menu.btn("Hostal dels Pins · GPS",menu.venue_pin.bind(11))
		menu.text_at(t("Estudio en Hostal dels Pins","Estudi a Hostal dels Pins"),480,175,680,68,31,gold)
		menu.text_at(t("Entra por el hostal. Descansa gratis con E. La decoración cambia al volver a entrar.","Entra per l’hostal. Descansa gratis amb E. La decoració canvia en tornar a entrar."),480,265,660,135,22)
		menu.text_at(t("Taller · Ingresos por servicio","Taller · Ingressos per servei"),480,410,650,55,26,gold)
		menu.text_at(["06–14","14–22","22–06"][shift]+"   +135 CR / +40 CR   ·   "+t("turno completado · máximo 5000 CR","torn completat · màxim 5000 CR"),480,480,680,125,21,mint)
	else:
		var origin:int=g.venues.nearby()
		var ready:bool=available() and not g.driving and job<0 and origin in STOPS
		if ready:menu.btn(t("Trayecto","Trajecte")+(" · Exprés" if life.express else " · Panoràmic"),life.toggle_bus)
		menu.text_at(t("Bus local · 15 minutos","Bus local · 15 minuts"),480,188,690,65,30,gold)
		menu.text_at(t("Elige destino. El coche se queda en origen.","Tria destí. El cotxe queda a l’origen.") if ready else t("En exploración libre, acércate a pie a una parada sin alerta ni encargos. Elige una para marcarla en el GPS.","En exploració lliure, acosta’t a peu a una parada sense alerta ni encàrrecs. Tria’n una per marcar-la al GPS."),480,280,660,210,22)
		for i in STOPS:
			if not ready or origin!=i:menu.btn(g.venues.NAMES[i],travel.bind(i) if ready else menu.venue_pin.bind(i))
	menu.btn(t("Volver","Torna"),menu.open.bind("phone" if page_id=="town" else "town"))

const NORTH:=Vector3(42.23,0,-405.15)
var rail_time:=0.0
var northbound:=true
func rail_near()->bool:
	return not g.driving and available() and job<0 and (g.character.position.distance_to(NORTH)<7 or g.venues.nearby()==0)
func board()->void:
	if not rail_near():return
	northbound=g.venues.nearby()==0
	g.menu.close()
	g.menu.pinned=-1
	g.character.hide()
	g.hud.hide()
	g.menu.pad.hide()
	rail_time=12
func ride(dt:float)->void:
	rail_time=maxf(0,rail_time-dt)
	var rail:Curve3D=g.scenery.rail
	var a:=rail.get_closest_offset(Vector3(75.93,0,-141.3))
	var b:=rail.get_closest_offset(Vector3(60,0,-405))
	var d:=lerpf(a,b,smoothstep(0,1,1-rail_time/12 if northbound else rail_time/12))
	for k in 3:
		var coach:Node3D=g.scenery.train[k]
		var offset:=d+14.45*k
		coach.position=rail.sample_baked(offset)
		coach.look_at(rail.sample_baked(offset+1))
	var focus:=rail.sample_baked(d)+Vector3.UP*2
	g.cam.position=focus+Vector3(8,6,13 if northbound else -13)
	g.cam.look_at(focus)
	if rail_time<=0:
		g.character.position=(NORTH if northbound else g.venues.SITES[0])+Vector3.UP*0.15
		g.character.velocity=Vector3.ZERO
		g.character.show()
		g.hud.show()
		g.menu.pad.visible=g.touch
		g.city.refresh_detail(g.character.position,g.quality,2)
		g.update_camera(1)
		g.route()

func talk()->void:
	var nearby:Node3D
	for actor in g.population.actors:
		if actor.motor or not actor.body.visible or actor.stun>0:continue
		if actor.body.position.distance_to(g.character.position)<4:
			nearby=actor.body
			actor.wait=4
			break
	if not nearby:
		g.menu.message=t("Acércate a un peatón a pie.","Acosta’t a un vianant a peu.")
		g.menu.open("town")
		return
	life.contact=nearby.get_index()%3
	g.menu.open("neighbour")

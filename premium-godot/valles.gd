extends RefCounted
const TOUR:=[0,15,3,11,27,1,2]
var g:Node3D
var checkpoint:=-1
var hold:=0.0
var penalty:=0.0
var origin:Node3D
var damage:=0
var fines:=0
var record:=0
var abs_enabled:=true
var traction:=true
var savings:Array=[]
var mood:Array=[]
var accepted:=0
var mood_day:=0
var rng:=RandomNumberGenerator.new()
func _init()->void:
	for i in 46:
		savings.append(100+i*9)
		mood.append(50+i%30)
func t(a:String,b:String)->String:return g.campaign.tr2(a,b)
func snapshot()->Array:return [record,int(abs_enabled),int(traction),savings,mood,accepted,mood_day]
func restore(raw:Variant)->void:
	if raw is not Array or raw.size()!=7:return
	for i in [0,1,2,5,6]:
		if raw[i] is not int or raw[i]<0 or raw[i]>[100,1,1,0,0,999999,999999][i]:return
	for i in [3,4]:
		if raw[i] is not Array or raw[i].size()!=46:return
		for n in raw[i]:
			if n is not int or n<0 or n>(99999 if i==3 else 100):return
	record=raw[0]
	abs_enabled=bool(raw[1])
	traction=bool(raw[2])
	savings=raw[3].duplicate()
	mood=raw[4].duplicate()
	accepted=raw[5]
	mood_day=raw[6]
func simulate()->void:
	var day:int=g.sim.d.day
	if day==mood_day:return
	rng.seed=day+404
	for i in 46:
		var income:int=0 if day%7 in [6,0] else g.sim.Work.salary(i%20,0)
		var bill:=rng.randi_range(55,212)
		savings[i]=clampi(savings[i]+income-bill,0,99999)
		mood[i]=clampi(roundi(0.65*mood[i]+14+0.07*(income-bill)+g.sim.d.bond[i]+rng.randi_range(-9,9)),0,100)
	mood_day=day
func invitation()->int:
	var index:int=g.sim.d.day*17%46
	for i in 46:
		var j:=(index+i)%46
		if g.sim.d.bond[j]>=2 and mood[j]>30:return j
	return index
func meet()->void:
	var i:=invitation()
	var d:Dictionary=g.sim.d
	if not g.sim.active(1) or accepted==d.day or g.venues.inside!=g.sim.destination(i):return
	var old:=snapshot().duplicate(true)
	var old_bond:int=d.bond[i]
	var old_calm:float=d.vitals[4]
	accepted=d.day
	d.bond[i]=mini(10,d.bond[i]+1)
	d.vitals[4]=100.0
	mood[i]=mini(100,mood[i]+18)
	if not g.campaign.save():
		restore(old)
		d.bond[i]=old_bond
		d.vitals[4]=old_calm
	g.menu.open("neighbours60")
func society()->void:
	simulate()
	var i:=invitation()
	var site:int=g.sim.destination(i)
	var m=g.menu
	var summary:String=g.sim.name_of(i)+"    ·    "+g.sim.Work.title(i%20,g.campaign.ca)+"\n"
	summary+=t("Ánimo","Ànim")+" %d/100    ·    "%mood[i]+t("Ahorro","Estalvi")+" %d CR\n\n"%savings[i]
	if accepted==g.sim.d.day:summary+=t("Encuentro completado. Mañana habrá otra invitación.","Trobada completada. Demà hi haurà una altra invitació.")
	else:
		var plan:=t("Mi horario cambia durante el día.","El meu horari canvia durant el dia.")
		if site in [15,16,17] and savings[i]<65:plan=t("Hoy busco un plan gratuito.","Avui busco un pla gratuït.")
		elif site in [19,20,21,22] and mood[i]<35:plan=t("Necesito despejarme un rato.","Necessito esbargir-me una estona.")
		elif site>=31 and site<=34 and mood[i]>75:plan=t("Me apetece un taller creativo.","Em ve de gust un taller creatiu.")
		summary+=t("Ven a verme a ","Vine a veure’m a ")+g.venues.NAMES[site]+". "+plan
		if g.venues.inside==site:m.btn(t("Compartir un rato","Passa una estona"),meet)
		elif g.venues.inside<0:m.btn("GPS · "+g.venues.NAMES[site],g.sim.gps.bind(site))
	m.btn(t("Volver","Torna"),m.open.bind("friends"))
	g.sim.panel(t("Invitación del día","Invitació del dia"),summary,g.sim.calendar())
func start()->void:
	if not g.sim.active(2) or not g.driving or not g.town.available() or g.town.job>=0:return
	origin=g.car
	checkpoint=0
	penalty=0
	hold=0
	damage=g.car.get_meta("damage",0)
	fines=g.town.life.fines
	g.menu.pinned=20+TOUR[0]
	g.menu.close()
	g.route()
func stop()->void:
	if checkpoint>=0 and g.menu.pinned==20+TOUR[checkpoint]:g.menu.pinned=-1
	checkpoint=-1
	origin=null
	hold=0
func score()->int:return maxi(0,100-ceili(penalty))
func goal()->String:
	return "%d/7 · %s  /  %d pts"%[checkpoint+1,g.venues.NAMES[TOUR[checkpoint]],score()]
func tick(dt:float)->void:
	if g.sim.active(1):simulate()
	if checkpoint<0:return
	if not g.sim.active(2) or not g.driving or origin!=g.car or not g.town.available() or g.menu.pinned!=20+TOUR[checkpoint] or g.town.job>=0:
		stop()
		return
	var current:int=g.car.get_meta("damage",0)
	penalty+=maxi(0,current-damage)*2
	damage=current
	if g.town.life.fines>fines:penalty+=15
	fines=g.town.life.fines
	if absf(g.car_speed)>30.5/3.6:penalty+=dt*1.5
	if g.car.position.distance_to(g.venues.SITES[TOUR[checkpoint]])>11 or absf(g.car_speed)>0.45:
		hold=0
		return
	hold+=dt
	if hold<2:return
	hold=0
	if checkpoint==6:
		stop()
		var old:=record
		record=maxi(score(),record)
		if not g.campaign.save():record=old
		g.note(t("Prueba finalizada","Prova acabada")+" · %d / 100"%score())
	else:
		checkpoint+=1
		g.menu.pinned=20+TOUR[checkpoint]
		g.note(t("Parada validada","Parada validada"))
	g.route()
func settings(i:int)->void:
	if i==0:abs_enabled=not abs_enabled
	else:traction=not traction
	g.campaign.save()
	g.menu.open("course60")
func page()->void:
	var m=g.menu
	if checkpoint>=0:m.btn(t("Cancelar prueba","Cancel·la la prova"),func():stop();m.close())
	elif g.sim.active(2) and g.driving and g.town.available() and g.town.job<0:m.btn(t("Iniciar recorrido","Inicia el recorregut"),start)
	m.btn("ABS · "+("ON" if abs_enabled else "OFF"),settings.bind(0))
	m.btn(t("Tracción","Tracció")+" · "+("ON" if traction else "OFF"),settings.bind(1))
	m.btn("GPS · Servei del Polígon",g.sim.gps.bind(2))
	m.btn(t("Volver","Torna"),m.open.bind("driving"))
	g.sim.panel(t("Escuela de conducción","Escola de conducció"),t("Entra en un vehículo sin alertas ni turnos y vuelve aquí. Haz siete paradas de dos segundos sin salir del coche. Pierdes puntos por superar 30 km/h, por multas y por daños. Cambiar el GPS cancela la prueba.","Entra en un vehicle sense alertes ni torns i torna aquí. Fes set parades de dos segons sense sortir del cotxe. Perds punts per superar 30 km/h, per multes i per danys. Canviar el GPS cancel·la la prova."),t("Récord","Rècord")+"  %d / 100"%record)

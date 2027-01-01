extends RefCounted
# Modes are overlays on free roam. The classic prologue and story retain their own rules.
const Work=preload("res://careers.gd")
const Events=preload("res://world_events.gd")
const GOLD:=Color("ffc26d")
const MINT:=Color("80e1cc")
const FIRST:=["Laia","Oriol","Clàudia","Roc","Aina","Eloi","Mar","Joel","Núria","Pol","Júlia","Nil"]
const LAST:=["Puig","Soler","Serra","Vidal"]
const N:=46
const LIMITS:={"kind":3,"mud":100,"day":999999,"needs":2,"debt":99999,"loan":1050,"rent":1,"furniture":1,"career":20,"step":1,"mistakes":2,"last":999999,"case":6,"ending":3,"manual":1,"mirror":1,"distance":99999999,"skill":20,"training":999999}
var g:Node3D
var practice=preload("res://practice.gd").new()
var valley=preload("res://valles.gd").new()
var d:Dictionary
var road=preload("res://road_sim.gd").new()
var mystery=preload("res://other.gd").new()
var browse:=0
var person:=0
var selected:=0
var pending:=0
var autosave:=0.0
func _init()->void:
	reset()
func reset()->void:
	d={}
	for key in LIMITS:d[key]=0
	for key in STALL_LIMITS:d[key]=0
	d.day=1
	d.needs=1
	d.vitals=[85.0,90.0,92.0,95.0,85.0]
	d.stock=[1,1,1]
	for item in [["xp",20],["bond",N],["met",N]]:
		var values:=[]
		values.resize(item[1])
		values.fill(0)
		d[item[0]]=values
func setup(game:Node3D)->void:
	g=game
	road.g=game
	practice.g=game
	valley.g=game
	mystery.g=game
func restore(raw:Variant)->void:
	reset()
	if raw is not Dictionary:return
	for key in LIMITS:
		var v:Variant=raw.get(key)
		if v is not int or v<0 or v>LIMITS[key]:return
	if raw.day==0 or (raw.step and not raw.career):return
	for spec in [["vitals",100],["stock",9],["xp",999],["bond",10],["met",999999]]:
		var key:String=spec[0]
		var list:Variant=raw.get(key)
		if list is not Array or list.size()!=d[key].size():return
		for v in list:
			if v is not int and (key!="vitals" or v is not float):return
			if not is_finite(v) or v<0 or v>spec[1]:return
	for key in d:
		if STALL_LIMITS.has(key):
			var saved:Variant=raw.get(key,0)
			if saved is int and saved>=0 and saved<=STALL_LIMITS[key]:d[key]=saved
		else:d[key]=raw[key]
	# A legacy completed case already owns its corresponding ending.
	if d.ending>0:d.mystery_endings|=1<<(d.ending-1)
	if g.campaign.mode!=3:d.kind=0
	if d.kind==3:g.menu.pinned=101
func active(kind:int)->bool:return g.campaign.mode==3 and d.kind==kind
func t(es:String,ca:String)->String:return g.campaign.tr2(es,ca)
func choose(k:int,confirmed:=false)->void:
	var c=g.campaign
	if g.patrol.level or g.stolen or g.cargo or c.choice or g.venues.inside>=0:
		g.menu.message=t("Sal al exterior sin alerta ni carga.","Surt a l’exterior sense alerta ni càrrega.")
		g.menu.open("modes")
		return
	if not confirmed and ((c.phase!=0 and c.mode!=3) or (k==3 and (g.town.job>=0 or g.venues.circuit>=0))):
		pending=k
		g.menu.open("mode_check")
		return
	if k==3:
		g.town.cancel()
		g.venues.circuit=-1
	if c.mode!=3:c.switch(3)
	if d.kind==3 and k!=3:mystery.exit_case()
	d.kind=k
	if k==3:mystery.begin()
	if k!=2:road.reset()
	g.repaint()
	c.save()
	if k==0 or k==3:
		g.menu.close()
		g.route()
	else:g.menu.open("daily" if k==1 else "driving")
func leave()->void:
	if d.kind==3:mystery.exit_case()
	d.kind=0
	road.reset()
	g.repaint()
func title()->String:
	return ["",t("Vida libre","Vida lliure"),t("Conducción","Conducció"),t("El otro lado","L’altre costat")][d.kind]
func calendar()->String:
	var weekday:String=(["Dl","Dt","Dc","Dj","Dv","Ds","Dg"] if g.campaign.ca else ["Lun","Mar","Mié","Jue","Vie","Sáb","Dom"])[(d.day-1)%7]
	var season:String=(["Primavera","Estiu","Tardor","Hivern"] if g.campaign.ca else ["Primavera","Verano","Otoño","Invierno"])[((d.day-1)/7)%4]
	return "%s %d · %s"%[weekday,d.day,season]
func pass_time(hours:float)->void:
	var old:float=g.climate.hour
	g.climate.hour=fposmod(old+hours,24)
	if active(1):age(hours,old+hours>=24)
func age(hours:float,midnight:bool)->void:
	if d.needs:
		for i in 5:
			d.vitals[i]=maxf(0,d.vitals[i]-hours*[3.7,5.1,3.8,2.4,1.8][i]*d.needs)
	if midnight:
		d.day=mini(999999,d.day+1)
		var bill:int=75*d.rent+mini(d.loan,150)+(22 if g.town.home else 0)
		d.loan=maxi(0,d.loan-150)
		d.debt=mini(99999,d.debt+bill)
		if d.debt>350 and d.needs:d.vitals[4]=maxf(0,d.vitals[4]-15)
		if bill:g.note(t("Recibos","Rebuts")+" +%d CR"%bill)
		# Commit the household economy before the midnight autosave, including
		# clock changes from sleep and work. The day stamp prevents duplicates.
		valley.simulate()
func tick(dt:float,old_hour:float)->void:
	environment()
	if active(1):
		age(dt/30,g.climate.hour<old_hour)
		autosave+=dt
		if autosave>=60 or g.climate.hour<old_hour:
			autosave=0
			g.campaign.save()
	elif active(3):mystery.tick(dt)
	road.tick(dt)
	valley.tick(dt)
func pace()->float:
	if not active(1):return 1
	return (0.78 if d.needs and d.vitals.min()<15 else 1.0)+d.skill*0.006
func status()->String:
	if active(2):return road.status()
	if active(3):return "03:04  ·  "+mystery.goal()
	if not active(1):return ""
	var low:int=d.vitals.find(d.vitals.min())
	return calendar()+"   /   "+(need_names()[low]+" %d%%"%roundi(d.vitals[low]) if d.needs else t("Relajado","Relaxat"))
func need_names()->Array:
	return [t("Saciedad","Sacietat"),t("Hidratación","Hidratació"),t("Descanso","Descans"),t("Higiene","Higiene"),t("Calma","Calma")]
func before()->Array:return [d.duplicate(true),g.campaign.cash,g.climate.hour,valley.snapshot().duplicate(true)]
func rollback(old:Array)->void:
	d=old[0]
	g.campaign.cash=old[1]
	g.climate.hour=old[2]
	valley.restore(old[3])
func finish(old:Array,delta:int,id:String,msg:String="")->bool:
	var c=g.campaign
	if c.money()+delta<0:msg=t("Saldo insuficiente","Saldo insuficient")
	else:
		c.cash+=delta
		if c.save():
			refresh_room()
			if id=="stall80" and g.venues.inside==35:display_stall(g.venues.sets[35])
			g.menu.message=msg+("  %+d CR"%delta if delta else "")
			if id=="":g.note(g.menu.message)
			else:g.menu.open(id)
			return true
		msg=t("Error al guardar","Error en desar")
	rollback(old)
	g.menu.message=msg
	if id=="":g.note(msg)
	else:g.menu.open(id)
	return false
func consume(i:int)->void:
	if not active(1) or not d.stock[i]:return
	var old:=before()
	d.stock[i]-=1
	var index:int=[0,1,3][i]
	d.vitals[index]=minf(100,d.vitals[index]+[48,60,85][i])
	finish(old,0,"bag50")
func buy(i:int)->void:
	if not active(1) or g.venues.inside not in [1,35] or d.stock[i]>=9:return
	var old:=before()
	d.stock[i]+=1
	finish(old,-price(i),"bag50")
func price(i:int)->int:return [12,6,9][i]-(2 if d.day%7==6 else 0)
func recover(site:int)->void:
	if not active(1):return
	if site in range(3,7) or site==36:d.vitals[0]=100.0
	if site==0 or site==36:d.vitals[1]=100.0
	if site in range(11,15):
		d.vitals[2]=100.0
		d.vitals[3]=100.0
		d.vitals[4]=100.0
	if site in range(19,23) and d.training!=d.day:
		d.training=d.day
		d.skill=mini(20,d.skill+1)
		d.vitals[4]=100.0
func finance(action:String)->void:
	if not active(1):return
	var old:=before()
	var delta:=0
	match action:
		"pay":
			if not d.debt:return
			delta=-d.debt
			d.debt=0
		"pay_some":
			var amount:int=mini(150,mini(d.debt,g.campaign.money()))
			if amount<=0:return
			d.debt-=amount
			delta=-amount
		"prepay":
			var amount:int=mini(150,mini(d.loan,g.campaign.money()))
			if amount<=0:return
			d.loan-=amount
			delta=-amount
		"loan":
			if d.loan or d.debt:return
			d.loan=1050
			delta=900
		"rent":
			if not d.rent and g.town.home:return
			d.rent=1-d.rent
			delta=-75*d.rent
		"desk":
			if d.furniture or not (d.rent or g.town.home):return
			delta=-135
			d.furniture=1
	finish(old,delta,"bills")
func furnish(room:Node3D)->void:
	if not d.furniture:return
	var p:=Vector3(-room.span+1.35,0,room.depth-1.0)
	g.city.box(room,Vector3(1.7,0.12,0.73),p+Vector3.UP*0.8,Color("844831"))
	for side in [-1,1]:g.city.box(room,Vector3(0.13,0.8,0.64),p+Vector3(side*0.72,0.4,0),Color("302f37"))
	g.city.box(room,Vector3(0.7,0.48,0.09),p+Vector3.UP*1.1,Color("234955"))
func gps(i:int)->void:
	if g.venues.inside>=0:
		g.menu.message=t("Sal del local para marcar.","Surt del local per marcar.")
		g.menu.open("daily")
		return
	g.menu.venue_pin(i)
func name_of(i:int)->String:return FIRST[i%12]+" "+LAST[i/12]
func destination(i:int)->int:
	var h:int=int(g.climate.hour)
	var start:int=Work.ROLES[i%20][4]
	var job:int=Work.ROLES[i%20][2]
	if (d.day-1)%7<5 and h>=start and h<start+7 and g.venues.is_open(job):return job
	if h<7 or h>=22:return 12+i%3
	if h in [13,14,20,21]:return 3+(i+d.day)%4
	# Free time decisions stay stable throughout the visit and across saves.
	if valley.savings[i]<65:return 15+i%3
	if valley.mood[i]<35:return 19+i%4
	var event:=Events.plan(d.day)
	if Events.active(d.day,g.climate.hour) and (i+d.day)%5==0 and valley.savings[i]>=event[5]+65 and g.venues.is_open(event[2]):
		return event[2]
	if d.bond[i]>=4 and h>=17:return 3+(d.day+i/12)%4
	if valley.mood[i]>75 and valley.savings[i]>=300:return 31+(i+d.day)%4
	return 15+(i+d.day)%12
func present()->int:
	if g.venues.inside<0:return street_person()
	if g.venues.inside==11 or g.venues.at_home:return -1
	for actor in g.population.actors:
		if actor.motor or not actor.has("arrived_stamp"):continue
		var i:int=actor.get("resident_id",-1)
		if i>=0 and actor.arrived_stamp==d.day*24+int(g.climate.hour) and actor.resident_place==g.venues.inside and d.met[i]!=d.day:return i
	# On direct GPS/time jumps the street simulation may not have caught up.
	# Keep the original abstract schedule for indoor interactions.
	for i in N:
		if destination(i)==g.venues.inside and d.met[i]!=d.day:return i
	return -1
func social(i:int,kind:int)->void:
	if not active(1) or i<0 or i>=N or d.met[i]==d.day or present()!=i:return
	var old:=before()
	d.met[i]=d.day
	d.bond[i]=clampi(d.bond[i]+[1,2,-1][kind],0,10)
	d.vitals[4]=minf(100,d.vitals[4]+[12,30,0][kind])
	finish(old,-20 if kind==1 else 0,"friends",name_of(i)+"  ·  %d/10"%d.bond[i])
func advance_wait(h:float,id:String)->void:
	if not active(1):return
	var old:=before()
	pass_time(h)
	finish(old,0,id)
func hiring(i:int)->void:
	if not active(1) or d.step or i not in range(20):return
	var old:=before()
	d.career=i+1
	d.mistakes=0
	finish(old,0,"shift50")
func office()->int:
	if d.career==0:return -1
	return Work.ROLES[d.career-1][2+d.step]
func at_office()->bool:
	return active(1) and d.career>0 and not g.driving and not g.patrol.level and g.venues.inside<0 and g.character.position.distance_to(g.venues.SITES[office()])<7
func work_action()->bool:
	if not at_office() or g.menu.pinned!=20+office():return false
	g.menu.open("task50" if d.step else "shift50")
	return true
func punch()->void:
	if not at_office() or d.last==d.day or d.step:return
	var start:int=Work.ROLES[d.career-1][4]
	if g.climate.hour<start or g.climate.hour>=start+6:return
	var old:=before()
	d.step=1
	finish(old,0,"shift50")
func answer(correct:bool,bonus:=0)->void:
	if not at_office() or not d.step:return
	var old:=before()
	var i:int=d.career-1
	var reward:=0
	var note:=t("Encargo fallido","Encàrrec fallit")
	d.step=0
	pass_time(2)
	d.last=d.day
	if correct:
		reward=Work.salary(i,d.xp[i])+bonus
		d.xp[i]=mini(999,d.xp[i]+1)
		d.mistakes=0
		note=t("Ascenso","Ascens") if d.xp[i] in [3,6,9,12] else t("Nómina","Nòmina")
	else:
		d.mistakes+=1
		if d.mistakes>=2:
			d.career=0
			d.mistakes=0
			note=t("Despido · Busca otro puesto","Acomiadament · Cerca una altra feina")
	finish(old,reward,"daily",note)

func panel(heading:String,body:String,footer:String="")->void:
	g.menu.text_at(heading,472,165,723,68,29,GOLD)
	g.menu.text_at(body,472,244,706,262,22)
	g.menu.text_at(footer,472,514,703,108,20,MINT)
func page(id:String)->void:
	var m=g.menu
	var c=g.campaign
	var back:="daily"
	var summary:=""
	match id:
		"district90":
			m.btn(t("Relieve físico en partida","Relleu físic en partida")+(" · ON" if g.use_landscape else " · OFF"),g.toggle_landscape)
			if g.venues.inside<0:
				m.btn("Hostal dels Pins · GPS",gps.bind(11))
				m.btn("Mercat de Caselles · GPS",gps.bind(35))
				m.btn("Cafè de l’Estació · GPS",gps.bind(0))
			m.btn(t("Casa y recibos","Casa i rebuts"),m.open.bind("bills"))
			m.btn(t("Volver","Torna"),m.open.bind("daily"))
			m.btn(t("Continuar","Continua"),m.close)
			panel(t("Una mañana en el barrio","Un matí al barri"),t("Alquila una habitación en Casa y recibos. Descansa en el Hostal y ve al Mercat de 7 a 22 h. Acércate a la estantería izquierda y pulsa la acción de servicio para comprar. Saluda a un vecino por la calle y consulta qué necesita.","Lloga una habitació a Casa i rebuts. Descansa a l’Hostal i ves al Mercat de 7 a 22 h. Acosta’t al prestatge esquerre i prem l’acció de servei per comprar. Saluda un veí al carrer i consulta què necessita."),t("La vista de relieve sigue tu partida. En interiores y en primera persona se usa la cámara habitual.","La vista de relleu segueix la partida. En interiors i en primera persona es fa servir la càmera habitual."))
			return
		"modes":
			m.btn(t("Historia","Història")+" · %d / 45"%c.chapter,m.choose_mode.bind(1))
			m.btn(t("Vida libre","Vida lliure"),choose.bind(1))
			m.btn(t("Conducción","Conducció"),choose.bind(2))
			m.btn(t("El otro lado","L’altre costat")+" · 03:04",choose.bind(3))
			m.btn(t("Prólogo","Pròleg"),m.choose_mode.bind(0))
			m.btn(t("Exploración clásica","Exploració clàssica"),choose.bind(0))
			m.btn(t("Teléfono","Telèfon"),m.open.bind("phone"))
			m.btn(t("Volver al juego","Torna al joc"),m.close)
			panel(t("Elige tu partida","Tria la partida"),t("Vive de tu trabajo, conduce con cambio manual o investiga el tren de las 03:04. La historia conserva tu capítulo.\n\nEn Vida libre, pulsa J para consultar la agenda personal. En El otro lado, J abre el diario de pistas.","Viu de la feina, condueix amb canvi manual o investiga el tren de les 03:04. La història conserva el capítol.\n\nEn Vida lliure, prem J per consultar l’agenda personal. A L’altre costat, J obre el diari de pistes."),t("El perfil comparte dinero, vehículos y propiedades.","El perfil comparteix diners, vehicles i propietats."))
			return
		"mode_check":
			m.btn(t("Mantener misión","Mantén la missió"),m.close)
			m.btn(t("Abandonar y cambiar","Abandona i canvia"),choose.bind(pending,true))
			panel(t("Cambiar modalidad","Canvia la modalitat"),t("Se reiniciará la misión o el turno actual.","Es reiniciarà la missió o el torn actual."))
			return
		"daily":
			m.btn(t("Mi barrio · Relieve","El meu barri · Relleu"),m.open.bind("district90"))
			m.btn(t("Profesiones","Professions"),m.open.bind("shift50" if d.career else "jobs50"))
			m.btn(t("Mochila y mercado","Motxilla i mercat"),m.open.bind("bag50"))
			m.btn(t("Casa y recibos","Casa i rebuts"),m.open.bind("bills"))
			m.btn(t("Vecindario","Veïnat"),m.open.bind("friends"))
			m.btn(t("Necesidades","Necessitats")+" · "+["OFF","1×","2×"][d.needs],func():
				var old:=before()
				d.needs=(d.needs+1)%3
				finish(old,0,"daily"))
			m.btn(t("Ocio y horarios","Oci i horaris"),m.open.bind("weekend"))
			m.btn(t("Teléfono, radio y mapa","Telèfon, ràdio i mapa"),m.open.bind("phone"))
			for i in 5:summary+=need_names()[i]+"    %d%%\n"%roundi(d.vitals[i])
			summary+=t("Forma física","Forma física")+"    %d/20"%d.skill
			panel(calendar()+"  ·  "+g.climate.status(),summary,t("Recibos","Rebuts")+"  %d CR    /    "%d.debt+t("Entrena en el gimnasio. Duerme en el hostal. Con menos de 15 % caminarás más despacio.","Entrena al gimnàs. Dorm a l’hostal. Amb menys del 15 % caminaràs més lent."))
			return
		"stall80":
			stall_page()
			return
		"bag50":
			m.btn(t("Mi puesto · Mercat","La meva parada · Mercat"),m.open.bind("stall80"))
			var names:=[t("Bocadillo","Entrepà"),t("Agua","Aigua"),t("Jabón","Sabó")]
			for i in 3:
				if d.stock[i]>0:m.btn(t("Usar","Usa")+" · "+names[i]+" × %d"%d.stock[i],consume.bind(i))
			if g.venues.inside in [1,35]:
				for i in 3:
					if d.stock[i]<9:m.btn(names[i]+" · %d CR"%price(i),buy.bind(i))
			else:
				m.btn("Mercat · GPS",gps.bind(35))
				m.btn("Botiga · GPS",gps.bind(1))
			if g.venues.inside not in [1,35]:m.btn("Gimnàs · GPS",gps.bind(19))
			panel(t("Provisiones","Provisions"),t("Compra dentro del mercado o la tienda. Los sábados cada artículo cuesta 2 CR menos. Puedes llevar nueve unidades de cada producto.","Compra dins del mercat o la botiga. Els dissabtes cada article costa 2 CR menys. Pots dur nou unitats de cada producte."),calendar())
		"bills":
			if d.debt:
				if c.money()>=d.debt:m.btn(t("Pagar recibos","Paga rebuts")+" · %d CR"%d.debt,finance.bind("pay"))
				var partial:int=mini(150,mini(d.debt,c.money()))
				if partial>0 and partial<d.debt:m.btn(t("Abonar","Abona")+" · %d CR"%partial,finance.bind("pay_some"))
			elif not d.loan:m.btn(t("Préstamo · +900 CR","Préstec · +900 CR"),finance.bind("loan"))
			if d.loan and c.money()>0:m.btn(t("Amortizar","Amortitza")+" · %d CR"%mini(150,mini(d.loan,c.money())),finance.bind("prepay"))
			if (d.rent or not g.town.home) and g.venues.inside!=11:m.btn(t("Dejar alquiler","Deixa lloguer") if d.rent else t("Alquilar · 75 CR","Lloga · 75 CR"),finance.bind("rent"))
			if not d.furniture and (g.town.home or d.rent):m.btn(t("Escritorio · 135 CR","Escriptori · 135 CR"),finance.bind("desk"))
			m.btn("Hostal dels Pins · GPS",gps.bind(11))
			if g.venues.inside==11:m.btn("Mercat · GPS",depart.bind(35))
			m.btn(t("Propiedades","Propietats"),m.open.bind("estate"))
			var next_bill:int=75*d.rent+mini(d.loan,150)+(22 if g.town.home else 0)
			panel(t("Cuenta personal","Compte personal"),t("Saldo","Saldo")+"    %d CR\n"%c.money()+t("Pendiente de pago","Pendent de pagament")+"    %d CR\n"%d.debt+t("Préstamo pendiente","Préstec pendent")+"    %d CR\n"%d.loan+t("Próximo recibo","Pròxim rebut")+"    %d CR\n\n"%next_bill+t("Abona recibos o amortiza hasta 150 CR. Alquiler y propiedad se liquidan cada medianoche.","Abona rebuts o amortitza fins a 150 CR. Lloguer i propietat es liquiden cada mitjanit."),t("Tu habitación está en el Hostal dels Pins. H para entrar y E para descansar.","La teva habitació és a l’Hostal dels Pins. H per entrar i E per descansar."))
		"friends":
			m.btn(t("Invitación del día","Invitació del dia"),m.open.bind("neighbours60"))
			var here:=present()
			if here>=0:
				person=here
				m.btn(t("Conversar","Conversa"),social.bind(person,0))
				m.btn(t("Invitar · 20 CR","Convida · 20 CR"),social.bind(person,1))
				m.btn(t("Discutir","Discuteix"),social.bind(person,2))
				var item:=request_item(here)
				var amount:=offer_price(here)
				if d.stock[item]>0:
					var action:=t("Regalar","Regala") if not amount else t("Vender","Ven")
					m.btn(action+" · "+request_name(here)+("  +%d CR"%amount if amount else "  +3 ♥"),help_resident.bind(here,item,amount))
			elif g.venues.inside<0:
				m.btn("GPS · "+g.venues.NAMES[destination(person)],gps.bind(destination(person)))
				m.btn(t("Anterior","Anterior"),func():person=posmod(person-1,N);m.open("friends"))
				m.btn(t("Siguiente","Següent"),func():person=(person+1)%N;m.open("friends"))
			var relation:String=t("Amistad","Amistat") if d.bond[person]>=4 else t("Conocido","Conegut")
			summary=Work.title(person%20,c.ca)+"\n"+g.venues.NAMES[destination(person)]+"\n"+relation+"  %d/10"%d.bond[person]
			if d.met[person]==d.day:
				summary+="\n"+t("Ya nos hemos visto hoy.","Ja ens hem vist avui.")
			else:
				summary+="\n\n"+t("Me vendría bien","Em faria servei")+" · "+request_name(person)
				if offer_price(person)==0:summary+="\n"+t("Hoy no puedo pagarlo.","Avui no ho puc pagar.")
				elif not d.stock[request_item(person)]:summary+="\n"+t("Sin existencias en tu mochila.","No en tens a la motxilla.")
			panel(name_of(person)+"   ·   %d/46"%(person+1),summary,t("Una conversación por persona y día. Entra en su local y abre Vecindario. Los horarios cambian.","Una conversa per persona i dia. Entra al seu local i obre Veïnat. Els horaris canvien."))
		"jobs50":
			for i in range(browse*5,browse*5+5):
				m.btn(Work.title(i,c.ca),select_role.bind(i))
				summary+="%02d h    %d CR    %s\n"%[Work.ROLES[i][4],Work.salary(i,d.xp[i]),g.venues.NAMES[Work.ROLES[i][2]]]
			m.btn(t("Más ofertas","Més ofertes")+"  %d/4"%(browse+1),func():browse=(browse+1)%4;m.open("jobs50"))
			panel(t("Ofertas","Ofertes")+"  /  %d–%d"%[browse*5+1,browse*5+5],summary,t("Hora de apertura, sueldo y punto de salida. Tienes seis horas para fichar.","Hora d’obertura, sou i punt de sortida. Tens sis hores per fitxar."))
		"offer50":
			back="jobs50"
			m.btn(t("Aceptar empleo","Accepta feina"),hiring.bind(selected))
			panel(Work.title(selected,c.ca),Work.brief(selected,c.ca)[0],g.venues.NAMES[Work.ROLES[selected][2]]+" → "+g.venues.NAMES[Work.ROLES[selected][3]])
		"shift50":
			if not d.career:
				m.open("jobs50")
				return
			var i:int=d.career-1
			var start:int=Work.ROLES[i][4]
			var eligible:bool=d.step==0 and d.last!=d.day and g.climate.hour>=start and g.climate.hour<start+6
			m.btn("GPS · "+g.venues.NAMES[office()],gps.bind(office()))
			if at_office() and d.step:m.btn(t("Entregar","Lliura"),m.open.bind("task50"))
			if not d.step:
				if eligible and at_office():m.btn(t("Fichar","Fitxa"),punch)
				if not eligible:m.btn(t("Esperar al turno","Espera el torn"),advance_wait.bind(fposmod(start-g.climate.hour,24) if g.climate.hour!=start else 24.0,"shift50"))
				m.btn(t("Cambiar empleo","Canvia de feina"),m.open.bind("jobs50"))
			summary="%02d–%02d h   ·   %d CR   ·   "%[start,start+6,Work.salary(i,d.xp[i])]+t("Nivel","Nivell")+" %d/5\n\n"%(1+Work.level(d.xp[i]))
			summary+=Work.brief(i,c.ca)[0] if d.step else t("Marca el GPS y pulsa E a pie fuera del local. Un turno al día. Asciendes cada tres aciertos. Dos fallos seguidos suponen el despido.","Marca el GPS i prem E a peu fora del local. Un torn al dia. Ascendeixes cada tres encerts. Dos errors seguits suposen l’acomiadament.")
			panel(Work.title(i,c.ca),summary,calendar()+"   ·   "+g.climate.status())
		"task50":
			back="shift50"
			if d.career and at_office() and d.step:
				var brief:=Work.brief(d.career-1,c.ca)
				m.btn(t("Práctica · Hasta +90 CR","Pràctica · Fins a +90 CR"),practice.start)
				var first:int=(d.day+d.career)%2
				for i in 2:
					var pick:int=(i+first)%2
					m.btn(brief[pick+1],answer.bind(pick==0))
				panel(Work.title(d.career-1,c.ca),brief[0],t("La entrega consume dos horas.","El lliurament consumeix dues hores."))
		"driving":
			road.page()
			return
		"beyond":
			mystery.page()
			return
	m.btn(t("Volver","Torna"),m.open.bind(back))
func select_role(i:int)->void:
	selected=i
	g.menu.open("offer50")

# Only the resident currently in conversation needs a full 3D model.
var resident:Node3D
var visible_person:=-1
var street_market:Node3D
var last_season:=-2
var last_room:=-2
var last_time:=-1
func refresh_room()->void:
	var site:int=g.venues.inside
	var next:int=present() if active(1) and site>=0 and site!=11 and not g.venues.at_home else -1
	if is_instance_valid(resident) and next==visible_person and resident.get_parent()==g.venues.sets[site]:return
	if is_instance_valid(resident):resident.queue_free()
	resident=null
	visible_person=next
	if next<0:return
	var room:Node3D=g.venues.sets[site]
	resident=g.campaign.actor(Color(["b47448","2a7964","39547e","8a4c68"][next%4]))
	resident.reparent(room,false)
	resident.position=Vector3(1.7,0,-0.6)
	resident.rotation.y=2.37
	resident.show()
	var tag:=Label3D.new()
	resident.add_child(tag)
	tag.position.y=2.2
	tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	tag.modulate=MINT
	tag.pixel_size=0.009
	tag.text=name_of(next)+"  /  J"
	var nod:=resident.create_tween().set_loops()
	nod.tween_property(resident,"rotation:y",2.65,1.3)
	nod.tween_property(resident,"rotation:y",2.37,2.1)

func environment()->void:
	var season:int=((d.day-1)/7)%4 if active(1) else -1
	if season!=last_season:
		g.scenery.park.leaf_mat.set_shader_parameter("season",float(season))
		last_season=season
	var time:int=int(g.climate.hour)+d.day*24 if active(1) else -1
	if last_time==time and last_room==g.venues.inside:return
	last_time=time
	last_room=g.venues.inside
	refresh_room()
	var open:bool=active(1) and d.day%7==6 and g.climate.hour>=7 and g.climate.hour<15
	if open and not street_market:
		street_market=Node3D.new()
		g.add_child(street_market)
		street_market.position=g.venues.SITES[35]+Vector3(0,0,3.8)
		for index in 3:
			var p:=Vector3((index-1)*3.1,0,0)
			var col:=Color(["ba4037","cb7926","297766"][index])
			g.city.box(street_market,Vector3(2.6,0.93,0.86),p+Vector3.UP*0.52,Color("94623c"))
			for side in [-1,1]:
				g.city.cylinder(street_market,0.05,0.05,2.46,p+Vector3(1.23*side,1.24,0),Color("5b4636"))
			for i in 12:
				g.city.box(street_market,Vector3(0.23,0.07,1.9),p+Vector3((i-5.5)*0.23,2.4,0),col if i%2 else Color("fff0cc")).rotation.x=0.16
				g.city.cylinder(street_market,0.08,0.11,0.21,p+Vector3((i-5.5)*0.18,1.055,0.1),col,7)
		g.city.bake_parts(street_market,115)
	if street_market:street_market.visible=open

func attend_event()->void:
	if not active(1) or d.event_day==d.day or not Events.active(d.day,g.climate.hour):return
	var event:=Events.plan(d.day)
	if g.venues.inside!=event[2] or not g.venues.is_open(event[2]):return
	var old:=before()
	d.event_day=d.day
	d.event_count=mini(999999,d.event_count+1)
	d.vitals[4]=minf(100,d.vitals[4]+18)
	finish(old,-event[5],"weekend",Events.name_for(d.day,g.campaign.ca))
func leisure(id:String)->void:
	var m=g.menu
	var site:int=g.venues.inside
	if id=="weekend":
		if site<0:
			m.btn("Bar del Silenci · GPS",gps.bind(36))
			m.btn("La Figuera · GPS",gps.bind(5))
			m.btn("Ateneu · GPS",gps.bind(17))
			m.btn("Cafè de l’Estació · GPS",gps.bind(0))
		if site in [0,36]:m.btn(t("Recreativa · Señal","Recreativa · Senyal"),g.town.life.play)
		if site==36:m.btn(t("Dardos","Dards"),m.open.bind("darts"))
		if site in [3,4,5,6,36]:
			for i in 3:
				m.btn(["Pa amb tomàquet · 9 CR","Escalivada · 15 CR","Menú del dia · 24 CR"][i],eat.bind(i))
		if site==17 and g.climate.hour>=17 and g.climate.hour<23:m.btn(t("Cineclub · Entrar","Cineclub · Entra"),m.open.bind("film50"))
		var event:=Events.plan(d.day)
		if site<0:m.btn("GPS · "+Events.name_for(d.day,g.campaign.ca),gps.bind(event[2]))
		elif site==event[2] and d.event_day!=d.day and Events.active(d.day,g.climate.hour):
			m.btn(t("Participar","Participa")+(" · %d CR"%event[5] if event[5] else ""),attend_event)
		m.btn(t("Esperar 2 h","Espera 2 h"),advance_wait.bind(2,"weekend"))
		m.btn(t("Volver","Torna"),m.open.bind("daily"))
		var event_line:String=Events.status(d.day,g.climate.hour,g.campaign.ca)+"\n"+g.venues.NAMES[event[2]]
		if d.event_day==d.day:event_line+=" · "+t("Participación registrada","Participació registrada")
		panel(t("Agenda semanal","Agenda setmanal"),event_line+"\n\n"+t("Bar del Silenci · Dardos y recreativa.\nLa Figuera · Comida. Ateneu · Cine.\nVisita el lugar del evento en su horario.","Bar del Silenci · Dards i recreativa.\nLa Figuera · Menjar. Ateneu · Cinema.\nVisita el lloc de l'esdeveniment dins l'horari."),calendar()+"    "+g.climate.status()+" · "+t("Asistencias","Assistències")+" %d"%d.event_count)
		return
	var screen=preload("res://leisure.gd").new()
	screen.movie=id=="film50"
	screen.ca=g.campaign.ca
	screen.position=Vector2(470,174)
	screen.size=Vector2(700,400)
	screen.mouse_filter=Control.MOUSE_FILTER_IGNORE
	m.layer.add_child(screen)
	if not screen.movie:m.btn(t("Fijar X / Lanzar / Repetir","Fixa X / Llança / Repeteix"),screen.aim)
	m.btn(t("Salir","Surt"),m.open.bind("weekend"))
func eat(i:int)->void:
	if not active(1) or g.venues.inside not in [3,4,5,6,36]:return
	var old:=before()
	d.vitals[0]=minf(100,d.vitals[0]+[30,60,100][i])
	d.vitals[1]=minf(100,d.vitals[1]+[0,25,60][i])
	d.vitals[4]=minf(100,d.vitals[4]+10)
	finish(old,-[9,15,24][i],"weekend")

# A stall trades once per calendar day. All financial state lives in the
# existing simulation save. Customers buy from their own household budget.
const STALL_LIMITS:={"permit":1,"crates":36,"sold_day":999999,"sold":36,"revenue":720,"customers":46,"event_day":999999,"event_count":999999,"mystery_endings":7}
func market_event()->int:
	if d.day%7==6:return 1
	if g.climate.wetness>0.45:return 2
	return 3 if d.day%5==0 else 0
func buyers(price_cr:int)->Array:
	var ids:=[]
	var event:=market_event()
	for i in N:
		var bid:int=7+(i*7+d.day*11)%8+int(d.bond[i]/3)+int(valley.mood[i]/40)
		bid+=[0,2,-2,1][event]
		if price_cr>bid or valley.savings[i]<price_cr:continue
		if event!=1 and (d.day+i)%3!=0:continue
		ids.append(i)
	return ids
func trade_stall(cost:int)->void:
	if not active(1) or g.venues.inside!=35 or not g.venues.is_open(35):return
	var old:=before()
	match cost:
		0:
			if d.permit:return
			d.permit=1
			finish(old,-180,"stall80")
		1:
			if not d.permit or d.crates>24:return
			d.crates+=12
			finish(old,-72,"stall80")
		9,12,15:
			if not d.permit or d.sold_day==d.day or not d.crates:return
			var people:=buyers(cost)
			var count:=mini(d.crates,people.size())
			if count==0:return
			for i in count:
				var buyer:int=people[i]
				valley.savings[buyer]-=cost
			d.crates-=count
			d.sold_day=d.day
			d.sold=count
			d.revenue=count*cost
			d.customers=people.size()
			finish(old,d.revenue,"stall80")
func stall_page()->void:
	var m=g.menu
	var event:String=[t("Día normal","Dia normal"),t("Mercado de sábado","Mercat de dissabte"),t("Lluvia · menos demanda","Pluja · menys demanda"),t("Jornada gastronómica","Jornada gastronòmica")][market_event()]
	var line:=t("Fruta local · Coste 6 CR por caja","Fruita local · Cost 6 CR per caixa")+"\n"
	line+=t("Cajas","Caixes")+"  %d/36     ·     %d CR\n"%[d.crates,g.campaign.money()]
	if d.sold_day:
		line+=t("Última venta","Última venda")+"  %d / %d    ·    %+d CR\n"%[d.sold,d.customers,d.revenue-6*d.sold]
	if g.venues.inside!=35:
		m.btn("Mercat · GPS",gps.bind(35))
		line+=t("Entra con H en el Mercat de Caselles.","Entra amb H al Mercat de Caselles.")
	elif not g.venues.is_open(35):
		line+=t("Cerrado hasta las 7 h.","Tancat fins a les 7 h.")
	elif not d.permit:
		m.btn(t("Licencia · 180 CR","Llicència · 180 CR"),trade_stall.bind(0))
		line+=t("La licencia es un pago único.","La llicència és un pagament únic.")
	else:
		if d.crates<=24:m.btn(t("Comprar 12 cajas · 72 CR","Compra 12 caixes · 72 CR"),trade_stall.bind(1))
		if d.sold_day==d.day:
			line+=t("Venta cerrada hasta mañana.","Venda tancada fins demà.")
		elif d.crates:
			for price_cr in [9,12,15]:
				var n:=mini(d.crates,buyers(price_cr).size())
				if n:m.btn(t("Vender","Ven")+" %d × %d CR   ·   +%d CR"%[n,price_cr,n*(price_cr-6)],trade_stall.bind(price_cr))
			line+=t("Elige precio. Se muestra el margen sin licencia.","Tria preu. Es mostra el marge sense llicència.")
	m.btn(t("Volver","Torna"),m.open.bind("bag50"))
	panel("Mercat de Caselles   /   "+event,line,t("Una venta al día. El ahorro, la amistad y el ánimo de los vecinos influyen en las compras.","Una venda al dia. L’estalvi, l’amistat i l’ànim dels veïns influeixen en les compres."))

func display_stall(room:Node3D)->void:
	var old:=room.get_node_or_null("FruitStand")
	if old:
		room.remove_child(old)
		old.queue_free()
	if not d.permit or not active(1):return
	var display:=Node3D.new()
	display.name="FruitStand"
	room.add_child(display)
	display.position=Vector3(0,0,-room.depth+3.18)
	for i in 3:
		var x:float=(i-1)*1.44
		g.city.box(display,Vector3(1.34,0.12,0.66),Vector3(x,1.24,0),Color("815039"))
		for j in 12:
			if i*12+j>=d.crates:break
			var fruit:=Vector3(x-0.44+(j%4)*0.29,1.39,-0.23+(j/4)*0.21)
			g.city.oval(display,fruit,Vector3(0.13,0.13,0.11),Color(["ce4332","e1a236","9db447"][i]))
	g.city.bake_parts(display,60)
	var sign:=Label3D.new()
	display.add_child(sign)
	sign.position=Vector3(0,2.4,0)
	sign.pixel_size=0.006
	sign.text="FRUITA DEL VALLÈS    /    %d    ·    J"%d.crates

# A resident buys at most once per day, sharing the daily meeting limit.
func request_item(i:int)->int:
	if g.climate.wetness>0.45:return 0
	if destination(i) in [19,20,21,22] or valley.mood[i]<35:return 1
	return (d.day+i)%3

func request_name(i:int)->String:
	return [t("Bocadillo","Entrepà"),t("Agua","Aigua"),t("Jabón","Sabó")][request_item(i)]

func offer_price(i:int)->int:
	var amount:=price(request_item(i))+3+mini(4,d.bond[i]/2)
	return amount if valley.savings[i]>=amount+40 else 0

func help_resident(i:int,item:int,quoted:int)->void:
	if not active(1) or i<0 or i>=N or present()!=i:return
	if request_item(i)!=item or not d.stock[item] or offer_price(i)!=quoted:return
	var old:=before()
	var product:=request_name(i)
	var previous_mood:int=valley.mood[i]
	d.stock[item]-=1
	d.met[i]=d.day
	d.bond[i]=mini(10,d.bond[i]+(3 if quoted==0 else 1))
	valley.savings[i]-=quoted
	valley.mood[i]=mini(100,previous_mood+(18 if quoted==0 else 8))
	finish(old,quoted,"friends",name_of(i)+"  ·  "+product)

func street_person()->int:
	if not active(1) or g.driving or g.venues.inside>=0 or g.patrol.level:return -1
	var best:=2.5*2.5
	var found:=-1
	for actor in g.population.actors:
		if actor.motor or not actor.body.visible or not actor.has("tag") or not actor.tag.visible or actor.stun>0:continue
		var i:int=actor.get("resident_id",-1)
		if i<0 or d.met[i]==d.day:continue
		var delta:Vector3=actor.body.position-g.character.position
		if delta.length_squared()>=best:continue
		var eye:Vector3=g.character.position+Vector3.UP*1.35
		var ray:=PhysicsRayQueryParameters3D.create(eye,eye+delta,1,[g.character.get_rid()])
		if not g.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():continue
		best=delta.length_squared()
		found=i
	return found

func product(i:int)->String:
	return [t("Bocadillo","Entrepà"),t("Agua","Aigua"),t("Jabón","Sabó")][i]

func shelf_pos(room:Node3D,i:int)->Vector3:
	return Vector3(1.95-room.span,0,1.65*(1-i))

func shelves(room:Node3D)->void:
	for i in 3:
		var tag:=Label3D.new()
		room.add_child(tag)
		tag.position=shelf_pos(room,i)+Vector3.UP*2.06
		tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		tag.pixel_size=0.005
		tag.font_size=32
		tag.outline_size=8
		tag.modulate=GOLD
		tag.text=product(i)+" · %d CR"%price(i)
		for j in 3:
			var p:=shelf_pos(room,i)+Vector3(0,1.81,(j-1)*0.32)
			if i==1:g.city.cylinder(room,0.055,0.085,0.31,p,Color("4793bc"))
			else:g.city.box(room,Vector3(0.23,0.12,0.2),p,Color("edb269" if i==0 else "a4ebd0"))

func shelf()->int:
	if not active(1) or g.venues.inside!=35:return -1
	var room:Node3D=g.venues.sets[35]
	if not room:return -1
	var p:Vector3=g.character.position-room.position
	var i:=clampi(roundi(1-p.z/1.65),0,2)
	return i if p.distance_to(shelf_pos(room,i))<1.38 else -1

func counter(i:int)->void:
	if shelf()!=i:return
	if not g.venues.is_open(35):
		g.note(t("Cerrado","Tancat"))
		return
	if d.stock[i]>=9:
		g.note(t("Mochila llena","Motxilla plena"))
		return
	var old:=before()
	d.stock[i]+=1
	finish(old,-price(i),"",product(i)+" × %d"%d.stock[i])

func depart(site:int)->void:
	if not active(1) or g.venues.inside!=11:return
	g.venues.leave()
	gps(site)

# Accept only safe free-life stops. Interior coordinates are never serialized.
func stop_snapshot()->Dictionary:
	if not active(1) or g.patrol.level or g.cargo or g.stolen or g.driving or g.town.job>=0 or g.town.life.bus!=null or g.town.rail_time>0:return {}
	var site:int=g.venues.inside
	var record:={"point":g.venues.last if site>=0 else g.character.position,"yaw":g.venues.heading if site>=0 else g.yaw,"room":site,"terrain":g.use_landscape}
	if g.car==g.blue:
		record.car=g.blue.position
		record.angle=g.blue.rotation.y
	return record

func clear_pose(p:Variant,angle:Variant,body:CharacterBody3D)->bool:
	if p is not Vector3 or not p.is_finite() or absf(p.y)>0.1:return false
	if angle is not float or not is_finite(angle):return false
	var b:Array=g.city.bounds
	if p.x<b[0]+0.7 or p.x>b[1]-0.7 or p.z<b[2]+0.7 or p.z>b[3]-0.7:return false
	var query:=PhysicsShapeQueryParameters3D.new()
	var shape:CollisionShape3D=body.get_child(0)
	query.shape=shape.shape
	query.transform=Transform3D(Basis(Vector3.UP,angle),Vector3(p.x,0.025,p.z))*shape.transform
	query.collision_mask=3
	query.exclude=[body.get_rid()]
	return g.get_world_3d().direct_space_state.intersect_shape(query,1).is_empty()

func resume_stop(data:Variant)->void:
	if data is not Dictionary or not active(1) or g.driving or g.venues.inside>=0 or g.town.job>=0:return
	if not clear_pose(data.get("point"),data.get("yaw"),g.character):return
	g.character.position=Vector3(data.point.x,0,data.point.z)
	g.character.velocity=Vector3.ZERO
	g.yaw=data.yaw
	g.character.rotation.y=g.yaw
	if g.car==g.blue and clear_pose(data.get("car"),data.get("angle"),g.blue):
		g.blue.position=Vector3(data.car.x,0,data.car.z)
		g.blue.rotation.y=data.angle
	g.use_landscape=data.get("terrain",false)==true and road.Terrain.available()
	var site:Variant=data.get("room")
	if site is int and site>=0 and site==g.venues.nearby() and g.venues.is_open(site):g.venues.visit()
	g.update_camera(1)

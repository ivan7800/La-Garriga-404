extends RefCounted
# Optional short investigation. All markers are on public routes, outside rooms.
var g:Node3D
var relic:Node3D
var ring:Node3D
var label:Label3D
var last:=-1
var layers:={}
const SITES:=[0,16,34,14,25,0]
const TEXT:=[
["Un billete húmedo. Destino: tu casa. Al dorso, el sello del archivo.","Un bitllet humit. Destinació: casa teva. Al dors, el segell de l’arxiu."],
["La ficha de tu calle dice «demolida antes de nacer». Hay una tira de negativos.","La fitxa del teu carrer diu «enderrocat abans de néixer». Hi ha una tira de negatius."],
["En las fotos del puente la gente mira al río. Los reflejos miran hacia ti.","A les fotos del pont la gent mira el riu. Els reflexos et miren a tu."],
["Del agua sale tu voz de niño, leyendo la frecuencia de Ràdio Riu.","De l’aigua surt la teva veu de petit, llegint la freqüència de Ràdio Riu."],
["La emisión lleva treinta años repitiendo el mismo minuto. En el andén esperan una respuesta.","L’emissió fa trenta anys que repeteix el mateix minut. A l’andana esperen una resposta."],
["El último tren llega sin vías. El revisor tiene la cara de tu padre. Te ofrece su asiento.","L’últim tren arriba sense vies. El revisor té la cara del teu pare. T’ofereix el seient."]]
var tune:=""
var archive_index:=0
var archive_end:=0
const DIGITS:="71492"
const ENDS:=[

["Al amanecer, la estación está vacía. En tu bolsillo hay dos billetes de vuelta.","Quan es fa de dia, l’estació és buida. A la butxaca hi ha dos bitllets de tornada."],
["Las ventanas del tren se encienden una a una. En todas, tú te quedas en el andén.","Les finestres del tren s’encenen una a una. A totes, et quedes a l’andana."],
["Por primera vez dan las 03:05. El revisor baja del tren y te pide que le enseñes el pueblo.","Per primer cop són les 03:05. El revisor baixa del tren i et demana que li ensenyis el poble."]]
func t(es:String,ca:String)->String:return g.campaign.tr2(es,ca)
func target()->Vector3:return g.venues.SITES[SITES[mini(5,g.sim.d["case"])]]
func goal()->String:
	if g.sim.d["case"]==6:return t("La decisión · J","La decisió · J")
	return "%d/6 · %s"%[g.sim.d["case"]+1,g.venues.NAMES[SITES[g.sim.d["case"]]]]
func begin()->void:
	tune=""
	if g.sim.d.ending:
		g.sim.d["case"]=0
		g.sim.d.ending=0
	g.menu.pinned=101
	g.campaign.tell(t("03:04. La estación acaba de pronunciar tu nombre. Investiga a pie con E.","03:04. L’estació acaba de pronunciar el teu nom. Investiga a peu amb E."))
func exit_case()->void:
	if g.menu.pinned==101:g.menu.pinned=-1
	if relic:
		relic.queue_free()
		relic=null
	last=-1
	for body in layers:
		if is_instance_valid(body):body.collision_layer=layers[body]
	layers.clear()
	g.population.show()
	g.climate.other_side=false
	g.climate.env.fog_density=0.002
	g.climate.advance(0)
func near()->bool:
	return not g.driving and not g.patrol.level and g.venues.inside<0 and g.character.position.distance_to(target())<7
func inspect()->bool:
	if not near():return false
	var d:Dictionary=g.sim.d
	if d["case"]<6:
		d["case"]+=1
		if not g.campaign.save():
			d["case"]-=1
			return true
		g.route()
	g.menu.open("beyond")
	return true
func decide(n:int)->void:
	var d:Dictionary=g.sim.d
	if d["case"]!=6 or not g.sim.active(3) or n not in [1,2,3]:return
	if n==3 and tune!=DIGITS.reverse():return
	var old_mask:int=d.mystery_endings
	d.mystery_endings|=1<<(n-1)
	d.ending=n
	d.kind=0
	if not g.campaign.save():
		d.kind=3
		d.ending=0
		d.mystery_endings=old_mask
		return
	exit_case()
	g.menu.close()
	g.route()
	g.campaign.tell(ENDS[n-1][int(g.campaign.ca)])
func page()->void:
	var m=g.menu
	var step:int=g.sim.d["case"]
	var body:String=TEXT[step-1][int(g.campaign.ca)] if step else t("A las 03:04 se borraron todos los nombres del padrón. Sigue la luz en los exteriores e investiga a pie con E.","A les 03:04 es van esborrar tots els noms del padró. Segueix la llum a l’exterior i investiga a peu amb E.")
	g.sim.panel(t("El otro lado","L’altre costat")+"  /  03:04",body,goal())
	if step==6:
		m.btn(t("Romper el billete","Trenca el bitllet"),decide.bind(1))
		m.btn(t("Subir al tren","Puja al tren"),decide.bind(2))
	else:m.btn(t("Seguir la señal","Segueix el senyal"),m.close)
	if step>0:m.btn(t("Cuaderno de frecuencias","Quadern de freqüències"),m.open.bind("diary60"))
	m.btn(t("Expediente 03:04","Expedient 03:04"),m.open.bind("case_archive"))
	m.btn(t("Salir y conservar pistas","Surt i conserva les pistes"),g.sim.choose.bind(0))
func build()->void:
	relic=Node3D.new()
	g.add_child(relic)
	ring=Node3D.new()
	relic.add_child(ring)
	for i in 16:
		var a:=TAU*i/16
		var sliver:MeshInstance3D=g.city.box(ring,Vector3(0.06,0.27,0.05),Vector3(cos(a),sin(a),0),Color("3bcfac"))
		sliver.rotation.z=a
		sliver.material_override.emission_enabled=true
		sliver.material_override.emission=Color("69ffd6")
		sliver.visibility_range_end=90
	label=Label3D.new()
	relic.add_child(label)
	label.position.y=3.0
	label.text="03:04"
	label.modulate=Color("9effdf")
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.pixel_size=0.016
	label.visibility_range_end=65
func tick(dt:float)->void:
	if not relic:
		build()
		for actor in g.population.actors:
			layers[actor.body]=actor.body.collision_layer
			actor.body.collision_layer=0
	if last!=g.sim.d["case"]:
		last=g.sim.d["case"]
		relic.position=target()
		if last>=5 and not relic.has_node("LastTrain"):
			var ghost:Node3D=g.scenery.train[0].duplicate()
			relic.add_child(ghost)
			ghost.position=Vector3(5,1.4,0)
			ghost.rotation=Vector3(0,0.2,0.11)
			ghost.scale=Vector3.ONE*0.86
			ghost.name="LastTrain"
	ring.position.y=1.6+0.18*sin(g.climate.elapsed*1.6)
	ring.rotation.y+=dt*0.52
	g.climate.env.fog_light_color=Color("14343d")
	g.climate.env.fog_density=0.027
	g.climate.env.ambient_light_color=Color("54b4ac")
	g.population.hide()

func dial(k:int)->void:
	if not g.sim.active(3) or g.sim.d["case"]!=6 or k<0 or k>=DIGITS.length() or tune.length()>=5:return
	tune+=DIGITS[k]
	if tune.length()==5 and tune!=DIGITS.reverse():
		tune=""
		g.menu.message=t("Solo estática. Prueba en sentido contrario.","Només soroll. Prova en sentit contrari.")
	g.menu.open("diary60")
func diary()->void:
	var m=g.menu
	var step:int=g.sim.d["case"]
	var body:=""
	for i in mini(step,5):
		body+=g.venues.NAMES[SITES[i]]+"     /     "+DIGITS[i]+"\n"
	if step==6:
		if tune==DIGITS.reverse():m.btn(t("Emitir el minuto perdido","Emet el minut perdut"),decide.bind(3))
		else:
			for i in [3,0,2,4,1]:m.btn("Ràdio Riu   ·   "+DIGITS[i],dial.bind(i))
			m.btn(t("Borrar","Esborra"),func():tune="";m.open("diary60"))
	m.btn(t("Volver","Torna"),m.open.bind("beyond"))
	g.sim.panel("Ràdio Riu   ·   "+tune,body,t("En el cristal del último tren, el viaje empieza por el final.","Al vidre de l’últim tren, el viatge comença pel final."))

func unlocked_clues()->int:
	return TEXT.size() if g.sim.d.mystery_endings else clampi(g.sim.d["case"],0,TEXT.size())
func ending_known(n:int)->bool:
	return n>=1 and n<=ENDS.size() and (g.sim.d.mystery_endings & (1<<(n-1)))!=0
func archive_move(delta:int)->void:
	archive_index=clampi(archive_index+delta,0,maxi(0,unlocked_clues()-1))
	g.menu.open("case_archive")
func archive_result(n:int)->void:
	if not ending_known(n):return
	archive_end=n
	g.menu.open("case_result")
func archive_page()->void:
	var m=g.menu
	var count:=unlocked_clues()
	archive_index=clampi(archive_index,0,maxi(0,count-1))
	var details:=t("Todavía no has recogido ninguna pista.","Encara no has recollit cap pista.")
	if count:
		details="%02d / %02d   ·   "%[archive_index+1,count]+g.venues.NAMES[SITES[archive_index]]+"\n\n"+TEXT[archive_index][int(g.campaign.ca)]
		if archive_index>0:m.btn(t("Pista anterior","Pista anterior"),archive_move.bind(-1))
		if archive_index<count-1:m.btn(t("Siguiente pista","Pista següent"),archive_move.bind(1))
	var total:=0
	for n in range(1,4):
		if ending_known(n):
			total+=1
			m.btn(t("Leer desenlace","Llegeix el desenllaç")+" %d"%n,archive_result.bind(n))
	m.btn(t("Volver","Torna"),m.open.bind("beyond" if g.sim.active(3) else "echoes"))
	g.sim.panel(t("Expediente 03:04","Expedient 03:04"),details,t("Pistas encontradas","Pistes trobades")+" %d/6 · "%count+t("Desenlaces descubiertos","Desenllaços descoberts")+" %d/3"%total)
func result_page()->void:
	var m=g.menu
	m.btn(t("Volver al expediente","Torna a l'expedient"),m.open.bind("case_archive"))
	g.sim.panel(t("Desenlace registrado","Desenllaç registrat"),ENDS[archive_end-1][int(g.campaign.ca)] if ending_known(archive_end) else t("Aún no descubierto.","Encara no descobert."),t("Los desenlaces persisten cuando repites el caso.","Els desenllaços es mantenen quan repeteixes el cas."))

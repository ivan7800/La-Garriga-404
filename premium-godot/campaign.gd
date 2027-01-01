extends Node3D
const Story=preload("res://story.gd")
const GOODS:=["Botiquín","Pistola deportiva","Munición × 12","Piso en Banys","Cafetería","Furgoneta","Bicicleta","Moto"]
const COST:=[90,600,100,1800,2300,1600,220,950]
const GOODS_CA:=["Farmaciola","Pistola esportiva","Munició × 12","Pis als Banys","Cafeteria","Furgoneta","Bicicleta","Moto"]
var game:Node3D
var play_seconds:=0.0
var chapter:=0
var errands:=0
var truth:=0
var echoes=preload("res://echoes.gd").new()
var mode:=0
var phase:=0
var cash:=0
var signal_step:=0
var pont_step:=0
var bank:=0
var negatives:=0
var engine_level:=0
var brake_level:=0
var paint:=0
var station:=0
const PAINTS:=["296a78","eec465","93352e","314064","ced9ce","34363f"]
func exchange(amount:int)->bool:
	if amount==0 or amount>money() or -amount>bank:return false
	bank+=amount
	cash-=amount
	if save():return true
	bank-=amount
	cash+=amount
	return false
func upgrade(item:int)->String:
	var local_shop:bool=game.venues.inside==37 and game.blue.position.distance_to(game.venues.SITES[37])<12 and absf(game.car_speed)<0.6
	if (not local_shop and not game.parked(game.SHOP)) or game.patrol.level or game.car!=game.blue:
		return tr2("Aparca el Turó GT en T sin alerta.","Aparca el Turó GT a T sense alerta.")
	if item<0 or item>2:return ""
	if (item==0 and engine_level>=3) or (item==1 and brake_level>=3):return tr2("Nivel máximo","Nivell màxim")
	var price:int=[650,450,120][item]
	if money()<price:return tr2("Saldo insuficiente","Saldo insuficient")
	cash-=price
	if item==0:engine_level+=1
	elif item==1:brake_level+=1
	else:
		paint=(paint+1)%PAINTS.size()
		game.repaint()
	if not save():return tr2("Error de guardado","Error de desament")
	return tr2("Mejora instalada","Millora instal·lada")
var health:=100
var energy:=100.0
var ammo:=0
var kits:=1
var medals:=0
var bag:=0
var ca:=false
var radio:=false
var wing:Node3D
const CREWS:=["Cendra","Els del Pont","La Pedrera","Set Claus","Els del Vapor"]
var faction:=0
var flank_time:=0.0
var rival:Node3D
var contact:Node3D
var nameplate:Label3D
var enemy_hp:=100
var combat_clock:=0.0
var last_shot:=false
var punch_side:=1.0
var pending_strike:=false
var warning:=false
const ATTACK_PERIOD:=[1.55,1.55,1.85,1.42,1.7]
var reload_time:=0.0
var timer:=0.0
var cover:=false
var choice:=false
var lines:=""
var line_time:=0.0
var secrets:=0
var pickups:Array[Node3D]=[]
var serial:=0
var last_slot:=-1
var auto_time:=0.0
var incident:=""
var prefix:=""
var kills:=0
var notice:=0.0
var started:=false

func tr2(es:String,cat:String)->String:return cat if ca else es
func actor(tint:Color)->Node3D:
	var root:=Node3D.new()
	add_child(root)
	var city:Node3D=game.city
	var skin:=preload("res://portrait.gd").complexion(3)
	var neck:MeshInstance3D=city.cylinder(root,0.062,0.081,0.192,Vector3.UP*1.531,skin)
	neck.name="Neck"
	var trousers:=Node3D.new()
	root.add_child(trousers)
	city.cylinder(root,0.087,0.101,0.054,Vector3.UP*1.48,tint.lightened(0.1))
	var portrait=preload("res://portrait.gd").new()
	root.add_child(portrait)
	portrait.name="Portrait"
	portrait.position.y=1.708
	portrait.design(city,3)
	for side in [-1,1]:
		var denim:=Color("2e3544")
		var stance:=Vector3(0.11*side,0,0.043*side)
		city.cylinder(trousers,0.109,0.077,0.45,stance+Vector3.UP*0.681,denim)
		city.oval(trousers,stance+Vector3.UP*0.461,Vector3(0.078,0.081,0.082),denim)
		city.cylinder(trousers,0.078,0.064,0.357,stance+Vector3.UP*0.27,denim.darkened(0.08))
		city.oval(trousers,stance+Vector3(0,0.078,-0.047),Vector3(0.087,0.078,0.165),Color("302f37"))
		var arm:=Node3D.new()
		city.oval(root,Vector3(side*0.087,1.451,-0.092),Vector3(0.123,0.042,0.053),tint.lightened(0.12)).rotation.z=side*0.07
		root.add_child(arm)
		arm.name="Left" if side<0 else "Right"
		arm.position=Vector3(side*0.221,1.384,0)
		arm.rotation.z=side*0.112
		city.cylinder(arm,0.086,0.063,0.326,Vector3(0,-0.159,0),tint.darkened(0.15)).name="Sleeve"
		var elbow:=Node3D.new()
		arm.add_child(elbow)
		elbow.name="Elbow"
		elbow.position.y=-0.302
		elbow.rotation=Vector3(0.23,0,-0.17*side)
		city.oval(elbow,Vector3.ZERO,Vector3(0.064,0.065,0.066),skin).material_override=neck.material_override
		city.cylinder(elbow,0.063,0.036,0.247,Vector3.DOWN*0.123,skin).material_override=neck.material_override
		city.cylinder(elbow,0.041,0.042,0.026,Vector3.DOWN*0.224,Color("cda670"))
		city.oval(elbow,Vector3.DOWN*0.292,Vector3(0.036,0.079,0.048),skin).material_override=neck.material_override
		city.oval(elbow,Vector3(-side*0.024,-0.282,-0.04),Vector3(0.017,0.04,0.018),skin).material_override=neck.material_override
	city.bake_parts(trousers,145)
	var coat:MeshInstance3D=city.cylinder(root,0.213,0.205,0.56,Vector3.UP*1.165,tint,16)
	coat.scale.z=0.69
	city.oval(root,Vector3.UP*1.399,Vector3(0.244,0.088,0.15),tint).name="Yoke"
	coat.name="Coat"
	for j in 4:city.oval(root,Vector3(0.018,1.01+j*0.081,-0.142-0.005*j),Vector3(0.011,0.011,0.009),Color("d6aa59"))
	city.box(root,Vector3(0.01,0.51,0.016),Vector3(0,1.16,-0.145),Color("ecd1a3"))
	for side in [-1,1]:
		var lapel:Node3D=city.box(root,Vector3(0.047,0.178,0.018),Vector3(side*0.058,1.367,-0.158),Color("243846"))
		lapel.rotation.z=-side*0.42
		city.box(root,Vector3(0.124,0.036,0.032),Vector3(side*0.133,1.105,-0.142),Color("263744"))
	for side in [-1,1]:
		city.oval(root,Vector3(0.206*side,1.377,0),Vector3(0.104,0.095,0.119),tint).name="Shoulder"+str(side)
	root.hide()
	return root

func setup(owner_game:Node3D)->void:
	game=owner_game
	prefix=game.progress.prefix+"-life-"
	rival=actor(Color("af3438"))
	wing=actor(Color("433761"))
	contact=actor(Color("239b9a"))
	nameplate=Label3D.new()
	contact.add_child(nameplate)
	nameplate.position.y=2.15
	nameplate.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	nameplate.visibility_range_end=45
	for i in 10:
		var obj:Node3D=game.city.box(self,Vector3(0.46,0.32,0.15),Story.point(i+4)+Vector3(1.7,0.86,0),Color("eac045"))
		pickups.append(obj)
	if not game.test_mode:restore()
	if game.stage==11 and not started:mode=1
	sync()

func owned(i:int)->bool:return (bag & (1<<i))!=0
func money()->int:return game.credits+cash
func active()->bool:return (mode==1 and chapter<45) or (mode==2 and errands<80)
func task()->Array:return Story.job(errands if mode==2 else chapter,mode==2) if active() else []
var midway:=false
func leg()->int:return 8 if phase==1 and task().size()>8 and not midway else 1+phase
func location()->Vector3:return Story.point(task()[leg()]) if active() else Vector3.ZERO
func title()->String:
	if not active():return ending() if chapter==45 else tr2("Exploración libre","Exploració lliure")
	return task()[6 if ca else 4]
func ending()->String:
	if truth>=5:return tr2("Puertas abiertas · Las familias recuperan la escuela y el archivo.","Portes obertes · Les famílies recuperen l’escola i l’arxiu.")
	if truth==4:return tr2("La beca · La indemnización paga los estudios de seis familias.","La beca · La indemnització paga els estudis de sis famílies.")
	var index:=0 if truth>=2 else (1 if truth==1 else 2)
	return Story.FI[index] if ca else Story.ENDS[index]
func label()->String:
	if not active():return tr2("Exploración libre · J teléfono","Exploració lliure · J telèfon")
	var t:=task()
	var action:String=tr2("Busca a ","Busca ")+Story.PEOPLE[t[0]] if phase==0 else tr2("Entrega a pie","Lliura a peu")
	if phase==1:
		match t[3]:
			"drive":action=tr2("Aparca","Aparca")
			"escape":action=tr2("Huye y aparca","Fuig i aparca")
			"fight":action=tr2("A pie · Reduce al rival","A peu · Redueix el rival") if enemy_hp>0 else tr2("Recoge la prueba","Recull la prova")
			"timed":action=tr2("Aparca","Aparca")+" %d s"%ceili(timer)
			"foot":action=tr2("Solo a pie","Només a peu")
			"choice":action=tr2("Decide a pie","Decideix a peu")
	if phase==0 and t[3] in ["drive","escape","timed"]:action=tr2("Aparca con ","Aparca amb ")+Story.PEOPLE[t[0]]
	return ("1/2 · " if leg()==8 else ("2/2 · " if midway else ""))+action+" · "+Story.SITES[t[leg()]]
func tell(text:String)->void:
	lines=text
	line_time=7
func sync()->void:
	contact.visible=active() and phase==0 or game.film.remaining>0
	warning=false
	pending_strike=false
	rival.visible=active() and phase==1 and task()[3]=="fight" and enemy_hp>0
	if contact.visible and game.film.remaining<=0:
		contact.position=location()+Vector3(1.8,0,0)
		var who:int=task()[0]
		nameplate.text=Story.PEOPLE[who]
		var fabric:=Color(["267270","974837","405381","845234","a75365","477855","314862","93384c","4b6c81","494052","a06d33","4c443f","704975","587264","c59252"][who])
		contact.get_node("Coat").material_override.albedo_color=fabric
		contact.get_node("Yoke").material_override.albedo_color=fabric
		for side in ["Left","Right"]:contact.get_node(side+"/Sleeve").material_override.albedo_color=fabric.darkened(0.18)
		contact.get_node("Portrait").design(game.city,who)
		contact.get_node("Neck").material_override.albedo_color=preload("res://portrait.gd").complexion(who)
		for side in [-1,1]:contact.get_node("Shoulder"+str(side)).material_override.albedo_color=fabric
	wing.visible=rival.visible
	if rival.visible:
		rival.position=location()
		faction=(chapter/4 if mode==1 else errands)%5
		var road:AStar3D=game.patrol.network
		var node:=road.get_closest_point(rival.position)
		var neighbors:=road.get_point_connections(node)
		wing.position=road.get_point_position(neighbors[0]) if not neighbors.is_empty() else rival.position+Vector3.RIGHT
		wing.get_node("Coat").material_override.albedo_color=Color(["f7ad3a","42bfa6","b03c46","6189c2","aa75b6"][faction])
	for i in pickups.size():pickups[i].visible=(secrets & (1<<i))==0

func switch(value:int)->void:
	if game.patrol.level>0 or game.stolen or game.cargo or choice:return
	if value!=3:
		game.town.cancel()
		game.sim.leave()
	mode=value
	started=true
	cancel()
	save()
func cancel()->void:
	midway=false
	phase=0
	choice=false
	timer=0
	enemy_hp=100
	flank_time=0
	combat_clock=0
	cover=false
	sync()
func ready_at_site()->bool:
	if not active() or game.venues.inside>=0 or game.patrol.level:return false
	if task()[3] in ["drive","escape","timed"]:return game.parked(location())
	return not game.driving and game.character.position.distance_to(location())<4.8
func nearby_prompt()->String:
	if not active():return ""
	if rival.visible and game.active_position().distance_to(location())<18:return tr2("Q golpear · T disparar · Z cubrirse","Q colpejar · T disparar · Z cobrir-se")
	if phase==0 and not game.patrol.level and game.venues.inside<0 and task()[3] in ["drive","escape","timed"] and game.active_position().distance_to(location())<=8:
		if not game.driving:
			return tr2("J · Pedir coche al contacto (incluye asistencia)","J · Demana cotxe al contacte (inclou assistència)")
		if game.venues.fuel<20 or game.condition.parts(game.car).x>=80:
			return tr2("Avería o reserva · Baja y pide coche con J","Avaria o reserva · Baixa i demana cotxe amb J")
	if not ready_at_site():return ""
	return game.prefs.letters[4]+" / Y   ·   "+(tr2("Hablar","Parlar") if phase==0 else tr2("Completar","Completar"))
func interact()->bool:
	if not ready_at_site():return false
	var t:=task()
	if phase==0:
		if mode==1 and not game.test_mode:game.film.begin(game)
		tell(Story.PEOPLE[t[0]]+"   /   "+t[7 if ca else 5])
		phase=1
		timer=660 if t.size()>8 else 240
		enemy_hp=100
		if t[3]=="escape":
			game.patrol.start(game.car.position,2,location())
			game.patrol.response=3.0
		sync()
		return true
	if leg()==8:
		midway=true
		if not game.test_mode:save()
		if mode==1:
			tell(Story.EVIDENCE[chapter][2 if ca else 1])
		else:tell(tr2("Primera parada completada","Primera parada completada")+" · "+Story.SITES[t[2]])
		return true
	if t[3]=="fight" and enemy_hp>0:return false
	if t[3]=="choice":
		choice=true
		return true
	finish()
	return true
func decide(publicize:bool)->void:
	if not choice:return
	echoes.decide(chapter,publicize)
	if publicize:truth+=1
	else:cash+=500
	finish()
	tell(tr2("Nuevo mensaje · J → Ecos","Missatge nou · J → Ecos"))
func finish()->void:
	var reward:=350+25*chapter if mode==1 else 240+errands*5
	if owned(4):reward+=120
	if mode==2 and (echoes.resolved & echoes.printed):reward+=75
	if mode==1:chapter+=1
	else:errands+=1
	cash+=reward
	tell(ending() if mode==1 and chapter==45 else tr2("Encargo completado","Encàrrec completat")+"   +%d CR"%reward)
	cancel()
	save()

func buy(i:int)->bool:
	if i<0 or i>=8+game.Fleet.MODELS.size():return false
	var cost:int=COST[i] if i<8 else game.Fleet.price(i)
	if money()<cost or (owned(i) and i not in [0,2]):return false
	if i==2 and not owned(1):return false
	cash-=cost
	bag|=1<<i
	if i==0:kits+=1
	if i in [1,2]:ammo+=12
	save()
	return true
func hit(ranged:bool)->bool:
	if not rival.visible or game.driving or reload_time>0:return false
	var p:Vector3=game.active_position()
	var opponent:=rival
	if wing.visible and p.distance_to(wing.position)<p.distance_to(rival.position):opponent=wing
	var d:=p.distance_to(opponent.position)
	if d>(24 if ranged else 2.8):return false
	if ranged and (ammo<=0 or not owned(1)):return false
	if not ranged and energy<12:return false
	var ray:=PhysicsRayQueryParameters3D.create(p+Vector3.UP,opponent.position+Vector3.UP,1,[game.character.get_rid()])
	if not game.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():return false
	if ranged:ammo-=1
	else:energy-=12
	last_shot=ranged
	if not ranged:punch_side=-punch_side
	game.ambience.impact(15 if ranged else 8,false,game.prefs.gain(1))
	reload_time=0.36
	enemy_hp-=55 if ranged else 35
	if enemy_hp<=50:wing.hide()
	if enemy_hp<=0:
		kills+=1
		sync()
	return true
func tick(dt:float)->void:
	line_time=maxf(0,line_time-dt)
	reload_time=maxf(0,reload_time-dt)
	cover=not game.driving and Input.is_action_pressed("cover")
	if Input.is_action_just_pressed("heal") and kits>0 and health<100:
		kits-=1
		health=mini(100,health+55)
	# Accept one early melee tap in the final 100 ms of recovery.
	if game.driving or not rival.visible:pending_strike=false
	elif Input.is_action_just_pressed("strike") and reload_time<=0.1:pending_strike=true
	if pending_strike and reload_time<=0:
		pending_strike=false
		hit(false)
	if Input.is_action_just_pressed("fire"):hit(true)
	if not game.driving and (game.prefs.auto_run or Input.is_action_pressed("run")) and game.character.velocity.length()>3.5:energy=maxf(0,energy-13*dt)
	else:energy=minf(100,energy+8*dt)
	if active() and phase==1:
		if task()[3]=="timed":
			timer-=dt
			if timer<=0:
				cancel()
				tell(tr2("Se agotó el tiempo. Vuelve al contacto.","Temps exhaurit. Torna al contacte."))
		elif task()[3]=="foot" and game.driving:
			cancel()
			tell(tr2("Te han visto. Vuelve a pie.","T’han vist. Torna a peu."))
	if wing.visible and not game.driving and game.character.position.distance_to(rival.position)<18:
		flank_time+=dt
		var point:Vector3=game.character.position
		point.y=0
		var reach:float=[3.0,-2.0,1.3,-3.3,2.4][faction]
		if faction==3 and flank_time>1.3:reach=-reach
		if faction==4 and cover:reach*=0.35
		var offset:=rival.position.direction_to(point).cross(Vector3.UP)*reach
		var dest:=point+offset
		var ray:=PhysicsRayQueryParameters3D.create(wing.position+Vector3.UP,dest+Vector3.UP,1,[game.character.get_rid()])
		var space:=get_world_3d().direct_space_state
		for candidate in [dest,point-offset,point]:
			ray.to=candidate+Vector3.UP
			if space.intersect_ray(ray).is_empty():
				wing.position=wing.position.move_toward(candidate,dt*[1.9,2.8,1.55,2.4,2.15][faction])
				break
		if point.distance_to(wing.position)>0.1:wing.look_at(point)
		if flank_time>2.6 and wing.position.distance_to(point)<4:
			ray.to=point+Vector3.UP
			if space.intersect_ray(ray).is_empty():health-=7 if cover else 10
			flank_time=0
	warning=false
	if rival.visible and not game.driving:
		var d:float=rival.position.distance_to(game.character.position)
		if d<11 and Vector2(rival.position.x,rival.position.z).distance_to(Vector2(game.character.position.x,game.character.position.z))>0.05:
			var check:=PhysicsRayQueryParameters3D.create(rival.position+Vector3.UP,game.character.position+Vector3.UP,1,[game.character.get_rid()])
			var blocked:=not game.get_world_3d().direct_space_state.intersect_ray(check).is_empty()
			rival.look_at(Vector3(game.character.position.x,0,game.character.position.z))
			var period:float=ATTACK_PERIOD[faction]
			# Breaking line of sight cancels the last part of the wind-up.
			combat_clock=minf(combat_clock,period-0.42) if blocked else combat_clock+dt
			warning=not blocked and combat_clock>=period-0.4 and combat_clock<period
			if combat_clock>=period and not blocked:
				combat_clock=0
				health-=3 if cover else 14
	if health<=0:
		game.reset_position()
		health=100
		cash-=mini(money(),150)
		game.character.position=Story.point(8)
		tell(tr2("Urgencias · Alta médica","Urgències · Alta mèdica"))
		save()
	for i in pickups.size():
		var obj:=pickups[i]
		if obj.visible:
			obj.rotate_y(dt)
			if not game.driving and game.character.position.distance_to(obj.position)<1.9:
				secrets|=1<<i
				cash+=125
				obj.hide()
				tell(tr2("Documento oculto","Document ocult")+" +125 CR")
				save()
	auto_time+=dt
	if auto_time>=30 and not game.test_mode:
		auto_time=0
		save()

const Snapshot = preload("res://progress.gd")
const CHECKSUM := "; LG404 SHA256="
# Mandatory fields common to legacy life slots. Keep negative campaign cash
# valid, as the prologue pays credits separately. Inventory includes bit 32.
const LIMITS := {
	"chapter":45, "errands":80, "truth":5, "mode":3, "health":100,
	"bag":(1 << 33)-1, "secrets":1023, "coat":2, "weather":3,
	"blue":100, "red":100, "quality":3
}

static func valid_snapshot(cfg:ConfigFile)->bool:
	for key in LIMITS:
		var value = cfg.get_value("life",key,-1)
		if value is not int or value < 0 or value > LIMITS[key]:return false
	for key in ["n","cash","ammo","kits","kills"]:
		var value = cfg.get_value("life",key,"missing")
		if value is not int or (key!="cash" and value<0):return false
	var revision:int = cfg.get_value("life","n")
	if revision<1 or revision>9007199254740991:return false
	for key in ["ca","radio","started","mute","touch"]:
		if cfg.get_value("life",key,"missing") is not bool:return false
	for key in ["hour","fuel","seconds"]:
		var value = cfg.get_value("life",key,0 if key=="seconds" else -1)
		if typeof(value) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(value) or value<0:return false
		if (key=="hour" and value>24) or (key=="fuel" and value>100):return false
	return true

static func read_snapshot(path:String)->ConfigFile:
	if not FileAccess.file_exists(path):return null
	var body := FileAccess.get_file_as_string(path)
	# ConfigFile ignores comments, so older builds can still load new snapshots.
	if body.begins_with(CHECKSUM):
		var expected := body.get_slice("\n",0)
		body = body.substr(expected.length()+1)
		if expected != CHECKSUM + body.sha256_text():return null
	var cfg := ConfigFile.new()
	if cfg.parse(body)!=OK or not valid_snapshot(cfg):return null
	return cfg

func save()->bool:
	# Two independent snapshots. Previous campaign credits remain in the legacy file.
	var cfg:=ConfigFile.new()
	var values:={"known":echoes.known,"printed":echoes.printed,"resolved":echoes.resolved,"garage":game.condition.garage,"medals":medals,"negatives":negatives,"bank":bank,"motor":engine_level,"brakes":brake_level,"paint":paint,"station":station,"seconds":play_seconds,"n":serial+1,"chapter":chapter,"errands":errands,"truth":truth,"mode":mode,"cash":cash,"health":health,"ammo":ammo,"kits":kits,"bag":bag,"ca":ca,"radio":radio,"secrets":secrets,"kills":kills,"started":started,"fuel":game.venues.fuel,"coat":game.venues.coat,"hour":game.climate.hour,"weather":game.climate.weather,"blue":game.blue.get_meta("damage"),"red":game.red.get_meta("damage"),"mute":game.ambience.muted,"quality":game.quality,"touch":game.touch}
	if active() and phase==1:
		cfg.set_value("route","job",chapter if mode==1 else errands)
		cfg.set_value("route","mode",mode)
		cfg.set_value("route","midway",midway)
		cfg.set_value("route","seconds",timer)
		cfg.set_value("route","enemy",enemy_hp)
		cfg.set_value("route","alert",game.patrol.level)
	values["signal_step"]=signal_step
	values["pont_step"]=pont_step
	values["town"]=game.town.snapshot()
	values["shift"]=game.town.progress()
	values["living"]=game.town.life.snapshot()
	values["simulation"]=game.sim.d
	values["stop90"]=game.sim.stop_snapshot()
	values["valley"]=game.sim.valley.snapshot()
	values["prefs"]=game.prefs.snapshot()
	for key in values:cfg.set_value("life",key,values[key])
	var slot:=0 if last_slot==1 else 1
	var path:=prefix+str(slot)+".cfg"
	var body := cfg.encode_to_text()
	var content := CHECKSUM + body.sha256_text() + "\n" + body
	if not valid_snapshot(cfg) or not Snapshot.write_snapshot(path,content):
		game.note("Error al guardar")
		return false
	serial+=1
	last_slot=slot
	return true
func read_int(cfg:ConfigFile,key:String,limit:int)->int:
	var value=cfg.get_value("life",key,0)
	return clampi(value,0,limit) if typeof(value)==TYPE_INT else 0
func restore()->void:
	var best:ConfigFile
	for i in 2:
		var cfg := read_snapshot(prefix+str(i)+".cfg")
		if not cfg:continue
		var n:int = cfg.get_value("life","n")
		if n<=serial:continue
		best=cfg
		last_slot=i
		serial=n
	if not best:return
	for key in ["chapter","errands","truth","mode","cash","health","ammo","kits","bag","ca","radio","secrets","kills","started"]:
		set(key,best.get_value("life",key,get(key)))
	game.town.restore(best.get_value("life","town",[]))
	game.town.load_job(best.get_value("life","shift",[]))
	game.town.life.restore(best.get_value("life","living",[]))
	game.sim.restore(best.get_value("life","simulation",{}))
	game.sim.valley.restore(best.get_value("life","valley",[]))
	echoes.restore(read_int(best,"known",31),read_int(best,"printed",31),read_int(best,"resolved",31))
	signal_step=read_int(best,"signal_step",3)
	pont_step=read_int(best,"pont_step",4)
	medals=read_int(best,"medals",65535)
	negatives=read_int(best,"negatives",15)
	bank=read_int(best,"bank",100000000)
	engine_level=read_int(best,"motor",3)
	brake_level=read_int(best,"brakes",3)
	paint=read_int(best,"paint",PAINTS.size()-1)
	station=read_int(best,"station",11)
	game.repaint()
	if game.ambience.station!=station:game.ambience.select_station(station)
	var seconds=best.get_value("life","seconds",0.0)
	if typeof(seconds) in [TYPE_FLOAT,TYPE_INT]:play_seconds=maxf(0,seconds)
	chapter=clampi(chapter,0,45)
	errands=clampi(errands,0,80)
	cash=maxi(-game.credits,cash)
	game.venues.fuel=best.get_value("life","fuel",100.0)
	game.venues.coat=clampi(best.get_value("life","coat",0),0,2)
	game.jacket.material_override.albedo_color=Color(["384f54","b73c2a","264177"][game.venues.coat])
	game.climate.hour=best.get_value("life","hour",16.0)
	game.climate.weather=clampi(best.get_value("life","weather",0),0,3)
	game.blue.set_meta("damage",best.get_value("life","blue",0))
	game.red.set_meta("damage",best.get_value("life","red",0))
	game.condition.restore(best.get_value("life","garage",{}))
	game.condition.register(game.blue,0)
	game.condition.register(game.red,1)
	game.ambience.muted=best.get_value("life","mute",false)
	game.quality=clampi(best.get_value("life","quality",1),0,3)
	game.prefs.restore(best.get_value("life","prefs",{}))
	game.touch=best.get_value("life","touch",game.touch)
	restore_route(best)
	game.sim.resume_stop(best.get_value("life","stop90",{}))

# Save a known stop, never a raw player transform or an interior coordinate.
func restore_route(cfg:ConfigFile)->void:
	phase=0
	midway=false
	choice=false
	if not active() or not cfg.has_section("route"):return
	var saved_mode = cfg.get_value("route","mode",-1)
	var saved_job = cfg.get_value("route","job",-1)
	if saved_mode is not int or saved_mode!=mode:return
	if saved_job is not int or saved_job!=(chapter if mode==1 else errands):return
	var middle=cfg.get_value("route","midway",false)
	var remaining=cfg.get_value("route","seconds",0.0)
	var enemy=cfg.get_value("route","enemy",100)
	var alert=cfg.get_value("route","alert",0)
	if typeof(middle)!=TYPE_BOOL or typeof(remaining) not in [TYPE_INT,TYPE_FLOAT]:return
	if typeof(enemy)!=TYPE_INT or typeof(alert)!=TYPE_INT or not is_finite(remaining):return
	var job:=task()
	if middle and job.size()<9:return
	if job[3]=="timed" and remaining<=0:return
	midway=middle
	phase=1
	timer=clampf(remaining,0,660 if job.size()>8 else 240)
	enemy_hp=clampi(enemy,0,100)
	var stop:=Story.point(job[8 if midway else 1])
	if job[3] in ["drive","escape","timed"]:
		game.car.position=stop
		game.driving=true
		game.character.hide()
		game.character.collision_layer=0
		game.character.collision_mask=0
		game.yaw=game.car.rotation.y
	else:
		game.character.position=stop
	if alert>0:game.patrol.start(stop,clampi(alert,1,5))

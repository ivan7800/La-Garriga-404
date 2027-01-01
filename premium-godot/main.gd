extends Node3D
const City=preload("res://city.gd")
const HUD=preload("res://hud.gd")
const START := Vector3(0,0,4)
const CAR_START := Vector3(-0.35,0,-6)
const PARK := Vector3(-2.7,0,-43)
const DELIVERY := Vector3(-5.1,0,-59)
var scenery=preload("res://scenery.gd").new()
var city:Node3D
var character:CharacterBody3D
var car:CharacterBody3D
var character_mesh:Node3D
var wheels:Array[Node3D]=[]
var cam:Camera3D
var marker:Node3D
var driving:=false
var skid:=Vector3.ZERO
var body_roll:=0.0
var condition=preload("res://condition.gd").new()
var car_speed:=0.0
var transmission=preload("res://drivetrain.gd").new()
var yaw:=0.06
var pitch:=0.24
var show_fps:=false
var cockpit=preload("res://cockpit.gd").new()
var camera_mode:=0
var stage:=0
var credits:=0
var street:="El Passeig"
var clock:=0.0
var test_mode:=false
const Progress=preload("res://progress.gd")
var progress:Progress
var save_notice:=""
var notice_seconds:=0.0
var arcade_score:=0
var arcade_notice:=""
var arcade_notice_time:=0.0
var film=preload("res://scenes.gd").new()
var campaign=preload("res://campaign.gd").new()
var menu=preload("res://dashboard.gd").new()
var profile:=1
var prefs=preload("res://preferences.gd").new()
var tour=preload("res://passeig.gd").new()
var quality:=0 if OS.has_feature("web") else 1
var touch:=false
var input_guard:=0
var hired:CharacterBody3D
const Fleet=preload("res://fleet.gd")
var vehicle_kind:=-1
var suspension:=0.0
var heave:=0.0
var last_speed:=0.0
func profile_path(i:int)->String:
	return "user://progress" if i==1 else "user://slot"+str(i)+"-"
var scaling:=preload("res://scaling.gd").new()
var scale_ceiling:=1.0

func render_profile()->int:
	var index:int=prefs.render_profile
	if index>=0 and index<scaling.TIER.size() and scaling.TIER[index]==quality:return index
	if OS.has_feature("web") and quality==0:return 8
	return scaling.LEGACY[quality]

func apply_quality()->void:
	quality=clampi(quality,0,3)
	city.avenue.level=quality
	city.refresh_detail(active_position(),quality,2)
	for lamp in city.lamps:
		lamp.distance_fade_begin=14 if quality==0 else 34
		lamp.distance_fade_length=8 if quality==0 else 16
	scenery.park.quality(quality)
	var advanced:=quality==3 and RenderingServer.get_current_rendering_method()=="forward_plus"
	climate.env.tonemap_mode=Environment.TONE_MAPPER_FILMIC if quality>=2 else Environment.TONE_MAPPER_LINEAR
	climate.env.tonemap_exposure=1.0
	climate.env.adjustment_enabled=quality>0
	climate.env.adjustment_contrast=1.045
	climate.env.adjustment_saturation=0.97
	climate.env.glow_enabled=quality>=2
	climate.env.glow_intensity=0.36
	climate.env.glow_bloom=0.025
	if RenderingServer.get_current_rendering_method()=="forward_plus":
		climate.env.ssao_enabled=quality>=2
		climate.env.ssr_enabled=advanced
		climate.env.volumetric_fog_enabled=advanced
		climate.env.volumetric_fog_density=0.007
		climate.env.volumetric_fog_length=65.0
	climate.sun.shadow_enabled=quality>0
	city.surfaces.set_shader_parameter("detail",quality>0)
	get_viewport().msaa_3d=[Viewport.MSAA_DISABLED,Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X][quality]
	var preset:=render_profile()
	city.surfaces.set_shader_parameter("lite_detail",preset==8)
	cam.far=scaling.FAR[7] if preset==8 and prefs.adaptive else scaling.FAR[preset]
	scale_ceiling=scaling.SCALE[preset]
	get_viewport().scaling_3d_scale=0.6 if preset==8 and prefs.adaptive else scale_ceiling
	scaling.reset()
	climate.sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL if quality<2 else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	climate.sun.directional_shadow_max_distance=[38,58,95,142][quality]
func signal_route()->bool:
	return campaign.mode==3 and menu.pinned<0 and campaign.signal_step in [1,2]

func near_signal()->bool:
	return campaign.mode==3 and campaign.signal_step<3 and not driving and venues.inside<0 and patrol.level==0 and character.position.distance_to(city.avenue.post(campaign.signal_step))<3.2

func inspect_signal()->bool:
	var step:int=campaign.signal_step
	var reward:=250 if step==2 else 0
	campaign.signal_step+=1
	campaign.cash+=reward
	if not campaign.save():
		campaign.signal_step=step
		campaign.cash-=reward
		note(campaign.tr2("Error al guardar · Reintenta","Error en desar · Torna-ho a provar"))
		return false
	var messages:=[
		campaign.tr2("Una voz entre la estática. «Busca el segundo poste».","Una veu entre sorolls. «Busca el segon pal»."),
		campaign.tr2("Es tu voz. «En el último poste, corta el cable».","És la teva veu. «A l’últim pal, talla el cable»."),
		campaign.tr2("Cortas el cable. Tu voz sigue hablando. +250 CR","Talles el cable. La teva veu encara parla. +250 CR")]
	ambience.receiver(prefs.gain(0))
	note(messages[step])
	notice_seconds=6
	route()
	return true

func has_target()->bool:
	return signal_route() or campaign.active() or (campaign.mode==0 and stage<11) or menu.pinned>=0
func clear_hire()->void:
	if is_instance_valid(hired):
		hired.hide()
		hired.collision_layer=0
		hired.queue_free()
		hired=null
	vehicle_kind=-1
func request_vehicle(i:int)->String:
	if not campaign.owned(i) or driving or patrol.level or character.position.distance_to(GARAGE)>7 or stolen or cargo:
		return campaign.tr2("Acércate a G a pie sin alerta ni carga.","Acosta’t a G a peu sense alerta ni càrrega.")
	clear_hire()
	return_motor()
	hired=CharacterBody3D.new()
	add_child(hired)
	hired.position=GARAGE+Vector3.UP*0.02
	hired.rotation.y=0.06
	hired.motion_mode=CharacterBody3D.MOTION_MODE_FLOATING
	hired.set_meta("damage",0)
	condition.register(hired,i)
	hired.collision_mask=3
	wheels=[]
	var shape:=BoxShape3D.new()
	shape.size=Vector3(1.95,2.1,4.7) if i==5 else Vector3(0.7,1.3,1.95)
	if i<8:city.attach_shape(hired,shape,Vector3.UP*(shape.size.y*0.5+0.12))
	var dark:=Color("192939")
	if i>=8:
		wheels=Fleet.build(city,hired,i-8,true)
		condition.reshape(hired)
	elif i==5:
		city.box(hired,Vector3(1.95,1.86,4.5),Vector3.UP*1.35,Color("d4c897"))
		city.box(hired,Vector3(1.98,0.78,1.34),Vector3(0,1.68,-1.62),dark)
		city.box(hired,Vector3(1.98,0.24,4.55),Vector3.UP*0.92,Color("cc5738"))
		for side in [-1,1]:
			for axle in [-1.4,1.4]:city.cylinder(hired,0.42,0.42,0.3,Vector3(0.89*side,0.43,axle),dark).rotation.z=PI/2
	else:
		for axle in [-0.74,0.74]:
			city.cylinder(hired,0.35,0.35,0.12 if i==6 else 0.24,Vector3(0,0.36,axle),dark).rotation.z=PI/2
			city.box(hired,Vector3(0.09,0.76,0.09),Vector3(0,0.65,axle*0.74),Color("d6a049")).rotation.x=-axle*0.7
		city.box(hired,Vector3(0.15 if i==6 else 0.45,0.12 if i==6 else 0.48,1.1),Vector3.UP*0.72,Color("e27b36"))
		city.box(hired,Vector3(0.78,0.08,0.09),Vector3(0,1.1,-0.5),dark)
		city.box(hired,Vector3(0.29,0.08,0.42),Vector3(0,1,0.22),dark)
		var rider:Node3D=campaign.actor(Color("326874"))
		rider.reparent(hired,false)
		rider.name="Rider"
		rider.scale=Vector3(0.93,0.85,0.93)
		rider.position=Vector3(0,0.27,0.14)
		rider.rotation.x=-0.16
	blue.hide()
	red.hide()
	blue.collision_layer=0
	red.collision_layer=0
	car=hired
	skid=Vector3.ZERO
	last_speed=0
	vehicle_kind=i
	character.position=GARAGE+Vector3.RIGHT*2.35
	car_speed=0
	steering=0
	interact()
	return ""
func load_progress()->void:
	var d:=progress.restore()
	if not d.is_empty():
		stage=int(d.stage)
		credits=int(d.credits)
		save_notice="Progreso recuperado"
		notice_seconds=4.0
	elif FileAccess.file_exists(progress.slot(0)) or FileAccess.file_exists(progress.slot(1)):
		save_notice="Guardado ilegible · Inicio desde cero"
		notice_seconds=8.0

func checkpoint()->void:
	save_notice="Progreso guardado" if progress.save(stage,credits) else "Error al guardar · Progreso solo en memoria"
	notice_seconds=4.0

var hud:Control
var feedback:=preload("res://road_feedback.gd").new()
var population = preload("res://street_life.gd").new()
var steering := 0.0
const KIOSK := Vector3(-6.0,0,-38.7)
const CASELLES := Vector3(-22,0,40.3)
var checks:=0
var failures:=0

const GARAGE:=Vector3(-1.9,0,-32)
const SHOP:=Vector3(0,0,0)
const DEPOT:=Vector3(1.6,0,27)
const RED_START:=Vector3(1,0,17)
var patrol=preload("res://pursuit.gd").new()
var blue:CharacterBody3D
var red:CharacterBody3D
var blue_wheels:Array[Node3D]
var red_wheels:Array[Node3D]
var stolen:=false
var cargo:=false
var cooldown:=0.0

var ambience=preload("res://ambience.gd").new()
var guide:=PackedVector3Array()
var arrows:Array[MeshInstance3D]=[]
var beam:=SpotLight3D.new()
var paused:=false
func setup_guide()->void:
	add_child(beam)
	beam.spot_range=26
	beam.spot_angle=32
	beam.light_color=Color("fff0b6")
	beam.light_energy=3
	for i in 12:
		var arrow:MeshInstance3D=city.box(self,Vector3(0.14,0.035,0.6),Vector3.ZERO,Color("ffd074"))
		arrow.material_override.emission_enabled=true
		arrow.material_override.emission=Color("ee9e38")
		arrow.hide()
		arrows.append(arrow)
func route()->void:
	guide.clear()
	for arrow in arrows:arrow.hide()
	if not has_target() or (not driving and not campaign.active() and menu.pinned<0) or venues.inside>=0 or (campaign.mode==0 and stage in [2,3]):return
	var graph:AStar3D=patrol.network if driving else patrol.foot
	guide=graph.get_point_path(graph.get_closest_point(active_position()),graph.get_closest_point(target_position()))
	if guide.is_empty() and not driving:
		graph=patrol.network
		guide=graph.get_point_path(graph.get_closest_point(active_position()),graph.get_closest_point(target_position()))
	if not driving:return
	for i in mini(arrows.size(),guide.size()-1):
		var arrow:=arrows[i]
		arrow.position=guide[i]+Vector3.UP*0.12
		if car.position.distance_to(guide[i])>3:
			arrow.look_at(guide[i+1]+Vector3.UP*0.12)
			arrow.show()
var sim=preload("res://daily.gd").new()
var town=preload("res://town.gd").new()
var venues=preload("res://venues.gd").new()
var jacket:MeshInstance3D
var climate=preload("res://climate.gd").new()
var borrowed:Dictionary={}
var temporary:CharacterBody3D

func nearby_motor()->Dictionary:
	if sim.active(3) or driving or stolen or cargo:return {}
	var result:Dictionary={}
	var distance:=3.6
	for actor in population.actors:
		if not actor.motor or not actor.body.visible:continue
		var d:=character.position.distance_to(actor.body.position)
		if d<distance:
			distance=d
			result=actor
	return result

func return_motor()->void:
	if borrowed.is_empty():return
	borrowed.body.visible=true
	borrowed.body.collision_layer=2
	borrowed.pace=0.0
	temporary.collision_layer=0
	temporary.hide()
	temporary.queue_free()
	temporary=null
	borrowed={}

func take_motor(actor:Dictionary)->void:
	clear_hire()
	return_motor()
	borrowed=actor
	var body:AnimatableBody3D=actor.body
	temporary=CharacterBody3D.new()
	add_child(temporary)
	temporary.motion_mode=CharacterBody3D.MOTION_MODE_FLOATING
	temporary.transform=body.transform
	for part in body.get_children():temporary.add_child(part.duplicate())
	temporary.collision_mask=3
	temporary.set_meta("damage",0)
	body.hide()
	body.collision_layer=0
	blue.hide()
	blue.collision_layer=0
	if stage!=6:
		red.hide()
		red.collision_layer=0
	car=temporary
	wheels=[]
	car_speed=0
	steering=0
	patrol.start(car.position,mini(5,patrol.level+1))

func note(message:String)->void:
	save_notice=message
	notice_seconds=3.5

func repaint()->void:
	var paint:=Color(campaign.PAINTS[campaign.paint])
	if sim.active(2):paint=paint.lerp(Color("715643"),0.005*sim.d.mud)
	var panel:=blue.get_node("Coachwork") as MeshInstance3D
	panel.get_surface_override_material(panel.get_meta("finish")).albedo_color=paint
	blue.get_node("Bonnet").material_override.albedo_color=paint.lightened(0.1)
func build_fleet()->void:
	create_car()
	blue=car
	blue_wheels=wheels
	condition.register(blue,0)
	wheels=[]
	create_car(Color("c63a32"))
	red=car
	red_wheels=wheels
	condition.register(red,1)
	city.box(red,Vector3(1.88,0.09,0.36),Vector3(0,1.28,1.85),Color("1d222b"))
	for side in [-1,1]:
		city.box(red,Vector3(0.09,0.32,0.14),Vector3(side*0.62,1.13,1.85),Color("252d38"))
	add_child(patrol)
	patrol.build(city)
	for pair in [[GARAGE,"GARAJE  /  G"],[SHOP,"TALLER  /  F"]]:
		var signpost:=Label3D.new()
		add_child(signpost)
		signpost.text=pair[1]
		signpost.position=pair[0]+Vector3(3.1,2.5,0)
		signpost.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		signpost.font_size=42
		signpost.modulate=Color("69ffce")
		city.box(self,Vector3(5,0.025,0.18),pair[0]+Vector3.UP*0.08,Color("54dbaa"))
	reset_fleet()

func select_vehicle(next:CharacterBody3D)->void:
	transmission.reset()
	skid=Vector3.ZERO
	last_speed=0
	heave=0
	body_roll=0
	suspension=0
	clear_hire()
	return_motor()
	car=next
	wheels=red_wheels if car==red else blue_wheels
	for body in [red,blue]:
		body.visible=body==car or (body==red and stage==6 and not stolen)
		body.collision_layer=1 if body.visible else 0
		body.collision_mask=3 if body.visible else 0

func reset_fleet()->void:
	if stolen:condition.repair(red)
	stolen=false
	cargo=false
	patrol.stop()
	red.position=RED_START
	red.rotation.y=0.06
	select_vehicle(blue)

func can_steal()->bool:
	return campaign.mode==0 and stage==6 and not stolen and not driving and character.position.distance_to(red.position)<3.7

func dispatch()->bool:
	if driving or not campaign.active() or campaign.phase!=0 or patrol.level or cargo or stolen or venues.inside>=0:return false
	if campaign.task()[3] not in ["drive","escape","timed"] or character.position.distance_to(campaign.location())>8:return false
	var graph:AStar3D=patrol.network
	var start:int=graph.get_closest_point(campaign.location())
	var end:int=graph.get_closest_point(campaign.Story.point(campaign.task()[8 if campaign.task().size()>8 else 2]))
	var trip:=graph.get_point_path(start,end)
	if trip.size()<2:return false
	var pose:=Transform3D(Basis.looking_at(trip[1]-trip[0]),trip[0])
	var check:=PhysicsShapeQueryParameters3D.new()
	check.shape=blue.get_child(0).shape
	check.transform=pose*blue.get_child(0).transform
	check.collision_mask=3
	check.exclude=[character.get_rid(),car.get_rid(),blue.get_rid()]
	if not get_world_3d().direct_space_state.intersect_shape(check,1).is_empty():return false
	select_vehicle(blue)
	# Mission loan includes roadside assistance to prevent stranding a profile.
	condition.repair(car)
	venues.fuel=maxf(55,venues.fuel)
	car.transform=pose
	car_speed=0
	steering=0
	character.hide()
	character.collision_layer=0
	character.collision_mask=0
	driving=true
	yaw=car.rotation.y
	return true

func parked(where:Vector3)->bool:
	return driving and absf(car_speed)<0.6 and car.position.distance_to(where)<4.5

func repair()->void:
	if not parked(SHOP) or patrol.level:
		note("Taller · Detente en T sin alerta")
		return
	condition.repair(car)
	campaign.save()
	note("Reparación completa · Sin coste")

func swap()->void:
	if not parked(GARAGE) or patrol.level or stage<7 or cargo:
		note("Garaje · Aparca en G tras entregar el rojo")
		return
	var pose:=car.transform
	select_vehicle(red if car==blue else blue)
	car.transform=pose
	car_speed=0
	steering=0
	note("Garaje · "+("Fúria RS" if car==red else "Turó GT"))

func impact(speed:float,normal:=Vector3.ZERO)->void:
	if speed<5 or cooldown>0:return
	if speed>13:campaign.health-=roundi(speed*0.6)
	cooldown=0.7
	ambience.impact(speed,true,prefs.gain(1))
	condition.hit(car,normal,speed)
	if patrol.level:patrol.level=mini(5,patrol.level+1)

func arcade_bonk(body:Object, force:float, away:Vector3)->void:
	if not population.bonk_pedestrian(body,force,away):return
	if campaign.mode==3:
		town.life.witness(body)
		return
	arcade_score+=100
	arcade_notice="¡Rebote cómico!  +100"
	arcade_notice_time=1.6
	ambience.impact(force,false,prefs.gain(1)-9.0)

func jobs(dt:float)->void:
	cooldown=maxf(0,cooldown-dt)
	var result:String=patrol.advance(active_position(),dt)
	if result=="caught":
		reset_position()
		character.position=campaign.Story.point(7)
		note("Detenido · Reintenta el encargo")
		return
	if result=="escaped":note("Patrulla despistada · Entrega disponible")
	if patrol.level:return
	if campaign.mode!=0:return
	if stage>=8 and stage<11 and parked(venues.SITES[stage-8]):
		credits+=[500,700,1100][stage-8]
		stage+=1
	elif stage==6 and stolen and car==red and parked(GARAGE):
		stage=7
		stolen=false
		credits+=900
	elif stage==7 and not cargo and parked(DEPOT):
		cargo=true
		patrol.start(car.position,2)
	elif stage==7 and cargo and parked(PARK):
		cargo=false
		stage=8
		credits+=1400

var shops:=0
var loading:=true
func _ready()->void:
	var args:=OS.get_cmdline_user_args()
	var bench:="--benchmark" in args or "--benchmark-short" in args
	test_mode=bench or "--self-test" in args
	var started:=Time.get_ticks_msec()
	var loader:CanvasLayer
	var adapter:=RenderingServer.get_video_adapter_name().to_lower()
	var lite:="--lite" in args or (not test_mode and "intel" in adapter and ("uhd" in adapter or "hd graphics" in adapter))
	if lite or (bench and not "--deck" in args):quality=0
	if DisplayServer.get_name()!="headless" and not test_mode:
		loader=preload("res://loading.gd").new()
		add_child(loader)
		get_viewport().disable_3d=true
		await loader.stage(0,"Preparando el mapa")
	get_tree().auto_accept_quit=OS.has_feature("web")
	profile=Engine.get_meta("lg_profile",1)
	touch=DisplayServer.is_touchscreen_available()
	progress=Progress.new("user://qa-"+str(OS.get_process_id())+"-") if test_mode else Progress.new(profile_path(profile))
	if not test_mode:load_progress()
	if OS.has_feature("web") and prefs.render_profile<0: prefs.adaptive=true
	setup_input()
	prefs.apply()
	city=City.new();add_child(city);city.build(quality, loader!=null)
	if loader:await loader.stage(1,"Montando las calles")
	index_streets()
	add_child(scenery)
	scenery.setup(city)
	setup_light();create_character();build_fleet();create_marker()
	add_child(venues)
	sim.setup(self)
	town.g=self
	town.life.g=self
	venues.setup(self)
	shops=preload("res://storefront.gd").build(self)
	if loader:await loader.stage(2,"Preparando vehículos y peatones")
	add_child(ambience)
	setup_guide()
	add_child(feedback)
	add_child(population)
	population.populate(self)
	character.collision_mask=3
	car.collision_mask=3
	cam=Camera3D.new();cam.fov=75;cam.near=0.15;cam.far=2600;add_child(cam);cam.current=true
	cam.add_child(cockpit)
	cockpit.build(city)
	if loader:await loader.stage(3,"Abriendo la partida")
	var ui:=CanvasLayer.new();add_child(ui);hud=HUD.new();ui.add_child(hud);hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);hud.mouse_filter=Control.MOUSE_FILTER_IGNORE;hud.game=self
	add_child(campaign)
	campaign.setup(self)
	ui.add_child(menu)
	menu.setup(self)
	if "--lite" in args or (bench and not "--deck" in args):
		quality=0
		prefs.render_profile=1
		show_fps=not test_mode
	elif "--ultra" in args and not OS.has_feature("web"):quality=3
	apply_quality()
	update_marker();update_camera(1.0)
	if loader:
		get_viewport().disable_3d=false
		loader.queue_free()
	loading=false
	print("LG404_BOOT ms=",Time.get_ticks_msec()-started," preset=",quality," cached=",city.cached)
	if not test_mode and not OS.has_feature("web"):Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if bench:call_deferred("run_bench","--benchmark-short" in args)
	elif test_mode:call_deferred("self_test")
	elif "--capture-qa" in OS.get_cmdline_user_args():call_deferred("capture_qa")
	else:
		menu.open("home")
		# Release templates disallow scene paths on the command line. Route this
		# explicit launch through the same transition as the home button, once.
		if "--overdrive" in args and not Engine.has_meta("omega_launched"):
			Engine.set_meta("omega_launched",true)
			menu.call_deferred("launch_pilot")
		if OS.has_feature("web"):print("LG404_READY")
func run_bench(short:bool)->void:
	var tester=preload("res://benchmark.gd").new()
	await tester.run(self,short)
var closing:=false
func _notification(what:int)->void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST and loading:
		get_tree().quit()
		return
	if what==NOTIFICATION_WM_CLOSE_REQUEST and not OS.has_feature("web") and is_node_ready() and not closing:
		tour.finish(self)
		if not test_mode and not campaign.save():
			menu.message=campaign.tr2("No se pudo guardar. El juego sigue abierto.","No s'ha pogut desar. El joc continua obert.")
			menu.open("pause")
			return
		await drain_audio()
		get_tree().quit()

func drain_audio()->void:
	closing=true
	set_physics_process(false)
	ambience.silence()
	# The audio mixer runs on wall time even when --fixed-fps accelerates the game.
	var deadline:=Time.get_ticks_msec()+320
	while Time.get_ticks_msec()<deadline:
		OS.delay_msec(8)
		await get_tree().process_frame

func capture_qa()->void:
	hud.hide()
	marker.hide()
	set_physics_process(false)
	cam.position=Vector3(2.9,1.48,-0.35)
	cam.look_at(Vector3(-2.2,1.15,-7),Vector3.UP)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image:=get_viewport().get_texture().get_image()
	var result:=image.save_png(OS.get_environment("LG_CAPTURE"))
	var old_quality:=quality
	quality=2
	apply_quality()
	# CI-only viewpoints of the four heritage footprints; never used in gameplay.
	cam.fov=65
	for id in city.heritage_points:
		var centre:Vector3=city.heritage_points[id]
		city.refresh_detail(centre,quality)
		cam.position=centre+Vector3(24,11,9)
		cam.look_at(centre+Vector3.UP*5)
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var heritage_image:=get_viewport().get_texture().get_image()
		if heritage_image.save_png(OS.get_environment("LG_CAPTURE").get_base_dir().path_join("heritage-"+id+".png"))!=OK:result=FAILED
	var plaza:=Vector3(-165,0,-218)
	city.refresh_detail(plaza,quality)
	cam.position=plaza+Vector3(-9,6,0)
	cam.look_at(Vector3(-141,4,-220))
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if get_viewport().get_texture().get_image().save_png(OS.get_environment("LG_CAPTURE").get_base_dir().path_join("heritage-placa.png"))!=OK:result=FAILED
	for shot in [
		["station",Vector3(79,0,-141),Vector3(15,7,18)],
		["congost",Vector3(-444,0,-162),Vector3(25,11,22)],
		["silenci",Vector3(-24,0,-72),Vector3(4,6,14)]
	]:
		var centre:Vector3=shot[1]
		city.refresh_detail(centre,quality)
		cam.position=centre+shot[2]
		cam.look_at(centre+Vector3.UP*1.2)
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		if get_viewport().get_texture().get_image().save_png(OS.get_environment("LG_CAPTURE").get_base_dir().path_join("heritage-"+shot[0]+".png"))!=OK:result=FAILED
	for view in [["pont",Vector3(-447,0,-130)],["parking",Vector3(85,0,-108)],["jardi",Vector3(-93,0,333)]]:
		var focus:Vector3=view[1]
		city.refresh_detail(focus,quality)
		cam.position=focus+Vector3(3,8,11)
		cam.look_at(focus)
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		if get_viewport().get_texture().get_image().save_png(OS.get_environment("LG_CAPTURE").get_base_dir().path_join("heritage-"+view[0]+".png"))!=OK:result=FAILED
	cam.fov=75
	city.refresh_detail(active_position(),quality)
	tour.begin(self,"home")
	for i in tour.HOURS.size():
		tour.spot=[0,2,0,1,0][i]
		tour.show(self,i)
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var shot_image:=get_viewport().get_texture().get_image()
		var output:=OS.get_environment("LG_CAPTURE").get_base_dir().path_join("pilot-"+tour.FILES[i]+".png")
		if shot_image.save_png(output)!=OK:result=FAILED
	tour.finish(self)
	quality=old_quality
	apply_quality()
	var colors:={}
	for x in range(0,image.get_width(),32):
		for y in range(0,image.get_height(),32):
			colors[image.get_pixel(x,y).to_html()]=true
	campaign.mode=1
	campaign.chapter=0
	campaign.sync()
	hud.show()
	film.begin(self)
	film.advance(self,8.5)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var still:=get_viewport().get_texture().get_image()
	var saved:=still.save_png(OS.get_environment("LG_CAPTURE").get_base_dir().path_join("scene.png"))
	if saved!=OK:result=saved
	hud.hide()
	campaign.contact.hide()
	blue.hide()
	character.hide()
	for index in [12,16,24]:
		var display:=Node3D.new()
		add_child(display)
		Fleet.build(city,display,index,false)
		display.position=Vector3(0,0.04,-6-6*[12,16,24].find(index))
		display.rotation.y=PI+0.28
	cam.fov=52
	cam.position=Vector3(3.55,1.53,-1.85)
	cam.look_at(Vector3(-0.2,0.84,-7.3))
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var gallery:=get_viewport().get_texture().get_image()
	if gallery.save_png(OS.get_environment("LG_CAPTURE").get_base_dir().path_join("fleet.png"))!=OK:result=FAILED
	climate.hour=20.5
	climate.weather=1
	climate.advance(4.0)
	city.surfaces.set_shader_parameter("wet",1.0)
	city.surfaces.set_shader_parameter("dusk",1.0)
	cam.fov=75
	cam.position=Vector3(2.9,1.48,-0.35)
	cam.look_at(Vector3(-2.2,1.15,-7),Vector3.UP)
	for shot in ["vespre","cockpit"]:
		if shot=="cockpit":
			film.remaining=0
			driving=true
			camera_mode=2
			steering=0.46
			update_camera(0.1)
			beam.visible=true
			beam.transform=car.transform
			beam.position+=-car.basis.z*2.35+Vector3.UP*0.86
			beam.rotate_object_local(Vector3.RIGHT,-0.09)
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var view:=get_viewport().get_texture().get_image()
		if view.save_png(OS.get_environment("LG_CAPTURE").get_base_dir().path_join(shot+".png"))!=OK:result=FAILED
	cockpit.hide()
	steering=0.0
	beam.hide()
	driving=false
	camera_mode=0
	climate.weather=0
	climate.hour=12
	climate.advance(4.0)
	city.surfaces.set_shader_parameter("wet",0.0)
	city.surfaces.set_shader_parameter("dusk",0.0)
	for i in [0,16,34,35,36,37,38]:
		climate.hour=12
		character.position=venues.SITES[i]
		venues.visit()
		venues.title.hide()
		var centre:Vector3=venues.address(i)
		cam.fov=71
		cam.position=centre+Vector3(0.65,1.77,5.7)
		cam.look_at(centre+Vector3(-0.3,1.53,-2))
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var room_image:=get_viewport().get_texture().get_image()
		if room_image.save_png(OS.get_environment("LG_CAPTURE").get_base_dir().path_join("room%d.png"%i))!=OK:result=FAILED
		venues.leave()
	await drain_audio()
	print("LG404_RENDER ",image.get_size()," colors ",colors.size())
	get_tree().quit(0 if result==OK and colors.size()>32 else 1)

func setup_input()->void:
	for row in [["phone",KEY_J,KEY_J,-1,0],["strike",KEY_Q,KEY_Q,JOY_AXIS_TRIGGER_LEFT,1],["fire",KEY_T,KEY_T,JOY_AXIS_TRIGGER_RIGHT,1],["cover",KEY_Z,KEY_Z,-1,0],["heal",KEY_B,KEY_B,-1,0],["pause_game",KEY_P,KEY_P,-1,0],["mute",KEY_M,KEY_M,-1,0],["visit",KEY_H,KEY_H,-1,0],["repair",KEY_F,KEY_F,-1,0],["swap",KEY_G,KEY_G,-1,0],["forward",KEY_W,KEY_UP,JOY_AXIS_LEFT_Y,-1],["back",KEY_S,KEY_DOWN,JOY_AXIS_LEFT_Y,1],["left",KEY_A,KEY_LEFT,JOY_AXIS_LEFT_X,-1],["right",KEY_D,KEY_RIGHT,JOY_AXIS_LEFT_X,1],["run",KEY_SHIFT,KEY_SHIFT,-1,0],["interact",KEY_E,KEY_ENTER,-1,0],["jump_brake",KEY_SPACE,KEY_SPACE,-1,0],["camera",KEY_C,KEY_C,-1,0],["reset",KEY_R,KEY_R,-1,0]]:
		var action:String=row[0]
		if InputMap.has_action(action):continue
		InputMap.add_action(action,0.18)
		for k in [row[1],row[2]]:
			var e:=InputEventKey.new();e.physical_keycode=k;InputMap.action_add_event(action,e)
		if row[3]>=0:
			var joy:=InputEventJoypadMotion.new();joy.axis=row[3];joy.axis_value=row[4];InputMap.action_add_event(action,joy)
	# Bind menu navigation explicitly, including on platforms without built-in joy mappings.
	for row in [["ui_accept",JOY_BUTTON_A],["ui_up",JOY_BUTTON_DPAD_UP],["ui_down",JOY_BUTTON_DPAD_DOWN],["ui_left",JOY_BUTTON_DPAD_LEFT],["ui_right",JOY_BUTTON_DPAD_RIGHT],["phone",JOY_BUTTON_DPAD_LEFT],["cover",JOY_BUTTON_RIGHT_STICK],["heal",JOY_BUTTON_DPAD_RIGHT],["pause_game",JOY_BUTTON_START],["mute",JOY_BUTTON_DPAD_DOWN],["visit",JOY_BUTTON_DPAD_UP],["repair",JOY_BUTTON_B],["swap",JOY_BUTTON_RIGHT_SHOULDER],["interact",JOY_BUTTON_Y],["jump_brake",JOY_BUTTON_A],["camera",JOY_BUTTON_X],["run",JOY_BUTTON_LEFT_SHOULDER],["reset",JOY_BUTTON_BACK]]:
		var e:=InputEventJoypadButton.new();e.button_index=row[1]
		if not InputMap.action_has_event(row[0],e):InputMap.action_add_event(row[0],e)
func setup_light()->void:
	var env:=Environment.new();env.background_mode=Environment.BG_SKY
	var sky:=Sky.new();var sm:=ProceduralSkyMaterial.new();sm.sky_top_color=Color("4883aa");sm.sky_horizon_color=Color("d2d3bb");sm.ground_horizon_color=Color("d7c7a6");sm.ground_bottom_color=Color("777e76");sky.sky_material=sm;env.sky=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("d0dbe3");env.ambient_light_energy=0.55
	env.fog_enabled=true;env.fog_light_color=Color("c8d2cf");env.fog_density=0.0015
	var world:=WorldEnvironment.new();world.environment=env;add_child(world)
	var sun:=DirectionalLight3D.new();add_child(sun);sun.rotation_degrees=Vector3(-37,-34,0);sun.light_color=Color("ffe0b4");sun.light_energy=1.15;sun.shadow_enabled=true;sun.directional_shadow_max_distance=110
	add_child(climate)
	climate.setup(city,env,sun)
	city.avenue.trading(climate.hour,campaign.ca)
var rig=preload("res://rig.gd").new()
func create_character()->void:
	character=CharacterBody3D.new();add_child(character);character.position=START;character.rotation.y=yaw
	var capsule:=CapsuleShape3D.new();capsule.height=1.78;capsule.radius=0.32;city.attach_shape(character,capsule,Vector3.UP*0.89)
	character_mesh=Node3D.new();character.add_child(character_mesh)
	character_mesh.add_child(rig)
	rig.setup(self)

func create_car(paint:=Color("296a78"))->void:
	car=CharacterBody3D.new();add_child(car);car.position=CAR_START;car.rotation.y=yaw;car.motion_mode=CharacterBody3D.MOTION_MODE_FLOATING
	var shape:=BoxShape3D.new();shape.size=Vector3(1.94,1.26,4.37);city.attach_shape(car,shape,Vector3(0,0.77,0))
	car.set_meta("damage",0)
	wheels=preload("res://coach.gd").install(city,car,2,1.86,1.43,4.37,2.77,paint,true)
	city.box(car,Vector3(1.16,0.048,1.28),Vector3(0,0.817,-1.23),paint.lightened(0.1)).name="Bonnet"
	var smoke:=Node3D.new()
	smoke.name="Smoke"
	car.add_child(smoke)
	smoke.position=Vector3(0.57,1.5,-1.69)
	for k in 4:
		var puff:MeshInstance3D=city.cylinder(smoke,0.15+k*0.06,0.1+k*0.04,0.35,Vector3(0,0.32*k,0.12*k),Color(0.2,0.22,0.24,0.48-0.09*k),8)
		puff.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	smoke.hide()
func create_marker()->void:
	marker=Node3D.new();add_child(marker)
	var mesh:=TorusMesh.new();mesh.inner_radius=2.2;mesh.outer_radius=2.5
	var inst:=MeshInstance3D.new();inst.mesh=mesh;var mat:=StandardMaterial3D.new();mat.albedo_color=Color("e5bd67");mat.emission_enabled=true;mat.emission=Color("e5bd67");inst.material_override=mat;marker.add_child(inst);inst.position.y=0.15
	var loc:=Label3D.new();loc.text="+";loc.font_size=42;loc.pixel_size=0.015;loc.billboard=BaseMaterial3D.BILLBOARD_ENABLED;loc.position.y=2.8;marker.add_child(loc)
func active_position()->Vector3:return car.position if driving else character.position
func target_position()->Vector3:
	if signal_route():return city.avenue.post(campaign.signal_step)
	if campaign.active():return campaign.location()
	if (campaign.mode!=0 or stage>=11) and menu.pinned>=0:
		if menu.pinned==101:return sim.mystery.target()
		if menu.pinned==100:return town.life.walk_point()
		if menu.pinned>=20:return venues.SITES[menu.pinned-20]
		return campaign.Story.point(menu.pinned)
	if stage>=8 and stage<11:return venues.SITES[stage-8]
	if stage==6:return GARAGE if stolen else RED_START
	if stage==7:return PARK if cargo else DEPOT
	if stage==0:return car.position
	if stage==1:return PARK
	if stage==2:return DELIVERY
	if stage==3:return KIOSK
	if stage==4:return car.position
	return CASELLES
func objective()->String:
	if sim.active(2) and sim.valley.checkpoint>=0:return sim.valley.goal()
	if sim.active(3):return sim.mystery.goal()
	if sim.active(1) and sim.d.career and menu.pinned==20+sim.office():return sim.Work.title(sim.d.career-1,campaign.ca)+" · "+venues.NAMES[sim.office()]
	if town.tracking():return town.goal()
	if town.job>=0 and campaign.mode==3 and menu.pinned<0 and not patrol.level:return campaign.tr2("Turno en pausa · J / Barrio","Torn en pausa · J / Barri")
	if menu.pinned==100 and campaign.mode==3:return town.life.walk_goal()
	if patrol.level:return campaign.tr2("Huida · Aléjate o rompe el contacto visual","Fugida · Allunya’t o trenca el contacte visual")
	if signal_route():return campaign.tr2("Radio 404 · Poste %d/3 · A pie","Ràdio 404 · Pal %d/3 · A peu")%(campaign.signal_step+1)
	if campaign.mode==3 and menu.pinned>=0 and menu.pinned<20:return "GPS  ·  "+campaign.Story.SITES[menu.pinned]
	if campaign.mode==3 and menu.pinned>=20:return venues.NAMES[menu.pinned-20]+"  ·  H"
	if campaign.mode!=0:return campaign.label()
	if campaign.ca:
		if stage==6:return "Fúria · Aparca al garatge" if stolen else "Fúria · Roba el cotxe vermell a peu"
		if stage==7:return "Paquet · Aparca a la plaça del Silenci" if cargo else "Paquet · Atura’t al dipòsit del Passeig"
		if stage>=11:return "Exploració lliure · Ruta completada"
		if stage>=8:return "Ruta · Aparca a "+venues.NAMES[stage-8]
		return ["Acosta’t a l’esportiu","Condueix a la plaça del Silenci","Lliurament a peu","Recull el sobre al Passeig","Torna al cotxe","Aparca al carrer de Caselles"][stage]
	if stage==6:return "Fúria · Aparca en el garaje" if stolen else "Fúria · Roba el deportivo rojo a pie"
	if stage==7:return "Alijo · Aparca en Plaça del Silenci" if cargo else "Alijo · Para en el depósito de El Passeig"
	if stage>=11:return "Exploración libre · Ruta del Vallès completada"
	if stage>=8:return "Ruta · Aparca en "+venues.NAMES[stage-8]
	return ["01 · Acércate al deportivo", "02 · Conduce a Plaça del Silenci", "03 · Entrega a pie en el punto marcado", "Recoge el sobre a pie · El Passeig", "Mensajería · Vuelve al coche", "Aparca en Carrer de Caselles", "Ruta terminada · Exploración libre"][stage]
func prompt()->String:
	var k:String=prefs.letters
	if sim.active(3) and sim.mystery.near():return k[4]+" · "+campaign.tr2("Investigar","Investiga")
	if sim.at_office() and menu.pinned==20+sim.office():return k[4]+" · "+campaign.tr2("Trabajo","Feina")
	if not sim.active(3) and scenery.incident_help_available(self):return k[4]+" / Y   ·   "+campaign.tr2("Ayudar a emergencias","Ajudar emergències")
	if near_signal():
		var action:=campaign.tr2("Cortar cable","Tallar cable") if campaign.signal_step==2 else campaign.tr2("Escuchar Radio 404","Escoltar Ràdio 404")
		return k[4]+" / Y   ·   "+action
	if campaign.nearby_prompt()!="":return campaign.nearby_prompt()
	if venues.inside>=0:
		var item:int=sim.shelf()
		if item>=0:return k[4]+" / Y  ·  "+sim.product(item)+"  −%d CR"%sim.price(item)
		if venues.at_home:return k[4]+" / Y   ·   "+campaign.tr2("Casa y descanso","Casa i descans")+"    "+k[5]+"   ·   "+campaign.tr2("Salir","Sortir")
		var action:=campaign.tr2(k[4]+" / Y   Servicio     "+k[5]+"   Salir",k[4]+" / Y   Servei     "+k[5]+"   Surt")
		if campaign.echoes.at(venues.inside)>=0:return action+"     J   Ecos"
		if venues.inside in range(15,27) or venues.inside in range(31,35):return action+campaign.tr2("     J   Reto","     J   Repte")
		return action
	if venues.nearby()>=0 and not patrol.level and not sim.active(3):
		if driving and venues.nearby()==2:return k[5]+" / Arriba mando  ·  Repostar parado     "+k[4]+" / Y  ·  Salir"
		if not driving:return k[5]+" / Arriba mando  ·  Entrar en "+venues.NAMES[venues.nearby()]
	if not nearby_motor().is_empty() and character.position.distance_to(car.position)>3.7 and not can_steal():return k[4]+" / Y  ·  Tomar coche del tráfico"
	if can_steal():return k[4]+" / Y  ·  Robar el Fúria RS"
	if parked(SHOP):return k[8]+" / B  ·  Reparar gratis     "+k[4]+" / Y  ·  Salir"
	if parked(GARAGE) and stage>=7 and not cargo:return k[9]+" / RB  ·  Cambiar coche     "+k[4]+" / Y  ·  Salir"
	if driving:
		if absf(car_speed)>1.3:return "Reduce la velocidad para salir"
		return k[4]+" / Y  ·  Salir del vehículo"
	if character.position.distance_to(car.position)<3.7:return k[4]+" / Y  ·  Entrar al vehículo"
	var neighbor:int=sim.street_person()
	if neighbor>=0:return k[4]+" / Y  ·  "+sim.name_of(neighbor)
	return ""
func _unhandled_input(event:InputEvent)->void:
	if loading:return
	if film.remaining>0:
		if event is InputEventScreenTouch and event.pressed:film.skip=true
		return
	if paused or touch:return
	if sim.active(2):sim.road.input(event)
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE:
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if Input.mouse_mode==Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseButton and event.pressed and not test_mode:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED and not driving and not paused:
		yaw-=event.relative.x*0.003;pitch=clampf(pitch+prefs.vertical()*event.relative.y*0.002,0.10,0.75)
func _physics_process(dt:float)->void:
	if landscape and (paused or film.remaining>0 or town.life.bus!=null or town.rail_time>0):update_landscape()
	if loading or not is_instance_valid(car):return
	if town.life.bus!=null:
		town.life.advance_bus(dt)
		return
	if town.rail_time>0:
		town.ride(dt)
		return
	if campaign.mode==1 and campaign.active() and not paused:campaign.play_seconds+=dt
	if film.remaining>0:
		film.advance(self,dt)
		return
	if menu.page=="capture":return
	if Input.is_action_just_pressed("mute") and (not paused or Input.is_physical_key_pressed(KEY_M)):
		ambience.muted=not ambience.muted
		if ambience.muted:ambience.impact_player.stop()
		note("Audio desactivado" if ambience.muted else "Audio activado")
	if input_guard>0:
		input_guard-=1
		return
	if campaign.choice:
		if menu.page!="choice":menu.open("choice")
	elif Input.is_action_just_pressed("pause_game") or (Input.is_action_just_pressed("phone") and (not paused or Input.is_physical_key_pressed(KEY_J))):
		if paused:menu.close()
		elif Input.is_action_just_pressed("phone"):
			menu.open("daily" if sim.active(1) else ("beyond" if sim.active(3) else "phone"))
		else:menu.open("pause")
	if paused:
		city.advance_detail()
		if menu.page=="radio":ambience.radio_mix(self,dt,true)
		else:ambience.fm.tick(dt,false,-80)
		for sound in [ambience.engine,ambience.rain,ambience.siren,ambience.cups]:sound.volume_db=-80
		return
	if prefs.adaptive and not test_mode:
		var viewport:=get_viewport()
		var current:=viewport.scaling_3d_scale
		var next:=scaling.sample(dt,Engine.get_frames_per_second(),current,scale_ceiling)
		if not is_equal_approx(next,current):
			viewport.scaling_3d_scale=next
			if render_profile()==8:
				cam.far=lerpf(scaling.FAR[7],scaling.FAR[8],clampf((next-0.6)/0.25,0,1))
				city.surfaces.set_shader_parameter("lite_detail",next>=0.6)
	climate.reduce_flash=prefs.calm
	var old_hour:float=climate.hour
	climate.other_side=sim.active(3)
	climate.advance(dt)
	sim.tick(dt,old_hour)
	city.avenue.view(cam,climate.wetness,venues.inside>=0 or (driving and camera_mode==2))
	scenery.park.leaf_mat.set_shader_parameter("wind",0.48+climate.wetness*1.7)
	scenery.advance(dt)
	city.avenue.trading(climate.hour,campaign.ca)
	scenery.urban_tick(self,dt)
	ambience.mix(self,dt)
	var high:bool=sim.active(2) and sim.road.beams
	beam.spot_range=49 if high else 26
	beam.light_energy=5 if high else 3
	beam.visible=driving and (high or climate.intensity<0.7 or climate.weather in [1,2])
	if beam.visible:
		beam.transform=car.transform
		beam.position+=-car.basis.z*2.35+Vector3.UP*0.86
		beam.rotate_object_local(Vector3.RIGHT,-0.09)
	venues.tick(dt)
	town.tick(dt)
	town.life.tick(dt)
	if Input.is_action_just_pressed("visit") and not sim.active(3):venues.visit()
	notice_seconds=maxf(0,notice_seconds-dt)
	arcade_notice_time=maxf(0.0,arcade_notice_time-dt)
	var old_credits:=credits
	if Input.is_action_just_pressed("interact"):
		interact()
		if film.remaining>0:return
	if Input.is_action_just_pressed("camera"):camera_mode=(camera_mode+1)%(6 if driving else 3)
	if Input.is_action_just_pressed("reset"):reset_position()
	if Input.is_action_just_pressed("repair"):repair()
	if Input.is_action_just_pressed("swap"):swap()
	if not sim.active(3):population.advance(dt)
	if driving:drive(dt)
	else:
		if feedback.active:feedback.release_car()
		walk(dt)
	if campaign.mode==0 and not patrol.level and stage==1 and driving and car.position.distance_to(PARK)<7.8 and absf(car_speed)<1.3:stage=2
	if campaign.mode==0 and not patrol.level and stage==2 and not driving and character.position.distance_to(DELIVERY)<3.2:stage=3;credits+=450
	if campaign.mode==0 and not patrol.level and stage==3 and not driving and character.position.distance_to(KIOSK)<2.6:
		stage=4
		credits+=100
	if campaign.mode==0 and not patrol.level and stage==5 and driving and car.position.distance_to(CASELLES)<5 and absf(car_speed)<0.6:
		stage=6
		credits+=650
		red.show()
		red.collision_layer=1
	jobs(dt)
	if credits!=old_credits:
		checkpoint()
		if stage==11 and not test_mode:
			campaign.switch(1)
			campaign.tell("El precio del silencio · J / Teléfono")
	campaign.tick(dt)
	if vehicle_kind in [6,7]:car.get_node("Rider").visible=driving
	update_marker();update_camera(dt)
	if use_landscape or landscape:update_landscape()
	clock+=dt
	if clock>0.4:
		clock=0
		update_street()
		route()
		if not landscape or not landscape.visible:city.refresh_movement(active_position(),quality)
	if not landscape or not landscape.visible:city.advance_detail()
func walk(dt:float)->void:
	var terrain_origin:=character.position
	var pads:=Input.get_connected_joypads()
	if not pads.is_empty():
		var horizontal:=Input.get_joy_axis(pads[0],JOY_AXIS_RIGHT_X)
		var vertical:=Input.get_joy_axis(pads[0],JOY_AXIS_RIGHT_Y)
		if absf(horizontal)>0.18:yaw-=horizontal*2.7*dt
		if absf(vertical)>0.18:pitch=clampf(pitch+prefs.vertical()*vertical*dt,0.10,0.75)
	var movement:=Input.get_vector("left","right","forward","back")
	var direction:=Vector3(movement.x,0,movement.y).rotated(Vector3.UP,yaw)
	var speed:=(8.0 if venues.boost>0 else 6.0) if (prefs.auto_run or Input.is_action_pressed("run")) and campaign.energy>2 else 3.4
	speed*=sim.pace()
	if campaign.cover:speed=1.6
	character.velocity.x=direction.x*speed;character.velocity.z=direction.z*speed
	if not character.is_on_floor():character.velocity.y-=17*dt
	elif Input.is_action_just_pressed("jump_brake"):character.velocity.y=5.0
	else:character.velocity.y=0.0
	if direction.length()>0.05:character.rotation.y=lerp_angle(character.rotation.y,atan2(-direction.x,-direction.z),minf(dt*12,1))
	character.move_and_slide()
	if terrain_active():landscape.step_support(character,terrain_origin,dt)
	var actual:=character.get_real_velocity()
	rig.animate(dt,minf(1,Vector2(actual.x,actual.z).length()/speed),speed)
func drive(dt:float)->void:
	var terrain_origin:=car.position
	var steer:=Input.get_axis("left","right");var throttle:=Input.get_axis("back","forward")
	if sim.active(2) and sim.road.wheel:
		var axes:Vector2=sim.road.wheel_input()
		if absf(axes.x)>absf(steer):steer=axes.x
		if absf(axes.y)>absf(throttle):throttle=axes.y
	var limit:=24.0 if car==red else (21.0 if car==blue else 19.0)
	var model:Array=Fleet.MODELS[vehicle_kind-8] if vehicle_kind>=8 else []
	if not model.is_empty():limit=model[8]
	elif vehicle_kind>=5:limit=[16.0,9.0,27.0][vehicle_kind-5]
	if car==blue:limit+=campaign.engine_level*1.35
	if venues.fuel<=0 and vehicle_kind!=6:limit=7
	var wear:Vector4i=condition.parts(car)
	var target:=throttle*(limit if throttle>=0 else 6.0)*(1.0-float(car.get_meta("damage"))*0.004-0.002*wear.x)
	if sim.active(2):
		target=sim.road.adjust(target,absf(car_speed),Input.is_physical_key_pressed(KEY_0))
		if vehicle_kind!=6 and (venues.fuel<=0 or wear.x>=100):target=0
	var manual_gear:int=sim.road.gear if sim.active(2) and sim.road.manual() else 0
	var clutch:=manual_gear>0 and Input.is_physical_key_pressed(KEY_0)
	transmission.update(dt,car_speed,throttle,limit,manual_gear,clutch,manual_gear>0 and sim.road.stalled,vehicle_kind,car.get_instance_id())
	var rate:=7.5 if absf(throttle)>0.05 else 4.2
	if not model.is_empty() and absf(target)>absf(car_speed):rate=Fleet.acceleration(model,car_speed,climate.wetness)
	if signf(throttle)!=signf(car_speed) and absf(throttle)>0.01:rate=13.0
	if Input.is_action_pressed("jump_brake"):target=0;rate=19.0-3.5*climate.wetness
	if not model.is_empty() and Input.is_action_pressed("jump_brake"):rate*=clampf(1500.0/model[6],0.7,1.14)
	if car==blue:
		if Input.is_action_pressed("jump_brake"):rate+=campaign.brake_level*1.7
		elif absf(target)>absf(car_speed):rate+=campaign.engine_level*0.68
	if Input.is_action_pressed("jump_brake") or throttle*car_speed<0:rate*=1.0-wear.z*0.0045-wear.w*0.001
	elif absf(target)>absf(car_speed):rate*=1.0-wear.x*0.004
	if sim.active(2) and vehicle_kind!=6:
		var puddle:float=climate.wetness*smoothstep(12,26,absf(car_speed))
		if Input.is_action_pressed("jump_brake") and not sim.valley.abs_enabled:
			rate*=0.86-0.31*climate.wetness
			steer*=0.32
		elif absf(target)>absf(car_speed) and sim.valley.traction:
			rate*=1.0-minf(0.65,puddle*0.48+skid.length()*0.12)
	if sim.active(2) and manual_gear==0 and absf(target)>absf(car_speed) and throttle*car_speed>=0:rate*=transmission.drive_factor()
	if sim.active(2) or use_landscape or sim.active(1):
		var grade:float=sim.road.Terrain.grade(car.position,-car.basis.z)
		rate=sim.road.slope_rate(rate,grade,target-car_speed)
	car_speed=move_toward(car_speed,target,rate*dt)
	steering=move_toward(steering,steer,dt*(5.0 if steer==0 else lerpf(4.4,3.3,clampf(absf(car_speed)/21,0,1))))
	var speed_ratio:=clampf(absf(car_speed)/21.0,0.0,1.0)
	var angle:=steering*(1.0-wear.y*0.0038)*lerpf(0.54,0.15,speed_ratio)
	var wheelbase:float=model[5] if not model.is_empty() else (2.65 if car==red else 2.77)
	car.rotation.y-=car_speed*tan(angle)/wheelbase*dt
	if not model.is_empty() or car==red or car==blue:
		var lateral:=car_speed*car_speed*tan(angle)/wheelbase
		var grip:float=9.8-climate.wetness*(2.2 if campaign.mode==3 and town.life.tyres and car==blue else 3.4)-wear.w*0.045
		if sim.active(2):grip*=1.0-0.37*climate.wetness*smoothstep(14,26,absf(car_speed))
		if Input.is_action_pressed("jump_brake"):grip*=0.86 if sim.active(2) and sim.valley.abs_enabled else 0.58
		var slip:=maxf(0,absf(lateral)-grip)
		skid=(skid-car.basis.x*signf(lateral)*slip*dt).limit_length(6.0)
	for index in range(0,wheels.size(),2):
		wheels[index].rotation.y=-angle
	var forward:Vector3=-car.global_transform.basis.z
	skid=skid.move_toward(Vector3.ZERO,dt*(9.0-4.0*climate.wetness)*(1.0-wear.w*0.006))
	var incoming:=forward*car_speed+skid
	car.velocity=incoming
	car.move_and_slide()
	car.position.y=0.0
	if car.get_slide_collision_count()>0:
		var normal:=Vector3.ZERO
		var force:=0.0
		var collider:Object=null
		for i in car.get_slide_collision_count():
			var hit:=car.get_slide_collision(i)
			var closing:float=-(incoming-hit.get_collider_velocity()).dot(hit.get_normal())
			if closing>force:
				force=closing
				normal=hit.get_normal()
				collider=hit.get_collider()
		heave=-minf(force*0.064,1.3)
		arcade_bonk(collider,force,normal)
		impact(force,normal)
		var rebound:=smoothstep(1.2,6.0,force)*0.12
		var recoil:=incoming+normal*force*(1.0+rebound)
		car_speed=clampf(recoil.dot(forward),-6,limit)
		skid=(recoil-forward*car_speed).limit_length(4.0)
		skid.y=0
	# Damped visual spring and load transfer for the two garage cars.
	var acceleration:=clampf((car_speed-last_speed)/dt,-19,19)
	last_speed=car_speed
	heave+=(-suspension*145.0-heave*13.0)*dt
	suspension=clampf(suspension+heave*dt,-0.05,0.05)
	body_roll=lerpf(body_roll,steering*speed_ratio*speed_ratio,1-exp(-dt*8))
	for w in wheels:
		w.rotation.x-=car_speed*dt/0.36
		var spring:=float(w.get_meta("compression",0.0))
		var velocity:=float(w.get_meta("spring_v",0.0))
		var load:=feedback.bump(w.global_position)+suspension+signf(w.position.z)*acceleration*0.0015+signf(w.position.x)*body_roll*0.04
		velocity+=((load-spring)*155-velocity*16)*dt
		spring=clampf(spring+velocity*dt,-0.064,0.058)
		w.set_meta("compression",spring)
		w.set_meta("spring_v",velocity)
		w.position.y=0.38+spring-0.00055*wear.w
		w.scale=Vector3(1,1-wear.w*0.0015,1-wear.w*0.0015)
	if car.has_node("Bonnet"):
		var dent:=wear.x*0.01
		var bonnet:=car.get_node("Bonnet") as MeshInstance3D
		bonnet.rotation.x=dent*0.16
		bonnet.scale.z=1.0-dent*0.18
		bonnet.position.z=-1.23+dent*0.14
		car.get_node("Smoke").visible=dent>=0.65
		car.get_node("Smoke").position.y=1.44+0.12*sin(climate.elapsed*6)
	var braking:=Input.is_action_pressed("jump_brake") or throttle*car_speed<0
	feedback.update_car(car,dt,car_speed,braking,skid.length_squared()>2.25 or (braking and absf(car_speed)>12),wear.z*0.01)
	if terrain_active():landscape.step_support(car,terrain_origin,dt)
	yaw=car.rotation.y
func interact()->bool:
	if film.remaining>0:return false
	if sim.active(3) and sim.mystery.inspect():return true
	if sim.work_action():return true
	if not sim.active(3) and scenery.resolve_incident(self):return true
	if near_signal():return inspect_signal()
	if campaign.interact():return true
	if campaign.active() and campaign.phase==1 and campaign.task()[3]=="foot" and not driving and character.position.distance_to(car.position)<3.7:
		campaign.tell(campaign.tr2("Vas a pie. Cambia de modo con J para cancelar.","Vas a peu. Canvia de mode amb J per cancel·lar."))
		return false
	if venues.inside>=0:
		var item:int=sim.shelf()
		if item>=0:sim.counter(item)
		elif sim.active(1) and sim.present()>=0 and character.position.distance_to(venues.address(venues.inside)+Vector3(1.7,0,-0.6))<1.45:menu.open("friends")
		else:venues.service(venues.inside)
		return true
	if driving:
		if absf(car_speed)>1.3:return false
		for sign_side in [1,-1]:
			var p:Vector3=car.position+car.global_transform.basis.x*2.15*sign_side
			var q:=PhysicsShapeQueryParameters3D.new();q.collision_mask=3;q.shape=character.get_child(0).shape;q.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*0.95);q.exclude=[character.get_rid()]
			if not get_world_3d().direct_space_state.intersect_shape(q,1).is_empty():continue
			driving=false;car_speed=0;character.position=p;character.velocity=Vector3.ZERO;character.collision_layer=1;character.collision_mask=3;character.show();character.rotation.y=car.rotation.y;yaw=car.rotation.y;return true
		return false
	if can_steal():
		stolen=true
		select_vehicle(red)
		patrol.start(red.position,1)
	if character.position.distance_to(car.position)>3.7:
		var candidate:=nearby_motor()
		if candidate.is_empty():
			if sim.street_person()<0:return false
			menu.open("friends")
			return true
		take_motor(candidate)
	driving=true;character.hide();character.collision_layer=0;character.collision_mask=0;character.velocity=Vector3.ZERO;yaw=car.rotation.y
	if campaign.mode==0 and stage==0:stage=1
	elif campaign.mode==0 and stage==4:stage=5
	return true
func reset_position()->void:
	if town.job>=0:
		town.cancel()
		campaign.save()
	feedback.reset()
	campaign.cancel()
	venues.leave()
	reset_fleet()
	car.position=CAR_START;car.rotation.y=0.06;car_speed=0;character.position=START;character.velocity=Vector3.ZERO;character.show();character.collision_layer=1;character.collision_mask=3;driving=false;yaw=0.06
	steering=0
	if stage<3:stage=0
	elif stage==5:stage=4
func update_marker()->void:
	marker.visible=has_target() and venues.inside<0;marker.position=target_position()
func update_camera(dt:float)->void:
	cockpit.drive(self,dt)
	var origin:=active_position()+Vector3.UP*(1.15 if driving else 1.45)
	var heading:=car.rotation.y if driving else yaw
	if not driving and camera_mode>2:camera_mode=0
	if driving and camera_mode==3:
		cam.position=origin+car.basis*Vector3(0,0.42,-1.47)
		if vehicle_kind>=8:cam.position.y=Fleet.MODELS[vehicle_kind-8][4]+0.12
		cam.rotation=Vector3(-0.09,heading,0)
		return
	if driving and camera_mode==4:heading+=PI
	if driving and camera_mode==5:heading+=sin(climate.elapsed*0.48)*1.12
	character_mesh.visible=camera_mode!=2
	if camera_mode==2:
		cam.position=origin+Vector3(0,0.52 if driving else 0.22,-0.91 if driving else 0.0).rotated(Vector3.UP,heading)
		if vehicle_kind>=8 and driving:cam.position.y=Fleet.MODELS[vehicle_kind-8][4]+0.18
		elif vehicle_kind==5 and driving:cam.position.y=2.49
		elif driving and vehicle_kind<5:cam.position+=Vector3(0,0,-0.16).rotated(Vector3.UP,heading)
		cam.rotation=Vector3(-0.09 if driving else 0.24-pitch,heading,0)
		return
	var dist:= (7.5 if camera_mode==0 else 12.0) if driving else (5.0 if camera_mode==0 else 8.5)
	var elevation:= (3.0 if camera_mode==0 else 6.8) if driving else (1.35+pitch*dist if camera_mode==0 else 4.8)
	if venues.inside>=0:
		dist=minf(dist,3.55)
		elevation=minf(elevation,1.52)
	var lead:=Vector3.ZERO
	if driving and camera_mode in [0,1] and not prefs.calm:
		var pace:=smoothstep(3,24,absf(car_speed))
		dist+=0.8*pace
		lead=(-car.basis.z*car_speed+skid)*0.105*pace
	var desired:=origin+Vector3(0,elevation,dist).rotated(Vector3.UP,heading)
	# Check the interpolated position so turning a corner cannot leave the camera behind a wall.
	desired=cam.position.lerp(desired,1.0-exp(-dt*12.0)) if cam.position.distance_squared_to(origin)<400 else desired
	var query:=PhysicsRayQueryParameters3D.create(origin,desired,1,[car.get_rid(),character.get_rid()])
	var hit:=get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():desired=hit.position+(origin-hit.position).normalized()*0.35
	cam.position=desired;cam.look_at(origin+lead+Vector3(0,0,-1.25).rotated(Vector3.UP,heading),Vector3.UP)
# Index segment bounding boxes expanded by a full search radius.
# If no local result beats the radius, fall back to the full ordered list.
var blocks:Dictionary={}
var segments:Array=[]
const BLOCK:=48.0
func street_cell(v:Vector3)->Vector2i:
	return Vector2i(floori(v.x/BLOCK),floori(v.z/BLOCK))
func index_streets()->void:
	for r in city.data.roads:
		var a:Vector3=city.point(r[0])
		var b:Vector3=city.point(r[1])
		var lo:=street_cell(a.min(b))-Vector2i.ONE
		var hi:=street_cell(a.max(b))+Vector2i.ONE
		var segment:=[a,b,str(r[3])]
		segments.append(segment)
		for x in range(lo.x,hi.x+1):
			for z in range(lo.y,hi.y+1):
				var key:=Vector2i(x,z)
				if not blocks.has(key):blocks[key]=[]
				blocks[key].append(segment)
func nearest_street(p:Vector3,rows:Array,best:float)->String:
	var result:=""
	for r in rows:
		var d:=Geometry3D.get_closest_point_to_segment(p,r[0],r[1]).distance_squared_to(p)
		if d<best:
			best=d
			result=r[2]
	return result
func update_street()->void:
	if venues.inside>=0:
		street=venues.NAMES[venues.inside]
		return
	var p:=active_position()
	p.y=0
	street=nearest_street(p,blocks.get(street_cell(p),[]),BLOCK*BLOCK)
	if street.is_empty():street=nearest_street(p,segments,INF)
func require(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("FAIL: "+msg)
	else:print("PASS: "+msg)
func frames(n:int)->void:
	for i in range(n):await get_tree().physics_frame
func self_test()->void:
	await frames(5)
	var footprint:=PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN])
	for winding in 2:
		var cw:=Geometry2D.is_polygon_clockwise(footprint)
		var outward:=true
		for i in 4:
			var a:=footprint[i]
			var b:=footprint[(i+1)%4]
			var n:Vector3=city.exterior(Vector3(b.x-a.x,0,b.y-a.y),cw)
			var sample:Vector2=(a+b)*0.5+Vector2(n.x,n.z)*0.035
			if Geometry2D.is_point_in_polygon(sample,footprint):outward=false
		require(outward,"window panels outside footprint winding "+str(winding))
		footprint.reverse()
	require(city.building_polygons>400,"OSM building polygons generated")
	require(city.data.roads.size()>400,"OSM road segments loaded")
	require(not interact(),"distant car entry refused")
	var motors:Array=population.actors.filter(func(a):return a.motor)
	var walkers:Array=population.actors.filter(func(a):return not a.motor)
	require(motors.size()==24 and walkers.size()>=35,"urban population loaded")
	var traffic_start:Vector3=motors[0].body.position
	var ped_start:Vector3=walkers[0].body.position
	var before:=character.position
	Input.action_press("forward");await frames(140);Input.action_release("forward");await frames(2)
	require(character.position.distance_to(before)>4.5,"player walks via actual physics input")
	require(traffic_start.distance_to(motors[0].body.position)>1,"traffic advances")
	require(ped_start.distance_to(walkers[0].body.position)>0.5,"pedestrians advance")
	var arcade_actor:Dictionary=walkers[0]
	arcade_score=0
	arcade_bonk(arcade_actor.body,6.0,Vector3.FORWARD)
	require(arcade_score==100 and arcade_actor.body.collision_layer==0,"pedestrian bonk awards arcade points and avoids repeat collision")
	arcade_bonk(arcade_actor.body,8.0,Vector3.FORWARD)
	require(arcade_score==100,"same bonk cannot award twice")
	await frames(80)
	require(arcade_actor.body.collision_layer==2 and arcade_actor.stun==0.0,"pedestrian recovers to a safe route")
	require(interact(),"nearby car entry succeeds")
	require(driving and stage==1,"campaign task changes on entry")
	var start:=car.position
	Input.action_press("forward");await frames(100);Input.action_release("forward")
	require(car.position.distance_to(start)>6.0 and car_speed>3,"car accelerates and moves")
	require(not interact(),"exit at speed refused")
	Input.action_press("jump_brake");await frames(100);Input.action_release("jump_brake");await frames(2)
	require(absf(car_speed)<0.1,"brake stops vehicle")
	require(interact() and not driving,"safe exit restores pedestrian")
	reset_position();await frames(2);require(character.position.distance_to(START)<0.15,"reset returns to spawn")
	# Check physical boundary collision by approaching it from inside (isolated test setup).
	character.position=Vector3(city.bounds[1]-0.9,0,0); character.rotation.y=-PI/2; yaw=-PI/2;await frames(3)
	Input.action_press("forward");await frames(90);Input.action_release("forward");await frames(2)
	require(character.position.x<city.bounds[1]-0.3,"physical map boundary prevents departure")
	reset_position();await frames(2)
	# Complete a delivery through physical movement, without teleporting between checkpoints.
	Input.action_press("forward");await frames(140);Input.action_release("forward");await frames(2)
	require(interact(),"entry before mission checkpoint")
	Input.action_press("forward");await frames(168);Input.action_release("forward")
	Input.action_press("jump_brake");await frames(95);Input.action_release("jump_brake");await frames(2)
	print("Mission parking: ",car.position," / ",PARK," speed ",car_speed)
	require(stage==2,"parking reached by physical driving triggers walking delivery")
	require(interact(),"vehicle can exit at destination")
	Input.action_press("left");Input.action_press("forward");await frames(65);Input.action_release("left")
	await frames(165);Input.action_release("forward");await frames(2)
	print("Delivery walker: ",character.position," / ",DELIVERY)
	require(stage==3 and credits==450,"delivery reached on foot grants reward")
	await frames(10);require(credits==450,"reward cannot repeat")
	# Isolated contract checks for the follow-up courier job.
	character.position=KIOSK
	await frames(4)
	require(stage==4 and credits==550,"envelope collection pays once")
	reset_position()
	character.position=CAR_START+Vector3.RIGHT*2.5
	await frames(2)
	require(interact() and stage==5,"courier enters car")
	car.position=CASELLES
	car_speed=5
	await frames(2)
	require(stage==5 and credits==550,"passing through does not pay")
	car_speed=0
	await frames(5)
	require(stage==6 and credits==1200,"parked courier paid once")
	reset_position()
	await frames(3)
	require(stage==6 and credits==1200,"reset preserves completed jobs")
	print("Population ",motors.size()," vehicles / ",walkers.size()," pedestrians")
	character.position=CAR_START+Vector3.RIGHT*2.5
	await frames(2)
	require(interact(),"entry after campaign")
	var initial_heading:=car.rotation.y
	Input.action_press("left")
	await frames(15)
	require(is_equal_approx(car.rotation.y,initial_heading),"stationary steering does not spin car")
	Input.action_press("forward")
	await frames(36)
	Input.action_release("forward")
	require(car.rotation.y>initial_heading,"left turn while driving forward")
	Input.action_press("jump_brake")
	await frames(23)
	Input.action_release("jump_brake")
	initial_heading=car.rotation.y
	Input.action_press("back")
	await frames(34)
	Input.action_release("left")
	Input.action_release("back")
	require(car.rotation.y<initial_heading,"reverse steering changes yaw in opposite direction")
	require(motors.all(func(m):return m.length>120 and m.curve.sample_baked(0).distance_to(m.curve.sample_baked(m.length))<0.05),"all circuits close")
	require(motors.any(func(m):return m.travelled>70),"traffic travels across connected segments")
	var disk:=Progress.new(progress.prefix)
	var latest:=disk.restore()
	require(latest.get("stage")==6 and latest.get("credits")==1200,"new session restores final reward")
	require(not disk.save(6,1200) and not disk.save(3,450),"duplicate and stale checkpoints rejected")
	var damaged:=FileAccess.open(disk.slot(disk.active),FileAccess.WRITE)
	damaged.store_string("{broken")
	damaged.close()
	var recovered:=disk.restore()
	require(recovered.get("stage")==4 and recovered.get("credits")==550,"interrupted save falls back to envelope")
	require(not disk.save(6,999999),"mismatched credits rejected")
	require(disk.save(6,1200),"valid save repairs damaged slot")
	reset_position()
	character.position=RED_START+Vector3.RIGHT*2
	require(interact() and car==red and patrol.level==1,"theft starts pursuit")
	impact(12)
	require(red.get_meta("damage")==24 and patrol.level==2,"impact damages red and escalates")
	repair()
	require(red.get_meta("damage")==24,"remote repair blocked")
	await frames(200)
	require(not driving and not stolen and stage==6 and credits==1200,"patrol arrests stopped driver without reward")
	character.position=RED_START+Vector3.RIGHT*2
	require(interact() and patrol.level==1,"retry available")
	Input.action_press("forward")
	await frames(184)
	Input.action_release("forward")
	Input.action_press("jump_brake")
	await frames(75)
	Input.action_release("jump_brake")
	print("Furia stop ",car.position," gap ",patrol.gap," level ",patrol.level)
	require(not patrol.level and driving,"physical getaway breaks pursuit")
	require(stage==7 and credits==2100,"garage delivery unlocks red and pays once")
	swap()
	require(car==blue and not red.visible,"garage retrieves blue")
	impact(15)
	car.position=SHOP
	repair()
	require(blue.get_meta("damage")==0,"workshop restores vehicle")
	car.position=DEPOT
	car.rotation.y=0.06
	await frames(3)
	require(cargo and patrol.level==2,"contraband pickup starts second pursuit")
	car.position=PARK
	await frames(3)
	require(stage==7 and credits==2100,"wanted delivery blocked")
	reset_position()
	require(not cargo and not patrol.level and stage==7,"reset cancels cargo without advancing")
	character.position=CAR_START+Vector3.RIGHT*2
	interact()
	car.position=DEPOT
	await frames(3)
	Input.action_press("forward")
	await frames(250)
	Input.action_release("forward")
	Input.action_press("jump_brake")
	await frames(75)
	Input.action_release("jump_brake")
	print("Alijo stop ",car.position," gap ",patrol.gap," level ",patrol.level)
	require(stage==8 and credits==3500 and not cargo,"physical escape and final payout")
	require(disk.restore().get("stage")==8,"final save restores both jobs")
	var barrier:=StaticBody3D.new()
	add_child(barrier)
	barrier.position=Vector3(0,1,-12)
	var barrier_shape:=BoxShape3D.new()
	barrier_shape.size=Vector3(8,2,1)
	city.attach_shape(barrier,barrier_shape,Vector3.ZERO)
	car.position=SHOP
	car.rotation.y=0
	car_speed=0
	patrol.start(SHOP,2)
	Input.action_press("forward")
	await frames(105)
	Input.action_release("forward")
	require(car.get_meta("damage")>0 and car.position.z>-12,"physics collision reduces vehicle condition")
	require(patrol.level==3,"collision raises pursuit to level three")
	barrier.queue_free()
	reset_position()
	await frames(3)
	require(city.building_polygons>1300 and city.data.roads.size()>1900,"extended district geometry")
	require(city.data.rails.size()>0 and city.data.water.size()>0 and city.data.buildings.any(func(b):return b.style=="industrial"),"rail, water and industrial geometry")
	require(patrol.network.get_point_count()>3000 and patrol.deployments>=2,"street graph and support dispatch")
	var acquired:=0
	var restored:=true
	for motor in motors:
		character.position=motor.body.position+motor.body.basis.x*1.65
		if interact() and car==temporary and not motor.body.visible and patrol.level>0:
			acquired+=1
		reset_position()
		restored=restored and motor.body.visible and motor.body.collision_layer==2 and temporary==null
	require(acquired==motors.size() and acquired==24,"all traffic cars can be taken")
	require(restored and car==blue,"all traffic actors return after reset")
	var sample:Dictionary=motors[0]
	character.position=sample.body.position+sample.body.basis.x*1.65
	interact()
	Input.action_press("forward")
	await frames(12)
	Input.action_release("forward")
	require(driving and car==temporary and car_speed>0.1,"traffic car responds to physical throttle")
	reset_position()
	climate.hour=23.99
	climate.advance(0.6)
	require(climate.hour<0.1 and city.lamps[0].visible,"night lights and midnight rollover")
	climate.elapsed=89.8
	climate.weather=0
	climate.advance(4.5)
	require(climate.wetness>0.9 and climate.weather==1,"dynamic rain")
	climate.advance(90)
	require(climate.weather==2 and climate.env.fog_density>0.02,"fog transition")
	climate.hour=12
	climate.advance(0)
	require(not city.lamps[0].visible and climate.sun.light_energy>0.4,"daylight replaces street lighting")
	character.position=CAR_START+Vector3.RIGHT*2
	interact()
	for i in 3:
		car.position=venues.SITES[i]
		car_speed=0
		await frames(2)
		require(stage==9+i and credits==Progress.REWARDS[stage],"district stop "+str(i))
	require(disk.restore().get("stage")==11,"expanded route saved")
	venues.fuel=10
	venues.visit()
	require(venues.fuel==100,"pump service")
	reset_position()
	for i in 3:
		character.position=venues.SITES[i]
		venues.visit()
		await frames(3)
		require(venues.inside==i and character.position.distance_to(venues.address(i))<3,"enter room "+str(i))
		interact()
		venues.visit()
		require(venues.inside<0 and character.position.distance_to(venues.SITES[i])<1,"leave room "+str(i))
	require(venues.boost>0 and venues.coat==1,"coffee and wardrobe")
	reset_position()
	character.position=CAR_START+Vector3.RIGHT*2
	interact()
	for i in 3:
		stage=8+i
		route()
		require(guide.size()>1 and guide[-1].distance_to(venues.SITES[i])<4,"mapped route to district "+str(i))
		car.position=venues.SITES[i]
	require(ambience.engine.stream.data.size()==44100 and ambience.rain.playing,"generated engine and weather audio")
	await preload("res://qa_campaign.gd").run(self)
	for i in 2:DirAccess.remove_absolute(ProjectSettings.globalize_path(disk.slot(i)))
	await drain_audio()
	print("LG404_QA %d/%d passed"%[checks-failures,checks]);get_tree().quit(0 if failures==0 else 1)

var landscape:Control
var use_landscape:=false
var original_mask:=0
func toggle_landscape()->void:
	if not sim.road.Terrain.available():
		menu.message=campaign.tr2("Faltan datos de altura","Falten dades d’altitud")
		menu.open("map")
		return
	use_landscape=not use_landscape
	menu.close()
	update_landscape()

func terrain_active()->bool:
	return use_landscape and is_instance_valid(landscape) and landscape.visible and not paused and venues.inside<0 and not patrol.level and film.remaining<=0 and town.life.bus==null and town.rail_time<=0 and not sim.active(3) and camera_mode!=2
func update_landscape()->void:
	var outside:bool=use_landscape and not paused and venues.inside<0 and not patrol.level and film.remaining<=0 and town.life.bus==null and town.rail_time<=0 and not sim.active(3) and camera_mode!=2
	if not outside:
		if landscape:
			if landscape.visible:
				get_viewport().disable_3d=false
				city.refresh_detail(active_position(),quality,2)
			cam.cull_mask=original_mask
			landscape.hide()
			landscape.vp.render_target_update_mode=SubViewport.UPDATE_DISABLED
			if not use_landscape:
				landscape.queue_free()
				landscape=null
		return
	if not landscape:
		original_mask=cam.cull_mask
		landscape=preload("res://live_world.gd").new()
		hud.get_parent().add_child(landscape)
		hud.get_parent().move_child(landscape,0)
		landscape.start(self)
	else:
		landscape.show()
		landscape.vp.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
		landscape.sync_view()
	cam.cull_mask=0
	# The live view owns its SubViewport. Skip drawing even the main world sky.
	if not "--benchmark-unbatched" in OS.get_cmdline_user_args():get_viewport().disable_3d=true

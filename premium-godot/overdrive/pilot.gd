extends Node3D
## Separate scene and lifetime. No campaign, autosave or profile readers.
const Course=preload("res://overdrive/course.gd")
const Coach=preload("res://coach.gd")
const Drive=preload("res://overdrive/drive.gd")
var feedback:=preload("res://road_feedback.gd").new()
var drive:=Drive.new()
var city:=preload("res://city.gd").new()
var audio:=preload("res://ambience.gd").new()
var ui:=preload("res://overdrive/controls.gd").new()
var condition:=preload("res://condition.gd").new()
var cam:=Camera3D.new()
var car:=CharacterBody3D.new()
var cars:Array[CharacterBody3D]=[]
var wheels:Array[Node3D]
var gates:Array
var beacons:Node3D
var kick:=0.0
var camera_heading:=0.0
var sparks:=CPUParticles3D.new()
var smoke:=CPUParticles3D.new()
var chase:=false
var comfort:=false
var muted:=false
var wet:=false
var started:=false
var result:=""
var elapsed:=0.0
var passed:=0
var captured:=0.0
var disabled:=0.0
var best:={}
var record_path:=""
var trees:=preload("res://park.gd").new()
var signal_time:=0.0
var message:=""
var qa:=false
var paused_for_exit:=false

func _ready():
	var start:=Time.get_ticks_msec()
	var args:=OS.get_cmdline_user_args()
	qa="--pilot-test" in args
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	get_tree().auto_accept_quit=true
	add_child(feedback)
	add_child(city)
	city.build(0)
	city.surfaces.set_shader_parameter("detail",false)
	city.avenue.level=0
	add_child(trees)
	trees.build(city)
	trees.quality(0)
	gates=Course.build(city)
	var sky:=WorldEnvironment.new()
	sky.environment=Environment.new()
	sky.environment.background_mode=Environment.BG_SKY
	sky.environment.sky=Sky.new()
	sky.environment.sky.sky_material=ProceduralSkyMaterial.new()
	sky.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	sky.environment.ambient_light_color=Color("fcead9")
	sky.environment.ambient_light_energy=0.62
	add_child(sky)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-42,-32,0)
	sun.light_color=Color("ffdaae")
	add_child(sun)
	add_child(cam)
	cam.far=230
	cam.current=true
	get_viewport().scaling_3d_scale=0.6
	cars=[car,CharacterBody3D.new(),CharacterBody3D.new()]
	for i in cars.size():
		var body:=cars[i]
		add_child(body)
		body.motion_mode=CharacterBody3D.MOTION_MODE_FLOATING
		var shape:=BoxShape3D.new()
		shape.size=Vector3(1.86,1.26,4.37)
		city.attach_shape(body,shape,Vector3.UP*0.77)
		var rims:=Coach.install(city,body,[2,1,0][i],1.86,1.45,4.37,2.77,[Color("db632f"),Color("164075"),Color("ddc5a5")][i],true)
		var shade:=city.oval(body,Vector3(0,0.069,0),Vector3(1.13,0.009,2.38),Color(0.03,0.05,0.06,0.52))
		shade.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		body.set_meta("wheels",rims)
		if i==0:wheels=rims
	beacons=Node3D.new()
	cars[1].add_child(beacons)
	for side in [-1,1]:
		city.box(beacons,Vector3(0.52,0.12,0.18),Vector3(side*0.27,1.52,0),Color("2684ff") if side<0 else Color("ff5348"))
	smoke.amount=12
	smoke.lifetime=0.8
	smoke.mesh=SphereMesh.new()
	smoke.gravity=Vector3.UP*2
	smoke.scale_amount_min=0.2
	smoke.scale_amount_max=0.42
	smoke.color=Color("494949")
	smoke.position=Vector3(0.3,1.1,-1.7)
	smoke.emitting=false
	car.add_child(smoke)
	# One reusable burst, in world space so debris stays at the contact.
	sparks.emitting=false
	sparks.one_shot=true
	sparks.amount=10
	sparks.explosiveness=1
	sparks.lifetime=0.32
	sparks.direction=Vector3.UP
	sparks.spread=78
	sparks.initial_velocity_min=2
	sparks.initial_velocity_max=5
	sparks.gravity=Vector3.DOWN*14
	var chip:=BoxMesh.new()
	chip.size=Vector3(0.035,0.07,0.035)
	var amber:=StandardMaterial3D.new()
	amber.albedo_color=Color("ffb64b")
	amber.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	chip.material=amber
	sparks.mesh=chip
	add_child(sparks)
	add_child(audio)
	add_child(ui)
	ui.command.connect(command)
	drive.collision.connect(hit)
	drive.reward.connect(reward)
	comfort=Engine.get_meta("omega_comfort",false)
	muted=Engine.get_meta("omega_muted",false)
	if not qa and not "--pilot-shot" in args:
		record_path="user://overdrive-%d.json"%int(Engine.get_meta("lg_profile",1))
		if FileAccess.file_exists(record_path):
			var data=JSON.parse_string(FileAccess.get_file_as_string(record_path))
			if data is Dictionary:
				for key in ["race","chase","race-wet","chase-wet"]:
					var value=data.get(key,0)
					if typeof(value) in [TYPE_FLOAT,TYPE_INT] and value>0 and value<=60:best[key]=value
	reset("--chase" in args)
	print("LG404_PILOT_BOOT ms=",Time.get_ticks_msec()-start," cached=",city.cached)
	if qa:call_deferred("exercise")
	elif "--pilot-shot" in args:call_deferred("capture")

func reset(pursuit:bool):
	chase=pursuit
	started=false
	result=""
	message=""
	elapsed=0
	passed=0
	captured=0
	disabled=0
	signal_time=0
	smoke.emitting=false
	smoke.restart()
	smoke.emitting=false
	kick=0
	camera_heading=0.061
	sparks.emitting=false
	sparks.visible=false
	if audio.impact_player:audio.impact_player.stop()
	feedback.reset()
	drive.reset(0.061)
	condition.repair(car)
	beacons.visible=chase
	for i in cars.size():
		var body:=cars[i]
		body.position=Course.point([240,251 if chase else 240,167][i],[1.24,-1.24,-1.24][i])
		body.rotation=Vector3(0,0.061,0)
		body.velocity=Vector3.ZERO
		body.set_meta("stuck",0.0)
		body.set_meta("pace",0.0)
		body.set_meta("passed",false)
		body.set_meta("contact",false)
		body.get_node("Coachwork").rotation=Vector3.ZERO
		for wheel in body.get_meta("wheels"):
			wheel.rotation=Vector3.ZERO
			wheel.position.y=0.36
	for gate in gates:gate.show()
	update_view()

func command(key:String):
	match key:
		"R":reset(chase)
		"Tab":reset(not chase)
		"L":
			if not started or result!="":
				wet=not wet
				reset(chase)
			else:notify(ui.t("Cambia el clima antes de salir","Canvia el clima abans de sortir"))
		"V":
			comfort=not comfort
			smoke.emitting=drive.damage.front>0.6 and not comfort
			notify(ui.t("Confort","Confort")+(" ON" if comfort else " OFF"))
			if comfort:
				sparks.visible=false
				kick=0
		"M":
			muted=not muted
			if muted and audio.impact_player:audio.impact_player.stop()
			notify(ui.t("Audio","Àudio")+(" OFF" if muted else " ON"))
		"Esc":
			if paused_for_exit:return
			paused_for_exit=true
			await drain_audio()
			get_tree().change_scene_to_file.call_deferred("res://main.tscn")

func notify(text:String):
	message=text
	signal_time=1.4

func reward(kind:StringName,_id:String,points:int):
	var label:String={&"pass":ui.t("Adelantamiento","Avançament"),&"drift":ui.t("Derrape","Derrapatge"),&"takedown":ui.t("Rival detenido","Rival aturat")}[kind]
	notify(label+"  +%d"%points)

func hit(_zone:String,force:float):
	if not muted:audio.impact(force,true)
	if not comfort and force>6:
		kick=clampf(force/28,0,1)
		var edge:Vector3={"front":Vector3.FORWARD*2,"back":Vector3.BACK*2,"left":Vector3.LEFT,"right":Vector3.RIGHT}[_zone]
		sparks.position=car.to_global(edge+Vector3.UP*0.55)
		sparks.visible=true
		sparks.restart()
		sparks.emitting=true
	var d:=drive.damage
	car.set_meta("parts",Vector4i(roundi(d.front*100),roundi(maxf(d.left,d.right)*100),roundi(d.back*100),0))
	condition.reshape(car)
	smoke.emitting=d.front>0.6 and not comfort
	if not comfort and not qa and force>5:
		for id in Input.get_connected_joypads():Input.start_joy_vibration(id,0.25,0.45,0.14)

func _physics_process(dt:float):
	if paused_for_exit or qa:return
	var controls:=ui.sample()
	if result=="" and (started or controls[0]!=0):
		advance(dt,controls)
	update_view(dt)

func advance(dt:float,controls:Array):
	started=true
	elapsed+=dt
	signal_time-=dt
	disabled=maxf(0,disabled-dt)
	var before:=car.position
	drive.step(dt,controls[0],controls[1],controls[2],controls[3],float(wet))
	car.rotation.y=drive.yaw
	car.velocity=drive.velocity
	car.move_and_slide()
	for j in car.get_slide_collision_count():
		var contact:=car.get_slide_collision(j)
		var other:=contact.get_collider()
		var i:=cars.find(other) if other is CharacterBody3D else -1
		if i>0:other.set_meta("contact",true)
		if drive.impact(str(other.get_instance_id()),contact.get_normal(),other.velocity if i>0 else Vector3.ZERO,i==1 and disabled<=0):
			disabled=2.0
	for i in [1,2]:
		var other:=cars[i]
		if before.z>other.position.z and car.position.z<=other.position.z and not other.get_meta("passed"):
			other.set_meta("passed",true)
			var gap:=absf(car.position.x-other.position.x)
			if not other.get_meta("contact") and gap>1.92 and gap<3.15:drive.near_miss(str(i))
		move_bot(i,dt)
	var target:Vector3=gates[passed].position
	if before.z>target.z and car.position.z<=target.z:
		if absf(car.position.x-target.x)>3.55:
			result=ui.t("Puerta perdida","Porta perduda")
		else:
			gates[passed].hide()
			passed+=1
	if chase:
		var close:=cars[1].position.distance_squared_to(car.position)<40 and disabled<=0
		captured=move_toward(captured,2 if close else 0,dt)
		if captured>=2:result=ui.t("Interceptado","Interceptat")
	elif cars[1].position.z<=Course.GATES[-1]:result=ui.t("Ganó el rival","Ha guanyat el rival")
	if elapsed>=60:result=ui.t("Tiempo agotado","Temps esgotat")
	if passed==gates.size() and result=="":
		var mode:=("chase" if chase else "race")+("-wet" if wet else "")
		var record:bool=elapsed<best.get(mode,INF)
		if record:best[mode]=elapsed
		result=ui.t("Meta","Meta")+" · %.2f s  /  %s %.2f s"%[elapsed,ui.t("Récord","Rècord"),best[mode]]
		if record and record_path!="" and not preload("res://progress.gd").write_snapshot(record_path,JSON.stringify(best)):
			result+=ui.t(" · Sin guardar"," · Sense desar")
	var braking:bool=controls[2] or controls[0]*drive.speed<0
	feedback.update_car(car,dt,drive.speed,braking,drive.drift>0.22 or (braking and absf(drive.speed)>12),drive.damage.back)
	for wheel in wheels:
		wheel.rotate_x(-drive.speed*dt/0.36)
		wheel.position.y=0.36+feedback.bump(wheel.global_position)
	var panel:=car.get_node("Coachwork") as Node3D
	panel.rotation=Vector3(drive.pitch,0,drive.roll)

func move_bot(i:int,dt:float):
	var bot:=cars[i]
	var z:=bot.position.z
	var lane:=-1.24
	var goal:=18.0 if i==1 else 7.0
	if i==1 and chase:
		goal=24
		if car.position.z<z and z-car.position.z<22:lane=clampf(car.position.x-Course.point(car.position.z).x,-1.25,1.25)
	elif i==1:lane=1.22 if z<147 and z>70 else -1.24
	if z<88 and z>35:
		goal=minf(goal,7)
		lane=0
	if z< -32 or (i==1 and disabled>0):goal=0
	for obstacle in cars:
		if obstacle==bot:continue
		var rel:=bot.to_local(obstacle.position)
		if rel.z<0 and rel.z> -13 and absf(rel.x)<2.05:
			if i==1 and not chase and z>90:lane=1.3 if rel.x<=0.4 else -1.3
			if rel.z> -6 and not (i==1 and chase and obstacle==car):goal=0
	var speed:=move_toward(float(bot.get_meta("pace")),goal,dt*(12 if goal<bot.get_meta("pace") else 6))
	bot.set_meta("pace",speed)
	bot.rotation.y-=Course.steering(bot,speed,lane)*minf(1.6,speed*0.24)*dt
	bot.velocity=-bot.basis.z*speed
	bot.move_and_slide()
	var stuck:=float(bot.get_meta("stuck"))+dt if speed>2 and bot.get_real_velocity().length()<0.5 else 0.0
	if stuck>1.5:
		print("LG404_AI_STUCK ",i," ",bot.position)
		bot.set_meta("pace",-2.5)
		stuck=0
	bot.set_meta("stuck",stuck)
	for wheel in bot.get_meta("wheels"):wheel.rotate_x(-speed*dt/0.36)

func update_view(dt:=0.0):
	var pace:=clampf(absf(drive.speed)/32,0,1)
	var response:=1.0-exp(-dt*9.0)
	camera_heading=drive.yaw if comfort or dt==0 else lerp_angle(camera_heading,drive.yaw,response)
	var back:=Vector3.BACK.rotated(Vector3.UP,camera_heading)
	kick=move_toward(kick,0,dt*4.5)
	var focus:=car.position+Vector3.UP*1.35
	var eye:=focus+back*(6.8 if comfort else 6.8+0.85*pace-0.44*kick)+Vector3.UP*2.35
	var ray:=PhysicsRayQueryParameters3D.create(focus,eye,1,[car.get_rid()])
	var wall:=get_world_3d().direct_space_state.intersect_ray(ray)
	cam.position=eye if wall.is_empty() else wall.position+wall.normal*0.24
	cam.look_at(focus-back*6 if comfort else focus-back*6+drive.velocity*0.09)
	cam.fov=65 if comfort else lerpf(cam.fov,65+pace*7+float(drive.boosting)*2,response) if dt>0 else 65
	city.refresh_detail(cam.position,0)
	city.surfaces.set_shader_parameter("wet",float(wet))
	audio.rain.volume_db=-24+6*pace if wet and not muted else -80
	var running:=started and result=="" and not muted
	audio.engine.pitch_scale=0.7+drive.rpm/3000
	audio.engine.volume_db=-20+5*pace+2*float(drive.boosting) if running else -80
	audio.siren.volume_db=-21 if running and chase and disabled<=0 else -80
	var title:=ui.t("HUIDA","FUGIDA") if chase else ui.t("CARRERA","CURSA")
	ui.banner.text="%s    /    %d · 06     %05.2f s"%[title,passed,elapsed]
	ui.readout.text="%03d km/h    ·    N₂O %02d    ·    %04d pts"%[absf(drive.speed)*3.6,drive.nitro,drive.score]
	if result!="":ui.hint.text=result+"    /    R"
	elif signal_time>0:ui.hint.text=message
	elif not started:
		ui.hint.text=ui.t("Escapa de la patrulla","Escapa de la patrulla") if chase else ui.t("Llega primero","Arriba primer")
		if wet:ui.hint.text+="   ·   "+ui.t("Mojado","Mullat")
		if ui.touch:ui.hint.text+="   ·   "+ui.t("Gas para acelerar   /   FRENO derrapa","Gas per accelerar   /   FRE frena")
		elif not Input.get_connected_joypads().is_empty():ui.hint.text+="   ·   RT / LT    ·    A " + ui.t("Freno","Fre") + "    ·    B N₂O"
		else:ui.hint.text+="   ·   WASD   /   "+ui.t("Mayús · N₂O   /   Espacio · freno","Maj · N₂O   /   Espai · fre")
	else:
		ui.hint.text=ui.t("Control","Control")+"  %d m"%maxi(0,roundi(car.position.z-gates[passed].position.z))
		if chase:ui.hint.text+="    ·    "+ui.t("Patrulla","Patrulla")+" %.0f m    ·    "%car.position.distance_to(cars[1].position)+ui.t("Captura","Captura")+"  %d%%"%int(captured*50)
		else:ui.hint.text+="    ·    Rival  %+.0f m"%(cars[1].position.z-car.position.z)

func capture():
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var err:=get_viewport().get_texture().get_image().save_png(OS.get_environment("LG_CAPTURE"))
	await drain_audio()
	get_tree().quit(err)

func exercise():
	var laps:=0
	var ticks:=0
	var args:=OS.get_cmdline_user_args()
	var target:=108000 if "--stress" in args else 0
	if "--long" in args:target=432000
	var times:=PackedInt64Array()
	times.resize(target+3600 if target else 21600)
	var last:=Time.get_ticks_usec()
	var success:=ui.axis(0.15)==0 and is_equal_approx(ui.axis(-1),-1)
	if ui.touch:
		for glyph in ["←","→","↑","↓","▣"]:
			if glyph in ui.hint.text:
				push_error("Unsupported web control glyph")
				success=false
		for role in ["gas","steer_left"]:
			var finger:=InputEventScreenTouch.new()
			finger.index=ui.pads.keys().find(role)
			finger.position=ui.mobile_rects[role].get_center()
			finger.pressed=true
			ui._input(finger)
		success=success and ui.sample().slice(0,2)==[1.0,-1.0]
		ui.layout()
		success=success and ui.sample().slice(0,2)==[0.0,0.0]
	# With no throttle after launch, the player must lose in both modes.
	for pursuit in [true,false]:
		reset(pursuit)
		while result=="":
			await get_tree().physics_frame
			advance(1.0/60,[float(elapsed<0.15),0,false,false])
		print("LG404_LOSS ",result)
		if result!=("Interceptado" if pursuit else "Ganó el rival"):success=false
	last=Time.get_ticks_usec()
	while laps<6 or ticks<target:
		reset(laps%2==1)
		wet=laps%3==2
		await get_tree().physics_frame
		if drive.score!=0 or passed!=0 or drive.damage.front!=0 or not gates[0].visible:success=false
		while result=="":
			await get_tree().physics_frame
			var z:=car.position.z
			var speed:=26.0 if z>108 or z<28 else (13.0 if z>81 else 7.0)
			var gas:=clampf((speed-drive.speed)*0.8,-1,1)
			var steer:=Course.steering(car,drive.speed,1.1 if z>83 else 0.0)
			advance(1.0/60,[gas,steer,false,z>150])
			update_view(1.0/60)
			ticks+=1
			var now:=Time.get_ticks_usec()
			times[ticks-1]=now-last
			last=now
			if laps==0 and ticks%60==0:print("TRACE ",car.position," ",drive.speed," rival ",cars[1].position)
		laps+=1
		print("LG404_LAP ",laps," chase=",chase," wet=",wet," ",result," gates=",passed," pos=",car.position," mem=",OS.get_static_memory_usage()," nodes=",get_tree().get_node_count())
		if not result.begins_with("Meta"):
			success=false
			if target>0:break
	times.resize(ticks)
	times.sort()
	print("LG404_PILOT ok=",success," laps=",laps," simulated_s=",ticks/60.0," wall_tick_us p50=",times[ticks/2]," p95=",times[int(ticks*0.95)]," p99=",times[int(ticks*0.99)])
	await drain_audio()
	get_tree().quit(0 if success else 1)

func drain_audio():
	audio.silence()
	var deadline:=Time.get_ticks_msec()+320
	while Time.get_ticks_msec()<deadline:
		OS.delay_msec(8)
		await get_tree().process_frame

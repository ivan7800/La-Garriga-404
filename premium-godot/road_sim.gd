extends RefCounted
# Optional controls, independent of campaign assists.
var g:Node3D
const Terrain=preload("res://relief.gd")
# Signed slope along the chassis. Gravity also opposes braking downhill.
static func slope_rate(rate:float,grade:float,delta_speed:float)->float:
	if is_zero_approx(delta_speed):return rate
	return maxf(0.25,rate-signf(delta_speed)*9.81*grade/sqrt(1.0+grade*grade))

func elevation_text()->String:
	if not Terrain.available():return ""
	var pos:Vector3=g.car.position
	var grade:=Terrain.grade(pos,-g.car.basis.z)
	return "≈ %.0f m    ·    %+.1f %%"%[Terrain.height(pos.x,pos.z),100*grade]

var gear:=1
var stalled:=false
var turn:=0
var beams:=false
var wheel:=false
var meter:=0.0
var surface_meter:=0.0
var mirror:SubViewport
var rear:Camera3D
var last_view:=0
var indicators:Node3D
var signals:Array[Node3D]=[]
var since:=0.0
var limiter:=false
var wear_meter:=0.0
var driven:Node3D
func t(es:String,ca:String)->String:return g.campaign.tr2(es,ca)
func reset()->void:
	gear=1
	stalled=false
	turn=0
	beams=false
	limiter=false
	driven=null
	if indicators:indicators.hide()
	if mirror:mirror.render_target_update_mode=SubViewport.UPDATE_DISABLED
func manual()->bool:return g.sim.d.manual==1 and not g.touch and g.vehicle_kind not in [6,7]
func status()->String:
	var drivetrain:String=g.transmission.label+" · "+str(roundi(g.transmission.rpm))+" RPM"
	if manual():drivetrain=t("CALADO · 6","ATURAT · 6") if stalled else ("N" if Input.is_physical_key_pressed(KEY_0) else "M%d"%gear)
	return "%s   %s   %s   %s   %.1f km"%[drivetrain,["","◀","▶","◀ ▶"][turn],"HIGH" if beams else "", "30" if limiter else "",g.sim.d.distance/1000.0]
func select_gear(i:int,clutch:bool)->void:
	if not manual() or i not in range(1,6):return
	if not clutch:
		g.note(t("Mantén 0 para embragar","Mantén 0 per embragar"))
		return
	gear=i
func input(event:InputEvent)->void:
	if not g.driving or event is not InputEventKey or not event.pressed or event.echo:return
	var key:int=event.physical_keycode
	if key>=KEY_1 and key<=KEY_5:select_gear(key-KEY_0,Input.is_physical_key_pressed(KEY_0))
	elif key==KEY_6:
		gear=1
		stalled=false
	elif key in [KEY_7,KEY_8,KEY_9]:blink(key-KEY_6)
	elif key==KEY_MINUS:beams=not beams
func blink(side:int)->void:
	turn=side if side!=turn else 0
	since=0
func adjust(target:float,speed:float,clutch:bool)->float:
	if limiter:target=minf(target,30.0/3.6)
	if not manual():return target
	if clutch:return 0
	if gear>=3 and speed<1 and target>0:stalled=true
	if stalled:return 0
	return minf(target,[0.0,5.4,10.5,15.7,21.5,45.0][gear])
func wheel_input()->Vector2:
	var pads:=Input.get_connected_joypads()
	if pads.is_empty():return Vector2.ZERO
	var axis:=Input.get_joy_axis(pads[0],JOY_AXIS_LEFT_X)
	var throttle:=Input.get_joy_axis(pads[0],JOY_AXIS_TRIGGER_RIGHT)-Input.get_joy_axis(pads[0],JOY_AXIS_TRIGGER_LEFT)
	return Vector2(axis if absf(axis)>0.05 else 0.0,clampf(throttle,-1,1))
func create_mirror()->void:
	mirror=SubViewport.new()
	mirror.size=Vector2i(320,86)
	mirror.render_target_update_mode=SubViewport.UPDATE_DISABLED
	g.add_child(mirror)
	rear=Camera3D.new()
	rear.fov=49
	rear.far=92
	rear.current=true
	mirror.add_child(rear)
func reflect(h:Control)->void:
	if mirror and g.driving and g.sim.d.mirror:
		h.draw_rect(Rect2(603,194,330,96),Color("101c25"))
		h.draw_texture_rect(mirror.get_texture(),Rect2(608,199,-320,86),false)
func lamps()->void:
	indicators=Node3D.new()
	g.add_child(indicators)
	for i in [-1,1]:
		var group:=Node3D.new()
		indicators.add_child(group)
		signals.append(group)
		for j in [-1,1]:
			var lamp:MeshInstance3D=g.city.box(group,Vector3(0.24,0.12,0.18),Vector3(i*0.73,0.78,j*2.15),Color("ff9c26"))
			lamp.material_override.emission_enabled=true
			lamp.material_override.emission=Color("ff960d")
			lamp.material_override.emission_energy_multiplier=3
func tick(dt:float)->void:
	if not g.sim.active(2) or not g.driving:
		if driven!=null:reset()
		return
	if driven!=g.car:
		if driven!=null:reset()
		driven=g.car
	if turn:
		if not indicators:lamps()
		indicators.transform=g.car.transform
		since+=dt
		indicators.visible=fmod(since,0.72)<0.36
		for i in 2:signals[i].visible=turn in [3,i+1]
		if turn!=3 and since>8:turn=0
	elif indicators:indicators.hide()
	if g.sim.d.mirror:
		if not mirror:create_mirror()
		if Time.get_ticks_msec()-last_view>=80:
			last_view=Time.get_ticks_msec()
			rear.position=g.car.position+g.car.basis*Vector3(0,1.56,2.4)
			rear.rotation=Vector3(-0.09,g.car.rotation.y+PI,0)
			mirror.render_target_update_mode=SubViewport.UPDATE_ONCE
	var travel:=absf(g.car_speed)*dt
	meter+=travel
	g.sim.d.distance=mini(99999999,g.sim.d.distance+int(meter))
	meter-=floorf(meter)
	if g.vehicle_kind==6:return
	if g.car==g.blue:
		surface_meter+=travel*(1+g.climate.wetness*2.5)
		if surface_meter>=75:
			surface_meter-=75
			g.sim.d.mud=mini(100,g.sim.d.mud+2)
			g.repaint()
	wear_meter+=travel*(1+g.skid.length()*0.5)
	if wear_meter>=750:
		wear_meter-=750
		var wear:Vector4i=g.condition.parts(g.car)
		wear.w=mini(100,wear.w+2)
		wear.x=mini(100,wear.x+1)
		wear.z=mini(100,wear.z+1)
		g.car.set_meta("parts",wear)
		g.condition.record_car(g.car)
		g.campaign.save()
func option(key:String)->void:
	if key=="wheel":wheel=not wheel
	elif key=="beams":beams=not beams
	elif key=="limit":limiter=not limiter
	else:
		g.sim.d[key]=1-g.sim.d[key]
		stalled=false
		gear=1
		g.campaign.save()
	g.menu.open("driving")
func page()->void:
	var m=g.menu
	m.btn(t("Cambio","Canvi")+" · "+("Manual" if manual() else "Auto"),option.bind("manual"))
	m.btn("Retrovisor · "+("ON" if g.sim.d.mirror else "OFF"),option.bind("mirror"))
	m.btn(t("Volante","Volant")+" · "+("X / LT / RT" if wheel else "OFF"),option.bind("wheel"))
	m.btn("30 km/h · "+("ON" if limiter else "OFF"),option.bind("limit"))
	m.btn(t("Largas","Llargues")+" · "+("ON" if beams else "OFF"),option.bind("beams"))
	m.btn(t("Escuela y asistencias","Escola i assistències"),m.open.bind("course60"))
	if g.town.job<0 and not g.patrol.level and not g.stolen and not g.cargo and g.venues.inside<0:m.btn(t("Grúa · Recuperar coche","Grua · Recupera cotxe"),tow)
	m.btn(t("Conducir","Condueix"),m.close)
	g.sim.panel(t("Conducción","Conducció"),t("0 + 1–5   Embrague y marcha. Arranca en primera.\n6   Reiniciar tras calado. S   Marcha atrás.\n7 / 8 / 9   Izquierda, derecha y emergencia.\n−   Luces largas. C   Cambiar cámara.\nVolante compatible con eje X y pedales LT / RT. La pantalla táctil usa cambio automático.","0 + 1–5   Embragatge i marxa. Arrenca en primera.\n6   Torna a arrencar. S   Marxa enrere.\n7 / 8 / 9   Esquerra, dreta i emergència.\n−   Llums llargs. C   Canvia la càmera.\nVolant compatible amb eix X i pedals LT / RT. La pantalla tàctil usa canvi automàtic."),status())

# Compressed distances, in metres per tank percentage. Idling and load matter.
func fuel_cost(dt:float)->float:
	var speed:=absf(g.car_speed)
	return dt*(0.002+speed*(0.008+speed*0.00016+g.skid.length()*0.0015))
func tow()->void:
	if not g.sim.active(2) or g.patrol.level or g.stolen or g.cargo or g.town.job>=0 or g.venues.inside>=0:return
	if absf(g.car_speed)>0.6:
		g.menu.message=t("Detente antes de pedir la grúa.","Atura’t abans de demanar la grua.")
		g.menu.open("driving")
		return
	g.reset_position()
	g.venues.fuel=maxf(g.venues.fuel,15)
	g.condition.repair(g.blue)
	g.campaign.save()
	g.menu.close()
	g.note(t("Asistencia · Coche recuperado","Assistència · Cotxe recuperat"))
func wash()->void:
	g.sim.d.mud=0
	g.repaint()
	reset()

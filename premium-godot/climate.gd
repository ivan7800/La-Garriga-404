extends Node
var other_side:=false
var hour:=16.0
var weather:=0
var elapsed:=0.0
var sun:DirectionalLight3D
var env:Environment
var city:Node3D
var sky:ProceduralSkyMaterial
var wetness:=0.0
var intensity:=1.0
var reduce_flash:=false
var flash:=0.0
const NAMES:=["Despejado","Lluvia","Niebla","Nubes"]
func setup(district:Node3D,world:Environment,light:DirectionalLight3D)->void:
	city=district
	sun=light
	env=world
	sky=world.sky.sky_material
	advance(0)
func advance(dt:float)->void:
	var world_hour:=hour
	hour=3.0+4.0/60 if other_side else fposmod(hour+dt/30,24)
	elapsed+=dt
	if elapsed>=90:
		weather=(weather+int(elapsed/90))%4
		elapsed=fmod(elapsed,90)
	wetness=move_toward(wetness,1.0 if weather==1 else 0.0,dt*0.25)
	intensity=smoothstep(-0.15,0.42,sin((hour-6)*PI/12))
	var sunset:=1.0-smoothstep(0.0,2.1,minf(absf(hour-6.0),absf(hour-18.0)))
	var twilight:=1.0-smoothstep(0.0,1.45,minf(absf(hour-6.0),absf(hour-18.0)))
	var cloud:=0.0 if weather==0 else 0.55
	env.tonemap_exposure=lerpf(1.13,0.68-cloud*0.16,intensity*(1.0-0.65*sunset))
	var horizon:=Color("b4d2ec").lerp(Color("ffac66"),sunset).lerp(Color("96aab6"),cloud)
	sky.sky_top_color=Color("070e21").lerp(Color("316898").lerp(Color("788990"),cloud),intensity)
	sky.sky_horizon_color=Color("142340").lerp(horizon,intensity).lerp(Color("f7815c"),twilight*0.43*(1-cloud))
	sky.ground_horizon_color=sky.sky_horizon_color
	sky.sky_curve=0.24
	sky.sun_angle_max=8.0
	sky.sun_curve=0.09
	env.fog_light_color=sky.sky_horizon_color
	var mist:=0.0032*(1.0-smoothstep(0.0,1.8,absf(hour-6.75))) if weather in [0,3] else 0.0
	env.fog_density=move_toward(env.fog_density,[0.0015,0.008,0.025,0.004][weather]+mist,dt*0.004)
	env.ambient_light_energy=lerpf(0.30,0.51,intensity)+0.07*sunset
	env.ambient_light_color=Color("738bb6").lerp(Color("dce8f8"),intensity)
	sun.rotation_degrees=Vector3(-maxf(5,68*sin((hour-6)*PI/12)),(hour-12)*14+24,0)
	flash=0.0
	if weather==1 and wetness>0.8:
		var storm:=fmod(elapsed,23.0)
		flash=0.0 if reduce_flash else 1.6*maxf(0,1.0-absf(storm-12.0)*6)
	sun.light_energy=intensity*(0.86-cloud*0.79)+flash
	env.ambient_light_energy+=flash*0.28
	sun.light_color=Color("ffe7c4").lerp(Color("ff9c62"),sunset)
	city.clock_faces(hour)
	city.avenue.light(maxf(1.0-intensity,0.67*twilight))
	city.surfaces.set_shader_parameter("wet",wetness)
	city.surfaces.set_shader_parameter("dusk",1.0-intensity)
	for lamp in city.lamps:
		lamp.visible=intensity<0.7 or twilight>0.46
		lamp.light_color=Color("ffb564")
		lamp.omni_range=9.4
		lamp.light_energy=maxf(1-intensity,0.56*twilight)*(6.6+wetness)
	if other_side:hour=world_hour
func status()->String:
	if other_side:return "03:04   ·   404"
	return "%02d:%02d   ·   %s"%[int(hour),int(hour*60)%60,NAMES[weather]]

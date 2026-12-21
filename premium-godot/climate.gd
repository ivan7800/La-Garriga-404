extends Node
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
	hour=fposmod(hour+dt/30,24)
	elapsed+=dt
	if elapsed>=90:
		weather=(weather+int(elapsed/90))%4
		elapsed=fmod(elapsed,90)
	wetness=move_toward(wetness,1.0 if weather==1 else 0.0,dt*0.25)
	intensity=smoothstep(-0.15,0.42,sin((hour-6)*PI/12))
	var sunset:=1.0-absf(2*intensity-1)
	var twilight:=1.0-smoothstep(0.0,1.45,minf(absf(hour-6.0),absf(hour-18.0)))
	var cloud:=0.0 if weather==0 else 0.55
	var horizon:=Color("b4d2ec").lerp(Color("ff9960"),sunset).lerp(Color("96aab6"),cloud)
	sky.sky_top_color=Color("070e21").lerp(Color("316898").lerp(Color("788990"),cloud),intensity)
	sky.sky_horizon_color=Color("142340").lerp(horizon,intensity).lerp(Color("f7815c"),twilight*0.43*(1-cloud))
	sky.ground_horizon_color=sky.sky_horizon_color
	sky.sky_curve=0.12
	env.fog_light_color=sky.sky_horizon_color
	env.fog_density=move_toward(env.fog_density,[0.0015,0.008,0.025,0.004][weather],dt*0.004)
	env.ambient_light_energy=lerpf(0.27,0.52,intensity)
	env.ambient_light_color=Color("819bcb").lerp(Color("dce8f8"),intensity)
	sun.rotation_degrees=Vector3(-maxf(5,68*sin((hour-6)*PI/12)),(hour-12)*13,0)
	flash=0.0
	if weather==1 and wetness>0.8:
		var storm:=fmod(elapsed,23.0)
		flash=0.0 if reduce_flash else 1.6*maxf(0,1.0-absf(storm-12.0)*6)
	sun.light_energy=intensity*(0.78-cloud*0.58)+flash
	env.ambient_light_energy+=flash*0.28
	sun.light_color=Color("ffe7c4").lerp(Color("ff9c62"),sunset)
	for lamp in city.lamps:
		lamp.visible=intensity<0.7
		lamp.light_color=Color("ffb564")
		lamp.omni_range=9.4
		lamp.light_energy=(1-intensity)*(4.15+wetness*0.95)
func status()->String:
	return "%02d:%02d   ·   %s"%[int(hour),int(hour*60)%60,NAMES[weather]]

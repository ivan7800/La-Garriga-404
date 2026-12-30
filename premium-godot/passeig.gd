extends RefCounted
const HOURS:=[12.0,17.55,15.2,22.0,22.0]
const FILES:=["noon","sunset","rain","night","night-rain"]
const ES:=["Mediodía","Atardecer","Lluvia","Noche","Noche con lluvia"]
const CA:=["Migdia","Capvespre","Pluja","Nit","Nit amb pluja"]
const PLACES:=[Vector3(2.94,1.56,0.3),Vector3(-4.65,1.62,-10.65),Vector3(0.7,1.73,87.0),Vector3(11.9,5.6,244.0)]
const TARGETS:=[Vector3(-2.95,1.38,-8.1),Vector3(-9.45,1.56,-15.58),Vector3(5.2,1.26,116.0),Vector3(10.3,1.5,204.0)]
var saved:={}
var index:=0
var spot:=0
var source:="home"
var hidden:Array[Node3D]=[]

func begin(g:Node3D,origin:String)->void:
	if not saved.is_empty():return
	source=origin
	var c=g.climate
	saved={"camera":g.cam.transform,"fov":g.cam.fov,"hour":c.hour,"weather":c.weather,"wet":c.wetness,"elapsed":c.elapsed,"fog":c.env.fog_density}
	hidden.clear()
	for item in [g.marker,g.cockpit,g.beam]+g.arrows:
		if item.visible:
			hidden.append(item)
			item.hide()
	spot=0
	show(g,0)

func show(g:Node3D,scene:int)->void:
	index=scene
	var c=g.climate
	c.hour=HOURS[scene]
	c.elapsed=0
	var rainy:=scene in [2,4]
	c.weather=1 if rainy else 0
	c.wetness=1.0 if rainy else 0.0
	c.env.fog_density=0.010 if rainy else 0.002
	c.advance(0)
	g.city.avenue.trading(c.hour,g.campaign.ca)
	g.cam.position=PLACES[spot]
	g.cam.look_at(TARGETS[spot])
	g.cam.fov=61 if spot!=3 else 52
	g.city.refresh_detail(g.cam.position,g.quality)
	g.city.avenue.view(g.cam,c.wetness,false)
	g.scenery.park.leaf_mat.set_shader_parameter("wind",0.48+c.wetness*1.7)

func finish(g:Node3D,keep_weather:=false)->void:
	if saved.is_empty():return
	g.cam.transform=saved.camera
	g.cam.fov=saved.fov
	var c=g.climate
	if not keep_weather:
		c.hour=saved.hour
		c.weather=saved.weather
		c.wetness=saved.wet
		c.elapsed=saved.elapsed
		c.env.fog_density=saved.fog
		c.advance(0)
	g.city.avenue.trading(c.hour,g.campaign.ca)
	for item in hidden:item.show()
	hidden.clear()
	g.city.refresh_detail(g.cam.position,g.quality)
	g.city.avenue.view(g.cam,c.wetness,g.venues.inside>=0 or (g.driving and g.camera_mode==2))
	g.scenery.park.leaf_mat.set_shader_parameter("wind",0.48+c.wetness*1.7)
	saved.clear()

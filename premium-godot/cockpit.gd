extends Node3D
# Local coordinates in metres, relative to the driver's eye.
var wheel:=Node3D.new()
var readout:=Label3D.new()
var needle:=Node3D.new()
var wiper:=Node3D.new()
var sweep:=0.0

func build(city:Node3D)->void:
	var dash:=Node3D.new()
	add_child(dash)
	var graphite:=Color("152330")
	var black:=Color("0c1016")
	var silver:=Color("80969d")
	var amber:=Color("f7ad59")
	city.box(dash,Vector3(2.5,0.31,0.25),Vector3(0,-0.433,-0.84),graphite).rotation.x=-0.16
	city.box(dash,Vector3(2.5,0.014,0.018),Vector3(0,-0.341,-0.691),silver)
	city.box(dash,Vector3(2.5,0.006,0.018),Vector3(0,-0.354,-0.691),amber)
	for side in [-1,1]:
		city.box(dash,Vector3(0.083,1.37,0.081),Vector3(side*0.971,0.12,-0.858),graphite).rotation.z=side*0.35
		city.box(dash,Vector3(0.175,0.059,0.031),Vector3(side*0.602,-0.304,-0.684),black)
		for slat in 7:
			city.box(dash,Vector3(0.006,0.047,0.009),Vector3(side*0.602+0.023*(slat-3),-0.304,-0.666),silver)
		var origin:=Vector3(side*0.354,-0.276,-0.672)
		city.cylinder(dash,0.093,0.093,0.041,origin,silver,36).rotation.x=PI/2
		city.cylinder(dash,0.086,0.086,0.045,origin,black,36).rotation.x=PI/2
		for i in 17:
			var angle:float=2.1-4.2*i/16
			city.box(dash,Vector3(0.004,0.013,0.004),origin+Vector3(-sin(angle)*0.073,cos(angle)*0.073,0.024),amber if i>13 else Color.WHITE).rotation.z=angle
		if side<0:
			needle.position=origin+Vector3.BACK*0.029
			add_child(needle)
			city.box(needle,Vector3(0.005,0.069,0.004),Vector3.UP*0.034,Color("ff521f"))
	city.bake_parts(dash,10)
	add_child(readout)
	readout.position=Vector3(0.354,-0.277,-0.642)
	readout.font_size=42
	readout.pixel_size=0.00118
	readout.modulate=Color("82ffdd")
	add_child(wheel)
	wheel.position=Vector3(0,-0.347,-0.495)
	var rim:=MeshInstance3D.new()
	var torus:=TorusMesh.new()
	torus.inner_radius=0.174
	torus.outer_radius=0.208
	torus.rings=48
	torus.ring_segments=10
	rim.mesh=torus
	rim.rotation.x=PI/2
	rim.material_override=city.material(black)
	wheel.add_child(rim)
	for angle in [PI/2,-PI/2,PI]:
		city.box(wheel,Vector3(0.038,0.191,0.024),Vector3.UP.rotated(Vector3.BACK,angle)*0.093,graphite).rotation.z=angle
	city.cylinder(wheel,0.067,0.067,0.049,Vector3.ZERO,black,24).rotation.x=PI/2
	city.box(wheel,Vector3(0.053,0.013,0.006),Vector3.BACK*0.026,silver)
	city.box(wheel,Vector3(0.015,0.037,0.036),Vector3.UP*0.19,amber)
	add_child(wiper)
	wiper.position=Vector3(-0.355,-0.341,-1.02)
	city.box(wiper,Vector3(0.008,0.546,0.009),Vector3.UP*0.273,black)
	city.box(wiper,Vector3(0.019,0.51,0.018),Vector3.UP*0.575,black)
	hide()

func drive(g:Node3D,dt:float)->void:
	visible=g.driving and g.camera_mode==2 and g.vehicle_kind not in [6,7] and g.film.remaining<=0
	if not visible:return
	wheel.rotation.z=-g.steering*1.52
	var speed:=absi(roundi(g.car_speed*3.6))
	readout.text="%03d"%speed
	needle.rotation.z=2.1-4.2*minf(1,speed/200.0)
	sweep=fmod(sweep+dt*5.7,TAU) if g.climate.weather==1 else 0.0
	wiper.rotation.z=-1.52+0.89*(1-cos(sweep))

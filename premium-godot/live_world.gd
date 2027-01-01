extends "res://relief.gd"
# Project the running simulation onto the DEM. Only visuals cross worlds.
# Never duplicate game scripts, collision bodies, clocks or save state.
var copies:Dictionary={}
var sun_live:DirectionalLight3D
var lights:Array[Label3D]=[]
var last_hour:=-1
var headlamp:SpotLight3D
var sources:Array=[]
var dots:Array[Node3D]=[]
var projected:Dictionary={}
var visible_copies:=0
var sync_count:=0
var projection_updates:=0
var unbatched:bool="--benchmark-unbatched" in OS.get_cmdline_user_args()

func sync_resolution()->void:
	if unbatched:return
	# Match the main render profile including adaptive scaling. HUD stays 720p.
	var scale:float=g.get_viewport().scaling_3d_scale
	var target:=Vector2i(roundi(1280*scale),roundi(720*scale))
	if vp.size!=target:vp.size=target

func start(game:Node3D)->void:
	live=true
	setup(game)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	for child in get_children():
		if child is Control and child is not TextureRect:child.hide()
	set_process(false)
	set_physics_process(false)
	cam.near=0.09
	cam.far=1100
	sun_live=vp.get_child(1)
	headlamp=SpotLight3D.new()
	vp.add_child(headlamp)
	headlamp.spot_angle=37
	headlamp.light_energy=4
	for actor in g.population.actors:sources.append(actor.body)
	sources.append_array([g.blue,g.red,g.character,g.marker,g.campaign.contact,g.campaign.rival,g.campaign.wing,g.scenery.responder])
	sources.append_array(g.campaign.pickups)
	for i in g.venues.SITES.size():
		var p:Vector3=g.venues.SITES[i]
		var sign:=Label3D.new()
		vp.add_child(sign)
		sign.position=point(p.x,p.z,2.85)
		sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		sign.font_size=36
		sign.outline_size=9
		sign.pixel_size=0.009
		sign.visibility_range_end=44
		lights.append(sign)
	for i in 16:
		var dot:Node3D=g.city.cylinder(ground,0.17,0.17,0.04,Vector3.ZERO,Color("ffd068"),8)
		dots.append(dot)
	sync_view()

func collect(source:Node3D,list:Array)->void:
	if source is MeshInstance3D and source.mesh:
		var visual:=MeshInstance3D.new()
		visual.mesh=source.mesh
		visual.material_override=source.material_override
		for i in source.get_surface_override_material_count():
			visual.set_surface_override_material(i,source.get_surface_override_material(i))
		vp.add_child(visual)
		list.append([source,visual])
	elif source is Label3D:
		var tag:=Label3D.new()
		tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		tag.pixel_size=source.pixel_size
		tag.visibility_range_end=20
		vp.add_child(tag)
		list.append([source,tag])
	for child in source.get_children():
		if child is Node3D:collect(child,list)

func project(body:Node3D,eye:Vector3)->void:
	if not is_instance_valid(body):return
	var p:=body.global_position
	if not body.is_visible_in_tree() or p.distance_squared_to(eye)>10000:
		hide_copy(body)
		return
	if not copies.has(body):
		copies[body]=[]
		collect(body,copies[body])
	projected[body]=true
	var base:=body.global_transform
	var raised:=base
	raised.origin=point(p.x,p.z,p.y+0.12)
	if body==g.car or (body is AnimatableBody3D and body in g.population.motors):
		raised.basis=base.basis*Basis(Vector3.RIGHT,atan(grade(p,-base.basis.z)))
	var offset:=raised*base.affine_inverse()
	for pair in copies[body]:
		if not is_instance_valid(pair[0]) or not pair[0].is_visible_in_tree():
			if pair[1].visible:pair[1].hide()
			continue
		pair[1].transform=offset*pair[0].global_transform
		projection_updates+=1
		if pair[0] is Label3D and pair[1].text!=pair[0].text:pair[1].text=pair[0].text
		if not pair[1].visible:pair[1].show()

func hide_copy(body:Node3D)->void:
	if not projected.has(body):return
	projected.erase(body)
	for pair in copies.get(body,[]):
		if pair[1].visible:pair[1].hide()

func sync_view()->void:
	sync_count+=1
	sync_resolution()
	var p:Vector3=g.active_position()
	var hour:int=int(g.climate.hour)
	var dark:=hour<6 or hour>=21
	if last_hour!=hour:
		last_hour=hour
		for i in lights.size():
			var opened:bool=g.venues.is_open(i)
			lights[i].text=g.venues.NAMES[i]+("" if opened else " ×")
			lights[i].modulate=Color("82ffce") if opened else Color("ffaf88")
	if night!=dark:
		night=dark
		rendered_cell=Vector2i(999,999)
	detail_near(p)
	var sky:=Color("172742").lerp(Color("accdda"),g.climate.intensity)
	cam.environment.background_color=sky
	cam.environment.fog_light_color=sky
	cam.environment.ambient_light_color=Color("97b3cd").lerp(Color("f7f0dc"),g.climate.intensity)
	cam.environment.fog_density=0.0015+0.002*g.climate.wetness
	sun_live.light_energy=0.18+g.climate.intensity
	ground.material_override.roughness=0.93-0.42*g.climate.wetness
	cam.transform=g.cam.global_transform
	cam.fov=g.cam.fov
	cam.position.y+=point(p.x,p.z).y+0.12
	cam.position.y=maxf(cam.position.y,point(cam.position.x,cam.position.z).y+0.45)
	cam.rotation.x+=atan(grade(p,-cam.basis.z))
	headlamp.visible=g.beam.visible
	if headlamp.visible:
		headlamp.transform=g.beam.global_transform
		headlamp.position.y+=point(p.x,p.z).y
		headlamp.spot_range=g.beam.spot_range
	for body in copies.keys():
		var expired:bool=not is_instance_valid(body) or body.global_position.distance_squared_to(p)>22500
		if expired:
			for pair in copies[body]:pair[1].queue_free()
			copies.erase(body)
			projected.erase(body)
		elif body.global_position.distance_squared_to(p)>10000 or (body!=g.car and not sources.has(body)):
			hide_copy(body)
		elif unbatched:
			for pair in copies[body]:pair[1].hide()
	for body in sources:project(body,p)
	if not sources.has(g.car):project(g.car,p)
	visible_copies=projected.size()
	for i in dots.size():
		dots[i].visible=i<g.guide.size() and g.has_target()
		if dots[i].visible:
			var q:Vector3=g.guide[i]
			dots[i].position=point(q.x,q.z,0.22)

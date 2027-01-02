extends "res://relief.gd"
# Project the running simulation onto the DEM. Only visuals cross worlds.
# Never duplicate game scripts, collision bodies, clocks or save state.
const Axles=preload("res://terrain_axles.gd")
var axle_pose:=Vector2.ZERO
var copies:Dictionary={}
var sun_live:DirectionalLight3D
var lights:Array[Label3D]=[]
var last_hour:=-1
var headlamp:SpotLight3D
var sources:Array=[]
var dots:Array[Node3D]=[]
var projected:Dictionary={}
var visible_copies:=0
var last_visual_quality:=-1
var sync_count:=0
var projection_updates:=0
var unbatched:bool="--benchmark-unbatched" in OS.get_cmdline_user_args()

# Active avatar support is an actual CharacterBody3D in the DEM physics world.
# Campaign and traffic keep canonical x/z coordinates; the physical proxy
# reconciles each local displacement, so save files never embed DEM altitudes.
var support:CharacterBody3D
var support_shape:CollisionShape3D
var support_source:CharacterBody3D
var support_anchor:=Vector3.INF
var support_steps:=0
var support_wall_hits:=0
# Collision projections share the original Shape3D resources and keep no game state.
# Only nearby, visible, collision-enabled actors are represented in the DEM world.
const ACTOR_LAYER:=4
const ACTOR_RADIUS_SQ:=1600.0
var actor_colliders:Dictionary={}
func sync_actor_collisions(active:Node3D,eye:Vector3)->void:
	var wanted:Dictionary={}
	var candidates:=sources.duplicate()
	if not candidates.has(g.car):candidates.append(g.car)
	for source in candidates:
		if not is_instance_valid(source) or source==active or source is not PhysicsBody3D:continue
		if not source.is_visible_in_tree() or source.collision_layer==0:continue
		var p:Vector3=source.global_position
		if Vector2(p.x-eye.x,p.z-eye.z).length_squared()>ACTOR_RADIUS_SQ:continue
		if not actor_colliders.has(source):
			var proxy:=StaticBody3D.new()
			proxy.collision_layer=ACTOR_LAYER
			proxy.collision_mask=0
			var shapes:Array=[]
			for child in source.get_children():
				if child is not CollisionShape3D or child.shape==null:continue
				var shape:=CollisionShape3D.new()
				shape.shape=child.shape
				shape.transform=child.transform
				shape.disabled=child.disabled
				proxy.add_child(shape)
				shapes.append([child,shape])
			if shapes.is_empty():
				proxy.free()
				continue
			vp.add_child(proxy)
			actor_colliders[source]=[proxy,shapes]
		var record:Array=actor_colliders[source]
		var proxy:StaticBody3D=record[0]
		var pose:=Transform3D(source.global_basis,point(p.x,p.z,p.y))
		if proxy.transform!=pose:proxy.transform=pose
		for pair in record[1]:
			if not is_instance_valid(pair[0]):
				pair[1].disabled=true
				continue
			if pair[1].disabled!=pair[0].disabled:pair[1].disabled=pair[0].disabled
			if pair[1].transform!=pair[0].transform:pair[1].transform=pair[0].transform
		wanted[source]=true
	for source in actor_colliders.keys():
		if wanted.has(source):continue
		var proxy:StaticBody3D=actor_colliders[source][0]
		proxy.collision_layer=0
		proxy.queue_free()
		actor_colliders.erase(source)

func prepare_support()->void:
	physical_sectors.parent=vp
	if not physical_sectors.build(faces):
		push_error("DEM collision partition failed")
		return
	faces.clear()
	support=CharacterBody3D.new()
	support.name="TerrainSupport"
	support.collision_mask=1|ACTOR_LAYER
	support.floor_snap_length=0.8
	support.floor_max_angle=deg_to_rad(48)
	support.floor_stop_on_slope=true
	support.floor_constant_speed=true
	support_shape=CollisionShape3D.new()
	support.add_child(support_shape)
	vp.add_child(support)
	anchor_support(g.car if g.driving else g.character,g.active_position())
func anchor_support(body:CharacterBody3D,p:Vector3)->void:
	var collider:=CapsuleShape3D.new()
	collider.radius=0.65 if g.driving else 0.32
	collider.height=1.5 if g.driving else 1.78
	support_shape.shape=collider
	support_shape.position.y=collider.height*0.5
	support.position=point(p.x,p.z,maxf(0,p.y)+0.4)
	support.velocity=Vector3.ZERO
	support_source=body
	support_anchor=Vector3(p.x,0,p.z)
	physical_sectors.update(support.position,true)
func support_matches(body:Node3D)->bool:
	return is_instance_valid(support) and body==support_source and Vector2(body.global_position.x-support.position.x,body.global_position.z-support.position.z).length()<0.5
func step_support(body:CharacterBody3D,before:Vector3,dt:float)->void:
	if not is_instance_valid(support) or dt<=0 or not visible:return
	sync_actor_collisions(body,before)
	var previous:=Vector3(before.x,0,before.z)
	var desired:=Vector3(body.position.x,0,body.position.z)
	var delta:=desired-previous
	if support_source!=body or support_anchor.distance_squared_to(previous)>2.25 or delta.length()>3.5:
		anchor_support(body,body.position)
		return
	physical_sectors.update(support.position)
	support.rotation.y=body.rotation.y
	var vertical:=maxf(-30,support.velocity.y-17.0*dt)
	if support.is_on_floor():
		vertical=-1.2
		if not g.driving and before.y<0.08 and body.position.y>before.y and body.velocity.y>1.0:vertical=body.velocity.y
	support.velocity=delta/dt+Vector3.UP*vertical
	support.move_and_slide()
	support_steps+=1
	var expected:=point(support.position.x,support.position.z).y
	# Recover only on invalid or missed-floor states. Never create a fast
	# movement or change mission progress when a DEM tile is missing.
	if not support.position.is_finite() or support.position.y<expected-4:
		body.position.x=before.x
		body.position.z=before.z
		anchor_support(body,before)
		return
	body.position.x=support.position.x
	body.position.z=support.position.z
	support_anchor=Vector3(body.position.x,0,body.position.z)
	if support.is_on_wall() and delta.length()>0.05 and support_anchor.distance_to(previous)<delta.length()*0.3:
		support_wall_hits+=1
		if g.driving:g.car_speed*=0.5
func active_elevation(body:Node3D)->float:
	return support.position.y if support_matches(body) else point(body.global_position.x,body.global_position.z,body.global_position.y).y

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
	prepare_support()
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
	if support_matches(body):raised.origin.y=support.position.y+0.12
	if body==g.car:
		var wheelbase:=2.77
		var track:=1.52
		if g.vehicle_kind>=8:
			var model:Array=g.Fleet.MODELS[g.vehicle_kind-8]
			wheelbase=model[5]
			track=model[3]*0.83
		elif g.vehicle_kind in [6,7]:
			wheelbase=1.25
			track=0.7
		var pose:=Axles.sample(self,base,wheelbase,track)
		axle_pose=axle_pose.lerp(pose,0.22)
		raised.basis=base.basis*Basis(Vector3.RIGHT,axle_pose.x)*Basis(Vector3.BACK,axle_pose.y)
	elif body is AnimatableBody3D and body in g.population.motors:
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
	sync_landmark_clocks()
	var sky:=Color("172742").lerp(Color("accdda"),g.climate.intensity)
	cam.environment.background_color=sky
	cam.environment.tonemap_exposure=g.climate.env.tonemap_exposure
	cam.environment.ambient_light_energy=g.climate.env.ambient_light_energy+0.06
	if last_visual_quality!=g.quality:
		last_visual_quality=g.quality
		cam.environment.background_mode=Environment.BG_SKY if g.quality>=2 else Environment.BG_COLOR
		ground.material_override.set_shader_parameter("detail_strength",0.9 if g.quality>=2 else 0.6)
		ground.material_override.set_shader_parameter("texture_distance",120.0 if g.quality>=2 else 64.0)
		sun_live.shadow_enabled=g.quality>=2
	cam.environment.fog_light_color=sky
	cam.environment.ambient_light_color=Color("97b3cd").lerp(Color("f7f0dc"),g.climate.intensity)
	cam.environment.fog_density=0.0015+0.002*g.climate.wetness
	sun_live.light_energy=0.12+g.climate.sun.light_energy
	ground.material_override.set_shader_parameter("wetness",g.climate.wetness)
	ground.material_override.set_shader_parameter("dusk",1.0-g.climate.intensity)
	green.weather(g.climate.wetness)
	sun_live.rotation=g.climate.sun.rotation
	sun_live.light_color=g.climate.sun.light_color
	cam.transform=g.cam.global_transform
	cam.fov=g.cam.fov
	var active_body:Node3D=g.car if g.driving else g.character
	var altitude_offset:=active_elevation(active_body)-p.y
	cam.position.y+=altitude_offset+0.12
	cam.position.y=maxf(cam.position.y,point(cam.position.x,cam.position.z).y+0.45)
	cam.rotation.x+=atan(grade(p,-cam.basis.z))
	sync_street_lamps(cam.position,g.venues.inside>=0)
	headlamp.visible=g.beam.visible
	if headlamp.visible:
		headlamp.transform=g.beam.global_transform
		headlamp.position.y+=altitude_offset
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

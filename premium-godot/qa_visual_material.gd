extends SceneTree
var failed:=false
func check(ok:bool,what:String)->void:
	print("PASS: " if ok else "FAIL: ",what)
	failed=failed or not ok
func _initialize()->void:call_deferred("run")
func run()->void:
	var g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.sim.choose(1,true)
	g.menu.close()
	g.toggle_landscape()
	var live=g.landscape
	var original:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/city.json"))
	var baseline=preload("res://city.gd").new()
	baseline.data=original
	baseline.clear_lanes() # Existing road-clearance adjustment, unchanged by heights.
	var measured:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/building-heights.json"))
	check(g.city.measured_buildings==measured.count and measured.count==1117,"LiDAR height measurements applied to 1117 buildings")
	var preserved:=true
	var consistent:=true
	var changed:=0
	for i in original.buildings.size():
		var a:Dictionary=original.buildings[i]
		var b:Dictionary=g.city.data.buildings[i]
		if a.p!=b.p or a.id!=b.id or a.name!=b.name:preserved=false
		var expected=float(measured.heights.get(str(a.id),{}).get("height",a.h))
		if not is_equal_approx(float(b.h),expected):consistent=false
		if a.h!=b.h:changed+=1
		if a.name!="" and a.h!=b.h:preserved=false
	baseline.avenue.halos.free()
	baseline.avenue.free()
	baseline.free()
	check(preserved,"all existing adjusted footprints, IDs and named buildings preserved")
	check(consistent and changed>1000,"shared city geometry uses actual height estimates")
	check(g.city.height_signature==FileAccess.get_sha256("res://data/building-heights.json"),"height dataset identifies facade cache")
	var counts:={}
	for instance in live.ground_meshes:
		var mesh:Mesh=instance.mesh
		var colors:PackedColorArray=mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
		for col in colors:
			var id:=roundi(col.a*8.0)
			counts[id]=counts.get(id,0)+1
	for id in range(1,9):
		check(counts.get(id,0)>0,"tagged relief surface "+str(id))
	check(g.city.pitched_roofs>100 and live.pitched_roofs==g.city.pitched_roofs,"same bounded pitched roof selection in both renderers")
	check(live.pedestrian_strips>=g.city.data.paths.size(),"OSM footpaths and cosmetic urban pavements")
	check(counts.get(5,0)>30000 and counts.get(6,0)>10000,"all urban building shell surfaces retained")
	var roof_model=preload("res://roof_profile.gd")
	var sample={"roof":true,"name":"","style":"urban","p":[[0,0],[10,0],[10,6],[0,6]]}
	var roof_faces:Array=roof_model.plan(sample)
	var reverse:Dictionary=sample.duplicate(true)
	reverse.p.reverse()
	check(roof_faces.size()==6 and roof_model.plan(reverse).size()==6,"roof triangulates either outline winding")
	var area:=0.0
	for face in roof_faces:
		area+=absf((face[1]-face[0]).cross(face[2]-face[0]).y)*0.5
	check(absf(area-60.0)<0.01,"roof projected area covers original footprint exactly")
	sample.name="Protected"
	check(roof_model.plan(sample).is_empty(),"named architecture is untouched")
	print("LG404_ARCHITECTURE pitched=",live.pitched_roofs," paths=",live.pedestrian_strips)
	var landmark_ids:={}
	var same_resources:=true
	var aligned:=true
	for record in live.landmark_visuals:
		landmark_ids[record.id]=true
		var source:Node3D=record.source
		var visual:Node3D=record.visual
		if source is MeshInstance3D and (visual.mesh!=source.mesh or visual.material_override!=source.material_override):same_resources=false
		if visual is PhysicsBody3D or visual.get_script()!=null:same_resources=false
		var target:Vector3=source.global_position+Vector3.UP*float(record.delta)
		if visual.global_position.distance_to(target)>0.001:aligned=false
	check(live.landmark_groups==g.city.relief_landmarks.size() and live.landmark_groups>=9,"all registered landmark assemblies projected")
	check(["920965566","920965567","920965563","920965564"].all(func(id):return landmark_ids.has(id)),"four existing modernist roof models reused")
	check(same_resources and aligned,"same original resources and DEM offsets, no gameplay or physics duplicates")
	var root_offsets:=true
	for entry in g.city.relief_landmarks:
		if not entry.roof:continue
		var expected:float=-INF
		for p in entry.p:expected=maxf(expected,live.height(p[0],p[1])+float(entry.h))
		var actual:float=entry.node.global_position.y
		var found:=false
		for rec in live.landmark_visuals:
			if rec.id==entry.id and entry.node.is_ancestor_of(rec.source):
				found=true
				if absf(actual+float(rec.delta)-expected)>0.001:root_offsets=false
		if not found:root_offsets=false
	check(root_offsets,"landmark roof base matches DEM shell eave")
	g.city.clock_faces(17.25)
	live.sync_landmark_clocks()
	var clocks_ok:bool=live.landmark_clocks.size()>0
	for record in live.landmark_clocks:
		var expected:Transform3D=record.source.global_transform
		expected.origin.y+=float(record.delta)
		if not record.visual.global_transform.is_equal_approx(expected):clocks_ok=false
	check(clocks_ok,"church clock uses authoritative animated hands")
	print("LG404_LANDMARKS groups=",live.landmark_groups," visuals=",live.landmark_visuals.size()," clocks=",live.landmark_clocks.size())
	var street_ok:=true
	var plaques:=0
	var street_ids:={}
	for record in live.street_visuals:
		street_ids[record.id]=true
		var source:Node3D=record.source
		var visual:Node3D=record.visual
		var expected:Transform3D=source.global_transform
		expected.origin.y+=float(record.delta)
		if not visual.global_transform.is_equal_approx(expected):street_ok=false
		if source is MeshInstance3D and (source.mesh!=visual.mesh or source.material_override!=visual.material_override):street_ok=false
		if source is Label3D:
			plaques+=1
			if source.text!=visual.text:street_ok=false
		if visual is PhysicsBody3D or visual.get_script()!=null:street_ok=false
	check(street_ids.size()==32 and live.street_sources.size()==32 and plaques==3 and street_ok,"32 original lamps and three radio plaques projected without gameplay copies")
	var original_halos:MultiMesh=g.city.avenue.halos.multimesh
	var projected_halos:MultiMesh=live.street_halos.multimesh
	var halos_ok:bool=projected_halos.mesh==original_halos.mesh and projected_halos.instance_count==32 and live.street_halo_transforms.size()==32
	for i in live.street_halo_transforms.size():
		var old:Vector3=g.city.avenue.lanterns[i]
		var projected:Transform3D=live.street_halo_transforms[i]
		if projected.origin.distance_to(old+Vector3.UP*live.height(old.x,old.z))>0.001:halos_ok=false
	check(halos_ok,"single shared halo batch with terrain-aligned transforms")
	var at:=Vector3(0,0,0)
	g.climate.hour=15.0
	g.climate.advance(0)
	live.sync_street_lamps(at,false)
	check(not live.street_halos.visible and live.street_pool.all(func(lamp):return not lamp.visible),"daylight turns off projected lamps")
	g.climate.hour=23.0
	g.climate.advance(0)
	g.quality=2
	g.city.avenue.level=2
	live.sync_street_lamps(at,false)
	var lit:=0
	var lights_ok:=true
	for lamp in live.street_pool:
		if not lamp.visible:continue
		lit+=1
		var found:=false
		for record in live.street_sources:
			var source:OmniLight3D=record.source
			if lamp.global_position.distance_to(source.global_position+Vector3.UP*float(record.delta))<0.001:
				found=source.visible and is_equal_approx(source.light_energy,lamp.light_energy) and source.light_color==lamp.light_color
		if not found or lamp.shadow_enabled:lights_ok=false
	check(lit==4 and live.street_halos.visible and lights_ok,"night lighting uses four nearest original sources, without shadows")
	g.quality=0
	live.sync_street_lamps(at,false)
	check(live.street_pool.filter(func(lamp):return lamp.visible).size()==2 and not live.street_halos.visible,"low quality limits lights to two")
	live.sync_street_lamps(Vector3(500,0,500),false)
	check(live.street_pool.all(func(lamp):return not lamp.visible),"distant lamps do not consume visible light slots")
	live.sync_street_lamps(at,true)
	check(live.street_pool.all(func(lamp):return not lamp.visible) and not live.street_halos.visible,"indoor view suppresses street lighting")
	g.quality=2
	print("LG404_STREET_LAMPS sources=",live.street_sources.size()," visuals=",live.street_visuals.size()," plaques=",plaques)
	var station_ok:bool=is_instance_valid(live.station_source) and is_instance_valid(live.station_visual)
	var count_station:=0
	if station_ok:
		var source:MeshInstance3D=live.station_source
		var visual:MeshInstance3D=live.station_visual
		var original_station:Array=source.mesh.surface_get_arrays(0)
		var rendered_station:Array=visual.mesh.surface_get_arrays(0)
		var old_vertices:PackedVector3Array=original_station[Mesh.ARRAY_VERTEX]
		var new_vertices:PackedVector3Array=rendered_station[Mesh.ARRAY_VERTEX]
		count_station=old_vertices.size()
		station_ok=visual.material_override==source.material_override and old_vertices.size()==new_vertices.size() and original_station[Mesh.ARRAY_INDEX]==rendered_station[Mesh.ARRAY_INDEX] and original_station[Mesh.ARRAY_COLOR]==rendered_station[Mesh.ARRAY_COLOR]
		for i in mini(old_vertices.size(),new_vertices.size()):
			var corner:Vector3=source.global_transform*old_vertices[i]
			if new_vertices[i].distance_to(corner+Vector3.UP*live.height(corner.x,corner.z))>0.001:station_ok=false
	check(station_ok and count_station>1000,"original station canopy/platform mesh and seating draped per vertex")
	check(live.station_signs.size()==1 and live.station_signs[0].visual.text=="LA GARRIGA","original station sign retained")
	print("LG404_STATION vertices=",count_station)
	var mat:ShaderMaterial=live.ground.material_override
	check(mat.shader!=null and mat.get_shader_parameter("nature_atlas")!=null,"original nature atlas connected")
	var atlas:Texture2D=mat.get_shader_parameter("nature_atlas")
	check(atlas.get_width()>=1024 and atlas.get_height()>=1024,"nature atlas full resolution")
	var ortho:Texture2D=mat.get_shader_parameter("orthophoto")
	check(ortho!=null and ortho.get_width()==2048 and ortho.get_height()==1686 and mat.get_shader_parameter("real_terrain"),"ICGC orthophoto active in relief")
	check(g.city.surfaces.get_shader_parameter("orthophoto")==ortho,"same orthophoto reused in flat renderer")
	check(g.city.surfaces.get_shader_parameter("roof_atlas")==atlas,"original roof material reused in flat renderer")
	var ground_tag:=false
	for instance in g.city.ground_meshes:
		for color in instance.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]:
			if color.a<0.2:ground_tag=true
	check(ground_tag,"only designated flat ground receives aerial colour")
	var green=live.green
	check(green.plants.size()>25 and green.plants.size()<=green.LIMIT,"bounded green polygons vegetation")
	var safe:=true
	for p in green.plants:
		if not green.clear_place(Vector2(p.x,p.z)):safe=false
	check(safe,"all plants clear of roads and buildings")
	check(green.instances.size()>0 and green.instances.size()<green.plants.size(),"multi-mesh batching")
	var second=preload("res://relief_vegetation.gd").new()
	var temp:=Node3D.new()
	live.vp.add_child(temp)
	second.generate(g.city.data,live,temp,g.quality)
	check(second.plants==green.plants,"deterministic foliage layout")
	temp.queue_free()
	g.climate.wetness=1.0
	g.climate.hour=23
	g.climate.advance(0)
	live.sync_view()
	check(is_equal_approx(float(mat.get_shader_parameter("wetness")),1.0),"rain material parameters")
	check(is_equal_approx(float(green.leaf_material.get_shader_parameter("breeze")),1.1),"wind reacts to weather")
	check(live.sun_live.light_color==g.climate.sun.light_color,"shared celestial lighting")
	g.quality=2
	live.sync_view()
	check(live.cam.environment.background_mode==Environment.BG_SKY and float(mat.get_shader_parameter("texture_distance"))>=100,"high quality sky and detail")
	print("LG404_VISUAL_PLANTS ",green.plants.size()," batches ",green.instances.size()," tags ",counts)
	await g.drain_audio()
	g.queue_free()
	await process_frame
	print("LG404_VISUAL_MATERIAL ",not failed)
	quit(1 if failed else 0)

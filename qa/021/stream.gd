extends SceneTree
# Same source benchmark works against 0.14, 0.20 and 0.21.
func _initialize():
	call_deferred("run")

func run():
	var city=load("res://city.gd").new()
	root.add_child(city)
	var progressive:bool=city.has_method("advance_detail")
	var start:=Time.get_ticks_usec()
	if progressive:city.build(0,true)
	else:city.build(0)
	var boot:=Time.get_ticks_usec()-start
	var settle_start:=Time.get_ticks_usec()
	if progressive:
		while not city.pending_detail.is_empty():
			city.advance_detail()
			await process_frame
	var settle:=Time.get_ticks_usec()-settle_start
	var samples:=PackedInt64Array()
	for i in 150:
		var z:=float(240-4*absi(i-75))
		var pos:=Vector3(z*0.058,0,z)
		start=Time.get_ticks_usec()
		if progressive:
			city.refresh_movement(pos,0)
			city.advance_detail()
		else:city.refresh_detail(pos,0)
		samples.append(Time.get_ticks_usec()-start)
		await process_frame
	samples.sort()
	print("LG404_STREAM boot_us=%d p95_us=%d worst_us=%d cached=%s cells=%d settle_us=%d"%[boot,samples[142],samples[-1],city.cached,city.chunks.size(),settle])
	if progressive:
		assert(city.heritage_points.size()==4)
		for id in city.HERITAGE:
			assert(city.heritage_points.has(id))
			var model:Node3D=city.get_node("heritage_"+id)
			assert(model.get_child_count()==1 and model.get_child(0) is MeshInstance3D)
			var footprint=city.data.buildings.filter(func(b):return str(b.id)==id)
			assert(footprint.size()==1)
			var centre:=Vector3.ZERO
			for p in footprint[0].p:centre+=city.point(p)
			centre/=float(footprint[0].p.size())
			assert(centre.distance_to(city.heritage_points[id])<0.01)
			assert(city.data.places.any(func(site):return site.name==city.HERITAGE[id].name))
		assert(city.has_node("heritage_sant_esteve"))
		assert(city.data.places.any(func(site):return site.name=="Plaça de l'Església"))
		var plaza:=PackedVector2Array()
		for q in city.CHURCH_PLAZA:plaza.append(Vector2(q[0],q[1]))
		assert(not Geometry2D.triangulate_polygon(plaza).is_empty())
		var platform:=city.get_node("heritage_station") as Node3D
		assert(platform.get_child_count()==2 and platform.get_child(0) is MeshInstance3D and platform.get_child(1) is Label3D)
		var furniture:=city.get_node("heritage_silenci") as Node3D
		assert(furniture.get_child_count()==1 and furniture.get_child(0) is MeshInstance3D)
		var park_polygon:=PackedVector2Array()
		for area in city.data.areas:
			if area.kind!="park":continue
			var outline:=PackedVector2Array()
			for coord in area.p:outline.append(Vector2(coord[0],coord[1]))
			if Geometry2D.is_point_in_polygon(Vector2(-24,-72),outline):park_polygon=outline
		assert(Geometry2D.is_point_in_polygon(Vector2(-33,-72),park_polygon))
		assert(Geometry2D.is_point_in_polygon(Vector2(-15,-72),park_polygon))
		print("LG404_021_STATION_PARK_OK")
		print("LG404_HERITAGE_4_OK")
		var pos:=Vector3(0,0,0)
		city.refresh_detail(pos,1,1)
		while not city.pending_detail.is_empty():
			var before:int=city.pending_detail.size()
			city.advance_detail()
			assert(city.pending_detail.size()==before-1)
		for cell in city.chunks:
			if pos.distance_to(cell.centre)<166:
				assert(cell.node!=null and not cell.lite and cell.node.mesh.get_surface_count()>0)
		var prefs=load("res://preferences.gd").new()
		for action in prefs.ACTIONS:
			if not InputMap.has_action(action):InputMap.add_action(action)
		prefs.restore({"render_profile":7})
		assert(prefs.render_profile==7)
		prefs.restore({"render_profile":8})
		assert(prefs.render_profile==8)
		prefs.restore({"render_profile":99})
		assert(prefs.render_profile==-1)
		print("LG404_021 STREAM_AND_PROFILES OK")
	quit()

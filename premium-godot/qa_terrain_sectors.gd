extends SceneTree
var fail:=false
func check(ok:bool,label:String)->void:
	print("PASS: " if ok else "FAIL: ",label)
	fail=fail or not ok
func _initialize()->void:call_deferred("run")
func run()->void:
	var g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	var survey=preload("res://relief.gd").new()
	survey.g=g
	check(survey.available(),"DEM available")
	check(survey.uses_real_data(),"actual ICGC terrain selected, not legacy fallback")
	check(survey.real_dem.get("canonical_offset")==g.city.data.origin,"ICGC grid uses the same recentered OSM spawn")
	check(absf(survey.height(0,0)-251.1)<0.06,"georeferenced origin matches source sample")
	var seam_ok:=true
	for ix in range(-31,14):
		var x:float=(ix+0.5)*survey.CELLS
		for iz in [-23,30]:
			var z:float=iz*survey.CELLS
			if absf(survey.height(x,z-0.001)-survey.height(x,z+0.001))>0.005:seam_ok=false
	for iz in range(-23,31):
		var z:float=(iz+0.5)*survey.CELLS
		for ix in [-31,13]:
			var x:float=ix*survey.CELLS
			if absf(survey.height(x-0.001,z)-survey.height(x+0.001,z))>0.005:seam_ok=false
	check(seam_ok,"stitched detail region has no elevation discontinuities")
	var r:Dictionary=survey.real_dem
	var max_delta:=0.0
	for z in range(-22,30):
		for x in range(-30,13):
			var coarse:float=survey.sample_triangle(r.coarse,x+0.5+75,z+0.5+47)
			var detailed:float=survey.height((x+0.5)*survey.CELLS,(z+0.5)*survey.CELLS)
			max_delta=maxf(max_delta,absf(coarse-detailed))
	check(max_delta>0.5,"fine samples add real elevation detail")
	print("LG404_REAL_DEM detail delta ",max_delta," m")
	var tested_vertices:=0
	var max_error:=0.0
	var maximum_area_error:=0.0
	for segment in g.city.data.roads:
		var a:Vector3=survey.pair(segment[0])
		var b:Vector3=survey.pair(segment[1])
		var width:=maxf(3.0,float(segment[2]))
		var verts:PackedVector3Array=survey.draped_strip(a,b,width,0.1064)
		var area:=0.0
		# Compare the centroid, not just vertices: every face must lie on
		# one existing physical terrain plane (including the stitched seam).
		for i in range(0,verts.size(),3):
			var centre:Vector3=(verts[i]+verts[i+1]+verts[i+2])/3.0
			max_error=maxf(max_error,absf(centre.y-survey.height(centre.x,centre.z)-0.1064))
			tested_vertices+=3
			area+=absf((verts[i+1]-verts[i]).cross(verts[i+2]-verts[i]).y)*0.5
		var expected_area:=Vector2(a.x-b.x,a.z-b.z).length()*width
		if expected_area>0.5:maximum_area_error=maxf(maximum_area_error,absf(area-expected_area)/expected_area)
	check(maximum_area_error<0.005,"road projected area preserved with no missing or duplicated sections")
	check(tested_vertices>30000 and max_error<0.005,"road faces exactly drape onto terrain triangles")
	print("LG404_DRAPE vertices=",tested_vertices," centroid_error_m=",max_error," area_error_ratio=",maximum_area_error)
	var expected_marks:=0
	var expected_tracks:=0
	var markings_ok:=true
	var paint_error:=0.0
	for road in g.city.data.roads:
		var lines:Array=g.city.marking_lines(road)
		expected_marks+=lines.size()
		for line in lines:
			if absf(line[0].distance_to(line[1])-2.7)>0.001:markings_ok=false
			var verts:PackedVector3Array=survey.draped_strip(line[0],line[1],0.11,0.98*0.14)
			if verts.is_empty():markings_ok=false
			for i in range(0,verts.size(),3):
				var mid:Vector3=(verts[i]+verts[i+1]+verts[i+2])/3.0
				paint_error=maxf(paint_error,absf(mid.y-survey.height(mid.x,mid.z)-0.98*0.14))
	for rail in g.city.data.rails:
		var lines:Array=g.city.rail_lines(rail)
		expected_tracks+=lines.size()
		if lines.size()!=2 or absf(lines[0][0].distance_to(lines[1][0])-1.48)>0.001:markings_ok=false
	check(markings_ok and expected_marks>3000 and paint_error<0.005,"original road paint and rail plans with accurate terrain drape")
	var geom=survey.geometry(g.city.data)
	check(geom!=null and survey.faces.size()>80000,"source DEM and building collision geometry")
	check(survey.lane_marks==expected_marks and survey.rail_tracks==expected_tracks and survey.faces.size()/3==66611,"all shared markings present, unchanged physical triangle count")
	print("LG404_TRANSPORT_PAINT marks=",expected_marks," rails=",expected_tracks," error_m=",paint_error)
	var sectors=preload("res://terrain_collision_sectors.gd").new()
	var node:=Node3D.new()
	root.add_child(node)
	# the game has a flat base at y=0, but elevated terrain is above it.
	sectors.parent=node
	check(sectors.build(survey.faces),"partition exact source triangles")
	var original:int=survey.faces.size()/3
	check(sectors.triangles==original,"triangle parity: no remesh or lost faces")
	var coords:=[Vector2(70,-130),Vector2(-450,130),Vector2(920,-490),Vector2(-1200,810)]
	for q in coords:
		var p:Vector3=survey.point(q.x,q.y)
		sectors.update(p,true)
		await physics_frame
		await physics_frame
		var ray:=PhysicsRayQueryParameters3D.create(p+Vector3.UP*2,p-Vector3.UP*2)
		var hit:Dictionary=node.get_world_3d().direct_space_state.intersect_ray(ray)
		check(not hit.is_empty() and absf(hit.position.y-p.y)<0.08,"physical ray matches DEM %s"%q)
		check(sectors.active_faces()<original*0.45,"local collision budget %d/%d"%[sectors.active_faces(),original])
		check(sectors.bodies.size()==sectors.shape_cache.size(),"bounded cache")
	sectors.dispose()
	node.queue_free()
	survey.free()
	await g.drain_audio()
	g.queue_free()
	await process_frame
	print("LG404_TERRAIN_SECTORS ",not fail)
	quit(1 if fail else 0)

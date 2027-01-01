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
	var geom=survey.geometry(g.city.data)
	check(geom!=null and survey.faces.size()>80000,"source DEM and building collision geometry")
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

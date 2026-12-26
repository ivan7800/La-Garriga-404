extends SceneTree

# Streaming microbenchmark, deliberately independent of rendering and simulation.
func _initialize():
	call_deferred("run")

func run():
	var city=preload("res://city.gd").new()
	root.add_child(city)
	city.build(0)
	if not city.cached:
		printerr("Bake sectors first")
		quit(1)
		return
	for lap in 4:
		var times:=PackedInt64Array()
		var visible:=0
		for i in 150:
			var z:=float(240-4*absi(i-75))
			var p:=Vector3(z*0.058,0,z)
			var start:=Time.get_ticks_usec()
			city.refresh_detail(p,0)
			times.append(Time.get_ticks_usec()-start)
			for cell in city.chunks:
				if cell.node!=null:
					assert(cell.node.mesh.get_surface_count()>0)
					visible+=1
			await process_frame
		times.sort()
		print("lap=%d visible=%d median_us=%d p95_us=%d p99_us=%d worst_us=%d static=%d"%[lap,visible,times[74],times[142],times[148],times[-1],OS.get_static_memory_usage()])
	quit()

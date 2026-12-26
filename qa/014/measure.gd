extends SceneTree
func _initialize():
	call_deferred("exercise")
func exercise():
	Engine.set_meta("lg_profile", -OS.get_process_id())
	var game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_physics_process(false)
	var pop=game.population
	var dt=1.0/60
	for i in 120:pop.advance(dt)
	for lap in 3:
		var times=[]
		var yaw=[]
		for i in 1200:
			var start=Time.get_ticks_usec()
			pop.advance(dt)
			times.append(Time.get_ticks_usec()-start)
			if i%30==0:
				for a in pop.actors:
					if not a.motor or a.pace<2:continue
					var centre=a.curve.sample_baked(a.distance)
					var tangent=centre.direction_to(a.curve.sample_baked(fposmod(a.distance+1.6,a.length)))
					yaw.append(rad_to_deg(tangent.angle_to(-a.body.basis.z)))
		times.sort()
		yaw.sort()
		print("lap=",lap," median_us=",times[600]," p95_us=",times[1139]," heading_median_deg=",yaw[yaw.size()/2]," samples=",yaw.size())
	await game.drain_audio()
	quit()

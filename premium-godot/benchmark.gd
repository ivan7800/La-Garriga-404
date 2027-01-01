extends RefCounted
# Replay a scripted workload. Time is measured on the wall clock, independent of physics ticks.
const PHASES:=["passeig","traffic","rain","pursuit","night"]
func summarize(times:PackedFloat64Array)->Dictionary:
	times.sort()
	var n:=times.size()
	var total:=0.0
	for t in times:total+=t
	var result:={"frames":n,"avg_fps":1000.0*n/total,"min_fps":1000.0/times[-1],"median_ms":times[(n-1)/2],"p95_ms":times[ceili(0.95*n)-1],"p99_ms":times[ceili(0.99*n)-1],"mean_ms":total/n}
	for percentile in [0.01,0.001]:
		var count:=ceili(n*percentile)
		var tail:=0.0
		for i in count:tail+=times[n-1-i]
		result["low_1" if percentile==0.01 else "low_0_1"]=count*1000.0/tail
	return result
func run(g:Node3D,short:bool)->void:
	g.set_physics_process(false)
	g.marker.hide()
	g.character.hide()
	g.hud.show()
	g.driving=true
	g.car_speed=13
	g.patrol.stop()
	var track:Curve3D=g.population.actors[0].curve
	var length:=track.get_baked_length()
	var args:=OS.get_cmdline_user_args()
	var live:bool="--benchmark-live" in args
	var phases:=PHASES.duplicate()
	if live:phases[3]="turns"
	var results:=[]
	var span:=6 if short else 60
	g.campaign.mode=3
	var label:=Label.new()
	g.menu.add_child(label)
	label.position=Vector2(36,412)
	label.add_theme_font_size_override("font_size",24)
	label.add_theme_constant_override("outline_size",6)
	await g.get_tree().process_frame
	if live:
		g.use_landscape=true
		g.update_landscape()
		await g.get_tree().process_frame
		await RenderingServer.frame_post_draw
		var view:Image=g.landscape.vp.get_texture().get_image()
		var screen:Image=g.get_viewport().get_texture().get_image()
		var colours:Dictionary={}
		for x in range(0,view.get_width(),maxi(1,view.get_width()/16)):
			for y in range(0,view.get_height(),maxi(1,view.get_height()/10)):
				colours[view.get_pixel(x,y).to_html(false)]=true
		if colours.size()<6 or screen.is_empty():
			push_error("Live viewport did not render world")
			await g.drain_audio()
			g.get_tree().quit(4)
			return
		var capture:=OS.get_environment("LG_BENCH_CAPTURE")
		if capture!="":
			screen.save_png(capture)
			view.save_png(capture.get_basename()+"-viewport.png")
		print("LG404_LIVE_FRAME ",view.get_size()," colors=",colours.size())
	for i in phases.size():
		var times:=PackedFloat64Array()
		var start:=Time.get_ticks_usec()
		var last:=start
		var clock:=0.0
		var draws:=0
		var objects:=0
		var primitives:=0
		var nodes:=0
		g.climate.hour=[16.0,12.0,15.0,18.0,23.0][i]
		g.climate.elapsed=0
		g.climate.weather=1 if i==2 else 0
		g.climate.wetness=1 if i==2 else 0
		g.patrol.stop()
		while clock<span:
			var dist:=fmod(clock*13,length)
			var p:=track.sample_baked(dist)
			var ahead:=track.sample_baked(fmod(dist+3,length))
			g.car.position=p
			if p.distance_to(ahead)>0.01:g.car.look_at(ahead)
			if i==0:
				g.car.position=g.CAR_START
				g.cam.position=Vector3(1.9*sin(clock*0.25),2.6,72-clock*2.35)
				g.cam.look_at(g.cam.position+Vector3(-0.2,-1.15,-7))
			else:g.update_camera(0.1)
			if i==3 and not live and not g.patrol.level:g.patrol.start(p,3)
			label.text="404    /    %s    ·    %d s    ·    %d FPS"%[phases[i],ceili(span-clock),Engine.get_frames_per_second()]
			await g.get_tree().process_frame
			var now:=Time.get_ticks_usec()
			var ms:=maxf(0.001,(now-last)/1000.0)
			times.append(ms)
			last=now
			clock=(now-start)/1000000.0
			var dt:=minf(ms/1000.0,0.15)
			g.climate.advance(dt)
			g.city.avenue.view(g.cam,g.climate.wetness,false)
			g.city.surfaces.set_shader_parameter("wet",g.climate.wetness)
			g.city.surfaces.set_shader_parameter("dusk",1-g.climate.intensity)
			if not live or "--benchmark-unbatched" in args:g.city.refresh_detail(g.cam.position,g.quality)
			g.scenery.advance(dt)
			g.population.advance(dt)
			if i==3 and not live:g.patrol.advance(p,dt)
			if live:g.update_landscape()
			draws=maxi(draws,int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
			primitives=maxi(primitives,int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
			nodes=maxi(nodes,g.get_tree().get_node_count())
			objects=maxi(objects,int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)))
		var row:=summarize(times)
		row.merge({"stage":phases[i],"seconds":clock,"peak_static_bytes":OS.get_static_memory_peak_usage(),"max_draws":draws,"max_objects":objects,"max_primitives":primitives,"max_nodes":nodes,"video_bytes":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)})
		results.append(row)
		print("LG404_BENCH ",JSON.stringify(row))
	var report:={"live":live,"unbatched":"--benchmark-unbatched" in args,"live_resolution":str(g.landscape.vp.size) if live else "","cpu":OS.get_processor_name(),"engine":Engine.get_version_info().string,"renderer":RenderingServer.get_current_rendering_method(),"scale_3d":g.get_viewport().scaling_3d_scale,"platform":OS.get_name(),"gpu":RenderingServer.get_video_adapter_name(),"resolution":str(g.get_viewport().size),"quality":g.quality,"short":short,"display":DisplayServer.get_name(),"stages":results}
	var prefix:="user://benchmark-404-"+str(int(Time.get_unix_time_from_system()))
	var file:=FileAccess.open(prefix+".json",FileAccess.WRITE)
	var csv:=FileAccess.open(prefix+".csv",FileAccess.WRITE)
	var ok:=file!=null and csv!=null
	if ok:
		file.store_string(JSON.stringify(report,"  "))
		file.close()
		var cols:=PackedStringArray(results[0].keys())
		csv.store_csv_line(cols)
		for row in results:
			var cells:=PackedStringArray()
			for col in cols:cells.append(str(row[col]))
			csv.store_csv_line(cells)
		csv.close()
		print("LG404_REPORT ",ProjectSettings.globalize_path(prefix))
	await g.drain_audio()
	g.get_tree().quit(0 if ok else 1)

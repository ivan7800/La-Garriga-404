extends SceneTree
func _initialize()->void:call_deferred("run")
func inspect(img:Image)->Vector2:
	var colors:Dictionary={}
	var mean:=0.0
	var n:=0
	for x in range(0,img.get_width(),maxi(1,img.get_width()/32)):
		for y in range(0,img.get_height(),maxi(1,img.get_height()/21)):
			var col:=img.get_pixel(x,y)
			colors[col.to_html(false)]=true
			mean+=col.get_luminance()
			n+=1
	return Vector2(colors.size(),mean/maxi(1,n))
func run()->void:
	var path:=OS.get_environment("LG_VISUAL_DIR")
	if path.is_empty():
		quit(2)
		return
	var g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	var deadline:=Time.get_ticks_msec()+90000
	while g.loading and Time.get_ticks_msec()<deadline:
		await process_frame
	if g.loading or not is_instance_valid(g.hud):
		push_error("Game did not finish loading for visual QA")
		quit(1)
		return
	g.set_physics_process(false)
	g.sim.choose(1,true)
	g.menu.close()
	g.quality=2
	g.hud.hide()
	g.climate.other_side=false
	g.character.position=Vector3(-100,0,-135)
	g.cam.position=Vector3(-95,8,-112)
	g.cam.look_at(Vector3(-118,0,-150))
	g.toggle_landscape()
	var live=g.landscape
	if not is_instance_valid(live):
		push_error("Live landscape did not initialize")
		quit(1)
		return
	var stats:Array[Vector2]=[]
	for i in 3:
		g.climate.hour=[15.0,17.5,23.0][i]
		g.climate.weather=[0,1,0][i]
		g.climate.wetness=[0.0,1.0,0.0][i]
		g.climate.advance(0.25)
		live.sync_view()
		await process_frame
		await RenderingServer.frame_post_draw
		await process_frame
		await RenderingServer.frame_post_draw
		var img:Image=live.vp.get_texture().get_image()
		if img.is_empty():
			push_error("Visual render returned no image")
			quit(1)
			return
		var stat:=inspect(img)
		stats.append(stat)
		img.save_png(path.path_join("visual-"+["day","rain","night"][i]+".png"))
		print("LG404_VISUAL_FRAME ",i," colors=",stat.x," luminance=",stat.y)
	var valid:=stats[0].x>=20 and stats[1].x>=20 and stats[2].x>=10 and stats[0].y>stats[2].y+0.03
	# Inspect actual DEM views of two distinct original heritage assemblies.
	g.climate.hour=15.0
	g.climate.weather=0
	g.climate.wetness=0
	g.climate.advance(0)
	for id in ["920965566","920965567"]:
		var centre:Vector3=g.city.heritage_points[id]
		g.character.position=centre+Vector3(17,0,20)
		live.sync_view()
		var target:Vector3=live.point(centre.x,centre.z,7.0)
		var eye:Vector3=live.point(centre.x+20.0,centre.z+22.0,11.0)
		live.cam.position=eye
		live.cam.look_at(target)
		await process_frame
		await RenderingServer.frame_post_draw
		await process_frame
		await RenderingServer.frame_post_draw
		var heritage_image:Image=live.vp.get_texture().get_image()
		if heritage_image.is_empty():
			valid=false
			continue
		var metric:=inspect(heritage_image)
		heritage_image.save_png(path.path_join("visual-heritage-"+id+".png"))
		valid=valid and metric.x>=20
		print("LG404_VISUAL_HERITAGE ",id," colors=",metric.x)
	for i in live.street_halo_transforms.size():
		valid=valid and live.street_halos.multimesh.get_instance_transform(i).is_equal_approx(live.street_halo_transforms[i])
	# Street-level proof: the same camera and geometry in day and night.
	g.character.position=Vector3(1,0,-12)
	g.cam.position=Vector3(1,2.1,-12)
	g.cam.look_at(Vector3(2,2.3,25))
	for hour in [15.0,23.0]:
		g.climate.hour=hour
		g.climate.advance(0)
		live.sync_view()
		await process_frame
		await RenderingServer.frame_post_draw
		await process_frame
		await RenderingServer.frame_post_draw
		var street:Image=live.vp.get_texture().get_image()
		if street.is_empty():
			valid=false
			continue
		var metric:=inspect(street)
		street.save_png(path.path_join("visual-passeig-"+("day" if hour==15.0 else "night")+".png"))
		valid=valid and metric.x>=10
		print("LG404_VISUAL_PASSEIG ",hour," colors=",metric.x)
	g.climate.hour=15.0
	g.climate.advance(0)
	g.character.position=Vector3(69,0,-148)
	live.sync_view()
	live.cam.position=live.point(69,-148,5.0)
	live.cam.look_at(live.point(79,-140,1.8))
	await process_frame
	await RenderingServer.frame_post_draw
	await process_frame
	await RenderingServer.frame_post_draw
	var station:Image=live.vp.get_texture().get_image()
	if station.is_empty():
		valid=false
	else:
		valid=valid and inspect(station).x>=20
		station.save_png(path.path_join("visual-station.png"))
	await g.drain_audio()
	g.queue_free()
	await process_frame
	print("LG404_VISUAL_RENDER ",valid)
	quit(0 if valid else 1)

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
	await g.drain_audio()
	g.queue_free()
	await process_frame
	print("LG404_VISUAL_RENDER ",valid)
	quit(0 if valid else 1)

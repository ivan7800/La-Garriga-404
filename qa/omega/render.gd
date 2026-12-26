extends SceneTree
# Measure actual draws, independently of the fixed-rate physics loop of exercise().
func _initialize():
	var args:=OS.get_cmdline_user_args()
	if DisplayServer.get_name()=="headless" or not ("--pilot-test" in args and "--stress" in args):
		push_error("Use a display and -- --pilot-test --stress")
		quit(2)
		return
	call_deferred("run")

func run():
	var pilot=load("res://overdrive/pilot.tscn").instantiate()
	root.add_child(pilot)
	var start:=Time.get_ticks_usec()
	var samples:=PackedFloat64Array()
	var last:=start
	var next_report:=60
	var draws:=0
	var primitives:=0
	while true:
		await RenderingServer.frame_post_draw
		var now:=Time.get_ticks_usec()
		var elapsed:=(now-start)/1000000.0-30.0
		if elapsed>=0:
			samples.append((now-last)/1000.0)
			draws=maxi(draws,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
			primitives=maxi(primitives,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
			if elapsed>=next_report:
				print("RENDER seconds=",elapsed," frames=",samples.size())
				next_report+=60
			if elapsed>=600:break
		last=now
	var stats:=preload("res://benchmark.gd").new().summarize(samples)
	stats.merge({"gpu":RenderingServer.get_video_adapter_name(),"renderer":RenderingServer.get_current_rendering_method(),"output":str(root.size),"scale":root.scaling_3d_scale,"max_draws":draws,"max_primitives":primitives,"peak_static_bytes":OS.get_static_memory_peak_usage()})
	var stutters:=0
	for ms in samples:
		if ms>100:stutters+=1
	stats.over_100ms=stutters
	print("LG404_RENDER_600 ",JSON.stringify(stats))
	await pilot.drain_audio()
	quit()

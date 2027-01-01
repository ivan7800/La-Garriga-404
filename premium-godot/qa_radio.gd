extends SceneTree
var failed:=false
func check(ok:bool,what:String)->void:
	print("PASS: " if ok else "FAIL: ",what)
	failed=failed or not ok
func _initialize()->void:call_deferred("run")
func run()->void:
	var radio=preload("res://radio_engine.gd").new()
	root.add_child(radio)
	await process_frame
	check(radio.STATIONS.size()==12,"12 stable FM indices")
	for i in 11:
		radio.tune(i,true)
		radio.tick(0.7,true,-11)
		var clip:AudioStream=radio.primary.stream
		check(clip is AudioStreamOggVorbis and clip.get_length()>70.0,"station %d stream"%i)
		check(radio.playlist.size()==2 and radio.title() in [radio.STATIONS[i][3],radio.SECOND_TITLES[i]],"two original pieces with valid title %d"%i)
		var first:String=radio.title()
		radio.next_track()
		check(radio.title()!=first and radio.primary.stream.get_length()>70.0,"second distinct track %d"%i)
		radio.tick(0.7,true,-11)
	radio.tune(11,true)
	radio.tick(0.7,true,-11)
	check(radio.playlist.size()==4 and radio.primary.stream!=null,"local station has two bilingual bulletins and two music tracks")
	var seen:Dictionary={radio.active_track.path:true}
	for k in 3:
		radio.next_track()
		seen[radio.active_track.path]=true
		radio.tick(0.7,true,-11)
	check(seen.size()==4,"complete local station cycle without repeats")
	var last:String=radio.active_track.path
	radio.next_track()
	check(radio.active_track.path!=last,"new cycle does not repeat last track")
	var personal:=ProjectSettings.globalize_path(radio.paths(0))
	check(radio.create_folders(),"personal directories")
	check(DirAccess.copy_absolute(ProjectSettings.globalize_path("res://radio/retro.ogg"),personal.path_join("my-original-test.ogg"))==OK,"personal file")
	radio.tune(0,true)
	radio.rescan()
	check(radio.playlist.size()==3,"two built-in plus personal")
	var before:String=str(radio.active_track.path)
	radio.next_track()
	check(radio.active_track.path!=before,"avoid immediate repeat")
	check(radio.retiring,"crossfade uses two players")
	radio.tick(1.0,true,-11)
	check(not radio.retiring and radio.secondary.stream==null,"release old stream after fade")
	radio.tick(1.0,false,-80)
	check(radio.primary.volume_db<=-79 and radio.primary.stream_paused,"mute pauses silent stream")
	radio.tick(1.0,true,-11)
	check(not radio.primary.stream_paused and absf(radio.primary.volume_db+11)<0.1,"resume and gain")
	radio.stop_all()
	await create_timer(0.5).timeout
	await process_frame
	radio.queue_free()
	await process_frame
	print("LG404_RADIO_QA ",not failed)
	quit(1 if failed else 0)

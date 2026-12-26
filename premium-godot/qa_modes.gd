extends SceneTree

func _initialize():
	if not OS.get_environment("XDG_DATA_HOME").is_absolute_path() or not DirAccess.get_files_at("user://").is_empty():
		push_error("Use an empty temporary XDG_DATA_HOME")
		quit(2)
		return
	call_deferred("run")

func run():
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var game=current_scene
	game.prefs.adaptive=true
	game.prefs.render_profile=2
	game.quality=0
	game.campaign.ca=true
	game.campaign.mode=2
	game.campaign.errands=16
	game.character.position=game.campaign.location()
	if not game.prompt().contains("assistència") or not game.campaign.save():
		quit(1)
		return
	var path=game.campaign.prefix+str(game.campaign.last_slot)+".cfg"
	var before:=FileAccess.get_sha256(path)
	await game.menu.launch_pilot()
	await scene_changed
	var pilot=current_scene
	if not pilot.ui.ca or pilot.started or pilot.chase:
		quit(1)
		return
	pilot.command("Tab")
	pilot.command("V")
	pilot.command("L")
	if not pilot.chase or not pilot.comfort or not pilot.wet:
		quit(1)
		return
	# Fixture at the last gate to test record isolation, not a counted lap.
	pilot.passed=5
	pilot.elapsed=32
	pilot.car.position=pilot.Course.point(-25.95)
	pilot.drive.speed=8
	pilot.advance(1.0/60,[1,0,false,false])
	if not FileAccess.file_exists(pilot.record_path) or not pilot.best.has("chase-wet") or pilot.best.size()!=1:
		quit(1)
		return
	pilot.command("Esc")
	await scene_changed
	game=current_scene
	var ok:bool=game.campaign.errands==16 and game.campaign.serial==1 and game.campaign.ca and game.prefs.adaptive and game.render_profile()==2 and before==FileAccess.get_sha256(path)
	await game.drain_audio()
	print("LG404_MODES ",ok)
	quit(0 if ok else 1)

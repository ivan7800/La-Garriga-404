extends SceneTree
var game
var failures:=0
func _initialize():
	if not OS.get_environment("XDG_DATA_HOME").is_absolute_path() or DirAccess.get_files_at("user://").size()>0:
		quit(2)
		return
	call_deferred("test")
func check(result:bool,label:String):
	print("PASS " if result else "FAIL ",label)
	if not result:failures+=1
func press(id:int):
	for state in [true,false]:
		var button:=InputEventJoypadButton.new()
		button.button_index=id
		button.device=0
		button.pressed=state
		Input.parse_input_event(button)
		for j in 5:await process_frame
func test():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	for i in 6:await process_frame
	check(game.menu.page=="home","home")
	var first=root.gui_get_focus_owner()
	await press(JOY_BUTTON_DPAD_DOWN)
	check(first!=null and root.gui_get_focus_owner()!=first and not game.ambience.muted,"down moves focus without muting")
	await press(JOY_BUTTON_DPAD_UP)
	check(root.gui_get_focus_owner()==first,"up returns to first")
	await press(JOY_BUTTON_DPAD_LEFT)
	check(game.menu.page=="home","left does not close home")
	await press(JOY_BUTTON_A)
	check(not game.paused,"A start game")
	await press(JOY_BUTTON_X)
	check(game.camera_mode==1,"X camera")
	await press(JOY_BUTTON_DPAD_LEFT)
	check(game.menu.page=="phone","left phone")
	await press(JOY_BUTTON_START)
	check(not game.paused,"start close")
	var start:Vector3=game.active_position()
	var motion:=InputEventJoypadMotion.new()
	motion.axis=JOY_AXIS_LEFT_Y
	motion.axis_value=-1
	Input.parse_input_event(motion)
	for frame in 40:await process_frame
	motion=InputEventJoypadMotion.new()
	motion.axis=JOY_AXIS_LEFT_Y
	motion.axis_value=0
	Input.parse_input_event(motion)
	for frame in 4:await process_frame
	var stop:Vector3=game.active_position()
	check(start.distance_to(stop)>1.3,"left stick walk")
	for frame in 12:await process_frame
	check(stop.distance_to(game.active_position())<0.05,"stick neutral")
	await press(JOY_BUTTON_DPAD_DOWN)
	check(game.ambience.muted,"down mute")
	await press(JOY_BUTTON_DPAD_DOWN)
	check(not game.ambience.muted,"down unmute")
	await press(JOY_BUTTON_START)
	check(game.menu.page=="pause","start pause")
	for sound in [game.ambience.rain,game.ambience.siren,game.ambience.engine,game.ambience.music]:
		check(sound.volume_db<=-80 and sound.stream!=null and sound.stream.get_length()>0,"silent pause with nonempty audio stream")
	await press(JOY_BUTTON_START)
	check(not game.paused,"start resume")
	await game.drain_audio()
	print("failures ",failures)
	quit(0 if failures==0 else 1)

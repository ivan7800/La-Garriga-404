extends SceneTree
# Run only against an isolated copy from qa/reload-011.gd.
func _initialize():
	if not OS.get_environment("XDG_DATA_HOME").is_absolute_path() or OS.get_environment("LG404_ISOLATED")!="1":
		quit(2)
		return
	call_deferred("verify")

func verify():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var c=game.campaign
	var prefs=game.prefs
	var stage:=OS.get_cmdline_user_args()[0]
	var ok:bool=c.errands==40 and c.mode==2 and c.phase==1 and c.midway and game.character.position.is_equal_approx(c.Story.point(c.task()[8]))
	print(stage," job ",c.errands+1," phase ",c.phase," stop ",c.midway," at ",game.character.position," controls ",prefs.letters)
	if stage=="upgrade" and ok:
		ok=prefs.letters==prefs.DEFAULT
		game.menu.capture(4)
		var event:=InputEventKey.new()
		event.pressed=true
		event.keycode=KEY_W
		event.physical_keycode=KEY_W
		game.menu._input(event)
		ok=ok and game.menu.page=="bindings" and prefs.letters[4]=="W"
		game.menu.change_option("contrast")
		game.menu.change_option("2")
	elif stage=="reload":
		ok=ok and prefs.letters[4]=="W" and prefs.contrast and prefs.levels==[4,4,0]
		print("levels ",prefs.levels," contrast ",prefs.contrast)
		ok=ok and not c.interact() and c.errands==40 and c.location().distance_to(game.character.position)>4
	else:ok=false
	print(stage," pass ",ok)
	await game.drain_audio()
	quit(0 if ok else 1)

extends SceneTree
func _initialize():
	call_deferred("exercise")
func exercise():
	var node=load("res://main.tscn").instantiate()
	root.add_child(node)
	await process_frame
	node.campaign.prefix="user://soak06-temp-"
	node.menu.close()
	node.campaign.mode=1
	node.campaign.sync()
	await physics_frame
	await process_frame
	await process_frame
	var base=Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	for i in 12:
		node.menu.open("phone")
		await process_frame
		node.menu.open("settings")
		await process_frame
		node.menu.close()
		node.character.position=node.campaign.Story.point(i)
		for j in 3600:await physics_frame
		node.reset_position()
		print("cycle ",i," nodes ",Performance.get_monitor(Performance.OBJECT_NODE_COUNT)," peak ",OS.get_static_memory_peak_usage())
	node.character.position=node.START
	node.city.refresh_detail(node.START,1)
	await process_frame
	await process_frame
	var last=Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	print("LG06_STRESS node count ",base," to ",last)
	for i in 2:DirAccess.remove_absolute(ProjectSettings.globalize_path(node.campaign.prefix+str(i)+".cfg"))
	await node.drain_audio()
	quit(0 if last<=base+10 else 1)

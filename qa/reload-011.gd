extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	var c=g.campaign
	print("MAP ",g.city.data.buildings.size()," ",g.city.data.roads.size()," ",g.city.data.paths.size()," ",g.shops)
	for side in [false,true]:
		for i in (80 if side else 45):
			var t=c.Story.job(i,side)
			print("TASK ",JSON.stringify(["E" if side else "C",i+1,t[4],t[3],c.Story.SITES[t[1]],c.Story.SITES[t[8]] if t.size()>8 else "",c.Story.SITES[t[2]]]))
	for model in g.Fleet.MODELS:print("CAR ",JSON.stringify(model))
	for i in g.venues.SITES.size():print("SITE ",i," ",g.venues.NAMES[i])
	c.switch(2)
	c.errands=40
	g.character.position=c.location()
	print("accept ",c.interact())
	g.character.position=c.location()
	print("leg ",c.interact())
	print("PRE ",c.errands," ",c.phase," ",c.midway," ",g.character.position," save=",c.save())
	var old=g
	await g.drain_audio()
	root.remove_child(old)
	old.free()
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	c=g.campaign
	print("POST ",c.errands," ",c.phase," ",c.midway," ",g.character.position)
	c.mode=3
	g.menu.pinned=1
	g.route()
	print("guide active ",g.guide.size())
	g.menu.pinned=-1
	g.route()
	print("guide cleared ",g.guide.size())
	await g.drain_audio()
	quit()

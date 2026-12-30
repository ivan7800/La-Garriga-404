extends SceneTree
var failed:=false

func check(ok:bool,what:String):
	if not ok:failed=true
	print("PASS: " if ok else "FAIL: ",what)

func _initialize():
	if not OS.get_environment("XDG_DATA_HOME").is_absolute_path() or not DirAccess.get_files_at("user://").is_empty():
		quit(2)
		return
	call_deferred("run")

func run():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	var menu=g.menu
	var hud=g.hud
	var bounds:=Rect2(0,0,1280,720)
	for ca in [false,true]:
		g.campaign.ca=ca
		g.venues.inside=15
		for page in ["home","pause","phone","settings","access"]:
			menu.open(page)
			await process_frame
			var boxes:Array[Rect2]=[]
			for child in menu.layer.get_children():
				if not child is Button:continue
				var box:Rect2=child.get_rect()
				if not bounds.encloses(box):check(false,"offscreen "+child.text)
				if page in ["phone","settings","access"] and (box.end.x>468 or box.end.y>646):check(false,"card overlap "+child.text+str(box))
				for other in boxes:
					if box.intersects(other):check(false,"button overlap "+child.text)
				boxes.append(box)
			check(boxes.size()>=7 and menu.first.is_visible_in_tree(),page+str(ca))
		var right:=PackedVector3Array([Vector3.ZERO,Vector3(0,0,-20),Vector3(40,0,-20)])
		var left:=PackedVector3Array([Vector3.ZERO,Vector3(0,0,-20),Vector3(-40,0,-20)])
		check(hud.navigation(right,Vector3.ZERO,right[2]).begins_with("DRETA" if ca else "DERECHA"),"right")
		check(hud.navigation(left,Vector3.ZERO,left[2]).begins_with("ESQUERRA" if ca else "IZQUIERDA"),"left")
		check(hud.navigation(right,right[2],right[2])==("DESTÍ" if ca else "DESTINO"),"arrival")
		check(hud.navigation(PackedVector3Array(),Vector3.ZERO,left[2]).begins_with("GPS"),"no path")
	g.venues.inside=-1
	g.campaign.ca=false
	g.touch=true
	menu.close()
	var keys:={}
	for b in menu.pad.get_children():keys[b.action]=b
	check(keys.run.visible and not keys.fire.visible,"walking")
	g.campaign.rival.show()
	menu.refresh_pad()
	check(keys.fire.visible and keys.cover.visible and keys.strike.visible,"combat")
	g.driving=true
	hud.prepare_map()
	check(hud.streets.get_width()==928,"atlas")
	hud.focus_map(Vector3.ZERO)
	var center:Vector2=hud.map_origin+hud.map_size*0.5
	check(hud.map_point(Vector2.ZERO).distance_to(center)<0.1,"map follows car")
	var edge:Vector2=hud.map_edge(hud.map_point(Vector2(900,0)),center)
	check(absf(edge.x-center.x-110)<0.1 and absf(edge.y-center.y)<0.1,"east destination")
	var up:Vector2=hud.map_edge(hud.map_point(Vector2(0,-900)),center)
	check(absf(up.y-center.y+110)<0.1,"north destination")
	g.car_speed=18
	menu.refresh_pad()
	check(not keys.run.visible and not keys.interact.visible and not keys.fire.visible,"driving")
	check(keys.forward.get_meta("caption").text=="GAS" and keys.jump_brake.get_meta("caption").text=="FRENO","pedals")
	g.car_speed=0
	g.car.position=g.SHOP
	menu.refresh_pad()
	check(keys.repair.visible and keys.interact.visible,"parked")
	g.car.position=g.GARAGE
	g.stage=7
	menu.refresh_pad()
	check(keys.swap.visible,"garage")
	g.patrol.level=1
	menu.refresh_pad()
	check(not keys.swap.visible,"no swap on pursuit")
	await g.drain_audio()
	quit(1 if failed else 0)

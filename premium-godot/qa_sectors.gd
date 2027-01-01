extends SceneTree
# Structural regression: every original triangle must remain present, and
# sector AABBs must permit rejecting geometry away from a local camera.
var failed:=false
func check(ok:bool,name:String)->void:
	print("PASS: " if ok else "FAIL: ",name)
	failed=failed or not ok
func _initialize()->void:call_deferred("run")
func count(mesh:Mesh)->int:
	return mesh.surface_get_array_index_len(0)/3
func stats(meshes:Array,position:Vector3,range_m:float)->Vector2i:
	var total:=0
	var nearby:=0
	for instance in meshes:
		var n:=count(instance.mesh)
		total+=n
		if instance.get_aabb().intersects(AABB(position-Vector3(range_m,500,range_m),Vector3(range_m*2,1000,range_m*2))):nearby+=n
	return Vector2i(total,nearby)
func run()->void:
	var g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	var batched=stats(g.city.ground_meshes,Vector3.ZERO,230)
	check(batched.x==g.city.ground_sectors.triangles and batched.y<batched.x*0.65,"flat ground indexed and local")
	var old=preload("res://city.gd").new()
	root.add_child(old)
	old.partition_ground=false
	old.build(0)
	var legacy:=0
	for child in old.get_children():
		if child is MeshInstance3D and child.material_override==old.surfaces and child.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			legacy=count(child.mesh)
			break
	check(legacy==batched.x,"flat ground triangle parity")
	print("LG404_SECTORS flat ",batched," legacy ",legacy)
	old.queue_free()
	await process_frame
	g.sim.choose(1,true)
	g.menu.close()
	g.toggle_landscape()
	var live=g.landscape
	var elevated=stats(live.ground_meshes,Vector3(0,200,0),230)
	check(elevated.x==live.sectors.triangles and elevated.y<elevated.x*0.65,"relief indexed and local")
	# Build the original single render mesh in the same scene.
	var survey=preload("res://relief.gd").new()
	survey.g=g
	survey.live=true
	var same:Mesh=survey.geometry(g.city.data)
	check(count(same)==elevated.x,"relief triangle parity")
	survey.free()
	print("LG404_SECTORS relief ",elevated," legacy ",count(same))
	check(root.disable_3d and live.visible,"only live world rendered")
	var previous=live.vp.size
	root.scaling_3d_scale=0.5
	live.sync_view()
	check(live.vp.size==Vector2i(640,360) and previous!=live.vp.size,"live view responds to render scale")
	var pair=live.copies[g.blue][0]
	g.blue.hide()
	live.sync_view()
	check(not pair[1].visible,"hide inactive source")
	g.blue.show()
	live.sync_view()
	check(pair[1].visible,"restore source")
	g.menu.open("pause")
	g.update_landscape()
	check(not root.disable_3d and not live.visible and live.vp.render_target_update_mode==SubViewport.UPDATE_DISABLED,"pause restores standard renderer")
	g.menu.close()
	g.update_landscape()
	check(root.disable_3d and live.visible,"resume restores live renderer")
	g.toggle_landscape()
	check(not root.disable_3d and g.landscape==null,"disable restores standard renderer")
	await g.drain_audio()
	g.queue_free()
	await process_frame
	print("LG404_SECTOR_QA ",not failed)
	quit(1 if failed else 0)

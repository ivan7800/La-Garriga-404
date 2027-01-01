extends SceneTree
# Bake both levels from the same city and seed before packaging.
func _initialize():
	call_deferred("run")

func run():
	var dir:=ProjectSettings.globalize_path("res://sectors")
	DirAccess.make_dir_recursive_absolute(dir)
	var index:={"cells":{}}
	for lite in [false,true]:
		var city=preload("res://city.gd").new()
		city.baking=true
		city.light_mesh=lite
		root.add_child(city)
		city.build()
		for cell in city.chunks:
			if lite and not index.cells.has(cell.id):
				quit(1)
				return
			var path:String=dir+"/"+cell.id+("_lite.bin" if lite else ".bin")
			var file:=FileAccess.open_compressed(path,FileAccess.WRITE,FileAccess.COMPRESSION_ZSTD)
			if not file:
				quit(1)
				return
			file.store_var(cell.mesh.surface_get_arrays(0))
			file.close()
			index.cells[cell.id]=lite
			if lite and FileAccess.get_sha256(path)==FileAccess.get_sha256(dir+"/"+cell.id+".bin"):
				DirAccess.remove_absolute(path)
				index.cells[cell.id]=false
		if not lite:
			index.height_signature=city.height_signature
			index.shops=city.shop_frames
			index.ornaments=city.ornaments
			index.bays=city.bays
		elif index.cells.size()!=city.chunks.size() or index.shops!=city.shop_frames or index.height_signature!=city.height_signature:
			quit(1)
			return
		city.free()
		await process_frame
	var meta:=FileAccess.open(dir+"/index.bin",FileAccess.WRITE)
	meta.store_var(index)
	meta.close()
	print("LG404_BAKED ",index.cells.size())
	quit()

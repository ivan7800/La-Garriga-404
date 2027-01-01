extends SceneTree
# Terrarium z12. EU-DEM, Mapzen terrain on AWS. See README for attribution.
func _initialize()->void:
	var folder:=OS.get_environment("LG_TILES")
	var west:=Image.load_from_file(folder+"/2073.png")
	var east:=Image.load_from_file(folder+"/2074.png")
	if west==null or east==null or west.get_width()!=256 or east.get_width()!=256:
		quit(1)
		return
	var dem:=[]
	for y in range(32,152):
		var row:=[]
		for x in range(-80,64):
			var pixel:=(west if x<0 else east).get_pixel(posmod(x,256),y)
			var metres:=pixel.r8*256+pixel.g8+pixel.b8/256.0-32768
			if metres<0 or metres>1800:
				quit(2)
				return
			row.append(roundi(metres*10))
		dem.append(row)
	var file:=FileAccess.open("res://data/terrain.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(dem))
	file.close()
	print("VALLÈS_DEM ",dem[55][87]," dm")
	quit()

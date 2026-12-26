extends SceneTree
func _initialize():
	var population = preload("res://street_life.gd").new()
	var checks=0
	for fixture in [[Vector3(0,0,-4),0.0],[Vector3(0,0,-7),3.36],[Vector3(-3,0,-4),7.2],[Vector3(0,0,4),7.2],[Vector3(0,0,-11),7.2]]:
		population.traffic_positions = PackedVector3Array([Vector3.ZERO,fixture[0]])
		var limit = population.following_speed(Vector3.ZERO,Vector3.FORWARD,7.2)
		if is_equal_approx(limit,fixture[1]):checks+=1
		print(fixture[0]," target=",limit)
	population.free()
	print("FOLLOWING ",checks,"/5")
	quit(0 if checks==5 else 1)

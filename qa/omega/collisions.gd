extends SceneTree
# Contact fixtures only. Uses the real gates, bollard, vehicle body and movement.
var pilot
var failed:=false

func _initialize():
	if not OS.get_environment("XDG_DATA_HOME").is_absolute_path() or not DirAccess.get_files_at("user://").is_empty():
		quit(2)
		return
	call_deferred("run")

func check(condition:bool, description:String):
	if not condition:failed=true
	print("PASS: " if condition else "FAIL: ",description)

func run():
	pilot=load("res://overdrive/pilot.tscn").instantiate()
	root.add_child(pilot)
	pilot.qa=true
	var post:Vector3=pilot.Course.point(181,2.95)
	var car:CharacterBody3D=pilot.car
	var shell:MeshInstance3D=car.get_node("Coachwork")
	var original:=shell.mesh
	# Start outside the post. Cross the small gap during the next physics step.
	for zone in ["front","back","right","left"]:
		pilot.reset(false)
		pilot.drive.yaw=0
		car.rotation=Vector3.ZERO
		car.position=post
		var longitudinal:bool=zone in ["front","back"]
		var side:=1.0 if zone in ["front","left"] else -1.0
		if longitudinal:
			car.position.z+=side*2.47
			pilot.drive.speed=35.0 if zone=="front" else -6.0
			pilot.drive.velocity=Vector3.FORWARD*pilot.drive.speed
		else:
			car.position.x+=side*1.22
			pilot.drive.velocity=Vector3.LEFT*side*8.0
		await physics_frame
		pilot.advance(1.0/60,[side if longitudinal else 0,0,false,zone=="front"])
		var wear:float=pilot.drive.damage[zone]
		check(car.get_slide_collision_count()>0 and wear>0 and wear<=1,zone+" physical collision")
		check(shell.mesh!=original and pilot.drive.score==0 and car.position.y==0,zone+" visual damage, no points or launch")
		if zone=="front":
			check(pilot.smoke.emitting and car.position.z-post.z>2.42,"full boost stopped at bollard, smoke enabled")
			for i in 12:
				await physics_frame
				pilot.advance(1.0/60,[1,0,false,false])
			check(pilot.drive.damage.front==wear,"resting against same post does not compound damage")
		pilot.reset(false)
		check(shell.mesh==original and not pilot.smoke.emitting and pilot.drive.damage[zone]==0,zone+" reset mesh, smoke and wear")
	# Contact with the active rival instead of a static post.
	pilot.drive.yaw=0
	car.rotation=Vector3.ZERO
	pilot.cars[1].rotation=Vector3.ZERO
	car.position=pilot.cars[1].position+Vector3.BACK*4.55
	pilot.drive.speed=24
	pilot.drive.velocity=Vector3.FORWARD*24
	await physics_frame
	pilot.advance(1.0/60,[1,0,false,false])
	check(pilot.drive.score==150 and pilot.disabled==2 and pilot.cars[1].get_meta("contact"),"attributed takedown through real body")
	pilot.command("Tab")
	check(pilot.chase and pilot.drive.score==0 and pilot.disabled==0 and not pilot.cars[1].get_meta("contact"),"change mode clears contact")
	await pilot.drain_audio()
	print("LG404_CONTACTS ",not failed)
	quit(1 if failed else 0)

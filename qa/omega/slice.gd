extends "res://journey.gd"
# Exercise the opening campaign through the first getaway, using ordinary
# actions in a new profile. No fixture positions, reward changes or shortcuts.
func run():
	Engine.physics_ticks_per_second=20
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.menu.close()
	prepare_paths()
	c=g.campaign
	c.switch(1)
	var visited:=false
	var pursuit:=false
	var rain:=false
	var night:=false
	var cabin:=false
	var moving:=false
	var walking:=false
	var camera_presses:=0
	var complete:=0
	var audio_ok:=false
	while c.chapter<10 and elapsed<900:
		await physics_frame
		step+=1
		elapsed+=0.05
		for k in keys:Input.action_release(k)
		Input.action_release("camera")
		if g.film.remaining>0:continue
		if not visited and not g.driving and g.venues.nearby()==0 and g.venues.is_open(0):
			g.venues.visit()
			await process_frame
			if g.venues.inside!=0:break
			g.interact()
			visited=g.venues.boost>0
			g.venues.visit()
			print("CAFE ",visited," t=",elapsed)
			continue
		if g.driving and not cabin and step%8==0 and camera_presses<6 and absf(g.car_speed)>2:
			print("CAMERA from=",g.camera_mode," t=",elapsed)
			Input.action_press("camera")
			camera_presses+=1
		moving=moving or (g.driving and absf(g.car_speed)>8)
		walking=walking or (not g.driving and g.character.velocity.length()>2)
		cabin=cabin or (g.driving and g.camera_mode==2 and g.cockpit.visible)
		audio_ok=audio_ok or (g.driving and g.ambience.engine.playing and g.ambience.engine.volume_db> -40)
		rain=rain or g.climate.wetness>0.6
		night=night or g.climate.hour>21
		pursuit=pursuit or g.patrol.level>0
		if c.health<50 and c.kits<=0 and c.money()>=90:c.buy(0)
		if c.health<50 and c.kits>0 and step%4==0:Input.action_press("heal")
		if c.choice:
			if g.menu.page=="choice":g.menu.first.pressed.emit()
		elif not g.paused:steer(0.05)
		if c.chapter>complete:
			complete=c.chapter
			print("COMPLETE ",complete," t ",snappedf(elapsed,0.1))
	var saved:bool=c.save()
	var checkpoint_state:=[c.chapter,c.truth,c.money(),c.mode,c.serial]
	var hud:bool=g.hud.visible
	await g.drain_audio()
	g.queue_free()
	await process_frame
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	c=g.campaign
	var restored:bool=saved and checkpoint_state==[c.chapter,c.truth,c.money(),c.mode,c.serial]
	print("SLICE ",[complete,elapsed,walking,moving,cabin,visited,pursuit,rain,night,hud,audio_ok,restored])
	var ok:bool=complete==10 and elapsed>=600 and elapsed<=900 and walking and moving and cabin and visited and pursuit and rain and night and hud and audio_ok and restored
	await g.drain_audio()
	print("LG404_SLICE ",ok)
	quit(0 if ok else 1)

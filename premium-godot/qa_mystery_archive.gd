extends SceneTree
var failed:=false
func check(ok:bool,what:String)->void:
	print("PASS: " if ok else "FAIL: ",what)
	failed=failed or not ok
func _initialize()->void:call_deferred("run")
func run()->void:
	var g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	var s=g.sim
	var c=g.campaign
	var z=s.mystery
	var m=g.menu
	s.choose(3,true)
	m.close()
	check(z.unlocked_clues()==0 and not z.ending_known(1),"fresh archive reveals no spoilers")
	z.archive_result(2)
	check(m.page!="case_result","locked outcomes not viewable")
	for i in 6:
		g.character.position=z.target()
		check(z.inspect(),"physical clue "+str(i))
		m.close()
	check(z.unlocked_clues()==6,"six recorded clues")
	z.archive_move(99)
	check(z.archive_index==5,"clue bounds")
	var slot:int=0 if c.last_slot==1 else 1
	var blocked:String=c.prefix+str(slot)+".cfg.tmp"
	DirAccess.make_dir_absolute(blocked)
	z.decide(1)
	check(s.d.mystery_endings==0 and s.active(3),"failed save does not unlock ending")
	DirAccess.remove_absolute(blocked)
	z.decide(1)
	check(z.ending_known(1) and not z.ending_known(2) and not s.active(3),"completed ending archived")
	s.choose(3,true)
	m.close()
	check(s.d["case"]==0 and z.unlocked_clues()==6 and z.ending_known(1),"replay preserves earned archive")
	var old:Dictionary=s.d.duplicate(true)
	old.erase("mystery_endings")
	old.ending=2
	s.restore(old)
	check(z.ending_known(2) and not z.ending_known(1),"legacy finished case migrates")
	for ca in [false,true]:
		c.ca=ca
		m.open("case_archive")
		check(m.row<=8 and m.first!=null,"archive bilingual "+str(ca))
		z.archive_result(2)
		check(m.page=="case_result","earned ending readable")
	await g.drain_audio()
	g.queue_free()
	await process_frame
	print("LG404_MYSTERY_ARCHIVE ",not failed)
	quit(1 if failed else 0)

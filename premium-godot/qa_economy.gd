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
	var v=g.venues
	s.choose(1,true)
	g.menu.close()
	c.cash=2000
	s.finance("rent")
	s.finance("loan")
	g.climate.hour=23
	s.pass_time(2)
	check(s.d.day==2 and s.d.debt==225 and s.d.loan==900 and s.valley.mood_day==2,"midnight settlements and household economy updated together")
	var stable:Array=s.valley.snapshot().duplicate(true)
	s.valley.simulate()
	check(stable==s.valley.snapshot(),"daily household budget never charged twice")
	var balance:int=c.cash
	s.finance("pay_some")
	check(s.d.debt==75 and c.cash==balance-150,"partial payment reduces balance and debt atomically")
	s.finance("prepay")
	check(s.d.loan==750 and c.cash==balance-300,"voluntary loan prepayment")
	for ca in [false,true]:
		c.ca=ca
		g.menu.open("bills")
		check(g.menu.row<=8 and g.menu.first!=null,"bilingual financial dashboard fits "+str(ca))
	c.cash=-g.credits+20
	s.finance("pay_some")
	check(c.money()==0 and s.d.debt==55,"partial payments respect available credits")
	c.cash=2000
	g.climate.hour=23
	g.character.position=v.SITES[11]
	v.visit()
	check(v.inside==11,"rented studio available")
	var before:Array=s.before()
	var energy:float=c.energy
	var health:int=c.health
	var slot:int=0 if c.last_slot==1 else 1
	var blocked:String=c.prefix+str(slot)+".cfg.tmp"
	DirAccess.make_dir_absolute(blocked)
	v.service(11)
	check(s.before()==before and c.energy==energy and c.health==health,"failed midnight rest restores budget, day, needs and resident economy")
	s.finance("prepay")
	check(s.before()==before,"failed loan amortization restores state")
	DirAccess.remove_absolute(blocked)
	v.service(11)
	check(s.d.day==3 and s.valley.mood_day==3 and g.climate.hour==5,"successful retry settles next day exactly once")
	var final:Array=s.before()
	c.restore()
	check(s.before()==final,"new financial state reloads in existing profile format")
	await g.drain_audio()
	g.queue_free()
	await process_frame
	print("LG404_ECONOMY ",not failed)
	quit(1 if failed else 0)

extends SceneTree
var failed:=false

func check(ok:bool,what:String):
	if not ok:failed=true
	print("PASS: " if ok else "FAIL: ",what)

func finger(ui,index:int,position:Vector2,pressed:bool):
	var event:=InputEventScreenTouch.new()
	event.index=index
	event.position=position
	event.pressed=pressed
	event.canceled=not pressed
	ui._input(event)

func _initialize():
	call_deferred("run")

func run():
	var ui=preload("res://overdrive/controls.gd").new()
	root.add_child(ui)
	ui.touch=true
	for role in ["gas","brake","nitro","reverse","steer_left","steer_right"]:
		var pad:=Label.new()
		pad.text=role
		pad.name=role
		ui.pads[role]=pad
		ui.add_child(pad)
	ui.configure_mobile_layout(Vector2(400,800))
	check(ui.layout_name=="portrait" and ui.mobile_rects.size()==6,"portrait layout")
	var size:Vector2=ui.mobile_size
	check(size.x>=64 and size.y>=64,"targets remain touch sized")
	var a:Rect2=ui.mobile_rects["gas"]
	var s:Rect2=ui.mobile_rects["steer_left"]
	finger(ui,4,a.get_center(),true)
	finger(ui,8,s.get_center(),true)
	var first:Array=ui.sample()
	check(first[0]==1 and first[1]==-1,"simultaneous accelerate and steer")
	finger(ui,4,a.get_center()+Vector2(45,0),true)
	check(ui.sample()[0]==1 and ui.sample()[1]==-1,"drag keeps original finger role")
	finger(ui,4,a.get_center(),false)
	check(ui.sample()[0]==0 and ui.sample()[1]==-1,"release one finger keeps other active")
	finger(ui,8,s.get_center(),false)
	check(ui.sample()[1]==0,"release steering clears input")
	ui.configure_mobile_layout(Vector2(1280,720))
	check(ui.layout_name=="landscape" and ui.mobile_rects["gas"].position.x>850 and ui.mobile_size.x>=96,"landscape layout and targets")
	ui.configure_mobile_layout(Vector2(320,568))
	check(ui.mobile_size.x>=64,"small portrait touch target")
	var roles=["gas","brake","nitro","reverse","steer_left","steer_right"]
	var separated:=true
	for i in range(roles.size()):
		for j in range(i+1,roles.size()):
			if ui.mobile_rects[roles[i]].intersects(ui.mobile_rects[roles[j]]):separated=false
	check(separated,"small portrait controls have separate hit areas")
	var footer_right:float=ui.footer.position.x
	for child in ui.footer.get_children():footer_right+=child.custom_minimum_size.x+3
	check(footer_right<=320,"compact settings fit the phone width")
	var b:Rect2=ui.mobile_rects["brake"]
	finger(ui,1,b.get_center(),true)
	check(ui.sample()[2],"independent brake")
	finger(ui,1,b.get_center(),false)
	ui.configure_mobile_layout(Vector2(820,390))
	check(ui.layout_name=="landscape" and ui.mobile_size.x>=86,"tablet landscape")
	check(ui.footer.position.y==174 and ui.footer.position.x>=0,"compact landscape settings stay on screen")
	var landscape_right:float=ui.footer.position.x
	for child in ui.footer.get_children():landscape_right+=child.custom_minimum_size.x+3
	check(landscape_right<=820,"landscape settings fit the phone width")
	ui.free()
	print("LG404_MOBILE ",not failed)
	quit(1 if failed else 0)

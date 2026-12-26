extends CanvasLayer

signal command(key: String)
var fingers:={}
var pads:={}
var ca:=false
var compact:=false
var banner:=Label.new()
var readout:=Label.new()
var hint:=Label.new()
var touch:=false
var layout_name:="landscape"
var mobile_rects:={}
var mobile_size:=Vector2.ZERO
var contact_roles:={}
var footer:=HBoxContainer.new()

func t(es:String,cat:String)->String:
	return cat if ca else es

func label(node:Label,pos:Vector2,size:Vector2,font:int,color:Color):
	add_child(node)
	node.position=pos
	node.size=size
	node.add_theme_font_size_override("font_size",font)
	node.add_theme_color_override("font_color",color)
	node.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	node.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var panel:=StyleBoxFlat.new()
	panel.bg_color=Color("071822ed")
	panel.border_width_bottom=3
	panel.border_color=color
	node.add_theme_stylebox_override("normal",panel)

func _ready():
	ca=Engine.get_meta("omega_ca",false)
	touch=DisplayServer.is_touchscreen_available() or "--touch" in OS.get_cmdline_user_args()
	label(banner,Vector2(28,26),Vector2(430,62),22,Color("ffc878"))
	label(readout,Vector2(656,26),Vector2(596,62),22,Color("80f0d7"))
	label(hint,Vector2(204,112),Vector2(872,54),20,Color.WHITE)
	add_child(footer)
	footer.position=Vector2(28,650)
	for key in ["R","Tab","L","V","M","Esc"]:
		var button:=Button.new()
		button.set_meta("command_key",key)
		button.text=key+"  "+{
			"L":t("Lluvia","Pluja"),"R":t("Reiniciar","Reinicia"),"Tab":t("Modo","Mode"),
			"V":t("Confort","Confort"),"M":t("Audio","Àudio"),"Esc":t("Inicio","Inici")}[key]
		button.custom_minimum_size=Vector2(154,48)
		button.focus_mode=Control.FOCUS_NONE
		button.pressed.connect(command.emit.bind(key))
		footer.add_child(button)
	if touch:
		var resize:=Button.new()
		resize.text="±"
		resize.set_meta("command_key","±")
		resize.custom_minimum_size=Vector2(76,48)
		resize.pressed.connect(func():compact=not compact;layout())
		footer.add_child(resize)
		# Web exports cannot rely on system fallback fonts for arrow glyphs.
		var captions:={"steer_left":"<","steer_right":">","nitro":"N₂O","brake":t("FRENO","FRE"),"reverse":t("ATRÁS","ENRERE"),"gas":t("GAS","GAS")}
		for key in captions:
			var pad:=Label.new()
			label(pad,Vector2.ZERO,Vector2.ZERO,32,Color("80f0d7"))
			pad.text=captions[key]
			pad.name=key
			pads[key]=pad
		layout()
		_update_mobile_layout(get_viewport().get_visible_rect().size)

func layout():
	_update_mobile_layout(get_viewport().get_visible_rect().size)

func configure_mobile_layout(size:Vector2):
	_update_mobile_layout(size)

func _update_mobile_layout(size:Vector2):
	if not touch:return
	fingers.clear()
	contact_roles.clear()
	var width:=maxf(320,size.x)
	var height:=maxf(320,size.y)
	layout_name="landscape" if width>=height else "portrait"
	var gap:=clampf(minf(width,height)*0.018,6,14)
	var nominal:=minf(width*0.19,height*0.17) if layout_name=="landscape" else minf(width*0.22,height*0.12)
	var button:=clampf(nominal,64 if layout_name=="portrait" else 86,148)
	mobile_size=Vector2(button,button)
	var safe:=maxf(14,gap)
	var top:=height-button-safe
	var left:=safe
	var right:=width-button-safe
	var map:={"gas":Rect2(right,top,button,button),"brake":Rect2(right-button-gap,top,button,button),"nitro":Rect2(right-2*(button+gap),top,button,button),
		"steer_left":Rect2(left,top,button,button),"steer_right":Rect2(left+button+gap,top,button,button),
		"reverse":Rect2(left+button+gap,top-button-gap,button*1.35,button*0.72)}
	if layout_name=="portrait":
		# Stack pedals vertically on narrow phones so all controls remain distinct.
		map.gas=Rect2(right,top,button,button)
		map.brake=Rect2(right,top-button-gap,button,button)
		map.nitro=Rect2(right-button-gap,top-button-gap,button,button)
		map.steer_left=Rect2(left,top,button,button)
		map.steer_right=Rect2(left+button+gap,top,button,button)
		map.reverse=Rect2(left,top-button-gap,button*1.35,button*0.72)
	mobile_rects=map
	var compact_footer:=layout_name=="portrait" or width<1000 or height<600
	if compact_footer:
		# Keep secondary settings reachable without covering the driving controls.
		footer.add_theme_constant_override("separation",3)
		var footer_button:=clampf((width-24)/7.0,42,70)
		footer.position=Vector2(maxf(6,(width-(footer_button*7+18))/2),174)
		for child in footer.get_children():
			if child is Button:
				child.custom_minimum_size=Vector2(footer_button,44)
				child.add_theme_font_size_override("font_size",11)
				var short:={"L":"L","R":"R","Tab":"Modo","V":"V","M":"Audio","Esc":"Salir","±":"±"}
				var key:String=child.get_meta("command_key","")
				child.text=short.get(key,key)
	else:
		footer.position=Vector2(28,650)
		footer.add_theme_constant_override("separation",12)
		for child in footer.get_children():
			if child is Button:
				child.custom_minimum_size=Vector2(154,48) if child.get_meta("command_key","")!="±" else Vector2(76,48)
				child.remove_theme_font_size_override("font_size")
	for key in pads:
		var rect:Rect2=mobile_rects[key]
		var pad:Label=pads[key]
		pad.position=rect.position
		pad.size=rect.size
		pad.add_theme_font_size_override("font_size",clampf(button*0.25,18,34) if pad.text.length()>2 else clampf(button*0.31,23,42))
		pad.mouse_filter=Control.MOUSE_FILTER_IGNORE

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		var key:String={KEY_R:"R",KEY_TAB:"Tab",KEY_L:"L",KEY_V:"V",KEY_M:"M",KEY_ESCAPE:"Esc"}.get(e.keycode,"")
		if key:command.emit(key)
	if e is InputEventJoypadButton and e.pressed:
		var key:String={JOY_BUTTON_BACK:"R",JOY_BUTTON_Y:"Tab",JOY_BUTTON_START:"Esc",JOY_BUTTON_X:"V",JOY_BUTTON_DPAD_UP:"L",JOY_BUTTON_DPAD_DOWN:"M"}.get(e.button_index,"")
		if key:command.emit(key)
	if touch and (e is InputEventScreenTouch or e is InputEventScreenDrag):
		if e is InputEventScreenTouch and (not e.pressed or e.canceled):
			fingers.erase(e.index)
			contact_roles.erase(e.index)
		elif e is InputEventScreenTouch or e is InputEventScreenDrag:
			if not contact_roles.has(e.index):
				var priority:=["gas","brake","nitro","reverse","steer_left","steer_right"]
				for role in priority:
					if mobile_rects.has(role) and (mobile_rects[role] as Rect2).has_point(e.position):
						contact_roles[e.index]=role
						break
			if contact_roles.has(e.index):fingers[e.index]=contact_roles[e.index]
			else:fingers.erase(e.index)

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		fingers.clear()
		contact_roles.clear()

func _process(_dt):
	if touch:
		var size:=get_viewport().get_visible_rect().size
		var detected:="landscape" if size.x>=size.y else "portrait"
		if detected!=layout_name:_update_mobile_layout(size)

func axis(value:float)->float:
	return signf(value)*maxf(0,(absf(value)-0.18)/0.82)

func sample()->Array:
	var held:=fingers.values()
	var gas:=float(Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP) or "gas" in held)
	gas-=float(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) or "reverse" in held)
	var turn:=float(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or "steer_right" in held)
	turn-=float(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or "steer_left" in held)
	var brake:=Input.is_key_pressed(KEY_SPACE) or "brake" in held
	var boost:=Input.is_key_pressed(KEY_SHIFT) or "nitro" in held
	for id in Input.get_connected_joypads():
		gas+=axis(Input.get_joy_axis(id,JOY_AXIS_TRIGGER_RIGHT)-Input.get_joy_axis(id,JOY_AXIS_TRIGGER_LEFT))
		turn+=axis(Input.get_joy_axis(id,JOY_AXIS_LEFT_X))
		brake=brake or Input.is_joy_button_pressed(id,JOY_BUTTON_A)
		boost=boost or Input.is_joy_button_pressed(id,JOY_BUTTON_B)
	return [clampf(gas,-1,1),clampf(turn,-1,1),brake,boost]

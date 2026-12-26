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
		resize.custom_minimum_size=Vector2(76,48)
		resize.pressed.connect(func():compact=not compact;layout())
		footer.add_child(resize)
		# Web exports cannot rely on system fallback fonts for arrow glyphs.
		var captions:={"←":"<","→":">","N₂O":"N₂O","▣":t("Freno","Fre"),"↓":t("Atrás","Enrere"),"↑":"Gas"}
		for key in captions:
			var pad:=Label.new()
			label(pad,Vector2.ZERO,Vector2.ZERO,32,Color("80f0d7"))
			pad.text=captions[key]
			pads[key]=pad
		layout()

func layout():
	fingers.clear()
	var w:=92 if compact else 136
	for i in pads.size():
		var pad:Label=pads[pads.keys()[i]]
		pad.add_theme_font_size_override("font_size",(22 if compact else 30) if pad.text.length()>2 else 36)
		pad.size=Vector2(w,w)
		pad.position=Vector2(30+i*(w+8) if i<3 else 1250-(6-i)*(w+8),620-w)

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		var key:String={KEY_R:"R",KEY_TAB:"Tab",KEY_L:"L",KEY_V:"V",KEY_M:"M",KEY_ESCAPE:"Esc"}.get(e.keycode,"")
		if key:command.emit(key)
	if e is InputEventJoypadButton and e.pressed:
		var key:String={JOY_BUTTON_BACK:"R",JOY_BUTTON_Y:"Tab",JOY_BUTTON_START:"Esc",JOY_BUTTON_X:"V",JOY_BUTTON_DPAD_UP:"L",JOY_BUTTON_DPAD_DOWN:"M"}.get(e.button_index,"")
		if key:command.emit(key)
	if touch and (e is InputEventScreenTouch or e is InputEventScreenDrag):
		fingers.erase(e.index)
		if e is InputEventScreenDrag or e.pressed:
			for k in pads:
				if pads[k].get_rect().has_point(e.position):fingers[e.index]=k

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:fingers.clear()

func axis(value:float)->float:
	return signf(value)*maxf(0,(absf(value)-0.18)/0.82)

func sample()->Array:
	var held:=fingers.values()
	var gas:=float(Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP) or "↑" in held)
	gas-=float(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) or "↓" in held)
	var turn:=float(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or "→" in held)
	turn-=float(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or "←" in held)
	var brake:=Input.is_key_pressed(KEY_SPACE) or "▣" in held
	var boost:=Input.is_key_pressed(KEY_SHIFT) or "N₂O" in held
	for id in Input.get_connected_joypads():
		gas+=axis(Input.get_joy_axis(id,JOY_AXIS_TRIGGER_RIGHT)-Input.get_joy_axis(id,JOY_AXIS_TRIGGER_LEFT))
		turn+=axis(Input.get_joy_axis(id,JOY_AXIS_LEFT_X))
		brake=brake or Input.is_joy_button_pressed(id,JOY_BUTTON_A)
		boost=boost or Input.is_joy_button_pressed(id,JOY_BUTTON_B)
	return [clampf(gas,-1,1),clampf(turn,-1,1),brake,boost]

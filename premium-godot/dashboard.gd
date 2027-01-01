extends Control
var g:Node3D
var c:Node3D
var layer:Control
var pad:Control
var page:=""
var row:=0
var first:Button
var message:=""
var pinned:=-1
var pending_mode:=-1
var directory:=0
var fingers:={}
var credits_label:Label
const GOLD:=Color("f8be68")
const TEAL:=Color("75e4c4")
func setup(game:Node3D)->void:
	g=game
	c=g.campaign
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	pad=Control.new()
	add_child(pad)
	pad.mouse_filter=Control.MOUSE_FILTER_IGNORE
	for d in [["left","<",20,537],["right",">",202,537],["forward","^",111,449],["back","v",111,625],["interact","E",1178,622],["jump_brake","A",1088,622],["run","Run",998,622],["strike","Q",1178,534],["fire","T",1088,534],["cover","Z",998,534],["visit","H",1178,446],["camera","C",1088,446],["repair","F",998,446],["swap","G",908,446],["phone","J",1178,358],["pause_game","II",1088,358],["heal","+",998,358]]:
		var b:=TouchScreenButton.new()
		pad.add_child(b)
		var tex:=GradientTexture2D.new()
		tex.width=82
		tex.height=80
		tex.gradient=Gradient.new()
		tex.gradient.colors=PackedColorArray([Color("153640dd"),Color("081c27aa")])
		b.texture_normal=tex
		var pressed:=tex.duplicate(true) as GradientTexture2D
		pressed.gradient.colors=PackedColorArray([Color("337969ef"),Color("164a49ef")])
		b.texture_pressed=pressed
		b.action=d[0]
		b.position=Vector2(d[2],d[3])
		var label:=Label.new()
		label.size=Vector2(82,80)
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		label.text=d[1]
		b.set_meta("caption",label)
		label.add_theme_font_size_override("font_size",26)
		label.mouse_filter=Control.MOUSE_FILTER_IGNORE
		b.add_child(label)
	pad.visible=g.touch

func refresh_pad()->void:
	if not pad.visible:return
	var fight:bool=c.rival.visible and not g.driving
	var nearby:int=g.venues.nearby()
	var special:bool=g.scenery.incident_help_available(g) or c.ready_at_site()
	var words:Dictionary={
		"forward":"GAS" if g.driving else "^","back":t("ATRÁS","ENRERE") if g.driving else "v",
		"left":"<","right":">","interact":t("SALIR","SORTIR") if g.driving else t("ACCIÓN","ACCIÓ"),
		"jump_brake":t("FRENO","FRE") if g.driving else t("SALTAR","SALT"),
		"run":t("CORRER","CÓRRER"),"strike":t("GOLPE","COP"),"fire":t("DISPARO","TRET"),
		"cover":t("CUBRIR","COBRIR"),"visit":"LOCAL" if g.venues.inside<0 else t("SALIR","SORTIR"),
		"camera":"VISTA","repair":"TALLER","swap":t("GARAJE","GARATGE"),
		"phone":"TEL","pause_game":"II","heal":"+"}
	for button in pad.get_children():
		var action:String=button.action
		var show_key:=true
		match action:
			"strike","fire","cover":show_key=fight
			"run":show_key=not g.driving
			"heal":show_key=c.kits>0 and c.health<100
			"repair":show_key=g.parked(g.SHOP) and not g.patrol.level
			"swap":show_key=g.parked(g.GARAGE) and g.stage>=7 and not g.cargo and not g.patrol.level
			"visit":show_key=g.venues.inside>=0 or (nearby>=0 and (not g.driving or nearby==2))
			"interact":show_key=not g.driving or absf(g.car_speed)<=1.3 or special
		button.visible=show_key or button.is_pressed()
		var caption:Label=button.get_meta("caption")
		var word:String=words[action]
		if action=="interact" and special:word=t("ACCIÓN","ACCIÓ")
		if action=="visit" and g.driving:word="GASOL."
		if caption.text!=word:
			caption.text=word
			caption.add_theme_font_size_override("font_size",26 if word.length()<=2 else (14 if word.length()>6 else 17))

var binding:=0
func capture(i:int)->void:
	binding=i
	open("capture")

func change_option(key:String)->void:
	var previous:Dictionary=g.prefs.snapshot()
	if key=="reset":
		g.prefs.letters=g.prefs.DEFAULT
		g.prefs.apply()
	elif key.is_valid_int():
		var idx:=int(key)
		if idx<0 or idx>=g.prefs.levels.size():return
		g.prefs.levels[idx]=(g.prefs.levels[idx]+1)%5
	else:g.prefs.set(key,not g.prefs.get(key))
	save_options("bindings" if key=="reset" else "access",previous)

func save_options(target:String,previous:Dictionary)->void:
	if not c.save():
		g.prefs.restore(previous)
		message=t("No se guardaron los cambios. Opciones restauradas.","No s'han desat els canvis. Opcions restaurades.")
	open(target)

func _input(event:InputEvent)->void:
	if page=="capture" and event is InputEventKey and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		g.input_guard=3
		if event.keycode==KEY_ESCAPE:open("bindings")
		else:
			var previous:Dictionary=g.prefs.snapshot()
			if g.prefs.bind_key(binding,event.physical_keycode):save_options("bindings",previous)
		return
	if page!="" or not g.touch:return
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x>290 and event.position.x<900:fingers[event.index]=true
		elif not event.pressed:fingers.erase(event.index)
	if event is InputEventScreenDrag and fingers.has(event.index) and not g.driving:
		g.yaw-=event.relative.x*0.006
		g.pitch=clampf(g.pitch+g.prefs.vertical()*event.relative.y*0.003,0.1,0.75)
func t(es:String,ca:String)->String:return c.tr2(es,ca)
func text_at(s:String,x:int,y:int,w:int,h:int,sz:int,tint:=Color.WHITE)->Label:
	var label:=Label.new()
	layer.add_child(label)
	label.position=Vector2(x,y)
	label.size=Vector2(w,h)
	label.text=s
	label.modulate=tint
	label.add_theme_font_size_override("font_size",sz)
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return label
func btn(s:String,fn:Callable)->void:
	var b:=Button.new()
	layer.add_child(b)
	b.position=Vector2(70+((row/8)*365),174+(row%8)*57)
	b.size=Vector2(350,48)
	if page in ["phone","settings","access"]:
		b.position=Vector2(70,150+row*(45 if page=="phone" else 49))
		b.size=Vector2(365,45)
	if page=="radio":
		b.position=Vector2(70+(row/8)*365,174+(row%8)*57)
		if row>=16:b.size=Vector2(350,48)
	if page=="home" and row==8:
		b.position=Vector2(522,522)
		b.size=Vector2(400,55)
	b.text="  "+s
	b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size",18 if s.length()<=33 else 16)
	for state in ["normal","hover","focus","pressed"]:
		var style:=StyleBoxFlat.new()
		style.bg_color=Color("112935ed") if state=="normal" else Color("275b57")
		style.set_corner_radius_all(7)
		style.content_margin_left=14
		style.content_margin_right=6
		style.border_width_left=4
		style.border_color=TEAL if state=="normal" and row!=0 else GOLD
		b.add_theme_stylebox_override(state,style)
	b.pressed.connect(fn)
	if row==0:first=b
	row+=1
var tour_title:Label
var tour_buttons:Array[Button]=[]
func open_tour()->void:
	g.tour.begin(g,page)
	open("passeig")

func select_view(i:int)->void:
	var count:int=g.tour.HOURS.size()
	if i==count:g.tour.spot=(g.tour.spot+1)%4
	elif i==count+1:
		g.tour.finish(g,true)
		close()
		return
	elif i==count+2:
		open(g.tour.source)
		return
	g.tour.show(g,i if i<count else g.tour.index)
	tour_title.text="EL PASSEIG   /   "+str(g.tour.spot+1)+" · 04      "+g.climate.status()
	for j in count:tour_buttons[j].modulate=Color("f7c275") if j==g.tour.index else Color.WHITE

func tour_controls()->void:
	tour_buttons.clear()
	var strip:=ColorRect.new()
	layer.add_child(strip)
	strip.position=Vector2(0,605)
	strip.size=Vector2(1280,115)
	strip.color=Color("07171eeb")
	tour_title=text_at("",44,615,1180,33,19,TEAL)
	var labels:Array=(g.tour.CA if c.ca else g.tour.ES).duplicate()
	labels.append_array([t("Otra vista","Altra vista"),t("Usar clima","Aplica el clima"),t("Volver","Torna")])
	for i in labels.size():
		var b:=Button.new()
		layer.add_child(b)
		b.position=Vector2(24+155*i,654)
		b.size=Vector2(147,48)
		b.text=labels[i]
		b.add_theme_font_size_override("font_size",16)
		b.pressed.connect(select_view.bind(i))
		tour_buttons.append(b)
	first=tour_buttons[0]
	first.call_deferred("grab_focus")
	select_view(0)

func close()->void:
	g.tour.finish(g)
	if layer:layer.queue_free()
	layer=null
	page=""
	g.paused=false
	g.hud.show()
	pad.visible=g.touch
	refresh_pad()
	g.input_guard=2
	if not g.test_mode and not g.touch:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if OS.has_feature("web"):print("LG404_PLAY")
func choose_mode(i:int)->void:
	if g.patrol.level or g.stolen or g.cargo:
		message=t("Termina la huida o el encargo actual.","Acaba la fugida o l’encàrrec actual.")
		open("phone")
		return
	if i!=c.mode and c.phase!=0:
		pending_mode=i
		open("confirm_mode")
		return
	if i!=c.mode:c.switch(i)
	close()
func save_and_continue()->void:
	if c.save():
		close()
		g.note(t("Partida guardada","Partida desada"))
	else:
		message=t("No se pudo guardar. Conserva la partida abierta.","No s'ha pogut desar. Conserva la partida oberta.")
		open("pause" if page=="pause" else "home")

func slot(i:int)->void:
	if i<1 or i>3:return
	if i==g.profile:
		close()
		return
	if not c.save():
		message=t("No se pudo guardar. No se ha cambiado de perfil.","No s'ha pogut desar. No s'ha canviat de perfil.")
		open("slots")
		return
	Engine.set_meta("lg_profile",i)
	g.get_tree().call_deferred("reload_current_scene")
func launch_pilot()->void:
	if page!="home" or g.closing:return
	Engine.set_meta("omega_ca",c.ca)
	Engine.set_meta("omega_comfort",g.prefs.calm)
	Engine.set_meta("omega_muted",g.ambience.muted)
	await g.drain_audio()
	get_tree().change_scene_to_file("res://overdrive/pilot.tscn")

func toggle(key:String)->void:
	var previous:Dictionary=g.prefs.snapshot()
	var old:=[c.ca,g.show_fps,g.ambience.muted,g.touch,c.radio,g.quality]
	match key:
		"ca":c.ca=not c.ca
		"fps":
			g.show_fps=not g.show_fps
			g.hud.reset_metrics()
		"audio":g.ambience.muted=not g.ambience.muted
		"touch":g.touch=not g.touch
		"radio":c.radio=not c.radio
		"quality":
			g.prefs.render_profile=(g.render_profile()+1)%g.scaling.NAMES.size()
			g.quality=g.scaling.TIER[g.prefs.render_profile]
			if g.prefs.render_profile==8:g.prefs.adaptive=true
			g.apply_quality()
		"adaptive":
			g.prefs.render_profile=g.render_profile()
			g.prefs.adaptive=not g.prefs.adaptive
			g.apply_quality()
	if not c.save():
		g.prefs.restore(previous)
		c.ca=old[0]
		g.show_fps=old[1]
		g.ambience.muted=old[2]
		g.touch=old[3]
		c.radio=old[4]
		g.quality=old[5]
		if key in ["quality","adaptive"]:g.apply_quality()
		message=t("No se guardaron los cambios. Opciones restauradas.","No s'han desat els canvis. Opcions restaurades.")
	open("settings")
var radio_back:="services"
var radio_info:Label
func open_radio(back:String)->void:
	radio_back=back
	open("radio")
func radio_select(i:int)->void:
	if i<0 or i>=g.ambience.fm.STATIONS.size():return
	var old:=[c.station,c.radio]
	c.station=i
	c.radio=true
	if c.save():g.ambience.select_station(i)
	else:
		c.station=old[0]
		c.radio=old[1]
		message=t("No se guardó la emisora.","No s'ha desat l'emissora.")
	open("radio")
func radio_toggle()->void:
	c.radio=not c.radio
	if not c.save():
		c.radio=not c.radio
		message=t("No se guardó la opción de radio.","No s'ha desat l'opció de ràdio.")
	open("radio")
func radio_volume(delta:int)->void:
	var previous:int=g.prefs.levels[0]
	g.prefs.levels[0]=clampi(previous+delta,0,4)
	if not c.save():
		g.prefs.levels[0]=previous
		message=t("No se guardó el volumen.","No s'ha desat el volum.")
	open("radio")
func radio_skip()->void:
	if c.radio and not g.ambience.muted:g.ambience.fm.next_track()
func radio_library()->void:
	var fm=g.ambience.fm
	if fm.create_folders():
		fm.rescan()
		OS.shell_open(ProjectSettings.globalize_path("user://radio"))
		message=t("Carpeta abierta · OGG propios por género","Carpeta oberta · OGG propis per gènere")
	else:message=t("Biblioteca local no disponible","Biblioteca local no disponible")
	open("radio")
func radio_rescan()->void:
	g.ambience.fm.rescan()
	message=t("Biblioteca actualizada","Biblioteca actualitzada")
	open("radio")
func radio_status()->String:
	var fm=g.ambience.fm
	var status:String= t("Sin señal","Sense senyal") if fm.no_tracks else (fm.title() if not fm.title().is_empty() else t("Sintonizando…","Sintonitzant…"))
	if not c.radio:status=t("Radio apagada","Ràdio apagada")
	elif g.ambience.muted or g.prefs.levels[0]==0:status=t("Silencio","Silenci")
	var now:String="FM "+str(fm.STATIONS[c.station][0])+" MHz\n"+fm.name_for(c.station)+"\n\n"+status+"\n"+fm.credit()
	if c.station==11:
		now+="\n\n%02d:%02d · "%[int(g.climate.hour),int(fmod(g.climate.hour,1.0)*60)]+g.climate.status()
		if g.sim.active(1):now+="\n"+g.sim.Events.name_for(g.sim.d.day,c.ca)
	return now
func tune(i:int)->void:
	message=c.upgrade(i)
	open("services")
func transfer(amount:int)->void:
	message=t("Movimiento registrado","Moviment registrat") if c.exchange(amount) else t("Operación rechazada","Operació rebutjada")
	open("services")
var collection:=0
func garage_page(index:int)->void:
	collection=posmod(index,5)
	open("collection")
func purchase(i:int)->void:
	if i>=5 and c.owned(i):
		message=g.request_vehicle(i)
		if message=="":close();return
	else:message=t("Compra guardada","Compra desada") if c.buy(i) else t("Revisa saldo e inventario","Revisa saldo i inventari")
	open("collection" if i>=8 else "store")
func open(id:String)->void:
	if page=="passeig" and id!="passeig":g.tour.finish(g)
	if layer:layer.queue_free()
	page=id
	if id in ["phone","modes","daily","jobs50","map","services","radio"] and OS.has_feature("web"):print("LG404_"+id.to_upper())
	g.paused=true
	g.hud.hide()
	pad.hide()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	layer=Control.new()
	add_child(layer)
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if id=="relief":
		var relief=preload("res://relief.gd").new()
		layer.add_child(relief)
		relief.setup(g)
		return
	if id=="passeig":
		tour_controls()
		return
	var background:=ColorRect.new()
	layer.add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.color=Color("07141cf5") if id!="home" else Color("06141b65")
	if id=="home":
		var wash:=TextureRect.new()
		var fade:=GradientTexture2D.new()
		fade.gradient=Gradient.new()
		fade.gradient.colors=PackedColorArray([Color("031018fc"),Color("04131bbd"),Color("04131b24")])
		fade.gradient.offsets=PackedFloat32Array([0.0,0.44,1.0])
		wash.texture=fade
		wash.size=Vector2(1280,720)
		wash.mouse_filter=Control.MOUSE_FILTER_IGNORE
		layer.add_child(wash)
	if id in ["home","pause","phone","settings","access"]:
		var panel:=Panel.new()
		panel.position=Vector2(468,150)
		panel.size=Vector2(750,464)
		panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var card:=StyleBoxFlat.new()
		card.bg_color=Color("0a1d27dd")
		card.border_width_top=2
		card.border_color=GOLD
		card.set_corner_radius_all(12)
		panel.add_theme_stylebox_override("panel",card)
		layer.add_child(panel)
	var headings:={"pause":t("Pausa","Pausa"),"phone":t("Teléfono","Telèfon"),"settings":t("Opciones","Opcions"),"access":t("Accesibilidad y sonido","Accessibilitat i so"),"radio":"RADIO-ENGINE-404"}
	text_at("LA GARRIGA VICE    /    404      •      VALLÈS ORIENTAL",70,31,820,34,16,TEAL)
	text_at(headings.get(id,t("EL PRECIO DEL SILENCIO","EL PREU DEL SILENCI")),68,63,910,78,43,GOLD)
	text_at("%d CR   /   Perfil %d"%[c.money(),g.profile],965,39,300,32,18)
	row=0
	match id:
		"confirm_mode":
			btn(t("Conservar misión","Conserva la missió"),close)
			btn(t("Abandonar y cambiar","Abandona i canvia"),func():c.switch(pending_mode);close())
			text_at(t("Cambiar de modo reinicia la misión en curso.","Canviar de mode reinicia la missió en curs."),490,185,660,120,23)
		"home","pause":
			btn(t("Continuar","Continua") if id=="pause" or g.stage>0 or c.started else t("Jugar","Juga"),close)
			btn(t("Modos de juego","Modes de joc"),open.bind("modes"))
			btn(t("Nueva partida / Cargar","Partida nova / Carrega"),open.bind("slots"))
			btn(t("El Passeig · 5 ambientes","El Passeig · 5 ambients"),open_tour)
			btn(t("Opciones","Opcions"),open.bind("settings"))
			btn(t("Controles","Controls"),open.bind("help"))
			btn(t("Guardar y continuar","Desa i continua"),save_and_continue)
			if not OS.has_feature("web"):btn(t("Salir","Surt"),func():g._notification(NOTIFICATION_WM_CLOSE_REQUEST))
			if id=="home":
				row=8
				btn("OVERDRIVE  /  El Passeig",launch_pilot)
			text_at(g.street.to_upper()+"    /    "+g.climate.status(),522,191,645,48,17,TEAL)
			var resume:bool=id=="pause" or g.stage>0 or c.started
			text_at(c.title() if resume else t("La llave de tu padre","La clau del teu pare"),520,253,640,94,32,GOLD)
			text_at(g.objective() if resume else t("Diez años de recibos. Una llave de consigna. Sigue el anillo dorado de El Passeig.","Deu anys de rebuts. Una clau de consigna. Segueix l’anell daurat del Passeig."),522,354,620,130,23)
			if id=="pause":
				text_at(t("Historia","Història")+"  %d / 45     ·     "%c.chapter+t("Encargos","Encàrrecs")+"  %d / 80"%c.errands,522,535,630,56,19,TEAL)
		"slots":
			for i in range(1,4):
				var root:String=g.profile_path(i)
				var used:=false
				for j in 2:used=used or FileAccess.file_exists(root+str(j)+".json") or FileAccess.file_exists(root+"-life-"+str(j)+".cfg")
				btn("0%d    %s"%[i,t("Cargar","Carrega") if used else t("Nueva partida","Partida nova")],slot.bind(i))
			btn(t("Volver","Torna"),open.bind("pause"))
			text_at(t("Elige un perfil vacío para empezar de cero. Cada perfil conserva dos copias.","Tria un perfil buit per començar de zero. Cada perfil conserva dues còpies."),500,200,600,110,23,TEAL)
		"capture":
			text_at(t("Pulsa una letra de A a Z. J, P y M están reservadas. Si está asignada se intercambiarán las teclas. Esc para cancelar.","Prem una lletra de la A a la Z. J, P i M estan reservades. Si està assignada es canviaran les tecles. Esc per cancel·lar."),480,185,680,200,23)
			btn(t("Cancelar","Cancel·la"),open.bind("bindings"))
		"bindings":
			for i in g.prefs.ACTIONS.size():
				btn(g.prefs.letters[i]+"   ·   "+(g.prefs.CA if c.ca else g.prefs.ES)[i],capture.bind(i))
			btn(t("Restablecer teclas","Restableix tecles"),change_option.bind("reset"))
			btn(t("Volver","Torna"),open.bind("access"))
		"access":
			text_at(t("Controles y mezcla","Controls i mescla"),516,201,610,62,29,GOLD)
			text_at(t("Cada pulsación cambia el volumen un 25 %. El canal de lluvia incluye el ambiente de las terrazas.","Cada pulsació canvia el volum un 25 %. El canal de pluja inclou l’ambient de les terrasses."),516,300,615,190,22)
			btn(t("Reasignar teclado","Reassigna el teclat"),open.bind("bindings"))
			for opt in [["contrast","Contraste HUD","Contrast HUD"],["calm","Sin relámpagos","Sense llamps"],["auto_run","Correr automáticamente","Córrer automàticament"],["invert","Invertir eje Y","Inverteix l'eix Y"]]:
				btn(t(opt[1],opt[2])+"   ·   "+("ON" if g.prefs.get(opt[0]) else "OFF"),change_option.bind(opt[0]))
			for i in 3:
				btn(["Ràdio",t("Motor y sirena","Motor i sirena"),t("Lluvia","Pluja")][i]+"   ·   "+str(g.prefs.levels[i]*25)+"%",change_option.bind(str(i)))
			btn(t("Volver","Torna"),open.bind("settings"))
		"settings":
			text_at(t("Pantalla y sonido","Pantalla i so"),516,201,610,62,29,GOLD)
			text_at(g.scaling.NAMES[g.render_profile()]+"   /   "+str(roundi(g.get_viewport().scaling_3d_scale*100))+"%",516,288,630,54,23,TEAL)
			text_at(t("En Accesibilidad y sonido puedes cambiar las teclas, aumentar el contraste y ajustar cada volumen.","A Accessibilitat i so pots canviar les tecles, augmentar el contrast i ajustar cada volum."),516,374,610,168,22)
			btn(t("Accesibilidad y sonido","Accessibilitat i so"),open.bind("access"))
			btn("Idioma   ·   "+("Català" if c.ca else "Español"),toggle.bind("ca"))
			btn(t("Gráficos","Gràfics")+"   ·   "+g.scaling.NAMES[g.render_profile()],toggle.bind("quality"))
			btn(t("Resolución dinámica","Resolució dinàmica")+"   ·   "+("ON" if g.prefs.adaptive else "OFF"),toggle.bind("adaptive"))
			btn("Audio   ·   "+("OFF" if g.ambience.muted else "ON"),toggle.bind("audio"))
			btn("Ràdio 404   ·   "+("ON" if c.radio else "OFF"),open_radio.bind("settings"))
			btn("FPS   ·   "+("ON" if g.show_fps else "OFF"),toggle.bind("fps"))
			btn(t("Táctil","Tàctil")+"   ·   "+("ON" if g.touch else "OFF"),toggle.bind("touch"))
			btn(t("Volver","Torna"),open.bind("pause"))
		"archive":
			text_at(t("Archivo · Abre el cajón 123","Arxiu · Obre el calaix 123"),482,200,650,80,30,GOLD)
			text_at("%d     %d     %d"%locks,482,298,600,94,58,TEAL)
			text_at(t("Cada botón suma uno a dos ruedas. Después del 3 viene el 0.","Cada botó suma un a dues rodes. Després del 3 ve el 0.")+"   ·   %d"%turns,482,420,600,145,22)
			for k in 3:btn("%d + %d"%[k+1,(k+1)%3+1],dial_lock.bind(k))
			btn(t("Salir","Surt"),close)
		"melody":
			for i in 4:btn(KEYS[i],press_key.bind(i))
			btn(t("Repetir","Repeteix"),start_replay)
			btn(t("Salir","Surt"),close)
			text_at(t("Cabina de radio · Repite la melodía al ver «Tu turno».","Cabina de ràdio · Repeteix la melodia quan vegis «Et toca»."),480,184,640,130,26,GOLD)
			cue=text_at("",480,330,665,110,43,TEAL)
		"photo":
			btn(t("Más exposición","Més exposició"),adjust_photo.bind(1,0))
			btn(t("Menos exposición","Menys exposició"),adjust_photo.bind(-1,0))
			btn(t("Más contraste","Més contrast"),adjust_photo.bind(0,1))
			btn(t("Menos contraste","Menys contrast"),adjust_photo.bind(0,-1))
			btn(t("Revelar","Revela"),submit_photo)
			btn(t("Salir","Surt"),close)
			var plate:=Control.new()
			layer.add_child(plate)
			plate.position=Vector2(480,183)
			plate.size=Vector2(610,204)
			plate.draw.connect(print_plate.bind(plate))
			text_at(t("Luces  %+d    /    Sombras  %+d","Llums  %+d    /    Ombres  %+d")%[exposure+grade-light_goal,exposure-grade-shade_goal],480,401,680,68,26,TEAL)
			text_at(t("Lleva los dos valores a cero. La exposición mueve ambos a la vez. El contraste los separa.","Porta els dos valors a zero. L’exposició mou tots dos alhora. El contrast els separa."),480,483,645,135,22)
		"training":
			text_at(t("Golpea en la zona verde. Acierta tres de cinco.","Pica a la zona verda. Encerta tres de cinc."),490,195,620,128,26,GOLD)
			for interval in [[490,560,Color("263a44")],[624+74,144,Color("287f60")],[490,6,Color.WHITE]]:
				meter=ColorRect.new()
				layer.add_child(meter)
				meter.position=Vector2(interval[0],344)
				meter.size=Vector2(interval[1],50)
				meter.color=interval[2]
			text_at(t("Aciertos %d    Intentos %d / 5","Encerts %d    Intents %d / 5")%[hits,beats],490,437,600,70,25,TEAL)
			btn(t("Golpear","Pica"),punch)
			btn(t("Salir","Surt"),close)
		"pont":
			pont_page()
		"diary60":g.sim.mystery.diary()
		"case_archive":g.sim.mystery.archive_page()
		"case_result":g.sim.mystery.result_page()
		"practice":g.sim.practice.page()
		"course60":g.sim.valley.page()
		"neighbours60":g.sim.valley.society()
		"weekend","darts","film50":
			g.sim.leisure(id)
		"modes","mode_check","district90","daily","bag50","stall80","bills","friends","jobs50","offer50","shift50","task50","driving","beyond":
			g.sim.page(id)
		"living","neighbour","sell_flat","sell_shop","arcade40","garage40","walk40":
			g.town.life.page(id)
		"town","estate","transit":
			g.town.page(self,id)
		"phone":
			if g.venues.inside in [0,36]:btn(t("Recreativa · Señal","Recreativa · Senyal"),g.town.life.play)
			if g.venues.inside in [14,16,32]:
				btn(t("La llave del puente","La clau del pont"),open.bind("pont"))
			if g.venues.inside in range(15,27) or g.venues.inside in range(31,35):
				var game_name:String=[t("Archivo","Arxiu"),t("Ritmo","Ritme"),t("Melodía","Melodia"),"",t("Revelado","Revelatge")][(g.venues.inside-15)/4]
				btn(t("Reto","Repte")+"   /   "+game_name,start_activity)
			btn(t("Historia","Història")+"  ·  %d / 45"%c.chapter,choose_mode.bind(1))
			btn(t("Encargos","Encàrrecs")+"  ·  %d / 80"%c.errands,choose_mode.bind(2))
			btn(t("Modos de juego","Modes de joc"),open.bind("modes"))
			btn(t("Mercado, banco y radio","Mercat, banc i ràdio"),open.bind("services"))
			btn(t("Mapa y GPS","Mapa i GPS"),open.bind("map"))
			btn(t("Barrio · Trabajo y transporte","Barri · Feina i transport"),open.bind("town"))
			if g.venues.inside<0:btn(t("Pedir coche al contacto","Demana cotxe al contacte"),func():
				close()
				if not g.dispatch():g.note(t("Ve a pie al contacto de conducción y deja libre la calzada.","Ves a peu al contacte de conducció i deixa lliure el carrer.")))
			btn(t("Recuperar vehículo","Recupera vehicle"),func():g.reset_position();close())
			btn("Ecos   ·   "+t("Correspondencia","Correspondència"),open.bind("echoes"))
			btn(t("Volver al juego","Torna al joc"),close)
			text_at(t("Historia","Història")+"   %02d h %02d min"%[int(c.play_seconds/3600),int(c.play_seconds/60)%60],500,570,600,45,20,TEAL)
			if g.driving:
				var wear:Vector4i=g.condition.parts(g.car)
				text_at(t("Desgaste","Desgast")+"   /   Motor %d%%   ·   "%wear.x+t("Dirección","Direcció")+" %d%%\n"%wear.y+t("Frenos","Frens")+" %d%%   ·   "%wear.z+t("Neumáticos","Pneumàtics")+" %d%%"%wear.w,500,174,690,82,20,TEAL)
			text_at(c.title(),500,248 if g.driving else 190,665,64 if g.driving else 130,27,GOLD)
			text_at(c.label() if c.active() else g.objective(),500,315,660,85,21)
			text_at(t("Salud %d   ·   Botiquines %d   ·   Munición %d","Salut %d   ·   Farmacioles %d   ·   Munició %d")%[c.health,c.kits,c.ammo],500,410,660,60,20,TEAL)
			text_at(t("Logros","Fites")+"    "+("+" if c.chapter>=45 else "-")+" Final   "+("+" if c.errands==80 else "-")+" 80/80   "+("+" if c.secrets==1023 else "-")+" Arxiu",500,490,630,65,21)
		"services":
			btn(t("Mercado e inventario","Mercat i inventari"),open.bind("store"))
			btn(t("Ingresar 500 CR","Ingressa 500 CR"),transfer.bind(500))
			btn(t("Retirar 500 CR","Retira 500 CR"),transfer.bind(-500))
			btn(t("Motor","Motor")+"  %d/3    650 CR"%c.engine_level,tune.bind(0))
			btn(t("Frenos","Frens")+"  %d/3    450 CR"%c.brake_level,tune.bind(1))
			btn(t("Repintar","Repinta")+"    120 CR",tune.bind(2))
			btn(t("Emisoras FM","Emissores FM")+"   /   "+g.ambience.fm.name_for(c.station),open_radio.bind("services"))
			btn(t("Volver","Torna"),open.bind("phone"))
			text_at(t("Disponible   %d CR     Banco   %d CR","Disponible   %d CR     Banc   %d CR")%[c.money(),c.bank],486,201,708,75,24,GOLD)
			text_at(t("Aparca el Turó GT junto al Taller del Vallès o en T para mejorarlo. Cambiar de emisora activa la radio del vehículo.","Aparca el Turó GT al costat del Taller del Vallès o a T per millorar-lo. Canviar d’emissora activa la ràdio del vehicle."),486,300,635,210,22,TEAL)
			btn(t("Concesionario","Concessionari")+"  ·  25",garage_page.bind(0))
		"radio":
			var fm=g.ambience.fm
			for i in 12:
				row=i if i<6 else i+2
				var entry:Array=fm.STATIONS[i]
				btn(("● " if i==c.station else "")+entry[0]+"  "+entry[1],radio_select.bind(i))
			row=6
			btn(t("Radio ON · Apagar","Ràdio ON · Apaga") if c.radio else t("Radio OFF · Encender","Ràdio OFF · Encén"),radio_toggle)
			btn(t("Volver","Torna"),open.bind(radio_back))
			row=14
			btn(t("Volumen −","Volum −")+"   %d%%"%(g.prefs.levels[0]*25),radio_volume.bind(-1))
			btn(t("Volumen +","Volum +")+"   %d%%"%(g.prefs.levels[0]*25),radio_volume.bind(1))
			radio_info=text_at(radio_status(),805,166,400,232,21,TEAL)
			row=20
			btn(t("Siguiente pista","Pista següent"),radio_skip)
			if not OS.has_feature("web"):
				btn(t("Abrir biblioteca OGG","Obre biblioteca OGG"),radio_library)
				btn(t("Actualizar biblioteca","Actualitza biblioteca"),radio_rescan)
			btn(t("Volver al juego","Torna al joc"),close)
			text_at(t("Audio original offline · Sin DRM","Àudio original offline · Sense DRM"),805,635,420,65,17,GOLD)

		"collection":
			text_at(["Urbans","Berlina","GT","4×4","Pick-up"][collection]+"    /    %d · 5"%(collection+1),475,185,680,56,28,GOLD)
			for k in 5:
				var index:=collection*5+k
				var m:Array=g.Fleet.MODELS[index]
				var cost:String=t("Pedir","Demana") if c.owned(index+8) else str(g.Fleet.price(index+8))+" CR"
				btn(m[1]+"   ·   "+cost,purchase.bind(index+8))
				text_at("%s     %d kg    %d kW    %d km/h"%[m[1],m[6],m[7],roundi(m[8]*3.6)],475,254+48*k,696,44,21)
			btn("‹   "+t("Anterior","Anterior"),garage_page.bind(collection-1))
			btn(t("Siguiente","Següent")+"   ›",garage_page.bind(collection+1))
			btn(t("Volver","Torna"),open.bind("services"))
			text_at(t("Compra y luego pide tu coche a pie junto al garaje G.","Compra i després demana el cotxe a peu al garatge G."),475,534,620,92,21,TEAL)
		"store":
			for i in 8:
				var name_item:String=(c.GOODS_CA if c.ca else c.GOODS)[i]
				btn(name_item+"  ·  "+((t("Pedir","Demana") if i>=5 else "OK") if c.owned(i) and i not in [0,2] else str(c.COST[i])+" CR"),purchase.bind(i))
			btn(t("Volver","Torna"),open.bind("phone"))
			text_at(t("El piso permite volver a Banys. La cafetería genera 120 CR por encargo. Pide los vehículos a pie junto al garaje G.","El pis permet tornar a Banys. La cafeteria genera 120 CR per encàrrec. Demana vehicles a peu al garatge G."),460,265,580,220,22,TEAL)
			if c.owned(3) and not g.patrol.level and c.phase==0:
				row=14
				btn(t("Ir al piso","Ves al pis"),func():g.reset_position();g.character.position=c.Story.point(4);close())
		"echoes":
			for i in 5:
				var entry:Array=c.echoes.route(i)
				if entry.is_empty():continue
				btn(("✓  " if c.echoes.resolved & (1<<i) else "")+entry[2 if c.ca else 1],read_letter.bind(i))
			btn(t("Expediente 03:04","Expedient 03:04"),open.bind("case_archive"))
			btn(t("Volver","Torna"),open.bind("phone"))
			text_at(t("Después de cada decisión, alguien te escribe. Sigue su pista y entra en el local con H. Abre Ecos allí para recoger el sobre.","Després de cada decisió, algú t’escriu. Segueix la pista i entra al local amb H. Obre Ecos allà per recollir el sobre."),490,194,648,200,23)
			text_at(t("Los perfiles anteriores conservan el desenlace. Solo se muestran decisiones registradas desde esta versión.","Els perfils anteriors conserven el desenllaç. Només es mostren decisions registrades des d’aquesta versió."),490,435,640,154,19,TEAL)
		"letter":
			var entry:Array=c.echoes.route(letter_id)
			var site:int=entry[0]
			text_at(entry[2 if c.ca else 1],480,180,662,74,30,GOLD)
			text_at(entry[4 if c.ca else 3],480,254,662,188,23)
			text_at(g.venues.NAMES[site]+"   /   "+("2 "+t("botiquines y +75 CR por encargo","farmacioles i +75 CR per encàrrec") if c.echoes.printed & (1<<letter_id) else t("320 CR y 25 % de descuento en servicios","320 CR i 25 % de descompte en serveis")),480,456,660,130,21,TEAL)
			if c.echoes.at(site)==letter_id:
				if g.venues.inside==site:btn(t("Recoger sobre","Recull el sobre"),collect_letter)
				else:btn(t("Marcar en exploración libre","Marca en exploració lliure"),venue_pin.bind(site))
			btn(t("Volver","Torna"),open.bind("echoes"))
		"choice":
			text_at(c.task()[7 if c.ca else 5],505,184,640,220,25)
			text_at(t("Publicar abre una vía de ayuda vecinal. Guardar silencio abre una vía privada. Consulta Ecos después.","Publicar obre una via d’ajuda veïnal. Callar obre una via privada. Consulta Ecos després."),505,418,640,145,20,TEAL)
			btn(t("Publicar la prueba","Publica la prova"),func():c.decide(true);close())
			btn(t("Callar  ·  +500 CR","Calla  ·  +500 CR"),func():c.decide(false);close())
		"map":
			btn(t("Relieve 3D · Vallès","Relleu 3D · Vallès"),open.bind("relief"))
			btn(t("Relieve físico en partida","Relleu físic en partida")+(" · ON" if g.use_landscape else " · OFF"),g.toggle_landscape)
			btn(t("La llave del puente","La clau del pont"),open.bind("pont"))
			btn(t("Directorio de locales","Directori de locals"),browse.bind(0))
			btn(t("Ruta comercial · 180 CR","Ruta comercial · 180 CR"),open.bind("trade_route"))
			btn(t("Borrar marca","Esborra marca"),func():pinned=-1;g.venues.circuit=-1;close())
			btn(t("Volver","Torna"),open.bind("phone"))
			text_at(t("Selecciona un punto para marcarlo. El GPS de misión tiene prioridad.","Selecciona un punt per marcar-lo. La missió té prioritat."),70,574,350,100,17)
			var map:=Control.new()
			layer.add_child(map)
			map.position=Vector2(482,145)
			map.size=Vector2(700,500)
			map.draw.connect(func():
				for r in g.city.data.roads:map.draw_line(coords(r[0]),coords(r[1]),Color("567680"),1)
				var pos:Vector3=g.active_position() if g.venues.inside<0 else g.venues.last
				map.draw_circle(coords([pos.x,pos.z]),6,Color.WHITE)
			)
			for i in 20:
				var b:=Button.new()
				map.add_child(b)
				b.text=str(i+1)
				b.tooltip_text=c.Story.SITES[i]
				b.position=coords(c.Story.POINTS[i])-Vector2(14,14)
				b.pressed.connect(pin.bind(i))
		"trade_route":
			text_at(t("Ruta comercial","Ruta comercial"),480,162,700,60,30,GOLD)
			for i in range(35,39):
				text_at(str(i-34)+"   "+g.venues.NAMES[i]+g.venues.hours_text(i),480,240+54*(i-35),710,48,22,TEAL if g.venues.is_open(i) else GOLD)
			text_at(t("Entra en los cuatro locales por orden. El GPS cambia al entrar. +180 CR al terminar. Progreso de esta sesión.","Entra als quatre locals per ordre. El GPS canvia en entrar. +180 CR en acabar. Progrés de la sessió."),480,478,680,142,21)
			if g.venues.inside<0 and not g.patrol.level and not g.cargo and not g.stolen and c.phase==0 and not c.choice:
				btn(t("Seguir ruta","Segueix la ruta"),func():
					if g.venues.circuit<0:g.venues.circuit=35
					venue_pin(g.venues.circuit))
			else:text_at(t("Sal a pie sin alerta ni carga y termina el tramo.","Surt a peu sense alerta ni càrrega i acaba el tram."),70,330,350,160,20)
			btn(t("Volver","Torna"),open.bind("map"))
		"directory":
			for i in range(directory*6,mini(g.venues.SITES.size(),directory*6+6)):
				btn(g.venues.NAMES[i],venue_pin.bind(i))
				text_at(g.venues.description(i)+g.venues.hours_text(i)+"   ·   %d m"%(g.active_position() if g.venues.inside<0 else g.venues.last).distance_to(g.venues.SITES[i]),480,187+(i%6)*57,710,42,19,TEAL)
			btn(t("Siguiente","Següent")+"  %d/7"%(directory+1),browse.bind((directory+1)%7))
			btn(t("Volver","Torna"),open.bind("map"))
			text_at(t("Elegir un local activa exploración libre. H para entrar a pie.","Triar un local activa exploració lliure. H per entrar a peu."),480,548,690,82,20,GOLD)
		"help":
			btn(t("Volver","Torna"),open.bind("pause"))
			var k:String=g.prefs.letters
			text_at(k.substr(0,4)+" / Stick L   ·   "+t("Mover","Mou")+"\n"+k[4]+" / Y   ·   "+t("Interactuar","Interactua")+"\nP / Start   ·   "+t("Pausa","Pausa")+"     J / Izq.   ·   "+t("Teléfono","Telèfon")+"\n"+k[10]+" / LT   ·   "+t("Golpe","Cop")+"     "+k[11]+" / RT   ·   "+t("Disparo","Tret")+"\n"+k[12]+"   ·   "+t("Cubrirse","Cobrir-se")+"     "+k[13]+"   ·   "+t("Botiquín","Farmaciola")+"\n"+k[5]+" / Arriba   ·   Local     "+k[6]+" / X   ·   "+t("Cámara","Càmera")+"\n"+k[8]+" / B   ·   "+t("Taller","Taller")+"     "+k[9]+" / RB   ·   "+t("Garaje","Garatge")+"\n"+k[7]+" / Back   ·   "+t("Recuperar","Recupera"),490,185,710,440,22)
	text_at(message,70,646,700 if page=="radio" else 1100,60,18,GOLD)
	message=""
	if first:first.call_deferred("grab_focus")
func coords(p:Array)->Vector2:return Vector2((p[0]+850)/1180.0*660,(p[1]+620)/1445.0*485)
func browse(i:int)->void:
	directory=i
	open("directory")
func venue_pin(i:int)->void:
	if g.patrol.level or g.stolen or g.cargo or c.phase!=0 or g.venues.inside>=0:
		message=t("Termina el tramo y sal del local.","Acaba el tram i surt del local.")
		open("directory")
		return
	c.switch(3)
	pinned=20+i
	close()
func pin(i:int)->void:
	pinned=i
	g.note(c.Story.SITES[i])
	close()

# Two repeatable activities. Each venue pays only for the first successful round.
var locks:=[0,0,0]
var turns:=0
var hits:=0
var beats:=0
var beat_start:=0
var meter:ColorRect
func start_activity()->void:
	var site:int=g.venues.inside
	if site in range(15,19):
		locks=[1,2,3]
		turns=0
		# Scramble by legal rotations so every board is solvable.
		for j in range(4+site%4):rotate_pair((site+j*j)%3)
		if locks==[1,2,3]:rotate_pair(0)
		open("archive")
	elif site in range(19,23):
		beats=0
		hits=0
		beat_start=Time.get_ticks_msec()
		open("training")
	elif site in range(23,27):
		score_notes.clear()
		for i in range(4+site-23):score_notes.append((site+i*i+i*2+site*i)%4)
		start_replay()
	elif site in range(31,35):
		exposure=0
		grade=0
		var e:int=[2,-2,3,-3][site-31]
		var k:int=[1,3,-2,-1][site-31]
		light_goal=e+k
		shade_goal=e-k
		open("photo")
func rotate_pair(i:int)->void:
	for index in [i,(i+1)%3]:locks[index]=(locks[index]+1)%4
func dial_lock(i:int)->void:
	if page!="archive":return
	rotate_pair(i)
	turns+=1
	if locks==[1,2,3]:award()
	else:open("archive")
func beat_position()->float:
	return pingpong((Time.get_ticks_msec()-beat_start)*0.001*(0.68+0.12*beats),1.0)
var pad_timer:=0.0
func _process(_dt:float)->void:
	if page=="" and g.touch:
		pad_timer-=_dt
		if pad_timer<=0.0:
			refresh_pad()
			pad_timer=0.08
	if page=="radio" and is_instance_valid(radio_info):radio_info.text=radio_status()
	if page=="practice":g.sim.practice.animate()
	if page=="melody" and is_instance_valid(cue):advance_tune(Time.get_ticks_msec()-beat_start)
	if page=="training" and is_instance_valid(meter):meter.position.x=492+550*beat_position()
func punch()->void:
	if page!="training":return
	if absf(beat_position()-0.5)<=0.13:hits+=1
	beats+=1
	beat_start=Time.get_ticks_msec()
	if hits>=3:award()
	elif beats>=5:
		close()
		g.note(t("Fuera de ritmo. Vuelve a probar con J.","Fora de ritme. Torna-ho a provar amb J."))
	else:open("training")
func award()->void:
	var site:int=g.venues.inside
	if site not in range(15,27) and site not in range(31,35):return
	var bit:=1<<(site-15 if site<27 else site-19)
	var amount:=0 if c.medals & bit else 220
	c.medals|=bit
	c.cash+=amount
	if not c.save() and amount:
		c.cash-=amount
		c.medals &= ~bit
		close()
		g.note(t("No se pudo guardar.","No s’ha pogut desar."))
		return
	close()
	g.note(t("Superado","Superat")+"   ·   +%d CR"%amount)

var letter_id:=0
func read_letter(i:int)->void:
	letter_id=i
	open("letter")
func collect_letter()->void:
	if page!="letter":return
	if c.echoes.claim(c,letter_id):
		close()
		g.venues.title.text=g.venues.NAMES[g.venues.inside]+"\n"+g.venues.description(g.venues.inside)
		g.note(t("Sobre recogido","Sobre recollit"))
	else:
		message=t("No se pudo guardar.","No s’ha pogut desar.")
		open("letter")

var score_notes:Array[int]=[]
var replay_index:=-1
var note_cursor:=0
var cue:Label
var key_audio:AudioStreamPlayer
const KEYS:=["DO","MI","SOL","LA"]
var exposure:=0
var grade:=0
var light_goal:=0
var shade_goal:=0
func play_key(index:int)->void:
	if g.ambience.muted or g.test_mode:return
	if not key_audio:
		key_audio=AudioStreamPlayer.new()
		add_child(key_audio)
		var clip:=AudioStreamWAV.new()
		clip.mix_rate=22050
		clip.format=AudioStreamWAV.FORMAT_16_BITS
		var pcm:=PackedByteArray()
		pcm.resize(17640)
		for frame in 8820:
			var t:=float(frame)/22050.0
			var wave:=sin(TAU*261.63*t)+0.21*sin(TAU*523.26*t)
			pcm.encode_s16(frame*2,int(12000*wave*minf(1,frame/160.0)*exp(-9*t)))
		clip.data=pcm
		key_audio.stream=clip
	key_audio.pitch_scale=[1.0,1.25992,1.49831,1.68179][index]
	key_audio.play()
func start_replay()->void:
	note_cursor=0
	replay_index=-1
	beat_start=Time.get_ticks_msec()
	open("melody")
func advance_tune(ms:int)->void:
	var index:=mini(ms/680,score_notes.size())
	if index==replay_index:return
	replay_index=index
	if index==score_notes.size():
		cue.text=t("Tu turno","Et toca")
		return
	play_key(score_notes[index])
	cue.text="%d    /    %s"%[index+1,KEYS[score_notes[index]]]
func press_key(note:int)->void:
	if page!="melody" or replay_index<score_notes.size():return
	play_key(note)
	if score_notes[note_cursor]!=note:
		message=t("Escucha de nuevo.","Torna a escoltar.")
		start_replay()
		return
	note_cursor+=1
	cue.text="%d / %d    ·    %s"%[note_cursor,score_notes.size(),KEYS[note]]
	if note_cursor==score_notes.size():award()
func adjust_photo(light:int,contrast:int)->void:
	exposure=clampi(exposure+light,-6,6)
	grade=clampi(grade+contrast,-6,6)
	open("photo")
func submit_photo()->void:
	if page!="photo":return
	if exposure+grade==light_goal and exposure-grade==shade_goal:award()
	else:
		message=t("Quedan zonas quemadas o sin detalle.","Queden zones cremades o sense detall.")
		open("photo")
func print_plate(panel:Control)->void:
	var low:=clampf(0.23+0.094*(exposure-grade-shade_goal),0,1)
	var high:=clampf(0.81+0.094*(exposure+grade-light_goal),0,1)
	panel.draw_rect(Rect2(0,0,610,204),Color(high,high,high*0.91))
	panel.draw_circle(Vector2(452,55),35,Color.WHITE)
	for j in 17:
		var y:=92+30*sin(j*0.71)
		panel.draw_rect(Rect2(36*j,y,36,204-y),Color(low,low,low))
		for k in 3:
			panel.draw_rect(Rect2(j*36+11,y+9+k*24,9,15),Color(high,high,high))
	panel.draw_rect(Rect2(220,48,53,156),Color(low,low,low))
	panel.draw_colored_polygon(PackedVector2Array([Vector2(208,48),Vector2(246,6),Vector2(285,48)]),Color(low,low,low))
	panel.draw_circle(Vector2(246,73),14,Color(high,high,high))
	panel.draw_line(Vector2(246,61),Vector2(246,73),Color.BLACK,2)
	panel.draw_line(Vector2(246,73),Vector2(253,79),Color.BLACK,2)

const PONT_STOPS:=[14,16,32,14,14]
func pont_page()->void:
	var step:int=c.pont_step
	var site:int=PONT_STOPS[step]
	var here:bool=g.venues.inside==site
	var lead:=[t("Una carta sin sello","Una carta sense segell"),"Mercè · Casa del Pont","Nil · Arxiu del Nord","Rosa · Taller del Vidre",t("El cuarto del puente","La cambra del pont")]
	var journal:=[
		t("Una carta te espera en Casa del Pont. Entra a pie y abre La llave del puente en el teléfono.","T’espera una carta a Casa del Pont. Entra a peu i obre La clau del pont al telèfon."),
		t("«Tu padre pagaba por una habitación que nunca usaba. El contrato está en el Arxiu del Nord. Pregunta por Nil.»","«El teu pare pagava per una habitació que mai no feia servir. El contracte és a l’Arxiu del Nord. Pregunta per en Nil.»"),
		t("«En el registro solo figura un espejo. Bajo el azogue hay dos cifras. Rosa, en el Taller del Vidre, sabrá leerlas.»","«Al registre només hi figura un mirall. Sota l’argent hi ha dues xifres. La Rosa, al Taller del Vidre, sabrà llegir-les.»"),
		t("«En el espejo se lee 71. Para abrir el cajón de Casa del Pont invierte el orden. Tu padre guardó algo dentro.»","«Al mirall s’hi llegeix 71. Per obrir el calaix de Casa del Pont inverteix l’ordre. El teu pare hi va guardar alguna cosa.»"),
		t("El cajón guarda la llave de tu casa y una foto de mañana. En ella ya estás mirando la foto. Has recibido 350 CR.","El calaix guarda la clau de casa teva i una foto de demà. Ja hi surts mirant la foto. Has rebut 350 CR.")]
	text_at(t("LA LLAVE DEL PUENTE","LA CLAU DEL PONT")+"    /    %d · 4"%step,480,172,705,48,20,TEAL)
	text_at(lead[step],480,234,700,70,30,GOLD)
	text_at(journal[step],480,314,680,200,23)
	text_at(g.venues.NAMES[site]+"   ·   "+(t("Dentro","A dins") if here else t("Destino","Destí")),480,540,680,55,19,TEAL)
	if here and step<3:
		btn([t("Leer la carta","Llegeix la carta"),t("Hablar con Nil","Parla amb en Nil"),t("Hablar con Rosa","Parla amb la Rosa")][step],pont_advance.bind(step,0))
	elif here and step==3:
		for key in [71,11,17]:btn(t("Cajón","Calaix")+"   /   "+str(key),pont_advance.bind(step,key))
	elif here and g.venues.at_home:
		btn(t("Dormir 6 h · Gratis","Dorm 6 h · De franc"),flat_service.bind(true))
		btn(t("Cambiar chaqueta","Canvia la jaqueta"),flat_service.bind(false))
		btn(t("Volver a la habitación","Torna a la cambra"),close)
	elif here:
		btn(t("Entrar en mi casa","Entra a casa"),func():g.venues.enter_flat();close())
	elif g.venues.inside<0 and not g.patrol.level and not g.stolen and not g.cargo and c.phase==0:
		btn(t("Marcar en exploración libre","Marca en exploració lliure"),venue_pin.bind(site))
	else:
		text_at(t("Sal del local y termina el tramo antes de marcar el destino.","Surt del local i acaba el tram abans de marcar el destí."),70,265,350,160,18)
	btn(t("Volver al teléfono","Torna al telèfon"),open.bind("phone"))

func pont_advance(expected:int,key:int)->void:
	if page!="pont" or expected!=c.pont_step or expected>=4 or g.venues.inside!=PONT_STOPS[expected]:return
	if expected==3 and key!=17:
		message=t("El cajón no cede. Lee de nuevo la pista de Rosa.","El calaix no cedeix. Torna a llegir la pista de la Rosa.")
		open("pont")
		return
	var reward:=350 if expected==3 else 0
	c.pont_step+=1
	c.cash+=reward
	if not c.save():
		c.pont_step=expected
		c.cash-=reward
		message=t("No se pudo guardar. Vuelve a intentarlo.","No s’ha pogut desar. Torna-ho a provar.")
	elif pinned==20+PONT_STOPS[expected]:
		pinned=-1
	open("pont")

func flat_service(rest:bool)->void:
	if page!="pont" or not g.venues.at_home or c.pont_step!=4:return
	var old:=[c.health,c.energy,g.climate.hour,g.venues.coat]
	var daily_snapshot:Array=g.sim.before()
	if rest:
		c.health=100
		c.energy=100
		g.sim.pass_time(6)
		g.sim.recover(14)
	else:
		g.venues.coat=(g.venues.coat+1)%3
	if not c.save():
		c.health=old[0]
		c.energy=old[1]
		g.sim.rollback(daily_snapshot)
		g.venues.coat=old[3]
		message=t("No se pudo guardar.","No s’ha pogut desar.")
		open("pont")
		return
	g.jacket.material_override.albedo_color=Color(["384f54","b73c2a","264177"][g.venues.coat])
	close()
	g.note(t("Descanso completo","Descans complet") if rest else t("Chaqueta cambiada","Jaqueta canviada"))

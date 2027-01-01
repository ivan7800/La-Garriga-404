extends Control
var game: Node3D
var map_origin := Vector2(1020,28)
var map_size := Vector2(232,232)
var streets:ImageTexture
var font := ThemeDB.fallback_font
var last_frame:=0
var frame_ms:=PackedFloat32Array()
var frame_sum:=0.0
var report:=""
func reset_metrics()->void:
	last_frame=0
	frame_ms.clear()
	frame_sum=0
	report=""
func record(ms:float)->void:
	frame_ms.append(ms)
	frame_sum+=ms
	if frame_sum>=60000:
		frame_ms.sort()
		report="60 s   ·   %.1f FPS   ·   p99 %.1f ms"%[frame_ms.size()*1000.0/frame_sum,frame_ms[ceili(frame_ms.size()*0.99)-1]]
		frame_ms.clear()
		frame_sum=0
func _process(_delta:float)->void:
	if is_instance_valid(game) and game.show_fps and not game.paused and is_visible_in_tree():
		var now:=Time.get_ticks_usec()
		if last_frame>0:record((now-last_frame)*0.001)
		last_frame=now
	else:last_frame=0
	queue_redraw()
func line_text(at:Vector2,s:String,size:int=18,col:Color=Color.WHITE)->void:
	if game.prefs.contrast:
		draw_string_outline(font,at,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,5,Color.BLACK)
		col=Color.WHITE
	draw_string(font,at,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,col)
const ATLAS:=928
var region:=Rect2(Vector2.ZERO,Vector2.ONE*ATLAS)

func atlas_point(p:Vector2)->Vector2:
	var b:Array=game.city.bounds
	return Vector2((p.x-b[0])/(b[1]-b[0]),(p.y-b[2])/(b[3]-b[2]))*ATLAS

func focus_map(pos:Vector3)->void:
	var b:Array=game.city.bounds
	var span:=Vector2(b[1]-b[0],b[3]-b[2])
	var extent:=Vector2.ONE*ATLAS
	if game.driving:extent=(Vector2.ONE*ATLAS*380.0/span).min(extent)
	var start:=atlas_point(Vector2(pos.x,pos.z))-extent*0.5
	region=Rect2(start.clamp(Vector2.ZERO,Vector2.ONE*ATLAS-extent),extent)

func map_point(p:Vector2)->Vector2:
	return map_origin+(atlas_point(p)-region.position)/region.size*map_size

func map_edge(at:Vector2,origin:Vector2)->Vector2:
	var box:=Rect2(map_origin,map_size).grow(-6)
	var delta:=at-origin
	var t:=1.0
	for axis in 2:
		if absf(delta[axis])<0.001:continue
		var border:=box.end[axis] if delta[axis]>0 else box.position[axis]
		t=minf(t,(border-origin[axis])/delta[axis])
	return (origin+delta*clampf(t,0,1)).clamp(box.position,box.end)

func map_dot(point:Vector3,radius:float,tint:Color)->void:
	var at:=map_point(Vector2(point.x,point.z))
	if Rect2(map_origin,map_size).grow(-radius).has_point(at):draw_circle(at,radius,tint)

func fit(at:Vector2,s:String,width:float,sz:int,tint:=Color.WHITE)->void:
	while sz>14 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>width:sz-=1
	if font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>width:
		while s.length()>1 and font.get_string_size(s+"…",HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>width:s=s.left(-1)
		s+="…"
	line_text(at,s,sz,tint)

func navigation(path:PackedVector3Array,pos:Vector3,target:Vector3)->String:
	var ca:bool=game.campaign.ca
	var direct:=pos.distance_to(target)
	if direct<7:return "DESTÍ" if ca else "DESTINO"
	if path.size()<2:return "GPS   ·   %d m"%roundi(direct)
	var meters:=pos.distance_to(path[0])
	var previous:=Vector2.ZERO
	for i in range(1,path.size()):
		var delta:=path[i]-path[i-1]
		var segment:=Vector2(delta.x,delta.z)
		if segment.length()<0.1:continue
		if not previous.is_zero_approx():
			var turn:=previous.angle_to(segment)
			if absf(turn)>0.62 and meters<160:
				var label:=("DRETA" if ca else "DERECHA") if turn>0 else ("ESQUERRA" if ca else "IZQUIERDA")
				if absf(turn)>2.6:label="CANVI DE SENTIT" if ca else "CAMBIO DE SENTIDO"
				return label+"   ·   %d m"%roundi(meters)
		meters+=segment.length()
		previous=segment
	meters+=path[-1].distance_to(target)
	return ("SEGUEIX" if ca else "CONTINÚA")+"   ·   %d m"%roundi(meters)

func instruments(dark:Color,accent:Color)->void:
	var x:=size.x*0.5-178 if game.touch else size.x-382
	var y:=size.y-100
	if game.campaign.radio and not game.ambience.muted:
		draw_rect(Rect2(x,y-26,176,26),dark)
		fit(Vector2(x+8,y-7),"FM "+game.ambience.fm.name_for(game.campaign.station),160,15,accent)
	if game.sim.active(2):
		var elevation:String=game.sim.road.elevation_text()
		if not elevation.is_empty():
			draw_rect(Rect2(x+176,y-26,180,26),dark)
			fit(Vector2(x+188,y-7),elevation,160,16,accent)
	draw_rect(Rect2(x,y,356,84),dark)
	var speed:float=game.car_speed
	var damage:int=game.car.get_meta("damage")
	var fuel:float=clampf(game.venues.fuel,0,100)
	var gear:String=game.transmission.label
	line_text(Vector2(x+16,y+45),"%03d"%roundi(absf(speed)*3.6),37)
	line_text(Vector2(x+107,y+30),"km/h",15,accent)
	fit(Vector2(x+111,y+54),gear,54,19)
	line_text(Vector2(x+170,y+27),("Benzina" if game.campaign.ca else "Gasolina")+"   %d%%"%fuel,16,Color("ff856b") if fuel<15 else Color.WHITE)
	line_text(Vector2(x+170,y+52),("Danys" if game.campaign.ca else "Daños")+"   %d%%"%damage,16,Color("ff856b") if damage>55 else accent)
	for i in 20:
		var tint:=Color("ff856b") if i>=17 else Color("68e0bb")
		draw_rect(Rect2(x+16+i*11.7,y+66,9,5),tint if i<game.transmission.normalized_rpm()*20 else Color("374751"))
	fit(Vector2(x+260,y+73),"%d RPM"%roundi(game.transmission.rpm),88,14,accent)

func _draw()->void:
	if not is_instance_valid(game) or not is_instance_valid(game.car):return
	if game.film.remaining>0:
		game.film.draw(self,game.campaign)
		return
	if game.quality==0 and game.venues.inside<0 and game.climate.wetness>0.01:
		var drops:=PackedVector2Array()
		for i in int(330*game.climate.wetness):
			var top:=Vector2(fposmod(i*113.17-game.climate.elapsed*104,size.x),fposmod(i*93.71+game.climate.elapsed*(560+i%4*70),size.y))
			drops.append(top)
			drops.append(top+Vector2(-2,13))
		if drops.size()>0:draw_multiline(drops,Color(0.7,0.85,1.0,0.38))
	var dark:=Color(0.035,0.06,0.075,0.9);var accent:=Color("e2bc73")
	draw_rect(Rect2(24,25,502,107),dark)
	draw_rect(Rect2(24,25,4,107),accent)
	fit(Vector2(43,51),game.street.to_upper(),286,17,accent)
	fit(Vector2(342,51),game.climate.status(),168,15)
	fit(Vector2(43,84),game.objective(),465,21)
	var mode:String=game.campaign.tr2("Conducción","Conducció") if game.driving else game.campaign.tr2("A pie","A peu")
	line_text(Vector2(43,115),"%d CR    /    %s"%[game.campaign.money(),mode],16,Color("b8d7d4"))
	if game.driving:
		draw_rect(Rect2(548,25,440,64),dark)
		var hint:String=navigation(game.guide,game.active_position(),game.target_position()) if game.has_target() else game.campaign.tr2("CONDUCCIÓN LIBRE","CONDUCCIÓ LLIURE")
		fit(Vector2(564,53),hint,410,21,Color("76ebc8"))
		fit(Vector2(564,78),game.arcade_notice if game.arcade_notice_time>0 else "%06d PTS"%game.arcade_score,410,16,accent)
	if game.show_fps:
		draw_rect(Rect2(548,96,440,37),dark)
		fit(Vector2(564,121),"%d FPS  ·  "%Engine.get_frames_per_second()+(report if report!="" else "%d / 60 s"%int(frame_sum/1000)),412,16,accent)
	draw_rect(Rect2(map_origin-Vector2(7,7),map_size+Vector2(14,32)),dark)
	prepare_map()
	var pos:Vector3=game.active_position() if game.venues.inside<0 else game.venues.last
	focus_map(pos)
	var c:=Rect2(map_origin,map_size)
	var p:=map_point(Vector2(pos.x,pos.z)).clamp(c.position+Vector2.ONE*8,c.end-Vector2.ONE*8)
	draw_texture_rect_region(streets,c,region)
	if game.has_target() and game.guide.size()>1:
		var route:=PackedVector2Array([p])
		for q in game.guide:
			var projected:=map_point(Vector2(q.x,q.z))
			if not c.grow(-6).has_point(projected):
				route.append(map_edge(projected,route[-1]))
				break
			route.append(projected)
		draw_polyline(route,Color("061422"),5.8)
		draw_polyline(route,Color("70e3c3"),3.2,true)
	draw_rect(c,Color("7a897d"),false,1)
	map_dot(game.car.position,3.6,Color("6dc0ed"))
	for i in [0,1,2,35,36,37,38]:
		var site:Vector3=game.venues.SITES[i]
		var at:=map_point(Vector2(site.x,site.z))
		if not c.grow(-8).has_point(at) or at.x>c.end.x-36:continue
		if i>=35:
			draw_rect(Rect2(at-Vector2(3,3),Vector2(6,6)),Color("efc275") if game.venues.is_open(i) else Color("908379"))
			continue
		draw_circle(at,3.8,Color("63ebc6"))
		line_text(at+Vector2(7,5),["R3","Riu","Gas"][i],13)
	for lot in game.scenery.LOTS:
		var parking:=map_point(Vector2(lot.x,lot.z))
		if c.grow(-10).has_point(parking):line_text(parking,"P",14,Color("9dd5ff"))
	if game.has_target():
		var target:Vector3=game.target_position();draw_circle(map_edge(map_point(Vector2(target.x,target.z)),p),5.2,accent)
	draw_circle(p,8.0,Color("082c37"))
	draw_circle(p,4.5,Color.WHITE)
	var heading:float=game.car.rotation.y if game.driving else game.character.rotation.y
	var direction:=Vector2(-sin(heading),-cos(heading))
	draw_colored_polygon(PackedVector2Array([p+direction*15,p+direction*5+direction.orthogonal()*5,p+direction*5-direction.orthogonal()*5]),Color("70e3c3"))
	line_text(map_origin+Vector2(2,252),"N  ·  © OpenStreetMap / ICGC",14,Color("d4d7d0"))
	# Real OSM points of interest: one nearby landmark, no map clutter.
	if not game.driving and game.venues.inside<0:
		var nearest:Dictionary={}
		var distance:=75.0
		for site in game.city.data.places:
			var d:=pos.distance_to(game.city.point(site.p))
			if d<distance:
				distance=d
				nearest=site
		if not nearest.is_empty():
			var name:=str(nearest.name)
			if name in ["Torre Iris","Casa Barbey","La Bombonera","Casa Barraquer"]:name="Illa Raspall · "+name
			draw_rect(Rect2(24,138,502,26),dark)
			fit(Vector2(43,157),name+"  ·  %d m"%roundi(distance),465,15,accent)
	if game.notice_seconds>0:
		draw_rect(Rect2(24,166,520,34),dark)
		fit(Vector2(43,190),game.save_notice,486,17,accent)
	var prompt:String=game.prompt()
	if game.touch:
		var k:String=game.prefs.letters
		for i in [4,5,8,9]:
			var action:String={4:game.campaign.tr2("Acción","Acció"),5:"Local",8:"Taller",9:game.campaign.tr2("Garaje","Garatge")}[i]
			for suffix in [" / Y"," / Arriba mando"," / RB"," / B"]:
				prompt=prompt.replace(k[i]+suffix,action)
		if game.campaign.rival.visible and not game.driving and prompt.begins_with("Q "):
			prompt=game.campaign.tr2("Golpe   ·   Disparo   ·   Cubrir","Cop   ·   Tret   ·   Cobrir")
		prompt=prompt.replace("J ·","TEL ·").replace("con J","con TEL").replace("amb J","amb TEL")
	if not prompt.is_empty():
		var w:=minf(600,font.get_string_size(prompt,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+32)
		var left:=(size.x-w)*0.5
		draw_rect(Rect2(left,size.y-157,w,41),dark)
		fit(Vector2(left+16,size.y-130),prompt,w-32,20,accent)
	if game.driving:instruments(dark,accent)
	if not game.touch:
		var k:String=game.prefs.letters
		var hint:String=k.substr(0,4)+"   ·   "+k[4]+" "+game.campaign.tr2("Acción","Acció")+"   ·   "+k[6]+" "+game.campaign.tr2("Cámara","Càmera")+"   ·   P Pausa   ·   J "+game.campaign.tr2("Teléfono","Telèfon")
		draw_rect(Rect2(24,size.y-54,546,36),dark)
		fit(Vector2(38,size.y-30),hint,520,16)
	for pair in [[game.SHOP,"T"],[game.GARAGE,"G"]]:
		var at:=map_point(Vector2(pair[0].x,pair[0].z))
		if not c.grow(-8).has_point(at) or at.x>c.end.x-32:continue
		draw_line(at,at+Vector2(12,0),Color("69ffce"),1.5)
		line_text(at+Vector2(14,5),pair[1],14,Color("69ffce"))
	if game.driving:
		var wear:Vector4i=game.condition.parts(game.car)
		if wear!=Vector4i.ZERO:
			draw_rect(Rect2(548,141,440,38),dark)
			for i in 4:
				var gauge:=Vector2(560+107*i,161)
				line_text(gauge,["Motor","Direcció" if game.campaign.ca else "Dirección","Frens" if game.campaign.ca else "Frenos","Grip"][i],13)
				draw_rect(Rect2(gauge+Vector2(0,5),Vector2(88,5)),Color("35444d"))
				draw_rect(Rect2(gauge+Vector2(0,5),Vector2(0.88*(100-wear[i]),5)),Color("f98862") if wear[i]>50 else Color("70dbba"))
	var police=game.patrol
	if police.level:
		
		if police.backup.visible:map_dot(police.backup.position,4,Color("69aaff"))
		var alert:=Color("ff806c")
		map_dot(police.position,5,alert)
		draw_rect(Rect2(24,207,520,59),dark)
		line_text(Vector2(43,232),"POLICÍA   %d / 5   ·   %s   ·   %d m"%[police.level,("Salida %ds"%ceili(police.response) if police.response>0 else ("Patrulla" if police.sight else "Buscando")),police.gap],18,alert)
		draw_rect(Rect2(43,245,478,6),Color("425260"))
		draw_rect(Rect2(43,245,478*(police.close_time/1.8 if police.close_time>0 else police.clear_time/(1.5+0.36*(police.level-1))),6),alert if police.close_time>0 else Color("69ffce"))

	if game.campaign.mode==3 and game.sim.d.kind:
		if game.sim.active(2):game.sim.road.reflect(self)
		if not game.patrol.level:
			draw_rect(Rect2(24,212,502,38),dark)
			fit(Vector2(43,237),game.sim.status(),464,17,Color("80e1cc"))
	var cpn=game.campaign
	draw_rect(Rect2(24,277,242,56),dark)
	line_text(Vector2(36,298),"HP %d  ·  Kit %d  ·  Mun. %d"%[cpn.health,cpn.kits,cpn.ammo],15)
	draw_rect(Rect2(36,305,cpn.health*2.1,6),Color("e37964"))
	draw_rect(Rect2(36,317,cpn.energy*2.1,5),Color("70e3c3"))
	if game.scenery.incident.visible:
		var event:Vector3=game.scenery.incident.position
		map_dot(event,4,Color("ffa336"))
	if cpn.rival.visible and game.active_position().distance_to(cpn.rival.position)<25:
		draw_rect(Rect2(24,381,344,52),dark)
		line_text(Vector2(38,404),cpn.CREWS[cpn.faction]+"   /   "+("2" if cpn.wing.visible else "1"),18,Color("ffb38b"))
		var connected:bool=cpn.reload_time>0.22
		draw_rect(Rect2(38,414,cpn.enemy_hp*3,6),accent if connected else Color("e37964"))
		if cpn.warning:
			line_text(Vector2(230,404),cpn.tr2("¡Cúbrete!","Cobreix-te!") if not cpn.cover else cpn.tr2("A cubierto","A cobert"),16,accent)
	if cpn.active():
		draw_rect(Rect2(24,341,410,35),dark)
		fit(Vector2(38,365),cpn.title(),380,17,accent)
	if cpn.line_time>0:
		draw_rect(Rect2(305,482,590,74),dark)
		draw_multiline_string(font,Vector2(318,503),cpn.lines,HORIZONTAL_ALIGNMENT_LEFT,564,16,3,accent)

func prepare_map()->void:
	if not streets:
		var raster:=Image.create(ATLAS,ATLAS,false,Image.FORMAT_RGBA8)
		var ink:=Color("798e96")
		for r in game.city.data.roads:
			var start:=atlas_point(Vector2(r[0][0],r[0][1]))
			var end:=atlas_point(Vector2(r[1][0],r[1][1]))
			var steps:=maxi(1,ceili(start.distance_to(end)))
			for n in steps+1:
				var pixel:=Vector2i(start.lerp(end,float(n)/steps).round())
				if pixel.x>0 and pixel.y>0 and pixel.x<ATLAS-1 and pixel.y<ATLAS-1:
					raster.fill_rect(Rect2i(pixel-Vector2i.ONE,Vector2i(3,3)),ink)
		streets=ImageTexture.create_from_image(raster)

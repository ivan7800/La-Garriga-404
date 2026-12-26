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
func map_point(p:Vector2)->Vector2:
	var b: Array=game.city.bounds
	return map_origin+Vector2((p.x-b[0])/(b[1]-b[0]),(p.y-b[2])/(b[3]-b[2]))*map_size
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
	draw_rect(Rect2(24,25,520,134),dark);draw_rect(Rect2(24,25,4,134),accent)
	line_text(Vector2(43,51),"LA GARRIGA  /  VICE 404",21,accent)
	if game.show_fps:
		line_text(Vector2(423,137),"%d FPS"%Engine.get_frames_per_second(),16,accent)
		draw_rect(Rect2(560,25,380,42),dark)
		line_text(Vector2(578,53),report if report!="" else "%d / 60 s"%int(frame_sum/1000),17,accent)
	line_text(Vector2(343,50),game.climate.status(),15)
	line_text(Vector2(43,82),game.objective(),20)
	line_text(Vector2(43,109),game.street,17,Color("b6c5c6"))
	line_text(Vector2(43,138),"CR %d  ·  %s"%[game.campaign.money(),"CONDUCCIÓN" if game.driving else "A PIE"],18)
	if game.driving:
		var score_box:=Rect2(size.x*0.5-116,25,232,58)
		draw_rect(score_box,dark)
		draw_rect(Rect2(score_box.position,Vector2(4,score_box.size.y)),accent)
		line_text(score_box.position+Vector2(17,23),"PUNTOS DE CARRERA",13,Color("b6c5c6"))
		line_text(score_box.position+Vector2(17,48),"%06d"%game.arcade_score,22,accent)
		if game.arcade_notice_time>0.0:
			var popup_width:=font.get_string_size(game.arcade_notice,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+32
			var popup:=Rect2((size.x-popup_width)*0.5,91,popup_width,38)
			draw_rect(popup,dark)
			line_text(popup.position+Vector2(16,26),game.arcade_notice,20,accent)
	draw_rect(Rect2(map_origin-Vector2(7,7),map_size+Vector2(14,32)),dark)
	if not streets:
		var raster:=Image.create(int(map_size.x),int(map_size.y),false,Image.FORMAT_RGBA8)
		var ink:=Color("798e96")
		for r in game.city.data.roads:
			var start:=map_point(Vector2(r[0][0],r[0][1]))-map_origin
			var end:=map_point(Vector2(r[1][0],r[1][1]))-map_origin
			var steps:=maxi(1,ceili(start.distance_to(end)))
			for n in steps+1:
				var pixel:=Vector2i(start.lerp(end,float(n)/steps).round())
				if Rect2i(Vector2i.ZERO,raster.get_size()).has_point(pixel):raster.set_pixelv(pixel,ink)
		streets=ImageTexture.create_from_image(raster)
	draw_texture(streets,map_origin)
	if game.guide.size()>1:
		var route:=PackedVector2Array()
		for q in game.guide:route.append(map_point(Vector2(q.x,q.z)))
		draw_polyline(route,accent,2.4)
	var b: Array=game.city.bounds;var c:=Rect2(map_origin,map_size);draw_rect(c,Color("7a897d"),false,1)
	var pos:Vector3=game.active_position() if game.venues.inside<0 else game.venues.last;var p:=map_point(Vector2(pos.x,pos.z));var car:Vector3=game.car.position
	draw_circle(map_point(Vector2(car.x,car.z)),3.6,Color("6dc0ed"))
	for i in 3:
		var site:Vector3=game.venues.SITES[i]
		var at:=map_point(Vector2(site.x,site.z))
		draw_circle(at,3.8,Color("63ebc6"))
		line_text(at+Vector2(7,5),["R3","Riu","Gas"][i],13)
	if game.has_target():
		var target:Vector3=game.target_position();draw_circle(map_point(Vector2(target.x,target.z)),5.2,accent)
	draw_circle(p,4.0,Color.WHITE)
	var heading:float=game.car.rotation.y if game.driving else game.character.rotation.y
	draw_line(p,p+Vector2(-sin(heading),-cos(heading))*11,Color.WHITE,2.0,true)
	line_text(map_origin+Vector2(2,252),"Norte   ·   © OpenStreetMap",14,Color("d4d7d0"))
	if game.notice_seconds>0:
		draw_rect(Rect2(24,166,520,34),dark)
		line_text(Vector2(43,190),game.save_notice,17,accent)
	var prompt:String=game.prompt()
	if not prompt.is_empty():
		var w:=font.get_string_size(prompt,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+32
		draw_rect(Rect2((size.x-w)*0.5,size.y-114,w,41),dark);line_text(Vector2((size.x-w)*0.5+16,size.y-87),prompt,20,accent)
	if game.driving:
		draw_rect(Rect2(size.x-214,size.y-127,185,92),dark)
		line_text(Vector2(size.x-194,size.y-79),"%03d"%int(absf(game.car_speed)*3.6),39)
		line_text(Vector2(size.x-196,size.y-50),"Fuel %d%%"%game.venues.fuel,14)
		line_text(Vector2(size.x-105,size.y-50),"km/h",16,accent)
	if not game.touch:
		draw_rect(Rect2(18,size.y-52,986,34),dark)
		line_text(Vector2(30,size.y-29),"%s / mando · %s entrar/salir · %s taller · %s garaje · %s comercio · %s volver · Espacio salto/freno · %s cámara · P pausa · J teléfono"%[game.prefs.letters.substr(0,4),game.prefs.letters[4],game.prefs.letters[8],game.prefs.letters[9],game.prefs.letters[5],game.prefs.letters[7],game.prefs.letters[6]],16)
	for pair in [[game.SHOP,"T"],[game.GARAGE,"G"]]:
		var at:=map_point(Vector2(pair[0].x,pair[0].z))
		draw_line(at,at+Vector2(12,0),Color("69ffce"),1.5)
		line_text(at+Vector2(14,5),pair[1],14,Color("69ffce"))
	if game.driving:
		draw_rect(Rect2(size.x-214,size.y-164,185,34),dark)
		line_text(Vector2(size.x-201,size.y-141),"%s  ·  Daño %d%%"%["RS" if game.car==game.red else ("GT" if game.car==game.blue else "Urbano"),game.car.get_meta("damage")],16,accent)
		var wear:Vector4i=game.condition.parts(game.car)
		if wear!=Vector4i.ZERO:
			draw_rect(Rect2(size.x-214,size.y-238,185,72),dark)
			for i in 4:
				var gauge:=Vector2(size.x-205,size.y-225+16*i)
				line_text(gauge,["Motor","Direcció" if game.campaign.ca else "Dirección","Frens" if game.campaign.ca else "Frenos","Grip"][i],13)
				draw_rect(Rect2(gauge+Vector2(76,-9),Vector2(88,7)),Color("35444d"))
				draw_rect(Rect2(gauge+Vector2(76,-9),Vector2(0.88*(100-wear[i]),7)),Color("f98862") if wear[i]>50 else Color("70dbba"))
	var police=game.patrol
	if police.level:
		
		if police.backup.visible:draw_circle(map_point(Vector2(police.backup.position.x,police.backup.position.z)),4,Color("69aaff"))
		var alert:=Color("ff806c")
		draw_circle(map_point(Vector2(police.position.x,police.position.z)),5,alert)
		draw_rect(Rect2(24,207,520,59),dark)
		line_text(Vector2(43,232),"POLICÍA   %d / 5   ·   %s   ·   %d m"%[police.level,("Salida %ds"%ceili(police.response) if police.response>0 else ("Patrulla" if police.sight else "Buscando")),police.gap],18,alert)
		draw_rect(Rect2(43,245,478,6),Color("425260"))
		draw_rect(Rect2(43,245,478*(police.close_time/1.8 if police.close_time>0 else police.clear_time/(1.5+0.36*(police.level-1))),6),alert if police.close_time>0 else Color("69ffce"))

	var cpn=game.campaign
	draw_rect(Rect2(24,277,242,56),dark)
	line_text(Vector2(36,298),"HP %d  ·  Kit %d  ·  Mun. %d"%[cpn.health,cpn.kits,cpn.ammo],15)
	draw_rect(Rect2(36,305,cpn.health*2.1,6),Color("e37964"))
	draw_rect(Rect2(36,317,cpn.energy*2.1,5),Color("70e3c3"))
	if game.scenery.incident.visible:
		var event:Vector3=game.scenery.incident.position
		draw_circle(map_point(Vector2(event.x,event.z)),4,Color("ffa336"))
	if cpn.rival.visible and game.active_position().distance_to(cpn.rival.position)<25:
		draw_rect(Rect2(24,381,344,52),dark)
		line_text(Vector2(38,404),cpn.CREWS[cpn.faction]+"   /   "+("2" if cpn.wing.visible else "1"),18,Color("ffb38b"))
		var connected:bool=cpn.reload_time>0.22
		draw_rect(Rect2(38,414,cpn.enemy_hp*3,6),accent if connected else Color("e37964"))
		if cpn.warning:
			line_text(Vector2(230,404),cpn.tr2("¡Cúbrete!","Cobreix-te!") if not cpn.cover else cpn.tr2("A cubierto","A cobert"),16,accent)
	if cpn.active():
		draw_rect(Rect2(24,341,410,35),dark)
		line_text(Vector2(38,365),cpn.title(),17,accent)
	if cpn.line_time>0:
		draw_rect(Rect2(125,504,1030,52),dark)
		line_text(Vector2(146,537),cpn.lines,17,accent)

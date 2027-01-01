extends Node
## A small, reusable offline FM player. No network calls.
## Stable indices preserve the preferences of the six legacy stations.
const STATIONS:Array[Array]=[
	["90.2","Rock Congost","rock","Asfalt Calent"],
	["103.6","Dark Signal / Fosca","dark","Freqüència de Boira"],
	["104.8","Country Road / Carretera 17","country","Camí dels Pins"],
	["97.3","Electric Night / Vapor","electric","Línia Verda"],
	["95.8","Urban 404 / Batec","urban","Pas del Pont"],
	["99.1","Mediterrània / La Doma","med","Sol a la Doma"],
	["88.4","Retro 404","retro","Passeig de Nit"],
	["91.7","Vallès FM","indie","Carrers de Llum"],
	["93.5","Midnight Jazz","jazz","Cafè del Congost"],
	["101.4","Classic Gold","classic","Clariana"],
	["106.2","Chill 404","chill","Llums de Pluja"],
	["107.7","Ràdio La Garriga 404","local","Butlletí del Vallès"]
]
const SECOND_TITLES:=["Kilòmetre Zero","Ombra del Congost","La carretera de les vinyes","Circular Nord","Entre blocs","Finestra al Vallès","Neó a la C-17","Diumenge a l'estació","Última taula","Bosc de llum","Sota els til·lers"]
const FADE:=0.55
const MAX_PERSONAL:=100
var station:=0
var primary:AudioStreamPlayer
var secondary:AudioStreamPlayer
var rng:=RandomNumberGenerator.new()
var playlist:Array[Dictionary]=[]
var last_track:={}
var remaining:Dictionary={}
var active_track:={}
var fade:=1.0
var gain:=0.0
var retiring:=false
var enabled:=false
var signal_gain:=1.0
var no_tracks:=false
signal track_changed
func _ready()->void:
	primary=AudioStreamPlayer.new()
	secondary=AudioStreamPlayer.new()
	for p in [primary,secondary]:
		add_child(p)
		p.volume_db=-80
	primary.finished.connect(on_finished.bind(primary))
	secondary.finished.connect(on_finished.bind(secondary))
	rng.randomize()
	playlist=tracks(station)
func name_for(i:int)->String:return STATIONS[clampi(i,0,STATIONS.size()-1)][1]
func title()->String:return str(active_track.get("title",""))
func credit()->String:return str(active_track.get("credit",""))
func paths(id:int)->String:return "user://radio/"+STATIONS[id][2]
func tracks(id:int)->Array[Dictionary]:
	var list:Array[Dictionary]=[]
	if id<0 or id>=STATIONS.size():return list
	var row:=STATIONS[id]
	# Embedded original assets. ResourceLoader resolves .ogg imports in exports.
	var builtin:="res://radio/"+str(row[2])+".ogg"
	if ResourceLoader.exists(builtin):
		list.append({"path":builtin,"title":row[3],"credit":"404 Studio · locució fictícia bilingüe" if id==11 else "404 Studio · audio original generado para el juego","personal":false})
	if id<11:
		var second:="res://radio/"+str(row[2])+"-02.ogg"
		if ResourceLoader.exists(second):
			list.append({"path":second,"title":SECOND_TITLES[id],"credit":"404 Studio · audio original generado para el juego","personal":false})
	if id==11:
		if ResourceLoader.exists("res://radio/local-bulletin.ogg"):
			list.append({"path":"res://radio/local-bulletin.ogg","title":"Butlletí: vida al Vallès","credit":"404 Studio · locució fictícia bilingüe","personal":false})
		if ResourceLoader.exists("res://radio/med.ogg"):
			list.append({"path":"res://radio/med.ogg","title":"Sol a la Doma · Ràdio local","credit":"404 Studio · música original","personal":false})
		if ResourceLoader.exists("res://radio/med-02.ogg"):
			list.append({"path":"res://radio/med-02.ogg","title":"Finestra al Vallès · Ràdio local","credit":"404 Studio · música original","personal":false})

	if not OS.has_feature("web"):
		var folder:=paths(id)
		if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(folder)):return list
		for file in DirAccess.get_files_at(folder):
			if list.size()>=MAX_PERSONAL:break
			if file.get_extension().to_lower()!="ogg":continue
			list.append({"path":folder.path_join(file),"title":file.get_basename(),"credit":"Biblioteca personal · uso local","personal":true})
	return list
func create_folders()->bool:
	if OS.has_feature("web"):return false
	for i in STATIONS.size():
		if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(paths(i)))!=OK:return false
	return true
func audio_file(item:Dictionary)->AudioStream:
	if item.personal:return AudioStreamOggVorbis.load_from_file(item.path)
	return ResourceLoader.load(item.path,"AudioStream",ResourceLoader.CACHE_MODE_IGNORE) as AudioStream
func choose_item()->Dictionary:
	var previous:String=str(last_track.get(station,""))
	var pool:Array=remaining.get(station,[])
	# One complete shuffled cycle before repeating. The first entry in a new
	# cycle cannot equal the previous track when alternatives are available.
	pool=pool.filter(func(path):return playlist.any(func(row):return row.path==path))
	if pool.is_empty():
		for row in playlist:pool.append(row.path)
	remaining[station]=pool
	var attempted:Dictionary={}
	for cycle in 2:
		while not pool.is_empty():
			var options:=pool.filter(func(path):return path!=previous)
			if options.is_empty():options=pool.duplicate()
			var path:String=options[rng.randi_range(0,options.size()-1)]
			pool.erase(path)
			attempted[path]=true
			var matches:=playlist.filter(func(row):return row.path==path)
			if matches.is_empty():continue
			var item:Dictionary=matches[0]
			var stream:=audio_file(item)
			if stream==null:continue
			item=item.duplicate()
			item["stream"]=stream
			return item
		# A broken personal file must not silence an otherwise playable station.
		for row in playlist:
			if not attempted.has(row.path):pool.append(row.path)
	return {}
func tune(id:int,play_now:=false)->void:
	id=clampi(id,0,STATIONS.size()-1)
	if id==station and not active_track.is_empty():
		if play_now and not primary.playing:primary.play()
		return
	station=id
	playlist=tracks(id)
	no_tracks=false
	if enabled or play_now:next_track()
	else:
		stop_all()
		active_track={}
		track_changed.emit()
func next_track()->void:
	var item:=choose_item()
	if item.is_empty():
		stop_all()
		no_tracks=true
		active_track={}
		track_changed.emit()
		return
	last_track[station]=item.path
	var old:=primary
	primary=secondary
	secondary=old
	primary.stop()
	primary.stream=item.stream
	primary.volume_db=-80
	primary.stream_paused=false
	primary.play()
	fade=0.0 if secondary.playing else 1.0
	retiring=secondary.playing
	active_track=item.duplicate()
	active_track.erase("stream")
	if OS.has_feature("web"):print("LG404_RADIO_TRACK ",station)
	track_changed.emit()
func on_finished(player:AudioStreamPlayer)->void:
	if player==primary and enabled:next_track()
func tick(dt:float,audible:bool,target_db:float,interference:=false)->void:
	enabled=audible and target_db>-79
	if enabled and not no_tracks:
		if not primary.playing and primary.stream==null:
			next_track()
		if primary.stream!=null and not primary.playing:primary.play()
		primary.stream_paused=false
		if retiring:secondary.stream_paused=false
		# Start the next piece before the previous ends for an actual song-to-song fade.
		if not retiring and primary.playing and primary.stream!=null and playlist.size()>1 and primary.stream.get_length()>FADE*3 and primary.get_playback_position()>=primary.stream.get_length()-FADE:
			next_track()
	var target:=db_to_linear(target_db) if enabled else 0.0
	gain=move_toward(gain,target,dt*maxf(0.2,target)/0.28)
	signal_gain=move_toward(signal_gain,0.28 if interference else 1.0,dt*1.6)
	var factor:=gain*signal_gain
	if retiring:
		fade=minf(1,fade+dt/FADE)
		secondary.volume_db=linear_to_db(maxf(0.0001,factor*(1.0-fade)))
		if fade>=1:
			secondary.stop()
			secondary.stream=null
			retiring=false
	primary.volume_db=linear_to_db(maxf(0.0001,factor*fade))
	if not enabled and gain<=0.0001:
		primary.stream_paused=primary.playing
		if retiring:secondary.stream_paused=secondary.playing
func rescan()->void:
	playlist=tracks(station)
	remaining.erase(station)
	no_tracks=false
func stop_all()->void:
	active_track={}
	enabled=false
	gain=0
	fade=1
	retiring=false
	for p in [primary,secondary]:
		p.stop()
		p.stream=null
		p.volume_db=-80

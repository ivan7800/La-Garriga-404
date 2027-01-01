extends Node
# Original mono loops. Playback pitch follows engine speed.
var impact_player:AudioStreamPlayer
var engine:AudioStreamPlayer
var siren:AudioStreamPlayer
var rain:AudioStreamPlayer
var fm:Node
var music:AudioStreamPlayer:
	get:return fm.primary
var muted:=false
var cups:AudioStreamPlayer
var next_clink:=2.0
var patio_rng:=RandomNumberGenerator.new()
var station:=0
const Radio=preload("res://radio_engine.gd")
func select_station(id:int)->void:
	station=clampi(id,0,Radio.STATIONS.size()-1)
	fm.tune(station)
	
func radio_mix(game:Node3D,dt:float,preview:=false)->void:
	var db:float=-80.0
	if not muted and game.campaign.radio and game.prefs.levels[0]>0:
		if preview or game.driving or game.venues.inside in [0,11,12,13,23,24,25,26,35,36] or game.venues.at_home:db=-11+game.prefs.gain(0)
		elif game.venues.inside<0 and is_instance_valid(game.car):
			var distance:float=game.active_position().distance_to(game.car.position)
			if distance<18:db=-24+game.prefs.gain(0)+linear_to_db(maxf(0.001,1.0-distance/18.0))
	fm.tick(dt,db>-79,db,game.sim.active(3))

func loop(kind:int)->AudioStreamPlayer:
	var clip:=AudioStreamWAV.new()
	var rate:=22050
	var pcm:=PackedByteArray()
	var frames:=6615 if kind==3 else rate
	pcm.resize(frames*2)
	var rng:=RandomNumberGenerator.new()
	rng.seed=404
	for i in frames:
		var t:=TAU*i/float(rate)
		var sample:=0.0
		match kind:
			0:sample=0.44*sin(47*t)+0.23*sin(94*t)+0.13*sin(141*t)+0.07*rng.randf_range(-1,1)
			1:sample=0.47*sin(690*t+148*sin(t))
			2:sample=0.33*rng.randf_range(-1,1)
			3:sample=(0.5*sin(t*(66+45*exp(-t*4)))+0.42*rng.randf_range(-1,1))*exp(-t*3.4)
			4:
				# Two damped, inharmonic ceramic impacts.
				for start in [0.0,0.135]:
					var age:float=i/float(rate)-start
					if age<0:continue
					sample+=(0.32*sin(TAU*1781*age)+0.16*sin(TAU*3290*age))*exp(-age*24)
		pcm.encode_s16(i*2,int(sample*32767))
	clip.format=AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate=rate
	clip.loop_mode=AudioStreamWAV.LOOP_DISABLED if kind>=3 else AudioStreamWAV.LOOP_FORWARD
	clip.loop_end=frames
	clip.data=pcm
	var player:=AudioStreamPlayer.new()
	player.stream=clip
	player.volume_db=-80
	add_child(player)
	if kind<3:player.play()
	return player

func impact(force:float,metal:bool,gain_db:=0.0)->void:
	if muted or gain_db<=-79:return
	impact_player.pitch_scale=0.85 if metal else 1.45
	impact_player.volume_db=clampf(-25+force*0.65+gain_db,-80,-4)
	impact_player.play()

func _ready()->void:
	impact_player=loop(3)
	cups=loop(4)
	engine=loop(0)
	siren=loop(1)
	rain=loop(2)
	fm=Radio.new()
	add_child(fm)

func cafe_sound(game:Node3D,dt:float)->void:
	var street=game.city.avenue
	var pos:Vector3=game.active_position()
	var index:int=street.nearest_cafe(pos,16.0) if street.service>0 and not muted and game.venues.inside<0 and not game.patrol.level else -1
	if index<0 or game.prefs.gain(2)<=-79:
		if cups.playing:cups.stop()
		next_clink=2.0
		return
	var gap:=pos.distance_to(street.cafes[index].position)
	cups.volume_db=-15+game.prefs.gain(2)+linear_to_db(maxf(0.001,1.0-gap/16.0))-(8 if game.driving else 0)
	next_clink-=dt
	if next_clink<=0:
		cups.pitch_scale=patio_rng.randf_range(0.88,1.12)
		cups.play()
		next_clink=patio_rng.randf_range(4,9) if street.service==2 else patio_rng.randf_range(10,21)

func mix(game:Node3D,dt:=0.0)->void:
	cafe_sound(game,dt)
	chime(game)
	radio_mix(game,dt)
	engine.pitch_scale=game.transmission.sound_pitch()
	engine.volume_db=-15+game.prefs.gain(1) if game.driving and not muted and game.vehicle_kind!=6 and game.transmission.powered else -80
	var siren_level:float=-80.0
	if game.patrol.level:siren_level=-11+game.prefs.gain(1)-minf(game.patrol.gap,50)*0.42
	if game.scenery.responder.visible:
		var emergency_gap:float=game.active_position().distance_to(game.scenery.responder.position)
		siren_level=maxf(siren_level,-17+game.prefs.gain(1)-minf(emergency_gap,120)*0.2)
	siren.volume_db=siren_level if not muted else -80
	rain.volume_db=linear_to_db(maxf(0.0001,game.climate.wetness*0.32))+game.prefs.gain(2) if not muted and game.venues.inside<0 else -80

func silence()->void:
	if bell:bell.stop()
	if impact_player:
		impact_player.stop()
		impact_player.stream=null
	fm.stop_all()
	for player in [engine,siren,rain,cups]:
		player.stop()
		player.stream=null
# A short burst of filtered receiver noise. No external sound assets.
func receiver(gain_db:float)->void:
	if muted or gain_db<=-79:return
	var player:=AudioStreamPlayer.new()
	var clip:=AudioStreamWAV.new()
	clip.mix_rate=16000
	clip.format=AudioStreamWAV.FORMAT_16_BITS
	var samples:=PackedByteArray()
	samples.resize(24000)
	var rng:=RandomNumberGenerator.new()
	var previous:=0.0
	for i in 12000:
		var noise:=rng.randf_range(-1,1)
		var envelope:=minf(1.0,i/160.0)*(1.0-i/12000.0)
		if i>3100 and i<4700:envelope*=0.05
		samples.encode_s16(i*2,int((noise-previous)*envelope*9500))
		previous=noise
	clip.data=samples
	player.stream=clip
	player.volume_db=gain_db-12
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

# One original, inharmonic bell strike. Gain follows camera position.
var bell:AudioStreamPlayer3D
var previous_hour:=-1
func chime(game:Node3D)->void:
	var h:=int(game.climate.hour)
	if bell:bell.volume_db=-80 if muted else -7+game.prefs.gain(2)
	if previous_hour==h:return
	var previous:=previous_hour
	previous_hour=h
	if previous<0 or muted or h<8 or h>21 or game.sim.active(3) or game.climate.hour-h>0.03:return
	if game.active_position().distance_to(Vector3(-109,0,-219))>225:return
	if not bell:
		bell=AudioStreamPlayer3D.new()
		game.add_child(bell)
		bell.position=Vector3(-109,17,-219)
		bell.max_distance=225
		bell.unit_size=43
		var pcm:=PackedByteArray()
		pcm.resize(66150)
		for i in 33075:
			var sec:=i/11025.0
			var wave:=sin(sec*TAU*324)+0.49*sin(sec*TAU*664.5)+0.24*sin(sec*TAU*886.2)*exp(-sec*2)
			pcm.encode_s16(i*2,roundi(wave*15700*exp(-sec*2.1)*minf(1,sec*180)))
		var clip:=AudioStreamWAV.new()
		clip.format=AudioStreamWAV.FORMAT_16_BITS
		clip.mix_rate=11025
		clip.data=pcm
		bell.stream=clip
	bell.volume_db=-7+game.prefs.gain(2)
	bell.play()

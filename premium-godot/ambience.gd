extends Node
# Original mono loops. Playback pitch follows engine speed.
var engine:AudioStreamPlayer
var siren:AudioStreamPlayer
var rain:AudioStreamPlayer
var muted:=false

func loop(kind:int)->AudioStreamPlayer:
	var clip:=AudioStreamWAV.new()
	var rate:=22050
	var pcm:=PackedByteArray()
	pcm.resize(rate*2)
	var rng:=RandomNumberGenerator.new()
	rng.seed=404
	for i in rate:
		var t:=TAU*i/float(rate)
		var sample:=0.0
		match kind:
			0:sample=0.44*sin(47*t)+0.23*sin(94*t)+0.13*sin(141*t)+0.07*rng.randf_range(-1,1)
			1:sample=0.47*sin(690*t+148*sin(t))
			2:sample=0.33*rng.randf_range(-1,1)
		pcm.encode_s16(i*2,int(sample*32767))
	clip.format=AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate=rate
	clip.loop_mode=AudioStreamWAV.LOOP_FORWARD
	clip.loop_end=rate
	clip.data=pcm
	var player:=AudioStreamPlayer.new()
	player.stream=clip
	player.volume_db=-80
	add_child(player)
	player.play()
	return player

func _ready()->void:
	engine=loop(0)
	siren=loop(1)
	rain=loop(2)

func mix(game:Node3D)->void:
	engine.pitch_scale=0.82+absf(game.car_speed)*0.115
	engine.volume_db=-15 if game.driving and not muted else -80
	siren.volume_db=-11-minf(game.patrol.gap,50)*0.42 if game.patrol.level and not muted else -80
	rain.volume_db=linear_to_db(maxf(0.0001,game.climate.wetness*0.32)) if not muted and game.venues.inside<0 else -80

func silence()->void:
	for player in [engine,siren,rain]:
		player.stop()
		player.stream=null

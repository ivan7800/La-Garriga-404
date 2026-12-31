extends RefCounted

const ACTIONS:=["forward","back","left","right","interact","visit","camera","reset","repair","swap","strike","fire","cover","heal"]
const DEFAULT:="WSADEHCRFGQTZB"
const ES:=["Avanzar","Retroceder","Izquierda","Derecha","Interactuar","Visitar","Cámara","Recuperar","Reparar","Garaje","Golpear","Disparar","Cubrirse","Curarse"]
const CA:=["Avançar","Retrocedir","Esquerra","Dreta","Interactuar","Visitar","Càmera","Recuperar","Reparar","Garatge","Colpejar","Disparar","Cobrir-se","Curar-se"]
var letters:=DEFAULT
var render_profile:=-1
var adaptive:=false
var contrast:=false
var calm:=false
var auto_run:=false
var invert:=false
var levels:=[4,4,4]

func apply()->void:
	for i in ACTIONS.size():
		var action:String=ACTIONS[i]
		for ev in InputMap.action_get_events(action):
			if ev is InputEventKey and ev.physical_keycode>=KEY_A and ev.physical_keycode<=KEY_Z:
				InputMap.action_erase_event(action,ev)
		var primary:=InputEventKey.new()
		primary.physical_keycode=letters.unicode_at(i) as Key
		InputMap.action_add_event(action,primary)

func bind_key(index:int,code:int)->bool:
	if index<0 or index>=ACTIONS.size() or code<KEY_A or code>KEY_Z or String.chr(code) in "JPM":return false
	var other:=letters.find(String.chr(code))
	if other>=0:letters[other]=letters[index]
	letters[index]=String.chr(code)
	apply()
	return true

func snapshot()->Dictionary:
	return {"render_profile":render_profile,"adaptive":adaptive,"letters":letters,"contrast":contrast,"calm":calm,"auto_run":auto_run,"invert":invert,"levels":levels.duplicate()}

func restore(data:Variant)->void:
	var values:Dictionary=data if data is Dictionary else {}
	letters=DEFAULT
	var raw:Variant=values.get("letters")
	if raw is String and raw.length()==DEFAULT.length():
		var seen:="JPM"
		var valid:=true
		for ch in raw:
			if ch in seen or ch<"A" or ch>"Z":valid=false
			seen+=ch
		if valid:letters=raw
	var preset=values.get("render_profile",-1)
	render_profile=preset if preset is int and preset>=0 and preset<preload("res://scaling.gd").NAMES.size() else -1
	for key in ["adaptive","contrast","calm","auto_run","invert"]:
		set(key,values.get(key) is bool and values[key])
	var volumes:Variant=values.get("levels")
	for i in 3:
		levels[i]=clampi(volumes[i],0,4) if volumes is Array and volumes.size()==3 and volumes[i] is int else 4
	apply()

func vertical()->float:return -1.0 if invert else 1.0
func gain(bus:int)->float:return linear_to_db(maxf(0.0001,levels[bus]*0.25))

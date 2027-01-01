extends RefCounted
## Deterministic automatic gearbox and tachometer for the existing arcade model.
## Manual gear limits/stall remain owned by road_sim. The campaign keeps its
## old acceleration. Driving mode receives a brief torque interruption.
const FRACTIONS:=[0.25,0.44,0.64,0.84,1.04]
const IDLE:=850.0
const REDLINE:=6500.0
var gear:=1
var rpm:=IDLE
var shifting:=0.0
var direction:=0
var current_id:=-1
var label:="N"
var powered:=true
var shifts:=0
func reset()->void:
	gear=1
	rpm=IDLE
	shifting=0.0
	direction=0
	current_id=-1
	label="N"
	powered=true
func update(dt:float,speed:float,throttle:float,top:float,manual_gear:int,clutch:bool,stalled:bool,kind:int,id:int)->void:
	top=maxf(top,6.0)
	dt=clampf(dt,0,0.2)
	shifting=maxf(0,shifting-dt)
	powered=kind!=6 and not stalled
	if kind==6:
		label="BICI"
		rpm=0
		current_id=id
		return
	if current_id!=id:
		gear=1
		shifting=0
		rpm=IDLE
		current_id=id
		while gear<5 and absf(speed)>top*FRACTIONS[gear-1]*0.92:gear+=1
	direction=-1 if speed< -0.15 or (absf(speed)<0.15 and throttle< -0.05) else (1 if speed>0.15 or throttle>0.05 else 0)
	if stalled:
		rpm=move_toward(rpm,0,dt*9000)
		label="N"
		return
	if manual_gear>0:
		gear=clampi(manual_gear,1,5)
		shifting=0
	elif direction==1 and shifting<=0:
		var old:=gear
		var pedal:=maxf(0,throttle)
		var upper:float=top*FRACTIONS[gear-1]*(0.72+0.22*pedal)
		var lower:float=top*FRACTIONS[maxi(0,gear-2)]*(0.62+0.09*pedal)
		if gear<5 and absf(speed)>upper:gear+=1
		elif gear>1 and absf(speed)<lower:gear-=1
		if old!=gear:
			shifts+=1
			shifting=0.18
	elif direction==0:gear=1
	var gear_limit:float=top*FRACTIONS[gear-1]
	if manual_gear>0:gear_limit=[5.4,10.5,15.7,21.5,45.0][gear-1]
	if direction<0:gear_limit=6.0
	var engine_target:=clampf(IDLE+absf(speed)/maxf(1,gear_limit)*(REDLINE-IDLE)+maxf(0,absf(throttle))*250,IDLE,REDLINE)
	if clutch:engine_target=IDLE+(REDLINE-IDLE)*absf(throttle)*0.82
	if shifting>0:engine_target*=0.94
	rpm=move_toward(rpm,engine_target,dt*8500.0)
	label="N" if clutch or direction==0 else ("R" if direction<0 else (("M" if manual_gear>0 else "D")+str(gear)))
func drive_factor()->float:
	return 0.67+0.33*(1.0-shifting/0.18) if shifting>0 else 1.0
func normalized_rpm()->float:return clampf(rpm/REDLINE,0,1)
func sound_pitch()->float:return 0.72+rpm/2850.0

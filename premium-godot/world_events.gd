extends RefCounted
# Small deterministic agenda for the existing village. No real-world news,
# remote service or additional clock. Event identity is derived from save day.
const EVENTS:Array[Array]=[
	["Mercado del sábado","Mercat de dissabte",35,7,15,0],
	["Lecturas del domingo","Lectures de diumenge",15,10,13,0],
	["Jornada gastronómica","Jornada gastronòmica",5,12,16,9],
	["Cineclub del barrio","Cineclub del barri",17,17,23,0]
]
static func plan(day:int)->Array:
	var weekday:=posmod(day-1,7)
	if weekday==5:return EVENTS[0]
	if weekday==6:return EVENTS[1]
	if day%5==0:return EVENTS[2]
	return EVENTS[3]
static func active(day:int,hour:float)->bool:
	var event:=plan(day)
	return hour>=event[3] and hour<event[4]
static func name_for(day:int,ca:bool)->String:
	return plan(day)[int(ca)]
static func status(day:int,hour:float,ca:bool)->String:
	var event:=plan(day)
	var state:=("Ara" if ca else "Ahora") if active(day,hour) else (("Avui" if ca else "Hoy") if hour<event[3] else ("Tancat" if ca else "Cerrado"))
	return "%s · %s · %02d–%02d h"%[state,event[int(ca)],event[3],event[4]]

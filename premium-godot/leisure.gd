extends Control
# A silent local film and a two-axis timing game. Both run in the paused UI.
var movie:=false
var ca:=false
var elapsed:=0.0
var cursor:=Vector2.ZERO
var locked:=false
var shots:=PackedVector2Array()
var score:=0
const CENTER:=Vector2(350,183)
const CREAM:=Color("fff0d0")
const INK:=Color("11232b")
func _process(dt:float)->void:
	elapsed+=dt
	if not locked:cursor.x=sin(elapsed*2.7)*156
	cursor.y=sin(elapsed*3.4)*156
	queue_redraw()
func aim()->void:
	if shots.size()==3:
		shots.clear()
		score=0
	elif locked:
		shots.append(cursor)
		var r:=cursor.length()
		score+=50 if r<14 else (25 if r<38 else (10 if r<88 else (5 if r<145 else 0)))
		locked=false
	else:locked=true
func _draw()->void:
	draw_rect(Rect2(0,0,700,400),INK)
	if movie:
		film()
		return
	for i in 20:
		var a:=TAU*i/20
		draw_colored_polygon(PackedVector2Array([CENTER,CENTER+Vector2.RIGHT.rotated(a)*146,CENTER+Vector2.RIGHT.rotated(a+TAU/20)*146]),CREAM if i%2 else Color("334558"))
	for r in [88,139]:draw_arc(CENTER,r,0,TAU,90,Color("d94634"),9,true)
	draw_circle(CENTER,38,Color("278679"))
	draw_circle(CENTER,14,Color("cc4638"))
	for p in shots:
		draw_circle(CENTER+p,7,INK)
		draw_circle(CENTER+p,4,Color("ffcc55"))
	if shots.size()<3:
		draw_line(CENTER+Vector2(cursor.x,-163),CENTER+Vector2(cursor.x,163),Color("ebb655"),3)
		if locked:draw_line(CENTER+Vector2(-163,cursor.y),CENTER+Vector2(163,cursor.y),Color("82ffea"),3)
	draw_string(ThemeDB.fallback_font,Vector2(18,43),"%d / 3"%shots.size(),HORIZONTAL_ALIGNMENT_LEFT,-1,22,CREAM)
	draw_string(ThemeDB.fallback_font,Vector2(559,43),"%d pts"%score,HORIZONTAL_ALIGNMENT_LEFT,-1,23,CREAM)
	var caption:=("Repetir" if not ca else "Repeteix") if shots.size()==3 else ("Y" if locked else "X")
	draw_string(ThemeDB.fallback_font,Vector2(0,377),caption,HORIZONTAL_ALIGNMENT_CENTER,700,24,CREAM)
func film()->void:
	var u:=minf(elapsed/22,1)
	var dusk:=smoothstep(0,0.68,u)
	draw_rect(Rect2(0,0,700,395),Color("eb9972").lerp(Color("16253f"),dusk))
	draw_circle(Vector2(496,65+u*194),38,Color("ffe09b"))
	for j in 3:
		var ridge:=PackedVector2Array([Vector2(0,395)])
		for i in 71:
			var x:=10.0*i
			var a:=x+u*74*(1+j)
			ridge.append(Vector2(x,137+j*54+sin(a*0.015)*25+cos(a*0.04)*8+cos(a*0.074)*3))
		ridge.append(Vector2(700,395))
		draw_colored_polygon(ridge,Color("805673").lerp(INK,0.35*j+dusk*0.22))
	for i in 15:
		var x:=fposmod(i*57-u*180,855)-55
		var h:=34.0+(i*29)%65
		draw_rect(Rect2(x,301-h,55,h),INK)
		for j in 3:draw_rect(Rect2(x+8+j*14,310-h,7,10),CREAM if i%3 and dusk>0.38 else Color("3b5055"))
	draw_rect(Rect2(0,292,700,105),Color("0c1722"))
	for i in 4:
		var x:float=970-u*2020+i*144
		if x>700 or x< -142:continue
		draw_rect(Rect2(x,256,140,38),Color("f1d0af"))
		draw_rect(Rect2(x,280,140,7),Color("bb4636"))
		for j in 7:draw_rect(Rect2(x+7+j*18,260,14,15),Color("ffb748") if i!=2 else INK)
	var lines:=["L’últim llum del Vallès","A cada vagó, una casa.","A la casa buida, un nom.","El teu."] if ca else ["La última luz del Vallès","En cada vagón, una casa.","En la casa vacía, un nombre.","El tuyo."]
	draw_string(ThemeDB.fallback_font,Vector2(0,351),lines[mini(3,int(u*4))],HORIZONTAL_ALIGNMENT_CENTER,700,26,CREAM)

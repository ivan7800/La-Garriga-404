extends RefCounted
# Optional paid practical exercises. Only the original job settlement commits XP and pay.
const KIND:=[0,1,2,3,3,4,1,4,2,2,4,4,0,1,1,1,0,3,0,0]
const UNIT:=["Patrulla","Bombers","Guardia","Taxi","Bus","Reparto","Taller","Carga","Sala","Cocina","Stock","Caja","Catastro","Riego","Luz","SAI","Ronda","Grúa","Radio","Archivo"]
var g:Node3D
var role:=-1
var target:=[]
var value:=0
var step:=0
var errors:=0
var solved:=false
var marker:ColorRect
var start_ms:=0
var options:=[]
var rng:=RandomNumberGenerator.new()
func t(a:String,b:String)->String:return g.campaign.tr2(a,b)
func start()->void:
	if not g.sim.d.step or not g.sim.at_office():return
	role=g.sim.d.career-1
	solved=false
	value=0
	step=0
	errors=0
	target=[]
	options=[]
	rng.seed=g.sim.d.day*173+role*433
	match KIND[role]:
		0:
			for i in 4:options.append(rng.randi_range(10,98))
			target=options.duplicate()
			var bad:=rng.randi_range(0,3)
			target[bad]+=1
		1:
			value=rng.randi_range(1,7)
			target=[0]
		2:
			for i in 4:target.append(rng.randi_range(0,2))
		3:target=[rng.randi_range(25,75),rng.randi_range(25,75)]
		4:
			options=[3,5,7]
			target=[rng.randi_range(12,21)]
	start_ms=Time.get_ticks_msec()
	g.menu.open("practice")
func pointer()->int:return roundi(100*pingpong((Time.get_ticks_msec()-start_ms)*0.00072,1))
func animate()->void:
	if is_instance_valid(marker):marker.position.x=498+pointer()*5
func action(i:int)->void:
	if solved or role<0 or g.menu.page!="practice":return
	match KIND[role]:
		0:
			solved=options[i]!=target[i]
			if not solved:errors+=1
		1:
			value=value^[3,6,4][i]
			solved=value==0
		2:
			if target[step]==i:step+=1
			else:
				errors+=1
				step=0
			solved=step==4
		3:
			if absi(pointer()-target[step])<=10:step+=1
			else:errors+=1
			solved=step==2
		4:
			value+=options[i]
			solved=value==target[0]
			if value>target[0]:
				value=0
				errors+=1
	g.menu.open("practice")
func collect()->void:
	if not solved or not g.sim.d.step or role!=g.sim.d.career-1 or not g.sim.at_office():return
	solved=false
	g.sim.answer(true,maxi(20,90-errors*15))
func page()->void:
	var m=g.menu
	var text:=""
	if solved:
		text=t("Trabajo completado. Cobra la nómina y el plus.","Feina completada. Cobra la nòmina i el plus.")
		m.btn(t("Cobrar","Cobra")+" · +%d CR"%maxi(20,90-errors*15),collect)
	else:
		match KIND[role]:
			0:
				text=t("Compara los registros. Localiza la referencia alterada.","Compara els registres. Troba la referència alterada.")+"\n\n"+str(options)+"\n"+str(target)
				for i in 4:m.btn("%d   /   %02d"%[i+1,target[i]],action.bind(i))
			1:
				text=t("Apaga los tres avisos. Cada mando invierte los indicadores señalados.","Apaga els tres avisos. Cada comandament inverteix els indicadors indicats.")+"\n\n"
				for i in 3:text+=["A","B","C"][i]+("  ON     " if value&(1<<i) else "  OFF    ")
				for i in 3:m.btn(["A + B","B + C","C"][i],action.bind(i))
			2:
				text=t("Reproduce la orden de servicio en el orden indicado.","Reprodueix l’ordre de servei en l’ordre indicat.")+"\n\n"
				for i in 4:text+=("› " if i==step else "")+str(target[i]+1)+"    "
				for i in 3:m.btn("%s   /   %d"%[UNIT[role],i+1],action.bind(i))
			3:
				text=t("Detén la barra dentro del área verde dos veces.","Atura la barra dins la zona verda dos cops.")+"  %d/2"%step
				m.btn(t("Frenar","Frena"),action.bind(0))
				for item in [[490,520,Color("28434e")],[500+target[step]*5-50,100,Color("2ca584")],[500,6,Color("ffe597")]]:
					marker=ColorRect.new()
					marker.position=Vector2(item[0],431)
					marker.size=Vector2(item[1],42)
					marker.color=item[2]
					m.layer.add_child(marker)
			4:
				text=t("Completa la carga exacta. Si te pasas vuelve a cero.","Completa la càrrega exacta. Si et passes torna a zero.")+"\n\n%d / %d"%[value,target[0]]
				for i in 3:m.btn("+%d"%options[i],action.bind(i))
	m.btn(t("Volver","Torna"),m.open.bind("task50"))
	g.sim.panel(g.sim.Work.title(role,g.campaign.ca)+" · "+UNIT[role],text,t("Plus de precisión","Plus de precisió")+"    %d CR"%maxi(20,90-errors*15))

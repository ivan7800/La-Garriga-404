extends RefCounted
# Optional paid practical exercises. Only the original job settlement commits XP and pay.
const KIND:=[0,1,2,3,3,4,1,4,2,2,4,4,0,1,1,1,0,3,0,0]
const UNIT:=["Patrulla","Bombers","Guardia","Taxi","Bus","Reparto","Taller","Carga","Sala","Cocina","Stock","Caja","Catastro","Riego","Luz","SAI","Ronda","Grúa","Radio","Archivo"]
var g:Node3D
var items:=[]
var switches:=[]
var margin:=10
var initial:=0
var answer_key:=-1
var brief:=""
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
	margin=10
	initial=0
	answer_key=-1
	configure()
	start_ms=Time.get_ticks_msec()
	g.menu.open("practice")
func pointer()->int:return roundi(100*pingpong((Time.get_ticks_msec()-start_ms)*0.00072,1))
func animate()->void:
	if is_instance_valid(marker):marker.position.x=498+pointer()*5
func action(i:int)->void:
	if solved or role<0 or g.menu.page!="practice":return
	match KIND[role]:
		0:
			solved=i==answer_key if answer_key>=0 else options[i]!=target[i]
			if not solved:errors+=1
		1:
			value=value^switches[i]
			solved=value==target[0]
		2:
			if target[step]==i:step+=1
			else:
				errors+=1
				step=0
			solved=step==target.size()
		3:
			var returning:=fmod((Time.get_ticks_msec()-start_ms)*0.00072,2)>1
			if absi(pointer()-target[step])<=margin and (role!=17 or returning):step+=1
			else:errors+=1
			solved=step==target.size()
		4:
			value+=options[i]
			solved=value==target[0]
			if (value<target[0] if role==10 else value>target[0] or value<0):
				value=initial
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
				text=brief
				for i in 4:
					var row:="%d   /   %d"%[options[i],target[i]]
					if role==12:row="%d m²   ·   %d CR"%[options[i],target[i]]
					if role==16:row="%02d:%02d"%[18+target[i]/60,target[i]%60]
					m.btn(row,action.bind(i))
			1:
				text=brief+"\n\n"+lamps(value)+"    →    "+lamps(target[0])
				for i in 3:m.btn(lamps(switches[i]),action.bind(i))
			2:
				text=brief+"   %d/%d\n\n"%[step,target.size()]
				for i in target.size():
					if role==9:text+=items[i]+" %d g    "%((1+target.find(i))*10)
					else:text+=items[target[-1-i if role==8 else i]]+"    "
				for i in 3:m.btn(items[i],action.bind(i))
			3:
				text=brief+"  %d/%d"%[step,target.size()]
				m.btn(t("Frenar","Frena"),action.bind(0))
				for item in [[490,520,Color("28434e")],[500+target[step]*5-margin*5,margin*10,Color("2ca584")],[500,6,Color("ffe597")]]:
					marker=ColorRect.new()
					marker.position=Vector2(item[0],431)
					marker.size=Vector2(item[1],42)
					marker.color=item[2]
					m.layer.add_child(marker)
			4:
				text=brief+"\n\n%d / %d"%[value,target[0]]
				for i in 3:m.btn("%+d"%options[i],action.bind(i))
	m.btn(t("Volver","Torna"),m.open.bind("task50"))
	g.sim.panel(g.sim.Work.title(role,g.campaign.ca)+" · "+UNIT[role],text,t("Plus de precisión","Plus de precisió")+"    %d CR"%maxi(20,90-errors*15))
# Per-shift rules. The challenge is reproducible if the player reopens it.
func configure()->void:
	match role:
		0:brief=t("Identifica la matrícula alterada.","Identifica la matrícula alterada.")
		12,16,18,19:
			var base:=rng.randi_range(10,40)
			var delta:=rng.randi_range(2,8)
			for i in 4:options[i]=base+i*delta
			target=options.duplicate()
			match role:
				12:
					brief=t("¿Qué piso ofrece el menor precio por m²?","Quin pis ofereix el preu més baix per m²?")
					for i in 4:
						options[i]=rng.randi_range(45,99)
						target[i]=options[i]*(13+i)
					shuffle_pairs()
					answer_key=0
					for i in 4:
						if target[i]*options[answer_key]<target[answer_key]*options[i]:answer_key=i
				16:
					brief=t("La ronda debe mantener intervalos de %d min. Señala la hora incorrecta.","La ronda ha de mantenir intervals de %d min. Marca l’hora incorrecta.")%delta
					answer_key=rng.randi_range(1,3)
					target[answer_key]+=1
				18:
					brief=t("Publica el único dato confirmado por ambas fuentes.","Publica l’única dada confirmada per totes dues fonts.")
					answer_key=rng.randi_range(0,3)
					for i in 4:
						if i!=answer_key:target[i]+=1
				19:
					brief=t("¿Qué registro marca la salida antes de la entrada?","Quin registre marca la sortida abans de l’entrada?")
					answer_key=rng.randi_range(0,3)
					for i in 4:target[i]+=(-1 if i==answer_key else 3)
		1,6,13,14,15:
			var rules:Dictionary={
				1:["Bombas","Bombes",[3,6,4],7],
				6:["Equilibrado","Equilibratge",[5,2,4],0],
				13:["Riego","Reg",[1,3,6],5],
				14:["Circuitos","Circuits",[7,6,4],3],
				15:["SAI","SAI",[5,3,1],6]}
			var rule:Array=rules[role]
			switches=rule[2]
			target[0]=rule[3]
			if value==target[0]:value=value^1
			brief=t(rule[0],rule[1])+" · "+t("Invierte los grupos hasta alcanzar el objetivo.","Inverteix els grups fins a assolir l’objectiu.")
		2,8,9:
			if role==2:
				items=["A","B","C"]
				brief=t("Prepara los lotes siguiendo la orden.","Prepara els lots seguint l’ordre.")
			elif role==8:
				items=["M1","M2","M3"]
				brief=t("Sirve primero la última mesa anotada. Sigue en orden inverso.","Serveix primer l’última taula anotada. Continua en ordre invers.")
			else:
				items=[t("Leche","Llet"),t("Canela","Canyella"),t("Yema","Rovell")]
				brief=t("Añade los ingredientes de menor a mayor cantidad.","Afegeix els ingredients de menys a més quantitat.")
				target=[0,1,2]
				for i in [2,1]:
					var j:=rng.randi_range(0,i)
					var tmp=target[i]
					target[i]=target[j]
					target[j]=tmp
		3:brief=t("Taxi · Detente en las dos zonas de recogida.","Taxi · Atura’t a les dues zones de recollida.")
		4:
			target.append(rng.randi_range(25,75))
			brief=t("Bus · Ajusta tres paradas consecutivas.","Bus · Ajusta tres parades consecutives.")
			margin=8
		17:
			brief=t("Grúa · Alinea el gancho y la plataforma al regreso de la barra.","Grua · Alinea el ganxo i la plataforma a la tornada de la barra.")
			margin=12
		5:brief=t("Reúne el pedido exacto en paquetes.","Reuneix la comanda exacta en paquets.")
		7:
			brief=t("Carga el camión hasta el peso indicado en kg.","Carrega el camió fins al pes indicat en kg.")
			options=[100,250,400]
			target[0]=rng.randi_range(8,19)*50
		10:
			brief=t("Retira lotes hasta dejar la reserva indicada.","Retira lots fins a deixar la reserva indicada.")
			initial=target[0]+rng.randi_range(6,15)
			value=initial
			options=[-2,-3,-5]
		11:
			brief=t("Cuadra la caja con cobros y devoluciones.","Quadra la caixa amb cobraments i devolucions.")
			options=[4,9,-1]
func shuffle_pairs()->void:
	for i in [3,2,1]:
		var j:=rng.randi_range(0,i)
		for a in [options,target]:
			var tmp=a[i]
			a[i]=a[j]
			a[j]=tmp
func lamps(n:int)->String:
	var names:=[]
	for i in 3:
		if n&(1<<i):names.append(["A","B","C"][i])
	return " + ".join(names) if n else "OFF"

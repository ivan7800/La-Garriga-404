extends RefCounted
# Player reply and contact's answer, in both languages.
const DIALOGUE:=[
["¿Quién siguió pagando después del entierro?","Mira la firma. Es la de tu madre.","Qui va continuar pagant després de l’enterrament?","Mira la firma. És la de la teva mare."],
["¿Y si alguien me pregunta por el sobre?","Diles que has venido a devolverme el cambio.","I si algú em pregunta pel sobre?","Digues que has vingut a tornar-me el canvi."],
["La caja está vacía.","El carrete va bajo el asiento. Cuidado en las curvas.","La capsa és buida.","La bobina és sota el seient. Vigila als revolts."],
["En la foto se ve una niña.","Era yo. Recorta por la izquierda.","A la foto es veu una nena.","Era jo. Retalla per l’esquerra."],
["Lo enterramos con ese anillo.","Entonces abre la caja de la joyería y cuenta cuántos faltan.","El vam enterrar amb aquell anell.","Doncs obre la capsa de la joieria i compta quants en falten."],
["Mi padre figura como testigo.","Y yo llevé el café a los tres. Uno ni siquiera se lo tocó.","El pare hi consta com a testimoni.","I jo vaig dur el cafè a tots tres. Un ni el va tocar."],
["¿Sabe tu hermana que me lo has contado?","Se ha quedado abajo, esperando tu respuesta.","La teva germana sap que m’ho has explicat?","S’ha quedat a baix esperant la resposta."],
["Todavía guardan su bata detrás de la puerta.","Busca en el bolsillo. Hay una ficha de latón.","Encara guarden la bata rere la porta.","Mira a la butxaca. Hi ha una fitxa de llautó."],
["¿De quién son las iniciales del lomo?","De cada familia que aceptó marcharse.","De qui són les inicials del llom?","De cada família que va acceptar marxar."],
["¿Cómo distingo el otro coche?","Le falta el espejo derecho. Se quedó en mi portal.","Com distingeixo l’altre cotxe?","Li falta el mirall dret. Es va quedar al meu portal."],
["¿Cuánto marca el contador?","Catorce metros cúbicos. Cada mes, hasta en agosto.","Quant marca el comptador?","Catorze metres cúbics. Cada mes, fins i tot a l’agost."],
["¿Por qué la dejaron junto al río?","Cuando baja el agua puedes entrar por el desagüe.","Per què la van deixar al costat del riu?","Quan baixa l’aigua hi pots entrar pel desguàs."],
["¿Quién viene con ellos?","El hombre que leyó el responso en el funeral.","Qui ve amb ells?","L’home que va llegir el respons a l’enterrament."],
["Las huellas acaban en la pared.","Hay una puerta pintada. Empuja la tercera tabla.","Les petjades acaben a la paret.","Hi ha una porta pintada. Empeny la tercera fusta."],
["Me quedaré con el original.","Guárdalo bien. Solo hay un sello en relieve.","Em quedaré l’original.","Desa’l bé. Només hi ha un segell en relleu."],
["¿Habéis sacado a la gente?","Falta Aina. Ha vuelto a por los negativos.","Heu tret la gent?","Falta l’Aina. Ha tornat a buscar els negatius."],
["¿Y si mañana cambias de opinión?","Mañana el periódico envolverá pescado. Decide hoy.","I si demà canvies de parer?","Demà el diari embolicarà peix. Decideix avui."],
["La llave tiene dos dientes rotos.","Los limé yo. Ahora también abre el sótano.","La clau té dues dents trencades.","Les vaig llimar jo. Ara també obre el soterrani."],
["Oigo unas campanas detrás de su voz.","Cuenta los golpes. Sabremos cuándo salió del cine.","Sento campanes darrere la seva veu.","Compta els cops. Sabrem quan va sortir del cinema."],
["¿Cómo la reconoceré?","Lleva la foto del coche doblada en cuatro.","Com la reconeixeré?","Du la foto del cotxe plegada en quatre."],
["Mi apellido sale dos veces.","El segundo está escrito con tu letra. Míralo bien.","El meu cognom hi surt dos cops.","El segon està escrit amb la teva lletra. Mira’l bé."],
["¿Cuántos hay dentro?","Seis. Golpean la persiana cuando pasa el tren.","Quants n’hi ha a dins?","Sis. Piquen la persiana quan passa el tren."],
["¿Qué llevamos detrás?","Las planchas de la imprenta. Si frenamos, nos aplastan.","Què portem al darrere?","Les planxes de la impremta. Si frenem, ens aixafen."],
["¿Qué harías tú en mi lugar?","Mi hijo duerme allí. Ya sabes lo que haría.","Què faries tu al meu lloc?","El meu fill hi dorm. Ja saps què faria."],
["Alguien ha dormido aquí esta noche.","Toca la taza de la mesilla. El café sigue caliente.","Algú hi ha dormit aquesta nit.","Toca la tassa de la tauleta. El cafè encara és calent."],
["Me han quitado el turno de palabra.","Siéntate a mi lado. Leeremos el acta juntos.","M’han tret el torn de paraula.","Seu al meu costat. Llegirem l’acta plegats."],
["La sala está vacía.","Arriba, en la cabina. Han atrancado la escalera.","La sala és buida.","A dalt, a la cabina. Han barrat l’escala."],
["¿Qué hago si ya ha salido el tren?","Espera al siguiente. Siempre deja pasar uno.","Què faig si el tren ja ha sortit?","Espera el següent. Sempre en deixa passar un."],
["¿Por qué has esperado diez años?","Porque anoche me llegó a mí la factura de la consigna.","Per què has esperat deu anys?","Perquè ahir em va arribar a mi la factura de la consigna."],
["¿Qué hago con la llave?","Quédatela. Mañana tendremos que volver a abrir.","Què faig amb la clau?","Queda-te-la. Demà haurem de tornar a obrir."],
["¿Otra factura?", "Una citación. Tu madre figura como demandante.", "Una altra factura?", "Una citació. La teva mare hi consta com a demandant."],
["¿Adónde iban sus cartas?", "Al Figueral. Alguien me esperaba los jueves.", "On anaven les cartes?", "Al Figueral. Algú m’esperava els dijous."],
["¿La de abajo es de mi padre?", "Es la tuya. Tenías siete años.", "La de sota és del pare?", "És la teva. Tenies set anys."],
["Había otros niños.", "Tapa los apellidos antes de decidir.", "Hi havia altres nens.", "Tapa els cognoms abans de decidir."],
["¿Qué buscáis en la cinta?", "Quién recogía a los niños cuando se cerraba el telón.", "Què hi busqueu a la cinta?", "Qui recollia els nens quan es tancava el teló."],
["Faltan doce cuadros.", "Los corté yo. En uno salía mi hermano.", "Falten dotze fotogrames.", "Els vaig tallar jo. En un hi sortia el meu germà."],
["¿En cuál llamo?", "En ninguno. Espera a que salga la mujer del abrigo azul.", "A quin truco?", "A cap. Espera que surti la dona de l’abric blau."],
["¿Cuántas familias?", "Todas las que recibieron una llave de latón.", "Quantes famílies?", "Totes les que van rebre una clau de llautó."],
["¿Todavía usan ese libro?", "Hoy han firmado tres personas que murieron ayer.", "Encara fan servir aquell llibre?", "Avui hi han signat tres persones que van morir ahir."],
["Falta el mío.", "Espera a que se seque la esquina.", "Hi falta el meu.", "Espera que s’assequi la cantonada."],
["No recuerdo sus caras.", "Ellos sí se acuerdan de ti.", "No recordo les seves cares.", "Ells sí que es recorden de tu."],
["Hay un segundo patio.", "Y una puerta donde nosotros veíamos una pared.", "Hi ha un segon pati.", "I una porta on nosaltres vèiem una paret."],
["¿Ha venido sola?", "La acompaña tu madre.", "Ha vingut sola?", "L’acompanya la teva mare."],
["¿Podré cambiarlo mañana?", "A medianoche se cierra el registro.", "Ho podré canviar demà?", "A mitjanit es tanca el registre."],
["¿Han puesto los nombres?", "Han dejado hueco para quienes aún quieran firmar.", "Hi han posat els noms?", "Han deixat espai per a qui encara vulgui signar."]]
var remaining:=0.0
var index:=0
var anchor:=Vector3.ZERO
var undo:=Transform3D.IDENTITY
var player:=Transform3D.IDENTITY
var old_fov:=75.0
var skip:=false
var restore_mesh:=true
func begin(g:Node3D)->void:
	index=g.campaign.chapter
	remaining=12
	skip=false
	undo=g.cam.transform
	g.cockpit.hide()
	old_fov=g.cam.fov
	player=g.character.transform
	restore_mesh=g.character_mesh.visible
	g.character_mesh.show()
	var person:Node3D=g.campaign.contact
	anchor=person.position
	var p:Vector3=g.active_position()
	if g.driving:anchor=p+g.car.basis.x*1.95
	elif p.distance_to(anchor)<1.1:anchor=p+Vector3.RIGHT*1.6
	person.position=anchor
	person.look_at(Vector3(p.x,anchor.y,p.z))
	person.show()
	g.campaign.nameplate.hide()
	g.marker.hide()
	if not g.driving:g.character.look_at(Vector3(anchor.x,p.y,anchor.z))
func shot()->int:return clampi(int((12-remaining)/4),0,2)
func advance(g:Node3D,dt:float)->void:
	remaining=maxf(0,remaining-dt)
	if skip or Input.is_action_just_pressed("jump_brake") or Input.is_action_just_pressed("pause_game"):remaining=0
	if remaining==0:
		g.cam.transform=undo
		g.cam.fov=old_fov
		g.character.transform=player
		g.character_mesh.visible=restore_mesh
		g.campaign.contact.get_node("Portrait").animate(1.0,false)
		g.campaign.contact.get_node("Right").rotation.x=0
		g.campaign.contact.get_node("Right/Elbow").rotation.x=0.23
		g.campaign.contact.hide()
		g.campaign.nameplate.show()
		g.campaign.line_time=0
		g.update_marker()
		g.input_guard=2
		return
	var p:Vector3=g.active_position()
	var axis:Vector3=anchor.direction_to(Vector3(p.x,anchor.y,p.z))
	var side:=axis.cross(Vector3.UP)
	var u:=fmod(12-remaining,4.0)/4.0
	var focus:=anchor+Vector3.UP*1.57
	var eye:=focus+axis*1.25+side*(1.0-u*0.36)
	if shot()==0:
		focus=anchor.lerp(p,0.5)+Vector3.UP*1.16
		eye=focus+side*(5-u)+Vector3.UP*1.35
	elif shot()==1:
		focus=p+Vector3.UP*(1.12 if g.driving else 1.56)
		eye=focus-axis*1.8+side*(0.6+u*0.35)
	var ray:=PhysicsRayQueryParameters3D.create(focus,eye,1,[g.car.get_rid(),g.character.get_rid()])
	var wall:Dictionary=g.get_world_3d().direct_space_state.intersect_ray(ray)
	if wall and focus.distance_to(wall.position)>0.5:eye=wall.position+wall.normal*0.2
	g.cam.position=eye
	g.cam.fov=49 if shot()==2 else 55
	g.cam.look_at(focus)
	g.campaign.contact.get_node("Right").rotation.x=(0.45+0.27*sin(remaining*4.2)) if shot()!=1 else 0.1
	g.campaign.contact.get_node("Right/Elbow").rotation.x=0.23 if shot()==1 else 0.63+0.19*sin(remaining*4.2-0.7)
	g.campaign.contact.get_node("Portrait").animate(12-remaining,shot()!=1)
	g.campaign.contact.rotation.z=sin(remaining*3.1)*0.018
func draw(h:Control,c:Node3D)->void:
	var t:Array=c.Story.CHAPTERS[index]
	var speaker:String=c.Story.PEOPLE[t[0]] if shot()!=1 else c.tr2("Tú","Tu")
	var sentence:String=t[7 if c.ca else 5] if shot()==0 else DIALOGUE[index][shot()-1+(2 if c.ca else 0)]
	h.draw_rect(Rect2(0,0,1280,66),Color("081419"))
	h.draw_rect(Rect2(0,600,1280,120),Color("081419"))
	h.line_text(Vector2(50,42),"%02d   /   "%(index+1)+c.title(),25,Color("ffbf67"))
	h.line_text(Vector2(920,41),c.tr2("Espacio / A / tocar para saltar","Espai / A / toca per saltar"),18)
	h.line_text(Vector2(66,641),speaker,21,Color("74e9c3"))
	h.line_text(Vector2(66,682),sentence,23)
	h.draw_rect(Rect2(0,716,1280*(1-remaining/12),4),Color("ffbf67"))

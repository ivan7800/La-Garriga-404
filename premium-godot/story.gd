extends RefCounted
# speaker, starting place, destination, objective, title and line in both languages.
const PEOPLE:=["Aina Riu","Biel Març","Ona Cendra","Nil Vent","Pau Esquiu","Júlia Pla","Cesc Font","Mar Serra","Joan Vilar","Adrià Bosch","Nora Pons","Dídac Roig","Lídia Prat","Ferran Boix","Ivet Grau"]
const SITES:=["El Passeig","Estació","Congost","Polígon","Banys","Calàbria","Til·lers","Doctor Vich","La Mina","C-17","Plaça del Silenci","Figueral","Riera","Pont de la Doma","Canonge Collell","Impremta","Ronda del Carril","Sud","Llerona","Centre"]
const POINTS:=[[0,4],[61.83,-120.76],[-422.28,-183.7],[-545.47,647.7],[-140.19,47.53],[-176.44,-314.18],[-107.02,-241.46],[-128.9,-198.97],[-64.92,198.78],[-763.65,-323.86],[-11.13,-47.19],[-70.06,-24.45],[-567.06,327.06],[-461.27,-130.83],[-314.47,213.13],[-305.06,-423.62],[105.44,-159.14],[-276.33,538.19],[-158.24,441.04],[-235.52,118.06]]
const CHAPTERS:=[
[0,0,1,"walk","La consigna","Tu padre pagó diez años de consigna. Hoy vence el último recibo.","La consigna","El teu pare va pagar deu anys de consigna. Avui venç el darrer rebut."],
[1,1,16,"foot","Billete de ida","No abras el sobre aquí. Cruza hasta la ronda y espera mi llamada.","Bitllet d’anada","No obris el sobre aquí. Travessa fins a la ronda i espera la meva trucada."],
[2,16,5,"drive","La última sesión","Esa cinta se grabó el día del incendio. Llévala a la cabina del cine.","La darrera sessió","La cinta es va gravar el dia de l’incendi. Porta-la a la cabina del cinema."],
[3,5,15,"timed","Edición de tarde","La rotativa para en cuatro minutos. Necesito la foto del coche blanco.","Edició de tarda","La rotativa s’atura en quatre minuts. Necessito la foto del cotxe blanc."],
[4,15,6,"fight","Los cobradores","El vigilante del quiosco lleva el anillo de tu padre.","Els cobradors","El vigilant del quiosc duu l’anell del teu pare."],
[5,6,7,"walk","Una firma de más","La finca cambió de dueño tres días después de que muriera el vendedor.","Una firma de més","La finca va canviar d’amo tres dies després de morir el venedor."],
[6,7,10,"choice","El nombre tachado","Mi hermana firmó aquella venta. ¿Publicarás su nombre?","El nom ratllat","La meva germana va signar aquella venda. Publicaràs el seu nom?"],
[7,10,4,"foot","Aguas calientes","Sigue a pie. El coche se oye desde los baños.","Aigües calentes","Segueix a peu. El cotxe se sent des dels banys."],
[8,4,8,"drive","La maleta verde","Lleva los libros al balneario. Deja el motor encendido.","La maleta verda","Porta els llibres al balneari. Deixa el motor engegat."],
[9,8,19,"escape","Matrícula doblada","Hay otro coche con tu matrícula. Ya han dado el aviso.","Matrícula doblada","Hi ha un altre cotxe amb la teva matrícula. Ja han donat l’avís."],
[10,19,14,"walk","La casa vacía","Mi madre sigue pagando el agua de una casa derribada en abril.","La casa buida","La mare encara paga l’aigua d’una casa enderrocada a l’abril."],
[11,14,12,"timed","La crecida","Han abierto las compuertas. Recupera la caja antes de que llegue el agua.","La crescuda","Han obert les comportes. Recupera la caixa abans que arribi l’aigua."],
[0,12,13,"fight","El puente","Los de la finca quieren quemar la caja. Cubre la salida del puente.","El pont","Els de la finca volen cremar la caixa. Cobreix la sortida del pont."],
[1,13,2,"foot","Huellas de cal","El polvo blanco de las botas viene del almacén de la ribera.","Petjades de calç","La pols blanca de les botes ve del magatzem de la ribera."],
[2,2,9,"drive","Kilómetro cero","El camión espera junto a la autovía. Lleva la copia del registro.","Quilòmetre zero","El camió espera vora l’autovia. Porta la còpia del registre."],
[3,9,15,"escape","La redada","Han encontrado la imprenta. Sácales de encima a la patrulla.","L’escorcoll","Han trobat la impremta. Despista la patrulla."],
[4,15,7,"choice","Precio por página","Puedo comprar tu silencio o pagar la tirada. Tú decides.","Preu per pàgina","Puc comprar el teu silenci o pagar el tiratge. Tu tries."],
[5,7,11,"walk","Llave de latón","La puerta del archivo se abre con la llave de la vieja torre.","Clau de llautó","La porta de l’arxiu s’obre amb la clau de la torre vella."],
[6,11,0,"foot","La cinta B","Dale la vuelta a la cinta. Esa voz es de tu padre.","La cinta B","Gira la cinta. Aquella veu és la del teu pare."],
[7,0,18,"timed","Sin cobertura","La testigo se marcha a las seis. Llévale una copia del audio.","Sense cobertura","La testimoni marxa a les sis. Porta-li una còpia de l’àudio."],
[8,18,17,"drive","La nave 17","No mires las cajas. Cuenta los nombres escritos en el suelo.","La nau 17","No miris les caixes. Compta els noms escrits a terra."],
[9,17,3,"fight","Turno de noche","Han cerrado la nave con gente dentro. Aparta a los vigilantes.","Torn de nit","Han tancat la nau amb gent dins. Aparta els vigilants."],
[10,3,12,"escape","La furgoneta","Han denunciado el vehículo. No pares hasta perder las luces azules.","La furgoneta","Han denunciat el vehicle. No paris fins a perdre els llums blaus."],
[11,12,14,"choice","La libreta roja","Si entregas la libreta, caerán también los que nos ayudaron.","La llibreta vermella","Si lliures la llibreta, cauran també els qui ens van ajudar."],
[0,14,4,"walk","Pensión completa","La habitación llevaba años reservada a nombre de un muerto.","Pensió completa","L’habitació feia anys que estava reservada a nom d’un mort."],
[5,4,6,"timed","Acta de pleno","Empieza la votación. Necesito los originales en la plaza.","Acta del ple","Comença la votació. Necessito els originals a la plaça."],
[1,6,5,"fight","Butaca trece","Han venido por el proyeccionista. Gana tiempo mientras preparo la copia.","Butaca tretze","Han vingut pel projeccionista. Guanya temps mentre preparo la còpia."],
[2,5,1,"escape","Último tren","Aina está en el andén. No dejes que te sigan hasta ella.","Últim tren","L’Aina és a l’andana. No deixis que et segueixin fins a ella."],
[11,1,10,"walk","La confesión","Tu padre conducía el coche blanco. Yo iba en el asiento de atrás.","La confessió","El teu pare conduïa el cotxe blanc. Jo anava al seient del darrere."],
[0,10,0,"foot","El precio del silencio","Vuelve al Passeig. Allí sabremos qué queda de todo esto.","El preu del silenci","Torna al Passeig. Allà sabrem què en queda de tot això."],
[12, 0, 10, "foot", "La segunda llave", "En el sobre había dos llaves. La pequeña abre el buzón de la plaza.", "La segona clau", "Al sobre hi havia dues claus. La petita obre la bústia de la plaça."],
[13, 10, 11, "walk", "Correo devuelto", "He repartido aquí treinta años. Esa dirección dejó de existir en mayo.", "Correu retornat", "Fa trenta anys que reparteixo aquí. Aquesta adreça va desaparèixer al maig."],
[14, 11, 7, "walk", "Papel carbón", "Pon la hoja contra la luz. Hay dos firmas superpuestas.", "Paper carbó", "Posa el full a contrallum. Hi ha dues firmes superposades."],
[2, 7, 6, "choice", "Un menor de edad", "Puedo publicar la ficha escolar. Te reconocerán en el patio.", "Un menor d’edat", "Puc publicar la fitxa escolar. Et reconeixeran al pati."],
[12, 6, 5, "drive", "Sesión doble", "El cine guardó una copia de la función de fin de curso. Trae el proyector.", "Sessió doble", "El cinema va desar una còpia de la funció de fi de curs. Porta el projector."],
[0, 5, 15, "timed", "Doce fotogramas", "La tinta se borra al sol. Lleva la tira a la imprenta antes de cuatro minutos.", "Dotze fotogrames", "La tinta s’esborra al sol. Porta la tira a la impremta abans de quatre minuts."],
[13, 15, 7, "foot", "La ruta del cartero", "Sigue a pie mi reparto. El último portal tiene dos timbres iguales.", "La ruta del carter", "Segueix a peu el meu repartiment. El darrer portal té dos timbres iguals."],
[14, 7, 10, "walk", "Turno de oficio", "Traigo las actas de adopción. Necesito testigos en la plaza.", "Torn d’ofici", "Porto les actes d’adopció. Necessito testimonis a la plaça."],
[5, 10, 4, "fight", "El guardallaves", "Los de Cendra han cercado los baños. Recupera el libro de entradas.", "El guardaclaus", "Els de Cendra han encerclat els banys. Recupera el llibre d’entrades."],
[6, 4, 19, "walk", "Vapor de agosto", "Los nombres aparecen al mojar la hoja. Llévala al centro.", "Vapor d’agost", "Els noms apareixen quan mulles el full. Porta’l al centre."],
[12, 19, 14, "foot", "Los del patio", "Han venido seis antiguos alumnos. Nos esperan donde estaba la escuela.", "Els del pati", "Han vingut sis antics alumnes. Ens esperen on hi havia l’escola."],
[3, 14, 19, "walk", "La fotografía", "Mi hermano aparece en las dos filas. Mira el reflejo del cristal.", "La fotografia", "El meu germà surt a totes dues files. Mira el reflex del vidre."],
[1, 19, 4, "drive", "Pasaje de vuelta", "Lleva los negativos a los baños. La mujer del abrigo ha vuelto.", "Passatge de tornada", "Porta els negatius als banys. La dona de l’abric ha tornat."],
[14, 4, 10, "choice", "El registro", "El juez admite una copia pública o un depósito privado. Elige.", "El registre", "El jutge admet una còpia pública o un dipòsit privat. Tria."],
[0, 10, 0, "foot", "El primer día de clase", "Vuelve a pie al Passeig. Hay una placa nueva en la entrada.", "El primer dia de classe", "Torna a peu al Passeig. Hi ha una placa nova a l’entrada."]]
const ENDS:=["La portada · El barrio conoce los nombres. Se suspenden los derribos.","El pacto · Tus vecinos conservan la calle. El archivo queda sellado.","La huida · Cobras tu parte. En el retrovisor caen las primeras fachadas."]
const FI:=["La portada · El barri coneix els noms. Se suspenen els enderrocs.","El pacte · Els veïns conserven el carrer. L’arxiu queda segellat.","La fugida · Cobres la teva part. Al retrovisor cauen les primeres façanes."]
static func point(index:int)->Vector3:
	var p:Array=POINTS[index]
	return Vector3(p[0],0,p[1])
# Site, evidence in Spanish and Catalan. The original task arrays remain immutable.
const EVIDENCE:={
5:[15,"La imprenta conserva el molde de la firma. Tiene una grieta en la erre.","La impremta conserva el motlle de la signatura. Té una esquerda a la erra."],
7:[19,"En la taquilla del centro hay dos albornoces. Uno lleva el nombre de mi madre.","A la taquilla del centre hi ha dos barnussos. Un duu el nom de ma mare."],
10:[8,"El contador sigue girando. La tubería baja hasta la escuela.","El comptador continua girant. La canonada baixa fins a l’escola."],
13:[14,"Hay cal en el pedal izquierdo. Quien llevó las cajas vino en bici.","Hi ha cal al pedal esquerre. Qui va portar les caixes va venir amb bici."],
17:[6,"El campanero dejó la llave dentro del zapato de su hija.","El campaner va deixar la clau dins la sabata de la filla."],
18:[1,"Se oye un tren antes del disparo. A esa hora ya no pasaban trenes.","Se sent un tren abans del tret. A aquella hora ja no passaven trens."],
24:[17,"En el libro de huéspedes la misma letra ocupa doce páginas.","Al llibre d’hostes la mateixa lletra ocupa dotze pàgines."],
28:[5,"Encontré la puerta del coche en una chatarrería. El seguro infantil estaba echado.","Vaig trobar la porta del cotxe en una deixalleria. El bloqueig infantil estava posat."],
31:[4,"La carta volvió sin abrir. El sello de devolución es de mañana.","La carta va tornar sense obrir. El segell de devolució és de demà."],
36:[13,"Una niña responde a los dos timbres. A cada uno con un apellido distinto.","Una nena respon als dos timbres. A cadascun amb un cognom diferent."],
39:[2,"El papel se ha secado. Queda el nombre de la enfermera que hizo las copias.","El paper s’ha assecat. Queda el nom de la infermera que va fer les còpies."],
41:[15,"El cristal refleja a quien hizo la foto. Mi hermano sostenía la cámara.","El vidre reflecteix qui va fer la foto. El meu germà sostenia la càmera."]}
static func job(index:int,side:bool)->Array:
	if not side:
		if not EVIDENCE.has(index):return CHAPTERS[index]
		return CHAPTERS[index]+[EVIDENCE[index][0]]
	if index>=40:
		var j:=index-40
		var origin:=(j*7+1)%20
		var kind2:=j/8
		var mid:int=(origin+[6,1,4,8,7][kind2])%20
		var goal:int=(mid+[7,3,11,12,4][kind2])%20
		var name_es:String=["Hemeroteca","Ruta escolar","Vacunas","Testigo","Patrimonio"][kind2]
		var name_ca:String=["Hemeroteca","Ruta escolar","Vacunes","Testimoni","Patrimoni"][kind2]
		return [j%15,origin,goal,["walk","drive","timed","escape","foot"][kind2],name_es+" "+str(j%8+1),"Primero "+SITES[mid]+". Después "+SITES[goal]+".",name_ca+" "+str(j%8+1),"Primer "+SITES[mid]+". Després "+SITES[goal]+".",mid]
	var kind:=index/8
	var start:=(index%8*3+kind*5)%20
	var dest:int=(start+[2,5,7,11,13][kind])%20
	var es:String=["Recado","Taxi","Urgencias","Fuga","Escolta"][kind]
	var ca:String=["Encàrrec","Taxi","Urgències","Fugida","Escorta"][kind]
	return [index%12,start,dest,["walk","drive","timed","escape","fight"][kind],es+" "+str(index%8+1),"Destino · "+SITES[dest],ca+" "+str(index%8+1),"Destí · "+SITES[dest]]

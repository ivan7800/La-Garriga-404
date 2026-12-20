extends RefCounted
# Per-decision ledger. Old saves have only a vote count, so unknown routes remain blank.
const CHAPTERS:=[6,16,23,33,43]
const LETTERS:=[
[15,"El recorte","El retall","Mi hermana se ha visto en el periódico. Dice que al fin alguien ha escrito bien su apellido. Te guarda la fe de erratas.","La meva germana s’ha vist al diari. Diu que per fi algú ha escrit bé el seu cognom. Et guarda la fe d’errates."],
[11,"La habitación 4","L’habitació 4","Han roto el cristal de casa. Nadie vio la firma, pero todos saben de quién era. Lleva la llave a recepción.","Han trencat el vidre de casa. Ningú va veure la signatura, però tothom sap de qui era. Porta la clau a recepció."],
[25,"Antena abierta","Antena oberta","Se agotó la tirada en media hora. Una oyente ha llamado para leer la página que faltaba. Está en la cabina.","El tiratge s’ha esgotat en mitja hora. Una oient ha trucat per llegir la pàgina que faltava. És a la cabina."],
[28,"Sin concepto","Sense concepte","Los quinientos salieron de una cuenta a nombre de la escuela. En ventanilla aún conservan el resguardo.","Els cinc-cents van sortir d’un compte a nom de l’escola. A la finestreta encara conserven el rebut."],
[8,"Guardia de noche","Guàrdia de nit","La enfermera declaró al amanecer. Ha devuelto su placa y ha dejado tres recetas en la farmacia.","La infermera ha declarat de matinada. Ha tornat la placa i ha deixat tres receptes a la farmàcia."],
[4,"Dos barras","Dues barres","La libreta se quemó en el horno. El panadero salvó la última hoja y la envolvió con el pedido del martes.","La llibreta es va cremar al forn. El forner va salvar l’últim full i el va embolicar amb la comanda de dimarts."],
[17,"La silla vacía","La cadira buida","En la reunión de antiguos alumnos han dejado una silla con tu nombre. Debajo hay una carta del conserje.","A la reunió d’antics alumnes han deixat una cadira amb el teu nom. A sota hi ha una carta del conserge."],
[31,"El reverso","El revers","Tu cara sigue fuera de los diarios. He revelado el reverso de la ficha. Ven a ver lo que hizo el fotógrafo.","La teva cara continua fora dels diaris. He revelat el revers de la fitxa. Vine a veure què va fer el fotògraf."],
[16,"Expediente abierto","Expedient obert","La primera en consultar el registro tenía ochenta años. Ha añadido a lápiz el nombre que le pusieron al nacer.","La primera a consultar el registre tenia vuitanta anys. Hi ha afegit a llapis el nom que li van posar en néixer."],
[30,"Doble custodia","Doble custòdia","El juez ha depositado dos sobres. Uno lleva tu dirección. El otro, la de la casa que ya no existe.","El jutge ha dipositat dos sobres. Un porta la teva adreça. L’altre, la de la casa que ja no existeix."]]
var known:=0
var printed:=0
var resolved:=0
func decide(chapter:int,publish:bool)->void:
	var i:=CHAPTERS.find(chapter)
	if i<0 or known & (1<<i):return
	known|=1<<i
	if publish:printed|=1<<i
func route(i:int)->Array:
	if i<0 or i>=5 or not (known & (1<<i)):return []
	return LETTERS[2*i+(0 if printed & (1<<i) else 1)]
func at(site:int)->int:
	for i in 5:
		var entry:=route(i)
		if not entry.is_empty() and entry[0]==site and not (resolved & (1<<i)):return i
	return -1
func claim(c:Node3D,i:int)->bool:
	if i<0 or i!=at(c.game.venues.inside):return false
	var bit:=1<<i
	resolved|=bit
	var supplies:=2 if printed & bit else 0
	var funds:=0 if supplies else 320
	c.cash+=funds
	c.kits+=supplies
	if c.save():return true
	c.cash-=funds
	c.kits-=supplies
	resolved &= ~bit
	return false
func restore(choices:int,publications:int,done:int)->void:
	known=choices & 31
	printed=publications & known
	resolved=done & known

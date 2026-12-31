extends RefCounted
# Title ES/CA, collection point, delivery point, first hour, base pay, local assignment and two possible deliveries.
const ROLES:=[
["Policía local","Policia local",15,0,6,260,"Han encontrado una cartera en el andén. ¿Qué entregas a objetos perdidos?","La cartera precintada","El horario del bus"],
["Bombero","Bomber",2,22,6,285,"El gimnasio pide material para un simulacro de evacuación.","Señales de salida","Cartas de menú"],
["Sanitario","Sanitari",9,10,7,265,"El consultorio espera el material de guardia de esta mañana.","Maletín de guardia","Caja de herramientas"],
["Taxista","Taxista",0,11,7,200,"La pasajera perdió el recibo del viaje. Necesita un duplicado.","Factura del trayecto","Billete de tren"],
["Conductor de bus","Conductor de bus",2,3,6,245,"Cambio de recorrido por obras. ¿Qué llevas a la parada?","Plano del desvío","Parte de cocina"],
["Repartidor","Repartidor",35,6,8,190,"La cafetería espera la mercancía que figura en el albarán de fruta.","Naranjas","Detergente"],
["Mecánico","Mecànic",37,38,9,270,"El concesionario va a equilibrar las ruedas de un turismo.","Contrapesos","Bujías"],
["Camionero","Camioner",2,35,7,275,"Un cargamento de lácteos sale del polígono.","Caja isotérmica","Palé abierto"],
["Camarero","Cambrer",4,36,12,175,"Se celebra una comida de grupo en el bar. Faltan cubiertos.","Cucharas y tenedores","Blocs de caja"],
["Cocinero","Cuiner",3,5,9,210,"El restaurante prepara la crema catalana del día.","Leche y canela","Sal y aceitunas"],
["Dependiente","Dependent",1,35,9,180,"El mercado va a cambiar todos los precios antes del cierre.","Etiquetas nuevas","Llaves del coche"],
["Empresario","Empresari",29,37,9,290,"El taller quiere contratar a dos aprendices. ¿Qué llevas?","Contratos de trabajo","Planos de la nave"],
["Agente inmobiliario","Agent immobiliari",28,13,9,255,"Una pareja te espera para visitar una vivienda en Les Voltes.","Llaves del piso","Mando del televisor"],
["Jardinero","Jardiner",5,14,7,190,"El patio de la Casa del Pont necesita replantar los parterres.","Plantones","Tornillos"],
["Electricista","Electricista",2,24,8,240,"El estudio necesita ampliar el inventario de iluminación.","Luminarias","Filtros de aceite"],
["Técnico de sistemas","Tècnic de sistemes",16,25,8,280,"La radio necesita mantener la mesa encendida durante un corte breve.","SAI","Punto de acceso"],
["Vigilante","Vigilant",38,2,16,235,"El relevo necesita conocer las incidencias del turno.","Libro de guardia","Catálogo de coches"],
["Grúa municipal","Grua municipal",37,2,8,240,"Un vehículo averiado llega al depósito municipal.","Acta de traslado","Receta del día"],
["Periodista","Periodista",17,25,9,225,"El informativo necesita la voz de la asociación vecinal.","Entrevista grabada","Tarifa de publicidad"],
["Detective","Detectiu",34,16,14,315,"En la foto aparece un reloj. Hay que contrastar la hora con el archivo.","Copia del negativo","Entrada de cine"]]
const CA:=[
["Han trobat una cartera a l’andana. Què lliures a objectes perduts?","La cartera precintada","L’horari del bus"],
["El gimnàs prepara un simulacre d’evacuació.","Senyals de sortida","Cartes de menú"],
["El consultori espera el material de guàrdia.","Maletí de guàrdia","Caixa d’eines"],
["La passatgera necessita un duplicat del rebut.","Factura del trajecte","Bitllet de tren"],
["Canvi de recorregut per obres. Què portes a la parada?","Plànol del desviament","Comunicat de cuina"],
["La cafeteria espera la fruita de l’albarà.","Taronges","Detergent"],
["El concessionari vol equilibrar les rodes.","Contrapesos","Bugies"],
["Una càrrega de lactis surt del polígon.","Caixa isotèrmica","Palet obert"],
["Al bar falten coberts per a un dinar de grup.","Culleres i forquilles","Blocs de caixa"],
["El restaurant prepara crema catalana.","Llet i canyella","Sal i olives"],
["El mercat canvia els preus abans de tancar.","Etiquetes noves","Claus del cotxe"],
["El taller vol contractar dos aprenents.","Contractes de feina","Plànols de la nau"],
["Una parella espera visitar un habitatge.","Claus del pis","Comandament del televisor"],
["Cal replantar els parterres de la Casa del Pont.","Plançons","Cargols"],
["L’estudi amplia l’inventari d’il·luminació.","Lluminàries","Filtres d’oli"],
["La ràdio necessita mantenir la taula encesa durant un tall breu.","SAI","Punt d’accés"],
["El relleu necessita conèixer les incidències.","Llibre de guàrdia","Catàleg de cotxes"],
["Arriba un vehicle avariat al dipòsit.","Acta de trasllat","Recepta del dia"],
["L’informatiu vol la veu de l’associació veïnal.","Entrevista gravada","Tarifa de publicitat"],
["Cal contrastar l’hora de la foto amb l’arxiu.","Còpia del negatiu","Entrada de cinema"]]
static func title(i:int,ca:bool)->String:return ROLES[i][int(ca)]
static func brief(i:int,ca:bool)->Array:return CA[i] if ca else ROLES[i].slice(6)
static func level(count:int)->int:return mini(4,count/3)
static func salary(i:int,count:int)->int:return ROLES[i][5]+45*level(count)

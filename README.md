# LA GARRIGA VICE — 404

**El precio del silencio · Godot 4.8 · 0.99.8 RC · Real World Transport**

## 0.99.8 RC · Real World Transport

Se recuperan 3.110 marcas viales y 52 tramos de raíles del diseño existente, ajustados al DEM. La marquesina de la estación (5.734 vértices), bancos y letrero originales se proyectan sobre el relieve. El ajuste no añade colisiones ni cambia la navegación; señalización y estación siguen siendo modelos interpretados. Render y benchmark CI pendientes.

## 0.99.7 RC · Real World Passeig

El Passeig recupera sus 32 farolas originales (67 nodos visuales, incluidas las tres placas de Ràdio 404), ajustadas al terreno de forma individual. La misma iluminación de día/noche y material de bombillas; un único lote de halos y hasta cuatro luces cercanas sin sombras (dos en calidad baja). No se duplican colisiones ni estado, ni se cambian partidas. Modelos y ubicaciones interpretados, no inventario real de farolas. Render y benchmark CI pendientes.

## 0.99.6 RC · Real World Terrain Surfaces

Carreteras, caminos, pavimentos, cauce y vía se recortan por cada triángulo del DEM en vez de interpolar una banda aproximada. Esto evita que las capas se hundan en pendientes; mantiene la superficie física y las rutas. La malla visual aumenta de 94.177 a 121.675 triángulos, benchmark CI superado.

## 0.99.5 RC · Real World Heritage

14 conjuntos de patrimonio ya existentes proyectados sobre el DEM: 40 elementos visuales reutilizados, incluidos los cuatro tejados modernistas y las ocho manecillas animadas del reloj. Se conservan modelos, materiales y estado del juego; son interpretaciones originales, no fotogrametría.

## 0.99.4 RC · Real World Streets

422 cubiertas inclinadas originales para huellas urbanas compatibles, material de teja compartido, 2.822 tramos visuales de caminos OSM y aceras interpretadas sobre el relieve, fachadas de proximidad con contraventanas y alféizares. Conserva huellas, edificios singulares, vías, perfiles y misión. No es fotogrametría ni levantamiento arquitectónico.

## 0.99.3 RC · Real World Urban

1.117 de 1.376 edificios jugables reciben estimaciones de altura a partir de modelos LiDAR oficiales ICGC de 1 m. Se preservan las huellas, la identidad y los edificios singulares o con altura declarada. Las fachadas siguen siendo interpretaciones artísticas; los interiores y misiones no cambian.

## 0.99.2 RC · Real World GEO

Relieve oficial LiDAR ICGC 2021–2023 (origen de datos de 5 m, malla de 14,27 m en la zona jugable) y ortofoto ICGC 2025 georreferenciada. Colisión y renderizado comparten el relieve; se mantiene la geometría urbana y las partidas. Los edificios no son reconstrucciones fotogramétricas. [Datos, atribución y límites](REAL-WORLD-404.md).

## 0.99.1 RC · Colisiones urbanas sobre el relieve

Los vehículos y peatones cercanos con colisión activa reutilizan sus formas físicas en el DEM. El personaje activo no colisiona consigo mismo; actores ocultos, desactivados o lejanos no mantienen cuerpos físicos. Se conserva la simulación autoritativa en coordenadas canónicas y no cambia el guardado. No es una simulación dinámica completa de suspensión ni certificación GOLD.

## 0.99.0 RC · Living World

Candidata de consolidación técnica. El guardado explícito mantiene la pausa si falla, y no permite cambiar de perfil ni cerrar el juego hasta guardar correctamente. Las modificaciones de idioma, gráficos, accesibilidad y radio se revierten cuando no pueden escribirse. Controles de límites de botones en once pantallas y ambos idiomas. Se preserva el formato de los perfiles.

**No certificada GOLD.** Consulta la [matriz de aceptación](GOLD-VALIDATION-404.md) para los requisitos físicos y humanos pendientes, así como las limitaciones funcionales.

## Alpha 0.98.0 · Mystery Archive

El expediente 03:04 permite releer las seis pistas ganadas y los desenlaces desbloqueados. Se accede desde El otro lado o Ecos en el teléfono. Descubrir un final lo guarda en el perfil; repetir la investigación no borra el historial. No se muestran pistas ni desenlaces que el jugador no haya descubierto. Los perfiles anteriores con un final completado migran automáticamente.

[Validación física pendiente y criterios GOLD](GOLD-VALIDATION-404.md).

## Alpha 0.97.1 · Radio Expansion

11 composiciones adicionales originales de 90 segundos: 22 piezas instrumentales y dos boletines ficticios bilingües en las 12 emisoras offline (31 min 6 s de contenido único). La selección recorre cada catálogo antes de repetir, con fundido también entre piezas consecutivas. Se mantienen los índices FM y la biblioteca personal. Más detalles en [RADIO-ENGINE-404](RADIO-ENGINE-404.md).

## Alpha 0.97.0 · Living Calendar

Agenda de cuatro eventos ficticios recurrentes (mercado, lecturas, gastronomía y cineclub), con horarios, destino GPS, presencia de una parte de los vecinos según empleo, necesidades y presupuesto, y asistencia guardada una vez al día. La radio local muestra el evento del día en su pantalla. Las actividades reutilizan los espacios existentes; no son eventos de La Garriga real. Las partidas antiguas migran sin perder datos.

## Alpha 0.96.0 · Neighbourhood Economy

Cuenta personal en castellano y catalán con saldo, recibos pendientes, préstamo y previsión del próximo cobro. Se permiten abonos parciales y amortización de hasta 150 CR, sin crear saldo negativo. Al cambiar de día se liquida el presupuesto vecinal antes de guardar. Las transacciones de Vida libre, el descanso y los servicios incluyen recuperación conjunta del dinero, calendario, necesidades y presupuesto vecinal si la escritura falla. Sin cambiar el formato de la partida. Se conservan el mercado, carreras y alquiler anteriores.

## Alpha 0.95.0 · Living Streets

En Vida libre, los 46 peatones representan vecinos con identidad estable, también al cambiar de día. Sus rutinas consultan horarios, empleo, ocio y descanso. Se calcula como máximo una ruta A* por actualización; al llegar a un destino abierto próximo, el vecino entra y deja de colisionar en la calle. Sale cuando cambia su destino. Los turnos punta ralentizan el tráfico y los servicios de emergencia son obstáculos para los coches. Se conserva la interacción interior abstracta para saltos de hora o GPS y la circulación original en campaña. No se simulan domicilios individuales ni se guardan las ubicaciones instantáneas de cada peatón.

## Alpha 0.94.0 · Driving Dynamics

Cambio automático de cinco marchas con histéresis y cuentarrevoluciones. En el modo Conducción añade una breve interrupción de par durante el cambio; las misiones mantienen su aceleración arcade original. El cambio manual, embrague, calado, limitador, ABS y tracción previos se mantienen. El sonido del motor sigue las RPM y la bicicleta no reproduce el motor. El cuadro muestra la marcha, RPM y emisora. En el relieve se calcula la inclinación con cuatro muestras bajo la huella de las ruedas.

`qa_drivetrain.gd` verifica las cinco marchas, reversa, embrague, calado, RPM, bicicleta, cambio de vehículo y la orientación sobre una pendiente. Los contactos físicos del coche siguen usando el soporte de la 0.92.0; la suspensión de cuatro ruedas todavía es visual. Falta prueba de sensaciones con mando/volante.

## Alpha 0.93.0 · Mediterranean Visuals

El relieve usa materiales diferenciados y un atlas original de tierra mediterránea, teja, piedra y lecho fluvial, más los materiales urbanos ya integrados. Los perfiles gráficos controlan la distancia de detalle; la luz, la lluvia y el cielo de calidad alta siguen el reloj de la partida. Se incorporan árboles y arbustos decorativos deterministas en polígonos verdes, agrupados en MultiMesh y alejados de edificios y calzadas. Los elementos son una interpretación artística, no un inventario de árboles reales. No se alteran las colisiones.

Las pruebas estructurales verifican siete tipos de superficies, atlas, vegetación, respuesta a clima y perfiles. Las pruebas gráficas de CI guardan vistas de día, lluvia y noche. La revisión estética por jugadores sigue abierta.

## Alpha 0.92.0 · Physical Terrain

Activa **Relieve físico en partida** desde el mapa o Vida libre. El personaje y el vehículo activo tienen soporte físico en la malla de elevación DEM (≈ 29 m): gravedad, contacto con la pendiente y barreras de edificios. Las colisiones se cargan por sectores, sin remallar los triángulos. La cámara utiliza la altura física. La simulación principal conserva x/z y el formato de los perfiles; el tráfico y los personajes no controlados siguen en la simulación previa. El coche usa una cápsula de apoyo al terreno además de su colisión arcade original, no una suspensión 3D de cuatro ruedas. El terreno físico aún no sustituye todos los sistemas del distrito.

Pruebas: `qa_terrain_sectors.gd` comprueba la paridad y los contactos de rayos con el DEM; `qa_terrain_live.gd` comprueba ascenso, salto, aterrizaje, circulación y muro real. Pendientes: evaluación humana, vehículos y peatones totalmente integrados en altura y rendimiento físico.

## Alpha 0.91.1 · RADIO-ENGINE-404 Foundation

12 emisoras offline sin DRM, once composiciones instrumentales originales (75 s cada una), dos locuciones ficticias bilingües (catalán/español) y el nuevo selector FM. Abre J → Mercado, banco y radio → Emisoras FM, o desde Opciones → Ràdio 404. La sintonía y el volumen se conservan en cada perfil. En escritorio puedes incorporar tus propios archivos OGG sin DRM a la carpeta personal sin subirlos ni compartirlos.

Consulta [RADIO-ENGINE-404.md](RADIO-ENGINE-404.md) para los créditos, emisoras y límites del primer catálogo. La fase musical completa y la aceptación acústica siguen pendientes.

## Alpha 0.91.0 · Performance Revolution

La geometría de calles y el relieve proyectado se dividen en sectores de 240 m para descartar mallas fuera de cámara; se conservan las superficies y las colisiones. La vista de relieve usa la escala del perfil gráfico, evita dibujar la escena principal oculta y mantiene las copias visibles en lugar de ocultarlas y volver a mostrarlas en cada paso. El modo panorámico y las partidas guardadas siguen siendo compatibles.

Pruebas: `qa_sectors.gd` verifica la paridad de triángulos, la resolución, la visibilidad y las transiciones. El comparador de CI ejecuta la escena plana y el relieve con y sin los cambios. La medición por software no certifica el rendimiento de equipos físicos.

## Alpha 0.90.0 · Unified Living World

**Vida libre → J → Mi barrio · Relieve → Relieve en partida** activa la vista opcional. También está en Mapa y GPS. Camina o conduce con los controles habituales. El reloj, el tráfico, los destinos, el combustible y las compras siguen en la partida. Los puntos dorados siguen el GPS. En interiores, alertas, escenas, transporte público y cámara 2 vuelve la vista habitual. El recorrido panorámico anterior sigue en Relieve 3D · Vallès.

Alquila una habitación en Casa y recibos, marca el Hostal dels Pins y entra con H. E descansa seis horas. Desde la habitación, Casa y recibos → Mercat · GPS permite salir con la ruta marcada. En el Mercat de Caselles (7–22 h) acércate a la estantería izquierda y usa E o Y para comprar el producto indicado. En la calle, cuando aparezca el nombre de un vecino junto al botón de acción, pulsa E o Y para conversar o atender su petición. El encuentro cuenta también para el límite diario del local.

Vida libre recuerda paradas seguras a pie y el aparcamiento del coche azul activo. Si el local está cerrado al cargar, se intenta recuperar la entrada. Se descartan ubicaciones ocupadas o fuera del distrito. Las partidas anteriores siguen siendo válidas.

El relieve proyecta el juego sobre altitudes aproximadas y la pendiente afecta a la aceleración. Las colisiones de la partida mantienen la base plana. La vista simplifica mobiliario y personajes. La prueba qa_world.gd usa posiciones preparadas para los locales, conducción con acelerador y recarga de escena. Falta medir la fluidez en equipos físicos.

## Alpha 0.80.1 · Living World & Realism

**Teléfono → Mapa y GPS → Relieve 3D → Explorar libremente.** Coloca el recorrido en el punto de partida deseado. Camina con W/S y gira con A/D o con los botones. Conducir cambia al vehículo si hay espacio. S frena y da marcha atrás. Espacio frena. Reubicar regresa al punto del recorrido. La vista usa terreno con colisiones, alturas aproximadas y fachadas estilizadas por proximidad. La luz y la adherencia dependen de la hora y la lluvia al entrar. El vehículo usa un volumen de colisión simplificado. La exploración libre no cambia la ubicación de la partida.

**Caminar desde mi posición.** Abre Relieve 3D a pie, en el exterior, antes de iniciar una misión o un turno y sin alerta. En Historia y Encargos puedes caminar hacia el contacto. En Vida libre puedes seguir una marca. La flecha indica la dirección en línea recta. Pulsa Continuar aquí para regresar con el personaje a la posición alcanzada, o Cancelar paseo para conservar el origen. Se comprueban los obstáculos y los límites del escenario. Durante el paseo el reloj está en pausa. La conducción libre, las misiones activas y los interiores conservan sus propios escenarios.

**Vida libre → J → Vecindario.** Consulta qué necesita cada vecino y lleva ese producto en la mochila. En su local puedes venderle una unidad o regalársela si no puede pagarla sin bajar de 40 CR de ahorro. Los regalos mejoran el ánimo y la amistad. Se comparte el límite de un encuentro diario por persona.

**Vida libre → J → Mochila y mercado → Mi puesto.** Marca el GPS, entra con H en el Mercat de Caselles y vuelve al puesto. La licencia cuesta 180 CR y un lote de 12 cajas cuesta 72 CR. Puedes almacenar 36. La demanda depende del clima, el día, el ahorro, el ánimo y la amistad. Decide el precio de una venta al día. El margen mostrado descuenta las cajas vendidas. No incluye la licencia ni el inventario pendiente de vender. Las cajas aparecen en el mostrador y los compradores pagan con sus ahorros.

**Vecindario.** Hasta doce peatones de Vida libre muestran su nombre y destino, rotando entre las 46 fichas. Buscan una ruta por la red peatonal y conservan sus reacciones al tráfico. Los encuentros interiores siguen el horario del local. La posición exacta del peatón no se guarda entre sesiones.

## Alpha 0.70 · Vallès 3D

**Vida libre → J → Profesiones.** Las veinte prácticas conservan cinco familias de controles. Ahora hay reglas por oficio. En inmobiliaria se compara el coste por m², en cocina se ordenan ingredientes por cantidad y en grúa se alinea el gancho durante el retorno. En almacén se descuentan existencias. Si sobrepasas el objetivo de carga o bajas de cero, se reinicia la cuenta y disminuye el plus.

**Vecindario.** Fuera de la jornada y de las comidas, el ahorro, el ánimo y la amistad influyen en las visitas. Un vecino puede preferir la biblioteca, una instalación deportiva o un taller. Se evita citarte en un negocio cerrado. Los desplazamientos entre locales siguen siendo simulados por horario.

**Conducción.** El cuadro muestra cota aproximada y pendiente en el sentido del vehículo. La inclinación del terreno afecta a la aceleración y a la frenada, también en marcha atrás. Se estima sobre 30 metros, con un límite del 18 % para la simulación. En el modo clásico, el suelo y las colisiones mantienen la geometría plana original; la vista de relieve activa el soporte DEM del personaje y vehículo activo.

Teléfono → Mapa y GPS → Relieve 3D. Vista independiente de la red de calles con un recorrido de siete tramos, altura estimada y pendiente. W y S aceleran y frenan sobre una ruta guiada. Usa 360° para observar el entorno. La vista se crea bajo demanda y se libera al salir. El terreno de la campaña sigue siendo plano.

El script de exportación prepara data/terrain.json con dos teselas Terrarium de Mapzen en AWS Open Data, nivel 12, 2073–2074 / 1525. Para desarrollo local, descarga las imágenes como 2073.png y 2074.png y ejecuta LG_TILES=/ruta/a/teselas godot --headless -s res://elevation.gd en premium-godot. Alturas interpoladas a partir de una malla de unos 29 m, aproximadas a escala de barrio. Huellas y calles © OpenStreetMap contributors (ODbL). Europe terrain data produced using Copernicus data and information funded by the European Union - EU-DEM layers. [Mapzen / Terrain Tiles](https://registry.opendata.aws/terrain-tiles/) · [Attribution](https://github.com/tilezen/joerd/blob/master/docs/attribution.md).

## Alpha 0.60 · Vallès

- **Vida libre → J → Profesiones.** En el segundo destino pulsa E a pie. Elige la entrega habitual o la práctica para ganar hasta 90 CR adicionales. Las veinte ofertas se reparten entre cinco ejercicios de comparación, interruptores, secuencias, frenada y carga. Cada error resta 15 CR al plus hasta un mínimo de 20.
- **Vida libre → J → Vecindario → Invitación del día.** Consulta el ánimo, el ahorro y el destino del vecino. Marca el GPS, entra con H y vuelve a la invitación para quedar. El cálculo diario utiliza el calendario del juego y las relaciones guardadas.
- **Conducción → Escuela y asistencias.** Una vez dentro del coche, vuelve por J → Modos de juego → Conducción. Activa la prueba y detente dos segundos en cada uno de los siete destinos. El récord se guarda. El ABS y el control de tracción son ayudas simplificadas. La velocidad, las multas y los daños restan puntos.
- **El otro lado → J → Cuaderno de frecuencias.** Investiga la señal para descubrir un tercer desenlace opcional.
- La plaza y el andén incorporan detalles artísticos sobre el callejero anterior. El terreno sigue plano. El reloj emite una campanada entre las 8 y las 21 h si estás cerca de la iglesia.

## Alpha 0.50 · Modos de juego

Desde el inicio o la pausa entra en **Modos de juego**. La partida anterior conserva su modalidad. Las nuevas opciones son voluntarias y comparten el saldo, los vehículos y las propiedades del perfil. Cambiar de modalidad durante una misión requiere confirmación. Puedes elegir otro perfil para jugar de forma independiente.

- **Historia** conserva la campaña de 45 capítulos. También puedes volver al prólogo y a la exploración clásica.
- **Vida libre** abre la agenda con J. En Profesiones elige una de las veinte ofertas. Marca el GPS, acércate a pie al exterior y pulsa E para fichar dentro del horario. Marca el segundo punto y decide la entrega. Cada profesión usa este formato con un supuesto propio. Hay una nómina por día, ascensos por cada tres aciertos hasta el nivel cinco y despido por dos fallos consecutivos.
- **Casa y recibos** permite alquilar en el Hostal dels Pins, instalar un escritorio y solicitar un préstamo. El calendario avanza en Vida libre. Cada semana representa una estación. Puedes desactivar las necesidades o aumentar el ritmo. Entra con H para comprar provisiones, conversar desde Vecindario o jugar. Hay 46 fichas de vecinos con destinos por horario y memoria individual. El encuentro se representa dentro del local, sin simular cada desplazamiento puerta a puerta.
- **Ocio y horarios** ofrece dardos en el Bar del Silenci, comida, un corto mudo original en el Ateneu de 17 a 23 h y un mercado de sábado. Para acceder a la actividad, entra a pie y vuelve a abrir esta sección.
- **Conducción** incluye cambio automático o manual con teclado. Mantén 0 y pulsa 1–5 para cambiar, 6 para arrancar tras calar, 7–9 para señalizar, menos para largas y C para cambiar de vista. J → Modos de juego → Conducción permite cambiar opciones o pedir asistencia en parado. La estación del polígono reposta, lava y repara. El retrovisor añade una segunda cámara opcional. Para volante se requiere que el sistema lo presente como mando con dirección X y pedales en los gatillos. Sin certificación de hardware.
- **El otro lado** es una investigación ficticia opcional de seis pistas con tres desenlaces. Sigue el GPS, acércate a pie e investiga con E. Abre J para consultar la pista o regresar. Las 03:04 pertenecen a la investigación. No se pierde la hora cotidiana.

La geometría urbana sigue basándose en el distrito de la 0.40. El terreno de circulación permanece plano. No hay expansión regional ni medición certificada de GPU física. La versión web se valida con Chromium en CI. Las pruebas de profesiones y pistas simulan posiciones.

**Alpha 0.40 · Living City** · Abre J → Barrio → Exploración libre. Vuelve a Barrio y abre Ciudad viva → Pasaporte del Vallès. Acércate a pie al marcador de cada una de las 13 paradas, desde la estación hasta la zona industrial. Cada sello se guarda. Puedes desplazarte en coche entre visitas. La ruta sigue puntos próximos a las referencias de la cartografía local. Las fachadas son interpretaciones artísticas.

- **Trabajo** · Taxi, reparto y asistencia. Detén el mismo coche dos segundos en cada uno de los tres destinos. Tienes cinco minutos. Cambiar la marca pausa el turno. Usa Retomar GPS en Barrio. Se guarda cada parada, sin guardar la posición del vehículo. Al cargar puedes escoger otro coche. Cambiar de modo, ser perseguido o recuperar el vehículo cancela el turno.
- **Barrio** · Habla con peatones a pie. En Vivienda y taller puedes comprar, gestionar y vender. Los traspasos incluyen la caja. Acércate a pie a una de las seis paradas y abre Bus para elegir Exprés o Panoràmic. El modo panorámico usa la red viaria en una secuencia acelerada. Puedes saltarla con la acción de interacción. El coche se queda en origen. El tren recorre una ruta cinematográfica hasta una parada ficticia.
- **Ciudad viva** · Consulta y paga multas, localiza servicios y equipa el coche inicial con neumáticos de lluvia desde el interior del Taller del Vallès. Las ventajas de agarre y las multas se limitan a exploración libre. En el café de la estación o en el bar, pulsa J para jugar a Señal.
- **Pruebas** · Ejecuta el guion premium-godot/export.sh desde la raíz en Linux. Incluye la regresión OMEGA y las pruebas de barrio en un perfil temporal. Las pruebas de barrio simulan posiciones, comprueban los 30 trayectos dirigidos del bus y validan guardado y cobros. No certifican el rendimiento de una GPU física.

**Alpha 0.22** · Teléfono → Mapa y GPS → Ruta comercial. Recorre Mercat de Caselles, Bar del Silenci, Taller del Vallès y Motors del Passeig en orden durante el horario común de 9 a 21 h. Entra y sal a pie con H, usa E para el servicio. El recorrido de exploración es opcional, paga 180 CR y se reinicia al cerrar el juego. Aparca el Turó GT a menos de 12 m del taller. Los vehículos comprados se recogen en G. Los cuatro establecimientos son ficticios y las entradas son puntos del callejero, con interiores independientes cargados bajo demanda.

**Alpha 0.21** · perfiles web y fachadas progresivas. Conserva Radio 404, cinco ambientes, terrazas, conducción revisada, GPS y La llave del puente. Abre Teléfono → Mapa y GPS para comenzar la investigación. Cada exportación web identifica su contenido en `version.json`. La actualización conserva los perfiles y se aplica al volver a abrir el juego.

**Historial · Alpha 0.14** · En OVERDRIVE, los daños y la transferencia de peso influyen en la frenada y el agarre. En la campaña, el tráfico frena progresivamente y el indicador del rival avisa antes del ataque. Consulta [las pruebas de esta edición](qa/014/README.md).

**Omega 404 · OVERDRIVE.** Desde Inicio elige OVERDRIVE / El Passeig. Usa Tab para alternar carrera y huida, R para reiniciar y Esc para volver. El piloto guarda sus récords por separado. Consulta la [guía de prueba](HUMAN_PLAYTEST.md), los [resultados](QA-404.md) y el [estado de aceptación](ACCEPTANCE_GATES.md).
**En móvil.** Abre [Jugar](https://ivan7800.github.io/La-Garriga-404/premium/) en el navegador y usa la pantalla horizontal. En OVERDRIVE, mantén GAS o FRENO pulsado; puedes combinar GAS con las flechas para girar. ATRÁS, N₂O y ± completan los controles.
La web también se puede instalar gratis desde el navegador: pulsa **Instalar gratis** en la página principal. En iPhone o iPad, abre el sitio en Safari y elige **Compartir → Añadir a pantalla de inicio**. No requiere tienda ni pago.

**El Passeig · 5 ambientes** está en inicio y pausa. Selecciona mediodía, atardecer, lluvia, noche o noche con lluvia. «Otra vista» recorre cuatro cámaras. «Volver» restaura la escena y «Usar clima» continúa la partida con ese tiempo y hora. La vista previa pausa la acción. El tramo de 300 m también está en el mundo jugable y se recorre sin teletransporte.

**Perfiles.** El ejecutable normal usa el renderizador de compatibilidad. En PC con soporte Vulkan prueba `PC-Ultra.cmd` o `sh pc-ultra.sh` desde el ZIP extraído para activar Forward+ con oclusión ambiental, reflejos de pantalla y niebla volumétrica. Si falla, abre el ejecutable normal y selecciona Deck. Los perfiles son objetivos visuales sin certificación de rendimiento. La versión web arranca en calidad Web con perfiles nuevos.

**Català.** A inici o pausa, obre «El Passeig · 5 ambients». Tria la llum, prem «Altra vista» per canviar de càmera, «Torna» per recuperar la partida o «Aplica el clima» per continuar amb aquest ambient.

**Medición física.** Desde el ZIP descomprimido ejecuta `Medir-GPU.cmd` o `sh medir-gpu.sh`. Mantén la ventana activa durante cinco tramos de 60 segundos. El JSON y CSV se escriben en la carpeta de datos LaGarrigaVice404-Premium. Anota el equipo y confirma que el adaptador del JSON corresponde a tu GPU.

**Opciones → Accesibilidad y sonido.** Cambia 14 letras físicas, invierte el eje vertical, activa carrera automática o contraste del HUD, desactiva los relámpagos y ajusta por separado radio, motor con sirena y lluvia. Se conserva por perfil. En teclado, J, P y M están reservadas. Con mando se mantienen los controles originales.

**Guardado por paradas.** Historia y encargos recuperan la última parada de la misión activa. El tramo entre dos paradas se repite al cargar. La partida recupera el temporizador y la alerta guardados. Las misiones de conducción se reanudan con el coche base. Cambiar de modo pide confirmación si se abandona una misión. Los perfiles anteriores siguen siendo compatibles con la lectura de los datos que guardaban.

**Consolidación.** Se mantienen el salpicadero de Vespre y su limpiaparabrisas. Carrers aporta el GPS a pie en exploración libre, materiales de calle, detalles del personaje y 32 fachadas rotuladas adicionales. Hay 35 destinos jugables. Se han unificado las rutas de instalación en Alpha013. La revisión de hardware y la aceptación humana siguen pendientes.


[Jugar](https://ivan7800.github.io/La-Garriga-404/premium/) · [Windows x64](https://ivan7800.github.io/La-Garriga-404/downloads/Windows.zip) · [Linux x64](https://ivan7800.github.io/La-Garriga-404/downloads/Linux.zip) · [Instalador Windows sin firma](https://ivan7800.github.io/La-Garriga-404/downloads/LaGarriga-Setup-x64.exe) · [AppImage](https://ivan7800.github.io/La-Garriga-404/downloads/LaGarriga-x86_64.AppImage) · [Guía ES / CA](premium-godot/README.md) · [QA](premium-godot/QA-ALPHA-0.13.txt) · [Pruebas físicas](QA-FISICA-012.md)

[Antes · Ecos](qa/ecos-before.jpg) · [El Passeig](https://ivan7800.github.io/La-Garriga-404/passeig.png) · [Noche](https://ivan7800.github.io/La-Garriga-404/vespre.png) · [Conducción](https://ivan7800.github.io/La-Garriga-404/cockpit.png) · [Primer plano](https://ivan7800.github.io/La-Garriga-404/scene.png) · [Cafè de l’Estació](https://ivan7800.github.io/La-Garriga-404/room0.png) · [Arxiu del Nord](https://ivan7800.github.io/La-Garriga-404/room16.png) · [Sala Fosca](https://ivan7800.github.io/La-Garriga-404/room34.png)

Pulsa **J → Ecos** después de una decisión y sigue la pista del sobre. Entra con **H** y consulta Ecos dentro del local. Para probar los dos retos nuevos busca Ràdio Riu o Sala Fosca en el directorio. Al volante, abre **J** para revisar el desgaste del motor, la dirección, los frenos y los neumáticos.

[Vehículos](https://ivan7800.github.io/La-Garriga-404/fleet.png) · J → Mercado, banco y radio → Concesionario. Compra y pide el vehículo a pie junto al garaje G. Visita las bibliotecas y los gimnasios para acceder a los retos desde el teléfono.

Abre **Historia y teléfono → Historia** para iniciar la campaña de 45 capítulos breves. Pulsa **J** durante la partida para acceder al mercado y a los 80 encargos. Consulta la [hoja de ruta](ROADMAP-GOLD-404.md).

El desarrollo principal está en `premium-godot/`. La compilación de Pages incluye el juego Godot, los paquetes de escritorio y la edición clásica con sus controles táctiles. Cada edición usa sus propios guardados.

## Edición clásica · RC4.2

Mundo abierto urbano 3D original ambientado en La Garriga (Barcelona), con cartografía real de OpenStreetMap, coches deportivos y de lujo, cámaras de cabina, garaje, personalización, tráfico, peatones, policía, misiones e interiores prototipo.

## Jugar

[GitHub Pages](https://ivan7800.github.io/La-Garriga-404/) · [Abrir el clásico](https://ivan7800.github.io/La-Garriga-404/classic/).

También puedes descargar el repositorio y abrir `index.html` directamente en un navegador con WebGL.

## Desarrollo de la edición clásica

- `src/`: código fuente modular.
- `data/`: cartografía OSM y sus datos de procedencia en `OSM-SOURCE.json`.
- `tests/`: pruebas de regresión.
- `legacy/`: RC1 y RC2 originales.
- `evidence/`: capturas y evidencia de QA.
- [Guía de juego](LEEME.md) · [QA de RC4.0](QA-RC4.0.md) · [QA de RC3](QA-RC3.md) · [Importar cartografía](IMPORTAR-OSM.md) · [Atribución y licencias](ATTRIBUTION.md).

Node.js 22 recomendado (no requiere instalar dependencias para compilar ni para las pruebas unitarias):

```bash
node build.mjs
cp LA-GARRIGA-VICE-404.html index.html
node --test tests/*.test.mjs
```

En Windows PowerShell, sustituir `cp` por `Copy-Item`.

## Release y próximos pasos

`main` conserva la versión publicable. GitHub Actions recompila y ejecuta las pruebas antes del despliegue de Pages. Para activar Pages por primera vez, seleccionar GitHub Actions en Settings → Pages si no aparece configurado.

RC4.0 inicia Urban Life corrigiendo la dirección e introduciendo controles coherentes para teclado, táctil y mando. Conserva el contenido de RC3 y el progreso guardado en el mismo origen. Sigue siendo una **preview**, no una versión GOLD. Los modelos arquitectónicos son interpretaciones; quedan pendientes la aceptación humana en navegadores y dispositivos físicos, la optimización y la fidelidad al terreno. El objetivo es continuar el desarrollo desde este repositorio.

Datos cartográficos © colaboradores de OpenStreetMap, ODbL 1.0; consultar ATTRIBUTION.md.

### Alpha 0.13.1 · Arranque y rendimiento

Extrae el ZIP en una carpeta nueva y abre `JUGAR-LIGERO.cmd` o `sh jugar-ligero.sh`. El perfil Ligero está pensado para Intel UHD. Mantiene las colisiones y las rutas de tráfico. El contador de FPS se puede ocultar en Opciones.

Al exportar, `premium-godot/export.sh` ejecuta `godot --headless --script res://bake_sectors.gd` desde el proyecto. Los sectores comprimidos se generan localmente y se incluyen en el PCK. Repite el comando si modificas la geometría o los datos. Sin la carpeta sectors se usa la generación original de fachadas en el editor. La prueba de cinco escenas usa Ligero por defecto. Añade `--deck` después de `--benchmark` para repetirla en Deck.

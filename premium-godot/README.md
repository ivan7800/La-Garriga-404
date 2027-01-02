# La Garriga Vice 404 · El precio del silencio

**0.99.8 RC · Real World Transport · Godot 4.8** · [Navegador](https://ivan7800.github.io/La-Garriga-404/premium/) · [Windows x64](https://ivan7800.github.io/La-Garriga-404/downloads/Windows.zip) · [Linux x64](https://ivan7800.github.io/La-Garriga-404/downloads/Linux.zip) · [Clásico RC4.2](https://ivan7800.github.io/La-Garriga-404/classic/)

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

Relieve oficial LiDAR ICGC 2021–2023 (origen de datos de 5 m, malla de 14,27 m en la zona jugable) y ortofoto ICGC 2025 georreferenciada. Colisión y renderizado comparten el relieve; se mantiene la geometría urbana y las partidas. Los edificios no son reconstrucciones fotogramétricas. [Datos, atribución y límites](../REAL-WORLD-404.md).

## 0.99.1 RC · Colisiones urbanas sobre el relieve

Los vehículos y peatones cercanos con colisión activa reutilizan sus formas físicas en el DEM. El personaje activo no colisiona consigo mismo; actores ocultos, desactivados o lejanos no mantienen cuerpos físicos. Se conserva la simulación autoritativa en coordenadas canónicas y no cambia el guardado. No es una simulación dinámica completa de suspensión ni certificación GOLD.

## 0.99.0 RC · Living World

Candidata de consolidación técnica. El guardado explícito mantiene la pausa si falla, y no permite cambiar de perfil ni cerrar el juego hasta guardar correctamente. Las modificaciones de idioma, gráficos, accesibilidad y radio se revierten cuando no pueden escribirse. Controles de límites de botones en once pantallas y ambos idiomas. Se preserva el formato de los perfiles.

**No certificada GOLD.** Consulta la [matriz de aceptación](../GOLD-VALIDATION-404.md) para los requisitos físicos y humanos pendientes, así como las limitaciones funcionales.

## Alpha 0.98.0 · Mystery Archive

El expediente 03:04 permite releer las seis pistas ganadas y los desenlaces desbloqueados. Se accede desde El otro lado o Ecos en el teléfono. Descubrir un final lo guarda en el perfil; repetir la investigación no borra el historial. No se muestran pistas ni desenlaces que el jugador no haya descubierto. Los perfiles anteriores con un final completado migran automáticamente.

[Validación física pendiente y criterios GOLD](../GOLD-VALIDATION-404.md).

## Alpha 0.97.1 · Radio Expansion

11 composiciones adicionales originales de 90 segundos: 22 piezas instrumentales y dos boletines ficticios bilingües en las 12 emisoras offline (31 min 6 s de contenido único). La selección recorre cada catálogo antes de repetir, con fundido también entre piezas consecutivas. Se mantienen los índices FM y la biblioteca personal. Más detalles en [RADIO-ENGINE-404](../RADIO-ENGINE-404.md).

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

Consulta [RADIO-ENGINE-404.md](../RADIO-ENGINE-404.md) para los créditos, emisoras y límites del primer catálogo. La fase musical completa y la aceptación acústica siguen pendientes.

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

**Alpha 0.21** · Radio 404, cinco ambientes, terrazas, conducción revisada, GPS y La llave del puente. Abre Teléfono → Mapa y GPS para comenzar la investigación. Cada exportación web identifica su contenido en `version.json`. La actualización conserva los perfiles y se aplica al volver a abrir el juego.

**Historial · Alpha 0.14** · La suspensión redistribuye la carga entre ruedas y las averías laterales reducen el agarre. En OVERDRIVE, V desactiva el impulso de cámara, las chispas y el cambio dinámico de campo visual. En combate, el aviso de ataque da tiempo a cubrirse. Una pulsación de golpe en los últimos 100 ms de recuperación se conserva hasta que termina el movimiento.

## Piloto OVERDRIVE · Alpha

En el menú de inicio elige **OVERDRIVE / El Passeig**. También puedes iniciar el ejecutable con `-- --overdrive` o `-- --overdrive --chase`. La carrera enfrenta a dos coches por seis controles. En Huida evita que la patrulla se mantenga a menos de 6,33 m durante dos segundos. Cruza todas las puertas en menos de 60 s. El reloj comienza al acelerar o retroceder. Los tiempos se separan por perfil, modo y firme en overdrive-N.json. Las partidas de historia no cambian.

WASD o flechas para acelerar, frenar, retroceder y girar. Espacio para derrapar, Mayús para nitro. Con mando usa los gatillos, el stick izquierdo, A y B. Tab o Y cambia de modo y reinicia. R o Back reinicia. L antes de salir alterna el firme mojado. V desactiva vibración, humo y variación de campo visual. M silencia. Esc o Start regresa al inicio. En móvil abre el juego en el navegador y gira la pantalla en horizontal. Mantén pulsados GAS, FRENO, N₂O o las flechas de dirección; puedes combinar el acelerador con el giro. ATRÁS retrocede y ± cambia el tamaño de los controles. Evita los bolardos y frena antes de la bifurcación. La asistencia del modo historia está en J → Pedir coche al contacto, a pie junto al contacto antes de aceptar un trayecto. Espera si hay tráfico.

En Opciones, Resolución dinámica reduce la escala 3D con carga sostenida y la recupera de forma gradual. Se mantiene la calidad elegida como límite. Para restaurar una partida tras un fallo, conserva primero una copia de la carpeta completa LaGarrigaVice404-Premium. Al abrir el perfil se selecciona la copia válida más reciente. No mezcles archivos de distintos perfiles.

**Català.** Al menú inicial tria OVERDRIVE. Passa per sis portes abans del rival o evita que la patrulla t’intercepti durant dos segons. Tab canvia de mode, R reinicia, L activa el ferm mullat abans de sortir, V redueix moviment i vibració, M silencia i Esc torna a l’inici. Accelera amb W, frena amb S, gira amb A/D, derrapa amb espai i prem Maj per al nitro. Al mòbil obre el navegador i gira la pantalla en horitzontal. Mantén premuts GAS, FRE o les fletxes; pots accelerar i girar alhora. ENRERE posa la marxa enrere i ± canvia la mida dels controls. A la història, demana assistència a peu al contacte amb J abans de començar.
**Instalación web gratuita.** En Android y escritorio, pulsa **Instalar gratis** en la portada o usa el menú del navegador. En iPhone y iPad, usa Safari → Compartir → Añadir a pantalla de inicio. La primera carga necesita conexión. Después, el navegador puede conservar los recursos descargados para abrir el juego sin conexión mientras mantenga su caché. No hay APK ni coste de tienda.

**Instal·lació web gratuïta.** A Android i escriptori, prem **Instal·la gratis** a la portada o fes servir el menú del navegador. A iPhone i iPad, obre Compartir a Safari i tria Afegir a la pantalla d’inici. La primera càrrega necessita connexió; després el navegador pot conservar els recursos descarregats mentre mantingui la memòria cau.

**Intel UHD y equipos modestos.** Extrae todo el ZIP en una carpeta nueva. Abre `JUGAR-LIGERO.cmd` en Windows o `sh jugar-ligero.sh` en Linux. Arranca en ventana de 1280 × 720, con escala 3D del 60 %, fachadas simplificadas, sombras solares desactivadas y contador FPS. Puedes cambiar el perfil en Opciones. El arranque normal conserva la calidad guardada y detecta Intel UHD en perfiles nuevos. Medir-GPU prueba el modo ligero.
**El Passeig · 4 ambientes** está en inicio y pausa. Selecciona mediodía, atardecer, lluvia o noche. «Otra vista» recorre cuatro cámaras. «Volver» restaura la escena y «Usar clima» continúa la partida con ese tiempo y hora. La vista previa pausa la acción. El tramo de 300 m también está en el mundo jugable y se recorre sin teletransporte.

**Perfiles.** El ejecutable normal usa el renderizador de compatibilidad. En PC con soporte Vulkan prueba `PC-Ultra.cmd` o `sh pc-ultra.sh` desde el ZIP extraído para activar Forward+ con oclusión ambiental, reflejos de pantalla y niebla volumétrica. Si falla, abre el ejecutable normal y selecciona Deck. Los perfiles son objetivos visuales sin certificación de rendimiento. La versión web arranca en calidad Ligero · UHD con perfiles nuevos.

**Català.** A inici o pausa, obre «El Passeig · 4 ambients». Tria la llum, prem «Altra vista» per canviar de càmera, «Torna» per recuperar la partida o «Aplica el clima» per continuar amb aquest ambient.

**Medición física.** Desde el ZIP descomprimido ejecuta `Medir-GPU.cmd` o `sh medir-gpu.sh`. Mantén la ventana activa durante cinco tramos de 60 segundos. El JSON y CSV se escriben en la carpeta de datos LaGarrigaVice404-Premium. Anota el equipo y confirma que el adaptador del JSON corresponde a tu GPU.

**Opciones → Accesibilidad y sonido.** Cambia 14 letras físicas, invierte el eje vertical, activa carrera automática o contraste del HUD, desactiva los relámpagos y ajusta por separado radio, motor con sirena y lluvia. Se conserva por perfil. En teclado, J, P y M están reservadas. Con mando se mantienen los controles originales.

**Guardado por paradas.** Historia y encargos recuperan la última parada de la misión activa. El tramo entre dos paradas se repite al cargar. La partida recupera el temporizador y la alerta guardados. Las misiones de conducción se reanudan con el coche base. Cambiar de modo pide confirmación si se abandona una misión. Los perfiles anteriores siguen siendo compatibles con la lectura de los datos que guardaban.

**Consolidación.** Se mantienen el salpicadero de Vespre y su limpiaparabrisas. Carrers aporta el GPS a pie en exploración libre, materiales de calle, detalles del personaje y 32 fachadas rotuladas adicionales. Hay 35 destinos jugables. Se han unificado las rutas de instalación en Alpha013. La revisión de hardware y la aceptación humana siguen pendientes.


## Vespre

En coche, pulsa C dos veces desde la cámara de seguimiento para ver el volante y los instrumentos. En lluvia se activa el limpiaparabrisas. Los vehículos con carrocería GLB se deforman al chocar. Repara en el taller con F. Los escaparates son decorativos.

Amb cotxe, prem C dues vegades des de la vista de seguiment. Quan plou funciona el netejaparabrises. Al taller, prem F per reparar la carrosseria.

Texturas CC0 incluidas en art. Ladrillo Bricks25 y áridos Gravel04 de CC0Textures y hierba de linolafett, en las versiones en gris de [scikit-image 0.30.0](https://github.com/scikit-image/scikit-image/blob/v0.30.0/skimage/data/_fetchers.py). Se combinan con los tonos de los edificios, el pavimento y los parques.

## Mediterrani

En Gráficos, Ligero · UHD reduce la resolución 3D al 60 % y prescinde de sombras solares. Deck usa el 83 % con sombras cercanas. PC High y Ultra usan resolución completa y MSAA 2× y 4× respectivamente. Son perfiles orientativos pendientes de pruebas en equipos físicos.

Los 25 vehículos del concesionario comparten cinco carrocerías originales. Para regenerarlas desde este directorio utiliza Blender 4.3 con `blender -b --python maker09.py` y vuelve a importar el proyecto en Godot. Las fachadas y el horizonte son interpretaciones artísticas.

A Gràfics pots escollir Lleuger · UHD, Deck o PC. Si la imatge va a salts, prova Lleuger · UHD. Es mantenen els perfils i les partides.

## Ecos · Guía rápida

- Pulsa **J → Mapa y GPS → Directorio de locales** entre misiones. Elige un destino y entra a pie con **H**. Se carga únicamente ese interior. Usa **E** para el servicio y **H** para volver a la calle.
- En **Discos de Vinil**, **Estudi del Vallès**, **Ràdio Riu** y **El Tocadiscos** elige **J → Reto / Melodía**. Repite las notas cuando aparezca «Tu turno». También puedes guiarte por los nombres de las notas sin sonido.
- En los cuatro estudios de fotografía, entre **Estudi de Banys** y **Sala Fosca**, abre **J → Reto / Revelado**. Ajusta la exposición para mover juntos los niveles de luces y sombras. El contraste los mueve en direcciones opuestas. Revela la placa cuando ambos marquen cero. Cada uno de los 16 retos del mapa paga 220 CR una vez por perfil.
- Tras las decisiones de los capítulos 7, 17, 24, 34 y 44 abre **J → Ecos**. Marca el destino entre misiones y recoge la carta dentro del establecimiento desde el mismo menú. Publicar permite conseguir dos botiquines por carta y un extra de 75 CR por encargo. Callar da acceso a 320 CR por carta y al descuento del 25 % en merienda, curas, alojamiento y gimnasio, con redondeo. Los beneficios recurrentes de cada tipo se activan al recoger el primer sobre correspondiente y no se acumulan. Las partidas anteriores conservan sus votos. Solo las decisiones nuevas generan cartas.
- Los impactos frontales afectan al motor, los traseros a los frenos y los laterales a la dirección y los neumáticos. Consulta el desgaste en **J** al conducir. Las barras indican la capacidad restante. Para reparar, aparca sin alerta en **T** y pulsa **F**. Los daños de los vehículos propios se conservan al guardar. Las entregas del contacto incluyen asistencia.

### Guia ràpida d’Ecos

Obre **J → Mapa i GPS → Directori de locals** entre missions. Entra i surt amb **H**. Prem **E** per fer servir el servei del local. A les botigues de música, obre **J → Repte / Melodia** i repeteix les notes quan vegis «Et toca». Als estudis, obre **J → Repte / Revelatge** i ajusta l’exposició i el contrast fins a tenir les llums i les ombres a zero. Cada repte paga 220 CR un sol cop.

Després de decidir, consulta **J → Ecos** i recull el sobre dins del local indicat. Publicar permet aconseguir dues farmacioles i un suplement de 75 CR per encàrrec. Callar permet aconseguir 320 CR i un descompte del 25 % als serveis de pagament. Els avantatges recurrents de cada tipus no se sumen. Consulta el desgast amb **J** i repara el vehicle aturat a **T** amb **F** quan no hi hagi cap alerta.

## Historial · Alpha 0.8 · Congost

Abre **J → Mercado, banco y radio → Concesionario**. Las cinco páginas ofrecen 25 variantes paramétricas nuevas entre urbanos, berlinas, GT, todoterrenos y camionetas. Compra un modelo y vuelve a pulsar su nombre a pie en G para conducirlo. Cada variante tiene dimensiones, batalla, masa, potencia y velocidad propias. El agarre en mojado reduce la aceleración y aumenta el deslizamiento lateral. Los cinco vehículos anteriores se mantienen. El tráfico usa 24 de las carrocerías nuevas, con física simplificada al tomar prestado un vehículo.

En las cuatro bibliotecas y los cuatro gimnasios entra con H y elige **J → Reto del local**. En el archivo busca 123 sumando a dos ruedas cada vez. En el gimnasio pulsa Golpear al cruzar el verde tres veces en cinco intentos. Cada local paga 220 CR una vez por perfil. Puedes repetir para practicar. Los interiores siguen compartiendo la envolvente y cuentan con variantes de distribución.

En doce capítulos debes recoger un indicio antes de la entrega. Sigue el indicador 1/2 y 2/2. En las alertas de nivel 4 y 5 un tercer coche busca un cruce en tu trayectoria. Hay cinco grupos con distintas distancias de flanqueo y ritmos de ataque.

La calidad normal usa una escala interna del 83 % en 3D y conserva la interfaz a resolución completa. La calidad Ultra renderiza al 100 % con MSAA 4×. En equipos lentos prueba el perfil bajo al 60 % sin sombras. No se han certificado requisitos de hardware.

### Guia de Congost

Obre **J → Mercat, banc i ràdio → Concessionari**. Compra el model i demana’l a peu al garatge G. Entra en una biblioteca o un gimnàs amb H i tria **J → Repte del local**. A l’arxiu combina les rodes per obtenir 123. Al gimnàs encerta tres cops a la zona verda en cinc intents. Cada local paga 220 CR el primer cop. En dotze capítols cal recollir una pista abans del lliurament.

## Novedades de la Alpha 0.8 inicial

El protagonista usa un esqueleto de 15 huesos con movimiento procedural, respiración y parpadeo. En El Passeig hay árboles con ramas y hojas movidas por el viento, bancos, arcos y mosaicos. Los edificios y personajes mantienen una estética estilizada.

- **Historia y teléfono → Historia** incluye 15 capítulos nuevos tras el cierre de la primera investigación. Una partida que terminó la historia anterior continúa desde el capítulo 31. Los encargos 41 a 80 requieren validar dos paradas en orden.
- **J → Mapa y GPS → Directorio de locales** ofrece 35 accesos. Seleccionar uno cambia a exploración libre entre misiones. Pulsa H a pie para entrar o salir y E para usar el servicio. Los locales comparten sala y módulos de mobiliario. Busca las pistas en las cuatro bibliotecas y los negativos en cuatro estudios.
- **J → Mercado, banco y radio** permite ingresar y retirar 500 CR, cambiar entre seis bucles musicales originales y mejorar motor, frenos y pintura del Turó GT estacionado en T. Los ajustes se conservan por perfil. La radio suena al conducir o en las tiendas de música.
- **C** alterna entre seis vistas en vehículo, incluidas las de capó, trasera y panorámica. La presión policial escala hasta cinco con impactos durante la persecución.

## Funciones de la Alpha 0.7

- Cada conversación de historia tiene tres planos de cámara en el propio escenario. Salta la escena con espacio, A o tocando el centro de la pantalla. La acción y los plazos se detienen durante la conversación.
- El teléfono cuenta el tiempo de historia desde esta actualización, incluidas las escenas y los reintentos. Excluye pausas, prólogo y encargos. Activa FPS en Opciones para consultar el rendimiento durante la partida.
- El mapa usa calles y caminos a pie. En una misión de conducción, acércate a menos de ocho metros del contacto a pie y selecciona **J → Pedir coche al contacto**. La entrega requiere espacio libre. El coche se entrega reparado, con al menos un 55 % de combustible y orientado hacia el destino.
- Se han añadido torres a Sant Esteve y la Doma, rótulos en el Ayuntamiento, la biblioteca y la estación, y ajustes de fachada para dejar paso en calles estrechas. Son interpretaciones artísticas.
- Los coches del garaje responden al ángulo del choque, al desplazamiento lateral y al pavimento mojado. Cada rueda tiene su propio muelle visual. El capó se deforma según el daño acumulado. El motor empieza a humear al 65 %.
- Los peatones se detienen, consultan el teléfono o cambian de paso según la hora, las alertas y la lluvia. El tráfico intenta dejar espacio al cruzarse de frente.

## Primeros cinco minutos

Pulsa **Jugar** para empezar el prólogo en El Passeig. Camina hasta el coche azul y pulsa E. Sigue las guías amarillas hasta Plaça del Silenci. Frena con espacio y baja del coche con E para completar la primera entrega a pie. El prólogo continúa con el sobre, el robo de Fúria, el alijo y las tres paradas del Vallès. Al terminar el prólogo se activa Historia.

Para entrar directamente en la trama pulsa **Historia y teléfono → Historia** en el menú inicial. También puedes abrir el teléfono con J durante una partida. Elige Historia o Encargos y sigue la marca dorada. Pulsa E junto al contacto para recibir la misión y E de nuevo en el destino. Cuando el mensaje diga “Aparca”, hazlo al volante y totalmente parado. Los trayectos a pie se hacen sin entrar en un coche. Si el coche queda lejos, R recupera al personaje y el vehículo y cancela el objetivo en curso.

El teléfono muestra las estadísticas, permite gastar créditos, elegir el modo y consultar el mapa. El destino de misión tiene prioridad sobre los puntos manuales. Un cambio de modo reinicia el tramo en curso. El selector de perfiles permite cargar otra partida o iniciar una en un perfil libre. El perfil 1 conserva las partidas de las versiones 0.5 y 0.6.

## Instalación

En navegador se requiere WebGL 2. Usa la pantalla horizontal para los botones táctiles. En escritorio extrae **todo** el ZIP. Mantén juntos LaGarriga.pck y el ejecutable. [Sumas de verificación](https://ivan7800.github.io/La-Garriga-404/downloads/SHA256.txt).

- Windows x64. Abre LaGarriga.exe directamente. Instalar.cmd realiza una copia opcional en %LOCALAPPDATA%\\LaGarrigaVice404\\Alpha09 y arranca el juego.
- Linux x64. Ejecuta `chmod +x LaGarriga.x86_64 && ./LaGarriga.x86_64`. Para instalar por usuario usa `bash instalar.sh`. El destino predeterminado es ~/.local/share/LaGarrigaVice404/Alpha09.
- Los instaladores rechazan destinos existentes. Para actualizar, conserva una copia anterior, descarga el ZIP nuevo y extrae en otra carpeta. Las partidas se almacenan aparte. Los paquetes carecen de firma.
- Desarrollo. Abre premium-godot/project.godot con Godot 4.8 o ejecuta `godot --path premium-godot` desde la raíz. La edición clásica es independiente y utiliza sus propios guardados.

## Controles

| Teclado | Mando | Acción |
|---|---|---|
| WASD o flechas | Stick izquierdo | Andar, acelerar, marcha atrás y dirección |
| Ratón | Stick derecho | Mirar a pie |
| E | Y | Hablar, entregar, entrar, salir o utilizar el servicio interior |
| J | Cruceta izquierda | Teléfono, historia, encargos, mercado y mapa |
| P | Start | Pausa y opciones |
| H | Cruceta arriba | Entrar y salir de un local, repostar parado |
| Shift | LB | Correr |
| Espacio | A | Saltar o frenar |
| Q / T | LT / RT | Golpe o disparo contra el rival de misión |
| Z / B | Stick derecho pulsado / cruceta derecha | Cubrirse o usar botiquín |
| F / G | B / RB | Reparar en T o cambiar de modelo de campaña en G tras Fúria |
| C | X | Cámara próxima, lejana o primera persona |
| R | Back | Volver a El Passeig y cancelar el tramo actual |
| M | Cruceta abajo | Silenciar o activar sonido |
| Esc | — | Soltar o capturar ratón |

En táctil usa el bloque izquierdo para conducir o caminar. Desliza en el centro para mirar. A frena o salta. E interactúa y J abre el teléfono. El signo + consume un botiquín. El resto de botones reproduce las acciones indicadas. Puedes activar o desactivar la interfaz táctil en Opciones.

## Historia, actividades y economía

La historia original sigue los documentos que dejó un conductor tras el incendio de una finca. Los personajes y negocios son ficticios. Los 45 capítulos breves se reparten entre 15 contactos. Cinco decisiones sobre las pruebas llevan a cinco desenlaces. Los 80 encargos secundarios combinan diez series de ocho rutas. Las tareas comparten mecánicas. Se recogen diez documentos dorados a pie. El teléfono registra el final, el archivo y los encargos.

Cendra y Els del Pont atacan en parejas. Comparten una barra de resistencia. Al bajar a la mitad, el segundo se retira. Las armas requieren compra y munición. Hay selección automática de objetivo, comprobación de visibilidad y cobertura simplificada. Al perder la salud vuelves a la zona de urgencias con una penalización de hasta 150 CR. Tras una detención reapareces en el punto policial. Mantén a ambas patrullas a más de 16 metros durante 1,5 a 2,94 segundos según la alerta o evita que te vean durante 4,5 segundos.

Puedes comprar un piso con regreso rápido, una cafetería que aporta 120 CR a cada encargo y tres vehículos. Tras comprarlos vuelve al mercado a pie junto a G y selecciona Pedir. Los 24 coches del tráfico se pueden tomar de uno en uno fuera de los transportes especiales. El depósito vacío reduce la velocidad. La bicicleta no consume combustible. El café abre de 6 a 23, la tienda de 9 a 21 y la estación de servicio a todas horas. Los servicios básicos son gratuitos. La radio se activa en Opciones.

## Datos y limitaciones

El distrito mide 1180 × 1445 m. Incluye 1934 tramos de carretera, 1393 caminos, 1376 huellas de edificio, 26 tramos ferroviarios y 18 polígonos de agua. Cartografía © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright), ODbL 1.0. Véase [ATTRIBUTION.md](../ATTRIBUTION.md). Desde la raíz, `python3 premium-godot/prepare_map.py` y `python3 premium-godot/prepare_routes.py` regeneran los datos desde src/map-data.mjs. Los identificadores industriales proceden de las etiquetas building=industrial de la captura OSM.

El mapa es una interpretación de terreno plano. El tren es cinematográfico. Los avisos de emergencia se atienden con la acción de interacción. Los 46 peatones siguen trayectos locales con variación nocturna. Hay cruces señalizados de muestra. La policía y el GPS usan la red en ambos sentidos, sin restricciones de giro. En los encargos de fuga hay tres segundos de margen al salir. La patrulla necesita proximidad y contacto visual para detenerte. La segunda unidad calcula un punto de interceptación en la calzada. La suspensión visual, las extremidades articuladas y la cabina son aproximaciones. Se agrupan fachadas por celdas y se retira detalle a distancia. Las mallas base y colisiones permanecen cargadas.

La historia y los menús principales incluyen español y catalán. Algunos avisos permanecen en español. La radio es un bucle musical original breve. La duración completa, la calidad de audio y los objetivos de FPS en equipos reales siguen pendientes de medición.

## Guardado y validación

Cada perfil alterna dos copias por tipo de datos en user://. Los archivos progress conservan el prólogo. Los archivos life almacenan la campaña, el saldo adicional, las compras, los ajustes, la salud, el clima, el combustible y los daños de los dos coches de campaña. Se guarda al completar objetivos, comprar, cambiar ajustes, pedir guardado y cada 30 segundos de juego. Salir por el menú de escritorio también guarda. No se conserva el tramo parcial ni la posición exacta. Cada navegador y sistema conserva datos separados.

Ejecuta `godot --headless --path premium-godot -- --self-test`. Consulta QA-ALPHA-0.13.txt. Hay pruebas de conducción con entradas simuladas. El segundo encargo del prólogo y las paradas del Vallès usan posiciones preparadas. qa_campaign.gd simula la llegada a los extremos y el final de la huida para verificar las transiciones y pagos de los 125 objetivos. No mide duración ni demuestra que una persona haya recorrido todos los trayectos. El flujo de Pages prueba el juego en Linux y Windows sin interfaz, captura una escena en Linux por software y pulsa Jugar en Chrome. La aceptación en equipos físicos, Steam Deck y mando real sigue pendiente.

Para reproducir la simulación de 43.200 pasos físicos en Linux, usa `XDG_DATA_HOME="$(mktemp -d)" godot --headless --path premium-godot --fixed-fps 60 --script res://endurance.gd` después de importar el proyecto. El registro QA-ENDURANCE-0.7.txt mide el número de nodos y el máximo de memoria estática. Esta prueba acelerada no mide FPS.

## Recorrido automatizado y rendimiento

Desde la raíz, tras importar con Godot 4.8, ejecuta en Linux:

```bash
XDG_DATA_HOME="$(mktemp -d)" godot --headless --path premium-godot --fixed-fps 20 --script res://journey.gd
```

En Congost, el recorrido automatizado alcanzó el desenlace «Puertas abiertas» en 4.278 segundos de simulación en la primera prueba de Congost (71 min 18 s). El objetivo de 8 a 12 horas sigue sin acreditarse.

El ensayo de [historia](QA-JOURNEY-CONGOST.txt) usa el modo Historia desde un perfil vacío, fuera del prólogo. El piloto genera entradas de movimiento y freno. Para hablar, luchar, comprar, pedir coche y elegir en el menú, invoca las acciones del juego directamente. La ruta a pie se calcula en una cuadrícula de prueba. El piloto conduce con el grafo de calles, usa las entregas del contacto y reintenta tras las detenciones. No escribe posiciones, salud, fases ni capítulos. El tiempo es de simulación a 20 pasos por segundo. El juego normal usa 60. La prueba elige publicar las evidencias y no recorre los 80 contratos. El registro de rutas de QA suma distancias de red de cada tramo, incluidas las paradas intermedias, sin desplazamientos entre encargos.

Para medir el rendimiento en un dispositivo, activa **Opciones → FPS**. Cada minuto de partida, el panel muestra los FPS medios y el percentil 99 del tiempo entre fotogramas. Un p99 de 40 ms indica que el 99 % de los intervalos ha durado como máximo 40 ms. Las pausas quedan fuera del cálculo. Desactiva y activa el panel para reiniciar las muestras. El test unitario usa tiempos sintéticos para validar las operaciones.

Para aceptar una plataforma, registra el modelo, sistema, resolución, calidad y tres muestras de un minuto en El Passeig, conduciendo bajo lluvia y con dos patrullas. Prueba también guardar, cerrar, reanudar, salir del coche y saltar una escena. En móvil comprueba movimiento simultáneo con giro y acción. En Steam Deck comprueba la navegación por mando y la reanudación tras suspender. No hay mediciones físicas certificadas.

## Prueba de escritorio de cinco minutos

Ejecuta desde la carpeta descomprimida en una terminal. En Windows usa `LaGarriga.exe -- --benchmark` y en Linux `./LaGarriga.x86_64 -- --benchmark`. Para comprobar el formato de salida en diez segundos cambia el argumento a `--benchmark-short`. El juego se cerrará automáticamente al terminar.

La prueba usa una reproducción programada con cámara sobre el paseo, conducción en tráfico, lluvia, persecución y noche. Cada tramo dura al menos 60 segundos en el modo completo. Utiliza el perfil gráfico normal, sin leer ni modificar la partida. Genera JSON y CSV con prefijo benchmark-404 en la carpeta de datos LaGarrigaVice404-Premium de cada usuario. Consulta el registro LG404_REPORT para la ruta exacta.

La media divide fotogramas por tiempo. Los índices low_1 y low_0_1 invierten el tiempo medio del 1 % y el 0,1 % de cuadros más lentos. El pico de memoria estática corresponde a Godot, no a la memoria de vídeo. Las ejecuciones sin interfaz solo comprueban la lógica. Las ejecuciones con renderizado por software no sustituyen las pruebas en GPU física.

## Paquetes de escritorio x64

El instalador de Windows sin firma instala para el usuario actual, crea un acceso en Inicio y permite desinstalar desde Aplicaciones. Conserva las partidas en los datos de usuario de Godot. Como alternativa, descomprime el ZIP en una carpeta y ejecuta LaGarriga.exe junto a su PCK.

Para Linux descarga la AppImage y ejecuta desde su carpeta

```bash
chmod +x LaGarriga-x86_64.AppImage
./LaGarriga-x86_64.AppImage
```

Si falta FUSE, ejecuta `./LaGarriga-x86_64.AppImage --appimage-extract-and-run`. Los cuatro archivos se pueden comprobar con SHA256.txt. Para reconstruirlos con export.sh instala también NSIS y librsvg2-bin en Linux. La compilación descarga appimagetool y el runtime de AppImage y comprueba sus huellas antes de usarlos.

## Manual en català · Alpha 0.9

### Instal·lació i partides

Al navegador cal WebGL 2. Al mòbil, gira la pantalla en horitzontal. Per jugar sense connexió, extreu tot el ZIP. A Windows obre LaGarriga.exe. A Linux executa `chmod +x LaGarriga.x86_64 && ./LaGarriga.x86_64`. Mantén el fitxer LaGarriga.pck al costat de l’executable. Si falta, torna a extreure el paquet sencer.

A Windows també pots fer servir l’instal·lador sense signatura. El joc apareix al menú Inici i el pots desinstal·lar des d’Aplicacions. A Linux pots donar permís d’execució a l’AppImage i obrir-la directament. Si falla FUSE, afegeix `--appimage-extract-and-run`. Per desinstal·lar la versió portàtil elimina només la carpeta extreta o l’AppImage. Conserva les dades d’usuari de Godot. L’edició clàssica té partides pròpies.

### Primers passos

Comença al Passeig. Acosta’t al cotxe blau, prem **E** i segueix les marques grogues fins a la plaça del Silenci. Frena amb la barra espaiadora, baixa amb **E** i fes el lliurament a peu. Per començar directament la campanya, tria Història al telèfon. En acabar els primers 30 capítols, la investigació continua amb 15 capítols nous.

| Tecla | Comandament | Acció |
|---|---|---|
| WASD o fletxes | Palanca esquerra | Caminar, conduir i fer marxa enrere |
| Ratolí | Palanca dreta | Mirar a peu |
| E | Y | Parlar, lliurar, pujar al vehicle i baixar-ne |
| J | Creu esquerra | Obrir el telèfon i consultar el mapa |
| P | Start | Pausa i opcions |
| H | Creu amunt | Entrar i sortir dels locals o fer benzina amb el cotxe aturat |

Prem **C** per canviar de càmera al cotxe. Si l’objectiu demana aparcar, atura’t del tot sense baixar. En els encàrrecs 41 a 80 cal passar pels dos punts en ordre. **R** recupera el personatge i el cotxe però cancel·la l’objectiu actual. Canviar de mode també reinicia el tram. Per trobar els negatius, visita les biblioteques i els estudis del directori.
